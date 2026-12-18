local _, KH = ...
local L = KH.Locale.Text
local Explorer = {}
KH.Explorer = Explorer

local byMap, cache = {}, {}
for id, zone in pairs(KH.ExplorationData) do byMap[zone.map] = id end

function Explorer.Invalidate()
    cache = {}
end

-- Criteria, not our list of coordinates, determine progress. An unrecognised
-- place can still count, but never borrow a pin from a similarly named row.
local function readZone(id, zone)
    local entry = {id = id, map = zone.map, exploration = true, name = KH.Books.ZoneName(zone.map),
        places = {}, status = "unknown", done = 0, total = 0}
    if GetAchievementInfo then entry.icon = select(10, GetAchievementInfo(id)) end
    if not GetAchievementNumCriteria or not GetAchievementCriteriaInfo then return entry end
    local n = GetAchievementNumCriteria(id) or 0
    local ready = n > 0
    for i = 1, n do
        local name, kind, completed, _, _, _, _, asset = GetAchievementCriteriaInfo(id, i)
        if kind ~= 43 or not name or name == "" or type(completed) ~= "boolean" then
            ready = false
        else
            local coords = zone.points[asset]
            local point = coords and {map = zone.map, x = coords[1], y = coords[2], title = name, achievement = id}
            entry.places[#entry.places + 1] = {name = name, done = completed, point = point}
            entry.total = entry.total + 1
            if completed then entry.done = entry.done + 1 end
        end
    end
    if ready then entry.status = entry.done == entry.total and "owned" or "missing" end
    return entry
end

function Explorer.Zone(id)
    local zone = KH.ExplorationData[id]
    if not zone then return end
    if not cache[id] then cache[id] = readZone(id, zone) end
    return cache[id]
end

function Explorer.ForMap(map)
    return Explorer.Zone(byMap[map])
end

-- Artwork only, without loading every exploration criterion for a zone.
function Explorer.IconForMap(map)
    local id = byMap[map]
    if id and GetAchievementInfo then
        local icon = select(10, GetAchievementInfo(id))
        if icon and icon ~= 0 and icon ~= "" then return icon end
    end
    -- These two maps have no matching Legacy exploration entry.
    if map == 1453 then return "Interface\\Icons\\Spell_Arcane_TeleportStormWind" end
    if map == 2521 then return "Interface\\Icons\\Spell_Nature_Cyclone" end
end

function Explorer.SourceText(entry)
    if entry.status == "unknown" then return L("explore.waiting") end
    return L("explore.fraction", entry.done, entry.total, math.floor(100 * entry.done / entry.total))
end

local lower = strlower or string.lower
local function matches(entry, query)
    if query == "" or tostring(entry.id) == query or tostring(entry.map) == query
        or lower(entry.name):find(query, 1, true) then return true end
    for _, place in ipairs(entry.places) do
        if lower(place.name):find(query, 1, true) then return true end
    end
    return false
end

function Explorer.List(_, onlyMissing, query)
    query = lower((query or ""):match("^%s*(.-)%s*$"))
    local rows, counts = {}, {owned = 0, target = 0, complete = 0, total = 0, ready = true}
    for id in pairs(KH.ExplorationData) do
        local entry = Explorer.Zone(id)
        counts.total = counts.total + 1
        if entry.status == "unknown" then
            counts.ready = false
        else
            counts.owned = counts.owned + entry.done
            counts.target = counts.target + entry.total
            if entry.status == "owned" then counts.complete = counts.complete + 1 end
        end
        if (not onlyMissing or entry.status == "missing") and matches(entry, query) then
            rows[#rows + 1] = entry
        end
    end
    table.sort(rows, function(a, b)
        if a.name ~= b.name then return a.name < b.name end
        return a.id < b.id
    end)
    return rows, counts
end

-- Use the selected zone even when the player is elsewhere. Only count sources
-- that we can actually locate. Never change the quest progress denominator.
local sources = {
    {"flights", "flights.tab", KH.Flights},
    {"books", "books.title"}, {"recipes", "recipes.cooking", KH.Cooking},
    {"companions", "pets.tab", KH.Companions, "showPaidCompanions"},
    {"mounts", "mounts.tab", KH.Mounts, "showPaidMounts"},
    {"toys", "toys.tab", KH.Toys, "showPaidToys"}, {"tabards", "tabards.tab", KH.Tabards},
}

function Explorer.LocalGroups(area)
    local map, groups = KH.Adapter.UiMap(area), {}
    local prefs = KronikaAzerothPreferences
    for _, spec in ipairs(sources) do
        local view, title, provider, paid = unpack(spec)
        local entries
        if view == "flights" and map then
            entries = provider.ForMap(map)
        elseif view == "books" then
            entries = map and KH.Books.List("zone", map) or {}
        elseif view == "recipes" then
            local prof = KH.RecipeBook.Selected()
            if KH.RecipeBook.Active(prof) then entries = provider.List(false, false, "", false, true, area, prof) end
        elseif map then
            entries = provider.List(prefs[paid] ~= false, false, "", prefs.collectionAccountWide == true)
        end
        local group = {view = view, title = view == "recipes" and KH.RecipeBook.Name(KH.RecipeBook.Selected()) or L(title), done = 0, total = 0, unknown = 0, rows = {}}
        for _, entry in ipairs(entries or {}) do
            if entry.flight or entry.book or entry.recipe or (entry.point and entry.point.map == map) then
                group.total = group.total + 1
                if entry.status == "owned" or entry.status == "delivered" then
                    group.done = group.done + 1
                else
                    if entry.status ~= "missing" and entry.status ~= "held" then
                        group.unknown = group.unknown + 1
                    end
                    group.rows[#group.rows + 1] = entry
                end
            end
        end
        if group.total > 0 then groups[#groups + 1] = group end
    end
    return groups
end
