-- BB's Hit List - "Join our Discord": the Grey's Addons server's invite link, ready to copy.
--
-- The game can't open a web page and addons can't write to the clipboard, so the link is shown
-- selected in an edit box: Ctrl+C copies it. It opens from the blurple button in the checklist's
-- title bar and from /bbhl discord.
--
-- Once per account, a few seconds after a login, the same window opens by itself to announce the
-- Discord. Closing it in any way (Got it, the ×, Escape) remembers that in BBsHitListDB.discordSeen,
-- so it never comes back. It never opens in combat: it waits for combat to end. It doesn't open at
-- all while BB's Tour Guide is loaded, because that addon shows its own popup for the same server.

local _, ns = ...

local DS = {}
ns.Discord = DS

ns.DISCORD = "https://discord.gg/2e2tkJx5k5"

local FONT = "Fonts\\ARIALN.TTF"
local BLURPLE = { 0.345, 0.396, 0.949 }
local BLURPLE_HOVER = { 0.278, 0.322, 0.769 }
local CHAT_ICON = "Interface\\ChatFrame\\UI-ChatIcon-Chat-Up"

local HINT = "Bug reports, ideas, help and release notes for BB's Hit List and BB's Tour Guide. "
    .. "Press Ctrl+C to copy the link, then paste it into your web browser, or into Discord: "
    .. "+ (Add a Server), Join a Server."
local ANNOUNCE = "BB's Hit List has a Discord! It's the Grey's Addons server: report bugs, share ideas, "
    .. "get help and see release notes first. Press Ctrl+C to copy the link, then paste it into your "
    .. "web browser, or into Discord: + (Add a Server), Join a Server.\n\nThis shows only once. The link "
    .. "is always on the Discord button in the checklist's title bar, and in /bbhl discord."

local function FS(parent, size, r, g, b, justify)
    local s = parent:CreateFontString(nil, "OVERLAY")
    s:SetFont(FONT, size, "")
    s:SetTextColor(r, g, b)
    s:SetJustifyH(justify or "LEFT")
    return s
end

local function Fill(f, r, g, b, a, layer)
    local t = f:CreateTexture(nil, layer or "BACKGROUND")
    t:SetAllPoints()
    t:SetColorTexture(r, g, b, a or 1)
    return t
end

local function Border(f, r, g, b, a)
    for _, e in ipairs({ { "TOPLEFT", "TOPRIGHT", nil, 1 }, { "BOTTOMLEFT", "BOTTOMRIGHT", nil, 1 },
                         { "TOPLEFT", "BOTTOMLEFT", 1, nil }, { "TOPRIGHT", "BOTTOMRIGHT", 1, nil } }) do
        local t = f:CreateTexture(nil, "BORDER")
        t:SetColorTexture(r, g, b, a or 1)
        t:SetPoint(e[1]); t:SetPoint(e[2])
        if e[3] then t:SetWidth(e[3]) end
        if e[4] then t:SetHeight(e[4]) end
    end
end

-- A blurple button with a chat bubble and white text. Clicking it opens the link window.
function DS.MakeButton(parent, width, height)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(width or 74, height or 18)
    local bg = Fill(b, BLURPLE[1], BLURPLE[2], BLURPLE[3], 1)
    local icon = b:CreateTexture(nil, "OVERLAY")
    icon:SetSize(13, 13)
    icon:SetPoint("LEFT", 5, 0)
    icon:SetTexture(CHAT_ICON)
    local label = FS(b, 12, 1, 1, 1, "CENTER")
    label:SetPoint("LEFT", icon, "RIGHT", 2, 0)
    label:SetPoint("RIGHT", -5, 0)
    label:SetText("Discord")
    b:SetScript("OnEnter", function(self)
        bg:SetColorTexture(BLURPLE_HOVER[1], BLURPLE_HOVER[2], BLURPLE_HOVER[3], 1)
        local tip = ns.Tooltip
        tip:SetOwner(self, "ANCHOR_BOTTOM")
        tip:AddLine("Join our Discord", 1, 1, 1)
        tip:AddLine("Bug reports, ideas, help and release notes.", 0.82, 0.82, 0.84, true)
        tip:AddLine(ns.DISCORD, 0.52, 0.53, 0.56)
        tip:Show()
    end)
    b:SetScript("OnLeave", function()
        bg:SetColorTexture(BLURPLE[1], BLURPLE[2], BLURPLE[3], 1)
        ns.Tooltip:Hide()
    end)
    b:SetScript("OnClick", function() DS.Show() end)
    -- A on the controller clicks it when the soft cursor is over it (Gamepad.lua).
    b.bbPadClick = true
    return b
end

local popup

local function Create()
    local f = CreateFrame("Frame", "BBsHitListDiscord", UIParent)
    f:SetSize(430, 160)
    f:SetPoint("CENTER", 0, 140)
    f:SetFrameStrata("DIALOG")
    f:SetClampedToScreen(true)
    f:EnableMouse(true)
    f:SetMovable(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    Fill(f, 0.035, 0.035, 0.045, 0.96)
    Border(f, 1, 1, 1, 0.12)

    -- title bar in Discord's colour
    local bar = CreateFrame("Frame", nil, f)
    bar:SetPoint("TOPLEFT", 1, -1)
    bar:SetPoint("TOPRIGHT", -1, -1)
    bar:SetHeight(26)
    Fill(bar, BLURPLE[1], BLURPLE[2], BLURPLE[3], 1)
    local icon = bar:CreateTexture(nil, "ARTWORK")
    icon:SetSize(16, 16)
    icon:SetPoint("LEFT", 8, 0)
    icon:SetTexture(CHAT_ICON)
    local title = FS(bar, 14, 1, 1, 1)
    title:SetPoint("LEFT", icon, "RIGHT", 6, 0)
    title:SetText("Join our Discord")
    local close = CreateFrame("Button", nil, bar)
    close:SetSize(26, 26)
    close:SetPoint("RIGHT")
    local x = FS(close, 16, 1, 1, 1, "CENTER")
    x:SetPoint("CENTER", 0, 1)
    x:SetText("×")
    close:SetScript("OnClick", function() f:Hide() end)

    local hint = FS(f, 12, 0.82, 0.82, 0.84)
    hint:SetPoint("TOPLEFT", bar, "BOTTOMLEFT", 11, -10)
    hint:SetPoint("RIGHT", -12, 0)
    hint:SetWordWrap(true)
    hint:SetSpacing(2)
    f.hint = hint

    local box = CreateFrame("Frame", nil, f)
    box:SetPoint("TOPLEFT", hint, "BOTTOMLEFT", -2, -10)
    box:SetPoint("RIGHT", -10, 0)
    box:SetHeight(28)
    Fill(box, 1, 1, 1, 0.06)
    Border(box, BLURPLE[1], BLURPLE[2], BLURPLE[3], 1)
    local edit = CreateFrame("EditBox", nil, box)
    edit:SetPoint("TOPLEFT", 8, -4)
    edit:SetPoint("BOTTOMRIGHT", -8, 4)
    edit:SetAutoFocus(false)
    edit:SetFont(FONT, 14, "")
    edit:SetTextColor(1, 1, 1)
    edit:SetScript("OnEscapePressed", function() f:Hide() end)
    edit:SetScript("OnEnterPressed", function() f:Hide() end)
    -- the link stays as written: typing is undone
    edit:SetScript("OnTextChanged", function(self, user)
        if user then self:SetText(ns.DISCORD); self:HighlightText() end
    end)
    edit:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
    edit:SetScript("OnMouseUp", function(self) self:HighlightText() end)
    f.edit = edit

    local done = CreateFrame("Button", nil, f)
    done:SetSize(90, 22)
    done:SetPoint("BOTTOMRIGHT", -10, 10)
    local dbg = Fill(done, 1, 1, 1, 0.07)
    Border(done, 1, 1, 1, 0.12)
    local dlabel = FS(done, 12, 1, 1, 1, "CENTER")
    dlabel:SetPoint("CENTER")
    done.label = dlabel
    done:SetScript("OnEnter", function() dbg:SetColorTexture(1, 1, 1, 0.14) end)
    done:SetScript("OnLeave", function() dbg:SetColorTexture(1, 1, 1, 0.07) end)
    done:SetScript("OnClick", function() f:Hide() end)
    f.done = done

    -- the announcement counts as seen however it's closed
    f:SetScript("OnHide", function(self)
        self.edit:ClearFocus()
        if self.announce then
            self.announce = nil
            if ns.db then ns.db.discordSeen = time() end
        end
    end)
    f:Hide()
    tinsert(UISpecialFrames, "BBsHitListDiscord")
    return f
end

-- Shows the invite link, selected for Ctrl+C. announce: the one-time announcement.
function DS.Show(announce)
    popup = popup or Create()
    popup.announce = announce and true or nil
    popup.hint:SetText(announce and ANNOUNCE or HINT)
    popup.done.label:SetText(announce and "Got it" or "Close")
    popup:SetHeight(popup.hint:GetStringHeight() + 112)
    popup.edit:SetText(ns.DISCORD)
    popup:Show()
    popup:Raise()
    popup.edit:SetFocus()
    popup.edit:HighlightText()
    -- ...and in chat, for anyone who'd rather click it there or can't use Ctrl+C
    ns.Print("Our Discord: " .. ns.DISCORD)
end

-- The one-time announcement -------------------------------------------------------------------

local waiter

-- BB's Tour Guide (folder BBQuest) announces the same Grey's Addons server, so with it loaded the
-- Hit List stays quiet: one popup for one server is enough. Nothing is marked as seen, so if the
-- Tour Guide is removed later, the Hit List's popup shows once then.
local function TourGuideLoaded()
    local loaded = ns.IsAddOnLoaded and ns.IsAddOnLoaded("BBQuest")
    return loaded and true or false
end

local function MaybeAnnounce()
    if not ns.db or ns.db.discordSeen then return end
    if TourGuideLoaded() then return end
    if InCombatLockdown() then
        waiter = waiter or CreateFrame("Frame")
        waiter:SetScript("OnEvent", function(self)
            self:UnregisterEvent("PLAYER_REGEN_ENABLED")
            MaybeAnnounce()
        end)
        waiter:RegisterEvent("PLAYER_REGEN_ENABLED")
        return
    end
    DS.Show(true)
end

-- Called at PLAYER_LOGIN; waits a little so the login chatter and other addons' windows settle first.
function DS.Init()
    if ns.db and not ns.db.discordSeen then
        ns.After(8, function() pcall(MaybeAnnounce) end)
    end
end
