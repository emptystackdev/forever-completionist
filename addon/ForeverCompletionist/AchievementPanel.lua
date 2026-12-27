local _, KH = ...
local L, UI, Skin = KH.Locale.Text, KH.UI, KH.Skin
local Panel = {}
KH.AchievementPanel = Panel

local GOLD, LIGHT, MUTED = "GameFontNormal", "GameFontHighlightSmall", "GameFontDisableSmall"
local groups = {
    {"overview", "INV_Misc_Book_09"},
    {"quest", "INV_Misc_Note_01"},
    {"world", "INV_Misc_Map_01"},
    {"instance", "INV_Misc_Head_Dragon_01"},
    {"collection", "INV_Box_04"},
    {"rare", "Ability_Hunter_SniperShot"},
    {"rep", "INV_Banner_02"},
    {"special", "Ability_DualWield"},
    {"hidden", "INV_Misc_QuestionMark"},
}
local LIST, DETAILS = 5, 6
local POINT_STEP = 50
local function title(key) return L("aw." .. key) end
local function fraction(a, b) return a and b and L("chronicle.fraction", a, b) or "—" end

local function fit(field, value, size)
    field:SetText(value)
    for n = size, 10, -1 do
        field:SetFont(Skin.FontPath(value), n, "")
        if field:GetUnboundedStringWidth() <= field:GetWidth() then break end
    end
end

local function badge(row)
    if row.earned then
        if row.earned == 0 then return title("earned") end
        return date(KH.Locale.Current() == "plPL" and "%d.%m.%Y" or "%Y-%m-%d", row.earned)
    end
    return row.hidden and "?" or fraction(row.done, row.total)
end

local function hint(row)
    local key = row.metric
    if row.earned == 0 then return title("recorded") end
    if row.earned then return L("aw.date", badge(row)) end
    if row.hidden then return title("locked") end
    if key == "discoveries" then return title("discovery_hint") end
    if key == "bosses" or key == "clears" or key == "plaguelands" or key == "raidBoss" then
        return title("encounter_hint")
    end
    if key == "trade" or key == "workshop" then return title("trade_hint") end
    if not row.done then return title("verify") end
    if key == "best" or key == "busy" then return title("day") end
    if row.category == "world" or key == "quests" or key == "dungeons" then return title("mode") end
    if row.category == "collection" or row.category == "rare" or key == "perfect" then return title("scope") end
    return title("policy")
end

local function showCard(card, row, detail)
    card.row = row
    card:SetShown(row ~= nil)
    if not row then return end
    -- Zero is a confirmed unlock from before tracking began, without a date.
    local earned = row.earned ~= nil
    card.band:SetShown(earned)
    card.icon:SetTexture(row.icon)
    card.icon:SetDesaturated(not earned)
    card.icon:SetAlpha(row.hidden and .45 or earned and 1 or .84)
    fit(card.score, L("aw.points", row.points), 13)
    card.progress:SetText(badge(row))
    fit(card.title, row.name, 17)
    card.description:SetText(row.description)
    local font = Skin.FontPath(row.description)
    card.description:SetFont(font, 12, "")
    if card.description:GetUnboundedStringWidth() > card.description:GetWidth() then
        card.description:SetFont(font, 11, "")
    end
    Skin.Label(card.title, row.hidden and MUTED or earned and GOLD or LIGHT)
    Skin.Label(card.description, row.hidden and MUTED or LIGHT)
    Skin.Label(card.progress, MUTED)
    if earned then card.progress:SetTextColor(.53, .88, .53) end
    card.bar:SetShown(not row.hidden and (earned or row.done ~= nil))
    Skin.SetMeterProgress(card.bar, 100 * row.ratio)
    card.arrow:SetShown(not detail and not row.hidden)
    card:SetEnabled(not detail and not row.hidden)
end

local function ranked(a, b)
    if a.earned and b.earned then
        if a.earned ~= b.earned then return a.earned > b.earned end
        if a.points ~= b.points then return a.points > b.points end
    elseif a.earned or b.earned then return not a.earned
    elseif a.ratio ~= b.ratio then return a.ratio > b.ratio
    elseif (a.done == nil) ~= (b.done == nil) then return a.done ~= nil
    elseif a.done and b.done and a.total - a.done ~= b.total - b.done then
        return a.total - a.done < b.total - b.done
    end
    return a.index < b.index
end

local function pager(p, key, count, size)
    local pages = math.max(1, math.ceil(count / size))
    p[key] = math.max(1, math.min(pages, p[key]))
    p.prev:SetShown(pages > 1)
    p.next:SetShown(pages > 1)
    p.pageText:SetShown(pages > 1)
    p.prev:SetEnabled(p[key] > 1)
    p.next:SetEnabled(p[key] < pages)
    p.pageText:SetText(fraction(p[key], pages))
    return (p[key] - 1) * size
end

local function requirementIcon(texture, step, fallback)
    local view, item = step.view, step.item
    if view == "encounter" and UI.SetDungeonPortrait(texture, step.display) then return end
    if view == "world" or view == "dungeons" then
        return UI.SetZoneArt(texture, item, view == "dungeons")
    elseif view == "rares" and item and item.id then
        return UI.SetZoneArt(texture, item.id, item.dungeon)
    end
    -- A row may show a dungeon portrait on one page and an item on the next.
    texture.portraitDisplay = nil
    texture:SetTexCoord(.07, .93, .07, .93)
    local icon = step.icon
    if view == "encounter" then icon = fallback
    elseif view == "profession" then icon = KH.RecipeBook.Icon(item)
    elseif not icon and (view or step.collection) then icon = Skin.CollectionIcon(view or step.collection, item) end
    texture:SetTexture(icon or fallback)
end

local function requirementProgress(step)
    if step.done and step.total and step.total > 0 then return step.done / step.total end
end

local function byProgress(a, b)
    local av, bv = requirementProgress(a) or -1, requirementProgress(b) or -1
    -- Unfinished goals first. For equal ratios prefer fewer remaining steps.
    if av == 1 and bv ~= 1 then return false end
    if bv == 1 and av ~= 1 then return true end
    if av ~= bv then return av > bv end
    if av > 0 and av < 1 and a.total ~= b.total then return a.total < b.total end
    return a.name < b.name
end

local function showRequirement(line, step, row, first)
    line.step = step
    line:SetShown(step ~= nil)
    if not step then return end
    line:SetEnabled(step.view ~= nil)
    line.arrow:SetShown(step.view ~= nil)
    requirementIcon(line.icon, step, row.icon)

    -- A rank is an ordinal label, not a fraction of the reputation needed.
    local rank = row.category == "rep" and row.details and KH.Reputations.ranks[step.done]
    local progress = requirementProgress(step)
    local complete = progress == 1
    local measured = progress ~= nil and step.total > 1 and not rank and row.details ~= nil and #row.details > 0
    local closest = first and not row.earned and measured and progress > 0 and not complete
    line.band:SetShown(closest)
    line.closest:SetShown(closest)
    line.check:SetShown(complete)
    line.bar:SetShown(measured)
    if measured then
        line.bar:SetValue(progress)
        Skin.Progress(line.bar, complete)
    end

    local y = measured and -3 or -11
    line.label:SetPoint("TOPLEFT", 44, y)
    line.label:SetWidth(closest and 344 or complete and 415 or 438)
    line.value:SetPoint("TOPLEFT", 492, y)
    line.check:SetPoint("TOPLEFT", 467, y - 1)
    local name = step.name
    if step.missing and step.missing ~= "" then name = name .. "   ·   " .. step.missing end
    fit(line.label, name, 13)
    fit(line.value, rank or fraction(step.done, step.total), 12)
    Skin.Label(line.label, closest and GOLD or LIGHT)
    Skin.Label(line.value, closest and GOLD or MUTED)
    if complete then line.value:SetTextColor(.53, .88, .53) end
end

local function details(p, row, byID)
    local list = {}
    local d = p.detail
    showCard(d.medal, row, true)
    d.hint:SetText(hint(row))
    for _, step in ipairs(row.details or {}) do
        local child = step.achievement and byID[step.achievement]
        if child then
            -- Display the underlying goal without changing the saved 0/1 prerequisite.
            local done, total = child.done, child.total
            if child.earned and (not done or done ~= total) then done, total = 1, 1 end
            step = {name = child.name, icon = child.icon, done = done, total = total}
        end
        list[#list + 1] = step
    end
    if #list == 0 then
        list[1] = {name = row.description, done = row.done, total = row.total}
    end
    table.sort(list, byProgress)
    local offset = pager(p, "criteriaPage", #list, DETAILS)
    for i, line in ipairs(d.lines) do
        showRequirement(line, list[offset + i], row, #list > 1 and offset + i == 1)
    end
end

local function overview(p, rows)
    local incomplete, complete, seen = {}, {}, {}
    table.sort(rows, ranked)
    for _, row in ipairs(rows) do
        if row.earned then
            complete[#complete + 1] = row
        elseif not row.hidden and not seen[row.metric] and row.done then
            incomplete[#incomplete + 1] = row
            seen[row.metric] = true
        end
    end
    p.overview.heading:SetText(title(#incomplete > 0 and "next" or "earned"))
    p.overview.second:SetShown(#incomplete > 0)
    p.overview.none:SetShown(#complete == 0)
    p.overview.second:SetText(title(complete[1] and complete[1].earned > 0 and "recent" or "recorded"))
    for i, card in ipairs(p.overview.cards) do
        local row
        if #incomplete == 0 then row = complete[i]
        elseif i <= 3 then row = incomplete[i]
        else row = complete[i - 3] end
        showCard(card, row)
    end
    pager(p, "page", 0, LIST)
end

local function showCategory(tab, group, selected, inDetail)
    tab.active:SetShown(selected)
    tab.accent:SetShown(selected)
    tab:SetEnabled(not selected or inDetail)
    Skin.Label(tab.name, selected and GOLD or LIGHT)
    if not tab.bar then return end -- Overview already has the total in the header.

    local available = group ~= nil and group.total > 0
    local complete = available and group.done == group.total
    tab.check:SetShown(complete)
    tab.bar:SetShown(available)
    tab.count:SetShown(available)
    if not available then return end
    tab.bar:SetValue(group.done / group.total)
    Skin.Progress(tab.bar, complete)
    fit(tab.count, fraction(group.done, group.total), 11)
    Skin.Label(tab.count, selected and LIGHT or MUTED)
    if complete then tab.count:SetTextColor(.53, .88, .53) end
end

local function showSummary(p, book)
    -- The available points depend on this character's professions.
    p.score:SetText(tostring(book.points))
    p.score:SetWidth(math.ceil(p.score:GetUnboundedStringWidth()) + 2)
    p.maximum:SetText("/ " .. book.maximum)
    local goal = math.min(book.maximum, (math.floor(book.points / POINT_STEP) + 1) * POINT_STEP)
    if book.points < goal then
        Skin.Label(p.milestone, MUTED)
        fit(p.milestone, L("aw.milestone", goal - book.points, goal), 12)
    else
        p.milestone:SetTextColor(.53, .88, .53)
        fit(p.milestone, title("all_points"), 12)
    end

    -- Medals have different point values. The meter counts medals, not points.
    local percent = book.earned * 100 / book.total
    fit(p.count, L("aw.counter", book.earned, book.total), 16)
    p.percent:SetText(math.floor(percent) .. "%")
    Skin.SetMeterProgress(p.bar, percent)
end

function Panel.Render(p)
    if not p or not p:IsVisible() then return end
    local book = KH.Achievements.Read()
    showSummary(p, book)
    local item = book.byID[p.selected]
    if not item then p.selected = nil end
    for key, tab in pairs(p.nav) do
        showCategory(tab, book.categories[key], p.group == key, item ~= nil)
    end
    -- Requirement cards share the right pane and leave the medal list state intact.
    -- Live updates may refresh the score and sidebar while the card is open.
    local page = p.body.page
    if page and not item then page:Hide() end
    local reading = page and page:IsShown()
    p.detail:SetShown(item ~= nil and not reading)
    p.overview:SetShown(not item and p.group == "overview")
    p.list:SetShown(not item and p.group ~= "overview")
    if reading then
        p.prev:Hide()
        p.next:Hide()
        p.pageText:Hide()
        return
    end
    if item then details(p, item, book.byID); return end
    if p.group == "overview" then overview(p, book.rows); return end
    local shown = {}
    for _, row in ipairs(book.rows) do
        if row.category == p.group and (p.filter == "all" or
            (p.filter == "earned") == (row.earned ~= nil)) then shown[#shown + 1] = row end
    end
    p.list.title:SetText(title(p.group))
    p.list.empty:SetShown(#shown == 0)
    for key, tab in pairs(p.list.filters) do
        tab.mark:SetShown(key == p.filter)
        tab:SetEnabled(key ~= p.filter)
    end
    local start = pager(p, "page", #shown, LIST)
    for i, card in ipairs(p.list.cards) do showCard(card, shown[start + i]) end
end

function Panel.Create(frame, text, button)
    local p = CreateFrame("Frame", nil, frame.content)
    p:SetAllPoints()
    p.nav, p.group, p.filter, p.page = {}, "overview", "all", 1
    local function page(parent, x, y, w, h, styled)
        local f = CreateFrame("Frame", nil, parent)
        f:SetPoint("TOPLEFT", x, y)
        f:SetSize(w, h)
        if styled then Skin.Page(f) end
        return f
    end
    local function label(parent, font, x, y, w, size, align)
        local field = text(parent, font, x, y, w, size)
        if align then field:SetJustifyH(align) end
        return field
    end
    local function paragraph(parent, x, y, w, h, size, content)
        local f = label(parent, MUTED, x, y, w, size)
        f:SetHeight(h)
        f:SetJustifyV("TOP")
        f:SetWordWrap(true)
        if content then f:SetText(content) end
        return f
    end
    local hero = page(p, 20, -64, 864, 76, true)
    Skin.Band(hero, "Parchment-Horizontal", .30)
    Skin.Badge(hero, 8, -7, 62)
    p.scoreCaption = label(hero, LIGHT, 80, -6, 214, 13)
    p.scoreCaption:SetText(title("score"))
    p.score = label(hero, GOLD, 80, -21, 100, 28)
    p.score:SetHeight(31)
    p.score:SetJustifyV("MIDDLE")
    p.maximum = label(hero, MUTED, 0, 0, 96, 16)
    p.maximum:ClearAllPoints()
    p.maximum:SetPoint("BOTTOMLEFT", p.score, "BOTTOMRIGHT", 5, 3)
    p.milestone = label(hero, MUTED, 80, -55, 214, 12)

    p.separator = Skin.Divider(hero, 310, -10, 1)
    p.separator:SetHeight(56)
    p.count = label(hero, LIGHT, 334, -14, 390, 16)
    p.percent = label(hero, GOLD, 737, -11, 103, 20, "RIGHT")
    p.bar = Skin.ChronicleMeter(hero, 335, -44, 504, 13)
    local side = page(p, 20, -152, 206, 528, true)
    label(side, GOLD, 14, -14, 177, 17):SetText(title("title"))
    for i, spec in ipairs(groups) do
        local key, icon = unpack(spec)
        local tab = button(side, "", 9, -46 - (i - 1) * 43, 188, function()
            p.group, p.page, p.filter, p.selected = key, 1, "all", nil
            Panel.Render(p)
        end, "action")
        tab:SetHeight(38)
        Skin.CardAction(tab)
        tab.active = Skin.Band(tab, "Parchment-Horizontal", .48)
        tab.accent = Skin.Selected(tab)
        tab.accent:ClearAllPoints()
        tab.accent:SetPoint("LEFT", 0, 0)
        tab.accent:SetSize(2, 34)
        tab.icon = Skin.FramedIcon(tab, 3, -2, 34)
        tab.icon:SetTexture("Interface\\Icons\\" .. icon)
        local summary = key == "overview"
        tab.name = label(tab, LIGHT, 41, summary and -10 or -3, summary and 140 or 121, 13)
        tab.name:SetHeight(17)
        tab.name:SetJustifyV("MIDDLE")
        fit(tab.name, title(key), 13)
        if not summary then
            tab.check = tab:CreateTexture(nil, "ARTWORK")
            tab.check:SetPoint("TOPLEFT", 166, -4)
            tab.check:SetSize(15, 15)
            Skin.SetIcon(tab.check, "done")
            tab.bar = Skin.SmallMeter(tab, 42, -26, 85, 4)
            tab.bar:EnableMouse(false)
            tab.count = label(tab, MUTED, 132, -21, 49, 11, "RIGHT")
            tab.count:SetHeight(14)
            tab.count:SetJustifyV("MIDDLE")
        end
        p.nav[key] = tab
    end
    Skin.Divider(side, 13, -441, 180)
    paragraph(side, 14, -451, 178, 36, 11, title("how"))
    p.info = button(side, title("sources"), 12, -490, 182, function() end, "standard", 11)
    local function explain(self)
        UI.ShowTooltip(self, title("sources"), {title("policy"), title("mode"), title("scope"), title("professions")})
    end
    p.info:SetScript("OnEnter", explain)
    p.info:SetScript("OnClick", explain)
    p.info:SetScript("OnLeave", UI.HideTooltip)
    p.info:SetScript("OnHide", UI.HideTooltip)

    local body = page(p, 238, -152, 646, 528, true)
    p.body = body
    body.medalPane = true
    local function backToMedal()
        body.page:Hide()
        Panel.Render(p)
    end
    p:SetScript("OnHide", function()
        if body.page then body.page:Hide() end
    end)
    local function card(container, y)
        local b = button(container, "", 12, y, 622, function(self)
            if not self.row or self.row.hidden then return end
            p.selected, p.criteriaPage = self.row.id, 1
            Panel.Render(p)
        end, "action")
        b:SetHeight(78)
        Skin.CardAction(b)
        b.band = Skin.Band(b, "Parchment-Horizontal", .29)
        b.icon, b.iconRim = Skin.FramedIcon(b, 7, -6, 66)
        b.title = label(b, GOLD, 80, -8, 400, 17)
        b.score = label(b, GOLD, 490, -10, 99, 13, "RIGHT")
        b.description = label(b, LIGHT, 80, -27, 509, 12)
        b.description:SetHeight(26)
        b.description:SetJustifyV("MIDDLE")
        b.description:SetWordWrap(true)
        b.bar = Skin.ChronicleMeter(b, 81, -58, 380, 7)
        b.progress = label(b, MUTED, 470, -54, 119, 12, "RIGHT")
        b.arrow = Skin.RightArrow(b, 13)
        return b
    end
    local function layer()
        local f = page(body, 0, 0, 646, 528)
        f.cards = {}
        return f
    end
    local o, list, d = layer(), layer(), layer()
    p.overview, p.list, p.detail = o, list, d
    o.heading = label(o, GOLD, 15, -12, 580, 18)
    o.second = label(o, GOLD, 15, -303, 580, 18)
    o.none = paragraph(o, 18, -361, 598, 80, 14, title("none"))
    list.title = label(list, GOLD, 15, -15, 293, 18)
    list.empty = paragraph(list, 20, -190, 596, 60, 14, title("empty"))
    list.filters = {}
    for i, key in ipairs({"all", "missing", "earned"}) do
        local tab = button(list, title(key), 325 + (i - 1) * 103, -10, 100, function()
            p.filter, p.page = key, 1
            Panel.Render(p)
        end, "tab", 12)
        tab.mark = Skin.Selected(tab)
        tab.mark:SetWidth(81)
        list.filters[key] = tab
    end
    for i = 1, LIST do
        o.cards[i] = card(o, -43 - (i - 1) * 84 - (i > 3 and 42 or 0))
        list.cards[i] = card(list, -51 - (i - 1) * 86)
    end
    d.back = button(d, title("back"), 13, -10, 115, function()
        p.selected = nil
        Panel.Render(p)
    end, "standard", 12)
    d.medal = card(d, -46)
    d.heading = label(d, GOLD, 17, -139, 590, 16)
    d.heading:SetText(title("criteria"))
    d.lines = {}
    for i = 1, DETAILS do
        local line = button(d, "", 13, -167 - (i - 1) * 41, 620, function(self)
            if InCombatLockdown() or not self.step then return end
            local view, item = self.step.view, self.step.item
            local function back() KH.Chronicle.ShowDashboard(frame) end
            if view == "encounter" then
                UI.ShowMedalBoss(body, item, self.step.done < self.step.total, backToMedal)
                Panel.Render(p)
            elseif view == "discovery" then
                UI.ShowMedalSecret(body, item, backToMedal)
                Panel.Render(p)
            elseif view == "rares" then
                UI.OpenRareZone(item, backToMedal, body)
                Panel.Render(p)
            elseif view == "profession" then
                frame.album.selectCategory("professions", item)
            elseif view == "world" or view == "dungeons" then
                UI.OpenChronicleZone(frame, item, self.step.done == self.step.total and "all" or "remaining")
            elseif view == "books" then
                UI.OpenBook(item.book, back, frame)
            elseif view and UI.collections[view] then
                UI.OpenCollectionEntry(UI.collections[view], item, back, frame)
            end
        end, "action")
        line:SetHeight(38)
        Skin.CardAction(line)
        line.band = Skin.Band(line, "Parchment-Horizontal", .43)
        line.icon = Skin.FramedIcon(line, 3, -1, 36)
        line.label = label(line, LIGHT, 44, -3, 438, 13)
        line.value = label(line, MUTED, 492, -3, 100, 12, "RIGHT")
        line.closest = label(line, GOLD, 395, -3, 87, 11, "RIGHT")
        fit(line.closest, title("closest"), 11)
        for _, field in ipairs({line.label, line.value, line.closest}) do
            field:SetHeight(17)
            field:SetJustifyV("MIDDLE")
        end
        line.check = line:CreateTexture(nil, "ARTWORK")
        line.check:SetSize(15, 15)
        Skin.SetIcon(line.check, "done")
        line.bar = Skin.SmallMeter(line, 45, -26, 546, 4)
        line.bar:EnableMouse(false)
        line.arrow = Skin.RightArrow(line, 10)
        d.lines[i] = line
    end
    d.hint = paragraph(d, 18, -426, 603, 52, 12)
    local function move(amount)
        local key = p.selected and "criteriaPage" or "page"
        p[key] = p[key] + amount
        Panel.Render(p)
    end
    p.prev = button(body, "‹", 13, -486, 43, function() move(-1) end, "standard", 18)
    p.next = button(body, "›", 590, -486, 43, function() move(1) end, "standard", 18)
    p.pageText = label(body, MUTED, 63, -492, 520, 12, "CENTER")
    return p
end

function Panel.Open(group)
    if InCombatLockdown() then
        print(KH.displayName .. " · " .. title("combat"))
        return
    end
    KH.settings.chronicleView = "achievements"
    if UI.ChronicleVisible() then KH.Chronicle.ShowDashboard(UI.chronicle)
    else UI.OpenChronicle() end
    local p = UI.chronicle and UI.chronicle.achievements
    if p and group and p.nav[group] then
        p.group, p.page, p.filter, p.selected = group, 1, "all", nil
        Panel.Render(p)
    end
end
