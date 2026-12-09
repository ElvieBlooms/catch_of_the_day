-- Unit test for the Ruby/Sapphire/Emerald region (regions/rse.lua) against a
-- fake Emerald mod object speaking the engine's own map ids (EM_ROUTE110).
-- Hunts instead of contests, a reporter host, the Champion hunts, SAFARI
-- BALLs with the count-only rule and the rse swarm family.
--   luajit tests/rse_test.lua [path-to-repo]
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
local rse = include("regions/rse.lua")
local text = include("lib/textbox.lua")
text.style = "gba"
local maps = include("lib/mapkey.lua").new(3)

-- ------- map ids the way the engine spells them
local function engineId(name) return "EM_" .. name end

-- ------- the fake mod

local saveData, flags, options, shown, bag = {}, {}, {}, {}, {}
local here = { mapId = "EM_LITTLEROOT_TOWN" }
local spawned, nextNpc, warps = {}, 900, {}

local KNOWN = {}
for _, sw in ipairs(rse.swarms) do KNOWN[sw.species] = true end
for _, c in ipairs(rse.contests) do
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

local npcGraphics = rse.npcGraphics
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
      register = function() error("no item should be registered on Emerald") end,
    },
  },
}

local swarms = include("lib/swarms.lua")(mod, rng, calendar)
swarms.setFamily("rse")
local contest = include("lib/contest.lua")(mod, rng, calendar, swarms, text)
for _, d in ipairs(rse.contests) do maps.keyContest(d) end
contest.setup(rse.contests, rse.contestDefaults)
local report = include("lib/report.lua")(mod, swarms, contest, text)
swarms.setExclusion(contest.blocksSwarm)
swarms.setProgress(function() return contest.progress() end)
for _, spec in ipairs(rse.swarms) do
  maps.keySwarm(spec)
  assert(swarms.add(spec, { "rse" }))
end

calendar.offset = function() return options.test_days or 0 end
local real = calendar.today()
local function goTo(weekday) options.test_days = (weekday - real.weekday) % 7 end
local FLAGS = rse.contestDefaults.progressFlags
local function badges(n)
  for i, f in ipairs(FLAGS) do flags[f] = i <= n or nil end
end
local function ids(list)
  local out = {}
  for _, d in ipairs(list) do out[#out + 1] = d.id end
  return table.concat(out, ",")
end

-- ------- setup
eq(#contest.contests(), 10, "10 hunts (7 any time, 3 for the Champion)")
for _, d in ipairs(contest.contests()) do
  eq(d.balls.item, "SAFARI_BALL", d.id .. " uses SAFARI BALLs")
  eq(d.word, "hunt", d.id .. " is called a hunt")
end
check(report.isNewsSpot(maps.key("EM_MAUVILLE_CITY_POKEMON_CENTER_1F")), "a Hoenn CENTER is a news spot")
check(report.isNewsSpot(maps.key("RU_LITTLEROOT_TOWN_BRENDANS_HOUSE_1F")), "and so is the player's house")

-- ------- the week, before and after becoming Champion
local EARLY = { "bug", "fishing", "rock", "fire", "ghost", "electric", "ground" }
local LATE = { "bug,dragon", "fishing", "rock", "fire,ice", "ghost", "electric", "ground,steel" }
badges(8)
for wd = 1, 7 do goTo(wd) eq(ids(contest.todays()), EARLY[wd], "8 badges, weekday " .. wd) end
badges(9)
for wd = 1, 7 do goTo(wd) eq(ids(contest.todays()), LATE[wd], "Champion, weekday " .. wd) end

-- ------- a host turns up as Hoenn's reporter, on the engine's map id
badges(0)
goTo(6)
here = { mapId = engineId("MAUVILLE_CITY_POKEMON_CENTER_1F") }
contest.spawnOfficer(mod.world:current().mapId)
local host
for _, sp in ipairs(spawned) do
  if sp.def.name and sp.def.name:find("electric", 1, true) then host = sp end
end
check(host ~= nil, "the ELECTRIC HUNT host appears in MAUVILLE's CENTER")
eq(host and host.mapId, "EM_MAUVILLE_CITY_POKEMON_CENTER_1F", "on the engine's own map id")
eq(host and host.def.graphicsId, 68, "as Hoenn's reporter")

-- ------- every contest: sign up, catch, judging, the ride back
badges(9)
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
for _, d in ipairs(include("regions/rse.lua").contests) do
  NAMES[d.id] = { officer = d.officer.map, venue = d.maps[1] }
end
for _, d in ipairs(contest.contests()) do
  d._officerName, d._venueName = NAMES[d.id].officer, NAMES[d.id].venue
  local ok, err = pcall(runContest, d, d.weekdays[1])
  check(ok, d.id .. " runs (" .. tostring(err) .. ")")
end

-- ------- the host's words say hunt, and explain the ball rule
saveData.contest = nil
goTo(5)
here = { mapId = engineId("LILYCOVE_CITY_POKEMON_CENTER_1F") }
maps.seen(here.mapId)
local before = #shown
contest.talk(contest.get("ghost"))
local saidHunt, saidBalls, saidContest = false, false, false
for i = before + 1, #shown do
  if shown[i]:find("for the hunt", 1, true) then saidHunt = true end
  if shown[i]:find("Only POKéMON caught with SAFARI BALLs count for the hunt", 1, true) then saidBalls = true end
  if shown[i]:find("contest", 1, true) then saidContest = true end
end
check(saidHunt, "the host hands out balls for the hunt")
check(saidBalls, "and explains that only SAFARI BALL catches count")
check(not saidContest, "and never says contest")
contest.finish("time")
contest.tick(0.016)

-- ------- swarms: the games' own outbreak routes are never used
local OUTBREAK = { ROUTE102 = true, ROUTE114 = true, ROUTE116 = true, ROUTE117 = true, ROUTE120 = true }
for _, sw in ipairs(rse.swarms) do
  check(not OUTBREAK[sw.map], sw.map .. " is not a TV outbreak route")
end
saveData.visited = {}
badges(0)
local early = swarms.candidates(calendar.today())
check(#early >= 3, "a few swarms are open at the start")
for _, c in ipairs(early) do check(c.badges <= 2, c.species .. " is an early swarm") end
badges(9)
local late = swarms.candidates(calendar.today())
local champion = 0
for _, c in ipairs(late) do if c.badges >= 9 then champion = champion + 1 end end
check(champion >= 4, "Champion swarms open after the Elite Four")
local frlgOnly = swarms.add({ map = "ROUTE_1", species = "PIKACHU", levels = { 2, 3 },
                              early = true, games = { "frlg" } })
check(frlgOnly ~= nil, "a FireRed swarm can be registered")
local listed = false
for _, e in ipairs(swarms.list()) do if e.map == "ROUTE1" then listed = true end end
check(not listed, "but it isn't listed on Emerald")

print(("%d/%d checks passed  (rse)"):format(passed, passed + failed))
os.exit(failed == 0 and 0 or 1)
