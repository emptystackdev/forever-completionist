local _, KH = ...
local L, Skin = KH.Locale.Text, KH.Skin
local Alerts = {}
KH.Celebrations = Alerts

local queue, seen, earned, turnIns = {}, {}, {}, {}
local haveBaseline = false
local MEDAL_SECONDS, STANDARD_SECONDS = 7, 4
local PULSE_SECONDS, FADE_IN, FADE_OUT = 2.5, .25, .75

local function makeToast()
    local frame = CreateFrame("Frame", nil, UIParent)
    frame:SetSize(368, 88)
    -- Keep the whole toast above the area used by the level-up banner.
    frame:SetPoint("TOP", UIParent, "TOP", 0, -56)
    frame:SetFrameStrata("HIGH")
    frame:EnableMouse(false)
    Skin.AchievementFrame(frame)
    frame.icon, frame.iconRim = Skin.FramedIcon(frame, 12, -10, 68)
    frame.rule = Skin.Divider(frame, 105, -63, 280)
    frame.spark = Skin.MedalGlint(frame, 1, -6, 42, 26)
    frame.sweep = Skin.MedalGlint(frame, 74, -40, 78, 47)
    frame.iconLight = Skin.IconRim(frame, 12, -10, 68)
    frame.iconLight:SetBlendMode("ADD")
    frame.iconLight:SetVertexColor(1, .80, .45)
    frame.glow = frame:CreateTexture(nil, "BACKGROUND", nil, 2)
    frame.glow:SetPoint("TOPLEFT", 9, -9)
    frame.glow:SetPoint("BOTTOMRIGHT", -9, 9)
    frame.glow:SetColorTexture(1, .75, .24, .24)
    local function label(y, size)
        local text = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        text:SetPoint("TOPLEFT", 86, y)
        text:SetFont(Skin.FontPath(), size, "")
        text:SetWidth(260)
        text:SetJustifyH("LEFT")
        text:SetWordWrap(false)
        return text
    end
    frame.title = label(-17, 12)
    frame.title:SetTextColor(.96, .88, .70)
    frame.name = label(-35, 18)
    frame.name:SetTextColor(1, .80, .42)
    frame.bar = Skin.ChronicleMeter(frame, 87, -63, 256, 6)
    frame:Hide()
    return frame
end

-- The alert queue reuses a single frame, including after a cancelled preview.
local function setStyle(f, medal)
    f:SetWidth(medal and 416 or 368)
    f.rule:SetShown(medal)
    f.spark:SetAlpha(0)
    f.sweep:Hide()
    f.bar:SetShown(not medal)
    for _, field in ipairs({f.title, f.name}) do
        field:ClearAllPoints()
        field:SetPoint("TOPLEFT", medal and 94 or 86, field == f.title and -17 or -35)
        field:SetWidth(medal and 302 or 260)
        field:SetJustifyH(medal and "CENTER" or "LEFT")
    end
end

local function animateToast(f, dt)
    local t = f.elapsed + dt
    f.elapsed = t
    local remaining = (f.medal and MEDAL_SECONDS or STANDARD_SECONDS) - t
    if remaining <= 0 then
        f:SetScript("OnUpdate", nil)
        f:Hide()
        Alerts.Play()
    elseif f.medal then
        local opacity = math.min(1, t / FADE_IN, remaining / FADE_OUT)
        f:SetAlpha(opacity * opacity * (3 - 2 * opacity))
        -- Two slow pulses, then leave the frame still before fading it out.
        local light = 0
        if t < 2 * PULSE_SECONDS then
            light = math.sin(math.pi * t / PULSE_SECONDS) ^ 2
            if t > PULSE_SECONDS then light = light * .7 end
        end
        f.rimLight:SetAlpha(.57 * light)
        f.iconLight:SetAlpha(.35 * light)
        f.spark:SetAlpha(.64 * light)
        -- A single glint travels along the lower rule, clear of the lettering.
        if t < 1.8 then
            local progress = t / 1.8
            f.sweep:ClearAllPoints()
            f.sweep:SetPoint("TOPLEFT", 74 + 266 * progress, -40)
            f.sweep:SetAlpha(.58 * math.sin(math.pi * progress) ^ 2)
            f.sweep:Show()
        elseif f.sweep:IsShown() then
            f.sweep:Hide()
        end
    elseif f.glow:IsShown() then
        if t < .75 then f.glow:SetAlpha(1 - t / .75) else f.glow:Hide() end
    end
end

function Alerts.Play()
    if not queue[1] or InCombatLockdown() or KH.settings.alerts == false then return end
    if Alerts.frame and Alerts.frame:IsShown() then return end
    local f = Alerts.frame or makeToast()
    Alerts.frame = f
    local item = table.remove(queue, 1)
    setStyle(f, item.medal == true)
    f.title:SetText(item.title)
    f.name:SetText(item.name)
    for size = item.medal and 19 or 18, 12, -1 do
        f.name:SetFont(Skin.FontPath(item.name), size, "")
        if f.name:GetUnboundedStringWidth() <= f.name:GetWidth() then break end
    end
    f.icon:SetTexture(item.icon)
    Skin.SetMeterProgress(f.bar, item.percent or 100)
    f.elapsed, f.medal = 0, item.medal
    f:SetAlpha(item.medal and 0 or 1)
    f.rimLight:SetAlpha(0)
    f.iconLight:SetAlpha(0)
    f.glow:SetAlpha(1)
    f.glow:SetShown(not item.medal)
    f:SetScript("OnUpdate", animateToast)
    f:Show()
    if KH.settings.alertSound ~= false and PlaySound and SOUNDKIT and SOUNDKIT.IG_QUEST_LIST_COMPLETE then
        PlaySound(SOUNDKIT.IG_QUEST_LIST_COMPLETE)
    end
end

function Alerts.Toggle(enabled)
    KH.settings.alerts = enabled
    queue, seen, turnIns = {}, {}, {}
    haveBaseline = false
    if Alerts.frame then
        Alerts.frame:SetScript("OnUpdate", nil)
        Alerts.frame:Hide()
    end
    if enabled then Alerts.Prime() end
end

local function announce(key, title, name, icon, percent)
    if earned[key] then return end
    earned[key] = true
    queue[#queue + 1] = {title = L(title), name = name, icon = icon, percent = percent}
    Alerts.Play()
end

function Alerts.Discovery(name, icon, done, total, medal)
    if KH.settings.alerts == false then return end
    local item = {title = L("secret.toast", done, total), name = name, icon = icon, percent = 100*done/total}
    if medal then
        item.title = medal.name .. "  ·  +" .. L("aw.points", medal.points)
        item.name = name .. "  ·  " .. done .. "/" .. total
        item.icon, item.medal = medal.icon, true
    end
    queue[#queue + 1] = item
    Alerts.Play()
end

function Alerts.Achievement(name, icon, points)
    if KH.settings.alerts == false then return end
    queue[#queue + 1] = {title = L("aw.toast", points), name = name, icon = icon, medal = true}
    Alerts.Play()
end

function Alerts.Preview(achievement)
    if KH.settings.alerts == false or InCombatLockdown() then
        print(KH.displayName .. " · " .. L(KH.settings.alerts == false and "celebrate.preview_disabled" or "celebrate.preview_combat"))
        return
    end
    if achievement then
        Alerts.Achievement(L("aw.world_10"), "Interface\\Icons\\INV_Boots_07", 15)
        return
    end
    queue[#queue + 1] = {title = L("explore.complete"), name = KH.Books.ZoneName(1448),
        icon = Skin.CollectionIcon("exploration")}
    Alerts.Play()
end

-- Compare only complete observations in the same scope. First reads, missing
-- data and changes in filters or denominators cannot trigger a notification.
local function gained(key, done, total, scope)
    local old = seen[key]
    if not done or not total or total <= 0 then seen[key] = nil; return end
    seen[key] = {done = done, total = total, scope = scope}
    if old and old.scope == scope and old.total == total and old.done < done then return old.done end
end

function Alerts.NoteTurnIn(id)
    -- Some repeatables never enter the overall index. Don't keep scheduling
    -- background scans for a turn-in that cannot change quest progress.
    if id and KH.settings.alerts ~= false then turnIns[id] = GetTime() + 15 end
end

function Alerts.NeedsScan()
    if KH.settings.alerts == false then return false end
    local now = GetTime()
    for id, deadline in pairs(turnIns) do
        if deadline < now then turnIns[id] = nil end
    end
    return not haveBaseline or next(turnIns) ~= nil
end

function Alerts.Quests(summary)
    if KH.settings.alerts == false or not summary or not summary.loaded then return end
    haveBaseline = true
    local confirmed, scope = {}, summary.ultraCompletionist == true
    for _, q in ipairs(next(turnIns) and summary.rows or {}) do
        if turnIns[q.id] and (q.progressStatus == "done" or q.group ~= "main") then
            turnIns[q.id] = nil
            if q.group == "main" then confirmed[q.id] = true end
        end
    end
    local old = gained("overall", summary.unknown == 0 and summary.done, summary.total, scope)
    local index = next(confirmed) and KH.Adapter.Index()
    for _, zone in ipairs(summary.zones or {}) do
        if zone.category == "world" or zone.category == "dungeons" then
            local key = "zone:" .. zone.zoneID
            local previous = gained(key, zone.unknown == 0 and zone.done, zone.total, scope)
            if previous and zone.done == zone.total and index and index[zone.zoneID] then
                for id in pairs(confirmed) do
                    if index[zone.zoneID][id] then
                        announce(key, "celebrate.zone", zone.zoneName, Skin.CollectionIcon("exploration"))
                        break
                    end
                end
            end
        end
    end
    if old and next(confirmed) then
        local mark = math.floor(summary.done * 20 / summary.total) * 5
        if mark > old * 100 / summary.total then
            announce("quests:" .. mark, "celebrate.milestone", L("celebrate.progress", mark),
                Skin.CollectionIcon("books"), mark)
        end
    end
end

function Alerts.Collection(view, silent)
    local prefs = KronikaAzerothPreferences
    local collection = KH.UI.collections[view]
    local scope = ""
    local done, total, title, entries
    if view == "books" then
        local rows, delivered, _, target = KH.Books.List("all")
        entries, done, total, title = rows, delivered, target, L("books.title")
        for _, row in ipairs(rows) do if row.status == "unknown" then done = nil; break end end
    elseif collection then
        local paid, wide = prefs[collection.paidPreference] ~= false, prefs.collectionAccountWide == true
        local rows, counts = collection.provider.List(paid, false, "", wide)
        entries, done, total = rows, counts.ready and counts.owned, counts.target
        title = L(view == "exploration" and "explore.title" or view == "recipes" and "recipes.cooking" or collection.locale .. ".tab")
        scope = tostring(paid) .. tostring(wide)
        if view == "exploration" or view == "rares" then
            scope = "character"
            local prefix = view == "rares" and "rares" or "explore"
            for _, row in ipairs(rows) do
                local key = prefix .. ":" .. row.id
                local old = gained(key, row.status ~= "unknown" and row.done, row.total)
                if old and row.done == row.total and not silent and KH.settings.alerts ~= false then
                    announce(key, prefix .. ".complete", row.name, Skin.CollectionIcon(view, row))
                end
            end
        end
    end
    KH.Characters.Collection(view, done, total)
    local awarded = KH.Achievements.Collection(view, entries, done, total, silent)
    if KH.settings.alerts ~= false and gained(view, done, total, scope) and done == total and not silent and not awarded then
        announce(view, "celebrate.collection", title, Skin.CollectionIcon(view))
    end
end

function Alerts.Prime()
    if not UnitFactionGroup or not UnitFactionGroup("player") then return end
    Alerts.Collection("books", true)
    for view in pairs(KH.UI.collections) do Alerts.Collection(view, true) end
end
