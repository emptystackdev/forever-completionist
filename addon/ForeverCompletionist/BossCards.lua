local _, KH = ...
local UI, L, Journal = KH.UI, KH.Locale.Text, KH.BossJournal
local show, add = UI.Cards.Show, UI.Cards.AddSection
local PAGE = 8
local tabs = {{"recent", "boss.recent", "statistics"}, {"dungeons", "dungeon.list", "dungeon"},
    {"raids", "raid.title", "raids"}, {"missing", "boss.missing", "pin"}, {"loot", "loot.tab", "held"}}
local gold, green = {.88, .61, .23}, {.37, .77, .44}

local find, covers = Journal.Find, {}
for _, route in pairs(KH.DungeonRunStages) do
    if route.portrait then covers[route.name] = route.portrait.display end
end

local function progress(scope)
    if scope.total == 0 then return end
    local percent = 100 * scope.done / scope.total
    local shown = percent > 0 and percent < 1 and "<1" or math.floor(percent)
    return percent, L("boss.fraction", scope.done, scope.total, shown)
end

local function lootProgress(state)
    -- Reserve the same meter while the player's class or skills are loading.
    if state.pending.player or state.total == 0 then return 0, L("loot.scope") end
    local percent, fraction = progress(state)
    local label = state.unknown > 0 and L("loot.partial", state.done, state.total, state.unknown)
        or L("loot.progress", fraction)
    return percent, label .. "  ·  " .. L("loot.scope")
end

local function artwork(info)
    if info and info.item then
        local icon = C_Item and C_Item.GetItemIconByID or GetItemIcon
        return icon and icon(info.item) or "Interface\\Icons\\INV_Sword_04"
    end
end

local function profileFor(zone, name)
    local info = find(zone.name, name)
    if not info then return end
    local heading = zone.raid and L("boss.raid") or L("boss.dungeon")
    if info.level then heading = heading .. "  ·  " .. L("boss.level", info.level) end
    local storyKey = "boss.story." .. info.story
    local story = L(storyKey)
    if story == storyKey then
        story = L("boss.setting." .. zone.name)
        heading = L("boss.setting") .. (info.level and "  ·  " .. L("boss.level", info.level) or "")
    end
    return {display = info.display, npc = info.npc, artwork = artwork(info), heading = heading, body = story, raid = zone.raid}
end

-- Only entries counted by the progress bar can be missing. Extra FDJ entries
-- remain visible in the unfiltered history without adding new requirements.
local function entries(data, view, zone, onlyMissing)
    if zone then
        if onlyMissing then return Journal.Missing(data, zone) end
        return Journal.Encounters(zone)
    end
    if view == "missing" then return Journal.Missing(data) end
    if not onlyMissing then return data[view] end
    local rows = {}
    for _, instance in ipairs(data[view]) do
        if instance.done < instance.total then rows[#rows + 1] = instance end
    end
    return rows
end

local function when(stamp)
    return date("%Y-%m-%d  %H:%M", stamp)
end

local function source(win)
    return win.fdj and "Forever Dungeon Journal" or KH.displayName
end

-- Recent and the dated list under Resets use the same encounter and attribution.
local function victoryAction(win, run, stamp)
    local info = find(win.instance, win.boss)
    return {label = info and info.name or win.boss, run = run,
        visual = {icon = win.raid and "raids" or "dungeon", color = win.fdj and gold or green,
            display = info and info.display, bossArt = artwork(info),
            detail = (win.wing or win.instance) .. "  ·  " .. (stamp or when(win.t)) .. "  ·  " .. source(win)}}
end

local function pendingHint(state)
    local lines = {}
    if state.pending.player then lines[#lines + 1] = L("loot.loading") end
    if state.pending.sets then lines[#lines + 1] = L("loot.wardrobe") end
    for _, prof in ipairs(KH.RecipeBook.order) do
        if state.pending[prof] then lines[#lines + 1] = L("profession.open", KH.RecipeBook.Name(prof)) end
    end
    if #lines > 0 then return table.concat(lines, "\n") end
end

local function lootSection(sections, row, host, remember)
    local actions = {}
    for _, drop in ipairs(row.missing) do
        local entry = drop
        local gear = entry.gearSet
        local detail = entry.group
        if entry.recipe and entry.recipe.skill then detail = detail .. " " .. entry.recipe.skill end
        actions[#actions + 1] = {label = entry.name, rewardItem = entry.item, gearItem = gear and entry.item,
            visual = {icon = "held", texture = KH.Skin.CollectionIcon(gear and "sets" or "recipes", entry),
                detail = detail, color = gold},
            run = function()
                local back = remember()
                if gear then
                    UI.OpenGearSet(entry, back, host, false, nil, entry.item)
                else
                    UI.OpenCollectionEntry(UI.collections.recipes, {id = entry.id, recipe = entry.recipe,
                        status = entry.status, name = entry.name, bossNPC = row.info.npc}, back, host, nil, true)
                end
            end}
    end
    local hint = pendingHint(row)
    if #actions > 0 then add(sections, L("loot.missing"), nil, actions) end
    if hint or #actions == 0 then add(sections, L("loot.check"), hint or L("loot.collected")) end
end

-- The same detail view fits the album, a standalone plan and a Chronicle page.
-- Back keeps the caller's page, filter and scroll position.
local function render(host, embedded, view, instance, boss, previous, index, offset, query, medalFilter)
    local data = Journal.Snapshot()
    local zone = instance and data.byName[instance]
    query = query or ""
    local searching = not boss and query:find("%S") ~= nil
    local encounter = boss and find(instance, boss)
    local record = zone and zone.byName[encounter and encounter.name or boss]
    local canFilter = not boss and (zone and zone.total > 0 or not zone and (view == "dungeons" or view == "raids"))
    local onlyMissing = canFilter and KronikaAzerothPreferences.onlyMissingBosses == true
    -- A medal opens its own checklist without changing the journal preference.
    if canFilter and medalFilter ~= nil then onlyMissing = medalFilter end
    local loot, coverage
    if view == "loot" and not boss then loot, coverage = KH.BossLoot.List(query) end
    local list = loot or record and record.wins or boss and {}
        or searching and Journal.Search(data, view, zone, onlyMissing, query)
        or entries(data, view, zone, onlyMissing)
    local profile = boss and profileFor(zone, boss)
    local pages = math.max(1, math.ceil(#list / PAGE))
    index = math.max(1, math.min(index or 1, pages))
    local card, scroll
    local function reopen()
        local reset = canFilter and medalFilter == nil and onlyMissing ~= (KronikaAzerothPreferences.onlyMissingBosses == true)
        render(host, embedded, view, instance, boss, previous, reset and 1 or index, not reset and scroll, query, medalFilter)
    end
    local function drill(name, target)
        scroll = card.scroll:GetVerticalScroll()
        render(host, embedded, view, name, target, reopen, nil, nil, loot and query or nil)
    end
    local function change(delta)
        render(host, embedded, view, instance, boss, previous, index + delta, nil, query, medalFilter)
    end
    local filter, search
    if not boss then
        search = {label = L(loot and "loot.search" or "boss.search"), text = query, count = searching and L("boss.results", #list),
            change = function(text)
                render(host, embedded, view, instance, nil, previous, 1, nil, text, medalFilter)
            end}
    end
    if canFilter then
        filter = {label = L((zone or searching) and "boss.onlyMissing" or "overview.hide_completed"), checked = onlyMissing,
            change = function(checked)
                if medalFilter ~= nil then medalFilter = checked
                else KronikaAzerothPreferences.onlyMissingBosses = checked end
                render(host, embedded, view, instance, nil, previous, 1, nil, query, medalFilter)
            end}
    end
    local title, subtitle, sections, navigation, percent = L("boss.title"), "", {}, nil, nil
    if boss then
        title, subtitle = encounter and encounter.name or boss, encounter and encounter.wing or instance
    elseif zone then
        title = instance
    else
        navigation = {}
        for _, spec in ipairs(tabs) do
            local key = spec[1]
            local all = data.progress.recent
            local label = key == "missing" and L(spec[2], all.total - all.done) or L(spec[2])
            if searching and key == "recent" then label = L("quest.all") end
            navigation[#navigation + 1] = {label = label, icon = spec[3], selected = view == key,
                run = function() render(host, embedded, key, nil, nil, nil, 1, nil, query) end}
        end
    end
    if loot then
        percent, subtitle = lootProgress(coverage)
    elseif not boss then
        local scope = zone or data.progress[view] or data.progress.recent
        local fraction
        percent, fraction = progress(scope)
        if fraction then
            subtitle = L("boss.progress", fraction, scope.total - scope.done, scope.count)
        else
            subtitle = L("boss.summary", #zone.bosses, zone.count)
        end
    end
    local actions, dates = {}, {}
    for i = (index - 1) * PAGE + 1, math.min(#list, index * PAGE) do
        local row = list[i]
        if loot then
            local info = row.info
            local extra = #row.missing > 1 and ("  +" .. (#row.missing - 1)) or ""
            actions[#actions + 1] = {label = info.name, run = function() drill(row.instance, info.name) end,
                visual = {icon = "dungeon", display = info.display, color = gold,
                    detail = (info.wing or row.instance) .. "  ·  " .. row.missing[1].name .. extra}}
        elseif record then
            dates[#dates + 1] = when(row.t) .. "  ·  " .. source(row)
            if row.wing then dates[#dates] = dates[#dates] .. "  ·  " .. row.wing end
        elseif zone or view == "missing" or searching then
            local location = instance or row.instance
            local info = find(location, row.name)
            local hint
            if row.wins then
                hint = L("boss.kills", #row.wins)
                if not searching or zone then hint = hint .. "  ·  " .. L("boss.last", when(row.last)) end
            elseif info and info.level then
                hint = L("boss.level", info.level)
            end
            local where = info and info.wing or (not zone and location)
            if where then hint = where .. (hint and "  ·  " .. hint or "") end
            if not info then
                hint = L("boss.outside") .. (hint and "  ·  " .. hint or "")
            end
            actions[#actions + 1] = {label = row.name, run = function() drill(location, row.name) end,
                visual = {icon = row.wins and "done" or "raids", color = row.wins and green or nil,
                    display = info and info.display, bossArt = artwork(info), muted = not row.wins, detail = hint}}
        elseif view == "recent" then
            actions[#actions + 1] = victoryAction(row, function() drill(row.instance, row.boss) end)
        else
            local fill, fraction = progress(row)
            local info = row.count > 0 and L("boss.kills", row.count)
                .. "  ·  " .. L("boss.last", when(row.last)) or L("boss.noRecords")
            local cover = covers[row.name]
            local latest = row.bosses[1] and find(row.name, row.bosses[1].name)
            if row.raid then
                local list = KH.BossData[row.name]
                cover = latest and latest.display or list and list[1][3]
            end
            actions[#actions + 1] = {label = row.name, run = function() drill(row.name) end,
                visual = {icon = row.raid and "raids" or "dungeon", detail = info, display = cover,
                    tally = fraction, progress = fill, color = fill == 100 and green or row.count > 0 and gold or nil}}
        end
    end
    local drops = boss and KH.BossLoot.ForBoss(instance, boss, query)
    if drops and index == 1 then
        lootSection(sections, drops, host, function()
            scroll = card.scroll:GetVerticalScroll()
            return reopen
        end)
    end
    if loot then
        local hint = pendingHint(coverage)
        if #actions > 0 then
            add(sections, L("loot.targets", #list), nil, actions)
        elseif searching then
            add(sections, L("search.no_matches"), L("boss.searchHint"))
        elseif not hint then
            add(sections, L("loot.check"), coverage.eligible and L("loot.collected") or L("loot.unavailable"))
        end
        if hint then add(sections, L("loot.check"), hint, nil, {icon = "info", color = gold}) end
    elseif record then
        add(sections, L("boss.kills", #list), {L("boss.first", when(list[#list].t)), L("boss.last", when(list[1].t))},
            nil, {icon = "done", color = green})
        add(sections, L("boss.history"), dates)
    elseif searching and #list == 0 then
        add(sections, L("search.no_matches"), L("boss.searchHint"), nil, {icon = "search", color = gold})
    elseif not boss and #list == 0 and (onlyMissing or view == "missing") then
        add(sections, L("boss.complete"), L(onlyMissing and "boss.completeHint" or "boss.completeAll"),
            nil, {icon = "done", color = green})
    elseif boss or #list == 0 then
        add(sections, L("boss.noRecords"), L("boss.empty"), nil, {icon = "info", color = gold})
    elseif zone and not onlyMissing and not searching then
        local split = math.max(0, math.min(#actions, #zone.bosses - (index - 1) * PAGE))
        if split > 0 then add(sections, nil, nil, {unpack(actions, 1, split)}) end
        if split < #actions then
            add(sections, L("boss.unrecorded"), nil, {unpack(actions, split + 1)})
        end
    else
        add(sections, nil, nil, actions)
    end
    if not zone and view == "recent" and index == 1 and not searching then
        add(sections, nil, data.imported > 0 and L("boss.imported", data.imported) or L("boss.optional"))
    end
    card = show(title, subtitle, sections, previous, {index = index, total = pages, change = change}, nil, nil,
        navigation, {host = host, embedded = embedded, bossProfile = profile, headerProgress = percent,
            headerFilter = filter, search = search,
            headerAction = navigation and {label = L("locks.button"), icon = "blocked", run = function()
                scroll = card.scroll:GetVerticalScroll()
                UI.ShowLockouts(host, reopen)
            end},
            backLabel = medalFilter ~= nil and L("aw.back_medal") or view == "loot" and boss and L("loot.backList") or nil})
    if offset then card.scroll:SetVerticalScroll(math.min(offset, card.scroll:GetVerticalScrollRange())) end
    card.refreshBossJournal = function()
        scroll = card.scroll:GetVerticalScroll()
        reopen()
    end
    if loot then
        card.refreshLoot = function()
            local rows, state = KH.BossLoot.List(query)
            if #rows ~= #loot or state.done ~= coverage.done or state.total ~= coverage.total
                or state.unknown ~= coverage.unknown or pendingHint(state) ~= pendingHint(coverage) then
                return card.refreshBossJournal()
            end
            for i, row in ipairs(rows) do
                if not KH.BossLoot.SameDrops(row, loot[i]) then return card.refreshBossJournal() end
            end
        end
    elseif boss and KH.BossLoot.Reviewed(instance, boss) then
        card.refreshLoot = function()
            if not KH.BossLoot.SameDrops(drops, KH.BossLoot.ForBoss(instance, boss, query)) then card.refreshBossJournal() end
        end
    end
    if embedded and host == UI.chronicle.album.panel and UI.chronicle.album.category == "raids" then
        card.refreshRaids = card.refreshBossJournal
    end
end

function UI.BossHistoryAction(host, win, remember)
    return victoryAction(win, function()
        -- Both lists point at the same saved fight, even for repeated kills and aliases.
        local zone = Journal.Snapshot().byName[win.instance]
        local record = zone and zone.byName[win.boss]
        local page = 1
        if record then
            for i, fight in ipairs(record.wins) do
                if fight == win then page = math.ceil(i / PAGE); break end
            end
        end
        render(host, true, "recent", win.instance, win.boss, remember(), page)
    end, date("%H:%M", win.t))
end

function UI.ShowMedalBoss(panel, item, missing, previous)
    render(panel, true, "recent", item.instance, item.boss, previous, 1, nil, nil, missing)
end

function UI.ShowGearBoss(host, instance, boss, previous)
    render(host, host and host ~= UI.chronicle, "recent", instance, boss, previous)
end

function UI.ShowBossRecords(host, embedded, name, previous)
    render(host, embedded, "recent", name, nil, previous)
end

function UI.RenderBossJournal(frame)
    render(frame.album.panel, true, "recent")
end

function UI.OpenBossJournal(view)
    if InCombatLockdown() then
        print(KH.displayName .. " · " .. L("boss.combat"))
        return
    end
    UI.OpenChronicle()
    local album = UI.chronicle.album
    if album.panel.page then album.panel.page:Hide() end
    album.selectCategory("bosses")
    if view == "loot" then render(album.panel, true, "loot") end
    if view == "resets" then UI.ShowLockouts(album.panel, function() render(album.panel, true, "recent") end) end
end

local function visitPages(refresh)
    refresh(UI.questCard)
    if UI.ChronicleVisible() then
        refresh(UI.chronicle.page)
        refresh(UI.chronicle.album.panel.page)
        local awards = UI.chronicle.achievements
        if awards then refresh(awards.body.page) end
        local gear = UI.chronicle.album.gear
        if gear then refresh(gear.page) end
    end
end

local pending, pendingLoot
function UI.RefreshBossLoot(view)
    if InCombatLockdown() then pendingLoot = true; return end
    pendingLoot = nil
    visitPages(function(page)
        if page and page.refreshLoot and page:IsVisible() and (view ~= "bags" or page.collection) then
            page.refreshLoot(view)
        end
    end)
end

function UI.RefreshBossJournal(changed)
    if pendingLoot and not InCombatLockdown() then UI.RefreshBossLoot() end
    if not (changed or pending) then return end
    if InCombatLockdown() then pending = true; return end
    pending = nil
    visitPages(function(page)
        if page and page.refreshBossJournal and page:IsVisible() then page.refreshBossJournal() end
    end)
end
