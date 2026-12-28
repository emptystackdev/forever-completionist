local _, KH = ...
local L, Skin, UI = KH.Locale.Text, KH.Skin, KH.UI
local Album = {}
KH.AchievementAlbum = Album

local ICON = "Interface\\Icons\\"
local tabs = {
    {"overview", "album.overview", "INV_Misc_Book_09"},
    {"world", "album.zones", "INV_Misc_Map_01"},
    {"dungeons", "dungeon.list", "INV_Misc_Key_10"},
    {"other", "overview.other_categories", "INV_Misc_Note_01"},
    {"collections", "collections.tab", "INV_Box_04"},
    {"professions", "profession.title", "Trade_BlackSmithing"},
    {"sets", "sets.tab", "INV_Chest_Chain_03"},
    {"earned", "status.done", "Achievement_Quests_Completed_08"},
    {"reputations", "rep.title", "INV_Banner_02"},
    {"raids", "raid.title", "INV_Helmet_74"},
    {"bosses", "boss.title", "INV_Misc_Head_Dragon_01"},
    {"secrets", "secret.title", "INV_Misc_Key_15"},
}
local categoryNames, categoryIcons = {}, {}
for _, tab in ipairs(tabs) do
    categoryNames[tab[1]], categoryIcons[tab[1]] = tab[2], tab[3]
end
categoryNames.dungeons = "album.dungeon_quests"
local PAGE_WIDTH, PAGE_HEIGHT, PAGE_GAP = 864, 508, 12
local CARD_WIDTH = 616
-- Keep the same numeric columns even on rows with a single item or no data.
local NAME_LEFT, METER_LEFT, COUNT_LEFT, COUNT_RIGHT, PERCENT_RIGHT = 42, 316, 452, 519, 568
local ROW_HEIGHT, ROW_GAP, DETAIL_HEIGHT = 32, 5, 92
local LIST_TOP, PAGER_TOP = 48, 465
local LIST_HEIGHT = PAGER_TOP - LIST_TOP - 6
local OVERVIEW_TOP, OVERVIEW_ROWS = 174, 6
local ROW_PITCH = ROW_HEIGHT + ROW_GAP
local PAGE_SIZE = math.floor((LIST_HEIGHT + ROW_GAP) / ROW_PITCH)

local function rowLabel(text, parent, font, x, width, size, align)
    local label = text(parent, font, x, 0, width, size)
    label:ClearAllPoints()
    label:SetPoint(align or "LEFT", parent, "LEFT", x, 0)
    label:SetJustifyH(align or "LEFT")
    label:SetJustifyV("MIDDLE")
    return label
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
    if collection == "recipes" and not KH.RecipeBook.Active(185) then
        album.collection, album.page, collection = nil, 1, nil
    end
    if collection then
        local tile = frame.collections[collection]
        for _, entry in ipairs(tile.entries or {}) do
            local known = entry.status ~= "unknown" and entry.status ~= "unverified"
            output[#output + 1] = {
                id = entry.id or entry.book.item, name = entry.name, entry = entry, category = "item", view = collection,
                total = known and (entry.total or 1),
                done = known and (entry.done or ((entry.status == "owned" or entry.status == "delivered") and 1 or 0)),
                detail = entry.gearSet and KH.GearSets.SourceText(entry)
                    or entry.flight and KH.Flights.Label(entry)
                    or entry.rareZone and KH.Rares.SourceText(entry)
                    or entry.exploration and KH.Explorer.SourceText(entry)
                    or entry.key and L("keys.location." .. entry.location)
                    or L((entry.recipe and "recipes.status." or entry.book and "books.status." or "pets.status.") .. entry.status),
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
        if spec.view ~= "recipes" or KH.RecipeBook.Active(185) then
            output[#output + 1] = {id = spec.view, name = L(spec.title), category = "collections",
                done = tile.done, total = tile.total, icon = tile.albumIcon}
        end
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
        if goal.id == "sets" then return album.selectCategory("sets") end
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

local function setGoalIcon(texture, goal)
    if goal.entry and goal.entry.rareZone then
        return UI.SetZoneArt(texture, goal.id, goal.entry.dungeon)
    elseif goal.category == "world" or goal.category == "dungeons" then
        return UI.SetZoneArt(texture, goal.id, goal.category == "dungeons")
    end
    texture.portraitDisplay = nil
    texture:SetTexCoord(.07, .93, .07, .93)
    local icon = goal.category == "item" and Skin.CollectionIcon(goal.view, goal.entry) or goal.icon
    texture:SetTexture(icon or ICON .. "INV_Misc_Note_01")
end

local function previewText(frame, goal)
    if goal.entry then
        if goal.entry.gearSet then
            local names = {}
            for _, piece in ipairs(goal.entry.pieces) do
                if piece.status == "missing" then names[#names + 1] = piece.name end
                if #names == 2 then break end
            end
            return #names > 0 and table.concat(names, "  ·  ") or L("sets.tip")
        end
        if goal.entry.rareZone then
            local names = {}
            for _, member in ipairs(goal.entry.mobs) do
                if not member.done then names[#names + 1] = member.name end
                if #names == 2 then break end
            end
            return table.concat(names, "  ·  ")
        end
        if goal.entry.exploration then
            local places = {}
            for _, place in ipairs(goal.entry.places) do
                if not place.done then places[#places + 1] = place.name end
                if #places == 2 then break end
            end
            return table.concat(places, "  ·  ")
        end
        if goal.entry.book then return goal.entry.zone or KH.Books.ZoneName(goal.entry.book.spots[1].map) end
        return (UI.collections[goal.view].provider.SourceText(goal.entry))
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
            a.previewZone, a.previewDetail = zone, nil
            a.previewQuests = zone and zone.loaded ~= false and KH.Core.Filter(zone, "remaining") or {}
        end
        -- The overall scan is asynchronous. Do not mix a stale total with a
        -- different quest list, or count optional quests towards the last one.
        local zone = a.previewZone
        if not zone or zone.loaded == false or zone.done ~= goal.done or zone.total ~= goal.total
            or (zone.unknown or 0) > 0 then return L("loading.unavailable") end
        if goal.category == "world" and goal.total - goal.done == 1 and #a.previewQuests == 1 then
            local q = a.previewQuests[1]
            -- Keep static quest data for this scan. NextStep reads live objective progress.
            a.previewDetail = a.previewDetail or KH.Adapter.Details(q)
            local step = KH.NextStep.Quest(q, a.previewDetail, a.snapshot)
            return step or L("status." .. q.status), q
        end
        for i = 1, math.min(2, #a.previewQuests) do
            local q = a.previewQuests[i]
            names[#names + 1] = q.level and q.level > 0 and ("[" .. q.level .. "] " .. q.name) or q.name
        end
    end
    return table.concat(names, "   ·   ")
end

local function progressColumns(row, text)
    local iconSize = 27
    -- The compact rows shrink when expanded. Center the whole frame and its artwork together.
    local tile = CreateFrame("Frame", nil, row)
    tile:SetSize(iconSize, iconSize)
    tile:SetPoint("LEFT", NAME_LEFT - iconSize - 7, 0)
    row.icon, row.iconRim = Skin.FramedIcon(tile, 0, 0, iconSize)
    row.bar = Skin.SmallMeter(row, 0, 0, COUNT_LEFT - METER_LEFT - 14, 5)
    row.bar:ClearAllPoints()
    row.bar:SetPoint("LEFT", METER_LEFT, 0)
    row.bar:EnableMouse(false)
    row.count = rowLabel(text, row, "GameFontDisableSmall", COUNT_RIGHT, COUNT_RIGHT - COUNT_LEFT, 12, "RIGHT")
    row.percent = rowLabel(text, row, "GameFontNormal", PERCENT_RIGHT, 45, 14, "RIGHT")
    -- Reserve a separate slot between the percentage and the disclosure arrow.
    row.check = row:CreateTexture(nil, "OVERLAY")
    row.check:SetSize(18, 18)
    row.check:SetPoint("LEFT", PERCENT_RIGHT + 4, 0)
    Skin.SetIcon(row.check, "done")
end

local function showProgress(row, goal)
    row.goal = goal
    local value = percent(goal)
    local earned = value == 100
    -- Give individual recipes and books the whole title column.
    local meter = value ~= nil and (not goal.entry or goal.entry.total ~= nil)
    row.bar:SetShown(meter)
    row.bar:SetValue(value and goal.done / goal.total or 0)
    Skin.Progress(row.bar, earned)
    row.count:SetText(value and L("chronicle.fraction", goal.done, goal.total) or "")
    row.percent:SetText(value and (math.floor(value) .. "%") or "—")
    setGoalIcon(row.icon, goal)
    row.check:SetShown(earned)
    row.name:SetWidth((meter and METER_LEFT or COUNT_LEFT) - NAME_LEFT - 10)
    row.name:SetText(goal.name)
    for size = 14, 12, -1 do
        row.name:SetFont(Skin.FontPath(goal.name), size, "")
        if row.name:GetUnboundedStringWidth() <= row.name:GetWidth() then break end
    end
    return value, earned
end

local function paint(frame, row, goal, expanded)
    local value, earned = showProgress(row, goal)
    row.lastQuest = nil
    -- Only the Dungeons category opens plans directly. Overview and Completed still expand.
    row.opensPlan = frame.album.category == "dungeons" and goal.category == "dungeons"
    row.toggle.plan:SetShown(row.opensPlan)
    row.toggle.down:SetShown(not row.opensPlan and not expanded)
    row.toggle.up:SetShown(not row.opensPlan and expanded)
    row.accent:SetShown(expanded)
    Skin.Label(row.name, (expanded or earned) and "GameFontNormal" or "GameFontHighlight")
    row.panel:SetShown(expanded)
    if expanded then
        local category = goal.detail or L(goal.category == "world" and "album.world_quests"
            or categoryNames[goal.category])
        local state = earned and L("status.done") or value and L("album.remaining", goal.total - goal.done)
        local preview, quest = previewText(frame, goal)
        row.lastQuest = quest
        setGoalIcon(row.art, goal)
        row.detail:SetText(quest and L("album.last", quest.name) or goal.detail
            or (category .. "   ·   " .. (state or L("loading.unavailable"))))
        row.preview:SetText(preview)
        row.openQuest:SetShown(quest ~= nil)
        row.action:ClearAllPoints()
        row.action:SetPoint("TOPLEFT", row.panel, "TOPLEFT", quest and 242 or 75, -61)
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
        if self.opensPlan then return openGoal(frame, g) end
        local same = album.expandedID == g.id and album.expandedCategory == g.category
        album.expandedID = not same and g.id or nil
        album.expandedCategory = not same and g.category or nil
        album.initialExpansion = false
        Album.Render(frame)
    end, "action")
    row:SetHeight(ROW_HEIGHT)
    Skin.CardAction(row)
    row.accent = Skin.Selected(row)
    row.accent:ClearAllPoints()
    row.accent:SetPoint("TOPLEFT")
    row.accent:SetPoint("BOTTOMLEFT")
    row.accent:SetWidth(2)
    row.name = rowLabel(text, row, "GameFontHighlight", NAME_LEFT, nil, 14)
    progressColumns(row, text)
    row.toggle = CreateFrame("Frame", nil, row)
    row.toggle:SetSize(16, 16)
    row.toggle:SetPoint("RIGHT", -6, 0)
    row.toggle.down = Skin.DownArrow(row.toggle)
    row.toggle.up = Skin.DownArrow(row.toggle, true)
    row.toggle.down:SetPoint("CENTER")
    row.toggle.up:SetPoint("CENTER")
    row.toggle.plan = rowLabel(text, row.toggle, "GameFontNormal", 0, 16, 16)
    row.toggle.plan:SetJustifyH("CENTER")
    row.toggle.plan:SetText("›")
    local panel = CreateFrame("Frame", nil, row)
    row.panel = panel
    panel:SetPoint("TOPLEFT", row, "BOTTOMLEFT", 0, 0)
    panel:SetSize(CARD_WIDTH, DETAIL_HEIGHT)
    Skin.Page(panel)
    Skin.Band(panel, "Parchment-Horizontal", .28)
    row.art = Skin.FramedIcon(panel, 8, -8, 60)
    row.detail = text(panel, "GameFontNormal", 75, -6, 526, 13)
    row.preview = text(panel, "GameFontHighlightSmall", 75, -25, 526, 12)
    row.preview:SetWordWrap(true)
    row.preview:SetHeight(32)
    row.preview:SetJustifyV("TOP")
    row.openQuest = button(panel, L("album.open_quest"), 75, -61, 158, function()
        local q = row.lastQuest
        if not q then return end
        if InCombatLockdown() then print(KH.displayName .. " · " .. L("quest.open_after_combat")); return end
        UI.QuestDetails(KH.Adapter.CardQuest(q.id) or q, function() KH.Chronicle.ShowDashboard(frame) end,
            nil, frame, L("album.back_progress"))
    end, "standard", 12)
    row.action = button(panel, "", 75, -61, 158, function() openGoal(frame, row.goal) end, "standard", 12)
    row.openQuest:SetHeight(25)
    row.action:SetHeight(25)
    return row
end

function Album.CreateHeader(frame, text)
    local shared = CreateFrame("Frame", nil, frame)
    shared:SetAllPoints()
    Skin.JournalFrame(frame)
    frame.brand = text(shared, "GameFontNormal", 565, -17, 288, 16)
    frame.brand:SetJustifyH("RIGHT")
    frame.brand:SetText(KH.displayName)
    Skin.PlayerPortrait(shared, 22, -6, 40)
    frame.character = text(shared, "GameFontHighlightSmall", 71, -7, 470, 15)
    frame.characterMeta = text(shared, "GameFontDisableSmall", 71, -28, 470, 11)
    local header = CreateFrame("Frame", nil, shared)
    header:SetPoint("TOPLEFT", frame.content, "TOPLEFT", 20, -64)
    header:SetSize(PAGE_WIDTH, 76)
    Skin.Page(header)
    Skin.Band(header, "Parchment-Horizontal", .24)
    Skin.Badge(header, 10, -5, 52)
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

local function createOverview(album, body, text, button)
    local top = CreateFrame("Frame", nil, body)
    top:SetAllPoints()
    album.overview = top
    top.tiles = {}
    top.completed = button(top, L("album.all_earned"), 454, -11, 170, function()
        album.selectCategory("earned")
    end, "standard", 12)
    for i, key in ipairs({"world", "dungeons", "collections"}) do
        local tile = button(top, "", 11 + (i - 1) * 208, -48, 200, function()
            album.selectCategory(key)
        end, "action")
        tile:SetHeight(78)
        Skin.CardAction(tile)
        local icon = Skin.FramedIcon(tile, 5, -8, 46)
        icon:SetTexture(ICON .. categoryIcons[key])
        icon:SetTexCoord(.07, .93, .07, .93)
        text(tile, "GameFontHighlightSmall", 56, -10, 124, 13):SetText(album.tabs[key].name:GetText())
        text(tile, "GameFontNormal", 183, -9, 12, 14):SetText("›")
        tile.value = text(tile, "GameFontNormal", 56, -31, 96, 17)
        tile.pending = text(tile, "GameFontDisableSmall", 117, -36, 74, 10)
        tile.pending:SetJustifyH("RIGHT")
        tile.bar = Skin.SmallMeter(tile, 11, -62, 178, 5)
        tile.bar:EnableMouse(false)
        top.tiles[key] = tile
    end
    top.subtitle = text(top, "GameFontNormal", 15, -140, 584, 17)
    top.empty = text(top, "GameFontDisableSmall", 15, -OVERVIEW_TOP, 584, 13)
end

-- Count whole goals under the same filters as their lists. Unknown progress
-- stays out of the shortlist and can never produce a fully completed tile.
local function renderOverview(album, list)
    local top = album.overview
    local totals, near, unstarted = {}, {}, {}
    local earned, unknown = 0, false
    for key in pairs(top.tiles) do totals[key] = {done = 0, total = 0, pending = 0} end
    for _, goal in ipairs(list) do
        local value = percent(goal)
        local group = totals[goal.category]
        if group then
            group.total = group.total + 1
            if value == 100 then group.done = group.done + 1
            elseif not value then group.pending = group.pending + 1 end
        end
        if not value then unknown = true
        elseif value == 100 then earned = earned + 1
        elseif value > 0 then near[#near + 1] = goal
        else unstarted[#unstarted + 1] = goal end
    end
    for key, tile in pairs(top.tiles) do
        local group = totals[key]
        local known = group.total > group.pending
        tile.value:SetText(known and L("chronicle.fraction", group.done, group.total) or "—")
        tile.pending:SetText(group.pending > 0 and L("album.pending", group.pending) or "")
        tile.bar:SetShown(known)
        tile.bar:SetValue(known and group.done / group.total or 0)
        Skin.Progress(tile.bar, known and group.done == group.total)
    end
    album.heading:SetText(L("album.earned"))
    top.completed:SetShown(earned > 0)
    top.subtitle:SetText(L(#near == 0 and #unstarted > 0 and "album.start" or "album.near"))
    top.empty:SetText(L(not unknown and earned > 0 and "album.no_open" or "loading.waiting"))
    top.empty:SetShown(#near == 0 and #unstarted == 0)
    return #near > 0 and near or unstarted
end

function Album.Create(frame, text, button, collections)
    local a = CreateFrame("Frame", nil, frame.content)
    a:SetAllPoints()
    a.category, a.page, a.collections, a.initialExpansion = "overview", 1, collections, true
    for _, spec in ipairs(collections) do frame.collections[spec.view].albumIcon = Skin.CollectionIcon(spec.view) end

    local menu, panel = Album.CreatePanels(a, 214)
    local body = CreateFrame("Frame", nil, panel)
    body:SetAllPoints()
    a.panel, a.list = panel, body
    text(menu, "GameFontNormal", 13, -10, 185, 16):SetText(L("album.catalog"))
    a.tabs = {}
    local function selectCategory(key, profession)
        if key == "sets" then
            if not a.gear then a.gear = UI.CreateGearPanel(frame, text) end
            a.gear.open()
        elseif key == "professions" then
            if not a.professions then a.professions = UI.CreateProfessionPanel(frame, text) end
            a.professions.open(profession)
        end
        a.category, a.page, a.collection = key, 1, nil
        a.expandedID, a.expandedCategory, a.initialExpansion = nil, nil, key == "overview"
        if a:IsShown() then
            Album.Render(frame)
        else
            -- A slash command may arrive on the character sheet or a quest page.
            KH.settings.chronicleView = "album"
            KH.Chronicle.ShowDashboard(frame)
        end
    end
    a.selectCategory = selectCategory
    local tabTop, tabPitch, tabHeight = 36, 31, 27
    for i, spec in ipairs(tabs) do
        local key = spec[1]
        local tab = button(menu, "", 9, -tabTop - (i - 1) * tabPitch, 196, function()
            if key == "reputations" then return UI.OpenReputations(frame) end
            if key == "raids" then return UI.OpenRaids() end
            if key == "bosses" then return UI.OpenBossJournal() end
            if key == "secrets" then return UI.OpenSecrets() end
            selectCategory(key)
        end, "action")
        tab:SetHeight(tabHeight)
        Skin.CardAction(tab)
        tab.band = Skin.Band(tab, "Parchment-Horizontal", .48)
        tab.accent = Skin.Selected(tab)
        tab.accent:ClearAllPoints()
        tab.accent:SetPoint("LEFT", 0, 0)
        tab.accent:SetSize(2, tabHeight - 2)
        tab.icon = Skin.FramedIcon(tab, 5, -2, 23)
        tab.icon:SetTexture(ICON .. spec[3])
        tab.icon:SetTexCoord(.07, .93, .07, .93)
        tab.name = rowLabel(text, tab, "GameFontHighlightSmall", 35, 155, 13)
        tab.name:SetText(L(spec[2]))
        a.tabs[key] = tab
    end
    Skin.Divider(menu, 9, -410, 196)
    a.zoneMap = CreateFrame("Frame", nil, menu)
    a.zoneMap:SetPoint("TOPLEFT", 9, -416)
    a.zoneMap:SetSize(196, 48)
    a.zoneMap.tiles, a.zoneMap.tint = {}, {.38, .33, .25}
    a.zoneMap.fallback = a.zoneMap:CreateTexture(nil, "BACKGROUND")
    a.zoneMap.fallback:SetAllPoints()
    a.zoneMap.fallback:SetTexture(ICON .. "INV_Misc_Map_01")
    a.zoneMap.fallback:SetTexCoord(.07, .93, .38, .62)
    a.zoneMap.fallback:SetVertexColor(unpack(a.zoneMap.tint))
    text(a.zoneMap, "GameFontDisableSmall", 8, -4, 180, 11):SetText(L("zone.current"))
    a.zone = text(a.zoneMap, "GameFontNormal", 8, -19, 180, 15)
    a.zone:SetWordWrap(true)
    a.zoneLink = button(menu, L("album.quests"), 9, -471, 95,
        function() if frame.zoneID then UI.OpenChronicleZone(frame, frame.zoneID) end end, "standard", 12)
    a.guide = button(menu, "", 110, -471, 95, frame.openZoneGuide, "standard", 12)
    for _, control in ipairs({a.zoneLink, a.guide}) do
        control:SetScript("OnEnter", function(self)
            local title = self == a.zoneLink and L("chronicle.quest_list") or frame.openGuide:GetText()
            UI.ShowTooltip(self, title, {a.zone:GetText()})
        end)
        control:SetScript("OnLeave", UI.HideTooltip)
    end

    a.heading = text(body, "GameFontNormal", 15, -12, 405, 20)
    a.back = button(body, L("panel.back"), 474, -12, 150, function()
        a.expandedID, a.expandedCategory = a.collection, "collections"
        a.collection, a.page = nil, a.parentPage or 1
        Album.Render(frame)
    end, "standard", 12)
    createOverview(a, body, text, button)
    a.empty = text(body, "GameFontDisableSmall", 19, -57, 583, 13)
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

function Album.Render(frame, reopening)
    local a = frame.album
    if not a or not frame:IsShown() or not a:IsShown() then return end
    a.zone:SetText(frame.zone:GetText())
    a.zone:SetFont(Skin.FontPath(), 15, "")
    if a.zone:GetUnboundedStringWidth() > a.zone:GetWidth() then
        a.zone:SetFont(Skin.FontPath(), 12, "")
    end
    a.zoneLink:SetEnabled(frame.zoneID ~= nil and UI.zoneReady)
    a.guide:SetEnabled(frame.zoneID ~= nil and UI.zoneReady)
    a.guide:SetText(L(frame.zoneID and KH.Adapter.IsDungeon(frame.zoneID) and "guide.button" or "album.story"))

    for key, tab in pairs(a.tabs) do
        local selected = a.category == key
        tab.band:SetShown(selected)
        tab.accent:SetShown(selected)
        Skin.Label(tab.name, selected and "GameFontNormal" or "GameFontHighlightSmall")
        tab:SetEnabled(not selected or a.collection ~= nil)
    end
    local embedded = a.category == "reputations" or a.category == "raids" or a.category == "bosses" or a.category == "secrets"
    local professions = a.category == "professions"
    local gear = a.category == "sets"
    a.list:SetShown(not embedded and not professions and not gear)
    if a.gear then a.gear:SetShown(gear) end
    if a.professions then a.professions:SetShown(professions) end
    if not embedded and a.panel.page then a.panel.page:Hide() end
    local overview = a.category == "overview" and not a.collection
    a.back:SetShown(a.collection ~= nil)
    a.overview:SetShown(overview)
    a.empty:Hide()
    for _, row in ipairs(a.rows) do row:Hide(); row.goal = nil end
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
    if gear then
        if reopening then a.gear.refresh() end
        return
    end
    if professions then
        if reopening then a.professions.refresh() end
        return
    end
    if embedded then
        -- Returning to the album must preserve the selected detail page.
        local page = a.panel.page
        local refresh, render
        if a.category == "secrets" then
            refresh, render = page and page.refreshSecrets, UI.RenderSecrets
        elseif a.category == "bosses" then
            refresh, render = page and (page.refreshBossJournal or page.refreshLoot), UI.RenderBossJournal
        elseif a.category == "raids" then
            refresh, render = page and (page.refreshRaids or page.refreshLoot), UI.RenderRaids
        else
            refresh, render = page and page.refreshReputations, UI.RenderReputations
        end
        if not refresh or not page:IsShown() then
            render(frame)
        elseif reopening then
            refresh()
        end
        return
    end
    if overview then
        local near = renderOverview(a, list)
        y = OVERVIEW_TOP
        for i = 1, math.min(OVERVIEW_ROWS, #near) do display(i, near[i]) end
        a.before:Hide(); a.after:Hide(); a.pages:Hide()
    else
        local rows = {}
        for _, goal in ipairs(list) do
            if a.collection or goal.category == a.category or a.category == "earned" and percent(goal) == 100 then
                if a.category == "earned" and a.latest == goal then table.insert(rows, 1, goal)
                else rows[#rows + 1] = goal end
            end
        end
        local pages = math.max(1, math.ceil(#rows / PAGE_SIZE))
        a.page = math.max(1, math.min(a.page, pages))
        local offset = (a.page - 1) * PAGE_SIZE
        a.heading:SetText(a.collection and frame.collections[a.collection].name:GetText() or L(categoryNames[a.category]))
        local visible = math.min(PAGE_SIZE, #rows - offset)
        for i = 1, visible do
            local goal = rows[offset + i]
            if goal.id == a.expandedID and goal.category == a.expandedCategory then
                pitch = math.min(ROW_PITCH, math.floor((LIST_HEIGHT - DETAIL_HEIGHT) / visible))
                break
            end
        end
        for i = 1, visible do display(i, rows[offset + i]) end
        a.empty:SetText(L(a.category == "earned" and "album.no_earned" or not a.summary and "loading.waiting" or "quest.empty_category"))
        a.empty:SetShown(#rows == 0)
        a.before:SetShown(pages > 1); a.after:SetShown(pages > 1); a.pages:SetShown(pages > 1)
        a.before:SetEnabled(a.page > 1); a.after:SetEnabled(a.page < pages)
        a.pages:SetText(L("pagination.range", offset + 1, math.min(offset + PAGE_SIZE, #rows), #rows))
    end
end
