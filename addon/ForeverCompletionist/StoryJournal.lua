local _, KH = ...
local UI, A, L, Skin = KH.UI, KH.Adapter, KH.Locale.Text, KH.Skin
local Journal = {}
KH.StoryJournal = Journal

-- Chapters can cover both factions and unrelated branches. Only a turn-in in
-- this chapter counts. An introduction shares the first quest chapter.
-- A closing note without links follows the last chapter with a quest.
local function questChapter(story, index)
    for i = index, #story.chapters do
        local quests = story.chapters[i].quests
        if quests and #quests > 0 then return i end
    end
    for i = index - 1, 1, -1 do
        local quests = story.chapters[i].quests
        if quests and #quests > 0 then return i end
    end
    return index
end

function Journal.Progress(story, snapshot)
    local result = {chapters = {}, count = 0, total = #story.chapters}
    for index in ipairs(story.chapters) do
        local source = questChapter(story, index)
        local state = {source = source}
        for _, id in ipairs(story.chapters[source].quests or {}) do
            if snapshot.completed[id] == true then
                state.proof = state.proof or id
            elseif snapshot.active[id] then
                state.active = true
                result.active = true
            end
        end
        if state.proof then result.count = result.count + 1 end
        result.chapters[index] = state
    end
    return result
end

-- The context paragraph on a quest card is another way to read a chapter.
function Journal.Context(id, snapshot)
    local original = KH.QuestStories.contextByQuest[id]
    if not original then return end
    local story = KH.QuestStories.byQuest[id][1]
    for i, chapter in ipairs(story.chapters) do
        if chapter == original and Journal.Progress(story, snapshot).chapters[i].proof then
            return KH.Locale.Guide("stories", story.key, story).chapters[i]
        end
    end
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

-- Regional essays and quest chains have their own shelves. They must never
-- overwrite a quest's authored context, story key or dungeon navigation.
local regions = {all = {}, byQuest = {}, byArea = {}}
local function register(catalog, story)
    catalog.all[#catalog.all + 1] = story
    local seen = {}
    for _, chapter in ipairs(story.chapters) do
        for _, id in ipairs(chapter.quests or {}) do
            if not seen[id] then
                local links = catalog.byQuest[id] or {}
                catalog.byQuest[id] = links
                links[#links + 1] = story
                seen[id] = true
            end
        end
    end
end

for area, lore in pairs(KH.ZoneLore) do
    if not lore.noQuestPool then
        for _, chapter in ipairs(lore.chapters) do
            if chapter.quests and chapter.quests[1] then
                local story = {area = area, key = -area, zones = {area}, chapters = lore.chapters, sources = lore.sources}
                register(regions, story)
                regions.byArea[area] = story
                break
            end
        end
    end
end

-- Split at forks and joins: sibling quests are never presented as successive
-- chapters. Only real, directed links qualify. Ignore self-links and loops.
local function chainBuilder(nodes)
    local chains = {all = {}, byQuest = {}}
    local function connect(a, b)
        if not a or not b or a == b or a.links[b.id] then return end
        a.links[b.id] = true
        a.out[#a.out + 1] = b
        b.incoming = b.incoming + 1
    end
    local function link(id)
        local q = nodes[id]
        if q then
            connect(q, nodes[q.next])
            for _, parent in ipairs(q.one or {}) do connect(nodes[parent], q) end
            for _, parent in ipairs(q.group or {}) do connect(nodes[parent], q) end
        end
    end
    -- Different trainers and factions can offer many IDs for the same
    -- route. Merge only parallel paths with identical names AND areas, a
    -- common quest at the same position, and no ID used in two chapters.
    local variants, titles = {}, {}
    local function addPath(path)
        local labels, identity = {}, {}
        for i, q in ipairs(path) do
            labels[i] = q.name
            identity[i] = tostring(q.area) .. ":" .. q.name
        end
        local signature = table.concat(identity, "\n")
        local group = variants[signature] or {}
        variants[signature] = group
        local entry
        for _, other in ipairs(group) do
            local shared, conflict = false, false
            for i, q in ipairs(path) do
                local at = other.positions[q.id]
                if at == i then shared = true elseif at then conflict = true end
                -- Every alternative has to link to every adjacent option.
                -- A shared title must not invent a shortcut between branches.
                local before, after = other.story.chapters[i - 1], other.story.chapters[i + 1]
                for _, id in ipairs(before and before.quests or {}) do
                    if not nodes[id].links[q.id] then conflict = true end
                end
                for _, id in ipairs(after and after.quests or {}) do
                    if not q.links[id] then conflict = true end
                end
                if conflict then break end
            end
            if shared and not conflict then entry = other; break end
        end
        if not entry then
            local root, first = path[1], path[2]
            local name = (#root.out > 1 and first or root).name
            local story = {key = root.id .. ":" .. first.id, chain = true, title = name,
                search = lower(table.concat(labels, "\n")), chapters = {}, zones = {}, sources = {"journal.source.chain"}}
            local seen = {}
            for i, q in ipairs(path) do
                story.chapters[i] = {title = q.name, quests = {}}
                if q.area and q.area ~= 0 and not seen[q.area] then
                    story.zones[#story.zones + 1] = q.area
                    seen[q.area] = true
                end
            end
            entry = {story = story, positions = {}}
            group[#group + 1] = entry
            titles[name] = (titles[name] or 0) + 1
        end
        for i, q in ipairs(path) do
            if not entry.positions[q.id] then
                entry.positions[q.id] = i
                table.insert(entry.story.chapters[i].quests, q.id)
            end
        end
    end
    local function paths(id)
        local root = nodes[id]
        if root and (root.incoming ~= 1 or #root.out ~= 1) then
            for _, first in ipairs(root.out) do
                local path, q = {root}, first
                while q.incoming == 1 and #q.out == 1 do
                    path[#path + 1] = q
                    q = q.out[1]
                end
                if q ~= root then
                    path[#path + 1] = q
                    addPath(path)
                end
            end
        end
    end
    local function finish()
        for _, group in pairs(variants) do
            for _, entry in ipairs(group) do
                local story = entry.story
                if titles[story.title] > 1 then
                    story.title = story.title .. "  ·  #" .. story.chapters[1].quests[1] .. " › #" .. story.chapters[2].quests[1]
                end
                register(chains, story)
            end
        end
        return chains
    end
    return link, paths, finish
end

-- Build once per character session, only when this shelf is actually used.
-- Read small batches outside combat. Never persist text from Questie.
local chains, loading
local function indexChains(p)
    if chains or loading then return end
    local source = A.JournalIDs()
    if not source then return end
    local ids, nodes, cursor = {}, {}, 1
    for id in pairs(source) do
        if type(id) == "number" and id > 0 then ids[#ids + 1] = id end
    end
    table.sort(ids)
    local function read(id)
        local name, area, nextID, one, group = A.JournalQuest(id)
        if name then
            nodes[id] = {id = id, name = name, area = area, next = nextID, one = one, group = group,
                incoming = 0, out = {}, links = {}}
        end
    end
    local link, paths, finish = chainBuilder(nodes)
    local phase = read
    loading = true
    local function step()
        if not p:IsVisible() or p.shelf ~= "chains" then
            loading = nil
            return
        end
        if InCombatLockdown() then C_Timer.After(.5, step); return end
        local batch = phase == read and 64 or 384
        for i = cursor, math.min(cursor + batch - 1, #ids) do phase(ids[i]) end
        cursor = cursor + batch
        if cursor <= #ids then C_Timer.After(.01, step); return end
        cursor = 1
        if phase == read then phase = link; C_Timer.After(0, step); return end
        if phase == link then phase = paths; C_Timer.After(0, step); return end
        chains, loading = finish(), nil
        Journal.Render(p)
    end
    C_Timer.After(0, step)
end

local function storyName(story)
    if story.area then return A.ZoneName(story.area) end
    if story.chain then return story.title end
    return (KH.Locale.Content("stories", story.key, story) or story).title
end

function Journal.List(snapshot, scope, query, shelf)
    local catalog = KH.QuestStories
    if shelf == "regions" then catalog = regions end
    if shelf == "chains" then catalog = chains end
    if not catalog then return {} end
    local result, places = {}, {}
    local term = lower((query or ""):match("^%s*(.-)%s*$"))
    local id = tonumber(term:match("^#?(%d+)$"))
    for _, story in ipairs(id and (catalog.byQuest[id] or {}) or catalog.all) do
        local names = {}
        for _, zone in ipairs(story.zones) do
            places[zone] = places[zone] or A.ZoneName(zone)
            names[#names + 1] = places[zone]
        end
        local title, locations = storyName(story), table.concat(names, "  ·  ")
        if id or term == "" or lower(title):find(term, 1, true) or lower(locations):find(term, 1, true)
            or (story.search and story.search:find(term, 1, true)) then
            local progress = Journal.Progress(story, snapshot)
            if scope == "all" or (scope == "log" and progress.active)
                or (scope == "unlocked" and progress.count > 0) then
                result[#result + 1] = {story = story, title = title, zones = locations, progress = progress,
                    rank = progress.active and 1 or progress.count > 0 and 2 or 3}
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

local perPage = 7
local gold, muted = {.86, .61, .25}, {.49, .43, .34}
local priority = {ready = 1, active = 2, available = 3, blocked = 4, unknown = 5}

-- Only resolve the selected story. Keep both active and ready quests as
-- directions, never as proof. Questie can lack records or reject a faction.
local function candidates(chapter, snapshot, proof)
    local rows, seen = {}, {}
    for _, id in ipairs(chapter.quests or {}) do
        if not seen[id] then
            seen[id] = true
            local q = A.CardQuest(id, snapshot)
            if q and (priority[q.status] or snapshot.active[id] or snapshot.completed[id]) then
                rows[#rows + 1] = {q = q, rank = id == proof and 0 or priority[q.status] or 5, order = #rows}
            end
        end
    end
    table.sort(rows, function(a, b)
        if a.rank ~= b.rank then return a.rank < b.rank end
        return a.order < b.order
    end)
    return rows
end

-- Keep the library visible while inspecting a quest. A nested card (e.g.
-- the full chain) can borrow the whole Chronicle and return to this spread.
function Journal.QuestPane(host, visit)
    local p = host.stories
    if p.visit ~= visit or not p:IsVisible() then
        p.visit = visit
        p.shelf, p.scope, p.query, p.index = visit.shelf, visit.scope, visit.query, visit.index
        p.key, p.position, p.expanded = visit.key, visit.position, visit.expanded
        p.previous, p.backLabel = visit.previous, visit.backLabel
        KH.settings.chronicleView = "stories"
        KH.Chronicle.ShowDashboard(host)
    end
    return p.questPane
end

local function questLink(p, item, proof, chapter)
    local q = item.q
    local status = proof and "done" or q.status
    local zone = A.QuestZone(q)
    local detail = proof and L("journal.proof") or L("status." .. status)
    return {
        label = q.name,
        visual = {icon = status, detail = detail .. (zone and "  ·  " .. zone or "")},
        run = function()
            if InCombatLockdown() then print(L("journal.combat")); return end
            local visit = {shelf = p.shelf, scope = p.scope, query = p.query, index = p.index,
                key = p.key, expanded = p.expanded, position = p.reader.page.scroll:GetVerticalScroll(),
                chapter = chapter, previous = p.previous, backLabel = p.backLabel}
            p.search:ClearFocus()
            UI.QuestDetails(A.CardQuest(q.id) or q, function()
                p.visit = nil
                Journal.Render(p)
            end, nil, p.host, L("journal.back"), visit)
        end,
    }
end

local function toggle(p, key, label)
    return {label = label, visual = {icon = "books", marker = p.expanded[key] and "-" or "+"},
        run = function()
            p.position = p.reader.page.scroll:GetVerticalScroll()
            p.expanded[key] = not p.expanded[key]
            Journal.Render(p)
        end}
end

local function chapterSection(p, row, guide, index, snapshot, copy)
    local step = row.progress.chapters[index]
    local proof = step.proof
    local title, body, actions = nil, nil, {}
    local prologue = index ~= step.source
    local chapter = guide.chapters[index]
    local links = not prologue and candidates(chapter, snapshot, proof) or {}
    if proof then
        title, body = chapter.title, chapter.text
        if row.story.chain then
            body = A.JournalText(proof) or L("journal.proof") .. "  ·  #" .. proof
        end
        copy[#copy + 1] = L("journal.chapter", index) .. "  ·  " .. title .. "\n" .. body
    elseif prologue then
        title = L(index < step.source and "journal.prologue" or "journal.epilogue", step.source)
    elseif #links == 0 then
        title = L("journal.noPath")
    else
        title = L(#links == 1 and "journal.needOne" or "journal.needAny")
    end

    local hasProof = links[1] and links[1].q.id == proof
    if proof and not prologue and not hasProof and not row.story.chain then
        body = body .. "\n\n" .. L("journal.proof") .. "  ·  #" .. proof
    end
    local first = proof and (hasProof and 1 or 0) or math.min(2, #links)
    for i = 1, first do actions[#actions + 1] = questLink(p, links[i], links[i].q.id == proof, index) end
    if #links > first then
        actions[#actions + 1] = toggle(p, index, L(p.expanded[index] and "journal.less" or "journal.more", #links - first))
        if p.expanded[index] then
            for i = first + 1, #links do actions[#actions + 1] = questLink(p, links[i], false, index) end
        end
    end
    return {title = title, body = body, reading = proof ~= nil, actions = actions,
        visual = {icon = proof and "books" or "blocked", color = proof and gold or muted,
            kicker = L(proof and "journal.unlocked" or "journal.locked", index)}}
end

local function readStory(p, row, snapshot)
    local story, guide = row.story
    if story.area then guide = KH.Locale.Guide("zones", story.area, KH.ZoneLore[story.area])
    elseif story.chain then guide = story
    else guide = KH.Locale.Guide("stories", story.key, story) end
    local sections, copy = {}, {row.title}
    for index in ipairs(guide.chapters) do
        sections[index] = chapterSection(p, row, guide, index, snapshot, copy)
    end
    local progress = row.progress
    if progress.count == progress.total then
        sections[#sections + 1] = {actions = {toggle(p, "sources", L("sources.heading"))}}
        if p.expanded.sources then
            sections[#sections + 1] = {body = table.concat(Journal.Sources(row.story), "\n\n")}
        end
    end
    local subtitle = L("journal.progress", progress.count, progress.total)
    if not story.area and row.zones ~= "" then subtitle = subtitle .. "  ·  " .. row.zones end
    local card = UI.Cards.Show(row.title, subtitle, sections, nil, nil, nil, nil, nil, {
        host = p.reader, embedded = true, headerProgress = 100 * progress.count / progress.total,
        copyText = progress.count > 0 and table.concat(copy, "\n\n") or "", copyLabel = L("journal.copy"),
    })
    card.copy:SetShown(progress.count > 0)
    if p.position then
        card.scroll:SetVerticalScroll(math.min(p.position, card.scroll:GetVerticalScrollRange()))
        p.position = nil
    end
end

local function selectStory(p, key)
    if p.key ~= key then
        p.key, p.expanded, p.position = key, {}, nil
    end
end

function Journal.Render(p, snapshot)
    if not p or not p:IsVisible() then return end
    local refresh = snapshot ~= nil
    snapshot = snapshot or A.Snapshot()
    if refresh and p.signature == snapshot.signature and p.loaded == snapshot.loaded then return end
    if refresh and p.reader.page and p.reader:IsShown() then
        p.position = p.reader.page.scroll:GetVerticalScroll()
    end
    p.signature, p.loaded = snapshot.signature, snapshot.loaded
    if p.shelf == "chains" then indexChains(p) end
    local list = Journal.List(snapshot, p.scope, p.query, p.shelf)
    for key, tab in pairs(p.shelves) do
        tab.selected:SetShown(p.shelf == key)
        tab:SetEnabled(p.shelf ~= key)
    end
    local pages = math.max(1, math.ceil(#list / perPage))
    p.index = math.min(pages, math.max(1, p.index))
    local selected
    for i, row in ipairs(list) do
        if row.story.key == p.key then
            selected, p.index = row, math.ceil(i / perPage)
            break
        end
    end
    local offset = (p.index - 1) * perPage
    -- A turn-in can remove the open quest from the In log filter.
    -- Keep its detail until the player chooses another row or returns.
    if not p.visit then
        selected = selected or list[offset + 1]
        selectStory(p, selected and selected.story.key)
    end
    if p.search:GetText() ~= p.query then p.search:SetText(p.query) end
    p.hint:SetShown(p.query == "")
    p.clear:SetShown(p.query ~= "")
    for key, tab in pairs(p.tabs) do
        tab.selected:SetShown(p.scope == key)
        tab:SetEnabled(p.scope ~= key)
    end
    for i, button in ipairs(p.rows) do
        local row = list[offset + i]
        button.key = row and row.story.key
        button:SetShown(row ~= nil)
        if row then
            local progress = row.progress
            local current = row == selected
            button.band:SetShown(current)
            button.accent:SetShown(current)
            button.title:SetText(row.title)
            local state = progress.active and "journal.inLog" or progress.count == progress.total and "journal.complete"
                or progress.count > 0 and "journal.partial" or "journal.closed"
            button.status:SetText(L(state) .. "  ·  " .. L("journal.total", progress.count, progress.total))
            Skin.SetIcon(button.icon, progress.active and "active" or progress.count == progress.total and "done"
                or progress.count > 0 and "books" or "blocked", current)
        end
    end
    p.before:SetEnabled(p.index > 1)
    p.after:SetEnabled(p.index < pages)
    p.pageText:SetText(#list > 0 and (offset + 1) .. "–" .. math.min(offset + perPage, #list) .. " / " .. #list or "0")
    p.questPane:SetShown(p.visit ~= nil)
    if p.visit then
        p.reader:Hide()
        p.empty:Hide()
        p.reset:Hide()
        return
    end
    p.empty:SetShown(not selected)
    p.reset:SetShown(not selected and not (p.shelf == "chains" and not chains))
    p.reader:SetShown(selected ~= nil)
    if selected then readStory(p, selected, snapshot)
    elseif p.shelf == "chains" and not chains then
        p.empty:SetText(L(loading and "chain.loading_title" or "loading.questie"))
    else p.empty:SetText(L(p.query ~= "" and "search.no_matches" or "journal.empty")) end
    p.back:SetShown(p.previous ~= nil)
    p.back:SetText("‹  " .. (p.backLabel or L("journal.return")))
end

function Journal.Create(frame, text, button, rowIcon, edit)
    local p = CreateFrame("Frame", nil, frame.content)
    p:SetAllPoints()
    p.host, p.index, p.query, p.scope = frame, 1, "", "all"
    p:SetScript("OnHide", function()
        if not frame:IsShown() then p.previous = nil end
    end)
    p.tabs, p.rows, p.expanded = {}, {}, {}
    local function panel(x, width)
        local box = CreateFrame("Frame", nil, p)
        box:SetPoint("TOPLEFT", x, -68)
        box:SetSize(width, 614)
        Skin.Page(box)
        return box
    end
    local side, width = panel(20, 294), 270
    p.reader = panel(326, 558)
    p.questPane = panel(326, 558)
    p.questPane:Hide()
    p.shelves, p.shelf = {}, "stories"
    local function filter(scope, query)
        p.visit = nil
        p.scope, p.query, p.index = scope, query, 1
        selectStory(p, nil)
        Journal.Render(p)
    end
    for i, key in ipairs({"stories", "regions", "chains"}) do
        local tab = button(side, L("journal.shelf." .. key), 12 + (i - 1) * 90, -8, 90, function()
            p.shelf = key
            filter(p.scope, p.query)
        end, "tab", 13)
        tab.selected = Skin.Selected(tab)
        p.shelves[key] = tab
    end
    p.search = edit(side, 12, -44, width, L("journal.search"), function(query) filter(p.scope, query) end)
    p.search:SetTextInsets(24, 26, 0, 0)
    rowIcon(p.search, "search", 14, 6)
    p.hint = text(p.search, "GameFontDisableSmall", 24, -4, width - 29, 11)
    p.hint:SetText(L("journal.search"))
    p.clear = button(p.search, "×", width - 24, 0, 23, function() filter(p.scope, "") end, "quiet")
    p.clear:SetHeight(23)
    p.search:SetScript("OnHide", function(self) self:ClearFocus() end)
    for i, key in ipairs({"all", "log", "unlocked"}) do
        local tab = button(side, L("journal.filter." .. key), 12 + (i - 1) * 90, -74, 90, function()
            filter(key, p.query)
        end, "tab", 12)
        tab.selected = Skin.Selected(tab)
        p.tabs[key] = tab
    end
    for i = 1, perPage do
        local row = button(side, "", 12, -111 - (i - 1) * 64, width, function(self)
            if self.key then
                p.visit = nil
                selectStory(p, self.key)
                Journal.Render(p)
            end
        end, "action")
        row:SetHeight(61)
        Skin.CardAction(row)
        row.band = Skin.Band(row, "Parchment-Horizontal", .75, nil, .62)
        row.accent = row:CreateTexture(nil, "ARTWORK")
        row.accent:SetPoint("LEFT"); row.accent:SetSize(3, 55)
        row.accent:SetColorTexture(.89, .64, .29)
        row.icon = rowIcon(row, "books", 17, 9)
        row.title = text(row, "GameFontHighlight", 33, -5, width - 39, 12)
        row.title:SetWordWrap(true)
        row.title:SetHeight(32)
        row.title:SetJustifyV("MIDDLE")
        row.status = text(row, "GameFontDisableSmall", 33, -41, width - 39, 11)
        p.rows[i] = row
    end
    local function page(delta)
        p.visit = nil
        p.index = p.index + delta
        selectStory(p, nil)
        Journal.Render(p)
    end
    p.before = button(side, "‹", 12, -570, 44, function() page(-1) end, "primary", 18)
    p.after = button(side, "›", 238, -570, 44, function() page(1) end, "primary", 18)
    p.pageText = text(side, "GameFontDisableSmall", 61, -577, 172, 12)
    p.pageText:SetJustifyH("CENTER")
    p.empty = text(p, "GameFontHighlight", 355, -289, 500, 15)
    p.empty:SetJustifyH("CENTER")
    p.empty:SetWordWrap(true)
    p.reset = button(p, L("journal.reset"), 489, -351, 232, function() filter("all", "") end, "primary")
    p.back = button(p.reader, "", 16, -580, 218, function()
        local previous = p.previous
        p.previous, p.backLabel = nil, nil
        if previous then previous() end
    end, "standard", 12)
    return p
end

local function open(previous, host, query, story, backLabel)
    if InCombatLockdown() then print(L("journal.combat")); return end
    local standalone = previous and not host
    local origin = KH.settings.chronicleView
    KH.settings.chronicleView = "stories"
    if not UI.ChronicleVisible() then UI.OpenChronicle() end
    local frame = UI.chronicle
    frame.stories = frame.stories or frame.createStories()
    local p = frame.stories
    p.visit = nil
    p.shelf = story and story.area and "regions" or "stories"
    local id = query and tonumber(query:match("^%s*#?(%d+)%s*$"))
    if id and not KH.QuestStories.byQuest[id] then
        p.shelf = regions.byQuest[id] and "regions" or "chains"
    end
    p.query, p.scope, p.index = query or "", "all", 1
    p.key, p.position, p.expanded = story and story.key, nil, {}
    p.previous, p.backLabel = nil, backLabel
    if previous then
        p.previous = function()
            KH.settings.chronicleView = origin
            if standalone then frame:Hide() end
            previous()
        end
    end
    KH.Chronicle.ShowDashboard(frame)
end

function UI.OpenStoryJournal(query, previous, area)
    open(previous, nil, query, regions.byArea[area], previous and L("chronicle.back_history"))
end

function UI.OpenStory(story, previous, host, backLabel)
    open(previous, host, nil, story, backLabel)
end
