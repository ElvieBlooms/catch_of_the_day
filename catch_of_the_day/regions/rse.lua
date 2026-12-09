-- Hoenn events for Ruby, Sapphire and Emerald: swarms and hunts.
--
-- Hoenn already has POKéMON CONTESTS (the CONTEST HALLs), so here the
-- catching events are HUNTs (word = "hunt"), apart from the FISHING DERBY.
--
-- Fields are the same as regions/kanto.lua.  Map ids are written the way the
-- game's map names read (ROUTE110, MAUVILLE_CITY_POKEMON_CENTER_1F); the
-- engine adds its own prefix (EM_, RU_, SA_) and lib/mapkey.lua matches them
-- up.  Every id here exists in Ruby and Sapphire as well as Emerald.
--
-- Progress is the eight badges, then becoming Champion as a ninth step
-- (FLAG_SYS_GAME_CLEAR).  Three hunts open once you're Champion.
--
-- The games' own mass outbreaks (the TV news: SEEDOT, NUZLEAF and SKITTY on
-- ROUTES 102, 114, 116, 117 and 120) are left alone: no swarm here uses those
-- routes.  The SAFARI ZONE is never touched.

local swarms = {
  { map = "ROUTE101",       species = "RALTS",      levels = { 3, 5 },   badges = 0, weight = 0.5 },
  { map = "ROUTE103",       species = "SURSKIT",    levels = { 4, 6 },   badges = 0 },
  { map = "ROUTE104",       species = "SHROOMISH",  levels = { 5, 7 },   badges = 0 },
  { map = "ROUTE115",       species = "AZURILL",    levels = { 8, 10 },  badges = 1 },
  { map = "ROUTE106",       species = "LUVDISC",    levels = { 10, 14 }, badges = 1,
    terrain = "water" },
  { map = "GRANITE_CAVE_1F", species = "MAWILE",    levels = { 10, 13 }, badges = 2,
    mapName = "GRANITE CAVE" },
  { map = "ROUTE110",       species = "ROSELIA",    levels = { 14, 17 }, badges = 3 },
  { map = "ROUTE112",       species = "SPOINK",     levels = { 15, 18 }, badges = 3 },
  { map = "ROUTE113",       species = "LUNATONE",   levels = { 18, 21 }, badges = 4, weight = 0.5 },
  { map = "ROUTE111",       species = "ZANGOOSE",   levels = { 20, 23 }, badges = 4 },
  { map = "ROUTE118",       species = "SEVIPER",    levels = { 22, 25 }, badges = 5 },
  { map = "ROUTE119",       species = "CASTFORM",   levels = { 25, 28 }, badges = 6, weight = 0.5 },
  { map = "ROUTE121",       species = "MEDITITE",   levels = { 25, 28 }, badges = 6 },
  { map = "ROUTE123",       species = "GRUMPIG",    levels = { 28, 31 }, badges = 7 },
  { map = "ROUTE128",       species = "RELICANTH",  levels = { 30, 34 }, badges = 8, weight = 0.3,
    terrain = "water" },
  -- once you're Champion: POKéMON from other regions
  { map = "ROUTE104",       species = "EEVEE",      levels = { 35, 38 }, badges = 9, weight = 0.5 },
  { map = "ROUTE113",       species = "LARVITAR",   levels = { 38, 41 }, badges = 9, weight = 0.5 },
  { map = "ROUTE132",       species = "DRATINI",    levels = { 35, 40 }, badges = 9, weight = 0.5,
    terrain = "water" },
  { map = "ROUTE126",       species = "LAPRAS",     levels = { 38, 42 }, badges = 9, weight = 0.3,
    terrain = "water" },
  { map = "ROUTE115",       species = "SNORLAX",    levels = { 38, 42 }, badges = 9, weight = 0.3 },
}

-- HUNTS.  One every day of the week, and three more once you're Champion.
-- Only one runs at a time, so on a two-hunt day the player picks one.
--
--   DAY         HUNT              VENUE                        AFTER THE ELITE FOUR
--   SUNDAY      BUG HUNT          PETALBURG WOODS              DRAGON HUNT  METEOR FALLS
--   MONDAY      FISHING DERBY     ROUTES 118 and 119 (rod)
--   TUESDAY     ROCK HUNT         GRANITE CAVE
--   WEDNESDAY   FIRE HUNT         ROUTE 112 and FIERY PATH     ICE HUNT     SHOAL CAVE
--   THURSDAY    GHOST HUNT        MT. PYRE
--   FRIDAY      ELECTRIC HUNT     ROUTE 110 and NEW MAUVILLE
--   SATURDAY    GROUND HUNT       ROUTE 111 desert             STEEL HUNT   VICTORY ROAD
--
-- Sign up with the hunt's host, a ROUTE REPORT reporter, in the nearest
-- POKéMON CENTER.  20 minutes, 20 SAFARI BALLs, and as on FireRed only
-- catches made with SAFARI BALLs are judged.  Rare catches (1 in 100): the
-- Kanto and Johto starters, EEVEE's evolutions, the fossils, FEEBAS and
-- others, where they fit.

-- Every Hoenn CENTER the hunts use shares one layout but LAVARIDGE's, and
-- the spot free in all of them (LAVARIDGE's too) is by the right-hand wall,
-- facing into the room.
local function centerHost(map)
  return { map = map, x = 13, y = 5, sprite = "SPRITE_REPORTER", facing = "LEFT" }
end

-- Sprite names in this file, as Hoenn object graphics ids.  Only ids that
-- are the same in Ruby, Sapphire and Emerald are used (pokeemerald and
-- pokeruby include/constants/event_objects.h).
local npcGraphics = {
  SPRITE_REPORTER = { 68, "SPRITE_TEACHER" },      -- REPORTER_F
  SPRITE_BUG_CATCHER = { 36, "SPRITE_YOUNGSTER" },
  SPRITE_LASS = { 47, "SPRITE_LASS" },
  SPRITE_YOUNGSTER = { 35, "SPRITE_YOUNGSTER" },
  SPRITE_CAMPER = { 31, "SPRITE_YOUNGSTER" },
  SPRITE_PICNICKER = { 32, "SPRITE_LASS" },
  SPRITE_FISHER = { 50, "SPRITE_FISHER" },
  SPRITE_HIKER = { 55, "SPRITE_POKEFAN_M" },
  SPRITE_HEX_MANIAC = { 40, "SPRITE_GRANNY" },
  SPRITE_PSYCHIC = { 37, "SPRITE_SUPER_NERD" },
  SPRITE_BLACK_BELT = { 44, "SPRITE_BLACK_BELT" },
  SPRITE_SCIENTIST = { 46, "SPRITE_SCIENTIST" },
  SPRITE_MANIAC = { 39, "SPRITE_SUPER_NERD" },
  SPRITE_BEAUTY = { 45, "SPRITE_BEAUTY" },
  SPRITE_GENTLEMAN = { 48, "SPRITE_GENTLEMAN" },
  SPRITE_SAILOR = { 49, "SPRITE_SAILOR" },
  SPRITE_BOY = { 9, "SPRITE_COOLTRAINER_M" },      -- BOY_2
  SPRITE_GIRL = { 10, "SPRITE_COOLTRAINER_F" },    -- GIRL_2
}

local RODS = { items = { "OLD_ROD", "GOOD_ROD", "SUPER_ROD" },
               text = "You'll need a FISHING ROD to enter. Come back when you have one!" }

local shared = {
  minutes = 20,
  word = "hunt",
  balls = { item = "SAFARI_BALL", count = 20 },
  ballRule = "count",
  progressFlags = {
    "FLAG_BADGE01_GET", "FLAG_BADGE02_GET", "FLAG_BADGE03_GET",
    "FLAG_BADGE04_GET", "FLAG_BADGE05_GET", "FLAG_BADGE06_GET",
    "FLAG_BADGE07_GET", "FLAG_BADGE08_GET", "FLAG_SYS_GAME_CLEAR",
  },
  prizes = {
    second = { item = "NUGGET", count = 1 },
    third = { item = "ULTRA_BALL", count = 3 },
    entry = { item = "SUPER_POTION", count = 2 },
  },
}

local contests = {
  -- THE BUG HUNT, Sundays, in PETALBURG WOODS.
  {
    id = "bug",
    name = "BUG HUNT",
    weekdays = { 1 },
    maps = { "PETALBURG_WOODS" },
    mapName = "PETALBURG WOODS",
    signUpAt = "PETALBURG CITY POKéMON CENTER",
    intro = "Catch the best bug you can in PETALBURG WOODS",
    report = "The bugs are out in PETALBURG WOODS.",
    officer = centerHost("PETALBURG_CITY_POKEMON_CENTER_1F"),
    crowd = { count = 4,
              sprites = { "SPRITE_BUG_CATCHER", "SPRITE_LASS", "SPRITE_BUG_CATCHER", "SPRITE_CAMPER" },
              lines = { "WURMPLE can grow two different ways!",
                        "SILCOON or CASCOON? I can never tell.",
                        "NINCADA dig under the trees here.",
                        "I heard a NINJASK is too fast to see.",
                        "BEAUTIFLY are the prettiest bugs ever.",
                        "SURSKIT skate on puddles after the rain.",
                        "These woods go on forever.",
                        "VOLBEAT light up at night. So cool!",
                        "A HERACROSS? In Hoenn? Maybe!",
                        "My net is bigger than me.",
                        "DUSTOX powder makes me sneeze.",
                        "Don't step on the SHROOMISH!" } },
    tiers = {
      { badges = 0, levels = { 4, 9 }, species = {
          { "WURMPLE", 25 }, { "SILCOON", 15 }, { "CASCOON", 15 }, { "NINCADA", 15 },
          { "SURSKIT", 12 }, { "VOLBEAT", 7 }, { "ILLUMISE", 7 }, { "SHEDINJA", 1 },
          { "BEAUTIFLY", 1 }, { "DUSTOX", 1 }, { "HERACROSS", 1 } } },
      { badges = 3, levels = { 14, 20 }, species = {
          { "SILCOON", 12 }, { "CASCOON", 12 }, { "NINCADA", 15 }, { "BEAUTIFLY", 12 },
          { "DUSTOX", 12 }, { "SURSKIT", 10 }, { "VOLBEAT", 8 }, { "ILLUMISE", 8 },
          { "MASQUERAIN", 5 }, { "NINJASK", 3 }, { "PINSIR", 1 }, { "SHEDINJA", 1 },
          { "HERACROSS", 1 } } },
      { badges = 6, levels = { 26, 32 }, species = {
          { "BEAUTIFLY", 15 }, { "DUSTOX", 15 }, { "MASQUERAIN", 15 }, { "NINJASK", 12 },
          { "VOLBEAT", 10 }, { "ILLUMISE", 10 }, { "PINSIR", 6 }, { "SCYTHER", 6 },
          { "HERACROSS", 6 }, { "SHEDINJA", 3 }, { "SCIZOR", 2 } } },
    },
    points = {
      WURMPLE = 15, SILCOON = 30, CASCOON = 30, NINCADA = 35, SURSKIT = 40,
      VOLBEAT = 45, ILLUMISE = 45, BEAUTIFLY = 55, DUSTOX = 55, MASQUERAIN = 65,
      NINJASK = 75, PINSIR = 80, SCYTHER = 80, HERACROSS = 85, SHEDINJA = 110,
      SCIZOR = 120,
    },
    rivals = { "BUG MANIAC BRENT", "BUG CATCHER LYLE", "LASS JANICE",
               "CAMPER LARRY", "BUG MANIAC JAMES" },
    prizes = { first = { "SILVER_POWDER", "MOON_STONE" } },
  },

  -- THE FISHING DERBY, Mondays, on ROUTES 118 and 119.
  {
    id = "fishing",
    name = "FISHING DERBY",
    weekdays = { 2 },
    maps = { "ROUTE118", "ROUTE119" },
    mapName = "ROUTES 118 and 119",
    signUpAt = "MAUVILLE CITY POKéMON CENTER",
    intro = "Fish up the best water POKéMON you can on ROUTES 118 and 119",
    report = "Bring a rod east of MAUVILLE CITY.",
    method = "fishing",
    requires = RODS,
    officer = centerHost("MAUVILLE_CITY_POKEMON_CENTER_1F"),
    crowd = { count = 4, place = "shore",
              sprites = { "SPRITE_FISHER", "SPRITE_FISHER", "SPRITE_SAILOR", "SPRITE_FISHER" },
              lines = { "They say FEEBAS hide in just a few spots.",
                        "CARVANHA bit through my line again!",
                        "The rain on ROUTE 119 never stops.",
                        "BARBOACH can sense earthquakes, I hear.",
                        "Another MAGIKARP. Of course.",
                        "CORPHISH keep pinching my bait.",
                        "A SHARPEDO! Swim, everyone, swim!",
                        "My grandpa fished here for fifty years.",
                        "WAILMER splash so much it's like rain.",
                        "Patience is the whole trick to fishing.",
                        "I felt a huge tug! Then nothing...",
                        "The river's running fast today." } },
    tiers = {
      { badges = 0, levels = { 10, 18 }, species = {
          { "MAGIKARP", 28 }, { "GOLDEEN", 18 }, { "CARVANHA", 15 }, { "BARBOACH", 15 },
          { "TENTACOOL", 10 }, { "CORPHISH", 10 }, { "FEEBAS", 2 }, { "MUDKIP", 1 },
          { "VAPOREON", 1 } } },
      { badges = 4, levels = { 20, 28 }, species = {
          { "CARVANHA", 15 }, { "BARBOACH", 15 }, { "GOLDEEN", 12 }, { "CORPHISH", 12 },
          { "WAILMER", 12 }, { "TENTACOOL", 10 }, { "MAGIKARP", 8 }, { "SEAKING", 6 },
          { "SHARPEDO", 4 }, { "FEEBAS", 3 }, { "MUDKIP", 1 }, { "VAPOREON", 1 },
          { "MARSHTOMP", 1 } } },
      { badges = 7, levels = { 30, 38 }, species = {
          { "SHARPEDO", 15 }, { "WHISCASH", 15 }, { "CRAWDAUNT", 15 }, { "WAILMER", 12 },
          { "SEAKING", 10 }, { "TENTACRUEL", 10 }, { "GYARADOS", 10 }, { "FEEBAS", 5 },
          { "MILOTIC", 1 }, { "MARSHTOMP", 4 }, { "MUDKIP", 1 }, { "VAPOREON", 1 },
          { "LAPRAS", 1 } } },
    },
    points = {
      MAGIKARP = 10, TENTACOOL = 25, GOLDEEN = 25, BARBOACH = 30, CORPHISH = 35,
      CARVANHA = 40, WAILMER = 45, TENTACRUEL = 55, SEAKING = 55, WHISCASH = 65,
      CRAWDAUNT = 70, SHARPEDO = 75, GYARADOS = 90, FEEBAS = 100, LAPRAS = 105,
      MUDKIP = 110, MARSHTOMP = 115, MILOTIC = 125, VAPOREON = 120,
    },
    rivals = { "FISHERMAN ELLIOT", "FISHERMAN BARNY", "SAILOR DUNCAN",
               "FISHERMAN NED", "FISHERMAN WADE" },
    prizes = { first = { "MYSTIC_WATER", "WATER_STONE" } },
  },

  -- THE ROCK HUNT, Tuesdays, in GRANITE CAVE.
  {
    id = "rock",
    name = "ROCK HUNT",
    weekdays = { 3 },
    maps = { "GRANITE_CAVE_1F", "GRANITE_CAVE_B1F", "GRANITE_CAVE_B2F",
             "GRANITE_CAVE_STEVENS_ROOM" },
    mapName = "GRANITE CAVE",
    signUpAt = "DEWFORD TOWN POKéMON CENTER",
    intro = "Catch the best rock POKéMON you can in GRANITE CAVE",
    report = "Rock POKéMON are rumbling in DEWFORD's GRANITE CAVE.",
    officer = centerHost("DEWFORD_TOWN_POKEMON_CENTER_1F"),
    crowd = { count = 3,
              sprites = { "SPRITE_HIKER", "SPRITE_MANIAC", "SPRITE_HIKER" },
              lines = { "ARON eat iron. My bike's in danger.",
                        "NOSEPASS always face north. Always!",
                        "SABLEYE eat gems. Hands off my ring!",
                        "MAWILE's jaws are on the back of its head!",
                        "It's so dark down on the bottom floor.",
                        "A STEVEN STONE fan club meets here, you know.",
                        "I'm hunting for fossils. Wish me luck.",
                        "GEODUDE look just like rocks. Ouch.",
                        "LUNATONE glow in the dark.",
                        "Watch out for the cracked floor!",
                        "My headlamp's running low...",
                        "Rocks, rocks and more rocks. Love it." } },
    tiers = {
      { badges = 0, levels = { 8, 14 }, species = {
          { "GEODUDE", 25 }, { "ARON", 20 }, { "NOSEPASS", 15 }, { "SABLEYE", 12 },
          { "MAWILE", 12 }, { "BALTOY", 12 }, { "LILEEP", 1 }, { "ANORITH", 1 },
          { "LARVITAR", 1 }, { "LAIRON", 1 } } },
      { badges = 3, levels = { 18, 24 }, species = {
          { "GEODUDE", 15 }, { "ARON", 15 }, { "NOSEPASS", 12 }, { "SABLEYE", 12 },
          { "MAWILE", 12 }, { "GRAVELER", 10 }, { "LUNATONE", 7 }, { "SOLROCK", 7 },
          { "LAIRON", 5 }, { "LILEEP", 2 }, { "ANORITH", 2 }, { "LARVITAR", 1 } } },
      { badges = 6, levels = { 28, 34 }, species = {
          { "GRAVELER", 15 }, { "LAIRON", 15 }, { "SABLEYE", 12 }, { "MAWILE", 12 },
          { "LUNATONE", 10 }, { "SOLROCK", 10 }, { "NOSEPASS", 8 }, { "CLAYDOL", 6 },
          { "AGGRON", 4 }, { "LILEEP", 3 }, { "ANORITH", 3 }, { "LARVITAR", 2 } } },
    },
    points = {
      GEODUDE = 25, ARON = 35, NOSEPASS = 40, BALTOY = 40, SABLEYE = 60,
      MAWILE = 60, GRAVELER = 50, LUNATONE = 65, SOLROCK = 65, LAIRON = 70,
      CLAYDOL = 80, LILEEP = 100, ANORITH = 100, AGGRON = 105, LARVITAR = 110,
    },
    rivals = { "HIKER MIKE", "RUIN MANIAC ANDRES", "HIKER LUCAS",
               "PICNICKER IRENE", "HIKER ERIC" },
    prizes = { first = { "HARD_STONE", "MOON_STONE" } },
  },

  -- THE FIRE HUNT, Wednesdays, on ROUTE 112 and in the FIERY PATH.
  {
    id = "fire",
    name = "FIRE HUNT",
    weekdays = { 4 },
    maps = { "ROUTE112", "FIERY_PATH" },
    mapName = "ROUTE 112",
    signUpAt = "LAVARIDGE TOWN POKéMON CENTER",
    intro = "Catch the best fire POKéMON you can on ROUTE 112 and in the FIERY PATH",
    report = "It's hot below MT. CHIMNEY today.",
    officer = centerHost("LAVARIDGE_TOWN_POKEMON_CENTER_1F"),
    crowd = { count = 3,
              sprites = { "SPRITE_HIKER", "SPRITE_BOY", "SPRITE_PICNICKER" },
              lines = { "It's getting hot out here!",
                        "NUMEL don't even notice the heat.",
                        "TORKOAL puff smoke like a chimney.",
                        "The hot springs in LAVARIDGE after this!",
                        "SLUGMA leave burn marks on the path.",
                        "I heard someone saw a TORCHIC!",
                        "The ash from MT. CHIMNEY gets everywhere.",
                        "VULPIX tails are like little flames.",
                        "My shoes are smoking. Is that bad?",
                        "A FLAREON? Here? You're dreaming.",
                        "Stay hydrated, everyone!",
                        "That FIRE STONE prize is mine." } },
    tiers = {
      { badges = 0, levels = { 14, 20 }, species = {
          { "NUMEL", 25 }, { "SLUGMA", 20 }, { "TORKOAL", 15 }, { "VULPIX", 12 },
          { "GROWLITHE", 12 }, { "PONYTA", 12 }, { "TORCHIC", 1 }, { "CHARMANDER", 1 },
          { "CYNDAQUIL", 1 }, { "FLAREON", 1 } } },
      { badges = 4, levels = { 22, 28 }, species = {
          { "NUMEL", 15 }, { "SLUGMA", 15 }, { "TORKOAL", 15 }, { "HOUNDOUR", 12 },
          { "VULPIX", 10 }, { "GROWLITHE", 10 }, { "PONYTA", 10 }, { "MAGMAR", 5 },
          { "CAMERUPT", 4 }, { "TORCHIC", 1 }, { "CHARMANDER", 1 }, { "CYNDAQUIL", 1 },
          { "FLAREON", 1 } } },
      { badges = 7, levels = { 32, 38 }, species = {
          { "CAMERUPT", 15 }, { "TORKOAL", 15 }, { "MAGCARGO", 12 }, { "HOUNDOOM", 12 },
          { "RAPIDASH", 10 }, { "MAGMAR", 10 }, { "NINETALES", 8 }, { "ARCANINE", 8 },
          { "COMBUSKEN", 4 }, { "TORCHIC", 2 }, { "CHARMANDER", 1 }, { "CYNDAQUIL", 1 },
          { "FLAREON", 2 } } },
    },
    points = {
      NUMEL = 30, SLUGMA = 30, VULPIX = 35, GROWLITHE = 35, PONYTA = 35,
      TORKOAL = 50, HOUNDOUR = 50, CAMERUPT = 65, MAGCARGO = 65, RAPIDASH = 65,
      MAGMAR = 70, HOUNDOOM = 85, NINETALES = 85, ARCANINE = 90, TORCHIC = 110,
      CHARMANDER = 110, CYNDAQUIL = 110, COMBUSKEN = 115, FLAREON = 120,
    },
    rivals = { "KINDLER BERNIE", "KINDLER HAYDEN", "HIKER ALAN",
               "PICNICKER ANGELICA", "KINDLER AXLE" },
    prizes = { first = { "CHARCOAL", "FIRE_STONE" } },
  },

  -- THE GHOST HUNT, Thursdays, on MT. PYRE.
  {
    id = "ghost",
    name = "GHOST HUNT",
    weekdays = { 5 },
    maps = { "MT_PYRE_1F", "MT_PYRE_2F", "MT_PYRE_3F", "MT_PYRE_4F", "MT_PYRE_5F",
             "MT_PYRE_6F", "MT_PYRE_EXTERIOR", "MT_PYRE_SUMMIT" },
    mapName = "MT. PYRE",
    signUpAt = "LILYCOVE CITY POKéMON CENTER",
    intro = "Catch the best ghost POKéMON you can on MT. PYRE",
    report = "Something stirs on MT. PYRE.",
    officer = centerHost("LILYCOVE_CITY_POKEMON_CENTER_1F"),
    crowd = { count = 3,
              sprites = { "SPRITE_HEX_MANIAC", "SPRITE_PSYCHIC", "SPRITE_HEX_MANIAC" },
              lines = { "Did you feel that? Something cold.",
                        "SHUPPET feed on bad feelings. Cheer up!",
                        "DUSKULL can see in the dark. I can't.",
                        "The fog never lifts up here.",
                        "BANETTE were dolls once, they say.",
                        "Be quiet. People come here to remember.",
                        "CHIMECHO ring in the wind at the top.",
                        "A GENGAR? On MT. PYRE? Please, no.",
                        "My candle keeps blowing out.",
                        "Who keeps whispering my name?",
                        "The orbs at the summit are very old.",
                        "I brought a CLEANSE TAG. Just in case." } },
    tiers = {
      { badges = 0, levels = { 22, 28 }, species = {
          { "SHUPPET", 30 }, { "DUSKULL", 25 }, { "GASTLY", 15 }, { "MISDREAVUS", 10 },
          { "SABLEYE", 8 }, { "CHIMECHO", 6 }, { "HAUNTER", 4 }, { "GENGAR", 1 },
          { "UMBREON", 1 } } },
      { badges = 6, levels = { 28, 34 }, species = {
          { "SHUPPET", 20 }, { "DUSKULL", 20 }, { "BANETTE", 12 }, { "DUSCLOPS", 10 },
          { "HAUNTER", 10 }, { "MISDREAVUS", 10 }, { "SABLEYE", 8 }, { "CHIMECHO", 8 },
          { "GENGAR", 1 }, { "UMBREON", 1 } } },
      { badges = 9, levels = { 36, 44 }, species = {
          { "BANETTE", 22 }, { "DUSCLOPS", 22 }, { "HAUNTER", 15 }, { "MISDREAVUS", 15 },
          { "SABLEYE", 10 }, { "CHIMECHO", 8 }, { "GENGAR", 5 }, { "UMBREON", 2 },
          { "ESPEON", 1 } } },
    },
    points = {
      GASTLY = 35, SHUPPET = 40, DUSKULL = 40, CHIMECHO = 60, SABLEYE = 65,
      HAUNTER = 70, BANETTE = 75, DUSCLOPS = 75, MISDREAVUS = 80, GENGAR = 115,
      UMBREON = 120, ESPEON = 120,
    },
    rivals = { "HEX MANIAC VALERIE", "PSYCHIC WILLIAM", "HEX MANIAC TASHA",
               "PSYCHIC KAYLA", "HEX MANIAC CEDRIC" },
    prizes = { first = { "SPELL_TAG" } },
  },

  -- THE ELECTRIC HUNT, Fridays, on ROUTE 110 and in NEW MAUVILLE.
  {
    id = "electric",
    name = "ELECTRIC HUNT",
    weekdays = { 6 },
    maps = { "ROUTE110", "NEW_MAUVILLE_ENTRANCE", "NEW_MAUVILLE_INSIDE" },
    mapName = "ROUTE 110",
    signUpAt = "MAUVILLE CITY POKéMON CENTER",
    intro = "Catch the best electric POKéMON you can on ROUTE 110 and in NEW MAUVILLE",
    report = "Electric POKéMON are buzzing south of MAUVILLE CITY.",
    officer = centerHost("MAUVILLE_CITY_POKEMON_CENTER_1F"),
    crowd = { count = 3,
              sprites = { "SPRITE_SCIENTIST", "SPRITE_BOY", "SPRITE_GIRL" },
              lines = { "PLUSLE and MINUN always cheer each other on.",
                        "ELECTRIKE are faster than my bike!",
                        "My hair's standing on end out here!",
                        "WATTSON built NEW MAUVILLE, you know.",
                        "VOLTORB look just like POKé BALLs. Careful!",
                        "MAGNEMITE keep sticking to my watch.",
                        "I heard a JOLTEON lives here somewhere.",
                        "MANECTRIC make thunder with their manes.",
                        "The CYCLING ROAD is right above us.",
                        "PIKACHU are cuter than any of these.",
                        "I came here to study static. Science!",
                        "ELECTRODE explode if you look at them wrong." } },
    tiers = {
      { badges = 0, levels = { 12, 18 }, species = {
          { "ELECTRIKE", 25 }, { "PLUSLE", 15 }, { "MINUN", 15 }, { "VOLTORB", 15 },
          { "MAGNEMITE", 15 }, { "PIKACHU", 8 }, { "MAREEP", 5 }, { "JOLTEON", 1 },
          { "PICHU", 1 } } },
      { badges = 4, levels = { 22, 28 }, species = {
          { "ELECTRIKE", 15 }, { "PLUSLE", 12 }, { "MINUN", 12 }, { "MANECTRIC", 12 },
          { "VOLTORB", 10 }, { "MAGNEMITE", 10 }, { "MAGNETON", 8 }, { "PIKACHU", 8 },
          { "FLAAFFY", 6 }, { "ELECTABUZZ", 5 }, { "JOLTEON", 1 }, { "PICHU", 1 } } },
      { badges = 7, levels = { 30, 36 }, species = {
          { "MANECTRIC", 20 }, { "MAGNETON", 15 }, { "ELECTRODE", 15 }, { "ELECTABUZZ", 12 },
          { "PLUSLE", 10 }, { "MINUN", 10 }, { "RAICHU", 8 }, { "AMPHAROS", 5 },
          { "JOLTEON", 3 }, { "PICHU", 2 } } },
    },
    points = {
      ELECTRIKE = 30, MAREEP = 30, PICHU = 30, VOLTORB = 30, MAGNEMITE = 30,
      PIKACHU = 35, PLUSLE = 45, MINUN = 45, FLAAFFY = 50, MAGNETON = 60,
      ELECTRODE = 60, MANECTRIC = 75, ELECTABUZZ = 80, RAICHU = 80,
      AMPHAROS = 95, JOLTEON = 120,
    },
    rivals = { "GUITARIST JOSEPH", "TRIATHLETE BENJAMIN", "GUITARIST SHAWN",
               "BIRD KEEPER ALBERT", "SCHOOL KID JERRY" },
    prizes = { first = { "MAGNET", "THUNDER_STONE" } },
  },

  -- THE GROUND HUNT, Saturdays, in the ROUTE 111 desert (GO-GOGGLES help).
  {
    id = "ground",
    name = "GROUND HUNT",
    weekdays = { 7 },
    maps = { "ROUTE111" },
    mapName = "the ROUTE 111 desert",
    signUpAt = "MAUVILLE CITY POKéMON CENTER",
    intro = "Catch the best ground POKéMON you can in the ROUTE 111 desert",
    report = "The sand is shifting on ROUTE 111. Bring your GO-GOGGLES.",
    officer = centerHost("MAUVILLE_CITY_POKEMON_CENTER_1F"),
    crowd = { count = 3,
              sprites = { "SPRITE_HIKER", "SPRITE_CAMPER", "SPRITE_PICNICKER" },
              lines = { "Sand in my eyes! Sand everywhere!",
                        "TRAPINCH dig pits and wait. Patient things.",
                        "CACNEA stand still for hours in the heat.",
                        "BALTOY spin on one foot. How?",
                        "I heard a FLYGON flies over the dunes.",
                        "Good thing I brought my GO-GOGGLES.",
                        "SANDSHREW curl into balls in the wind.",
                        "There's a tower out here, they say. Sometimes.",
                        "My water's almost gone...",
                        "CLAYDOL are older than anyone knows.",
                        "Watch for sinkholes!",
                        "The sun's brutal today." } },
    tiers = {
      { badges = 0, levels = { 18, 24 }, species = {
          { "SANDSHREW", 20 }, { "TRAPINCH", 20 }, { "CACNEA", 20 }, { "BALTOY", 15 },
          { "DIGLETT", 12 }, { "PHANPY", 10 }, { "GLIGAR", 1 }, { "LARVITAR", 1 },
          { "VIBRAVA", 1 } } },
      { badges = 4, levels = { 22, 28 }, species = {
          { "SANDSHREW", 14 }, { "TRAPINCH", 14 }, { "CACNEA", 14 }, { "BALTOY", 12 },
          { "DIGLETT", 10 }, { "PHANPY", 10 }, { "GLIGAR", 8 }, { "SANDSLASH", 8 },
          { "VIBRAVA", 6 }, { "LARVITAR", 2 }, { "FLYGON", 1 }, { "CUBONE", 1 } } },
      { badges = 7, levels = { 32, 38 }, species = {
          { "SANDSLASH", 15 }, { "CACTURNE", 15 }, { "VIBRAVA", 15 }, { "CLAYDOL", 12 },
          { "DONPHAN", 10 }, { "DUGTRIO", 10 }, { "GLIGAR", 10 }, { "MAROWAK", 5 },
          { "FLYGON", 4 }, { "LARVITAR", 3 }, { "PUPITAR", 1 } } },
    },
    points = {
      DIGLETT = 25, SANDSHREW = 30, TRAPINCH = 35, CACNEA = 35, BALTOY = 40,
      CUBONE = 40, PHANPY = 45, GLIGAR = 55, DUGTRIO = 60, SANDSLASH = 60,
      CACTURNE = 70, VIBRAVA = 75, CLAYDOL = 80, MAROWAK = 80, DONPHAN = 85,
      FLYGON = 110, LARVITAR = 110, PUPITAR = 115,
    },
    rivals = { "RUIN MANIAC DUSTY", "CAMPER DREW", "PICNICKER HEIDI",
               "HIKER BECKY", "RUIN MANIAC CHIP" },
    prizes = { first = { "SOFT_SAND", "SUN_STONE" } },
  },

  -- ======================================================== CHAMPION

  -- THE DRAGON HUNT, Sundays, in METEOR FALLS.
  {
    id = "dragon",
    name = "DRAGON HUNT",
    weekdays = { 1 },
    unlockBadges = 9,
    maps = { "METEOR_FALLS_1F_1R", "METEOR_FALLS_1F_2R", "METEOR_FALLS_B1F_1R",
             "METEOR_FALLS_B1F_2R" },
    mapName = "METEOR FALLS",
    signUpAt = "FALLARBOR TOWN POKéMON CENTER",
    intro = "Catch the best dragon you can in METEOR FALLS",
    report = "Dragons stir in the depths of METEOR FALLS.",
    officer = centerHost("FALLARBOR_TOWN_POKEMON_CENTER_1F"),
    crowd = { count = 2,
              sprites = { "SPRITE_GENTLEMAN", "SPRITE_GIRL" },
              lines = { "BAGON dream of flying. Me too.",
                        "A meteor fell here long ago.",
                        "SALAMENCE? Down here? I'd faint.",
                        "ALTARIA hum like a choir.",
                        "Careful on the wet rocks.",
                        "The falls are so loud in here.",
                        "DRAGON TAMERs train here all year.",
                        "FLYGON wings sing when they fly.",
                        "I've been hunting a SHELGON all morning.",
                        "This cave goes down forever.",
                        "My grandpa saw a DRAGONITE once. He says.",
                        "A true dragon tamer never gives up." } },
    tiers = {
      { badges = 0, levels = { 40, 50 }, species = {
          { "BAGON", 20 }, { "SWABLU", 15 }, { "ALTARIA", 15 }, { "VIBRAVA", 12 },
          { "DRATINI", 10 }, { "SHELGON", 10 }, { "DRAGONAIR", 6 }, { "FLYGON", 6 },
          { "SALAMENCE", 2 }, { "DRAGONITE", 2 }, { "KINGDRA", 2 } } },
    },
    points = {
      SWABLU = 40, BAGON = 60, DRATINI = 60, VIBRAVA = 70, ALTARIA = 80,
      SHELGON = 85, DRAGONAIR = 90, FLYGON = 100, KINGDRA = 115,
      SALAMENCE = 125, DRAGONITE = 125,
    },
    rivals = { "DRAGON TAMER NICOLAS", "COOLTRAINER KATELYN", "DRAGON TAMER AARON",
               "OLD COUPLE JOHN & JAY", "COOLTRAINER EDWIN" },
    prizes = { first = { "DRAGON_FANG", "DRAGON_SCALE" } },
  },

  -- THE ICE HUNT, Wednesdays, in SHOAL CAVE at low tide.
  {
    id = "ice",
    name = "ICE HUNT",
    weekdays = { 4 },
    unlockBadges = 9,
    maps = { "SHOAL_CAVE_LOW_TIDE_ENTRANCE_ROOM", "SHOAL_CAVE_LOW_TIDE_INNER_ROOM",
             "SHOAL_CAVE_LOW_TIDE_STAIRS_ROOM", "SHOAL_CAVE_LOW_TIDE_LOWER_ROOM",
             "SHOAL_CAVE_LOW_TIDE_ICE_ROOM" },
    mapName = "SHOAL CAVE",
    signUpAt = "MOSSDEEP CITY POKéMON CENTER",
    intro = "Catch the best ice POKéMON you can in SHOAL CAVE",
    report = "Wrap up warm for SHOAL CAVE, north of MOSSDEEP.",
    officer = centerHost("MOSSDEEP_CITY_POKEMON_CENTER_1F"),
    crowd = { count = 2,
              sprites = { "SPRITE_BOY", "SPRITE_BEAUTY" },
              lines = { "Come back before the tide comes in!",
                        "SPHEAL roll everywhere. So round!",
                        "SNORUNT stare at you without blinking.",
                        "The ice room is freezing!",
                        "A WALREIN? Here? Run!",
                        "I can't feel my toes!",
                        "The old man here makes SHELL BELLs.",
                        "SEALEO balance things on their noses.",
                        "My breath is freezing in the air.",
                        "They say a LAPRAS swims in at high tide.",
                        "Hot cocoa after this. Definitely.",
                        "Slip, slide, ouch." } },
    tiers = {
      { badges = 0, levels = { 40, 50 }, species = {
          { "SPHEAL", 20 }, { "SNORUNT", 15 }, { "SEALEO", 15 }, { "SWINUB", 10 },
          { "SNEASEL", 10 }, { "SEEL", 8 }, { "GLALIE", 6 }, { "JYNX", 6 },
          { "DELIBIRD", 5 }, { "WALREIN", 2 }, { "LAPRAS", 2 }, { "PILOSWINE", 1 } } },
    },
    points = {
      SPHEAL = 40, SWINUB = 40, SEEL = 40, SNORUNT = 45, DELIBIRD = 55,
      SEALEO = 65, PILOSWINE = 65, JYNX = 70, SNEASEL = 75, GLALIE = 90,
      WALREIN = 110, LAPRAS = 110,
    },
    rivals = { "SWIMMER DAKOTA", "COOLTRAINER CAROLINE", "EXPERT FREDRICK",
               "BEAUTY CASSIE", "SWIMMER ROLAND" },
    prizes = { first = { "NEVER_MELT_ICE" } },
  },

  -- THE STEEL HUNT, Saturdays, in VICTORY ROAD.
  {
    id = "steel",
    name = "STEEL HUNT",
    weekdays = { 7 },
    unlockBadges = 9,
    maps = { "VICTORY_ROAD_1F", "VICTORY_ROAD_B1F", "VICTORY_ROAD_B2F" },
    mapName = "VICTORY ROAD",
    signUpAt = "EVER GRANDE CITY POKéMON CENTER",
    intro = "Catch the best steel POKéMON you can in VICTORY ROAD",
    report = "Steel POKéMON gleam in VICTORY ROAD.",
    officer = centerHost("EVER_GRANDE_CITY_POKEMON_CENTER_1F"),
    crowd = { count = 2,
              sprites = { "SPRITE_BLACK_BELT", "SPRITE_GIRL" },
              lines = { "This is where the strongest TRAINERs walk.",
                        "LAIRON headbutt boulders for fun.",
                        "A BELDUM floated past me! I think.",
                        "MAWILE look cute. Don't be fooled.",
                        "STEVEN loves steel POKéMON, you know.",
                        "Watch the ledges in the dark.",
                        "AGGRON make mountains their home.",
                        "My METAL COAT is lucky. I think.",
                        "A SKARMORY dropped a feather. Sharp!",
                        "Steel types are tough. Like me!",
                        "A clink! Did you hear a clink?",
                        "I came all this way and I'm lost." } },
    tiers = {
      { badges = 0, levels = { 42, 50 }, species = {
          { "LAIRON", 20 }, { "MAWILE", 15 }, { "MAGNETON", 15 }, { "SKARMORY", 12 },
          { "FORRETRESS", 10 }, { "AGGRON", 8 }, { "STEELIX", 8 }, { "BELDUM", 6 },
          { "SCIZOR", 3 }, { "METANG", 2 }, { "METAGROSS", 1 } } },
    },
    points = {
      MAWILE = 60, LAIRON = 65, MAGNETON = 65, FORRETRESS = 70, SKARMORY = 90,
      AGGRON = 95, STEELIX = 100, BELDUM = 105, SCIZOR = 120, METANG = 120,
      METAGROSS = 130,
    },
    rivals = { "COOLTRAINER HOPE", "EXPERT SHELBY", "COOLTRAINER EDGAR",
               "BLACK BELT TAKAO", "COOLTRAINER KATHLEEN" },
    prizes = { first = { "METAL_COAT" } },
  },
}

return { swarms = swarms, contests = contests, contestDefaults = shared,
         npcGraphics = npcGraphics }
