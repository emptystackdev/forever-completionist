local _, KH = ...
local Journal, Sets, Book = KH.BossJournal, KH.GearSets, KH.RecipeBook
local Loot = {}
KH.BossLoot = Loot

local encounters, byBoss, byScroll = {}, {}, {}
local function encounter(instance, info)
    if not byBoss[info] then
        byBoss[info] = {instance = instance, info = info, pieces = {}, recipes = KH.BossRecipeDrops[info.npc],
            faction = KH.BossLootFaction[info.npc]}
    end
    return byBoss[info]
end

-- Reuse the wardrobe's sources. An upgrade requiring a dungeon piece is
-- not itself a drop. Never assign a zone-wide trash drop to an encounter.
for _, set in ipairs(KH.GearCatalog) do
    if set.kind == "dungeon" or set.kind == "t0" then
        for slot, item in ipairs(set.items) do
            local drops = KH.GearDrops[item] or {}
            for i = 2, #drops do
                local zone, name = unpack(drops[i])
                local info, instance = Journal.FindDrop(zone, name)
                if info then
                    local boss = encounter(instance, info)
                    boss.pieces[#boss.pieces + 1] = {set = set, slot = slot, item = item}
                end
            end
        end
    end
end

-- Alphabetical dungeons, then the encounter order used by the journal.
-- Shared scrolls need every source on the recipe card, in that same order.
local instances = {}
for name in pairs(KH.BossData) do instances[#instances + 1] = name end
table.sort(instances)
for _, instance in ipairs(instances) do
    for _, row in ipairs(KH.BossData[instance]) do
        local info = Journal.Find(instance, row[1])
        local boss = byBoss[info]
        if KH.BossRecipeDrops[info.npc] then boss = encounter(instance, info) end
        if boss then
            encounters[#encounters + 1] = boss
            for _, item in ipairs(boss.recipes or {}) do
                local sources = byScroll[item] or {}
                sources[#sources + 1] = boss
                byScroll[item] = sources
            end
        end
    end
end

function Loot.RecipeSources(item, faction)
    local sources = {}
    for _, boss in ipairs(byScroll[item] or {}) do
        if not boss.faction or boss.faction == faction then
            sources[#sources + 1] = boss
        end
    end
    return sources
end

local key = Journal.SearchKey
local function matches(boss, entry, terms)
    if not terms then return true end
    if #terms == 0 then return false end
    local info = boss.info
    local text = key(table.concat({boss.instance, info.wing or "", info.name, entry.name, entry.group,
        table.concat(info.aliases or {}, " ")}, "\n"))
    for _, term in ipairs(terms) do
        local id = tonumber(term)
        if not (id and (id == info.npc or id == entry.item or id == entry.id))
            and not text:find(term, 1, true) then return false end
    end
    return true
end

-- Only source relationships are static. A read never records a victory,
-- learns a recipe or writes to the wardrobe. Cache shared drops for one pass.
local function reader(query)
    local cls = UnitClass and select(2, UnitClass("player"))
    local faction = UnitFactionGroup and UnitFactionGroup("player")
    local cache, terms = {}, nil
    if query and query:find("%S") then
        terms = {}
        for word in query:gmatch("%S+") do
            local term = key(word)
            if term ~= "" then terms[#terms + 1] = term end
        end
    end
    local counted = {}
    local state = {pending = {}, done = 0, total = 0, unknown = 0}
    local function read(boss, includeOthers)
        local row = {instance = boss.instance, info = boss.info, missing = {}, pending = {}}
        local others = includeOthers and terms and {}
        local function pending(source)
            row.pending[source], state.pending[source] = true, true
        end
        if boss.faction and boss.faction ~= faction then
            if not faction then pending("player") end
            return row
        end
        local function include(entry)
            row.eligible, state.eligible = true, true
            -- One collection slot can have several sources. A search filters
            -- the boss rows, never the character's collection progress.
            if not counted[entry.item] then
                counted[entry.item] = true
                state.total = state.total + 1
                if entry.status == "owned" then state.done = state.done + 1 end
                if entry.status == "unknown" then state.unknown = state.unknown + 1 end
            end
            if entry.status == "unknown" then
                pending(entry.profession or "sets")
            elseif entry.status == "missing" then
                local list = matches(boss, entry, terms) and row.missing or others
                if list then list[#list + 1] = entry end
            end
        end
        for _, ref in ipairs(boss.pieces) do
            if not cls then
                pending("player")
            elseif Sets.Eligible(ref.set, cls, faction) then
                if not cache[ref.item] then
                    local piece = Sets.Piece(ref.set, ref.slot)
                    if piece.status == "unknown" then Sets.Request(ref.item) end
                    cache[ref.item] = {gearSet = ref.set, item = ref.item, name = piece.name,
                        status = piece.status, group = ref.set.name}
                end
                include(cache[ref.item])
            end
        end
        for _, item in ipairs(boss.recipes or {}) do
            -- A scroll may drop from many bosses. Read its status once per
            -- refresh, including negative results for inactive professions.
            if cache[item] == nil then
                local id = Book.ForScroll(item)
                local data = Book.Lookup(id)
                local prof = data.profession or 185
                local active = Book.Active(prof)
                if active then
                    cache[item] = {id = id, recipe = data, profession = prof, item = item,
                        name = Book.Title(id, data), group = Book.Name(prof), status = Book.Status(id, data)}
                elseif active == false then
                    cache[item] = false
                end
            end
            if cache[item] == nil then
                pending("player")
            elseif cache[item] then
                include(cache[item])
            end
        end
        -- On a boss card, keep matching drops first without hiding alternatives.
        if others then
            for _, entry in ipairs(others) do row.missing[#row.missing + 1] = entry end
        end
        return row
    end
    return read, state
end

function Loot.Reviewed(instance, name)
    return byBoss[Journal.Find(instance, name)]
end

function Loot.ForBoss(instance, name, query)
    local boss = Loot.Reviewed(instance, name)
    if not boss then return end
    local read = reader(query)
    local row = read(boss, true)
    if row.eligible or next(row.pending) then return row end
end

-- Read just the stops on this wing. A stop may name a boss and a quest
-- object, or two bosses sharing a drop. Only journal names in this instance
-- qualify. The display ID can belong to several different encounters.
function Loot.ForRoute(instance, stages)
    local read = reader()
    local stops = {}
    for _, stage in ipairs(stages) do
        local stop = {bosses = {}, missing = 0}
        local seen, items = {}, {}
        for name in (stage.sourceName or ""):gmatch("[^/]+") do
            local info = Journal.Find(instance, name)
            if info and not seen[info] then
                seen[info] = true
                local row = byBoss[info] and read(byBoss[info])
                stop.bosses[#stop.bosses + 1] = {info = info, drops = row}
                if row then
                    if next(row.pending) then stop.pending = true end
                    for _, drop in ipairs(row.missing) do
                        if not items[drop.item] then
                            items[drop.item] = true
                            stop.missing = stop.missing + 1
                        end
                    end
                end
            end
        end
        if #stop.bosses > 0 then stops[stage] = stop end
    end
    return stops
end

-- Profession notifications also fire when unrelated spells change. Preserve
-- focus, scroll and model rotation unless the visible drops really changed.
function Loot.SameDrops(a, b)
    if a == b then return true end
    if not a or not b or a.info ~= b.info or a.eligible ~= b.eligible
        or #a.missing ~= #b.missing then return false end
    for k in pairs(a.pending) do if not b.pending[k] then return false end end
    for k in pairs(b.pending) do if not a.pending[k] then return false end end
    for i, v in ipairs(a.missing) do
        if v.item ~= b.missing[i].item or v.name ~= b.missing[i].name then return false end
    end
    return true
end

function Loot.RouteChanged(stops)
    local read = reader()
    for _, stop in pairs(stops) do
        for _, boss in ipairs(stop.bosses) do
            if boss.drops and not Loot.SameDrops(boss.drops, read(byBoss[boss.info])) then return true end
        end
    end
    return false
end

function Loot.List(query)
    local read, state = reader(query)
    local rows = {}
    for _, boss in ipairs(encounters) do
        local row = read(boss)
        if #row.missing > 0 then rows[#rows + 1] = row end
    end
    return rows, state
end
