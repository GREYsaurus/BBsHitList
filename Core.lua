-- BB's Hit List - core: saved variables, data model, kill detection, slash commands.

local ADDON_NAME, ns = ...

ns.TITLE = "BB's Hit List"
ns.ACCENT_HEX = "5fd3b0"

local pairs, ipairs, type, tonumber, tostring = pairs, ipairs, type, tonumber, tostring
local strsplit, format, time, date = strsplit, string.format, time, date
local wipe, tinsert, sort = wipe, table.insert, table.sort
-- Bitwise AND: the game's `bit` library when present, otherwise a small pure-Lua version
-- (only ever used on 32-bit unit flags).
local band = (bit and bit.band) or (bit32 and bit32.band) or function(a, b)
    local r, p = 0, 1
    while a > 0 and b > 0 do
        if a % 2 == 1 and b % 2 == 1 then r = r + p end
        a, b, p = math.floor(a / 2), math.floor(b / 2), p * 2
    end
    return r
end

--------------------------------------------------------------------------------------------
-- Small helpers / API guards
--------------------------------------------------------------------------------------------

function ns.Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cff" .. ns.ACCENT_HEX .. "BB's Hit List|r: " .. tostring(msg))
end
local Print = ns.Print

ns.GetAddOnMetadata = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
ns.IsAddOnLoaded = (C_AddOns and C_AddOns.IsAddOnLoaded) or IsAddOnLoaded

-- C_Timer.After with a one-shot fallback for clients without C_Timer. The fallback's OnUpdate
-- only exists while a timer is pending and removes itself when done.
do
    local pending, driver = {}, nil
    function ns.After(seconds, fn)
        if C_Timer and C_Timer.After then
            C_Timer.After(seconds, fn)
            return
        end
        driver = driver or CreateFrame("Frame")
        tinsert(pending, { at = GetTime() + seconds, fn = fn })
        driver:SetScript("OnUpdate", function(self)
            local now = GetTime()
            for i = #pending, 1, -1 do
                local p = pending[i]
                if now >= p.at then
                    table.remove(pending, i)
                    p.fn()
                end
            end
            if #pending == 0 then self:SetScript("OnUpdate", nil) end
        end)
    end
end

function ns.NpcIDFromGUID(guid)
    if type(guid) ~= "string" then return nil end
    local unitType, _, _, _, _, npcID = strsplit("-", guid)
    if unitType == "Creature" or unitType == "Vehicle" then
        return tonumber(npcID)
    end
    return nil
end

function ns.FormatTime(t)
    return t and date("%Y-%m-%d %H:%M", t) or ""
end

function ns.FormatLevel(rare)
    local lo, hi = rare.minLevel, rare.maxLevel
    if not lo or lo < 1 then return "??" end
    if hi and hi ~= lo then return lo .. "-" .. hi end
    return tostring(lo)
end

function ns.ClassificationLabel(c)
    if c == "rareelite" then return "Rare Elite" end
    return "Rare"
end

-- Player's current uiMapID and position (0-100), or nil.
function ns.GetPlayerPosition()
    if not (C_Map and C_Map.GetBestMapForUnit) then return nil end
    local mapID = C_Map.GetBestMapForUnit("player")
    if not mapID then return nil end
    local pos = C_Map.GetPlayerMapPosition and C_Map.GetPlayerMapPosition(mapID, "player")
    if not pos then return mapID end
    local x, y = pos:GetXY()
    if not x then return mapID end
    return mapID, x * 100, y * 100
end

function ns.GetMapName(mapID)
    if mapID and C_Map and C_Map.GetMapInfo then
        local info = C_Map.GetMapInfo(mapID)
        if info and info.name then return info.name end
    end
    return nil
end

--------------------------------------------------------------------------------------------
-- Saved variables
--------------------------------------------------------------------------------------------

local function InitSavedVariables()
    BBsHitListDB = BBsHitListDB or {}
    local db = BBsHitListDB
    db.window = db.window or {}
    db.collapsed = db.collapsed or {}
    db.settings = db.settings or {}
    db.discovered = db.discovered or {}
    if db.settings.hideKilled == nil then db.settings.hideKilled = false end
    if db.settings.currentZoneOnly == nil then db.settings.currentZoneOnly = false end
    -- db.cache is owned by QuestieSource.lua

    BBsHitListCharDB = BBsHitListCharDB or {}
    local cdb = BBsHitListCharDB
    cdb.kills = cdb.kills or {}

    ns.db, ns.cdb = db, cdb
end

--------------------------------------------------------------------------------------------
-- Data model
--------------------------------------------------------------------------------------------

ns.rares = {}        -- array of rare entries currently shown
ns.byID = {}         -- npcID -> entry
ns.dataSource = nil  -- "questie" | "fallback"
ns.status = ""       -- one-line status shown in the window header

function ns.SetStatus(text)
    ns.status = text or ""
    if ns.UI and ns.UI.UpdateStatus then ns.UI:UpdateStatus() end
end

function ns.RefreshUI()
    if ns.UI and ns.UI.Refresh then ns.UI:Refresh() end
end

-- Replace the base list (Questie scan, cache, or Data.lua). Discovered rares are merged on top.
function ns.SetRares(list, source)
    local rares, byID = {}, {}
    for _, r in ipairs(list or {}) do
        if r.npcID and not byID[r.npcID] then
            byID[r.npcID] = r
            rares[#rares + 1] = r
        end
    end
    for id, r in pairs(ns.db.discovered) do
        if not byID[id] then
            r.discovered = true
            byID[id] = r
            rares[#rares + 1] = r
        end
    end
    ns.rares, ns.byID, ns.dataSource = rares, byID, source
    ns.RefreshUI()
end

function ns.AddRare(entry)
    if ns.byID[entry.npcID] then return end
    ns.byID[entry.npcID] = entry
    ns.rares[#ns.rares + 1] = entry
    ns.RefreshUI()
end

function ns.UseFallback(reason)
    ns.SetRares(ns.FallbackData, "fallback")
    ns.SetStatus("Questie not found – using built-in list")
    if reason then ns.fallbackReason = reason end
end

--------------------------------------------------------------------------------------------
-- Kills
--------------------------------------------------------------------------------------------

function ns.GetKill(npcID)
    return ns.cdb and ns.cdb.kills[npcID]
end

function ns.MarkKilled(npcID, manual)
    local rare = ns.byID[npcID]
    ns.cdb.kills[npcID] = { time = time(), manual = manual and true or false }
    if not manual then
        Print(format("Killed |cffffffff%s|r — %s", rare and rare.name or ("NPC " .. npcID), ns.FormatTime(time())))
    end
    ns.RefreshUI()
end

function ns.Unmark(npcID)
    ns.cdb.kills[npcID] = nil
    ns.RefreshUI()
end

--------------------------------------------------------------------------------------------
-- Kill detection (combat log)
--------------------------------------------------------------------------------------------

local AFFILIATION_MINE = (COMBATLOG_OBJECT_AFFILIATION_MINE or 0x1)
local AFFILIATION_GROUP = AFFILIATION_MINE + (COMBATLOG_OBJECT_AFFILIATION_PARTY or 0x2) + (COMBATLOG_OBJECT_AFFILIATION_RAID or 0x4)
local DAMAGE_EVENTS = {
    SWING_DAMAGE = true, RANGE_DAMAGE = true, SPELL_DAMAGE = true,
    SPELL_PERIODIC_DAMAGE = true, DAMAGE_SHIELD = true, DAMAGE_SPLIT = true,
}
local RECENT_DAMAGE_WINDOW = 180 -- seconds

local guidRare = {}     -- guid -> npcID or false (cache so we don't strsplit on every hit)
local damagedAt = {}    -- guid -> GetTime() of our last damage to a tracked rare
local recorded = {}     -- guid -> true once a kill was counted (PARTY_KILL + UNIT_DIED dedupe)

local function RareIDForGUID(guid)
    local cached = guidRare[guid]
    if cached ~= nil then return cached end
    local id = ns.NpcIDFromGUID(guid)
    local result = (id and ns.byID[id]) and id or false
    guidRare[guid] = result
    return result
end

local function CountDeath(guid)
    if recorded[guid] then return end
    local id = RareIDForGUID(guid)
    if not id then return end
    recorded[guid] = true
    damagedAt[guid] = nil
    ns.MarkKilled(id, false)
end

-- Resolved at login: newer engines moved the global into C_CombatLog.
local GetCLEUInfo

local function OnCombatLog()
    local _, sub, _, srcGUID, _, srcFlags, _, dstGUID = GetCLEUInfo()
    if sub == "PARTY_KILL" then
        if srcFlags and band and band(srcFlags, AFFILIATION_GROUP) ~= 0 then
            CountDeath(dstGUID)
        end
    elseif sub == "UNIT_DIED" then
        local t = damagedAt[dstGUID]
        if t then
            if GetTime() - t <= RECENT_DAMAGE_WINDOW then CountDeath(dstGUID) end
            damagedAt[dstGUID] = nil
        end
    elseif DAMAGE_EVENTS[sub] then
        if srcGUID == ns.playerGUID or (srcFlags and band and band(srcFlags, AFFILIATION_MINE) ~= 0) then
            if RareIDForGUID(dstGUID) then damagedAt[dstGUID] = GetTime() end
        end
    end
end

-- Backup detection that doesn't need the combat log: watch the rare through your target,
-- focus and mouseover. While it's alive and you (or your pet) are on its threat list, it
-- counts as engaged; if it is then seen dead and not tapped by someone else, it's a kill.
-- Everything is pcall'd because some clients restrict unit info during combat.
local engagedAt = {}    -- guid -> GetTime() we were last seen on a tracked rare's threat list

local function WatchUnit(unit)
    local guid = UnitGUID(unit)
    if not guid or UnitIsPlayer(unit) then return end
    if not RareIDForGUID(guid) then return end
    if UnitIsDead(unit) then
        local t = engagedAt[guid]
        if t and GetTime() - t <= RECENT_DAMAGE_WINDOW and not (UnitIsTapDenied and UnitIsTapDenied(unit)) then
            engagedAt[guid] = nil
            CountDeath(guid)
        end
    elseif UnitThreatSituation and (UnitThreatSituation("player", unit)
            or (UnitExists("pet") and UnitThreatSituation("pet", unit))) then
        engagedAt[guid] = GetTime()
    end
end

function ns.WatchUnit(unit)
    pcall(WatchUnit, unit)
end

-- Out of combat: drop stale caches so they never grow unbounded.
local function PruneCombatCaches()
    local now = GetTime()
    for guid, t in pairs(damagedAt) do
        if now - t > RECENT_DAMAGE_WINDOW then damagedAt[guid] = nil end
    end
    for guid, t in pairs(engagedAt) do
        if now - t > RECENT_DAMAGE_WINDOW then engagedAt[guid] = nil end
    end
    -- The rare may have died right as combat ended; check what you're looking at once more.
    ns.WatchUnit("target")
    wipe(guidRare)
    wipe(recorded)
end

-- The rare list changed (new IDs); the GUID cache may hold stale "false" answers.
function ns.InvalidateGUIDCache()
    wipe(guidRare)
end

--------------------------------------------------------------------------------------------
-- Discovered rares
--------------------------------------------------------------------------------------------

local function CheckUnitForDiscovery(unit)
    if not UnitExists(unit) or UnitIsPlayer(unit) then return end
    local c = UnitClassification(unit)
    if c ~= "rare" and c ~= "rareelite" then return end
    local id = ns.NpcIDFromGUID(UnitGUID(unit))
    if not id or ns.byID[id] or ns.db.discovered[id] then return end

    local mapID, x, y = ns.GetPlayerPosition()
    local zone = ns.GetMapName(mapID) or GetRealZoneText() or "Unknown"
    local level = UnitLevel(unit)
    local entry = {
        npcID = id,
        name = UnitName(unit) or ("NPC " .. id),
        minLevel = level, maxLevel = level,
        classification = c,
        zone = zone,
        uiMapID = mapID,
        spawns = (x and y) and { { floor(x * 10 + 0.5) / 10, floor(y * 10 + 0.5) / 10 } } or {},
        discovered = true,
        discoveredAt = time(),
    }
    ns.db.discovered[id] = entry
    Print(format("Discovered rare |cffffffff%s|r (npcID %d, level %s) in %s, uiMapID %s at %s",
        entry.name, id, level and level > 0 and level or "??", zone, tostring(mapID),
        (x and y) and format("%.1f, %.1f", x, y) or "unknown position"))
    ns.InvalidateGUIDCache()
    ns.AddRare(entry)
end

local function ListDiscovered()
    local list = {}
    for _, r in pairs(ns.db.discovered) do list[#list + 1] = r end
    if #list == 0 then
        Print("No discovered rares yet. Target or mouse over a rare that isn't on the list.")
        return
    end
    sort(list, function(a, b) return a.npcID < b.npcID end)
    Print(#list .. " discovered rare(s). Data.lua lines:")
    for _, r in ipairs(list) do
        local s = r.spawns and r.spawns[1]
        DEFAULT_CHAT_FRAME:AddMessage(format(
            '{ npcID = %d, name = "%s", minLevel = %s, maxLevel = %s, classification = "%s", zone = "%s", uiMapID = %s, spawns = { %s }, verified = false },',
            r.npcID, r.name, tostring(r.minLevel), tostring(r.maxLevel), r.classification or "rare",
            r.zone or "Unknown", tostring(r.uiMapID),
            s and format("{ %.1f, %.1f }", s[1], s[2]) or ""))
    end
end

--------------------------------------------------------------------------------------------
-- Waypoints
--------------------------------------------------------------------------------------------

-- Spawn entries are { x, y [, uiMapID] }; a missing uiMapID means the rare's own uiMapID,
-- false means "unknown map".
function ns.SpawnMap(rare, spawn)
    local m = spawn[3]
    if m == nil then return rare.uiMapID end
    return m or nil
end

-- Nearest spawn on the player's current map, else the first spawn.
function ns.BestSpawn(rare)
    local spawns = rare.spawns
    if not spawns or #spawns == 0 then return nil end
    local mapID, px, py = ns.GetPlayerPosition()
    if mapID and px then
        local best, bestD
        for _, s in ipairs(spawns) do
            if ns.SpawnMap(rare, s) == mapID then
                local dx, dy = s[1] - px, s[2] - py
                local d = dx * dx + dy * dy
                if not bestD or d < bestD then best, bestD = s, d end
            end
        end
        if best then return best end
    end
    return spawns[1]
end

function ns.HasTomTom()
    return TomTom ~= nil and type(TomTom.AddWaypoint) == "function"
end

function ns.SetWaypoint(rare)
    local s = ns.BestSpawn(rare)
    if not s then
        Print(rare.name .. ": no known coordinates.")
        return
    end
    local mapID = ns.SpawnMap(rare, s)
    if ns.HasTomTom() and mapID then
        local ok = pcall(TomTom.AddWaypoint, TomTom, mapID, s[1] / 100, s[2] / 100, {
            title = rare.name, from = ns.TITLE,
        })
        if ok then
            Print(format("Waypoint set: %s (%.1f, %.1f)", rare.name, s[1], s[2]))
            return
        end
    end
    Print(format("%s — %s %.1f, %.1f", rare.name, rare.zone or "?", s[1], s[2]))
end

--------------------------------------------------------------------------------------------
-- Quest snapshot debug helper
--------------------------------------------------------------------------------------------

local function GetCompletedQuestSet()
    local set = {}
    if C_QuestLog and C_QuestLog.GetAllCompletedQuestIDs then
        local ids = C_QuestLog.GetAllCompletedQuestIDs()
        if ids then for _, id in ipairs(ids) do set[id] = true end end
        return set
    end
    if GetQuestsCompleted then
        local t = {}
        local ret = GetQuestsCompleted(t)
        if type(ret) == "table" then t = ret end
        for id, done in pairs(t) do if done then set[id] = true end end
    end
    return set
end

local function QuestSnap()
    local set = GetCompletedQuestSet()
    local n = 0
    for _ in pairs(set) do n = n + 1 end
    ns.cdb.questSnap = { time = time(), ids = set }
    Print(format("Saved snapshot of %d completed quests. Kill something, then /bbhl questdiff.", n))
end

local function QuestDiff()
    local snap = ns.cdb.questSnap
    if not snap then Print("No snapshot yet. Use /bbhl questsnap first.") return end
    local now, new = GetCompletedQuestSet(), {}
    for id in pairs(now) do
        if not snap.ids[id] then new[#new + 1] = id end
    end
    sort(new)
    if #new == 0 then
        Print("No newly completed quest IDs since " .. ns.FormatTime(snap.time) .. ".")
    else
        Print(format("%d quest ID(s) completed since %s: %s", #new, ns.FormatTime(snap.time), table.concat(new, ", ")))
    end
end

--------------------------------------------------------------------------------------------
-- Slash commands
--------------------------------------------------------------------------------------------

local function Help()
    Print("commands:")
    local lines = {
        "/bbhl — toggle the window (also /hitlist)",
        "/bbhl rescan — rescan the Questie database",
        "/bbhl discovered — list rares found in-game that aren't in the data",
        "/bbhl questsnap — snapshot completed quest IDs",
        "/bbhl questdiff — show quest IDs completed since the snapshot",
        "/bbhl reset — reset window position and size",
        "/bbhl minimap — show/hide the minimap button",
        "/bbhl discord — the link to our Discord: bug reports, ideas, help and release notes",
        "/bbhl help — this help",
    }
    for _, l in ipairs(lines) do DEFAULT_CHAT_FRAME:AddMessage("   " .. l) end
end

-- Key binding (Bindings.xml). Shows up under Key Bindings > AddOns > BB's Hit List, where a
-- keyboard key or a controller button can be assigned.
BINDING_HEADER_BBSHITLIST = "BB's Hit List"
BINDING_NAME_BBSHITLIST_TOGGLE = "Open / close the checklist"
function BBsHitList_Toggle()
    ns.UI:Toggle()
end

SLASH_BBSHITLIST1 = "/bbhl"
SLASH_BBSHITLIST2 = "/hitlist"
SlashCmdList.BBSHITLIST = function(msg)
    local cmd = (msg or ""):lower():match("^%s*(%S*)")
    if cmd == "" then
        ns.UI:Toggle()
    elseif cmd == "rescan" then
        ns.QuestieSource.Rescan()
    elseif cmd == "discovered" then
        ListDiscovered()
    elseif cmd == "questsnap" then
        QuestSnap()
    elseif cmd == "questdiff" then
        QuestDiff()
    elseif cmd == "minimap" then
        ns.MinimapButton.Toggle()
    elseif cmd == "discord" then
        ns.Discord.Show()
    elseif cmd == "reset" then
        ns.UI:ResetPosition()
        Print("Window position reset.")
    else
        Help()
    end
end

--------------------------------------------------------------------------------------------
-- Events
--------------------------------------------------------------------------------------------

local events = CreateFrame("Frame")
ns.eventFrame = events

local handlers = {}

function handlers.ADDON_LOADED(name)
    if name ~= ADDON_NAME then return end
    events:UnregisterEvent("ADDON_LOADED")
    InitSavedVariables()
end

function handlers.PLAYER_LOGIN()
    ns.playerGUID = UnitGUID("player")
    -- Show the built-in list immediately; QuestieSource replaces it once Questie is ready
    -- (or right away from a valid cache).
    ns.SetRares(ns.FallbackData, "fallback")
    ns.QuestieSource.Start()
    ns.MinimapButton.Init()
    ns.Discord.Init()

    GetCLEUInfo = CombatLogGetCurrentEventInfo
        or (C_CombatLog and C_CombatLog.GetCurrentEventInfo)
    if not (GetCLEUInfo and pcall(events.RegisterEvent, events, "COMBAT_LOG_EVENT_UNFILTERED")) then
        GetCLEUInfo = nil
        -- Say it once (per account), not on every login.
        if not ns.db.noCombatLogNoticeShown then
            ns.db.noCombatLogNoticeShown = true
            Print("Combat log isn't available on this client; kills are detected from your target instead.")
        end
    end
    -- Combat-log-free backup detection (always on; harmless alongside the combat log).
    for _, ev in ipairs({ "UNIT_HEALTH", "UNIT_FLAGS", "UNIT_THREAT_LIST_UPDATE" }) do
        if events.RegisterUnitEvent then
            pcall(events.RegisterUnitEvent, events, ev, "target", "focus")
        else
            pcall(events.RegisterEvent, events, ev)
        end
    end
    events:RegisterEvent("PLAYER_REGEN_ENABLED")
    events:RegisterEvent("PLAYER_TARGET_CHANGED")
    events:RegisterEvent("UPDATE_MOUSEOVER_UNIT")
    events:RegisterEvent("ZONE_CHANGED_NEW_AREA")
end

handlers.COMBAT_LOG_EVENT_UNFILTERED = OnCombatLog
handlers.PLAYER_REGEN_ENABLED = PruneCombatCaches

local function OnUnitChanged(unit)
    if unit == "target" or unit == "focus" or unit == "mouseover" then ns.WatchUnit(unit) end
end
handlers.UNIT_HEALTH = OnUnitChanged
handlers.UNIT_FLAGS = OnUnitChanged
handlers.UNIT_THREAT_LIST_UPDATE = OnUnitChanged

function handlers.PLAYER_TARGET_CHANGED()
    CheckUnitForDiscovery("target")
    ns.WatchUnit("target")
end

function handlers.UPDATE_MOUSEOVER_UNIT()
    CheckUnitForDiscovery("mouseover")
    ns.WatchUnit("mouseover")
end

-- The current zone sorts to the top, so re-sort on zone change. When the window is hidden
-- this only marks the list dirty; it's rebuilt the next time the window opens.
function handlers.ZONE_CHANGED_NEW_AREA()
    ns.RefreshUI()
end

events:SetScript("OnEvent", function(_, event, ...)
    local h = handlers[event]
    if h then h(...) end
end)
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_LOGIN")
