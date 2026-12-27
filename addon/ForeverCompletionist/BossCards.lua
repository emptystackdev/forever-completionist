local _, KH = ...
local UI, L, Journal = KH.UI, KH.Locale.Text, KH.BossJournal
local show, add = UI.Cards.Show, UI.Cards.AddSection
local PAGE = 8
local tabs = {{"recent", "boss.recent", "statistics"}, {"dungeons", "dungeon.list", "dungeon"},
    {"raids", "raid.title", "raids"}, {"missing", "boss.missing", "pin"}}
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
    local list = record and record.wins or boss and {}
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
        render(host, embedded, view, name, target, reopen)
    end
    local function change(delta)
        render(host, embedded, view, instance, boss, previous, index + delta, nil, query, medalFilter)
    end
    local filter, search
    if not boss then
        search = {label = L("boss.search"), text = query, count = searching and L("boss.results", #list),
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
    if not boss then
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
        if record then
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
            local info = find(row.instance, row.boss)
            actions[#actions + 1] = {label = info and info.name or row.boss, run = function() drill(row.instance, row.boss) end,
                visual = {icon = row.raid and "raids" or "dungeon", color = row.fdj and gold or green,
                    display = info and info.display, bossArt = artwork(info),
                    detail = (row.wing or row.instance) .. "  ·  " .. when(row.t) .. "  ·  " .. source(row)}}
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
    if record then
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
            backLabel = medalFilter ~= nil and L("aw.back_medal") or nil})
    if offset then card.scroll:SetVerticalScroll(math.min(offset, card.scroll:GetVerticalScrollRange())) end
    card.refreshBossJournal = function()
        scroll = card.scroll:GetVerticalScroll()
        reopen()
    end
    if embedded and host == UI.chronicle.album.panel and UI.chronicle.album.category == "raids" then
        card.refreshRaids = card.refreshBossJournal
    end
end

function UI.ShowMedalBoss(panel, item, missing, previous)
    render(panel, true, "recent", item.instance, item.boss, previous, 1, nil, nil, missing)
end

function UI.ShowGearBoss(host, instance, boss, previous)
    render(host, host and host.gearBrowser, "recent", instance, boss, previous)
end

function UI.ShowBossRecords(host, embedded, name, previous)
    render(host, embedded, "recent", name, nil, previous)
end

function UI.RenderBossJournal(frame)
    render(frame.album.panel, true, "recent")
end

function UI.OpenBossJournal()
    if InCombatLockdown() then
        print(KH.displayName .. " · " .. L("boss.combat"))
        return
    end
    UI.OpenChronicle()
    local album = UI.chronicle.album
    if album.panel.page then album.panel.page:Hide() end
    album.selectCategory("bosses")
end

local pending
function UI.RefreshBossJournal(changed)
    if not (changed or pending) then return end
    if InCombatLockdown() then pending = true; return end
    pending = nil
    local function refresh(page)
        if page and page.refreshBossJournal and page:IsVisible() then page.refreshBossJournal() end
    end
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
