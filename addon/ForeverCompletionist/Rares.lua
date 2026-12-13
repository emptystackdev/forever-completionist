local _, KH = ...
local L, A = KH.Locale.Text, KH.Adapter
local R = {}
KH.Rares = R

local current, building, catalog, zones = false, false, {}, {}
local pending = {}
local lower = strlower or string.lower
local function tableOrNil(t)
    if type(t) == "table" then return t end
end

-- Some Forever instances are indexed under their outdoor entrance in Questie.
local instance = {[247032] = 16544} -- Lyn the Ignored, City of Dalaran
-- Questie also lists continent placeholders and the unverified Scarlet
-- Enclave projection. None of these is a usable Forever hunting zone.
local excluded = {[10073] = true, [10074] = true, [10089] = true, [16236] = true}

local function canonicalArea(area)
    if area == 1585 then return 1584 end -- Questie NPC alias for Blackrock Depths
    local route = KH.DungeonRunStages and KH.DungeonRunStages[area]
    if route and area ~= 16985 then return route.area end
    return area
end

local function include(id, read, faction)
    local rank = read(id, "rank")
    if rank ~= 2 and rank ~= 4 then return end
    local friendly = read(id, "friendlyToFaction")
    -- AH also covers neutral wildlife. Only exclude explicit faction allies.
    if (friendly == "A" and faction == "Alliance") or (friendly == "H" and faction == "Horde") then return end
    local area, name = instance[id] or canonicalArea(read(id, "zoneID")), read(id, "name")
    if type(area) ~= "number" or area <= 0 or excluded[area] or type(name) ~= "string" or name == "" then return end
    local zone = zones[area]
    if not zone then
        local dungeon = A.IsDungeon(area)
        if not dungeon and not A.UiMap(area) then return end
        zone = {id = area, name = A.ZoneName(area), dungeon = dungeon, mobs = {}}
        zones[area] = zone
    end
    local mob = {id = id, name = name, area = area, elite = rank == 2,
        min = read(id, "minLevel"), max = read(id, "maxLevel")}
    zone.mobs[#zone.mobs + 1] = mob
    catalog[id] = mob
end

local function saved(id)
    return tableOrNil(KH.settings.rareHistory[id])
end

local function record(id, kind, when)
    local entry = saved(id) or {}
    if entry.kill or entry.journal then return false end
    if kind == "seen" and (entry.seen or entry.manual) then return false end
    entry[kind] = when
    if kind ~= "seen" then entry.manual = nil end
    KH.settings.rareHistory[id] = entry
    return true
end

-- Only a rare kill in this character's dungeon log counts. Never import
-- rareSeen, shared boss lists, inferred clears or ambiguous name matches.
local function recoverJournal()
    local journal = tableOrNil(ForeverDungeonJournalCharacterDB)
    local log = journal and tableOrNil(journal.runLog)
    if not log or not tableOrNil(log.runs) then return end
    local byName = {}
    for id, mob in pairs(catalog) do
        if byName[mob.name] == nil then byName[mob.name] = id else byName[mob.name] = false end
    end
    for _, run in pairs(log.runs) do
        if tableOrNil(run) and tableOrNil(run.kills) then
            for _, k in ipairs(run.kills) do
                if tableOrNil(k) and k.r == 1 and type(k.t) == "number" and k.t > 0 and k.b then
                    local id = tonumber(k.n) or byName[k.b]
                    local mob = catalog[id]
                    local zone = mob and zones[mob.area]
                    local route = mob and KH.DungeonRunStages[mob.area]
                    local dungeon = type(run.dungeon) == "string" and run.dungeon:match("^[^:]+")
                    if zone and zone.dungeon and (dungeon == zone.name or (route and route.name == dungeon))
                        and (tonumber(k.n) or (k.m == k.b and mob.name == k.b)) then
                        record(id, "journal", k.t)
                    end
                end
            end
        end
    end
end

-- Questie preloads its corrected ID map. Read ranks in batches, never
-- decompress thousands of coordinate lists at login or in a combat event.
function R.Start()
    if current or building then return end
    local ids, read = A.RareIndex()
    if not ids or not next(ids) then return end
    KH.settings.rareHistory = tableOrNil(KH.settings.rareHistory) or {}
    local faction = UnitFactionGroup and UnitFactionGroup("player")
    local cursor
    building = true
    local function step()
        for _ = 1, 200 do
            cursor = next(ids, cursor)
            if not cursor then
                building = false
                if not next(catalog) then return end
                current = true
                recoverJournal()
                for id, event in pairs(pending) do
                    if catalog[id] then record(id, event.kind, event.when) end
                end
                pending = {}
                KH.Celebrations.Collection("rares", true)
                KH.RaresChanged()
                return
            end
            include(cursor, read, faction)
        end
        C_Timer.After(.01, step)
    end
    C_Timer.After(0, step)
end

local function secret(v)
    return issecretvalue and issecretvalue(v)
end

local function observe(guid, kind)
    if secret(guid) or type(guid) ~= "string" or not guid:match("^Creature%-") then return end
    local id = C_CreatureInfo and C_CreatureInfo.GetCreatureID and C_CreatureInfo.GetCreatureID(guid)
    if secret(id) then return end
    id = id or tonumber(guid:match("^Creature%-%d+%-%d+%-%d+%-%d+%-(%d+)%-"))
    if not id then return end
    if not current then
        if kind == "kill" or not pending[id] then pending[id] = {kind = kind, when = time()} end
    elseif catalog[id] and record(id, kind, time()) then
        KH.RaresChanged()
    end
end

function R.OnKill(_, guid)
    -- PARTY_KILL provides group credit. UNIT_DIED only reports a nearby death.
    observe(guid, "kill")
end

function R.OnUnit(unit)
    if not current and not building then return end
    if not UnitGUID or not UnitIsDead or secret(unit) or not unit then return end
    local dead = UnitIsDead(unit)
    if secret(dead) or dead then return end
    observe(UnitGUID(unit), "seen")
end

function R.Manual(id)
    if not current or not catalog[id] or InCombatLockdown() then return end
    local entry = saved(id) or {}
    if entry.kill or entry.journal then return end
    if entry.manual then entry.manual = nil else entry.manual = time() end
    if next(entry) then KH.settings.rareHistory[id] = entry else KH.settings.rareHistory[id] = nil end
    KH.RaresChanged()
end

local function accountCount(id)
    local db = tableOrNil(RareScannerDB)
    local global = db and tableOrNil(db.global)
    local counters = global and tableOrNil(global.npc_counters)
    local count = counters and counters[id]
    if type(count) == "number" and count > 0 then return count end
end

local function state(id)
    local entry = saved(id)
    if entry then
        if entry.kill then return "kill", entry.kill end
        if entry.journal then return "journal", entry.journal end
        if entry.manual then return "manual", entry.manual end
    end
    local count = accountCount(id)
    if count then return "account", count end
    if entry and entry.seen then return "seen", entry.seen end
    return "unknown"
end

local confirmed = {kill = true, journal = true, manual = true}
local function matches(mob, query)
    return tostring(mob.id) == query or lower(mob.name):find(query, 1, true)
end

local function snapshot(zone, missing, query)
    local row = {rareZone = true, id = zone.id, name = zone.name, dungeon = zone.dungeon,
        total = #zone.mobs, done = 0, mobs = {}, query = query, onlyMissing = missing}
    local all = not query or query == "" or lower(zone.name):find(query, 1, true)
    for _, mob in ipairs(zone.mobs) do
        local status, value = state(mob.id)
        local done = confirmed[status]
        if done then row.done = row.done + 1 end
        if (not missing or not done) and (all or matches(mob, query)) then
            row.mobs[#row.mobs + 1] = {rare = mob, id = mob.id, name = mob.name, status = status,
                value = value, done = done}
        end
    end
    row.status = row.done == row.total and "owned" or "missing"
    return row
end

function R.Zone(area, missing, query)
    local zone = current and zones[canonicalArea(area)]
    if zone then return snapshot(zone, missing, query) end
end

function R.List(_, missing, query)
    local rows, counts = {}, {ready = current == true, target = 0, owned = 0, total = 0, complete = 0}
    if not current then return rows, counts end
    query = lower((query or ""):match("^%s*#?(.-)%s*$"))
    local here = canonicalArea(A.CurrentZone())
    for area, zone in pairs(zones) do
        local row = snapshot(zone, missing, query)
        counts.total = counts.total + 1
        counts.owned = counts.owned + row.done
        counts.target = counts.target + row.total
        if row.status == "owned" then counts.complete = counts.complete + 1 end
        if #row.mobs > 0 then rows[#rows + 1] = row end
    end
    table.sort(rows, function(a, b)
        if a.id == here or b.id == here then return a.id == here and b.id ~= here end
        if a.name ~= b.name then return a.name < b.name end
        return a.id < b.id
    end)
    return rows, counts
end

function R.SourceText(row)
    if row.rareZone then
        return L("rares.fraction", row.done, row.total, math.floor(100 * row.done / row.total))
    end
    local text = L("rares." .. row.status)
    if row.status == "account" then return text .. "  ·  RareScanner × " .. row.value end
    if row.value and date then text = text .. "  ·  " .. date("%Y-%m-%d", row.value) end
    return text
end

function R.ModelInfo(row)
    if row.rare then return nil, row.id end
end

function R.Level(mob)
    local rank = L(mob.elite and "rares.elite" or "rares.single")
    if not mob.min or mob.min <= 0 then return rank end
    local level = mob.max and mob.max > mob.min and mob.min .. "–" .. mob.max or mob.min
    return "[" .. level .. "] " .. rank
end

-- Use a few widely separated samples. Hundreds of adjacent points can
-- describe a single patrol, not hundreds of distinct spawn locations.
function R.Points(mob)
    local zone = zones[mob.area]
    if zone.dungeon then return A.DungeonEntrance(zone.id, zone.name), true end
    local _, read = A.RareIndex()
    local map, points, candidates = A.UiMap(zone.id), {}, {}
    if not map or not read then return points end
    local function add(p)
        if type(p) ~= "table" then return end
        local x, y = p[1], p[2]
        if type(x) ~= "number" or type(y) ~= "number" or x <= 0 or y <= 0 or x > 100 or y > 100 then return end
        candidates[#candidates + 1] = p
    end
    local spots = (read(mob.id, "spawns") or {})[zone.id]
    for _, point in ipairs(spots or {}) do add(point) end
    local routes = (read(mob.id, "waypoints") or {})[zone.id]
    for _, route in ipairs(routes or {}) do
        if type(route) == "table" then
            for _, point in ipairs(route) do add(point) end
        end
    end
    -- Keep the first known spawn. Each additional pin covers the largest
    -- remaining gap, including the far end of long paths.
    local pick, distances = candidates[1], {}
    while pick and #points < 6 do
        local x, y = pick[1], pick[2]
        points[#points + 1] = {map = map, x = x, y = y, title = mob.name}
        pick = nil
        local best = 16 -- squared distance of four map units
        for i, p in ipairs(candidates) do
            local d = math.min(distances[i] or math.huge, (p[1] - x)^2 + (p[2] - y)^2)
            distances[i] = d
            if d >= best then best, pick = d, p end
        end
    end
    return points, false, routes and next(routes) ~= nil
end
