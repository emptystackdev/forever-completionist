local _, KH = ...
local Progress = {}
KH.QuestProgress = Progress

-- A chain is made of recorded quest links. Class/race alternatives stay out
-- of another character's route. The limit bounds a click on a large quest hub.
local chainLimit = 120

local function isID(id)
    return type(id) == "number" and id > 0
end

function Progress.HasChain(links, inverse)
    return isID(links.next) or isID(links.active) or isID(links.enabling) or isID(links.breadcrumb)
        or #(links.one or {}) > 0 or #(links.all or {}) > 0
        or #(links.children or {}) > 0 or #(links.breadcrumbs or {}) > 0
        or inverse ~= nil
end

function Progress.Chain(focus, snapshot)
    local adapter = KH.Adapter
    snapshot = snapshot or adapter.Snapshot()
    local frontier, queue, nodes, missing = {}, {}, {}, {}
    local limited = false

    local function include(id, optional)
        if not isID(id) or missing[id] then return nil end
        local row = nodes[id]
        if not row then
            local q = adapter.CardQuest(id, snapshot)
            if not q or (id ~= focus and (q.reason == "WRONG_RACE" or q.reason == "WRONG_CLASS")) then
                missing[id] = true
                return nil
            end
            if #queue >= chainLimit then
                limited = true
                return nil
            end
            row = {quest = q, incoming = 0, outgoing = {}, optional = optional}
            nodes[id] = row
            queue[#queue + 1] = id
        end
        if not optional and not row.queued then
            frontier[#frontier + 1] = id
            row.queued, row.optional = true, row.quest.group == "optional"
        end
        return row
    end

    local function link(id, relatedID, backwards, optional)
        if relatedID == id or not include(relatedID, optional) then return end
        local from, to = id, relatedID
        if backwards then from, to = relatedID, id end
        if not nodes[from].outgoing[to] then
            nodes[from].outgoing[to] = true
            nodes[to].incoming = nodes[to].incoming + 1
        end
    end

    include(focus)
    local cursor = 1
    while cursor <= #frontier do
        local id = frontier[cursor]
        local links = adapter.ChainLinks(id)
        local inverse = adapter.ReverseChainLinks(id) or {}
        for _, previous in ipairs(links.one or {}) do link(id, previous, true) end
        for _, previous in ipairs(links.all or {}) do link(id, previous, true) end
        link(id, links.active, true)
        link(id, links.enabling, true)
        link(id, links.next, false)
        for _, child in ipairs(links.children or {}) do link(id, child, false) end
        for _, breadcrumb in ipairs(links.breadcrumbs or {}) do link(id, breadcrumb, true, true) end
        for _, children in ipairs(inverse.children or {}) do link(id, children, false) end
        for _, previous in ipairs(inverse.previous or {}) do link(id, previous, true) end
        for _, breadcrumb in ipairs(inverse.breadcrumbs or {}) do link(id, breadcrumb, true, true) end
        link(id, links.breadcrumb, false)
        cursor = cursor + 1
    end

    -- Use dependency order. Stable ID order resolves independent branches.
    table.sort(queue)
    local ordered, position, cycle = {}, nil, false
    while #ordered < #queue do
        local first, nextID
        for _, id in ipairs(queue) do
            local row = nodes[id]
            if not row.placed then
                first = first or id
                if row.incoming == 0 then nextID = id; break end
            end
        end
        if not nextID then nextID, cycle = first, true end
        local row = nodes[nextID]
        row.placed = true
        ordered[#ordered + 1] = row
        if nextID == focus then position = #ordered end
        for id in pairs(row.outgoing) do nodes[id].incoming = nodes[id].incoming - 1 end
    end
    return ordered, position, limited, cycle
end

local missedReasons = {
    DISABLING_QUEST_COMPLETED = true,
    EXCLUSIVE_COMPLETED = true,
    NEXTQUESTINCHAIN_ACTIVE_OR_COMPLETED = true,
    BREADCRUMB_FOLLOWUP = true,
}

function Progress.Missed(summary)
    local out = {}
    for _, q in ipairs(summary.rows) do
        if q.status == "excluded" and missedReasons[q.reason] then out[#out + 1] = q end
    end
    return out
end

-- Supplemental directions for unusual or multi-part objectives. The regular
-- route index is built from Questie for every world zone, independently of
-- quest completion counts.
local remote = {91734, 91735, 91737}
local routes = {
    [16] = { -- Azshara
        {3568, "vials"}, -- Seeping Corruption starts and ends in Undercity.
        {2744}, -- The Demon Hunter
        {3449, "runes"}, {5246, "writings"}, {98096}, -- Alliance
        {86814, "banner"}, -- Chieftain Bloodmaw itself is in Felwood.
        {7602, "satyrs"}, {8234, "bag"}, {81924, "spirits"},
        -- Show the return trips to Jediga once the outgoing deliveries begin.
        {3562, after = 3518}, {3563, after = 3541}, {3564, after = 3542},
    },
    [47] = { -- The Hinterlands
        {580, "port"}, {4787, "egg"}, {626}, {81924, "spirits"},
        {2932, "pike"}, {2995, "highvale"}, {650}, {1429}, {3123, "wildkin"},
        {2934, "venom"}, {2937, "shadra", after = 2934},
        {3661, "feathers"}, {1449}, {2944, "photo"}, {2993}, {3843, "timed"},
    },
}

function Progress.HasDestination(area)
    return KH.Adapter.TravelZones()[area] ~= nil
end

function Progress.Destinations(search)
    local list = {}
    local term = (search or ""):lower()
    local area = tonumber(term)
    for id, name in pairs(KH.Adapter.TravelZones()) do
        if area == id or (not area and name:lower():find(term, 1, true)) then
            list[#list + 1] = {id = id, name = name}
        end
    end
    table.sort(list, function(a, b) return a.name < b.name end)
    return list
end

-- Follow only unambiguous requirements reported missing by Questie. Never
-- infer a completion, or choose a branch of an OR/group requirement.
function Progress.PrerequisiteSteps(q, read)
    local steps, seen = {}, {[q.id] = true}
    while q.reason == "NO_PREQUESTSINGLE" and q.status == "blocked" and #steps < 12 do
        local links = KH.Adapter.ChainLinks(q.id)
        if #(links.all or {}) > 0 then break end
        local ids = links.one
        if type(ids) ~= "table" or #ids ~= 1 or not isID(ids[1]) or seen[ids[1]] then break end
        q = read(ids[1])
        if not q or q.status == "excluded" or q.status == "done" or q.reason == "BLACKLISTED" then break end
        seen[q.id] = true
        table.insert(steps, 1, q)
    end
    return steps
end

function Progress.Preparation(area, snapshot)
    local indexed = KH.Adapter.TravelRoutes(area)
    if not indexed then return end
    snapshot = snapshot or KH.Adapter.Snapshot()
    local plan = {available = {}, log = {}, blocked = {}, optional = {}, unknown = {}, count = 0}
    local cache, states, seen = {}, {}, {}
    local function read(id)
        if cache[id] == nil then
            local q = KH.Adapter.CardQuest(id, snapshot)
            -- Recheck on each plan, including prerequisites. Never drop a
            -- logged quest just because its event has ended.
            if q and not q.active and not q.completed and KH.Adapter.InactiveTravelEvent(q) then q = nil end
            cache[id] = q or false
            if q then states[#states + 1] = id .. "/" .. q.status .. "/" .. (q.reason or "") end
        end
        return cache[id]
    end
    local function started(id)
        local q = read(id)
        return q and (q.active or q.completed)
    end
    local function add(id, objective, after)
        if seen[id] then return end
        seen[id] = true
        local q = read(id)
        if not q or q.status == "done" or q.status == "excluded" then return end
        if not q.active and (q.group == "repeatable" or q.reason == "BLACKLISTED" or q.reason == "EVENT_INACTIVE"
            or q.reason == "INACTIVE_DAILY" or (isID(q.breadcrumb) and started(q.breadcrumb))) then return end
        if after and not q.active and q.status ~= "available" and not started(after) then return end
        local group = q.active and "log" or q.group == "optional" and "optional" or q.status
        local list = plan[group]
        list[#list + 1] = {quest = q, objective = objective, route = indexed[id], steps = Progress.PrerequisiteSteps(q, read)}
        plan.count = plan.count + 1
    end
    for _, route in ipairs(routes[area] or {}) do add(route[1], route[2], route.after) end
    if area == 16 then
        -- The three Remote Contact starters are alternatives. A logged variant
        -- survives even if the follow-up becomes active before the next scan.
        local taken = started(3517)
        for _, id in ipairs(remote) do taken = taken or started(id) end
        for _, id in ipairs(remote) do
            if not taken or started(id) then add(id, not taken and "choice" or nil) else seen[id] = true end
        end
    end
    local ids = {}
    for id in pairs(indexed) do if not seen[id] then ids[#ids + 1] = id end end
    table.sort(ids)
    for _, id in ipairs(ids) do add(id) end
    plan.signature = table.concat(states, ",")
    return plan
end
