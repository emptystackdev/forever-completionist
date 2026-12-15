local _, KH = ...

-- Only inspect the active character. A name can be reused after a reroll.
local function restedLevels(guid)
    local profiles = type(RXPCTrackingData) == "table" and RXPCTrackingData.profiles
    if type(profiles) ~= "table" then return end
    -- AceDB may retain multiple profiles for the same GUID after a rename.
    local keys = RXPCTrackingData.profileKeys
    local key = type(keys) == "table" and keys[KH.UI.PlayerName()]
    if key then
        local profile = profiles[key]
        if type(profile) == "table" and profile.trackedGuid == guid and type(profile.levels) == "table" then
            return profile.levels
        end
        return
    end
    local found
    for _, profile in pairs(profiles) do
        if type(profile) == "table" and profile.trackedGuid == guid and type(profile.levels) == "table" then
            if found then return end
            found = profile.levels
        end
    end
    return found
end

local function positive(n)
    return type(n) == "number" and n > 0 and n % 1 == 0
end

-- RestedXP keeps one value per level/zone/quest, without individual dates.
-- Match both ID and level, and discard ambiguous matches on either side.
local function matchedXP(guid, byLevel)
    local levels = restedLevels(guid)
    if not levels then return end
    local matches = {}
    for level, candidates in pairs(byLevel) do
        local zones = type(levels[level]) == "table" and levels[level].quests
        if type(zones) == "table" then
            for _, quests in pairs(zones) do
                if type(quests) == "table" then
                    for id, xp in pairs(quests) do
                        local entry = candidates[id]
                        if entry and positive(xp) then
                            matches[entry] = matches[entry] == nil and xp or false
                        end
                    end
                end
            end
        end
    end
    return matches
end

function KH.ReadQuestHistory(cutoff, firstDay)
    local guid = UnitGUID and UnitGUID("player")
    if (issecretvalue and issecretvalue(guid)) or type(guid) ~= "string" or guid == "" then return end
    local char = Questie and Questie.db and Questie.db.char
    if type(char) ~= "table" or char.guid ~= guid or type(char.journey) ~= "table" then return end
    local events, seen, byLevel = {}, {}, {}
    local now = time()
    for index, row in ipairs(char.journey) do
        if type(row) == "table" and row.Event == "Quest" and row.SubType == "Complete"
            and positive(row.Quest) and positive(row.Timestamp) and row.Timestamp <= now then
            local stamp, id, level = row.Timestamp, row.Quest, row.Level
            local key = id .. "/" .. stamp
            if not seen[key] then
                seen[key] = true
                local entry = {id = id, stamp = stamp, index = index, level = positive(level) and level or nil}
                if (cutoff and stamp < cutoff) or (not cutoff and date("%Y-%m-%d", stamp) < firstDay) then
                    events[#events + 1] = entry
                end
                -- A later repetition may have overwritten the XP for an earlier one.
                if positive(level) then
                    byLevel[level] = byLevel[level] or {}
                    local ids = byLevel[level]
                    ids[id] = ids[id] == nil and entry or false
                end
            end
        end
    end
    if #events > 0 then
        -- Unexpected data in an optional addon must not block Questie history.
        local ok, matches = pcall(matchedXP, guid, byLevel)
        if ok and matches then
            for entry, xp in pairs(matches) do if xp then entry.xp = xp end end
        end
        table.sort(events, function(a, b)
            if a.stamp == b.stamp then return a.index < b.index end
            return a.stamp < b.stamp
        end)
        -- The original Journey position is only a tie-breaker, not part of our save.
        for _, entry in ipairs(events) do entry.index = nil end
    end
    return events
end

-- RestedXP records the game's calendar at level boundaries, not at each
-- hand-in. Keep the calendar day without manufacturing a turn-in time.
local function calendarMinute(t)
    if type(t) ~= "table" then return end
    local y, m, d, h, min = t.year, t.month, t.monthDay, t.hour, t.minute
    if not positive(y) or y < 2004 or y > 9999 or not positive(m) or m > 12
        or not positive(d) or not (h == 0 or positive(h)) or h > 23
        or not (min == 0 or positive(min)) or min > 59 then return end
    local leap = y % 4 == 0 and (y % 100 ~= 0 or y % 400 == 0)
    local days = {31, leap and 29 or 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31}
    if d > days[m] then return end
    return ("%04d-%02d-%02d"):format(y, m, d), h * 60 + min
end

local function levelDay(t, boundary)
    if type(t) ~= "table" then return end
    local first, start = calendarMinute(t.dateStarted)
    local last, finish = calendarMinute(t.dateFinished)
    if first and first == last and start <= finish and first < boundary then return first end
end

function KH.ReadRestedHistory(archive, boundary)
    local guid = UnitGUID and UnitGUID("player")
    if (issecretvalue and issecretvalue(guid)) or type(guid) ~= "string" or guid == "" then return end
    local char = Questie and Questie.db and Questie.db.char
    if type(char) ~= "table" or char.guid ~= guid then return end
    local levels = restedLevels(guid)
    if not levels or not next(levels) then return end

    -- Reserve IDs across the entire character, including changed levels,
    -- missing dates and rows no longer present in the current Journey.
    local candidates = {}
    for _, list in ipairs({archive.questie, archive.live}) do
        for _, row in ipairs(list) do
            if not positive(row.id) then return end
            candidates[row.id] = false
        end
    end
    for _, row in pairs(char.journey or {}) do
        if type(row) == "table" and row.Event == "Quest" and row.SubType == "Complete"
            and positive(row.Quest) then candidates[row.Quest] = false end
    end
    for level, record in pairs(levels) do
        if type(record) == "table" and type(record.quests) == "table" then
            local day = positive(level) and levelDay(record.timestamp, boundary)
            for _, quests in pairs(record.quests) do
                if type(quests) == "table" then
                    for id, xp in pairs(quests) do
                        -- A second occurrence anywhere makes the ID ambiguous,
                        -- even when the other level has no usable date.
                        if positive(id) then
                            if candidates[id] == nil and day and positive(xp) then
                                candidates[id] = {id = id, level = level, day = day, xp = xp}
                            else
                                candidates[id] = false
                            end
                        end
                    end
                end
            end
        end
    end
    local events = {}
    for _, row in pairs(candidates) do if row then events[#events + 1] = row end end
    table.sort(events, function(a, b)
        if a.day ~= b.day then return a.day < b.day end
        if a.level ~= b.level then return a.level < b.level end
        return a.id < b.id
    end)
    return events
end

-- Only saved, per-character QuestieTrace sessions contain the original copper
-- amounts. Journey timestamps and the trace's server clock can differ slightly.
local function matchPayments(session, byID, payments)
    local clock = session.functions and session.functions.GetServerTime
    local sample = clock and clock[1]
    if not sample or not positive(sample.v) or type(sample.t) ~= "number" then return end
    local start = sample.v - sample.t
    for _, event in ipairs(session.events) do
        local args = event.e == "QUEST_TURNED_IN" and event.a
        local candidates = type(args) == "table" and byID[args[1]]
        if candidates and type(event.t) == "number" then
            local stamp = math.floor(start + event.t + .5)
            local match
            for _, row in ipairs(candidates) do
                if math.abs(stamp - row.stamp) <= 5 then
                    if match then match = nil; break end
                    match = row
                end
            end
            if match then
                local money = args[3]
                -- Reject a second candidate, a conflicting XP value, or a
                -- missing payout. Zero is a genuine, known reward.
                if payments[match] ~= nil or (match.xp and match.xp ~= args[2])
                    or (money ~= 0 and not positive(money)) then
                    payments[match] = false
                else
                    payments[match] = money
                end
            end
        end
    end
end

function KH.ReadQuestMoney(archive, done)
    local sessions = type(QuestieTraceCharacter) == "table" and QuestieTraceCharacter.sessions
    local decode = type(QuestieTraceCore) == "table" and QuestieTraceCore.DecodeExportPayload
    if type(sessions) ~= "table" or #sessions == 0 or type(decode) ~= "function"
        or #archive.questie == 0 then return done({}) end

    local byID, payments = {}, {}
    -- Include live records only to disqualify nearby repeats. The caller
    -- applies money exclusively to existing Journey entries.
    for _, list in ipairs({archive.questie, archive.live}) do
        for _, row in ipairs(list) do
            if row.id and row.stamp then
                local group = byID[row.id] or {}
                byID[row.id] = group
                group[#group + 1] = row
            end
        end
    end
    -- Decode one recording per tick outside combat. Never start, export or
    -- delete a capture. Discard everything except uniquely matched payouts.
    local i = #sessions
    local function step()
        if InCombatLockdown() then C_Timer.After(1, step); return end
        local record = sessions[i]
        if type(record) == "table" and type(record.encoded) == "string" then
            local ok, session = pcall(decode, record.encoded)
            if ok and type(session) == "table" then pcall(matchPayments, session, byID, payments) end
        end
        i = i - 1
        if i > 0 then C_Timer.After(.15, step) else done(payments) end
    end
    C_Timer.After(.15, step)
end
