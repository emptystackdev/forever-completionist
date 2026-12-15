local _, KH = ...
local Stats = {recentLimit = 5}
KH.Statistics = Stats

-- Only actual turn-ins count. Completion flags do not provide dates or repeats.
local totals = {"count", "xp", "money", "xpKnown", "moneyKnown", "historical", "rested", "restedOnly", "traced"}
local function bucket(count)
    return {count = count or 0, xp = 0, money = 0, xpKnown = 0, moneyKnown = 0,
        historical = 0, rested = 0, restedOnly = 0, traced = 0, recent = {}}
end

local session = bucket()
local calendar, owner, checked

local function dayKey(stamp)
    return date("%Y-%m-%d", stamp):sub(1, 10)
end

local function localNoon(stamp)
    return stamp + (12 - (tonumber(date("%H", stamp)) or 12)) * 3600
end

local function dates(first)
    local now = time and time()
    local today = dayKey(now)
    if not calendar or calendar[1] ~= today then
        calendar = {today, noon = now and localNoon(now)}
    end
    -- Extend the calendar in whole weeks on demand, starting at local noon
    -- to avoid skipping a date across daylight saving changes.
    while #calendar % 7 ~= 0 or (first and calendar[#calendar] > first) do
        local n = #calendar
        local key = dayKey(calendar.noon and calendar.noon - n * 86400)
        if n % 7 == 0 and key >= calendar[n] then break end
        calendar[n + 1] = key
    end
    return calendar
end

local function advanceStreak(d, key, previous)
    if d.last == key then return end
    d.streak = d.last and d.last == previous and d.streak + 1 or 1
    d.longest = math.max(d.longest, d.streak)
    d.last = key
end

local function initialize(keys)
    local d = {days = {}, all = bucket(), best = bucket(), first = keys[1], streak = 0, longest = 0}
    -- Preserve the early 0.30 counters until Journey can identify a full day.
    local old = KH.settings.adventure
    if type(old) == "table" and type(old.days) == "table" then
        d.all = bucket(tonumber(old.total))
        d.best = bucket(tonumber(old.best))
        for key, n in pairs(old.days) do
            if type(key) == "string" and key:match("^%d%d%d%d%-%d%d%-%d%d$") and key < d.first
                and (tonumber(n) or 0) > 0 then d.first = key end
        end
        keys = dates(d.first)
        for i = #keys, 1, -1 do
            local key = keys[i]
            local n = tonumber(old.days[key])
            if n and n > 0 then
                d.days[key] = bucket(n)
                if n >= d.best.count then d.best, d.record = bucket(n), key end
                advanceStreak(d, key, keys[i + 1])
            end
        end
    end
    KH.settings.statistics = d
    return d
end

local function state()
    local keys = dates()
    local d = KH.settings.statistics
    if type(d) ~= "table" then d = initialize(keys) end
    if owner ~= d then
        owner, session = d, bucket()
        -- Per-character SavedVariables. Keep the daily index and full archive.
        -- Each list is ordered and preserves distinct repetitions of a quest.
        if not d.archive then d.archive = {version = 1, live = {}, questie = {}} end
    end
    return d, keys
end

function Stats.Start()
    local d = state()
    -- Lock the boundary before Questie is ready. A live turn-in can arrive
    -- during loading. Older builds only know the first calendar day.
    if d.all.count == 0 and not d.cutoff and time then d.cutoff = time() end
end

local function reward(value)
    if issecretvalue and issecretvalue(value) then return end
    if type(value) == "number" and value >= 0 then return value end
end

local function update(b, xp, money, entry)
    b.count = b.count + 1
    if xp then b.xp, b.xpKnown = b.xp + xp, b.xpKnown + 1 end
    if money then b.money, b.moneyKnown = b.money + money, b.moneyKnown + 1 end
    if entry then
        if entry.historical then
            b.historical = b.historical + 1
            if xp then b.rested = b.rested + 1 end
            if entry.restedOnly then b.restedOnly = b.restedOnly + 1 end
        end
        table.insert(b.recent, 1, entry)
        b.recent[Stats.recentLimit + 1] = nil
    end
end

local function addTotals(to, from)
    for _, k in ipairs(totals) do to[k] = to[k] + (from[k] or 0) end
end

local function prepend(older, newer)
    if not older then return newer end
    addTotals(older, newer)
    for i = #newer.recent, 1, -1 do
        table.insert(older.recent, 1, newer.recent[i])
        older.recent[Stats.recentLimit + 1] = nil
    end
    return older
end

local function historyBuckets(events)
    local days = {}
    for _, row in ipairs(events) do
        local key = row.day or dayKey(row.stamp)
        if not days[key] then days[key] = bucket() end
        local entry = {id = row.id, day = key, historical = true}
        if row.day then entry.restedOnly = true
        else entry.clock = date("%H:%M", row.stamp) end
        update(days[key], row.xp, nil, entry)
    end
    return days
end

-- The prototype stored daily counts without IDs. Only replace those slots
-- when every other turn-in that day is accounted for in our live archive.
local function countedDays(d)
    local old = KH.settings.adventure
    if d.cutoff or type(old) ~= "table" or type(old.days) ~= "table" then return end
    local pending = {}
    for key, count in pairs(old.days) do
        local b, n = d.days[key], tonumber(count)
        if b and n and n > 0 and (b.historical or 0) == 0 then pending[key] = n end
    end
    if not next(pending) then return end
    local live = {}
    for _, row in ipairs(d.archive.live) do
        local key = dayKey(row.stamp)
        if pending[key] then live[key] = (live[key] or 0) + 1 end
    end
    for key, n in pairs(pending) do
        if d.days[key].count ~= n + (live[key] or 0) then pending[key] = nil end
    end
    if next(pending) then return pending end
end

local function readCountedDays(d, pending)
    -- Questie can already contain our live events when it becomes ready.
    -- Exclude the whole boundary second, even for different quest IDs.
    local firstLive = d.archive.live[1]
    local rows = KH.ReadQuestHistory(firstLive and firstLive.stamp or time() + 1)
    if not rows then return end
    local counts, events = {}, {}
    for _, row in ipairs(rows) do
        local key = dayKey(row.stamp)
        if pending[key] then counts[key] = (counts[key] or 0) + 1 end
    end
    for _, row in ipairs(rows) do
        local key = dayKey(row.stamp)
        if (not d.historyImported and key < d.first) or (pending[key] and counts[key] == pending[key]) then
            events[#events + 1] = row
        end
    end
    return events
end

local function combineHistory(d, events, pending)
    local days, all = historyBuckets(events), bucket()
    local expected = d.all.count + #events
    for key, b in pairs(d.days) do
        -- Matched Journey rows add details, but their count is already in b.
        if days[key] and pending and pending[key] then
            expected = expected - pending[key]
            days[key].count = 0
        end
        days[key] = prepend(days[key], b)
    end
    local first = events[1].day or dayKey(events[1].stamp)
    local summary = {longest = 0, streak = 0, best = d.best, record = d.record,
        first = first < d.first and first or d.first}
    local keys = dates(summary.first)
    for i = #keys, 1, -1 do
        local key = keys[i]
        local b = days[key]
        if b then
            prepend(all, b)
            advanceStreak(summary, key, keys[i + 1])
            if b.count >= summary.best.count then summary.best, summary.record = b, key end
        end
    end
    if all.count ~= expected then return end
    summary.days, summary.all = days, all
    return summary
end

local function importJourney(d)
    local pending = countedDays(d)
    if d.historyImported and not pending and (#d.archive.questie > 0 or not d.cutoff) then checked = d; return end
    if not d.historyImported or pending then
        -- An undated prototype total could overlap earlier Journey entries.
        local dated = 0
        for _, b in pairs(d.days) do dated = dated + b.count end
        if dated ~= d.all.count then checked = d; return end
    end
    local ok, events
    if pending then
        ok, events = pcall(readCountedDays, d, pending)
    else
        ok, events = pcall(KH.ReadQuestHistory, d.cutoff, d.first)
    end
    if not ok then checked = d; return end
    if not events then return end
    checked = d
    -- Journey may first become available after a RestedXP-only import.
    -- Do not count those IDs again when the original log is restored.
    if d.archive.rested and #d.archive.rested > 0 and #events > 0 then
        local taken, remaining = {}, {}
        for _, row in ipairs(d.archive.rested) do taken[row.id] = true end
        for _, row in ipairs(events) do
            if not taken[row.id] then remaining[#remaining + 1] = row end
        end
        events = remaining
    end
    if #events == 0 then return end
    if d.historyImported and not pending then
        -- Upgrade the early build's 28-day chart. Only restore the original
        -- pre-login range, leaving all existing counters and live days intact.
        if #events ~= d.all.historical then return end
        local valid, days = pcall(historyBuckets, events)
        if not valid then return end
        for key, b in pairs(days) do if not d.days[key] then d.days[key] = b end end
        d.archive.questie = events
        return true
    end
    -- Do not replay QUEST_TURNED_IN. Only merge statistics, leaving the
    -- session, completion flags, alerts and both source addons untouched.
    local combined, summary = pcall(combineHistory, d, events, pending)
    if not combined or not summary then return end
    if d.historyImported then
        -- Existing Journey days and newly matched days are disjoint. Keep
        -- both lists in chronological order, including ties within a day.
        local merged, i = {}, 1
        for _, row in ipairs(d.archive.questie) do
            while events[i] and events[i].stamp < row.stamp do
                merged[#merged + 1] = events[i]
                i = i + 1
            end
            merged[#merged + 1] = row
        end
        for j = i, #events do merged[#merged + 1] = events[j] end
        events = merged
    end
    for k, v in pairs(summary) do d[k] = v end
    -- ReadQuestHistory creates our own records, separate from both source addons.
    d.archive.questie = events
    d.historyImported = true
    return true
end

local function importRested(d)
    local archive = d.archive
    -- Older prototype totals may include unidentified hand-ins. Only extend
    -- an archive whose original login boundary and every ID are known.
    if archive.rested or not d.cutoff or #archive.live + #archive.questie ~= d.all.count then return end
    local events = KH.ReadRestedHistory(archive, dayKey(d.cutoff))
    if not events then return end
    if #events > 0 then
        local summary = combineHistory(d, events)
        if not summary then return end
        for k, v in pairs(summary) do d[k] = v end
    end
    -- The saved rows also serve as the per-character one-time import marker.
    archive.rested = events
    return #events > 0
end

local function addPayment(b, money)
    b.money = b.money + money
    b.moneyKnown = b.moneyKnown + 1
    b.traced = (b.traced or 0) + 1
end

function Stats.LoadHistory()
    if checked == KH.settings.statistics then return end
    local d = state()
    local changed = importJourney(d)
    local archive = d.archive
    if not archive.rested then
        -- Optional addon data cannot prevent Journey, Trace or live tracking.
        local ok, added = pcall(importRested, d)
        if ok and added then changed = true end
    end
    if checked == d and not archive.traceRead then
        KH.ReadQuestMoney(archive, function(payments)
            if KH.settings.statistics ~= d or d.archive ~= archive then return end
            for _, row in ipairs(archive.questie) do
                local money = payments[row]
                if money and row.money == nil then
                    local key = dayKey(row.stamp)
                    local day = d.days[key]
                    if day then
                        row.money = money
                        addPayment(day, money)
                        addPayment(d.all, money)
                        if d.record == key and d.best ~= day then addPayment(d.best, money) end
                    end
                end
            end
            archive.traceRead = true
            if next(payments) and KH.UI.chronicle then
                KH.StatisticsPanel.Render(KH.UI.chronicle.statistics)
            end
        end)
    end
    return changed
end

function Stats.TurnIn(id, xp, money)
    local d, keys = state()
    local key = keys[1]
    local b = d.days[key] or bucket()
    d.days[key] = b
    advanceStreak(d, key, keys[2])
    xp, money, id = reward(xp), reward(money), reward(id)
    local stamp = time and time()
    local live = d.archive.live
    -- One event per turn-in, even for the same ID in the same second.
    -- Keep missing rewards nil and genuine zero rewards as zero.
    live[#live + 1] = {id = id, stamp = stamp, level = reward(UnitLevel and UnitLevel("player")),
        xp = xp, money = money}
    local entry = id and id > 0 and {id = id, day = key, clock = date("%H:%M", stamp)}
    update(b, xp, money, entry)
    update(session, xp, money, entry)
    update(d.all, xp, money, entry)
    if b.count >= d.best.count then
        -- Keep a snapshot of the record and its last few turn-ins.
        d.record, d.best = key, {}
        for k, v in pairs(b) do d.best[k] = v end
        d.best.recent = {unpack(b.recent)}
    end
end

function Stats.Read(page)
    local d = state()
    local keys = dates(d.first)
    local pages = #keys / 7
    page = math.max(1, math.min(pages, page or 1))
    local streak = (d.last == keys[1] or d.last == keys[2]) and d.streak or 0
    local result = {page = page, pages = pages, week = {}, sum = bucket(), active = 0, tracked = 0,
        today = d.days[keys[1]] or bucket(), session = session, best = d.best, all = d.all,
        date = keys[1], first = d.first, record = d.record, streak = streak, longest = d.longest}
    for i = 1, 7 do
        local key = keys[page * 7 + 1 - i]
        local b = d.days[key] or bucket()
        result.week[i] = {day = key, tracked = key >= d.first, data = b}
        if key >= d.first then result.tracked = result.tracked + 1 end
        if b.count > 0 then result.active = result.active + 1 end
        addTotals(result.sum, b)
    end
    for i = 7, 1, -1 do
        for _, entry in ipairs(result.week[i].data.recent) do
            if #result.sum.recent == Stats.recentLimit then return result end
            table.insert(result.sum.recent, entry)
        end
    end
    return result
end
