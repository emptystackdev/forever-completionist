local _, KH = ...
local L, UI, Skin = KH.Locale.Text, KH.UI, KH.Skin
local Storage, Panels = KH.AltStorage, KH.AltPanels
local Characters = {}
KH.Characters = Characters

-- Copy small, confirmed counters only. A selected alt is never the target of writes.
local current
local personal = {
    {"exploration", "explore.title"}, {"rares", "rares.tab"}, {"books", "books.title"},
    {"recipes", "recipes.cooking"}, {"keys", "keys.tab"}, {"flights", "flights.tab"},
}
local tracked = {}
for _, spec in ipairs(personal) do tracked[spec[1]] = true end

local function valid(count)
    return type(count) == "table" and type(count.total) == "number" and count.total > 0
        and type(count.done) == "number" and count.done >= 0 and count.done <= count.total
end

function Characters.Identify()
    if InCombatLockdown() then return end
    local guid = UnitGUID and UnitGUID("player")
    if (issecretvalue and issecretvalue(guid)) or type(guid) ~= "string" or not guid:match("^Player%-") then return end
    local name = UI.PlayerName()
    if name == "" or name == UNKNOWNOBJECT then return end
    local prefs = KronikaAzerothPreferences
    if type(prefs.characters) ~= "table" then prefs.characters = {} end
    local entry = prefs.characters[guid]
    if type(entry) ~= "table" then entry = {}; prefs.characters[guid] = entry end
    local level = UnitLevel and UnitLevel("player")
    if level and level > 0 then entry.level = level end
    entry.name = name
    if UnitClass then entry.class, entry.classID = UnitClass("player") end
    if UnitRace then entry.race = UnitRace("player") end
    entry.realm = GetRealmName and GetRealmName() or entry.realm
    entry.faction = UnitFactionGroup and UnitFactionGroup("player") or entry.faction
    local zone = GetRealZoneText and GetRealZoneText()
    if zone and zone ~= "" then entry.zone = zone end
    if type(entry.collections) ~= "table" then entry.collections = {} end
    local firstRead = current ~= entry
    current = entry
    if firstRead then Storage.Bind(entry, guid) end
    return firstRead
end

function Characters.Tracks(view)
    return current and tracked[view]
end

function Characters.Collection(view, done, total)
    if not Characters.Tracks(view) or not done or not total or total <= 0 or done < 0 or done > total then return end
    local old = current.collections[view]
    if not valid(old) or old.done ~= done or old.total ~= total then
        current.collections[view] = {done = done, total = total}
    end
end

local function closestFirst(a, b)
    local left, right = a.done * b.total, b.done * a.total
    if left ~= right then return left > right end
    if a.total ~= b.total then return a.total < b.total end
    return a.name < b.name
end

function Characters.Quests(summary)
    if not current or not summary or not summary.loaded or (summary.unknown or 0) > 0 or not valid(summary) then return end
    local data = {done = summary.done, total = summary.total, ultra = summary.ultraCompletionist == true,
        world = {done = 0, total = 0}, dungeons = {done = 0, total = 0}, near = {},
        updated = time and time()}
    for _, zone in ipairs(summary.zones or {}) do
        if zone.category == "world" or zone.category == "dungeons" then
            if zone.loaded == false or (zone.unknown or 0) > 0 then return end
            if valid(zone) then
                local group = data[zone.category]
                group.total = group.total + 1
                if zone.done == zone.total then
                    group.done = group.done + 1
                elseif zone.category == "world" and zone.done > 0 and zone.zoneName then
                    data.near[#data.near + 1] = {name = zone.zoneName, done = zone.done, total = zone.total}
                end
            end
        end
    end
    table.sort(data.near, closestFirst)
    data.near = {data.near[1], data.near[2]}
    current.quests = data
end

local function percent(q)
    if valid(q) then return q.done * 100 / q.total end
end

local function list(byProgress, byGold)
    local rows, names = {}, {}
    local saved = KronikaAzerothPreferences.characters
    if type(saved) == "table" then
        for id, entry in pairs(saved) do
            if type(id) == "string" and type(entry) == "table" and type(entry.name) == "string" then
                names[entry.name] = (names[entry.name] or 0) + 1
                rows[#rows + 1] = {id = id, data = entry}
            end
        end
    end
    for _, row in ipairs(rows) do row.duplicate = names[row.data.name] > 1 end
    table.sort(rows, function(a, b)
        local x, y = a.data, b.data
        if byGold then
            local xm, ym = Storage.Balance(x) or -1, Storage.Balance(y) or -1
            if xm ~= ym then return xm > ym end
        end
        if x == current or y == current then return x == current and y ~= current end
        if byProgress then
            local xp, yp = percent(x.quests) or -1, percent(y.quests) or -1
            if xp ~= yp then return xp > yp end
        end
        local xl, yl = tonumber(x.level) or 0, tonumber(y.level) or 0
        if xl ~= yl then return xl > yl end
        if x.name ~= y.name then return x.name < y.name end
        return a.id < b.id
    end)
    return rows
end

local function classIcon(icon, entry)
    local class = entry.classID
    icon:SetTexture("Interface\\Icons\\" .. (class and ("ClassIcon_" .. class) or "INV_Misc_QuestionMark"))
    icon:SetTexCoord(.07, .93, .07, .93)
end

local PAGE_SIZE, LEFT = 10, 306
local RIGHT = 864 - LEFT - 12
local function number(value)
    return valid(value) and L("chronicle.fraction", value.done, value.total) or "—"
end

local function meter(row, value)
    local p = percent(value)
    row.count:SetText(number(value))
    row.bar:SetShown(p ~= nil)
    if p then
        row.bar:SetValue(p / 100)
        Skin.Progress(row.bar, p == 100)
    end
end

local function drawDetails(p, entry)
    local q = valid(entry.quests) and entry.quests or nil
    classIcon(p.icon, entry)
    p.name:SetText(entry.name)
    local meta = {}
    if entry.level then meta[#meta + 1] = L("chronicle.level", entry.level) end
    meta[#meta + 1] = entry.race
    meta[#meta + 1] = entry.class
    if entry.faction == "Horde" or entry.faction == "Alliance" then
        meta[#meta + 1] = L("characters." .. entry.faction)
    end
    p.meta:SetText(table.concat(meta, "  ·  "))
    p.place:SetText(entry.zone or "—")
    p.realm:SetText(entry.realm or "")
    local pct = percent(q)
    p.percent:SetText(pct and math.floor(pct) .. "%" or "—")
    p.count:SetText(q and number(q) or L("characters.noData"))
    p.mode:SetText(q and L(q.ultra and "characters.ultra" or "characters.standard") or "")
    local milestone = Skin.NextMilestone(pct)
    Skin.SetMeterProgress(p.bar, pct, milestone)
    p.goal:SetText(milestone and L("chronicle.milestone", milestone, math.ceil(q.total * milestone / 100) - q.done)
        or pct == 100 and L("chronicle.complete") or "")
    for key, row in pairs(p.groups) do meter(row, q and q[key]) end
    local near = q and type(q.near) == "table" and q.near or {}
    for i, row in ipairs(p.near) do
        local z = near[i]
        row:SetShown(valid(z))
        if valid(z) then
            row.name:SetText(z.name)
            row.count:SetText(L("album.remaining", z.total - z.done))
            row.percent:SetText(math.floor(percent(z)) .. "%")
        end
    end
    p.empty:SetShown(not valid(near[1]))
    p.empty:SetText(q and L("characters.noZones") or L("characters.noData"))
    local counts = type(entry.collections) == "table" and entry.collections or {}
    p.counters.flights.icon:SetTexture(Skin.CollectionIcon("flights", entry))
    for key, row in pairs(p.counters) do meter(row, counts[key]) end
    p.updated:SetText(q and type(q.updated) == "number" and date
        and L("characters.updated", date("%Y-%m-%d  %H:%M", q.updated)) or "")
end

function Characters.Render(p)
    if not p or not p:IsVisible() then return end
    local entries = list(p.byProgress, p.byGold)
    local index = 1
    for i, v in ipairs(entries) do
        if v.id == p.selected then index = i; break end
    end
    if p.jump then
        index = math.max(1, math.min(#entries, (math.floor((index - 1) / PAGE_SIZE) + p.jump) * PAGE_SIZE + 1))
        p.jump = nil
    end
    local page = math.ceil(index / PAGE_SIZE)
    local pages = math.max(1, math.ceil(#entries / PAGE_SIZE))
    p.heading:SetText(L("characters.count", #entries))
    local sort = p.byGold and p.gold or p.byProgress and p.progress or p.level
    for _, b in ipairs({p.level, p.progress, p.gold}) do
        b:SetEnabled(b ~= sort)
        b.selected:SetShown(b == sort)
    end
    p.prev:SetEnabled(page > 1)
    p.next:SetEnabled(page < pages)
    p.pages:SetText(L("books.page", page, pages))
    local chosen = entries[index]
    p.selected = chosen and chosen.id
    for i, row in ipairs(p.rows) do
        local item = entries[(page - 1) * PAGE_SIZE + i]
        row:SetShown(item ~= nil)
        row.id = item and item.id
        if item then
            local entry = item.data
            classIcon(row.icon, entry)
            row.selected:SetShown(row.id == p.selected)
            row.name:SetText(entry.name)
            local level = entry.level and L("chronicle.level", entry.level) or "—"
            local realm = item.duplicate and entry.realm
            row.meta:SetText(level .. "  ·  " .. (realm or (entry == current and L("characters.you")) or entry.zone or "—"))
            local pct = percent(entry.quests)
            local comparison = (p.view == "progress" and not p.byGold) or p.byProgress == true
            row.amount:SetText(Panels.Money(Storage.Balance(entry)))
            row.amount:SetShown(not comparison)
            local space = math.min(132, math.max(60, math.ceil(row.amount:GetUnboundedStringWidth()) + 4))
            row.amount:ClearAllPoints()
            row.amount:SetPoint("TOPLEFT", 284 - space, -13)
            row.amount:SetWidth(space)
            row.name:SetWidth(comparison and 185 or 234 - space)
            row.meta:SetWidth(comparison and 185 or 234 - space)
            row.percent:SetShown(comparison)
            row.percent:SetText(pct and math.floor(pct) .. "%" or "—")
            row.bar:SetShown(comparison and pct ~= nil)
            if pct then row.bar:SetValue(pct / 100); Skin.Progress(row.bar, pct == 100) end
        end
    end
    p.summary:SetShown(chosen ~= nil)
    Panels.Render(p, entries, chosen, index)
    p.waiting:SetShown(not chosen)
    if chosen then drawDetails(p, chosen.data) end
end

function Characters.Create(frame, text, button, edit)
    local p = CreateFrame("Frame", nil, frame.content)
    p:SetAllPoints()
    local function right(parent, font, x, y, width, size)
        local label = text(parent, font, x, y, width, size)
        label:SetJustifyH("RIGHT")
        return label
    end
    local gold, light, muted = "GameFontNormal", "GameFontHighlightSmall", "GameFontDisableSmall"
    local header = CreateFrame("Frame", nil, p)
    p.summary = header
    header:SetPoint("TOPLEFT", 20, -64)
    header:SetSize(864, 76)
    Skin.Page(header)
    Skin.Band(header, "Parchment-Horizontal", .24)
    p.icon = Skin.FramedIcon(header, 8, -4, 68)
    p.name = text(header, gold, 84, -7, 371, 18)
    p.meta = text(header, light, 84, -31, 371, 12)
    p.place = text(header, gold, 84, -51, 192, 13)
    p.realm = text(header, muted, 282, -52, 173, 12)
    local left, panel = KH.AchievementAlbum.CreatePanels(p, LEFT)
    p.details = panel
    p.waiting = text(p, muted, 20, -91, 864, 14)
    p.waiting:SetJustifyH("CENTER")
    p.waiting:SetText(L("characters.waiting"))
    p.heading = text(left, gold, 10, -13, 118, 14)
    local function sorter(title, x, width, mode)
        local b = button(left, L(title), x, -7, width, function()
            p.byProgress, p.byGold = mode == "progress", mode == "gold"
            Characters.Render(p)
        end, "tab", 12)
        b.selected = Skin.Selected(b)
        b.selected:SetWidth(width - 14)
        return b
    end
    p.level = sorter("characters.level", 128, 57, "level")
    p.progress = sorter("characters.quests", 186, 63, "progress")
    p.gold = sorter("characters.gold", 250, 50, "gold")
    p.rows = {}
    for i = 1, PAGE_SIZE do
        local row = button(left, "", 8, -43 - (i - 1) * 42, LEFT - 16, function(self)
            p.selected = self.id
            Characters.Render(p)
        end, "action")
        row:SetHeight(40)
        Skin.CardAction(row)
        row.selected = Skin.Band(row, "Parchment-Horizontal", .75, nil, .42)
        row.icon = Skin.FramedIcon(row, 2, -1, 38)
        row.name = text(row, light, 45, -4, 185, 13)
        row.meta = text(row, muted, 45, -22, 185, 11)
        row.amount = right(row, gold, 184, -13, 100, 11)
        row.percent = right(row, gold, 233, -4, 49, 13)
        row.bar = Skin.SmallMeter(row, 235, -26, 46, 4)
        p.rows[i] = row
    end
    local function page(step)
        p.jump = step
        Characters.Render(p)
    end
    p.prev = button(left, "‹", 9, -471, 42, function() page(-1) end, "standard", 17)
    p.next = button(left, "›", LEFT - 51, -471, 42, function() page(1) end, "standard", 17)
    p.pages = text(left, muted, 54, -478, LEFT - 108, 12)
    p.pages:SetJustifyH("CENTER")

    local w = RIGHT - 32
    p.percent = text(panel, gold, 14, -15, 87, 25)
    p.percent:SetJustifyH("CENTER")
    p.mode = text(panel, gold, 109, -14, 211, 15)
    p.count = right(panel, light, 320, -16, RIGHT - 336, 13)
    p.bar = Skin.ChronicleMeter(panel, 110, -43, RIGHT - 129, 10)
    p.goal = text(panel, muted, 109, -62, RIGHT - 126, 12)
    p.groups = {}
    local function group(key, title, x)
        local width = (w - 20) / 2
        text(panel, light, x, -93, width - 63, 13):SetText(L(title))
        p.groups[key] = {count = right(panel, gold, x + width - 63, -93, 63, 13),
            bar = Skin.SmallMeter(panel, x + 1, -115, width - 2, 6)}
    end
    group("world", "characters.zones", 16)
    group("dungeons", "characters.dungeons", 16 + (w + 20) / 2)
    Skin.Divider(panel, 16, -138, w)
    text(panel, gold, 16, -150, w, 16):SetText(L("characters.near"))
    p.near = {}
    for i = 1, 2 do
        local row = CreateFrame("Frame", nil, panel)
        row:SetPoint("TOPLEFT", 16, -179 - (i - 1) * 33)
        row:SetSize(w, 31)
        Skin.CardAction(row)
        row.name = text(row, light, 10, -7, w - 209, 14)
        row.count = right(row, muted, w - 198, -9, 124, 12)
        row.percent = right(row, gold, w - 67, -7, 57, 14)
        p.near[i] = row
    end
    p.empty = text(panel, muted, 16, -194, w, 13)
    Skin.Divider(panel, 16, -256, w)
    text(panel, gold, 16, -268, w, 16):SetText(L("characters.collections"))
    p.counters = {}
    for i, spec in ipairs(personal) do
        local y = -292 - (i - 1) * 27
        local icon = Skin.FramedIcon(panel, 16, y, 26)
        icon:SetTexture(Skin.CollectionIcon(spec[1]))
        icon:SetTexCoord(.07, .93, .07, .93)
        text(panel, light, 52, y - 6, 132, 13):SetText(L(spec[2]))
        p.counters[spec[1]] = {icon = icon, count = right(panel, light, RIGHT - 105, y - 6, 89, 13),
            bar = Skin.SmallMeter(panel, 191, y - 10, RIGHT - 302, 7)}
    end
    Skin.Divider(panel, 16, -463, w)
    p.updated = text(panel, muted, 16, -477, w, 12)
    local hint = text(p, muted, 20, -671, 864, 12)
    p.hint = hint
    Panels.Create(p, text, button, edit, classIcon)
    hint:SetJustifyH("CENTER")
    return p
end

local function drawQuick()
    local q = UI.quickAlts
    if not q or not q:IsVisible() then return end
    local rows = list(false, true)
    local total, known = Storage.Total(rows)
    q.amount:SetText(Panels.Money(total))
    q.coverage:SetText(L("characters.coverage", known, #rows))
    local pages = math.max(1, math.ceil(#rows / PAGE_SIZE))
    q.page = math.min(q.page, pages)
    local offset = (q.page - 1) * PAGE_SIZE
    for i, row in ipairs(q.rows) do
        local alt = rows[i + offset]
        row.id = alt and alt.id
        row:SetShown(alt ~= nil)
        if alt then
            local data = alt.data
            classIcon(row.icon, data)
            row.name:SetText(data.name)
            row.meta:SetText((data.level and L("chronicle.level", data.level) or "—") .. "  ·  " .. (data.realm or "—"))
            row.amount:SetText(Panels.Money(Storage.Balance(data)))
            row.highlight:SetShown(data == current)
        end
    end
    q.prev:SetEnabled(q.page > 1)
    q.next:SetEnabled(q.page < pages)
    q.pages:SetText(L("books.page", q.page, pages))
    q.pager:SetShown(pages > 1)
    q:SetHeight(88 + math.max(2, math.min(PAGE_SIZE, #rows - offset)) * 44 + (pages > 1 and 36 or 0))
    UI.frame:SetHeight(q:GetHeight() + 156)
end

function Characters.CloseQuick()
    local q = UI.quickAlts
    if not q or not q:IsShown() then return end
    q:Hide()
    q.body:Show()
    UI.Layout()
end

function Characters.CreateQuick(f, body, label, button)
    local q = CreateFrame("Frame", nil, f)
    UI.quickAlts = q
    q.body, q.rows, q.page = body, {}, 1
    q:SetPoint("TOPLEFT", 36, -136)
    q:SetSize(388, 176)
    q:Hide()
    local function caption(parent, font, x, y, w, size)
        local t = label(parent, font, x, y, w)
        t:SetFont(Skin.FontPath(), size, "")
        t:SetWordWrap(false)
        return t
    end
    UI.altsButton = button(f, L("characters.tab") .. "  ›", 249, -38, 100, function()
        if q:IsShown() then Characters.CloseQuick(); return end
        UI.globalSearch:ClearFocus()
        UI.collectionMenu:Hide()
        UI.HideTooltip()
        body:Hide()
        q:Show()
        drawQuick()
    end, "standard", 12)
    UI.altsButton:SetHeight(21)
    local header = CreateFrame("Frame", nil, q)
    header:SetSize(388, 74)
    header:SetPoint("TOPLEFT")
    Skin.Page(header)
    Skin.Band(header, "Parchment-Horizontal", .32)
    caption(header, "GameFontNormal", 11, -9, 250, 13):SetText(L("characters.total"))
    q.amount = caption(header, "GameFontHighlight", 11, -34, 220, 19)
    q.coverage = caption(header, "GameFontDisableSmall", 232, -41, 143, 12)
    q.coverage:SetJustifyH("RIGHT")
    button(header, L("panel.back"), 280, -6, 96, Characters.CloseQuick)
    for i = 1, PAGE_SIZE do
        local row = button(q, "", 0, -82 - (i - 1) * 44, 388, function(self)
            if self.id then Characters.Open(self.id, "overview") end
        end, "action")
        q.rows[i] = row
        row:SetHeight(42)
        Skin.CardAction(row)
        row.highlight = Skin.Band(row, "Parchment-Horizontal", .64, nil, .36)
        row.icon = Skin.FramedIcon(row, 4, -2, 38)
        row.name = caption(row, "GameFontHighlightSmall", 50, -5, 177, 14)
        row.meta = caption(row, "GameFontDisableSmall", 50, -24, 177, 11)
        row.amount = caption(row, "GameFontNormal", 230, -13, 130, 13)
        row.amount:SetJustifyH("RIGHT")
        caption(row, "GameFontNormal", 370, -10, 15, 17):SetText("›")
    end
    q.pager = CreateFrame("Frame", nil, q)
    q.pager:SetPoint("BOTTOMLEFT")
    q.pager:SetSize(388, 30)
    q.prev = button(q.pager, "‹", 0, 0, 44, function() q.page = q.page - 1; drawQuick() end, "standard", 17)
    q.next = button(q.pager, "›", 344, 0, 44, function() q.page = q.page + 1; drawQuick() end, "standard", 17)
    q.pages = caption(q.pager, "GameFontDisableSmall", 48, -7, 292, 12)
    q.pages:SetJustifyH("CENTER")
end

function Characters.RefreshStorage()
    drawQuick()
    if UI.chronicle then Characters.Render(UI.chronicle.roster) end
end

function Characters.Open(id, view)
    if InCombatLockdown() then
        print(KH.displayName .. " · " .. L("characters.combat"))
        return
    end
    Characters.CloseQuick()
    KH.settings.chronicleView = "characters"
    if UI.ChronicleVisible() then KH.Chronicle.ShowDashboard(UI.chronicle)
    else UI.OpenChronicle() end
    local p = UI.chronicle and UI.chronicle.roster
    if p and (id or view) then
        p.selected, p.view = id or p.selected, view or p.view
        Characters.Render(p)
    end
end
