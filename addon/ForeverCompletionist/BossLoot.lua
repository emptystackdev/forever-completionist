local _, KH = ...
local Journal, Sets, Book = KH.BossJournal, KH.GearSets, KH.RecipeBook
local Loot = {}
KH.BossLoot = Loot

-- Only direct drops in the two reviewed dungeons. The keys are recipe items,
-- not the spells they teach or the items produced. See docs/BOSS_LOOT.md.
local scrolls = {
    [1853]  = {13501, 14514}, -- Darkmaster Gandling
    [10508] = {13521},        -- Ras Frostwhisper
    [10813] = {13520, 14512}, -- Balnazzar
    [10438] = {12833},        -- Maleki the Pallid
}
local encounters, byBoss, byScroll, reviewed = {}, {}, {}, {}
for _, instance in ipairs({"Scholomance", "Stratholme"}) do
    reviewed[instance] = true
    for _, row in ipairs(KH.BossData[instance]) do
        local info = Journal.Find(instance, row[1])
        local boss = {instance = instance, info = info, pieces = {}, recipes = scrolls[info.npc]}
        encounters[#encounters + 1], byBoss[info] = boss, boss
        for _, item in ipairs(boss.recipes or {}) do byScroll[item] = boss end
    end
end

-- Reuse the wardrobe's sources. An upgrade requiring a dungeon piece is
-- not itself a drop. Never assign a zone-wide trash drop to an encounter.
for _, set in ipairs(KH.GearCatalog) do
    if set.kind == "dungeon" or set.kind == "t0" then
        for slot, item in ipairs(set.items) do
            local drops = KH.GearDrops[item] or {}
            for i = 2, #drops do
                local zone, name = unpack(drops[i])
                local instance = zone:match("^[^:]+")
                if reviewed[instance] and name ~= "Trash Drops" then
                    local boss = byBoss[Journal.Find(instance, name)]
                    if boss and (zone == instance or zone == boss.info.wing) then
                        boss.pieces[#boss.pieces + 1] = {set = set, slot = slot, item = item}
                    end
                end
            end
        end
    end
end

function Loot.RecipeSource(item)
    local boss = byScroll[item]
    if boss then return boss.info.npc, boss.info.name, boss.info.wing or boss.instance end
end

local key = Journal.SearchKey
local function matches(boss, entry, terms)
    if not terms then return true end
    if #terms == 0 then return false end
    local info = boss.info
    local text = key(table.concat({info.wing or boss.instance, info.name, entry.name, entry.group,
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
    local function read(boss)
        local row = {instance = boss.instance, info = boss.info, missing = {}, pending = {}}
        local function pending(source)
            row.pending[source], state.pending[source] = true, true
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
                pending(entry.recipe and entry.recipe.profession or "sets")
            elseif entry.status == "missing" and matches(boss, entry, terms) then
                row.missing[#row.missing + 1] = entry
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
            local id = Book.ForScroll(item)
            local data = id and Book.Lookup(id)
            local active = data and Book.Active(data.profession)
            if active == nil then
                pending("player")
            elseif active then
                include({id = id, recipe = data, item = item, name = Book.Title(id, data),
                    group = Book.Name(data.profession), status = Book.Status(id, data)})
            end
        end
        return row
    end
    return read, state
end

function Loot.Reviewed(instance, name)
    local boss = byBoss[Journal.Find(instance, name)]
    if boss and (#boss.pieces > 0 or boss.recipes) then return boss end
end

function Loot.ForBoss(instance, name)
    local boss = Loot.Reviewed(instance, name)
    if not boss then return end
    local read = reader()
    local row = read(boss)
    if row.eligible or next(row.pending) then return row end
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
