local _, KH = ...
local L, Skin, UI = KH.Locale.Text, KH.Skin, KH.UI
local Album = {}
KH.AchievementAlbum = Album

local ART = "Interface\\AchievementFrame\\UI-Achievement-"
local ICON = "Interface\\Icons\\"
local tabs = {
    {"overview", "album.overview", "overall"}, {"world", "album.zones", "zone"},
    {"dungeons", "dungeon.list", "dungeon"}, {"other", "overview.other_categories", "quests"},
    {"collections", "collections.tab", "books"}, {"earned", "status.done", "done"},
}
local categoryNames = {}
for _, tab in ipairs(tabs) do categoryNames[tab[1]] = tab[2] end
local icons = {world = "INV_Misc_Map_01", dungeons = "INV_Misc_Key_10", other = "INV_Misc_Note_01"}
local PAGE_WIDTH, PAGE_HEIGHT, PAGE_GAP = 864, 508, 12
local CARD_WIDTH = 616
-- The curved left cap takes up about 5% of the stretched category texture.
local NAME_LEFT, COUNT_RIGHT = 46, 501
local ROW_HEIGHT, ROW_GAP, DETAIL_HEIGHT = 32, 5, 92
local LIST_TOP, PAGER_TOP = 48, 465
local LIST_HEIGHT = PAGER_TOP - LIST_TOP - 6
local ROW_PITCH = ROW_HEIGHT + ROW_GAP
local PAGE_SIZE = math.floor((LIST_HEIGHT + ROW_GAP) / ROW_PITCH)
local DUNGEON_PITCH = 51
local DUNGEON_PAGE = math.floor((LIST_HEIGHT + ROW_GAP) / DUNGEON_PITCH)

local function art(parent, key, width, height, x, y, layer)
    local region = parent:CreateTexture(nil, layer or "ARTWORK")
    region:SetTexture(ART .. key)
    region:SetSize(width, height)
    region:SetPoint("TOPLEFT", x, y)
    return region
end

local function badge(parent, x, y, size)
    local shield = art(parent, "Shields", size, size, x, y)
    shield:SetTexCoord(0, .5, 0, .5)
    return shield
end

local function band(parent, file, tint)
    local texture = parent:CreateTexture(nil, "BACKGROUND", nil, 1)
    texture:SetAllPoints()
    texture:SetTexture(ART .. file)
    texture:SetTexCoord(.03, .97, .08, .89)
    texture:SetVertexColor(tint, tint, tint)
    return texture
end

local function listStrip(parent, tint)
    local strip = band(parent, "Category-Background", tint)
    -- Trim the transparent vertical padding around the native category artwork.
    strip:SetTexCoord(0, .664, .12, .88)
    return strip
end

local function rowLabel(text, parent, font, x, width, size, align)
    local label = text(parent, font, x, 0, width, size)
    label:ClearAllPoints()
    label:SetPoint(align or "LEFT", parent, "LEFT", x, 0)
    label:SetJustifyH(align or "LEFT")
    label:SetJustifyV("MIDDLE")
    return label
end

local function edge(parent, path, size)
    local border = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    border:SetAllPoints()
    border:SetBackdrop({edgeFile = path, edgeSize = size})
    return border
end

function Album.CreateIcon(parent, x, y, size)
    local inner = math.floor(size * .72)
    local inset = math.floor((size - inner) / 2)
    local icon = parent:CreateTexture(nil, "ARTWORK")
    icon:SetPoint("TOPLEFT", x + inset, y - inset)
    icon:SetSize(inner, inner)
    local rim = art(parent, "IconFrame", size, size, x, y, "OVERLAY")
    rim:SetTexCoord(0, .5625, 0, .5625)
    return icon
end

function Album.CreateBar(parent, x, y, w, h)
    local meter = CreateFrame("StatusBar", nil, parent)
    meter:SetPoint("TOPLEFT", x, y)
    meter:SetSize(w, h)
    Skin.Bar(meter)
    meter:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
    meter:SetMinMaxValues(0, 1)
    return meter
end

local function percent(goal)
    if goal.total and goal.total > 0 and goal.done then return 100 * goal.done / goal.total end
end

local function order(a, b)
    local ap, bp = percent(a) or -1, percent(b) or -1
    if ap ~= bp then return ap > bp end
    if ap > 0 and a.total - a.done ~= b.total - b.done then return a.total - a.done < b.total - b.done end
    if a.name ~= b.name then return a.name < b.name end
    return tostring(a.id) < tostring(b.id)
end

local function goals(frame)
    local album = frame.album
    local output = {}
    local summary = album.summary
    local collection = album.collection
    if collection then
        local tile = frame.collections[collection]
        for _, entry in ipairs(tile.entries or {}) do
            local known = entry.status ~= "unknown" and entry.status ~= "unverified"
            output[#output + 1] = {
                id = entry.id or entry.book.item, name = entry.name, entry = entry, category = "item", view = collection,
                total = known and 1, done = known and ((entry.status == "owned" or entry.status == "delivered") and 1 or 0),
                detail = entry.key and L("keys.location." .. entry.location)
                    or L((entry.recipe and "recipes.status." or entry.book and "books.status." or "pets.status.") .. entry.status),
                icon = entry.icon or tile.albumIcon,
            }
        end
        local priorities = {held = 0, missing = 1, delivered = 2, owned = 2}
        table.sort(output, function(a, b)
            local x, y = priorities[a.entry.status] or 3, priorities[b.entry.status] or 3
            if x ~= y then return x < y end
            return order(a, b)
        end)
        return output
    end
    for _, zone in ipairs(summary and summary.zones or {}) do
        if zone.total and zone.total > 0 then
            local known = summary.loaded ~= false and zone.loaded ~= false and (zone.unknown or 0) == 0
            output[#output + 1] = {id = zone.zoneID, name = zone.zoneName, category = zone.category or "other",
                total = known and zone.total, done = known and zone.done}
        end
    end
    for _, spec in ipairs(album.collections) do
        local tile = frame.collections[spec.view]
        output[#output + 1] = {id = spec.view, name = L(spec.title), category = "collections",
            done = tile.done, total = tile.total, icon = tile.albumIcon}
    end
    table.sort(output, order)
    return output
end

local function openGoal(frame, goal)
    if not goal or InCombatLockdown() then return end
    local album = frame.album
    local function back() KH.Chronicle.ShowDashboard(frame) end
    if goal.entry then
        if goal.entry.book then UI.OpenBook(goal.entry.book, back, frame)
        else UI.OpenCollectionEntry(UI.collections[goal.view], goal.entry, back, frame) end
    elseif goal.category == "collections" then
        album.parentPage, album.page, album.collection = album.page, 1, goal.id
        album.expandedID, album.expandedCategory = nil, nil
        Album.Render(frame)
    elseif goal.category == "dungeons" then
        local zone = KH.Adapter.Scan(goal.id)
        if zone then UI.OpenGuide(zone, back, frame) end
    else
        UI.OpenChronicleZone(frame, goal.id, percent(goal) == 100 and "all" or "remaining")
    end
end

local explorationByMap
local function goalIcon(goal)
    if goal.icon then return goal.icon end
    if goal.category == "world" and GetAchievementInfo then
        if not explorationByMap then
            explorationByMap = {}
            for id, zone in pairs(KH.ExplorationData or {}) do explorationByMap[zone.map] = id end
        end
        local id = explorationByMap[KH.Adapter.UiMap(goal.id)]
        if id then
            local icon = select(10, GetAchievementInfo(id))
            if icon then return icon end
        end
    end
    return ICON .. (icons[goal.category] or "INV_Misc_Note_01")
end

local function previewText(frame, goal)
    if goal.entry then
        if goal.entry.book then return goal.entry.zone or KH.Books.ZoneName(goal.entry.book.spots[1].map) end
        return UI.collections[goal.view].provider.SourceText(goal.entry)
    end
    local names = {}
    if goal.category == "collections" then
        for _, entry in ipairs(frame.collections[goal.id].entries or {}) do
            if entry.status == "missing" or entry.status == "held" then
                names[#names + 1] = entry.name
                if #names == 2 then break end
            end
        end
    elseif goal.total and goal.done < goal.total then
        local a = frame.album
        -- Reuse the scan while navigating the same data snapshot.
        if a.previewID ~= goal.id or a.previewSummary ~= a.summary or a.previewSnapshot ~= a.snapshot then
            a.previewID, a.previewSummary = goal.id, a.summary
            a.previewSnapshot = a.snapshot
            local zone = KH.Adapter.Scan(goal.id, a.snapshot)
            a.previewQuests = zone and zone.loaded ~= false and KH.Core.Filter(zone, "remaining") or {}
        end
        for i = 1, math.min(2, #a.previewQuests) do
            local q = a.previewQuests[i]
            names[#names + 1] = q.level and q.level > 0 and ("[" .. q.level .. "] " .. q.name) or q.name
        end
    end
    return table.concat(names, "   ·   ")
end

local function paint(frame, row, goal, expanded)
    row.goal = goal
    local value = percent(goal)
    local earned = value == 100
    row.name:SetText(goal.name)
    row.icon:SetTexture(goalIcon(goal))
    row.icon:SetTexCoord(.07, .93, .07, .93)
    local portrait = goal.category == "dungeons" and KH.DungeonRunStages[goal.id]
    if portrait and portrait.portrait and portrait.portrait.display and SetPortraitTextureFromCreatureDisplayID then
        row.icon:SetTexCoord(0, 1, 0, 1)
        SetPortraitTextureFromCreatureDisplayID(row.icon, portrait.portrait.display)
    end
    local category = goal.detail or L(goal.category == "world" and "album.world_quests"
        or goal.category == "dungeons" and "album.dungeon_quests" or categoryNames[goal.category])
    -- Individual collectibles only use 0 / 1 or 1 / 1. Give the rest to the title.
    row.count:SetWidth(goal.entry and 40 or 92)
    row.count:SetText(value and L("chronicle.fraction", goal.done, goal.total) or "")
    row.percent:SetText(value and (math.floor(value) .. "%") or "—")
    row.check:SetShown(earned)
    row.toggle:SetTexture(expanded and 130821 or 130838) -- UI-MinusButton-UP / UI-PlusButton-UP
    Skin.Label(row.name, earned and "GameFontNormal" or "GameFontHighlight")
    row.panel:SetShown(expanded)
    if expanded then
        local state = earned and L("status.done") or value and L("album.remaining", goal.total - goal.done)
        row.detail:SetText(goal.detail or (category .. "   ·   " .. (state or L("loading.unavailable"))))
        row.preview:SetText(previewText(frame, goal))
        row.bar:SetValue(value and value / 100 or 0)
        Skin.Progress(row.bar, earned)
        row.action:SetText(L(goal.entry and "album.open_card" or goal.category == "collections" and "album.open_collection"
            or goal.category == "dungeons" and "guide.dungeon_button" or "chronicle.quest_list"))
    end
    row:Show()
end

local function makeCard(body, frame, text, button)
    local row = button(body, "", 0, 0, CARD_WIDTH, function(self)
        local album = frame.album
        local g = self.goal
        if not g then return end
        local same = album.expandedID == g.id and album.expandedCategory == g.category
        album.expandedID = not same and g.id or nil
        album.expandedCategory = not same and g.category or nil
        album.initialExpansion = false
        Album.Render(frame)
    end, "action")
    row:SetHeight(ROW_HEIGHT)
    listStrip(row, .82)
    row.count = rowLabel(text, row, "GameFontDisableSmall", COUNT_RIGHT, 92, 12, "RIGHT")
    row.name = rowLabel(text, row, "GameFontHighlight", NAME_LEFT, nil, 15)
    row.name:SetPoint("RIGHT", row.count, "LEFT", -10, 0)
    row.percent = rowLabel(text, row, "GameFontNormal", 573, 65, 15, "RIGHT")
    row.toggle = row:CreateTexture(nil, "ARTWORK")
    row.toggle:SetSize(20, 20)
    row.toggle:SetPoint("RIGHT", -8, 0)
    row.check = row:CreateTexture(nil, "OVERLAY")
    row.check:SetSize(15, 15)
    row.check:SetPoint("LEFT", 5, 0)
    row.check:SetTexture("Interface\\RaidFrame\\ReadyCheck-Ready")
    local panel = CreateFrame("Frame", nil, row)
    row.panel = panel
    panel:SetPoint("TOPLEFT", row, "BOTTOMLEFT", 0, 0)
    panel:SetSize(CARD_WIDTH, DETAIL_HEIGHT)
    Skin.Page(panel)
    band(panel, "Parchment-Horizontal", .28)
    row.icon = Album.CreateIcon(panel, 9, -7, 60)
    row.detail = text(panel, "GameFontHighlightSmall", 75, -9, 524, 13)
    row.bar = Album.CreateBar(panel, 75, -31, 522, 6)
    row.preview = text(panel, "GameFontHighlightSmall", 75, -45, 523, 12)
    row.action = button(panel, "", 74, -64, 158, function() openGoal(frame, row.goal) end, "standard", 12)
    row.action:SetHeight(23)
    return row
end

local function dungeonRow(body, frame, text, index)
    local row = CreateFrame("Button", nil, body)
    row:SetSize(CARD_WIDTH, DUNGEON_PITCH - ROW_GAP)
    row:SetPoint("TOPLEFT", 11, -LIST_TOP - (index - 1) * DUNGEON_PITCH)
    Skin.ListRow(row)
    local tile = CreateFrame("Frame", nil, row)
    tile:SetSize(37, 37)
    tile:SetPoint("LEFT", 8, 0)
    Skin.Field(tile)
    row.icon = tile:CreateTexture(nil, "ARTWORK")
    row.icon:SetSize(33, 33)
    row.icon:SetPoint("CENTER")
    row.name = text(row, "GameFontHighlight", 55, -4, CARD_WIDTH - 171, 15)
    row.count = text(row, "GameFontDisableSmall", 56, -24, CARD_WIDTH - 171, 12)
    row.percent = rowLabel(text, row, "GameFontNormal", CARD_WIDTH - 37, 69, 16, "RIGHT")
    row.check = row:CreateTexture(nil, "OVERLAY")
    row.check:SetTexture("Interface\\RaidFrame\\ReadyCheck-Ready")
    row.check:SetSize(17, 17)
    row.check:SetPoint("BOTTOMRIGHT", tile, 3, -1)
    rowLabel(text, row, "GameFontDisableSmall", CARD_WIDTH - 22, 16, 16):SetText("›")
    local rim = edge(row, "Interface\\Buttons\\WHITE8X8", 1)
    rim:SetBackdropBorderColor(.85, .65, .29, .9)
    rim:EnableMouse(false)
    rim:Hide()
    row:SetScript("OnEnter", function() rim:Show() end)
    row:SetScript("OnLeave", function() rim:Hide() end)
    row:SetScript("OnHide", function() rim:Hide() end)
    row:SetScript("OnClick", function(self) openGoal(frame, self.goal) end)
    return row
end

local function paintDungeon(row, goal)
    row.goal = goal
    row.name:SetText(goal.name)
    local value = percent(goal)
    row.count:SetText(value and L("dungeon.quest_count", goal.done, goal.total) or L("loading.unavailable"))
    row.percent:SetText(value and (math.floor(value) .. "%") or "—")
    row.check:SetShown(value == 100)
    local dungeon = KH.DungeonRunStages[goal.id]
    if not UI.SetDungeonPortrait(row.icon, dungeon and dungeon.portrait and dungeon.portrait.display) then
        row.icon.portraitDisplay = nil
        row.icon:SetTexture(ICON .. icons.dungeons)
        row.icon:SetTexCoord(.07, .93, .07, .93)
    end
    row:Show()
end

function Album.CreateHeader(frame, text)
    local shared = CreateFrame("Frame", nil, frame)
    shared:SetAllPoints()
    edge(shared, ART .. "WoodBorder", 14)
    local brand = text(shared, "GameFontDisableSmall", 630, -20, 215, 13)
    brand:SetJustifyH("RIGHT")
    brand:SetText(KH.displayName)
    local face = shared:CreateTexture(nil, "ARTWORK")
    face:SetPoint("TOPLEFT", 22, -6)
    face:SetSize(40, 40)
    face:SetTexture(ICON .. "INV_Misc_Book_09")
    frame.character = text(shared, "GameFontHighlightSmall", 71, -8, 190, 13)
    frame.characterMeta = text(shared, "GameFontDisableSmall", 71, -28, 190, 10)
    shared:SetScript("OnShow", function()
        if SetPortraitTexture then SetPortraitTexture(face, "player") end
    end)

    local header = CreateFrame("Frame", nil, shared)
    header:SetPoint("TOPLEFT", 20, -64)
    header:SetSize(PAGE_WIDTH, 76)
    Skin.Page(header)
    band(header, "Parchment-Horizontal", .24)
    badge(header, 10, -5, 52)
    frame.percent = text(header, "GameFontNormal", 62, -17, 81, 23)
    frame.percent:SetJustifyH("CENTER")
    text(header, "GameFontNormal", 154, -7, 275, 15):SetText(L("chronicle.progress"))
    frame.progressCaption = text(header, "GameFontHighlightSmall", 399, -10, 442, 12)
    frame.progressCaption:SetJustifyH("RIGHT")
    frame.bar = Skin.ChronicleMeter(header, 156, -34, 682, 13)
    frame.glow = frame.bar:CreateTexture(nil, "OVERLAY")
    frame.glow:SetAllPoints(frame.bar:GetStatusBarTexture())
    frame.glow:Hide()
    frame.milestone = text(header, "GameFontDisableSmall", 154, -52, 350, 12)
    frame.reward = text(header, "GameFontNormal", 508, -50, 333, 13)
    frame.reward:SetJustifyH("RIGHT")
    frame.reward:Hide()
    frame.progressHeader = header
    return shared
end

function Album.CreatePanels(parent, leftWidth)
    local left = CreateFrame("Frame", nil, parent)
    left:SetPoint("TOPLEFT", 20, -152)
    left:SetSize(leftWidth, PAGE_HEIGHT)
    Skin.Page(left)
    local right = CreateFrame("Frame", nil, parent)
    right:SetPoint("TOPLEFT", left, "TOPRIGHT", PAGE_GAP, 0)
    right:SetSize(PAGE_WIDTH - leftWidth - PAGE_GAP, PAGE_HEIGHT)
    Skin.Page(right)
    return left, right
end

function Album.Create(frame, text, button, collections)
    local a = CreateFrame("Frame", nil, frame)
    a:SetAllPoints()
    a.category, a.page, a.collections, a.initialExpansion = "overview", 1, collections, true
    for _, spec in ipairs(collections) do frame.collections[spec.view].albumIcon = ICON .. spec.texture end

    local menu, body = Album.CreatePanels(a, 214)
    text(menu, "GameFontNormal", 13, -15, 185, 16):SetText(L("album.catalog"))
    a.tabs = {}
    local function selectCategory(key)
        a.category, a.page, a.collection = key, 1, nil
        a.expandedID, a.expandedCategory, a.initialExpansion = nil, nil, key == "overview"
        Album.Render(frame)
    end
    for i, spec in ipairs(tabs) do
        local key = spec[1]
        local tab = button(menu, "", 7, -49 - (i - 1) * 40, 200, function()
            selectCategory(key)
        end, "action")
        tab:SetHeight(36)
        tab.band = listStrip(tab, .7)
        local icon = tab:CreateTexture(nil, "ARTWORK")
        icon:SetSize(18, 18)
        icon:SetPoint("LEFT", 10, 0)
        Skin.SetIcon(icon, spec[3])
        rowLabel(text, tab, "GameFontHighlightSmall", 38, 153, 14):SetText(L(spec[2]))
        a.tabs[key] = tab
    end
    Skin.Divider(menu, 13, -291, 188)
    a.zoneMap = CreateFrame("Frame", nil, menu)
    a.zoneMap:SetPoint("TOPLEFT", 13, -303)
    a.zoneMap:SetSize(188, 44)
    a.zoneMap.tiles, a.zoneMap.tint = {}, {.80, .74, .60}
    a.zoneMap.fallback = a.zoneMap:CreateTexture(nil, "BACKGROUND")
    a.zoneMap.fallback:SetAllPoints()
    a.zoneMap.fallback:SetTexture(ICON .. "INV_Misc_Map_01")
    a.zoneMap.fallback:SetTexCoord(.07, .93, .38, .62)
    text(menu, "GameFontDisableSmall", 13, -356, 187, 12):SetText(L("zone.current"))
    a.zone = text(menu, "GameFontNormal", 13, -374, 188, 16)
    a.zone:SetWordWrap(true)
    a.zoneLink = button(menu, L("chronicle.quest_list"), 13, -413, 188,
        function() if frame.zoneID then UI.OpenChronicleZone(frame, frame.zoneID) end end, "standard", 12)
    a.guide = button(menu, "", 13, -448, 188, frame.openZoneGuide, "standard", 12)
    a.raid = button(menu, L("chronicle.onyxia"), 13, -479, 188, frame.openRaid, "standard", 12)

    a.heading = text(body, "GameFontNormal", 15, -12, 405, 20)
    a.back = button(body, L("panel.back"), 474, -12, 150, function()
        a.expandedID, a.expandedCategory = a.collection, "collections"
        a.collection, a.page = nil, a.parentPage or 1
        Album.Render(frame)
    end, "standard", 12)
    a.subtitle = text(body, "GameFontNormal", 15, -237, 426, 17)
    a.allEarned = button(body, "", 454, -233, 170, function()
        selectCategory("earned")
    end, "standard", 12)
    a.empty = text(body, "GameFontDisableSmall", 19, -57, 583, 13)
    a.emptyDone = text(body, "GameFontDisableSmall", 19, -289, 583, 13)
    a.dungeonRows = {}
    for i = 1, DUNGEON_PAGE do a.dungeonRows[i] = dungeonRow(body, frame, text, i) end
    a.rows = {}
    for i = 1, PAGE_SIZE do a.rows[i] = makeCard(body, frame, text, button) end
    a.before = button(body, "‹", 13, -PAGER_TOP, 41, function() a.page = a.page - 1; Album.Render(frame) end, "standard", 17)
    a.after = button(body, "›", 582, -PAGER_TOP, 41, function() a.page = a.page + 1; Album.Render(frame) end, "standard", 17)
    a.pages = text(body, "GameFontDisableSmall", 65, -PAGER_TOP - 6, 510, 12)
    a.pages:SetJustifyH("CENTER")
    a.seal = text(a, "GameFontNormal", 240, -675, 640, 14)
    a.seal:SetJustifyH("RIGHT")
    a.seal:Hide()
    a:Hide()
    return a
end

-- Compare confirmed counts within the same filters. An already-complete goal at
-- first load, or a smaller target after a filter change, earns no announcement.
local function trackCompletions(album, goals)
    local prefs = KronikaAzerothPreferences
    local seen = {}
    local latest
    for _, goal in ipairs(goals) do
        local id = goal.id
        local old = album.seen and album.seen[id]
        local scope = album.summary and album.summary.ultraCompletionist == true
        if goal.category == "collections" then
            local collection = UI.collections[id]
            scope = collection and (tostring(prefs.collectionAccountWide == true) .. ":" ..
                tostring(prefs[collection.paidPreference] ~= false)) or "books"
        end
        if goal.done and goal.total then
            goal.scope = scope
            seen[id] = goal
            if goal.done == goal.total and old and old.scope == scope and old.total == goal.total and old.done < goal.done then
                latest = latest or goal
            end
        end
    end
    album.seen = seen
    local last = latest or album.latest
    local current = last and seen[last.id]
    album.latest = current and current.scope == last.scope and current.done == current.total and current or nil
end

function Album.SetQuestProgress(meter, percent, nextMilestone)
    local fraction = percent and percent / 100 or 0
    meter:SetValue(fraction)
    if fraction == 1 then meter:SetStatusBarColor(.34, .68, .43)
    else meter:SetStatusBarColor(.91, .61, .22) end
    meter.tip:SetShown(fraction > 0 and fraction < 1)
    meter.nextMark:SetShown(nextMilestone ~= nil)
    if nextMilestone then
        meter.nextMark:ClearAllPoints()
        meter.nextMark:SetPoint("BOTTOM", meter, "TOPLEFT", meter:GetWidth() * nextMilestone / 100, 1)
    end
end

function Album.Render(frame)
    local a = frame.album
    if not a or not frame:IsShown() or not a:IsShown() then return end
    a.zone:SetText(frame.zone:GetText())
    a.zoneLink:SetEnabled(frame.zoneID ~= nil and UI.zoneReady)
    a.guide:SetEnabled(frame.zoneID ~= nil and UI.zoneReady)
    a.guide:SetText(frame.openGuide:GetText())
    a.raid:SetShown(frame.raid:IsShown())

    for key, tab in pairs(a.tabs) do
        local selected = a.category == key
        tab.band:SetVertexColor(selected and 1 or .45, selected and .83 or .42, selected and .52 or .38)
        tab:SetEnabled(not selected or a.collection ~= nil)
    end
    local overview = a.category == "overview" and not a.collection
    a.back:SetShown(a.collection ~= nil)
    a.subtitle:SetShown(overview)
    a.allEarned:Hide()
    a.empty:Hide()
    a.emptyDone:Hide()
    for _, row in ipairs(a.rows) do row:Hide(); row.goal = nil end
    for _, row in ipairs(a.dungeonRows) do row:Hide(); row.goal = nil end
    local y, pitch = LIST_TOP, ROW_PITCH
    local chooseDefault = overview and a.initialExpansion
    local function display(index, goal)
        local row = a.rows[index]
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", 11, -y)
        row:SetHeight(math.min(ROW_HEIGHT, pitch - 1))
        if chooseDefault then
            a.expandedID, a.expandedCategory = goal.id, goal.category
            chooseDefault = false
        end
        local expanded = a.expandedID == goal.id and a.expandedCategory == goal.category
        paint(frame, row, goal, expanded)
        y = y + pitch + (expanded and DETAIL_HEIGHT or 0)
    end
    local list = goals(frame)
    if not a.collection then trackCompletions(a, list) end
    a.seal:SetShown(a.latest ~= nil)
    if a.latest then a.seal:SetText(L("album.seal", a.latest.name)) end
    if overview then
        local near, earned, unknown = {}, {}, false
        for _, goal in ipairs(list) do
            local value = percent(goal)
            if value == 100 then
                if a.latest == goal then table.insert(earned, 1, goal) else earned[#earned + 1] = goal end
            elseif value then near[#near + 1] = goal
            else unknown = true end
        end
        a.heading:SetText(L(near[1] and percent(near[1]) == 0 and "album.start" or "album.near"))
        a.subtitle:SetText(L("album.earned"))
        a.allEarned:SetShown(#earned > 3)
        a.allEarned:SetText(L("album.all_earned", #earned))
        for i = 1, math.min(2, #near) do display(i, near[i]) end
        if #near == 0 then y = y + ROW_HEIGHT end
        y = y + 15
        a.subtitle:ClearAllPoints()
        a.subtitle:SetPoint("TOPLEFT", 15, -y)
        a.allEarned:ClearAllPoints()
        a.allEarned:SetPoint("TOPLEFT", 454, 4-y)
        y = y + 35
        a.emptyDone:ClearAllPoints()
        a.emptyDone:SetPoint("TOPLEFT", 19, -y)
        for i = 1, math.min(3, #earned) do display(i + 2, earned[i]) end
        a.empty:SetText(L(not unknown and #earned > 0 and "album.no_open" or "loading.waiting"))
        a.empty:SetShown(#near == 0)
        a.emptyDone:SetText(L("album.no_earned"))
        a.emptyDone:SetShown(#earned == 0)
        a.before:Hide(); a.after:Hide(); a.pages:Hide()
    else
        local rows = {}
        for _, goal in ipairs(list) do
            if a.collection or goal.category == a.category or a.category == "earned" and percent(goal) == 100 then
                rows[#rows + 1] = goal
            end
        end
        local dungeonList = a.category == "dungeons" and not a.collection
        local pageSize = dungeonList and DUNGEON_PAGE or PAGE_SIZE
        local pages = math.max(1, math.ceil(#rows / pageSize))
        a.page = math.max(1, math.min(a.page, pages))
        local offset = (a.page - 1) * pageSize
        a.heading:SetText(a.collection and frame.collections[a.collection].name:GetText() or L(categoryNames[a.category]))
        local visible = math.min(pageSize, #rows - offset)
        for i = 1, visible do
            local goal = rows[offset + i]
            if goal.id == a.expandedID and goal.category == a.expandedCategory then
                pitch = math.min(ROW_PITCH, math.floor((LIST_HEIGHT - DETAIL_HEIGHT) / visible))
                break
            end
        end
        for i = 1, visible do
            if dungeonList then paintDungeon(a.dungeonRows[i], rows[offset + i])
            else display(i, rows[offset + i]) end
        end
        a.empty:SetText(L(a.category == "earned" and "album.no_earned" or not a.summary and "loading.waiting" or "quest.empty_category"))
        a.empty:SetShown(#rows == 0)
        a.before:SetShown(pages > 1); a.after:SetShown(pages > 1); a.pages:SetShown(pages > 1)
        a.before:SetEnabled(a.page > 1); a.after:SetEnabled(a.page < pages)
        a.pages:SetText(L("pagination.range", offset + 1, math.min(offset + pageSize, #rows), #rows))
    end
end
