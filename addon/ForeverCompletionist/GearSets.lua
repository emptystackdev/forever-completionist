local _, KH = ...
local L = KH.Locale.Text
local Sets = {scopes={"sets.all", "sets.dungeons", "sets.raids", "sets.pvp"}}
KH.GearSets = Sets

local armor = {WARRIOR="Plate", PALADIN="Plate", HUNTER="Mail", SHAMAN="Mail",
    DRUID="Leather", ROGUE="Leather", MAGE="Cloth", PRIEST="Cloth", WARLOCK="Cloth"}
local scopes = {dungeon=2, t0=2, upgrade=2, raid=3, honor=4, elite=4}
local base, requested = {}, {}
for _, set in ipairs(KH.GearCatalog) do
    if set.kind == "t0" then base[set.cls] = set.items end
end

local upgrades = {"Saving the Best for Last", "Anthion's Parting Words", "Saving the Best for Last",
    "An Earnest Proposition", "Just Compensation", "Just Compensation", "Anthion's Parting Words", "Anthion's Parting Words"}
local tokens = {
    {279031, "Onyxia's Lair", "Onyxia", "The Eyes of the Spire"},
    {279028, "Hyjal Summit", "Kathris the Haunted", "The Weight of the World"},
    {279024, "Hyjal Summit", "The Wild King", "Heart of Flesh, Heart of Stone"},
    {279034, "The Barrow Deeps", "Ravus and Darlissa", "Blood Pact"},
    {279037, "The Barrow Deeps", "Sonya Darkhallow", "A Kingly Tribute"},
    {279040, "Hyjal Summit", "Tracker Stillwind", "The Path of Frost"},
}
local offset = {HUNTER=0, MAGE=0, DRUID=0, PALADIN=1, ROGUE=1, PRIEST=1, WARRIOR=2, SHAMAN=2, WARLOCK=2}
local vendors = {
    Alliance = {title="Captain Dirgehammer", zone="Champions' Hall, Stormwind", map=1453, x=76, y=66.7},
    Horde = {title="Lady Palanseer", zone="Hall of Legends, Orgrimmar", map=1454, x=37.1, y=64.6},
}
local slots = {"head", "shoulders", "chest", "wrists", "hands", "waist", "legs", "feet"}
local raidSlots = {1, 2, 3, 5, 7, 8}

function Sets.Request(id)
    if not id or requested[id] ~= nil or not (C_Item and C_Item.RequestLoadItemDataByID) then return end
    if C_Item.IsItemDataCachedByID and C_Item.IsItemDataCachedByID(id) then return end
    requested[id] = true
    C_Item.RequestLoadItemDataByID(id)
end

function Sets.OnItemData(id)
    if requested[id] ~= true then return false end
    requested[id] = false
    return true
end

-- Read the wardrobe, never infer an unlock from a bag, a kill or another character.
-- A valid appearance can have a nil collection field even for a known uncollected item.
local function status(id)
    local ok, owned = pcall(KH.Tabards.AppearanceOwned, id)
    if not ok or type(owned) ~= "boolean" then return "unknown" end
    return owned and "owned" or "missing"
end

function Sets.Piece(set, index)
    local id = set.items[index]
    local row = {item=id, status=status(id)}
    local drop = KH.GearDrops[id]
    local slot = set.kind == "raid" and raidSlots[index] or index
    local cached = C_Item and (not C_Item.IsItemDataCachedByID or C_Item.IsItemDataCachedByID(id))
    row.name = (cached and C_Item.GetItemNameByID and C_Item.GetItemNameByID(id))
        or (drop and drop[1]) or L("sets." .. slots[slot]) .. "  ·  #" .. id
    if set.kind == "upgrade" then
        row.quest, row.base = upgrades[index], base[set.cls][index]
        drop = KH.GearDrops[row.base]
        row.source = row.quest .. "  ·  " .. drop[1]
    elseif set.kind == "raid" then
        local data = tokens[index]
        row.token, row.quest = data[1] + offset[set.cls], data[4]
        row.source = data[3] .. "  ·  " .. data[2]
        row.drops = {{data[2],data[3]}}
    elseif set.faction then
        row.vendor = vendors[set.faction]
        row.source = row.vendor.title .. "  ·  " .. row.vendor.zone
    end
    if drop then
        row.drops = {}
        for j = 2, #drop do
            local pair = drop[j]
            local name = pair[2] == "Trash Drops" and L("sets.trash") or pair[2]
            row.drops[#row.drops + 1] = {pair[1],name}
        end
        local first = row.drops[1]
        row.source = row.source or first[2] .. "  ·  " .. first[1]
        if #row.drops > 1 then row.source = row.source .. "  +" .. (#row.drops - 1) end
    end
    return row
end

function Sets.Read(set)
    local cls = set.cls and ((LOCALIZED_CLASS_NAMES_MALE or {})[set.cls] or set.cls) or L("sets." .. set.armor)
    local name = set.name .. (set.role and set.kind == "upgrade" and " · " .. L("sets." .. set.role) or "")
    local row = {gearSet=set, id=set.items[1], item=set.items[3], name=name, done=0, unknown=0,
        total=#set.items, pieces={}, group=L("sets." .. set.kind) .. "  ·  " .. cls}
    for i in ipairs(set.items) do
        local part = Sets.Piece(set, i)
        row.pieces[i] = part
        if part.status == "owned" then row.done = row.done + 1
        elseif part.status == "unknown" then row.unknown = row.unknown + 1 end
    end
    row.missing = row.total - row.done - row.unknown
    row.status = row.done == row.total and "owned" or row.missing > 0 and "missing" or "unknown"
    row.percent = math.floor(row.done * 100 / row.total)
    return row
end

function Sets.SourceText(row)
    local progress = row.done .. "/" .. row.total
    if row.unknown > 0 then progress = progress .. "  ·  ? × " .. row.unknown
    else progress = progress .. "  ·  " .. row.percent .. "%" end
    return progress .. "  ·  " .. row.group
end

local lower = strlower or string.lower
local function matches(row, query)
    if query == "" or lower(row.name .. " " .. row.group):find(query, 1, true) then return true end
    local id = tonumber(query:match("^#?(%d+)$"))
    for _, piece in ipairs(row.pieces) do
        if id and (id == piece.item or id == piece.token) then return true end
        if not id and lower(piece.name .. " " .. piece.source .. " " .. (piece.quest or "")):find(query, 1, true) then return true end
        for _, pair in ipairs(piece.drops or {}) do
            if lower(pair[1] .. " " .. pair[2]):find(query, 1, true) then return true end
        end
    end
end

function Sets.Eligible(set, cls, faction, allClasses)
    return (allClasses or (cls and (set.cls == cls or (set.armor and set.armor == armor[cls]))))
        and (not set.faction or set.faction == faction)
end

function Sets.List(_, onlyMissing, query, _, scope, allClasses)
    local cls = UnitClass and select(2, UnitClass("player"))
    local faction = UnitFactionGroup and UnitFactionGroup("player")
    local rows, counts = {}, {owned=0, target=0, unknown=0}
    query = lower((query or ""):match("^%s*(.-)%s*$"))
    for _, set in ipairs(KH.GearCatalog) do
        if Sets.Eligible(set, cls, faction, allClasses)
            and (not scope or scope == 1 or scopes[set.kind] == scope) then
            local row = Sets.Read(set)
            counts.target = counts.target + 1
            if row.status == "owned" then counts.owned = counts.owned + 1 end
            if row.status == "unknown" then counts.unknown = counts.unknown + 1 end
            if (not onlyMissing or row.missing > 0) and matches(row, query) then rows[#rows + 1] = row end
        end
    end
    counts.total, counts.ready = counts.target, counts.target > 0 and counts.unknown == 0
    table.sort(rows, function(a, b)
        if a.percent ~= b.percent then return a.percent > b.percent end
        if a.name ~= b.name then return a.name < b.name end
        return a.id < b.id
    end)
    return rows, counts
end
