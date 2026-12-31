local _, KH = ...
local UI, Skin, L = KH.UI, KH.Skin, KH.Locale.Text
local News = {}
KH.WhatsNew = News

-- Bump only when the release has new player-facing notes. Hotfixes can reuse them.
local edition = "0.46.0"
local pending, scheduled

function News.Start(prefs, returning)
    -- New installs already have a language and completion-mode prompt.
    if not returning then prefs.lastNews = edition end
    pending = prefs.lastNews ~= edition
end

local function caption(parent, text, font, x, y, width)
    local label = parent:CreateFontString(nil,"OVERLAY",font)
    label:SetFont(Skin.FontPath(text),font == "GameFontNormal" and 14 or 12,"")
    Skin.Label(label,font)
    label:SetPoint("TOPLEFT",x,y)
    label:SetWidth(width)
    label:SetJustifyH("LEFT")
    label:SetWordWrap(true)
    label:SetText(text)
    return label
end

local function create()
    local frame = Skin.Frame("ForeverCompletionistWhatsNew",UIParent,63)
    Skin.JournalFrame(frame,true)
    frame:SetPoint("CENTER")
    frame:SetFrameStrata("DIALOG")
    frame:EnableMouse(true)
    frame:SetClampedToScreen(true)
    frame.TitleText:SetText(L("news.title") .. "  ·  " .. edition)
    table.insert(UISpecialFrames,"ForeverCompletionistWhatsNew")
    local y = 81
    for _, section in ipairs({
        {"lockouts","INV_Misc_Key_12"},
        {"reset","INV_Misc_PocketWatch_01"},
        {"history","INV_Misc_Book_09"},
    }) do
        local icon = Skin.FramedIcon(frame,25,-y,43)
        icon:SetTexture("Interface\\Icons\\" .. section[2])
        icon:SetTexCoord(.07,.93,.07,.93)
        caption(frame,L("news." .. section[1]),"GameFontNormal",83,-y,384)
        local text = caption(frame,L("news." .. section[1] .. "Body"),"GameFontHighlightSmall",83,-y-21,384)
        y = y + math.max(63, 39 + math.ceil(text:GetStringHeight()))
    end
    Skin.Divider(frame,24,-y,446)
    caption(frame,L("news.again"),"GameFontDisableSmall",25,-y-13,444)
    local function button(key,x,width,run)
        local b = CreateFrame("Button",nil,frame)
        b:SetSize(width,32)
        b:SetPoint("TOPLEFT",x,-y-40)
        Skin.Button(b,"standard")
        local label = b:CreateFontString(nil,"OVERLAY","GameFontHighlight")
        label:SetFont(Skin.FontPath(),13,"")
        label:SetPoint("CENTER")
        label:SetWidth(width - 12)
        label:SetJustifyH("CENTER")
        label:SetText(L(key))
        b:SetScript("OnClick",function() frame:Hide(); if run then run() end end)
        return b
    end
    frame.open = button("news.open",24,274,function()
        if InCombatLockdown() then print(KH.displayName .. " · " .. L("quest.open_after_combat")); return end
        if UI.ChronicleVisible() then UI.chronicle:Hide() end
        UI.OpenBossJournal("resets")
    end)
    frame.dismiss = button("news.close",308,162)
    frame:SetSize(494,y+93)
    return frame
end

function News.Show()
    if InCombatLockdown() then pending = true; return end
    UI.news = UI.news or create()
    UI.ShowDialog(UI.news)
    pending = false
    KronikaAzerothPreferences.lastNews = edition
end

function News.Schedule()
    if not pending or scheduled or InCombatLockdown() then return end
    scheduled = true
    C_Timer.After(2,function()
        scheduled = false
        if not pending or InCombatLockdown() then return end
        -- Let a login prompt or a card the player just opened finish first.
        local blocker = (UI.questCard and UI.questCard:IsShown() and UI.questCard)
            or (UI.completionMode and UI.completionMode:IsShown() and UI.completionMode)
            or (UI.ChronicleVisible() and UI.chronicle)
            or (UI.settingsPanel and UI.settingsPanel:IsShown() and UI.settingsPanel)
            or (UI.picker and UI.picker:IsShown() and UI.picker)
            or (UI.textWindow and UI.textWindow:IsShown() and UI.textWindow)
        if blocker then
            if not blocker.newsHook then
                blocker.newsHook = true
                blocker:HookScript("OnHide", News.Schedule)
            end
            return
        end
        News.Show()
    end)
end
