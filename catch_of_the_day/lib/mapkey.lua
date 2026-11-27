-- Map ids across generations.
--
-- Red, Blue, Yellow, Gold, Silver and Crystal hand mods one spelling for a
-- map, so on those games a key is the id itself.
--
-- The Gen 3 games don't.  The engine prefixes every map with its game
-- (FR_ROUTE_1, EM_ROUTE101, SEVII_ONE_ISLAND, RU_..., SA_...), and the same
-- place can turn up under more than one name (FR_ONE_ISLAND_POKEMON_CENTER_1F
-- and SEVII_ONE_ISLAND_POKECENTER).  So on Gen 3 every id is boiled down to
-- a key before it's compared: no prefix, POKEMON_CENTER_1F as POKECENTER,
-- and no underscores (ROUTE_1 and ROUTE1 match).
--
-- The region files and every id the game hands us go through key(), and
-- the libraries only ever compare keys.  Going the other way (spawning an
-- NPC, warping) needs the game's real id, so the world wrapper below
-- remembers the real id behind each key it has seen.
local M = {}

local PREFIXES = { "FR_", "LG_", "SEVII_", "EM_", "RU_", "SA_" }

function M.new(generation)
  local K = {}
  local gen3 = (generation or 1) == 3
  local real = {}   -- key -> the game's own id, as last seen

  function K.key(id)
    if not gen3 or type(id) ~= "string" then return id end
    local s = id:upper()
    for _, p in ipairs(PREFIXES) do
      if s:sub(1, #p) == p then s = s:sub(#p + 1) break end
    end
    s = s:gsub("POKEMON_CENTER_1F", "POKECENTER")
         :gsub("POKEMON_CENTER", "POKECENTER")
         :gsub("POKECENTER_1F", "POKECENTER")
         :gsub("_", "")
    return s
  end

  -- note the game's id for a key (map.entered, current())
  function K.seen(id)
    if gen3 and type(id) == "string" then real[K.key(id)] = id end
    return K.key(id)
  end

  function K.real(id)
    if not gen3 or type(id) ~= "string" then return id end
    return real[K.key(id)] or id
  end

  -- Region data: key every map id in place, and keep a readable name for
  -- swarm routes from the spelling the file used (ROUTE_1 -> ROUTE 1).
  function K.keySwarm(spec)
    if gen3 and type(spec) == "table" and type(spec.map) == "string" then
      spec.mapName = spec.mapName or (spec.map:gsub("_", " "))
      spec.map = K.key(spec.map)
    end
    return spec
  end

  function K.keyContest(d)
    if not gen3 or type(d) ~= "table" then return d end
    if type(d.maps) == "table" then
      for i, m in ipairs(d.maps) do d.maps[i] = K.key(m) end
    end
    if type(d.officer) == "table" then d.officer.map = K.key(d.officer.map) end
    if type(d.returnTo) == "table" then d.returnTo.map = K.key(d.returnTo.map) end
    local crowd = d.crowd
    if type(crowd) == "table" and type(crowd.perMap) == "table" then
      local keyed = {}
      for m, group in pairs(crowd.perMap) do keyed[K.key(m)] = group end
      crowd.perMap = keyed
    end
    return d
  end

  -- A stand-in for mod.world that speaks keys.  On Gen 1 and Gen 2 it is
  -- mod.world itself.  `graphics` maps a region's sprite names to Gen 3
  -- object graphics ids, which is what draws a runtime NPC there.
  function K.world(world, graphics)
    if not gen3 then return world end
    local W = {}
    function W.current(_)
      local here, why = world:current()
      if type(here) ~= "table" then return here, why end
      local out = {}
      for k, v in pairs(here) do out[k] = v end
      out.mapId = K.seen(here.mapId)
      return out
    end
    function W.spawnNpc(_, mapId, def)
      local copy = {}
      for k, v in pairs(def or {}) do copy[k] = v end
      local gfx = graphics and copy.sprite and graphics[copy.sprite]
      if type(gfx) == "table" then
        copy.graphicsId, copy.sprite = gfx[1], gfx[2]
      elseif gfx then
        copy.graphicsId, copy.sprite = gfx, nil
      end
      return world:spawnNpc(K.real(mapId), copy)
    end
    function W.queueScript(_, rows, extra)
      local out = {}
      for i, row in ipairs(rows or {}) do
        if type(row) == "table" and (row[1] == "warp" or row[1] == "remember_outdoor") then
          local copy = {}
          for k, v in pairs(row) do copy[k] = v end
          copy[2] = K.real(copy[2])
          out[i] = copy
        else
          out[i] = row
        end
      end
      return world:queueScript(out, extra)
    end
    return setmetatable(W, {
      __index = function(_, name)
        local member = world[name]
        if type(member) ~= "function" then return member end
        return function(_, ...) return member(world, ...) end
      end,
    })
  end

  return K
end

return M
