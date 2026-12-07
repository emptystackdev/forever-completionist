local addonName, KH = ...
local L = KH.Locale.Text
local UI = {}
KH.UI = UI
UI.MIN_SCALE, UI.MAX_SCALE = .6, 1.5
local Skin = KH.Skin
local ROWS = 10
local ZONE_QUEST_ROWS, GLOBAL_QUEST_ROWS, BOOK_ROWS = 8, 12, 12
local QUEST_ROW_HEIGHT, QUEST_ROW_STEP = 35, 36
local LIST_DETAIL_SIZE = 11
local GLOBAL_QUEST_TOP, ZONE_QUEST_TOP, ZONE_DETAILS_TOP = 218, 84, 288
local PAGER_TOP, FOOT_TOP = 676, 714
local WIDTH, INSET = 460, 36
local CONTENT_WIDTH = WIDTH - 2 * INSET
local HEADER_EXTRA, HEADER_ZONE_WIDTH = 58, 232
local HEADER_REPORT_X, HEADER_ACTION_Y, HEADER_ACTION_HEIGHT = WIDTH - 168, -69, 22
local HEADER_SEARCH_Y = -100
local FULL_HEIGHT, COMPACT_HEIGHT = 758 + HEADER_EXTRA, 324 + HEADER_EXTRA
local COLUMN_WIDTH = (CONTENT_WIDTH - 24) / 2
local CARD_WIDTH, CARD_HEIGHT = 584, 584
local CARD_INSET, CARD_BOTTOM, CARD_PAGE_MARGIN = 24, 65, 15
local CARD_PAGE_WIDTH = CARD_WIDTH - 2 * CARD_INSET - 22
local CARD_TEXT_WIDTH = CARD_PAGE_WIDTH - 2 * CARD_PAGE_MARGIN
local CARD_TITLE_SIZE, CARD_META_SIZE, COLLECTION_PREVIEW_HEIGHT = 28, 14, 225
local QUEST_ISSUE_URL = "https://github.com/emptystackdev/forever-completionist/issues/new?template=quest-report.yml"
local ADDON_ISSUE_URL = "https://github.com/emptystackdev/forever-completionist/issues/new?template=addon-report.yml"
local filters = {{"remaining", "quest.remaining"}, {"ready", "quest.ready_filter"}, {"done", "quest.done_filter"}, {"extra", "quest.outside_progress"}, {"all", "quest.all"}}
local views = {{"zone", "zone.label"}, {"overall", "overview.tab"}, {"quests", "quest.tab"},
    {"collections", "collections.tab", "books"}}
local collectionViews = {{"books", "books.title"}, {"companions", "pets.tab"}, {"mounts", "mounts.tab"}, {"toys", "toys.tab"}}
local viewLabel, collectionView = {}, {}
for _, view in ipairs(views) do viewLabel[view[1]] = view[2] end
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
local FONT_PATH = "Interface\\AddOns\\" .. addonName .. "\\Fonts\\NotoSerif-Regular.ttf"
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

-- Replace only our font faces. Never modify global game font objects.
local function polishFont(region)
    local _, size, flags = region:GetFont()
    region:SetFont(FONT_PATH, size or 12, flags or "")
end

local function polishFontObject(source, color, size)
    if type(source) == "string" then source = _G[source] end
    local variants = fontObjects[source]
    if not variants then variants = {}; fontObjects[source] = variants end
    local key = color or false
    if size then
        if not variants[size] then variants[size] = {} end
        variants = variants[size]
    end
    if not variants[key] then
        fontCount = fontCount + 1
        local font = CreateFont("ForeverCompletionistFont" .. fontCount)
        font:CopyFontObject(source)
        polishFont(font)
        if size then font:SetFont(FONT_PATH, size, "") end
        if color then font:SetTextColor(unpack(color)) end
        variants[key] = font
    end
    return variants[key]
end

local function label(parent, font, x, y, width, page)
    local text = parent:CreateFontString(nil, "OVERLAY", font or "GameFontHighlightSmall")
    polishFont(text)
    Skin.Label(text, font, page)
    text:SetPoint("TOPLEFT", x, y)
    if width then text:SetWidth(width); text:SetJustifyH("LEFT") end
    return text
end

local function listLabel(parent, x, y, width, detail)
    local text = label(parent, detail and "GameFontDisableSmall" or "GameFontHighlightSmall", x, y, width)
    if detail then text:SetFont(FONT_PATH, LIST_DETAIL_SIZE, "") end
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
    if fontSize then caption:SetFont(FONT_PATH, fontSize, "") end
    caption:SetAllPoints()
    caption:SetJustifyH("CENTER")
    caption:SetJustifyV("MIDDLE")
    caption:SetWordWrap(false)
    b:SetFontString(caption)
    b.caption = caption
    local theme = Skin.buttonThemes[style or "standard"]
    b:SetNormalFontObject(polishFontObject(GameFontHighlight, theme.text, fontSize))
    b:SetHighlightFontObject(polishFontObject(GameFontNormal, theme.highlight, fontSize))
    b:SetDisabledFontObject(polishFontObject(GameFontDisable, theme.disabled, fontSize))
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
            if line then polishFont(line) end
        end
    end
    tooltip:Show()
end

function UI.HideTooltip()
    if UI.tooltip then UI.tooltip:Hide() end
end

local function edit(parent, x, y, width, hint, callback)
    local e = CreateFrame("EditBox", nil, parent)
    e:SetFontObject(polishFontObject(GameFontHighlight, Skin.buttonThemes.standard.text))
    polishFont(e)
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

local function fitTabRow(tabs, x, y, width, padding)
    local minimum, total = {}, 0
    for i, tab in ipairs(tabs) do
        minimum[i] = math.ceil(tab.caption:GetUnboundedStringWidth()) + padding
        total = total + minimum[i]
    end
    local ratio = math.min(1, width / total)
    local extra = (width - total * ratio) / #tabs
    local edge, used = 0, 0
    for i, tab in ipairs(tabs) do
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
    UI.globalQuery = nil
    UI.globalSearch:ClearFocus()
    UI.globalSearch:SetText("")
    UI.globalSearchHint:Show()
    UI.clearGlobalSearch:Hide()
    if view == "collections" then view = UI.lastCollectionView or "books" end
    KH.settings.view = viewLabel[view] and view or "zone"
    if KH.settings.view ~= "zone" then KH.settings.expanded = true end
    UI.HideTooltip()
    if UI.picker then UI.picker:Hide() end
    if UI.search then UI.search:ClearFocus() end
    if UI.overviewSearch then UI.overviewSearch:ClearFocus() end
    if UI.questSearch then UI.questSearch:ClearFocus() end
    if UI.bookSearch then UI.bookSearch:ClearFocus() end
    for _, collection in pairs(UI.collections) do collection.search:ClearFocus() end
    if UI.questCard and UI.questCard:IsShown() and not UI.questCard.afterDismiss then UI.questCard:Hide() end
    UI.Layout(); UI.Render(); UI.RenderOverall(); UI.RenderBookList(); UI.RenderCollections()
end

function UI.OpenCurrentZone()
    if KH.settings.zoneID then
        UI.page, UI.filter, UI.searchText = 1, "remaining", ""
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
    UI.worldLore = button(f, L("lore.zones"), INSET + 155, -246, 112, function() UI.OpenWorldLore() end)
    UI.overviewHideCompleted = preferenceCheck(f, L("overview.hide_completed"), INSET + 272, -248, 102, function(checked)
        KronikaAzerothPreferences.hideCompletedOverview = checked
        UI.overviewPage = 1
        UI.RenderOverview()
    end)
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
    UI.overviewSearch = edit(f, INSET + 6, -328, CONTENT_WIDTH - 12, L("overview.search_zone"), function(text)
        UI.overviewQuery, UI.overviewPage = text, 1; UI.RenderOverview()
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

local function questStatus(q, showProgress)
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
    chevron:SetFont(FONT_PATH, 17, ""); chevron:SetText("›")
    row:SetScript("OnEnter", function(self)
        local q = self.quest
        if not q then return end
        local lines = {L("quest.id_prefix") .. q.id .. L("quest.min_level_tooltip") .. tostring(q.requiredLevel or "?"),
            (questStatus(q, not self.showZone and UI.filter == "done"))}
        local reason = KH.Locale.Reason(q.reason)
        if reason and q.status ~= "done" and q.status ~= "active" and q.status ~= "ready" then table.insert(lines, reason) end
        local start = KH.Adapter.QuestStart(q)
        if start[1] then table.insert(lines, L("quest.pickup_prefix") .. start[1]) end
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

function UI.Create()
    if UI.frame then return UI.frame end
    UI.loading, UI.zoneReady = true, false
    UI.loadingMessage = L("loading.questie")
    local f = Skin.Frame("ForeverCompletionistFrame", UIParent, 70 + HEADER_EXTRA)
    UI.frame = f
    f:SetSize(WIDTH, COMPACT_HEIGHT); f:SetFrameStrata("MEDIUM"); f:SetClampedToScreen(true)
    f:SetMovable(true); f:EnableMouse(true)
    f.TitleText:SetHeight(0)
    f.TitleText:SetText(KH.displayName)
    UI.character = label(f, "GameFontDisableSmall", INSET, -50, CONTENT_WIDTH)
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
        UI.OpenCurrentZone, "standard", 12)
    UI.currentZone:SetHeight(HEADER_ACTION_HEIGHT)
    buttonIcon(UI.currentZone, "pin")
    UI.currentZone:SetScript("OnEnter", function(self)
        UI.ShowTooltip(self, L("zone.current"), {UI.currentZoneName or L("zone.open_current")})
    end)
    UI.currentZone:SetScript("OnLeave", UI.HideTooltip)
    UI.bugReport = button(f, "", HEADER_REPORT_X, HEADER_ACTION_Y, 23,
        function() UI.OpenBugReport() end, "quiet")
    rowIcon(UI.bugReport, "report", 17, 3)
    UI.bugReport:SetHeight(HEADER_ACTION_HEIGHT)
    UI.bugReport:SetScript("OnEnter", function(self) UI.ShowTooltip(self, L("report.quest_title"), {}) end)
    UI.bugReport:SetScript("OnLeave", UI.HideTooltip)
    UI.language = button(f, KH.Locale.Current():sub(1, 2):upper(), WIDTH - 83, HEADER_ACTION_Y, 42,
        function() UI.OpenLanguage() end, "quiet")
    UI.language:SetHeight(HEADER_ACTION_HEIGHT)
    UI.language:SetScript("OnEnter", function(self) UI.ShowTooltip(self, L("locale.title"), {L("locale.hint")}) end)
    UI.language:SetScript("OnLeave", UI.HideTooltip)
    UI.modeButton = button(f, L(KronikaAzerothPreferences.ultraCompletionist and "mode.active_button" or "mode.button"),
        WIDTH - 141, HEADER_ACTION_Y, 54, function() UI.OpenCompletionMode() end, "quiet")
    UI.modeButton:SetHeight(HEADER_ACTION_HEIGHT)
    UI.modeButton:SetScript("OnEnter", function(self) UI.ShowTooltip(self, L("mode.title"), {L("mode.description")}) end)
    UI.modeButton:SetScript("OnLeave", UI.HideTooltip)
    f:SetScript("OnHide", function() if UI.completionMode then UI.completionMode:Hide() end end)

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
    UI.collectionNav = CreateFrame("Frame", nil, body)
    UI.collectionNav:SetPoint("TOPLEFT", 0, -112)
    UI.collectionNav:SetSize(WIDTH, 25)
    UI.collectionTabs = {}
    for i, spec in ipairs(collectionViews) do
        local b = button(UI.collectionNav, L(spec[2]), INSET, 0, CONTENT_WIDTH,
            function() UI.ShowView(spec[1]) end, "tab", 12)
        selectionMarker(b)
        UI.collectionTabs[i] = b
    end
    fitTabRow(UI.collectionTabs, INSET, 0, CONTENT_WIDTH, 16)
    UI.zonePanel = CreateFrame("Frame", nil, body); UI.zonePanel:SetAllPoints()
    UI.overallPanel = CreateFrame("Frame", nil, body); UI.overallPanel:SetAllPoints()
    UI.questPanel = CreateFrame("Frame", nil, body); UI.questPanel:SetAllPoints()
    UI.bookPanel = CreateFrame("Frame", nil, body); UI.bookPanel:SetAllPoints()
    local z, o = UI.zonePanel, UI.overallPanel
    UI.zoneHeading = label(z, "GameFontNormal", INSET, -121, 68)
    UI.zoneHeading:SetText(L("zone.label"))
    UI.zone = button(z, L("loading.data"), INSET + 76, -114, CONTENT_WIDTH - 76, function() UI.OpenZones() end)
    UI.zone:SetEnabled(false)
    UI.bar = CreateFrame("StatusBar", nil, z)
    UI.bar:SetSize(CONTENT_WIDTH, 18); UI.bar:SetPoint("TOPLEFT", INSET, -148)
    Skin.Bar(UI.bar); UI.bar:SetMinMaxValues(0, 1); UI.bar:SetValue(0)
    UI.progress = UI.bar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    polishFont(UI.progress)
    UI.progress:SetPoint("CENTER")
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
        function() UI.OpenCompletion() end, "primary")
    UI.overallHeading = label(o, "GameFontNormal", INSET, -121, COLUMN_WIDTH)
    UI.overallHeading:SetText(L("overview.heading"))
    UI.overallScope = label(o, "GameFontDisableSmall", INSET + COLUMN_WIDTH + 24, -121, COLUMN_WIDTH)
    UI.overallScope:SetText(L("overview.all_database"))
    UI.overallBar = CreateFrame("StatusBar", nil, o)
    UI.overallBar:SetSize(CONTENT_WIDTH, 18); UI.overallBar:SetPoint("TOPLEFT", INSET, -148)
    Skin.Bar(UI.overallBar); UI.overallBar:SetMinMaxValues(0, 1); UI.overallBar:SetValue(0)
    UI.overallProgress = UI.overallBar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    polishFont(UI.overallProgress); UI.overallProgress:SetPoint("CENTER")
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
    if browsingCollection then UI.lastCollectionView = view end
    UI.collectionNav:SetShown(browsingCollection)
    for i, tab in ipairs(UI.collectionTabs) do
        local selected = collectionViews[i][1] == view
        tab:SetEnabled(not selected)
        tab.selected:SetShown(selected)
    end
    UI.frame:SetHeight((KH.settings.expanded or UI.globalQuery) and FULL_HEIGHT or COMPACT_HEIGHT)
    UI.zonePanel:SetShown(zone); UI.overallPanel:SetShown(overall); UI.questPanel:SetShown(quests)
    UI.bookPanel:SetShown(books)
    for key, collection in pairs(UI.collections) do collection.panel:SetShown(key == view) end
    local showActions = not browsingCollection and not UI.globalQuery
    UI.lock:SetShown(showActions); UI.refresh:SetShown(showActions)
    UI.details:SetShown(expanded and zone)
    for i, b in ipairs(UI.viewTabs) do
        local key, icon = views[i][1], views[i][3]
        local selected = key == view or key == "collections" and browsingCollection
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

function UI.RenderOverall()
    if not UI.overallBar then return end
    local s = UI.overallSummary
    UI.RenderOverview()
    UI.RenderQuestList()
    renderCounters(UI.overallStats, s)
    local percent = knownPercent(s)
    UI.overallBar:SetValue(percent and percent / 100 or 0)
    Skin.Progress(UI.overallBar, percent == 100)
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
    UI.RenderOverall()
end

function UI.SetLoading(message)
    UI.loading, UI.zoneReady = true, false
    UI.loadingMessage = message or L("loading.questie")
    UI.summary, UI.zoneError = nil, nil
    if UI.picker then UI.picker:Hide() end
    UI.Layout(); UI.Render(); UI.RenderOverall()
end

function UI.Error(message, allowZoneSelection)
    if not UI.frame then return end
    UI.loading = false
    if allowZoneSelection ~= nil then UI.zoneReady = allowZoneSelection end
    UI.zoneError, UI.summary = message or L("loading.read_error"), nil
    UI.Layout(); UI.Render(); UI.RenderOverall()
end

function UI.Update(summary)
    UI.loading, UI.zoneReady = false, true
    UI.summary, UI.zoneError = summary, nil
    UI.Layout(); UI.Render(); UI.RenderOverall()
    UI.RefreshDungeonRun(summary)
    UI.RenderBookList()
end

function UI.Render()
    if not UI.frame then return end
    UI.character:SetText(playerName())
    local current = KH.Adapter.CurrentZone()
    UI.currentZoneName = current and KH.Adapter.ZoneName(current) or GetRealZoneText and GetRealZoneText()
    UI.currentZone:SetText(UI.currentZoneName and UI.currentZoneName ~= "" and UI.currentZoneName or L("zone.current"))
    local s = UI.summary
    UI.zone:SetEnabled(UI.zoneReady and not UI.loading)
    UI.expand:SetEnabled(not UI.loading)
    UI.report:SetEnabled(s ~= nil and not UI.loading)
    renderCounters(UI.zoneStats, s)
    UI.listHeading:SetText(s and L("zone.quest_prefix") .. s.zoneName or L("zone.quest_list"))
    if UI.loading then
        UI.zone:SetText(L("loading.data"))
        UI.progress:SetText(L("loading.data")); UI.bar:SetValue(0)
        UI.extras:SetText(UI.loadingMessage)
    elseif s then
        UI.zone:SetText(s.zoneName .. (KH.settings.zoneID and "" or L("zone.current_suffix")))
        local progress = s.percent and string.format(L("progress.percent"), s.done, s.total, math.floor(s.percent))
            or L(#s.rows == 0 and "progress.no_character_quests" or "progress.no_main_database")
        UI.progress:SetText(progress)
        UI.bar:SetValue(s.percent and s.percent / 100 or 0)
        Skin.Progress(UI.bar, s.percent == 100)
        UI.extras:SetText(extraCounts(s))
    else
        UI.zone:SetText(UI.zoneReady and L("zone.choose") or L("loading.unavailable"))
        UI.progress:SetText(L("loading.no_data")); UI.bar:SetValue(0)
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
        UI.picker = f
        table.insert(UISpecialFrames, "ForeverCompletionistZonePicker")
        f:SetSize(380, 514); f:SetPoint("CENTER"); f:SetFrameStrata("DIALOG"); f:SetClampedToScreen(true)
        f.TitleText:SetText(L("zone.choose"))
        button(f, L("zone.follow_current"), INSET, -92, 380 - 2 * INSET, function()
            KH.settings.zoneID = nil; UI.page = 1; f:Hide(); UI.ShowView("zone"); KH.Refresh()
        end)
        f.search = edit(f, INSET + 6, -126, 380 - 2 * INSET - 12, L("zone.search"), function(text) f.query = text; f.page = 1; UI.RenderZones() end)
        f.rows = {}
        for i = 1, 10 do
            f.rows[i] = button(f, "", INSET, -158 - (i - 1) * 27, 380 - 2 * INSET, function(self)
                KH.settings.zoneID = self.zoneID; UI.page = 1; f:Hide(); UI.ShowView("zone"); KH.Refresh()
            end)
        end
        f.prev = button(f, "<", INSET, -436, 35, function() f.page = math.max(1, f.page - 1); UI.RenderZones() end)
        f.next = button(f, ">", 380 - INSET - 35, -436, 35, function() f.page = f.page + 1; UI.RenderZones() end)
        f.count = label(f, "GameFontHighlightSmall", INSET + 48, -443, 210)
    end
    UI.picker.list = list; UI.picker.page = UI.picker.page or 1
    UI.picker:Show(); UI.RenderZones()
end

function UI.RenderZones()
    local f, list = UI.picker, {}
    for _, z in ipairs(f.list or {}) do
        if not f.query or f.query == "" or string.find(string.lower(z.name), string.lower(f.query), 1, true) then table.insert(list, z) end
    end
    local pages = math.max(1, math.ceil(#list / 10)); f.page = math.min(f.page, pages)
    for i, b in ipairs(f.rows) do
        local z = list[(f.page - 1) * 10 + i]; b:SetShown(z ~= nil)
        if z then b.zoneID = z.id; b:SetText(z.name) end
    end
    f.count:SetText(L("pagination.prefix") .. f.page .. " / " .. pages)
    f.prev:SetEnabled(f.page > 1); f.next:SetEnabled(f.page < pages)
end

function UI.TextWindow(title, text, issueURL)
    if not UI.textWindow then
        local f = Skin.Frame("ForeverCompletionistText", UIParent)
        UI.textWindow = f
        table.insert(UISpecialFrames, "ForeverCompletionistText")
        f:SetSize(620, 530); f:SetPoint("CENTER"); f:SetFrameStrata("DIALOG"); f:SetClampedToScreen(true)
        local scroll = CreateFrame("ScrollFrame", nil, f, "UIPanelScrollFrameTemplate")
        local box = CreateFrame("EditBox", nil, scroll)
        box:SetMultiLine(true); box:SetFontObject(polishFontObject(GameFontHighlight)); box:SetWidth(510); box:SetAutoFocus(false)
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
    f:SetFrameStrata(issueURL and "FULLSCREEN_DIALOG" or "DIALOG")
    f.TitleText:SetText(title); f.box:SetText(text); f.box:SetCursorPosition(0); f.scroll:SetVerticalScroll(0)
    f.box:ClearFocus(); f:Show()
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

local function createQuestCard()
    local f = Skin.Frame("ForeverCompletionistQuestCard", UIParent)
    table.insert(UISpecialFrames, "ForeverCompletionistQuestCard")
    f:SetSize(CARD_WIDTH, CARD_HEIGHT)
    f:SetPoint("CENTER")
    f:SetFrameStrata("DIALOG")
    f:SetClampedToScreen(true)
    f:EnableMouse(true)
    f:SetScript("OnHide", function(self)
        local afterDismiss = self.afterDismiss
        self.afterDismiss = nil
        if afterDismiss then afterDismiss() end
    end)
    f.TitleText:ClearAllPoints()
    f.TitleText:SetPoint("TOPLEFT", CARD_INSET, -13)
    f.TitleText:SetWidth(CARD_WIDTH - CARD_INSET - 54)
    f.TitleText:SetWordWrap(true)
    f.TitleText:SetJustifyV("TOP")
    f.meta = label(f, "GameFontDisableSmall", 0, 0, CARD_WIDTH - 2 * CARD_INSET)
    f.meta:SetFont(FONT_PATH, CARD_META_SIZE, "")
    f.meta:SetWordWrap(true)
    f.meta:SetJustifyV("TOP")

    local scroll = CreateFrame("ScrollFrame", nil, f, "UIPanelScrollFrameTemplate")
    Skin.Page(scroll)
    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(CARD_PAGE_WIDTH, 1)
    scroll:SetScrollChild(content)
    f.scroll, f.content, f.sections, f.actions = scroll, content, {}, {}
    f.feedback = label(f, "GameFontNormalSmall", CARD_INSET, -CARD_HEIGHT + 59, CARD_WIDTH - 2 * CARD_INSET)
    f.feedback:SetWordWrap(false)
    Skin.Divider(f, CARD_INSET, -CARD_HEIGHT + 39, CARD_WIDTH - 2 * CARD_INSET)
    local footer = -CARD_HEIGHT + 34
    button(f, L("copy.button"), CARD_WIDTH - CARD_INSET - 162, footer, 162, function()
        copyWindow(L("copy.title"), f.copyText)
    end, "quiet")
    f.back = button(f, L("panel.back"), CARD_INSET, footer, 88, function() if f.previous then f.previous() end end, "quiet")
    f.report = button(f, L("report.quest_title"), CARD_INSET + 108, footer, 138, function()
        if f.quest then openQuestReport(f.quest) end
    end, "quiet")
    f.pageBefore = button(f, "‹", CARD_INSET, footer, 44,
        function() if f.paging then f.paging(-1) end end, "primary", 22)
    f.pageAfter = button(f, "›", CARD_INSET + 50, footer, 44,
        function() if f.paging then f.paging(1) end end, "primary", 22)
    return f
end

local function sizeCollectionModel(model)
    -- Keep a near-square view, like the in-game collection, within our wider card.
    local height = COLLECTION_PREVIEW_HEIGHT - 28
    model:SetSize(height * 1.2, height)
    model:SetPoint("TOP", 0, -4)
end

local function createCollectionPreview(parent)
    local preview = CreateFrame("Frame", nil, parent)
    preview:SetSize(CARD_TEXT_WIDTH, COLLECTION_PREVIEW_HEIGHT)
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
    if not previewData or not previewData.collection.provider.ModelInfo then
        if card.collectionPreview then card.collectionPreview:Hide() end
        return 0
    end
    local preview = card.collectionPreview or createCollectionPreview(card.content)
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

local function showCard(title, subtitle, sections, previous, page, quest, previewData)
    local f = UI.questCard or createQuestCard()
    UI.questCard = f
    f:SetFrameStrata("DIALOG")
    f.refreshLibrary, f.collection = nil, previewData
    if UI.textWindow then UI.textWindow:Hide() end
    f:SetScale(math.min(KH.settings.scale, (UIParent:GetWidth() - 24) / CARD_WIDTH,
        (UIParent:GetHeight() - 24) / CARD_HEIGHT))
    f.TitleText:SetFont(FONT_PATH, CARD_TITLE_SIZE, "")
    f.TitleText:SetHeight(0)
    f.TitleText:SetText(title)
    if f.TitleText:GetStringHeight() > 2 * (CARD_TITLE_SIZE + 4) then
        f.TitleText:SetFont(FONT_PATH, 24, "")
    end
    local titleHeight = math.ceil(f.TitleText:GetStringHeight())
    f.TitleText:SetHeight(titleHeight + 3)
    local metaTop = 13 + titleHeight + 6
    f.meta:ClearAllPoints()
    f.meta:SetPoint("TOPLEFT", CARD_INSET, -metaTop)
    f.meta:SetHeight(0)
    f.meta:SetText(subtitle)
    local metaHeight = math.ceil(f.meta:GetStringHeight())
    f.meta:SetHeight(metaHeight + 3)
    local headerHeight = metaTop + metaHeight + 12
    Skin.HeaderHeight(f, headerHeight)
    local pageTop = headerHeight + 10
    f.scroll:ClearAllPoints()
    f.scroll:SetPoint("TOPLEFT", CARD_INSET, -pageTop)
    f.scroll:SetPoint("BOTTOMRIGHT", -CARD_INSET - 22, CARD_BOTTOM)
    f.feedback:Hide()
    f.previous = previous
    f.quest = quest
    f.report:SetShown(quest ~= nil)
    f.afterDismiss = nil
    f.chainRequest = nil
    f.dungeonRun = nil
    f.back:SetShown(previous ~= nil)
    f.paging = page and page.change
    local hasPages = page ~= nil and page.total > 1
    f.pageBefore:SetShown(hasPages)
    f.pageAfter:SetShown(hasPages)
    f.pageBefore:SetEnabled(hasPages and page.index > 1)
    f.pageAfter:SetEnabled(hasPages and page.index < page.total)
    f:Show()

    local copy, y, actionIndex = {title, subtitle}, 15 + renderCollectionPreview(f, previewData), 0
    for index, section in ipairs(sections) do
        local block = f.sections[index]
        if not block then
            block = {
                title = label(f.content, "GameFontNormal", 0, 0, CARD_TEXT_WIDTH, true),
                body = label(f.content, "GameFontHighlight", 0, 0, CARD_TEXT_WIDTH, true),
            }
            block.title:SetFont(FONT_PATH, 14, "")
            block.title:SetHeight(19)
            block.body:SetFont(FONT_PATH, 14, "")
            block.body:SetWordWrap(true)
            block.body:SetSpacing(4)
            block.body:SetJustifyV("TOP")
            f.sections[index] = block
        end
        block.title:ClearAllPoints()
        block.title:SetPoint("TOPLEFT", CARD_PAGE_MARGIN, -y)
        block.title:SetText(section.title)
        block.title:SetShown(section.title ~= nil)
        block.body:ClearAllPoints()
        block.body:SetPoint("TOPLEFT", CARD_PAGE_MARGIN, -y - 21)
        block.body:SetText(section.body or "")
        block.body:SetShown(section.body ~= nil)
        y = y + (section.title and 21 or 0)
        if section.body then y = y + math.max(18, math.ceil(block.body:GetStringHeight())) + 3 end
        if section.title or section.body then
            copy[#copy + 1] = "\n" .. (section.title or "") .. (section.body and "\n" .. section.body or "")
        end
        for _, action in ipairs(section.actions or {}) do
            actionIndex = actionIndex + 1
            local control = f.actions[actionIndex]
            if not control then
                control = button(f.content, "", 0, 0, CARD_TEXT_WIDTH, function(self) self.action() end, "action", 13)
                Skin.CardAction(control)
                control.caption:ClearAllPoints()
                control.caption:SetPoint("LEFT", 9, 0)
                control.caption:SetWidth(CARD_TEXT_WIDTH - 82)
                control.caption:SetJustifyH("LEFT")
                control.caption:SetWordWrap(true)
                control.marker = label(control, "GameFontNormal", 0, 0, 57)
                control.marker:ClearAllPoints()
                control.marker:SetPoint("RIGHT", -9, 0)
                control.marker:SetJustifyH("RIGHT")
                control.marker:SetFont(FONT_PATH, 13, "")
                control.mapIcon = rowIcon(control, "pin", 15, CARD_TEXT_WIDTH - 81)
                f.actions[actionIndex] = control
            end
            control:ClearAllPoints()
            control:SetPoint("TOPLEFT", CARD_PAGE_MARGIN, -y)
            control:SetText(action.label)
            control.caption:SetWidth(CARD_TEXT_WIDTH - (action.map and 99 or 82))
            control.mapIcon:SetShown(action.map == true)
            control.marker:SetText(action.map and L("map.short_button") or "›")
            control.action = action.run
            control:Show()
            copy[#copy + 1] = action.label
            local height = math.max(action.height or (action.detail and 42 or 28),
                math.ceil(control.caption:GetStringHeight()) + 10)
            control:SetHeight(height)
            y = y + height + 3
        end
        y = y + 12
    end
    for i = #sections + 1, #f.sections do
        f.sections[i].title:Hide()
        f.sections[i].body:Hide()
    end
    for i = actionIndex + 1, #f.actions do
        f.actions[i].action = nil
        f.actions[i]:Hide()
    end
    f.copyText = table.concat(copy, "\n")
    f.content:SetHeight(math.max(CARD_HEIGHT - pageTop - CARD_BOTTOM, y))
    f.scroll:UpdateScrollChildRect()
    f.scroll:SetVerticalScroll(0)
end

local function addSection(list, title, body, actions)
    if type(body) == "table" then body = table.concat(body, "\n") end
    if body == "" then body = nil end
    if body or (actions and #actions > 0) then
        list[#list + 1] = {title = title, body = body, actions = actions}
    end
end

function UI.OpenCompletionMode()
    UI.HideTooltip()
    local f = UI.completionMode
    if not f then
        f = Skin.Frame("ForeverCompletionistCompletionMode", UIParent, 56)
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
            local prefs = KronikaAzerothPreferences
            local checked = f.option:GetChecked() and true or false
            local changed = (prefs.ultraCompletionist == true) ~= checked
            prefs.ultraCompletionist = checked
            UI.modeButton:SetText(L(checked and "mode.active_button" or "mode.button"))
            f:Hide()
            if changed then
                UI.page, UI.questPage = 1, 1
                UI.UpdateOverall(nil)
                KH.Refresh(true)
            end
        end, "primary")
        f:SetScript("OnHide", function()
            local prefs = KronikaAzerothPreferences
            if type(prefs.ultraCompletionist) ~= "boolean" then prefs.ultraCompletionist = false end
        end)
    end
    f.option:SetChecked(KronikaAzerothPreferences.ultraCompletionist == true)
    f:Show()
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

local function questAction(q, previous, title, status, height, hideZone)
    status = status or questStatus(q)
    local zone = not hideZone and KH.Adapter.QuestZone(q)
    return {
        label = (title or q.name) .. "\n" .. status .. (zone and "  ·  " .. zone or ""),
        detail = true,
        height = height,
        run = function() UI.QuestDetails(KH.Adapter.CardQuest(q.id) or q, previous) end,
    }
end

local function waypointActions(points, text, closeOnSuccess)
    if #points == 0 then return nil end
    return {{label = text or L("map.waypoint"), map = true, run = function()
        local placed, reason = KH.Compendium.OpenMap(points)
        local feedback = UI.questCard.feedback
        feedback:SetText(reason == "combat" and L("map.combat") or L("map.failed"))
        feedback:SetShown(not placed)
        if placed and closeOnSuccess then UI.questCard:Hide() end
    end}}
end

local function addLocation(sections, title, text, points)
    local actions = waypointActions(points, text)
    if actions then addSection(sections, title, nil, actions)
    else addSection(sections, title, text) end
end

local function storyTitle(story)
    local translated = KH.Locale.Content("stories", story.key, story)
    return translated and translated.title or story.title .. " · Polski"
end

function UI.QuestDetails(q, previous, context)
    local adapter = KH.Adapter
    local status = questStatus(q)
    local zone = adapter.QuestZone(q) or "WoW: Forever"
    if context then zone = context .. " › " .. zone end
    local level = q.level and q.level > 0 and q.level or "?"
    local meta = {zone}
    if q.level ~= nil then meta[#meta + 1] = "[" .. level .. "]" end
    meta[#meta + 1] = status
    meta[#meta + 1] = "#" .. q.id
    if q.requiredLevel and q.requiredLevel > 0 then meta[#meta + 1] = L("quest.min_level") .. q.requiredLevel end
    local detail = adapter.Details(q)
    local lore = KH.QuestLore[q.id]
    local entry = KH.Locale.Content("quests", q.id, lore)
    local polish = KH.Locale.Current() == "plPL"
    local translation = polish and KH.Compendium.PolishQuest(q.id, playerName())
    local note = polish and KH.QuestNotes[q.id]
    local chapter = polish and KH.QuestStories.contextByQuest[q.id]
    local goal = entry and entry.tip or translation and translation.summary
    local sections = {}
    local back = function() UI.QuestDetails(adapter.CardQuest(q.id) or q, previous, context) end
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
                if related then actions[#actions + 1] = questAction(related, back) end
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
    if q.status ~= "ready" then addQuestContext() end
    local start = table.concat(detail.start, "\n")
    local finish = table.concat(detail.finish, "\n")
    local sameEndpoint = start ~= "" and start == finish
    local canTake = q.status ~= "ready" and q.status ~= "done" and q.status ~= "active"
    local function turnIn()
        local heading = sameEndpoint and canTake and L("quest.start_and_finish") or L("quest.finish")
        local points = sameEndpoint and #detail.waypoints.finish == 0 and detail.waypoints.start or detail.waypoints.finish
        addLocation(sections, heading, finish ~= "" and finish or L("quest.no_finish"), points)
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
    local map = approach and adapter.UiMap(approach.area)
    local actions = waypointActions(detail.waypoints.objectives, map and L("map.objective"))
    if map then
        local label = L(approach.label or "map.approach")
        local trail = waypointActions({
            {map = map, x = approach.x, y = approach.y, title = label .. " · " .. q.name},
        }, label)
        actions = actions or {}
        table.insert(actions, 1, trail[1])
    end
    addSection(sections, stepsTitle, #steps > 0 and steps or L("quest.no_objective"), actions)
    if q.status == "ready" then addQuestContext() else turnIn() end
    if not sameEndpoint then
        addLocation(sections, L("quest.start"), start ~= "" and start or L("quest.no_start"),
            detail.waypoints.start)
    end
    if translation then addSection(sections, L("quest.localized_text"), translation.description) end
    local navigation = {}
    if KH.QuestProgress.HasChain(adapter.ChainLinks(q.id), adapter.ReverseChainLinks(q.id)) or adapter.ChainIndexPending() then
        navigation[#navigation + 1] = {label = L("chain.full"), run = function() UI.OpenChain(q.id, back) end}
    end
    for _, story in ipairs(KH.QuestStories.byQuest[q.id] or {}) do
        navigation[#navigation + 1] = {label = L("lore.story_prefix") .. storyTitle(story), run = function() UI.OpenStory(story, back) end}
    end
    addSection(sections, L("chain.navigation"), nil, navigation)
    addSection(sections, L("quest.conditions"), detail.requirements)
    addRelations(detail.prerequisites)
    addRelations(detail.followups)
    if q.status == "blocked" or q.status == "excluded" then
        local _, extra, references = adapter.CompletionCondition(q)
        local actions = {}
        for _, id in ipairs(references or {}) do
            if id ~= q.id and q.reason ~= "NO_PREQUESTSINGLE" and q.reason ~= "NO_PREQUESTGROUP" then
                local related = adapter.CardQuest(id)
                if related then actions[#actions + 1] = questAction(related, back) end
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
    showCard(q.name, table.concat(meta, "  ·  "), sections, previous, nil, q)
end

function UI.OpenChain(id, previous)
    local adapter = KH.Adapter
    if adapter.ChainIndexPending() then
        showCard(L("chain.title"), "WoW: Forever", {{
            title = L("chain.loading_title"), body = L("chain.loading"),
        }}, previous)
        local frame, request = UI.questCard, {}
        frame.chainRequest = request
        adapter.WithChainIndex(function()
            if frame.chainRequest == request and frame:IsShown() then UI.OpenChain(id, previous) end
        end)
        return
    end
    local rows, position, limited, cycle = KH.QuestProgress.Chain(id)
    if not position then return end
    local sections, actions = {}, {}
    local reopen = function() UI.OpenChain(id, previous) end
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
        local chapter = i .. ". " .. row.quest.name
        local state = adapter.CompletionCondition(row.quest)
        if i == position then state = L("chain.current_prefix") .. state end
        if row.optional then state = L("chain.optional_prefix") .. state end
        local start = adapter.StartZone(row.quest)
        local height
        if start and start ~= adapter.QuestZone(row.quest) then
            state = state .. L("chain.starts_in") .. start
            height = 58
        end
        actions[#actions + 1] = questAction(row.quest, reopen, chapter, state, height)
    end
    if limited then addSection(sections, L("chain.scope_title"), L("chain.limit")) end
    if cycle then addSection(sections, L("chain.order_title"), L("chain.cycle")) end
    addSection(sections, L("chain.steps_title"), #rows == 1 and L("chain.no_other_steps") or nil, actions)
    showCard(rows[position].quest.name, L("chain.position_prefix") .. position .. L("pagination.of") .. #rows, sections, previous)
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

function UI.OpenCompletion(summary, view, page)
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
        {label = L("completion.missing_prefix") .. #gaps .. ")", run = function() UI.OpenCompletion(summary) end},
        {label = L("completion.missed_prefix") .. #missed .. ")", run = function() UI.OpenCompletion(summary, "missed") end},
    })
    if not summary.loaded or summary.unknown > 0 then
        addSection(sections, L("completion.unverified"), L("completion.incomplete"))
    end
    local function reopen()
        UI.OpenCompletion(adapter.Scan(summary.zoneID) or summary, view, page)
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
    showCard(title, summary.zoneName .. L("pagination.inline_prefix") .. page .. L("pagination.of") .. pages, sections, nil, {
        index = page, total = pages,
        change = function(delta) UI.OpenCompletion(summary, view, page + delta) end,
    })
end

local function addChapters(sections, chapters, reopen)
    local adapter = KH.Adapter
    local snapshot = adapter.Snapshot()
    for _, chapter in ipairs(chapters) do
        local actions = {}
        for _, id in ipairs(chapter.quests or {}) do
            local q = adapter.CardQuest(id, snapshot)
            if q then actions[#actions + 1] = questAction(q, reopen) end
        end
        addSection(sections, chapter.title, chapter.text, actions)
    end
end

function UI.OpenStory(story, previous)
    local sections = {}
    local translated, fallback = KH.Locale.Guide("stories", story.key, story)
    addChapters(sections, translated.chapters, function() UI.OpenStory(story, previous) end)
    addSection(sections, L("sources.heading"), translated.sources)
    showCard(translated.title, L("lore.story_subtitle") .. (fallback and " · Polski" or ""), sections, previous)
end

local checklistPhases = {
    {"ready", "quest.ready"},
    {"preparation", "guide.phase_preparation"},
    {"before", "guide.phase_before"},
    {"outside", "guide.phase_outside"},
    {"inside", "guide.phase_inside"},
    {"run", "guide.phase_run"},
    {"uncertain", "guide.phase_uncertain"},
    {"after", "guide.phase_after"},
    {"optional", "guide.phase_optional"},
}

local function dungeonQuestAction(q, previous, detail)
    local status = questStatus(q)
    if detail then status = q.status == "active" and detail or (status .. "\n" .. detail) end
    return questAction(q, previous, nil, status, nil, true)
end

local function turnInSections(quests, back)
    local sections = {}
    for _, group in ipairs(KH.DungeonGuide.TurnIns(quests)) do
        local actions = {}
        for _, q in ipairs(group.quests) do
            actions[#actions + 1] = dungeonQuestAction(q, back, KH.Adapter.QuestFinish(q)[1])
        end
        addSection(sections, string.format("%s (%d)", group.location, #group.quests), nil, actions)
    end
    return sections
end

function UI.OpenDungeonRun(summary, previous, wing, scrollOffset)
    local guide = KH.DungeonGuide
    local run = guide.Run(summary, wing)
    local sections, wingActions = {}, {}
    local function reopen()
        UI.OpenDungeonRun(summary, previous, wing)
    end
    if wing then
        wingActions[1] = {label = L("guide.run_all_wings"), run = function()
            UI.OpenDungeonRun(summary, previous)
        end}
    else
        for _, name in ipairs(run.wings) do
            wingActions[#wingActions + 1] = {label = guide.WingName(name), run = function()
                UI.OpenDungeonRun(summary, previous, name)
            end}
        end
    end

    local subtitle = L("guide.run_title")
    if wing then subtitle = subtitle .. " / " .. guide.WingName(wing) end
    local turnIns
    if #run.ready > 0 then
        turnIns = {{label = L("status.ready") .. " (" .. #run.ready .. ")", run = function()
            showCard(summary.zoneName, L("status.ready"), turnInSections(run.ready, reopen), reopen)
        end}}
    end
    addSection(sections, L("guide.run_check"), string.format(L("guide.run_summary"), run.active, #run.ready), turnIns)

    addSection(sections, L("guide.run_select_wing"), nil, wingActions)

    for _, stage in ipairs(run.stages) do
        local actions = {}
        for _, row in ipairs(stage.rows) do
            local quest, detail = row.quest, row.detail
            if not detail and quest.status ~= "active" and quest.status ~= "ready" then
                detail = KH.Adapter.QuestStart(quest, false)[1]
            end
            actions[#actions + 1] = dungeonQuestAction(quest, reopen, detail)
        end
        addSection(sections, stage.title, stage.note, actions)
    end
    local unplaced, inside = {}, {}
    for _, row in ipairs(run.unplaced) do
        unplaced[#unplaced + 1] = dungeonQuestAction(row.quest, reopen, row.detail)
    end
    for _, quest in ipairs(run.inside) do
        inside[#inside + 1] = dungeonQuestAction(quest, reopen, KH.Adapter.QuestStart(quest, false)[1])
    end
    addSection(sections, L("guide.run_unplaced"), nil, unplaced)
    addSection(sections, L("guide.phase_inside"), nil, inside)
    if #run.stages == 0 and #inside == 0 and #unplaced == 0 and #run.ready == 0 then
        addSection(sections, L("guide.status"), L("guide.run_empty"))
    end
    showCard(summary.zoneName, subtitle, sections, previous)
    local card = UI.questCard
    card.dungeonRun = {summary = summary, previous = previous, wing = wing}
    if scrollOffset and scrollOffset > 0 then
        card.scroll:SetVerticalScroll(math.min(scrollOffset, card.scroll:GetVerticalScrollRange()))
    end
end

function UI.DungeonRunVisible()
    local card = UI.questCard
    return card and card.dungeonRun and card:IsShown()
end

function UI.RefreshDungeonRun(summary)
    if not UI.DungeonRunVisible() then return end
    local card = UI.questCard
    local run = card.dungeonRun
    local activeSummary = summary.zoneID == run.summary.zoneID and summary or run.summary
    UI.OpenDungeonRun(activeSummary, run.previous, run.wing, card.scroll:GetVerticalScroll())
end

function UI.OpenGuide(summary, previous)
    summary = summary or UI.summary
    if not summary then return end
    local zoneID, adapter = summary.zoneID, KH.Adapter
    local sections = {}
    local back = function()
        if previous then UI.OpenGuide(summary, previous)
        else UI.OpenGuide(adapter.Scan(zoneID) or summary) end
    end
    local stories = {}
    for _, story in ipairs(KH.QuestStories.byZone[zoneID] or {}) do
        stories[#stories + 1] = {label = storyTitle(story), run = function() UI.OpenStory(story, back) end}
    end
    if adapter.IsDungeon(zoneID) then
        local guide = KH.DungeonGuide
        local groups, note, steps, noteTitle, tips = guide.Checklist(summary)
        for _, step in ipairs(steps) do
            addSection(sections, step.title, step.body, step.quest and {questAction(step.quest, back)})
        end
        addSection(sections, L("guide.run_title"), nil, {
            {label = L("guide.run_open"), run = function() UI.OpenDungeonRun(summary, back) end},
        })
        if #groups.ready > 0 then
            addSection(sections, L("status.ready"), nil, {
                {label = L("status.ready") .. " (" .. #groups.ready .. ")", run = function()
                    showCard(summary.zoneName, L("status.ready"), turnInSections(groups.ready, back), back)
                end},
            })
        end
        addSection(sections, noteTitle or L("guide.before_title"), note)
        for _, tip in ipairs(tips or {}) do addSection(sections, L(tip[1]), L(tip[2])) end
        if zoneID == 978 or zoneID == 1176 then
            local itemCount = C_Item and C_Item.GetItemCount or GetItemCount
            local haveMallet = itemCount and (itemCount(9240) or 0) > 0
            addSection(sections, L("guide.run_before"), L(haveMallet and "guide.run_mallet_have" or "guide.run_mallet_group"))
        end
        addSection(sections, L("guide.entrance"), nil,
            waypointActions(adapter.DungeonEntrance(zoneID, summary.zoneName)))
        for _, phase in ipairs(checklistPhases) do
            local actions = {}
            for _, q in ipairs(groups[phase[1]]) do
                local detail
                if phase[1] == "before" or phase[1] == "preparation" or phase[1] == "outside"
                    or phase[1] == "inside" or phase[1] == "optional" then
                    detail = adapter.QuestStart(q, false)[1]
                    if q.breadcrumb then
                        detail = detail and (detail .. "\n" .. L("guide.run_breadcrumb")) or L("guide.run_breadcrumb")
                    end
                end
                actions[#actions + 1] = dungeonQuestAction(q, back, detail)
            end
            addSection(sections, L(phase[2]), nil, actions)
        end
        addSection(sections, L("lore.stories"), nil, stories)
        showCard(summary.zoneName, L("guide.checklist"), sections, previous)
        return
    end

    local lore, fallback = KH.Locale.Guide("zones", zoneID, KH.ZoneLore[zoneID])
    if lore then
        addChapters(sections, lore.chapters, back)
        addSection(sections, L("lore.stories"), nil, stories)
        addSection(sections, L("sources.heading"), lore.sources)
    else
        local actions = {}
        for _, q in ipairs(summary.rows) do
            if q.status ~= "done" and q.status ~= "excluded" and #actions < 10 then
                actions[#actions + 1] = questAction(q, back)
            end
        end
        addSection(sections, L("guide.category_quests"), #actions == 0 and L("guide.no_quests") or nil, actions)
    end
    showCard(summary.zoneName, L("guide.zone_subtitle") .. (fallback and " · Polski" or ""), sections, previous)
end

local function bookLocation(spot)
    return string.format("%s · %.1f, %.1f", KH.Books.ZoneName(spot.map), spot.x, spot.y)
end

function UI.OpenBook(book, previous)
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
        }, location, true)
        addSection(sections, L("books.find"), body, actions)
    end
    local tipKey = "books.tip." .. book.item
    local hint = L(tipKey)
    if hint ~= tipKey then addSection(sections, L("books.hint"), hint) end
    local faction = UnitFactionGroup and UnitFactionGroup("player")
    local recipient = books.Recipient(book, faction)
    if recipient then
        local label = recipient.title .. " · " .. bookLocation(recipient)
        addSection(sections, L("quest.finish"), recipient.place, waypointActions({recipient}, label, true))
    end
    showCard(name, L("books.status." .. books.Status(book)), sections, previous)
    UI.questCard:SetFrameStrata("FULLSCREEN_DIALOG")
    UI.questCard.refreshLibrary = function(changed)
        if not changed[book.item] then return end
        local scroll = UI.questCard.scroll
        local offset = scroll:GetVerticalScroll()
        UI.OpenBook(book, previous)
        scroll:SetVerticalScroll(math.min(offset, scroll:GetVerticalScrollRange()))
    end
end

local function collectionRow(panel, y, icon, open, onHover)
    local row = CreateFrame("Button", nil, panel)
    row:SetSize(CONTENT_WIDTH, 33)
    row:SetPoint("TOPLEFT", INSET, y)
    Skin.ListRow(row)
    row.icon = rowIcon(row, icon, 18, 6)
    row.name = listLabel(row, 29, -1, CONTENT_WIDTH - 51)
    row.status = listLabel(row, 29, -17, CONTENT_WIDTH - 51, true)
    local chevron = label(row, "GameFontNormalSmall", CONTENT_WIDTH - 16, -5, 12)
    chevron:SetFont(FONT_PATH, 17, ""); chevron:SetText("›")
    row:SetScript("OnEnter", function(self)
        if self.entry then UI.ShowTooltip(self, self.entry.name, onHover(self.entry)) end
    end)
    row:SetScript("OnLeave", UI.HideTooltip)
    row:SetScript("OnClick", function(self)
        if not self.entry then return end
        UI.HideTooltip()
        open(self.entry)
    end)
    return row
end

function UI.CreateBookList()
    local panel = UI.bookPanel
    UI.bookFilter, UI.bookPage = "all", 1
    UI.bookBar = CreateFrame("StatusBar", nil, panel)
    UI.bookBar:SetSize(CONTENT_WIDTH, 18)
    UI.bookBar:SetPoint("TOPLEFT", INSET, -148)
    Skin.Bar(UI.bookBar)
    UI.bookBar:SetMinMaxValues(0, 1)
    UI.bookProgress = UI.bookBar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    polishFont(UI.bookProgress)
    UI.bookProgress:SetPoint("CENTER")

    local heading = label(panel, "GameFontHighlightSmall", INSET, -181, 108)
    heading:SetText(L("books.pins_heading"))
    UI.bookMapTabs = {}
    for i, spec in ipairs(bookMapModes) do
        local b = button(panel, L(spec[2]), INSET + 109, -174, CONTENT_WIDTH - 109, function()
            KH.settings.bookMapMode = spec[1]
            KH.settings.bookMapModeChosen = true
            KH.Books.RefreshMap()
            UI.RenderBookList()
        end, "tab", 12)
        selectionMarker(b)
        UI.bookMapTabs[i] = b
    end
    fitTabRow(UI.bookMapTabs, INSET + 109, -174, CONTENT_WIDTH - 109, 12)

    Skin.Divider(panel, INSET, -208, CONTENT_WIDTH)
    UI.bookTabs = {}
    for i, spec in ipairs(bookFilters) do
        local b = button(panel, L(spec[2]), INSET, -214, CONTENT_WIDTH, function()
            UI.bookFilter, UI.bookPage = spec[1], 1
            UI.RenderBookList()
        end, "tab", 13)
        selectionMarker(b)
        UI.bookTabs[i] = b
    end
    fitTabRow(UI.bookTabs, INSET, -214, CONTENT_WIDTH, 12)

    local searchHint = L("books.search")
    UI.bookSearch = edit(panel, INSET + 6, -244, CONTENT_WIDTH - 12, searchHint, function()
        UI.bookPage = 1
        UI.RenderBookList()
    end)
    UI.bookSearchHint = label(UI.bookSearch, "GameFontDisableSmall", 8, -4, CONTENT_WIDTH - 28)
    UI.bookSearchHint:SetWordWrap(false)
    UI.bookSearchHint:SetText(searchHint)

    UI.bookRows = {}
    for i = 1, BOOK_ROWS do
        UI.bookRows[i] = collectionRow(panel, -271 - (i - 1) * 33, "books", function(entry)
            UI.bookSearch:ClearFocus()
            UI.OpenBook(entry.book)
        end, function(entry)
            return {entry.zone, L("books.status." .. entry.status)}
        end)
    end

    UI.bookEmpty = label(panel, "GameFontHighlight", INSET, -281, CONTENT_WIDTH)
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
    UI.bookProgress:SetText(L("books.progress", delivered, total, held))
    UI.bookBar:SetValue(total > 0 and delivered / total or 0)
    Skin.Progress(UI.bookBar, total > 0 and delivered == total)
    for i, b in ipairs(UI.bookMapTabs) do
        local selected = bookMapModes[i][1] == KH.settings.bookMapMode
        b:SetEnabled(not selected); b.selected:SetShown(selected)
    end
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
            Skin.SetIcon(row.icon, entry.status == "delivered" and "done" or entry.status == "held" and "held" or "books")
            row.name:SetText(entry.name)
            row.status:SetText(entry.zone .. " · " .. L("books.status." .. entry.status))
        end
    end
end

function UI.OpenBooks()
    KH.settings.visible = true
    UI.frame:Show()
    UI.ShowView("books")
end

function UI.RefreshLibrary(changed)
    UI.RenderBookList()
    local card = UI.questCard
    if card and card:IsShown() and card.refreshLibrary then card.refreshLibrary(changed) end
end

local function collectionMeta(entry, includeSource)
    local status = L("pets.status." .. entry.status)
    local faction = entry.faction or (entry.source and "shared")
    local meta = faction and L("collections.faction." .. faction) .. "  ·  " .. status or status
    if includeSource and entry.kind ~= "unknown" then
        local kind = entry.kind == "pvp" and L("mounts.kind.pvp") or L("pets.kind." .. entry.kind)
        meta = meta .. "  ·  " .. kind
    end
    return meta
end

local function openCollectionEntry(collection, entry)
    local sections = {}
    if collection.view == "mounts" then
        local usability = KH.Mounts.UsabilityText(entry)
        if usability then addSection(sections, L("mounts.usability"), usability) end
    end
    local point = entry.point
    local actions = point and waypointActions({point}, point.title .. " · " .. bookLocation(point), true)
    addSection(sections, L("pets.obtain"), collection.provider.SourceText(entry), actions)
    if entry.level then
        local requirement = entry.class and L("mounts.class_level", L("mounts.class." .. entry.class), entry.level)
            or L("mounts.level." .. entry.level)
        addSection(sections, L("mounts.riding"), requirement)
    end
    if entry.item then
        local itemName = C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(entry.item)
        addSection(sections, L(collection.locale .. ".item"), itemName and (itemName .. "  ·  #" .. entry.item) or "#" .. entry.item)
    end
    showCard(entry.name, collectionMeta(entry, true) .. "  ·  #" .. entry.id, sections,
        function() UI.questCard:Hide() end, nil, nil, {entry = entry, collection = collection})
end

function UI.OpenCompanion(entry)
    openCollectionEntry(UI.collections.companions, entry)
end

local function createCollectionList(parent, view, locale, provider, paidPreference, missingPreference)
    local panel = CreateFrame("Frame", nil, parent)
    panel:SetAllPoints()
    local collection = {panel = panel, page = 1, rows = {}, view = view,
        locale = locale, provider = provider, paidPreference = paidPreference, missingPreference = missingPreference}
    collection.scopeTabs = {}
    local scopeLabels = {"collections.scope.faction", "collections.scope.account"}
    for index, key in ipairs(scopeLabels) do
        local tab = button(panel, L(key), INSET, -139, CONTENT_WIDTH, function()
            KronikaAzerothPreferences.collectionAccountWide = index == 2
            for _, list in pairs(UI.collections) do list.page = 1 end
            UI.RenderCollections()
        end, "tab", 12)
        selectionMarker(tab)
        collection.scopeTabs[index] = tab
    end
    fitTabRow(collection.scopeTabs, INSET, -139, CONTENT_WIDTH, 12)
    local bar = CreateFrame("StatusBar", nil, panel)
    collection.bar = bar
    bar:SetSize(CONTENT_WIDTH, 18)
    bar:SetPoint("TOPLEFT", INSET, -169)
    Skin.Bar(bar)
    bar:SetMinMaxValues(0, 1)
    collection.progress = bar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    polishFont(collection.progress)
    collection.progress:SetPoint("CENTER")

    local function reset()
        collection.page = 1
        UI.RenderCollections()
    end
    collection.showPaid = preferenceCheck(panel, L(locale .. ".include_paid"), INSET, -193, 167, function(checked)
        KronikaAzerothPreferences[paidPreference] = checked
        reset()
    end)
    collection.missing = preferenceCheck(panel, L("pets.only_missing"), INSET + 209, -193, 149, function(checked)
        KronikaAzerothPreferences[missingPreference] = checked
        reset()
    end)
    collection.sourceCount = label(panel, "GameFontDisableSmall", INSET + 6, -223, CONTENT_WIDTH - 12)
    local searchHint = L(locale .. ".search")
    collection.search = edit(panel, INSET + 6, -244, CONTENT_WIDTH - 12, searchHint, reset)
    collection.searchHint = label(collection.search, "GameFontDisableSmall", 8, -4, CONTENT_WIDTH - 28)
    collection.searchHint:SetWordWrap(false)
    collection.searchHint:SetText(searchHint)

    for i = 1, BOOK_ROWS do
        collection.rows[i] = collectionRow(panel, -273 - (i - 1) * 33, view, function(entry)
            collection.search:ClearFocus()
            openCollectionEntry(collection, entry)
        end, function(entry)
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
    }
end

function UI.RenderCollections()
    local collection = UI.collections and UI.collections[KH.settings.view]
    if not collection then return end
    local showPaid = KronikaAzerothPreferences[collection.paidPreference] ~= false
    local query = collection.search:GetText() or ""
    local accountWide = KronikaAzerothPreferences.collectionAccountWide == true
    local onlyMissing = KronikaAzerothPreferences[collection.missingPreference] == true
    local rows, counts = collection.provider.List(showPaid, onlyMissing, query, accountWide)
    for index, tab in ipairs(collection.scopeTabs) do
        local selected = (index == 2) == accountWide
        tab:SetEnabled(not selected)
        tab.selected:SetShown(selected)
    end
    collection.showPaid:SetChecked(showPaid)
    collection.missing:SetChecked(onlyMissing)
    collection.searchHint:SetShown(query == "")
    collection.progress:SetText(counts.ready and L("pets.progress", counts.owned, counts.target)
        or L("pets.reading_collection", counts.total))
    collection.bar:SetValue(counts.ready and counts.target > 0 and counts.owned / counts.target or 0)
    Skin.Progress(collection.bar, counts.ready and counts.target > 0 and counts.owned == counts.target)
    collection.sourceCount:SetText(L("pets.unknown_count", counts.total, counts.unknownSource))

    local pages = math.max(1, math.ceil(#rows / BOOK_ROWS))
    collection.page = math.max(1, math.min(collection.page, pages))
    local offset = (collection.page - 1) * BOOK_ROWS
    collection.prev:SetEnabled(collection.page > 1)
    collection.next:SetEnabled(collection.page < pages)
    collection.pages:SetText(L("pagination.range", #rows > 0 and offset + 1 or 0, math.min(offset + BOOK_ROWS, #rows), #rows))
    local waiting = (onlyMissing or collection.view ~= "companions") and not counts.ready
    local emptyMessage = waiting and collection.locale .. ".waiting"
        or query:find("%S") and "search.no_matches" or collection.locale .. ".empty"
    collection.empty:SetText(L(emptyMessage))
    collection.empty:SetShown(#rows == 0)
    for i, row in ipairs(collection.rows) do
        local entry = rows[offset + i]
        row.entry = entry
        row:SetShown(entry ~= nil)
        if entry then
            Skin.SetIcon(row.icon, entry.status == "owned" and "done"
                or entry.status == "missing" and "available" or "blocked")
            row.name:SetText(entry.status == "owned" and "|cff73cf73" .. entry.name .. "|r" or entry.name)
            row.status:SetText(collectionMeta(entry))
        end
    end
end

function UI.ShowCollection(view)
    KH.settings.visible = true
    UI.frame:Show()
    UI.ShowView(view)
end

function UI.RefreshCollection(view)
    if KH.settings.view == view then UI.RenderCollections() end
    local card = UI.questCard
    local preview = card and card.collection
    if not (card and card:IsShown() and preview and preview.collection.view == view) then return end
    local rows = preview.collection.provider.List(true, false, tostring(preview.entry.id),
        KronikaAzerothPreferences.collectionAccountWide == true)
    for _, entry in ipairs(rows) do
        if entry.id == preview.entry.id and entry.status ~= preview.entry.status then
            openCollectionEntry(preview.collection, entry)
            break
        end
    end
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
