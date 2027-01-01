local _, KH = ...
local L = KH.Locale.Text
local Tabards = {}
KH.Tabards = Tabards

-- One obtainable Forever appearance per entry. Use Forever item IDs for the
-- rank tabards (the Classic Era counterparts are different items).
-- Sources: ForeverDungeonJournal PvPRewards (Forever IDs and quartermasters),
-- https://playermanual.com/games/world-of-warcraft/forever/pvp/darkspear-islands-tabard/
-- https://wowfah.com/item/kirin-tor-tabard and https://bindonforever.com/item/23192
local allianceRankVendor = {map = 1453, x = 75.0, y = 67.6, title = "Master Sergeant Biggins"}
local hordeRankVendor = {map = 1454, x = 36.6, y = 66.0, title = "Brave Stonehide"}
local catalog = {
    [5976] = {name = "Guild Tabard", kind = "vendor"},
    [23192] = {name = "Tabard of the Scarlet Crusade", kind = "drop"},
    [285327] = {name = "Kirin Tor Tabard", kind = "vendor"},
    [272694] = {name = "Private's Tabard", kind = "pvp", faction = "Alliance", point = allianceRankVendor},
    [272449] = {name = "Scout's Tabard", kind = "pvp", faction = "Horde", point = hordeRankVendor},
    [272695] = {name = "Knight's Colors", kind = "pvp", faction = "Alliance", point = allianceRankVendor},
    [272450] = {name = "Stone Guard's Herald", kind = "pvp", faction = "Horde", point = hordeRankVendor},
    [19032] = {name = "Stormpike Battle Tabard", kind = "pvp", faction = "Alliance",
        point = {map = 1416, x = 39.5, y = 81.6, title = "Thanthaldis Snowgleam"}},
    [19031] = {name = "Frostwolf Battle Tabard", kind = "pvp", faction = "Horde",
        point = {map = 1416, x = 62.8, y = 59.3, title = "Jekyll Flandring"}},
    [19506] = {name = "Silverwing Battle Tabard", kind = "pvp", faction = "Alliance",
        point = {map = 1440, x = 61.5, y = 83.9, title = "Illiyana Moonblaze"}},
    [19505] = {name = "Warsong Battle Tabard", kind = "pvp", faction = "Horde",
        point = {map = 1413, x = 46.7, y = 8.4, title = "Kelm Hargunth"}},
    [20132] = {name = "Arathor Battle Tabard", kind = "quest", faction = "Alliance"},
    [20131] = {name = "Battle Tabard of the Defilers", kind = "quest", faction = "Horde"},
    [276504] = {name = "Theramore Battle Tabard", kind = "quest", faction = "Alliance"},
    [276502] = {name = "Darkspear Battle Tabard", kind = "quest", faction = "Horde"},
}

local requested = {}
function Tabards.OnItemData(id, success)
    if requested[id] ~= true then return false end
    if success then requested[id] = nil else requested[id] = false end
    return true
end

-- Keep the visual and the item's source from the same wardrobe read.
-- A different item may have unlocked this appearance.
function Tabards.AppearanceState(id, appearance, source)
    local wardrobe = C_TransmogCollection
    if type(source) == "number" and source > 0 and wardrobe.GetAppearanceInfoBySource then
        local info = wardrobe.GetAppearanceInfoBySource(source)
        if info and type(info.appearanceIsCollected) == "boolean" then return info.appearanceIsCollected end
    end
    if wardrobe.GetItemInfo and (not appearance or appearance == 0) then return end
    if wardrobe.PlayerHasTransmogByItemInfo then
        local known = wardrobe.PlayerHasTransmogByItemInfo(id)
        if type(known) == "boolean" then return known end
    end
    if wardrobe.PlayerHasTransmog then return wardrobe.PlayerHasTransmog(id) end
end

local function ownership(id)
    local wardrobe = C_TransmogCollection
    if not wardrobe then return end
    if wardrobe.GetItemInfo then return Tabards.AppearanceState(id, wardrobe.GetItemInfo(id)) end
    return Tabards.AppearanceState(id)
end

Tabards.AppearanceOwned = ownership

function Tabards.SourceText(entry)
    return L("tabards.source." .. entry.id)
end

function Tabards.List(_, onlyMissing, query, allFactions)
    local lower = strlower or string.lower
    query = lower((query or ""):match("^%s*(.-)%s*$"))
    local faction = UnitFactionGroup("player")
    local rows, counts = {}, {total = 0, target = 0, owned = 0, unresolved = 0, ready = true}
    for id, data in pairs(catalog) do
        if allFactions or not data.faction or data.faction == faction then
            local name = C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(id)
            if not name and requested[id] == nil and C_Item and C_Item.RequestLoadItemDataByID
                and C_Item.IsItemDataCachedByID and not C_Item.IsItemDataCachedByID(id) then
                requested[id] = true
                C_Item.RequestLoadItemDataByID(id)
            end
            local owned = ownership(id)
            counts.total = counts.total + 1
            if owned == true then counts.owned = counts.owned + 1 end
            if type(owned) ~= "boolean" then counts.unresolved = counts.unresolved + 1 end
            local icon = C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(id)
            local entry = {id = id, item = id, source = id, name = name or data.name, icon = icon, point = data.point,
                faction = data.faction, kind = data.kind,
                status = owned == true and "owned" or owned == false and "missing" or "unknown"}
            if (not onlyMissing or entry.status == "missing") and
                (query == "" or tostring(id) == query:match("^#?(%d+)$") or lower(entry.name):find(query, 1, true)
                or lower(data.name):find(query, 1, true) or lower(Tabards.SourceText(entry)):find(query, 1, true)) then
                rows[#rows + 1] = entry
            end
        end
    end
    counts.target, counts.ready = counts.total, counts.unresolved == 0
    table.sort(rows, function(a, b) return a.name < b.name or a.name == b.name and a.id < b.id end)
    return rows, counts
end
