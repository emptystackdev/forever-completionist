local _, KH = ...
local L = KH.Locale.Text
local Secrets = {}
KH.Secrets = Secrets

-- Outdoor coordinates on Forever maps. Stable keys are used in character saves.
-- Sources and precision notes are in docs/SECRETS.md. A visit is a 2D map
-- observation, not evidence that a container, quest or reward was available.
local sites = {
    {key="ashes",     land=1, map=1413, x=46.4, y=73.9, art="INV_Scroll_03"},
    {key="engine",    land=1, map=1413, x=56.3, y=8.8,  art="INV_Gizmo_02"},
    {key="stairs",    land=1, map=1439, x=59.7, y=22.3, art="INV_Misc_Rune_01"},
    {key="camp",      land=1, map=1442, x=40.7, y=52.7, art="INV_Misc_Bag_10"},
    {key="bridges",   land=1, map=1441, x=34.4, y=40.0, art="INV_Misc_StoneTablet_01"},
    {key="volcano",   land=1, map=1449, x=52.2, y=49.6, art="INV_Torch_Lit"},
    {key="wagon",     land=2, map=1436, x=37.4, y=50.7, art="INV_Letter_15"},
    {key="crypt",     land=2, map=1431, x=16.7, y=28.5, art="INV_Misc_Bone_01"},
    {key="wall",      land=2, map=1417, x=22.6, y=24.2, art="INV_Misc_Bag_08"},
    {key="coast",     land=2, map=1434, x=14.4, y=27.2, art="INV_Misc_Map_01"},
    {key="sleeper",   land=2, map=2548, x=26.6, y=45.6, art="INV_Misc_Key_10"},
    {key="page",      land=2, map=1419, x=45.2, y=16.5, art="INV_Misc_Note_01"},
}
local groups = {"flights.kalimdor", "flights.eastern"}
local byMap, ticker = {}
for _, site in ipairs(sites) do
    site.art = "Interface\\Icons\\" .. site.art
    byMap[site.map] = byMap[site.map] or {}
    table.insert(byMap[site.map], site)
end

local function title(site)
    return L("secret." .. site.key .. ".title")
end

local function found(site)
    return KH.settings.secretVisits[site.key] == true
end

function Secrets.Progress()
    local n = 0
    for _, site in ipairs(sites) do if found(site) then n = n + 1 end end
    return n, #sites
end

local function valid(n)
    return not (issecretvalue and issecretvalue(n)) and type(n) == "number" and n > 0 and n <= 1
end

-- Don't request map positions for unrelated zones. Some client states withhold
-- coordinates entirely. Never substitute the pinned zone or last known position.
local function nearby()
    if not (C_Map and C_Map.GetBestMapForUnit and C_Map.GetPlayerMapPosition) then return end
    local map = C_Map.GetBestMapForUnit("player")
    if not map or not byMap[map] then return end
    local remaining = false
    for _, site in ipairs(byMap[map]) do
        if not found(site) then remaining = true; break end
    end
    if not remaining then return end
    if (IsInInstance and IsInInstance()) or (UnitOnTaxi and UnitOnTaxi("player"))
        or (UnitIsDeadOrGhost and UnitIsDeadOrGhost("player")) then return end
    local pos = C_Map.GetPlayerMapPosition(map, "player")
    if not pos or not pos.GetXY then return end
    local x, y = pos:GetXY()
    if not valid(x) or not valid(y) then return end
    for _, site in ipairs(byMap[map]) do
        local dx, dy = 100*x-site.x, 100*y-site.y
        if not found(site) and dx*dx + dy*dy <= .5*.5 then return site end
    end
end

function Secrets.Check()
    if InCombatLockdown() then return end
    local ok, site = pcall(nearby)
    if not ok or not site then return end
    KH.settings.secretVisits[site.key] = true
    local done, total = Secrets.Progress()
    if done == total and ticker then ticker:Cancel(); ticker = nil end
    KH.Celebrations.Discovery(title(site), site.art, done, total)
    local frame = KH.UI.chronicle
    local page = frame and frame.album.panel.page
    if page and page.refreshSecrets and page:IsVisible() then page.refreshSecrets() end
    return site.key
end

function Secrets.Start()
    local s = KH.settings
    if type(s.secretVisits) ~= "table" then s.secretVisits = {} end
    if type(s.secretHints) ~= "table" then s.secretHints = {} end
    if not ticker and C_Timer.NewTicker and Secrets.Progress() < #sites then
        ticker = C_Timer.NewTicker(2, Secrets.Check)
    end
end

local UI, Cards = KH.UI, KH.UI.Cards
local green, gold = {.37, .77, .44}, {.88, .61, .23}
local function hintCount(site)
    local count = KH.settings.secretHints[site.key]
    return (count == 2 or count == 3) and count or 1
end

local function status(site)
    if found(site) then return L("secret.found") end
    if hintCount(site) == 1 then return L("secret.start") end
    return L("secret.hints", hintCount(site))
end

local function action(label, icon, run)
    return {label = label, visual = {icon = icon}, run = run}
end

-- Keep the solution in the current page only. The copy buffer is built from
-- these same sections. Neither changing hints nor opening a map awards a visit.
local function detail(host, site, back, reveal)
    local sections, actions = {}, {}
    local count, prefix = hintCount(site), "secret." .. site.key .. "."
    local function redraw(show) detail(host, site, back, show) end
    if reveal then
        local zone = site.map == 1449 and "Un'Goro Crater" or site.map == 2548 and "Riverglades"
            or KH.Books.ZoneName(site.map)
        local label = ("%s  ·  %.1f, %.1f"):format(zone, site.x, site.y)
        Cards.AddSection(sections, L("secret.solution"), L(prefix .. "where"))
        Cards.AddLocation(sections, nil, label,
            {{map=site.map, x=site.x, y=site.y, title=title(site)}}, host)
    end
    for i = 1, count do
        Cards.AddSection(sections, L("secret.hint", i), L(prefix .. i), nil,
            i == 1 and {icon = "search", color = gold} or nil)
    end
    if count < 3 then
        actions[#actions+1] = action(L("secret.next", count+1), "books", function()
            KH.settings.secretHints[site.key] = count+1
            redraw(reveal)
        end)
    end
    actions[#actions+1] = action(L(reveal and "secret.hide" or "secret.reveal"), reveal and "blocked" or "pin",
        function() redraw(not reveal) end)
    if count > 1 then
        actions[#actions+1] = action(L("secret.reset"), "active", function()
            KH.settings.secretHints[site.key] = nil
            redraw(false)
        end)
    end
    Cards.AddSection(sections, nil, nil, actions)
    local done = found(site)
    Cards.AddSection(sections, nil, L(done and "secret.recorded" or "secret.visit"))
    local card = Cards.Show(title(site), L(groups[site.land]) .. "  ·  " .. (done and L("secret.found") or L("secret.hints", count)),
        sections, back, nil, nil, nil, nil, {host = host, embedded = true})
    card.refreshSecrets = function() redraw(reveal) end
end

local function catalog(host, land, missing, scroll)
    local done, total = Secrets.Progress()
    local sections, tabs, actions, card = {}, {}, {}
    local function refresh() catalog(host, land, missing, card.scroll:GetVerticalScroll()) end
    for i, key in ipairs(groups) do
        local n, size = 0, 0
        for _, site in ipairs(sites) do
            if site.land == i then
                size = size + 1
                if found(site) then n = n + 1 end
            end
        end
        tabs[i] = {label = L(key) .. ("  %d/%d"):format(n, size), icon = "zone", selected = land == i,
            run = function() catalog(host, i, missing) end}
    end
    for _, site in ipairs(sites) do
        local visited = found(site)
        if site.land == land and (not missing or not visited) then
            local function open()
                local offset = card.scroll:GetVerticalScroll()
                detail(host, site, function() catalog(host, land, missing, offset) end, false)
            end
            actions[#actions+1] = {label = title(site), run = open,
                visual = {icon = visited and "done" or "search", bossArt = site.art,
                    detail = status(site), color = visited and green or nil}}
        end
    end
    if #actions == 0 then
        Cards.AddSection(sections, L("secret.complete"), L("secret.allFound"), nil, {icon="done", color=green})
    else
        Cards.AddSection(sections, nil, nil, actions)
    end
    local filter = {label=L("pets.only_missing"), checked=missing,
        change=function(value) catalog(host, land, value) end}
    card = Cards.Show(L("secret.title"), L("secret.progress", done, total), sections, nil, nil, nil, nil, tabs,
        {host=host, embedded=true, headerProgress=100*done/total, headerFilter=filter})
    if scroll then card.scroll:SetVerticalScroll(math.min(scroll, card.scroll:GetVerticalScrollRange())) end
    card.refreshSecrets = refresh
end

function UI.RenderSecrets(frame)
    local land = UnitFactionGroup("player") == "Alliance" and 2 or 1
    catalog(frame.album.panel, land, false)
end

function UI.OpenSecrets()
    if InCombatLockdown() then print(KH.displayName .. " · " .. L("secret.combat")); return end
    UI.OpenChronicle()
    local album = UI.chronicle.album
    if album.panel.page then album.panel.page:Hide() end
    album.selectCategory("secrets")
    Secrets.Check()
end
