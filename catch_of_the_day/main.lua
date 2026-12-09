-- Catch of the Day: daily events for gen1recomp.
--
-- Red, Blue and Yellow (regions/kanto.lua), Gold, Silver and Crystal
-- (regions/johto.lua), FireRed and LeafGreen (regions/frlg.lua) and Ruby,
-- Sapphire and Emerald (regions/rse.lua): daily swarms, contests (hunts in
-- Hoenn) and the ROUTE REPORT.
--
-- Other mods can add swarms through mod.find("catch_of_the_day").exports; see
-- README.md, "For mod authors".
local API_VERSION = 1

return function(mod)
  -- ------- loading our own files (mod:read + load keeps them addressable
  -- through the loader's filesystem, installed or in a repo)
  local function include(path)
    local source, err = mod:read(path)
    if not source then error(("catch_of_the_day: %s missing (%s)"):format(path, tostring(err)), 0) end
    local chunk, compileErr = load(source, "@" .. mod.path .. "/" .. path)
    if not chunk then error(("catch_of_the_day: %s"):format(tostring(compileErr)), 0) end
    return chunk()
  end

  local generation = mod.generation or 1
  local rng = include("lib/rng.lua")
  local calendar = include("lib/calendar.lua")
  local text = include("lib/textbox.lua")
  local maps = include("lib/mapkey.lua").new(generation)
  if generation == 3 then text.style = "gba" end

  -- The libraries see the mod through `env`, whose world speaks map keys
  -- (lib/mapkey.lua).  On Gen 1 and Gen 2 that is mod.world unchanged.
  -- The wrapper is made on first use: mod.world wants the live game.
  local npcGraphics = {}
  local worldWrapper, wrapped
  local env = setmetatable({}, { __index = function(_, k)
    if k == "world" then
      local live = mod.world
      if generation ~= 3 or live == nil then return live end
      if wrapped ~= live then
        worldWrapper, wrapped = maps.world(live, npcGraphics), live
      end
      return worldWrapper
    end
    return mod[k]
  end })

  local swarms = include("lib/swarms.lua")(env, rng, calendar)
  local contest = include("lib/contest.lua")(env, rng, calendar, swarms, text)
  local report = include("lib/report.lua")(env, swarms, contest, text)
  local crowd = include("lib/crowd.lua")(env, rng, contest)

  -- Gen 3 is two regions.  Ruby, Sapphire and Emerald are the games with a
  -- secret base decorations registry; FireRed and LeafGreen have none.
  local family = nil
  if generation == 3 then
    local ok, rse = pcall(function() return mod:supports("content", "decorations") end)
    family = (ok and rse) and "rse" or "frlg"
    swarms.setFamily(family)
  end

  local REGIONS = {
    [1] = { file = "regions/kanto.lua", games = { "gen1" } },
    [2] = { file = "regions/johto.lua", games = { "gen2" } },
    frlg = { file = "regions/frlg.lua", games = { "frlg" } },
    rse = { file = "regions/rse.lua", games = { "rse" } },
  }

  local region = REGIONS[family or generation]
  if generation == 3 and not region then
    mod.log:info("no %s region yet: Catch of the Day is idle here", tostring(family))
  end
  local regionData = region and include(region.file) or {}
  for name, gfx in pairs(regionData.npcGraphics or {}) do npcGraphics[name] = gfx end
  for _, spec in ipairs(regionData.swarms or {}) do
    spec.source = "catch_of_the_day"
    maps.keySwarm(spec)
    local ok, why = swarms.add(spec, region.games)
    if not ok then mod.log:warn("built-in swarm skipped: %s", tostring(why)) end
  end
  for _, d in ipairs(regionData.contests or {}) do maps.keyContest(d) end
  contest.setup(regionData.contests, regionData.contestDefaults)
  report.setNotes(regionData.notes)
  swarms.setExclusion(contest.blocksSwarm)
  swarms.setProgress(function() return contest.progress() end)

  -- ------- options

  local optionRows = {
    { key = "swarms", label = "SWARMS", type = "toggle", default = true },
    { key = "swarm_rate", label = "SWARM SHARE", type = "choice", default = "50",
      choices = { { "LOW (30%)", "30" }, { "MEDIUM (50%)", "50" }, { "HIGH (70%)", "70" } } },
    { key = "news_menu", label = "NEWS IN START MENU", type = "toggle", default = true },
    { key = "news_daily", label = "DAILY BULLETIN", type = "toggle", default = true },
    { key = "swarm_notice", label = "SWARM NOTICE", type = "toggle", default = true },
    { key = "news_pc", label = "NEWS ON THE PC", type = "toggle", default = true },
    { key = "contests", label = "ALL CONTESTS", type = "toggle", default = true },
    -- For testing: pretend it is this many days later.  Each step is a new
    -- day, so swarms, bulletins and weekday events all move with it.
    { key = "test_days", label = "TEST: DAYS AHEAD", type = "number",
      default = 0, min = 0, max = 30, step = 1 },
  }
  -- one switch per contest, after ALL CONTESTS, so players keep the ones
  -- they like
  local at = 1
  for i, row in ipairs(optionRows) do if row.key == "contests" then at = i + 1 end end
  for _, d in ipairs(contest.contests()) do
    table.insert(optionRows, at, { key = d.option, label = d.name, type = "toggle", default = true })
    at = at + 1
  end
  table.insert(optionRows, at, { key = "contest_hud", label = "CONTEST COUNTER",
                                 type = "toggle", default = true })
  if generation >= 2 then
    -- after SWARM SHARE
    for i, row in ipairs(optionRows) do
      if row.key == "swarm_rate" then
        table.insert(optionRows, i + 1, {
          key = "event_shiny", label = "EVENT SHINY ODDS", type = "choice", default = "1024",
          choices = { { "NORMAL (1/8192)", "normal" }, { "1 IN 2048", "2048" },
                      { "1 IN 1024", "1024" }, { "1 IN 512", "512" }, { "1 IN 128", "128" } } })
        break
      end
    end
  end
  mod.options:define(optionRows)

  calendar.offset = function() return mod.options:get("test_days") or 0 end

  local function rate()
    return (tonumber(mod.options:get("swarm_rate")) or 50) / 100
  end

  local markShinyChance   -- defined with the shiny hook below
  local drawGbaCounter    -- defined with the counter below

  local function activeSwarm(mapId, terrain)
    if not mod.options:get("swarms") then return nil end
    local swarm = swarms.today()
    if swarm and swarm.map == mapId and swarms.terrainMatches(swarm, terrain) then
      return swarm
    end
    return nil
  end

  -- ------- shiny swarms (Gold, Silver, Crystal and Gen 3)
  --
  -- A swarm or contest POKéMON gets better odds of being shiny.  The encounter only
  -- says which species and level it is; the game builds the POKéMON right
  -- after, in the same frame, and asks shiny.roll whether it is shiny.  So
  -- the swarm encounter leaves a one-frame mark, and the next shiny.roll
  -- for that species and level spends it.  core.update clears any mark
  -- left over (a REPEL can drop the encounter before the POKéMON is built).
  --
  -- A POKéMON that rolls shiny this way keeps its shine: the game saves the
  -- shiny flag with it, and exporting to a cartridge save rewrites its DVs
  -- to a shiny set with the same gender.
  local SHINY_ODDS = { normal = nil, ["2048"] = 2048, ["1024"] = 1024,
                       ["512"] = 512, ["128"] = 128 }
  local shinyMark = nil
  local hasShinies = generation >= 2

  markShinyChance = function(enc, source)
    if hasShinies and type(enc) == "table" then
      shinyMark = { species = enc.species, level = enc.level, source = source }
    end
  end

  if hasShinies then
    mod.hooks:wrap("shiny.roll", function(next, ctx)
      local shiny = next(ctx)
      local mark = shinyMark
      if not mark or type(ctx) ~= "table" or ctx.species ~= mark.species
         or ctx.level ~= mark.level then
        return shiny
      end
      shinyMark = nil
      if shiny then return shiny end
      local odds = SHINY_ODDS[tostring(mod.options:get("event_shiny") or "1024")]
      if not odds then return shiny end
      local random = (love and love.math and love.math.random) or math.random
      if random() < 1 / odds then
        -- source is "swarm" or "contest"
        mod.events:emit("mod.catch_of_the_day.event_shiny", {
          species = ctx.species, level = ctx.level, source = mark.source,
        })
        return true
      end
      return shiny
    end)
  end

  -- ------- encounters

  -- The real roll: after the vanilla pick, a share of encounters on the
  -- swarm route become the swarm species.  The encounter rate is unchanged.
  mod.hooks:wrap("encounter.species", function(next, enc, ctx)
    enc = next(enc, ctx)
    if type(enc) ~= "table" or type(ctx) ~= "table" then return enc end
    -- Gold/Silver/Crystal's own BUG-CATCHING CONTEST and scripted
    -- encounters are left exactly as the game rolled them
    if ctx.kind == "contest" or ctx.kind == "script" then return enc end
    local random = ctx.rng or math.random
    local mapId = maps.seen(ctx.mapId)

    -- during a contest, the venue holds only that contest's POKéMON
    local cSpecies, cLevel = contest.encounter(mapId, random)
    if cSpecies then
      local out = {}
      for k, v in pairs(enc) do out[k] = v end
      out.species, out.level = cSpecies, cLevel
      markShinyChance(out, "contest")
      return out
    end

    local swarm = activeSwarm(mapId, ctx.terrain)
    if not swarm then return enc end
    if random() >= rate() then
      if enc.species == swarm.species then markShinyChance(enc, "swarm") end
      return enc
    end
    local out = {}
    for k, v in pairs(enc) do out[k] = v end
    local lo, hi = swarm.levels[1], swarm.levels[2]
    out.species = swarm.species
    out.level = math.min(hi, lo + math.floor(random() * (hi - lo + 1)))
    mod.events:emit("mod.catch_of_the_day.swarm_encounter", {
      mapId = ctx.mapId, species = out.species, level = out.level,
    })
    markShinyChance(out, "swarm")
    return out
  end)

  -- The preview: encounter guides and dex radars that read
  -- mod.world:effectiveEncounters see the swarm too.
  mod.hooks:wrap("encounter.table", function(next, dist, ctx)
    dist = next(dist, ctx)
    if type(dist) ~= "table" or type(ctx) ~= "table" then return dist end
    local mapId = maps.key(ctx.mapId)
    local contestDist = contest.distribution(mapId)
    if contestDist then return contestDist end
    local swarm = activeSwarm(mapId, ctx.terrain)
    if not swarm then return dist end
    local total = 0
    for _, w in pairs(dist) do total = total + w end
    if total <= 0 then return dist end
    local share = rate()
    local out = {}
    for species, w in pairs(dist) do out[species] = w * (1 - share) end
    out[swarm.species] = (out[swarm.species] or 0) + total * share
    return out
  end)

  -- The Fishing Derby: in the venue, every cast bites and the bite is a
  -- derby POKéMON, whatever the rod
  mod.hooks:wrap("encounter.fishing", function(next, rod, mapId, candidates, ...)
    local species, level = contest.fishing(maps.seen(mapId), math.random)
    if species then
      local bite = { species = species, level = level }
      markShinyChance(bite, "contest")
      return bite
    end
    return next(rod, mapId, candidates, ...)
  end)

  -- ------- the ROUTE REPORT

  mod.hooks:wrap("ui.start_menu.items", function(next, game, items)
    local out = next(game, items)
    if type(out) ~= "table" or not mod.options:get("news_menu") then return out end
    return mod.ui.insertBefore(out, "SAVE", {
      label = "NEWS",
      onSelect = function() report.open(game) end,
    })
  end)

  -- a ROUTE REPORT row on the POKéMON CENTER PC (LOG OFF stays last: the
  -- engine adds it after this hook).  Gen 3 has no PC menu hook.
  local hasPcRow = generation <= 2
  if hasPcRow then mod.hooks:wrap("ui.pc.items", function(next, game, items)
    local out = next(game, items)
    if type(out) ~= "table" or mod.options:get("news_pc") == false then return out end
    out[#out + 1] = {
      label = "ROUTE REPORT", keepOpen = true,
      onSelect = function() report.open(game) end,
    }
    return out
  end) end

  -- Bulletins wait for the player's first step on the new map, so they never
  -- land mid-warp, and they back off while a story script is running.
  local pending = nil
  local function showPending()
    local p = pending
    pending = nil
    if not p then return end
    if p.kind == "news" then
      if report.say(report.text()) then report.markBulletin(p.day) end
    elseif p.kind == "notice" then
      if report.say(p.text) then mod.save:set("notice_day", p.day) end
    end
  end

  mod.events:on("map.entered", function(raw)
    if type(raw) ~= "table" or type(raw.mapId) ~= "string" then return end
    -- the libraries compare map keys (lib/mapkey.lua)
    local ev = {}
    for k, v in pairs(raw) do ev[k] = v end
    ev.mapId, ev.fromMapId = maps.seen(raw.mapId), maps.key(raw.fromMapId)
    swarms.noteVisit(ev.mapId)
    contest.spawnOfficer(ev.mapId)
    contest.onMapEntered(ev)
    crowd.onMapEntered(ev.mapId)
    if ev.via == "boot" then return end

    local swarm, _, day = swarms.today()
    local want = nil
    if mod.options:get("news_daily") and report.bulletinDue(ev.mapId, day.day) then
      want = { kind = "news", day = day.day }
    elseif mod.options:get("swarm_notice") and mod.options:get("swarms")
       and swarm and swarm.map == ev.mapId
       and mod.save:get("notice_day", nil) ~= day.day then
      want = { kind = "notice", day = day.day, text = report.noticeText(swarm) }
    end
    if want then
      local first = pending == nil
      pending = want
      if first then mod.events:once("world.stepped", showPending) end
    end
  end)

  -- ------- the contest

  -- the officer: claim the A press on our NPC, let everything else through
  mod.hooks:wrap("world.talk", function(next, ow, target)
    local d = contest.officerFor(target)
    if d and contest.talk(d) then return end
    local line = crowd.lineFor(target)
    if line then contest.say(line) return end
    return next(ow, target)
  end)

  mod.events:on("pokemon.caught", function(ev) contest.onCatch(ev) end)
  mod.events:on("battle.ball_thrown", function(ev) contest.onBallThrown(ev) end)
  mod.events:on("battle.ended", function() contest.onBattleEnded() end)

  -- only contest balls in the contest area: refuse others with a message.
  -- (Gen 3 battles don't send ball throws through item.use, so there the
  -- contests use ballRule "count" instead: other balls work, but only
  -- catches with the contest's balls are judged.)
  if generation <= 2 then
    mod.content.screens:register("CatchOfTheDayContestRule", {
      new = function(game, message)
        return mod.ui.TextBox.new(game, text.box(message), nil)
      end,
    })
    mod.hooks:wrap("item.use", function(next, game, battle, id, ...)
      local refusal = contest.ballRefusal(id, battle ~= nil)
      if refusal then
        -- not calling next claims the use, so nothing is spent
        pcall(mod.ui.push, game, "CatchOfTheDayContestRule", refusal)
        return nil
      end
      return next(game, battle, id, ...)
    end)
  end

  -- the counter in the bottom-right corner while a contest runs, drawn in
  -- Game Boy pixels over the finished frame, only while the overworld is
  -- the screen on top (so it never covers text boxes, menus or battles)
  -- Is the plain overworld on screen?  Gen 1 keeps the overworld on the
  -- screen stack; Gold/Silver/Crystal draw it under an empty stack, with
  -- text and choice boxes owned by the World itself.
  local function overworldShowing(game)
    local stack = game and game.stack
    local ok, top = pcall(function() return stack and stack.top and stack:top() end)
    if not ok then return false end
    if generation == 1 then return top ~= nil and top.isOverworld == true end
    if generation == 3 then
      -- the Gen 3 shell says what kind of screen is up: no menu, no battle
      local okC, kind = pcall(function() return game:speedCategory() end)
      return okC and kind == "overworld" and not contest.scriptRunning()
    end
    if top ~= nil then return false end
    local ow = mod.world:overworld()
    return ow ~= nil and ow.textbox == nil and ow.choicebox == nil
  end

  -- Gen 3: the Game Boy font isn't loaded there, so the counter is a plain
  -- box in GBA pixels (240 x 160) with LÖVE's own font, bottom right.
  local gbaFont
  function drawGbaCounter(info, viewport)
    local g = love.graphics
    gbaFont = gbaFont or g.newFont(8)
    local w, h = 64, 26
    local x, y = 240 - w - 4, 160 - h - 4
    g.push("all")
    g.translate(viewport.gameX or 0, viewport.gameY or 0)
    g.scale((viewport.gameWidth or 240) / 240, (viewport.gameHeight or 160) / 160)
    g.setColor(1, 1, 1, 0.92)
    g.rectangle("fill", x, y, w, h, 3, 3)
    g.setColor(0.25, 0.25, 0.3, 1)
    g.setLineWidth(1)
    g.rectangle("line", x + 0.5, y + 0.5, w - 1, h - 1, 3, 3)
    g.setFont(gbaFont)
    g.print(("BALLS x%d"):format(info.balls), x + 6, y + 3)
    g.printf(info.time, x, y + 14, w - 6, "right")
    g.pop()
  end

  mod.hooks:wrap("render.hud", function(next, game, viewport)
    local result = next(game, viewport)
    local info = mod.options:get("contest_hud") ~= false and contest.hud()
    if not info or type(viewport) ~= "table" then return result end
    if not overworldShowing(game) then return result end
    if generation == 3 then
      pcall(drawGbaCounter, info, viewport)
      return result
    end
    local Font = mod.ui.Font
    local g = love.graphics
    g.push("all")
    g.setColor(1, 1, 1, 1)
    g.translate(viewport.gameX or 0, viewport.gameY or 0)
    g.scale((viewport.gameWidth or 160) / 160, (viewport.gameHeight or 144) / 144)
    -- 9 x 4 tiles at the bottom right of the 20 x 18 tile screen
    Font.drawBox(11, 14, 9, 4)
    local balls = ("BALL\195\151%d"):format(info.balls)      -- BALLx20
    Font.draw(balls, 12 * 8, 15 * 8)
    local t = info.time
    Font.draw(t, (19 - #t) * 8, 16 * 8)                      -- right-aligned
    g.pop()
    return result
  end)

  -- the real-minute clock
  mod.hooks:wrap("core.update", function(next, game, dt)
    shinyMark = nil   -- a mark only lives for the frame it was made in
    local result = next(game, dt)
    contest.tick(tonumber(dt) or 0)
    crowd.tick()
    return result
  end)

  -- ------- the inter-mod API (versioned; check exports.apiVersion)

  mod.exports.apiVersion = API_VERSION

  -- addSwarm{ map, species, levels = { lo, hi }, games = { "gen1" },
  --           weight?, terrain?, mapName?, early?, id? } -> entry | nil, reason
  mod.exports.addSwarm = function(spec)
    if type(spec) == "table" and generation == 3 then
      local copy = {}
      for k, v in pairs(spec) do copy[k] = v end
      spec = maps.keySwarm(copy)
    end
    local entry, why = swarms.add(spec, nil)
    if not entry then return nil, why end
    local out = {}
    for k, v in pairs(entry) do out[k] = v end
    return out
  end

  mod.exports.removeSwarm = function(id) return swarms.remove(id) end

  -- addSwarmFilter(fn(pick, ctx)) -- runs when a new day's swarm is decided.
  -- Return nil to keep the pick, false for no swarm today, or a swarm table
  -- to replace it.  ctx = { day, weekday, generation, candidates }.
  mod.exports.addSwarmFilter = function(fn) return swarms.addFilter(fn) end

  mod.exports.swarms = function() return swarms.list() end

  -- today() -> { day, weekday, weekdayName, swarm = { map, species, levels } | nil }
  mod.exports.today = function()
    local swarm, _, day = swarms.today()
    return {
      day = day.day, weekday = day.weekday, weekdayName = day.weekdayName,
      swarm = swarm and {
        map = swarm.map, mapName = swarms.mapName(swarm), species = swarm.species,
        levels = { swarm.levels[1], swarm.levels[2] },
      } or nil,
      contest = contest.summary(day),
      contests = contest.summaries(day),
    }
  end

  mod.exports.reportText = function() return report.text() end
end
