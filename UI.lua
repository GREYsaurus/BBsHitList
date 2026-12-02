-- BB's Hit List - window, rows, tooltips, filters, right-click menu.

local _, ns = ...

local UI = {}
ns.UI = UI

local ipairs, pairs, format, sort = ipairs, pairs, string.format, table.sort

--------------------------------------------------------------------------------------------
-- Style
--------------------------------------------------------------------------------------------

local FONT = "Fonts\\ARIALN.TTF"
local ROW_H = 20
local MIN_W, MIN_H, MAX_W, MAX_H = 420, 240, 1000, 1400

local C = {
    bg     = { 0.035, 0.035, 0.045, 0.92 },
    border = { 1, 1, 1, 0.09 },
    bar    = { 1, 1, 1, 0.03 },
    header = { 1, 1, 1, 0.045 },
    field  = { 1, 1, 1, 0.05 },
    text   = { 0.82, 0.82, 0.84 },
    muted  = { 0.52, 0.53, 0.56 },
    dim    = { 0.42, 0.42, 0.45 },
    accent = { 0.37, 0.83, 0.69 },
}

local CHECK_TEXTURE = "Interface\\RaidFrame\\ReadyCheck-Ready"

-- Our own tooltip. On Forever, showing GameTooltip from addon code can taint the game's
-- controller UI (Questie hit this too), so the addon never touches GameTooltip.
local Tip = CreateFrame("GameTooltip", "BBsHitListTooltip", UIParent, "GameTooltipTemplate")
ns.Tooltip = Tip

local font12 = CreateFont("BBsHitListFont12")
font12:SetFont(FONT, 12, "")
font12:SetTextColor(C.text[1], C.text[2], C.text[3])

local function AddBorder(f, color)
    color = color or C.border
    local function edge(p1, p2, w, h)
        local t = f:CreateTexture(nil, "BORDER")
        t:SetColorTexture(color[1], color[2], color[3], color[4])
        t:SetPoint(p1)
        t:SetPoint(p2)
        if w then t:SetWidth(w) end
        if h then t:SetHeight(h) end
        return t
    end
    edge("TOPLEFT", "TOPRIGHT", nil, 1)
    edge("BOTTOMLEFT", "BOTTOMRIGHT", nil, 1)
    edge("TOPLEFT", "BOTTOMLEFT", 1, nil)
    edge("TOPRIGHT", "BOTTOMRIGHT", 1, nil)
end

local function Fill(f, color, layer)
    local t = f:CreateTexture(nil, layer or "BACKGROUND")
    t:SetAllPoints()
    t:SetColorTexture(color[1], color[2], color[3], color[4] or 1)
    return t
end

local function FS(parent, size, color, justify)
    local s = parent:CreateFontString(nil, "OVERLAY")
    s:SetFont(FONT, size or 12, "")
    color = color or C.text
    s:SetTextColor(color[1], color[2], color[3])
    s:SetJustifyH(justify or "LEFT")
    s:SetWordWrap(false)
    return s
end

local function FlatButton(parent, label, width, height)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(width, height or 20)
    b.bg = Fill(b, C.field)
    AddBorder(b)
    local hl = b:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints()
    hl:SetColorTexture(1, 1, 1, 0.06)
    b.label = FS(b, 12, C.muted, "CENTER")
    b.label:SetPoint("CENTER")
    b.label:SetText(label)
    function b:SetActive(on)
        local c = on and C.accent or C.muted
        self.label:SetTextColor(c[1], c[2], c[3])
        if on then
            self.bg:SetColorTexture(C.accent[1], C.accent[2], C.accent[3], 0.14)
        else
            self.bg:SetColorTexture(C.field[1], C.field[2], C.field[3], C.field[4])
        end
    end
    return b
end

--------------------------------------------------------------------------------------------
-- Filtering / list building
--------------------------------------------------------------------------------------------

local function CurrentZoneMatcher()
    local maps = {}
    local mapID = C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")
    if mapID then
        maps[mapID] = true
        local info = C_Map.GetMapInfo and C_Map.GetMapInfo(mapID)
        if info and info.parentMapID then maps[info.parentMapID] = true end
    end
    local zoneText = GetRealZoneText and GetRealZoneText() or nil
    -- Strict: the rare's own zone is the player's zone (used to float that zone to the top).
    local function isHomeZone(rare)
        return (rare.zone ~= nil and rare.zone == zoneText)
            or (rare.uiMapID ~= nil and maps[rare.uiMapID] == true)
    end
    -- Loose: any of the rare's spawns is on the player's map (used by the "Current zone" filter).
    local function hasSpawnHere(rare)
        if isHomeZone(rare) then return true end
        for _, s in ipairs(rare.spawns or {}) do
            local m = ns.SpawnMap(rare, s)
            if m and maps[m] then return true end
        end
        return false
    end
    return hasSpawnHere, isHomeZone
end

local function SortLevel(r)
    local l = r.minLevel
    if not l or l < 1 then return 99 end
    return l
end

function UI:BuildItems()
    local settings, collapsed = ns.db.settings, ns.db.collapsed
    local search = (self.searchText or ""):lower()
    local hasSpawnHere, isHomeZone = CurrentZoneMatcher()
    local inZone = settings.currentZoneOnly and hasSpawnHere or nil

    local groups, order = {}, {}
    local allKilled, allTotal = 0, 0
    for _, r in ipairs(ns.rares) do
        if not inZone or inZone(r) then
            local zone = r.zone or "Unknown"
            local g = groups[zone]
            if not g then
                g = { zone = zone, rares = {}, killed = 0, total = 0, minLevel = 999 }
                groups[zone] = g
                order[#order + 1] = g
            end
            local killed = ns.GetKill(r.npcID) ~= nil
            g.total = g.total + 1
            allTotal = allTotal + 1
            if killed then
                g.killed = g.killed + 1
                allKilled = allKilled + 1
            end
            local lvl = SortLevel(r)
            if lvl < g.minLevel then g.minLevel = lvl end
            if not g.isCurrent and isHomeZone(r) then g.isCurrent = true end

            local match = search == ""
                or (r.name and r.name:lower():find(search, 1, true))
                or zone:lower():find(search, 1, true)
            if match and not (settings.hideKilled and killed) then
                g.rares[#g.rares + 1] = r
            end
        end
    end

    sort(order, function(a, b)
        -- The zone the player is standing in always comes first.
        if (a.isCurrent or false) ~= (b.isCurrent or false) then return a.isCurrent == true end
        if a.minLevel ~= b.minLevel then return a.minLevel < b.minLevel end
        return a.zone < b.zone
    end)

    local items = {}
    for _, g in ipairs(order) do
        if #g.rares > 0 then
            local isCollapsed = collapsed[g.zone] and search == ""
            items[#items + 1] = { kind = "zone", zone = g.zone, killed = g.killed, total = g.total,
                                  collapsed = isCollapsed, isCurrent = g.isCurrent }
            if not isCollapsed then
                sort(g.rares, function(a, b)
                    local la, lb = SortLevel(a), SortLevel(b)
                    if la ~= lb then return la < lb end
                    return (a.name or "") < (b.name or "")
                end)
                for _, r in ipairs(g.rares) do
                    items[#items + 1] = { kind = "rare", rare = r }
                end
            end
        end
    end
    return items, allKilled, allTotal
end

--------------------------------------------------------------------------------------------
-- Rows (shared by ScrollBox and FauxScrollFrame paths)
--------------------------------------------------------------------------------------------

local function SetupRow(b)
    b.bbSetup = true
    b:SetHeight(ROW_H)
    b:RegisterForClicks("LeftButtonUp", "RightButtonUp")

    b.bg = b:CreateTexture(nil, "BACKGROUND")
    b.bg:SetAllPoints()
    b.bg:SetColorTexture(0, 0, 0, 0)

    local hl = b:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints()
    hl:SetColorTexture(1, 1, 1, 0.05)

    -- Controller selection: faint accent fill + 2px accent bar on the left.
    b.sel = b:CreateTexture(nil, "BORDER")
    b.sel:SetAllPoints()
    b.sel:SetColorTexture(C.accent[1], C.accent[2], C.accent[3], 0.12)
    b.selBar = b:CreateTexture(nil, "ARTWORK")
    b.selBar:SetPoint("TOPLEFT")
    b.selBar:SetPoint("BOTTOMLEFT")
    b.selBar:SetWidth(2)
    b.selBar:SetColorTexture(C.accent[1], C.accent[2], C.accent[3], 1)
    b.sel:Hide()
    b.selBar:Hide()

    b.check = b:CreateTexture(nil, "ARTWORK")
    b.check:SetSize(12, 12)
    b.check:SetPoint("LEFT", 8, 0)
    b.check:SetTexture(CHECK_TEXTURE)
    if b.check.SetDesaturated then b.check:SetDesaturated(true) end
    b.check:SetVertexColor(C.accent[1], C.accent[2], C.accent[3])

    b.arrow = FS(b, 12, C.accent, "CENTER")
    b.arrow:SetPoint("LEFT", 6, 0)
    b.arrow:SetWidth(12)

    b.when = FS(b, 11, C.muted, "RIGHT")
    b.when:SetPoint("RIGHT", -8, 0)
    b.when:SetWidth(100)

    b.coords = FS(b, 11, C.muted, "RIGHT")
    b.coords:SetPoint("RIGHT", b.when, "LEFT", -6, 0)
    b.coords:SetWidth(70)

    b.tag = FS(b, 11, C.muted, "LEFT")
    b.tag:SetPoint("RIGHT", b.coords, "LEFT", -6, 0)
    b.tag:SetWidth(62)

    b.level = FS(b, 12, C.muted, "RIGHT")
    b.level:SetPoint("RIGHT", b.tag, "LEFT", -8, 0)
    b.level:SetWidth(40)

    b.name = FS(b, 12, C.text, "LEFT")
    b.name:SetPoint("LEFT", 26, 0)
    b.name:SetPoint("RIGHT", b.level, "LEFT", -6, 0)

    b.count = FS(b, 11, C.muted, "RIGHT")
    b.count:SetPoint("RIGHT", -8, 0)

    b:SetScript("OnClick", function(self, button) UI:OnRowClick(self, button) end)
    b:SetScript("OnEnter", function(self)
        -- With the controller's soft cursor, hovering a row also selects it, so the
        -- face buttons act on whatever the cursor points at.
        if ns.Gamepad and ns.Gamepad.active and self.item then
            ns.Gamepad:SelectItem(self.item, true)
        end
        UI:ShowTooltip(self)
    end)
    b:SetScript("OnLeave", function() Tip:Hide() end)
end

local function SetColor(fs, c, a)
    fs:SetTextColor(c[1], c[2], c[3], a or 1)
end

function UI.SetRowSelected(b, on)
    b.sel:SetShown(on)
    b.selBar:SetShown(on)
end

local function InitRow(b, item)
    b.item = item
    UI.SetRowSelected(b, ns.Gamepad ~= nil and ns.Gamepad:IsSelected(item))
    if item.kind == "zone" then
        b.bg:SetColorTexture(C.header[1], C.header[2], C.header[3], C.header[4])
        b.check:Hide()
        b.arrow:Show()
        b.arrow:SetText(item.collapsed and "+" or "–")
        b.name:SetPoint("LEFT", 24, 0)
        b.name:SetPoint("RIGHT", b.count, "LEFT", -6, 0)
        if item.isCurrent then
            b.name:SetText(item.zone .. "  |cff6b6c72· you are here|r")
        else
            b.name:SetText(item.zone)
        end
        SetColor(b.name, C.accent)
        b.count:Show()
        b.count:SetText(format("%d / %d", item.killed, item.total))
        SetColor(b.count, item.killed == item.total and C.accent or C.muted)
        b.level:SetText("")
        b.tag:SetText("")
        b.coords:SetText("")
        b.when:SetText("")
        return
    end

    local r = item.rare
    local kill = ns.GetKill(r.npcID)
    b.bg:SetColorTexture(0, 0, 0, 0)
    b.arrow:Hide()
    b.count:Hide()
    b.name:SetPoint("LEFT", 26, 0)
    b.name:SetPoint("RIGHT", b.level, "LEFT", -6, 0)

    local nameText = r.name or ("NPC " .. r.npcID)
    if r.discovered then nameText = nameText .. " |cff" .. ns.ACCENT_HEX .. "•|r" end
    b.name:SetText(nameText)
    b.level:SetText(ns.FormatLevel(r))
    b.tag:SetText(ns.ClassificationLabel(r.classification))
    local s = r.spawns and r.spawns[1]
    b.coords:SetText(s and format("%.1f, %.1f", s[1], s[2]) or "—")

    if kill then
        b.check:Show()
        b.check:SetAlpha(kill.manual and 0.35 or 1)
        b.when:SetText(ns.FormatTime(kill.time))
        SetColor(b.name, C.dim)
        SetColor(b.level, C.dim)
        SetColor(b.tag, C.dim)
        SetColor(b.coords, C.dim)
        SetColor(b.when, C.dim)
    else
        b.check:Hide()
        b.when:SetText("")
        SetColor(b.name, C.text)
        SetColor(b.level, C.muted)
        SetColor(b.tag, r.classification == "rareelite" and C.text or C.muted)
        SetColor(b.coords, C.muted)
    end
end

--------------------------------------------------------------------------------------------
-- Tooltip
--------------------------------------------------------------------------------------------

-- beside = true pins the tooltip to the window's right edge (controller selection), so it
-- doesn't jump around as the selection scrolls.
function UI:ShowTooltip(b, beside)
    local item = b.item
    if not item then return end
    local pad = ns.Gamepad and ns.Gamepad.active
    if beside then
        Tip:SetOwner(self.frame, "ANCHOR_NONE")
        Tip:ClearAllPoints()
        Tip:SetPoint("TOPLEFT", self.frame, "TOPRIGHT", 4, 0)
    else
        Tip:SetOwner(b, "ANCHOR_RIGHT")
    end
    if item.kind == "zone" then
        Tip:AddLine(item.zone, C.accent[1], C.accent[2], C.accent[3])
        Tip:AddLine(format("%d of %d killed", item.killed, item.total), 0.8, 0.8, 0.8)
        Tip:AddLine((pad and "A" or "Click") .. " to " .. (item.collapsed and "expand" or "collapse"), 0.5, 0.5, 0.5)
        Tip:Show()
        return
    end

    local r = item.rare
    local W, M = 0.9, 0.6
    Tip:AddLine(r.name, C.accent[1], C.accent[2], C.accent[3])
    Tip:AddDoubleLine("Level", ns.FormatLevel(r), M, M, M, W, W, W)
    Tip:AddDoubleLine("Type", ns.ClassificationLabel(r.classification), M, M, M, W, W, W)
    Tip:AddDoubleLine("Zone", r.zone or "Unknown", M, M, M, W, W, W)
    Tip:AddDoubleLine("NPC ID", tostring(r.npcID), M, M, M, W, W, W)

    local spawns = r.spawns or {}
    if #spawns > 0 then
        Tip:AddLine(" ")
        Tip:AddLine(format("Known spawns (%d):", #spawns), M, M, M)
        local limit = 15
        for i, s in ipairs(spawns) do
            if i > limit then
                Tip:AddLine(format("  … and %d more", #spawns - limit), M, M, M)
                break
            end
            local m = ns.SpawnMap(r, s)
            local where = ""
            if m ~= r.uiMapID then where = "  " .. (ns.GetMapName(m) or "other map") end
            Tip:AddLine(format("  %.1f, %.1f%s", s[1], s[2], where), W, W, W)
        end
    else
        Tip:AddLine("No known coordinates", M, M, M)
    end

    Tip:AddLine(" ")
    local kill = ns.GetKill(r.npcID)
    if kill then
        Tip:AddDoubleLine("Killed", ns.FormatTime(kill.time), M, M, M, C.accent[1], C.accent[2], C.accent[3])
        Tip:AddLine(kill.manual and "Marked manually" or "Detected automatically", M, M, M)
    else
        Tip:AddLine("Not killed yet", M, M, M)
    end
    if r.discovered then
        Tip:AddLine("Discovered in-game (not in the data source)", C.accent[1], C.accent[2], C.accent[3])
    end
    if ns.dataSource == "fallback" and not r.discovered then
        Tip:AddLine("Built-in list: coordinates are approximate", M, M, M)
    end

    Tip:AddLine(" ")
    local select = pad and "A" or "Left-click"
    if ns.HasTomTom() then
        Tip:AddLine(select .. ": set TomTom waypoint", 0.5, 0.5, 0.5)
    else
        Tip:AddLine("TomTom isn't installed — " .. select .. " prints coordinates", 0.5, 0.5, 0.5)
    end
    if pad then
        Tip:AddLine("X: " .. (kill and "unmark" or "mark as killed"), 0.5, 0.5, 0.5)
    else
        Tip:AddLine("Right-click: options", 0.5, 0.5, 0.5)
    end
    Tip:Show()
end

--------------------------------------------------------------------------------------------
-- Right-click menu (own flat frame; no UIDropDownMenu)
--------------------------------------------------------------------------------------------

local menu

local function CreateMenu()
    menu = CreateFrame("Frame", "BBsHitListMenu", UIParent)
    menu:SetFrameStrata("DIALOG")
    menu:SetClampedToScreen(true)
    menu:SetSize(210, 8 + 3 * 20)
    Fill(menu, { 0.06, 0.06, 0.07, 0.97 })
    AddBorder(menu)
    menu:Hide()
    menu.buttons = {}
    local labels = { "Mark as killed (before install)", "Unmark", "Set waypoint" }
    for i, label in ipairs(labels) do
        local b = CreateFrame("Button", nil, menu)
        b:SetPoint("TOPLEFT", 4, -4 - (i - 1) * 20)
        b:SetPoint("TOPRIGHT", -4, -4 - (i - 1) * 20)
        b:SetHeight(20)
        local hl = b:CreateTexture(nil, "HIGHLIGHT")
        hl:SetAllPoints()
        hl:SetColorTexture(1, 1, 1, 0.07)
        b.label = FS(b, 12, C.text, "LEFT")
        b.label:SetPoint("LEFT", 8, 0)
        b.label:SetText(label)
        b.index = i
        b:SetScript("OnClick", function(self)
            local r = menu.rare
            menu:Hide()
            if not r then return end
            if self.index == 1 then
                ns.MarkKilled(r.npcID, true)
            elseif self.index == 2 then
                ns.Unmark(r.npcID)
            else
                ns.SetWaypoint(r)
            end
        end)
        menu.buttons[i] = b
    end
    -- Close when clicking anywhere else (event only registered while the menu is open).
    menu:SetScript("OnShow", function(self) pcall(self.RegisterEvent, self, "GLOBAL_MOUSE_DOWN") end)
    menu:SetScript("OnHide", function(self) self:UnregisterAllEvents() end)
    menu:SetScript("OnEvent", function(self)
        if not self:IsMouseOver() then self:Hide() end
    end)
    tinsert(UISpecialFrames, "BBsHitListMenu")
end

local function SetMenuButtonEnabled(b, enabled)
    b:SetEnabled(enabled)
    local c = enabled and C.text or C.dim
    b.label:SetTextColor(c[1], c[2], c[3])
end

function UI:OpenMenu(rare)
    if not menu then CreateMenu() end
    menu.rare = rare
    local killed = ns.GetKill(rare.npcID) ~= nil
    SetMenuButtonEnabled(menu.buttons[1], true)
    menu.buttons[1].label:SetText(killed and "Mark as killed (manual, now)" or "Mark as killed (before install)")
    SetMenuButtonEnabled(menu.buttons[2], killed)
    SetMenuButtonEnabled(menu.buttons[3], rare.spawns ~= nil and #rare.spawns > 0)
    local x, y = GetCursorPosition()
    local scale = UIParent:GetEffectiveScale()
    menu:ClearAllPoints()
    menu:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x / scale + 2, y / scale - 2)
    menu:Show()
end

function UI:OnRowClick(b, button)
    local item = b.item
    if not item then return end
    if item.kind == "zone" then
        ns.db.collapsed[item.zone] = (not ns.db.collapsed[item.zone]) or nil
        self:Rebuild()
    elseif button == "RightButton" then
        self:OpenMenu(item.rare)
    else
        ns.SetWaypoint(item.rare)
    end
end

--------------------------------------------------------------------------------------------
-- Scrolling list: ScrollBox when available, FauxScrollFrame otherwise
--------------------------------------------------------------------------------------------

local function CreateScrollBoxList(parent)
    if not (CreateScrollBoxListLinearView and ScrollUtil and ScrollUtil.InitScrollBoxListWithScrollBar
            and CreateDataProvider) then
        return nil
    end
    local ok, list = pcall(function()
        local box = CreateFrame("Frame", nil, parent, "WowScrollBoxList")
        box:SetPoint("TOPLEFT")
        box:SetPoint("BOTTOMRIGHT", -14, 0)
        local bar = CreateFrame("EventFrame", nil, parent, "MinimalScrollBar")
        bar:SetPoint("TOPLEFT", box, "TOPRIGHT", 4, -2)
        bar:SetPoint("BOTTOMLEFT", box, "BOTTOMRIGHT", 4, 2)
        local view = CreateScrollBoxListLinearView()
        view:SetElementExtent(ROW_H)
        view:SetElementInitializer("Button", function(b, item)
            if not b.bbSetup then SetupRow(b) end
            InitRow(b, item)
        end)
        ScrollUtil.InitScrollBoxListWithScrollBar(box, bar, view)
        return {
            rightInset = 14,
            SetItems = function(_, items)
                local retain = ScrollBoxConstants and ScrollBoxConstants.RetainScrollPosition or true
                box:SetDataProvider(CreateDataProvider(items), retain)
            end,
            -- Controller helpers (each guarded: a missing ScrollBox method just does nothing)
            ScrollToIndex = function(_, index)
                local align = ScrollBoxConstants and ScrollBoxConstants.AlignNearest
                pcall(box.ScrollToElementDataIndex, box, index, align)
            end,
            ForEachFrame = function(_, fn)
                if box.ForEachFrame then box:ForEachFrame(fn) end
            end,
            FindFrame = function(_, item)
                if not box.FindFrame then return nil end
                local ok, f = pcall(box.FindFrame, box, item)
                return ok and f or nil
            end,
        }
    end)
    return ok and list or nil
end

local function CreateFauxList(parent)
    local scroll = CreateFrame("ScrollFrame", "BBsHitListFauxScroll", parent, "FauxScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT")
    scroll:SetPoint("BOTTOMRIGHT", -22, 0)
    local rows, items = {}, {}
    local list = { rightInset = 22 }

    local function Update()
        local visible = math.max(1, math.floor(scroll:GetHeight() / ROW_H))
        for i = #rows + 1, visible do
            local b = CreateFrame("Button", nil, parent)
            SetupRow(b)
            b:SetPoint("TOPLEFT", scroll, "TOPLEFT", 0, -(i - 1) * ROW_H)
            b:SetPoint("RIGHT", scroll, "RIGHT", 0, 0)
            rows[i] = b
        end
        FauxScrollFrame_Update(scroll, #items, visible, ROW_H)
        local offset = FauxScrollFrame_GetOffset(scroll)
        for i, b in ipairs(rows) do
            local item = (i <= visible) and items[offset + i]
            if item then
                InitRow(b, item)
                b:Show()
            else
                b.item = nil
                b:Hide()
            end
        end
    end

    scroll:SetScript("OnVerticalScroll", function(self, delta)
        FauxScrollFrame_OnVerticalScroll(self, delta, ROW_H, Update)
    end)
    scroll:SetScript("OnSizeChanged", Update)
    function list:SetItems(newItems)
        items = newItems
        Update()
    end
    function list:ScrollToIndex(index)
        local visible = math.max(1, math.floor(scroll:GetHeight() / ROW_H))
        local offset = FauxScrollFrame_GetOffset(scroll)
        local newOffset
        if index <= offset then
            newOffset = index - 1
        elseif index > offset + visible then
            newOffset = index - visible
        end
        local bar = scroll.ScrollBar or _G[scroll:GetName() .. "ScrollBar"]
        if newOffset and bar then
            bar:SetValue(math.max(0, newOffset) * ROW_H)
            Update()
        end
    end
    function list:ForEachFrame(fn)
        for _, b in ipairs(rows) do
            if b:IsShown() and b.item then fn(b) end
        end
    end
    function list:FindFrame(item)
        for _, b in ipairs(rows) do
            if b:IsShown() and b.item == item then return b end
        end
    end
    return list
end

--------------------------------------------------------------------------------------------
-- Window
--------------------------------------------------------------------------------------------

local function SavePosition(f)
    local point, _, relPoint, x, y = f:GetPoint()
    local w = ns.db.window
    w.point, w.relPoint, w.x, w.y = point, relPoint, x, y
    w.width, w.height = f:GetWidth(), f:GetHeight()
end

local function ApplyPosition(f)
    local w = ns.db.window
    f:ClearAllPoints()
    if w.point then
        f:SetPoint(w.point, UIParent, w.relPoint or w.point, w.x or 0, w.y or 0)
    else
        f:SetPoint("CENTER")
    end
    f:SetSize(w.width or 480, w.height or 540)
end

function UI:Create()
    if self.frame then return end
    local f = CreateFrame("Frame", "BBsHitListFrame", UIParent)
    self.frame = f
    f:SetFrameStrata("MEDIUM")
    f:SetToplevel(true)
    f:SetClampedToScreen(true)
    f:SetMovable(true)
    f:SetResizable(true)
    f:EnableMouse(true)
    if f.SetResizeBounds then
        f:SetResizeBounds(MIN_W, MIN_H, MAX_W, MAX_H)
    else
        if f.SetMinResize then f:SetMinResize(MIN_W, MIN_H) end
        if f.SetMaxResize then f:SetMaxResize(MAX_W, MAX_H) end
    end
    Fill(f, C.bg)
    AddBorder(f)
    ApplyPosition(f)
    f:Hide()
    tinsert(UISpecialFrames, "BBsHitListFrame")

    -- Title bar (drag handle)
    local title = CreateFrame("Frame", nil, f)
    title:SetPoint("TOPLEFT", 1, -1)
    title:SetPoint("TOPRIGHT", -1, -1)
    title:SetHeight(28)
    Fill(title, C.bar)
    title:EnableMouse(true)
    title:RegisterForDrag("LeftButton")
    title:SetScript("OnDragStart", function() f:StartMoving() end)
    title:SetScript("OnDragStop", function() f:StopMovingOrSizing() SavePosition(f) end)

    local logo = title:CreateTexture(nil, "ARTWORK")
    logo:SetSize(18, 18)
    logo:SetPoint("LEFT", 8, 0)
    logo:SetTexture("Interface\\AddOns\\BBsHitList\\Media\\logo")

    local titleText = FS(title, 14, C.accent)
    titleText:SetPoint("LEFT", logo, "RIGHT", 6, 0)
    titleText:SetText(ns.TITLE)

    local close = CreateFrame("Button", nil, title)
    close:SetSize(28, 28)
    close:SetPoint("RIGHT", 0, 0)
    local closeText = FS(close, 16, C.muted, "CENTER")
    closeText:SetPoint("CENTER", 0, 1)
    closeText:SetText("×")
    close:SetScript("OnEnter", function() closeText:SetTextColor(1, 1, 1) end)
    close:SetScript("OnLeave", function() SetColor(closeText, C.muted) end)
    close:SetScript("OnClick", function() f:Hide() end)
    close.bbPadClick = true

    self.totalText = FS(title, 12, C.muted, "RIGHT")
    self.totalText:SetPoint("RIGHT", close, "LEFT", -4, 0)

    -- Blurple "Discord" button next to the title (Discord.lua): the invite link, ready to copy.
    local discord = ns.Discord.MakeButton(title, 74, 18)
    discord:SetPoint("LEFT", titleText, "RIGHT", 10, 0)

    -- Toolbar: search + toggles
    local tools = CreateFrame("Frame", nil, f)
    tools:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 8, -6)
    tools:SetPoint("TOPRIGHT", title, "BOTTOMRIGHT", -8, -6)
    tools:SetHeight(22)

    local zoneBtn = FlatButton(tools, "Current zone", 92, 22)
    zoneBtn:SetPoint("RIGHT")
    local killedBtn = FlatButton(tools, "Hide killed", 82, 22)
    killedBtn:SetPoint("RIGHT", zoneBtn, "LEFT", -6, 0)
    self.zoneBtn, self.killedBtn = zoneBtn, killedBtn
    -- A on the controller clicks these when the soft cursor is over them.
    zoneBtn.bbPadClick, killedBtn.bbPadClick = true, true

    zoneBtn:SetScript("OnClick", function()
        ns.db.settings.currentZoneOnly = not ns.db.settings.currentZoneOnly
        UI:Rebuild()
    end)
    killedBtn:SetScript("OnClick", function()
        ns.db.settings.hideKilled = not ns.db.settings.hideKilled
        UI:Rebuild()
    end)

    local searchBg = CreateFrame("Frame", nil, tools)
    searchBg:SetPoint("LEFT")
    searchBg:SetPoint("RIGHT", killedBtn, "LEFT", -6, 0)
    searchBg:SetHeight(22)
    Fill(searchBg, C.field)
    AddBorder(searchBg)

    local search = CreateFrame("EditBox", "BBsHitListSearch", searchBg)
    search:SetPoint("TOPLEFT", 6, 0)
    search:SetPoint("BOTTOMRIGHT", -6, 0)
    search:SetFontObject(font12)
    search:SetAutoFocus(false)
    search:SetMaxLetters(40)
    local placeholder = FS(searchBg, 12, C.dim)
    placeholder:SetPoint("LEFT", 6, 0)
    placeholder:SetText("Search rares or zones")
    search:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    search:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    search:SetScript("OnEditFocusGained", function() placeholder:Hide() end)
    search:SetScript("OnEditFocusLost", function(self)
        if self:GetText() == "" then placeholder:Show() end
    end)
    search:SetScript("OnTextChanged", function(self)
        local text = self:GetText() or ""
        if text ~= "" then placeholder:Hide() end
        text = text:match("^%s*(.-)%s*$")
        if text ~= UI.searchText then
            UI.searchText = text
            UI:Rebuild()
        end
    end)
    self.searchText = ""
    self.search = search

    -- Status line
    self.statusText = FS(f, 11, C.muted)
    self.statusText:SetPoint("TOPLEFT", tools, "BOTTOMLEFT", 2, -6)
    self.statusText:SetPoint("TOPRIGHT", tools, "BOTTOMRIGHT", -2, -6)

    -- List area
    local listArea = CreateFrame("Frame", nil, f)
    listArea:SetPoint("TOPLEFT", 1, -(28 + 6 + 22 + 6 + 14 + 6))
    listArea:SetPoint("BOTTOMRIGHT", -4, 16)
    local sep = listArea:CreateTexture(nil, "BORDER")
    sep:SetColorTexture(C.border[1], C.border[2], C.border[3], C.border[4])
    sep:SetPoint("BOTTOMLEFT", listArea, "TOPLEFT", 0, 2)
    sep:SetPoint("BOTTOMRIGHT", listArea, "TOPRIGHT", 0, 2)
    sep:SetHeight(1)

    -- Column headers (aligned with the row layout in SetupRow), then the scrolling body.
    local HEADER_H = 18
    local columns = CreateFrame("Frame", nil, listArea)
    columns:SetPoint("TOPLEFT")
    columns:SetHeight(HEADER_H)
    local colLine = columns:CreateTexture(nil, "BORDER")
    colLine:SetColorTexture(C.border[1], C.border[2], C.border[3], C.border[4])
    colLine:SetPoint("BOTTOMLEFT")
    colLine:SetPoint("BOTTOMRIGHT")
    colLine:SetHeight(1)

    local function Col(text, justify, width)
        local s = FS(columns, 10, C.dim, justify)
        s:SetText(text:upper())
        if width then s:SetWidth(width) end
        return s
    end
    local hWhen = Col("Killed", "RIGHT", 100)
    hWhen:SetPoint("RIGHT", -8, 0)
    local hCoords = Col("Coords", "RIGHT", 70)
    hCoords:SetPoint("RIGHT", hWhen, "LEFT", -6, 0)
    local hTag = Col("Type", "LEFT", 62)
    hTag:SetPoint("RIGHT", hCoords, "LEFT", -6, 0)
    local hLevel = Col("Level", "RIGHT", 40)
    hLevel:SetPoint("RIGHT", hTag, "LEFT", -8, 0)
    local hName = Col("Rare", "LEFT")
    hName:SetPoint("LEFT", 26, 0)
    hName:SetPoint("RIGHT", hLevel, "LEFT", -6, 0)

    local listBody = CreateFrame("Frame", nil, listArea)
    listBody:SetPoint("TOPLEFT", 0, -(HEADER_H + 2))
    listBody:SetPoint("BOTTOMRIGHT")

    self.list = CreateScrollBoxList(listBody) or CreateFauxList(listBody)
    -- Match the header's width to the rows (the scrollbar takes the rest).
    columns:SetPoint("TOPRIGHT", -(self.list.rightInset or 0), 0)

    -- Resize grip
    local grip = CreateFrame("Button", nil, f)
    grip:SetSize(14, 14)
    grip:SetPoint("BOTTOMRIGHT", -2, 2)
    grip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
    grip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
    grip:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
    grip:GetNormalTexture():SetAlpha(0.5)
    grip:SetScript("OnMouseDown", function() f:StartSizing("BOTTOMRIGHT") end)
    grip:SetScript("OnMouseUp", function() f:StopMovingOrSizing() SavePosition(f) end)

    -- Controller button hints (shown only while a controller is driving the window)
    self.padHint = FS(f, 10, C.dim)
    self.padHint:SetPoint("BOTTOMLEFT", 10, 3)
    self.padHint:SetPoint("RIGHT", grip, "LEFT", -6, 0)
    self.padHint:Hide()

    f:SetScript("OnShow", function()
        if UI.dirty then UI:Rebuild() end
        UI:UpdateStatus()
        if ns.Gamepad then ns.Gamepad:OnWindowShown() end
    end)
    f:SetScript("OnHide", function()
        if menu then menu:Hide() end
        search:ClearFocus()
        Tip:Hide()
        if ns.Gamepad then ns.Gamepad:OnWindowHidden() end
    end)
end

function UI:Rebuild()
    if not self.frame or not self.frame:IsShown() then
        self.dirty = true
        return
    end
    self.dirty = false
    local settings = ns.db.settings
    self.killedBtn:SetActive(settings.hideKilled)
    self.zoneBtn:SetActive(settings.currentZoneOnly)
    local items, killed, total = self:BuildItems()
    self.totalText:SetText(format("%d / %d killed", killed, total))
    self.items = items
    self.list:SetItems(items)
    if ns.Gamepad then ns.Gamepad:OnRebuild(items) end
end

-- Called whenever data, kills or filters change. Cheap when the window is hidden.
function UI:Refresh()
    self:Rebuild()
end

function UI:UpdateStatus()
    if self.statusText then self.statusText:SetText(ns.status or "") end
end

function UI:Toggle()
    self:Create()
    if self.frame:IsShown() then
        self.frame:Hide()
    else
        self.dirty = true
        self.frame:Show()
    end
end

function UI:ResetPosition()
    local w = ns.db.window
    w.point, w.relPoint, w.x, w.y, w.width, w.height = nil, nil, nil, nil, nil, nil
    if self.frame then ApplyPosition(self.frame) end
end
