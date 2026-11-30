-- BB's Hit List - built-in fallback rare list.
--
-- Used only when Questie / QuestieDB is not loaded or the Questie adapter fails.
-- Same format as the cached Questie scan:
--
--   { npcID, name, minLevel, maxLevel, classification ("rare" | "rareelite"),
--     zone (display name), uiMapID, spawns = { {x, y}, ... } (coords 0-100),
--     verified = true | false }
--
-- verified = true means the npcID, name, level and rank were cross-checked against the
-- installed QuestieDB for WoW: Forever. Coordinates in this file are APPROXIMATE (one
-- representative spawn point); many rares patrol or have several spawns. Questie data,
-- when available, replaces this whole list with full spawn data.
--
-- To add a rare: copy one line, change the fields, and /reload. `/bbhl discovered`
-- prints ready-to-paste lines for rares you've found in-game.

local _, ns = ...

ns.FallbackData = {
    -- Dun Morogh (1426)
    { npcID = 1132, name = "Timber", minLevel = 10, maxLevel = 10, classification = "rare", zone = "Dun Morogh", uiMapID = 1426, spawns = { { 49.0, 51.0 } }, verified = true },
    { npcID = 8503, name = "Gibblewilt", minLevel = 11, maxLevel = 11, classification = "rare", zone = "Dun Morogh", uiMapID = 1426, spawns = { { 25.0, 44.0 } }, verified = true },
    { npcID = 1119, name = "Hammerspine", minLevel = 12, maxLevel = 12, classification = "rare", zone = "Dun Morogh", uiMapID = 1426, spawns = { { 41.0, 36.0 } }, verified = true },
    { npcID = 1130, name = "Bjarn", minLevel = 12, maxLevel = 12, classification = "rare", zone = "Dun Morogh", uiMapID = 1426, spawns = { { 68.0, 57.0 } }, verified = true },

    -- Teldrassil (1438)
    { npcID = 14432, name = "Threggil", minLevel = 6, maxLevel = 6, classification = "rare", zone = "Teldrassil", uiMapID = 1438, spawns = { { 52.0, 56.0 } }, verified = true },
    { npcID = 14428, name = "Uruson", minLevel = 7, maxLevel = 7, classification = "rare", zone = "Teldrassil", uiMapID = 1438, spawns = { { 58.0, 62.0 } }, verified = true },
    { npcID = 14430, name = "Duskstalker", minLevel = 9, maxLevel = 9, classification = "rare", zone = "Teldrassil", uiMapID = 1438, spawns = { { 37.0, 36.0 } }, verified = true },
    { npcID = 14429, name = "Grimmaw", minLevel = 11, maxLevel = 11, classification = "rare", zone = "Teldrassil", uiMapID = 1438, spawns = { { 64.0, 58.0 } }, verified = true },

    -- Mulgore (1412)
    { npcID = 3068, name = "Mazzranache", minLevel = 9, maxLevel = 9, classification = "rare", zone = "Mulgore", uiMapID = 1412, spawns = { { 47.0, 50.0 } }, verified = true },
    { npcID = 5786, name = "Snagglespear", minLevel = 9, maxLevel = 9, classification = "rare", zone = "Mulgore", uiMapID = 1412, spawns = { { 49.0, 72.0 } }, verified = true },

    -- Tirisfal Glades (1420)
    { npcID = 1910, name = "Muad", minLevel = 10, maxLevel = 10, classification = "rare", zone = "Tirisfal Glades", uiMapID = 1420, spawns = { { 53.0, 26.0 } }, verified = true },
    { npcID = 10356, name = "Bayne", minLevel = 10, maxLevel = 10, classification = "rare", zone = "Tirisfal Glades", uiMapID = 1420, spawns = { { 55.0, 42.0 } }, verified = true },
    { npcID = 1911, name = "Deeb", minLevel = 12, maxLevel = 12, classification = "rare", zone = "Tirisfal Glades", uiMapID = 1420, spawns = { { 78.0, 59.0 } }, verified = true },
    { npcID = 10359, name = "Sri'skulk", minLevel = 13, maxLevel = 13, classification = "rare", zone = "Tirisfal Glades", uiMapID = 1420, spawns = { { 85.0, 48.0 } }, verified = true },

    -- Elwynn Forest (1429)
    { npcID = 472, name = "Fedfennel", minLevel = 12, maxLevel = 12, classification = "rare", zone = "Elwynn Forest", uiMapID = 1429, spawns = { { 69.0, 79.0 } }, verified = true },

    -- Darkshore (1439)
    { npcID = 2175, name = "Shadowclaw", minLevel = 13, maxLevel = 13, classification = "rare", zone = "Darkshore", uiMapID = 1439, spawns = { { 41.0, 72.0 } }, verified = true },
    { npcID = 2191, name = "Licillin", minLevel = 14, maxLevel = 14, classification = "rare", zone = "Darkshore", uiMapID = 1439, spawns = { { 55.0, 25.0 } }, verified = true },

    -- Silverpine Forest (1421)
    { npcID = 12431, name = "Gorefang", minLevel = 13, maxLevel = 13, classification = "rare", zone = "Silverpine Forest", uiMapID = 1421, spawns = { { 44.0, 74.0 } }, verified = true },
    { npcID = 1948, name = "Snarlmane", minLevel = 23, maxLevel = 23, classification = "rare", zone = "Silverpine Forest", uiMapID = 1421, spawns = { { 44.0, 40.0 } }, verified = true },

    -- The Barrens (1413)
    { npcID = 5865, name = "Dishu", minLevel = 13, maxLevel = 13, classification = "rare", zone = "The Barrens", uiMapID = 1413, spawns = { { 55.0, 40.0 } }, verified = true },
    { npcID = 3470, name = "Rathorian", minLevel = 15, maxLevel = 15, classification = "rare", zone = "The Barrens", uiMapID = 1413, spawns = { { 48.0, 36.0 } }, verified = true },
    { npcID = 5837, name = "Stonearm", minLevel = 15, maxLevel = 15, classification = "rare", zone = "The Barrens", uiMapID = 1413, spawns = { { 46.0, 62.0 } }, verified = true },
    { npcID = 5838, name = "Brokespear", minLevel = 17, maxLevel = 17, classification = "rare", zone = "The Barrens", uiMapID = 1413, spawns = { { 42.0, 22.0 } }, verified = true },
    { npcID = 5841, name = "Rocklance", minLevel = 17, maxLevel = 17, classification = "rareelite", zone = "The Barrens", uiMapID = 1413, spawns = { { 54.0, 10.0 } }, verified = true },
    { npcID = 3398, name = "Gesharahan", minLevel = 20, maxLevel = 20, classification = "rareelite", zone = "The Barrens", uiMapID = 1413, spawns = { { 51.0, 68.0 } }, verified = true },
    { npcID = 3672, name = "Boahn", minLevel = 20, maxLevel = 20, classification = "rareelite", zone = "The Barrens", uiMapID = 1413, spawns = { { 40.0, 86.0 } }, verified = true },
    { npcID = 5831, name = "Swiftmane", minLevel = 21, maxLevel = 21, classification = "rareelite", zone = "The Barrens", uiMapID = 1413, spawns = { { 62.0, 15.0 } }, verified = true },
    { npcID = 5832, name = "Thunderstomp", minLevel = 24, maxLevel = 24, classification = "rare", zone = "The Barrens", uiMapID = 1413, spawns = { { 41.0, 57.0 } }, verified = true },
    { npcID = 5827, name = "Brontus", minLevel = 27, maxLevel = 27, classification = "rareelite", zone = "The Barrens", uiMapID = 1413, spawns = { { 42.0, 77.0 } }, verified = true },

    -- Westfall (1436)
    { npcID = 519, name = "Slark", minLevel = 15, maxLevel = 15, classification = "rare", zone = "Westfall", uiMapID = 1436, spawns = { { 52.0, 10.0 } }, verified = true },
    { npcID = 520, name = "Brack", minLevel = 19, maxLevel = 19, classification = "rare", zone = "Westfall", uiMapID = 1436, spawns = { { 34.0, 85.0 } }, verified = true },
    { npcID = 572, name = "Leprithus", minLevel = 19, maxLevel = 19, classification = "rare", zone = "Westfall", uiMapID = 1436, spawns = { { 53.0, 30.0 } }, verified = true },
    { npcID = 462, name = "Vultros", minLevel = 26, maxLevel = 26, classification = "rare", zone = "Westfall", uiMapID = 1436, spawns = { { 61.0, 60.0 } }, verified = true },

    -- Loch Modan (1432)
    { npcID = 1425, name = "Grizlak", minLevel = 15, maxLevel = 15, classification = "rare", zone = "Loch Modan", uiMapID = 1432, spawns = { { 35.0, 47.0 } }, verified = true },
    { npcID = 1399, name = "Magosh", minLevel = 21, maxLevel = 21, classification = "rare", zone = "Loch Modan", uiMapID = 1432, spawns = { { 68.0, 22.0 } }, verified = true },

    -- Redridge Mountains (1433)
    { npcID = 14271, name = "Ribchaser", minLevel = 17, maxLevel = 17, classification = "rare", zone = "Redridge Mountains", uiMapID = 1433, spawns = { { 59.0, 51.0 } }, verified = true },
    { npcID = 14272, name = "Snarlflare", minLevel = 18, maxLevel = 18, classification = "rare", zone = "Redridge Mountains", uiMapID = 1433, spawns = { { 33.0, 32.0 } }, verified = true },
    { npcID = 14270, name = "Squiddic", minLevel = 19, maxLevel = 19, classification = "rare", zone = "Redridge Mountains", uiMapID = 1433, spawns = { { 27.0, 22.0 } }, verified = true },
    { npcID = 616, name = "Chatter", minLevel = 23, maxLevel = 23, classification = "rare", zone = "Redridge Mountains", uiMapID = 1433, spawns = { { 34.0, 66.0 } }, verified = true },
    { npcID = 14273, name = "Boulderheart", minLevel = 25, maxLevel = 25, classification = "rare", zone = "Redridge Mountains", uiMapID = 1433, spawns = { { 43.0, 10.0 } }, verified = true },
    { npcID = 584, name = "Kazon", minLevel = 27, maxLevel = 27, classification = "rare", zone = "Redridge Mountains", uiMapID = 1433, spawns = { { 36.0, 10.0 } }, verified = true },

    -- Duskwood (1431)
    { npcID = 521, name = "Lupos", minLevel = 23, maxLevel = 23, classification = "rare", zone = "Duskwood", uiMapID = 1431, spawns = { { 22.0, 47.0 } }, verified = true },
    { npcID = 574, name = "Naraxis", minLevel = 27, maxLevel = 27, classification = "rare", zone = "Duskwood", uiMapID = 1431, spawns = { { 64.0, 48.0 } }, verified = true },
    { npcID = 507, name = "Fenros", minLevel = 32, maxLevel = 32, classification = "rare", zone = "Duskwood", uiMapID = 1431, spawns = { { 77.0, 35.0 } }, verified = true },
    { npcID = 534, name = "Nefaru", minLevel = 34, maxLevel = 34, classification = "rare", zone = "Duskwood", uiMapID = 1431, spawns = { { 56.0, 74.0 } }, verified = true },

    -- Wetlands (1437)
    { npcID = 14425, name = "Gnawbone", minLevel = 24, maxLevel = 24, classification = "rare", zone = "Wetlands", uiMapID = 1437, spawns = { { 64.0, 34.0 } }, verified = true },
    { npcID = 14424, name = "Mirelow", minLevel = 25, maxLevel = 25, classification = "rare", zone = "Wetlands", uiMapID = 1437, spawns = { { 47.0, 22.0 } }, verified = true },
    { npcID = 14433, name = "Sludginn", minLevel = 30, maxLevel = 30, classification = "rare", zone = "Wetlands", uiMapID = 1437, spawns = { { 32.0, 32.0 } }, verified = true },

    -- Ashenvale (1440)
    { npcID = 10643, name = "Mugglefin", minLevel = 23, maxLevel = 23, classification = "rare", zone = "Ashenvale", uiMapID = 1440, spawns = { { 14.0, 28.0 } }, verified = true },
    { npcID = 3773, name = "Akkrilus", minLevel = 26, maxLevel = 26, classification = "rare", zone = "Ashenvale", uiMapID = 1440, spawns = { { 26.0, 64.0 } }, verified = true },
    { npcID = 10640, name = "Oakpaw", minLevel = 27, maxLevel = 27, classification = "rare", zone = "Ashenvale", uiMapID = 1440, spawns = { { 69.0, 73.0 } }, verified = true },
    { npcID = 10642, name = "Eck'alom", minLevel = 27, maxLevel = 27, classification = "rare", zone = "Ashenvale", uiMapID = 1440, spawns = { { 10.0, 33.0 } }, verified = true },
    { npcID = 12037, name = "Ursol'lok", minLevel = 31, maxLevel = 31, classification = "rare", zone = "Ashenvale", uiMapID = 1440, spawns = { { 79.0, 51.0 } }, verified = true },

    -- Hillsbrad Foothills (1424)
    { npcID = 14279, name = "Creepthess", minLevel = 24, maxLevel = 24, classification = "rare", zone = "Hillsbrad Foothills", uiMapID = 1424, spawns = { { 52.0, 38.0 } }, verified = true },
    { npcID = 14278, name = "Ro'Bark", minLevel = 28, maxLevel = 28, classification = "rare", zone = "Hillsbrad Foothills", uiMapID = 1424, spawns = { { 83.0, 48.0 } }, verified = true },
    { npcID = 14276, name = "Scargil", minLevel = 30, maxLevel = 30, classification = "rare", zone = "Hillsbrad Foothills", uiMapID = 1424, spawns = { { 43.0, 50.0 } }, verified = true },

    -- Stonetalon Mountains (1442)
    { npcID = 4066, name = "Nal'taszar", minLevel = 30, maxLevel = 30, classification = "rareelite", zone = "Stonetalon Mountains", uiMapID = 1442, spawns = { { 75.0, 90.0 } }, verified = true },

    -- Thousand Needles (1441)
    { npcID = 14427, name = "Gibblesnik", minLevel = 28, maxLevel = 28, classification = "rare", zone = "Thousand Needles", uiMapID = 1441, spawns = { { 66.0, 51.0 } }, verified = true },
    { npcID = 5934, name = "Heartrazor", minLevel = 32, maxLevel = 32, classification = "rareelite", zone = "Thousand Needles", uiMapID = 1441, spawns = { { 31.0, 40.0 } }, verified = true },

    -- Arathi Highlands (1417)
    { npcID = 2600, name = "Singer", minLevel = 34, maxLevel = 34, classification = "rare", zone = "Arathi Highlands", uiMapID = 1417, spawns = { { 24.0, 62.0 } }, verified = true },
    { npcID = 2603, name = "Kovork", minLevel = 36, maxLevel = 36, classification = "rare", zone = "Arathi Highlands", uiMapID = 1417, spawns = { { 31.0, 30.0 } }, verified = true },
    { npcID = 2601, name = "Foulbelly", minLevel = 42, maxLevel = 42, classification = "rareelite", zone = "Arathi Highlands", uiMapID = 1417, spawns = { { 21.0, 79.0 } }, verified = true },

    -- Alterac Mountains (1416)
    { npcID = 2452, name = "Skhowl", minLevel = 36, maxLevel = 36, classification = "rare", zone = "Alterac Mountains", uiMapID = 1416, spawns = { { 47.0, 47.0 } }, verified = true },
    { npcID = 2453, name = "Lo'Grosh", minLevel = 39, maxLevel = 39, classification = "rare", zone = "Alterac Mountains", uiMapID = 1416, spawns = { { 52.0, 67.0 } }, verified = true },
    { npcID = 2447, name = "Narillasanz", minLevel = 44, maxLevel = 44, classification = "rareelite", zone = "Alterac Mountains", uiMapID = 1416, spawns = { { 39.0, 70.0 } }, verified = true },

    -- Stranglethorn Vale (1434)
    { npcID = 14487, name = "Gluggle", minLevel = 37, maxLevel = 37, classification = "rare", zone = "Stranglethorn Vale", uiMapID = 1434, spawns = { { 24.0, 26.0 } }, verified = true },
    { npcID = 14488, name = "Roloch", minLevel = 38, maxLevel = 38, classification = "rare", zone = "Stranglethorn Vale", uiMapID = 1434, spawns = { { 47.0, 55.0 } }, verified = true },
    { npcID = 14491, name = "Kurmokk", minLevel = 42, maxLevel = 42, classification = "rare", zone = "Stranglethorn Vale", uiMapID = 1434, spawns = { { 30.0, 20.0 } }, verified = true },
    { npcID = 14492, name = "Verifonix", minLevel = 42, maxLevel = 42, classification = "rare", zone = "Stranglethorn Vale", uiMapID = 1434, spawns = { { 38.0, 48.0 } }, verified = true },
    { npcID = 14490, name = "Rippa", minLevel = 44, maxLevel = 44, classification = "rare", zone = "Stranglethorn Vale", uiMapID = 1434, spawns = { { 24.0, 62.0 } }, verified = true },

    -- Badlands (1418)
    { npcID = 2753, name = "Barnabus", minLevel = 38, maxLevel = 38, classification = "rare", zone = "Badlands", uiMapID = 1418, spawns = { { 62.0, 63.0 } }, verified = true },
    { npcID = 2752, name = "Rumbler", minLevel = 45, maxLevel = 45, classification = "rare", zone = "Badlands", uiMapID = 1418, spawns = { { 39.0, 48.0 } }, verified = true },
    { npcID = 2754, name = "Anathemus", minLevel = 45, maxLevel = 45, classification = "rareelite", zone = "Badlands", uiMapID = 1418, spawns = { { 17.0, 58.0 } }, verified = true },
    { npcID = 2931, name = "Zaricotl", minLevel = 55, maxLevel = 56, classification = "rareelite", zone = "Badlands", uiMapID = 1418, spawns = { { 54.0, 35.0 } }, verified = true },

    -- Swamp of Sorrows (1435)
    { npcID = 14446, name = "Fingat", minLevel = 43, maxLevel = 43, classification = "rare", zone = "Swamp of Sorrows", uiMapID = 1435, spawns = { { 63.0, 72.0 } }, verified = true },
    { npcID = 14447, name = "Gilmorian", minLevel = 43, maxLevel = 43, classification = "rare", zone = "Swamp of Sorrows", uiMapID = 1435, spawns = { { 41.0, 29.0 } }, verified = true },

    -- Dustwallow Marsh (1445)
    { npcID = 4339, name = "Brimgore", minLevel = 45, maxLevel = 45, classification = "rareelite", zone = "Dustwallow Marsh", uiMapID = 1445, spawns = { { 40.0, 75.0 } }, verified = true },

    -- Feralas (1444)
    { npcID = 5356, name = "Snarler", minLevel = 42, maxLevel = 42, classification = "rare", zone = "Feralas", uiMapID = 1444, spawns = { { 73.0, 48.0 } }, verified = true },
    { npcID = 5350, name = "Qirot", minLevel = 47, maxLevel = 47, classification = "rare", zone = "Feralas", uiMapID = 1444, spawns = { { 27.0, 61.0 } }, verified = true },
    { npcID = 5349, name = "Arash-ethis", minLevel = 49, maxLevel = 49, classification = "rare", zone = "Feralas", uiMapID = 1444, spawns = { { 52.0, 55.0 } }, verified = true },

    -- The Hinterlands (1425)
    { npcID = 8210, name = "Razortalon", minLevel = 44, maxLevel = 44, classification = "rare", zone = "The Hinterlands", uiMapID = 1425, spawns = { { 29.0, 58.0 } }, verified = true },
    { npcID = 8215, name = "Grimungous", minLevel = 50, maxLevel = 50, classification = "rareelite", zone = "The Hinterlands", uiMapID = 1425, spawns = { { 56.0, 40.0 } }, verified = true },
    { npcID = 8213, name = "Ironback", minLevel = 51, maxLevel = 51, classification = "rare", zone = "The Hinterlands", uiMapID = 1425, spawns = { { 54.0, 48.0 } }, verified = true },

    -- Searing Gorge (1427)
    { npcID = 8280, name = "Shleipnarr", minLevel = 47, maxLevel = 47, classification = "rare", zone = "Searing Gorge", uiMapID = 1427, spawns = { { 39.0, 57.0 } }, verified = true },
    { npcID = 8277, name = "Rekk'tilac", minLevel = 48, maxLevel = 48, classification = "rare", zone = "Searing Gorge", uiMapID = 1427, spawns = { { 38.0, 38.0 } }, verified = true },
    { npcID = 8281, name = "Scald", minLevel = 49, maxLevel = 49, classification = "rare", zone = "Searing Gorge", uiMapID = 1427, spawns = { { 32.0, 74.0 } }, verified = true },
    { npcID = 8278, name = "Smoldar", minLevel = 50, maxLevel = 50, classification = "rare", zone = "Searing Gorge", uiMapID = 1427, spawns = { { 34.0, 81.0 } }, verified = true },

    -- Blasted Lands (1419)
    { npcID = 8302, name = "Deatheye", minLevel = 49, maxLevel = 49, classification = "rare", zone = "Blasted Lands", uiMapID = 1419, spawns = { { 58.0, 20.0 } }, verified = true },
    { npcID = 8303, name = "Grunter", minLevel = 50, maxLevel = 50, classification = "rare", zone = "Blasted Lands", uiMapID = 1419, spawns = { { 54.0, 32.0 } }, verified = true },
    { npcID = 8300, name = "Ravage", minLevel = 51, maxLevel = 51, classification = "rare", zone = "Blasted Lands", uiMapID = 1419, spawns = { { 39.0, 48.0 } }, verified = true },
    { npcID = 8299, name = "Spiteflayer", minLevel = 52, maxLevel = 52, classification = "rare", zone = "Blasted Lands", uiMapID = 1419, spawns = { { 61.0, 32.0 } }, verified = true },
    { npcID = 8304, name = "Dreadscorn", minLevel = 57, maxLevel = 57, classification = "rare", zone = "Blasted Lands", uiMapID = 1419, spawns = { { 40.0, 30.0 } }, verified = true },

    -- Azshara (1447)
    { npcID = 6648, name = "Antilos", minLevel = 50, maxLevel = 50, classification = "rare", zone = "Azshara", uiMapID = 1447, spawns = { { 41.0, 77.0 } }, verified = true },
    { npcID = 13896, name = "Scalebeard", minLevel = 52, maxLevel = 52, classification = "rareelite", zone = "Azshara", uiMapID = 1447, spawns = { { 72.0, 85.0 } }, verified = true },

    -- Felwood (1448)
    { npcID = 14344, name = "Mongress", minLevel = 50, maxLevel = 50, classification = "rare", zone = "Felwood", uiMapID = 1448, spawns = { { 52.0, 32.0 } }, verified = true },
    { npcID = 14342, name = "Ragepaw", minLevel = 51, maxLevel = 51, classification = "rare", zone = "Felwood", uiMapID = 1448, spawns = { { 52.0, 86.0 } }, verified = true },
    { npcID = 7104, name = "Dessecus", minLevel = 56, maxLevel = 56, classification = "rareelite", zone = "Felwood", uiMapID = 1448, spawns = { { 41.0, 46.0 } }, verified = true },
    { npcID = 7137, name = "Immolatus", minLevel = 56, maxLevel = 56, classification = "rareelite", zone = "Felwood", uiMapID = 1448, spawns = { { 40.0, 67.0 } }, verified = true },

    -- Burning Steppes (1428)
    { npcID = 10077, name = "Deathmaw", minLevel = 53, maxLevel = 53, classification = "rare", zone = "Burning Steppes", uiMapID = 1428, spawns = { { 68.0, 40.0 } }, verified = true },
    { npcID = 9602, name = "Hahk'Zor", minLevel = 54, maxLevel = 54, classification = "rare", zone = "Burning Steppes", uiMapID = 1428, spawns = { { 82.0, 38.0 } }, verified = true },
    { npcID = 9604, name = "Gorgon'och", minLevel = 54, maxLevel = 54, classification = "rare", zone = "Burning Steppes", uiMapID = 1428, spawns = { { 37.0, 47.0 } }, verified = true },
    { npcID = 10078, name = "Terrorspark", minLevel = 55, maxLevel = 55, classification = "rare", zone = "Burning Steppes", uiMapID = 1428, spawns = { { 64.0, 43.0 } }, verified = true },
    { npcID = 8979, name = "Gruklash", minLevel = 59, maxLevel = 59, classification = "rare", zone = "Burning Steppes", uiMapID = 1428, spawns = { { 79.0, 48.0 } }, verified = true },
    { npcID = 8976, name = "Hematos", minLevel = 60, maxLevel = 60, classification = "rareelite", zone = "Burning Steppes", uiMapID = 1428, spawns = { { 93.0, 30.0 } }, verified = true },
    { npcID = 10119, name = "Volchan", minLevel = 60, maxLevel = 60, classification = "rareelite", zone = "Burning Steppes", uiMapID = 1428, spawns = { { 69.0, 50.0 } }, verified = true },

    -- Un'Goro Crater (1449)
    { npcID = 6585, name = "Uhk'loc", minLevel = 53, maxLevel = 53, classification = "rare", zone = "Un'Goro Crater", uiMapID = 1449, spawns = { { 66.0, 71.0 } }, verified = true },
    { npcID = 6583, name = "Gruff", minLevel = 57, maxLevel = 57, classification = "rareelite", zone = "Un'Goro Crater", uiMapID = 1449, spawns = { { 64.0, 19.0 } }, verified = true },

    -- Winterspring (1452)
    { npcID = 10200, name = "Rak'shiri", minLevel = 57, maxLevel = 57, classification = "rare", zone = "Winterspring", uiMapID = 1452, spawns = { { 60.0, 59.0 } }, verified = true },
    { npcID = 10202, name = "Azurous", minLevel = 59, maxLevel = 59, classification = "rareelite", zone = "Winterspring", uiMapID = 1452, spawns = { { 50.0, 47.0 } }, verified = true },

    -- Silithus (1451)
    { npcID = 14476, name = "Krellack", minLevel = 56, maxLevel = 56, classification = "rare", zone = "Silithus", uiMapID = 1451, spawns = { { 41.0, 22.0 } }, verified = true },
    { npcID = 14472, name = "Gretheer", minLevel = 57, maxLevel = 57, classification = "rare", zone = "Silithus", uiMapID = 1451, spawns = { { 52.0, 32.0 } }, verified = true },
    { npcID = 14477, name = "Grubthor", minLevel = 58, maxLevel = 58, classification = "rare", zone = "Silithus", uiMapID = 1451, spawns = { { 37.0, 60.0 } }, verified = true },
    { npcID = 14478, name = "Huricanian", minLevel = 58, maxLevel = 58, classification = "rare", zone = "Silithus", uiMapID = 1451, spawns = { { 30.0, 46.0 } }, verified = true },
    { npcID = 14474, name = "Zora", minLevel = 59, maxLevel = 59, classification = "rareelite", zone = "Silithus", uiMapID = 1451, spawns = { { 60.0, 87.0 } }, verified = true },
    { npcID = 14473, name = "Lapress", minLevel = 60, maxLevel = 60, classification = "rareelite", zone = "Silithus", uiMapID = 1451, spawns = { { 63.0, 60.0 } }, verified = true },
    { npcID = 14471, name = "Setis", minLevel = 61, maxLevel = 61, classification = "rareelite", zone = "Silithus", uiMapID = 1451, spawns = { { 31.0, 79.0 } }, verified = true },
}
