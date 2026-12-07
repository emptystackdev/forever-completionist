local _, KH = ...
local L = KH.Locale.Text
local Toys = {}
KH.Toys = Toys

-- Forever item IDs. Ownership is read by ID, independent of the Toy Box filters.
local catalog = {
    [1973] = {name = "Orb of Deception", kind = "drop"},
    [13379] = {name = "Piccolo of the Flaming Fire", kind = "drop"},
    [17716] = {name = "Snowmaster 9000", kind = "craft"},
    [18660] = {name = "World Enlarger", kind = "craft"},
    [21540] = {name = "Elune's Lantern", kind = "event"},
    [22728] = {name = "Steam Tonk Controller", kind = "craft"},
    [221315] = {name = "Traveler's Symbols", kind = "secret"},
    [269900] = {name = "Centaur Banner Deployment Device", kind = "craft"},
    [270868] = {name = "Dwarven Tradeskill Signpost", kind = "quest", faction = "Alliance"},
    [270870] = {name = "Orcish Tradeskill Signpost", kind = "quest", faction = "Horde", point = {map = 1413, x = 49.4, y = 29.4, title = "Gishah"}},
    [276236] = {name = "Holstered Replica Ironforge Air Rifle", kind = "legacy", point = {map = 1413, x = 62.0, y = 39.4, title = "Innkeeper Wiley"}},
    [276242] = {name = "Replica Dartol's Rod of Transformation", kind = "quest", faction = "Alliance"},
    [276896] = {name = "Everlasting Silvermoon Shimmerwine", kind = "quest", faction = "Alliance", point = {map = 1416, x = 18.5, y = 65.7, title = "Arille Azuregaze"}},
    [279471] = {name = "Alcaz Operative Insignia", kind = "secret"},
    [280740] = {name = "Shen'dorei Windwell", kind = "shop"},
    [284164] = {name = "Scarlet Hearthstone", kind = "drop"},
    [286573] = {name = "Unleashed Swarm", kind = "drop"},
    [288185] = {name = "Adventurer's Tent", kind = "unknown", ownedOnly = true},
    [289439] = {name = "Pouch of Violet Dust", kind = "historical", ownedOnly = true},
}

function Toys.SourceText(entry)
    return L("toys.source." .. entry.id)
end

function Toys.List(showPaid, onlyMissing, query, accountWide)
    local hasToy = PlayerHasToy
    local getInfo = C_ToyBox and C_ToyBox.GetToyInfo
    local faction = UnitFactionGroup("player")
    local lower = strlower or string.lower
    query = lower((query or ""):match("^%s*(.-)%s*$"))
    local itemID = query:match("^#?(%d+)$")
    local rows, counts = {}, {total = 0, owned = 0, target = 0, unknownSource = 0, ready = type(hasToy) == "function"}
    for id, data in pairs(catalog) do
        if (showPaid or data.kind ~= "shop") and (accountWide or not data.faction or data.faction == faction) then
            local owned
            if type(hasToy) == "function" then owned = hasToy(id) end
            if owned or not data.ownedOnly then
                counts.total = counts.total + 1
                counts.target = counts.target + 1
                if owned then counts.owned = counts.owned + 1 end
                if data.kind == "unknown" then counts.unknownSource = counts.unknownSource + 1 end
                if type(owned) ~= "boolean" then counts.ready = false end
                local name
                if getInfo then name = select(2, getInfo(id)) end
                local entry = {
                    id = id, item = id, name = name or data.name, kind = data.kind,
                    faction = data.faction, point = data.point, source = id,
                    status = owned and "owned" or owned == false and "missing" or "unknown",
                }
                if (not onlyMissing or entry.status == "missing")
                    and (query == "" or tostring(id) == itemID or lower(entry.name):find(query, 1, true)
                        or lower(data.name):find(query, 1, true)
                        or lower(L("pets.kind." .. data.kind)):find(query, 1, true)
                        or lower(Toys.SourceText(entry)):find(query, 1, true)) then
                    rows[#rows + 1] = entry
                end
            end
        end
    end
    table.sort(rows, function(a, b)
        if a.name ~= b.name then return a.name < b.name end
        return a.id < b.id
    end)
    return rows, counts
end
