-- Unit test for the FireRed/LeafGreen region (regions/frlg.lua) against a
-- fake Gen 3 mod object.  The fake world speaks the engine's own map ids
-- (FR_ROUTE_1, SEVII_ONE_ISLAND_POKECENTER), so this also covers
-- lib/mapkey.lua: keys, the world wrapper, graphics ids for NPCs and real ids
-- for warps.  Plus: Sevii contests after the Elite Four, SAFARI BALLs with
-- the count-only rule, Gen 3 text paging and the frlg swarm family.
--   luajit tests/frlg_test.lua [path-to-repo]
local root = (arg[1] or ".") .. "/catch_of_the_day/"

local passed, failed = 0, 0
local function check(cond, label)
  if cond then passed = passed + 1
  else failed = failed + 1 print("FAIL " .. label) end
end
local function eq(got, want, label)
  check(got == want, ("%s (got %s, want %s)"):format(label, tostring(got), tostring(want)))
end

local function include(path) return dofile(root .. path) end
local rng = include("lib/rng.lua")
local calendar = include("lib/calendar.lua")
local frlg = include("regions/frlg.lua")
local text = include("lib/textbox.lua")
text.style = "gba"
local maps = include("lib/mapkey.lua").new(3)

-- ------- map ids the way the engine spells them
local SPELLING = {
  ONE_ISLAND_POKEMON_CENTER_1F = "SEVII_ONE_ISLAND_POKECENTER",
  ONE_ISLAND_KINDLE_ROAD = "SEVII_ONE_ISLAND_KINDLE_ROAD",
}
local function engineId(name) return SPELLING[name] or ("FR_" .. name) end

-- ------- the fake mod

local saveData, flags, options, shown, bag = {}, {}, {}, {}, {}
local here = { mapId = "FR_PALLET_TOWN" }
local spawned, nextNpc, warps = {}, 900, {}

local KNOWN = {}
for _, sw in ipairs(frlg.swarms) do KNOWN[sw.species] = true end
for _, c in ipairs(frlg.contests) do
  for _, tier in ipairs(c.tiers) do
    for _, row in ipairs(tier.species) do KNOWN[row[1]] = true end
  end
end

local function runRows(rows)
  local labels = {}
  for i, r in ipairs(rows) do if r[1] == "label" then labels[r[2]] = i end end
  local last, i = nil, 1
  while i <= #rows do
    local r = rows[i]
    local verb = r[1]
    if verb == "show_text" or verb == "ask" then
      check(not r[2]:find("\v", 1, true), "Gen 3 text has no \\v scroll code")
      shown[#shown + 1] = (r[2]:gsub("[\n\f]", " "))
      if verb == "ask" then last = true end
    elseif verb == "check_item" then last = (bag[r[2]] or 0) > 0
    elseif verb == "jump_if_false" then if not last then i = labels[r[2]] end
    elseif verb == "jump_if_true" then if last then i = labels[r[2]] end
    elseif verb == "jump" then i = labels[r[2]]
    elseif verb == "set_flag" then flags[r[2]] = true
    elseif verb == "give_item" then bag[r[2]] = (bag[r[2]] or 0) + (r[3] or 1)
    elseif verb == "take_item" then
      bag[r[2]] = (bag[r[2]] or 0) - math.min(r[3] or 1, bag[r[2]] or 0)
    elseif verb == "warp" then
      warps[#warps + 1] = r[2]
      here = { mapId = r[2], x = r[3], y = r[4] }
    elseif verb == "label" then -- nothing
    else error("unexpected verb " .. tostring(verb)) end
    i = i + 1
  end
end

local realWorld = {
  getFlag = function(_, name) return flags[name] == true end,
  setFlag = function(_, name, v) flags[name] = v and true or nil return true end,
  current = function() return here end,
  spawnNpc = function(_, mapId, def)
    nextNpc = nextNpc + 1
    spawned[#spawned + 1] = { mapId = mapId, def = def, id = nextNpc }
    return mapId .. "_obj_" .. nextNpc
  end,
  removeNpc = function() return true end,
  queueScript = function(_, rows, extra)
    runRows(rows)
    if extra and extra.onDone then extra.onDone(true) end
    return true
  end,
}

local npcGraphics = frlg.npcGraphics
local wrapped = maps.world(realWorld, npcGraphics)

local mod = {
  generation = 3,
  options = { get = function(_, k) return options[k] end },
  save = {
    get = function(_, k, d) if saveData[k] == nil then return d end return saveData[k] end,
    set = function(_, k, v) saveData[k] = v end,
  },
  events = { emit = function() end },
  log = { warn = function() end, info = function() end },
  ui = { push = function() end, TextBox = { new = function() return {} end } },
  world = wrapped,
  content = {
    screens = { register = function() error("no Gen 1 screens on Gen 3") end },
    pokemon = { has = function(_, id) return KNOWN[id] == true end,
                get = function(_, id) return KNOWN[id] and { name = id } or nil end },
    items = {
      get = function(_, id) return { name = (id:gsub("_", " ")), ball = id:find("BALL") and id or nil } end,
      register = function() error("no item should be registered on FireRed") end,
    },
  },
}

local swarms = include("lib/swarms.lua")(mod, rng, calendar)
swarms.setFamily("frlg")
local contest = include("lib/contest.lua")(mod, rng, calendar, swarms, text)
for _, d in ipairs(frlg.contests) do maps.keyContest(d) end
contest.setup(frlg.contests, frlg.contestDefaults)
local report = include("lib/report.lua")(mod, swarms, contest, text)
swarms.setExclusion(contest.blocksSwarm)
swarms.setProgress(function() return contest.progress() end)
for _, spec in ipairs(frlg.swarms) do
  maps.keySwarm(spec)
  assert(swarms.add(spec, { "frlg" }))
end

calendar.offset = function() return options.test_days or 0 end
local real = calendar.today()
local function goTo(weekday) options.test_days = (weekday - real.weekday) % 7 end
local FLAGS = frlg.contestDefaults.progressFlags
local function badges(n)
  for i, f in ipairs(FLAGS) do flags[f] = i <= n or nil end
end
local function ids(list)
  local out = {}
  for _, d in ipairs(list) do out[#out + 1] = d.id end
  return table.concat(out, ",")
end

-- ------- map keys
eq(maps.key("FR_ROUTE_1"), maps.key("ROUTE1"), "FR_ROUTE_1 and ROUTE1 match")
eq(maps.key("SEVII_ONE_ISLAND_POKECENTER"), maps.key("ONE_ISLAND_POKEMON_CENTER_1F"),
   "the two ONE ISLAND CENTER spellings match")
check(maps.key("FR_VIRIDIAN_CITY_POKEMON_CENTER_2F") ~= maps.key("VIRIDIAN_CITY_POKEMON_CENTER_1F"),
      "a CENTER's upstairs is a different place")
eq(maps.key("EM_ROUTE101"), "ROUTE101", "Emerald's prefix comes off too")
check(report.isNewsSpot(maps.key("FR_CELADON_CITY_POKEMON_CENTER_1F")), "a FireRed CENTER is a news spot")
check(not report.isNewsSpot(maps.key("FR_CELADON_CITY_POKEMON_CENTER_2F")), "its upstairs isn't")
check(report.isNewsSpot(maps.key("FR_PLAYERS_HOUSE_1F")), "the player's house is")

-- ------- setup
eq(#contest.contests(), 13, "13 contests (6 Kanto, 7 Sevii)")
eq(#FLAGS, 9, "progress: eight badges, then Champion")
for _, d in ipairs(contest.contests()) do
  eq(d.balls.item, "SAFARI_BALL", d.id .. " uses SAFARI BALLs")
  eq(d.ballRule, "count", d.id .. " counts only SAFARI BALL catches")
  check(d.officer.map:find("POKECENTER", 1, true) ~= nil, d.id .. " officer is in a CENTER")
end

-- ------- the week, before and after becoming Champion
local KANTO = { "electric", "fishing_derby", "bug_catching", "rock_cave", "fire", "plant", "bug_catching" }
local SEVII = { "ghost", "fishing_sevii", "bug_sevii", "ice", "berry", "fighting", "kindle" }
badges(8)
for wd = 1, 7 do
  goTo(wd)
  eq(ids(contest.todays()), KANTO[wd], "8 badges, weekday " .. wd)
end
badges(9)
for wd = 1, 7 do
  goTo(wd)
  local list = ids(contest.todays())
  check(list:find(KANTO[wd], 1, true) and list:find(SEVII[wd], 1, true),
        "Champion, weekday " .. wd .. ": " .. list)
end

-- ------- an officer turns up with FireRed's graphics, on the engine's map id
badges(9)
goTo(7)
here = { mapId = engineId("ONE_ISLAND_POKEMON_CENTER_1F") }
contest.spawnOfficer(mod.world:current().mapId)
local officer
for _, s in ipairs(spawned) do
  if s.def.name and s.def.name:find("kindle", 1, true) then officer = s end
end
check(officer ~= nil, "the KINDLE ROAD officer appears in ONE ISLAND's CENTER")
eq(officer and officer.mapId, "SEVII_ONE_ISLAND_POKECENTER", "spawned on the engine's own map id")
eq(officer and officer.def.graphicsId, 60, "as FireRed's POLICEMAN")

-- ------- every contest: sign up, catch, judging, the ride back
local function runContest(d, weekday)
  saveData.contest = nil
  for k in pairs(bag) do bag[k] = nil end
  bag.SUPER_ROD = 1
  goTo(weekday)
  here = { mapId = engineId(d._officerName) }
  maps.seen(here.mapId)   -- main.lua does this on map.entered
  check(contest.talk(d), d.id .. " officer answers")
  check(contest.active() ~= nil, d.id .. " starts")
  eq(bag.SAFARI_BALL, 20, d.id .. " hands out 20 SAFARI BALLs")
  here = { mapId = engineId(d._venueName) }
  local venue = mod.world:current().mapId
  local k = 0
  local seq = function() k = k + 1 return (k * 0.37) % 1 end
  local sp, lv
  if d.method == "fishing" then sp, lv = contest.fishing(venue, seq)
  else sp, lv = contest.encounter(venue, seq) end
  check(sp ~= nil and KNOWN[sp], d.id .. " venue gives a contest POKéMON")
  -- a catch with another ball isn't judged; one with a SAFARI BALL is
  contest.onCatch({ species = sp, ball = "ULTRA_BALL", mon = { level = lv, hp = 10, maxHp = 20 } })
  check(contest.state().best == nil, d.id .. " an ULTRA BALL catch doesn't count")
  contest.onCatch({ species = sp, ball = "SAFARI_BALL", mon = { level = lv, hp = 10, maxHp = 20 } })
  check(contest.state().best ~= nil, d.id .. " a SAFARI BALL catch does")
  contest.finish("time")
  eq(bag.SAFARI_BALL, 0, d.id .. " collects the leftover balls")
  contest.tick(0.016)
  eq(warps[#warps], engineId(d._officerName), d.id .. " the ride back warps to the engine's map id")
end
-- remember the readable names before the keys took over
local NAMES = {}
for _, d in ipairs(include("regions/frlg.lua").contests) do
  NAMES[d.id] = { officer = d.officer.map, venue = d.maps[1] }
end
for _, d in ipairs(contest.contests()) do
  d._officerName, d._venueName = NAMES[d.id].officer, NAMES[d.id].venue
  local ok, err = pcall(runContest, d, d.weekdays[1])
  check(ok, d.id .. " runs (" .. tostring(err) .. ")")
end

-- ------- sign-up text pages the Gen 3 way
saveData.contest = nil
goTo(1)
here = { mapId = engineId("ROUTE_10_POKEMON_CENTER_1F") }
local before = #shown
contest.talk(contest.get("electric"))
local saw = false
for i = before + 1, #shown do
  if shown[i]:find("Only POKéMON caught with SAFARI BALLs count", 1, true) then saw = true end
end
check(saw, "the officer explains that only SAFARI BALL catches count")
contest.finish("time")
contest.tick(0.016)
local boxed = text.box("A long line that the old Game Boy box would have wrapped at seventeen columns.\fNext page.")
eq(boxed, "A long line that the old Game Boy box would have wrapped at seventeen columns.\fNext page.",
   "Gen 3 text goes through whole; the game wraps it")

-- ------- swarms: Kanto first, Sevii as Champion, keyed map names
saveData.visited = {}
badges(0)
local early = swarms.candidates(calendar.today())
local sevii = 0
for _, c in ipairs(early) do if c.badges >= 9 then sevii = sevii + 1 end end
eq(sevii, 0, "no Sevii swarms at the start")
check(#early >= 3, "a few Kanto swarms are open at the start")
badges(9)
local late = swarms.candidates(calendar.today())
local seviiLate = 0
for _, c in ipairs(late) do if c.badges >= 9 then seviiLate = seviiLate + 1 end end
check(seviiLate >= 8, "Sevii swarms open once you're Champion")
local route1
for _, e in ipairs(swarms.list()) do if e.map == maps.key("FR_ROUTE_1") then route1 = e end end
check(route1 ~= nil, "ROUTE 1's swarm matches the engine's FR_ROUTE_1")
eq(route1 and swarms.mapName(route1), "ROUTE 1", "and still reads ROUTE 1")
check(swarms.terrainMatches(route1, "land"), "Gen 3's land terrain counts for a grass swarm")

-- a Ruby/Sapphire/Emerald swarm from another mod doesn't run on FireRed
local ok = swarms.add({ map = "ROUTE101", species = "PIKACHU", levels = { 2, 3 },
                        early = true, games = { "rse" } })
check(ok ~= nil, "an rse swarm can be registered")
local listed = false
for _, e in ipairs(swarms.list()) do if e.map == "ROUTE101" then listed = true end end
check(not listed, "but it isn't listed on FireRed")

print(("%d/%d checks passed  (frlg)"):format(passed, passed + failed))
os.exit(failed == 0 and 0 or 1)
