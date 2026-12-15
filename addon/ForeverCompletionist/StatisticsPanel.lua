local _, KH = ...
local L, UI, Skin, Stats = KH.Locale.Text, KH.UI, KH.Skin, KH.Statistics
local Panel = {}
KH.StatisticsPanel = Panel

local GOLD, LIGHT, MUTED = "GameFontNormal", "GameFontHighlightSmall", "GameFontDisableSmall"
local metrics = {"count", "xp", "money"}
local cards = {
    {"today", "INV_Misc_Note_01"}, {"session", "INV_Misc_PocketWatch_01"},
    {"best", "Achievement_Quests_Completed_08"}, {"all", "INV_Misc_Book_07"},
}

local function heading(kind)
    return L("stats." .. kind)
end

local function dayName(key)
    local year, month, day = key:match("^(%d%d%d%d)%-(%d%d)%-(%d%d)$")
    if day and KH.Locale.Current() == "plPL" then return day .. "." .. month .. "." .. year end
    return key
end

local function range(d)
    return dayName(d.week[1].day) .. "  –  " .. dayName(d.week[7].day)
end

local function number(n)
    if n < 1000 then return tostring(n) end
    return number(math.floor(n / 1000)) .. " " .. ("%03d"):format(n % 1000)
end

local function amount(b, name)
    if name == "count" then return tostring(b.count) end
    local known = b[name .. "Known"]
    if known == 0 then return "—" end
    local n = b[name]
    local value = number(n)
    if name == "money" then
        value = GetMoneyString and GetMoneyString(n)
        if not value or value == "" then
            value = L("reward.coins", math.floor(n / 10000), math.floor(n / 100) % 100, n % 100)
        end
    end
    return value .. (known < b.count and "+" or "")
end

local function selectBucket(p, key)
    p.selection = key
    Panel.Render(p)
end

local function hint(row, title, note)
    row:SetScript("OnEnter", function(self) UI.ShowTooltip(self, title or self.caption:GetText(), {note}) end)
    row:SetScript("OnLeave", UI.HideTooltip)
    row:SetScript("OnHide", UI.HideTooltip)
end

local function drawSummary(p, summary)
    local valid = summary and summary.loaded and (summary.unknown or 0) == 0 and summary.done
        and summary.total and summary.total > 0
    local counts = {world = {0, 0}, dungeons = {0, 0}}
    if valid then
        for _, z in ipairs(summary.zones or {}) do
            local c = counts[z.category]
            if c and z.total and z.total > 0 then
                if z.loaded == false or (z.unknown or 0) > 0 or not z.done then valid = false; break end
                c[2] = c[2] + 1
                if z.done == z.total then c[1] = c[1] + 1 end
            end
        end
    end
    for _, key in ipairs({"quests", "world", "dungeons"}) do
        local row, c = p.summary[key], counts[key]
        local done, total
        if valid then
            if c then done, total = c[1], c[2] else done, total = summary.done, summary.total end
        end
        local value = total and total > 0 and done / total
        row.value:SetText(value and L("chronicle.fraction", done, total) .. "   ·   " .. math.floor(100 * value) .. "%" or "—")
        row.bar:SetValue(value or 0)
        Skin.Progress(row.bar, value == 1)
    end
end

local function renderHistory(p, d)
    p.period:SetText(range(d))
    p.prev:SetEnabled(d.page < d.pages)
    p.next:SetEnabled(d.page > 1)
    for k, tab in pairs(p.tabs) do
        tab.line:SetShown(p.metric == k)
        tab:SetEnabled(p.metric ~= k)
    end
    local peak = 1
    for _, day in ipairs(d.week) do peak = math.max(peak, day.data[p.metric]) end
    for i, day in ipairs(d.week) do
        local r = p.rows[i]
        r.key = day.day == d.date and "today" or day.day
        local chosen = p.selection == r.key or p.selection == "best" and day.day == d.record
        r.active:SetShown(chosen)
        r:SetEnabled(day.tracked)
        r.title:SetText(day.day == d.date and heading("today") or dayName(day.day))
        Skin.Label(r.title, (chosen or day.day == d.date) and GOLD or day.tracked and LIGHT or MUTED)
        r.value:SetText(day.tracked and amount(day.data, p.metric) or "—")
        r.bar:SetValue(day.data[p.metric] / peak)
        r.bar:SetShown(day.tracked)
        Skin.Progress(r.bar, false)
    end
    p.week.active:SetShown(p.selection == "sum")
    p.week.value:SetText(amount(d.sum, p.metric))
    p.week.title:SetText(L("stats.weekTotal") .. "   ·   " .. L("stats.active") .. "  " .. d.active .. "/" .. d.tracked)
    for _, key in ipairs({"streak", "longest"}) do
        p[key]:SetText(L(d[key] == 1 and "stats.day" or "stats.days", d[key]))
    end
end

local function totalTitle(d)
    if (d.all.historical or 0) > 0 then return L("stats.since", dayName(d.first)) end
    return heading("all")
end

local function selectedPeriod(p, d)
    local key = p.selection
    if key == "sum" then return d.sum, d.page == 1 and heading("week") or range(d) end
    if key == "best" and d.record then return d.best, heading("best") .. "  ·  " .. dayName(d.record) end
    if key == "all" then return d.all, totalTitle(d) end
    if d[key] then return d[key], heading(key) end
    for _, day in ipairs(d.week) do
        if key == day.day then return day.data, dayName(key) end
    end
    p.selection = "today"
    return d.today, heading("today")
end

local function importCounts(total, rested)
    return "Questie " .. number(total - rested) .. "  ·  RestedXP " .. number(rested)
end

local function drawDetail(p, d)
    local b, name = selectedPeriod(p, d)
    p.heading:SetText(name)
    for _, k in ipairs(metrics) do p.values[k]:SetText(amount(b, k)) end
    local partial = b.xpKnown < b.count or b.moneyKnown < b.count
    local note = L(partial and "stats.partial" or "stats.note")
    if (b.historical or 0) > 0 then
        local sources = heading("source") .. "  " .. number(b.historical)
        if (b.restedOnly or 0) > 0 then
            sources = importCounts(b.historical, b.restedOnly)
            if (b.traced or 0) > 0 then
                sources = sources .. "  ·  " .. heading("money") .. " (QuestieTrace) " .. number(b.traced)
            end
        elseif (b.traced or 0) > 0 then
            sources = "Questie " .. number(b.historical)
            if b.rested > 0 then sources = sources .. "  ·  XP (RestedXP) " .. number(b.rested) end
            sources = sources .. "  ·  " .. heading("money") .. " (QuestieTrace) " .. number(b.traced)
        elseif b.rested > 0 then
            sources = sources .. "   ·   " .. L("stats.restedSource", number(b.rested))
        end
        note = sources .. "\n" .. note
    end
    p.note:SetText(note)
    p.listHeading:SetText(heading((b.restedOnly or 0) > 0 and "recorded" or "recent"))
    p.empty:SetShown(#b.recent == 0)
    p.empty:SetText(L(b.count > 0 and "stats.noHistory" or "stats.empty"))
    for i, r in ipairs(p.recent) do
        local entry = b.recent[i]
        r:SetShown(entry ~= nil)
        r.questID = entry and entry.id
        if entry then
            local title = KH.Adapter.QuestTitle(entry.id)
            r.title:SetText(title or ("#" .. entry.id))
            local detail = entry.restedOnly and "RestedXP" or (entry.clock .. (entry.historical and "   ·   Questie" or ""))
            r.meta:SetText(dayName(entry.day) .. "   ·   " .. detail)
            r.link:SetShown(title ~= nil)
            r:SetEnabled(title ~= nil)
        end
    end
end

function Panel.Render(p)
    if not p or not p:IsVisible() then return end
    local d = Stats.Read(p.index)
    p.index, p.today = d.page, d.date
    p.imported = d.all.historical or 0
    p.restedOnly = d.all.restedOnly or 0
    drawDetail(p, d)
    p.cards.all.caption:SetText(totalTitle(d))
    for _, s in ipairs(cards) do
        local k = s[1]
        local tile = p.cards[k]
        tile.value:SetText(number(d[k].count))
        tile.line:SetShown(p.selection == k)
        tile.band:SetVertexColor(p.selection == k and .53 or .21, p.selection == k and .47 or .21, .19)
    end
    renderHistory(p, d)
    drawSummary(p, p.host.album.summary)
end

function Panel.Create(frame, text, button)
    local p = CreateFrame("Frame", nil, frame.content)
    p:SetAllPoints()
    p.host, p.index, p.selection, p.metric = frame, 1, "today", "count"
    p.cards, p.tabs, p.rows, p.values, p.recent, p.summary = {}, {}, {}, {}, {}, {}
    local function page(x, y, width, height)
        local f = CreateFrame("Frame", nil, p)
        f:SetPoint("TOPLEFT", x, y)
        f:SetSize(width, height)
        Skin.Page(f)
        return f
    end
    local function label(parent, font, x, y, w, size, align)
        local field = text(parent, font, x, y, w, size)
        if align then field:SetJustifyH(align) end
        return field
    end
    for i, spec in ipairs(cards) do
        local key = spec[1]
        local tile = button(p, "", 20 + (i - 1) * 218, -64, 210, function()
            if key == "today" then p.index = 1 end
            selectBucket(p, key)
        end, "action")
        tile:SetHeight(76)
        Skin.Page(tile)
        tile.band = Skin.Band(tile, "Parchment-Horizontal", .24)
        tile.line = Skin.Selected(tile)
        tile.line:SetWidth(204)
        local icon = Skin.FramedIcon(tile, 7, -9, 56)
        icon:SetTexture("Interface\\Icons\\" .. spec[2])
        icon:SetTexCoord(.07, .93, .07, .93)
        tile.caption = label(tile, LIGHT, 71, -12, 132, 13)
        tile.caption:SetText(heading(key == "today" and "todayCount" or key))
        tile.value = label(tile, GOLD, 71, -32, 132, 25)
        hint(tile, key == "today" and heading("today") or nil, heading(key .. "Hint"))
        p.cards[key] = tile
    end

    local left, right = page(20, -152, 468, 420), page(500, -152, 384, 420)
    p.historyTitle = label(left, GOLD, 15, -16, 164, 17)
    p.historyTitle:SetText(heading("history"))
    p.historyTitle:SetWidth(math.min(164, math.ceil(p.historyTitle:GetUnboundedStringWidth()) + 2))
    local info = CreateFrame("Frame", nil, left)
    p.historyInfo = info
    info:SetSize(24, 24)
    info:SetPoint("LEFT", p.historyTitle, "RIGHT", 4, 0)
    info:EnableMouse(true)
    info.icon = info:CreateTexture(nil, "ARTWORK")
    info.icon:SetPoint("CENTER")
    info.icon:SetSize(21, 21)
    Skin.SetIcon(info.icon, "info", true)
    info:SetScript("OnEnter", function(self)
        UI.ShowTooltip(self, heading("historyTitle"), {
            heading("historyImport"), heading("historyLocal"),
            L("stats.historyCount", number(p.imported or 0)),
            importCounts(p.imported or 0, p.restedOnly or 0),
        })
    end)
    info:SetScript("OnLeave", UI.HideTooltip)
    info:SetScript("OnHide", UI.HideTooltip)
    local function move(n)
        p.index = p.index + n
        selectBucket(p, "sum")
    end
    p.prev = button(left, "‹", 218, -12, 27, function() move(1) end, "standard", 17)
    p.next = button(left, "›", 425, -12, 27, function() move(-1) end, "standard", 17)
    p.period = label(left, MUTED, 246, -19, 178, 11, "CENTER")
    for i, metric in ipairs(metrics) do
        local t = button(left, heading(metric), 14 + (i - 1) * 147, -48, 144, function()
            p.metric = metric
            Panel.Render(p)
        end, "tab", 14)
        t.line = Skin.Selected(t)
        t.line:SetWidth(116)
        p.tabs[metric] = t
    end
    for i = 1, 7 do
        local r = button(left, "", 12, -84 - (i - 1) * 33, 444, function(self)
            selectBucket(p, self.key)
        end, "action")
        r:SetHeight(31)
        Skin.CardAction(r)
        r.active = Skin.Band(r, "Parchment-Horizontal", .7, nil, .47)
        r.title = label(r, LIGHT, 7, -8, 92, 12)
        r.bar = Skin.SmallMeter(r, 102, -12, 203, 7)
        r.value = label(r, GOLD, 309, -8, 127, 12, "RIGHT")
        p.rows[i] = r
    end
    p.week = button(left, "", 12, -319, 444, function() selectBucket(p, "sum") end, "standard")
    p.week:SetHeight(31)
    p.week.active = Skin.Band(p.week, "Parchment-Horizontal", .6, nil, .35)
    p.week.title = label(p.week, GOLD, 8, -8, 282, 13)
    p.week.value = label(p.week, LIGHT, 293, -8, 143, 13, "RIGHT")
    Skin.Divider(left, 15, -362, 438)
    for i, key in ipairs({"streak", "longest"}) do
        local x = 20 + (i - 1) * 224
        local strip = CreateFrame("Frame", nil, left)
        strip:SetPoint("TOPLEFT", x, -370)
        strip:SetSize(208, 38)
        strip:EnableMouse(true)
        label(strip, MUTED, 0, -11, 126, 12):SetText(heading(key))
        p[key] = label(strip, GOLD, 126, -9, 79, 15, "RIGHT")
        hint(strip, heading(key), heading("streakHint"))
    end

    p.heading = label(right, GOLD, 17, -15, 350, 18)
    for i, spec in ipairs({{"count", 17, 74}, {"xp", 96, 119}, {"money", 222, 146}}) do
        local key, x, w = unpack(spec)
        label(right, MUTED, x, -50, w, 12):SetText(heading(key))
        p.values[key] = label(right, LIGHT, x, -71, w, i == 3 and 14 or 17)
    end
    Skin.Divider(right, 16, -106, 352)
    p.listHeading = label(right, GOLD, 17, -119, 342, 15)
    for i = 1, Stats.recentLimit do
        local r = button(right, "", 13, -145 - (i - 1) * 45, 358, function(self)
            if not self.questID or InCombatLockdown() or not KH.Adapter.Ready() then return end
            local q = KH.Adapter.CardQuest(self.questID)
            if q then
                UI.QuestDetails(q, function() KH.Chronicle.ShowDashboard(frame) end, heading("tab"), frame, heading("tab"))
            end
        end, "action")
        r:SetHeight(43)
        Skin.CardAction(r)
        r.title = label(r, LIGHT, 8, -5, 319, 13)
        r.meta = label(r, MUTED, 8, -23, 319, 11)
        r.link = label(r, GOLD, 334, -12, 19, 15, "CENTER")
        r.link:SetText("›")
        r:SetScript("OnEnter", function(self)
            UI.ShowTooltip(self, self.title:GetText(), {self.meta:GetText() .. "   ·   #" .. self.questID})
        end)
        r:SetScript("OnLeave", UI.HideTooltip)
        r:SetScript("OnHide", UI.HideTooltip)
        p.recent[i] = r
    end
    p.empty = label(right, MUTED, 27, -202, 330, 14, "CENTER")
    p.empty:SetWordWrap(true)
    p.note = label(right, MUTED, 17, -378, 350, 11)
    p.note:SetHeight(34)
    p.note:SetJustifyV("TOP")
    p.note:SetWordWrap(true)

    local footer = page(20, -584, 864, 76)
    Skin.Band(footer, "Parchment-Horizontal", .22)
    Skin.Badge(footer, 7, -7, 57)
    for _, spec in ipairs({{"quests","chronicle.progress",73,297},
        {"world","characters.zones",397,208}, {"dungeons","characters.dungeons",633,208}}) do
        local key, title, x, w = unpack(spec)
        label(footer, GOLD, x, -9, w, 13):SetText(L(title))
        p.summary[key] = {value = label(footer, LIGHT, x, -30, w, 13),
            bar = Skin.SmallMeter(footer, x, -54, w, 7)}
    end

    local elapsed = 0
    p:SetScript("OnUpdate", function(self, dt)
        elapsed = elapsed + dt
        if elapsed < 15 then return end
        elapsed = 0
        if self.today ~= date("%Y-%m-%d"):sub(1, 10) then Panel.Render(self) end
    end)
    return p
end

function Panel.Open()
    if InCombatLockdown() then
        print(KH.displayName .. " · " .. L("stats.combat"))
        return
    end
    KH.settings.chronicleView = "statistics"
    if UI.ChronicleVisible() then KH.Chronicle.ShowDashboard(UI.chronicle)
    else UI.OpenChronicle() end
end
