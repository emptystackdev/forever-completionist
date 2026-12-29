local addonName, KH = ...
local L, Skin, UI = KH.Locale.Text, KH.Skin, KH.UI
local Chronicle = {}
KH.Chronicle = Chronicle

local NAV_TOP, NAV_HEIGHT = 62, 42
-- Leave 8 px above and below the tabs. Dashboards have a 64 px top inset.
local CONTENT_OFFSET = NAV_TOP + NAV_HEIGHT + 8 - 64
local WIDTH, HEIGHT = 904, 700 + CONTENT_OFFSET
local INSET = 28
local INNER = WIDTH - 2 * INSET
local HERO_TOP = -68
local PORTRAIT_WIDTH, PORTRAIT_HEIGHT = 276, 340
local RAID_MINIMUM_LEVEL = 55

local collections = {
    {view = "books", title = "books.title"},
    {view = "companions", title = "pets.tab"},
    {view = "mounts", title = "mounts.tab"},
    {view = "toys", title = "toys.tab"},
    {view = "recipes", title = "recipes.cooking"},
    {view = "tabards", title = "tabards.tab"},
    {view = "keys", title = "keys.tab"},
    {view = "exploration", title = "explore.title"},
    {view = "rares", title = "rares.tab"},
    {view = "flights", title = "flights.tab"},
    {view = "sets", title = "sets.tab"},
}

local function setProgress(bar, done, total)
    bar:SetValue(total and total > 0 and done / total or 0)
    Skin.Progress(bar, total and total > 0 and done == total)
end

local function renderMap(map, mapID)
    if map.mapID == mapID then return end
    map.mapID = nil
    for _, tile in pairs(map.tiles) do tile:Hide() end
    map.fallback:Show()

    if not (mapID and C_Map and C_Map.GetMapArtLayers and C_Map.GetMapArtLayerTextures) then return end
    local layers = C_Map.GetMapArtLayers(mapID)
    local layer = layers and layers[1]
    if not (layer and (layer.layerWidth or 0) > 0 and (layer.layerHeight or 0) > 0
        and (layer.tileWidth or 0) > 0 and (layer.tileHeight or 0) > 0) then
        return
    end
    local textures = C_Map.GetMapArtLayerTextures(mapID, 1)
    if type(textures) ~= "table" or not textures[1] then return end
    map.mapID = mapID

    local width, height = map:GetWidth(), map:GetHeight()
    local scale = math.max(width / layer.layerWidth, height / layer.layerHeight)
    local tileWidth, tileHeight = layer.tileWidth * scale, layer.tileHeight * scale
    local startX = (width - layer.layerWidth * scale) / 2
    local startY = (height - layer.layerHeight * scale) / 2
    local columns = math.ceil(layer.layerWidth / layer.tileWidth)
    for index, file in ipairs(textures) do
        local x = startX + ((index - 1) % columns) * tileWidth
        local y = startY + math.floor((index - 1) / columns) * tileHeight
        local left, top = math.max(0, x), math.max(0, y)
        local right, bottom = math.min(width, x + tileWidth), math.min(height, y + tileHeight)
        if left < right and top < bottom then
            local tile = map.tiles[index] or map:CreateTexture(nil, "ARTWORK")
            map.tiles[index] = tile
            tile:ClearAllPoints()
            tile:SetPoint("TOPLEFT", left, -top)
            tile:SetSize(right - left, bottom - top)
            tile:SetTexture(file)
            tile:SetTexCoord((left - x) / tileWidth, (right - x) / tileWidth,
                (top - y) / tileHeight, (bottom - y) / tileHeight)
            tile:SetVertexColor(unpack(map.tint))
            tile:Show()
            map.fallback:Hide()
        end
    end
end

local function fit(frame)
    local width, height = UIParent:GetWidth(), UIParent:GetHeight()
    frame:SetScale(math.min(1, (width - 32) / WIDTH, (height - 32) / HEIGHT))
end

local function positionFrame(frame)
    local position = KH.settings.chroniclePosition
    frame:ClearAllPoints()
    if position then
        frame:SetPoint(position.point, UIParent, position.relativePoint, position.x, position.y)
    else
        frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    end
end

function Chronicle.ResetPosition()
    KH.settings.chroniclePosition = nil
    if UI.chronicle then positionFrame(UI.chronicle) end
end

local function createPortrait(frame, parent)
    local stage = CreateFrame("Frame", nil, parent)
    stage:SetPoint("TOPLEFT", 1, -1)
    stage:SetSize(PORTRAIT_WIDTH - 2, PORTRAIT_HEIGHT)
    stage.tiles, stage.tint = {}, {.45, .42, .37}
    stage.fallback = stage:CreateTexture(nil, "BACKGROUND")
    stage.fallback:SetAllPoints()
    stage.fallback:SetColorTexture(.14, .11, .08)
    local shade = stage:CreateTexture(nil, "OVERLAY")
    shade:SetAllPoints()
    shade:SetColorTexture(.09, .07, .05, .27)
    frame.portraitBackdrop = stage

    local fallback = stage:CreateTexture(nil, "ARTWORK")
    fallback:SetPoint("CENTER")
    fallback:SetSize(112, 112)
    Skin.SetIcon(fallback, "quests")
    local model = CreateFrame("PlayerModel", nil, stage)
    model:SetPoint("TOPLEFT", 22, -4)
    model:SetPoint("BOTTOMRIGHT", -22, 4)
    model:SetPortraitZoom(0)
    model.angle = -.27
    model:EnableMouse(true)
    model:RegisterForDrag("LeftButton")

    model:SetScript("OnEnter", function(self)
        UI.ShowTooltip(self, L("chronicle.rotate_character"), {})
    end)
    model:SetScript("OnLeave", UI.HideTooltip)
    local function loadModel()
        fallback:Show()
        if SetPortraitTexture then
            fallback:SetTexCoord(0, 1, 0, 1)
            fallback:SetVertexColor(1, 1, 1)
            SetPortraitTexture(fallback, "player")
        end
        model.loaded = true
        model:SetUnit("player", false, true)
    end
    model:SetScript("OnModelLoaded", function(self)
        if not self.loaded then return end
        self:SetRotation(self.angle, false)
        fallback:Hide()
    end)
    model:SetScript("OnDragStart", function(self)
        self.cursor = GetCursorPosition()
        self:SetScript("OnUpdate", function(turned)
            local x = GetCursorPosition()
            turned.angle = turned.angle + (x - turned.cursor) / turned:GetEffectiveScale() * .015
            turned.cursor = x
            turned:SetRotation(turned.angle, false)
        end)
    end)
    model:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
    local function clearModel()
        if not model.loaded then return end
        model:SetScript("OnUpdate", nil)
        model.loaded = nil
        model:ClearModel()
        UI.HideTooltip()
    end
    frame.dashboard:SetScript("OnHide", clearModel)
    frame:HookScript("OnHide", clearModel)
    frame:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
    frame:RegisterEvent("PLAYER_ENTERING_WORLD")
    frame:RegisterEvent("QUEST_TURNED_IN")
    frame:SetScript("OnEvent", function(_, event, questID)
        if event == "QUEST_TURNED_IN" then
            for _, q in ipairs(frame.progressSample and frame.progressSample.rows or {}) do
                if q.id == questID then
                    if q.group == "main" and q.progressStatus ~= "done" then frame.turnIns[questID] = true end
                    break
                end
            end
            return
        end
        if frame:IsShown() and frame.dashboard:IsShown() and model.loaded then model:RefreshUnit() end
    end)

    frame.loadPortrait = function()
        if frame.dashboard:IsShown() and not model.loaded then loadModel() end
    end
end

local views = {
    {"album", "album.title", "chronicle.nav.album"},
    {"character", "album.character", "chronicle.nav.character"},
    {"characters", "characters.tab", "chronicle.nav.characters"},
    {"statistics", "stats.tab", "chronicle.nav.statistics"},
    {"achievements", "aw.title", "chronicle.nav.achievements"},
    {"stories", "journal.tab", "chronicle.nav.stories"},
}

function Chronicle.HasNewStatistics()
    return not KronikaAzerothPreferences.seenStatistics
end

function Chronicle.HasNewAchievements()
    return not KronikaAzerothPreferences.seenAchievements
end

local function createViewTabs(frame, text, button, rowIcon)
    local gap = 6
    local width = (WIDTH - 40 - gap * (#views - 1)) / #views
    frame.viewTabs = {}
    for i, spec in ipairs(views) do
        local key = spec[1]
        local tab = button(frame, L(spec[2]), 20 + (i - 1) * (width + gap), -NAV_TOP, width, function()
            KH.settings.chronicleView = key
            Chronicle.ShowDashboard(frame)
        end, "section", 12)
        tab:SetHeight(NAV_HEIGHT)
        tab.icon = rowIcon(tab, key, 20, 7)
        tab.caption:ClearAllPoints()
        tab.caption:SetPoint("TOPLEFT", 32, -4)
        tab.caption:SetSize(width - 36, 17)
        if tab.caption:GetUnboundedStringWidth() > width - 36 then
            tab.caption:SetFont(Skin.FontPath(), 11, "")
        end
        tab.caption:SetJustifyH("LEFT")
        tab.hint = text(tab, "GameFontDisableSmall", 32, -23, width - 36, 10)
        tab.hint:SetText(L(spec[3]))
        tab.band = Skin.Band(tab, "Parchment-Horizontal", .65, nil, .50)
        tab.selected = Skin.Selected(tab)
        tab.selected:SetWidth(width - 2)
        frame.viewTabs[key] = tab
    end
    for _, key in ipairs({"statistics", "achievements"}) do
        local tab = frame.viewTabs[key]
        tab.badge = text(tab, "GameFontNormal", width - 41, -23, 36, 9)
        tab.badge:SetJustifyH("RIGHT")
        tab.badge:SetText(L("chronicle.nav.new"))
    end
end

local function selectViewTab(frame, onDetailPage)
    local active = KH.settings.chronicleView
    if not frame.viewTabs[active] then active = "album" end
    for key, tab in pairs(frame.viewTabs) do
        local selected = key == active
        tab.selected:SetShown(selected)
        tab.band:SetShown(selected)
        Skin.SetIcon(tab.icon, key, selected)
        tab:SetEnabled(not selected or onDetailPage)
    end
    frame.viewTabs.statistics.badge:SetShown(Chronicle.HasNewStatistics())
    frame.viewTabs.achievements.badge:SetShown(Chronicle.HasNewAchievements())
end

function Chronicle.ShowDashboard(frame)
    if frame.page then frame.page:Hide() end
    frame.pageBack.action = nil
    frame.pageBack:Hide()
    frame.pageTrail:Hide()
    local character = KH.settings.chronicleView == "character"
    local characters = KH.settings.chronicleView == "characters"
    local statistics = KH.settings.chronicleView == "statistics"
    local achievements = KH.settings.chronicleView == "achievements"
    local stories = KH.settings.chronicleView == "stories"
    if stories and not frame.stories then frame.stories = frame.createStories() end
    if frame.stories then
        frame.stories:SetShown(stories)
        if not stories then frame.stories.previous = nil end
    end
    Skin.HeaderHeight(frame, 54)
    frame.TitleText:Hide()
    frame.dashboardHeader:Show()
    frame.progressHeader:SetShown(not characters and not statistics and not achievements and not stories)
    frame.dashboard:SetShown(character)
    frame.album:SetShown(not character and not characters and not statistics and not achievements and not stories)
    if achievements and not frame.achievements then frame.achievements = frame.createAchievements() end
    if frame.achievements then frame.achievements:SetShown(achievements) end
    if statistics and not frame.statistics then frame.statistics = frame.createStatistics() end
    if frame.statistics then frame.statistics:SetShown(statistics) end
    if characters and not frame.roster then frame.roster = frame.createRoster() end
    if frame.roster then frame.roster:SetShown(characters) end
    if stories then KH.StoryJournal.Render(frame.stories)
    elseif statistics then
        KH.StatisticsPanel.Render(frame.statistics)
        if frame.statistics:IsVisible() and Chronicle.HasNewStatistics() then
            KronikaAzerothPreferences.seenStatistics = true
        end
    elseif achievements then
        KH.AchievementPanel.Render(frame.achievements)
        if frame.achievements:IsVisible() then KronikaAzerothPreferences.seenAchievements = true end
    elseif characters then KH.Characters.Render(frame.roster)
    elseif character then frame.loadPortrait()
    else KH.AchievementAlbum.Render(frame, true) end
    UI.chronicleButton.new:SetShown(Chronicle.HasNewAchievements() or Chronicle.HasNewStatistics())
    selectViewTab(frame, false)
end

function Chronicle.ShowPage(frame, previous, backLabel, breadcrumb)
    frame.dashboard:Hide()
    frame.album:Hide()
    if frame.roster then frame.roster:Hide() end
    if frame.statistics then frame.statistics:Hide() end
    if frame.achievements then frame.achievements:Hide() end
    if frame.stories then frame.stories:Hide() end
    frame.dashboardHeader:Hide()
    selectViewTab(frame, true)
    frame.TitleText:Show()
    Skin.HeaderHeight(frame, 54)
    frame.pageBack.action = previous or function() Chronicle.ShowDashboard(frame) end
    frame.pageBack:SetText(backLabel and ("‹  " .. backLabel) or L("panel.back"))
    frame.pageBack:Show()
    frame.pageTrail:SetText(breadcrumb)
    frame.pageTrail:Show()
end

function Chronicle.Create(label, button, rowIcon, edit)
    local function text(parent, kind, x, y, width, size)
        local region = label(parent, kind, x, y, width)
        region:SetFont(Skin.FontPath(), size, "")
        region:SetWordWrap(false)
        return region
    end

    local frame = Skin.Frame("ForeverCompletionistChronicle", UIParent, 54)
    frame:SetSize(WIDTH, HEIGHT)
    frame:SetFrameStrata("HIGH")
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    fit(frame)
    positionFrame(frame)

    Skin.DraggableHeader(frame, "chroniclePosition")
    frame.dragHandle:SetHeight(49)
    frame.TitleText:SetFont(Skin.FontPath(), 24, "")
    frame.TitleText:ClearAllPoints()
    frame.TitleText:SetPoint("TOPLEFT", INSET, -16)
    frame.TitleText:SetWidth(221)
    frame.TitleText:SetText(L("chronicle.title"))
    table.insert(UISpecialFrames, "ForeverCompletionistChronicle")

    -- Keep all dashboards and their quest pages on the same origin below the menu.
    local content = CreateFrame("Frame", nil, frame)
    content:SetPoint("TOPLEFT", 0, -CONTENT_OFFSET)
    content:SetSize(WIDTH, HEIGHT - CONTENT_OFFSET)
    frame.content = content
    frame.pageBack = button(content, "", INSET, HERO_TOP, 214,
        function(self) self.action() end, "primary", 15)
    frame.pageBack:SetHeight(36)
    frame.pageBack:Hide()
    frame.pageTrail = text(content, "GameFontDisableSmall", INSET + 230, HERO_TOP - 9, INNER - 230, 13)
    frame.pageTrail:Hide()
    local dashboard = CreateFrame("Frame", nil, content)
    dashboard:SetAllPoints()
    frame.dashboard = dashboard
    local album = KH.AchievementAlbum
    frame.turnIns = {}
    frame.dashboardHeader = album.CreateHeader(frame, text)
    local portrait, body = album.CreatePanels(dashboard, PORTRAIT_WIDTH)
    createPortrait(frame, portrait)

    local inner = PORTRAIT_WIDTH - 32
    local pin = rowIcon(portrait, "pin", 16, 0)
    pin:ClearAllPoints()
    pin:SetPoint("TOPLEFT", 15, -PORTRAIT_HEIGHT - 12)
    text(portrait, "GameFontDisableSmall", 37, -PORTRAIT_HEIGHT - 13, inner - 21, 12):SetText(L("zone.current"))
    frame.zone = text(portrait, "GameFontNormal", 16, -PORTRAIT_HEIGHT - 33, inner, 18)
    frame.zone:SetWordWrap(true)
    frame.zone:SetHeight(42)
    frame.zone:SetJustifyV("TOP")
    frame.zoneCount = text(portrait, "GameFontHighlightSmall", 16, -419, inner, 12)
    frame.zoneBar = Skin.SmallMeter(portrait, 17, -440, inner - 2, 6)
    button(portrait, L("chronicle.all_progress"), 16, -463, 132,
        function() UI.ShowCompact("overall") end, "standard", 12)
    button(portrait, L("quest.tab"), 154, -463, inner - 138,
        function() UI.ShowCompact("quests") end, "standard", 12)

    local journal = CreateFrame("Frame", nil, body)
    journal:SetPoint("TOPLEFT", 15, 0)
    journal:SetSize(body:GetWidth() - 30, body:GetHeight())
    local JOURNAL_WIDTH = journal:GetWidth()
    text(journal, "GameFontNormal", 0, -12, JOURNAL_WIDTH - 150, 20):SetText(L("chronicle.zone_quests"))
    frame.zoneAction = button(journal, L("chronicle.quest_list"), JOURNAL_WIDTH - 140, -12, 140,
        function()
            if frame.zoneID and not InCombatLockdown() then UI.OpenChronicleZone(frame, frame.zoneID) end
        end, "standard", 12)

    local tasks = CreateFrame("Frame", nil, journal)
    tasks:SetPoint("TOPLEFT", 0, -48)
    tasks:SetWidth(JOURNAL_WIDTH)
    frame.tasks, frame.highlights = tasks, {}
    for i = 1, KH.Core.ZONE_HIGHLIGHT_LIMIT do
        local row = button(tasks, "", 0, -(i - 1) * 43, JOURNAL_WIDTH, function(self)
            if self.quest and not InCombatLockdown() then
                UI.QuestDetails(KH.Adapter.CardQuest(self.quest.id) or self.quest,
                    function() Chronicle.ShowDashboard(frame) end, nil, frame, L("chronicle.back_overview"))
            end
        end, "action")
        Skin.CardAction(row)
        row:SetHeight(41)
        row.icon = rowIcon(row, "quests", 21, 10)
        row.name = text(row, "GameFontHighlightSmall", 41, -3, JOURNAL_WIDTH - 70, 14)
        row.status = text(row, "GameFontDisableSmall", 41, -24, JOURNAL_WIDTH - 70, 11)
        text(row, "GameFontNormal", JOURNAL_WIDTH - 21, -11, 12, 16):SetText("›")
        frame.highlights[i] = row
    end
    frame.empty = text(tasks, "GameFontDisableSmall", 0, -8, JOURNAL_WIDTH, 13)

    local links = CreateFrame("Frame", nil, journal)
    links:SetPoint("TOPLEFT", tasks, "BOTTOMLEFT", 0, -10)
    links:SetWidth(JOURNAL_WIDTH)
    frame.links = links
    local function journalLink(key, icon, x, run)
        local width = (JOURNAL_WIDTH - 12) / 2
        local link = button(links, L(key), x, 0, width, run, "standard", 13)
        link:SetHeight(33)
        rowIcon(link, icon, 18, 12)
        link.caption:ClearAllPoints()
        link.caption:SetPoint("LEFT", 40, 0)
        link.caption:SetWidth(width - 50)
        link.caption:SetJustifyH("LEFT")
        return link
    end
    frame.openZoneGuide = function()
        local area = frame.zoneID
        if not area or InCombatLockdown() then return end
        local summary = UI.summary
        if not summary or summary.zoneID ~= area then summary = KH.Adapter.Scan(area) end
        if summary then UI.OpenGuide(summary, function() Chronicle.ShowDashboard(frame) end, frame) end
    end
    frame.openGuide = journalLink("guide.zone_story_button", "books", 0, frame.openZoneGuide)
    journalLink("dungeon.list", "dungeon", (JOURNAL_WIDTH + 12) / 2, function() UI.ShowCompact("dungeons") end)

    frame.openRaid = function()
        if not frame.route or not frame.quest or InCombatLockdown() then return end
        UI.RenderRaids(frame, "onyxia", false, nil, true)
    end
    frame.raid = button(links, "", 0, -41, JOURNAL_WIDTH, frame.openRaid, "action")
    Skin.CardAction(frame.raid)
    frame.raid:SetHeight(43)
    rowIcon(frame.raid, "dungeon", 21, 10)
    text(frame.raid, "GameFontNormal", 41, -3, JOURNAL_WIDTH - 230, 14):SetText(L("chronicle.onyxia"))
    frame.raidQuest = text(frame.raid, "GameFontHighlightSmall", 41, -24, JOURNAL_WIDTH - 70, 11)
    local raidCaption = text(frame.raid, "GameFontDisableSmall", JOURNAL_WIDTH - 191, -6, 166, 11)
    raidCaption:SetJustifyH("RIGHT")
    raidCaption:SetText(L("chronicle.raid_preparation"))
    text(frame.raid, "GameFontNormal", JOURNAL_WIDTH - 21, -11, 12, 16):SetText("›")
    frame.raid:Hide()

    local shelf = CreateFrame("Frame", nil, journal)
    shelf:SetPoint("TOPLEFT", links, "BOTTOMLEFT", 0, -6)
    local columns, pitch = 2, 31
    local gap = 12
    local width = (JOURNAL_WIDTH - gap) / columns
    shelf:SetSize(JOURNAL_WIDTH, 35 + math.ceil(#collections / columns) * pitch)
    Skin.Divider(shelf, 0, 0, JOURNAL_WIDTH)
    text(shelf, "GameFontNormal", 0, -9, JOURNAL_WIDTH, 17):SetText(L("collections.tab"))
    frame.collections = {}
    for index, spec in ipairs(collections) do
        local view = spec.view
        local x = ((index - 1) % columns) * (width + gap)
        local y = -35 - math.floor((index - 1) / columns) * pitch
        local tile = button(shelf, "", x, y, width, function()
            if view == "sets" then frame.album.selectCategory("sets")
            elseif view == "recipes" then UI.SelectProfession(185) else UI.ShowCompact(view) end
        end, "action")
        tile:SetHeight(pitch - 4)
        Skin.CardAction(tile)
        local icon = Skin.FramedIcon(tile, 3, -1, 25)
        icon:SetTexture(Skin.CollectionIcon(spec.view))
        icon:SetTexCoord(.07, .93, .07, .93)
        tile.name = text(tile, "GameFontHighlightSmall", 40, -2, width - 134, 13)
        tile.name:SetText(L(spec.title))
        tile.count = text(tile, "GameFontDisableSmall", width - 90, -3, 80, 12)
        tile.count:SetJustifyH("RIGHT")
        tile.bar = Skin.SmallMeter(tile, 41, -19, width - 52, 5)
        frame.collections[view] = tile
    end
    if #collections % columns == 1 then
        frame.collectionPlaceholder = Skin.CollectionPlaceholder(shelf, frame.collections[collections[#collections].view], gap)
    end
    frame.album = album.Create(frame, text, button, collections)
    frame.createRoster = function() return KH.Characters.Create(frame, text, button, edit) end
    frame.createStatistics = function() return KH.StatisticsPanel.Create(frame, text, button) end
    frame.createAchievements = function() return KH.AchievementPanel.Create(frame, text, button) end
    frame.createStories = function() return KH.StoryJournal.Create(frame, text, button, rowIcon, edit) end
    createViewTabs(frame, text, button, rowIcon)
    frame:Hide()
    return frame
end

function Chronicle.RefreshCollections(frame, only)
    if not frame or not frame:IsShown() then return end
    for _, spec in ipairs(collections) do
        local view = spec.view
        if not only or only == view then
            local tile = frame.collections[view]
            local entries, done, total = UI.CollectionSnapshot(view)
            KH.Characters.Collection(view, done, total)
            tile.done, tile.total, tile.entries = done, total, entries
            local catalog = view == "recipes" and KH.RecipeBook.Active(185) == false
            tile.count:SetText(catalog and L("profession.catalog") or total and L("chronicle.fraction", done, total) or "—")
            setProgress(tile.bar, done, total)
        end
    end
    KH.AchievementAlbum.Render(frame)
    local gear = frame.album.gear
    if gear and gear:IsVisible() and (not only or only == "sets") then gear.refresh() end
    local panel = frame.album.professions
    if panel and panel:IsVisible() and (not only or only == "recipes") then panel.refresh() end
    KH.Characters.Render(frame.roster)
end

local function stopReward(frame)
    frame:SetScript("OnUpdate", nil)
    frame.glow:Hide()
    frame.reward:Hide()
end

local function showReward(frame, goal, gained)
    frame.reward:SetText(goal and L("chronicle.goal_reached", goal) or L("chronicle.quest_gain", gained))
    frame.reward:Show()
    frame.glow:SetColorTexture(1, .84, .45, .55)
    frame.glow:Show()
    local elapsed = 0
    frame:SetScript("OnUpdate", function(_, dt)
        elapsed = elapsed + dt
        if elapsed < 1.2 then
            local alpha = .55 * (1 - elapsed / 1.2)
            frame.glow:SetColorTexture(1, .84, .45, alpha)
        else
            frame.glow:Hide()
        end
        if elapsed >= 4 then stopReward(frame) end
    end)
end

local function noteProgress(frame, sample)
    local previous = frame.progressSample
    if previous == sample then return end
    frame.progressSample = sample
    if not (sample and previous and sample.total == previous.total
        and sample.ultraCompletionist == previous.ultraCompletionist) then
        frame.turnIns = {}
        stopReward(frame)
        return
    end
    if not next(frame.turnIns) then return end
    -- A turn-in can precede the database refresh. Wait for its completion flag.
    local confirmed = 0
    for _, q in ipairs(sample.rows or {}) do
        if frame.turnIns[q.id] and (q.progressStatus == "done" or q.group ~= "main") then
            frame.turnIns[q.id] = nil
            if q.group == "main" then confirmed = confirmed + 1 end
        end
    end
    local gained = math.min(confirmed, sample.done - previous.done)
    if gained > 0 then
        local mark = math.floor(sample.percent / 5) * 5
        showReward(frame, mark > previous.percent and mark or nil, gained)
    end
end

function Chronicle.Refresh(frame, player, zoneID, zoneName, zone, overall, snapshot)
    fit(frame)
    local level = UnitLevel("player")
    local race = UnitRace and UnitRace("player")
    local class = UnitClass and UnitClass("player")
    local profile = {L("chronicle.level", level or 0)}
    if race then profile[#profile + 1] = race end
    if class then profile[#profile + 1] = class end
    frame.character:SetText(player)
    frame.characterMeta:SetText(table.concat(profile, "  ·  "))
    frame.loadPortrait()

    frame.zone:SetText(zoneName and zoneName ~= "" and zoneName or L("loading.unavailable"))
    frame.zoneID = zoneID
    frame.openGuide:SetEnabled(zoneID ~= nil and UI.zoneReady)
    frame.openGuide:SetText(L(zoneID and KH.Adapter.IsDungeon(zoneID) and "guide.dungeon_button" or "guide.zone_story_button"))
    local map = zoneID and KH.Adapter.UiMap(zoneID)
    map = map or C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")
    renderMap(frame.portraitBackdrop, map)
    renderMap(frame.album.zoneMap, map)

    local progress = overall and overall.loaded ~= false and (overall.unknown or 0) == 0 and overall
    local percent = progress and progress.percent
    frame.percent:SetText(percent and (math.floor(percent) .. "%") or "—")
    frame.progressCaption:SetText(percent and L("chronicle.quest_fraction", progress.done, progress.total)
        or UI.overallMessage or L(UI.overallLoading and "loading.calculating" or overall and not overall.percent
            and "progress.no_main" or "loading.waiting"))
    noteProgress(frame, percent and progress or nil)
    local goal = Skin.NextMilestone(percent)
    if goal then
        local remaining = math.ceil(progress.total * goal / 100) - progress.done
        frame.milestone:SetText(L("chronicle.milestone", goal, remaining))
    else
        frame.milestone:SetText(percent == 100 and L("chronicle.complete") or "")
    end
    Skin.SetMeterProgress(frame.bar, percent, goal)
    frame.zoneAction:SetEnabled(zoneID ~= nil and UI.zoneReady)
    local loaded = zone and zone.loaded ~= false
    local counted = loaded and zone.total and zone.total > 0 and (zone.unknown or 0) == 0
    frame.zoneCount:SetText(counted and L("chronicle.quest_fraction", zone.done, zone.total)
        or L(not loaded and "loading.waiting_zone" or zone.total == 0 and "progress.no_main" or "completion.unverified"))
    frame.zoneBar:SetShown(counted == true)
    if counted then setProgress(frame.zoneBar, zone.done, zone.total) end
    local rows = loaded and (zone.highlights or zone.rows and KH.Core.ZoneHighlights(zone.rows)) or {}
    for i, row in ipairs(frame.highlights) do
        local q = rows[i]
        row.quest = q
        row:SetShown(q ~= nil)
        if q then
            Skin.SetIcon(row.icon, q.status)
            row.name:SetText(string.format("[%s] %s", q.level and q.level > 0 and q.level or "?", q.name))
            row.status:SetText(L("status." .. q.status))
        end
    end
    frame.empty:SetShown(#rows == 0)
    frame.empty:SetText(L(not loaded and "loading.waiting_zone" or (zone.unknown or 0) > 0 and "completion.unverified"
        or "chronicle.no_actionable"))
    frame.tasks:SetHeight(math.max(34, #rows * 43 - 2))

    local route = level and level >= RAID_MINIMUM_LEVEL and KH.RaidPrep.routes[UnitFactionGroup("player")] or nil
    if frame.route ~= route or UI.loading then frame.quest, frame.attuned = nil, false end
    frame.route = route
    if route and snapshot then
        local chain = KH.RaidPrep.Chain(route, snapshot)
        frame.quest, frame.attuned = chain.next, chain.finished
        frame.recommendQuest = KH.RaidPrep.Recommend(chain)
    end
    local quest = frame.quest
    local recommendRaid = quest ~= nil and not frame.attuned and UI.zoneReady and frame.recommendQuest
        and not KH.RaidPrep.Item(16309).ready
    frame.raid:SetShown(recommendRaid)
    frame.links:SetHeight(recommendRaid and 84 or 33)
    frame.raidQuest:SetText(recommendRaid and quest.name or "")
    frame.album.summary, frame.album.snapshot = overall, snapshot
    if snapshot then KH.StoryJournal.Render(frame.stories, snapshot) end
    KH.StatisticsPanel.Render(frame.statistics)
    KH.AchievementAlbum.Render(frame)
    KH.Characters.Render(frame.roster)
end
