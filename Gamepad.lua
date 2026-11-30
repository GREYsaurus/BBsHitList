-- BB's Hit List - controller support.
--
-- While the checklist is open and a controller is in use, the window takes the controller's
-- buttons itself (EnableGamePadButton + OnGamePadButtonDown, the same approach Questie uses
-- for its dialogs on Forever). It never touches Blizzard's own gamepad navigation
-- (SmartNavigation / GamepadMode), which addons can easily taint. Sticks are untouched, so
-- you can keep moving and use the soft cursor while the window is open.
--
--   D-pad up/down   move the selection (hold to repeat)
--   D-pad left      collapse the zone        D-pad right   expand the zone
--   LB / RB         previous / next zone
--   A               zone: collapse/expand    rare: set waypoint
--                   (or clicks Hide killed / Current zone / × when the soft cursor is on it)
--   X               mark as killed / unmark
--   Y               Hide killed on/off
--   Back / View     Current zone on/off
--   B               close (or leave the search box)
--
-- Combat: the window gives the buttons back when combat starts (so your abilities work) and
-- takes them again when combat ends.

local _, ns = ...

local GP = { active = false, captured = false }
ns.Gamepad = GP

local HINT = "A Select   X Mark   Y Hide killed   LB/RB Zone   B Close"
local REPEAT_DELAY, REPEAT_RATE = 0.35, 0.07

--------------------------------------------------------------------------------------------
-- Detection
--------------------------------------------------------------------------------------------

-- True when the player is playing with a controller. Forever's controller UI is the reliable
-- signal; the CVar alone is "1" for some mouse players too, so it also needs a device.
function GP.ControllerInUse()
    local ok, on = pcall(function()
        if InputUtil and InputUtil.IsGamepadUIEnabled then
            return InputUtil.IsGamepadUIEnabled() and true or false
        end
        if GetCVar and GetCVar("GamePadEnable") == "1" and C_GamePad and C_GamePad.GetAllDeviceIDs then
            local ids = C_GamePad.GetAllDeviceIDs()
            return type(ids) == "table" and #ids > 0
        end
        return false
    end)
    return ok and on or false
end

--------------------------------------------------------------------------------------------
-- Selection
--------------------------------------------------------------------------------------------

local function ItemKey(item)
    if not item then return nil end
    if item.kind == "zone" then return "z:" .. item.zone end
    return "r:" .. item.rare.npcID
end

local function Items()
    return (ns.UI and ns.UI.items) or {}
end

function GP:IsSelected(item)
    return self.active and self.selKey ~= nil and ItemKey(item) == self.selKey
end

local function UpdateHighlights(selected)
    local list = ns.UI.list
    if not list or not list.ForEachFrame then return end
    list:ForEachFrame(function(b)
        ns.UI.SetRowSelected(b, selected ~= nil and b.item == selected)
    end)
end

local function ShowSelectedTooltip(item)
    local list = ns.UI.list
    local b = list and list.FindFrame and list:FindFrame(item)
    if b then
        ns.UI:ShowTooltip(b, true)
    else
        ns.Tooltip:Hide()
    end
end

-- fromHover: the soft cursor is already on the row, so don't scroll or move the tooltip.
function GP:SetSelection(index, fromHover)
    local items = Items()
    if #items == 0 then
        self.selIndex, self.selKey = nil, nil
        ns.Tooltip:Hide()
        return
    end
    index = math.max(1, math.min(index or 1, #items))
    local item = items[index]
    self.selIndex, self.selKey = index, ItemKey(item)
    if not fromHover then ns.UI.list:ScrollToIndex(index) end
    UpdateHighlights(item)
    if not fromHover then ShowSelectedTooltip(item) end
end

function GP:SelectItem(item, fromHover)
    local key = ItemKey(item)
    for i, it in ipairs(Items()) do
        if ItemKey(it) == key then
            self:SetSelection(i, fromHover)
            return
        end
    end
end

local function SelectedItem()
    return GP.selIndex and Items()[GP.selIndex]
end

-- After the list is rebuilt (filter, kill, collapse): keep the same entry selected if it's
-- still listed, otherwise stay at the same position.
function GP:OnRebuild(items)
    if not self.active then return end
    if self.selKey then
        for i, it in ipairs(items) do
            if ItemKey(it) == self.selKey then
                self:SetSelection(i)
                return
            end
        end
    end
    self:SetSelection(self.selIndex or 1)
end

--------------------------------------------------------------------------------------------
-- Actions
--------------------------------------------------------------------------------------------

local function Move(delta)
    GP:SetSelection((GP.selIndex or 0) + delta)
end

local function JumpZone(direction)
    local items, i = Items(), GP.selIndex or 1
    local j = i + direction
    while items[j] do
        if items[j].kind == "zone" then
            GP:SetSelection(j)
            return
        end
        j = j + direction
    end
    -- No further header: go to the very end/start
    GP:SetSelection(direction > 0 and #items or 1)
end

-- Index of the zone header that the selected row belongs to.
local function HeaderIndex()
    local items, i = Items(), GP.selIndex or 1
    while i >= 1 do
        if items[i] and items[i].kind == "zone" then return i end
        i = i - 1
    end
end

local function SetCollapsed(collapse)
    local h = HeaderIndex()
    if not h then return end
    local zone = Items()[h].zone
    GP.selIndex, GP.selKey = h, "z:" .. zone
    local collapsed = ns.db.collapsed[zone] and true or false
    if collapsed ~= collapse then
        ns.db.collapsed[zone] = collapse or nil
        ns.UI:Rebuild()
    else
        GP:SetSelection(h)
    end
end

local function Activate()
    local item = SelectedItem()
    if not item then return end
    if item.kind == "zone" then
        ns.db.collapsed[item.zone] = (not ns.db.collapsed[item.zone]) or nil
        ns.UI:Rebuild()
    else
        ns.SetWaypoint(item.rare)
    end
end

local function ToggleKill()
    local item = SelectedItem()
    if not item or item.kind ~= "rare" then return end
    local id = item.rare.npcID
    if ns.GetKill(id) then
        ns.Unmark(id)
    else
        ns.MarkKilled(id, true)
    end
end

local function MouseFocus()
    if GetMouseFoci then
        local foci = GetMouseFoci()
        return foci and foci[1]
    end
    return GetMouseFocus and GetMouseFocus()
end

-- Returns true when the button was used (and should not reach the game's bindings).
function GP:HandleButton(button)
    local UI = ns.UI
    local search = UI.search
    if button == "PAD2" then
        if search and search:HasFocus() then search:ClearFocus() else UI.frame:Hide() end
        return true
    end
    if search and search:HasFocus() then return false end

    if button == "PADDUP" then
        Move(-1)
        self:StartRepeat(-1)
    elseif button == "PADDDOWN" then
        Move(1)
        self:StartRepeat(1)
    elseif button == "PADDLEFT" then
        SetCollapsed(true)
    elseif button == "PADDRIGHT" then
        SetCollapsed(false)
    elseif button == "PADLSHOULDER" then
        JumpZone(-1)
    elseif button == "PADRSHOULDER" then
        JumpZone(1)
    elseif button == "PAD1" then
        local focus = MouseFocus()
        if focus and focus.bbPadClick and focus:IsVisible() then
            focus:Click()
        elseif focus == search then
            search:SetFocus()
        else
            Activate()
        end
    elseif button == "PAD3" then
        ToggleKill()
    elseif button == "PAD4" then
        ns.db.settings.hideKilled = not ns.db.settings.hideKilled
        UI:Rebuild()
    elseif button == "PADBACK" then
        ns.db.settings.currentZoneOnly = not ns.db.settings.currentZoneOnly
        UI:Rebuild()
    else
        return false
    end
    return true
end

--------------------------------------------------------------------------------------------
-- Hold-to-repeat for the D-pad (timers only run while a direction is held)
--------------------------------------------------------------------------------------------

function GP:StopRepeat()
    if self.repeatTimer then self.repeatTimer:Cancel() end
    if self.repeatTicker then self.repeatTicker:Cancel() end
    self.repeatTimer, self.repeatTicker = nil, nil
end

function GP:StartRepeat(direction)
    self:StopRepeat()
    if not (C_Timer and C_Timer.NewTimer and C_Timer.NewTicker) then return end
    self.repeatTimer = C_Timer.NewTimer(REPEAT_DELAY, function()
        self.repeatTimer = nil
        self.repeatTicker = C_Timer.NewTicker(REPEAT_RATE, function()
            if not GP.active then GP:StopRepeat() return end
            Move(direction)
        end)
    end)
end

--------------------------------------------------------------------------------------------
-- Capturing the controller
--------------------------------------------------------------------------------------------

local function OnButtonDown(frame, button)
    local handled = GP.active and GP:HandleButton(button) or false
    -- Let buttons we don't use reach the game (where the client supports it).
    if frame.SetPropagateGamepadInput and not InCombatLockdown() then
        pcall(frame.SetPropagateGamepadInput, frame, not handled)
    end
end

local function OnButtonUp(_, button)
    if button == "PADDUP" or button == "PADDDOWN" then GP:StopRepeat() end
end

local function Capture(on)
    local f = ns.UI.frame
    if not f or not f.EnableGamePadButton then return false end
    if on == GP.captured then return true end
    if InCombatLockdown() then return false end
    local ok = pcall(f.EnableGamePadButton, f, on)
    if not ok then return false end
    if on and not GP.scriptsSet then
        f:SetScript("OnGamePadButtonDown", OnButtonDown)
        f:SetScript("OnGamePadButtonUp", OnButtonUp)
        GP.scriptsSet = true
    end
    GP.captured = on
    return true
end

local function SetActive(on, hint)
    GP.active = on
    local h = ns.UI.padHint
    if h then
        h:SetText(hint or HINT)
        h:SetShown(on or hint ~= nil)
    end
    if not on then
        GP:StopRepeat()
        UpdateHighlights(nil)
    end
end

function GP:OnWindowShown()
    if not self.ControllerInUse() then
        SetActive(false)
        return
    end
    if InCombatLockdown() or not Capture(true) then
        SetActive(false, "Controller controls are paused during combat")
        return
    end
    SetActive(true)
    self:SetSelection(self.selIndex or 1)
end

function GP:OnWindowHidden()
    SetActive(false)
    if not InCombatLockdown() then Capture(false) end
end

--------------------------------------------------------------------------------------------
-- Combat
--------------------------------------------------------------------------------------------

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_REGEN_DISABLED")
events:RegisterEvent("PLAYER_REGEN_ENABLED")
events:SetScript("OnEvent", function(_, event)
    local f = ns.UI and ns.UI.frame
    if event == "PLAYER_REGEN_DISABLED" then
        if not GP.captured then return end
        -- Give the buttons back to the game before combat lockdown starts.
        if Capture(false) then
            if f and f:IsShown() then SetActive(false, "Controller controls are paused during combat") end
        elseif f then
            -- Couldn't release in time: close the window so it can't hold the buttons.
            f:Hide()
            ns.Print("Closed the checklist for combat so your controller buttons work.")
        end
    elseif f and f:IsShown() then
        GP:OnWindowShown()
    end
end)
