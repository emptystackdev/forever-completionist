local _, KH = ...
local L, Storage, Skin = KH.Locale.Text, KH.AltStorage, KH.Skin
local Panels = {}
KH.AltPanels = Panels

local gold, light, muted = "GameFontNormal", "GameFontHighlightSmall", "GameFontDisableSmall"
local width, perPage = 514, 8
local function stamp(value)
    if type(value) == "number" and date then return date("%Y-%m-%d  %H:%M", value) end
    return "—"
end

function Panels.Money(n)
    if not n then return "—" end
    if n > 0 and n < 2147483648 and GetMoneyString then
        local formatted = GetMoneyString(n)
        if formatted and formatted ~= "" then return formatted end
    end
    return L("reward.coins", math.floor(n / 10000), math.floor(n / 100) % 100, n % 100)
end

local function number(n)
    return n and tostring(n) or "—"
end

local function amount(item, count)
    if not item.total then return "—" end
    return tostring(item.total) .. (item.known < count and "+" or "")
end

local function showIcon(icon, id)
    local get = C_Item and C_Item.GetItemIconByID or GetItemIcon
    icon:SetTexture(get and get(id) or "Interface\\Icons\\INV_Misc_QuestionMark")
    icon:SetTexCoord(.07, .93, .07, .93)
end

local function overview(panel, entries, chosen)
    local total, known = Storage.Total(entries)
    panel.total:SetText(Panels.Money(total))
    panel.coverage:SetText(L("characters.coverage", known, #entries))
    local entry = chosen.data
    local money = Storage.Balance(entry)
    panel.money:SetText(Panels.Money(money))
    panel.checked:SetText(money and stamp(entry.moneyUpdated) or L("characters.login"))
    local bags, bank = Storage.Snapshot(entry, "bags"), Storage.Snapshot(entry, "bank")
    panel.free:SetText(bags and L("chronicle.fraction", bags.free, bags.slots) or "—")
    panel.bags:SetText(bags and stamp(bags.updated) or L("characters.login"))
    local lastBank = bank or (entry.bankUncertain and type(entry.bank) == "table" and entry.bank)
    panel.bank:SetText(lastBank and stamp(lastBank.updated) or L("characters.visit"))
    if panel.owner ~= entry then panel.cache, panel.owner = {}, entry end
    local materials = Storage.Materials({chosen}, panel.cache, "")
    panel.empty:SetShown(#materials == 0)
    panel.empty:SetText(L(bags and "characters.empty" or "characters.noScan"))
    for i, row in ipairs(panel.rows) do
        local item = materials[i]
        row:SetShown(item ~= nil)
        row.id = item and item.id
        if item then
            showIcon(row.icon, item.id)
            row.name:SetText(item.name)
            row.bags:SetText(number(Storage.Quantity(entry, "bags", item.id)))
            row.bank:SetText(number(Storage.Quantity(entry, "bank", item.id)))
        end
    end
end

local function materials(panel, entries, chosen)
    local items = Storage.Materials(entries, panel.cache, panel.query)
    local focus = panel.focus
    local item
    if focus then
        -- Keep the detail open even after the last stack has been consumed.
        for _, result in ipairs(items) do if result.id == focus then item = result; break end end
        item = item or Storage.Materials(entries, panel.focusCache, tostring(focus))[1]
    end
    if not item then panel.focus, focus = nil, nil end
    panel.search:SetShown(not item)
    panel.clear:SetShown(not item and panel.query ~= "")
    panel.back:SetShown(item ~= nil)
    panel.searchHint:SetShown(not item and panel.query == "")
    panel.title:SetWidth(item and 320 or 165)
    panel.title:SetText(item and item.name or L("characters.materials"))
    panel.meta:SetText(item and ("#" .. focus .. "   ·   " .. L("characters.coverage", item.known, #entries))
        or L("characters.results", #items))
    panel.total:SetText(item and L("characters.quantity", amount(item, #entries)) or "")
    panel.col1:SetText(L(item and "characters.tab" or "characters.item"))
    panel.col2:SetText(L(item and "characters.bags" or "characters.checked"))
    panel.col3:SetText(L(item and "characters.bank" or "characters.inStock"))
    local source = item and entries or items
    local pages = math.max(1, math.ceil(#source / perPage))
    local key = item and "detailPage" or "page"
    local page = math.max(1, math.min(pages, panel[key]))
    panel[key] = page
    panel.prev:SetEnabled(page > 1)
    panel.next:SetEnabled(page < pages)
    panel.pages:SetText(L("books.page", page, pages))
    panel.empty:SetShown(#source == 0)
    panel.empty:SetText(L(panel.query == "" and "characters.noMaterials" or "characters.noMatches"))
    for i, row in ipairs(panel.rows) do
        local value = source[(page - 1) * perPage + i]
        row:SetShown(value ~= nil)
        row.alt, row.id = nil, nil
        if value then
            row.chevron:SetShown(not item)
            row.selected:SetShown(item ~= nil and chosen.id == value.id)
            row.title:SetShown(not item)
            row.name:SetShown(item ~= nil)
            row.realm:SetShown(item ~= nil)
            row.bagDate:SetShown(item ~= nil)
            row.bankDate:SetShown(item ~= nil)
            row.bags:SetShown(item ~= nil)
            row.bank:SetShown(item ~= nil)
            row.checked:SetShown(not item)
            row.stock:SetShown(not item)
            if item then
                local entry = value.data
                local bags, bank = Storage.Snapshot(entry, "bags"), Storage.Snapshot(entry, "bank")
                row.alt = value.id
                panel.classIcon(row.icon, entry)
                row.name:SetText(entry.name)
                row.realm:SetText(entry.realm or "—")
                row.bags:SetText(number(Storage.Quantity(entry, "bags", focus)))
                row.bank:SetText(number(Storage.Quantity(entry, "bank", focus)))
                row.bagDate:SetText(bags and stamp(bags.updated) or "—")
                row.bankDate:SetText(bank and stamp(bank.updated) or "—")
            else
                row.id = value.id
                showIcon(row.icon, value.id)
                row.title:SetText(value.name)
                row.checked:SetText(L("chronicle.fraction", value.known, #entries))
                row.stock:SetText(amount(value, #entries))
            end
        end
    end
end

function Panels.Render(p, entries, chosen, index)
    if p.index ~= index then
        p.index = index
        p.materials.detailPage = math.ceil(index / perPage)
    end
    for view, tab in pairs(p.switch) do
        tab.selected:SetShown(p.view == view)
        tab:SetEnabled(p.view ~= view)
        p.pagesByView[view]:SetShown(chosen ~= nil and p.view == view)
    end
    if not chosen then return end
    if p.view == "overview" then overview(p.overview, entries, chosen)
    elseif p.view == "materials" then materials(p.materials, entries, chosen) end
    p.hint:SetText(L(p.view == "progress" and "characters.hint"
        or p.view == "materials" and "characters.materialHint" or "characters.balanceHint"))
end

function Panels.Create(p, text, button, edit, classIcon)
    local function right(parent, font, x, y, w, size)
        local t = text(parent, font, x, y, w, size)
        t:SetJustifyH("RIGHT")
        return t
    end
    local function field(parent, key, x, y, w)
        text(parent, muted, x, y, w, 12):SetText(L("characters." .. key))
    end
    local function page()
        local panel = CreateFrame("Frame", nil, p)
        panel:SetAllPoints(p.details)
        Skin.Page(panel)
        return panel
    end
    local function render() KH.Characters.Render(p) end
    local o, m = page(), page()
    p.overview, p.materials = o, m
    m.classIcon = classIcon
    p.view, p.switch = "overview", {}
    p.pagesByView = {overview = o, progress = p.details, materials = m}
    for i, key in ipairs({"overview", "progress", "materials"}) do
        local b = button(p.summary, L("characters." .. key), 466 + (i - 1) * 128, -21, 124, function()
            p.view = key
            if key == "materials" and m.focus then m.focus = nil end
            render()
        end, "tab", 14)
        b:SetHeight(34)
        b.selected = Skin.Selected(b)
        b.selected:SetWidth(90)
        p.switch[key] = b
    end

    local function choose(id)
        p.view, m.focus, m.detailPage = "materials", id, math.ceil(p.index / perPage)
        m.search:ClearFocus()
        render()
    end
    local function tile(x, key, icon)
        local box = CreateFrame("Frame", nil, o)
        box:SetPoint("TOPLEFT", x, -14)
        box:SetSize(251, 94)
        Skin.CardAction(box)
        Skin.Band(box, "Parchment-Horizontal", .30, nil, .50)
        Skin.FramedIcon(box, 9, -10, 40):SetTexture("Interface\\Icons\\" .. icon)
        text(box, gold, 56, -13, 184, 14):SetText(L("characters." .. key))
        return text(box, light, 56, -37, 184, 17), text(box, muted, 13, -68, 229, 12)
    end
    o.total, o.coverage = tile(16, "total", "INV_Misc_Coin_01")
    o.money, o.checked = tile(279, "wallet", "INV_Misc_Bag_10")
    field(o, "free", 16, -128, 138)
    field(o, "lastBags", 160, -128, 172)
    field(o, "lastBank", 347, -128, 184)
    o.free = text(o, light, 16, -152, 138, 14)
    o.bags = text(o, light, 160, -152, 172, 13)
    o.bank = text(o, light, 347, -152, 184, 13)
    Skin.Divider(o, 16, -184, width)
    text(o, gold, 16, -201, 309, 16):SetText(L("characters.top"))
    o.all = button(o, L("characters.find"), 350, -195, 180, function()
        m.focus, p.view = nil, "materials"
        render()
    end)
    field(o, "item", 24, -238, 280)
    right(o, muted, 312, -238, 89, 12):SetText(L("characters.bags"))
    right(o, muted, 411, -238, 87, 12):SetText(L("characters.bank"))
    o.empty = text(o, muted, 16, -293, width, 13)
    o.rows = {}
    for i = 1, 5 do
        local row = button(o, "", 16, -260 - (i - 1) * 46, width, function(self)
            if self.id then
                m.query, m.page = "", 1
                m.search:SetText("")
                choose(self.id)
            end
        end, "action")
        o.rows[i] = row
        row:SetHeight(43)
        Skin.CardAction(row)
        row.icon = Skin.FramedIcon(row, 4, -3, 37)
        row.name = text(row, light, 50, -13, 253, 14)
        row.bags = right(row, gold, 307, -13, 78, 14)
        row.bank = right(row, gold, 401, -13, 81, 14)
        text(row, gold, 496, -10, 16, 17):SetText("›")
    end

    m.page, m.query, m.cache, m.focusCache = 1, "", {}, {}
    m.title = text(m, gold, 16, -15, 320, 17)
    m.meta = text(m, muted, 16, -42, 320, 12)
    m.total = right(m, gold, 338, -44, 192, 14)
    local function search(query)
        m.query, m.page = query, 1
        render()
    end
    m.search = edit(m, 190, -17, 340, L("characters.search"), search)
    m.search:SetTextInsets(10, 30, 0, 0)
    m.search:SetScript("OnHide", function(self) self:ClearFocus() end)
    m.searchHint = text(m.search, muted, 10, -5, 304, 11)
    m.searchHint:SetText(L("characters.search"))
    m.clear = button(m.search, "×", 314, 0, 24, function()
        m.search:SetText("")
        search("")
    end, "quiet")
    m.clear:SetHeight(23)
    m.back = button(m, L("panel.back"), 410, -9, 120, function() m.focus = nil; render() end)
    m.col1 = text(m, muted, 24, -71, 194, 12)
    m.col2 = right(m, muted, 223, -71, 143, 12)
    m.col3 = right(m, muted, 373, -71, 132, 12)
    m.empty = text(m, muted, 16, -124, width, 13)
    m.rows = {}
    for i = 1, perPage do
        local row = button(m, "", 16, -93 - (i - 1) * 46, width, function(self)
            if self.alt then p.selected = self.alt; render()
            elseif self.id then choose(self.id) end
        end, "action")
        m.rows[i] = row
        row:SetHeight(43)
        Skin.CardAction(row)
        row.selected = Skin.Band(row, "Parchment-Horizontal", .64, nil, .36)
        row.icon = Skin.FramedIcon(row, 4, -3, 37)
        row.title = text(row, light, 50, -14, 218, 13)
        row.checked = right(row, muted, 274, -14, 76, 13)
        row.stock = right(row, gold, 361, -13, 128, 14)
        row.chevron = text(row, gold, 496, -10, 16, 17)
        row.chevron:SetText("›")
        row.name = text(row, light, 50, -5, 158, 13)
        row.realm = text(row, muted, 50, -24, 158, 11)
        row.bags = right(row, gold, 210, -5, 140, 14)
        row.bank = right(row, gold, 354, -5, 135, 14)
        row.bagDate = right(row, muted, 210, -24, 140, 11)
        row.bankDate = right(row, muted, 354, -24, 135, 11)
    end
    local function flip(step)
        local key = m.focus and "detailPage" or "page"
        m[key] = m[key] + step
        render()
    end
    m.prev = button(m, "‹", 16, -471, 42, function() flip(-1) end, "standard", 17)
    m.next = button(m, "›", 488, -471, 42, function() flip(1) end, "standard", 17)
    m.pages = text(m, muted, 64, -478, 418, 12)
    m.pages:SetJustifyH("CENTER")
end
