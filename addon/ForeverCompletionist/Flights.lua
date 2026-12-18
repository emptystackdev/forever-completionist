local _, KH = ...
local L = KH.Locale.Text
local F = {}
KH.Flights = F

local lower = strlower or string.lower
local catalog, byName, localized, points = {}, {}, {}, {}
local history, side
local function tableOrEmpty(v) return type(v) == "table" and v or {} end
local function readable(v) return not issecretvalue or not issecretvalue(v) end

-- World map nodes are a catalog. On Forever their discovery flags can refer to
-- another character or appear unlocked for everyone. Only use names/positions.
local function nodes(map)
    if C_TaxiMap and type(C_TaxiMap.GetTaxiNodesForMap) == "function" then
        local ok, result = pcall(C_TaxiMap.GetTaxiNodesForMap, map)
        if ok and readable(result) then return tableOrEmpty(result) end
    end
    return {}
end

local function index(name, id)
    local key = lower(name)
    if byName[key] == nil then byName[key] = id
    elseif byName[key] ~= id then byName[key] = false end
end

local function localNames()
    for _, map in ipairs({1414, 1415}) do
        for _, n in pairs(nodes(map)) do
            if type(n) == "table" and readable(n.nodeID) and catalog[n.nodeID]
                and readable(n.name) and type(n.name) == "string" and n.name ~= "" then
                localized[n.nodeID] = n.name
                index(n.name, n.nodeID)
            end
        end
    end
end

-- These globals are per-character SavedVariables. Do not consult account
-- travel times, guide routes, flight forecasts or account-wide map flags.
local function import()
    local om = tableOrEmpty(tableOrEmpty(OpenMapCharDB).worldmap)
    local fdj = tableOrEmpty(ForeverDungeonJournalCharacterDB)
    local rxp = tableOrEmpty(tableOrEmpty(RXPCData).flightPaths)
    local changed = false
    local function remember(id, source)
        local old = history[id]
        if old == "live" or old == "distant" or old == "both" or old == source then return end
        if (old == "journal" or old == "map") and source == "guide" then return end
        history[id] = (old == "journal" or old == "map") and "both" or source
        changed = true
    end
    local function readNames(list, source)
        for name, known in pairs(tableOrEmpty(list)) do
            local id = type(name) == "string" and byName[lower(name)]
            if id and known == true then remember(id, source) end
        end
    end
    if om.flightsKnownV == 2 then readNames(om.flightsKnown, "map") end
    if fdj.flightPointsVersion == 2 then readNames(fdj.flightPoints, "journal") end
    -- RestedXP can also record a guide step near a flight master. Treat a
    -- matching ID and name as a hint only, never award a medal on that alone.
    for id, name in pairs(rxp) do
        if catalog[id] and type(name) == "string" and byName[lower(name)] == id then remember(id, "guide") end
    end
    return changed
end

function F.Start()
    local faction = UnitFactionGroup and UnitFactionGroup("player")
    local current = faction == "Alliance" and 1 or faction == "Horde" and 2
    if not current or not KH.settings then return end
    if side ~= current or history ~= KH.settings.flightHistory then
        side = current
        history = tableOrEmpty(KH.settings.flightHistory)
        KH.settings.flightHistory = history
        catalog, byName, localized, points = {}, {}, {}, {}
        for id, n in pairs(KH.FlightData) do
            if n[4] == current or n[4] == 3 then
                catalog[id] = n
                index(n[1], id)
            end
        end
    end
    localNames()
    return import()
end

local confirmed = {live = true, map = true, journal = true, both = true}
local function observed()
    local seen = {}
    for id, node in pairs(catalog) do
        if confirmed[history[id]] then seen[node[3]] = true end
    end
    return seen
end

-- A slot index is local to this taxi window, not the persistent TaxiNodes
-- ID. A through-stop can share a name with a reachable node in the same scan.
function F.Scan()
    if not history then F.Start() end
    if not history or not (NumTaxiNodes and TaxiNodeName and TaxiNodeGetType) then return end
    local ok, count = pcall(NumTaxiNodes)
    if not ok or not readable(count) or type(count) ~= "number" or count < 1 then return end
    local seen, scan, current = observed(), {}, nil
    for i = 1, count do
        local gotName, name = pcall(TaxiNodeName, i)
        local gotType, kind = pcall(TaxiNodeGetType, i)
        if gotName and gotType and readable(name) and readable(kind) and type(name) == "string" then
            local id = byName[lower(name)]
            if id then
                if kind == "CURRENT" or kind == "REACHABLE" then
                    scan[id] = "live"
                    if kind == "CURRENT" then current = catalog[id][3] end
                elseif kind == "DISTANT" and not scan[id] then
                    scan[id] = "distant"
                end
            end
        end
    end
    -- Ignore incomplete, special or instance-only transport maps.
    if not current then return end
    local changed = false
    for id, status in pairs(scan) do
        if catalog[id][3] == current and history[id] ~= status then
            history[id], changed = status, true
        end
    end
    return changed, not seen[current]
end

local function coordinates(map, n, id)
    for _, info in pairs(nodes(map)) do
        if type(info) == "table" and readable(info.nodeID) and info.nodeID == id and info.position then
            local p = info.position
            local x, y = p.x, p.y
            if p.GetXY then x, y = p:GetXY() end
            if x and y and x > 0 and x < 1 and y > 0 and y < 1 then return x, y end
        end
    end
    if not (C_Map and C_Map.GetWorldPosFromMapPos and CreateVector2D) then return end
    local c, nw = C_Map.GetWorldPosFromMapPos(map, CreateVector2D(0, 0))
    local other, se = C_Map.GetWorldPosFromMapPos(map, CreateVector2D(1, 1))
    local world = n[3] == 1414 and 1 or 0
    if not nw or not se or c ~= other or c ~= world then return end
    local top, left = nw:GetXY()
    local bottom, right = se:GetXY()
    if left == right or top == bottom then return end
    return (n[6] - left) / (right - left), (n[5] - top) / (bottom - top)
end

function F.Point(id)
    local n = catalog[id]
    if not n then return end
    if points[id] then return points[id] end
    local ok, x, y = pcall(coordinates, n[2], n, id)
    if ok and x and y and x > 0 and y > 0 and x < 1 and y < 1 then
        points[id] = {map = n[2], continent = n[3], x = x * 100, y = y * 100, title = localized[id] or n[1]}
        return points[id]
    end
end

function F.Continent(map)
    return L(map == 1414 and "flights.kalimdor" or "flights.eastern")
end

function F.SourceText(row)
    return L("flights.source." .. row.source)
end

function F.Label(row)
    return F.Continent(row.continent) .. "  ·  " .. L("flights." .. row.status)
end

local function flightRow(id, n, seen)
    local value = history[id]
    local status = confirmed[value] and "owned" or value == "guide" and "unknown"
        or (seen[n[3]] or value == "distant") and "missing" or "unknown"
    local source = confirmed[value] and value or value == "guide" and "guide" or status
    return {id = id, name = localized[id] or n[1], map = n[2], continent = n[3],
        flight = true, status = status, source = source}
end

function F.Get(id)
    if catalog[id] then return flightRow(id, catalog[id], observed()) end
end

-- A route in the catalog is not proof of an unlock. Shared hubs can offer
-- different destinations to each faction, even when the names are identical.
function F.Connections(id)
    local rows = {}
    if not catalog[id] then return rows end
    local seen = observed()
    for _, dest in ipairs(KH.FlightRoutes[id] or {}) do
        local n = catalog[dest]
        if n and n[3] == catalog[id][3] then rows[#rows + 1] = flightRow(dest, n, seen) end
    end
    table.sort(rows, function(a, b)
        if (a.status == "owned") ~= (b.status == "owned") then return a.status == "owned" end
        return a.name < b.name
    end)
    return rows
end

local function list(onlyMissing, query, map, filter)
    if not history then F.Start() end
    local rows, counts = {}, {target = 0, owned = 0, unknown = 0}
    counts.kalimdor, counts.eastern = {done = 0, total = 0, unknown = 0}, {done = 0, total = 0, unknown = 0}
    local seen = observed()
    query = lower((query or ""):match("^%s*(.-)%s*$"))
    for id, n in pairs(catalog) do
        if not map or map == n[2] then
            local row = flightRow(id, n, seen)
            local continent = row.continent
            local group = continent == 1414 and counts.kalimdor or counts.eastern
            group.total, counts.target = group.total + 1, counts.target + 1
            if row.status == "owned" then group.done, counts.owned = group.done + 1, counts.owned + 1 end
            if row.status == "unknown" then group.unknown, counts.unknown = group.unknown + 1, counts.unknown + 1 end
            if (not filter or filter == continent) and (not onlyMissing or row.status == "missing")
                and (query == "" or tostring(id) == query
                or lower(row.name):find(query, 1, true) or lower(n[1]):find(query, 1, true)
                or lower(F.Continent(continent)):find(query, 1, true)
                or lower(KH.Books.ZoneName(n[2])):find(query, 1, true)) then
                rows[#rows + 1] = row
            end
        end
    end
    local order = {missing = 1, unknown = 2, owned = 3}
    table.sort(rows, function(a, b)
        if a.status ~= b.status then return order[a.status] < order[b.status] end
        if a.continent ~= b.continent then return a.continent < b.continent end
        return a.name < b.name
    end)
    counts.ready = counts.target > counts.unknown
    counts.total = counts.target
    return rows, counts
end

function F.List(_, onlyMissing, query, accountWide, continent)
    -- Filters narrow the visible list only. Progress always covers both continents.
    return list(onlyMissing, query, nil, continent)
end

function F.ForMap(map)
    return list(false, "", map)
end
