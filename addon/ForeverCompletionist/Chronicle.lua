local addonName, KH = ...
local L, Skin, UI = KH.Locale.Text, KH.Skin, KH.UI
local Chronicle = {}
KH.Chronicle = Chronicle

local WIDTH, HEIGHT = 904, 644
local GUTTER, INNER = 16, 848
local MAP_WIDTH, MAP_HEIGHT = 512, 132
local FONT = "Interface\\AddOns\\" .. addonName .. "\\Fonts\\NotoSerif-Regular.ttf"

local collections = {
    {view = "books", title = "books.title", texture = "INV_Misc_Book_09"},
    {view = "companions", title = "pets.tab", texture = "INV_Box_PetCarrier_01"},
    {view = "mounts", title = "mounts.tab", texture = "Ability_Mount_RidingHorse"},
    {view = "toys", title = "toys.tab", texture = "INV_Misc_Toy_02"},
}

-- Forever adds Blood and Thunder before Warlord's Command. The first three
-- skull quests are one stage and may be finished in any order.
-- https://www.wowhead.com/forever/guide/raids/onyxias-lair-attunement-guide
local onyxia = {
    Horde = {
        minimumLevel = 55,
        stages = {98325, 4903, 4941, 4974, 6566, 6567, 6568, 6569, 6570, {6584, 6582, 6583}, 6585, 6601, 6602},
    },
    Alliance = {
        minimumLevel = 48,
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

    local scale = math.max(MAP_WIDTH / layer.layerWidth, MAP_HEIGHT / layer.layerHeight)
    local tileWidth, tileHeight = layer.tileWidth * scale, layer.tileHeight * scale
    local startX = (MAP_WIDTH - layer.layerWidth * scale) / 2
    local startY = (MAP_HEIGHT - layer.layerHeight * scale) / 2
    local columns = math.ceil(layer.layerWidth / layer.tileWidth)
    for index, file in ipairs(textures) do
        local x = startX + ((index - 1) % columns) * tileWidth
        local y = startY + math.floor((index - 1) / columns) * tileHeight
        local left, top = math.max(0, x), math.max(0, y)
        local right, bottom = math.min(MAP_WIDTH, x + tileWidth), math.min(MAP_HEIGHT, y + tileHeight)
        if left < right and top < bottom then
            local tile = map.tiles[index] or map:CreateTexture(nil, "ARTWORK")
            map.tiles[index] = tile
            tile:ClearAllPoints()
            tile:SetPoint("TOPLEFT", left, -top)
            tile:SetSize(right - left, bottom - top)
            tile:SetTexture(file)
            tile:SetTexCoord((left - x) / tileWidth, (right - x) / tileWidth,
                (top - y) / tileHeight, (bottom - y) / tileHeight)
            tile:SetVertexColor(.83, .77, .63)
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

function Chronicle.Create(label, button, rowIcon)
    local function text(parent, kind, x, y, width, size)
        local region = label(parent, kind, x, y, width)
        region:SetFont(FONT, size, "")
        region:SetWordWrap(false)
        return region
    end

    local frame = Skin.Frame("ForeverCompletionistChronicle", UIParent, 74)
    frame:SetSize(WIDTH, HEIGHT)
    frame:SetFrameStrata("HIGH")
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    fit(frame)
    positionFrame(frame)

    local drag = CreateFrame("Frame", nil, frame)
    drag:SetPoint("TOPLEFT", 5, -5)
    drag:SetPoint("TOPRIGHT", -200, -5)
    drag:SetHeight(66)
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
    frame.TitleText:SetFont(FONT, 24, "")
    frame.TitleText:ClearAllPoints()
    frame.TitleText:SetPoint("TOPLEFT", 28, -15)
    frame.TitleText:SetPoint("TOPRIGHT", -215, -15)
    frame.TitleText:SetText(L("chronicle.title"))
    frame.character = text(frame, "GameFontDisableSmall", 29, -48, 620, 12)
    frame.back = button(frame, L("chronicle.compact"), 711, -23, 140,
        function()
            frame:Hide()
            UI.ShowCompact()
        end, "standard", 12)
    table.insert(UISpecialFrames, "ForeverCompletionistChronicle")

    local localZone = CreateFrame("Frame", nil, frame)
    localZone:SetSize(MAP_WIDTH + 2, 236)
    localZone:SetPoint("TOPLEFT", 28, -92)
    Skin.Page(localZone)

    local map = CreateFrame("Frame", nil, localZone)
    map:SetPoint("TOPLEFT", 1, -1)
    map:SetSize(MAP_WIDTH, MAP_HEIGHT)
    map.tiles = {}
    local fallback = map:CreateTexture(nil, "ARTWORK")
    fallback:SetSize(64, 64)
    fallback:SetPoint("CENTER")
    Skin.SetIcon(fallback, "zone", true)
    map.fallback = fallback
    Skin.Divider(localZone, 1, -MAP_HEIGHT - 2, MAP_WIDTH)
    frame.map = map

    text(localZone, "GameFontDisableSmall", 17, -144, 475, 11):SetText(L("zone.current"))
    frame.zone = text(localZone, "GameFontNormal", 17, -161, 475, 24)
    frame.openZone = button(localZone, L("chronicle.open_zone"), 17, -197, 138,
        function()
            UI.ShowCompact()
            UI.OpenCurrentZone()
        end, "primary", 12)
    frame.openGuide = button(localZone, L("guide.zone_story_button"), 165, -197, 144, function()
        local area = frame.zoneID
        if not area or InCombatLockdown() then return end
        local summary = UI.summary
        if not summary or summary.zoneID ~= area then summary = KH.Adapter.Scan(area) end
        if not summary then return end
        frame:Hide()
        UI.OpenGuide(summary, UI.OpenChronicle)
    end, "standard", 12)

    local progress = CreateFrame("Frame", nil, frame)
    local progressWidth = INNER - (MAP_WIDTH + 2) - GUTTER
    local span = progressWidth - 36
    progress:SetSize(progressWidth, 236)
    progress:SetPoint("TOPLEFT", localZone, "TOPRIGHT", GUTTER, 0)
    Skin.Page(progress)
    text(progress, "GameFontNormal", 18, -15, span, 14):SetText(L("chronicle.progress"))
    frame.percent = text(progress, "GameFontNormal", 16, -37, span, 39)
    frame.progressCaption = text(progress, "GameFontHighlightSmall", 18, -92, span, 12)
    frame.bar = progressBar(progress, 18, -114, span, 7)
    for index = 1, 3 do
        local mark = frame.bar:CreateTexture(nil, "OVERLAY")
        mark:SetPoint("LEFT", frame.bar, "LEFT", math.floor(span * index / 4), 0)
        mark:SetSize(1, 7)
        mark:SetColorTexture(.96, .86, .65, .60)
    end
    frame.milestone = text(progress, "GameFontDisableSmall", 18, -132, span, 11)
    frame.ready = text(progress, "GameFontHighlightSmall", 18, -163, span, 13)
    frame.ready:SetTextColor(.60, .85, .60)
    button(progress, L("chronicle.all_progress"), 18, -197, 134,
        function() UI.ShowCompact("overall") end, "standard", 12)
    button(progress, L("quest.tab"), 162, -197, span - 144,
        function() UI.ShowCompact("quests") end, "standard", 12)

    local raid = CreateFrame("Frame", nil, frame)
    raid:SetPoint("TOPLEFT", 28, -376)
    raid:SetSize(INNER, 103)
    Skin.CardPanel(raid)
    illustration(raid, "INV_Misc_Head_Dragon_Black", 61, 17, -21)
    text(raid, "GameFontNormal", 94, -14, 510, 19):SetText(L("chronicle.onyxia"))
    frame.raidQuest = text(raid, "GameFontHighlightSmall", 95, -44, 520, 14)
    frame.raidState = text(raid, "GameFontDisableSmall", 95, -69, 520, 12)
    frame.openRaidChain = button(raid, L("chronicle.open_chain"), 655, -23, 176, function()
        if not frame.route or InCombatLockdown() then return end
        frame:Hide()
        UI.OpenAttunement(frame.route, frame.quest and frame.quest.id, UI.OpenChronicle)
    end, "standard", 12)
    frame.openRaidQuest = button(raid, L("chronicle.open_quest"), 655, -55, 176, function()
        if not frame.quest or InCombatLockdown() then return end
        frame:Hide()
        UI.QuestDetails(frame.quest, UI.OpenChronicle)
    end, "action", 12)

    text(frame, "GameFontNormal", 28, -509, 370, 16):SetText(L("collections.tab"))
    local dungeons = button(frame, L("dungeon.list"), WIDTH - 28 - 150, -502, 150,
        function() UI.ShowCompact("dungeons") end, "quiet", 13)
    rowIcon(dungeons, "dungeon", 16, 15)
    local tileWidth = (INNER - 3 * GUTTER) / 4
    frame.collections = {}
    for index, spec in ipairs(collections) do
        local view = spec.view
        local tile = button(frame, "", 28 + (index - 1) * (tileWidth + GUTTER), -541, tileWidth,
            function() UI.ShowCompact(view) end, "standard")
        tile:SetHeight(76)
        illustration(tile, spec.texture, 38, 12, -13)
        tile.name = text(tile, "GameFontNormal", 62, -10, tileWidth - 73, 14)
        tile.name:SetText(L(spec.title))
        tile.count = text(tile, "GameFontHighlightSmall", 62, -34, tileWidth - 73, 13)
        tile.bar = progressBar(tile, 12, -61, tileWidth - 24, 4)
        frame.collections[view] = tile
    end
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
            if view == "books" then
                if C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted then
                    local rows, delivered, _, target = KH.Books.List("all")
                    done, total = delivered, target
                    for _, row in ipairs(rows) do
                        if row.status == "unknown" then done, total = nil, nil; break end
                    end
                end
            else
                local collection = UI.collections[view]
                local prefs = KronikaAzerothPreferences
                local _, counts = collection.provider.List(prefs[collection.paidPreference] ~= false,
                    false, "", prefs.collectionAccountWide == true)
                if counts.ready then done, total = counts.owned, counts.target end
            end
            tile.count:SetText(total and L("chronicle.fraction", done, total) or "—")
            setProgress(tile.bar, done, total)
        end
    end
end

function Chronicle.Refresh(frame, player, zoneID, zoneName, zone, overall, snapshot)
    fit(frame)
    local level = UnitLevel("player")
    frame.character:SetText(L("chronicle.character", player, level or 0))

    frame.zone:SetText(zoneName and zoneName ~= "" and zoneName or L("loading.unavailable"))
    frame.openZone:SetEnabled(zoneID ~= nil)
    frame.zoneID = zoneID
    frame.openGuide:SetEnabled(zoneID ~= nil and UI.zoneReady)
    frame.openGuide:SetText(L(zoneID and KH.Adapter.IsDungeon(zoneID) and "guide.dungeon_button" or "guide.zone_story_button"))
    local map = zoneID and KH.Adapter.UiMap(zoneID)
    renderMap(frame.map, map or C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player"))

    local progress = overall and overall.loaded ~= false and (overall.unknown or 0) == 0 and overall
    local percent = progress and progress.percent
    frame.percent:SetText(percent and (math.floor(percent) .. "%") or "—")
    frame.progressCaption:SetText(percent and L("chronicle.quest_fraction", progress.done, progress.total)
        or UI.overallMessage or L(UI.overallLoading and "loading.calculating" or overall and not overall.percent
            and "progress.no_main" or "loading.waiting"))
    setProgress(frame.bar, percent and progress.done, percent and progress.total)
    if percent and percent < 100 then
        local goal = math.min(100, (math.floor(percent / 25) + 1) * 25)
        local remaining = math.ceil(progress.total * goal / 100) - progress.done
        frame.milestone:SetText(L("chronicle.milestone", goal, remaining))
    else
        frame.milestone:SetText(percent == 100 and L("chronicle.complete") or "")
    end
    frame.ready:SetText(zone and (zone.readyAll or 0) > 0 and L("chronicle.ready_in_zone", zone.readyAll) or "")

    local route = onyxia[UnitFactionGroup("player")]
    if frame.route ~= route or UI.loading then frame.quest, frame.attuned = nil, false end
    frame.route = route
    if route and snapshot then frame.quest, frame.attuned = attunementState(route, snapshot) end
    local quest = frame.quest
    frame.openRaidChain:SetEnabled(route ~= nil and UI.zoneReady)
    frame.openRaidQuest:SetShown(quest ~= nil and not frame.attuned and UI.zoneReady)
    frame.raidQuest:SetText(frame.attuned and L("chronicle.attuned") or quest and quest.name or "Drakefire Amulet")
    if frame.attuned then
        frame.raidState:SetText(L("chronicle.raid_reward"))
    elseif route and level and level < route.minimumLevel then
        frame.raidState:SetText(L("chronicle.raid_level", route.minimumLevel))
    elseif quest then
        frame.raidState:SetText(L("status." .. quest.status))
    else
        frame.raidState:SetText(L("loading.waiting"))
    end
end
