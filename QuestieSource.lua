-- BB's Hit List - Questie / QuestieDB adapter.
--
-- This is the ONLY file that touches Questie or QuestieDB. Every call into them is wrapped
-- in pcall so a Questie update can't break BB's Hit List; on any failure we fall back to
-- Data.lua.
--
-- What we rely on (from the installed sources, Questie 12.16.0 / QuestieDB 1.1.7):
--   QuestieDB/src/api.lua          _G.LibQuestieDB, LibQuestieDB.Npc (entity object),
--                                  LibQuestieDB.contractVersion
--   QuestieDB/src/read/shared.lua  Npc.GetAllIds() -> ascending id list,
--                                  Npc.GetRaw(id, key) (base data, not cached),
--                                  Npc.Get(id, key) (corrected data)
--   QuestieDB/src/meta/npcMeta.lua field names: name, minLevel, maxLevel, rank, zoneID, spawns
--                                  spawns = { [areaId] = { {x, y, phase?}, ... } }, coords 0-100
--   QuestieDB/src/corrections/enum/npcs.lua  npcRanks: RARE_ELITE = 2, RARE = 4
--   Questie/Public/RegisterOnReady.lua       Questie.API.RegisterOnReady(cb) / Questie.API.isReady
--                                            (set at the very end of QuestieInit stage 3)
--   Questie/Database/Zones/zoneDB.lua        QuestieLoader:ImportModule("ZoneDB"):
--                                            ZoneDB:GetUiMapIdByAreaId(areaId),
--                                            ZoneDB:GetLocalizedDungeonName(areaId)
-- Questie has no zone level-range table, so zones are sorted by their lowest rare's level.

local _, ns = ...

local QS = {}
ns.QuestieSource = QS

local SCAN_FORMAT = 1          -- bump when the cached entry format changes
local FRAME_BUDGET_MS = 4      -- max work per frame while scanning
local READY_TIMEOUT = 120      -- seconds to wait for Questie before giving up
local RANK_RARE_ELITE, RANK_RARE = 2, 4   -- fallbacks; real values read from LibQuestieDB.Enum

local scanning = false

--------------------------------------------------------------------------------------------
-- Presence / versions
--------------------------------------------------------------------------------------------

local function IsPresent()
    return ns.IsAddOnLoaded("Questie") and ns.IsAddOnLoaded("QuestieDB")
        and type(_G.LibQuestieDB) == "table" and type(_G.LibQuestieDB.Npc) == "table"
end

function QS.GetVersions()
    local q = ns.GetAddOnMetadata("Questie", "Version") or "?"
    local d = ns.GetAddOnMetadata("QuestieDB", "Version") or "?"
    local ok, contract = pcall(function() return _G.LibQuestieDB.contractVersion end)
    return q, d, ok and contract or nil
end

local function IsReady()
    local ok, ready = pcall(function()
        return type(Questie) == "table" and type(Questie.API) == "table" and Questie.API.isReady == true
    end)
    return ok and ready
end

--------------------------------------------------------------------------------------------
-- Cache
--------------------------------------------------------------------------------------------

local function CacheIsValid(cache, q, d)
    return type(cache) == "table" and cache.format == SCAN_FORMAT
        and cache.questieVersion == q and cache.questieDBVersion == d
        and type(cache.rares) == "table" and #cache.rares > 0
end

local function StatusForQuestie(count)
    local q, d = QS.GetVersions()
    return string.format("Questie %s / QuestieDB %s · %d rares", q, d, count)
end

--------------------------------------------------------------------------------------------
-- Scan
--------------------------------------------------------------------------------------------

local function Round1(v) return math.floor(v * 10 + 0.5) / 10 end

-- Build one rare entry from QuestieDB. Runs inside pcall.
local function BuildEntry(npcDB, ZoneDB, id, rank, uiMapCache, nameCache)
    local name = npcDB.Get(id, "name")
    if type(name) ~= "string" or name == "" then return nil end
    local spawnsByZone = npcDB.Get(id, "spawns")
    if type(spawnsByZone) ~= "table" then return nil end
    local zoneID = npcDB.Get(id, "zoneID")

    local function UiMap(areaId)
        local m = uiMapCache[areaId]
        if m == nil then
            local ok, v = pcall(ZoneDB.GetUiMapIdByAreaId, ZoneDB, areaId)
            m = (ok and type(v) == "number" and v > 0) and v or false
            uiMapCache[areaId] = m
        end
        return m or nil
    end

    local function ZoneName(areaId, uiMapID)
        local n = nameCache[areaId]
        if n == nil then
            n = (C_Map and C_Map.GetAreaInfo and C_Map.GetAreaInfo(areaId))
            if not n and ZoneDB.GetLocalizedDungeonName then
                local ok, v = pcall(ZoneDB.GetLocalizedDungeonName, ZoneDB, areaId)
                n = ok and v or nil
            end
            n = n or ns.GetMapName(uiMapID) or false
            nameCache[areaId] = n
        end
        return n or nil
    end

    -- Primary zone first, then the rest in ascending order (stable across scans).
    local zoneOrder = {}
    if zoneID and spawnsByZone[zoneID] then zoneOrder[1] = zoneID end
    local others = {}
    for areaId in pairs(spawnsByZone) do
        if areaId ~= zoneID then others[#others + 1] = areaId end
    end
    table.sort(others)
    for _, a in ipairs(others) do zoneOrder[#zoneOrder + 1] = a end

    local primaryArea = zoneOrder[1]
    if not primaryArea then return nil end
    local primaryMap = UiMap(primaryArea)

    local spawns = {}
    for _, areaId in ipairs(zoneOrder) do
        local m = UiMap(areaId)
        for _, s in ipairs(spawnsByZone[areaId]) do
            local x, y = s[1], s[2]
            if type(x) == "number" and type(y) == "number" and x >= 0 and y >= 0 then
                if m == primaryMap then
                    spawns[#spawns + 1] = { Round1(x), Round1(y) }
                else
                    -- false = spawn is on a map Questie can't convert (no waypoint possible)
                    spawns[#spawns + 1] = { Round1(x), Round1(y), m or false }
                end
            end
        end
    end
    if #spawns == 0 then return nil end

    return {
        npcID = id,
        name = name,
        minLevel = npcDB.Get(id, "minLevel"),
        maxLevel = npcDB.Get(id, "maxLevel"),
        classification = (rank == RANK_RARE_ELITE) and "rareelite" or "rare",
        zone = ZoneName(primaryArea, primaryMap) or "Unknown",
        uiMapID = primaryMap,
        areaID = primaryArea,
        spawns = spawns,
        verified = true,
    }
end

local function FinishWithFallback(reason)
    scanning = false
    ns.UseFallback(reason)
    if reason then ns.Print("Questie data unavailable (" .. tostring(reason) .. "); using built-in list.") end
end

local function Scan(manual)
    if scanning then
        ns.Print("A scan is already running.")
        return
    end
    scanning = true

    local npcDB, ZoneDB, ids
    local ok, err = pcall(function()
        npcDB = _G.LibQuestieDB.Npc
        local enum = _G.LibQuestieDB.Enum and _G.LibQuestieDB.Enum.npcRanks
        if type(enum) == "table" then
            RANK_RARE_ELITE = enum.RARE_ELITE or RANK_RARE_ELITE
            RANK_RARE = enum.RARE or RANK_RARE
        end
        ZoneDB = QuestieLoader:ImportModule("ZoneDB")
        if type(ZoneDB.GetUiMapIdByAreaId) ~= "function" then error("ZoneDB API not found") end
        if type(npcDB.GetAllIds) ~= "function" or type(npcDB.Get) ~= "function" then
            error("QuestieDB Npc API not found")
        end
        ids = npcDB.GetAllIds()
        if type(ids) ~= "table" then error("no NPC ids") end
    end)
    if not ok then return FinishWithFallback(err) end

    -- GetRaw reads base data without filling QuestieDB's per-NPC cache, so testing every
    -- NPC's rank doesn't bloat Questie's memory. Candidates are then read with Get
    -- (corrections applied).
    local readRank = type(npcDB.GetRaw) == "function" and npcDB.GetRaw or npcDB.Get

    local total, index = #ids, 1
    local results, uiMapCache, nameCache = {}, {}, {}
    local clock = debugprofilestop or function() return GetTime() * 1000 end
    ns.SetStatus("Scanning Questie database… 0%")

    local function Step()
        local stepOK, stepErr = pcall(function()
            local start = clock()
            while index <= total do
                local id = ids[index]
                index = index + 1
                local rank = readRank(id, "rank")
                if rank == RANK_RARE or rank == RANK_RARE_ELITE then
                    local r = BuildEntry(npcDB, ZoneDB, id, rank, uiMapCache, nameCache)
                    if r then results[#results + 1] = r end
                end
                if clock() - start > FRAME_BUDGET_MS then break end
            end
        end)
        if not stepOK then return FinishWithFallback(stepErr) end

        if index <= total then
            ns.SetStatus(string.format("Scanning Questie database… %d%%", math.floor(index / total * 100)))
            ns.After(0, Step)
            return
        end

        scanning = false
        if #results == 0 then return FinishWithFallback("scan found no rares") end
        local q, d, contract = QS.GetVersions()
        ns.db.cache = {
            format = SCAN_FORMAT,
            questieVersion = q, questieDBVersion = d, contract = contract,
            time = time(), rares = results,
        }
        ns.InvalidateGUIDCache()
        ns.SetRares(results, "questie")
        ns.SetStatus(StatusForQuestie(#results))
        if manual then ns.Print("Rescan complete: " .. #results .. " rares.") end
    end

    ns.After(0, Step)
end

--------------------------------------------------------------------------------------------
-- Waiting for Questie
--------------------------------------------------------------------------------------------

local waiting = false

local function WhenReady(fn)
    if IsReady() then fn() return end
    if waiting then return end
    waiting = true
    local done = false
    local function Fire()
        if done then return end
        done = true
        waiting = false
        fn()
    end
    -- Preferred: Questie's public ready callback.
    pcall(function()
        if Questie and Questie.API and type(Questie.API.RegisterOnReady) == "function" then
            Questie.API.RegisterOnReady(Fire)
        end
    end)
    -- Safety net: poll the ready flag every few seconds (no OnUpdate), give up after timeout.
    local waited = 0
    local function Poll()
        if done then return end
        if IsReady() then Fire() return end
        waited = waited + 5
        if waited >= READY_TIMEOUT then
            done = true
            waiting = false
            if not ns.db.cache or ns.dataSource ~= "questie" then
                FinishWithFallback("Questie did not finish loading")
            end
            return
        end
        ns.After(5, Poll)
    end
    ns.After(5, Poll)
end

--------------------------------------------------------------------------------------------
-- Public
--------------------------------------------------------------------------------------------

function QS.Start()
    if not IsPresent() then
        ns.UseFallback()
        return
    end

    local q, d = QS.GetVersions()
    local cache = ns.db.cache
    if CacheIsValid(cache, q, d) then
        ns.SetRares(cache.rares, "questie")
        ns.SetStatus(StatusForQuestie(#cache.rares))
        return
    end

    -- A stale cache (older Questie) is still better than the built-in list while we rescan.
    if type(cache) == "table" and type(cache.rares) == "table" and #cache.rares > 0 then
        ns.SetRares(cache.rares, "questie")
    end
    ns.SetStatus("Waiting for Questie to finish loading…")
    WhenReady(function() Scan(false) end)
end

function QS.Rescan()
    if not IsPresent() then
        ns.Print("Questie / QuestieDB not loaded; nothing to rescan.")
        return
    end
    if not IsReady() then
        ns.Print("Questie is still loading; the scan will start when it's ready.")
        ns.SetStatus("Waiting for Questie to finish loading…")
        WhenReady(function() Scan(true) end)
        return
    end
    ns.Print("Rescanning Questie database…")
    Scan(true)
end
