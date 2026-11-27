-- The ROUTE REPORT: the in-game news that tells the player what is
-- happening today.  Shown from the START menu, as a daily bulletin when the
-- player walks into a POKéMON CENTER or their house, and as a short notice
-- on the swarm route itself.
return function(mod, swarms, contest, text)
  local R = {}

  local SCREEN = "CatchOfTheDayRouteReport"

  -- Places where the bulletin "comes on", per generation.  Matched against
  -- map ids.
  local NEWS_SPOTS = {
    [1] = { patterns = { "POKECENTER" }, exact = { REDS_HOUSE_1F = true } },
    [2] = { patterns = { "POKECENTER_1F" }, exact = { PLAYERS_HOUSE_1F = true } },
    -- Gen 3 map keys (lib/mapkey.lua): no prefix, no underscores
    [3] = { patterns = { "POKECENTER" }, exclude = { "2F" },
            exact = { PLAYERSHOUSE1F = true, PALLETTOWNPLAYERSHOUSE1F = true,
                      LITTLEROOTTOWNBRENDANSHOUSE1F = true, LITTLEROOTTOWNMAYSHOUSE1F = true } },
  }

  -- the region's notes about the games' own events ({ weekdays, text })
  local notes = {}
  function R.setNotes(list)
    notes = type(list) == "table" and list or {}
  end

  local function notePages(day)
    local out = {}
    for _, n in ipairs(notes) do
      for _, wd in ipairs(n.weekdays or {}) do
        if wd == day.weekday then out[#out + 1] = n.text break end
      end
    end
    return out
  end

  function R.text()
    local swarm, _, day = swarms.today()
    local pages = { ("This is the ROUTE REPORT for %s!"):format(day.weekdayName) }
    if day.offset and day.offset ~= 0 then
      -- make it obvious the test option is on
      table.insert(pages, 1, ("TEST MODE: %d day%s ahead.")
        :format(day.offset, day.offset == 1 and "" or "s"))
    end
    local contestPages = contest.reportPages(day)
    for _, page in ipairs(notePages(day)) do contestPages[#contestPages + 1] = page end
    if swarm then
      pages[#pages + 1] = ("Huge numbers of %s have been spotted on %s!")
        :format(swarms.speciesName(swarm.species), swarms.mapName(swarm))
      if #contestPages == 0 then
        pages[#pages + 1] = "Get out there and see for yourself!"
      end
    elseif #contestPages == 0 then
      pages[#pages + 1] = "All quiet out there today. No swarms to report."
    end
    for _, page in ipairs(contestPages) do pages[#pages + 1] = page end
    return table.concat(pages, "\f")
  end

  function R.noticeText(swarm)
    return ("There are a lot of %s around here!")
      :format(swarms.speciesName(swarm.species))
  end

  -- The daily bulletin comes on once per play session per day: the first
  -- POKéMON CENTER (or your house) after you start the game, and again only
  -- if the date rolls over while you play.  Kept in memory, not the save,
  -- so starting the game again shows it again.
  local bulletinDay = nil

  function R.bulletinDue(mapId, day)
    return R.isNewsSpot(mapId) and bulletinDay ~= day
  end

  function R.markBulletin(day)
    bulletinDay = day
  end

  function R.isNewsSpot(mapId)
    local spots = NEWS_SPOTS[mod.generation or 1]
    if not spots or type(mapId) ~= "string" then return false end
    if spots.exact[mapId] then return true end
    for _, x in ipairs(spots.exclude or {}) do
      if mapId:find(x, 1, true) then return false end
    end
    for _, p in ipairs(spots.patterns) do
      if mapId:find(p, 1, true) then return true end
    end
    return false
  end

  -- ------- showing it

  -- From a menu: a text box pushed as a screen.
  if (mod.generation or 1) <= 2 then mod.content.screens:register(SCREEN, {
    new = function(game)
      return mod.ui.TextBox.new(game, text.box(R.text()), nil)
    end,
  }) end

  function R.open(game)
    if (mod.generation or 1) == 3 then
      -- Gen 3's TextBox is the game's own message window, opened directly
      mod.ui.TextBox.new(game, text.box(R.text()), nil)
      return
    end
    mod.ui.push(game, SCREEN)
  end

  -- From the overworld: through the script queue, which refuses while
  -- another script (a story scene) is running.  Returns true when shown.
  function R.say(message)
    local ok, why = mod.world:queueScript({ { "show_text", text.box(message) } })
    if not ok and why then mod.log:info("route report waiting: %s", tostring(why)) end
    return ok and true or false
  end

  return R
end
