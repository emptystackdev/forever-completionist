local _, KH = ...
local UI, L, Journal = KH.UI, KH.Locale.Text, KH.BossJournal
local add = UI.Cards.AddSection
local gold, muted = {.86, .59, .22}, {.49, .43, .32}
local TIMEOUT = 8
local WINS_PER_PAGE = 6

-- The client reports remaining seconds, not a calendar or individual loot rights.
-- Never persist these answers or feed encounterProgress into the kill journal.
local function readEntry(index, now)
    local name, id, seconds, difficulty, locked, _, high, raid, _, mode, total, killed, _, map =
        GetSavedInstanceInfo(index)
    if locked == false or locked == 0 then return false end -- Historical ID.
    if (locked ~= true and locked ~= 1) or type(name) ~= "string" or not name:find("%S") then return end
    local entry = {name = name, index = index}
    if type(raid) == "boolean" then entry.raid = raid end
    if type(mode) == "string" and mode:find("%S") then entry.mode = mode end
    if type(seconds) == "number" and seconds > 0 and seconds < 2147483647 then
        entry.reset = now + math.ceil(seconds)
    end
    if type(total) == "number" and total > 0 and total < 1000 and total == math.floor(total)
        and type(killed) == "number" and killed >= 0 and killed <= total and killed == math.floor(killed) then
        entry.progress = L("locks.progress", killed, total)
    end
    if type(id) == "number" and id > 0 then
        entry.key = table.concat({name, tostring(difficulty), tostring(high), tostring(id)}, "/")
    end
    entry.zone = Journal.SavedZone(name, map, entry.raid)
    return entry
end

local function snapshot(now)
    local ok, count = pcall(GetNumSavedInstances)
    if not ok or type(count) ~= "number" or count < 0 or count > 1000 or count ~= math.floor(count) then return end
    local rows, seen = {}, {}
    for i = 1, count do
        local valid, entry = pcall(readEntry, i, now)
        if not valid or entry == nil then
            rows.partial = true
        elseif entry and not seen[entry.key] then
            if entry.key then seen[entry.key] = true end
            rows[#rows + 1] = entry
        end
    end
    table.sort(rows, function(a, b)
        if a.reset ~= b.reset then return (a.reset or math.huge) < (b.reset or math.huge) end
        if a.name ~= b.name then return a.name < b.name end
        return a.index < b.index
    end)
    return rows
end

local function resetLabel(entry, now)
    if not entry.reset then return L("locks.unknown") end
    local seconds = entry.reset - now
    local minutes = math.floor(seconds / 60)
    local remaining = minutes < 1 and L("locks.soon") or minutes < 60 and L("locks.minutes", minutes)
        or L("locks.hours", math.floor(minutes / 60), minutes % 60)
    return L("locks.when", date("%Y-%m-%d  %H:%M", entry.reset), remaining)
end

local function entries(sections, rows, now, history, host, remember)
    local actions, listed = {}, {}
    for index, entry in ipairs(rows) do
        local first = index == 1 and entry.reset
        local detail = {}
        if entry.raid ~= nil then detail[1] = L(entry.raid and "locks.raid" or "locks.dungeon") end
        if entry.mode then detail[#detail + 1] = entry.mode end
        if entry.progress then detail[#detail + 1] = entry.progress end
        local text = resetLabel(entry, now)
        if #detail > 0 then text = text .. "\n" .. table.concat(detail, "  ·  ") end
        local icon = entry.raid == nil and "blocked" or entry.raid and "raids" or "dungeon"
        add(sections, entry.name, text, nil, {icon = icon,
            color = first and gold or muted, kicker = first and L("locks.next") or nil})
        local zone = history.byName[entry.zone]
        if zone and not listed[zone.name] then
            listed[zone.name] = true
            actions[#actions + 1] = {label = zone.name, visual = {icon = "album",
                detail = zone.count > 0 and L("boss.kills", zone.count) or L("boss.noRecords")},
                run = function() UI.ShowBossRecords(host, true, zone.name, remember()) end}
        end
    end
    if rows.partial then add(sections, L("locks.partial"), L("locks.retry"), nil, {icon = "info"}) end
    if #rows == 0 and not rows.partial then
        add(sections, L("locks.empty"), L("locks.scope"), nil, {icon = "info", color = muted})
    end
    if #actions > 0 then add(sections, L("locks.journals"), nil, actions) end
end

-- Only the character's journal supplies these rows, even when the save query fails.
local function victories(sections, wins, index, host, remember)
    add(sections, L("locks.history"), #wins > 0 and L("locks.lifetime", #wins) or L("locks.noWins"))
    local day, actions
    for i = (index - 1) * WINS_PER_PAGE + 1, math.min(index * WINS_PER_PAGE, #wins) do
        local win = wins[i]
        local stamp = date("%Y-%m-%d", win.t)
        if stamp ~= day then
            if actions then add(sections, day, nil, actions) end
            day, actions = stamp, {}
        end
        actions[#actions + 1] = UI.BossHistoryAction(host, win, remember)
    end
    if actions then add(sections, day, nil, actions) end
end

-- Keep the request local to the visible page. Only UPDATE_INSTANCE_INFO confirms
-- a response (including a genuine zero). Late events cannot reopen a closed page.
function UI.ShowLockouts(host, back, index, savedScroll)
    if InCombatLockdown() then print(KH.displayName .. " · " .. L("boss.combat")); return end
    local card, rows, deadline, nextTick, nextLabel, deferred, update
    local function remember()
        local scroll = card.scroll:GetVerticalScroll()
        return function() UI.ShowLockouts(host, back, index, scroll) end
    end
    local function draw(focusHistory)
        local sections = {}
        local scroll = savedScroll or (card and card.scroll:GetVerticalScroll()) or 0
        local history = Journal.Snapshot()
        if rows then
            local now = time()
            entries(sections, rows, now, history, host, remember)
            nextLabel = now + 60
        elseif deadline then
            add(sections, L("locks.loading"), L("locks.scope"), nil, {icon = "active"})
        else
            add(sections, L("locks.unavailable"), L("locks.retry"), nil, {icon = "info"})
        end
        local start = #sections + 1
        local pages = math.max(1, math.ceil(#history.recent / WINS_PER_PAGE))
        index = math.max(1, math.min(index or 1, pages))
        victories(sections, history.recent, index, host, remember)
        local page = {index = index, total = pages, change = function(delta)
            index = index + delta
            draw(true)
        end}
        local subtitle = UnitName("player") or ""
        if rows then
            subtitle = subtitle .. "  ·  " .. L(rows.partial and "locks.confirmed" or "locks.active", #rows)
        end
        subtitle = subtitle .. "  ·  " .. L("locks.rewards")
        local timed = rows and rows[1] and rows[1].reset
        card = UI.Cards.Show(L("locks.title"), subtitle, sections, back, page, nil, nil, nil, {
            embedded = true, host = host, backLabel = L("locks.back"),
            headerAction = {label = L("panel.refresh"), icon = "active", disabled = deadline ~= nil,
                run = function() update("refresh") end,
                tick = (deadline or timed) and function() update("tick") end or nil}
        })
        if focusHistory then scroll = card.sections[start].offset end
        if not deadline or focusHistory then savedScroll = nil end
        if scroll > 0 then card.scroll:SetVerticalScroll(math.min(scroll, card.scroll:GetVerticalScrollRange())) end
        card.updateLockouts = update
        card.refreshBossJournal = function() update("refresh") end
        nextTick = GetTime() + 1
    end

    local function request()
        if card and not deadline then savedScroll = card.scroll:GetVerticalScroll() end
        rows, deadline = nil, nil
        local available = type(RequestRaidInfo) == "function" and type(GetNumSavedInstances) == "function"
            and type(GetSavedInstanceInfo) == "function"
        if available then deadline = GetTime() + TIMEOUT end
        draw()
        if deadline and not pcall(RequestRaidInfo) then deadline = nil; draw() end
    end

    update = function(event)
        if event == "tick" and GetTime() < nextTick then return end
        if InCombatLockdown() then
            if event ~= "tick" then deferred = true else nextTick = GetTime() + 1 end
            return
        end
        if event == "PLAYER_REGEN_ENABLED" then
            if not deferred then return end
            deferred = nil
            request()
        elseif event == "UPDATE_INSTANCE_INFO" then
            deadline, rows = nil, snapshot(time())
            draw()
        elseif event == "tick" then
            nextTick = GetTime() + 1
            if deadline then
                if GetTime() >= deadline then deadline = nil; draw() end
            elseif rows and rows[1] and rows[1].reset then
                local now = time()
                if now >= rows[1].reset then request()
                elseif now >= nextLabel then draw() end
            end
        elseif not deadline or event == "PLAYER_ENTERING_WORLD" then
            request()
        end
    end
    request()
end
