-- Headless FireRed check, run from the engine checkout:
--   luajit <path-to>/tests/catch_of_the_day_gen3_test.lua <path-to-parent-of-catch_of_the_day>
-- Loads Catch of the Day as if FireRed were running and drives its hooks
-- with the engine's own map ids (FR_...).
package.path = "./?.lua;./?/init.lua;" .. package.path

local T = require("tests.modkit")
local Runtime = require("src.mods.Runtime")

local parent = arg[1] or "mods"
local run = T.sdk.loadMod("catch_of_the_day", { root = parent, generation = 3 })
T.eq(#run.errors, 0, "loads clean on FireRed (" .. tostring(run.errors[1]) .. ")")
run.loader.game = { data = run.data }

local cotd = run.loader.exports.catch_of_the_day
T.check(type(cotd) == "table", "exports are published")
T.eq(#cotd.swarms(), 36, "the 36 built-in Kanto and Sevii swarms are registered")
T.check(not Runtime.wantsHook("ui.pc.items"), "no PC row hook on Gen 3")
T.check(Runtime.wantsHook("shiny.roll"), "the shiny boost is on")

-- a swarm on a fixture route, given with the engine's FR_ prefix
local ok = cotd.addSwarm({ map = "FR_FIX_ROUTE", species = "FIXMON_B", levels = { 5, 7 },
                           games = { "frlg" }, early = true })
T.check(ok ~= nil, "a FireRed swarm is accepted")
ok = cotd.addSwarm({ map = "EM_ROUTE101", species = "FIXMON_B", levels = { 5, 7 },
                     games = { "rse" }, early = true })
T.check(ok ~= nil, "an Emerald swarm can be registered")
T.eq(#cotd.swarms(), 37, "but only the FireRed one is listed")

-- The FireRed fixture has no Gen 3 species table, so no swarm can be picked
-- here (tests/frlg_test.lua covers the picks and rolls); the hooks must
-- still run and leave the roll alone.
local function vanilla(enc) return enc end
local function roll(mapId, terrain)
  return Runtime.call("encounter.species", vanilla, { species = "FIXMON_A", level = 3 },
    { mapId = mapId, terrain = terrain, rng = function() return 0 end })
end
T.check(type(cotd.today()) == "table", "today() answers")
T.eq(roll("FR_FIX_ROUTE", "water").species, "FIXMON_A", "surfing there is left alone")
T.eq(roll("FR_OTHER_ROUTE", "land").species, "FIXMON_A", "another route is left alone")

T.check(type(cotd.reportText()) == "string", "the ROUTE REPORT has text")
T.check(not cotd.reportText():find("\v", 1, true), "with no Game Boy scroll codes")
run.release()
T.finish("catch_of_the_day gen3")
