-- Kanto and Sevii Islands events for FireRed and LeafGreen: swarms and
-- contests.
--
-- Kanto is regions/kanto.lua (Red, Blue and Yellow) moved to FireRed's maps;
-- the Sevii Islands section at the end is new, and opens once the player is
-- Champion (FLAG_SYS_GAME_CLEAR, counted as a ninth "badge").
--
-- Map ids are written the way the game's map names read (ROUTE_1,
-- VIRIDIAN_CITY_POKEMON_CENTER_1F).  The engine adds its own prefix (FR_,
-- SEVII_) and spells a few differently; lib/mapkey.lua matches them up.
--
-- SWARMS. Each entry: map (map id), species (species id), levels { lo, hi },
-- optional weight (default 1), optional terrain ("grass", "water", "indoor"
-- or a list; default grass and indoor), optional mapName for the report.
--
-- badges: how many gym leaders a player has usually beaten by the time
-- they can reach the route.  A route can have a swarm once the player has
-- that many badges, or once they've been there (so a save that already had
-- the mod sees swarms where it has walked, and a save that's further along
-- when the mod goes in isn't stuck with the starting routes).  Routes fade
-- as the player moves on: full weight within 2 badges of their progress,
-- half at 3 or 4 behind, a tenth at 5 or more.  Early swarms still happen
-- now and then, but most land near where the player is.
--
-- Swarms favour POKéMON that are rare, missing or version-exclusive in
-- Kanto, so they double as a way to fill the POKéDEX without trading.  The
-- Sevii swarms bring Johto POKéMON.
local swarms = {
  { map = "ROUTE_1",         species = "PIKACHU",    levels = { 3, 5 },   badges = 0 },
  { map = "ROUTE_2",         species = "SANDSHREW",  levels = { 3, 6 },   badges = 0 },
  { map = "ROUTE_22",        species = "MANKEY",     levels = { 3, 6 },   badges = 0 },
  { map = "VIRIDIAN_FOREST", species = "PARAS",      levels = { 4, 6 },   badges = 0 },
  { map = "ROUTE_3",         species = "CLEFAIRY",   levels = { 8, 11 },  badges = 1 },
  { map = "ROUTE_4",         species = "MEOWTH",     levels = { 10, 12 }, badges = 1 },
  { map = "ROUTE_24",        species = "VULPIX",     levels = { 12, 15 }, badges = 1 },
  { map = "ROUTE_25",        species = "GROWLITHE",  levels = { 12, 15 }, badges = 1 },
  { map = "ROUTE_5",         species = "PONYTA",     levels = { 14, 17 }, badges = 2 },
  { map = "ROUTE_6",         species = "PSYDUCK",    levels = { 14, 17 }, badges = 2 },
  { map = "ROUTE_11",        species = "FARFETCHD",  levels = { 15, 18 }, badges = 2 },
  { map = "ROUTE_9",         species = "CUBONE",     levels = { 16, 19 }, badges = 3 },
  { map = "ROUTE_10",        species = "VOLTORB",    levels = { 16, 20 }, badges = 3 },
  { map = "ROUTE_7",         species = "MR_MIME",    levels = { 18, 21 }, badges = 3 },
  { map = "ROUTE_8",         species = "JYNX",       levels = { 18, 21 }, badges = 3 },
  { map = "ROUTE_12",        species = "SLOWPOKE",   levels = { 22, 26 }, badges = 4 },
  { map = "ROUTE_13",        species = "DITTO",      levels = { 22, 26 }, badges = 4 },
  { map = "ROUTE_14",        species = "KANGASKHAN", levels = { 24, 27 }, badges = 4, weight = 0.5 },
  { map = "ROUTE_15",        species = "TAUROS",     levels = { 24, 27 }, badges = 4, weight = 0.5 },
  { map = "ROUTE_16",        species = "LICKITUNG",  levels = { 24, 27 }, badges = 4 },
  { map = "ROUTE_17",        species = "SCYTHER",    levels = { 25, 28 }, badges = 4, weight = 0.5 },
  { map = "ROUTE_18",        species = "PINSIR",     levels = { 25, 28 }, badges = 4, weight = 0.5 },
  { map = "ROUTE_21_NORTH",  species = "TANGELA",    levels = { 28, 31 }, badges = 5,
    mapName = "ROUTE 21" },
  { map = "ROUTE_23",        species = "EEVEE",      levels = { 30, 34 }, badges = 8, weight = 0.5 },
  -- the Sevii Islands, once you're Champion
  { map = "ONE_ISLAND_KINDLE_ROAD", species = "SLUGMA", levels = { 38, 41 }, badges = 9,
    mapName = "KINDLE ROAD" },
  { map = "ONE_ISLAND_TREASURE_BEACH", species = "CORSOLA", levels = { 38, 41 }, badges = 9,
    terrain = "water", mapName = "TREASURE BEACH" },
  { map = "TWO_ISLAND_CAPE_BRINK", species = "MAREEP", levels = { 38, 41 }, badges = 9,
    mapName = "CAPE BRINK" },
  { map = "THREE_ISLAND_BOND_BRIDGE", species = "HOPPIP", levels = { 38, 41 }, badges = 9,
    mapName = "BOND BRIDGE" },
  { map = "FIVE_ISLAND_MEADOW", species = "SNUBBULL", levels = { 39, 42 }, badges = 9,
    mapName = "FIVE ISLE MEADOW" },
  { map = "FIVE_ISLAND_MEMORIAL_PILLAR", species = "HOUNDOUR", levels = { 40, 43 }, badges = 9,
    mapName = "MEMORIAL PILLAR" },
  { map = "SIX_ISLAND_WATER_PATH", species = "GIRAFARIG", levels = { 40, 43 }, badges = 9,
    mapName = "WATER PATH" },
  { map = "SIX_ISLAND_RUIN_VALLEY", species = "STANTLER", levels = { 40, 43 }, badges = 9,
    mapName = "RUIN VALLEY" },
  { map = "SIX_ISLAND_GREEN_PATH", species = "REMORAID", levels = { 38, 41 }, badges = 9,
    terrain = "water", mapName = "GREEN PATH" },
  { map = "SIX_ISLAND_ALTERING_CAVE", species = "SMEARGLE", levels = { 40, 43 }, badges = 9,
    weight = 0.5, mapName = "ALTERING CAVE" },
  { map = "FOUR_ISLAND_ICEFALL_CAVE_1F", species = "SNEASEL", levels = { 40, 43 }, badges = 9,
    weight = 0.5, mapName = "ICEFALL CAVE" },
  { map = "SEVEN_ISLAND_SEVAULT_CANYON", species = "SKARMORY", levels = { 42, 45 }, badges = 9,
    weight = 0.5, mapName = "SEVAULT CANYON" },
}

-- CONTESTS: one in Kanto every day of the week, and one in the Sevii
-- Islands every day once you're Champion, each with its own on/off option.
-- Only one runs at a time, so on a two-contest day the player picks one.
--
--   DAY         SEVII ISLANDS (Champion)
--   SUNDAY      GHOST CONTEST      LOST CAVE (FIVE ISLAND)
--   MONDAY      SEVII DERBY        FIVE ISLAND waters (needs a rod)
--   TUESDAY     SEVII BUG CONTEST  PATTERN BUSH (SIX ISLAND)
--   WEDNESDAY   ICE CONTEST        ICEFALL CAVE (FOUR ISLAND)
--   THURSDAY    BERRY CONTEST      BERRY FOREST and BOND BRIDGE (THREE ISLAND)
--   FRIDAY      FIGHTING CONTEST   SEVAULT CANYON (SEVEN ISLAND)
--   SATURDAY    KINDLE CONTEST     KINDLE ROAD and MT. EMBER (ONE ISLAND)
--
--   DAY         KANTO
--   SUNDAY      ELECTRIC CONTEST   POWER PLANT
--   MONDAY      FISHING DERBY      VERMILION CITY and the S.S. ANNE dock (needs a rod)
--   TUESDAY     BUG-CATCHING       VIRIDIAN FOREST
--   WEDNESDAY   ROCK CONTEST       MT. MOON
--   THURSDAY    FIRE CONTEST       ROUTES 7 and 8
--   FRIDAY      PLANT CONTEST      ROUTES 24 and 25
--   SATURDAY    BUG-CATCHING       VIRIDIAN FOREST
--
-- Starters and EEVEE's evolutions turn up as very rare catches (about 1 in
-- 100) where they fit: CHARMANDER and FLAREON at the fire contest, SQUIRTLE
-- and VAPOREON at the derby, BULBASAUR with the plants, JOLTEON with the
-- electric POKéMON.
--
-- Sign up with the contest's officer, catch for 20 minutes with the
-- contest's SAFARI BALLs, and your best catch is judged against the other
-- entrants.  FireRed's battles give no way to refuse other balls, so other
-- balls still work, but only catches made with SAFARI BALLs are judged.  You keep everything you catch.  The POKéMON get stronger as you
-- beat gym leaders: the tier with the most badges you have reached is used.
-- Species points reward rarer catches; see lib/contest.lua for the scoring.
--
-- Each contest: id, name, weekdays (1 = Sunday), maps (the venue; leaving it
-- ends the contest), mapName, signUpAt, intro (the officer's pitch), report
-- (the ROUTE REPORT's line), officer { map, x, y, sprite, facing }, optional
-- returnTo (where time's up sends you), method ("walk" or "fishing"),
-- optional requires { items, text }, crowd (other contestants who wander the
-- venue: count, sprites, lines, and perMap overrides with place "walk" or
-- "shore"), tiers, points, rivals, prizes.first.
-- Anything in `shared` below is the default for every contest.

-- Officers are police officers and stand in the POKéMON CENTER nearest the
-- venue.  Every FireRed CENTER but ONE ISLAND's shares one layout; the spot
-- free in all of them is the bottom-left corner under the stairs, facing
-- into the room.
local function centerOfficer(map)
  return { map = map, x = 1, y = 7, sprite = "SPRITE_GUARD", facing = "RIGHT" }
end

-- Sprite names in this file are Gen 1's; this turns them into FireRed object
-- graphics ids (pokefirered include/constants/event_objects.h), plus the
-- engine's host sprite name.
local npcGraphics = {
  SPRITE_GUARD = { 60, "SPRITE_OFFICER" },          -- POLICEMAN
  SPRITE_YOUNGSTER = { 18, "SPRITE_YOUNGSTER" },
  SPRITE_LITTLE_GIRL = { 17, "SPRITE_LASS" },
  SPRITE_BRUNETTE_GIRL = { 23, "SPRITE_TEACHER" },  -- WOMAN_1
  SPRITE_GIRL = { 40, "SPRITE_LASS" },              -- PICNICKER
  SPRITE_LASS = { 22, "SPRITE_LASS" },
  SPRITE_BUG_CATCHER = { 20, "SPRITE_YOUNGSTER" },
  SPRITE_FISHER = { 57, "SPRITE_FISHER" },
  SPRITE_FISHING_GURU = { 32, "SPRITE_GRAMPS" },    -- OLD_MAN_1
  SPRITE_SAILOR = { 62, "SPRITE_SAILOR" },
  SPRITE_HIKER = { 56, "SPRITE_POKEFAN_M" },
  SPRITE_SUPER_NERD = { 25, "SPRITE_POKEFAN_M" },   -- MAN
  SPRITE_SCIENTIST = { 55, "SPRITE_SCIENTIST" },
  SPRITE_ROCKER = { 26, "SPRITE_ROCKER" },
  SPRITE_BIKER = { 53, "SPRITE_ROCKER" },
  SPRITE_BEAUTY = { 29, "SPRITE_BEAUTY" },
  SPRITE_COOLTRAINER_M = { 41, "SPRITE_COOLTRAINER_M" },
  SPRITE_COOLTRAINER_F = { 42, "SPRITE_COOLTRAINER_F" },
  SPRITE_BLACK_BELT = { 54, "SPRITE_BLACK_BELT" },
  SPRITE_CHANNELER = { 58, "SPRITE_GRANNY" },
  SPRITE_CAMPER = { 39, "SPRITE_YOUNGSTER" },
  SPRITE_GENTLEMAN = { 61, "SPRITE_GENTLEMAN" },
}

local shared = {
  minutes = 20,
  -- FireRed's SAFARI BALL is an ordinary ball outside the Safari Zone (the
  -- zone counts its own), with the GREAT BALL's catch rate
  balls = { item = "SAFARI_BALL", count = 20 },
  ballRule = "count",
  -- badges, then becoming Champion as a ninth step (the Sevii contests)
  progressFlags = {
    "FLAG_BADGE01_GET", "FLAG_BADGE02_GET", "FLAG_BADGE03_GET",
    "FLAG_BADGE04_GET", "FLAG_BADGE05_GET", "FLAG_BADGE06_GET",
    "FLAG_BADGE07_GET", "FLAG_BADGE08_GET", "FLAG_SYS_GAME_CLEAR",
  },
  prizes = {
    second = { item = "NUGGET", count = 1 },
    third = { item = "GREAT_BALL", count = 5 },
    entry = { item = "POTION", count = 2 },   -- everyone else who caught something
  },
}

local contests = {
  -- THE BUG-CATCHING CONTEST, Tuesdays and Saturdays, in the forest.
  {
    id = "bug_catching",
    name = "BUG-CATCHING CONTEST",
    weekdays = { 3, 7 },
    maps = { "VIRIDIAN_FOREST" },
    mapName = "VIRIDIAN FOREST",
    signUpAt = "VIRIDIAN CITY POKéMON CENTER",
    intro = "Catch the best bug you can in VIRIDIAN FOREST",
    report = "Catch the best bug in VIRIDIAN FOREST.",
    officer = centerOfficer("VIRIDIAN_CITY_POKEMON_CENTER_1F"),
    -- other contestants wandering the forest during the contest
    crowd = { count = 4,
              sprites = { "SPRITE_YOUNGSTER", "SPRITE_LITTLE_GIRL", "SPRITE_YOUNGSTER", "SPRITE_BRUNETTE_GIRL" },
              lines = { "I'm going to catch a SCYTHER this time!",
                        "Shh! There's something rustling in the grass!",
                        "My CATERPIE won't stop growing. Is that normal?",
                        "PINSIR or bust!",
                        "BUTTERFREE are so pretty when they fly.",
                        "A KAKUNA just stared at me. Creepy.",
                        "I bet the judges love a big BEEDRILL.",
                        "Bug POKéMON are the best POKéMON. Fact.",
                        "Watch out, WEEDLE stings hurt!",
                        "I've been coming here since I was little.",
                        "VENONAT's eyes are huge up close!",
                        "Forest air makes me feel so alive." } },
    tiers = {
      { badges = 0, levels = { 4, 8 }, species = {
          { "CATERPIE", 30 }, { "WEEDLE", 30 }, { "METAPOD", 15 }, { "KAKUNA", 15 },
          { "PARAS", 8 }, { "BUTTERFREE", 1 }, { "BEEDRILL", 1 } } },
      { badges = 2, levels = { 10, 16 }, species = {
          { "CATERPIE", 15 }, { "WEEDLE", 15 }, { "METAPOD", 10 }, { "KAKUNA", 10 },
          { "PARAS", 15 }, { "VENONAT", 15 }, { "BUTTERFREE", 7 }, { "BEEDRILL", 7 },
          { "SCYTHER", 3 }, { "PINSIR", 3 } } },
      { badges = 4, levels = { 18, 25 }, species = {
          { "VENONAT", 20 }, { "PARAS", 15 }, { "BUTTERFREE", 15 }, { "BEEDRILL", 15 },
          { "PARASECT", 10 }, { "VENOMOTH", 10 }, { "SCYTHER", 8 }, { "PINSIR", 7 } } },
      { badges = 6, levels = { 28, 36 }, species = {
          { "VENOMOTH", 20 }, { "PARASECT", 20 }, { "BUTTERFREE", 15 }, { "BEEDRILL", 15 },
          { "SCYTHER", 15 }, { "PINSIR", 15 } } },
    },
    -- base points per species; anything missing scores 20
    points = {
      CATERPIE = 20, WEEDLE = 20, METAPOD = 25, KAKUNA = 25, PARAS = 35,
      VENONAT = 40, BUTTERFREE = 60, BEEDRILL = 60, PARASECT = 65,
      VENOMOTH = 70, SCYTHER = 100, PINSIR = 100,
    },
    rivals = { "BUG CATCHER RICK", "BUG CATCHER DOUG", "LASS ROBIN",
               "YOUNGSTER JOEY", "BUG CATCHER SAMMY" },
    -- 1st place rotates through these
    prizes = { first = { "MOON_STONE", "FIRE_STONE", "THUNDER_STONE",
                         "WATER_STONE", "LEAF_STONE" } },
  },

  -- THE FISHING DERBY, Mondays.  Only fishing counts: every cast in the
  -- venue bites, and the bite is a derby POKéMON whatever rod you use.
  {
    id = "fishing_derby",
    name = "FISHING DERBY",
    weekdays = { 2 },
    maps = { "VERMILION_CITY", "SSANNE_EXTERIOR" },
    mapName = "VERMILION CITY",
    signUpAt = "VERMILION CITY POKéMON CENTER",
    intro = "Fish up the best water POKéMON you can in VERMILION CITY",
    report = "Bring a rod to VERMILION CITY.",
    method = "fishing",
    requires = { items = { "OLD_ROD", "GOOD_ROD", "SUPER_ROD" },
                 text = "You'll need a FISHING ROD to enter the FISHING DERBY. Come back when you have one!" },
    officer = centerOfficer("VERMILION_CITY_POKEMON_CENTER_1F"),
    -- anglers stand at the water's edge in the city; a couple more stroll
    -- the S.S. ANNE dock
    crowd = { count = 3, place = "shore",
              sprites = { "SPRITE_FISHER", "SPRITE_FISHER", "SPRITE_SAILOR" },
              perMap = {
                VERMILION_CITY = { count = 4, place = "shore",
                                   sprites = { "SPRITE_FISHER", "SPRITE_FISHER", "SPRITE_FISHING_GURU", "SPRITE_FISHER" } },
                SSANNE_EXTERIOR = { count = 2, place = "walk",
                                   sprites = { "SPRITE_SAILOR", "SPRITE_FISHER" } },
              },
              lines = { "The big ones bite when you least expect it.",
                        "Another MAGIKARP... that's my fifth!",
                        "They say a LAPRAS was hooked here once!",
                        "Patience is the real secret of fishing.",
                        "I used to sail on the S.S. ANNE, you know.",
                        "My lucky lure hasn't failed me yet.",
                        "A TENTACOOL tangled my line again!",
                        "STARYU glow at night. Did you know?",
                        "Sea air and a good rod. Perfect day.",
                        "I felt a huge tug! Then nothing...",
                        "SHELLDER pinch harder than you'd think.",
                        "The harbour's busy today, isn't it?" } },
    tiers = {
      { badges = 0, levels = { 5, 10 }, species = {
          { "MAGIKARP", 39 }, { "POLIWAG", 20 }, { "GOLDEEN", 20 }, { "TENTACOOL", 10 },
          { "HORSEA", 5 }, { "KRABBY", 5 }, { "SQUIRTLE", 1 } } },
      { badges = 2, levels = { 12, 20 }, species = {
          { "POLIWAG", 15 }, { "GOLDEEN", 15 }, { "HORSEA", 15 }, { "KRABBY", 15 },
          { "SHELLDER", 10 }, { "STARYU", 10 }, { "PSYDUCK", 10 }, { "MAGIKARP", 8 },
          { "SQUIRTLE", 1 }, { "VAPOREON", 1 } } },
      { badges = 4, levels = { 22, 30 }, species = {
          { "SEAKING", 15 }, { "KINGLER", 15 }, { "SEADRA", 10 }, { "POLIWHIRL", 15 },
          { "STARYU", 15 }, { "SHELLDER", 15 }, { "SLOWPOKE", 8 }, { "DRATINI", 5 },
          { "SQUIRTLE", 1 }, { "VAPOREON", 1 } } },
      { badges = 6, levels = { 32, 40 }, species = {
          { "SEAKING", 15 }, { "KINGLER", 15 }, { "SEADRA", 15 }, { "STARMIE", 10 },
          { "CLOYSTER", 10 }, { "POLIWHIRL", 9 }, { "GYARADOS", 9 }, { "LAPRAS", 5 },
          { "DRATINI", 5 }, { "DRAGONAIR", 5 }, { "SQUIRTLE", 1 }, { "VAPOREON", 1 } } },
    },
    points = {
      MAGIKARP = 10, POLIWAG = 25, GOLDEEN = 25, TENTACOOL = 25, HORSEA = 30,
      KRABBY = 30, PSYDUCK = 35, SLOWPOKE = 40, SHELLDER = 40, STARYU = 40,
      POLIWHIRL = 50, SEAKING = 55, KINGLER = 60, SEADRA = 65, STARMIE = 75,
      CLOYSTER = 75, GYARADOS = 90, DRATINI = 90, LAPRAS = 100, DRAGONAIR = 100,
      SQUIRTLE = 110, VAPOREON = 120,
    },
    rivals = { "FISHERMAN NED", "FISHERMAN RALPH", "SWIMMER LUIS",
               "SAILOR DUNCAN", "FISHERMAN WADE" },
    prizes = { first = { "WATER_STONE" } },
  },

  -- THE ROCK CONTEST, Wednesdays, in MT. MOON's caves.
  {
    id = "rock_cave",
    name = "ROCK CONTEST",
    weekdays = { 4 },
    maps = { "MT_MOON_1F", "MT_MOON_B1F", "MT_MOON_B2F" },
    mapName = "MT. MOON",
    signUpAt = "POKéMON CENTER by MT. MOON",
    intro = "Catch the best cave POKéMON you can in MT. MOON",
    report = "Head into MT. MOON for cave POKéMON.",
    officer = centerOfficer("ROUTE_4_POKEMON_CENTER_1F"),
    crowd = { count = 2,
              sprites = { "SPRITE_HIKER", "SPRITE_SUPER_NERD" },
              lines = { "Rock POKéMON love it down here!",
                        "I swear I saw a CLEFAIRY dancing back there.",
                        "Watch your step. ZUBAT everywhere!",
                        "An ONIX would win this for sure.",
                        "I've climbed every mountain in Kanto.",
                        "GEODUDE make great pillows. Don't ask.",
                        "It's so dark, I keep bumping into rocks.",
                        "I'm looking for MOON STONEs too, shh.",
                        "PARAS grow mushrooms on their backs!",
                        "My legs are tired, but I'm not giving up.",
                        "A MACHOP just flexed at me!",
                        "Caves echo when you shout. HELLO!" } },
    tiers = {
      { badges = 0, levels = { 6, 10 }, species = {
          { "ZUBAT", 30 }, { "GEODUDE", 30 }, { "PARAS", 15 }, { "SANDSHREW", 10 },
          { "CLEFAIRY", 10 }, { "ONIX", 5 } } },
      { badges = 2, levels = { 12, 18 }, species = {
          { "GEODUDE", 20 }, { "ZUBAT", 15 }, { "CLEFAIRY", 15 }, { "SANDSHREW", 15 },
          { "ONIX", 15 }, { "MACHOP", 10 }, { "CUBONE", 10 } } },
      { badges = 4, levels = { 22, 30 }, species = {
          { "GRAVELER", 20 }, { "GOLBAT", 15 }, { "ONIX", 15 }, { "SANDSLASH", 15 },
          { "MACHOKE", 10 }, { "MAROWAK", 10 }, { "CLEFAIRY", 10 }, { "RHYHORN", 5 } } },
      { badges = 6, levels = { 32, 40 }, species = {
          { "GRAVELER", 20 }, { "GOLBAT", 15 }, { "ONIX", 15 }, { "MACHOKE", 15 },
          { "MAROWAK", 10 }, { "SANDSLASH", 10 }, { "RHYHORN", 10 }, { "CLEFABLE", 5 } } },
    },
    points = {
      ZUBAT = 15, GEODUDE = 20, PARAS = 20, SANDSHREW = 30, MACHOP = 35,
      CUBONE = 35, GOLBAT = 45, CLEFAIRY = 50, ONIX = 50, GRAVELER = 55,
      SANDSLASH = 55, MACHOKE = 60, MAROWAK = 65, RHYHORN = 70, CLEFABLE = 90,
    },
    rivals = { "HIKER MARCOS", "HIKER LENNY", "SUPER NERD JOVAN",
               "BLACKBELT KOICHI", "LASS IRIS" },
    prizes = { first = { "MOON_STONE" } },
  },

  -- THE PLANT CONTEST, Fridays, in the grass north of CERULEAN CITY.
  {
    id = "plant",
    name = "PLANT CONTEST",
    weekdays = { 6 },
    maps = { "ROUTE_24", "ROUTE_25" },
    mapName = "ROUTES 24 and 25",
    signUpAt = "CERULEAN CITY POKéMON CENTER",
    intro = "Catch the best plant POKéMON you can on ROUTES 24 and 25",
    report = "Catch plant POKéMON north of CERULEAN CITY.",
    officer = centerOfficer("CERULEAN_CITY_POKEMON_CENTER_1F"),
    crowd = { count = 3,
              sprites = { "SPRITE_GIRL", "SPRITE_COOLTRAINER_F", "SPRITE_BEAUTY" },
              lines = { "ODDISH only come out if you're quiet.",
                        "I'm hoping for a TANGELA today!",
                        "The grass up here smells so nice.",
                        "EXEGGCUTE always come in groups, you know.",
                        "BELLSPROUT sway when they're happy.",
                        "I brought a picnic. Want a sandwich?",
                        "Someone saw a BULBASAUR here once!",
                        "GLOOM smell funny, but I love them.",
                        "The sun's out. Plant POKéMON love that.",
                        "I'm going to win that LEAF STONE.",
                        "Careful, the bridge is busy today.",
                        "I named my ODDISH after my grandma." } },
    tiers = {
      { badges = 0, levels = { 6, 10 }, species = {
          { "ODDISH", 35 }, { "BELLSPROUT", 35 }, { "PARAS", 19 },
          { "EXEGGCUTE", 5 }, { "TANGELA", 5 }, { "BULBASAUR", 1 } } },
      { badges = 2, levels = { 12, 18 }, species = {
          { "ODDISH", 25 }, { "BELLSPROUT", 25 }, { "PARAS", 14 }, { "GLOOM", 10 },
          { "WEEPINBELL", 10 }, { "EXEGGCUTE", 10 }, { "TANGELA", 5 }, { "BULBASAUR", 1 } } },
      { badges = 4, levels = { 22, 30 }, species = {
          { "GLOOM", 22 }, { "WEEPINBELL", 22 }, { "EXEGGCUTE", 20 }, { "PARASECT", 17 },
          { "TANGELA", 18 }, { "BULBASAUR", 1 } } },
      { badges = 6, levels = { 32, 40 }, species = {
          { "GLOOM", 20 }, { "WEEPINBELL", 20 }, { "PARASECT", 17 }, { "EXEGGCUTE", 16 },
          { "TANGELA", 16 }, { "VILEPLUME", 5 }, { "VICTREEBEL", 5 }, { "BULBASAUR", 1 } } },
    },
    points = {
      ODDISH = 25, BELLSPROUT = 25, PARAS = 25, GLOOM = 50, WEEPINBELL = 50,
      PARASECT = 55, EXEGGCUTE = 60, TANGELA = 70, BULBASAUR = 110,
      VILEPLUME = 100, VICTREEBEL = 100,
    },
    rivals = { "LASS HALEY", "JR.TRAINER CINDY", "BEAUTY BRIDGET",
               "BUG CATCHER COLTON", "LASS KELSEY" },
    prizes = { first = { "LEAF_STONE" } },
  },

  -- THE FIRE CONTEST, Thursdays, in the grass either side of SAFFRON CITY,
  -- where GROWLITHE and VULPIX live.
  {
    id = "fire",
    name = "FIRE CONTEST",
    weekdays = { 5 },
    maps = { "ROUTE_7", "ROUTE_8" },
    mapName = "ROUTES 7 and 8",
    signUpAt = "CELADON CITY POKéMON CENTER",
    intro = "Catch the best fire POKéMON you can on ROUTES 7 and 8",
    report = "Find fire POKéMON either side of SAFFRON CITY.",
    officer = centerOfficer("CELADON_CITY_POKEMON_CENTER_1F"),
    crowd = { count = 3,
              sprites = { "SPRITE_COOLTRAINER_M", "SPRITE_BIKER", "SPRITE_COOLTRAINER_F" },
              lines = { "It's getting hot out here!",
                        "GROWLITHE are so loyal. I want one!",
                        "VULPIX tails are like little flames.",
                        "I heard someone saw a CHARMANDER!",
                        "A FLAREON? Here? You're dreaming.",
                        "PONYTA run faster than my bike.",
                        "I packed BURN HEALs, just in case.",
                        "MAGMAR give off so much heat!",
                        "That FIRE STONE prize is mine.",
                        "My shoes are smoking. Is that bad?",
                        "ARCANINE are said to run like the wind.",
                        "Stay hydrated, everyone!" } },
    tiers = {
      { badges = 0, levels = { 8, 12 }, species = {
          { "GROWLITHE", 33 }, { "VULPIX", 33 }, { "PONYTA", 33 }, { "CHARMANDER", 1 } } },
      { badges = 2, levels = { 15, 22 }, species = {
          { "GROWLITHE", 28 }, { "VULPIX", 28 }, { "PONYTA", 28 }, { "MAGMAR", 14 },
          { "CHARMANDER", 1 }, { "FLAREON", 1 } } },
      { badges = 4, levels = { 24, 32 }, species = {
          { "GROWLITHE", 20 }, { "VULPIX", 20 }, { "PONYTA", 18 }, { "RAPIDASH", 15 },
          { "MAGMAR", 20 }, { "CHARMELEON", 5 }, { "CHARMANDER", 1 }, { "FLAREON", 1 } } },
      { badges = 6, levels = { 34, 42 }, species = {
          { "RAPIDASH", 25 }, { "MAGMAR", 25 }, { "GROWLITHE", 15 }, { "VULPIX", 15 },
          { "NINETALES", 8 }, { "ARCANINE", 8 }, { "CHARMELEON", 2 }, { "CHARMANDER", 1 },
          { "FLAREON", 1 } } },
    },
    points = {
      GROWLITHE = 35, VULPIX = 35, PONYTA = 35, RAPIDASH = 65, MAGMAR = 70,
      NINETALES = 85, ARCANINE = 90, CHARMANDER = 110, CHARMELEON = 115,
      FLAREON = 120,
    },
    rivals = { "BURGLAR DUSTY", "BURGLAR SIMON", "COOLTRAINER KEVIN",
               "BIKER LUKAS", "COOLTRAINER MEG" },
    prizes = { first = { "FIRE_STONE" } },
  },

  -- THE ELECTRIC CONTEST, Sundays, in the POWER PLANT.  You need SURF to
  -- get there, so it's a late-game contest.
  {
    id = "electric",
    name = "ELECTRIC CONTEST",
    weekdays = { 1 },
    maps = { "POWER_PLANT" },
    mapName = "the POWER PLANT",
    signUpAt = "POKéMON CENTER on ROUTE 10",
    intro = "Catch the best electric POKéMON you can in the POWER PLANT",
    report = "Surf to the POWER PLANT for electric POKéMON.",
    officer = centerOfficer("ROUTE_10_POKEMON_CENTER_1F"),
    crowd = { count = 3,
              sprites = { "SPRITE_SCIENTIST", "SPRITE_ROCKER", "SPRITE_SUPER_NERD" },
              lines = { "My hair's standing on end in here!",
                        "VOLTORB look just like POKé BALLs. Careful!",
                        "I'm charged up and ready to win!",
                        "An ELECTABUZZ would be shocking!",
                        "This place hums. Can you hear it?",
                        "MAGNEMITE keep sticking to my bike.",
                        "I heard a JOLTEON lives here somewhere.",
                        "Don't touch the machines!",
                        "PIKACHU are cuter than any of these.",
                        "I came here to study static. Science!",
                        "The lights keep flickering. Spooky.",
                        "ELECTRODE explode if you look at them wrong." } },
    tiers = {
      { badges = 0, levels = { 10, 15 }, species = {
          { "PIKACHU", 30 }, { "MAGNEMITE", 30 }, { "VOLTORB", 30 },
          { "MAGNETON", 5 }, { "ELECTABUZZ", 5 } } },
      { badges = 2, levels = { 15, 22 }, species = {
          { "PIKACHU", 25 }, { "MAGNEMITE", 25 }, { "VOLTORB", 25 },
          { "MAGNETON", 10 }, { "ELECTABUZZ", 9 }, { "ELECTRODE", 5 }, { "JOLTEON", 1 } } },
      { badges = 4, levels = { 25, 32 }, species = {
          { "PIKACHU", 20 }, { "MAGNEMITE", 20 }, { "VOLTORB", 20 }, { "MAGNETON", 15 },
          { "ELECTRODE", 10 }, { "ELECTABUZZ", 9 }, { "RAICHU", 5 }, { "JOLTEON", 1 } } },
      { badges = 6, levels = { 33, 42 }, species = {
          { "MAGNETON", 20 }, { "ELECTRODE", 20 }, { "ELECTABUZZ", 18 }, { "PIKACHU", 15 },
          { "RAICHU", 11 }, { "MAGNEMITE", 10 }, { "VOLTORB", 5 }, { "JOLTEON", 1 } } },
    },
    points = {
      MAGNEMITE = 30, VOLTORB = 30, PIKACHU = 35, MAGNETON = 60, ELECTRODE = 60,
      ELECTABUZZ = 80, RAICHU = 80, JOLTEON = 120,
    },
    rivals = { "ROCKER LUCA", "ENGINEER BAILY", "SCIENTIST TAYLOR",
               "JUGGLER DALTON", "SUPER NERD ERIC" },
    prizes = { first = { "THUNDER_STONE" } },
  },
}

-- ======================================================== SEVII ISLANDS
-- These open once you're Champion (unlockBadges = 9).

local function sevii(c)
  c.unlockBadges = 9
  return c
end

local SEVII = {
  -- THE GHOST CONTEST, Sundays, in FIVE ISLAND's LOST CAVE.
  sevii {
    id = "ghost",
    name = "GHOST CONTEST",
    weekdays = { 1 },
    maps = { "FIVE_ISLAND_LOST_CAVE_ENTRANCE",
             "FIVE_ISLAND_LOST_CAVE_ROOM1", "FIVE_ISLAND_LOST_CAVE_ROOM2",
             "FIVE_ISLAND_LOST_CAVE_ROOM3", "FIVE_ISLAND_LOST_CAVE_ROOM4",
             "FIVE_ISLAND_LOST_CAVE_ROOM5", "FIVE_ISLAND_LOST_CAVE_ROOM6",
             "FIVE_ISLAND_LOST_CAVE_ROOM7", "FIVE_ISLAND_LOST_CAVE_ROOM8",
             "FIVE_ISLAND_LOST_CAVE_ROOM9", "FIVE_ISLAND_LOST_CAVE_ROOM10",
             "FIVE_ISLAND_LOST_CAVE_ROOM11", "FIVE_ISLAND_LOST_CAVE_ROOM12",
             "FIVE_ISLAND_LOST_CAVE_ROOM13", "FIVE_ISLAND_LOST_CAVE_ROOM14" },
    mapName = "the LOST CAVE",
    signUpAt = "FIVE ISLAND POKéMON CENTER",
    intro = "Catch the best ghost POKéMON you can in the LOST CAVE",
    report = "Something stirs in FIVE ISLAND's LOST CAVE.",
    officer = centerOfficer("FIVE_ISLAND_POKEMON_CENTER_1F"),
    crowd = { count = 2,
              sprites = { "SPRITE_CHANNELER", "SPRITE_SUPER_NERD" },
              lines = { "Every room looks the same in here...",
                        "Did something just laugh at me?",
                        "GASTLY drift right through the walls.",
                        "MISDREAVUS cry at night. I'm not scared.",
                        "I came in an hour ago. I think.",
                        "A HAUNTER licked me! I can't stop shaking!",
                        "Someone got lost in here once, they say.",
                        "SHUPPET feed on bad feelings. Cheer up!",
                        "My flashlight keeps flickering.",
                        "Which way was the exit again?",
                        "DUSKULL can see in the dark. I can't.",
                        "A GENGAR? Down here? Please, no." } },
    tiers = {
      { badges = 0, levels = { 38, 46 }, species = {
          { "GASTLY", 25 }, { "HAUNTER", 25 }, { "MISDREAVUS", 18 }, { "SHUPPET", 10 },
          { "DUSKULL", 10 }, { "GOLBAT", 6 }, { "SABLEYE", 3 }, { "GENGAR", 2 },
          { "ESPEON", 1 } } },
    },
    points = {
      GOLBAT = 40, GASTLY = 40, SHUPPET = 60, DUSKULL = 60, HAUNTER = 70,
      MISDREAVUS = 80, SABLEYE = 95, GENGAR = 115, ESPEON = 120,
    },
    rivals = { "CHANNELER AMANDA", "PSYCHIC JACLYN", "HIKER ISAIAH",
               "PAINTER DAISY", "COOLTRAINER MARIO" },
    prizes = { first = { "SPELL_TAG" } },
  },

  -- THE SEVII DERBY, Mondays, in the waters around FIVE ISLAND.
  sevii {
    id = "fishing_sevii",
    name = "SEVII DERBY",
    weekdays = { 2 },
    maps = { "FIVE_ISLAND", "FIVE_ISLAND_WATER_LABYRINTH", "FIVE_ISLAND_RESORT_GORGEOUS" },
    mapName = "FIVE ISLAND",
    signUpAt = "FIVE ISLAND POKéMON CENTER",
    intro = "Fish up the best water POKéMON you can around FIVE ISLAND",
    report = "Bring a rod to FIVE ISLAND.",
    method = "fishing",
    requires = { items = { "OLD_ROD", "GOOD_ROD", "SUPER_ROD" },
                 text = "You'll need a FISHING ROD to enter. Come back when you have one!" },
    officer = centerOfficer("FIVE_ISLAND_POKEMON_CENTER_1F"),
    crowd = { count = 3, place = "shore",
              sprites = { "SPRITE_FISHER", "SPRITE_FISHER", "SPRITE_FISHING_GURU" },
              lines = { "The water's so clear out here!",
                        "QWILFISH puff up when they're scared.",
                        "I hooked a CORSOLA! Wait, it's coral.",
                        "The RESORT folks don't like my bait.",
                        "Islands, sea air and a good rod. Perfect.",
                        "MANTINE glide right past the boats.",
                        "Another MAGIKARP. Even out here!",
                        "REMORAID shot water at me. Rude.",
                        "The labyrinth's full of hidden spots.",
                        "I came all the way from VERMILION for this.",
                        "CHINCHOU glow at night. So pretty.",
                        "Patience. The sea gives what it gives." } },
    tiers = {
      { badges = 0, levels = { 36, 44 }, species = {
          { "TENTACRUEL", 14 }, { "QWILFISH", 14 }, { "REMORAID", 12 }, { "CHINCHOU", 12 },
          { "CORSOLA", 10 }, { "MANTINE", 8 }, { "OCTILLERY", 8 }, { "LANTURN", 7 },
          { "GYARADOS", 8 }, { "WAILMER", 5 }, { "TOTODILE", 1 }, { "VAPOREON", 1 } } },
    },
    points = {
      REMORAID = 45, CHINCHOU = 45, TENTACRUEL = 55, QWILFISH = 55, CORSOLA = 60,
      WAILMER = 65, OCTILLERY = 70, MANTINE = 75, LANTURN = 75, GYARADOS = 90,
      TOTODILE = 110, VAPOREON = 120,
    },
    rivals = { "FISHERMAN TOMMY", "SWIMMER ABIGAIL", "SAILOR JARED",
               "FISHERMAN CLAUDE", "TUBER AMIRA" },
    prizes = { first = { "MYSTIC_WATER", "WATER_STONE" } },
  },

  -- THE SEVII BUG CONTEST, Tuesdays, in SIX ISLAND's PATTERN BUSH.
  sevii {
    id = "bug_sevii",
    name = "SEVII BUG CONTEST",
    weekdays = { 3 },
    maps = { "SIX_ISLAND_PATTERN_BUSH" },
    mapName = "PATTERN BUSH",
    signUpAt = "SIX ISLAND POKéMON CENTER",
    intro = "Catch the best bug you can in PATTERN BUSH",
    report = "The bugs are out in SIX ISLAND's PATTERN BUSH.",
    officer = centerOfficer("SIX_ISLAND_POKEMON_CENTER_1F"),
    crowd = { count = 4,
              sprites = { "SPRITE_BUG_CATCHER", "SPRITE_LASS", "SPRITE_BUG_CATCHER", "SPRITE_CAMPER" },
              lines = { "HERACROSS love the sap on these trees!",
                        "The bushes make a pattern from above.",
                        "LEDYBA dance in the sunlight.",
                        "SPINARAK webs are all over the place.",
                        "I saw a SCIZOR! Or a red rock.",
                        "The grass is so tall here!",
                        "Bugs from Johto live here, you know.",
                        "My net's got a hole in it. Again.",
                        "PINECO hang from the branches. Careful!",
                        "This is better than VIRIDIAN FOREST.",
                        "YANMA zoom by too fast to see.",
                        "A SHUCKLE? I'd frame it." } },
    tiers = {
      { badges = 0, levels = { 36, 44 }, species = {
          { "LEDIAN", 14 }, { "ARIADOS", 14 }, { "BEEDRILL", 10 }, { "BUTTERFREE", 10 },
          { "PINECO", 10 }, { "YANMA", 10 }, { "HERACROSS", 10 }, { "FORRETRESS", 6 },
          { "SCYTHER", 6 }, { "PINSIR", 5 }, { "SHUCKLE", 3 }, { "SCIZOR", 2 } } },
    },
    points = {
      PINECO = 40, BUTTERFREE = 45, BEEDRILL = 45, LEDIAN = 50, ARIADOS = 50,
      YANMA = 70, FORRETRESS = 70, SCYTHER = 80, PINSIR = 80, HERACROSS = 85,
      SHUCKLE = 100, SCIZOR = 120,
    },
    rivals = { "BUG CATCHER GARRET", "BUG CATCHER JONAH", "LASS MIRIAM",
               "CAMPER TANNER", "BUG CATCHER VANCE" },
    prizes = { first = { "SILVER_POWDER", "SUN_STONE" } },
  },

  -- THE ICE CONTEST, Wednesdays, in FOUR ISLAND's ICEFALL CAVE.
  sevii {
    id = "ice",
    name = "ICE CONTEST",
    weekdays = { 4 },
    maps = { "FOUR_ISLAND_ICEFALL_CAVE_ENTRANCE", "FOUR_ISLAND_ICEFALL_CAVE_1F",
             "FOUR_ISLAND_ICEFALL_CAVE_B1F", "FOUR_ISLAND_ICEFALL_CAVE_BACK" },
    mapName = "ICEFALL CAVE",
    signUpAt = "FOUR ISLAND POKéMON CENTER",
    intro = "Catch the best ice POKéMON you can in ICEFALL CAVE",
    report = "Wrap up warm for FOUR ISLAND's ICEFALL CAVE.",
    officer = centerOfficer("FOUR_ISLAND_POKEMON_CENTER_1F"),
    crowd = { count = 3,
              sprites = { "SPRITE_COOLTRAINER_M", "SPRITE_COOLTRAINER_F", "SPRITE_HIKER" },
              lines = { "I can't feel my toes!",
                        "SWINUB sniff out mushrooms under the ice.",
                        "Careful on the ice. I slid into a wall.",
                        "LORELEI grew up on this island, you know.",
                        "SNEASEL are sneaky. One took my glove!",
                        "JYNX dance in the cold. Weird, right?",
                        "My breath is freezing in the air.",
                        "They say a LAPRAS swims in the back.",
                        "Hot cocoa after this. Definitely.",
                        "SNORUNT stare at you without blinking.",
                        "Slide, stop, slide, stop. I'm dizzy.",
                        "SEEL are so happy in the cold!" } },
    tiers = {
      { badges = 0, levels = { 36, 44 }, species = {
          { "SWINUB", 16 }, { "PILOSWINE", 14 }, { "SNEASEL", 14 }, { "SEEL", 10 },
          { "DEWGONG", 10 }, { "JYNX", 10 }, { "DELIBIRD", 10 }, { "SNORUNT", 6 },
          { "SPHEAL", 5 }, { "LAPRAS", 3 }, { "GLALIE", 2 } } },
    },
    points = {
      SWINUB = 30, SEEL = 40, DELIBIRD = 55, SNORUNT = 60, SPHEAL = 60,
      PILOSWINE = 65, JYNX = 70, SNEASEL = 75, DEWGONG = 75, GLALIE = 100,
      LAPRAS = 110,
    },
    rivals = { "SKIER RAELYNN", "COOLTRAINER NICOLE", "HIKER HERBERT",
               "SKIER CLARISSA", "BOARDER JEREMIAH" },
    prizes = { first = { "NEVER_MELT_ICE" } },
  },

  -- THE BERRY CONTEST, Thursdays, in THREE ISLAND's BERRY FOREST.
  sevii {
    id = "berry",
    name = "BERRY CONTEST",
    weekdays = { 5 },
    maps = { "THREE_ISLAND_BERRY_FOREST", "THREE_ISLAND_BOND_BRIDGE" },
    mapName = "the BERRY FOREST",
    signUpAt = "THREE ISLAND POKéMON CENTER",
    intro = "Catch the best POKéMON you can in the BERRY FOREST and on BOND BRIDGE",
    report = "Hungry POKéMON are gathering in THREE ISLAND's BERRY FOREST.",
    officer = centerOfficer("THREE_ISLAND_POKEMON_CENTER_1F"),
    crowd = { count = 3,
              sprites = { "SPRITE_LASS", "SPRITE_YOUNGSTER", "SPRITE_GENTLEMAN" },
              lines = { "Everything here smells like berries!",
                        "SENTRET stand on their tails to look around.",
                        "AIPOM stole my lunch. Again.",
                        "TEDDIURSA lick honey off their paws.",
                        "This forest is full of hungry POKéMON.",
                        "Don't eat the berries. They're for them.",
                        "HOPPIP float in off the bridge.",
                        "I heard a CHIKORITA was seen here!",
                        "SNUBBULL look tough but they're sweet.",
                        "A SNORLAX would clear this forest out.",
                        "The bridge is so windy today.",
                        "Shh. Something's rustling in the bushes." } },
    tiers = {
      { badges = 0, levels = { 36, 44 }, species = {
          { "FURRET", 14 }, { "AIPOM", 12 }, { "TEDDIURSA", 12 }, { "SNUBBULL", 10 },
          { "SKIPLOOM", 10 }, { "SUNFLORA", 8 }, { "URSARING", 8 }, { "GRANBULL", 8 },
          { "SLAKOTH", 7 }, { "MILTANK", 6 }, { "SNORLAX", 2 }, { "CHIKORITA", 1 },
          { "BAYLEEF", 1 }, { "UMBREON", 1 } } },
    },
    points = {
      AIPOM = 40, TEDDIURSA = 40, SNUBBULL = 40, FURRET = 45, SKIPLOOM = 45,
      SLAKOTH = 60, SUNFLORA = 70, GRANBULL = 70, MILTANK = 75, URSARING = 85,
      SNORLAX = 110, CHIKORITA = 110, BAYLEEF = 115, UMBREON = 120,
    },
    rivals = { "PICNICKER ALMA", "CAMPER SHANE", "LADY JACKI",
               "AROMA LADY NIKKI", "YOUNGSTER DESTIN" },
    prizes = { first = { "MIRACLE_SEED", "LEAF_STONE" } },
  },

  -- THE FIGHTING CONTEST, Fridays, in SEVEN ISLAND's SEVAULT CANYON.
  sevii {
    id = "fighting",
    name = "FIGHTING CONTEST",
    weekdays = { 6 },
    maps = { "SEVEN_ISLAND_SEVAULT_CANYON_ENTRANCE", "SEVEN_ISLAND_SEVAULT_CANYON" },
    mapName = "SEVAULT CANYON",
    signUpAt = "SEVEN ISLAND POKéMON CENTER",
    intro = "Catch the best fighting POKéMON you can in SEVAULT CANYON",
    report = "Fighters are training in SEVEN ISLAND's SEVAULT CANYON.",
    officer = centerOfficer("SEVEN_ISLAND_POKEMON_CENTER_1F"),
    crowd = { count = 3,
              sprites = { "SPRITE_BLACK_BELT", "SPRITE_BLACK_BELT", "SPRITE_HIKER" },
              lines = { "Hi-yah! Sorry, warming up.",
                        "MACHOKE carry boulders up the canyon.",
                        "I trained here for ten years.",
                        "TYROGUE can grow up three different ways!",
                        "Watch the ledges. It's a long way down.",
                        "HERACROSS are bugs AND fighters. Cool!",
                        "MAKUHITA slap the rocks to get stronger.",
                        "A HITMONTOP spun right past me!",
                        "My legs are jelly from all these slopes.",
                        "Breathe in, breathe out. Focus.",
                        "PRIMEAPE get angry if you look at them.",
                        "The view from the top is worth it." } },
    tiers = {
      { badges = 0, levels = { 38, 46 }, species = {
          { "MACHOKE", 16 }, { "PRIMEAPE", 14 }, { "MAKUHITA", 12 }, { "MEDITITE", 10 },
          { "TYROGUE", 10 }, { "HERACROSS", 8 }, { "POLIWRATH", 6 }, { "HARIYAMA", 6 },
          { "HITMONLEE", 5 }, { "HITMONCHAN", 5 }, { "HITMONTOP", 4 }, { "MACHAMP", 2 },
          { "BRELOOM", 1 }, { "BLAZIKEN", 1 } } },
    },
    points = {
      MAKUHITA = 45, MACHOKE = 50, MEDITITE = 50, PRIMEAPE = 55, TYROGUE = 60,
      POLIWRATH = 80, HARIYAMA = 80, HERACROSS = 85, HITMONLEE = 90,
      HITMONCHAN = 90, HITMONTOP = 95, MACHAMP = 110, BRELOOM = 110, BLAZIKEN = 125,
    },
    rivals = { "BLACK BELT KIYO", "BATTLE GIRL MIKI", "HIKER TRENT",
               "BLACK BELT AARON", "CRUSH KIN RON & MYA" },
    prizes = { first = { "BLACK_BELT" } },
  },

  -- THE KINDLE CONTEST, Saturdays, on ONE ISLAND's KINDLE ROAD.
  sevii {
    id = "kindle",
    name = "KINDLE CONTEST",
    weekdays = { 7 },
    maps = { "ONE_ISLAND_KINDLE_ROAD", "MT_EMBER_EXTERIOR" },
    mapName = "KINDLE ROAD",
    signUpAt = "ONE ISLAND POKéMON CENTER",
    intro = "Catch the best fire POKéMON you can on KINDLE ROAD and MT. EMBER",
    report = "Fire POKéMON are out on ONE ISLAND's KINDLE ROAD.",
    -- ONE ISLAND's CENTER has its own layout: open floor by the right-hand
    -- tables, facing the counter
    officer = { map = "ONE_ISLAND_POKEMON_CENTER_1F", x = 11, y = 5,
                sprite = "SPRITE_GUARD", facing = "LEFT" },
    crowd = { count = 3,
              sprites = { "SPRITE_HIKER", "SPRITE_COOLTRAINER_M", "SPRITE_BEAUTY" },
              lines = { "It's getting hot out here!",
                        "MT. EMBER is still a little active, they say.",
                        "SLUGMA leave burn marks on the path.",
                        "I heard someone saw a CYNDAQUIL!",
                        "PONYTA race along the beach here.",
                        "MAGCARGO are hotter than the sun, they say!",
                        "The hot springs are just up the road.",
                        "My shoes are smoking. Is that bad?",
                        "TORKOAL puff smoke out of their shells.",
                        "That FIRE STONE prize is mine.",
                        "Stay hydrated, everyone!",
                        "HOUNDOUR howl from up on the mountain." } },
    tiers = {
      { badges = 0, levels = { 38, 46 }, species = {
          { "SLUGMA", 14 }, { "MAGCARGO", 12 }, { "PONYTA", 12 }, { "RAPIDASH", 10 },
          { "HOUNDOUR", 10 }, { "HOUNDOOM", 8 }, { "MAGMAR", 8 }, { "TORKOAL", 8 },
          { "NUMEL", 7 }, { "CAMERUPT", 5 }, { "QUILAVA", 2 }, { "CYNDAQUIL", 2 },
          { "FLAREON", 1 }, { "TORCHIC", 1 } } },
    },
    points = {
      SLUGMA = 30, NUMEL = 35, PONYTA = 35, HOUNDOUR = 50, MAGCARGO = 65,
      RAPIDASH = 65, CAMERUPT = 70, MAGMAR = 70, TORKOAL = 75, HOUNDOOM = 85,
      CYNDAQUIL = 110, TORCHIC = 110, QUILAVA = 115, FLAREON = 120,
    },
    rivals = { "HIKER EARL", "COOLTRAINER KAYLA", "FIREBREATHER WALT",
               "CRUSH GIRL TANYA", "SWIMMER MARIA" },
    prizes = { first = { "CHARCOAL", "FIRE_STONE" } },
  },
}

for _, c in ipairs(SEVII) do contests[#contests + 1] = c end

return { swarms = swarms, contests = contests, contestDefaults = shared,
         npcGraphics = npcGraphics }
