local _, KH = ...
local L = KH.Locale.Text
local Keys = {}
KH.DungeonKeys = Keys

-- Area IDs match DungeonRunStages. Only guaranteed quest items can backfill history.
local catalog = {
    [6893] = {name = "Workshop Key", areas = {133}},
    [7146] = {name = "The Scarlet Key", areas = {796, 2017}},
    [9240] = {name = "Mallet of Zul'Farrak", areas = {978}},
    [11000] = {name = "Shadowforge Key", areas = {1584}, quests = {3802}},
    [12344] = {name = "Seal of Ascension", areas = {1583}, quests = {4743}},
    [12382] = {name = "Key to the City", areas = {2017}},
    [13704] = {name = "Skeleton Key", areas = {2057}, quests = {5505, 5511}},
    [17191] = {name = "Scepter of Celebras", areas = {2100}, quests = {7046}},
    [18249] = {name = "Crescent Key", areas = {2557}},
    [277507] = {name = "Dalaran Sewer Key", areas = {16544}, quests = {92458, 96984}},
}

local locations, bankOpen, scannedCharacter = {}, false, nil

local keyring = {}
function Keys.OnKeyring(id)
    return keyring[id] == true
end

local function keyringItems()
    local bag = Enum and Enum.BagIndex
    local container = (bag and (bag.Keyring or bag.KeyRing)) or KEYRING_CONTAINER or -2
    local slots = C_Container and C_Container.GetContainerNumSlots or GetContainerNumSlots
    local itemID = C_Container and C_Container.GetContainerItemID or GetContainerItemID
    local result = {}
    if slots and itemID then
        for slot = 1, (slots(container) or 0) do
            local id = itemID(container, slot)
            if id then result[id] = true end
        end
    end
    return result
end

function Keys.Scan(event, turnIn)
    local character = KH.settings
    if not character then return false end
    if scannedCharacter ~= character then
        scannedCharacter, locations, bankOpen = character, {}, false
    end
    if event == "BANKFRAME_OPENED" then bankOpen = true
    elseif event == "BANKFRAME_CLOSED" then bankOpen = false end
    character.dungeonKeys = character.dungeonKeys or {earned = {}, bank = {}}
    local history = character.dungeonKeys
    local ring = keyringItems()
    keyring = ring
    local count = C_Item and C_Item.GetItemCount or GetItemCount
    local completed = C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted or IsQuestFlaggedCompleted
    local changed = false
    for id, data in pairs(catalog) do
        local owned = history.earned[id]
        local carried = count and count(id, false)
        local total = count and count(id, true)
        if carried ~= nil and total ~= nil then
            if total > carried then history.bank[id] = true
            elseif bankOpen then history.bank[id] = nil end
        end
        local equipped = id == 12344 and IsEquippedItem and IsEquippedItem(id)
        local location
        if ring[id] then location = "ring"
        elseif equipped then location = "equipped"
        elseif carried and carried > 0 then location = "bags"
        elseif history.bank[id] then location = "bank" end

        if location then history.earned[id] = true
        elseif not owned and data.quests then
            for _, quest in ipairs(data.quests) do
                if quest == turnIn or (completed and completed(quest)) then
                    history.earned[id] = true
                    break
                end
            end
        end
        location = location or (history.earned[id] and "unlocated" or "unseen")
        if locations[id] ~= location or owned ~= history.earned[id] then changed = true end
        locations[id] = location
    end
    return changed
end

function Keys.SourceText(entry)
    return L("keys.source." .. entry.id)
end

local function entryFor(id, data)
    local zoneNames = {}
    for _, area in ipairs(data.areas) do zoneNames[#zoneNames + 1] = KH.DungeonRunStages[area].name end
    local location = locations[id] or "unseen"
    return {id = id, item = id, key = true, location = location, zone = table.concat(zoneNames, " / "),
        name = (C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(id)) or data.name,
        icon = C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(id),
        status = location == "unseen" and "missing" or "owned"}
end

local function byName(a, b)
    return a.name < b.name or (a.name == b.name and a.id < b.id)
end

function Keys.List(_, onlyMissing, query)
    if scannedCharacter ~= KH.settings then Keys.Scan() end
    local lower = strlower or string.lower
    query = lower((query or ""):match("^%s*(.-)%s*$"))
    local rows, counts = {}, {ready = true, total = 0, target = 0, owned = 0}
    for id, data in pairs(catalog) do
        local entry = entryFor(id, data)
        counts.total = counts.total + 1
        if entry.status == "owned" then counts.owned = counts.owned + 1 end
        if (not onlyMissing or entry.status == "missing") and
            (query == "" or tostring(id) == query:match("^#?(%d+)$")
            or lower(entry.name):find(query, 1, true) or lower(data.name):find(query, 1, true)
            or lower(entry.zone):find(query, 1, true) or lower(Keys.SourceText(entry)):find(query, 1, true)) then
            rows[#rows + 1] = entry
        end
    end
    counts.target = counts.total
    table.sort(rows, byName)
    return rows, counts
end

function Keys.ForDungeon(area)
    if scannedCharacter ~= KH.settings then Keys.Scan() end
    local rows = {}
    for id, data in pairs(catalog) do
        for _, dungeon in ipairs(data.areas) do
            if dungeon == area then rows[#rows + 1] = entryFor(id, data); break end
        end
    end
    table.sort(rows, byName)
    return rows
end
