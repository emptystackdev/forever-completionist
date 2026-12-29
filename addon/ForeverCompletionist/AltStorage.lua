local _, KH = ...
local Storage = {}
KH.AltStorage = Storage

-- Wallet and inventory belong to the logged-in GUID, never to the selected row.
local owner, ownerID, inWorld, bankOpen, pending, bankDirty
local generation, revision = 0, 0
local ingredients, needMoney, needBags
local missingNames = {}

local function readable(v)
    return not issecretvalue or not issecretvalue(v)
end

local function count(n)
    return readable(n) and type(n) == "number" and n >= 0 and n < math.huge and n == math.floor(n)
end

local function eligible(id)
    if not ingredients then
        ingredients = {}
        for _, recipes in ipairs({KH.ProfessionData, KH.CookingData}) do
            for _, recipe in pairs(recipes) do
                for _, ingredient in ipairs(recipe.ingredients or {}) do
                    ingredients[ingredient[1]] = true
                end
            end
        end
    end
    if ingredients[id] then return true end
    local instant = C_Item and C_Item.GetItemInfoInstant or GetItemInfoInstant
    if instant then
        local class = select(6, instant(id))
        if readable(class) and class == 7 then
            ingredients[id] = true -- Trade goods outside the recipe catalog
            return true
        end
    end
    return false
end

-- Forever uses a reagent bag and tabbed banks. Never infer bank IDs from the
-- last backpack bag: that can double-count bag 5 or include account storage.
local function containers(bank)
    local idx = Enum and Enum.BagIndex or {}
    if not bank then
        local bags = {0, 1, 2, 3, 4}
        if idx.ReagentBag and idx.ReagentBag > 4 then bags[6] = idx.ReagentBag end
        return bags
    end
    local kind = Enum and Enum.BankType and Enum.BankType.Character
    if not bankOpen or not kind or not C_Bank then return end
    if C_Bank.CanViewBank and not C_Bank.CanViewBank(kind) then return end
    local tabs = C_Bank.FetchPurchasedBankTabData and C_Bank.FetchPurchasedBankTabData(kind)
    if (not tabs or not next(tabs)) and C_Bank.FetchPurchasedBankTabIDs then
        tabs = C_Bank.FetchPurchasedBankTabIDs(kind)
    end
    if not tabs or not next(tabs) then return end
    local allowed, seen, bags = {}, {}, {}
    for i = 1, 9 do
        local id = idx["CharacterBankTab_" .. i]
        if id and id > (idx.ReagentBag or 4) then allowed[id] = true end
    end
    for _, tab in pairs(tabs) do
        local id = type(tab) == "table" and tab.ID or tab
        if not count(id) or not allowed[id] then return end
        if not seen[id] then bags[#bags + 1], seen[id] = id, true end
    end
    if C_Bank.FetchNumPurchasedBankTabs then
        local n = C_Bank.FetchNumPurchasedBankTabs(kind)
        if not count(n) or #bags ~= n then return end
    end
    for i = 1, #bags do
        if not seen[idx["CharacterBankTab_" .. i]] then return end
    end
    return bags
end

-- A purchased bank bag slot can be empty in Camelot. A zero-sized base
-- container or an equipped bag without slot information is not a valid read.
local function unusedBankSlot(bag)
    local first = Enum.BagIndex.CharacterBankTab_1
    if bag <= first or not C_Bank.BankBagTypeAndIDToInvSlot or not GetInventoryItemID then return false end
    local slot = C_Bank.BankBagTypeAndIDToInvSlot(Enum.BankType.Character, bag - first + 1)
    if not count(slot) then return false end
    local item = GetInventoryItemID("player", slot + 1)
    return readable(item) and item == nil
end

local function scan(bank, now)
    local api = C_Container
    if not (api and api.GetContainerNumSlots and api.GetContainerItemInfo) then return end
    local bags = containers(bank)
    if not bags then return end
    local items, slots, free = {}, 0, 0
    for _, bag in ipairs(bags) do
        local size = api.GetContainerNumSlots(bag)
        if not count(size) or (size == 0 and (bag == 0 or bank and not unusedBankSlot(bag))) then return end
        local empty = 0
        for slot = 1, size do
            local item = api.GetContainerItemInfo(bag, slot)
            if not readable(item) then return end
            if item then
                local id, n = item.itemID, item.stackCount
                if not count(id) or id == 0 or not count(n) or n == 0 or not readable(item.isLocked) or item.isLocked then return end
                if eligible(id) then items[id] = (items[id] or 0) + n end
            else
                empty = empty + 1
            end
        end
        if size > 0 and api.GetContainerNumFreeSlots then
            local check = api.GetContainerNumFreeSlots(bag)
            if not count(check) or check ~= empty then return end
        end
        free, slots = free + empty, slots + size
    end
    if slots > 0 then return {items = items, slots = slots, free = free, updated = now} end
end

local function refresh()
    revision = revision + 1
    KH.Characters.RefreshStorage()
end

local function active()
    if not owner or not inWorld or InCombatLockdown() then return false end
    local guid = UnitGUID("player")
    return readable(guid) and guid == ownerID
end

local function wallet()
    needMoney = true
    if not active() or not GetMoney then return end
    needMoney = nil
    local ok, amount = pcall(GetMoney)
    if ok and count(amount) then
        owner.money, owner.moneyUpdated = amount, time()
        refresh()
    end
end

local function inventory()
    needBags = true
    if not active() then return end
    needBags = nil
    local now = time()
    local ok, bags = pcall(scan, false, now)
    if not ok or not bags then return false end
    if bankOpen then
        local success, bank = pcall(scan, true, now)
        if success and bank then
            owner.bank, owner.bankUncertain, bankDirty = bank, nil, nil
        else
            -- Do not combine a previous bank balance with items just withdrawn.
            if bankDirty and owner.bank then owner.bankUncertain = true end
            owner.bags = bags
            refresh()
            return false
        end
    end
    owner.bags = bags
    refresh()
    return true
end

local function schedule(retry)
    needBags = true
    if pending or not active() then return end
    local token = generation
    pending = true
    C_Timer.After(retry and .45 or .12, function()
        if token ~= generation then return end
        pending = nil
        if inventory() == false and not retry then schedule(true) end
    end)
end

function Storage.Bind(entry, guid)
    generation, pending = generation + 1, nil
    owner, ownerID = entry, guid
    if inWorld then wallet(); schedule() end
end

function Storage.Event(event, arg)
    if event == "PLAYER_LEAVING_WORLD" or event == "PLAYER_LOGOUT" then
        if bankDirty and owner and owner.bank then owner.bankUncertain = true end
        generation, pending, inWorld, bankOpen, bankDirty = generation + 1, nil, false, false, nil
    elseif event == "PLAYER_ENTERING_WORLD" then
        inWorld = true
        wallet()
        schedule()
    elseif event == "ITEM_DATA_LOAD_RESULT" then
        if readable(arg) and missingNames[arg] then
            missingNames[arg] = nil
            refresh()
        end
    elseif event == "PLAYER_MONEY" then
        wallet()
    elseif event == "PLAYER_REGEN_ENABLED" then
        if needMoney then wallet() end
        if needBags then schedule() end
    elseif event == "BANKFRAME_OPENED" then
        bankOpen = true
        schedule()
    elseif event == "BANKFRAME_CLOSED" then
        if bankDirty and owner and owner.bank then owner.bankUncertain = true end
        bankOpen, bankDirty = false, nil
        schedule()
    elseif event == "BAG_UPDATE" and bankOpen then
        -- BAG_UPDATE_DELAYED may arrive only after the bank has closed.
        bankDirty = true
        schedule()
    elseif event == "BAG_UPDATE_DELAYED" or bankOpen and
        (event == "PLAYERBANKSLOTS_CHANGED" or event == "PLAYERBANKBAGSLOTS_CHANGED" or event == "BANK_TABS_CHANGED") then
        if bankOpen then
            bankDirty = true
            -- A deposit or withdrawal can be followed by closing the bank in
            -- the same frame. Read both stores while we still have access.
            if event == "BAG_UPDATE_DELAYED" and inventory() then return end
        end
        schedule()
    end
end

function Storage.Balance(entry)
    if count(entry.money) then return entry.money end
end

function Storage.Total(rows)
    local copper, known = 0, 0
    for _, row in ipairs(rows) do
        local balance = Storage.Balance(row.data)
        if balance then copper, known = copper + balance, known + 1 end
    end
    return known > 0 and copper or nil, known
end

function Storage.Snapshot(entry, key)
    if key == "bank" and entry.bankUncertain then return end
    local data = entry[key]
    if type(data) == "table" and type(data.items) == "table" and count(data.updated)
        and count(data.slots) and data.slots > 0 and count(data.free) and data.free <= data.slots then
        return data
    end
end

function Storage.Quantity(entry, key, id)
    local data = Storage.Snapshot(entry, key)
    if data then
        local n = data.items[id]
        if n == nil then return 0 end
        if count(n) then return n end
    end
end

local names = {}
function Storage.Name(id)
    if not names[id] then
        local name = C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(id) or KH.Adapter.ItemName(id)
        if readable(name) and type(name) == "string" and name ~= "" then
            names[id] = name
        else
            missingNames[id] = true
        end
    end
    return names[id] or ("#" .. id)
end

-- Index only observed materials. Cache results between unrelated quest/UI
-- refreshes, and always look up counts by item ID, even for identical names.
function Storage.Materials(rows, cache, query)
    local lower = strlower or string.lower
    query = lower((query or ""):match("^%s*(.-)%s*$"))
    if cache.revision == revision and cache.query == query then return cache.results, cache.complete end
    local result, ids, complete = {}, {}, 0
    for _, row in ipairs(rows) do
        local locations = 0
        for _, key in ipairs({"bags", "bank"}) do
            local data = Storage.Snapshot(row.data, key)
            if data then
                locations = locations + 1
                for id, n in pairs(data.items) do
                    if count(id) and count(n) and n > 0 then ids[id] = true end
                end
            end
        end
        if locations == 2 then complete = complete + 1 end
    end
    local numeric = tonumber(query:match("^%d+$") or "")
    if count(numeric) and numeric > 0 and numeric < 10000000 and eligible(numeric) then ids[numeric] = true end
    for id in pairs(ids) do
        local name = Storage.Name(id)
        if query == "" or numeric == id or (not numeric and lower(name):find(query, 1, true)) then
            local total, known, observed = 0, 0, false
            for _, row in ipairs(rows) do
                local bags = Storage.Quantity(row.data, "bags", id)
                local bank = Storage.Quantity(row.data, "bank", id)
                total = total + (bags or 0) + (bank or 0)
                if bags or bank then observed = true end
                if bags and bank then known = known + 1 end
            end
            result[#result + 1] = {id = id, name = name, total = observed and total or nil, known = known}
        end
    end
    table.sort(result, function(a, b)
        if a.total ~= b.total then return a.total > b.total end
        if a.name ~= b.name then return a.name < b.name end
        return a.id < b.id
    end)
    cache.query, cache.revision, cache.results, cache.complete = query, revision, result, complete
    return result, complete
end
