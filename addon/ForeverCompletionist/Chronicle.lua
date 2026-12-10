local addonName, KH = ...
local L, Skin, UI = KH.Locale.Text, KH.Skin, KH.UI
local Chronicle = {}
KH.Chronicle = Chronicle

local WIDTH, HEIGHT = 904, 700
local INSET, GUTTER = 28, 26
local INNER = WIDTH - 2 * INSET
local HERO_TOP = -80
local DASHBOARD_TOP = -143
local PORTRAIT_WIDTH, PORTRAIT_HEIGHT = 276, 340
local JOURNAL_WIDTH = INNER - PORTRAIT_WIDTH - GUTTER
local RAID_MINIMUM_LEVEL = 55

local collections = {
    {view = "books", title = "books.title", texture = "INV_Misc_Book_09"},
    {view = "companions", title = "pets.tab", texture = "INV_Box_PetCarrier_01"},
    {view = "mounts", title = "mounts.tab", texture = "Ability_Mount_RidingHorse"},
    {view = "toys", title = "toys.tab", texture = "INV_Misc_Toy_02"},
    {view = "recipes", title = "recipes.cooking", texture = "INV_Misc_Food_15"},
}

-- Forever adds Blood and Thunder before Warlord's Command. The first three
-- skull quests are one stage and may be finished in any order.
-- https://www.wowhead.com/forever/guide/raids/onyxias-lair-attunement-guide
local onyxia = {
    Horde = {
        stages = {98325, 4903, 4941, 4974, 6566, 6567, 6568, 6569, 6570, {6584, 6582, 6583}, 6585, 6601, 6602},
    },
    Alliance = {
        stages = {4182, 4183, 4184, 4185, 4186, 4223, 4224, 4241, 4242, 4264, 4282, 4322, 6402, 6403, 6501, 6502},
    },
}
local questPriority = {ready = 4, active = 3, available = 2, blocked = 1, unknown = 0, excluded = 0}

local function readStage(stage, snapshot)
    if type(stage) == "number" then
        local quest = KH.Adapter.CardQuest(stage, snapshot)
        return quest and quest.status == "done", quest
    end
    local done, nextQuest = true, nil
    for _, id in ipairs(stage) do
        local quest = KH.Adapter.CardQuest(id, snapshot)
        if not quest or quest.status ~= "done" then
            done = false
            if quest and (not nextQuest or (questPriority[quest.status] or 0) > (questPriority[nextQuest.status] or 0)) then
                nextQuest = quest
            end
        end
    end
    return done, nextQuest
end

local function attunementState(route, snapshot)
    local done, lastQuest = readStage(route.stages[#route.stages], snapshot)
    if done then return lastQuest, true end
    local nextQuest = lastQuest
    for index = #route.stages - 1, 1, -1 do
        local stageDone, quest = readStage(route.stages[index], snapshot)
        if stageDone then break end
        nextQuest = quest
    end
    return nextQuest, false
end

local function progressBar(parent, x, y, width, height)
    local bar = CreateFrame("StatusBar", nil, parent)
    bar:SetPoint("TOPLEFT", x, y)
    bar:SetSize(width, height)
    Skin.Bar(bar)
    bar:SetMinMaxValues(0, 1)
    return bar
end

local function setProgress(bar, done, total)
    bar:SetValue(total and total > 0 and done / total or 0)
    Skin.Progress(bar, total and total > 0 and done == total)
end

local function illustration(region, path, size, x, y)
    local texture = region:CreateTexture(nil, "ARTWORK")
    texture:SetPoint("TOPLEFT", x, y)
    texture:SetSize(size, size)
    texture:SetTexture("Interface\\Icons\\" .. path)
    texture:SetTexCoord(.07, .93, .07, .93)
    return texture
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

local function createPortrait(frame, parent, text)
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

    frame.character = text(parent, "GameFontNormal", 16, -PORTRAIT_HEIGHT - 12, PORTRAIT_WIDTH - 32, 18)
    frame.character:SetWordWrap(true)
    frame.characterMeta = text(parent, "GameFontDisableSmall", 0, 0, PORTRAIT_WIDTH - 32, 12)
    frame.characterMeta:ClearAllPoints()
    frame.characterMeta:SetPoint("TOPLEFT", frame.character, "BOTTOMLEFT", 0, -4)
    frame.loadPortrait = function()
        if frame.dashboard:IsShown() and not model.loaded then loadModel() end
    end
end

local function selectViewTab(frame, onDetailPage)
    local active = KH.settings.chronicleView == "character" and "character" or "album"
    for key, tab in pairs(frame.viewTabs) do
        local selected = key == active
        tab.selected:SetShown(selected)
        tab:SetEnabled(not selected or onDetailPage)
    end
end

function Chronicle.ShowDashboard(frame)
    if frame.page then frame.page:Hide() end
    frame.pageBack.action = nil
    frame.pageBack:Hide()
    frame.pageTrail:Hide()
    local character = KH.settings.chronicleView == "character"
    Skin.HeaderHeight(frame, character and 134 or 54)
    frame.TitleText:SetShown(character)
    frame.dashboard:SetShown(character)
    frame.album:SetShown(not character)
    selectViewTab(frame, false)
    if character then frame.loadPortrait() else KH.AchievementAlbum.Render(frame) end
end

function Chronicle.ShowPage(frame, previous, backLabel, breadcrumb)
    frame.dashboard:Hide()
    frame.album:Hide()
    selectViewTab(frame, true)
    frame.TitleText:Show()
    Skin.HeaderHeight(frame, 62)
    frame.pageBack.action = previous or function() Chronicle.ShowDashboard(frame) end
    frame.pageBack:SetText(backLabel and ("‹  " .. backLabel) or L("panel.back"))
    frame.pageBack:Show()
    frame.pageTrail:SetText(breadcrumb)
    frame.pageTrail:Show()
end

function Chronicle.Create(label, button, rowIcon)
    local function text(parent, kind, x, y, width, size)
        local region = label(parent, kind, x, y, width)
        region:SetFont(Skin.FontPath(), size, "")
        region:SetWordWrap(false)
        return region
    end

    local frame = Skin.Frame("ForeverCompletionistChronicle", UIParent, 62)
    frame:SetSize(WIDTH, HEIGHT)
    frame:SetFrameStrata("HIGH")
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    fit(frame)
    positionFrame(frame)

    local drag = CreateFrame("Frame", nil, frame)
    drag:SetPoint("TOPLEFT", 5, -5)
    drag:SetPoint("TOPRIGHT", -48, -5)
    drag:SetHeight(52)
    drag:EnableMouse(true)
    drag:RegisterForDrag("LeftButton")
    frame.dragHandle = drag

    local moving = false
    local function stopMoving()
        if not moving then return end
        moving = false
        frame:StopMovingOrSizing()
        frame:SetUserPlaced(false)
        local point, _, relativePoint, x, y = frame:GetPoint(1)
        KH.settings.chroniclePosition = {point = point, relativePoint = relativePoint, x = x or 0, y = y or 0}
    end
    drag:SetScript("OnDragStart", function()
        frame:StartMoving()
        moving = true
    end)
    drag:SetScript("OnDragStop", stopMoving)
    frame:HookScript("OnHide", stopMoving)
    frame.TitleText:SetFont(Skin.FontPath(), 24, "")
    frame.TitleText:ClearAllPoints()
    frame.TitleText:SetPoint("TOPLEFT", INSET, -16)
    frame.TitleText:SetWidth(221)
    frame.TitleText:SetText(L("chronicle.title"))
    table.insert(UISpecialFrames, "ForeverCompletionistChronicle")

    frame.pageBack = button(frame, "", INSET, HERO_TOP, 214,
        function(self) self.action() end, "primary", 15)
    frame.pageBack:SetHeight(36)
    frame.pageBack:Hide()
    frame.pageTrail = text(frame, "GameFontDisableSmall", INSET + 230, HERO_TOP - 9, INNER - 230, 13)
    frame.pageTrail:Hide()
    local dashboard = CreateFrame("Frame", nil, frame)
    dashboard:SetAllPoints()
    frame.dashboard = dashboard
    local portrait = CreateFrame("Frame", nil, dashboard)
    portrait:SetPoint("TOPLEFT", INSET, DASHBOARD_TOP)
    portrait:SetSize(PORTRAIT_WIDTH, HEIGHT + DASHBOARD_TOP - INSET)
    Skin.Page(portrait)
    createPortrait(frame, portrait, text)

    local inner = PORTRAIT_WIDTH - 32
    Skin.Divider(portrait, 16, -437, inner)
    button(portrait, L("chronicle.all_progress"), 16, -458, 132,
        function() UI.ShowCompact("overall") end, "standard", 12)
    button(portrait, L("quest.tab"), 154, -458, inner - 138,
        function() UI.ShowCompact("quests") end, "quiet", 12)

    local barLeft, barWidth = 188, WIDTH - 188 - 60
    frame.percent = text(dashboard, "GameFontNormal", INSET, -66, 154, 43)
    text(dashboard, "GameFontNormal", barLeft, -55, 292, 16):SetText(L("chronicle.progress"))
    frame.progressCaption = text(dashboard, "GameFontHighlightSmall", barLeft + 298, -58, barWidth - 298, 13)
    frame.progressCaption:SetJustifyH("RIGHT")
    frame.bar = progressBar(dashboard, barLeft, -79, barWidth, 10)
    frame.marks, frame.turnIns = {}, {}
    for goal = 5, 100, 5 do
        local mark = frame.bar:CreateTexture(nil, "OVERLAY")
        mark:SetPoint("BOTTOMRIGHT", frame.bar, "BOTTOMLEFT", barWidth * goal / 100, 0)
        mark:SetSize(goal % 10 == 0 and 2 or 1, goal % 10 == 0 and 12 or 5)
        local number
        if goal % 10 == 0 then
            number = text(dashboard, "GameFontDisableSmall", barLeft + barWidth * goal / 100 - 22, -93, 44, 11)
            number:SetJustifyH("CENTER")
            number:SetText(goal .. "%")
        end
        frame.marks[goal] = {tick = mark, label = number}
    end
    frame.milestone = text(dashboard, "GameFontHighlightSmall", barLeft, -115, barWidth - 220, 12)
    frame.reward = text(dashboard, "GameFontNormal", barLeft + barWidth - 218, -112, 218, 14)
    frame.reward:SetJustifyH("RIGHT")
    frame.reward:Hide()
    frame.glow = frame.bar:CreateTexture(nil, "OVERLAY", nil, 2)
    frame.glow:SetAllPoints(frame.bar:GetStatusBarTexture())
    frame.glow:Hide()

    local journal = CreateFrame("Frame", nil, dashboard)
    journal:SetPoint("TOPLEFT", portrait, "TOPRIGHT", GUTTER, 0)
    journal:SetSize(JOURNAL_WIDTH, portrait:GetHeight())
    local pin = rowIcon(journal, "pin", 16, 0)
    pin:ClearAllPoints()
    pin:SetPoint("TOPLEFT", 0, -2)
    text(journal, "GameFontDisableSmall", 22, -1, JOURNAL_WIDTH - 22, 12):SetText(L("zone.current"))
    frame.zone = text(journal, "GameFontNormal", 0, -21, JOURNAL_WIDTH, 27)
    frame.zoneCount = text(journal, "GameFontHighlightSmall", 0, -63, JOURNAL_WIDTH, 12)
    frame.zoneBar = progressBar(journal, 1, -87, JOURNAL_WIDTH - 2, 5)

    text(journal, "GameFontNormal", 0, -105, JOURNAL_WIDTH - 140, 18):SetText(L("chronicle.zone_quests"))
    frame.zoneAction = button(journal, L("chronicle.quest_list"), JOURNAL_WIDTH - 140, -101, 140,
        function()
            if frame.zoneID and not InCombatLockdown() then UI.OpenChronicleZone(frame, frame.zoneID) end
        end, "standard", 12)

    local tasks = CreateFrame("Frame", nil, journal)
    tasks:SetPoint("TOPLEFT", 0, -140)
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
        UI.OpenAttunement(frame.route, frame.quest.id, function() Chronicle.ShowDashboard(frame) end, frame)
    end
    frame.raid = button(links, "", 0, -43, JOURNAL_WIDTH, frame.openRaid, "action")
    Skin.CardAction(frame.raid)
    frame.raid:SetHeight(45)
    rowIcon(frame.raid, "dungeon", 21, 10)
    text(frame.raid, "GameFontNormal", 41, -3, JOURNAL_WIDTH - 230, 14):SetText(L("chronicle.onyxia"))
    frame.raidQuest = text(frame.raid, "GameFontHighlightSmall", 41, -24, JOURNAL_WIDTH - 70, 11)
    local raidCaption = text(frame.raid, "GameFontDisableSmall", JOURNAL_WIDTH - 191, -6, 166, 11)
    raidCaption:SetJustifyH("RIGHT")
    raidCaption:SetText(L("chronicle.raid_preparation"))
    text(frame.raid, "GameFontNormal", JOURNAL_WIDTH - 21, -11, 12, 16):SetText("›")
    frame.raid:Hide()

    local shelf = CreateFrame("Frame", nil, journal)
    shelf:SetPoint("TOPLEFT", links, "BOTTOMLEFT", 0, -16)
    shelf:SetSize(JOURNAL_WIDTH, 155)
    Skin.Divider(shelf, 0, 0, JOURNAL_WIDTH)
    text(shelf, "GameFontNormal", 0, -14, JOURNAL_WIDTH, 18):SetText(L("collections.tab"))
    local tileWidth = (JOURNAL_WIDTH - 16) / 3
    frame.collections = {}
    for index, spec in ipairs(collections) do
        local view = spec.view
        local x = ((index - 1) % 3) * (tileWidth + 8)
        local y = -48 - math.floor((index - 1) / 3) * 55
        local tile = button(shelf, "", x, y, tileWidth, function() UI.ShowCompact(view) end, "action")
        tile:SetHeight(50)
        Skin.CardAction(tile)
        illustration(tile, spec.texture, 31, 8, -8)
        tile.name = text(tile, "GameFontHighlightSmall", 47, -4, tileWidth - 52, 14)
        tile.name:SetText(L(spec.title))
        tile.count = text(tile, "GameFontDisableSmall", 46, -21, tileWidth - 54, 12)
        tile.count:SetJustifyH("RIGHT")
        tile.bar = progressBar(tile, 48, -39, tileWidth - 60, 3)
        frame.collections[view] = tile
    end
    frame.album = KH.AchievementAlbum.Create(frame, text, button, collections)
    frame.viewTabs = {}
    local function viewTab(key, title, x, width)
        local tab = button(drag, L(title), x, -3, width, function()
            KH.settings.chronicleView = key
            Chronicle.ShowDashboard(frame)
        end, "tab", 16)
        tab:SetHeight(39)
        tab.selected = Skin.Selected(tab)
        tab.selected:SetWidth(width - 26)
        frame.viewTabs[key] = tab
    end
    viewTab("album", "album.title", 261, 192)
    viewTab("character", "album.character", 461, 151)
    frame:Hide()
    return frame
end

function Chronicle.RefreshCollections(frame, only)
    if not frame or not frame:IsShown() then return end
    for _, spec in ipairs(collections) do
        local view = spec.view
        if not only or only == view then
            local tile = frame.collections[view]
            local done, total
            local entries
            if view == "books" then
                if C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted then
                    local rows, delivered, _, target = KH.Books.List("all")
                    entries = rows
                    done, total = delivered, target
                    for _, row in ipairs(rows) do
                        if row.status == "unknown" then done, total = nil, nil; break end
                    end
                end
            else
                local collection = UI.collections[view]
                local prefs = KronikaAzerothPreferences
                local rows, counts = collection.provider.List(prefs[collection.paidPreference] ~= false,
                    false, "", prefs.collectionAccountWide == true)
                entries = rows
                if counts.ready then done, total = counts.owned, counts.target end
            end
            tile.done, tile.total, tile.entries = done, total, entries
            tile.count:SetText(total and L("chronicle.fraction", done, total) or "—")
            setProgress(tile.bar, done, total)
        end
    end
    KH.AchievementAlbum.Render(frame)
end

local function stopReward(frame)
    frame:SetScript("OnUpdate", nil)
    frame.glow:Hide()
    frame.reward:Hide()
    frame.album.reward:Hide()
    frame.album.glow:Hide()
end

local function showReward(frame, goal, gained)
    frame.reward:SetText(goal and L("chronicle.goal_reached", goal) or L("chronicle.quest_gain", gained))
    frame.reward:Show()
    frame.album.reward:SetText(frame.reward:GetText())
    frame.album.reward:Show()
    frame.album.glow:SetColorTexture(1, .84, .45, .55)
    frame.album.glow:Show()
    frame.glow:SetColorTexture(1, .84, .45, .55)
    frame.glow:Show()
    local elapsed = 0
    frame:SetScript("OnUpdate", function(_, dt)
        elapsed = elapsed + dt
        if elapsed < 1.2 then
            local alpha = .55 * (1 - elapsed / 1.2)
            frame.glow:SetColorTexture(1, .84, .45, alpha)
            frame.album.glow:SetColorTexture(1, .84, .45, alpha)
        else
            frame.glow:Hide()
            frame.album.glow:Hide()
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
    setProgress(frame.bar, percent and progress.done, percent and progress.total)
    for mark, region in pairs(frame.marks) do
        local earned = percent and percent >= mark
        if earned then region.tick:SetColorTexture(1, .85, .51)
        else region.tick:SetColorTexture(.47, .36, .24) end
        if region.label then Skin.Label(region.label, earned and "GameFontNormal" or "GameFontDisableSmall") end
    end
    noteProgress(frame, percent and progress or nil)
    local goal
    if percent and percent < 100 then
        goal = math.min(100, (math.floor(percent / 5) + 1) * 5)
        local remaining = math.ceil(progress.total * goal / 100) - progress.done
        frame.milestone:SetText(L("chronicle.milestone", goal, remaining))
    else
        frame.milestone:SetText(percent == 100 and L("chronicle.complete") or "")
    end
    KH.AchievementAlbum.SetQuestProgress(frame.album, progress, goal)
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

    local route = level and level >= RAID_MINIMUM_LEVEL and onyxia[UnitFactionGroup("player")] or nil
    if frame.route ~= route or UI.loading then frame.quest, frame.attuned = nil, false end
    frame.route = route
    if route and snapshot then frame.quest, frame.attuned = attunementState(route, snapshot) end
    local quest = frame.quest
    local recommendRaid = quest ~= nil and not frame.attuned and UI.zoneReady
        and (questPriority[quest.status] or 0) >= questPriority.available
    frame.raid:SetShown(recommendRaid)
    frame.links:SetHeight(recommendRaid and 88 or 33)
    frame.raidQuest:SetText(recommendRaid and quest.name or "")
    frame.album.summary, frame.album.snapshot = overall, snapshot
    KH.AchievementAlbum.Render(frame)
end
