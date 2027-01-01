local addonName, KH = ...
local L = KH.Locale.Text
local UI = {}
KH.UI = UI
UI.MIN_SCALE, UI.MAX_SCALE = .6, 1.5
local Skin = KH.Skin
local ROWS = 10
local ZONE_QUEST_ROWS, GLOBAL_QUEST_ROWS, BOOK_ROWS, COLLECTION_ROWS = 8, 12, 13, 12
local QUEST_ROW_HEIGHT, QUEST_ROW_STEP = 35, 36
local LIST_DETAIL_SIZE = 11
local GLOBAL_QUEST_TOP, ZONE_QUEST_TOP, ZONE_DETAILS_TOP = 218, 84, 288
local PAGER_TOP, FOOT_TOP = 676, 714
local WIDTH, INSET = 460, 36
local CONTENT_WIDTH = WIDTH - 2 * INSET
local HEADER_EXTRA, HEADER_ZONE_WIDTH = 58, CONTENT_WIDTH - 184
local HEADER_SETTINGS_X = WIDTH - 74
local HEADER_REPORT_X, HEADER_ACTION_Y, HEADER_ACTION_HEIGHT = HEADER_SETTINGS_X - 29, -64, 30
local HEADER_SEARCH_Y = -100
local FULL_HEIGHT, COMPACT_HEIGHT = 758 + HEADER_EXTRA, 324 + HEADER_EXTRA
local COLUMN_WIDTH = (CONTENT_WIDTH - 24) / 2
local CARD_WIDTH, CARD_HEIGHT, CARD_SIDEBAR_WIDTH = 584, 584, 207
local CARD_INSET, CARD_BOTTOM, CARD_PAGE_MARGIN = 24, 65, 15
local CARD_TITLE_SIZE, CARD_META_SIZE, COLLECTION_PREVIEW_HEIGHT = 28, 14, 225
local QUEST_ISSUE_URL = "https://github.com/emptystackdev/forever-completionist/issues/new?template=quest-report.yml"
local ADDON_ISSUE_URL = "https://github.com/emptystackdev/forever-completionist/issues/new?template=addon-report.yml"
local filters = {{"remaining", "quest.remaining"}, {"ready", "quest.ready_filter"}, {"done", "quest.done_filter"}, {"extra", "quest.outside_progress"}, {"all", "quest.all"}}
local views = {{"zone", "zone.label"}, {"overall", "overview.tab"}, {"quests", "quest.tab"},
    {"collections", "collections.tab", "books"}, {"dungeons", "instances.title", "dungeon"}}
local instanceViews = {{"dungeons", "dungeon.list", "dungeon"}, {"raids", "raid.title", "raids"},
    {"bosses", "boss.tab", "album"}}
local collectionViews = {{"books", "books.title"}, {"companions", "pets.tab"}, {"mounts", "mounts.tab"},
    {"toys", "toys.tab"}, {"recipes", "recipes.tab"}, {"tabards", "tabards.tab"}, {"keys", "keys.tab"},
    {"exploration", "explore.title"}, {"rares", "rares.tab"}, {"flights", "flights.tab"}, {"sets", "sets.tab"}}
local viewLabel, collectionView = {}, {}
for _, view in ipairs(views) do viewLabel[view[1]] = view[2] end
for _, view in ipairs(instanceViews) do viewLabel[view[1]] = view[2] end
for _, view in ipairs(collectionViews) do
    viewLabel[view[1]], collectionView[view[1]] = view[2], true
end
local bookFilters = {{"all", "quest.all"}, {"missing", "books.only_missing"}, {"zone", "books.current_zone"}}
local bookMapModes = {{false, "books.pins_hidden"}, {"missing", "books.only_missing"}, {"all", "quest.all"}}
local questFilters = {{"all", "quest.all"}, {"now", "quest.actionable"},
    {"ready", "quest.ready_filter"}, {"available", "quest.available_now"}}
local actionableStatuses = {ready = true, active = true, available = true}
local overviewGroups = {{"world", "zone.list"}, {"dungeons", "dungeon.list"}, {"other", "overview.other_categories"}}
local OVERVIEW_ROWS = 8
local OVERVIEW_COUNT_WIDTH, OVERVIEW_ROW_PADDING = 100, 4
local fontObjects, fontCount = {}, 0

-- Forever's regional naming API returns first name and surname separately.
-- Match the handling in Questie Journey / AceDB; never append a realm as a surname.
local function playerName()
    local name, surname
    if type(UnitNameUnmodified) == "function" then name, surname = UnitNameUnmodified("player") end
    if type(name) ~= "string" or name == "" then name, surname = UnitName("player") end
    if type(name) ~= "string" then return "" end
    if RegionalUniqueNamesEnabled and RegionalUniqueNamesEnabled()
        and type(surname) == "string" and surname ~= ""
        and name:sub(-#surname - 1) ~= " " .. surname then
        return name .. " " .. surname
    end
    return name
end
UI.PlayerName = playerName

-- Replace only our font faces. Never modify global game font objects.
local function applyAddonFont(region)
    local _, size, flags = region:GetFont()
    region:SetFont(Skin.FontPath(), size or 12, flags or "")
end

local function addonFontObject(source, color, size, path)
    if type(source) == "string" then source = _G[source] end
    path = path or Skin.FontPath()
    local faces = fontObjects[path]
    if not faces then faces = {}; fontObjects[path] = faces end
    local variants = faces[source]
    if not variants then variants = {}; faces[source] = variants end
    local key = color or false
    if size then
        if not variants[size] then variants[size] = {} end
        variants = variants[size]
    end
    if not variants[key] then
        fontCount = fontCount + 1
        local font = CreateFont("ForeverCompletionistFont" .. fontCount)
        font:CopyFontObject(source)
        local _, baseSize, flags = source:GetFont()
        font:SetFont(path, size or baseSize, size and "" or flags)
        if color then font:SetTextColor(unpack(color)) end
        variants[key] = font
    end
    return variants[key]
end

local function label(parent, font, x, y, width, page)
    local text = parent:CreateFontString(nil, "OVERLAY", font or "GameFontHighlightSmall")
    applyAddonFont(text)
    Skin.Label(text, font, page)
    text:SetPoint("TOPLEFT", x, y)
    if width then text:SetWidth(width); text:SetJustifyH("LEFT") end
    return text
end

local function listLabel(parent, x, y, width, detail)
    local text = label(parent, detail and "GameFontDisableSmall" or "GameFontHighlightSmall", x, y, width)
    if detail then text:SetFont(Skin.FontPath(), LIST_DETAIL_SIZE, "") end
    text:SetHeight(15)
    text:SetWordWrap(false)
    return text
end

local counterFields = {{"activeAll", "quest.in_progress"}, {"readyAll", "quest.ready"}, {"available", "quest.available"}, {"blocked", "quest.conditions"}}

local function counters(parent, y)
    local group = {}
    for i, spec in ipairs(counterFields) do
        local text = label(parent, "GameFontHighlightSmall", i % 2 == 1 and INSET or INSET + COLUMN_WIDTH + 24,
            y - math.floor((i - 1) / 2) * 18, COLUMN_WIDTH)
        text:SetWordWrap(false); text:SetHeight(14)
        group[spec[1]] = text
    end
    return group
end

local function renderCounters(group, summary)
    for _, spec in ipairs(counterFields) do
        group[spec[1]]:SetText(L(spec[2]) .. ": " .. (summary and tostring(summary[spec[1]]) or "—"))
    end
end

local function extraCounts(summary)
    return string.format(L("overview.extra_counts"), summary.optional, summary.repeatable, summary.excluded + summary.unknown)
end

local function button(parent, text, x, y, width, callback, style, fontSize)
    local b = CreateFrame("Button", nil, parent)
    local caption = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    if fontSize then caption:SetFont(Skin.FontPath(), fontSize, "") end
    caption:SetAllPoints()
    caption:SetJustifyH("CENTER")
    caption:SetJustifyV("MIDDLE")
    caption:SetWordWrap(false)
    b:SetFontString(caption)
    b.caption = caption
    local theme = Skin.buttonThemes[style or "standard"]
    b:SetNormalFontObject(addonFontObject(GameFontHighlight, theme.text, fontSize))
    b:SetHighlightFontObject(addonFontObject(GameFontNormal, theme.highlight, fontSize))
    b:SetDisabledFontObject(addonFontObject(GameFontDisable, theme.disabled, fontSize))
    b:SetSize(width, 26); b:SetPoint("TOPLEFT", x, y); b:SetText(text)
    Skin.Button(b, style)
    b:SetScript("OnClick", callback)
    return b
end

local function mainPager(parent, y, previous, nextPage)
    local back = button(parent, "‹", 64, -y, 36, previous, "primary", 20)
    local forward = button(parent, "›", 360, -y, 36, nextPage, "primary", 20)
    return back, forward, label(parent, "GameFontHighlightSmall", 110, -y - 7, 240)
end

local function rowIcon(frame, key, size, offset, offsetY)
    local icon = frame:CreateTexture(nil, "ARTWORK")
    icon:SetSize(size, size)
    icon:SetPoint("LEFT", frame, "LEFT", offset, offsetY or 0)
    Skin.SetIcon(icon, key)
    return icon
end

local function buttonIcon(control, key, tight)
    control.icon = rowIcon(control, key, tight and 15 or 17, tight and 1 or 5)
    control.caption:ClearAllPoints()
    control.caption:SetPoint("TOPLEFT", tight and 18 or 25, 0)
    control.caption:SetPoint("BOTTOMRIGHT", tight and -1 or -3, 0)
    control.caption:SetJustifyH("LEFT")
end

function UI.ShowTooltip(frame, title, lines)
    if not UI.tooltip then
        UI.tooltip = CreateFrame("GameTooltip", "ForeverCompletionistTooltip", UIParent, "GameTooltipTemplate")
    end
    local tooltip = UI.tooltip
    tooltip:SetOwner(frame, "ANCHOR_RIGHT")
    tooltip:ClearLines()
    tooltip:AddLine(title, 1, .82, 0)
    for _, text in ipairs(lines) do tooltip:AddLine(text, .95, .95, .95, true) end
    for i = 1, tooltip:NumLines() do
        for _, side in ipairs({"Left", "Right"}) do
            local line = _G["ForeverCompletionistTooltipText" .. side .. i]
            if line then applyAddonFont(line) end
        end
    end
    tooltip:Show()
end

function UI.HideTooltip()
    if UI.tooltip then UI.tooltip:Hide() end
end

local function edit(parent, x, y, width, hint, callback)
    local e = CreateFrame("EditBox", nil, parent)
    e:SetFontObject(addonFontObject(GameFontHighlight, Skin.buttonThemes.standard.text))
    applyAddonFont(e)
    e:SetSize(width, 23); e:SetPoint("TOPLEFT", x, y)
    e:SetTextInsets(8, 8, 0, 0)
    Skin.Field(e)
    e:SetAutoFocus(false); e:SetMaxLetters(120)
    e:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    e:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    e:SetScript("OnTextChanged", function(self, user) if user then callback(self:GetText()) end end)
    e:SetScript("OnEnter", function(self) UI.ShowTooltip(self, hint, {L("search.by_name_or_id")}) end)
    e:SetScript("OnLeave", UI.HideTooltip)
    return e
end

local function selectionMarker(b)
    b.selected = Skin.Selected(b)
end

local function fitTabRow(tabs, x, y, width, padding, count)
    count = count or #tabs
    local minimum, total = {}, 0
    for i = 1, count do
        local tab = tabs[i]
        minimum[i] = math.ceil(tab.caption:GetUnboundedStringWidth()) + padding
        total = total + minimum[i]
    end
    local ratio = math.min(1, width / total)
    local extra = (width - total * ratio) / count
    local edge, used = 0, 0
    for i = 1, count do
        local tab = tabs[i]
        used = used + minimum[i]
        local nextEdge = math.floor(used * ratio + i * extra + .5)
        tab:ClearAllPoints()
        tab:SetPoint("TOPLEFT", x + edge, y)
        tab:SetWidth(nextEdge - edge)
        edge = nextEdge
    end
end

local function preferenceCheck(parent, text, x, y, width, changed)
    local checkbox = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
    checkbox:SetSize(22, 22)
    checkbox:SetPoint("TOPLEFT", x, y)
    local caption = button(parent, text, x + 23, y, width, function()
        local checked = not checkbox:GetChecked()
        checkbox:SetChecked(checked)
        changed(checked)
    end, "action", 11)
    caption:SetHeight(22)
    caption.caption:SetJustifyH("LEFT")
    checkbox.captionButton = caption
    checkbox:SetScript("OnClick", function(self) changed(self:GetChecked() == true) end)
    return checkbox
end

local function knownPercent(s)
    return s and (s.unknown or 0) == 0 and s.percent or nil
end

function UI.OverviewList()
    local list, query = {}, string.lower(UI.overviewQuery or "")
    local hideCompleted = KronikaAzerothPreferences.hideCompletedOverview == true
    for _, s in ipairs(UI.overallSummary and UI.overallSummary.zones or {}) do
        if s.category == (UI.overviewGroup or "world")
            and (not hideCompleted or knownPercent(s) ~= 100)
            and (query == "" or string.find(string.lower(s.zoneName), query, 1, true)
                or string.find(tostring(s.zoneID), query, 1, true)) then
            table.insert(list, s)
        end
    end
    table.sort(list, function(a, b)
        local ap, bp = knownPercent(a) or -1, knownPercent(b) or -1
        if ap ~= bp then return ap > bp end
        if a.zoneName ~= b.zoneName then return a.zoneName < b.zoneName end
        return a.zoneID < b.zoneID
    end)
    return list
end

function UI.ShowView(view)
    UI.collectionMenu:Hide()
    if UI.settingsPanel then UI.settingsPanel:Hide() end
    UI.globalQuery = nil
    UI.globalSearch:ClearFocus()
    UI.globalSearch:SetText("")
    UI.globalSearchHint:Show()
    UI.clearGlobalSearch:Hide()
    if view == "collections" then
        local last = KH.settings.lastCollectionView
        view = collectionView[last] and last or "books"
    end
    KH.settings.view = viewLabel[view] and view or "zone"
    if KH.settings.view ~= "zone" then KH.settings.expanded = true end
    UI.HideTooltip()
    if UI.picker then UI.picker:Hide() end
    if UI.search then UI.search:ClearFocus() end
    if UI.overviewSearch then UI.overviewSearch:ClearFocus() end
    if UI.questSearch then UI.questSearch:ClearFocus() end
    if UI.dungeonSearch then UI.dungeonSearch:ClearFocus() end
    if UI.bookSearch then UI.bookSearch:ClearFocus() end
    for _, collection in pairs(UI.collections) do collection.search:ClearFocus() end
    if UI.questCard and UI.questCard:IsShown() and not UI.questCard.afterDismiss then UI.questCard:Hide() end
    UI.Layout(); UI.Render(); UI.RenderOverall(); UI.RenderBookList(); UI.RenderCollections()
end

function UI.OpenCurrentZone(filter)
    if KH.settings.zoneID or filter then
        UI.page, UI.filter, UI.searchText = 1, filter or "remaining", ""
        UI.search:SetText("")
        UI.summary = nil
    end
    KH.settings.zoneID, KH.settings.expanded = nil, true
    UI.ShowView("zone")
    KH.Refresh()
end

function UI.OpenOverviewZone(s)
    if not s or UI.loading or InCombatLockdown() then return end
    KH.settings.zoneID = s.zoneID
    KH.settings.expanded = true
    -- A new zone opens with the same familiar default list, not an old search.
    UI.page, UI.filter, UI.searchText = 1, "remaining", ""
    UI.search:SetText("")
    UI.summary = nil
    UI.ShowView("zone")
    KH.Refresh()
end

function UI.CreateOverviewList()
    local f = UI.overallPanel
    UI.worldLore = button(f, L("lore.zones"), INSET + 155, -246, 112,
        function() UI.OpenWorldLore() end, "standard", 12)
    UI.reputations = button(f, L("rep.title"), INSET + 273, -246, CONTENT_WIDTH - 273,
        function() UI.OpenReputations() end, "standard", 12)
    buttonIcon(UI.worldLore, "books")
    buttonIcon(UI.reputations, "reputations")
    Skin.Divider(f, INSET, -282, CONTENT_WIDTH)
    UI.overviewTabs = {}
    for i, spec in ipairs(overviewGroups) do
        local b = button(f, L(spec[2]), INSET, -294, CONTENT_WIDTH, function()
            UI.overviewGroup, UI.overviewPage = spec[1], 1
            UI.RenderOverview()
        end, "tab")
        selectionMarker(b); UI.overviewTabs[i] = b
    end
    fitTabRow(UI.overviewTabs, INSET, -294, CONTENT_WIDTH, 12)
    UI.overviewSearch = edit(f, INSET + 6, -328, CONTENT_WIDTH - 150, L("overview.search_zone"), function(text)
        UI.overviewQuery, UI.overviewPage = text, 1; UI.RenderOverview()
    end)
    UI.overviewHideCompleted = preferenceCheck(f, L("overview.hide_completed"), INSET + CONTENT_WIDTH - 128, -328, 105, function(checked)
        KronikaAzerothPreferences.hideCompletedOverview = checked
        UI.overviewPage = 1
        UI.RenderOverview()
    end)
    UI.overviewRows = {}
    for i = 1, OVERVIEW_ROWS do
        local row = CreateFrame("Button", nil, f)
        row:SetSize(CONTENT_WIDTH, 34); row:SetPoint("TOPLEFT", INSET, -364 - (i - 1) * 38)
        Skin.ListRow(row)
        row.icon = rowIcon(row, "zone", 15, 4, 9)
        row.name = listLabel(row, 24, 0, CONTENT_WIDTH - 87)
        row.percent = label(row, "GameFontNormalSmall", CONTENT_WIDTH - 60, 0, 57)
        row.percent:SetJustifyH("RIGHT"); row.percent:SetHeight(14)
        row.bar = CreateFrame("StatusBar", nil, row)
        local countX = CONTENT_WIDTH - OVERVIEW_COUNT_WIDTH - OVERVIEW_ROW_PADDING
        row.bar:SetSize(countX - OVERVIEW_ROW_PADDING - 9, 8)
        row.bar:SetPoint("TOPLEFT", OVERVIEW_ROW_PADDING, -19)
        Skin.Bar(row.bar); row.bar:SetMinMaxValues(0, 1)
        row.count = listLabel(row, countX, -16, OVERVIEW_COUNT_WIDTH, true)
        row.count:SetJustifyH("RIGHT")
        row:SetScript("OnClick", function(self) UI.OpenOverviewZone(self.summary) end)
        row:SetScript("OnEnter", function(self)
            local s = self.summary
            if not s then return end
            UI.ShowTooltip(self, s.zoneName, {L("overview.done_count") .. s.done .. " / " .. s.total,
                L("overview.active_count") .. s.activeAll .. L("overview.ready_count") .. s.readyAll,
                L("overview.available_count") .. s.available .. L("overview.blocked_count") .. s.blocked,
                L("overview.unknown_count") .. s.unknown,
                extraCounts(s),
                L("overview.scope_tooltip"),
                InCombatLockdown() and L("quest.open_after_combat") or L("overview.open_zone")})
        end)
        row:SetScript("OnLeave", UI.HideTooltip)
        UI.overviewRows[i] = row
    end
    UI.overviewEmpty = label(f, "GameFontHighlight", INSET + 6, -382, CONTENT_WIDTH - 12)
    UI.overviewPrev, UI.overviewNext, UI.overviewPages = mainPager(f, PAGER_TOP, function()
        UI.overviewPage = math.max(1, (UI.overviewPage or 1) - 1); UI.RenderOverview()
    end, function()
        UI.overviewPage = (UI.overviewPage or 1) + 1; UI.RenderOverview()
    end)
    UI.overviewFoot = label(f, "GameFontDisableSmall", 64, -FOOT_TOP, 332)
    UI.overviewFoot:SetHeight(14); UI.overviewFoot:SetWordWrap(false)
end

local function setPortrait(texture, display)
    if not display or type(SetPortraitTextureFromCreatureDisplayID) ~= "function" then return false end
    if texture.portraitDisplay == display then return true end
    texture.portraitDisplay = nil
    texture:SetTexture(nil)
    texture:SetTexCoord(0, 1, 0, 1)
    texture:SetVertexColor(1, 1, 1)
    local ok = pcall(SetPortraitTextureFromCreatureDisplayID, texture, display)
    local asset = ok and texture:GetTexture()
    if not asset or asset == 0 or asset == "" then return false end
    texture.portraitDisplay = display
    return true
end

UI.SetDungeonPortrait = setPortrait

-- Rows are recycled when paging or filtering, including between instances and outdoor zones.
function UI.SetZoneArt(texture, area, dungeon)
    local route = dungeon and KH.DungeonRunStages[area]
    if route and route.portrait and setPortrait(texture, route.portrait.display) then return end
    texture.portraitDisplay = nil
    texture:SetTexCoord(.07, .93, .07, .93)
    local icon = not dungeon and KH.Explorer.IconForMap(KH.Adapter.UiMap(area))
    texture:SetTexture(icon or (dungeon and "Interface\\Icons\\INV_Misc_Key_10" or Skin.CollectionIcon("exploration")))
end

local DUNGEON_ROWS, INSTANCE_TAB_HEIGHT = 10, 32

local function createInstances(body)
    local panel = CreateFrame("Frame", nil, body)
    panel:SetAllPoints()
    UI.instancePanel, UI.instanceTabs = panel, {}
    for i, spec in ipairs(instanceViews) do
        local key = spec[1]
        local pitch = (CONTENT_WIDTH + 6) / #instanceViews
        local b = button(panel, L(spec[2]), INSET + (i - 1) * pitch,
            -113, pitch - 6, function()
                if key == "bosses" then return UI.OpenBossJournal() end
                UI.ShowView(key)
            end, "tab", 13)
        selectionMarker(b)
        buttonIcon(b, spec[3])
        local start = math.max(4, math.floor((b:GetWidth() - b.caption:GetUnboundedStringWidth() - 21) / 2))
        b.icon:ClearAllPoints()
        b.icon:SetPoint("LEFT", start, 0)
        b.caption:ClearAllPoints()
        b.caption:SetPoint("TOPLEFT", start + 21, 0)
        b.caption:SetPoint("BOTTOMRIGHT", -3, 0)
        UI.instanceTabs[i] = b
    end
    UI.dungeonPanel = CreateFrame("Frame", nil, panel)
    UI.dungeonPanel:SetPoint("TOPLEFT", 0, -INSTANCE_TAB_HEIGHT)
    UI.dungeonPanel:SetPoint("BOTTOMRIGHT", 0, 0)
    UI.raidPanel = CreateFrame("Frame", nil, panel)
    UI.raidPanel:SetPoint("TOPLEFT", INSET, -149)
    UI.raidPanel:SetSize(CONTENT_WIDTH, 560)
    UI.CreateDungeonList()
end

function UI.CreateDungeonList()
    local panel = UI.dungeonPanel
    UI.dungeonHeading = label(panel, "GameFontNormal", INSET, -115, 194)
    UI.dungeonHeading:SetFont(Skin.FontPath(), 16, "")
    UI.dungeonHeading:SetText(L("dungeon.plans"))
    UI.dungeonProgress = listLabel(panel, INSET + 198, -120, CONTENT_WIDTH - 198, true)
    UI.dungeonProgress:SetJustifyH("RIGHT")

    UI.dungeonCurrent = button(panel, "", INSET, -113, CONTENT_WIDTH - 142, function(self)
        UI.OpenDungeonZone(self.area, "run", function() UI.questCard:Hide() end)
    end, "primary", 12)
    buttonIcon(UI.dungeonCurrent, "dungeon")
    UI.dungeonCurrent:SetScript("OnEnter", function(self)
        UI.ShowTooltip(self, L("guide.dungeon_button"), {KH.Adapter.ZoneName(self.area)})
    end)
    UI.dungeonCurrent:SetScript("OnLeave", UI.HideTooltip)
    UI.dungeonStep = button(panel, L("dungeon.open_tracker"), INSET + CONTENT_WIDTH - 134, -113, 134,
        function() UI.OpenDungeonTracker() end, "standard", 11)

    UI.dungeonSearch = edit(panel, INSET, -147, CONTENT_WIDTH, L("dungeon.search"), function(value)
        UI.dungeonQuery, UI.dungeonPage = value:match("^%s*(.-)%s*$"), 1
        UI.RenderDungeons()
    end)
    UI.dungeonSearch:SetTextInsets(24, 8, 0, 0)
    rowIcon(UI.dungeonSearch, "search", 14, 6)
    UI.dungeonSearchHint = listLabel(UI.dungeonSearch, 24, -4, CONTENT_WIDTH - 32, true)
    UI.dungeonSearchHint:SetText(L("dungeon.search"))
    UI.dungeonRows = {}
    local width = CONTENT_WIDTH
    for i = 1, DUNGEON_ROWS do
        local row = CreateFrame("Button", nil, panel)
        row:SetSize(width, 43)
        row:SetPoint("TOPLEFT", INSET, -183 - (i - 1) * 46)
        Skin.ListRow(row)
        local tile = CreateFrame("Frame", nil, row)
        tile:SetSize(42, 42)
        tile:SetPoint("LEFT", 3, 0)
        row.icon = rowIcon(tile, "dungeon", 18, 12)
        row.portrait = Skin.FramedIcon(tile, 0, 0, 42)
        row.name = listLabel(row, 52, -5, width - 126)
        row.name:SetFont(Skin.FontPath(), 13, "")
        row.name:SetHeight(18)
        row.percent = listLabel(row, width - 85, -6, 60)
        row.percent:SetJustifyH("RIGHT")
        row.quests = listLabel(row, width - 142, -24, 117, true)
        row.quests:SetJustifyH("RIGHT")
        row.bar = CreateFrame("StatusBar", nil, row)
        row.bar:SetSize(width - 201, 5)
        row.bar:SetPoint("TOPLEFT", 53, -30)
        Skin.Bar(row.bar)
        row.bar:SetMinMaxValues(0, 1)
        local arrow = listLabel(row, width - 16, -12, 12)
        arrow:SetText("›")
        row:SetScript("OnClick", function(self)
            local phase = KH.Adapter.CurrentDungeon() == self.area and "run" or "prepare"
            UI.OpenDungeonZone(self.area, phase, function() UI.questCard:Hide() end)
        end)
        row:SetScript("OnEnter", function(self)
            local plan = L("guide.dungeon_button")
            UI.ShowTooltip(self, KH.Adapter.ZoneName(self.area), self.boss and {self.boss, plan} or {plan})
        end)
        row:SetScript("OnLeave", UI.HideTooltip)
        UI.dungeonRows[i] = row
    end
    UI.dungeonEmpty = label(panel, "GameFontHighlight", INSET, -197, width)
    UI.dungeonEmpty:SetText(L("search.no_matches"))
    UI.dungeonPrev, UI.dungeonNext, UI.dungeonPages = mainPager(panel, 686 - INSTANCE_TAB_HEIGHT, function()
        UI.dungeonPage = UI.dungeonPage - 1
        UI.RenderDungeons()
    end, function()
        UI.dungeonPage = UI.dungeonPage + 1
        UI.RenderDungeons()
    end)
end

function UI.RenderDungeons()
    if not UI.dungeonPanel or not UI.dungeonPanel:IsShown() then return end
    local adapter = KH.Adapter
    local catalog, list, zones = adapter.DungeonList(), {}, {}
    local query = (UI.dungeonQuery or ""):lower()
    for _, dungeon in ipairs(catalog) do
        if adapter.MatchesZone(dungeon.id, dungeon.name, query, true) then
            list[#list + 1] = dungeon
        end
    end
    for _, zone in ipairs(UI.overallSummary and UI.overallSummary.zones or {}) do
        local route = KH.DungeonRunStages[zone.zoneID]
        if route and (not zones[route.area] or zone.zoneID == route.area) then
            zones[route.area] = zone
        end
    end
    local complete = 0
    for _, dungeon in ipairs(catalog) do
        if knownPercent(zones[dungeon.id]) == 100 then complete = complete + 1 end
    end
    UI.dungeonProgress:SetText(UI.overallSummary and L("dungeon.complete_count", complete, #catalog)
        or L(UI.overallLoading and "loading.calculating" or "loading.no_data"))

    local pages = math.max(1, math.ceil(#list / DUNGEON_ROWS))
    UI.dungeonPage = math.max(1, math.min(UI.dungeonPage or 1, pages))
    local first = (UI.dungeonPage - 1) * DUNGEON_ROWS
    for i, row in ipairs(UI.dungeonRows) do
        local entry = list[first + i]
        row:SetShown(entry ~= nil)
        row:SetEnabled(UI.zoneReady and not UI.loading)
        if entry then
            row.area = entry.id
            local summary = zones[entry.id]
            local percent = knownPercent(summary)
            local complete = percent == 100
            row.name:SetText(complete and ("|cff73cf73" .. entry.name .. "|r") or entry.name)
            row.percent:SetText(percent and (math.floor(percent) .. "%") or "—")
            local portrait = entry.portrait
            row.boss = portrait and portrait.name
            local hasPortrait = setPortrait(row.portrait, portrait and portrait.display)
            row.portrait:SetShown(hasPortrait)
            row.icon:SetShown(not hasPortrait)
            Skin.SetIcon(row.icon, complete and "done" or "dungeon")
            row.bar:SetShown(percent ~= nil)
            row.bar:SetValue(percent and percent / 100 or 0)
            Skin.Progress(row.bar, complete)
            row.quests:SetText(summary and (summary.total == 0 and L("progress.no_main")
                or L("progress.count", summary.done, summary.total)) or "")
        end
    end
    UI.dungeonPrev:SetEnabled(UI.dungeonPage > 1)
    UI.dungeonNext:SetEnabled(UI.dungeonPage < pages)
    UI.dungeonPages:SetText(string.format(L("pagination.range"), #list > 0 and first + 1 or 0,
        math.min(first + DUNGEON_ROWS, #list), #list))
    UI.dungeonEmpty:SetShown(#list == 0)
    UI.dungeonSearchHint:SetShown(UI.dungeonSearch:GetText() == "")
    local current = adapter.CurrentDungeon()
    UI.dungeonHeading:SetShown(not current)
    UI.dungeonProgress:SetShown(not current)
    UI.dungeonStep:SetShown(current ~= nil)
    UI.dungeonCurrent:SetShown(current ~= nil)
    UI.dungeonCurrent.area = current
    if current then UI.dungeonCurrent:SetText(adapter.ZoneName(current) .. "  ›") end
end

function UI.RenderOverview()
    if not UI.overviewRows then return end
    local hideCompleted = KronikaAzerothPreferences.hideCompletedOverview == true
    UI.overviewHideCompleted:SetChecked(hideCompleted)
    local list = UI.OverviewList()
    local pages = math.max(1, math.ceil(#list / OVERVIEW_ROWS))
    UI.overviewPage = math.max(1, math.min(UI.overviewPage or 1, pages))
    UI.overviewPages:SetText(string.format(L("pagination.range"), #list > 0 and (UI.overviewPage - 1) * OVERVIEW_ROWS + 1 or 0,
        math.min(UI.overviewPage * OVERVIEW_ROWS, #list), #list))
    UI.overviewPrev:SetEnabled(UI.overviewPage > 1); UI.overviewNext:SetEnabled(UI.overviewPage < pages)
    for i, b in ipairs(UI.overviewTabs) do
        b:SetEnabled(not UI.loading and overviewGroups[i][1] ~= (UI.overviewGroup or "world"))
        b.selected:SetShown(overviewGroups[i][1] == (UI.overviewGroup or "world"))
    end
    for i, row in ipairs(UI.overviewRows) do
        local s = list[(UI.overviewPage - 1) * OVERVIEW_ROWS + i]
        row.summary = s; row:SetShown(s ~= nil)
        if s then
            local p = knownPercent(s)
            Skin.SetIcon(row.icon, p == 100 and "done" or UI.overviewGroup == "dungeons" and "dungeon" or "zone")
            row.name:SetText((p == 100 and "|cff73cf73" or "|cfffff2ad") .. s.zoneName .. "|r")
            row.percent:SetText(p and (math.floor(p) .. "%") or "—")
            row.bar:SetValue(p and p / 100 or 0)
            Skin.Progress(row.bar, p == 100)
            row.count:SetText(s.unknown > 0 and (s.done .. "/" .. s.total .. L("progress.incomplete_suffix"))
                or s.total == 0 and L("progress.no_main")
                or string.format(L("progress.count"), s.done, s.total))
        end
    end
    UI.overviewEmpty:SetShown(#list == 0)
    UI.overviewEmpty:SetText(UI.loading and L("loading.data") or UI.overallMessage
        or not UI.overallSummary and (UI.overallLoading and L("loading.first_progress") or L("loading.waiting_sentence"))
        or UI.overviewQuery and UI.overviewQuery ~= "" and L("search.no_matches")
        or L(hideCompleted and "overview.empty_filtered" or "overview.empty"))
    UI.overviewFoot:SetText(UI.overviewGroup == "dungeons" and L("overview.dungeon_scope")
        or UI.overviewGroup == "other" and L("overview.other_scope")
        or L("overview.world_scope"))
end

local function skippedBreadcrumb(q)
    return q.status == "excluded" and q.reason == "BREADCRUMB_FOLLOWUP" and q.breadcrumb and q.breadcrumb > 0
end

local function questStatus(q, showProgress)
    if skippedBreadcrumb(q) then return L("quest.skipped"), q.status end
    if q.firstTurnIn and q.progressStatus == "done" and (q.status == "done" or showProgress) then
        return L("mode.done_once"), "done"
    end
    return L("status." .. q.status), q.status
end

local function questRow(parent, y)
    local row = CreateFrame("Button", nil, parent)
    row:SetSize(CONTENT_WIDTH, QUEST_ROW_HEIGHT); row:SetPoint("TOPLEFT", INSET, y)
    Skin.ListRow(row)
    row.icon = rowIcon(row, "quests", 22, 6)
    row.name = listLabel(row, 34, -1, CONTENT_WIDTH - 55)
    row.state = listLabel(row, 34, -17, CONTENT_WIDTH - 55, true)
    row.state:SetTextColor(.85, .79, .69)
    local chevron = label(row, "GameFontNormalSmall", CONTENT_WIDTH - 16, -6, 12)
    chevron:SetFont(Skin.FontPath(), 17, ""); chevron:SetText("›")
    row:SetScript("OnEnter", function(self)
        local q = self.quest
        if not q then return end
        local lines = {L("quest.id_prefix") .. q.id .. L("quest.min_level_tooltip") .. tostring(q.requiredLevel or "?"),
            (questStatus(q, not self.showZone and UI.filter == "done"))}
        local reason = KH.Locale.Reason(q.reason)
        if reason and q.status ~= "done" and q.status ~= "active" and q.status ~= "ready" then table.insert(lines, reason) end
        if not skippedBreadcrumb(q) then
            local start = KH.Adapter.QuestStart(q)
            if start[1] then table.insert(lines, L("quest.pickup_prefix") .. start[1]) end
        end
        table.insert(lines, L("quest.click_tooltip"))
        UI.ShowTooltip(self, q.name, lines)
    end)
    row:SetScript("OnLeave", UI.HideTooltip)
    row:SetScript("OnClick", function(self)
        if not self.quest then return end
        if IsShiftKeyDown() then
            local link = GetQuestLink and GetQuestLink(self.quest.id)
            if link and ChatEdit_InsertLink then ChatEdit_InsertLink(link) end
        else
            UI.HideTooltip()
            UI.globalSearch:ClearFocus()
            local source = UI.globalQuery and "quest.global_results" or viewLabel[KH.settings.view]
            UI.QuestDetails(self.quest, function() UI.questCard:Hide() end, source and L(source))
        end
    end)
    return row
end

local function renderQuestRow(row, q, showZone, showProgress)
    row.quest, row.showZone = q, showZone
    row:SetShown(q ~= nil)
    if not q then return end
    local level = q.level and q.level > 0 and q.level or "?"
    local statusText, status = questStatus(q, showProgress)
    Skin.SetIcon(row.icon, status == "excluded" and "blocked" or status)
    row.name:SetText("|cffffd17d[" .. level .. "]|r |cff" .. KH.Core.colors[status] .. q.name .. "|r")
    local group = q.group == "optional" and L("quest.breadcrumb_suffix") or q.group == "repeatable" and L("quest.repeatable_suffix") or ""
    local reason = status == "blocked" and (KH.Locale.Reason(q.reason) or statusText) or statusText
    local zone = showZone and KH.Adapter.QuestZone(q)
    if showZone == "search" and zone then
        row.state:SetText(zone .. " · " .. reason .. group .. " · #" .. q.id)
    else
        row.state:SetText(reason .. group .. (zone and " · " .. zone or "") .. " · #" .. q.id)
    end
end

local function remainingQuests(summary)
    local result = {}
    for _, q in ipairs(summary and summary.rows or {}) do
        if q.completed == false and q.status ~= "excluded" and q.reason ~= "BLACKLISTED"
            and (not q.tracksFirstTurnIn or q.firstTurnIn and not q.firstTurnInDone) then
            table.insert(result, q)
        end
    end
    table.sort(result, function(a, b)
        local al = a.level and a.level > 0 and a.level or math.huge
        local bl = b.level and b.level > 0 and b.level or math.huge
        if al ~= bl then return al < bl end
        if a.name ~= b.name then return a.name < b.name end
        return a.id < b.id
    end)
    return result
end

local function globalQuestMatches(summary, query)
    local lower = strlower or string.lower
    query = lower(query)
    local id = tonumber(query:match("^#?(%d+)$"))
    local exact, prefix, partial, zones = {}, {}, {}, {}
    for _, q in ipairs(summary and summary.rows or {}) do
        if q.status ~= "excluded" and q.reason ~= "BLACKLISTED" then
            local name = lower(q.name)
            local matches
            if id == q.id or not id and name == query then matches = exact
            elseif not id then
                local at = name:find(query, 1, true)
                if at then matches = at == 1 and prefix or partial
                else
                    local area = q.zoneOrSort or 0
                    if zones[area] == nil then zones[area] = lower(KH.Adapter.QuestZone(q) or "") end
                    if zones[area]:find(query, 1, true) then matches = partial end
                end
            end
            if matches then matches[#matches + 1] = q end
        end
    end
    for _, bucket in ipairs({prefix, partial}) do
        for _, q in ipairs(bucket) do exact[#exact + 1] = q end
    end
    return exact
end

function UI.CreateQuestList()
    local f = UI.questPanel
    UI.questOrder = label(f, "GameFontNormal", INSET, -123, 232)
    UI.questOrder:SetText(L("quest.character_scope"))
    UI.questFilter, UI.questPage = "all", 1
    UI.questTabs = {}
    for i, spec in ipairs(questFilters) do
        local b = button(f, L(spec[2]), INSET, -151, CONTENT_WIDTH, function()
            UI.questFilter, UI.questPage = spec[1], 1
            UI.RenderQuestList()
        end, "tab")
        selectionMarker(b); UI.questTabs[i] = b
    end
    fitTabRow(UI.questTabs, INSET, -151, CONTENT_WIDTH, 12)
    UI.questSearch = edit(f, INSET + 6, -183, CONTENT_WIDTH - 12, L("quest.search"), function(text)
        UI.questQuery, UI.questPage = text, 1; UI.RenderQuestList()
    end)
    UI.questRows = {}
    for i = 1, GLOBAL_QUEST_ROWS do UI.questRows[i] = questRow(f, -GLOBAL_QUEST_TOP - (i - 1) * QUEST_ROW_STEP) end
    UI.questEmpty = label(f, "GameFontHighlight", INSET + 6, -230, CONTENT_WIDTH - 12)
    UI.questPrev, UI.questNext, UI.questPages = mainPager(f, PAGER_TOP, function()
        local page = UI.globalQuery and "globalSearchPage" or "questPage"
        UI[page] = UI[page] - 1
        UI.RenderQuestList()
    end, function()
        local page = UI.globalQuery and "globalSearchPage" or "questPage"
        UI[page] = UI[page] + 1
        UI.RenderQuestList()
    end)
    UI.questFoot = label(f, "GameFontDisableSmall", 64, -FOOT_TOP, 332)
    UI.questFoot:SetText(L("quest.availability_source"))
end

function UI.RenderQuestList()
    local global = UI.globalQuery ~= nil
    if not UI.questRows or (not global and KH.settings.view ~= "quests") then return end
    local summary = UI.overallSummary
    local rows, query, filter = {}, string.lower(UI.questQuery or ""), UI.questFilter
    if global then
        query = UI.globalQuery
        rows = globalQuestMatches(summary, query)
    else
        if UI.questListSource ~= summary or not UI.questList then
            UI.questListSource, UI.questList = summary, remainingQuests(summary)
        end
        for _, q in ipairs(UI.questList) do
            if (filter == "all" or q.status == filter or (filter == "now" and actionableStatuses[q.status]))
                and (query == "" or string.find(string.lower(q.name), query, 1, true)
                    or string.find(tostring(q.id), query, 1, true)
                    or string.find(string.lower(KH.Adapter.QuestZone(q) or ""), query, 1, true)) then
                table.insert(rows, q)
            end
        end
    end
    local page = global and "globalSearchPage" or "questPage"
    local pages = math.max(1, math.ceil(#rows / GLOBAL_QUEST_ROWS))
    UI[page] = math.max(1, math.min(UI[page], pages))
    local offset = (UI[page] - 1) * GLOBAL_QUEST_ROWS
    UI.questPages:SetText(string.format(L("pagination.range"), #rows > 0 and offset + 1 or 0,
        math.min(offset + GLOBAL_QUEST_ROWS, #rows), #rows))
    UI.questPrev:SetEnabled(UI[page] > 1); UI.questNext:SetEnabled(UI[page] < pages)
    UI.questOrder:SetText(L(global and "quest.global_results" or "quest.character_scope"))
    UI.questSearch:SetShown(not global)
    for i, b in ipairs(UI.questTabs) do
        local selected = questFilters[i][1] == UI.questFilter
        b:SetShown(not global)
        b:SetEnabled(summary ~= nil and not selected); b.selected:SetShown(selected)
    end
    for i, row in ipairs(UI.questRows) do
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", INSET, -(global and 158 or GLOBAL_QUEST_TOP) - (i - 1) * QUEST_ROW_STEP)
        renderQuestRow(row, rows[offset + i], global and "search" or true)
    end
    UI.questEmpty:SetShown(#rows == 0)
    UI.questEmpty:SetText(UI.loading and L("loading.data") or UI.overallMessage
        or not summary and (UI.overallLoading and L("loading.first_quests") or L("loading.waiting_sentence"))
        or query ~= "" and L("search.no_matches")
        or filter == "now" and L("quest.none_actionable")
        or filter == "available" and L("quest.none_available")
        or filter == "ready" and L("quest.none_ready")
        or (summary and summary.unknown > 0) and L("quest.none_confirmed")
        or L("quest.none_remaining"))
end

local function savePosition(frame)
    local point, _, relativePoint, x, y = frame:GetPoint()
    KH.settings.position = {point = point, relativePoint = relativePoint, x = x, y = y}
end

function UI.SetScale(scale)
    scale = math.max(UI.MIN_SCALE, math.min(UI.MAX_SCALE, scale))
    KH.settings.scale = scale
    UI.frame:SetScale(scale)
    UI.RefreshSettings()
end

local function createScaleGrip(frame)
    local grip = CreateFrame("Button", nil, frame)
    grip:SetSize(24, 24)
    grip:SetPoint("BOTTOMRIGHT", -5, 5)
    grip:EnableMouse(true)
    local texture = grip:CreateTexture(nil, "ARTWORK")
    texture:SetTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
    texture:SetVertexColor(.75, .54, .29)
    texture:SetAllPoints()
    grip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
    grip:SetScript("OnEnter", function(self) UI.ShowTooltip(self, L("panel.resize"), {}) end)
    grip:SetScript("OnLeave", UI.HideTooltip)

    local resizing
    local function stop()
        if not resizing then return end
        resizing = false
        grip:SetScript("OnUpdate", nil)
        savePosition(frame)
        UI.RefreshSettings()
    end

    grip:SetScript("OnMouseDown", function(_, button)
        if button ~= "LeftButton" then return end
        local left, top = frame:GetLeft(), frame:GetTop()
        if not left or not top then return end
        UI.HideTooltip()
        local startScale = KH.settings.scale
        local cursorX, cursorY = GetCursorPosition()
        local width, height = frame:GetWidth(), frame:GetHeight()
        -- Work in UIParent units to hold the top-left corner in place as scale changes.
        left, top = left * startScale, top * startScale
        local maxScale = math.max(startScale, math.min(UI.MAX_SCALE, top / height,
            (UIParent:GetWidth() - left) / width))
        local diagonal = UIParent:GetEffectiveScale() * (width * width + height * height)
        resizing = true
        grip:SetScript("OnUpdate", function()
            if not IsMouseButtonDown("LeftButton") then stop(); return end
            local x, y = GetCursorPosition()
            local change = ((x - cursorX) * width - (y - cursorY) * height) / diagonal
            local scale = math.max(UI.MIN_SCALE, math.min(maxScale, startScale + change))
            if scale == KH.settings.scale then return end
            KH.settings.scale = scale
            frame:SetScale(scale)
            frame:ClearAllPoints()
            frame:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", left / scale, top / scale)
        end)
    end)
    grip:SetScript("OnMouseUp", function(_, button)
        if button == "LeftButton" then stop() end
    end)
    grip:SetScript("OnHide", stop)
    return grip
end

local function compactMeter(parent, top)
    local bar = Skin.ChronicleMeter(parent, INSET, top - 1, CONTENT_WIDTH, 16)
    Skin.SetMeterProgress(bar, nil)
    local caption = bar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    applyAddonFont(caption)
    caption:SetPoint("CENTER")
    caption:SetShadowColor(0, 0, 0, 1)
    caption:SetShadowOffset(1, -1)
    return bar, caption
end

function UI.Create()
    if UI.frame then return UI.frame end
    UI.loading, UI.zoneReady = true, false
    UI.loadingMessage = L("loading.questie")
    local f = Skin.Frame("ForeverCompletionistFrame", UIParent, 70 + HEADER_EXTRA)
    UI.frame = f
    f:SetSize(WIDTH, COMPACT_HEIGHT); f:SetFrameStrata("MEDIUM"); f:SetClampedToScreen(true)
    f:SetMovable(true); f:EnableMouse(true)
    Skin.JournalFrame(f, true)
    UI.playerPortrait = Skin.PlayerPortrait(f, INSET, -15, 42)
    local titleLeft = INSET + 53
    f.TitleText:ClearAllPoints()
    f.TitleText:SetPoint("TOPLEFT", titleLeft, -14)
    f.TitleText:SetPoint("TOPRIGHT", HEADER_REPORT_X - WIDTH - 9, -14)
    f.TitleText:SetFont(Skin.FontPath(), 19, "")
    f.TitleText:SetHeight(0)
    f.TitleText:SetText(KH.displayName)
    UI.character = label(f, "GameFontDisableSmall", titleLeft, -41, WIDTH - titleLeft - 49)
    UI.character:SetWordWrap(false); UI.character:SetHeight(14)
    UI.character:SetText(playerName())
    f:SetScale(KH.settings.scale)
    local p = KH.settings.position
    if p then f:SetPoint(p.point, UIParent, p.relativePoint, p.x, p.y)
    else f:SetPoint("CENTER", UIParent, "CENTER", 370, 120) end
    f.CloseButton:SetScript("OnClick", function() KH.settings.visible = false; f:Hide() end)

    -- Only the title bar drags. Rows remain usable while the panel is pinned.
    local drag = CreateFrame("Frame", nil, f)
    drag:SetPoint("TOPLEFT", 10, -8); drag:SetPoint("TOPRIGHT", -147, -8); drag:SetHeight(-HEADER_ACTION_Y - 8)
    drag:EnableMouse(true); drag:RegisterForDrag("LeftButton")
    drag:SetScript("OnDragStart", function() if not KH.settings.locked then f:StartMoving() end end)
    drag:SetScript("OnDragStop", function()
        f:StopMovingOrSizing()
        savePosition(f)
    end)
    local function searchQuests(query)
        query = query:match("^%s*(.-)%s*$")
        UI.globalQuery, UI.globalSearchPage = query ~= "" and query or nil, 1
        UI.globalSearchHint:SetShown(query == "")
        UI.clearGlobalSearch:SetShown(query ~= "")
        UI.Layout()
        UI.RenderQuestList()
    end
    UI.globalSearch = edit(f, INSET, HEADER_SEARCH_Y, CONTENT_WIDTH, L("quest.global_search"), searchQuests)
    UI.globalSearch:SetTextInsets(24, 23, 0, 0)
    rowIcon(UI.globalSearch, "search", 14, 6)
    UI.globalSearchHint = label(UI.globalSearch, "GameFontDisableSmall", 0, 0, CONTENT_WIDTH - 48)
    UI.globalSearchHint:ClearAllPoints()
    UI.globalSearchHint:SetPoint("CENTER")
    UI.globalSearchHint:SetJustifyH("CENTER")
    UI.globalSearchHint:SetJustifyV("MIDDLE")
    UI.globalSearchHint:SetWordWrap(false)
    UI.globalSearchHint:SetText(L("quest.global_search"))
    local function clearSearch()
        UI.globalSearch:SetText("")
        UI.globalSearch:ClearFocus()
        searchQuests("")
    end
    UI.globalSearch:SetScript("OnEscapePressed", clearSearch)
    UI.clearGlobalSearch = button(UI.globalSearch, "×", CONTENT_WIDTH - 23, 0, 22, clearSearch, "quiet")
    UI.clearGlobalSearch:SetHeight(22)
    UI.clearGlobalSearch:Hide()
    UI.currentZone = button(f, L("zone.current"), INSET, HEADER_ACTION_Y, HEADER_ZONE_WIDTH,
        function() UI.OpenCurrentZone() end, "standard", 12)
    UI.currentZone:SetHeight(HEADER_ACTION_HEIGHT)
    buttonIcon(UI.currentZone, "pin")
    UI.currentZone:SetScript("OnEnter", function(self)
        UI.ShowTooltip(self, L("zone.current"), {UI.currentZoneName or L("zone.open_current")})
    end)
    UI.currentZone:SetScript("OnLeave", UI.HideTooltip)
    local launch = button(f, L("chronicle.open"), INSET + HEADER_ZONE_WIDTH + 8, HEADER_ACTION_Y,
        CONTENT_WIDTH - HEADER_ZONE_WIDTH - 8, function() UI.HideTooltip(); UI.OpenChronicle() end, "primary", 13)
    UI.chronicleButton = launch
    launch:SetHeight(HEADER_ACTION_HEIGHT)
    launch.icon = rowIcon(launch, "books", 20, 9)
    Skin.SetIcon(launch.icon, "books", true)
    launch.caption:ClearAllPoints()
    launch.caption:SetPoint("LEFT", 32, 0)
    launch.caption:SetWidth(launch:GetWidth() - 57)
    launch.arrow = Skin.RightArrow(launch, 10)
    launch.new = Skin.Selected(launch)
    launch.new:SetWidth(launch:GetWidth() - 4)
    UI.chronicleButton.new:SetShown((KH.Chronicle.HasNewAchievements() or KH.Chronicle.HasNewStatistics()))
    UI.chronicleButton:SetScript("OnEnter", function(self)
        local lines = {L("chronicle.nav.summary")}
        if (KH.Chronicle.HasNewAchievements() or KH.Chronicle.HasNewStatistics()) then
            lines[1] = L("chronicle.nav.new") .. "  ·  " .. L(KH.Chronicle.HasNewAchievements() and "aw.tip" or "chronicle.nav.tip")
        end
        UI.ShowTooltip(self, L("chronicle.open"), lines)
    end)
    UI.chronicleButton:SetScript("OnLeave", UI.HideTooltip)
    UI.bugReport = button(f, "", HEADER_REPORT_X, -17, 23,
        function() UI.OpenBugReport() end, "quiet")
    rowIcon(UI.bugReport, "report", 17, 3)
    UI.bugReport:SetHeight(24)
    UI.bugReport:SetScript("OnEnter", function(self) UI.ShowTooltip(self, L("report.quest_title"), {}) end)
    UI.bugReport:SetScript("OnLeave", UI.HideTooltip)
    UI.settingsButton = button(f, "", HEADER_SETTINGS_X, -17, 24,
        function() UI.ToggleSettings() end, "quiet")
    UI.settingsButton:SetHeight(24)
    local cog = UI.settingsButton:CreateTexture(nil, "ARTWORK")
    cog:SetSize(18, 18)
    cog:SetPoint("CENTER")
    cog:SetTexture("Interface\\Buttons\\UI-OptionsButton")
    UI.settingsButton:SetScript("OnEnter", function(self) UI.ShowTooltip(self, L("settings.title"), {}) end)
    UI.settingsButton:SetScript("OnLeave", UI.HideTooltip)
    f:SetScript("OnHide", function()
        if UI.collectionMenu then UI.collectionMenu:Hide() end
        if UI.settingsPanel then UI.settingsPanel:Hide() end
        if UI.completionMode then UI.completionMode:Hide() end
    end)

    local body = CreateFrame("Frame", nil, f)
    body:SetPoint("TOPLEFT", 0, -HEADER_EXTRA); body:SetPoint("BOTTOMRIGHT", 0, 0)
    UI.viewTabs = {}
    for i, spec in ipairs(views) do
        local b = button(body, L(spec[2]), INSET, -80, CONTENT_WIDTH,
            function() UI.ShowView(spec[1]) end, "tab", 13)
        buttonIcon(b, spec[3] or spec[1], true)
        selectionMarker(b); UI.viewTabs[i] = b
    end
    fitTabRow(UI.viewTabs, INSET - 12, -80, CONTENT_WIDTH + 24, 19)
    UI.CreateCollectionMenu(body)
    UI.zonePanel = CreateFrame("Frame", nil, body); UI.zonePanel:SetAllPoints()
    UI.overallPanel = CreateFrame("Frame", nil, body); UI.overallPanel:SetAllPoints()
    UI.questPanel = CreateFrame("Frame", nil, body); UI.questPanel:SetAllPoints()
    UI.bookPanel = CreateFrame("Frame", nil, body); UI.bookPanel:SetAllPoints()
    createInstances(body)
    local z, o = UI.zonePanel, UI.overallPanel
    UI.zoneHeading = label(z, "GameFontNormal", INSET, -121, 68)
    UI.zoneHeading:SetText(L("zone.label"))
    UI.zone = button(z, L("loading.data"), INSET + 76, -114, CONTENT_WIDTH - 76,
        function() UI.OpenZones() end, "strip", 12)
    UI.zone.caption:ClearAllPoints()
    UI.zone.caption:SetPoint("TOPLEFT", 24, 0)
    UI.zone.caption:SetPoint("BOTTOMRIGHT", -24, 0)
    UI.zone.arrow = Skin.DownArrow(UI.zone)
    UI.zone.arrow:SetPoint("RIGHT", -14, 0)
    UI.zone:SetEnabled(false)
    UI.zone.arrow:Hide()
    UI.bar, UI.progress = compactMeter(z, -148)
    UI.bar:EnableMouse(true)
    UI.bar:SetScript("OnEnter", function(self)
        UI.ShowTooltip(self, L("progress.zone_tooltip"), {
            L(KronikaAzerothPreferences.ultraCompletionist and "mode.formula" or "progress.zone_formula"),
            L(KronikaAzerothPreferences.ultraCompletionist and "mode.excluded" or "progress.excluded"),
            L("progress.blocked"),
            L("progress.turnin"),
            L("progress.scope"),
            L(KronikaAzerothPreferences.ultraCompletionist and "mode.confirmation" or "progress.confirmation"),
        })
    end)
    UI.bar:SetScript("OnLeave", UI.HideTooltip)
    UI.zoneStats = counters(z, -174)
    UI.extras = label(z, "GameFontDisableSmall", INSET, -212, CONTENT_WIDTH - 105)
    UI.completion = button(z, L("completion.button"), INSET + CONTENT_WIDTH - 99, -206, 99,
        function() UI.OpenZoneChecklist(UI.summary) end, "primary")
    UI.overallHeading = label(o, "GameFontNormal", INSET, -121, COLUMN_WIDTH)
    UI.overallHeading:SetText(L("overview.heading"))
    UI.overallScope = label(o, "GameFontDisableSmall", INSET + COLUMN_WIDTH + 24, -121, COLUMN_WIDTH)
    UI.overallScope:SetText(L("overview.all_database"))
    UI.overallBar, UI.overallProgress = compactMeter(o, -148)
    UI.overallBar:EnableMouse(true)
    UI.overallBar:SetScript("OnEnter", function(self)
        UI.ShowTooltip(self, L("overview.tooltip"), {
            L("overview.scope"),
            L("overview.unique"),
            L("overview.excluded"),
            L("overview.turnin"),
            L("overview.caveat"),
            L("overview.scan"),
        })
    end)
    UI.overallBar:SetScript("OnLeave", UI.HideTooltip)
    UI.overallStats = counters(o, -174)
    UI.overallExtras = label(o, "GameFontDisableSmall", INSET, -212, CONTENT_WIDTH)
    UI.CreateOverviewList()
    UI.CreateQuestList()
    UI.CreateBookList()
    UI.CreateCollectionLists(body)
    UI.RenderOverall()
    UI.expand = button(z, L("quest.show_list"), INSET, -246, 70, function()
        KH.settings.expanded = not KH.settings.expanded; UI.Layout(); UI.Render()
    end)
    UI.lock = button(body, L("panel.pin"), INSET + 95, -246, 72, function()
        KH.settings.locked = not KH.settings.locked; UI.Layout()
    end)
    UI.refresh = button(body, L("panel.refresh"), INSET + 172, -246, 72, function() KH.Refresh(true) end)
    UI.guide = button(z, L("guide.button"), INSET + 225, -246, 104, function() UI.OpenGuide() end)
    UI.report = button(z, L("report.button"), INSET + 334, -246, 54, function() UI.Report() end)

    UI.details = CreateFrame("Frame", nil, z)
    UI.details:SetPoint("TOPLEFT", 0, -ZONE_DETAILS_TOP); UI.details:SetPoint("BOTTOMRIGHT", 0, 0)
    Skin.Divider(UI.details, INSET, 7, CONTENT_WIDTH)
    UI.listHeading = label(UI.details, "GameFontNormal", INSET, -1, CONTENT_WIDTH)
    UI.listHeading:SetWordWrap(false); UI.listHeading:SetHeight(14)
    UI.tabs = {}
    for i, spec in ipairs(filters) do
        UI.tabs[i] = button(UI.details, L(spec[2]), INSET, -22, CONTENT_WIDTH, function()
            UI.filter = spec[1]; UI.page = 1; UI.Render()
        end, "tab", 11)
        selectionMarker(UI.tabs[i])
    end
    fitTabRow(UI.tabs, INSET, -22, CONTENT_WIDTH, 12)
    UI.search = edit(UI.details, INSET + 6, -52, CONTENT_WIDTH - 12, L("zone.search_quest"), function(text)
        UI.searchText = text; UI.page = 1; UI.Render()
    end)
    UI.rows = {}
    for i = 1, ZONE_QUEST_ROWS do UI.rows[i] = questRow(UI.details, -ZONE_QUEST_TOP - (i - 1) * QUEST_ROW_STEP) end
    UI.empty = label(UI.details, "GameFontHighlight", INSET + 6, -123, CONTENT_WIDTH - 12)
    UI.prev, UI.next, UI.pages = mainPager(UI.details, PAGER_TOP - ZONE_DETAILS_TOP, function()
        UI.page = math.max(1, (UI.page or 1) - 1); UI.Render()
    end, function()
        UI.page = (UI.page or 1) + 1; UI.Render()
    end)
    UI.foot = label(UI.details, "GameFontDisableSmall", 64, ZONE_DETAILS_TOP - FOOT_TOP, 332)
    UI.foot:SetWordWrap(false); UI.foot:SetHeight(14)
    UI.foot:SetText(L("progress.sources"))
    UI.scaleGrip = createScaleGrip(f)
    UI.filter, UI.page = "remaining", 1
    UI.Layout()
    UI.Render()
    UI.RenderBookList(); UI.RenderCollections()
    if KH.settings.visible then f:Show() else f:Hide() end
    return f
end

function UI.Layout()
    if not UI.frame then return end
    local expanded = KH.settings.expanded and not UI.loading
    local view = UI.globalQuery and "search" or KH.settings.view
    local zone, overall, quests = view == "zone", view == "overall", view == "quests" or view == "search"
    local books = view == "books"
    local browsingCollection = collectionView[view] == true
    if browsingCollection then
        KH.settings.lastCollectionView = view
        UI.collectionNav.title:SetText(L(viewLabel[view]))
        UI.collectionNav.icon:SetTexture(Skin.CollectionIcon(view))
    else
        UI.collectionMenu:Hide()
    end
    UI.collectionNav:SetShown(browsingCollection)
    UI.frame:SetHeight((KH.settings.expanded or UI.globalQuery) and FULL_HEIGHT or COMPACT_HEIGHT)
    UI.zonePanel:SetShown(zone); UI.overallPanel:SetShown(overall); UI.questPanel:SetShown(quests)
    UI.bookPanel:SetShown(books)
    local instances = view == "dungeons" or view == "raids"
    UI.instancePanel:SetShown(instances)
    UI.dungeonPanel:SetShown(view == "dungeons")
    UI.raidPanel:SetShown(view == "raids")
    for i, b in ipairs(UI.instanceTabs) do
        local selected = instanceViews[i][1] == view
        b:SetEnabled(not selected)
        b.selected:SetShown(selected)
        Skin.SetIcon(b.icon, instanceViews[i][3], selected)
    end
    for key, collection in pairs(UI.collections) do collection.panel:SetShown(key == view) end
    local showActions = not browsingCollection and not UI.globalQuery and not instances
    UI.lock:SetShown(showActions); UI.refresh:SetShown(showActions)
    UI.details:SetShown(expanded and zone)
    for i, b in ipairs(UI.viewTabs) do
        local key, icon = views[i][1], views[i][3]
        local selected = key == view or key == "collections" and browsingCollection or key == "dungeons" and instances
        b:SetEnabled(not selected); b.selected:SetShown(selected)
        Skin.SetIcon(b.icon, icon or key, selected)
    end
    UI.lock:ClearAllPoints(); UI.refresh:ClearAllPoints()
    UI.lock:SetPoint("TOPLEFT", INSET + (quests and 239 or overall and 0 or 72), quests and -116 or -246)
    UI.refresh:SetPoint("TOPLEFT", INSET + (quests and 316 or overall and 77 or 149), quests and -116 or -246)
    UI.guide:SetEnabled(UI.summary ~= nil)
    UI.guide:SetText(L(UI.summary and KH.Adapter.IsDungeon(UI.summary.zoneID) and "guide.dungeon_button" or "guide.zone_story_button"))
    UI.completion:SetEnabled(UI.summary ~= nil)
    UI.expand:SetText(expanded and L("quest.collapse_list") or L("quest.show_list"))
    UI.lock:SetText(KH.settings.locked and L("panel.unpin") or L("panel.pin"))
end

local function currentPage(host)
    local journal = host.stories
    if journal and journal.questPane and journal.questPane:IsVisible() then return journal.questPane.page end
    return host.page
end

function UI.ChronicleVisible()
    return UI.chronicle ~= nil and UI.chronicle:IsShown()
end

function UI.HasVisibleWindow()
    return (UI.frame and UI.frame:IsShown()) or UI.ChronicleVisible()
        or (UI.questCard and UI.questCard:IsShown() and UI.questCard.refreshQuestStep ~= nil)
end

function UI.ShowCompact(view)
    KH.settings.visible = true
    UI.frame:Show()
    if view then UI.ShowView(view) end
end

function UI.RenderChronicle(snapshot)
    if not UI.ChronicleVisible() then return end
    local zoneID, zone = UI.currentZoneID, UI.summary
    if not zone or zone.zoneID ~= zoneID then
        zone = nil
        for _, candidate in ipairs(UI.overallSummary and UI.overallSummary.zones or {}) do
            if candidate.zoneID == zoneID then zone = candidate; break end
        end
    end
    KH.Chronicle.Refresh(UI.chronicle, playerName(), zoneID, UI.currentZoneName, zone,
        UI.overallSummary, snapshot)
end

-- A scroll child and its rows live several levels above the card backdrop.
-- Keep a single foreground dialog, including its backdrop, above the entire card.
local function closeDialogs(except)
    if UI.picker and UI.picker ~= except then UI.picker:Hide() end
    if UI.textWindow and UI.textWindow ~= except then UI.textWindow:Hide() end
    if UI.settingsPanel and UI.settingsPanel ~= except then UI.settingsPanel:Hide() end
    if UI.news and UI.news ~= except then UI.news:Hide() end
    if UI.completionMode and UI.completionMode ~= except then UI.completionMode:Hide() end
end

function UI.ShowDialog(frame)
    closeDialogs(frame)
    UI.HideTooltip()
    frame:EnableMouse(true)
    frame:SetFrameStrata("FULLSCREEN_DIALOG")
    -- Books can already be above the world map in FULLSCREEN_DIALOG.
    local card = UI.questCard
    if card and card:IsShown() and card:GetFrameStrata() == frame:GetFrameStrata() then
        frame:SetFrameLevel(card:GetFrameLevel() + 16)
    end
    frame:Show()
end

function UI.OpenChronicle()
    if UI.ChronicleVisible() then return end
    UI.collectionMenu:Hide()
    if not UI.chronicle then UI.chronicle = KH.Chronicle.Create(label, button, rowIcon, edit) end
    if UI.questCard then UI.questCard:Hide() end
    closeDialogs()
    UI.globalSearch:ClearFocus()
    UI.chronicle:Show()
    KH.Chronicle.ShowDashboard(UI.chronicle)
    UI.RenderChronicle()
    KH.Chronicle.RefreshCollections(UI.chronicle)
    KH.Refresh()
end

function UI.RenderOverall(snapshot)
    if not UI.overallBar then return end
    UI.RenderChronicle(snapshot)
    local s = UI.overallSummary
    UI.RenderOverview()
    UI.RenderQuestList()
    UI.RenderDungeons()
    UI.RenderCompactRaids(snapshot)
    renderCounters(UI.overallStats, s)
    local percent = knownPercent(s)
    Skin.SetMeterProgress(UI.overallBar, percent, Skin.NextMilestone(percent))
    if UI.loading and not s then
        UI.overallProgress:SetText(L("loading.data"))
        UI.overallExtras:SetText(UI.loadingMessage)
        return
    elseif UI.overallLoading and not s then UI.overallProgress:SetText(L("loading.calculating"))
    elseif UI.overallMessage then UI.overallProgress:SetText(UI.overallMessage)
    elseif s and s.unknown > 0 then
        UI.overallProgress:SetText(string.format(L("progress.unverified"), s.done, s.total))
    elseif s and s.percent then
        UI.overallProgress:SetText(string.format(L("progress.percent"), s.done, s.total, math.floor(s.percent)))
    else UI.overallProgress:SetText(s and L("progress.no_database_quests") or L("loading.waiting")) end
    UI.overallExtras:SetText(UI.overallLoading and not s and L("loading.refresh_character")
        or UI.overallMessage or (s and extraCounts(s) or L("loading.counters")))
end

function UI.SetOverallLoading()
    UI.overallLoading, UI.overallMessage = true, nil
    UI.RenderOverall()
end

function UI.UpdateOverall(summary, message)
    UI.overallSummary, UI.overallMessage, UI.overallLoading = summary, message, false
    if UI.picker and UI.picker:IsShown() then UI.RenderZones() end
    UI.RenderOverall()
end

function UI.SetLoading(message)
    UI.loading, UI.zoneReady = true, false
    UI.loadingMessage = message or L("loading.questie")
    UI.summary, UI.zoneError = nil, nil
    if UI.picker then UI.picker:Hide() end
    UI.Layout(); UI.Render(); UI.RenderOverall()
end

function UI.Error(message, allowZoneSelection, snapshot)
    if not UI.frame then return end
    UI.loading = false
    if allowZoneSelection ~= nil then UI.zoneReady = allowZoneSelection end
    UI.zoneError, UI.summary = message or L("loading.read_error"), nil
    UI.Layout(); UI.Render(); UI.RenderOverall(snapshot)
end

function UI.Update(summary, snapshot)
    UI.loading, UI.zoneReady = false, true
    UI.summary, UI.zoneError = summary, nil
    UI.Layout(); UI.Render(); UI.RenderOverall(snapshot)
    UI.RefreshDungeonRun(summary)
    UI.RefreshChecklist(summary)
    local function refreshStep(card)
        if card and card:IsShown() and card.refreshQuestStep then card.refreshQuestStep(snapshot) end
    end
    refreshStep(UI.questCard)
    if UI.ChronicleVisible() then refreshStep(currentPage(UI.chronicle)) end
    UI.RenderBookList()
end

function UI.Render()
    if not UI.frame then return end
    UI.character:SetText(playerName())
    local current = KH.Adapter.CurrentZone()
    UI.currentZoneID = current
    UI.currentZoneName = current and KH.Adapter.ZoneName(current) or GetRealZoneText and GetRealZoneText()
    UI.currentZone:SetText(UI.currentZoneName and UI.currentZoneName ~= "" and UI.currentZoneName or L("zone.current"))
    local s = UI.summary
    UI.zone:SetEnabled(UI.zoneReady and not UI.loading)
    UI.zone.arrow:SetShown(UI.zoneReady and not UI.loading)
    UI.expand:SetEnabled(not UI.loading)
    UI.report:SetEnabled(s ~= nil and not UI.loading)
    renderCounters(UI.zoneStats, s)
    UI.listHeading:SetText(s and L("zone.quest_prefix") .. s.zoneName or L("zone.quest_list"))
    if UI.loading then
        UI.zone:SetText(L("loading.data"))
        UI.progress:SetText(L("loading.data")); Skin.SetMeterProgress(UI.bar, nil)
        UI.extras:SetText(UI.loadingMessage)
    elseif s then
        UI.zone:SetText(s.zoneName .. (KH.settings.zoneID and "" or L("zone.current_suffix")))
        local progress = s.percent and string.format(L("progress.percent"), s.done, s.total, math.floor(s.percent))
            or L(#s.rows == 0 and "progress.no_character_quests" or "progress.no_main_database")
        UI.progress:SetText(progress)
        Skin.SetMeterProgress(UI.bar, s.percent)
        UI.extras:SetText(extraCounts(s))
    else
        UI.zone:SetText(UI.zoneReady and L("zone.choose") or L("loading.unavailable"))
        UI.progress:SetText(L("loading.no_data")); Skin.SetMeterProgress(UI.bar, nil)
        UI.extras:SetText(UI.zoneError or L("loading.waiting_zone"))
    end
    local rows = s and KH.Core.Filter(s, UI.filter, UI.searchText) or {}
    local pages = math.max(1, math.ceil(#rows / ZONE_QUEST_ROWS))
    UI.page = math.max(1, math.min(UI.page or 1, pages))
    local offset = (UI.page - 1) * ZONE_QUEST_ROWS
    UI.pages:SetText(string.format(L("pagination.range"), #rows > 0 and offset + 1 or 0,
        math.min(offset + ZONE_QUEST_ROWS, #rows), #rows))
    UI.prev:SetEnabled(UI.page > 1); UI.next:SetEnabled(UI.page < pages)
    for i, b in ipairs(UI.tabs) do
        b:SetEnabled(filters[i][1] ~= UI.filter)
        b.selected:SetShown(filters[i][1] == UI.filter)
    end
    for i, row in ipairs(UI.rows) do renderQuestRow(row, rows[offset + i], false, UI.filter == "done") end
    UI.empty:SetShown(#rows == 0)
    UI.empty:SetText(not s and (UI.loading and L("loading.data") or UI.zoneError or L("loading.waiting_sentence")) or UI.searchText and UI.searchText ~= "" and L("search.no_matches") or L("quest.empty_category"))
end

function UI.OpenZones()
    if not UI.zoneReady or UI.loading then return end
    local list, err = KH.Adapter.ZoneList(UI.overallSummary)
    if not list then UI.Error(err); return end
    if not UI.picker then
        local f = Skin.Frame("ForeverCompletionistZonePicker", UIParent)
        Skin.JournalFrame(f, true)
        UI.picker = f
        table.insert(UISpecialFrames, "ForeverCompletionistZonePicker")
        f:SetSize(380, 540); f:SetPoint("CENTER"); f:SetClampedToScreen(true)
        f.TitleText:SetText(L("zone.choose"))
        local width = f:GetWidth() - 2 * INSET
        f.follow = button(f, L("zone.follow_current"), INSET, -88, width, function()
            KH.settings.zoneID = nil; UI.page = 1; f:Hide(); UI.ShowView("zone"); KH.Refresh()
        end, "strip", 12)
        rowIcon(f.follow, "pin", 15, 12)
        f.search = edit(f, INSET, -123, width, L("zone.search"), function(text)
            f.query, f.page = text, 1
            UI.RenderZones()
        end)
        f:SetScript("OnHide", function() f.search:ClearFocus(); UI.HideTooltip() end)
        f.search:SetTextInsets(24, 8, 0, 0)
        rowIcon(f.search, "search", 14, 6)
        f.searchHint = listLabel(f.search, 24, -4, width - 32, true)
        f.searchHint:SetText(L("zone.search"))
        f.empty = label(f, "GameFontDisableSmall", INSET, -172, width)
        f.empty:SetJustifyH("CENTER")
        f.empty:SetText(L("search.no_matches"))
        f.rows = {}
        for i = 1, ROWS do
            local row = button(f, "", INSET, -155 - (i - 1) * 28, width, function(self)
                UI.HideTooltip()
                f:Hide()
                KH.settings.zoneID = self.zoneID; UI.page = 1; UI.ShowView("zone"); KH.Refresh()
            end, "strip", 12)
            row.icon = rowIcon(row, "zone", 15, 12)
            row.caption:ClearAllPoints()
            row.caption:SetPoint("LEFT", 34, 0)
            row.caption:SetWidth(width - 92)
            row.caption:SetJustifyH("LEFT")
            row.percent = listLabel(row, width - 54, -5, 40, true)
            row.percent:SetJustifyH("RIGHT")
            row:SetScript("OnEnter", function(self)
                if self.caption:GetUnboundedStringWidth() > self.caption:GetWidth() then
                    UI.ShowTooltip(self, self:GetText(), {})
                end
            end)
            row:SetScript("OnLeave", UI.HideTooltip)
            f.rows[i] = row
        end
        f.prev = button(f, "‹", INSET, -447, 35, function()
            f.page = math.max(1, f.page - 1); UI.RenderZones()
        end, "primary", 18)
        f.next = button(f, "›", INSET + width - 35, -447, 35, function()
            f.page = f.page + 1; UI.RenderZones()
        end, "primary", 18)
        f.count = label(f, "GameFontHighlightSmall", INSET + 40, -454, width - 80)
        f.count:SetJustifyH("CENTER")
        f.prep = button(f, L("prep.title"), INSET, -482, width, function()
            f:Hide()
            UI.OpenPreparation(nil, function() UI.questCard:Hide(); UI.OpenZones() end)
        end, "primary", 13)
        rowIcon(f.prep, "pin", 15, 12)
    end
    local f = UI.picker
    f.list = list
    f.page = f.page or 1
    UI.ShowDialog(f); UI.RenderZones()
end

function UI.RenderZones()
    local f, list, zones = UI.picker, {}, {}
    local query = (f.query or ""):lower()
    f.searchHint:SetShown(query == "")
    for _, z in ipairs(f.list or {}) do
        if query == "" or KH.Adapter.MatchesZone(z.id, z.name, query) then
            list[#list + 1] = z
        end
    end
    for _, summary in ipairs(UI.overallSummary and UI.overallSummary.zones or {}) do
        zones[summary.zoneID] = summary
    end
    local selected = KH.settings.zoneID or UI.currentZoneID
    local pages = math.max(1, math.ceil(#list / ROWS))
    f.page = math.min(f.page, pages)
    f.empty:SetShown(#list == 0)
    for i, b in ipairs(f.rows) do
        local z = list[(f.page - 1) * ROWS + i]
        b:SetShown(z ~= nil)
        if z then
            local summary = zones[z.id]
            local percent = knownPercent(summary)
            local dungeon = summary and summary.category == "dungeons" or not summary and KH.Adapter.IsDungeon(z.id)
            b.zoneID = z.id
            b:SetText(z.name)
            Skin.SetIcon(b.icon, z.id == selected and "pin" or dungeon and "dungeon" or "zone")
            b.percent:SetText(percent and (math.floor(percent) .. "%") or "")
        end
    end
    f.count:SetText(L("pagination.prefix") .. f.page .. " / " .. pages)
    f.prev:SetEnabled(f.page > 1); f.next:SetEnabled(f.page < pages)
end

function UI.TextWindow(title, text, issueURL)
    if not UI.textWindow then
        local f = Skin.Frame("ForeverCompletionistText", UIParent)
        Skin.JournalFrame(f, true)
        UI.textWindow = f
        table.insert(UISpecialFrames, "ForeverCompletionistText")
        f:SetSize(620, 530); f:SetPoint("CENTER"); f:SetClampedToScreen(true)
        local scroll = CreateFrame("ScrollFrame", nil, f, "UIPanelScrollFrameTemplate")
        local box = CreateFrame("EditBox", nil, scroll)
        box:SetMultiLine(true); box:SetFontObject(addonFontObject(GameFontHighlight)); box:SetWidth(510); box:SetAutoFocus(false)
        box:SetMaxLetters(0); box:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
        box:SetScript("OnTextChanged", function(self)
            local _, height = self:GetFont()
            self:SetHeight(math.max(330, self:GetNumLines() * ((height or 12) + 2) + 20))
            scroll:UpdateScrollChildRect()
        end)
        scroll:SetScrollChild(box); f.box = box; f.scroll = scroll
        f.issueHint = label(f, "GameFontHighlightSmall", INSET, -84, 548)
        f.issueHint:SetText(L("report.github_hint"))
        f.issueField = edit(f, INSET, -104, 548, L("report.github_url"), function() end)
        f:SetScript("OnHide", function()
            box:ClearFocus()
            f.issueField:ClearFocus()
            UI.HideTooltip()
        end)
        f.issueField:SetScript("OnEnter", function(self) UI.ShowTooltip(self, L("report.github_url"), {L("report.github_copy")}) end)
        f.issueField:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
        f.issueField:SetScript("OnTextChanged", function(self, user) if user then self:SetText(self.issueURL) end end)
        button(f, L("copy.select"), INSET, -452, 220, function() box:SetFocus(); box:HighlightText() end)
        button(f, L("panel.close"), 620 - INSET - 116, -452, 116, function() f:Hide() end)
    end
    local f = UI.textWindow
    f.issueHint:SetShown(issueURL ~= nil)
    f.issueField:SetShown(issueURL ~= nil)
    f.issueField:ClearFocus()
    f.issueField.issueURL = issueURL or ""
    f.issueField:SetText(f.issueField.issueURL)
    f.issueField:SetCursorPosition(0)
    f.scroll:ClearAllPoints()
    f.scroll:SetPoint("TOPLEFT", INSET, issueURL and -144 or -92)
    f.scroll:SetPoint("BOTTOMRIGHT", -INSET - 24, 90)
    f.TitleText:SetText(title); f.box:SetText(text); f.box:SetCursorPosition(0); f.scroll:SetVerticalScroll(0)
    f.box:ClearFocus(); UI.ShowDialog(f)
end

local function copyWindow(title, text, issueURL)
    UI.TextWindow(title, text, issueURL)
    UI.textWindow.box:SetFocus()
    UI.textWindow.box:HighlightText()
end

local function addonVersion(name)
    return C_AddOns and C_AddOns.GetAddOnMetadata and C_AddOns.GetAddOnMetadata(name, "Version") or "?"
end

local function reportContext()
    local faction = UnitFactionGroup and UnitFactionGroup("player")
    local class = UnitClass and select(2, UnitClass("player"))
    local level = UnitLevel and UnitLevel("player")
    local build = GetBuildInfo and select(2, GetBuildInfo())
    local mode = KronikaAzerothPreferences and KronikaAzerothPreferences.ultraCompletionist and "Ultra" or "Standard"
    return {
        string.format("%s %s | Questie %s | QuestieDB %s", KH.displayName, addonVersion(addonName), addonVersion("Questie"), addonVersion("QuestieDB")),
        string.format("WoW: Forever | Build: %s | Locale: %s | Mode: %s", build or "?", KH.Locale.Current(), mode),
        string.format("Faction: %s | Class: %s | Level: %s", faction or "?", class or "?", level or "?"),
    }
end

function UI.OpenBugReport()
    local lines = reportContext()
    lines[#lines + 1] = string.format("View: %s | Zone data available: %s",
        KH.settings.view, tostring(UI.summary ~= nil))
    copyWindow(L("report.addon_title"), table.concat(lines, "\n"), ADDON_ISSUE_URL)
end

local function openQuestReport(q)
    local lines = {
        string.format("%s (#%d)", q.name, q.id),
        string.format("Area: %s (%s)", KH.Adapter.QuestZone(q) or "?", q.zoneOrSort or "?"),
        string.format("Status: %s | Group: %s | Reason: %s", q.status, q.group or "?", q.reason or "UNKNOWN"),
        string.format("In quest log: %s | Ready: %s | WoW quest flag: %s",
            tostring(q.active), tostring(q.readyForTurnIn), tostring(q.completed)),
    }
    if q.firstTurnIn then lines[#lines + 1] = "First turn-in recorded: " .. tostring(q.firstTurnInDone) end
    for _, line in ipairs(reportContext()) do lines[#lines + 1] = line end
    copyWindow(L("report.quest_title"), table.concat(lines, "\n"), QUEST_ISSUE_URL)
end

local function createQuestCard(host, embedded)
    local f
    if host then
        f = CreateFrame("Frame", nil, host)
        if embedded then f:SetPoint("TOPLEFT", host, "TOPLEFT")
        else f:SetPoint("TOP", host.content, "TOP", 0, -106) end
        f.TitleText = label(f, "GameFontNormal", CARD_INSET, -13)
        f.TitleText:SetJustifyH("LEFT")
    else
        f = Skin.Frame("ForeverCompletionistQuestCard", UIParent)
        Skin.JournalFrame(f, true)
        table.insert(UISpecialFrames, "ForeverCompletionistQuestCard")
        f:SetMovable(true)
        local position = KH.settings.detailCardPosition
        if position then f:SetPoint(position.point, UIParent, position.relativePoint, position.x, position.y)
        else f:SetPoint("CENTER") end
        f:SetFrameStrata("DIALOG")
        f:SetClampedToScreen(true)
        f:EnableMouse(true)
    end
    local width = embedded and host:GetWidth() or CARD_WIDTH
    local height = embedded and host:GetHeight() or CARD_HEIGHT
    local inset = embedded and 15 or CARD_INSET
    f:SetSize(width, height)
    f.inset = inset
    f.pageWidth = width - 2 * inset - 22
    f.textWidth = f.pageWidth - 2 * CARD_PAGE_MARGIN
    f:SetScript("OnHide", function(self)
        local afterDismiss = self.afterDismiss
        self.travelRequest = nil
        self.afterDismiss = nil
        if afterDismiss then afterDismiss() end
    end)
    if not host then Skin.DraggableHeader(f, "detailCardPosition") end
    f.TitleText:ClearAllPoints()
    f.TitleText:SetPoint("TOPLEFT", inset, -13)
    f.TitleText:SetWidth(width - inset - 54)
    f.TitleText:SetWordWrap(true)
    f.TitleText:SetJustifyV("TOP")
    f.meta = label(f, "GameFontDisableSmall", 0, 0, width - 2 * inset)
    f.meta:SetFont(Skin.FontPath(), CARD_META_SIZE, "")
    f.meta:SetWordWrap(true)
    f.meta:SetJustifyV("TOP")

    local scroll = CreateFrame("ScrollFrame", nil, f, "UIPanelScrollFrameTemplate")
    if not embedded then Skin.Page(scroll) end
    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(f.pageWidth, 1)
    scroll:SetScrollChild(content)
    f.scroll, f.content, f.sections, f.actions = scroll, content, {}, {}
    f.feedback = label(f, "GameFontNormalSmall", inset, -height + 59, width - 2 * inset)
    f.feedback:SetWordWrap(false)
    f.footerRule = Skin.Divider(f, inset, -height + 39, width - 2 * inset)
    local footer = -height + 34
    local copy = button(f, L("copy.button"), 0, footer, 168, function()
        copyWindow(L("copy.title"), f.copyText)
    end, "standard")
    copy:ClearAllPoints()
    copy:SetPoint("BOTTOMRIGHT", -inset, 8)
    f.copy = copy
    f.back = button(f, L("panel.back"), inset, footer, embedded and 150 or 96,
        function() if f.previous then f.previous() end end, embedded and "standard" or "primary", embedded and 12 or nil)
    f.report = button(f, L("report.quest_title"), CARD_INSET, footer, 120, function()
        if f.quest then openQuestReport(f.quest) end
    end, "standard")
    -- Back and paging coexist when the list is opened from the zone checklist.
    -- Keep both controls anchored to the centre, independent of card width.
    f.pageBefore = button(f, "‹", 0, footer, 44,
        function() if f.paging then f.paging(-1) end end, "primary", 22)
    f.pageAfter = button(f, "›", 0, footer, 44,
        function() if f.paging then f.paging(1) end end, "primary", 22)
    f.pageNumber = label(f, "GameFontHighlightSmall", 0, footer, 72)
    f.pageNumber:SetHeight(26)
    f.pageNumber:SetJustifyH("CENTER")
    f.pageNumber:SetJustifyV("MIDDLE")
    f.pageNumber:SetWordWrap(false)
    for i, control in ipairs({f.pageBefore, f.pageNumber, f.pageAfter}) do
        control:ClearAllPoints()
        control:SetPoint("BOTTOM", f, "BOTTOM", (i - 2) * 62, 8)
    end
    return f
end

local function sizeCollectionModel(model)
    -- Keep a near-square view, like the in-game collection, within our wider card.
    local height = COLLECTION_PREVIEW_HEIGHT - 28
    model:SetSize(height * 1.2, height)
    model:SetPoint("TOP", 0, -4)
end

local function createCollectionPreview(parent, width)
    local preview = CreateFrame("Frame", nil, parent)
    preview:SetSize(width, COLLECTION_PREVIEW_HEIGHT)
    preview:SetPoint("TOPLEFT", CARD_PAGE_MARGIN, -15)
    Skin.Field(preview)
    preview.icon = preview:CreateTexture(nil, "ARTWORK")
    preview.icon:SetSize(64, 64)
    preview.icon:SetPoint("CENTER", 0, 5)
    preview.hint = label(preview, "GameFontDisableSmall", 0, 0)
    preview.hint:ClearAllPoints()
    preview.hint:SetPoint("BOTTOM", 0, 7)
    preview.hint:SetText(L("pets.rotate_model"))

    local model = CreateFrame("PlayerModel", nil, preview)
    sizeCollectionModel(model)
    model:SetPortraitZoom(0)
    model:EnableMouse(true)
    model:EnableMouseWheel(true)
    model:RegisterForDrag("LeftButton")
    model:SetScript("OnModelLoaded", function(self)
        if not self.requested then return end
        self:SetCamDistanceScale(self.cameraScale)
        self:SetRotation(self.angle, false)
        preview.icon:Hide()
        preview.hint:Show()
    end)
    model:SetScript("OnDragStart", function(self)
        self.cursor = GetCursorPosition()
        self:SetScript("OnUpdate", function(frame)
            local x = GetCursorPosition()
            frame.angle = frame.angle + (x - frame.cursor) / frame:GetEffectiveScale() * .015
            frame.cursor = x
            frame:SetRotation(frame.angle, false)
        end)
    end)
    model:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
    model:SetScript("OnMouseWheel", function(self, delta)
        self.cameraScale = math.max(.65, math.min(5, self.cameraScale * 1.25 ^ -delta))
        self:SetCamDistanceScale(self.cameraScale)
    end)
    model:SetScript("OnHide", function(self)
        self:SetScript("OnUpdate", nil)
        self.requested = false
        self:ClearModel()
    end)
    preview.model = model
    return preview
end

local function fitCollectionScene(scene, actor, camera)
    local left, back, bottom, right, front, top = actor:GetActiveBoundingBox()
    if not (left and back and bottom and right and front and top) then return end
    local width, depth, height = right - left, front - back, top - bottom
    local radius = math.sqrt(width * width + depth * depth + height * height) * actor:GetScale() / 2
    local halfFov = scene:GetCameraFieldOfView() / 2
    if radius <= 0 or halfFov <= 0 or halfFov >= math.pi / 2 then return end

    -- The journal camera is framed for its own inset. Fit our view to the pet
    -- once its bounds and scale are ready, with room for it to turn.
    local distance = radius * 1.12 / math.sin(halfFov)
    actor:SetUseCenterForOrigin(true, true, true)
    actor:SetPosition(0, 0, 0)
    camera:SetTargetSpline(nil)
    camera:SetTarget(0, 0, 0)
    camera:SetMinZoomDistance(distance * .6)
    camera:SetMaxZoomDistance(distance * 1.9)
    camera:SetZoomDistance(distance)
    camera:SnapAllInterpolatedValues()
    camera:SynchronizeCamera()
    actor:SetOnSizeChangedCallback(nil)
end

local function showCollectionScene(preview, display, sceneID)
    if not (ModelSceneMixin and display and display > 0 and sceneID and sceneID > 0) then return false end
    if not preview.scene then
        local scene = CreateFrame("ModelScene", nil, preview, "ModelSceneMixinTemplate")
        sizeCollectionModel(scene)
        scene:EnableMouse(true)
        scene:EnableMouseWheel(true)
        scene:HookScript("OnHide", function(self) self:ClearScene() end)
        preview.scene = scene
    end
    local scene = preview.scene
    scene:Show()
    scene:TransitionToModelSceneID(sceneID, CAMERA_TRANSITION_TYPE_IMMEDIATE, CAMERA_MODIFICATION_TYPE_DISCARD, true)
    local wrapped = scene:GetActorByTag("wrapped")
    if wrapped then wrapped:Hide() end
    local actor = scene:GetActorByTag("unwrapped")
    local camera = scene:GetActiveCamera()
    if actor and camera and camera:GetCameraType() == "OrbitCamera" then
        actor:SetOnSizeChangedCallback(function(model) fitCollectionScene(scene, model, camera) end)
    end
    if actor and actor:SetModelByCreatureDisplayID(display) then
        preview.icon:Hide()
        preview.hint:Show()
        return true
    end
    scene:Hide()
    return false
end

local function renderCollectionPreview(card, previewData)
    if not previewData or not previewData.entry or previewData.entry.rareZone or not previewData.collection.provider.ModelInfo then
        if card.collectionPreview then card.collectionPreview:Hide() end
        return 0
    end
    local preview = card.collectionPreview or createCollectionPreview(card.content, card.textWidth)
    card.collectionPreview = preview
    local model = preview.model
    local entry = previewData.entry
    local display, creature, sceneID = previewData.collection.provider.ModelInfo(entry)
    if preview.scene then preview.scene:Hide() end
    model:Hide()
    preview.icon:SetTexture(entry.icon or 134400)
    preview.icon:Show()
    preview.hint:Hide()
    preview:Show()
    if not showCollectionScene(preview, display, sceneID) then
        model.angle = .4
        model.cameraScale = previewData.collection.view == "mounts" and 1.7 or 1.45
        model.requested = (display and display > 0) or (creature and creature > 0)
        if model.requested then
            model:Show()
            if display and display > 0 then model:SetDisplayInfo(display)
            else model:SetCreature(creature) end
        end
    end
    return COLLECTION_PREVIEW_HEIGHT + 12
end

-- The journal reuses the collection model's camera controls, but has its own
-- preview so a boss never becomes the active pet, mount or rare selection.
function UI.BossProfile(card, profile)
    local pane = card.bossProfile
    if not profile then
        if pane then pane:Hide() end
        return 0
    end
    local w = card.textWidth
    local left = math.floor(w * .42)
    if not pane then
        pane = CreateFrame("Frame", nil, card.content)
        pane:Hide()
        pane:SetPoint("TOPLEFT", CARD_PAGE_MARGIN, -15)
        pane:SetWidth(w)
        pane.fill, pane.trim, pane.paper = Skin.CardPanel(pane)
        pane.fill:SetColorTexture(.14, .09, .04, .94)
        local preview = createCollectionPreview(pane, left - 10)
        pane.preview = preview
        preview:ClearAllPoints()
        preview:SetPoint("TOPLEFT", 10, -9)
        preview.hint:SetFont(Skin.FontPath(), 10, "")
        preview.hint:SetText(L("boss.rotate"))
        preview.hint:SetWidth(left - 22)
        preview.hint:SetJustifyH("CENTER")
        preview.hint:SetWordWrap(true)
        local x = left + 17
        local width = w - x - 15
        pane.heading = label(pane, "GameFontNormal", x, -18, width, true)
        pane.heading:SetFont(Skin.FontPath(), 16, "")
        pane.heading:SetWordWrap(true)
        pane.body = label(pane, "GameFontHighlight", x, 0, width, true)
        pane.body:SetFont(Skin.FontPath(), 13, "")
        pane.body:SetSpacing(3)
        pane.body:SetWordWrap(true)
        pane.rule = Skin.Divider(pane, x, 0, width)
        card.bossProfile = pane
    end
    pane:Show()
    pane.heading:SetText(profile.heading)
    local y = 28 + math.ceil(pane.heading:GetStringHeight())
    pane.rule:ClearAllPoints()
    pane.rule:SetPoint("TOPLEFT", left + 17, -y)
    pane.body:ClearAllPoints()
    pane.body:SetPoint("TOPLEFT", left + 17, -y - 11)
    pane.body:SetText(profile.body)
    local height = math.max(207, y + 29 + math.ceil(pane.body:GetStringHeight()))
    pane:SetHeight(height)
    local preview, model = pane.preview, pane.preview.model
    preview:SetHeight(height - 18)
    model:Hide()
    model:ClearModel()
    model:SetSize(left - 14, height - 38 - math.ceil(preview.hint:GetStringHeight()))
    preview.hint:Hide()
    if profile.artwork then
        preview.icon.portraitDisplay = nil
        preview.icon:SetTexture(profile.artwork)
        preview.icon:SetTexCoord(.07, .93, .07, .93)
        preview.icon:SetVertexColor(1, 1, 1)
    elseif not setPortrait(preview.icon, profile.display) then
        preview.icon.portraitDisplay = nil
        Skin.SetIcon(preview.icon, profile.raid and "raids" or "dungeon")
    end
    preview.icon:Show()
    if not profile.display then return height + 12 end
    model.angle, model.cameraScale, model.requested = .4, 1.45, true
    model:Show()
    local ok = model.SetDisplayInfo and pcall(model.SetDisplayInfo, model, profile.display)
    if not ok and model.SetCreature then ok = pcall(model.SetCreature, model, profile.npc) end
    if not ok then model:Hide() end
    return height + 12
end

local function setCardIcon(texture, icon, art)
    texture.portraitDisplay = nil
    Skin.SetIcon(texture, icon or "dungeon")
    if art then
        texture:SetTexture("Interface\\Icons\\" .. art)
        texture:SetTexCoord(.07, .93, .07, .93)
        texture:SetVertexColor(1, 1, 1)
    end
end

-- Shared summary rows for the compact instance list and Chronicle cards.
-- Keep counts in their own column and allow instructions to wrap below them.
local function summaryRow(control, action, compact)
    local width, visual = control:GetWidth(), action.visual
    local left, right = 60, 25
    local lineWidth = width - left - right
    local row = control.summary
    if not row then
        row = CreateFrame("Frame", nil, control)
        row:SetAllPoints()
        control.summary = row
        row.icon = Skin.FramedIcon(row, 7, -9, 46)
        row.title = label(row, "GameFontNormal", left, -9, lineWidth, true)
        row.title:SetFont(Skin.FontPath(), compact and 15 or 16, "")
        row.title:SetWordWrap(true)
        row.count = label(row, "GameFontHighlightSmall", left, -11, lineWidth, true)
        row.count:SetFont(Skin.FontPath(), 12, "")
        row.count:SetJustifyH("RIGHT")
        row.meta = label(row, "GameFontDisableSmall", left, 0, lineWidth, true)
        row.detail = label(row, "GameFontHighlightSmall", left + 18, 0, lineWidth - 18, true)
        row.meta:SetFont(Skin.FontPath(), 12, "")
        row.detail:SetFont(Skin.FontPath(), 12, "")
        row.meta:SetWordWrap(true)
        row.detail:SetWordWrap(true)
        row.state = row:CreateTexture(nil, "ARTWORK")
        row.state:SetSize(14, 14)
        local arrow = label(row, "GameFontNormal", 0, 0, 12, true)
        arrow:ClearAllPoints()
        arrow:SetPoint("RIGHT", -7, 0)
        arrow:SetText("›")
    end
    row:Show()
    setCardIcon(row.icon, visual.icon, visual.art)
    row.count:SetText(visual.count)
    row.title:SetWidth(lineWidth - math.ceil(row.count:GetUnboundedStringWidth()) - 10)
    row.title:SetText(action.label)
    local y = 9 + math.max(18, math.ceil(row.title:GetStringHeight())) + (compact and 4 or 1)
    row.meta:ClearAllPoints()
    row.meta:SetPoint("TOPLEFT", left, -y)
    row.meta:SetText(visual.meta)
    y = y + math.ceil(row.meta:GetStringHeight()) + (compact and 6 or 4)
    row.state:ClearAllPoints()
    row.state:SetPoint("TOPLEFT", left, -y)
    Skin.SetIcon(row.state, visual.icon, visual.icon == "blocked")
    row.detail:ClearAllPoints()
    row.detail:SetPoint("TOPLEFT", left + 18, -y)
    row.detail:SetText(visual.detail)
    y = y + math.max(15, math.ceil(row.detail:GetStringHeight())) + (compact and 10 or 6)
    if visual.progress then
        row.meter = row.meter or Skin.ChronicleMeter(row, left, 0, lineWidth, 5)
        row.meter:ClearAllPoints()
        row.meter:SetPoint("TOPLEFT", left, -y)
        Skin.SetMeterProgress(row.meter, visual.progress)
        row.meter:Show()
        y = y + 16
    elseif row.meter then row.meter:Hide() end
    return y
end

function UI.RenderCompactRaids(snapshot)
    local panel = UI.raidPanel
    if not panel or KH.settings.view ~= "raids" or not panel:IsVisible() then return end
    local rows, ready = UI.RaidOverview(UI.OpenRaids, snapshot)
    local width = panel:GetWidth()
    if not panel.rows then
        panel.rows = {}
        panel.title = label(panel, "GameFontNormal", 0, -2, width)
        panel.title:SetFont(Skin.FontPath(), 16, "")
        panel.meter = Skin.ChronicleMeter(panel, 2, -30, width - 4, 8)
        panel.note = label(panel, "GameFontDisableSmall", 0, -50, width)
        panel.note:SetFont(Skin.FontPath(), 12, "")
        panel.note:SetWordWrap(true)
        panel.note:SetText(L("raid.scope"))
    end
    panel.title:SetText(L("raid.access", ready))
    Skin.SetMeterProgress(panel.meter, ready * 100 / 3)
    local y = 64 + math.ceil(panel.note:GetStringHeight())
    for i, action in ipairs(rows) do
        local row = panel.rows[i]
        if not row then
            row = CreateFrame("Button", nil, panel)
            row:SetWidth(width)
            Skin.ListRow(row)
            row:SetScript("OnClick", function(self) self.action() end)
            panel.rows[i] = row
        end
        if i == #rows then y = y + 10 end
        row.action = action.run
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", 0, -y)
        local height = summaryRow(row, action, true)
        row:SetHeight(height)
        y = y + height + 8
    end
end

local function cardSection(card, index, section, y)
    local pinned = index == "pinnedStep"
    local block = card.sections[index]
    if not block then
        local frame = CreateFrame("Frame", nil, pinned and card or card.content)
        block = {
            frame = frame,
            accent = Skin.SectionAccent(frame),
            title = label(frame, "GameFontNormal", 0, 0, card.textWidth, true),
            body = label(frame, "GameFontHighlight", 0, 0, card.textWidth, true),
        }
        block.body:SetWordWrap(true)
        block.body:SetSpacing(3)
        block.body:SetJustifyV("TOP")
        card.sections[index] = block
    end

    local frame, visual = block.frame, section.visual
    frame:ClearAllPoints()
    frame:SetPoint("TOPLEFT", CARD_PAGE_MARGIN + (pinned and card.inset or 0), -y)
    frame:SetWidth(card.textWidth)
    frame:Show()
    local x, top, hasPortrait = 0, 0, false
    block.accent:SetShown(section.title ~= nil and not visual and not section.reading)
    if visual and visual.display then
        if not block.portrait then
            block.portrait = frame:CreateTexture(nil, "ARTWORK")
            block.portrait:SetSize(64, 64)
            block.portrait:SetPoint("TOPRIGHT", -10, -8)
        end
        hasPortrait = setPortrait(block.portrait, visual.display)
    end
    if block.portrait then block.portrait:SetShown(hasPortrait) end
    if visual then
        if not block.fill then
            block.fill, block.trim, block.paper = Skin.CardPanel(frame)
            block.icon = frame:CreateTexture(nil, "ARTWORK")
            block.icon:SetPoint("TOPLEFT", 12, -11)
            block.kicker = label(frame, "GameFontDisableSmall", 50, -9, card.textWidth - 70, true)
            block.kicker:SetFont(Skin.FontPath(), 11, "")
            block.bar = CreateFrame("StatusBar", nil, frame)
            block.bar:SetPoint("BOTTOMLEFT", 50, 10)
            block.bar:SetSize(card.textWidth - 62, 4)
            block.bar:SetMinMaxValues(0, 1)
            Skin.Bar(block.bar)
        end
        local color = visual.color or {.74, .54, .29}
        block.trim:SetColorTexture(color[1], color[2], color[3])
        block.fill:SetColorTexture(color[1] * .24, color[2] * .24, color[3] * .24)
        block.paper:Show()
        if visual.itemIcon and not block.itemRim then block.itemRim = Skin.IconRim(frame, 4, -3, 64) end
        if block.itemRim then block.itemRim:SetShown(visual.itemIcon ~= nil) end
        local iconSize = visual.itemIcon and 48 or 27
        block.icon:SetSize(iconSize, iconSize)
        if visual.itemIcon then
            block.icon:SetTexture(visual.itemIcon)
            block.icon:SetTexCoord(.07, .93, .07, .93)
            block.icon:SetVertexColor(1, 1, 1)
        else
            setCardIcon(block.icon, visual.icon, visual.art)
        end
        block.icon:Show()
        block.trim:Show()
        block.fill:Show()
        block.kicker:SetText(visual.kicker or "")
        block.kicker:SetShown(visual.kicker ~= nil)
        block.bar:SetShown(visual.progress ~= nil)
        if visual.progress then
            block.bar:SetValue(visual.progress)
            Skin.Progress(block.bar, visual.progress == 1)
        end
        x, top = visual.itemIcon and 72 or 50, visual.kicker and 24 or 11
    elseif block.fill then
        block.fill:Hide()
        block.paper:Hide()
        if block.itemRim then block.itemRim:Hide() end
        block.trim:Hide()
        block.icon:Hide()
        block.kicker:Hide()
        block.bar:Hide()
    end
    local width = card.textWidth - x - (hasPortrait and 82 or visual and 12 or 0)
    block.title:ClearAllPoints()
    block.title:SetPoint("TOPLEFT", x, -top)
    block.title:SetFont(Skin.FontPath(section.title), section.reading and 21 or visual and visual.kicker and 19 or 14, "")
    block.title:SetWidth(width)
    block.title:SetWordWrap(true)
    block.title:SetHeight(0)
    block.title:SetText(section.title or "")
    block.title:SetShown(section.title ~= nil)
    if section.title then top = top + math.ceil(block.title:GetStringHeight()) + (section.reading and 12 or 4) end
    block.body:ClearAllPoints()
    block.body:SetPoint("TOPLEFT", x, -top)
    block.body:SetWidth(width)
    block.body:SetFont(Skin.FontPath(section.body), section.currentStep and 15 or section.reading and 16
        or visual and not visual.itemIcon and 12 or 14, "")
    block.body:SetSpacing(section.reading and 6 or 3)
    block.body:SetText(section.body or "")
    block.body:SetShown(section.body ~= nil)
    if section.body then top = top + math.ceil(block.body:GetStringHeight()) + 3 end
    local height = visual and math.max(48, top + (visual.progress and 21 or 10)) or top
    if visual and visual.itemIcon then height = math.max(height, 70) end
    if hasPortrait then height = math.max(height, 80) end
    frame:SetHeight(math.max(1, height))
    return height
end

local function cardActionLayout(control, action)
    local visual = action.visual
    if control.pinRole then control.pinRole:Hide() end
    if control.gearItem ~= action.gearItem then UI.HideGearHover(control) end
    control.gearItem = action.gearItem
    if action.gearItem and not control.arrow then control.arrow = Skin.RightArrow(control, 15) end
    if control.arrow then control.arrow:SetShown(action.gearItem ~= nil) end
    control.marker:SetShown(not action.gearItem)
    if control.bossBadge then control.bossBadge:Hide() end
    if control.tally then control.tally:Hide() end
    if control.meter then control.meter:Hide() end
    if control.summary then control.summary:Hide() end
    if visual and not control.visualIcon then
        control.visualIcon = rowIcon(control, visual.icon, 20, 10)
        control.subline = label(control, "GameFontDisableSmall", 38, 0, control:GetWidth() - 82, true)
        control.subline:SetFont(Skin.FontPath(), 11, "")
        control.subline:SetWordWrap(true)
        control.focusLine = control:CreateTexture(nil, "OVERLAY")
        control.focusLine:SetPoint("TOPLEFT")
        control.focusLine:SetPoint("BOTTOMLEFT")
        control.focusLine:SetWidth(2)
    end
    if visual and visual.meta then
        control:SetText("")
        control.mapIcon:Hide()
        control.marker:SetText("")
        control.visualIcon:Hide()
        control.subline:Hide()
        control.focusLine:Hide()
        return summaryRow(control, action)
    end
    control:SetText(action.destination or action.label)
    control.mapIcon:SetShown(action.map == true)
    control.marker:SetText(visual and visual.marker or (action.map and L("map.short_button") or "›"))
    control.caption:ClearAllPoints()
    if not visual then
        if control.visualIcon then
            control.visualIcon:Hide()
            control.subline:Hide()
            control.focusLine:Hide()
        end
        control.caption:SetPoint("LEFT", 9, 0)
        control.caption:SetWidth(control:GetWidth() - (action.map and 99 or 82))
        return math.max(action.height or (action.detail and 42 or 28),
            math.ceil(control.caption:GetStringHeight()) + 10)
    end
    local inset = 38
    if visual.display or visual.bossArt then
        if not control.bossBadge then
            local badge = CreateFrame("Frame", nil, control)
            badge:SetSize(48, 48)
            badge:SetPoint("LEFT", 4, 0)
            badge.art = Skin.FramedIcon(badge, 0, 0, 48)
            control.bossBadge = badge
        end
        local badge = control.bossBadge
        if visual.bossArt then
            badge.art.portraitDisplay = nil
            badge.art:SetTexture(visual.bossArt)
            badge.art:SetTexCoord(.07, .93, .07, .93)
        end
        if visual.bossArt or setPortrait(badge.art, visual.display) then
            local shade = visual.muted and .68 or 1
            badge.art:SetVertexColor(shade, shade, shade)
            badge:Show()
            inset = 58
        end
    end
    control.visualIcon:SetShown(inset == 38)
    if inset == 38 then setCardIcon(control.visualIcon, visual.icon, visual.art) end
    if visual.texture then
        control.visualIcon:SetTexture(visual.texture)
        control.visualIcon:SetTexCoord(.07, .93, .07, .93)
        control.visualIcon:SetVertexColor(1, 1, 1)
    end
    control.focusLine:SetShown(visual.color ~= nil)
    if visual.color then control.focusLine:SetColorTexture(unpack(visual.color)) end
    if visual.pin then
        -- Keep the role, destination and Map button in distinct columns.
        -- Long NPC names wrap without moving the icon or the hit target.
        control.visualIcon:SetVertexColor(unpack(visual.color))
        control.pinRole = control.pinRole or label(control, "GameFontNormalSmall", 0, 0, 88, true)
        local role = control.pinRole
        role:ClearAllPoints()
        role:SetPoint("LEFT", inset, 0)
        role:SetFont(Skin.FontPath(), 12, "")
        role:SetWordWrap(true)
        role:SetTextColor(unpack(visual.color))
        role:SetText(L(visual.pin))
        role:Show()
        control.subline:Hide()
        control.caption:SetPoint("LEFT", inset + 96, 0)
        control.caption:SetWidth(control:GetWidth() - inset - 96 - 96)
        return math.max(36, math.ceil(math.max(role:GetStringHeight(), control.caption:GetStringHeight())) + 12)
    end
    local width = control:GetWidth() - inset - (action.gearItem and 42 or visual.marker and 62 or 26)
    if visual.tally then
        local tally = control.tally
        if not tally then
            tally = CreateFrame("Frame", nil, control)
            control.tally = tally
            tally:SetSize(116, 28)
            tally:SetPoint("RIGHT", -28, 0)
            tally.count = label(tally, "GameFontNormal", 0, 0, 116, true)
            tally.count:SetFont(Skin.FontPath(), 12, "")
            tally.count:SetJustifyH("CENTER")
            tally.bar = Skin.ChronicleMeter(tally, 2, -21, 112, 5)
        end
        tally.count:SetText(visual.tally)
        tally.count:SetTextColor(unpack(visual.progress == 100 and {.45,.91,.53} or {1,.81,.41}))
        Skin.SetMeterProgress(tally.bar, visual.progress)
        tally:Show()
        width = width - tally:GetWidth() - 16
    end
    control.caption:SetWidth(width)
    if visual.percent then
        control.subline:Hide()
        control.caption:SetPoint("TOPLEFT", inset, -7)
        local meterTop = math.max(28, math.ceil(control.caption:GetStringHeight()) + 12)
        control.meter = control.meter or Skin.ChronicleMeter(control, 39, -28, control:GetWidth() - 114, 6)
        control.meter:ClearAllPoints()
        control.meter:SetPoint("TOPLEFT", 39, -meterTop)
        Skin.SetMeterProgress(control.meter, visual.percent)
        control.meter:Show()
        return meterTop + 16
    end
    if not visual.detail then
        control.subline:Hide()
        control.caption:SetPoint("LEFT", inset, 0)
        return math.max(inset == 58 and 50 or 32, math.ceil(control.caption:GetStringHeight()) + 10)
    end
    control.caption:SetPoint("TOPLEFT", inset, inset == 58 and -9 or -7)
    control.subline:ClearAllPoints()
    control.subline:SetPoint("TOPLEFT", control.caption, "BOTTOMLEFT", 0, -2)
    control.subline:SetWidth(width)
    control.subline:SetText(visual.detail)
    control.subline:Show()
    return math.max(inset == 58 and 50 or 43, math.ceil(control.caption:GetStringHeight() + control.subline:GetStringHeight()) + 16)
end

local function renderCardPortrait(card, portrait)
    if not card.cover then
        local tile = CreateFrame("Frame", nil, card)
        tile:SetPoint("TOPLEFT", CARD_INSET - 3, -6)
        tile:SetSize(76, 76)
        tile.art = Skin.FramedIcon(tile, 0, 0, 76)
        card.cover = tile
    end
    if not setPortrait(card.cover.art, portrait and portrait.display) then setCardIcon(card.cover.art, "dungeon") end
    card.cover:Show()
end

local function createCardSidebar(card)
    local side = CreateFrame("Frame", nil, card)
    side:SetWidth(CARD_SIDEBAR_WIDTH - 12)
    Skin.Page(side)

    side.title = label(side, "GameFontNormal", 12, -9, CARD_SIDEBAR_WIDTH - 36, true)
    side.title:SetFont(Skin.FontPath(), 14, "")
    side.scroll = CreateFrame("ScrollFrame", nil, side, "UIPanelScrollFrameTemplate")
    side.scroll:SetPoint("TOPLEFT", 9, -34)
    side.scroll.scrollBarHideable = true
    side.content = CreateFrame("Frame", nil, side.scroll)
    side.content:SetSize(CARD_SIDEBAR_WIDTH - 45, 1)
    side.scroll:SetScrollChild(side.content)
    side.rows = {}

    side.action = button(side, "", 0, 0, CARD_SIDEBAR_WIDTH - 30, function(self) self.action() end, "standard", 11)
    side.action:ClearAllPoints()
    side.action:SetPoint("BOTTOMLEFT", 9, 9)
    buttonIcon(side.action, "pin")
    return side
end

-- Sidebar buttons are pooled across routes, preparation and story chapters.
-- Keep the status clear of the portrait and reserve a second line only for
-- a count or hint that is actually available.
local function sidebarLayout(row, entry, width, minimum)
    if entry.display and not row.badge then
        local badge = CreateFrame("Frame", nil, row)
        badge:SetSize(36, 36)
        badge:SetPoint("LEFT", 1, 0)
        badge.art = Skin.FramedIcon(badge, 0, 0, 36)
        row.badge = badge
    end
    local portrait = entry.display and setPortrait(row.badge.art, entry.display)
    if row.badge then row.badge:SetShown(not not portrait) end
    row.icon:ClearAllPoints()
    if portrait then row.icon:SetPoint("RIGHT", -3, 0)
    else row.icon:SetPoint("LEFT", 5, 0) end
    row.icon:SetShown(entry.icon ~= nil)
    if entry.icon then Skin.SetIcon(row.icon, entry.icon, entry.selected) end

    local left = portrait and 40 or entry.icon and 26 or 6
    local right = portrait and 21 or 4
    local detail = entry.hint
    if portrait and entry.marker then
        detail = detail and (entry.marker .. "  ·  " .. detail) or entry.marker
    end
    local marker = not portrait and entry.marker
    row.marker:SetText(marker or "")
    local available = width - left - right - (marker and 34 or 0)
    row:SetText(entry.label)
    row.caption:ClearAllPoints()
    row.caption:SetWidth(available)
    local height = math.ceil(row.caption:GetStringHeight())
    local sub = 0
    if detail then
        row.hint = row.hint or label(row, "GameFontDisableSmall", 0, 0, available, true)
        row.hint:ClearAllPoints()
        row.hint:SetWidth(available)
        row.hint:SetWordWrap(true)
        row.hint:SetFont(Skin.FontPath(detail), 11, "")
        row.hint:SetTextColor(unpack(entry.gold and {1, .79, .37} or {.81, .73, .60}))
        row.hint:SetText(detail)
        sub = math.ceil(row.hint:GetStringHeight()) + 3
        row.hint:SetPoint("LEFT", left, -(height + 3) / 2)
        row.hint:Show()
    elseif row.hint then row.hint:Hide() end
    row.caption:SetPoint("LEFT", left, sub / 2)
    return math.max(portrait and 41 or minimum, height + sub + (detail and 10 or 8))
end

local function renderCardSidebar(card, sidebar, pageTop)
    local side = card.sidebar
    if not sidebar then
        if side then side:Hide() end
        return
    end
    side = side or createCardSidebar(card)
    card.sidebar = side
    side:ClearAllPoints()
    side:SetPoint("TOPLEFT", CARD_INSET, -pageTop)
    side:SetHeight(CARD_HEIGHT - pageTop - CARD_BOTTOM)
    side.title:SetText(sidebar.title)
    local footer = sidebar.footer
    side.action:SetShown(footer ~= nil)
    if footer then
        side.action.action = footer.run
        side.action:SetText(footer.label)
        Skin.SetIcon(side.action.icon, footer.icon or "pin")
    end

    local width = side.content:GetWidth()
    side.scroll:SetSize(width, side:GetHeight() - (footer and 79 or 45))
    local y = 0
    for i, entry in ipairs(sidebar.entries) do
        local row = side.rows[i]
        if not row then
            row = button(side.content, "", 0, 0, width, function(self) self.action() end, "action", 11)
            row.active = row:CreateTexture(nil, "BACKGROUND")
            row.active:SetColorTexture(.31, .21, .09, .82)
            row.active:SetAllPoints()
            row.icon = rowIcon(row, "dungeon", 15, 5)
            row.marker = label(row, "GameFontDisableSmall", 0, 0, 34, true)
            row.marker:ClearAllPoints()
            row.marker:SetPoint("RIGHT", -4, 0)
            row.marker:SetJustifyH("RIGHT")
            row.caption:ClearAllPoints()
            row.caption:SetJustifyH("LEFT")
            row.caption:SetWordWrap(true)
            side.rows[i] = row
        end
        local size = sidebar.reading and 13 or sidebar.plan and 12 or 11
        local path = Skin.FontPath(entry.label)
        if row.captionSize ~= size or row.captionPath ~= path then
            local theme = Skin.buttonThemes.action
            row:SetNormalFontObject(addonFontObject(GameFontHighlight, theme.text, size, path))
            row:SetHighlightFontObject(addonFontObject(GameFontNormal, theme.highlight, size, path))
            row:SetDisabledFontObject(addonFontObject(GameFontDisable, theme.disabled, size, path))
            row.captionSize, row.captionPath = size, path
        end
        local height = sidebarLayout(row, entry, width, sidebar.reading and 34 or sidebar.plan and 31 or 26)
        row.active:SetShown(entry.selected == true)
        row:SetEnabled(entry.run ~= nil or entry.section ~= nil)
        row.action = entry.run or function()
            if entry.section then
                local offset = card.sections[entry.section].offset
                card.scroll:SetVerticalScroll(math.min(offset, card.scroll:GetVerticalScrollRange()))
            end
        end
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", 0, -y)
        row:SetHeight(height)
        row:Show()
        y = y + height + 2
    end
    for i = #sidebar.entries + 1, #side.rows do side.rows[i]:Hide() end
    side.content:SetHeight(math.max(1, y))
    side:Show()
    side.scroll:UpdateScrollChildRect()
    side.scroll:SetVerticalScroll(math.min(sidebar.scroll or 0, side.scroll:GetVerticalScrollRange()))
end

-- Keep the same edit box while the list redraws, including its cursor position.
local function cardSearch(f, search, top)
    local field = f.cardSearch
    if not search then
        if field then
            field.change = nil
            field:ClearFocus()
            field:Hide()
        end
        return top
    end
    if not field then
        local width = f.pageWidth
        field = edit(f, f.inset, 0, width, search.label, function(text) field.change(text) end)
        f.cardSearch = field
        rowIcon(field, "search", 14, 6)
        field.hint = listLabel(field, 24, -4, width - 32, true)
        field.count = listLabel(field, width - 136, -4, 108, true)
        field.count:SetJustifyH("RIGHT")
        local function clear()
            field:ClearFocus()
            if field:GetText() ~= "" then field.change("") end
        end
        field.clear = button(field, "×", width - 24, 0, 23, clear, "quiet")
        field.clear:SetHeight(23)
        field:SetScript("OnEscapePressed", clear)
        field:SetScript("OnHide", function(self) self:ClearFocus() end)
    end
    field.change = search.change
    field:SetScript("OnEnter", function(self) UI.ShowTooltip(self, search.label, {L("search.by_name_or_id")}) end)
    field:ClearAllPoints()
    field:SetPoint("TOPLEFT", f.inset, -top)
    if field:GetText() ~= search.text then field:SetText(search.text) end
    field:SetTextInsets(24, search.count and 140 or 26, 0, 0)
    field.hint:SetText(search.label)
    field.hint:SetShown(search.text == "")
    field.count:SetText(search.count or "")
    field.clear:SetShown(search.text ~= "")
    field:Show()
    return top + 32
end

local questStyles = {
    active = {icon = "active", color = {.36, .76, .94}},
    ready = {icon = "ready", color = {.45, .86, .51}},
    available = {icon = "available", color = {.98, .73, .32}},
    blocked = {icon = "blocked", color = {.91, .54, .33}},
}

-- The right-hand journal page has its own persistent card. Leave the full
-- title line free, and put return, report and copy in a single footer.
local function journalQuestHeader(f, visit, quest, width)
    local h = f.journalHeader
    if not h then
        h = {}
        f.journalHeader = h
        h.paper = Skin.Band(f, "Parchment-Horizontal", .39, nil, .63)
        h.paper:ClearAllPoints()
        h.paper:SetPoint("TOPLEFT", 2, -2)
        h.paper:SetPoint("TOPRIGHT", -2, -2)
        h.line = Skin.Divider(f, 2, 0, width - 4)
        h.icon = Skin.FramedIcon(f, 12, -9, 52)
        h.icon:SetTexture("Interface\\Icons\\INV_Scroll_03")
        h.icon:SetTexCoord(.07, .93, .07, .93)
        h.chapter = label(f, "GameFontDisableSmall", 72, -11, 150)
        h.state = label(f, "GameFontNormalSmall", 230, -11, width - 246)
        h.state:SetJustifyH("RIGHT")
        h.state:SetWordWrap(true)
        h.chapter:SetFont(Skin.FontPath(), 11, "")
        h.state:SetFont(Skin.FontPath(), 11, "")
        f.meta:SetFont(Skin.FontPath(), 12, "")
        f.back:ClearAllPoints()
        f.back:SetPoint("BOTTOMLEFT", f.inset, 8)
        f.back:SetWidth(180)
    end
    h.chapter:SetText(L("journal.chapter", visit.chapter))
    local state, code = questStatus(quest)
    local style = questStyles[code]
    h.state:SetText(state)
    h.state:SetTextColor(unpack(style and style.color or code == "done" and {.45,.86,.51} or {.84,.74,.57}))
    return 17 + math.ceil(math.max(h.state:GetStringHeight(), h.chapter:GetStringHeight()))
end

local function prepareCard(title, subtitle, previous, page, quest, previewData, navigation, presentation)
    local host = presentation and presentation.host
    local embedded = presentation and presentation.embedded
    if not embedded then closeDialogs() end
    local f
    if host then
        f = host.page or createQuestCard(host, embedded)
        host.page = f
        if not embedded then
            KH.Chronicle.ShowPage(host, previous, presentation.backLabel,
                L("chronicle.title") .. " › " .. (presentation.path or title))
        end
    else
        f = UI.questCard or createQuestCard()
        UI.questCard = f
        f:SetFrameStrata("DIALOG")
    end
    f.refreshLibrary, f.collection, f.refreshChecklist = nil, previewData, nil
    f.refreshReputations, f.refreshRaids, f.refreshBossJournal = nil, nil, nil
    f.updateLockouts = nil
    f.refreshGearSet, f.refreshSecrets, f.refreshLoot = nil, nil, nil
    local sidebar = presentation and presentation.sidebar
    local extra = sidebar and CARD_SIDEBAR_WIDTH or 0
    local width = (embedded and host:GetWidth() or CARD_WIDTH) + extra
    local inset = f.inset
    local titleInset = sidebar and not presentation.plainTitle and inset + 77 or inset
    f:SetWidth(width)
    f.footerRule:SetWidth(width - 2 * inset)
    if not host then
        f:SetScale(math.min(KH.settings.scale, (UIParent:GetWidth() - 24) / width,
            (UIParent:GetHeight() - 24) / CARD_HEIGHT))
    end
    if sidebar and not presentation.plainTitle then renderCardPortrait(f, presentation.portrait)
    elseif f.cover then f.cover:Hide() end
    local titleEnd = width - 54
    local visit = presentation and presentation.visit
    local titleTop = embedded and 12 or 13
    if visit then
        titleInset, titleEnd = 72, width - inset
        titleTop = journalQuestHeader(f, visit, quest, width)
    elseif embedded and previous then
        f.back:ClearAllPoints()
        f.back:SetPoint("TOPRIGHT", -inset, -titleTop)
        titleEnd = width - inset - f.back:GetWidth() - 10
    end
    local filter = presentation and presentation.headerFilter
    if filter then
        local group = f.headerFilter
        if not group then
            group = CreateFrame("Frame", nil, f)
            f.headerFilter = group
            group.check = preferenceCheck(group, "", 0, 0, 120, function(checked) group.change(checked) end)
        end
        group.change = filter.change
        group.check:SetChecked(filter.checked)
        local caption = group.check.captionButton
        caption:SetText(filter.label)
        caption:SetWidth(math.ceil(caption.caption:GetUnboundedStringWidth()) + 8)
        group:SetSize(23 + caption:GetWidth(), 22)
        group:ClearAllPoints()
        group:SetPoint("TOPLEFT", titleEnd - group:GetWidth(), embedded and -13 or -18)
        group:Show()
        titleEnd = titleEnd - group:GetWidth() - 12
    elseif f.headerFilter then
        f.headerFilter:Hide()
        f.headerFilter.change = nil
    end
    local action = presentation and presentation.headerAction
    local paired = action and embedded and previous and not visit
    if action then
        local b = f.headerAction
        if not b then
            b = button(f, "", 0, 0, 1, function(self) self.action() end, "standard", 12)
            f.headerAction = b
            buttonIcon(b, action.icon)
        end
        b.action = action.run
        b:SetText(action.label)
        Skin.SetIcon(b.icon, action.icon, true)
        b:SetWidth(math.ceil(b.caption:GetUnboundedStringWidth()) + 38)
        b:ClearAllPoints()
        if not previous and not filter and embedded then titleEnd = width - inset end
        titleEnd = titleEnd - b:GetWidth()
        b:SetPoint("TOPLEFT", titleEnd, paired and -titleTop or -10)
        titleEnd = titleEnd - 12
        b:SetEnabled(not action.disabled)
        b:SetScript("OnUpdate", action.tick)
        b:Show()
    elseif f.headerAction then
        f.headerAction:SetScript("OnUpdate", nil)
        f.headerAction.action = nil
        f.headerAction:Hide()
    end
    f.TitleText:ClearAllPoints()
    f.TitleText:SetPoint("TOPLEFT", titleInset, -titleTop)
    f.TitleText:SetWidth(titleEnd - titleInset)
    f.TitleText:SetFont(Skin.FontPath(title), embedded and 20 or CARD_TITLE_SIZE, "")
    f.TitleText:SetHeight(0)
    f.TitleText:SetText(title)
    if not embedded and f.TitleText:GetStringHeight() > 2 * (CARD_TITLE_SIZE + 4) then
        f.TitleText:SetFont(Skin.FontPath(title), 24, "")
    end
    local titleHeight = math.ceil(f.TitleText:GetStringHeight())
    f.TitleText:SetHeight(titleHeight + 3)
    local metaTop = (visit and titleTop or 13) + titleHeight + 6
    -- On the lockout page the full-width summary belongs below both controls.
    if paired then
        metaTop = math.max(metaTop, titleTop + math.max(f.back:GetHeight(), f.headerAction:GetHeight()) + 8)
    end
    f.meta:ClearAllPoints()
    f.meta:SetPoint("TOPLEFT", titleInset, -metaTop)
    f.meta:SetWidth(width - titleInset - inset)
    f.meta:SetHeight(0)
    f.meta:SetText(subtitle)
    f.meta:SetShown(subtitle ~= "")
    local metaHeight = subtitle ~= "" and math.ceil(f.meta:GetStringHeight()) or 0
    f.meta:SetHeight(metaHeight + 3)
    local headerHeight = math.max(metaTop + metaHeight + 12, sidebar and not presentation.plainTitle and 89 or 0)
    if not host then
        Skin.HeaderHeight(f, headerHeight)
        f.dragHandle:SetHeight(headerHeight - 5)
    end
    local pageTop = embedded and math.max(48, metaTop + metaHeight + (paired and 10 or 4)) or headerHeight + 10
    if visit then
        f.journalHeader.paper:SetHeight(headerHeight - 2)
        f.journalHeader.line:ClearAllPoints()
        f.journalHeader.line:SetPoint("TOPLEFT", 2, -headerHeight)
        pageTop = headerHeight + 10
    end
    if presentation and presentation.headerProgress then
        f.headerMeter = f.headerMeter or Skin.ChronicleMeter(f, inset + 2, 0, f.pageWidth - 4, 9)
        f.headerMeter:ClearAllPoints()
        f.headerMeter:SetPoint("TOPLEFT", inset + 2, -pageTop - 5)
        Skin.SetMeterProgress(f.headerMeter, presentation.headerProgress)
        f.headerMeter:Show()
        pageTop = pageTop + 26
    elseif f.headerMeter then
        f.headerMeter:Hide()
    end
    if navigation then
        f.navigation = f.navigation or {}
        for i, item in ipairs(navigation) do
            local tab = f.navigation[i]
            if not tab then
                tab = button(f, "", 0, 0, 1, function(self) self.action() end, "tab", 14)
                selectionMarker(tab)
                if item.icon then buttonIcon(tab, item.icon) end
                f.navigation[i] = tab
            end
            tab.action = item.run
            tab:SetText(item.label)
            if tab.icon then Skin.SetIcon(tab.icon, item.icon, item.selected) end
            tab:SetEnabled(not item.selected)
            tab.selected:SetShown(item.selected)
            tab:Show()
        end
        -- Cards share tab controls, but the number of tabs varies by page.
        for i = #navigation + 1, #f.navigation do f.navigation[i]:Hide() end
        fitTabRow(f.navigation, inset, -pageTop, f.pageWidth + extra, 42, #navigation)
        pageTop = pageTop + 34
    elseif f.navigation then
        for _, tab in ipairs(f.navigation) do tab:Hide() end
    end
    pageTop = cardSearch(f, presentation and presentation.search, pageTop)
    if f.sections.pinnedStep then f.sections.pinnedStep.frame:Hide() end
    if quest and presentation and presentation.nextStep then
        local section = {title = L("next.title"), body = presentation.nextStep, currentStep = true,
            visual = questStyles[quest.status] or {icon = "pin"}}
        presentation.stepSection = section
        local height = cardSection(f, "pinnedStep", section, pageTop)
        -- Leave the majority of the page scrollable, even with a long title
        -- or a multi-line objective from the client's quest log.
        if height + 10 <= (f:GetHeight() - pageTop - CARD_BOTTOM) / 4 then
            pageTop = pageTop + height + 10
            presentation.pinned = true
        else
            f.sections.pinnedStep.frame:Hide()
        end
    end
    f.scroll:ClearAllPoints()
    f.scroll:SetPoint("TOPLEFT", inset + extra, -pageTop)
    f.scroll:SetPoint("BOTTOMRIGHT", -inset - 22, CARD_BOTTOM)
    f.feedback:Hide()
    f.previous = previous
    f.quest = quest
    f.refreshQuestRewards, f.refreshQuestStep = nil, nil
    f.report:SetShown(quest ~= nil)
    f.copy:SetText(presentation and presentation.copyLabel or L("copy.button"))
    f.afterDismiss = nil
    f.chainRequest = nil
    f.travelRequest = nil
    f.dungeonRun = nil
    local showBack = previous ~= nil and (not host or embedded)
    if showBack then
        local label = embedded and presentation.backLabel or visit and L("journal.back")
        f.back:SetText(label and ("‹  " .. label) or L("panel.back"))
    end
    f.back:SetShown(showBack)
    if quest then
        f.report:SetText(L("report.quest_title"))
        f.report:ClearAllPoints()
        if visit then f.report:SetPoint("BOTTOM", f, "BOTTOM", 6, 8)
        else f.report:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", CARD_INSET + (showBack and 106 or 0), 8) end
    end
    f.paging = page and page.change
    local hasPages = page ~= nil and page.total > 1
    f.pageBefore:SetShown(hasPages)
    f.pageAfter:SetShown(hasPages)
    f.pageNumber:SetShown(hasPages)
    if hasPages then f.pageNumber:SetText(page.index .. " / " .. page.total) end
    f.pageBefore:SetEnabled(hasPages and page.index > 1)
    f.pageAfter:SetEnabled(hasPages and page.index < page.total)
    f:Show()

    return f, pageTop
end

local function drawCardContents(f, title, subtitle, sections, previewData, presentation, pageTop)
    local sidebar = presentation and presentation.sidebar
    local copy, y, actionIndex = {title, subtitle}, 15 + renderCollectionPreview(f, previewData), 0
    if presentation and presentation.visit then copy[#copy + 1] = questStatus(f.quest) end
    local profile = presentation and presentation.bossProfile
    y = y + UI.BossProfile(f, profile)
    y = y + UI.GearPreview(f, presentation and presentation.gearPreview)
    if profile then copy[#copy + 1] = profile.heading .. "\n" .. profile.body end
    local step = presentation and presentation.nextStep
    if step and not presentation.pinned then
        local section = presentation.stepSection or {title = L("next.title"), body = step, visual = {icon = "pin"}}
        y = y + cardSection(f, "nextStep", section, y) + 10
    elseif f.sections.nextStep then
        f.sections.nextStep.frame:Hide()
    end
    if step then copy[#copy + 1] = L("next.title") .. "\n" .. step end
    for index, section in ipairs(sections) do
        local top = y
        y = y + cardSection(f, index, section, y) + (section.visual and 4 or 0)
        f.sections[index].offset = math.max(0, top - 15)
        if section.title or section.body then
            copy[#copy + 1] = "\n" .. (section.title or "") .. (section.body and "\n" .. section.body or "")
        end
        for _, action in ipairs(section.actions or {}) do
            actionIndex = actionIndex + 1
            local control = f.actions[actionIndex]
            if not control then
                control = button(f.content, "", 0, 0, f.textWidth, function(self) self.action() end, "action", 13)
                Skin.CardAction(control)
                control.caption:ClearAllPoints()
                control.caption:SetPoint("LEFT", 9, 0)
                control.caption:SetWidth(f.textWidth - 82)
                control.caption:SetJustifyH("LEFT")
                control.caption:SetWordWrap(true)
                control.marker = label(control, "GameFontNormal", 0, 0, 57)
                control.marker:ClearAllPoints()
                control.marker:SetPoint("RIGHT", -9, 0)
                control.marker:SetJustifyH("RIGHT")
                control.marker:SetFont(Skin.FontPath(), 13, "")
                control.mapIcon = rowIcon(control, "pin", 15, f.textWidth - 81)
                control:SetScript("OnEnter", function(self)
                    if self.gearItem then return UI.GearHover(self, self.gearItem) end
                    if self.rewardItem and GameTooltip then
                        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                        GameTooltip:SetHyperlink("item:" .. self.rewardItem)
                        GameTooltip:Show()
                    end
                end)
                control:SetScript("OnLeave", function(self)
                    if self.gearItem then return UI.HideGearHover(self) end
                    if self.rewardItem and GameTooltip then GameTooltip:Hide() end
                end)
                control:SetScript("OnHide", UI.HideGearHover)
                f.actions[actionIndex] = control
            end
            control:ClearAllPoints()
            control:SetPoint("TOPLEFT", CARD_PAGE_MARGIN, -y)
            control.offset = math.max(0, y - 15)
            local height = cardActionLayout(control, action)
            control.action = action.run
            control.rewardItem = action.rewardItem
            control:Show()
            copy[#copy + 1] = action.destination and (L(action.visual.pin) .. "  ·  " .. action.label) or action.label
            if action.visual and action.visual.tally then copy[#copy + 1] = action.visual.tally end
            if action.visual and action.visual.meta then
                copy[#copy + 1] = action.visual.count .. "  ·  " .. action.visual.meta
            end
            if action.visual and action.visual.detail then copy[#copy + 1] = action.visual.detail end
            control:SetHeight(height)
            y = y + height + 3
        end
        y = y + 12
    end
    for i = #sections + 1, #f.sections do
        f.sections[i].frame:Hide()
        f.sections[i].title:Hide()
        f.sections[i].body:Hide()
    end
    for i = actionIndex + 1, #f.actions do
        f.actions[i].action = nil
        f.actions[i]:Hide()
    end
    if sidebar and sidebar.copy then
        copy[#copy + 1] = "\n" .. sidebar.title
        for _, entry in ipairs(sidebar.entries) do copy[#copy + 1] = entry.label end
    end
    f.copyText = presentation and presentation.copyText or table.concat(copy, "\n")
    f.content:SetHeight(math.max(f:GetHeight() - pageTop - CARD_BOTTOM, y))
    f.scroll:UpdateScrollChildRect()
end

local function showCard(title, subtitle, sections, previous, page, quest, previewData, navigation, presentation)
    local f, pageTop = prepareCard(title, subtitle, previous, page, quest, previewData, navigation, presentation)
    drawCardContents(f, title, subtitle, sections, previewData, presentation, pageTop)
    f.scroll:SetVerticalScroll(0)
    renderCardSidebar(f, presentation and presentation.sidebar, pageTop)
    return f, pageTop
end

local function addSection(list, title, body, actions, visual)
    if type(body) == "table" then body = table.concat(body, "\n") end
    if body == "" then body = nil end
    if body or visual or (actions and #actions > 0) then
        list[#list + 1] = {title = title, body = body, actions = actions, visual = visual}
    end
end

local function setUltraCompletionist(checked)
    local prefs = KronikaAzerothPreferences
    local changed = (prefs.ultraCompletionist == true) ~= checked
    prefs.ultraCompletionist = checked
    UI.RefreshSettings()
    if changed then
        UI.page, UI.questPage = 1, 1
        UI.UpdateOverall(nil)
        KH.Refresh(true)
    end
end

local function anchorLauncher(button)
    local angle = tonumber(KH.settings.minimapAngle) or math.rad(215)
    local x, y = math.cos(angle), math.sin(angle)
    if GetMinimapShape and GetMinimapShape() == "SQUARE" then
        local side = math.max(math.abs(x), math.abs(y))
        x, y = x / side, y / side
    end
    button:ClearAllPoints()
    button:SetPoint("CENTER", Minimap, "CENTER", x * Minimap:GetWidth() / 2, y * Minimap:GetHeight() / 2)
end

local function moveLauncher(button)
    local cx, cy = Minimap:GetCenter()
    if not cx or not cy then return end
    local x, y = GetCursorPosition()
    local scale = Minimap:GetEffectiveScale()
    local dx = (x / scale - cx) / math.max(1, Minimap:GetWidth())
    local dy = (y / scale - cy) / math.max(1, Minimap:GetHeight())
    if dx == 0 and dy == 0 then return end
    KH.settings.minimapAngle = math.atan2(dy, dx)
    anchorLauncher(button)
end

function UI.RefreshMinimapButton()
    if not Minimap then return end
    local button = UI.minimapButton
    if not button then
        button = CreateFrame("Button", "ForeverCompletionistMinimapButton", Minimap)
        UI.minimapButton = button
        button:SetSize(32, 32)
        button:SetFrameStrata("MEDIUM")
        button:SetFrameLevel(Minimap:GetFrameLevel() + 8)
        local icon = button:CreateTexture(nil, "ARTWORK")
        icon:SetSize(21, 21)
        icon:SetPoint("CENTER")
        icon:SetTexture("Interface\\Icons\\INV_Misc_Book_09")
        icon:SetTexCoord(.07, .93, .07, .93)
        local rim = button:CreateTexture(nil, "OVERLAY")
        rim:SetSize(54, 54)
        rim:SetPoint("TOPLEFT")
        rim:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
        button:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
        button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        button:RegisterForDrag("LeftButton")
        button:SetScript("OnMouseDown", function(self) self.dragged = false end)
        button:SetScript("OnDragStart", function(self)
            self.dragged = true
            UI.HideTooltip()
            self:SetScript("OnUpdate", moveLauncher)
        end)
        local function stopDrag(self) self:SetScript("OnUpdate", nil) end
        button:SetScript("OnDragStop", stopDrag)
        button:SetScript("OnHide", function(self) stopDrag(self); UI.HideTooltip() end)
        button:SetScript("OnClick", function(self, key)
            if self.dragged then return end
            UI.HideTooltip()
            if key == "RightButton" then UI.ToggleCompact() else UI.OpenChronicle() end
        end)
        button:SetScript("OnEnter", function(self)
            local lines = {L("minimap.open"), L("minimap.compact"), L("minimap.drag")}
            if (KH.Chronicle.HasNewAchievements() or KH.Chronicle.HasNewStatistics()) then
                lines[#lines + 1] = L("chronicle.nav.new") .. "  ·  " .. L(KH.Chronicle.HasNewAchievements() and "aw.tip" or "chronicle.nav.tip")
            end
            UI.ShowTooltip(self, KH.displayName, lines)
        end)
        button:SetScript("OnLeave", UI.HideTooltip)
        Minimap:HookScript("OnSizeChanged", function() anchorLauncher(button) end)
    end
    anchorLauncher(button)
    button:SetShown(KH.settings.showMinimapButton ~= false)
end


function UI.RefreshSettings()
    local f = UI.settingsPanel
    if not f then return end
    f.ultra:SetChecked(KronikaAzerothPreferences.ultraCompletionist == true)
    f.dungeon:SetChecked(KH.settings.autoDungeonPlan)
    f.minimap:SetChecked(KH.settings.showMinimapButton ~= false)
    f.recipes:SetChecked(KH.settings.recipeTooltips ~= false)
    f.alerts:SetChecked(KH.settings.alerts ~= false)
    f.sound:SetChecked(KH.settings.alertSound ~= false)
    f.sound:SetEnabled(KH.settings.alerts ~= false)
    f.sound.captionButton:SetEnabled(KH.settings.alerts ~= false)
    f.scaleValue:SetText(string.format("%d%%", math.floor(KH.settings.scale * 100 + .5)))
    f.scaleDown:SetEnabled(KH.settings.scale > UI.MIN_SCALE)
    f.scaleUp:SetEnabled(KH.settings.scale < UI.MAX_SCALE)
    for i, tab in ipairs(f.bookMapTabs) do
        local selected = bookMapModes[i][1] == KH.settings.bookMapMode
        tab:SetEnabled(not selected)
        tab.selected:SetShown(selected)
    end
end

local function createSettingsPanel()
    local f = Skin.Frame("ForeverCompletionistSettings", UI.frame, 51)
    Skin.JournalFrame(f, true)
    f:SetSize(354, 425)
    f:SetPoint("TOPRIGHT", UI.settingsButton, "BOTTOMRIGHT", 0, -6)
    f:SetFrameStrata("DIALOG")
    f:SetClampedToScreen(true)
    f:EnableMouse(true)
    f.TitleText:SetText(L("settings.title"))
    table.insert(UISpecialFrames, "ForeverCompletionistSettings")

    f.ultra = preferenceCheck(f, "Ultra Completionist", 24, -61, 280, setUltraCompletionist)
    local ultraHint = label(f, "GameFontDisableSmall", 47, -83, 282)
    ultraHint:SetText(L("settings.ultra_hint"))
    f.dungeon = preferenceCheck(f, L("settings.dungeon"), 24, -109, 280, KH.SetDungeonPlanAuto)
    local dungeonHint = label(f, "GameFontDisableSmall", 47, -131, 282)
    dungeonHint:SetText(L("settings.dungeon_hint"))

    local scale = label(f, "GameFontHighlightSmall", 26, -167, 162)
    scale:SetText(L("settings.scale"))
    local function stepScale(step)
        local percent = math.floor(KH.settings.scale * 100 + .5)
        UI.SetScale((percent + step) / 100)
    end
    f.scaleDown = button(f, "-", 209, -160, 28, function() stepScale(-5) end, "standard", 13)
    f.scaleUp = button(f, "+", 299, -160, 28, function() stepScale(5) end, "standard", 13)
    f.scaleValue = label(f, "GameFontHighlightSmall", 239, -167, 58)
    f.scaleValue:SetJustifyH("CENTER")

    f.minimap = preferenceCheck(f, L("minimap.show"), 24, -235, 280, function(enabled)
        KH.settings.showMinimapButton = enabled
        UI.RefreshMinimapButton()
    end)
    f.alerts = preferenceCheck(f, L("celebrate.setting"), 24, -264, 280, function(enabled)
        KH.Celebrations.Toggle(enabled)
        UI.RefreshSettings()
    end)
    f.sound = preferenceCheck(f, L("celebrate.sound"), 24, -293, 280, function(enabled)
        KH.settings.alertSound = enabled
    end)

    f.recipes = preferenceCheck(f, L("profession.tooltips"), 24, -322, 280, function(enabled)
        KH.settings.recipeTooltips = enabled
        KH.RecipeTooltip.Update()
    end)
    Skin.Divider(f, 26, -353, 302)
    label(f, "GameFontNormal", 26, -363, 302):SetText(L("books.pins_heading"))
    f.bookMapTabs = {}
    for i, spec in ipairs(bookMapModes) do
        local tab = button(f, L(spec[2]), 26, -384, 100, function()
            KH.settings.bookMapMode = spec[1]
            KH.settings.bookMapModeChosen = true
            KH.Books.RefreshMap()
            UI.RefreshSettings()
        end, "tab", 12)
        selectionMarker(tab)
        f.bookMapTabs[i] = tab
    end
    fitTabRow(f.bookMapTabs, 26, -384, 302, 12)

    local language = label(f, "GameFontHighlightSmall", 26, -203, 162)
    language:SetText(L("settings.language"))
    local current = KH.Locale.Current()
    for _, entry in ipairs(KH.Locale.Languages()) do
        if entry.code == current then
            f.language = button(f, entry.name .. "  ›", 209, -196, 118, function()
                UI.OpenLanguage()
            end, "standard", 11)
            break
        end
    end
    f:SetScript("OnHide", UI.HideTooltip)
    return f
end

function UI.ToggleSettings()
    UI.collectionMenu:Hide()
    UI.collections.recipes.professions:Hide()
    UI.HideTooltip()
    local f = UI.settingsPanel
    if f and f:IsShown() then f:Hide(); return end
    if UI.questCard and UI.questCard:IsShown() then
        if UI.questCard.afterDismiss then return end
        UI.questCard:Hide()
    end
    UI.globalSearch:ClearFocus()
    f = f or createSettingsPanel()
    UI.settingsPanel = f
    UI.RefreshSettings()
    UI.ShowDialog(f)
end

function UI.OpenCompletionMode()
    UI.HideTooltip()
    local f = UI.completionMode
    if not f then
        f = Skin.Frame("ForeverCompletionistCompletionMode", UIParent, 56)
        Skin.JournalFrame(f, true)
        UI.completionMode = f
        table.insert(UISpecialFrames, "ForeverCompletionistCompletionMode")
        f:SetSize(414, 214)
        f:SetPoint("CENTER")
        f:SetFrameStrata("FULLSCREEN_DIALOG")
        f:SetClampedToScreen(true)
        f:EnableMouse(true)
        f.TitleText:SetText(L("mode.title"))
        f.option = CreateFrame("CheckButton", nil, f, "UICheckButtonTemplate")
        f.option:SetSize(26, 26)
        f.option:SetPoint("TOPLEFT", 32, -69)
        local caption = label(f.option, "GameFontNormal", 33, -4, 288)
        caption:SetText("Ultra Completionist")
        local description = label(f, "GameFontHighlight", 65, -102, 315)
        description:SetWordWrap(true)
        description:SetText(L("mode.description"))
        f.save = button(f, L("mode.save"), 280, -170, 100, function()
            setUltraCompletionist(not not f.option:GetChecked())
            f:Hide()
        end, "primary")
        f:SetScript("OnHide", function()
            local prefs = KronikaAzerothPreferences
            if type(prefs.ultraCompletionist) ~= "boolean" then prefs.ultraCompletionist = false end
        end)
    end
    f.option:SetChecked(KronikaAzerothPreferences.ultraCompletionist == true)
    UI.ShowDialog(f)
end

function UI.MaybeOpenCompletionMode()
    if UI.frame:IsShown() and type(KronikaAzerothPreferences.ultraCompletionist) ~= "boolean"
        and not (UI.questCard and UI.questCard.afterDismiss) then
        UI.OpenCompletionMode()
    end
end

function UI.OpenLanguage(afterDismiss)
    local actions = {}
    for _, language in ipairs(KH.Locale.Languages()) do
        local code = language.code
        actions[#actions + 1] = {label = language.name, run = function()
            local changed = code ~= KH.Locale.Current()
            if changed and InCombatLockdown() then
                UI.questCard.feedback:SetText(L("locale.combat"))
                UI.questCard.feedback:Show()
                return
            end
            KronikaAzerothPreferences.locale = code
            if changed then ReloadUI() else UI.questCard:Hide() end
        end}
    end
    local current = KH.Adapter.CurrentZone()
    local zone = current and KH.Adapter.ZoneName(current)
    showCard(L("locale.title"), zone or "WoW: Forever",
        {{title = L("locale.choose"), body = L("locale.hint"), actions = actions}})
    UI.questCard.afterDismiss = afterDismiss
end

local function questAction(q, previous, title, status, height, host, backLabel)
    status = status or questStatus(q)
    local zone = KH.Adapter.QuestZone(q)
    return {
        label = (title or q.name) .. "\n" .. status .. (zone and "  ·  " .. zone or ""),
        detail = true,
        height = height,
        run = function() UI.QuestDetails(KH.Adapter.CardQuest(q.id) or q, previous, nil, host, backLabel) end,
    }
end

local function chainAction(q, previous, index, state, host, selected)
    local action = questAction(q, previous, nil, nil, nil, host)
    local zone = KH.Adapter.QuestZone(q)
    local live = q.status == "active" or q.status == "ready"
    local style = questStyles[q.status]
    action.label = index .. ". " .. q.name
    action.visual = {
        icon = style and style.icon or q.status == "done" and "done" or "quests",
        detail = state .. (zone and "  ·  " .. zone or ""),
        color = live and style.color or selected and questStyles.available.color or nil,
    }
    return action
end

function UI.ChooseDestination(previous, host, search, page)
    if InCombatLockdown() then print(L("quest.open_after_combat")); return end
    search = search or ""
    local list = KH.QuestProgress.Destinations(search)
    local pages = math.max(1, math.ceil(#list / ROWS))
    page = math.max(1, math.min(page or 1, pages))
    local function reopen() UI.ChooseDestination(previous, host, search, page) end
    local actions = {}
    local current = KH.Adapter.CurrentZone()
    for i = (page - 1) * ROWS + 1, math.min(#list, page * ROWS) do
        local destination = list[i]
        actions[#actions + 1] = {
            label = destination.name, visual = {icon = destination.id == current and "pin" or "zone"},
            run = function() UI.OpenPreparation(destination.id, reopen, host, {picker = reopen}) end,
        }
    end
    showCard(L("prep.title"), L("prep.choose"), {{
        body = #list == 0 and L("search.no_matches") or nil, actions = actions,
    }}, previous, {
        index = page, total = pages,
        change = function(delta) UI.ChooseDestination(previous, host, search, page + delta) end,
    }, nil, nil, nil, {host = host, search = {
        label = L("zone.search"), text = search,
        change = function(text) UI.ChooseDestination(previous, host, text, 1) end,
    }})
end

function UI.OpenPreparation(area, previous, host, options)
    if InCombatLockdown() then print(L("quest.open_after_combat")); return end
    local adapter, progress = KH.Adapter, KH.QuestProgress
    local ready, err = adapter.Ready()
    if not ready then print(err); return end
    if not area or area == "" then return UI.ChooseDestination(previous, host) end
    if type(area) == "string" then
        local matches = progress.Destinations(area)
        local match = #matches == 1 and matches[1]
        for _, zone in ipairs(matches) do if zone.name:lower() == area:lower() then match = zone end end
        if not match then return UI.ChooseDestination(previous, host, area) end
        area = match.id
    end
    if not progress.HasDestination(area) then return UI.ChooseDestination(previous, host) end
    options = options or {}
    local name = adapter.TravelZones()[area]
    if not adapter.TravelRoutes(area) then
        local waiting = showCard(L("prep.title"), name, {{body = L("prep.loading")}},
            previous, nil, nil, nil, nil, {host = host})
        local request = {}
        waiting.travelRequest = request
        adapter.WithTravelIndex(function(index, message)
            if request ~= waiting.travelRequest or not waiting:IsShown() or (host and not host:IsShown()) then return end
            if not index then
                showCard(L("prep.title"), name, {{body = message}}, previous, nil, nil, nil, nil, {host = host})
                return
            end
            UI.OpenPreparation(area, previous, host, options)
        end)
        return
    end
    local sections = {}
    local picker = options.picker or function() UI.ChooseDestination(previous, host) end
    local tabs = {{label = name, icon = "pin", selected = true}, {label = L("prep.change"), icon = "search", run = picker}}
    local plan = options.plan or progress.Preparation(area)
    local perPage = 8
    local pages = math.max(1, math.ceil(plan.count / perPage))
    local page = math.max(1, math.min(options.page or 1, pages))
    local function reopen() UI.OpenPreparation(area, previous, host, {picker = picker, page = page}) end
    local function condition(q)
        local label, extra = adapter.CompletionCondition(q)
        return extra and (label .. " · " .. extra) or label
    end
    local function action(row)
        local q, step = row.quest, row.steps[1]
        local start, finish, objective = adapter.TravelDirections(q, area, row.route)
        if start then start = start:gsub("^NPC · ", "") end
        if finish then finish = finish:gsub("^NPC · ", "") end
        local lines = {}
        if q.status == "ready" then
            lines[1] = finish or L("quest.no_finish")
        else
            local route = start or L("quest.no_start")
            if finish and finish ~= start then route = route .. "\n›  " .. finish end
            lines[1] = route
            if row.objective then lines[#lines + 1] = L("prep." .. row.objective)
            elseif objective and objective ~= "" then lines[#lines + 1] = L("prep.objective", objective) end
        end
        if step then
            -- Cortello's Riddle and Heroes of Old reuse titles across stages.
            local counts = {[q.name] = 1}
            for _, link in ipairs(row.steps) do counts[link.name] = (counts[link.name] or 0) + 1 end
            local function title(link)
                return counts[link.name] > 1 and (link.name .. " #" .. link.id) or link.name
            end
            local path = {KH.NextStep.RequiredQuest(step, title(step)) or L("prep.first", title(step), condition(step))}
            for i = 2, #row.steps do path[#path + 1] = title(row.steps[i]) end
            lines[1] = L("prep.later", lines[1])
            table.insert(lines, 1, table.concat(path, "  ›  "))
        elseif q.status ~= "available" then
            lines[#lines + 1] = condition(q)
        end
        local item = questAction(step or q, reopen, nil, nil, nil, host, L("prep.title"))
        item.label = q.name
        item.visual = {icon = q.status == "unknown" and "quests" or q.status, detail = table.concat(lines, "\n")}
        return item
    end
    local offset = 0
    for _, key in ipairs({"available", "log", "blocked", "optional", "unknown"}) do
        local rows = plan[key]
        local actions = {}
        for i = math.max(1, (page - 1) * perPage + 1 - offset), math.min(#rows, page * perPage - offset) do
            actions[#actions + 1] = action(rows[i])
        end
        if #actions > 0 then addSection(sections, L("prep." .. key) .. "  ·  " .. #rows, nil, actions) end
        offset = offset + #rows
    end
    if plan.count == 0 then addSection(sections, name, L("prep.empty")) end
    local card = showCard(L("prep.title"), L("prep.scope", name, plan.count), sections, previous, {
        index = page, total = pages, change = function(delta)
            UI.OpenPreparation(area, previous, host, {picker = picker, page = page + delta})
        end,
    }, nil, nil, tabs, {host = host})
    card.refreshQuestStep = function(current)
        local updated = progress.Preparation(area, current)
        if updated.signature == plan.signature then return end
        local scroll = card.scroll:GetVerticalScroll()
        UI.OpenPreparation(area, previous, host, {picker = picker, page = page, plan = updated})
        card.scroll:SetVerticalScroll(math.min(scroll, card.scroll:GetVerticalScrollRange()))
    end
end

function UI.OpenChronicleZone(host, area, filter, page)
    if InCombatLockdown() then return end
    local summary = UI.summary
    if not summary or summary.zoneID ~= area then summary = KH.Adapter.Scan(area) end
    if not summary then return end
    filter = filter or "remaining"
    local rows = KH.Core.Filter(summary, filter)
    local pages = math.max(1, math.ceil(#rows / ROWS))
    page = math.max(1, math.min(page or 1, pages))
    local function reopen() UI.OpenChronicleZone(host, area, filter, page) end
    local actions, tabs = {}, {}
    for _, spec in ipairs({{"remaining", "quest.remaining", "available"},
        {"ready", "quest.ready_filter", "ready"}, {"all", "quest.all", "quests"}}) do
        local key = spec[1]
        tabs[#tabs + 1] = {label = L(spec[2]), icon = spec[3], selected = filter == key,
            run = function() UI.OpenChronicleZone(host, area, key, 1) end}
    end
    for index = (page - 1) * ROWS + 1, math.min(page * ROWS, #rows) do
        local q = rows[index]
        local status, icon = questStatus(q)
        local name = string.format("[%s] %s", q.level and q.level > 0 and q.level or "?", q.name)
        local action = questAction(q, reopen, name, status, nil, host, L("chronicle.back_quests"))
        action.label = name
        action.visual = {icon = icon == "excluded" and "blocked" or icon, detail = status}
        actions[#actions + 1] = action
    end
    local sections = {{body = #actions == 0 and L("quest.empty_category") or nil, actions = actions}}
    if KH.QuestProgress.HasDestination(area) then
        tabs[#tabs + 1] = {label = L("prep.title"), icon = "pin",
            run = function() UI.OpenPreparation(area, reopen, host) end}
    end
    showCard(summary.zoneName, L("chronicle.zone_quests"), sections,
        function() KH.Chronicle.ShowDashboard(host) end, {
            index = page, total = pages,
            change = function(delta) UI.OpenChronicleZone(host, area, filter, page + delta) end,
        }, nil, nil, tabs, {host = host, backLabel = L(KH.settings.chronicleView == "achievements"
            and "aw.title" or "chronicle.back_overview")})
end

local questPins = {
    entrance = {pin = "pin.entrance", icon = "dungeon", color = {.86, .65, .98}},
    portal = {pin = "pin.portal", icon = "raids", color = {.63, .82, 1}},
    landmark = {pin = "pin.landmark", icon = "pin", color = {.99, .82, .46}},
    approach = {pin = "pin.approach", icon = "zone", color = {.86, .65, .98}},
    objective = {pin = "pin.objective", icon = "active", color = questStyles.active.color},
    pickup = {pin = "pin.pickup", icon = "available", color = questStyles.available.color},
    finish = {pin = "pin.finish", icon = "ready", color = questStyles.ready.color},
    both = {pin = "pin.both", icon = "available", color = questStyles.available.color},
}

local function waypointActions(points, text, closeOnSuccess, host, role)
    if #points == 0 then return nil end
    return {{label = text or L("map.waypoint"), map = true, visual = questPins[role], run = function()
        local placed, reason = KH.Compendium.OpenMap(points)
        local card = host and currentPage(host) or UI.questCard
        card.feedback:SetText(reason == "combat" and L("map.combat") or L("map.failed"))
        card.feedback:SetShown(not placed)
        if placed and closeOnSuccess and not host then card:Hide() end
    end}}
end

local function addLocation(sections, title, text, points, host, role)
    local actions = waypointActions(points, text, nil, host, role)
    if actions then addSection(sections, title, nil, actions)
    else addSection(sections, title, text) end
end

local function addQuestRoute(sections, q, host)
    local routes = KH.QuestRoutes[q.id]
    local route = routes and routes[q.status]
    if not route or (q.status == "available" and q.firstTurnIn and q.progressStatus == "done") then return end
    local lines, actions = {L(route.hint)}, {}
    if #route.points > 0 then
        local map, zone = KH.Adapter.UiMap(route.area), KH.Adapter.ZoneName(route.area)
        for _, point in ipairs(route.points) do
            local role, name, x, y = unpack(point)
            local label = ("%s · %s %.1f, %.1f"):format(name, zone, x, y)
            if map then
                local pin = {map = map, x = x, y = y, title = label .. " · " .. q.name}
                actions[#actions + 1] = waypointActions({pin}, label, nil, host, role)[1]
            else
                lines[#lines + 1] = L(questPins[role].pin) .. " · " .. label
            end
        end
    end
    addSection(sections, L("route.title"), lines, actions)
end

-- Shared card layout and navigation for pages loaded after UI.lua.
UI.Cards = {Show = showCard, AddSection = addSection, AddLocation = addLocation, QuestAction = questAction}

function UI.OpenReputations(host)
    if InCombatLockdown() then
        print(KH.displayName .. " · " .. L("rep.combat"))
        return
    end
    if host then
        if host.album.panel.page then host.album.panel.page:Hide() end
        host.album.selectCategory("reputations")
    else
        UI.RenderReputations()
    end
end

-- Only quest details use the full Chronicle page. Factions share the category panel.
function UI.RenderReputations(host, selected, offset, filter, listOffset)
    if InCombatLockdown() then return end
    local panel = host and host.album.panel
    local rep, sections = KH.Reputations, {}
    local icon = C_Item and C_Item.GetItemIconByID or GetItemIcon
    local featured, other = rep.List()
    local title, subtitle = L("rep.title"), L("rep.intro")
    local previous, card, tabs
    filter = filter or "all"
    local function open(id, scroll)
        UI.RenderReputations(host, id, scroll, filter, listOffset)
    end
    local function summary(row)
        local rank = rep.ranks[row.rank] or L("rep.unknown")
        if row.total then return rank .. "   ·   " .. row.done .. " / " .. row.total end
        return rank
    end
    local function list(rows)
        local actions = {}
        for _, row in ipairs(rows) do
            local id = row.id
            local marker = row.percent and (row.percent .. "% ›") or "›"
            actions[#actions + 1] = {label = row.name .. "   ·   " .. summary(row),
                visual = {icon = row.rank == 8 and "done" or "reputations", marker = marker, percent = row.percent,
                    texture = row.rank ~= 8 and row.guide and icon and icon(row.guide.emblem)},
                run = function()
                    listOffset = card.scroll:GetVerticalScroll()
                    open(id)
                end}
        end
        return actions
    end
    local current
    for _, group in ipairs({featured, other}) do
        for _, row in ipairs(group) do if row.id == selected then current = row end end
    end
    if not current then
        selected = nil
        tabs = {}
        for _, spec in ipairs({{"all","overall"}, {"world","zone"}, {"pvp","held"},
            {"raids","dungeon"}, {"cities","mounts"}, {"more","books"}}) do
            local key = spec[1]
            tabs[#tabs + 1] = {label = L("rep." .. key), icon = spec[2], selected = filter == key,
                run = function() UI.RenderReputations(host, nil, nil, key) end}
        end
        local visible = {}
        for _, row in ipairs(featured) do
            if filter == "all" or filter == row.guide.group then visible[#visible + 1] = row end
        end
        addSection(sections, L("rep.guides") .. "  ·  " .. #visible, nil, list(visible))
        if filter == "all" or filter == "more" then
            addSection(sections, L("rep.others"), L("rep.scope"), list(other))
        end
    else
        local guide, vendor = current.guide, current.vendor
        title, subtitle = current.name, L("rep.title")
        previous = function() open(nil, listOffset) end
        local hint = current.rank == 8 and L("rep.maximum")
            or current.total and L("rep.next", current.total - current.done, rep.ranks[current.rank + 1])
        addSection(sections, summary(current), hint, nil, {icon = current.rank == 8 and "done" or "reputations",
            progress = current.total and current.done / current.total or current.rank == 8 and 1 or nil})
        local quests = {}
        local function returnToFaction()
            if host then KH.Chronicle.ShowDashboard(host) else open(selected) end
        end
        for _, record in ipairs(KH.Adapter.ReputationQuests(selected)) do
            local q = record.quest
            quests[#quests + 1] = questAction(q, returnToFaction,
                q.name .. "   ·   +" .. record.points, nil, nil, host, current.name)
        end
        addSection(sections, L("rep.active"), nil, quests)
        if guide and guide.native then
            local earning = L(guide.native == "Skyborne" and "rep.sky" or "rep.city")
            addSection(sections, L("rep.how"), {earning, L("mounts.source." .. guide.hint)})
        elseif guide or rep.otherHints[selected] then
            addSection(sections, L("rep.how"), L("rep." .. (guide and guide.hint or rep.otherHints[selected])))
        end
        if vendor then
            local location = vendor.title .. "  ·  " .. vendor.zone
            if vendor.map then location = location .. (" %.1f, %.1f"):format(vendor.x, vendor.y) end
            addLocation(sections, L("rep.vendor"), location, vendor.map and {vendor} or {}, panel)
        end
        if not guide then
            addSection(sections, L("rep.rewards"), L("rep.noItems"))
        else
            addSection(sections, L("rep.rewards") .. "  ·  " .. #guide.rewards, L("rep.note"))
            local function jump(label, index, iconKey)
                return {label = label, icon = iconKey, selected = false, run = function()
                    local y = index and card.sections[index].offset or 0
                    card.scroll:SetVerticalScroll(math.min(y, card.scroll:GetVerticalScrollRange()))
                end}
            end
            if #guide.rewards > 18 then tabs = {jump(L("rep.top"), nil, "overall")} end
            local actions, last
            for _, item in ipairs(guide.rewards) do
                local rank, id, name = unpack(item)
                if rank ~= last then
                    local heading
                    if rank == -1 then
                        heading = L("rep.unconfirmed")
                    elseif rank == 0 then
                        heading = L("rep.exchange")
                    elseif rep.NativeRiding(guide) then
                        heading = L("rep.native")
                    else
                        local left = rep.Remaining(current, rank)
                        local state = left == 0 and L("rep.unlocked") or left and L("rep.short", left) or L("rep.unknown")
                        heading = rep.ranks[rank] .. "  ·  " .. state
                    end
                    actions, last = {}, rank
                    sections[#sections + 1] = {title = heading, actions = actions}
                    if tabs then
                        tabs[#tabs + 1] = jump(rep.ranks[rank] or L("rep.unknownRank"), #sections, "pin")
                    end
                end
                local label = item.level and (name .. "   ·   " .. L("rep.level", item.level)) or name
                actions[#actions + 1] = {label = label, rewardItem = id,
                    visual = {icon = "available", texture = icon and icon(id) or "Interface\\Icons\\INV_Misc_Bag_10",
                        detail = item.quest and L("rep.quest", item.quest) or item.source},
                    run = function()
                        if SetItemRef then SetItemRef("item:" .. id, "[" .. name .. "]", "LeftButton") end
                    end}
            end
        end
    end
    card = showCard(title, panel and current and "" or subtitle, sections, previous, nil, nil, nil, tabs,
        {host = panel, embedded = panel ~= nil})
    if offset then card.scroll:SetVerticalScroll(math.min(offset, card.scroll:GetVerticalScrollRange())) end
    card.refreshReputations = function() open(selected, card.scroll:GetVerticalScroll()) end
end

function UI.RefreshReputations()
    local function refresh(card)
        if card and card:IsVisible() and card.refreshReputations then card.refreshReputations() end
    end
    refresh(UI.questCard)
    if UI.ChronicleVisible() then refresh(UI.chronicle.album.panel.page) end
end

local function storyTitle(story)
    local translated = KH.Locale.Content("stories", story.key, story)
    return translated and translated.title or story.title .. " · Polski"
end

function UI.QuestDetails(q, previous, context, host, backLabel, visit)
    local adapter = KH.Adapter
    if not visit and host and host.stories and host.stories:IsVisible() then
        visit = host.stories.visit
        if visit then backLabel = L("chronicle.back_quest") end
    end
    local status = questStatus(q)
    local zone = adapter.QuestZone(q) or "WoW: Forever"
    if context then zone = context .. " › " .. zone end
    local level = q.level and q.level > 0 and q.level or "?"
    local meta = {zone}
    if q.level ~= nil then meta[#meta + 1] = "[" .. level .. "]" end
    if not visit then meta[#meta + 1] = status end
    meta[#meta + 1] = "#" .. q.id
    if q.requiredLevel and q.requiredLevel > 0 then meta[#meta + 1] = L("quest.min_level") .. q.requiredLevel end
    local detail = adapter.Details(q)
    local lore = KH.QuestLore[q.id]
    local entry = KH.Locale.Content("quests", q.id, lore)
    local polish = KH.Locale.Current() == "plPL"
    local translation = polish and KH.Compendium.PolishQuest(q.id, playerName())
    local note = polish and KH.QuestNotes[q.id]
    local chapter = not entry and KH.QuestStories.contextByQuest[q.id]
        and KH.StoryJournal.Context(q.id, adapter.Snapshot())
    local goal = entry and entry.tip or translation and translation.summary
    if lore and lore.placement and (q.status == "ready" or q.status == "done") then goal = nil end
    local sections = {}
    local back = function() UI.QuestDetails(adapter.CardQuest(q.id) or q, previous, context, host, backLabel, visit) end
    if q.firstTurnIn and q.group == "main" then
        local body = q.progressStatus == "done" and L("mode.done_once") or L("mode.first_pending")
        local actions
        if q.firstTurnInManual or not q.firstTurnInDone then
            actions = {{label = L(q.firstTurnInManual and "mode.undo" or "mode.mark"), run = function()
                if adapter.SetFirstTurnIn(q.id, not q.firstTurnInManual) then KH.Refresh(true) end
                back()
            end}}
        end
        addSection(sections, L("mode.first_title"), body, actions)
    end
    local snapshot
    local function addRelations(relations)
        for _, relation in ipairs(relations) do
            snapshot = snapshot or adapter.Snapshot()
            local actions = {}
            for _, id in ipairs(relation.ids) do
                local related = adapter.CardQuest(id, snapshot)
                if related then actions[#actions + 1] = questAction(related, back, nil, nil, nil, host) end
            end
            addSection(sections, relation.title, nil, actions)
        end
    end
    local function addQuestContext()
        if entry then
            addSection(sections, L("quest.context"), entry.description)
        elseif chapter then
            addSection(sections, L("quest.story_context"), chapter.text)
        elseif note then
            addSection(sections, L("quest.context"), note)
        end
    end
    local skipped = skippedBreadcrumb(q)
    local nextStep, unlock = KH.NextStep.Quest(q, detail)
    local hint = KH.NextStep.JedigaHint(q)
    if unlock then
        local actions = {}
        for i, step in ipairs(unlock) do
            actions[i] = chainAction(step, back, i, questStatus(step), host)
        end
        addSection(sections, L("chain.unlock_order"), hint, actions)
    elseif hint then
        addSection(sections, L("quest.jediga_title"), hint)
    end
    if skipped then
        addSection(sections, L("quest.conditions"), detail.requirements)
        addRelations(detail.followups)
    end
    if not skipped and not unlock then addQuestRoute(sections, q, host) end
    if q.status ~= "ready" and not unlock then addQuestContext() end
    local start = table.concat(detail.start, "\n")
    local finish = table.concat(detail.finish, "\n")
    local sameEndpoint = start ~= "" and start == finish
    local canTake = not skipped and q.status ~= "ready" and q.status ~= "done" and q.status ~= "active"
    local guidedStart = lore and lore.pickupGuide
    local showPickup = not skipped and not unlock and not sameEndpoint and not guidedStart
        and (not lore or not lore.maulItem or canTake)
    -- Keep both destinations together on the journal page. Missing map
    -- data, special pickup instructions and shared endpoints retain the
    -- ordinary sections so their guidance is never lost.
    local paired = visit and showPickup and start ~= "" and finish ~= ""
        and #detail.waypoints.start > 0 and #detail.waypoints.finish > 0
    local function turnIn()
        if paired then
            local pickup = waypointActions(detail.waypoints.start, start, nil, host, "pickup")[1]
            local delivery = waypointActions(detail.waypoints.finish, finish, nil, host, "finish")[1]
            pickup.destination = start:gsub(" — ", "\n")
            delivery.destination = finish:gsub(" — ", "\n")
            local locations = canTake and {pickup, delivery} or {delivery, pickup}
            addSection(sections, L("journal.map"), nil, locations)
            return
        end
        local heading = sameEndpoint and canTake and L("quest.start_and_finish") or L("quest.finish")
        local points = sameEndpoint and #detail.waypoints.finish == 0 and detail.waypoints.start or detail.waypoints.finish
        addLocation(sections, heading, finish ~= "" and finish or L("quest.no_finish"), points, host,
            sameEndpoint and canTake and "both" or "finish")
    end
    if q.status == "ready" then turnIn() end
    local steps = {}
    if goal then
        steps[#steps + 1] = goal
    else
        for _, line in ipairs(detail.goals) do steps[#steps + 1] = line end
    end
    for _, line in ipairs(detail.objectives) do steps[#steps + 1] = line end
    local stepsTitle = (q.status == "ready" or q.status == "done") and L("quest.objective") or L("quest.steps")
    local approach = lore and lore.approach
    if approach and approach.entrance then
        if q.status == "done" or (q.status == "ready" and not approach.turnInInside) then
            approach = nil
        elseif approach.hint and q.status ~= "active" then
            table.insert(steps, 1, L(approach.hint))
        end
    end
    local map = approach and adapter.UiMap(approach.area)
    local label = lore and lore.firstStop and L(lore.firstStop.label) or map and L("map.objective")
    if lore and lore.placement then label = L(lore.placement.sources) end
    local actions = waypointActions(detail.waypoints.objectives, label, nil, host, "objective")
    if detail.waypoints.placements then
        actions = actions or {}
        for _, point in ipairs(detail.waypoints.placements) do
            actions[#actions + 1] = waypointActions({point}, point.title, nil, host, "objective")[1]
        end
    end
    if map then
        local label = L(approach.label or "map.approach")
        local trail = waypointActions({
            {map = map, x = approach.x, y = approach.y, title = label .. " · " .. q.name},
        }, label, nil, host, approach.entrance and "entrance" or approach.label and "objective" or "approach")
        actions = actions or {}
        table.insert(actions, 1, trail[1])
    end
    if unlock then
        -- Show the destination as a preview. The actionable links above
        -- take the player to the current step and its own waypoints.
        local later = {}
        if start ~= "" then later[#later + 1] = start end
        if finish ~= "" and not sameEndpoint then later[#later + 1] = "›  " .. finish end
        addSection(sections, L("chain.after_unlock"), later)
        addSection(sections, L("quest.objective"), steps)
        addQuestContext()
    elseif not skipped then
        addSection(sections, stepsTitle, #steps > 0 and steps or L("quest.no_objective"), actions)
    end
    if guidedStart and canTake and not unlock then
        local points = detail.waypoints.start
        local controls = {}
        if lore.searchAreas and TomTom and type(TomTom.AddWaypoint) == "function" then
            controls = waypointActions(points, L("map.mark_search_areas"), nil, host, "pickup") or {}
        end
        for _, point in ipairs(points) do
            local action = waypointActions({point}, point.title, nil, host, "pickup")
            controls[#controls + 1] = action[1]
        end
        addSection(sections, L(lore.searchAreas and "quest.search_areas" or "quest.unlock_steps"), nil, controls)
    end
    if q.status == "ready" then addQuestContext() elseif not skipped and not unlock then turnIn() end
    if showPickup and not paired then
        addLocation(sections, L("quest.start"), start ~= "" and start or L("quest.no_start"),
            detail.waypoints.start, host, "pickup")
    end
    local loaded = KH.QuestRewards.Loaded(q.id)
    local initialText, pendingItems = KH.QuestRewards.Text(q.id, loaded)
    local reward = {title = L("reward.title"), body = initialText,
        visual = {itemIcon = "Interface\\Icons\\INV_Misc_Bag_10", color = {.80, .57, .22}}}
    sections[#sections + 1] = reward
    if translation then addSection(sections, L("quest.localized_text"), translation.description) end
    local navigation = {}
    if KH.QuestProgress.HasChain(adapter.ChainLinks(q.id), adapter.ReverseChainLinks(q.id)) or adapter.ChainIndexPending() then
        navigation[#navigation + 1] = {label = L("chain.full"), run = function() UI.OpenChain(q.id, back, host) end}
    end
    for _, story in ipairs(KH.QuestStories.byQuest[q.id] or {}) do
        if not (host and host.stories and KH.settings.chronicleView == "stories" and host.stories.key == story.key) then
            navigation[#navigation + 1] = {label = L("lore.story_prefix") .. storyTitle(story),
                run = function() UI.OpenStory(story, back, host, L("chronicle.back_quest")) end}
        end
    end
    addSection(sections, L("chain.navigation"), nil, navigation)
    if not unlock then
        if not skipped then addSection(sections, L("quest.conditions"), detail.requirements) end
        addRelations(detail.prerequisites)
    end
    if not skipped then addRelations(detail.followups) end
    if not skipped and (q.status == "blocked" or q.status == "excluded") then
        local _, extra, references = adapter.CompletionCondition(q)
        local actions = {}
        for _, id in ipairs(references or {}) do
            if id ~= q.id and q.reason ~= "NO_PREQUESTSINGLE" and q.reason ~= "NO_PREQUESTGROUP" then
                local related = adapter.CardQuest(id)
                if related then actions[#actions + 1] = questAction(related, back, nil, nil, nil, host) end
            end
        end
        if extra ~= q.explanation then addSection(sections, L("quest.condition_details"), extra, actions)
        else addSection(sections, L("quest.condition_related"), nil, actions) end
    end
    if entry then
        addSection(sections, L("quest.description_source"), entry.source or "https://www.wowhead.com/forever/quest=" .. q.id)
    end
    if translation then addSection(sections, L("quest.translation_source"), translation.source) end
    if note and not entry and not chapter then addSection(sections, L("quest.note_source"), L("quest.forever_source")) end
    local subtitle = table.concat(meta, "  ·  ")
    local presentation = {host = host, backLabel = backLabel, nextStep = nextStep}
    if visit then
        presentation.host = KH.StoryJournal.QuestPane(host, visit)
        presentation.embedded, presentation.visit = true, visit
    end
    local card, pageTop = showCard(q.name, subtitle, sections, previous, nil, q, nil, nil, presentation)
    card.refreshQuestStep = function(snapshot, bagsOnly)
        -- Avoid rebuilding the quest snapshot for unrelated loot.
        if bagsOnly and KH.NextStep.Quest(q, detail) == presentation.nextStep then return end
        local current = adapter.CardQuest(q.id, snapshot)
        if current and (current.status ~= q.status or current.reason ~= q.reason
            or KH.NextStep.Quest(current, detail, snapshot) ~= presentation.nextStep) then
            local scroll = card.scroll:GetVerticalScroll()
            UI.QuestDetails(current, previous, context, host, backLabel, visit)
            card.scroll:SetVerticalScroll(math.min(scroll, card.scroll:GetVerticalScrollRange()))
        end
    end
    card.refreshQuestRewards = function(confirmed, itemID)
        if itemID and not pendingItems[itemID] and not pendingItems.any then return end
        loaded = confirmed or loaded or KH.QuestRewards.Loaded(q.id)
        local body, previousItems = nil, pendingItems
        body, pendingItems = KH.QuestRewards.Text(q.id, loaded)
        KH.QuestRewards.RequestItems(pendingItems, previousItems)
        if body ~= reward.body then
            reward.body = body
            drawCardContents(card, q.name, subtitle, sections, nil, presentation, pageTop)
        end
    end
    KH.QuestRewards.RequestItems(pendingItems)
    if not loaded and C_QuestLog and C_QuestLog.RequestLoadQuestByID then
        C_QuestLog.RequestLoadQuestByID(q.id)
    end
end

function UI.RefreshQuestRewards(id, confirmed, itemID)
    local function refresh(card)
        if card and card:IsShown() and card.refreshQuestRewards and (not id or card.quest.id == id) then
            card.refreshQuestRewards(confirmed, itemID)
        end
    end
    refresh(UI.questCard)
    if UI.ChronicleVisible() then refresh(currentPage(UI.chronicle)) end
end

function UI.OpenChain(id, previous, host, returnID, snapshot)
    local adapter = KH.Adapter
    if adapter.ChainIndexPending() then
        local frame = showCard(L("chain.title"), "WoW: Forever", {{
            title = L("chain.loading_title"), body = L("chain.loading"),
        }}, previous, nil, nil, nil, nil, {host = host})
        local request = {}
        frame.chainRequest = request
        adapter.WithChainIndex(function()
            if frame.chainRequest == request and frame:IsShown() and (not host or host:IsShown()) then
                UI.OpenChain(id, previous, host)
            end
        end)
        return
    end
    snapshot = snapshot or adapter.Snapshot()
    local rows, position, limited, cycle = KH.QuestProgress.Chain(id, snapshot)
    if not position then return end
    local sections, actions = {}, {}
    local live, focus = {}, nil
    local quests = {}
    for _, row in ipairs(rows) do quests[row.quest.id] = row.quest end
    local links = adapter.ChainLinks(id)
    local function prerequisiteText(ids)
        local list = {}
        for _, prerequisiteID in ipairs(ids or {}) do
            local q = quests[prerequisiteID]
            if q then list[#list + 1] = q.name .. " (" .. L("status." .. q.status) .. ")" end
        end
        if #list > 0 then return table.concat(list, "\n") end
    end
    addSection(sections, L("chain.one_prerequisite"), prerequisiteText(links.one))
    addSection(sections, L("chain.all_prerequisites"), prerequisiteText(links.all))
    addSection(sections, L("chain.active_prerequisite"), prerequisiteText({links.active}))
    addSection(sections, L("chain.active_or_done"), prerequisiteText({links.enabling}))
    for i, row in ipairs(rows) do
        local q = row.quest
        if q.status == "active" or q.status == "ready" then
            live[#live + 1] = i
            if i == position then focus = i end
        end
        local state = adapter.CompletionCondition(q)
        if i == position then state = L("chain.current_prefix") .. state end
        if row.optional then state = L("chain.optional_prefix") .. state end
        local start = adapter.StartZone(q)
        if start and start ~= adapter.QuestZone(q) then state = state .. L("chain.starts_in") .. start end
        local function reopen() UI.OpenChain(id, previous, host, q.id) end
        actions[i] = chainAction(q, reopen, i, state, host, i == position)
    end
    if limited then addSection(sections, L("chain.scope_title"), L("chain.limit")) end
    if cycle then addSection(sections, L("chain.order_title"), L("chain.cycle")) end
    addSection(sections, L("chain.steps_title"), #rows == 1 and L("chain.no_other_steps") or nil, actions)
    -- Selected is the card we came from. Several branches can be in the
    -- log at once, so let the player visit each without reordering the list.
    focus = focus or live[1] or position
    if returnID then
        for i, row in ipairs(rows) do if row.quest.id == returnID then focus = i; break end end
    end
    local card, tabs
    local function jump(index, opening)
        focus = index
        local button = card.actions[index]
        if opening and button.offset + button:GetHeight() + 15 <= card.scroll:GetHeight() then return end
        card.scroll:SetVerticalScroll(math.min(button.offset, card.scroll:GetVerticalScrollRange()))
    end
    if #live > 0 and (#live > 1 or live[1] ~= position) then
        tabs = {
            {label = L("chain.jump_log", #live), icon = "active", run = function()
                for _, index in ipairs(live) do if index > focus then return jump(index) end end
                jump(live[1])
            end},
            {label = L("chain.jump_selected", position), icon = "pin", run = function() jump(position) end},
        }
    end
    card = showCard(rows[position].quest.name, L("chain.position_prefix") .. position .. L("pagination.of") .. #rows,
        sections, previous, nil, nil, nil, tabs, {host = host})
    if returnID or #live > 0 then jump(focus, true) end
    card.refreshQuestStep = function(current)
        current = current or adapter.Snapshot()
        if current.signature == snapshot.signature then return end
        -- A turn-in elsewhere must not move this list under the cursor.
        local scroll = card.scroll:GetVerticalScroll()
        local changed = false
        for _, row in ipairs(rows) do
            local key = row.quest.id
            if snapshot.active[key] ~= current.active[key] or snapshot.completed[key] ~= current.completed[key] then
                changed = true
                break
            end
        end
        UI.OpenChain(id, previous, host, nil, current)
        if not changed then card.scroll:SetVerticalScroll(math.min(scroll, card.scroll:GetVerticalScrollRange())) end
    end
end

local function conditionText(q, snapshot)
    local adapter = KH.Adapter
    local label, extra, references = adapter.CompletionCondition(q)
    if extra then return label .. "\n" .. extra, 56 end
    for _, id in ipairs(references or {}) do
        local prerequisite = id > 0 and adapter.CardQuest(id, snapshot)
        if prerequisite and (prerequisite.status ~= "done" or q.status == "excluded") then
            local place = adapter.StartZone(prerequisite) or adapter.QuestZone(prerequisite)
            return label .. "\n" .. prerequisite.name .. (place and " · " .. place or ""), 56
        end
    end
    return label
end

function UI.OpenCompletion(summary, view, page, previous)
    summary = summary or UI.summary
    if not summary then return end
    local adapter = KH.Adapter
    local gaps = KH.Core.Filter(summary, "remaining")
    local missed = KH.QuestProgress.Missed(summary)
    local rows = view == "missed" and missed or gaps
    local pages = math.max(1, math.ceil(#rows / ROWS))
    page = math.min(pages, math.max(1, page or 1))
    local sections = {}
    local counts = L(summary.ultraCompletionist and "mode.counts" or "completion.counts")
    addSection(sections, L("completion.progress"), string.format(counts, summary.done, summary.total, #gaps), {
        {label = L("completion.missing_prefix") .. #gaps .. ")", run = function() UI.OpenCompletion(summary, nil, 1, previous) end},
        {label = L("completion.missed_prefix") .. #missed .. ")", run = function() UI.OpenCompletion(summary, "missed", 1, previous) end},
    })
    if not summary.loaded or summary.unknown > 0 then
        addSection(sections, L("completion.unverified"), L("completion.incomplete"))
    end
    local function reopen()
        UI.OpenCompletion(adapter.Scan(summary.zoneID) or summary, view, page, previous)
    end
    local snapshot = adapter.Snapshot()
    local actions = {}
    for i = (page - 1) * ROWS + 1, math.min(#rows, page * ROWS) do
        local q = rows[i]
        local meta, height = conditionText(q, snapshot)
        actions[#actions + 1] = questAction(q, reopen, nil, meta, height)
    end
    local title = view == "missed" and L("completion.missed") or L("completion.title")
    local empty = view == "missed" and L("completion.no_missed")
        or L(summary.ultraCompletionist and "mode.no_remaining" or "completion.no_remaining")
    addSection(sections, title, #rows == 0 and empty or nil, actions)
    showCard(title, summary.zoneName .. L("pagination.inline_prefix") .. page .. L("pagination.of") .. pages, sections, previous, {
        index = page, total = pages,
        change = function(delta) UI.OpenCompletion(summary, view, page + delta, previous) end,
    })
end

local function chapterQuests(chapter, snapshot, reopen, host)
    local actions = {}
    local adapter = KH.Adapter
    for _, id in ipairs(chapter.quests or {}) do
        local q = adapter.CardQuest(id, snapshot)
        if q then
            local action = questAction(q, reopen, nil, nil, nil, host, host and L("chronicle.back_chapter"))
            if host then
                local detail, status = questStatus(q)
                local zone = adapter.QuestZone(q)
                action.label = q.name
                action.visual = {icon = status, detail = zone and (detail .. "  ·  " .. zone) or detail}
            end
            actions[#actions + 1] = action
        end
    end
    return actions
end

local function addChapters(sections, chapters, reopen)
    local snapshot = KH.Adapter.Snapshot()
    for _, chapter in ipairs(chapters) do
        addSection(sections, chapter.title, chapter.text, chapterQuests(chapter, snapshot, reopen))
    end
end

local function openReader(guide, host, options)
    local chapters = guide.chapters
    local sources = guide.sources or {}
    local copy = {options.title}
    for _, chapter in ipairs(chapters) do
        copy[#copy + 1] = chapter.title .. "\n" .. chapter.text
    end
    if #sources > 0 then copy[#copy + 1] = L("sources.heading") .. "\n" .. table.concat(sources, "\n") end
    local copyText = table.concat(copy, "\n\n")
    local function render(index, expanded, showingSources)
        local chapter = chapters[index]
        local function reopen() render(index, expanded) end
        local entries = {}
        for number, item in ipairs(chapters) do
            local current = not showingSources and number == index
            entries[#entries + 1] = {label = item.title, icon = "books", selected = current,
                run = not current and function() render(number, false) end or nil}
        end
        local sidebar = {title = L("chronicle.chapters"), entries = entries, reading = true}
        if #sources > 0 and not showingSources then
            sidebar.footer = {label = L("sources.heading"), icon = "books",
                run = function() render(index, expanded, true) end}
        end

        local sections, previous, backLabel = {}, options.previous, options.backLabel
        if showingSources then
            sections[1] = {title = L("sources.heading"), body = table.concat(sources, "\n\n"), reading = true}
            previous, backLabel = reopen, L("chronicle.back_chapter")
        else
            sections[1] = {title = chapter.title, body = chapter.text, reading = true}
            local quests = chapterQuests(chapter, KH.Adapter.Snapshot(), reopen, host)
            if #quests > 0 then
                local actions = {{
                    label = L(expanded and "chronicle.hide_chapter_quests" or "chronicle.show_chapter_quests", #quests),
                    visual = {icon = "quests", marker = expanded and "-" or "+"},
                    run = function() render(index, not expanded) end,
                }}
                if expanded then
                    for _, quest in ipairs(quests) do actions[#actions + 1] = quest end
                end
                addSection(sections, nil, nil, actions)
            end
        end
        showCard(options.title, options.subtitle, sections, previous, nil, nil, nil, nil, {
            host = host, backLabel = backLabel, path = options.path, plainTitle = true, sidebar = sidebar,
            copyText = copyText, copyLabel = L("chronicle.copy_story"),
        })
    end
    render(1, false)
end

local function dungeonQuestAction(q, previous, detail, row, host)
    local _, status = questStatus(q)
    local icon = status
    local caption = q.name
    local description = detail or L("status." .. status)
    if row then
        if row.complete then icon = "done"
        elseif not row.pending then
            icon = "blocked"
            if q.status == "available" then description = L("guide.plan_waiting") end
        end
        if row.label then
            caption = row.label
            description = detail and row.pending and (q.name .. "\n" .. description) or q.name
        end
    end
    local action = questAction(q, previous, nil, nil, nil, host)
    action.label = caption
    action.visual = {icon = icon, detail = description}
    return action
end

local function turnInSections(quests, back, host)
    local sections = {}
    for _, group in ipairs(KH.DungeonGuide.TurnIns(quests)) do
        local actions = {}
        for _, q in ipairs(group.quests) do
            actions[#actions + 1] = dungeonQuestAction(q, back, KH.Adapter.QuestFinish(q)[1], nil, host)
        end
        addSection(sections, string.format("%s (%d)", group.location, #group.quests), nil, actions)
    end
    return sections
end

local dungeonPhases = {
    {"prepare", "guide.plan_prepare", "pin"},
    {"run", "guide.plan_inside", "dungeon"},
    {"after", "guide.plan_after", "ready"},
}

local function dungeonNotes(sections, steps, reopen, host)
    for _, step in ipairs(steps) do
        addSection(sections, step.title, step.body, step.quest and {dungeonQuestAction(step.quest, reopen, nil, nil, host)},
            {icon = "pin"})
    end
end

local function dungeonQuestList(sections, labelKey, quests, reopen, endpoint, host)
    local actions = {}
    for _, quest in ipairs(quests) do
        local detail = endpoint and endpoint(quest)[1]
        if quest.breadcrumb then
            local hint = L("guide.run_breadcrumb")
            detail = detail and (detail .. "\n" .. hint) or hint
        end
        actions[#actions + 1] = dungeonQuestAction(quest, reopen, detail, nil, host)
    end
    addSection(sections, L(labelKey), nil, actions)
end

local function dungeonSectionIndex(sections, footer, checklist)
    local entries, notes = {}, {}
    for i, section in ipairs(sections) do
        if section.check then
            section.check.section = i
            entries[#entries + 1] = section.check
        elseif section.title then
            notes[#notes + 1] = {label = section.title, section = i, icon = "books"}
        end
    end
    for _, entry in ipairs(notes) do entries[#entries + 1] = entry end
    return {title = L(checklist and "guide.plan_checklist" or "guide.plan_sections"),
        plan = true, entries = entries, footer = footer}
end

local function dungeonPreparation(summary, reopen, host)
    local guide, adapter = KH.DungeonGuide, KH.Adapter
    local groups, note, steps, noteTitle, tips = guide.Checklist(summary)
    local sections = {}
    local keyActions, carried, bank = {}, 0, 0
    for _, entry in ipairs(KH.DungeonKeys.ForDungeon(summary.zoneID)) do
        local key = entry
        local description = key.location == "bank" and L("next.bank", key.name) or L("keys.location." .. key.location)
        local here = key.location == "bags" or key.location == "ring" or key.location == "equipped"
        if here then carried = carried + 1 end
        if key.location == "bank" then bank = bank + 1 end
        keyActions[#keyActions + 1] = {label = key.name, visual = {icon = here and "done" or "available",
            detail = description}, run = function() UI.OpenCollectionEntry(UI.collections.keys, key, reopen, host) end}
    end
    if #keyActions > 0 then
        addSection(sections, L("keys.plan"), nil, keyActions)
        sections[#sections].check = {label = L("guide.plan_keys"), marker = carried .. "/" .. #keyActions,
            icon = carried == #keyActions and "done" or "held", hint = bank > 0 and L("guide.plan_bank", bank) or nil}
    end
    dungeonNotes(sections, steps, reopen, host)
    local entrance = waypointActions(adapter.DungeonEntrance(summary.zoneID, summary.zoneName),
        L("guide.plan_entrance_map"), nil, host)
    if entrance then entrance[1].icon = "pin" end
    -- Count the same rows the index opens. Tips and route notes may repeat
    -- a quest, so they remain links without inflating the checklist.
    local function include(quests, heading, short, icon, endpoint)
        if #quests == 0 then return end
        dungeonQuestList(sections, heading, quests, reopen, endpoint, host)
        local blocked = 0
        for _, q in ipairs(quests) do
            if q.status == "blocked" then blocked = blocked + 1 end
        end
        sections[#sections].check = {label = L(short), icon = blocked == #quests and "blocked" or icon,
            marker = tostring(#quests), hint = blocked > 0 and L("guide.plan_locked", blocked) or nil}
    end
    include(groups.before, "guide.phase_before", "guide.plan_pickup", "available", adapter.QuestStart)
    include(groups.preparation, "guide.phase_preparation", "guide.plan_prep", "quests", adapter.QuestStart)
    include(groups.outside, "guide.phase_outside", "guide.plan_outside", "pin", adapter.QuestStart)
    include(groups.run, "quest.in_progress", "quest.in_progress", "active")
    include(groups.uncertain, "guide.phase_uncertain", "guide.plan_verify", "search", adapter.QuestStart)
    include(groups.optional, "guide.phase_optional", "guide.plan_optional", "books", adapter.QuestStart)
    if note then addSection(sections, noteTitle or L("guide.before_title"), note, nil, {icon = "report"}) end
    for _, tip in ipairs(tips or {}) do
        local body = L(tip[2])
        if tip[1] == "guide.zf_mallet" then
            local itemCount = C_Item and C_Item.GetItemCount or GetItemCount
            local haveMallet = itemCount and (itemCount(9240) or 0) > 0
            body = L(haveMallet and "guide.run_mallet_have" or "guide.run_mallet_group") .. "\n\n" .. body
        end
        addSection(sections, L(tip[1]), body)
    end
    local stories = {}
    for _, story in ipairs(KH.QuestStories.byZone[summary.zoneID] or {}) do
        stories[#stories + 1] = {label = storyTitle(story), run = function() UI.OpenStory(story, reopen, host, L("chronicle.back_dungeon")) end}
    end
    addSection(sections, L("lore.stories"), nil, stories)
    if #sections == 0 then addSection(sections, L("guide.plan_prepare"), L("guide.plan_prepare_empty")) end
    return sections, dungeonSectionIndex(sections, entrance and entrance[1], true)
end

local function dungeonAfter(summary, reopen, host)
    local groups, _, _, _, _, quests = KH.DungeonGuide.Checklist(summary)
    local sections = turnInSections(groups.ready, reopen, host)
    local rot = quests[93404]
    if rot and rot.status == "active" then
        for _, objective in ipairs(KH.Adapter.LiveObjectives(rot)) do
            if objective.index == 1 and objective.done then
                addSection(sections, "Forlorn Gardens", L("guide.plan_rot_followup"), {questAction(rot, reopen, nil, nil, nil, host)})
                break
            end
        end
    end
    dungeonQuestList(sections, "guide.phase_after", groups.after, reopen, KH.Adapter.QuestStart, host)
    if #sections == 0 then addSection(sections, L("guide.plan_after"), L("guide.plan_after_empty")) end
    return sections, dungeonSectionIndex(sections)
end

local wingColors = {
    Orange = {.92, .57, .25},
    Purple = {.69, .54, .89},
    Princess = {.41, .70, .62},
}

local function dungeonStageSection(sections, stage, reopen, pendingOnly, labelKey, host, stop, instance)
    local actions = {}
    for _, row in ipairs(stage.rows) do
        if not pendingOnly or row.pending then
            local quest, detail = row.quest, row.detail
            if not detail and quest.status == "available" then
                detail = KH.Adapter.QuestStart(quest, false)[1]
            end
            actions[#actions + 1] = dungeonQuestAction(quest, reopen, detail, row, host)
        end
    end
    if #actions == 0 and not labelKey then return end
    local body = stage.note
    if #actions == 0 and labelKey and not body and not stage.direction then body = L("guide.plan_no_stop_quests") end
    if stage.direction then body = body and stage.direction .. "\n" .. body or stage.direction end
    local display = stage.display or stop and stop.bosses[1].info.display
    local visual = labelKey and {kicker = L(labelKey), art = stage.art, color = wingColors[stage.wing],
        display = display} or nil
    if stop then
        for _, boss in ipairs(stop.bosses) do
            local name, drops = boss.info.name, boss.drops
            local first = drops and drops.missing[1]
            local title, detail, texture
            if first then
                title = L("guide.plan_drops", #drops.missing)
                detail = first.name .. (#drops.missing > 1 and ("  +" .. (#drops.missing - 1)) or "")
                texture = Skin.CollectionIcon(first.gearSet and "sets" or "recipes", first)
            elseif drops and next(drops.pending) then
                title = L("guide.plan_unchecked")
            elseif drops and drops.eligible then
                title = L("guide.plan_collected")
            end
            if #stop.bosses > 1 then
                detail = detail and (name .. "  ·  " .. detail) or name
            end
            actions[#actions + 1] = {
                label = title or L("guide.plan_boss"), rewardItem = first and first.item,
                visual = {icon = "album", texture = texture, detail = detail},
                run = function() UI.ShowGearBoss(host, instance, name, reopen) end,
            }
        end
    end
    if stage.ongoing then visual = {icon = "quests", color = {.35, .59, .66}} end
    addSection(sections, stage.title, body, actions, visual)
end

local function completedGoals(rows)
    local done = 0
    for _, row in ipairs(rows) do
        if row.complete then done = done + 1 end
    end
    return done
end

local function dungeonRunSections(run, options, open, reopen, instance)
    local sections, sidebar, stops = {}, nil, nil
    if run.warning then
        addSection(sections, L("guide.alcaz_keep_alive"), L("guide.alcaz_warning_steps"),
            nil, {icon = "available", color = {.92, .48, .24}})
    end
    if options.phase == "exit" then
        addSection(sections, L("guide.run_check"),
            L(run.pending == 0 and "guide.plan_clear" or "guide.plan_pending", run.pending), nil, {icon = "ready"})
        for _, stage in ipairs(run.stages) do dungeonStageSection(sections, stage, reopen, true, nil, options.host) end
        dungeonStageSection(sections, {title = L("guide.run_trash"), rows = run.ongoing, ongoing = true}, reopen, true, nil, options.host)
    else
        local done = completedGoals(run.unplaced) + completedGoals(run.ongoing)
        local nextStop, selectedStop
        local route = {}
        stops = KH.BossLoot.ForRoute(instance, run.stages)
        for _, stage in ipairs(run.stages) do
            local stop = stops[stage]
            local missing = stop and stop.missing > 0
            local name, stageDone = stage.title, completedGoals(stage.rows)
            done = done + stageDone
            if name == options.stage then selectedStop = stage end
            if not nextStop and (stage.pending > 0 or stage.bossPending) then nextStop = stage end
            local total = stageDone + stage.pending
            local icon = "blocked"
            if stage.pending > 0 or stage.bossPending then icon = "active"
            elseif stage.defeated or total > 0 then icon = "done"
            elseif #stage.rows == 0 then icon = (stage.encounter or stage.display) and "dungeon" or "pin" end
            route[#route + 1] = {
                label = stage.wing and not options.wing and (name:match("^[^/]+ / (.+)$") or name) or name,
                icon = icon, marker = total > 0 and (stageDone .. "/" .. total) or nil, stop = stage,
                display = stage.display or stop and stop.bosses[1].info.display,
                hint = missing and L("guide.plan_missing", stop.missing)
                    or stop and stop.pending and L("guide.plan_check") or nil, gold = missing,
                run = function() open("run", options.wing, name) end,
            }
        end
        local total = done + run.pending
        if total > 0 then
            local ratio = done / total
            addSection(sections, string.format("%s   %d/%d", L("guide.plan_progress"), done, total), nil, nil,
                {icon = ratio == 1 and "done" or "overall", progress = ratio})
        end
        local focusedStop = selectedStop or nextStop
        if focusedStop then
            local labelKey = selectedStop and "guide.plan_selected_stop" or "guide.plan_next_stop"
            dungeonStageSection(sections, focusedStop, reopen, false, labelKey, options.host, stops[focusedStop], instance)
        end
        local entries = {}
        if options.wing or #run.wings > 0 then
            entries[1] = {label = L("guide.run_all_wings"), icon = "dungeon", selected = not options.wing,
                run = function() open("run") end}
        end
        for _, wing in ipairs(run.wings) do
            entries[#entries + 1] = {label = KH.DungeonGuide.WingName(wing), icon = "dungeon",
                selected = options.wing == wing, run = function() open("run", wing) end}
        end
        if #entries > 0 and #route > 0 then
            entries[#entries + 1] = {label = L("guide.plan_stops")}
        end
        -- Selecting a boss must not insert a new row above the pointer.
        if nextStop then
            entries[#entries + 1] = {label = L("guide.plan_resume"), icon = "pin",
                run = selectedStop and function() open("run", options.wing) end or nil}
        end
        for _, entry in ipairs(route) do
            entry.selected = entry.stop == focusedStop
            entries[#entries + 1] = entry
        end
        dungeonStageSection(sections, {title = L("guide.run_trash"), rows = run.ongoing, ongoing = true}, reopen, false, nil, options.host)
        sidebar = {title = L("guide.plan_route"), entries = entries, copy = true, plan = true,
            footer = {label = L("guide.run_check"), icon = "ready", run = function() open("exit", options.wing) end}}
        if not focusedStop and total == 0 and #run.inside == 0 and #run.ongoing == 0 then
            local message = L(#run.ready > 0 and "guide.plan_clear" or "guide.run_empty")
            if next(stops) then message = message .. "\n" .. L("guide.plan_browse") end
            addSection(sections, L("guide.plan_inside"), message, nil, {icon = "dungeon"})
        end
    end
    dungeonStageSection(sections, {title = L("guide.run_unplaced"), rows = run.unplaced}, reopen, true, nil, options.host)
    dungeonQuestList(sections, "guide.phase_inside", run.inside, reopen, KH.Adapter.QuestStart, options.host)
    if not sidebar then
        sidebar = dungeonSectionIndex(sections, {label = L("guide.plan_return"), icon = "pin",
            run = function() open("run", options.wing) end})
    end
    return sections, sidebar, stops
end

function UI.OpenDungeonPlan(summary, previous, options)
    local phase, host = options.phase, options.host
    local guide, route = KH.DungeonGuide, KH.DungeonRunStages[summary.zoneID]
    -- The plan and its children reuse one frame. Save both scrollers while
    -- the plan is still on it, not in the child's Back callback.
    local card, positions = nil, options.positions or {}
    local function positionKey(tab, wing)
        -- Only Inside has separate content per wing.
        return tab == "run" and wing and ("run:" .. wing) or tab
    end
    local function remember()
        positions[positionKey(phase, options.wing)] = {stage = options.stage,
            scroll = card.scroll:GetVerticalScroll(), sidebarScroll = card.sidebar.scroll:GetVerticalScroll()}
    end
    local function restore(tab, wing)
        local saved = positions[positionKey(tab, wing)] or {}
        UI.OpenDungeonPlan(summary, previous, {phase = tab, wing = wing, host = host,
            stage = saved.stage, scroll = saved.scroll, sidebarScroll = saved.sidebarScroll, positions = positions})
    end
    local function reopen() restore(phase, options.wing) end
    local function open(nextPhase, wing, stage)
        if nextPhase == "run" and phase == "run" and wing ~= options.wing
            and UI.DungeonTrackerVisible() and UI.dungeonTracker.summary.zoneID == summary.zoneID then
            UI.dungeonTracker.chosenWing = wing or false
            UI.ShowDungeonTracker(summary)
        end
        if nextPhase ~= phase or wing ~= options.wing then
            remember()
            return restore(nextPhase, wing)
        end
        local sidebarScroll = card.sidebar.scroll:GetVerticalScroll()
        UI.OpenDungeonPlan(summary, previous,
            {phase = nextPhase, wing = wing, stage = stage, sidebarScroll = sidebarScroll, host = host, positions = positions})
    end
    local sections, sidebar, stops
    if phase == "prepare" then
        sections, sidebar = dungeonPreparation(summary, reopen, host)
    elseif phase == "after" then
        sections, sidebar = dungeonAfter(summary, reopen, host)
    else
        local run = guide.Run(summary, phase == "run" and options.wing or nil, nil, {includeIdle = phase == "run"})
        sections, sidebar, stops = dungeonRunSections(run, options, open, reopen, route and route.name)
    end
    for _, section in ipairs(sections) do
        for _, action in ipairs(section.actions or {}) do
            local run = action.run
            if run then action.run = function(...) remember(); return run(...) end end
        end
    end
    sidebar.scroll = options.sidebarScroll
    local navigation = {}
    for _, tab in ipairs(dungeonPhases) do
        local key = tab[1]
        navigation[#navigation + 1] = {label = L(tab[2]), icon = tab[3],
            selected = phase == key or (phase == "exit" and key == "run"), run = function()
            if key ~= phase then open(key, options.wing) end
        end}
    end
    local subtitle = L("guide.dungeon_button")
    if summary.total and summary.total > 0 then
        subtitle = subtitle .. "  ·  " .. L("progress.count", summary.done, summary.total)
    end
    if phase == "run" and options.wing then subtitle = subtitle .. "  ·  " .. guide.WingName(options.wing) end
    if route then
        navigation[#navigation + 1] = {label = L("boss.tab"), icon = "album", run = function()
            remember()
            UI.ShowBossRecords(host, false, route.name, reopen)
        end}
    end
    card = showCard(summary.zoneName, subtitle, sections, previous, nil, nil, nil, navigation,
        {sidebar = sidebar, portrait = route and route.portrait, host = host, backLabel = L("chronicle.back_overview")})
    card.dungeonRun = {summary = summary, previous = previous, phase = phase, wing = options.wing,
        stage = options.stage, positions = positions}
    if stops and next(stops) then
        card.refreshLoot = function()
            if KH.BossLoot.RouteChanged(stops) then
                remember()
                reopen()
            end
        end
    end
    local scrollOffset = options.scroll
    if scrollOffset and scrollOffset > 0 then
        card.scroll:SetVerticalScroll(math.min(scrollOffset, card.scroll:GetVerticalScrollRange()))
    end
end

function UI.OpenDungeonRun(summary, previous, wing)
    UI.OpenDungeonPlan(summary, previous, {phase = "run", wing = wing})
end

local TRACKER_WIDTH, TRACKER_STOP_HEIGHT, TRACKER_VISIBLE_STOPS = 312, 22, 6
local TRACKER_GOAL_HEIGHT = 21

local function trackerOngoingGoals(rows)
    local goals = {}
    for _, row in ipairs(rows) do
        if row.objectives and #row.objectives > 0 then
            for _, objective in ipairs(row.objectives) do
                local count, title = objective.text:match("^(%d+%s*/%s*%d+)%s+(.+)$")
                if not count then title, count = objective.text:match("^(.-):%s*(%d+%s*/%s*%d+)$") end
                goals[#goals + 1] = {
                    title = title or objective.text, count = count,
                    state = objective.done and "done" or "active",
                }
            end
        else
            goals[#goals + 1] = {title = row.quest.name,
                state = row.complete and "done" or row.pending and "active" or "blocked"}
        end
    end
    return goals
end

local function renderTrackerGoals(frame, top)
    local list, goals = frame.ongoingPanel, frame.ongoing
    list:SetShown(#goals > 0)
    if #goals == 0 then return 0 end

    local height = #goals * TRACKER_GOAL_HEIGHT
    local width = TRACKER_WIDTH - 52
    list:ClearAllPoints()
    list:SetPoint("TOPLEFT", 14, -top)
    list:SetHeight(height + 31)
    for i, goal in ipairs(goals) do
        local row = list.rows[i]
        if not row then
            row = CreateFrame("Frame", nil, list)
            row:SetSize(width, TRACKER_GOAL_HEIGHT)
            row:SetPoint("TOPLEFT", 12, -26 - (i - 1) * TRACKER_GOAL_HEIGHT)
            row.icon = rowIcon(row, "active", 14, 0)
            row.text = listLabel(row, 20, -3, width - 72, true)
            row.count = listLabel(row, width - 49, -3, 49, true)
            row.count:SetJustifyH("RIGHT")
            list.rows[i] = row
        end
        row.text:SetText(goal.title)
        row.count:SetText(goal.count or "")
        row.text:SetWidth(width - (goal.count and 72 or 24))
        Skin.SetIcon(row.icon, goal.state)
        if goal.state == "done" then
            row.text:SetTextColor(.63, .82, .64)
            row.count:SetTextColor(.63, .82, .64)
        else
            row.text:SetTextColor(.91, .88, .81)
            row.count:SetTextColor(.99, .80, .48)
        end
        row:Show()
    end
    for i = #goals + 1, #list.rows do list.rows[i]:Hide() end
    return height + 39
end

local function renderTrackerTimeline(frame, current, top)
    local timeline = frame.timeline
    local hasStops = #frame.stops > 0
    local expanded = hasStops and not KH.settings.dungeonTimelineCollapsed
    timeline.toggle:ClearAllPoints()
    timeline.toggle:SetPoint("TOPLEFT", 14, -top)
    timeline.toggle:SetText((expanded and "-  " or "+  ") .. L("guide.plan_route"))
    timeline.toggle:SetShown(hasStops)
    timeline.scroll:SetShown(expanded)
    if not hasStops then return 0 end
    if not expanded then
        timeline.current = nil
        return 30
    end

    local height = math.min(#frame.stops, TRACKER_VISIBLE_STOPS) * TRACKER_STOP_HEIGHT
    timeline.scroll:ClearAllPoints()
    timeline.scroll:SetPoint("TOPLEFT", 14, -top - 28)
    timeline.scroll:SetHeight(height)
    timeline.content:SetHeight(#frame.stops * TRACKER_STOP_HEIGHT)
    local currentIndex
    for i, stop in ipairs(frame.stops) do
        local row = timeline.rows[i]
        if not row then
            local width = TRACKER_WIDTH - 46
            row = CreateFrame("Button", nil, timeline.content)
            row:SetSize(width, TRACKER_STOP_HEIGHT)
            row:SetPoint("TOPLEFT", 0, -(i - 1) * TRACKER_STOP_HEIGHT)
            Skin.Button(row, "subtle")
            row.highlight = row:CreateTexture(nil, "BACKGROUND")
            row.highlight:SetColorTexture(.30, .20, .09, .66)
            row.highlight:SetAllPoints()
            row.icon = rowIcon(row, "active", 15, 5)
            row.text = listLabel(row, 27, -3, width - 32)
            row:SetScript("OnClick", function(self)
                if self.step then timeline.selectStep(self.step) end
            end)
            timeline.rows[i] = row
        end
        local selected = current == stop
        local state = selected and "active" or stop.state
        if selected then currentIndex = i end
        row.highlight:SetShown(selected)
        Skin.SetIcon(row.icon, state, selected)
        row.text:SetText(stop.title)
        if selected then row.text:SetTextColor(.99, .80, .47)
        elseif state == "done" then row.text:SetTextColor(.56, .78, .55)
        elseif state == "blocked" then row.text:SetTextColor(.72, .64, .54)
        else row.text:SetTextColor(.96, .91, .85) end
        row.step = stop.step
        row:SetEnabled(stop.step ~= nil and not selected)
        row:Show()
    end
    for i = #frame.stops + 1, #timeline.rows do timeline.rows[i]:Hide() end
    timeline.scroll:UpdateScrollChildRect()
    if currentIndex ~= timeline.current then
        local offset = math.max(0, (currentIndex or 1) - TRACKER_VISIBLE_STOPS) * TRACKER_STOP_HEIGHT
        timeline.scroll:SetVerticalScroll(offset)
        timeline.current = currentIndex
    end
    return height + 36
end

local function renderDungeonTracker(frame)
    local step = frame.steps[frame.index]
    local row = step and step.row
    local quest = row and row.quest
    frame.TitleText:SetText(frame.summary.zoneName)
    local title = step and step.title or L("guide.tracker_complete")
    local detail = row and (row.label or row.detail and row.detail:match("^[^\n]+") or quest.name)
        or step and (step.note or step.direction)
    local direction = step and step.direction ~= detail and step.direction
    if not step and frame.run.warning then
        title, detail = "Blazeroar", L("guide.alcaz_warning_steps")
    elseif not step and #frame.run.ready > 0 then
        detail = L("guide.tracker_turn_ins", #frame.run.ready)
    end
    frame.stepTitle:SetText(title)
    frame.detail:SetText(detail or "")
    frame.direction:SetText(direction or "")
    frame.direction:SetShown(direction ~= nil and direction ~= false)
    frame.detail:SetHeight(0)
    local detailHeight = detail and math.max(16, math.ceil(frame.detail:GetStringHeight()) + 3) or 16
    frame.detail:SetHeight(detailHeight)
    frame.direction:ClearAllPoints()
    frame.direction:SetPoint("TOPLEFT", 70, -33 - detailHeight)
    local directionHeight = direction and math.ceil(frame.direction:GetStringHeight()) + 4 or 0
    frame.focus:SetHeight(math.max(65, 36 + detailHeight + directionHeight))
    if not setPortrait(frame.portrait, step and step.display) then
        setCardIcon(frame.portrait, not step and "done" or quest and quest.status, step and step.art)
    end
    local showWarning = frame.run.warning == true
    frame.warning:SetShown(showWarning)
    local focus = step ~= nil or showWarning or frame.run.pending == 0
    frame.focus:SetShown(focus)
    frame.before:SetShown(#frame.steps > 1)
    frame.after:SetShown(#frame.steps > 1)
    frame.before:SetEnabled(frame.index > 1)
    frame.after:SetEnabled(frame.index < #frame.steps)
    frame.count:SetText(step and #frame.steps > 1 and (frame.index .. "/" .. #frame.steps) or "")
    local total = frame.completed + frame.run.pending
    local ratio = total > 0 and frame.completed / total or 0
    frame.bar:SetShown(total > 0)
    frame.bar:SetValue(ratio)
    Skin.Progress(frame.bar, total > 0 and ratio == 1)
    frame.progress:SetText(total > 0 and (frame.completed .. "/" .. total) or "")
    local top = 41 + (showWarning and frame.warning:GetHeight() + 7 or 0)
    if focus then
        frame.focus:ClearAllPoints()
        frame.focus:SetPoint("TOPLEFT", 14, -top)
        top = top + frame.focus:GetHeight() + 4
    end
    frame.controls:ClearAllPoints()
    frame.controls:SetPoint("TOPLEFT", 0, -top)
    top = top + frame.controls:GetHeight()
    top = top + renderTrackerGoals(frame, top + 2)
    top = top + renderTrackerTimeline(frame, step and step.stop, top)
    frame:SetHeight(top + 3)
    frame:Show()
end

local function createDungeonTracker()
    local frame = Skin.Frame("ForeverCompletionistDungeonTracker", UIParent, 34)
    frame:SetSize(TRACKER_WIDTH, 122)
    frame:SetScale(math.min(1, (UIParent:GetWidth() - 24) / TRACKER_WIDTH))
    frame:SetFrameStrata("MEDIUM")
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    local position = KH.settings.dungeonTrackerPosition
    if position then frame:SetPoint(position.point, UIParent, position.relativePoint, position.x, position.y)
    else frame:SetPoint("TOPLEFT", UIParent, "LEFT", 28, 111) end
    frame.CloseButton:ClearAllPoints()
    frame.CloseButton:SetPoint("TOPRIGHT", -6, -5)
    frame.TitleText:ClearAllPoints()
    frame.TitleText:SetPoint("TOPLEFT", 14, -8)
    frame.TitleText:SetSize(TRACKER_WIDTH - 111, 18)
    frame.TitleText:SetFont(Skin.FontPath(), 13, "")

    local drag = CreateFrame("Frame", nil, frame)
    drag:SetPoint("TOPLEFT", 5, -4)
    drag:SetSize(TRACKER_WIDTH - 105, 28)
    drag:EnableMouse(true)
    drag:RegisterForDrag("LeftButton")
    drag:SetScript("OnDragStart", function() frame:StartMoving() end)
    drag:SetScript("OnDragStop", function()
        frame:StopMovingOrSizing()
        local point, _, relativePoint, x, y = frame:GetPoint(1)
        KH.settings.dungeonTrackerPosition = {point = point, relativePoint = relativePoint, x = x, y = y}
    end)

    frame.plan = button(frame, L("guide.tracker_plan"), TRACKER_WIDTH - 103, -4, 70, function()
        local step = frame.index ~= frame.firstAction and frame.steps[frame.index]
        UI.OpenDungeonPlan(frame.summary, nil, {phase = "run", wing = frame.wing, stage = step and step.stage})
    end, "quiet", 12)
    local warning = CreateFrame("Frame", nil, frame)
    frame.warning = warning
    warning:SetSize(TRACKER_WIDTH - 28, 54)
    warning:SetPoint("TOPLEFT", 14, -41)
    local warningFill, warningTrim = Skin.CardPanel(warning)
    warningFill:SetColorTexture(.31, .12, .074)
    warningTrim:SetColorTexture(.98, .51, .28)
    warningTrim:SetWidth(4)
    local alertIcon = rowIcon(warning, "available", 21, 10)
    alertIcon:SetVertexColor(1, .62, .36)
    warning.title = label(warning, "GameFontNormal", 39, -6, TRACKER_WIDTH - 75)
    warning.title:SetFont(Skin.FontPath(), 13, "")
    warning.title:SetTextColor(1, .77, .52)
    warning.title:SetText(L("guide.alcaz_keep_alive"))
    local instruction = label(warning, "GameFontHighlightSmall", 39, -25, TRACKER_WIDTH - 76)
    instruction:SetFont(Skin.FontPath(), 10, "")
    instruction:SetWordWrap(true)
    instruction:SetJustifyV("TOP")
    instruction:SetText(L("guide.alcaz_warning_steps"))

    local focus = CreateFrame("Frame", nil, frame)
    focus:SetSize(TRACKER_WIDTH - 28, 65)
    frame.focus = focus
    Skin.CardPanel(focus)
    local portraitFrame = CreateFrame("Frame", nil, focus)
    portraitFrame:SetPoint("TOPLEFT", 6, -3)
    portraitFrame:SetSize(59, 59)
    frame.portrait = Skin.FramedIcon(portraitFrame, 0, 0, 59)
    frame.stepTitle = label(focus, "GameFontNormal", 70, -8, TRACKER_WIDTH - 108)
    frame.stepTitle:SetFont(Skin.FontPath(), 15, "")
    frame.stepTitle:SetWordWrap(false)
    frame.stepTitle:SetHeight(22)
    frame.detail = label(focus, "GameFontHighlightSmall", 70, -32, TRACKER_WIDTH - 108)
    frame.detail:SetFont(Skin.FontPath(), 11, "")
    frame.detail:SetWordWrap(true)
    frame.detail:SetJustifyV("TOP")
    frame.direction = label(focus, "GameFontDisableSmall", 70, -54, TRACKER_WIDTH - 108)
    frame.direction:SetFont(Skin.FontPath(), 10, "")
    frame.direction:SetWordWrap(true)
    frame.direction:SetJustifyV("TOP")

    local ongoing = CreateFrame("Frame", nil, frame)
    ongoing:SetSize(TRACKER_WIDTH - 28, 1)
    frame.ongoingPanel = ongoing
    local goalFill, goalTrim = Skin.CardPanel(ongoing)
    goalFill:SetColorTexture(.086, .126, .133)
    goalTrim:SetColorTexture(.35, .59, .66)
    local heading = label(ongoing, "GameFontNormal", 12, -6, TRACKER_WIDTH - 55)
    heading:SetTextColor(.67, .86, .89)
    heading:SetText(L("guide.run_trash"))
    ongoing.rows = {}

    local function move(delta)
        frame.index = math.max(1, math.min(#frame.steps, frame.index + delta))
        renderDungeonTracker(frame)
    end
    local controls = CreateFrame("Frame", nil, frame)
    controls:SetSize(TRACKER_WIDTH, 28)
    frame.controls = controls
    frame.before = button(controls, "‹", 0, 0, 28, function() move(-1) end, "standard", 15)
    frame.after = button(controls, "›", 0, 0, 28, function() move(1) end, "standard", 15)
    for index, control in ipairs({frame.before, frame.after}) do
        control:ClearAllPoints()
        control:SetPoint("BOTTOMRIGHT", -14 - (2 - index) * 31, 8)
        control:SetHeight(21)
    end
    frame.count = label(controls, "GameFontDisableSmall", 0, 0, 73)
    frame.count:ClearAllPoints()
    frame.count:SetPoint("BOTTOMRIGHT", -82, 10)
    frame.count:SetJustifyH("RIGHT")
    frame.bar = CreateFrame("StatusBar", nil, controls)
    frame.bar:SetPoint("BOTTOMLEFT", 16, 15)
    frame.bar:SetSize(85, 4)
    frame.bar:SetMinMaxValues(0, 1)
    Skin.Bar(frame.bar)
    frame.progress = label(controls, "GameFontDisableSmall", 0, 0, 59)
    frame.progress:ClearAllPoints()
    frame.progress:SetPoint("BOTTOMLEFT", 111, 10)

    local timeline = {rows = {}}
    frame.timeline = timeline
    timeline.selectStep = function(index)
        frame.index = index
        renderDungeonTracker(frame)
    end
    timeline.toggle = button(frame, "", 14, 0, TRACKER_WIDTH - 28, function()
        KH.settings.dungeonTimelineCollapsed = not KH.settings.dungeonTimelineCollapsed
        renderDungeonTracker(frame)
    end, "quiet", 12)
    timeline.toggle:SetHeight(22)
    timeline.toggle.caption:ClearAllPoints()
    timeline.toggle.caption:SetPoint("LEFT", 4, 0)
    timeline.toggle.caption:SetJustifyH("LEFT")
    timeline.scroll = CreateFrame("ScrollFrame", nil, frame, "UIPanelScrollFrameTemplate")
    timeline.scroll:SetWidth(TRACKER_WIDTH - 46)
    timeline.scroll.scrollBarHideable = true
    timeline.content = CreateFrame("Frame", nil, timeline.scroll)
    timeline.content:SetSize(TRACKER_WIDTH - 46, 1)
    timeline.scroll:SetScrollChild(timeline.content)
    local rail = timeline.content:CreateTexture(nil, "BACKGROUND", nil, -1)
    rail:SetPoint("TOPLEFT", 12, -TRACKER_STOP_HEIGHT / 2)
    rail:SetPoint("BOTTOMLEFT", 12, TRACKER_STOP_HEIGHT / 2)
    rail:SetWidth(1)
    rail:SetColorTexture(.39, .28, .15, .84)
    return frame
end

function UI.DungeonTrackerVisible()
    return UI.dungeonTracker and UI.dungeonTracker:IsShown()
end

function UI.HideDungeonTrackerExcept(area)
    local tracker = UI.dungeonTracker
    if tracker and tracker.summary.zoneID ~= area then tracker:Hide() end
end

function UI.ShowDungeonTracker(summary, snapshot, automatic)
    local tracker = UI.dungeonTracker
    local sameRun = not automatic and tracker and tracker.summary.zoneID == summary.zoneID
    local chosenWing
    if sameRun then chosenWing = tracker.chosenWing end
    local wing
    if chosenWing == nil then wing = KH.Adapter.DungeonWing(summary.zoneID)
    else wing = chosenWing or nil end
    local run = KH.DungeonGuide.Run(summary, wing, snapshot, {includeCompleted = true})
    if automatic and run.pending == 0 and run.bossesPending == 0 and not run.warning then return end
    local frame = tracker or createDungeonTracker()
    UI.dungeonTracker = frame
    local previous = sameRun and wing == frame.wing and frame.steps[frame.index]
    frame.wing, frame.chosenWing = wing, chosenWing
    frame.summary, frame.run, frame.steps, frame.stops = summary, run, {}, {}
    frame.completed = completedGoals(run.ongoing)
    frame.ongoing = trackerOngoingGoals(run.ongoing)
    local firstAction, previousIndex

    local function addStop(title, rows, stage)
        local done = completedGoals(rows)
        local stop = {title = title, state = "blocked"}
        frame.stops[#frame.stops + 1] = stop
        frame.completed = frame.completed + done

        local function addStep(row, actionable)
            local index = #frame.steps + 1
            stop.step = stop.step or index
            frame.steps[index] = {
                title = title, row = row, stop = stop, stage = stage and stage.title, actionable = actionable,
                display = stage and stage.display, art = stage and stage.art,
                note = stage and stage.note, direction = stage and stage.direction,
            }
            if actionable and not firstAction then firstAction = index end
            if previous and previous.title == title and (actionable or not previous.actionable)
                and (previous.row and previous.row.quest.id) == (row and row.quest.id) then
                previousIndex = index
            end
        end

        for _, row in ipairs(rows) do
            if row.pending then
                stop.state = "available"
                addStep(row, true)
            end
        end
        if not stop.step then
            if stage and stage.defeated or #rows > 0 and done == #rows then
                stop.state = "done"
            elseif stage and stage.encounter then
                stop.state = stage.bossPending and "available" or "dungeon"
            end
            if stage and stage.encounter then addStep(nil, stage.bossPending == true) end
        end
    end

    for _, stage in ipairs(run.stages) do addStop(stage.title, stage.rows, stage) end
    for _, row in ipairs(run.unplaced) do addStop(row.quest.name, {row}) end
    for _, quest in ipairs(run.inside) do
        addStop(quest.name, {{quest = quest, label = questStatus(quest), pending = true}})
    end
    frame.firstAction = firstAction
    frame.index = previousIndex or firstAction or 0
    renderDungeonTracker(frame)
end

function UI.OpenDungeonTracker()
    local area = KH.Adapter.CurrentDungeon()
    if not area then return end
    local summary = KH.Adapter.Scan(area)
    if not summary then return end
    UI.ShowDungeonTracker(summary)
    return true
end

local function dungeonPlanVisible(card)
    return card and card.dungeonRun and card:IsShown()
end

function UI.DungeonRunVisible()
    return dungeonPlanVisible(UI.questCard) or (UI.ChronicleVisible() and dungeonPlanVisible(UI.chronicle.page))
end

function UI.RefreshDungeonRun(summary)
    local function refresh(card, host)
        if not dungeonPlanVisible(card) then return end
        local run = card.dungeonRun
        local current = summary.zoneID == run.summary.zoneID and summary or run.summary
        UI.OpenDungeonPlan(current, run.previous, {
            phase = run.phase, wing = run.wing, stage = run.stage, positions = run.positions, scroll = card.scroll:GetVerticalScroll(),
            sidebarScroll = card.sidebar.scroll:GetVerticalScroll(), host = host,
        })
    end
    refresh(UI.questCard)
    if UI.ChronicleVisible() then refresh(UI.chronicle.page, UI.chronicle) end
end

function UI.OpenDungeonZone(zoneID, phase, previous)
    if not KH.Adapter.IsDungeon(zoneID) then return end
    local ok, summary, err = pcall(KH.Adapter.Scan, zoneID)
    if not ok or not summary then
        print(ok and err or L("loading.questie_error"))
        return
    end
    local wing = phase == "run" and KH.Adapter.DungeonWing(zoneID) or nil
    UI.OpenDungeonPlan(summary, previous, {phase = phase, wing = wing})
end

function UI.OpenDungeonShortcut()
    local dungeon = KH.Adapter.CurrentDungeon()
    if dungeon then UI.OpenDungeonZone(dungeon, "run")
    else
        KH.settings.visible = true
        UI.frame:Show()
        UI.ShowView("dungeons")
    end
end

function UI.OpenGuide(summary, previous, host)
    summary = summary or UI.summary
    if not summary then return end
    local zoneID, adapter = summary.zoneID, KH.Adapter
    if adapter.IsDungeon(zoneID) then
        local phase = adapter.CurrentDungeon() == zoneID and "run" or "prepare"
        local wing = phase == "run" and adapter.DungeonWing(zoneID) or nil
        UI.OpenDungeonPlan(summary, previous, {phase = phase, wing = wing, host = host})
        return
    end
    local lore, fallback = KH.Locale.Guide("zones", zoneID, KH.ZoneLore[zoneID])
    local backLabel = L("chronicle.back_overview")
    if lore and host and #lore.chapters > 0 then
        openReader(lore, host, {title = summary.zoneName, path = L("guide.zone_story_button"),
            subtitle = fallback and "Polski" or "", previous = previous, backLabel = backLabel})
        return
    end

    local sections = {}
    local function back()
        if previous then UI.OpenGuide(summary, previous, host)
        else UI.OpenGuide(adapter.Scan(zoneID) or summary) end
    end
    if lore then
        addChapters(sections, lore.chapters, back)
        addSection(sections, L("sources.heading"), lore.sources)
    else
        local actions = {}
        for _, q in ipairs(summary.rows) do
            if q.status ~= "done" and q.status ~= "excluded" and #actions < 10 then
                actions[#actions + 1] = questAction(q, back, nil, nil, nil, host)
            end
        end
        addSection(sections, L("guide.category_quests"), #actions == 0 and L("guide.no_quests") or nil, actions)
    end
    local links
    if not host then
        links = {{label = L("journal.open"), icon = "books",
            run = function() UI.OpenStoryJournal(nil, back, zoneID) end}}
    end
    showCard(summary.zoneName, L("guide.zone_subtitle") .. (fallback and " · Polski" or ""), sections,
        previous, nil, nil, nil, links, {host = host, backLabel = backLabel})
end

local function bookLocation(spot)
    return string.format("%s · %.1f, %.1f", KH.Books.ZoneName(spot.map), spot.x, spot.y)
end

function UI.OpenBook(book, previous, host)
    if not previous then previous = function() UI.questCard:Hide() end end
    local books, sections = KH.Books, {}
    local name = books.Name(book)
    for _, spot in ipairs(book.spots) do
        local location = bookLocation(spot)
        local object = spot.object and L("books.object", spot.object)
        local body = {}
        if spot.place then body[#body + 1] = spot.place end
        if object then body[#body + 1] = object end
        if spot.uncertain then body[#body + 1] = L("books.uncertain_location") end
        local actions = waypointActions({
            {map = spot.map, x = spot.x, y = spot.y, title = name},
        }, location, true, host)
        addSection(sections, L("books.find"), body, actions)
    end
    local tipKey = "books.tip." .. book.item
    local hint = L(tipKey)
    if hint ~= tipKey then addSection(sections, L("books.hint"), hint) end
    local faction = UnitFactionGroup and UnitFactionGroup("player")
    local recipient = books.Recipient(book, faction)
    if recipient then
        local label = recipient.title .. " · " .. bookLocation(recipient)
        addSection(sections, L("quest.finish"), recipient.place, waypointActions({recipient}, label, true, host))
    end
    local card = showCard(name, L("books.status." .. books.Status(book)), sections, previous,
        nil, nil, nil, nil, host and {host = host, backLabel = L("album.back")})
    if not host then card:SetFrameStrata("FULLSCREEN_DIALOG") end
    card.refreshLibrary = function(changed)
        if not changed[book.item] then return end
        local scroll = card.scroll
        local offset = scroll:GetVerticalScroll()
        UI.OpenBook(book, previous, host)
        scroll:SetVerticalScroll(math.min(offset, scroll:GetVerticalScrollRange()))
    end
end

local function collectionRow(panel, y, icon, open, onHover, x, width)
    local row = CreateFrame("Button", nil, panel)
    width = width or CONTENT_WIDTH
    row:SetSize(width, 33)
    row:SetPoint("TOPLEFT", x or INSET, y)
    Skin.ListRow(row)
    row.itemIcon = Skin.FramedIcon(row, 2, 0, 33)
    row.itemIcon:SetTexCoord(.07, .93, .07, .93)
    row.icon = rowIcon(row, icon, 17, width - 40)
    row.name = listLabel(row, 40, -1, width - 85)
    row.status = listLabel(row, 40, -17, width - 85, true)
    local chevron = label(row, "GameFontNormalSmall", width - 16, -5, 12)
    chevron:SetFont(Skin.FontPath(), 17, ""); chevron:SetText("›")
    row:SetScript("OnEnter", function(self)
        if self.entry and not self.entry.gearSet then UI.ShowTooltip(self, self.entry.name, onHover(self.entry)) end
    end)
    row:SetScript("OnLeave", UI.HideTooltip)
    row:SetScript("OnClick", function(self)
        if not self.entry then return end
        UI.HideTooltip()
        open(self.entry)
    end)
    return row
end

-- The picker and the Chronicle use whole collections, independent of the
-- current page, search and missing-only filter. Respect account and paid scope.
function UI.CollectionSnapshot(view)
    if view == "books" then
        if not (C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted) then return end
        local rows, delivered, _, total = KH.Books.List("all")
        for _, row in ipairs(rows) do
            if row.status == "unknown" then return rows end
        end
        return rows, delivered, total
    end
    local collection = UI.collections[view]
    local prefs = KronikaAzerothPreferences
    local rows, counts = collection.provider.List(prefs[collection.paidPreference] ~= false,
        false, "", prefs.collectionAccountWide == true)
    if counts.ready then return rows, counts.owned, counts.target end
    return rows
end

local function collectionHeader(done, total, detail, showPercent)
    local nav = UI.collectionNav
    local percent = total and total > 0 and 100 * done / total or nil
    local text = total and L("chronicle.fraction", done, total) or "—"
    if showPercent and percent then text = text .. "  ·  " .. math.floor(percent) .. "%" end
    nav.count:SetText(text)
    nav.detail = detail
    Skin.SetMeterProgress(nav.bar, percent)
end

function UI.RefreshCollectionMenu(only)
    local menu = UI.collectionMenu
    if not menu or not menu:IsShown() then return end
    for _, tile in ipairs(menu.tiles) do
        if not only or only == tile.view then
            local done, total
            if tile.view == "recipes" then
                local prof = KH.RecipeBook.Selected()
                local owned, size, checked = KH.RecipeBook.Count(prof)
                if checked > 0 then done, total = owned, size end
                tile.icon:SetTexture(KH.RecipeBook.Icon(prof))
            else
                local rows
                rows, done, total = UI.CollectionSnapshot(tile.view)
            end
            tile.count:SetText(total and (done .. "/" .. total) or "—")
            tile.nameLabel:SetText(L(viewLabel[tile.view]))
            local countWidth = math.ceil(tile.count:GetUnboundedStringWidth()) + 2
            tile.count:SetWidth(countWidth)
            local space = tile:GetWidth() - 56 - countWidth
            tile.nameLabel:SetWidth(space)
            for size = 12, 10, -1 do
                tile.nameLabel:SetFont(Skin.FontPath(), size, "")
                if tile.nameLabel:GetUnboundedStringWidth() <= space then break end
            end
            local active = KH.settings.view == tile.view
            tile.selected:SetShown(active)
            tile.check:SetShown(active)
            Skin.SetMeterProgress(tile.bar, total and total > 0 and 100 * done / total or nil)
        end
    end
end

function UI.CreateCollectionMenu(parent)
    local nav = CreateFrame("Button", nil, parent)
    UI.collectionNav = nav
    nav:SetPoint("TOPLEFT", INSET, -112)
    nav:SetSize(CONTENT_WIDTH, 50)
    Skin.Button(nav, "standard")
    Skin.Band(nav, "Parchment-Horizontal", .30, nil, .36)
    nav.icon = Skin.FramedIcon(nav, 4, -2, 46)
    nav.title = label(nav, "GameFontNormal", 55, -7, 155)
    nav.title:SetFont(Skin.FontPath(), 15, "")
    nav.title:SetWordWrap(false)
    nav.count = label(nav, "GameFontHighlightSmall", 216, -10, CONTENT_WIDTH - 260)
    nav.count:SetJustifyH("RIGHT")
    nav.count:SetWordWrap(false)
    nav.bar = Skin.ChronicleMeter(nav, 56, -32, CONTENT_WIDTH - 101, 6)
    local arrow = CreateFrame("Frame", nil, nav)
    arrow:SetPoint("RIGHT", -10, 0)
    arrow:SetSize(23, 23)
    Skin.Field(arrow)
    nav.down, nav.up = Skin.DownArrow(arrow), Skin.DownArrow(arrow, true)
    nav.down:SetPoint("CENTER"); nav.up:SetPoint("CENTER"); nav.up:Hide()

    local menu = CreateFrame("Frame", "ForeverCompletionistCollectionMenu", nav)
    UI.collectionMenu, menu.tiles = menu, {}
    table.insert(UISpecialFrames, "ForeverCompletionistCollectionMenu")
    menu:SetFrameStrata("HIGH")
    menu:EnableMouse(true)
    menu:SetPoint("TOPLEFT", nav, "BOTTOMLEFT", 0, -3)
    local gap, inset, height = 4, 8, 44
    local width = (CONTENT_WIDTH - 2 * inset - gap) / 2
    menu:SetSize(CONTENT_WIDTH, 2 * inset + math.ceil(#collectionViews / 2) * (height + gap) - gap)
    Skin.Field(menu)
    Skin.JournalFrame(menu)
    for i, spec in ipairs(collectionViews) do
        local tile = CreateFrame("Button", nil, menu)
        menu.tiles[i], tile.view = tile, spec[1]
        tile:SetPoint("TOPLEFT", inset + (i - 1) % 2 * (width + gap), -inset - math.floor((i - 1) / 2) * (height + gap))
        tile:SetSize(width, height)
        Skin.Button(tile, "standard")
        tile.selected = tile:CreateTexture(nil, "BACKGROUND", nil, 2)
        tile.selected:SetColorTexture(1, .63, .18, .22)
        tile.selected:SetAllPoints()
        tile.icon = Skin.FramedIcon(tile, 2, -2, 40)
        tile.icon:SetTexture(Skin.CollectionIcon(tile.view))
        tile.check = CreateFrame("Frame", nil, tile)
        tile.check:SetSize(15, 15)
        tile.check:SetPoint("TOPLEFT", 27, -25)
        Skin.Field(tile.check)
        local tick = tile.check:CreateTexture(nil, "OVERLAY")
        tick:SetAllPoints()
        Skin.SetIcon(tick, "done", true)
        tile.nameLabel = label(tile, "GameFontHighlight", 44, -7, width - 52)
        tile.nameLabel:SetWordWrap(false)
        tile.count = label(tile, "GameFontDisableSmall", 0, 0)
        tile.count:ClearAllPoints()
        tile.count:SetPoint("TOPRIGHT", -8, -8)
        tile.count:SetFont(Skin.FontPath(), 11, "")
        tile.count:SetWordWrap(false)
        tile.bar = Skin.ChronicleMeter(tile, 45, -28, width - 54, 4)
        tile:SetScript("OnClick", function(self)
            if KH.settings.view == self.view then menu:Hide() else UI.ShowView(self.view) end
        end)
    end
    if #menu.tiles % 2 == 1 then
        menu.placeholder = Skin.CollectionPlaceholder(menu, menu.tiles[#menu.tiles], gap, true)
    end
    menu:SetScript("OnEvent", function(self)
        if self:IsShown() and not self:IsMouseOver() and not nav:IsMouseOver() then self:Hide() end
    end)
    menu:SetScript("OnHide", function(self)
        nav.down:Show(); nav.up:Hide()
        self:UnregisterEvent("GLOBAL_MOUSE_DOWN")
    end)
    menu:Hide()
    nav:SetScript("OnClick", function()
        UI.HideTooltip()
        if menu:IsShown() then menu:Hide(); return end
        UI.collections.recipes.professions:Hide()
        local current = UI.collections[KH.settings.view]
        local search = current and current.search or UI.bookSearch
        search:ClearFocus()
        nav.down:Hide(); nav.up:Show()
        menu:RegisterEvent("GLOBAL_MOUSE_DOWN")
        menu:Show()
        UI.RefreshCollectionMenu()
    end)
    nav:SetScript("OnEnter", function(self)
        if not menu:IsShown() then UI.ShowTooltip(self, L("collections.choose"), {self.detail}) end
    end)
    nav:SetScript("OnLeave", UI.HideTooltip)
end

function UI.CreateBookList()
    local panel = UI.bookPanel
    UI.bookFilter, UI.bookPage = "all", 1

    UI.bookTabs = {}
    for i, spec in ipairs(bookFilters) do
        local b = button(panel, L(spec[2]), INSET, -174, CONTENT_WIDTH, function()
            UI.bookFilter, UI.bookPage = spec[1], 1
            UI.RenderBookList()
        end, "tab", 13)
        selectionMarker(b)
        UI.bookTabs[i] = b
    end
    fitTabRow(UI.bookTabs, INSET, -174, CONTENT_WIDTH, 12)

    local searchHint = L("books.search")
    UI.bookSearch = edit(panel, INSET + 6, -204, CONTENT_WIDTH - 12, searchHint, function()
        UI.bookPage = 1
        UI.RenderBookList()
    end)
    UI.bookSearchHint = label(UI.bookSearch, "GameFontDisableSmall", 8, -4, CONTENT_WIDTH - 28)
    UI.bookSearchHint:SetWordWrap(false)
    UI.bookSearchHint:SetText(searchHint)

    UI.bookRows = {}
    for i = 1, BOOK_ROWS do
        UI.bookRows[i] = collectionRow(panel, -234 - (i - 1) * 33, "books", function(entry)
            UI.bookSearch:ClearFocus()
            UI.OpenBook(entry.book)
        end, function(entry)
            return {entry.zone, L("books.status." .. entry.status)}
        end)
    end

    UI.bookEmpty = label(panel, "GameFontHighlight", INSET, -244, CONTENT_WIDTH)
    UI.bookPrev, UI.bookNext, UI.bookPages = mainPager(panel, PAGER_TOP, function()
        UI.bookPage = UI.bookPage - 1
        UI.RenderBookList()
    end, function()
        UI.bookPage = UI.bookPage + 1
        UI.RenderBookList()
    end)
end

function UI.RenderBookList()
    if not UI.bookRows or KH.settings.view ~= "books" then return end
    local map = C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")
    if map and not KH.LibraryData.zones[map] and C_Map.GetMapInfo then
        local info = C_Map.GetMapInfo(map)
        map = info and info.parentMapID or map
    end
    local query = UI.bookSearch:GetText() or ""
    local rows, delivered, held, total = KH.Books.List(UI.bookFilter, map, query)
    UI.bookSearchHint:SetShown(query == "")
    collectionHeader(delivered, total, L("books.progress", delivered, total, held))
    for i, b in ipairs(UI.bookTabs) do
        local selected = bookFilters[i][1] == UI.bookFilter
        b:SetEnabled(not selected); b.selected:SetShown(selected)
    end
    local pages = math.max(1, math.ceil(#rows / BOOK_ROWS))
    UI.bookPage = math.max(1, math.min(UI.bookPage, pages))
    local offset = (UI.bookPage - 1) * BOOK_ROWS
    UI.bookPrev:SetEnabled(UI.bookPage > 1)
    UI.bookNext:SetEnabled(UI.bookPage < pages)
    UI.bookPages:SetText(L("pagination.range", #rows > 0 and offset + 1 or 0, math.min(offset + BOOK_ROWS, #rows), #rows))
    UI.bookEmpty:SetText(L(query:find("%S") and "search.no_matches" or "books.empty"))
    UI.bookEmpty:SetShown(#rows == 0)
    for i, row in ipairs(UI.bookRows) do
        local entry = rows[offset + i]
        row.entry = entry
        row:SetShown(entry ~= nil)
        if entry then
            row.itemIcon:SetTexture(Skin.CollectionIcon("books", entry))
            Skin.SetIcon(row.icon, entry.status == "delivered" and "done" or entry.status == "held" and "held" or "books")
            row.name:SetText(entry.name)
            row.status:SetText(entry.zone .. " · " .. L("books.status." .. entry.status))
        end
    end
end

function UI.OpenBooks()
    UI.ShowCompact("books")
end

function UI.RefreshLibrary(changed)
    UI.RefreshChecklist()
    UI.RefreshCollectionMenu("books")
    KH.Chronicle.RefreshCollections(UI.chronicle, "books")
    UI.RenderBookList()
    local card = UI.questCard
    if card and card:IsShown() and card.refreshLibrary then card.refreshLibrary(changed) end
    local embedded = UI.ChronicleVisible() and UI.chronicle.page
    if embedded and embedded:IsShown() and embedded.refreshLibrary then embedded.refreshLibrary(changed) end
end

local function collectionMeta(entry, includeSource)
    if entry.gearSet then return KH.GearSets.SourceText(entry) end
    if entry.flight then return KH.Flights.Label(entry) end
    if entry.rareZone or entry.rare then return KH.Rares.SourceText(entry) end
    if entry.exploration then return KH.Explorer.SourceText(entry) end
    if entry.key then return L("keys.location." .. entry.location) .. "  ·  " .. entry.zone end
    if entry.recipe then
        local prof = entry.recipe.profession
        if prof then
            local status = entry.status == "unknown" and L("profession.unknown") or L("recipes.status." .. entry.status)
            return status .. "  ·  " .. KH.RecipeBook.Name(prof) .. (entry.recipe.skill and " " .. entry.recipe.skill or "")
        end
        local status = L("recipes.status." .. entry.status)
        return entry.recipe.skill and (status .. "  ·  " .. L("recipes.skill", entry.recipe.skill)) or status
    end
    local status = L("pets.status." .. entry.status)
    local faction = entry.faction or (entry.source and "shared")
    local meta = faction and L("collections.faction." .. faction) .. "  ·  " .. status or status
    if includeSource and entry.kind ~= "unknown" then
        local kind = entry.kind == "pvp" and L("mounts.kind.pvp") or L("pets.kind." .. entry.kind)
        meta = meta .. "  ·  " .. kind
    end
    return meta
end

local function openCollectionEntry(collection, entry, previous, host, selectedArea, fromBoss)
    if entry.gearSet then return UI.OpenGearSet(entry, previous, host) end
    if entry.rareZone then return UI.OpenRareZone(entry, previous, host) end
    if entry.rare then return UI.OpenRare(entry, previous, host) end
    if entry.exploration then return UI.OpenExploration(entry, previous, host) end
    local sections = {}
    local productIcon, productEffect, nextStep
    if collection.view == "mounts" then
        local usability = KH.Mounts.UsabilityText(entry)
        if usability then addSection(sections, L("mounts.usability"), usability) end
    end
    if entry.flight then
        local point = KH.Flights.Point(entry.id)
        addSection(sections, L("flights." .. entry.status), KH.Flights.SourceText(entry), nil,
            {itemIcon = Skin.CollectionIcon("flights")})
        addLocation(sections, L("flights.master"), point and bookLocation(point) or L("flights.noPin"),
            point and {point} or {}, host)
        local connections = {}
        local function back()
            local current = KH.Flights.Get(entry.id)
            if current then openCollectionEntry(collection, current, previous, host, selectedArea) end
        end
        for _, destination in ipairs(KH.Flights.Connections(entry.id)) do
            local row = destination
            local icon = row.status == "owned" and "done" or row.status == "missing" and "available" or "active"
            connections[#connections + 1] = {label = row.name, visual = {icon = icon,
                detail = L("flights." .. row.status)}, run = function()
                openCollectionEntry(collection, row, back, host, selectedArea)
            end}
        end
        addSection(sections, L("flights.routes"), nil, connections)
    elseif entry.key then
        nextStep = KH.NextStep.Key(entry)
        addSection(sections, L("keys.use"), L("keys.use." .. entry.id), nil,
            {itemIcon = Skin.CollectionIcon("keys", entry)})
        addSection(sections, L("pets.obtain"), KH.DungeonKeys.SourceText(entry))
    elseif entry.recipe then
        local area = selectedArea or KH.Adapter.CurrentZone()
        nextStep = KH.NextStep.Recipe(entry, area)
        productIcon, productEffect = KH.Cooking.Result(entry)
        addSection(sections, L(entry.recipe.profession and "profession.product" or "recipes.effect"), productEffect or L("recipes.loading_product"), nil, {itemIcon = productIcon or 134400})
        addSection(sections, L("recipes.ingredients"), KH.Cooking.Ingredients(entry))
        local gate = entry.recipe.requiresSpell
        if gate then
            local name = C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(gate)
            addSection(sections, L("profession.requires"), name or "#" .. gate)
        end
        local alts = KH.RecipeBook.Alts(entry.id)
        if #alts > 0 then addSection(sections, L("profession.knownBy"), table.concat(alts, ", ")) end
        addSection(sections, L("pets.obtain"), KH.Cooking.SourceText(entry))
        local nearby, other = {}, {}
        for _, source in ipairs(KH.Cooking.Sources(entry)) do
            local kind = L("recipes.source." .. source.kind)
            if #source.points == 0 then other[#other + 1] = {label = kind .. " · " .. source.title} end
            for _, point in ipairs(source.points) do
                local list = point.area == area and nearby or other
                list[#list + 1] = {point = point, label = kind .. " · " .. source.title .. " — " ..
                    KH.Adapter.ZoneName(point.area) .. (" %.1f, %.1f"):format(point.x, point.y)}
            end
        end
        for index, group in ipairs({nearby, other}) do
            local actions, lines = {}, {}
            for _, row in ipairs(group) do
                local action = row.point and row.point.map and waypointActions({row.point}, row.label, true, host)
                if action then actions[#actions + 1] = action[1] else lines[#lines + 1] = row.label end
            end
            if #group > 0 then addSection(sections, L(index == 1 and "recipes.zone" or "recipes.sources"),
                table.concat(lines, "\n"), actions) end
        end
    else
        local point = entry.point
        local actions = point and waypointActions({point}, point.title .. " · " .. bookLocation(point), true, host)
        local visual
        if collection.view == "tabards" then
            visual = {itemIcon = Skin.CollectionIcon("tabards", entry)}
            if DressUpItemLink then
                actions = actions or {}
                actions[#actions + 1] = {label = L("tabards.try_on"), run = function()
                    DressUpItemLink("item:" .. entry.item)
                end}
            end
        end
        addSection(sections, L("pets.obtain"), collection.provider.SourceText(entry), actions, visual)
    end
    if entry.level then
        local requirement = entry.class and L("mounts.class_level", L("mounts.class." .. entry.class), entry.level)
            or L("mounts.level." .. entry.level)
        addSection(sections, L("mounts.riding"), requirement)
    end
    if entry.item then
        local itemName = C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(entry.item)
        addSection(sections, L(collection.locale .. ".item"), itemName and (itemName .. "  ·  #" .. entry.item) or "#" .. entry.item)
    end
    local subtitle = collectionMeta(entry, true) .. "  ·  #" .. entry.id
    local preview = {entry = entry, collection = collection, nextStep = nextStep, selectedArea = selectedArea}
    local profession = entry.recipe and host and host.album and host.album.category == "professions"
    local presentation = {host = host, embedded = fromBoss and host and host ~= UI.chronicle,
        backLabel = L(fromBoss and "loot.backBoss" or profession and "profession.back" or "album.back"), nextStep = nextStep}
    local card, pageTop = showCard(entry.name, subtitle, sections, previous or function() UI.questCard:Hide() end,
        nil, nil, preview, nil, presentation)
    if fromBoss then
        card.refreshLoot = function(view)
            if view == "sets" then return end
            local status = KH.RecipeBook.Status(entry.id, entry.recipe)
            if status == entry.status and KH.NextStep.Recipe(entry, selectedArea or KH.Adapter.CurrentZone()) == nextStep then return end
            local offset = card.scroll:GetVerticalScroll()
            entry.status = status
            openCollectionEntry(collection, entry, previous, host, selectedArea, true)
            card.scroll:SetVerticalScroll(math.min(offset, card.scroll:GetVerticalScrollRange()))
        end
    end
    if entry.recipe and entry.recipe.output and not (productIcon and productEffect) then
        local product = sections[1]
        local function refresh(final)
            if card.collection ~= preview or not card:IsShown() or (host and not host:IsShown()) then return true end
            local icon, effect = KH.Cooking.Result(entry)
            local body = effect or (final and not productEffect and L("recipes.no_effect")) or product.body
            productIcon, productEffect = icon or productIcon, effect or productEffect
            if product.body ~= body or (productIcon and product.visual.itemIcon ~= productIcon) then
                product.body, product.visual.itemIcon = body, productIcon or product.visual.itemIcon
                drawCardContents(card, entry.name, subtitle, sections, preview, presentation, pageTop)
            end
            return productEffect ~= nil and productIcon ~= nil
        end
        -- An uncached item may arrive well after the card opens. Spell text can also
        -- become available a frame later than the item itself.
        local function checkLoaded()
            if not refresh(false) then C_Timer.After(.5, function() refresh(true) end) end
        end
        local item = Item and Item.CreateFromItemID and Item:CreateFromItemID(entry.recipe.output)
        if item and not item:IsItemDataCached() then
            item:ContinueOnItemLoad(checkLoaded)
        else
            C_Timer.After(.25, checkLoaded)
        end
    end
end

UI.OpenCollectionEntry = openCollectionEntry

local rareIndicators = {
    account = {"held", {.36, .70, 1}}, seen = {"available", {1, .73, .22}},
    unknown = {"search", {.40, .37, .33}},
}
local rareDone = {"done", {.34, .68, .43}}
local function rareIndicator(row, medal)
    if medal and row.status == "manual" then return rareIndicators.seen end
    return rareIndicators[row.status] or rareDone
end

function UI.OpenRareZone(entry, previous, host)
    local rares = KH.Rares
    local medal = host and host.medalPane
    local zone = medal and rares.Zone(entry.id) or rares.Zone(entry.id, entry.onlyMissing, entry.query)
    if not zone then return end
    local sections, missing, done = {}, {}, {}
    local card
    local function inspect(member)
        local offset = card.scroll:GetVerticalScroll()
        UI.OpenRare(member, function()
            local list = UI.OpenRareZone(zone, previous, host)
            if list then list.scroll:SetVerticalScroll(math.min(offset, list.scroll:GetVerticalScrollRange())) end
        end, host)
    end
    table.sort(zone.mobs, function(a, b)
        if a.name ~= b.name then return a.name < b.name end
        return a.id < b.id
    end)
    for _, row in ipairs(zone.mobs) do
        local member = row
        local credited = row.done and (not medal or KH.Achievements.CountsForRareMedal(row.status))
        local dest = credited and done or missing
        local indicator = rareIndicator(row, medal)
        dest[#dest + 1] = {
            label = row.name,
            visual = {icon = indicator[1], color = indicator[2],
                detail = rares.Level(row.rare) .. "  ·  " .. rares.SourceText(row)},
            run = function() inspect(member) end,
        }
    end
    -- This is a fresh, unfiltered zone snapshot when opened from a medal.
    if medal then zone.done = #done end
    if zone.done == zone.total then
        addSection(sections, L("rares.complete"), zone.name, nil, {icon = "done"})
    end
    if #missing > 0 then addSection(sections, L("rares.remaining", #missing), nil, missing) end
    if #done > 0 then addSection(sections, L("rares.earned", #done), nil, done) end
    if #zone.mobs == 0 and zone.done ~= zone.total then
        addSection(sections, L("rares.tab"), L("search.no_matches"))
    end
    local preview = {entry = zone, collection = UI.collections.rares}
    card = showCard(zone.name, rares.SourceText(zone), sections, previous or function() UI.questCard:Hide() end,
        nil, nil, preview, nil, {host = host, embedded = medal,
            backLabel = L(medal and "aw.back_medal" or "album.back")})
    return card
end

function UI.OpenRare(entry, previous, host)
    local rares, mob = KH.Rares, entry.rare
    local sections, actions = {}, {}
    local label = rares.SourceText(entry)
    local description = L("rares.info." .. entry.status)
    local medal = host and host.medalPane
    local indicator = rareIndicator(entry, medal)
    addSection(sections, label, description, nil, {icon = indicator[1]})
    local points, dungeon, patrol = rares.Points(mob)
    for _, point in ipairs(points) do
        local place = dungeon and L("rares.entrance") or L("rares.spot", #actions + 1)
        local location = ("%s  ·  %.1f, %.1f"):format(place, point.x, point.y)
        actions[#actions + 1] = waypointActions({point}, location, false, host)[1]
    end
    local hint = dungeon and L("rares.instance") or #points == 0 and L("rares.unmapped")
        or patrol and L("rares.patrol") or L("rares.spawns")
    addSection(sections, L("rares.find"), hint, actions)
    if not entry.done or entry.status == "manual" then
        local undo = entry.status == "manual"
        addSection(sections, L("rares.history"), medal and L("aw.rare_credit") or nil, {{
            label = L(undo and "rares.undo" or "rares.mark"),
            visual = {icon = undo and "active" or "done"},
            run = function() rares.Manual(entry.id) end,
        }})
    end
    entry.icon = Skin.CollectionIcon("rares")
    local subtitle = KH.Adapter.ZoneName(mob.area) .. "  ·  " .. rares.Level(mob) .. "  ·  #" .. mob.id
    showCard(mob.name, subtitle, sections, previous or function() UI.questCard:Hide() end, nil, nil,
        {entry = entry, collection = UI.collections.rares}, nil, {host = host, embedded = medal,
            backLabel = L(medal and "aw.back_zone" or "album.back")})
end

function UI.OpenExploration(entry, previous, host)
    local sections, missing, discovered, unmapped = {}, {}, {}, {}
    for _, place in ipairs(entry.places) do
        local p = place.point
        if place.done then
            discovered[#discovered + 1] = place.name
        elseif p then
            local label = ("%s  ·  %.1f, %.1f"):format(place.name, p.x, p.y)
            missing[#missing + 1] = waypointActions({p}, label, false, host)[1]
        else
            unmapped[#unmapped + 1] = place.name
        end
    end
    if entry.status == "unknown" then
        addSection(sections, L("explore.title"), L("explore.waiting"))
    elseif entry.status == "owned" then
        addSection(sections, L("explore.complete"), entry.name, nil, {icon = "done"})
    end
    addSection(sections, L("explore.missing", #missing), nil, missing)
    addSection(sections, L("explore.unmapped"), unmapped)
    addSection(sections, L("explore.found", #discovered), discovered)
    local preview = {entry = entry, collection = UI.collections.exploration}
    showCard(entry.name, KH.Explorer.SourceText(entry), sections, previous or function() UI.questCard:Hide() end,
        nil, nil, preview, nil, {host = host, backLabel = L("album.back")})
end

-- Keep the selected area when returning from a book, recipe or quest card.
function UI.OpenZoneChecklist(summary, selected)
    if not summary then return end
    local area = summary.zoneID
    local map = KH.Adapter.UiMap(area)
    if KH.Adapter.IsDungeon(area) or not map then return UI.OpenCompletion(summary) end
    local sections, main, localRows = {}, {}, {}
    local function reopen(view)
        UI.OpenZoneChecklist(KH.Adapter.Scan(area) or summary, view)
    end
    local function back() reopen() end
    local function metric(label, icon, done, total, known, run, texture)
        local valid = known and total > 0
        local percent = valid and 100 * done / total or nil
        return {label = label .. (valid and ("   ·   %d / %d"):format(done, total) or ""),
            visual = {icon = icon, texture = texture, percent = percent,
                marker = valid and (math.floor(percent) .. "% ›") or "— ›",
                color = percent == 100 and {.34, .68, .43} or nil}, run = run}
    end
    main[1] = metric(L("explore.quests"), "quests", summary.done, summary.total,
        summary.loaded and (summary.unknown or 0) == 0, function() UI.OpenCompletion(summary, nil, 1, back) end)
    local zone = KH.Explorer.ForMap(map)
    if zone then
        main[#main + 1] = metric(L("explore.title"), "zone", zone.done, zone.total,
            zone.status ~= "unknown", function() UI.OpenExploration(zone, back) end, zone.icon)
    end
    local rareZone = KH.Rares.Zone(area)
    if rareZone then
        main[#main + 1] = metric(L("rares.tab"), "search", rareZone.done, rareZone.total, true,
            function() UI.OpenRareZone(rareZone, back) end, Skin.CollectionIcon("rares"))
    end
    local group
    for _, g in ipairs(KH.Explorer.LocalGroups(area)) do
        local view = g.view
        if selected == view then group = g end
        localRows[#localRows + 1] = metric(g.title, view, g.done, g.total, g.unknown == 0,
            function() reopen(view) end, Skin.CollectionIcon(view))
    end
    if group then
        local actions = {}
        local function returnToList() reopen(group.view) end
        for _, entry in ipairs(group.rows) do
            local row = entry
            local detail = row.book and L("books.status." .. row.status) or collectionMeta(row)
            actions[#actions + 1] = {label = row.name, visual = {icon = group.view,
                texture = Skin.CollectionIcon(group.view, row), detail = detail}, run = function()
                if row.book then UI.OpenBook(row.book, returnToList)
                else UI.OpenCollectionEntry(UI.collections[group.view], row, returnToList, nil, area) end
            end}
        end
        addSection(sections, group.title, #actions == 0 and L("explore.local_done")
            or group.unknown > 0 and L("explore.unknown") or nil, actions)
    else
        if KH.QuestProgress.HasDestination(area) then
            main[#main + 1] = {label = L("prep.title"), visual = {icon = "pin"},
                run = function() UI.OpenPreparation(area, back) end}
        end
        addSection(sections, L("explore.progress"), nil, main)
        addSection(sections, L("explore.local"), #localRows == 0 and L("explore.no_sources") or L("explore.scope"), localRows)
    end
    local card = showCard(summary.zoneName, L("completion.button"), sections, group and back or nil)
    card.refreshChecklist = function(newSummary)
        local offset = card.scroll:GetVerticalScroll()
        UI.OpenZoneChecklist(newSummary and newSummary.zoneID == area and newSummary or summary, selected)
        card.scroll:SetVerticalScroll(math.min(offset, card.scroll:GetVerticalScrollRange()))
    end
end

function UI.RefreshChecklist(summary)
    local card = UI.questCard
    if card and card:IsShown() and card.refreshChecklist and not InCombatLockdown() then
        card.refreshChecklist(summary)
    end
end

function UI.OpenCompanion(entry)
    openCollectionEntry(UI.collections.companions, entry)
end

function UI.SelectProfession(prof)
    local list = UI.collections.recipes
    list.professions:Hide()
    KH.settings.recipeProfession = prof
    list.page = 1
    list.search:SetText("")
    if KH.settings.view == "recipes" and UI.frame:IsShown() and not UI.globalQuery then
        UI.RenderCollections()
    else
        UI.ShowCompact("recipes")
    end
end

local function renderCollectionRows(collection, rows, offset)
    for i, row in ipairs(collection.rows) do
        local entry = rows[offset + i]
        row.entry = entry
        row:SetShown(entry ~= nil)
        if entry then
            if entry.rareZone then
                UI.SetZoneArt(row.itemIcon, entry.id, entry.dungeon)
            else
                row.itemIcon:SetTexture(Skin.CollectionIcon(collection.view, entry))
            end
            Skin.SetIcon(row.icon, entry.status == "owned" and "done"
                or entry.status == "missing" and "available" or "blocked")
            row.name:SetText(entry.status == "owned" and "|cff73cf73" .. entry.name .. "|r" or entry.name)
            row.status:SetText(collectionMeta(entry))
        end
    end
end

-- Both entry points keep one button per skill. Move the buttons, never swap
-- their callbacks or use the last selected catalog to infer a profession.
local function professionGrid(grid, width, large, choose)
    local book = KH.RecipeBook
    local inset, gap, height = large and 16 or 8, large and 8 or 4, large and 54 or 40
    local column = (width - 2 * inset - gap) / 2
    local top, rowGap = large and 0 or inset, large and 6 or gap
    local pitch = height + rowGap
    local left, size = large and 57 or 41, large and 46 or 34
    grid:SetSize(width, 2 * top + math.ceil(#book.order / 2) * pitch - rowGap)
    grid.tiles = {}
    for _, prof in ipairs(book.order) do
        local tile = CreateFrame("Button", nil, grid)
        grid.tiles[prof] = tile
        tile:SetSize(column, height)
        Skin.Button(tile, "standard")
        if large then
            tile.bar = Skin.SmallMeter(tile, 143, -34, column - 171, 6)
            label(tile, "GameFontNormal", column - 18, -17, 14):SetText("›")
        else
            tile.selected = tile:CreateTexture(nil, "BACKGROUND", nil, 2)
            tile.selected:SetColorTexture(1, .63, .18, .22)
            tile.selected:SetAllPoints()
        end
        local margin = (height - size) / 2
        tile.icon = Skin.FramedIcon(tile, margin, -margin, size)
        tile.icon:SetTexture(book.Icon(prof))
        tile.name = label(tile, "GameFontHighlightSmall", left, large and -8 or -5, column - left - (large and 25 or 4))
        tile.name:SetFont(Skin.FontPath(), large and 14 or 12, "")
        tile.name:SetWordWrap(false)
        tile.count = label(tile, "GameFontDisableSmall", left, large and -29 or -22, large and 82 or column - left - 4)
        if large then tile.count:SetFont(Skin.FontPath(), 12, "") end
        tile:SetScript("OnClick", function() choose(prof) end)
    end
    function grid.refresh(selected)
        for i, prof in ipairs(book.Ordered()) do
            local tile = grid.tiles[prof]
            tile:ClearAllPoints()
            tile:SetPoint("TOPLEFT", inset + ((i - 1) % 2) * (column + gap),
                -top - math.floor((i - 1) / 2) * pitch)
            tile.name:SetText(book.Name(prof))
            local active = book.Active(prof)
            local catalog = active == false
            local known, total, checked = book.Count(prof)
            tile.icon:SetDesaturated(catalog)
            tile:SetAlpha(catalog and (prof == selected and .86 or .72) or 1)
            if tile.selected then tile.selected:SetShown(prof == selected) end
            if tile.bar then
                tile.bar:SetShown(checked > 0)
                Skin.Progress(tile.bar, total > 0 and known == total)
                tile.bar:SetValue(total > 0 and known / total or 0)
            end
            if active then
                tile.count:SetText((checked > 0 and known or "—") .. " / " .. total)
            else
                tile.count:SetText(catalog and L("profession.catalog") or "—")
            end
        end
    end
end

function UI.CreateProfessionPicker(list)
    local book = KH.RecipeBook
    local menu = CreateFrame("Frame", "ForeverCompletionistProfessionMenu", list.panel)
    list.professions = menu
    table.insert(UISpecialFrames, "ForeverCompletionistProfessionMenu")
    menu:SetFrameStrata("HIGH")
    menu:EnableMouse(true)
    menu:SetPoint("TOPLEFT", INSET, -219)
    Skin.Field(menu)
    Skin.JournalFrame(menu)
    professionGrid(menu, CONTENT_WIDTH, false, UI.SelectProfession)
    function list.showProfessions()
        UI.collectionMenu:Hide()
        list.search:ClearFocus()
        menu.refresh(book.Selected())
        menu:RegisterEvent("GLOBAL_MOUSE_DOWN")
        menu:Show()
    end
    list.professionButton = button(list.panel, "", INSET + 158, -192, CONTENT_WIDTH - 158, function()
        if menu:IsShown() then menu:Hide() else list.showProfessions() end
    end, "standard", 12)
    menu:SetScript("OnEvent", function(self)
        if not self:IsMouseOver() and not list.professionButton:IsMouseOver() then self:Hide() end
    end)
    menu:SetScript("OnHide", function(self) self:UnregisterEvent("GLOBAL_MOUSE_DOWN") end)
    list.panel:SetScript("OnHide", function() menu:Hide() end)
    menu:Hide()
end

local function collectionPage(list, total)
    local size = #list.rows
    local pages = math.max(1, math.ceil(total / size))
    list.page = math.max(1, math.min(list.page, pages))
    local offset = (list.page - 1) * size
    list.prev:SetEnabled(list.page > 1)
    list.next:SetEnabled(list.page < pages)
    list.pages:SetText(L("pagination.range", total > 0 and offset + 1 or 0, math.min(offset + size, total), total))
    return offset
end

-- Keep the Chronicle's filters and page separate from the compact recipe list.
-- Only the current profession is queried, and only while its list is open.
function UI.CreateProfessionPanel(host, text)
    local book = KH.RecipeBook
    local parent = host.album.panel
    local width = parent:GetWidth()
    local panel = CreateFrame("Frame", nil, parent)
    panel:SetAllPoints()
    panel.title = text(panel, "GameFontNormal", 16, -12, width - 196, 20)
    panel.note = text(panel, "GameFontDisableSmall", 16, -40, width - 32, 12)
    local grid = CreateFrame("Frame", nil, panel)
    panel.grid = grid
    grid:SetPoint("TOPLEFT", 0, -72)
    Skin.Divider(grid, 16, 10, width - 32)

    local list = CreateFrame("Frame", nil, panel)
    panel.list, list.view, list.rows = list, "recipes", {}
    list:SetAllPoints()
    list.back = button(list, L("panel.back"), width - 156, -11, 140, function()
        panel.open()
    end, "standard", 12)
    local function reset()
        list.page = 1
        panel.refresh()
    end
    list.search = edit(list, 16, -65, width - 198, L("recipes.search"), reset)
    list.searchHint = text(list.search, "GameFontDisableSmall", 8, -4, width - 214, 12)
    list.searchHint:SetText(L("recipes.search"))
    list.missing = preferenceCheck(list, L("pets.only_missing"), width - 165, -65, 125, reset)
    list:SetScript("OnHide", function() list.search:ClearFocus() end)
    local function details(entry)
        if InCombatLockdown() then return end
        openCollectionEntry(UI.collections.recipes, entry, function() KH.Chronicle.ShowDashboard(host) end, host)
    end
    local function tooltip(entry)
        return {collectionMeta(entry, true), KH.Cooking.SourceText(entry)}
    end
    for i = 1, 10 do
        list.rows[i] = collectionRow(list, -101 - (i - 1) * 36, "recipes", details, tooltip, 16, width - 32)
    end
    list.empty = text(list, "GameFontDisableSmall", 16, -115, width - 32, 13)
    list.prev = button(list, "‹", 16, -468, 42, function()
        list.page = list.page - 1
        panel.refresh()
    end, "primary", 20)
    list.next = button(list, "›", width - 58, -468, 42, function()
        list.page = list.page + 1
        panel.refresh()
    end, "primary", 20)
    list.pages = text(list, "GameFontHighlightSmall", 65, -474, width - 130, 12)
    list.pages:SetJustifyH("CENTER")

    function panel.refresh()
        local prof = panel.profession
        if not prof then
            panel.title:SetText(L("profession.title"))
            panel.note:SetText(L("profession.intro"))
            grid.refresh()
            return
        end
        local active = book.Active(prof)
        list.missing:SetEnabled(active == true)
        list.missing.captionButton:SetEnabled(active == true)
        if not active then list.missing:SetChecked(false) end
        local query = list.search:GetText() or ""
        list.searchHint:SetShown(query == "")
        local rows, counts = KH.Cooking.List(nil, list.missing:GetChecked(), query, nil, nil, nil, prof)
        panel.title:SetText(book.Name(prof))
        local note = active == false and L("profession.browse") or L("profession.open", book.Name(prof))
        if counts.ready and counts.target > 0 then
            note = L("recipes.progress", counts.owned, counts.target, math.floor(100 * counts.owned / counts.target))
        end
        panel.note:SetText(note)
        list.empty:SetShown(#rows == 0)
        list.empty:SetText(L(query:find("%S") and "search.no_matches" or "recipes.empty"))
        renderCollectionRows(list, rows, collectionPage(list, #rows))
    end

    function panel.open(prof)
        panel.profession, list.page = prof, 1
        list.search:SetText("")
        list.missing:SetChecked(false)
        grid:SetShown(prof == nil)
        list:SetShown(prof ~= nil)
        panel.refresh()
    end
    professionGrid(grid, width, true, panel.open)
    return panel
end

-- Keep this browser under the Chronicle header, including the outfit, source
-- and encounter cards. Compact panel filters are independent of this list.
function UI.CreateGearPanel(frame, text)
    local parent = frame.album.panel
    local panel = CreateFrame("Frame", nil, parent)
    panel:SetPoint("TOPLEFT")
    panel:SetSize(parent:GetWidth(), parent:GetHeight())
    panel.gearBrowser = true
    local list = CreateFrame("Frame", nil, panel)
    list:SetAllPoints()
    panel.list = list
    list.page, list.scope, list.rows, list.tabs = 1, 1, {}, {}
    local width = panel:GetWidth() - 32

    local function reset()
        list.page = 1
        panel.refresh()
    end
    list.title = text(list, "GameFontNormal", 16, -14, 158, 19)
    local scopes = {unpack(KH.GearSets.scopes)}
    scopes[#scopes+1] = "weapons.tab"
    local function selectScope(index, page)
        local weapons = index == #scopes
        if weapons ~= (list.scope == #scopes) then
            local query, missing = list.search:GetText(), list.missing:GetChecked()
            list.search:SetText(list.otherQuery or "")
            list.missing:SetChecked(list.otherMissing == true)
            list.otherQuery, list.otherMissing = query, missing
        end
        list.scope, list.page = index, page or 1
        panel.refresh()
    end
    -- Keep the weapon categories inside the Chronicle, with no second window.
    local picker = CreateFrame("Frame", nil, panel)
    picker:SetAllPoints()
    picker:Hide()
    panel.weaponPicker, picker.tiles = picker, {}
    text(picker, "GameFontNormal", 16, -14, width - 190, 18):SetText(L("weapons.choose"))
    text(picker, "GameFontDisableSmall", 16, -44, width, 11):SetText(L("weapons.browse"))
    local looks = KH.WeaponLooks
    local function showCount(tile, counts)
        tile.count:SetText(looks.Fraction(counts))
        if not counts or counts.verified == 0 then
            tile.count:SetTextColor(.76, .70, .59)
        elseif counts.owned == counts.verified and counts.unknown == 0 then
            tile.count:SetTextColor(.63, .82, .64)
        else
            tile.count:SetTextColor(.99, .80, .48)
        end
    end

    -- The All row and the type picker share a single, interruptible scan.
    local pending
    local function fillNext()
        pending = false
        local all = list:IsVisible() and list.scope == 1 and not list.search:GetText():find("%S")
        if not picker:IsVisible() and not all then return end
        for i, tile in ipairs(picker.tiles) do
            if not looks.Counts(i, true) then
                showCount(tile, looks.Counts(i))
                if i < #picker.tiles then
                    pending = true
                    C_Timer.After(0, fillNext)
                    return
                end
                break
            end
        end
        if all then panel.refresh() end
    end
    local function requestCounts()
        if not pending then
            pending = true
            C_Timer.After(0, fillNext)
        end
    end
    local function refreshPicker()
        for i, tile in ipairs(picker.tiles) do
            local counts = looks.Counts(i, true)
            if counts then showCount(tile, counts) else requestCounts() end
            tile.selected:SetShown(i == list.family)
        end
    end

    function panel.showWeapons()
        -- A type list is a child of the picker. Going up from it must
        -- not replace the original sets tab with the list we just left.
        if list.scope ~= #scopes then
            picker.returnScope, picker.returnPage = list.scope, list.page
        end
        if panel.page then panel.page:Hide() end
        list:Hide()
        picker:Show()
        refreshPicker()
    end
    picker.back = button(picker, L("panel.back"), 16 + width - 150, -10, 150, function()
        picker:Hide()
        list:Show()
        selectScope(picker.returnScope or 1, picker.returnPage)
    end)
    local columns = math.floor((width - 10) / 2)
    for i, family in ipairs(KH.WeaponLooks.families) do
        local tile = button(picker, "", 16 + (i-1)%2 * (columns+10), -68 - math.floor((i-1)/2)*47,
            columns, function()
                if InCombatLockdown() then return end
                local changed = list.family ~= i
                list.family = i
                picker:Hide()
                list:Show()
                if changed then
                    if list.scope == #scopes then list.search:SetText("") else list.otherQuery = "" end
                end
                if list.scope ~= #scopes or changed then selectScope(#scopes) else panel.refresh() end
            end, "action")
        tile:SetHeight(43)
        Skin.CardAction(tile)
        tile.icon = Skin.FramedIcon(tile, 3, -2, 39)
        tile.icon:SetTexture(Skin.CollectionIcon("weapons",{item=family.icon}))
        tile.icon:SetTexCoord(.07,.93,.07,.93)
        tile.name = text(tile, "GameFontHighlight", 50, -12, columns - 174, 13)
        tile.name:SetText(looks.Title(i))
        tile.count = text(tile, "GameFontNormal", columns - 115, -13, 82, 12)
        tile.count:SetJustifyH("RIGHT")
        showCount(tile, nil)
        tile.arrow = Skin.RightArrow(tile, 10)
        selectionMarker(tile)
        picker.tiles[i] = tile
    end
    local backWidth = 96
    list.pickWeapon = button(list, L("panel.back"), 16 + width - backWidth, -10, backWidth, panel.showWeapons)
    for index, key in ipairs(scopes) do
        local tab = button(list, L(key), 0, 0, 1, function()
            if index == #scopes then return panel.showWeapons() end
            selectScope(index)
        end, "tab", 13)
        selectionMarker(tab)
        list.tabs[index] = tab
    end
    local function layoutHeader(weapons)
        local title = weapons and looks.Title(list.family) or L("sets.tab")
        if list.title:GetText() == title then return end
        list.title:SetText(title)
        list.title:SetFont(Skin.FontPath(), 19, "")
        if list.title:GetUnboundedStringWidth() > list.title:GetWidth() then
            list.title:SetFont(Skin.FontPath(), 16, "")
        end
        list.pickWeapon:SetShown(weapons)
        fitTabRow(list.tabs, 180, -10, width - 164 - (weapons and backWidth + 10 or 0), 14)
    end
    Skin.Divider(list, 16, -41, width)
    list.search = edit(list, 16, -51, 284, L("sets.search"), reset)
    list.searchHint = text(list.search, "GameFontDisableSmall", 8, -4, 268, 11)
    list.search:SetScript("OnEnter", function(self)
        UI.ShowTooltip(self, list.searchHint:GetText(), {L("search.by_name_or_id")})
    end)
    list.missing = preferenceCheck(list, L("pets.only_missing"), 314, -51, 119, reset)
    list.classes = preferenceCheck(list, L("sets.classes"), 464, -51, 135, reset)
    local info = CreateFrame("Frame", nil, list)
    list.weaponInfo = info
    info:SetPoint("TOPLEFT", 464, -51)
    info:SetSize(width - 448, 22)
    info:EnableMouse(true)
    rowIcon(info, "info", 18, 0)
    info.label = text(info, "GameFontHighlightSmall", 23, -4, info:GetWidth() - 23, 11)
    info:SetScript("OnEnter", function(self)
        UI.ShowTooltip(self, L("weapons.about"), {
            L("weapons.selection"), L("weapons.shared"), L("weapons.verified"),
        })
    end)
    info:SetScript("OnLeave", UI.HideTooltip)
    info:SetScript("OnHide", UI.HideTooltip)
    list.tip = text(list, "GameFontDisableSmall", 16, -85, width - 114, 11)
    list.count = text(list, "GameFontNormal", 16 + width - 110, -84, 110, 12)
    list.count:SetJustifyH("RIGHT")
    local search
    list:SetScript("OnHide", function()
        list.search:ClearFocus()
        if search and not search.done then search = nil end
    end)

    -- While browsing, put a single route into the weapon wardrobe above
    -- the sets. A search instead returns individual, directly usable looks.
    local function includeWeapons(rows, query, missing)
        if not query:find("%S") then
            search = nil
            local counts = looks.Overview()
            if not counts then requestCounts() end
            if not missing or (counts and counts.verified > counts.owned) then
                local verified = counts and counts.verified or 0
                local done = counts and counts.owned or 0
                local status = done < verified and "missing" or
                    (verified > 0 and counts.unknown == 0 and "owned" or "unknown")
                table.insert(rows, 1, {weaponIndex=true, name=L("weapons.choose"),
                    group=L("weapons.allTypes",#looks.families), status=status, counts=counts,
                    percent=verified > 0 and math.floor(100 * done / verified) or nil})
            end
            return not counts
        end
        local same = search and search.query == query and search.missing == missing
        if not same or search.revision ~= looks.revision then
            local current = {query=query,missing=missing,revision=looks.revision,rows=same and search.rows or {}}
            search = current
            local function active()
                return search == current and list:IsVisible() and list.scope == 1
            end
            local function finished(matches)
                if not active() then return end
                current.rows, current.done = matches, true
                panel.refresh()
            end
            local matches = looks.SearchAll(query, missing, active, finished)
            if matches then current.rows, current.done = matches, true end
        end
        for _, row in ipairs(search.rows) do rows[#rows+1] = row end
        return not search.done
    end

    function panel.open()
        if panel.page then panel.page:Hide() end
        picker:Hide()
        list:Show()
        panel.refresh()
    end
    local function openRow(self)
        if not self.entry or InCombatLockdown() then return end
        if self.entry.weaponIndex then return panel.showWeapons() end
        list:Hide()
        if self.entry.weapon then return UI.OpenWeaponLook(self.entry.item, panel.open, panel) end
        UI.OpenGearSet(self.entry, panel.open, panel, list.missing:GetChecked() == true)
    end
    for i = 1, 8 do
        local row = button(list, "", 16, -109 - (i-1)*44, width, openRow, "action")
        row:SetHeight(41)
        Skin.CardAction(row)
        row.icon = Skin.FramedIcon(row, 2, -1, 39)
        row.icon:SetTexCoord(.07,.93,.07,.93)
        row.name = text(row, "GameFontHighlight", 47, -4, width - 236, 13)
        row.group = text(row, "GameFontDisableSmall", 47, -22, width - 236, 11)
        row.status = rowIcon(row, "blocked", 17, width - 180)
        row.progress = text(row, "GameFontNormal", width - 159, -5, 120, 12)
        row.progress:SetJustifyH("RIGHT")
        row.bar = Skin.ChronicleMeter(row, width - 155, -26, 116, 6)
        row.arrow = Skin.RightArrow(row, 12)
        list.rows[i] = row
    end
    list.empty = text(list, "GameFontDisableSmall", 16, -129, width, 13)
    list.empty:SetJustifyH("CENTER")
    list.prev = button(list, "‹", 16, -467, 42, function()
        list.page = list.page - 1
        panel.refresh()
    end, "standard", 18)
    list.next = button(list, "›", 16 + width - 42, -467, 42, function()
        list.page = list.page + 1
        panel.refresh()
    end, "standard", 18)
    list.pages = text(list, "GameFontHighlightSmall", 65, -474, width - 98, 12)
    list.pages:SetJustifyH("CENTER")

    function panel.refresh()
        if picker:IsShown() then return refreshPicker() end
        if not list:IsShown() then
            local page = panel.page
            if page and page.refreshGearSet then page.refreshGearSet() end
            return
        end
        local query = list.search:GetText() or ""
        local weapons = list.scope == #scopes
        local all = list.scope == 1
        -- Retain the All results while browsing weapon types so the
        -- pager can restore the original page before the next refresh.
        if not all and not weapons then search = nil end
        local countWidth = all and 164 or 110
        list.tip:SetWidth(width - countWidth - 4)
        list.count:SetWidth(countWidth)
        list.count:ClearAllPoints()
        list.count:SetPoint("TOPRIGHT", -16, -84)
        layoutHeader(weapons)
        list.searchHint:SetText(L(weapons and "weapons.search" or all and "weapons.allSearch" or "sets.search"))
        list.searchHint:SetShown(query == "")
        list.classes:SetShown(not weapons)
        list.classes.captionButton:SetShown(not weapons)
        info:SetShown(weapons)
        local rows, counts, loading
        if weapons then
            rows, counts = KH.WeaponLooks.List(list.missing:GetChecked(), query, list.family)
            info.label:SetText(L("weapons.sample", counts.items))
            list.tip:SetText(L("weapons.tip", counts.unknown))
            list.count:SetText(looks.Fraction(counts))
        else
            rows, counts = KH.GearSets.List(false, list.missing:GetChecked(), query, false,
                list.scope, list.classes:GetChecked())
            if all then loading = includeWeapons(rows, query, list.missing:GetChecked() == true) end
            list.tip:SetText(L(loading and "weapons.reading" or all and "weapons.allTip"
                or counts.ready and "sets.tip" or "sets.waiting"))
            local total = counts.ready and L("chronicle.fraction",counts.owned,counts.target) or "—"
            list.count:SetText(all and (L("sets.tab") .. "  ·  " .. total) or total)
        end
        for i, tab in ipairs(list.tabs) do
            tab.selected:SetShown(i == list.scope)
            tab:SetEnabled(i ~= list.scope)
        end
        list.empty:SetShown(#rows == 0 and not loading)
        list.empty:SetText(L(query:find("%S") and "search.no_matches" or weapons and "weapons.empty"
            or all and "weapons.allEmpty" or "sets.empty"))
        local offset = collectionPage(list,#rows)
        for i, row in ipairs(list.rows) do
            local entry = rows[offset+i]
            row.entry = entry
            row:SetShown(entry ~= nil)
            if entry then
                if entry.weapon then KH.GearSets.Request(entry.item) end
                row.name:SetText(entry.name)
                row.group:SetText(entry.group)
                row.icon:SetTexture(Skin.CollectionIcon((entry.weapon or entry.weaponIndex) and "weapons" or "sets",entry))
                Skin.SetIcon(row.status,entry.status == "owned" and "done" or entry.status == "missing" and "available" or "blocked")
                local meter = not entry.weapon and (not entry.weaponIndex or entry.percent ~= nil)
                row.bar:SetShown(meter)
                row.progress:ClearAllPoints()
                row.progress:SetPoint("TOPLEFT", width - 159, meter and -5 or -13)
                if entry.weaponIndex then
                    row.progress:SetText(looks.Fraction(entry.counts))
                    Skin.SetMeterProgress(row.bar, entry.percent)
                elseif entry.weapon then
                    row.progress:SetText(L("sets." .. entry.status))
                else
                    row.progress:SetText(L("chronicle.fraction",entry.done,entry.total) .. "  ·  " ..
                        (entry.unknown > 0 and "?" or entry.percent .. "%"))
                    Skin.SetMeterProgress(row.bar, entry.unknown == 0 and entry.percent or nil)
                end
            end
        end
    end
    return panel
end

local function createCollectionList(parent, view, locale, provider, paidPreference, missingPreference)
    local panel = CreateFrame("Frame", nil, parent)
    panel:SetAllPoints()
    local collection = {panel = panel, page = 1, rows = {}, view = view,
        locale = locale, provider = provider, paidPreference = paidPreference, missingPreference = missingPreference}
    collection.scopeTabs = {}
    local cooking = view == "recipes"
    local scopeLabels = cooking and {"recipes.all", "recipes.zone"} or {"collections.scope.faction", "collections.scope.account"}
    local flights = view == "flights"
    local hasScope = view ~= "keys" and view ~= "exploration" and view ~= "rares"
    if flights then scopeLabels = {"flights.all", "flights.kalimdor", "flights.eastern"} end
    if view == "sets" then scopeLabels = KH.GearSets.scopes end
    if not hasScope then scopeLabels = {} end
    for index, key in ipairs(scopeLabels) do
        local tab = button(panel, L(key), INSET, -165, CONTENT_WIDTH, function()
            if view == "sets" then
                collection.scope, collection.page = index, 1
                UI.RenderCollections()
                return
            end
            if flights then
                collection.continent = index == 2 and 1414 or index == 3 and 1415 or nil
                collection.page = 1
                UI.RenderCollections()
                return
            end
            if cooking then collection.zoneOnly = index == 2
            else KronikaAzerothPreferences.collectionAccountWide = index == 2 end
            for _, list in pairs(UI.collections) do list.page = 1 end
            UI.RenderCollections()
        end, "tab", 12)
        selectionMarker(tab)
        collection.scopeTabs[index] = tab
    end
    if hasScope then fitTabRow(collection.scopeTabs, INSET, -165, CONTENT_WIDTH, 12) end

    local function reset()
        collection.page = 1
        UI.RenderCollections()
    end
    if paidPreference then
        collection.showPaid = preferenceCheck(panel, L(locale .. ".include_paid"), INSET, -193, 167, function(checked)
            KronikaAzerothPreferences[paidPreference] = checked
            reset()
        end)
    end
    collection.missing = preferenceCheck(panel, L("pets.only_missing"), paidPreference and INSET + 209 or INSET, hasScope and -193 or -171, cooking and 128 or 149, function(checked)
        KronikaAzerothPreferences[missingPreference] = checked
        reset()
    end)
    if view == "sets" then
        collection.allClasses = preferenceCheck(panel, L("sets.classes"), INSET + 194, -193, CONTENT_WIDTH - 218, function(checked)
            collection.browse = checked
            reset()
        end)
    elseif view == "exploration" then
        collection.secrets = button(panel, L("secret.title"), INSET + 190, -166, CONTENT_WIDTH - 196,
            function() UI.OpenSecrets() end, "standard", 12)
    elseif flights then
        collection.pins = preferenceCheck(panel, L("flights.pins"), INSET + 194, -193, CONTENT_WIDTH - 218, function(checked)
            KH.settings.flightPins = checked
            KH.Flights.RefreshMap()
        end)
    end
    collection.sourceCount = label(panel, "GameFontDisableSmall", INSET + 6, hasScope and -223 or -205, CONTENT_WIDTH - 30)
    if cooking then
        collection.completeIcon = panel:CreateTexture(nil, "ARTWORK")
        collection.completeIcon:SetSize(14, 14)
        collection.completeIcon:SetPoint("TOPLEFT", INSET + CONTENT_WIDTH - 18, -222)
        Skin.SetIcon(collection.completeIcon, "done")
        collection.completeIcon:Hide()
        UI.CreateProfessionPicker(collection)
    end
    local searchHint = L(locale .. ".search")
    collection.search = edit(panel, INSET + 6, -244, CONTENT_WIDTH - 12, searchHint, reset)
    collection.searchHint = label(collection.search, "GameFontDisableSmall", 8, -4, CONTENT_WIDTH - 28)
    collection.searchHint:SetWordWrap(false)
    collection.searchHint:SetText(searchHint)

    for i = 1, COLLECTION_ROWS do
        collection.rows[i] = collectionRow(panel, -273 - (i - 1) * 33, view, function(entry)
            collection.search:ClearFocus()
            openCollectionEntry(collection, entry)
        end, function(entry)
            if entry.rareZone then return {collectionMeta(entry), L("rares.tip")} end
            if entry.exploration then return {collectionMeta(entry), L("explore.tip")} end
            return {collectionMeta(entry, true), provider.SourceText(entry)}
        end)
    end
    collection.empty = label(panel, "GameFontHighlight", INSET, -277, CONTENT_WIDTH)
    collection.prev, collection.next, collection.pages = mainPager(panel, PAGER_TOP, function()
        collection.page = collection.page - 1
        UI.RenderCollections()
    end, function()
        collection.page = collection.page + 1
        UI.RenderCollections()
    end)
    return collection
end

function UI.CreateCollectionLists(parent)
    UI.collections = {
        companions = createCollectionList(parent, "companions", "pets", KH.Companions,
            "showPaidCompanions", "onlyMissingCompanions"),
        mounts = createCollectionList(parent, "mounts", "mounts", KH.Mounts, "showPaidMounts", "onlyMissingMounts"),
        toys = createCollectionList(parent, "toys", "toys", KH.Toys, "showPaidToys", "onlyMissingToys"),
        tabards = createCollectionList(parent, "tabards", "tabards", KH.Tabards, nil, "onlyMissingTabards"),
        keys = createCollectionList(parent, "keys", "keys", KH.DungeonKeys, nil, "onlyMissingKeys"),
        recipes = createCollectionList(parent, "recipes", "recipes", KH.Cooking, nil, "onlyMissingRecipes"),
        exploration = createCollectionList(parent, "exploration", "explore", KH.Explorer, nil, "onlyMissingExploration"),
        rares = createCollectionList(parent, "rares", "rares", KH.Rares, nil, "onlyMissingRares"),
        flights = createCollectionList(parent, "flights", "flights", KH.Flights, nil, "onlyMissingFlights"),
        sets = createCollectionList(parent, "sets", "sets", KH.GearSets, nil, "onlyMissingSets"),
    }
end

function UI.RenderCollections()
    local collection = UI.collections and UI.collections[KH.settings.view]
    if not collection then return end
    local showPaid = KronikaAzerothPreferences[collection.paidPreference] ~= false
    local query = collection.search:GetText() or ""
    local accountWide = KronikaAzerothPreferences.collectionAccountWide == true
    local onlyMissing = KronikaAzerothPreferences[collection.missingPreference] == true
    local cooking = collection.view == "recipes"
    local flights, flightScope = collection.view == "flights"
    local rows, counts
    local prof = cooking and KH.RecipeBook.Selected()
    if cooking then
        local active = KH.RecipeBook.Active(prof) == true
        collection.missing:SetEnabled(active)
        collection.missing.captionButton:SetEnabled(active)
        onlyMissing = active and onlyMissing
        rows, counts = collection.provider.List(showPaid, onlyMissing, query, accountWide, collection.zoneOnly, nil, prof)
        collection.professionButton:SetText(KH.RecipeBook.Name(prof) .. "   ›")
        UI.collectionNav.icon:SetTexture(KH.RecipeBook.Icon(prof))
    elseif collection.allClasses then
        rows, counts = KH.GearSets.List(false, onlyMissing, query, false, collection.scope, collection.browse)
        collection.allClasses:SetChecked(collection.browse == true)
    elseif flights then
        rows, counts = KH.Flights.List(false, onlyMissing, query, false, collection.continent)
        flightScope = collection.continent == 1414 and counts.kalimdor or collection.continent == 1415 and counts.eastern or counts
        local function counter(key, group)
            local done = group.unknown == group.total and "—" or group.done
            return L(key) .. "  " .. done .. "/" .. group.total
        end
        collection.scopeTabs[2]:SetText(counter("flights.kalimdor", counts.kalimdor))
        collection.scopeTabs[3]:SetText(counter("flights.eastern", counts.eastern))
        fitTabRow(collection.scopeTabs, INSET, -165, CONTENT_WIDTH, 12)
    else
        rows, counts = collection.provider.List(showPaid, onlyMissing, query, accountWide, collection.zoneOnly)
    end
    for index, tab in ipairs(collection.scopeTabs) do
        local selected = (index == 2) == ((cooking and collection.zoneOnly == true) or (not cooking and accountWide))
        if flights then selected = index == (collection.continent == 1414 and 2 or collection.continent == 1415 and 3 or 1) end
        if collection.allClasses then selected = index == (collection.scope or 1) end
        tab:SetEnabled(not selected)
        tab.selected:SetShown(selected)
    end
    if collection.showPaid then collection.showPaid:SetChecked(showPaid) end
    if collection.pins then collection.pins:SetChecked(KH.settings.flightPins == true) end
    collection.missing:SetChecked(onlyMissing)
    collection.searchHint:SetShown(query == "")
    local detail = counts.ready and L("pets.progress", counts.owned, counts.target)
        or L("pets.reading_collection", counts.total)
    local partial = collection.view == "tabards" and not counts.ready
    if cooking then
        if counts.ready then
            local percent = counts.target > 0 and math.floor(100 * counts.owned / counts.target) or 0
            detail = L("recipes.progress", counts.owned, counts.target, percent)
        end
        local caption = collection.zoneOnly and counts.area and KH.Adapter.ZoneName(counts.area) or KH.RecipeBook.Name(prof)
        if KH.RecipeBook.Active(prof) == false then
            detail = L("profession.browse")
            caption = detail
        elseif not counts.ready then
            detail = L("profession.open", KH.RecipeBook.Name(prof))
            if not collection.zoneOnly then caption = detail end
            partial = counts.owned > 0
        end
        local zoneComplete = collection.zoneOnly == true and counts.ready and counts.target > 0 and counts.owned == counts.target
        collection.completeIcon:SetShown(zoneComplete)
        if zoneComplete then
            caption = "|cff73cf73" .. L("recipes.zone_done", caption) .. "|r"
        end
        collection.sourceCount:SetText(caption)
    elseif collection.allClasses then
        detail = L("sets.tip")
        collection.sourceCount:SetText(L(counts.ready and "sets.tip" or "sets.waiting"))
    elseif flights then
        detail = counts.ready and L("flights.progress", counts.owned, counts.target) or L("flights.source.unknown")
        collection.sourceCount:SetText(flightScope.unknown > 0 and L("flights.check", flightScope.unknown) or L("flights.tip"))
    elseif collection.view == "rares" then
        detail = counts.ready and L("rares.fraction", counts.owned, counts.target,
            math.floor(100 * counts.owned / math.max(1, counts.target))) or L("rares.waiting")
        collection.sourceCount:SetText(L("rares.progress", counts.complete, counts.total))
    elseif collection.view == "exploration" then
        detail = counts.ready and L("explore.fraction", counts.owned, counts.target,
            math.floor(100 * counts.owned / math.max(1, counts.target))) or L("explore.waiting")
        collection.sourceCount:SetText(L("explore.zones", counts.complete, counts.total))
    elseif collection.view == "keys" then
        collection.sourceCount:SetText(L("keys.catalog"))
    elseif collection.view == "tabards" then
        collection.sourceCount:SetText(L("tabards.catalog", counts.total))
        if partial then
            detail = L("tabards.partial", counts.owned, counts.target, counts.unresolved)
            collection.sourceCount:SetText(detail)
        end
    else
        collection.sourceCount:SetText(L("pets.unknown_count", counts.total, counts.unknownSource))
    end

    collectionHeader(counts.owned, (counts.ready or partial) and counts.target or nil, detail,
        cooking or collection.allClasses or collection.view == "exploration" or collection.view == "rares" or collection.view == "flights")
    local offset = collectionPage(collection, #rows)
    local waiting = (onlyMissing or collection.view ~= "companions") and not counts.ready
        and not (cooking and KH.RecipeBook.Active(prof) == false)
    local emptyMessage = waiting and collection.locale .. ".waiting"
        or query:find("%S") and "search.no_matches" or collection.locale .. ".empty"
    local empty = cooking and waiting and detail or L(emptyMessage)
    if flights and onlyMissing and flightScope.unknown > 0 and not query:find("%S") then empty = L("flights.source.unknown") end
    collection.empty:SetText(empty)
    collection.empty:SetShown(#rows == 0)
    renderCollectionRows(collection, rows, offset)
end

local function refreshCollectionCard(card, view, host)
    if card and card.refreshLoot then return end
    if view == "sets" and card and card:IsShown() and card.refreshGearSet then card.refreshGearSet() end
    local preview = card and card.collection
    if not (card and card:IsShown() and preview and preview.collection.view == view) then return end
    if view == "flights" then
        -- A newly learned connection also changes cards for the other end of the route.
        local current = KH.Flights.Get(preview.entry.id)
        if current then openCollectionEntry(preview.collection, current, card.previous, host, preview.selectedArea) end
        return
    end
    if view == "rares" then
        local old = preview.entry
        local offset = card.scroll:GetVerticalScroll()
        if old.rareZone then
            UI.OpenRareZone(old, card.previous, host)
        else
            local zone = KH.Rares.Zone(old.rare.area)
            if not zone then return end
            for _, mob in ipairs(zone.mobs) do
                if mob.id == old.id and (mob.status ~= old.status or mob.value ~= old.value) then
                    UI.OpenRare(mob, card.previous, host)
                    break
                end
            end
        end
        card.scroll:SetVerticalScroll(math.min(offset, card.scroll:GetVerticalScrollRange()))
        return
    end
    local rows = preview.collection.provider.List(true, false, tostring(preview.entry.id),
        KronikaAzerothPreferences.collectionAccountWide == true, nil, nil, preview.entry.recipe and preview.entry.recipe.profession)
    for _, entry in ipairs(rows) do
        if entry.id == preview.entry.id and (entry.status ~= preview.entry.status
            or entry.location ~= preview.entry.location or (entry.exploration and entry ~= preview.entry)) then
            openCollectionEntry(preview.collection, entry, card.previous, host, preview.selectedArea)
            break
        end
    end
end

function UI.RefreshBagSteps()
    local function refresh(card, host)
        if not card or not card:IsShown() or card.refreshLoot then return end
        if card.quest and card.quest.status == "active" and card.refreshQuestStep then
            local lore = KH.QuestLore[card.quest.id]
            if lore and lore.placement then card.refreshQuestStep(nil, true) end
            return
        end
        local preview = card.collection
        if not (preview and preview.entry.recipe) then return end
        if KH.NextStep.Recipe(preview.entry, preview.selectedArea or KH.Adapter.CurrentZone()) ~= preview.nextStep then
            openCollectionEntry(preview.collection, preview.entry, card.previous, host, preview.selectedArea)
        end
    end
    refresh(UI.questCard)
    if UI.ChronicleVisible() then refresh(currentPage(UI.chronicle), UI.chronicle) end
    UI.RefreshBossLoot("bags")
end

function UI.RefreshCollection(view)
    local host = UI.chronicle
    if view == "flights" then KH.Flights.RefreshMap() end
    if view == "recipes" and UI.collections.recipes.professions:IsShown() then
        UI.collections.recipes.showProfessions()
    end
    UI.RefreshCollectionMenu(view)
    KH.Chronicle.RefreshCollections(host, view)
    if view == "sets" or view == "recipes" then UI.RefreshBossLoot(view) end
    if KH.settings.view == view and UI.frame and UI.frame:IsShown() then UI.RenderCollections() end
    refreshCollectionCard(UI.questCard, view)
    if host and host:IsShown() then
        refreshCollectionCard(host.page, view, host)
        if view == "rares" and host.achievements and host.achievements:IsVisible() then
            local body = host.achievements.body
            refreshCollectionCard(body.page, view, body)
        end
    end
    UI.RefreshChecklist()
end

function UI.OpenWorldLore()
    local adapter = KH.Adapter
    local counts, err = adapter.QuestLoreCounts()
    if not counts then
        showCard(L("lore.zones"), "WoW: Forever", {{title = L("quest.database"), body = err}})
        return
    end

    local zones, reviewed, partial, empty, withoutQuests = {}, 0, 0, 0, 0
    for area, lore in pairs(KH.ZoneLore) do
        local status
        if lore.reviewedQuestPackage and KH.Locale.Current() == "plPL" then
            reviewed = reviewed + 1
            status = L("lore.full_coverage")
        elseif counts[area] then
            partial = partial + 1
            status = L("lore.partial_coverage")
        elseif lore.noQuestPool then
            withoutQuests = withoutQuests + 1
            status = L("lore.no_pool")
        else
            empty = empty + 1
            status = L("lore.no_coverage")
        end
        zones[#zones + 1] = {zoneID = area, zoneName = adapter.ZoneName(area), status = status}
    end
    table.sort(zones, function(a, b) return a.zoneName < b.zoneName end)

    local pages = math.max(1, math.ceil(#zones / ROWS))
    local coverage = string.format(L("lore.coverage"),
        reviewed, partial, empty, withoutQuests)
    local function show(page)
        page = math.max(1, math.min(page, pages))
        local sections, actions = {}, {}
        local start = (page - 1) * ROWS + 1
        for i = start, math.min(start + ROWS - 1, #zones) do
            local zone = zones[i]
            actions[#actions + 1] = {label = zone.zoneName .. "\n" .. zone.status, detail = true,
                run = function() UI.OpenGuide(zone, function() show(page) end) end}
        end
        addSection(sections, L("lore.authored_notes"), coverage)
        addSection(sections, L("guide.list"), nil, actions)
        showCard(L("lore.zones"), string.format(L("lore.page"), #zones, page, pages),
            sections, nil, {index = page, total = pages, change = function(delta) show(page + delta) end})
    end
    show(1)
end

function UI.Report()
    if not UI.summary then return end
    local s = UI.summary
    local count = s.ultraCompletionist and L("progress.count"):format(s.done, s.total) or s.done .. "/" .. s.total .. L("report.main_suffix")
    local lines = reportContext()
    table.insert(lines, 1, KH.displayName)
    lines[#lines + 1] = string.format("%s (%d) · %s", s.zoneName, s.zoneID, count)
    lines[#lines + 1] = ""
    lines[#lines + 1] = L("report.header")
    for _, q in ipairs(s.rows) do
        table.insert(lines, table.concat({tostring(q.id), q.name, q.status, q.group, q.reason or "UNKNOWN"}, "\t"))
    end
    UI.TextWindow(L("report.zone_title"), table.concat(lines, "\n"))
end
