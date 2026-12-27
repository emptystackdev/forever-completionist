local _, KH = ...
local L = KH.Locale.Text
local UI, Cards = KH.UI, KH.UI.Cards
local Secrets = {}
KH.Secrets = Secrets

-- Pins are directions only. Completion requires an actual quest turn-in or a
-- recorded item on this character. Sources and limitations in docs/SECRETS.md.
local points = {
    ashes    = {1413,46.4,73.9},
    wagon    = {1436,37.4,50.7},
    litter   = {1442,40.6,52.4},
    mound    = {1442,39.6,49.8},
    eagle    = {1432,49.4,12.9},
    wall     = {1417,22.6,24.2},
    satchel  = {1417,22.6,24.2},
    camp     = {1442,40.7,52.7},
    coast    = {1434,14.4,27.2},
    sewer    = {1458,22.9,36.2},
    sleeper  = {2548,26.6,45.6,"Riverglades"},
    volcano  = {1449,52.2,49.6,"Un'Goro Crater"},
    page     = {1419,45.2,16.5},
}
-- The first turn-in reverses the two starts. Rekindle is optional.
local chain = {
    {horde=79007, alliance=79008, title="... and that note you found"},
    {id=79192, title="Stepping Stones", target="litter"},
    {id=79980, title="Scramble", target="mound"},
    {id=79974, title="Wet Job", target="eagle"},
    {id=79975, title="Eagle's Fist", target="wall"},
    {id=79976, title="This Must Be The Place", target="satchel"},
}
local groups = {
    {name="trails", entries={
        {name="Cozy Sleeping Bag", quest=79976, item=211527, art="INV_Misc_Bag_10"},
        {name="Traveler's Cache", item=281347, reward="Torn Page", key=221324, requires="Brittle Key",
            start="camp", target="coast", art="INV_Misc_Map_01"},
        {name="Stone Key", item=281358, reward="Stone Key", key=281350, requires="Keystone Fragment",
            start="sewer", target="sleeper", art="INV_Misc_Key_10"},
    }},
    {name="books", entries={
        {quest=78145, target="engine", art="INV_Gizmo_02"},
        {quest=78124, target="stairs", art="INV_Misc_Rune_01"},
        {quest=79947, target="bridges", art="INV_Misc_StoneTablet_01"},
        {quest=78147, target="crypt", art="INV_Misc_Bone_01"},
    }},
    {name="leads", entries={
        {name="Hidden Stash", target="volcano", art="INV_Torch_Lit"},
        {name="Burnt Page", target="page", art="INV_Misc_Note_01"},
    }},
}

local tracked, quests = {}, {[79007]=true, [79008]=true}
for _, q in ipairs(chain) do if q.id then quests[q.id] = true end end
for _, group in ipairs(groups) do
    for _, entry in ipairs(group.entries) do
        entry.group = group.name
        entry.art = "Interface\\Icons\\" .. entry.art
        if entry.group == "books" then
            for _, book in ipairs(KH.LibraryData.books) do
                if book.quest == entry.quest then
                    local spot = book.spots[1]
                    entry.name, entry.item = book.title, book.item
                    points[entry.target] = {spot.map, spot.x, spot.y}
                    break
                end
            end
        end
        if entry.quest then quests[entry.quest] = true end
        if entry.item then tracked[#tracked+1] = entry end
    end
end

local function found(entry)
    local s = KH.settings
    return (entry.quest and s.secretTurnIns[entry.quest] == true)
        or (entry.item and s.secretItems[entry.item] == true)
end

-- Only the seven verifiable entries, with the same evidence as the journal.
function Secrets.Tracked()
    local rows = {}
    for i, entry in ipairs(tracked) do
        rows[i] = {name=entry.name, found=found(entry), item=entry}
    end
    return rows
end

function Secrets.Progress()
    local n = 0
    for _, entry in ipairs(tracked) do if found(entry) then n = n + 1 end end
    return n, #tracked
end

local function read(fn, ...)
    if not fn then return end
    local ok, value = pcall(fn, ...)
    if ok and not (issecretvalue and issecretvalue(value)) then return value end
end

local active, held, history = {}, {}, {}
local ready, dirty
local function refresh()
    if InCombatLockdown() then dirty = true; return end
    dirty = nil
    local frame = UI.chronicle
    if not frame then return end
    local awards = frame.achievements
    local page = awards and awards:IsVisible() and awards.body.page or frame.album.panel.page
    if page and page.refreshSecrets and page:IsVisible() then page.refreshSecrets() end
end

local initializing
local function confirm(entry, live)
    if not initializing then KH.Achievements.Discoveries(live and entry or nil) end
end

-- Cache positive evidence only. Never write into Questie, quest flags or statistics.
local function record(id, live)
    if not quests[id] or KH.settings.secretTurnIns[id] == true then return false end
    local credit
    for _, entry in ipairs(tracked) do
        if entry.quest == id and not found(entry) then credit = entry; break end
    end
    KH.settings.secretTurnIns[id] = true
    if credit then confirm(credit, live) end
    return true
end

function Secrets.TurnIn(id)
    if record(id, true) then refresh() end
end

-- Imported and live records can overlap. An ID is evidence once regardless
-- of source. Only inspect new rows when the same character's log grows.
local function import(rows, journey)
    if type(rows) ~= "table" then return false end
    local changed, n = false, history[rows] or 0
    if n > #rows then n = 0 end
    for i = n+1, #rows do
        local row = rows[i]
        if type(row) == "table" then
            if journey then
                if row.Event == "Quest" and row.SubType == "Complete" then
                    changed = record(row.Quest) or changed
                end
            else
                changed = record(row.id) or changed
            end
        end
    end
    history[rows] = #rows
    return changed
end

function Secrets.Sync(snapshot)
    local changed = dirty
    local stats = KH.settings.statistics
    local archive = stats and stats.archive
    if archive then
        changed = import(archive.live) or changed
        changed = import(archive.questie) or changed
    end
    local char = Questie and Questie.db and Questie.db.char
    if type(char) == "table" and type(char.guid) == "string" and char.guid ~= ""
        and char.guid == read(UnitGUID, "player") then
        changed = import(char.journey, true) or changed
    end
    local loaded = snapshot and snapshot.loaded or false
    -- Before Questie is ready, the game may already have the full list even
    -- when its individual flags still return false.
    if not snapshot and not ready then
        local ids = read(C_QuestLog and C_QuestLog.GetAllCompletedQuestIDs)
        if type(ids) == "table" then
            loaded = true
            for _, id in ipairs(ids) do
                if quests[id] then changed = record(id) or changed end
            end
        end
    end
    for id in pairs(quests) do
        local flag = (snapshot and snapshot.completed[id]) or read(C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted, id)
        if flag == true then changed = record(id) or changed end
        if id == 79976 and type(flag) == "boolean" then loaded = true end
        local on = (snapshot and snapshot.active[id]) or read(C_QuestLog and C_QuestLog.IsOnQuest, id)
        if on == nil and snapshot then on = false end
        if on ~= nil and active[id] ~= on then active[id] = on; changed = true end
    end
    if loaded and not ready then ready, changed = true, true end
    if changed then refresh() end
end

local function location(id)
    if KH.DungeonKeys.OnKeyring(id) then return "bags" end
    local count = C_Item and C_Item.GetItemCount or GetItemCount
    local carried = read(count, id, false)
    if type(carried) == "number" and carried > 0 then return "bags" end
    local total = read(count, id, true)
    if type(total) == "number" and total > 0 then return "bank" end
end

function Secrets.Items(live)
    local changed = dirty
    for _, entry in ipairs(tracked) do
        if not found(entry) then
            local where = location(entry.item)
            if where then
                KH.settings.secretItems[entry.item] = true
                confirm(entry, live and where == "bags")
                changed = true
            elseif entry.key then
                local key = location(entry.key)
                if held[entry.key] ~= key then held[entry.key] = key; changed = true end
            end
        end
    end
    if changed then refresh() end
end

function Secrets.Start()
    -- r1 secretVisits recorded proximity, never proof of solving a secret.
    local s = KH.settings
    for _, key in ipairs({"secretItems", "secretTurnIns", "secretHints"}) do
        if type(s[key]) ~= "table" then s[key] = {} end
    end
    active, held, history, ready, dirty = {}, {}, setmetatable({}, {__mode="k"}), false, false
    initializing = true
    Secrets.Sync()
    Secrets.Items(false)
    initializing = nil
    KH.Achievements.Discoveries()
end

local green, gold = {.37, .77, .44}, {.88, .61, .23}
local function action(label, icon, run)
    return {label=label, visual={icon=icon}, run=run}
end

local function bagStep()
    local side = UnitFactionGroup("player")
    if side ~= "Horde" and side ~= "Alliance" then return nil, L("secret.loading") end
    local horde = side == "Horde"
    local start, second = horde and "ashes" or "wagon", horde and "wagon" or "ashes"
    local done = KH.settings.secretTurnIns
    -- A later accepted quest also proves the preceding turn-ins, even if some
    -- of their flags are unavailable. Never count the active quest itself.
    for i = #chain, 1, -1 do
        local q = chain[i]
        local id = q.id or (horde and q.horde or q.alliance)
        if done[id] == true and i < #chain then
            return q.target or second, L("secret.accept", i+1, #chain, chain[i+1].title)
        end
        if active[id] then
            return q.target or second, L("secret.turn", i, #chain, q.title)
        end
    end
    if not ready then return nil, L("secret.loading") end
    return start, L("secret.accept", 1, #chain, chain[1].title)
end

local function step(entry)
    if found(entry) then
        if entry.quest and KH.settings.secretTurnIns[entry.quest] == true then
            return nil, L("secret.questDone", entry.quest == 79976 and chain[#chain].title or entry.name)
        end
        return nil, L("secret.itemDone", entry.reward or entry.name)
    end
    if entry.quest == 79976 then return bagStep() end
    if entry.key then
        local key = held[entry.key]
        if key == "bank" then return nil, L("secret.bank", entry.requires) end
        if key then return entry.target, L("secret.unlock", entry.requires, entry.reward) end
        return entry.start, L("secret.key", entry.requires)
    end
    if entry.group == "books" then return entry.target, L("secret.book") end
    return entry.target, L("secret.guide")
end

local function hintCount(key)
    local count = KH.settings.secretHints[key]
    return (count == 2 or count == 3) and count or 1
end

-- Pass the requested stage, never a global reveal flag. Advancing a quest
-- while the page is open must hide the next solution and invalidate its pin.
local function detail(host, entry, back, reveal, backLabel)
    local sections, actions = {}, {}
    local key, status = step(entry)
    local function redraw(show) detail(host, entry, back, show, backLabel) end
    local done = found(entry)
    local lead = entry.group == "leads"
    local label = done and "secret.found" or (lead and "secret.leads" or "secret.current")
    if not key then
        Cards.AddSection(sections, L(label), status, nil, {icon=done and "done" or "active", color=done and green or gold})
    else
        local count, prefix = hintCount(key), "secret." .. key .. "."
        local shown = reveal == key
        if shown then
            local pin = points[key]
            local zone = pin[4] or KH.Books.ZoneName(pin[1])
            local text = ("%s  ·  %.1f, %.1f"):format(zone, pin[2], pin[3])
            Cards.AddSection(sections, L("secret.solution"), L(prefix .. "where"))
            Cards.AddLocation(sections, nil, text,
                {{map=pin[1], x=pin[2], y=pin[3], title=entry.name}}, host)
        end
        for i = 1, count do
            Cards.AddSection(sections, L("secret.hint", i), L(prefix .. i), nil,
                i == 1 and {icon="search", color=gold} or nil)
        end
        if count < 3 then
            actions[#actions+1] = action(L("secret.next", count+1), "books", function()
                KH.settings.secretHints[key] = count+1
                redraw(reveal)
            end)
        end
        actions[#actions+1] = action(L(shown and "secret.hide" or "secret.reveal"), shown and "blocked" or "pin",
            function() redraw(not shown and key or nil) end)
        if count > 1 then
            actions[#actions+1] = action(L("secret.reset"), "active", function()
                KH.settings.secretHints[key] = nil
                redraw()
            end)
        end
        Cards.AddSection(sections, nil, nil, actions)
        if entry.key then Cards.AddSection(sections, nil, L("secret.checkItems",entry.reward)) end
    end
    if entry.quest == 79976 and done then
        local names = {}
        for i, q in ipairs(chain) do names[i] = i .. ". " .. q.title end
        Cards.AddSection(sections, L("secret.finished"), names)
    end
    local card = Cards.Show(entry.name, key and status or L("secret." .. entry.group),
        sections, back, nil, nil, nil, nil, {host=host, embedded=true, backLabel=backLabel})
    card.refreshSecrets = function() redraw(key == reveal and key or nil) end
end

function UI.ShowMedalSecret(panel, entry, back)
    -- Never carry a previously revealed answer into an achievement link.
    detail(panel, entry, back, nil, L("aw.back_medal"))
end

local function catalog(host, group, missing, scroll)
    local done, total = Secrets.Progress()
    local sections, tabs, actions, card = {}, {}, {}
    local function refreshList() catalog(host, group, missing, card.scroll:GetVerticalScroll()) end
    for i, g in ipairs(groups) do
        local name = L("secret." .. g.name)
        if g.name ~= "leads" then
            local n = 0
            for _, entry in ipairs(g.entries) do if found(entry) then n = n+1 end end
            name = name .. ("  %d/%d"):format(n, #g.entries)
        end
        tabs[i] = {label=name, icon=i == 2 and "books" or "search", selected=group == g,
            run=function() catalog(host, g, missing) end}
    end
    local leads = group.name == "leads"
    for _, entry in ipairs(group.entries) do
        local doneHere = found(entry)
        if leads or not missing or not doneHere then
            local function open()
                local offset = card.scroll:GetVerticalScroll()
                detail(host, entry, function() catalog(host, group, missing, offset) end)
            end
            local _, status = step(entry)
            actions[#actions+1] = {label=entry.name, run=open,
                visual={icon=doneHere and "done" or "search", bossArt=entry.art,
                    detail=status, color=doneHere and green or nil}}
        end
    end
    if #actions == 0 then
        Cards.AddSection(sections, L("secret.complete"), L("secret.allFound"), nil, {icon="done", color=green})
    else
        Cards.AddSection(sections, nil, nil, actions)
    end
    local presentation = {host=host, embedded=true}
    if not leads then
        presentation.headerProgress = 100*done/total
        presentation.headerFilter = {label=L("pets.only_missing"), checked=missing,
            change=function(value) catalog(host, group, value) end}
    end
    card = Cards.Show(L("secret.title"), leads and L("secret.untracked") or L("secret.progress", done, total),
        sections, nil, nil, nil, nil, tabs, presentation)
    if scroll then card.scroll:SetVerticalScroll(math.min(scroll, card.scroll:GetVerticalScrollRange())) end
    card.refreshSecrets = refreshList
end

function UI.RenderSecrets(frame)
    catalog(frame.album.panel, groups[1], false)
end

function UI.OpenSecrets()
    if InCombatLockdown() then print(KH.displayName .. " · " .. L("secret.combat")); return end
    Secrets.Sync()
    Secrets.Items(false)
    UI.OpenChronicle()
    local album = UI.chronicle.album
    if album.panel.page then album.panel.page:Hide() end
    album.selectCategory("secrets")
end
