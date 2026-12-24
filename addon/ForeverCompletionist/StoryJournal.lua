local _, KH = ...
local UI, A, L = KH.UI, KH.Adapter, KH.Locale.Text
local Journal = {}
KH.StoryJournal = Journal

-- A story can contain parallel faction routes, optional quests and a prologue.
-- A matching quest places the reader in a chapter. It never completes the chapter.
function Journal.Progress(story, snapshot)
    local step = {index = 1, activeChapters = {}}
    local seen = {}
    for index, chapter in ipairs(story.chapters) do
        for _, id in ipairs(chapter.quests or {}) do
            if not seen[id] then
                seen[id] = true
                local completed = snapshot.completed[id]
                local active = not completed and snapshot.active[id]
                -- A side quest can still be active in an earlier chapter.
                if active then step.activeChapters[index] = true end
                if (active or completed) and (index > step.index or not step.active) then
                    step.index, step.id, step.active = index, id, active or false
                end
            end
        end
    end
    return step
end

-- Resolve captions when opening the reader so switching languages also updates the bibliography.
function Journal.Sources(story)
    local sources = {}
    for i, source in ipairs(story.sources or {}) do
        if type(source) == "table" then
            sources[i] = L(source[1]) .. "\n" .. source[2]
        elseif source:match("^journal%.source%.") then
            sources[i] = L(source)
        else
            sources[i] = source
        end
    end
    return sources
end

local accents = {["ą"]="a", ["ć"]="c", ["ę"]="e", ["ł"]="l", ["ń"]="n", ["ó"]="o", ["ś"]="s", ["ź"]="z", ["ż"]="z",
    ["Ą"]="a", ["Ć"]="c", ["Ę"]="e", ["Ł"]="l", ["Ń"]="n", ["Ó"]="o", ["Ś"]="s", ["Ź"]="z", ["Ż"]="z"}

local function lower(text)
    local normalized = text:gsub("’", "'"):gsub("[\194-\223][\128-\191]", accents)
    return normalized:lower()
end

local function containsZone(story, zoneID)
    for _, area in ipairs(story.zones) do
        if area == zoneID then return true end
    end
    return false
end

function Journal.List(snapshot, scope, area, query)
    local result = {}
    local term = lower(query:match("^%s*(.-)%s*$"))
    local id = tonumber(term:match("^#?(%d+)$"))
    for _, story in ipairs(KH.QuestStories.all) do
        local step = Journal.Progress(story, snapshot)
        if scope == "all" or (scope == "zone" and containsZone(story, area))
            or (scope == "started" and step.id) then
            local title = (KH.Locale.Content("stories", story.key, story) or story).title
            local names = {}
            for _, zone in ipairs(story.zones) do names[#names + 1] = A.ZoneName(zone) end
            local locations = table.concat(names, "  ·  ")
            local match = not id and (lower(title):find(term, 1, true) or lower(locations):find(term, 1, true))
            if id then
                for _, linked in ipairs(KH.QuestStories.byQuest[id] or {}) do
                    if linked == story then match = true; break end
                end
            end
            if match then
                result[#result + 1] = {story = story, title = title, zones = locations, step = step,
                    rank = next(step.activeChapters) and 1 or step.id and 2 or 3}
            end
        end
    end
    table.sort(result, function(a, b)
        if a.rank ~= b.rank then return a.rank < b.rank end
        if a.title ~= b.title then return a.title < b.title end
        return a.story.key < b.story.key
    end)
    return result
end

local pageSize = 6

function UI.OpenStoryJournal(previous, host, zoneID, query)
    if InCombatLockdown() then print(L("journal.combat")); return end
    if not host and UI.ChronicleVisible() then
        host = UI.chronicle
        previous = function() KH.Chronicle.ShowDashboard(host) end
    end
    local area = zoneID or A.CurrentZone()
    local function render(scope, search, page, snapshot)
        snapshot = snapshot or A.Snapshot()
        local rows = Journal.List(snapshot, scope, area, search)
        local pages = math.max(1, math.ceil(#rows / pageSize))
        page = math.max(1, math.min(page, pages))
        local function reopen() render(scope, search, page) end
        local tabs, actions = {}, {}
        local function tab(key, label, icon)
            tabs[#tabs + 1] = {label = label, icon = icon, selected = scope == key,
                run = function() render(key, search, 1, snapshot) end}
        end
        tab("all", L("journal.all"), "books")
        tab("started", L("journal.started"), "active")
        if area then tab("zone", A.ZoneName(area), "zone") end
        for i = (page - 1) * pageSize + 1, math.min(#rows, page * pageSize) do
            local row = rows[i]
            local step = row.step
            local caption = L("journal.begin")
            if step.id then
                caption = L(step.active and "journal.active" or "journal.resume", step.index, #row.story.chapters)
            end
            actions[#actions + 1] = {label = row.title,
                visual = {icon = row.rank == 1 and "active" or step.id and "pin" or "books",
                    detail = caption .. "  ·  " .. row.zones},
                run = function() UI.OpenStory(row.story, reopen, host, L("journal.back")) end}
        end
        local body
        if #rows == 0 then
            body = search ~= "" and L("search.no_matches") or L("journal.empty")
        end
        local card = UI.Cards.Show(L("journal.title"), L("journal.count", #rows, #KH.QuestStories.all),
            {{actions = actions, body = body}}, previous, {
                index = page, total = pages, change = function(delta) render(scope, search, page + delta, snapshot) end,
            }, nil, nil, tabs, {host = host, search = {
                label = L("journal.search"), text = search,
                change = function(text) render(scope, text, 1, snapshot) end,
            }})
        card.refreshQuestStep = function(current)
            if current.signature ~= snapshot.signature then render(scope, search, page, current) end
        end
    end
    render(zoneID and KH.QuestStories.byZone[zoneID] and "zone" or "all", query or "", 1)
end
