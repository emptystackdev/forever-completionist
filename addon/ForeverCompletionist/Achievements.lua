local _, KH = ...
local L = KH.Locale.Text
local Awards = {}
KH.Achievements = Awards

-- Only this character's earned IDs are persisted. Zero means the condition
-- was already met on first observation, not that it was earned today.
local definitions, sources, previous = {}, {}, {}
local worldZones, explored, hunted
local combos = {
    loremaster = {"eastern_all", "kalimdor_all"},
    raid = {"onyxia_1", "brooch_1"},
    knowledge = {"books_all", "quests_1000"},
    chef = {"recipes_50", "exploration_250"},
    keymaster = {"keys_all", "dungeons_10"},
    bookkeys = {"books_10", "keys_5"},
    picnic = {"recipes_10", "companions_5"},
    forever = {"quests_all", "loremaster_all", "dungeons_all", "collections_all", "cities_all", "raid_all"},
}
local collections = {"books", "companions", "mounts", "toys", "recipes", "tabards", "keys", "exploration", "rares", "flights"}
local shared = {companions = true, mounts = true, toys = true, tabards = true}
for i, spec in ipairs(KH.AchievementCatalog) do
    local category, metric, threshold, points, icon, unique = unpack(spec)
    local id = metric .. "_" .. (threshold == 0 and "all" or threshold)
    definitions[i] = {id = id, category = category, metric = metric, points = points,
        threshold = threshold, index = i, icon = "Interface\\Icons\\" .. icon,
        description = "aw.how." .. (unique and id or metric)}
end

local function earnedIDs()
    local s = KH.settings
    if type(s.achievements) ~= "table" then s.achievements = {} end
    return s.achievements
end

local function measure(key, done, total, details)
    if done == nil or (total and (total <= 0 or done > total)) then sources[key] = nil; return end
    sources[key] = {done = done, total = total, details = details}
end

local function entry(name, done, total, view, item)
    return {name = name, done = done, total = total, view = view, item = item}
end

local function zoneSet(key, list)
    local done = 0
    for _, row in ipairs(list) do
        if row.done and row.done == row.total then done = done + 1 end
    end
    measure(key, done, #list, list)
end

local function completeZones()
    local list = {}
    if worldZones and explored and hunted then
        for id, zone in pairs(worldZones) do
            local map, rare = explored[zone.map], hunted[id]
            -- Only compare three independent lists for the same outdoor zone.
            if map and rare then
                local q = zone.done == zone.total
                local n = (q and 1 or 0) + (map.complete and 1 or 0) + (rare.complete and 1 or 0)
                local missing = {}
                if not q then missing[#missing + 1] = L("aw.quest") end
                if not map.complete then missing[#missing + 1] = L("explore.title") end
                if not rare.complete then missing[#missing + 1] = L("rares.tab") end
                local row = entry(zone.name, n, 3, "world", id)
                if q and not map.complete then row.view, row.item = "exploration", map.item
                elseif q and not rare.complete then row.view, row.item = "rares", rare.item end
                row.missing = table.concat(missing, ", ")
                list[#list + 1] = row
            end
        end
    end
    zoneSet("perfect", list)
end

-- Apply the same eligibility rules to unlocks, points, and the list of goals.
-- Earned IDs stay saved across a profession change, even while out of scope.
local cooking, largest, workshops = nil, 0, 0
local function eligible(def)
    local key = def.metric
    if key == "recipes" or key == "chef" or key == "picnic" then return cooking end
    if key == "trade" then return largest >= def.threshold end
    if key == "workshop" then return workshops >= def.threshold end
    return true
end

local function target(def, src)
    if def.threshold > 0 then return def.threshold end
    return src and src.total
end

-- Dependencies precede their medals in the catalog. An unavailable source is
-- never treated as an empty completed set. Changes to a filter or denominator
-- alone cannot create a dated unlock or a banner.
local function evaluate(silent, announce)
    local earned, fresh, first, count, points = earnedIDs(), {}, nil, 0, 0
    for _, def in ipairs(definitions) do
        local key = def.metric
        if combos[key] then
            local list = {}
            for _, id in ipairs(combos[key]) do
                local step = entry(L("aw." .. id), earned[id] and 1 or 0, 1)
                step.achievement = id
                list[#list + 1] = step
            end
            zoneSet(key, list)
        end
        local src = sources[key]
        local goal = target(def, src)
        if eligible(def) and src and goal and src.done >= goal and not earned[def.id] then
            local old = previous[key]
            local live = not silent and old and old.total == src.total and old.done < goal
            if combos[key] then
                -- The last prerequisite may arrive from a delayed journal read.
                live = false
                for _, id in ipairs(combos[key]) do if fresh[id] then live = true end end
            end
            earned[def.id] = live and time and time() or 0
            if live then
                fresh[def.id] = true
                first, count, points = first or def, count + 1, points + def.points
            end
        end
    end
    if first then
        local name = L("aw." .. first.id)
        if count > 1 then name = name .. "  (+" .. (count - 1) .. ")" end
        local notify = announce or KH.Celebrations.Achievement
        notify(name, first.icon, points)
    end
    previous = {}
    for key, src in pairs(sources) do previous[key] = src end
    local host = KH.UI.chronicle
    if host and host.achievements and host.achievements:IsVisible() then
        KH.AchievementPanel.Render(host.achievements)
    end
    return fresh
end

-- Match the journal's built-in catalog, including its wing and council aliases.
-- Snapshot.unique also counts non-catalog names, so it is not a medal counter.
local plagueBosses = {
    {"Stratholme", "Balnazzar"},
    {"Stratholme", "Baron Rivendare"},
    {"Scholomance", "Darkmaster Gandling"},
}

local function encounter(zone, name, done, total)
    local step = entry(zone.name, done, total, "encounter", {instance = zone.name, boss = name})
    if name then
        local info = KH.BossJournal.Find(zone.name, name)
        step.name, step.display = name .. "  ·  " .. zone.name, info and info.display
    else
        step.display = KH.BossData[zone.name][1][3]
    end
    return step
end

function Awards.Bosses(silent)
    local snapshot = KH.BossJournal.Snapshot()
    local all, dungeons, raids, plague = {}, {}, {}, {}
    for _, zone in pairs(snapshot.byName) do
        if zone.total > 0 then
            local catalog = KH.BossData[zone.name]
            local boss
            if zone.done + 1 == zone.total then
                for _, row in ipairs(catalog) do
                    if not zone.byName[row[1]] then boss = row[1]; break end
                end
            elseif zone.total == 1 then
                boss = catalog[1][1]
            end
            local step = encounter(zone, boss, zone.done, zone.total)
            local scope = zone.raid and raids or dungeons
            scope[#scope + 1], all[#all + 1] = step, step
        end
    end
    for _, target in ipairs(plagueBosses) do
        local zone, name = snapshot.byName[target[1]], target[2]
        if zone and KH.BossJournal.Find(zone.name, name) then
            plague[#plague + 1] = encounter(zone, name, zone.byName[name] and 1 or 0, 1)
        end
    end
    local totals = snapshot.progress
    measure("bosses", totals.recent.done, totals.recent.total, all)
    measure("raidBoss", totals.raids.done, totals.raids.total, raids)
    zoneSet("clears", dungeons)
    if #plague == #plagueBosses then zoneSet("plaguelands", plague) end
    evaluate(silent)
end

function Awards.Discoveries(liveEntry)
    local steps = {}
    for _, secret in ipairs(KH.Secrets.Tracked()) do
        local row = entry(secret.name, secret.found and 1 or 0, 1, "discovery", secret.item)
        row.icon = secret.item.art
        steps[#steps + 1] = row
    end
    zoneSet("discoveries", steps)
    -- One discovery produces one notification, even when it also awards points.
    local medal
    evaluate(not liveEntry, function(name, icon, points)
        medal = {name = name, icon = icon, points = points}
    end)
    if liveEntry then
        local progress = sources.discoveries
        KH.Celebrations.Discovery(liveEntry.name, liveEntry.art, progress.done, progress.total, medal)
    end
end

local function collectionTotals()
    -- Do not accidentally award the meta while the skill list is loading.
    if cooking == nil then sources.collections = nil; return end
    local completed, detail = 0, {}
    for _, key in ipairs(collections) do
        if key ~= "recipes" or cooking then
            local src = sources[key]
            local label = key == "companions" and "pets.tab" or key == "books" and "books.title"
                or key == "recipes" and "recipes.cooking" or key == "exploration" and "explore.title" or key .. ".tab"
            local step = entry(L(label), src and src.done, src and src.total)
            step.collection = key
            detail[#detail + 1] = step
            if src and src.total and src.done == src.total then completed = completed + 1 end
        end
    end
    measure("collections", completed, #detail, detail)
end

-- The collection accepts manual marks. A medal requires a recorded kill.
function Awards.CountsForRareMedal(status)
    return status == "kill" or status == "journal"
end

-- The achievement totals use the character's faction and exclude shop-only
-- entries regardless of the account-wide and paid toggles on collection lists.
function Awards.Collection(view, rows, done, total, silent)
    if view == "recipes" and not cooking then return end
    if shared[view] then
        local collection = KH.UI.collections[view]
        local prefs = KronikaAzerothPreferences
        if prefs.collectionAccountWide or prefs[collection.paidPreference] ~= false then
            local counts
            rows, counts = collection.provider.List(false, false, "", false)
            done, total = counts.ready and counts.owned or nil, counts.target
        end
    end
    local list = {}
    if view == "sets" then
        local confirmed = 0
        for _, row in ipairs(rows or {}) do
            if row.status == "owned" then confirmed = confirmed + 1 end
            list[#list + 1] = entry(row.name, row.unknown == 0 and row.done or nil, row.total, view, row)
        end
        -- A different set may still be loading. Credit confirmed milestones quietly.
        if not done and confirmed > 0 then done, silent = confirmed, true end
    elseif view == "flights" then
        local west, east = {}, {}
        for _, row in ipairs(rows or {}) do
            local group = row.continent == 1414 and west or east
            local count = row.status ~= "unknown" and (row.status == "owned" and 1 or 0) or nil
            local r = entry(row.name, count, 1, view, row)
            group[#group + 1], list[#list + 1] = r, r
        end
        zoneSet("westFlights", west)
        zoneSet("eastFlights", east)
    elseif view == "exploration" then
        explored = {}
        for _, row in ipairs(rows or {}) do
            if row.status ~= "unknown" and row.total > 0 then
                explored[row.map] = {complete = row.done == row.total, item = row}
                list[#list + 1] = entry(row.name, row.done, row.total, view, row)
            end
        end
    elseif view == "rares" then
        hunted = {}
        local outdoor = {}
        if done then
            done = 0
            for _, row in ipairs(rows) do
                local kills = 0
                for _, mob in ipairs(row.mobs) do
                    if Awards.CountsForRareMedal(mob.status) then kills = kills + 1 end
                end
                done = done + kills
                local r = entry(row.name, kills, row.total, view, row)
                list[#list + 1] = r
                if not row.dungeon and row.total > 0 then
                    hunted[row.id] = {complete = kills == row.total, item = row}
                    outdoor[#outdoor + 1] = r
                end
            end
        end
        zoneSet("hunting", outdoor)
    else
        for _, row in ipairs(rows or {}) do
            if row.name and row.status ~= "unverified" and row.status ~= "unknown" then
                list[#list + 1] = entry(row.name, (row.status == "owned" or row.status == "delivered") and 1 or 0, 1, view, row)
            end
        end
    end
    measure(view, done or nil, total, list)
    if view == "exploration" or view == "rares" then completeZones() end
    collectionTotals()
    local fresh = evaluate(silent or not previous[view])
    return fresh[view .. "_all"]
end

-- Cooking has its own series. Other trades only contribute reachable thresholds.
-- Trade milestones use learned spells, never purchased items or other characters.
function Awards.Professions(book, silent)
    cooking, largest, workshops = book.Active(185), 0, 0
    if not cooking then sources.recipes = nil end
    local best, broad, lines = 0, 0, {}
    for _, prof in ipairs(book.order) do
        if prof ~= 185 and book.Active(prof) then
            local known, total, checked = book.Count(prof)
            largest = math.max(largest, total)
            if total >= 50 then workshops = workshops + 1 end
            if checked > 0 then
                best = math.max(best, known)
                if known >= 50 then broad = broad + 1 end
            end
            lines[#lines + 1] = entry(book.Name(prof), checked > 0 and known or nil, total, "profession", prof)
        end
    end
    measure("trade", best, nil, lines)
    measure("workshop", broad, nil, lines)
    collectionTotals()
    evaluate(silent)
end

local function criteria(def, src)
    if not src or not src.details then return end
    if def.metric ~= "trade" and def.metric ~= "workshop" then return src.details end
    local threshold = def.metric == "trade" and def.threshold or 50
    local steps = {}
    for _, row in ipairs(src.details) do
        if row.total >= threshold then
            steps[#steps + 1] = entry(row.name, row.done and math.min(row.done, threshold), threshold, row.view, row.item)
        end
    end
    return steps
end

function Awards.Reputations(silent)
    local side = UnitFactionGroup and UnitFactionGroup("player")
    if side ~= "Horde" and side ~= "Alliance" then return end
    local guides, others = KH.Reputations.List()
    local friendly, revered, exalted, cities = 0, 0, 0, {}
    local details = {}
    for _, group in ipairs({guides, others}) do
        for _, row in ipairs(group) do
            local n = row.rank
            if n then
                if n >= 5 then friendly = friendly + 1 end
                if n >= 7 then revered = revered + 1 end
                if n == 8 then exalted = exalted + 1 end
                details[#details + 1] = entry(row.name, n, 8)
            end
            if row.guide and row.guide.group == "cities" then
                cities[#cities + 1] = entry(row.name, n, 8)
            end
        end
    end
    if #details == 0 then return end
    measure("friendly", friendly)
    measure("revered", revered)
    measure("exalted", exalted, nil, details)
    zoneSet("cities", cities)
    evaluate(silent)
end

local homeAreas = {Dwarf = 1, Gnome = 1, Human = 12, NightElf = 141, Orc = 14,
    Troll = 14, Tauren = 215, Scourge = 85, Skyborne = 16593}
local pendingHome, pendingQuest, lastMode
function Awards.TurnIn(id)
    pendingQuest = true
    local race = UnitRace and select(2, UnitRace("player"))
    local area = homeAreas[race]
    local zone = worldZones and worldZones[area]
    if zone and zone.done < zone.total and UnitLevel("player") >= 60 and id then
        pendingHome = pendingHome or {area = area, ids = {}, total = zone.total}
        pendingHome.ids[id] = true
    end
    local d = KH.settings.statistics
    measure("best", d.best.count)
    measure("streak", d.longest)
    evaluate(false)
end

-- Map each dated hand-in to at most one outdoor quest zone. Rebuild only
-- after a history import, then append newly recorded turn-ins incrementally.
local busy, liveCount, historySize = {}, 0, -1
local function busyDay(summary, stats)
    if earnedIDs().busy_1 then return end
    local archive = stats.archive
    local size = #archive.questie + #(archive.rested or {})
    if historySize == size and liveCount == #archive.live then return end
    local zoneByID = {}
    for _, q in ipairs(summary.rows or {}) do
        if worldZones[q.zoneOrSort] then zoneByID[q.id] = q.zoneOrSort end
    end
    local function record(row)
        local area = zoneByID[row.id]
        local key = row.day or (row.stamp and date("%Y-%m-%d", row.stamp):sub(1, 10))
        if not area or not key then return end
        local b = busy[key] or {count = 0, zones = 0}
        busy[key] = b
        b.count = b.count + 1
        if not b[area] then b[area] = true; b.zones = b.zones + 1 end
    end
    if size ~= historySize or liveCount > #archive.live then
        busy, historySize, liveCount = {}, size, 0
        for _, row in ipairs(archive.questie) do record(row) end
        for _, row in ipairs(archive.rested or {}) do record(row) end
    end
    for i = liveCount + 1, #archive.live do record(archive.live[i]) end
    liveCount = #archive.live
    local best, score = nil, -1
    for _, day in pairs(busy) do
        local value = math.min(day.count, 25) / 25 + math.min(day.zones, 3) / 3
        if value > score then score, best = value, day end
    end
    measure("busy", score >= 2 and 1 or 0, 1, {
        entry(L("aw.quest"), best and math.min(best.count, 25) or 0, 25),
        entry(L("album.zones"), best and math.min(best.zones, 3) or 0, 3),
    })
end

function Awards.History()
    local d = KH.settings.statistics
    measure("best", d.best.count)
    measure("streak", d.longest)
    historySize = -1
    evaluate(true)
end

function Awards.Quests(summary)
    if not summary or not summary.loaded or (summary.unknown or 0) ~= 0 or not summary.total or summary.total <= 0 then return end
    local areas, groups = {}, {world = {}, dungeons = {}, eastern = {}, kalimdor = {}}
    for _, zone in ipairs(summary.zones or {}) do
        local group = groups[zone.category]
        if group and zone.total > 0 then
            if zone.loaded == false or (zone.unknown or 0) > 0 then return end
            local r = entry(zone.zoneName, zone.done, zone.total, zone.category, zone.zoneID)
            group[#group + 1] = r
            if zone.category == "world" then
                r.map = KH.Adapter.UiMap(zone.zoneID)
                areas[zone.zoneID] = r
                local continent = groups[zone.continent]
                if continent then continent[#continent + 1] = r end
            end
        end
    end
    local mode = summary.ultraCompletionist == true
    local silent = not pendingQuest or mode ~= lastMode
    if pendingHome then
        local z = areas[pendingHome.area]
        if z and not silent and z.done == z.total and z.total == pendingHome.total then
            local index = KH.Adapter.Index()
            local ids = index and index[pendingHome.area] or {}
            for _, q in ipairs(summary.rows or {}) do
                if pendingHome.ids[q.id] and ids[q.id] and q.group == "main" and q.progressStatus == "done" then
                    measure("home", 1, 1)
                    break
                end
            end
        end
        pendingHome = nil
    end
    if not sources.home then measure("home", 0, 1) end
    pendingQuest, lastMode, worldZones = false, mode, areas
    measure("quests", summary.done, summary.total)
    for key, list in pairs(groups) do zoneSet(key, list) end
    completeZones()
    busyDay(summary, KH.settings.statistics)
    local side = UnitFactionGroup and UnitFactionGroup("player")
    local route = KH.RaidPrep.routes[side]
    if route and summary.raidFlags then
        measure("onyxia", summary.raidFlags[route.stages[#route.stages]] and 1 or 0, 1)
        measure("brooch", summary.raidFlags[97252] and 1 or 0, 1)
    end
    evaluate(silent)
end

function Awards.Read()
    local visible = {}
    for _, def in ipairs(definitions) do
        if eligible(def) then visible[#visible + 1] = def end
    end
    local result = {points = 0, maximum = 0, earned = 0, total = #visible, categories = {}, rows = {}, byID = {}}
    local earned = earnedIDs()
    for i, def in ipairs(visible) do
        local dateEarned = earned[def.id]
        local hidden = def.category == "hidden" and not dateEarned
        local src = sources[def.metric]
        local goal = target(def, src)
        local done = src and goal and math.min(src.done, goal) or nil
        local group = result.categories[def.category] or {done = 0, total = 0}
        result.categories[def.category] = group
        result.maximum = result.maximum + def.points
        group.total = group.total + 1
        if dateEarned then
            result.points, result.earned = result.points + def.points, result.earned + 1
            group.done = group.done + 1
        end
        result.rows[i] = {id = def.id, index = i, category = def.category, metric = def.metric,
            points = def.points, earned = dateEarned, hidden = hidden,
            name = hidden and L("aw.secret") or L("aw." .. def.id),
            description = hidden and L("aw.locked") or L(def.description, def.threshold),
            icon = hidden and "Interface\\Icons\\INV_Misc_QuestionMark" or def.icon,
            done = not hidden and done or nil, total = not hidden and goal or nil,
            ratio = dateEarned and 1 or (not hidden and done and done / goal or 0),
            details = not hidden and criteria(def, src) or nil}
        result.byID[def.id] = result.rows[i]
    end
    return result
end
