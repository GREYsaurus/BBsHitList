-- BB's Hit List - minimap button.
-- Left-click: open/close the checklist. Right-click: toggle "Hide killed".
-- Drag: move it around the minimap edge. /bbhl minimap hides or shows it.
-- (OnUpdate is used only while the button is being dragged.)

local _, ns = ...

local ICON = "Interface\\AddOns\\BBsHitList\\Media\\logo_round"
local DEFAULT_ANGLE = 225

local MB = {}
ns.MinimapButton = MB

local function Config()
    local s = ns.db.settings
    s.minimap = s.minimap or { angle = DEFAULT_ANGLE, hide = false }
    return s.minimap
end

-- Place on the minimap edge at `angle` degrees; square minimaps push it into the corners.
local function Place(b, angle)
    local r = math.rad(angle or DEFAULT_ANGLE)
    local x, y = math.cos(r), math.sin(r)
    if GetMinimapShape and GetMinimapShape() == "SQUARE" then
        local m = math.max(math.abs(x), math.abs(y))
        x, y = x / m, y / m
    end
    local radius = (Minimap:GetWidth() or 140) / 2 + 10
    b:ClearAllPoints()
    b:SetPoint("CENTER", Minimap, "CENTER", x * radius, y * radius)
end

local function Create()
    if MB.button or not Minimap then return end
    local cfg = Config()

    local b = CreateFrame("Button", "BBsHitListMinimapButton", Minimap)
    b:SetSize(31, 31)
    b:SetFrameStrata("MEDIUM")
    b:SetFrameLevel(8)
    b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    b:RegisterForDrag("LeftButton")
    b:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

    local bg = b:CreateTexture(nil, "BACKGROUND")
    bg:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
    bg:SetSize(20, 20)
    bg:SetPoint("CENTER", 0, 1)

    local icon = b:CreateTexture(nil, "ARTWORK")
    icon:SetTexture(ICON)
    icon:SetSize(20, 20)
    icon:SetPoint("CENTER", 0, 1)

    local border = b:CreateTexture(nil, "OVERLAY")
    border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    border:SetSize(53, 53)
    border:SetPoint("TOPLEFT")

    -- Red ring so it's easy to tell apart from BB's Tour Guide's gold one: desaturate the
    -- game's gold border, then tint it red. The dark backing circle gets a deep red too.
    if border.SetDesaturated then border:SetDesaturated(true) end
    border:SetVertexColor(0.95, 0.22, 0.22)
    bg:SetVertexColor(0.55, 0.08, 0.08)

    b:SetScript("OnMouseDown", function() icon:SetPoint("CENTER", 1, 0) end)
    b:SetScript("OnMouseUp", function() icon:SetPoint("CENTER", 0, 1) end)

    b:SetScript("OnDragStart", function(self)
        self:SetScript("OnUpdate", function(me)
            local mx, my = Minimap:GetCenter()
            local px, py = GetCursorPosition()
            local s = Minimap:GetEffectiveScale()
            cfg.angle = math.deg(math.atan2(py / s - my, px / s - mx))
            Place(me, cfg.angle)
        end)
    end)
    b:SetScript("OnDragStop", function(self)
        self:SetScript("OnUpdate", nil)
        icon:SetPoint("CENTER", 0, 1)
        cfg.angle = math.floor((cfg.angle or DEFAULT_ANGLE) % 360 * 10 + 0.5) / 10
    end)

    b:SetScript("OnClick", function(_, button)
        if button == "RightButton" then
            local s = ns.db.settings
            s.hideKilled = not s.hideKilled
            ns.Print("Hide killed: " .. (s.hideKilled and "on" or "off"))
            ns.RefreshUI()
        else
            ns.UI:Toggle()
        end
    end)

    b:SetScript("OnEnter", function(self)
        ns.Tooltip:SetOwner(self, "ANCHOR_LEFT")
        ns.Tooltip:AddLine(ns.TITLE, 0.37, 0.83, 0.69)
        local killed, total = 0, #ns.rares
        for _, r in ipairs(ns.rares) do
            if ns.GetKill(r.npcID) then killed = killed + 1 end
        end
        ns.Tooltip:AddLine(string.format("%d / %d rares killed", killed, total), 0.8, 0.8, 0.8)
        ns.Tooltip:AddLine("Left-click: open checklist", 1, 1, 1)
        ns.Tooltip:AddLine("Right-click: hide killed on/off", 1, 1, 1)
        ns.Tooltip:AddLine("Drag: move  ·  /bbhl minimap hides this button", 0.6, 0.6, 0.6)
        ns.Tooltip:Show()
    end)
    b:SetScript("OnLeave", function() ns.Tooltip:Hide() end)

    Place(b, cfg.angle)
    if cfg.hide then b:Hide() end
    MB.button = b
end

function MB.Init()
    pcall(Create)
end

function MB.Toggle()
    local cfg = Config()
    cfg.hide = not cfg.hide
    Create()
    if MB.button then MB.button:SetShown(not cfg.hide) end
    ns.Print("Minimap button " .. (cfg.hide and "hidden. /bbhl minimap to show it again." or "shown."))
end
