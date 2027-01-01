local _, KH = ...
local L, lower = KH.Locale.Text, strlower or string.lower
local Looks = {}
KH.WeaponLooks = Looks

-- Two-handed axes, ordered by acquisition route. These are Forever item IDs,
-- not source IDs. Only the running client's wardrobe can group the appearances.
local axes = {
    {6687, "Corpsemaker", "Razorfen Kraul", "Overlord Ramtusk"},
    {7717, "Ravager", "Scarlet Monastery: Armory", "Herod"},
    {17730, "Gatorbite Axe", "Maraudon", "Rotgrip"},
    {11816, "Angerforge's Battle Axe", "Blackrock Depths", "General Angerforge"},
    {11931, "Dreadforge Retaliator", "Blackrock Depths", "Emperor Dagran Thaurissan"},
    {13285, "The Blackrock Slicer", "Lower Blackrock Spire", "Spirestone Battle Lord"},
    {6905, "Reef Axe", "Blackfathom Deeps", "Gelihast"},
    {18324, "Waveslicer", "Dire Maul: East", "Hydrospawn"},
    {250612, "Charged Mithril Battleaxe", "smith"},
    {12769, "Bleakwood Hew", "smith"},
    {12775, "Huge Thorium Battleaxe", "smith"},
    {11607, "Dark Iron Sunderer", "smith"},
    {250617, "Stormcarver", "smith"},
    {284257, "Icesworn Decapitator", "Winterspring", rare="General Colbatann"},
    {13003, "Lord Alexander's Battle Axe", "chest"},
    {2291, "Kang the Decapitator", "world"},
}

local function positive(id)
    return type(id) == "number" and id > 0 and id < math.huge and id == math.floor(id)
end

local function weapon(data)
    local item, name, place, boss = unpack(data)
    KH.GearSets.Request(item)
    local part = {item=item, weapon=true, name=name, english=name, status="unknown", boss=boss}
    if C_Item and C_Item.GetItemNameByID and
        (not C_Item.IsItemDataCachedByID or C_Item.IsItemDataCachedByID(item)) then
        part.name = C_Item.GetItemNameByID(item) or name
    end
    if boss then
        part.zone = place
        part.route = boss .. "  ·  " .. place
    elseif data.rare then
        part.route = data.rare .. "  ·  " .. place
    else
        part.route = L("weapons." .. place)
    end
    local api = C_TransmogCollection
    if not api or not api.GetItemInfo then return part end
    local ok, visual, source = pcall(api.GetItemInfo, item)
    if not ok or not positive(visual) then return part end
    part.visualID = visual
    if positive(source) then part.sourceID = source end
    local known, owned = pcall(KH.Tabards.AppearanceState, item, visual, part.sourceID)
    if known and type(owned) == "boolean" then part.status = owned and "owned" or "missing" end
    return part
end

-- Rebuild on demand so late item data can merge previously unresolved items.
-- Keep an item anchor for navigation even when the group changes.
local function groups()
    local rows, byVisual, byItem = {}, {}, {}
    for _, data in ipairs(axes) do
        local part = weapon(data)
        local id = part.visualID
        local row = byVisual[id]
        if not row then
            row = {weapon=true, sources={}, visualID=id, status="missing"}
            rows[#rows+1] = row
            if id then byVisual[id] = row end
        end
        row.sources[#row.sources+1] = part
        byItem[part.item] = row
        if row.status ~= "owned" and part.status ~= "missing" then row.status = part.status end
    end
    return rows, byItem
end

function Looks.Find(item)
    local _, byItem = groups()
    return byItem[item]
end

function Looks.List(onlyMissing, query)
    local rows, counts = {}, {owned=0, verified=0, unknown=0}
    local term = lower((query or ""):match("^%s*(.-)%s*$"))
    for _, row in ipairs(groups()) do
        if row.status == "unknown" then
            counts.unknown = counts.unknown + 1
        else
            counts.verified = counts.verified + 1
            if row.status == "owned" then counts.owned = counts.owned + 1 end
        end
        if not onlyMissing or row.status == "missing" then
            for _, part in ipairs(row.sources) do
                local haystack = part.name .. " " .. part.english .. " #" .. part.item .. " " .. part.route
                if term == "" or lower(haystack):find(term, 1, true) then
                    row.item, row.name, row.group = part.item, part.name, part.route
                    if #row.sources > 1 then row.group = L("weapons.routes",#row.sources) .. "  ·  " .. row.group end
                    rows[#rows+1] = row
                    break
                end
            end
        end
    end
    return rows, counts
end
