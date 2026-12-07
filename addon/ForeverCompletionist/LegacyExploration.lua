local _, KH = ...
local L = KH.Locale.Text
local Legacy = {}
KH.LegacyExploration = Legacy

local buttons = {}
local attached
local EXPLORE_AREA = 43

local function destinations(achievement)
    local zone = KH.ExplorationData[achievement]
    if not zone then return {} end

    local byName = {}
    for i = 1, GetAchievementNumCriteria(achievement) or 0 do
        local name, kind, completed, _, _, _, _, asset = GetAchievementCriteriaInfo(achievement, i)
        if name and name ~= "" then
            local point = kind == EXPLORE_AREA and zone.points[asset]
            -- Match Blizzard's localized row labels. Skip duplicate labels rather than guessing.
            if byName[name] == nil and completed == false and point then
                byName[name] = {map = zone.map, x = point[1], y = point[2], title = name, achievement = achievement}
            else
                byName[name] = false
            end
        end
    end
    return byName
end

local function createButton(row, objectives)
    local button = CreateFrame("Button", nil, row)
    button:SetSize(18, 22)
    button:SetPoint("RIGHT", row, "RIGHT", -5, 0)
    local icon = button:CreateTexture(nil, "ARTWORK")
    icon:SetSize(16, 16)
    icon:SetPoint("CENTER")
    KH.Skin.SetIcon(icon, "pin")
    KH.Skin.Button(button, "subtle")
    button:SetScript("OnEnter", function(self)
        local target = self.destination
        if target then KH.UI.ShowTooltip(self, L("map.waypoint"), {target.title}) end
    end)
    button:SetScript("OnLeave", KH.UI.HideTooltip)
    button:SetScript("OnHide", function(self)
        if KH.UI.tooltip and KH.UI.tooltip:IsOwned(self) then KH.UI.HideTooltip() end
    end)
    button:SetScript("OnClick", function(self)
        local target = self.destination
        if not target or objectives.id ~= target.achievement or row.Name:GetText() ~= target.title then return end
        KH.UI.HideTooltip()
        local placed, reason = KH.Compendium.OpenMap({target})
        if not placed then print(L(reason == "combat" and "map.combat" or "map.failed")) end
    end)
    return button
end

local function decorate(objectives, achievement)
    if InCombatLockdown() then return end

    local byName = destinations(achievement)
    for row in objectives.criteriaPool:EnumerateActive() do
        local target = row.Name:IsShown() and not row.Check:IsShown() and byName[row.Name:GetText()]
        local button = buttons[row]
        if target and not button then
            button = createButton(row, objectives)
            buttons[row] = button
        end
        if button then
            button.destination = target or nil
            button:SetShown(target ~= nil and target ~= false)
        end
    end
end

function Legacy.Refresh()
    if attached and attached:IsShown() and attached.id then decorate(attached, attached.id) end
end

function Legacy.Attach()
    local frame = _G.LegacyChallengeObjectives
    if not frame or InCombatLockdown()
        or type(frame.Display) ~= "function" or not frame.criteriaPool then return end
    if attached ~= frame then
        hooksecurefunc(frame, "Display", decorate)
        attached = frame
    end
    Legacy.Refresh()
end
