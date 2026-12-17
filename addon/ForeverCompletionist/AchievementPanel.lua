local _, KH = ...
local L, UI, Skin = KH.Locale.Text, KH.UI, KH.Skin
local Panel = {}
KH.AchievementPanel = Panel

local GOLD, LIGHT, MUTED = "GameFontNormal", "GameFontHighlightSmall", "GameFontDisableSmall"
local groups = {"overview", "quest", "world", "instance", "collection", "rare", "rep", "special", "hidden"}
local LIST, DETAILS = 5, 6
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
    card.icon:SetTexture(row.icon)
    card.band:SetShown(row.earned ~= nil)
    card.score:SetText(L("aw.points", row.points))
    card.progress:SetText(badge(row))
    fit(card.title, row.name, 16)
    fit(card.description, row.description, 12)
    if row.earned then
        card.progress:SetTextColor(.53, .88, .53)
    else
        Skin.Label(card.progress, MUTED)
    end
    card.bar:SetShown(not row.hidden and (row.done ~= nil or row.earned ~= nil))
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

local function details(p, row)
    local list = {}
    local d = p.detail
    showCard(d.medal, row, true)
    d.hint:SetText(hint(row))
    for _, step in ipairs(row.details or {}) do list[#list + 1] = step end
    if #list == 0 then
        list[1] = {name = row.description, done = row.done, total = row.total}
    end
    table.sort(list, function(a, b)
        local ac = a.done and a.done == a.total or false
        local bc = b.done and b.done == b.total or false
        if ac ~= bc then return not ac end
        local av = a.done and a.done / a.total or -1
        local bv = b.done and b.done / b.total or -1
        if av ~= bv then return av > bv end
        return a.name < b.name
    end)
    local offset = pager(p, "criteriaPage", #list, DETAILS)
    for i, line in ipairs(d.lines) do
        local item = list[offset + i]
        line.step = item
        line:SetShown(item ~= nil)
        if item then
            line:SetEnabled(item.view ~= nil)
            line.arrow:SetShown(item.view ~= nil)
            local complete = item.done and item.done == item.total
            Skin.SetIcon(line.icon, complete and "done" or "active")
            local name = item.name
            if item.missing and item.missing ~= "" then name = name .. "   ·   " .. item.missing end
            fit(line.label, name, 13)
            local rank = row.category == "rep" and row.details and KH.Reputations.ranks[item.done]
            line.value:SetText(rank or fraction(item.done, item.total))
        end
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

function Panel.Render(p)
    if not p or not p:IsVisible() then return end
    local book = KH.Achievements.Read()
    p.score:SetText(fraction(book.points, book.maximum))
    p.count:SetText(L("aw.counter", book.earned, book.total))
    p.percent:SetText(math.floor(book.earned * 100 / book.total) .. "%")
    Skin.SetMeterProgress(p.bar, book.earned * 100 / book.total)
    for key, tab in pairs(p.nav) do
        local group = book.categories[key]
        tab.active:SetShown(p.group == key)
        tab:SetEnabled(p.group ~= key or p.selected ~= nil)
        if group then tab.count:SetText(fraction(group.done, group.total)) end
    end
    local item = book.byID[p.selected]
    if not item then p.selected = nil end
    p.detail:SetShown(item ~= nil)
    p.overview:SetShown(not item and p.group == "overview")
    p.list:SetShown(not item and p.group ~= "overview")
    if item then details(p, item); return end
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
    Skin.Badge(hero, 8, -6, 62)
    label(hero, MUTED, 80, -12, 222, 12):SetText(title("score"))
    p.score = label(hero, GOLD, 80, -32, 222, 24)
    p.count = label(hero, LIGHT, 300, -13, 377, 15)
    p.percent = label(hero, GOLD, 700, -13, 139, 15, "RIGHT")
    p.bar = Skin.ChronicleMeter(hero, 300, -44, 538, 12)
    local side = page(p, 20, -152, 206, 528, true)
    label(side, GOLD, 14, -14, 177, 17):SetText(title("title"))
    for i, key in ipairs(groups) do
        local tab = button(side, "", 9, -46 - (i - 1) * 43, 188, function()
            p.group, p.page, p.filter, p.selected = key, 1, "all", nil
            Panel.Render(p)
        end, "action")
        tab:SetHeight(38)
        Skin.CardAction(tab)
        tab.active = Skin.Band(tab, "Parchment-Horizontal", .55)
        tab.name = label(tab, LIGHT, 10, -11, 117, 13)
        fit(tab.name, title(key), 13)
        tab.count = label(tab, GOLD, 130, -12, 49, 11, "RIGHT")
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
    local function card(container, y)
        local b = button(container, "", 12, y, 622, function(self)
            if not self.row or self.row.hidden then return end
            p.selected, p.criteriaPage = self.row.id, 1
            Panel.Render(p)
        end, "action")
        b:SetHeight(78)
        Skin.CardAction(b)
        b.band = Skin.Band(b, "Parchment-Horizontal", .29)
        b.icon = Skin.FramedIcon(b, 5, -6, 66)
        b.title = label(b, GOLD, 78, -8, 413, 16)
        b.score = label(b, GOLD, 494, -10, 95, 13, "RIGHT")
        b.description = label(b, LIGHT, 78, -31, 511, 12)
        b.progress = label(b, MUTED, 470, -52, 119, 12, "RIGHT")
        b.bar = Skin.ChronicleMeter(b, 79, -56, 382, 7)
        b.arrow = label(b, GOLD, 599, -27, 16, 17, "CENTER")
        b.arrow:SetText("›")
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
            if view == "profession" then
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
        line.icon = line:CreateTexture(nil, "ARTWORK")
        line.icon:SetSize(17, 17)
        line.icon:SetPoint("TOPLEFT", 10, -10)
        line.label = label(line, LIGHT, 35, -11, 458, 13)
        line.value = label(line, MUTED, 498, -11, 94, 12, "RIGHT")
        line.arrow = label(line, GOLD, 595, -10, 22, 14, "CENTER")
        line.arrow:SetText("›")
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

function Panel.Open()
    if InCombatLockdown() then
        print(KH.displayName .. " · " .. title("combat"))
        return
    end
    KH.settings.chronicleView = "achievements"
    if UI.ChronicleVisible() then KH.Chronicle.ShowDashboard(UI.chronicle)
    else UI.OpenChronicle() end
end
