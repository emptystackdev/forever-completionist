local _, KH = ...
local Journal = {}
KH.BossJournal = Journal

-- A win is personal history, independent of quest credit and of the temporary
-- checklist for the current visit. Keep only the encounter and its timestamp.
local aliases, raids, wings = {["Barrow Deeps"] = "The Barrow Deeps"}, {}, {}
for area, route in pairs(KH.DungeonRunStages) do
    aliases[route.name] = route.name
    for _, name in ipairs(KH.DungeonGuide.JournalNames[area] or {}) do aliases[name] = route.name end
    if route.area == area then wings[route.name] = KH.DungeonGuide.JournalNames[area] or {route.name} end
end
for _, raid in pairs(KH.RaidPrep.raids) do raids[raid.name] = raid end

-- A portrait, a credit and a row in the catalog all refer to the same encounter.
-- Resolve names within an instance, keeping the original saved history intact.
local temple = KH.DungeonRunStages[1477].name
local templeAlias = "The Temple of Atal'Hakkar"
aliases[templeAlias] = temple
local profiles = {}
local function key(name)
    return (name:lower():gsub("’", ""):gsub("[%s%p]", ""))
end
Journal.SearchKey = key

-- A saved ID can use a localized name or a wing name. Only link to a
-- confirmed catalog entry, never create a journal record from a lockout.
function Journal.SavedZone(name, map, isRaid)
    local route = isRaid ~= true and KH.DungeonRunStages[KH.DungeonAreasByInstance[map]]
    local zone = route and route.name or aliases[name] or name
    if isRaid ~= false and raids[zone] then return zone end
    if isRaid ~= true and aliases[zone] then return zone end
end

function Journal.Find(zone, name)
    if not name or not KH.BossData[zone] then return end
    local lookup = profiles[zone]
    if not lookup then
        lookup = {}
        profiles[zone] = lookup
        for _, row in ipairs(KH.BossData[zone]) do
            local info = {name = row[1], npc = row[2], display = row[3], level = row[4], wing = row[5],
                item = row.item, story = row.story or row[2], aliases = row.aliases}
            lookup[key(info.name)] = info
            for _, alias in ipairs(row.aliases or {}) do lookup[key(alias)] = info end
        end
    end
    return lookup[key(name)]
end

function Journal.Identity(zone, name)
    return Journal.Find(zone, name) or key(name)
end

-- A source can name a whole dungeon or a wing. "Excavation Site: Wetlands"
-- is a dungeon in its own right, while both Spires share one journal.
function Journal.FindDrop(source, name)
    if source == templeAlias then source = temple end
    local instance = aliases[source] or source
    local info = Journal.Find(instance, name)
    if info and (info.wing or instance) == source then return info, instance end
end

local function text(value)
    if type(value) == "string" and value:find("%S") then return value end
end

local function validTime(t)
    return type(t) == "number" and t > 0 and t < 32503680000 and t == math.floor(t)
end

local function excluded(entry)
    return entry.runLogHidden or entry.children
end

-- Extra names from the optional addon never change the built-in target.
function Journal.Unrecorded(zone)
    local ns = _G.ForeverDungeonJournal_NS
    local names, seen = {}, {}
    if type(ns) ~= "table" then return names end
    local function add(name)
        if text(name) and not seen[name] and not zone.byName[name] then
            names[#names + 1], seen[name] = name, true
        end
    end
    if zone.raid and type(ns.RAIDS) == "table" then
        for _, raid in ipairs(ns.RAIDS) do
            if type(raid) == "table" and (aliases[raid.page] or raid.page) == zone.name
                and type(raid.bosses) == "table" then
                for _, boss in ipairs(raid.bosses) do add(boss) end
            end
        end
    elseif type(ns.DB) == "table" then
        for _, wing in ipairs(wings[zone.name] or {zone.name}) do
            local dungeon = ns.DB[wing]
            if type(dungeon) == "table" and type(dungeon.bosses) == "table" then
                for _, entry in ipairs(dungeon.bosses) do
                    if type(entry) == "table" and not excluded(entry) then
                        local known = false
                        if type(entry.aliases) == "table" then
                            for _, alias in ipairs(entry.aliases) do
                                if zone.byName[alias] then known = true; break end
                            end
                        end
                        if not known then add(entry.name) end
                    end
                end
            end
        end
    end
    return names
end

-- Keep the optional catalog and recorded names distinct from confirmed wins.
-- Looking at a boss before a run must never create a history entry.
function Journal.Encounters(zone)
    local rows, seen = {}, {}
    local function identity(name)
        return Journal.Identity(zone.name, name)
    end
    for _, boss in ipairs(zone.bosses) do
        rows[#rows + 1] = boss
        seen[identity(boss.name)] = true
    end
    local function append(name)
        local id = identity(name)
        if not seen[id] then
            seen[id] = true
            rows[#rows + 1] = {name = name}
        end
    end
    for _, name in ipairs(Journal.Unrecorded(zone)) do append(name) end
    for _, row in ipairs(KH.BossData[zone.name] or {}) do append(row[1]) end
    return rows
end

-- Build each instance's search data only when needed. A new snapshot after a
-- kill also replaces this index. No query or index is written to saved history.
local function searchIndex(zone)
    if zone.searchIndex then return zone.searchIndex end
    local index = {}
    local instance = key(zone.name)
    if zone.name == temple then instance = instance .. "\n" .. key(templeAlias) end
    for _, row in ipairs(Journal.Encounters(zone)) do
        local info = Journal.Find(zone.name, row.name)
        local fields = {instance, key(row.name)}
        if info then
            fields[#fields + 1] = key(info.name)
            if info.wing then fields[#fields + 1] = key(info.wing) end
            for _, alias in ipairs(info.aliases or {}) do fields[#fields + 1] = key(alias) end
        end
        index[#index + 1] = {instance = zone.name, name = info and info.name or row.name, wins = row.wins,
            npc = info and info.npc, missing = info and not row.wins, text = table.concat(fields, "\n")}
    end
    zone.searchIndex = index
    return index
end

-- While typing, Recent becomes All so even a new character can find a boss.
function Journal.Search(snapshot, view, zone, onlyMissing, query)
    local matches, terms = {}, {}
    for word in query:gmatch("%S+") do
        local term = key(word)
        if term ~= "" then terms[#terms + 1] = term end
    end
    if #terms == 0 then return matches end
    if #terms == 1 and terms[1] == "st" then terms[1] = key(temple) end
    local function include(row)
        if (onlyMissing or view == "missing") and not row.missing then return false end
        for _, term in ipairs(terms) do
            if not row.text:find(term, 1, true) and not (row.npc and row.npc == tonumber(term)) then return false end
        end
        return true
    end
    local function scan(instance)
        for _, row in ipairs(searchIndex(instance)) do
            if include(row) then matches[#matches + 1] = row end
        end
    end
    if zone then
        scan(zone)
    else
        if view ~= "raids" then for _, entry in ipairs(snapshot.dungeons) do scan(entry) end end
        if view ~= "dungeons" then for _, entry in ipairs(snapshot.raids) do scan(entry) end end
    end
    return matches
end

local function compare(a, b)
    if a.t ~= b.t then return a.t < b.t end
    if a.instance ~= b.instance then return a.instance < b.instance end
    return a.boss < b.boss
end

local function importRun(run, history, seen, catalog)
    if type(run) ~= "table" or not text(run.dungeon) or type(run.kills) ~= "table" then return end
    local name = aliases[run.dungeon] or run.dungeon
    local credited, hidden = {}, {}
    local dungeon = type(catalog) == "table" and catalog[run.dungeon]
    if type(dungeon) == "table" and type(dungeon.bosses) == "table" then
        for _, entry in ipairs(dungeon.bosses) do
            if type(entry) == "table" and text(entry.name) and excluded(entry) then
                hidden[entry.name] = true
            end
        end
    end
    for _, kill in ipairs(run.kills) do
        -- FDJ's m is a mob. Exclude inferred partner credits (c) and hidden
        -- adds. A council fight may have several rows with the same b.
        local boss = type(kill) == "table" and text(kill.b)
        if boss and not hidden[boss] and not kill.c and validTime(kill.t) and kill.t < history.since then
            credited[boss] = math.max(credited[boss] or 0, kill.t)
        end
    end
    for boss, t in pairs(credited) do
        local key = name .. "\t" .. boss .. "\t" .. t
        if not seen[key] then
            seen[key] = true
            table.insert(history.wins, {instance = name, boss = boss, t = t, fdj = true,
                wing = name ~= run.dungeon and run.dungeon or nil, raid = raids[name] and true or nil})
        end
    end
end

local cache
function Journal.Start()
    cache = nil
    local h = KH.settings.bossJournal
    if type(h) ~= "table" or type(h.wins) ~= "table" then
        h = {wins = {}}
        KH.settings.bossJournal = h
    end
    if not validTime(h.since) then h.since = time and time() end
    if h.imported or not validTime(h.since) then return end
    -- Never read account-wide encounters or infer kills from a saved raid ID.
    -- If FDJ first becomes available later, keep the original cutoff.
    local db = _G.ForeverDungeonJournalCharacterDB
    local log = type(db) == "table" and db.runLog
    if type(log) ~= "table" or type(log.runs) ~= "table" or not next(log.runs) then return end
    local namespace = _G.ForeverDungeonJournal_NS
    local catalog = type(namespace) == "table" and namespace.DB
    local seen = {}
    for _, run in pairs(log.runs) do importRun(run, h, seen, catalog) end
    table.sort(h.wins, compare)
    h.imported = true
end

function Journal.Record(id, boss)
    local h = KH.settings.bossJournal
    local stamp = time and time()
    if not h or not validTime(stamp) or not GetInstanceInfo then return false end
    local zone, kind, _, _, _, _, _, map = GetInstanceInfo()
    local route = KH.DungeonRunStages[KH.DungeonAreasByInstance[tonumber(map)]]
    if kind ~= "party" and kind ~= "raid" and not (route and (kind == "none" or kind == nil)) then return false end
    local name = route and route.name or aliases[zone] or text(zone)
    if not name then return false end
    id = tonumber(id)
    if id and id <= 0 then id = nil end
    local namespace = _G.ForeverDungeonJournal_NS
    local lookup = type(namespace) == "table" and namespace.RUNLOG_ENCOUNTERS
    local entry = type(lookup) == "table" and lookup[id]
    local wing
    if type(entry) == "table" and aliases[entry[1]] == name then
        boss = text(entry[2]) or boss
        if entry[1] ~= name then wing = entry[1] end
    end
    if not text(boss) then return false end

    -- BOSS_KILL and ENCOUNTER_END can arrive in either order, even across a
    -- reload. Compare against saved results, including the last imported fight.
    local wins = h.wins
    for i = #wins, 1, -1 do
        local last = wins[i]
        if stamp - last.t > 20 then break end
        if last.instance == name and (id and last.id == id
            or Journal.Identity(name, last.boss) == Journal.Identity(name, boss)) then return false end
    end
    wins[#wins + 1] = {instance = name, boss = boss, t = stamp, id = id, wing = wing,
        raid = (raids[name] or kind == "raid" and not route) and true or nil}
    if #wins > 1 and stamp < wins[#wins - 1].t then table.sort(wins, compare) end
    cache = nil
    return true
end

local function recentFirst(a, b)
    if a.last ~= b.last then return a.last > b.last end
    return a.name < b.name
end

function Journal.Snapshot()
    if cache then return cache end
    local h = KH.settings.bossJournal
    local s = {dungeons = {}, raids = {}, byName = {}, recent = {}, unique = 0, imported = 0}
    s.progress = {}
    for _, view in ipairs({"recent", "dungeons", "raids"}) do
        s.progress[view] = {done = 0, total = 0, count = 0}
    end
    local function location(name, raid)
        if s.byName[name] then return s.byName[name] end
        local row = {name = name, bosses = {}, byName = {}, last = 0, count = 0, raid = raid,
            done = 0, total = KH.BossData[name] and #KH.BossData[name] or 0}
        s.byName[name] = row
        table.insert(raid and s.raids or s.dungeons, row)
        return row
    end
    for _, route in pairs(KH.DungeonRunStages) do location(route.name, false) end
    for name in pairs(raids) do location(name, true) end
    for i = #h.wins, 1, -1 do
        local win = h.wins[i]
        local zone = location(win.instance, win.raid)
        zone.count = zone.count + 1
        zone.last = math.max(zone.last, win.t)
        local info = Journal.Find(zone.name, win.boss)
        local name = info and info.name or win.boss
        local boss = zone.byName[name]
        if not boss then
            boss = {name = name, last = win.t, wins = {}}
            zone.byName[name] = boss
            table.insert(zone.bosses, boss)
            s.unique = s.unique + 1
            if info then zone.done = zone.done + 1 end
        end
        zone.byName[win.boss] = boss
        table.insert(boss.wins, win)
        table.insert(s.recent, win)
        if win.fdj then s.imported = s.imported + 1 end
    end
    table.sort(s.dungeons, recentFirst)
    table.sort(s.raids, recentFirst)
    for _, zone in pairs(s.byName) do
        table.sort(zone.bosses, recentFirst)
        for _, scope in ipairs({s.progress.recent, zone.raid and s.progress.raids or s.progress.dungeons}) do
            scope.done, scope.total = scope.done + zone.done, scope.total + zone.total
            scope.count = scope.count + zone.count
        end
    end
    cache = s
    return s
end

-- Keep the scope of the catalog identical to Snapshot. Group the global
-- checklist by instance, with nearly finished runs at the top.
function Journal.Missing(snapshot, instance)
    local zones, rows = {}, {}
    if instance then
        zones[1] = instance
    else
        for _, zone in pairs(snapshot.byName) do
            if zone.done < zone.total then zones[#zones + 1] = zone end
        end
        table.sort(zones, function(a, b)
            local diff = a.done * b.total - b.done * a.total
            if diff ~= 0 then return diff > 0 end
            return a.name < b.name
        end)
    end
    for _, zone in ipairs(zones) do
        for _, row in ipairs(KH.BossData[zone.name] or {}) do
            if not zone.byName[row[1]] then
                rows[#rows + 1] = {instance = zone.name, name = row[1]}
            end
        end
    end
    return rows
end
