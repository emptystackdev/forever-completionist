local _, KH = ...
KH.Core = {}
local Core = KH.Core

-- Game flags are the completion evidence for regular quests. Questie's eligibility is advisory.
-- No branch may infer completion from a later quest or an exclusive alternative.
local excluded = {
    WRONG_RACE = true, WRONG_CLASS = true, EXCLUSIVE_COMPLETED = true,
    NEXTQUESTINCHAIN_ACTIVE_OR_COMPLETED = true, BREADCRUMB_FOLLOWUP = true,
    SPELL_KNOWN = true, LEVEL_TOO_HIGH = true, DISABLING_QUEST_COMPLETED = true,
}
local blocked = {
    EXCEED_REPUTATION = true, NO_PREQUESTSINGLE = true, MISSING_REPUTATION = true,
    PROFESSION_SKILL = true, NO_PREQUESTGROUP = true, PARENT_INACTIVE = true,
    EXCLUSIVE_IN_QUEST_LOG = true, MISSING_DAILY = true, PROFESSION_SPECIALIZATION = true,
    SPELL_MISSING = true, MISSING_ACHIEVEMENT = true, EVENT_INACTIVE = true,
    BREADCRUMB_ACTIVE = true, INACTIVE_DAILY = true, LEVEL_TOO_LOW = true,
    ENABLING_QUEST_MISSING = true, PROFESSION_MISSING = true, PROFESSION_RANK = true,
    DISABLED_BY = true, ARENA_RATING = true,
}
Core.reasonLabels = {
    NO_PREQUESTSINGLE = "Brak wcześniejszego questa", NO_PREQUESTGROUP = "Brak wymaganych questów",
    LEVEL_TOO_LOW = "Za niski poziom", LEVEL_TOO_HIGH = "Przekroczony zakres poziomów",
    WRONG_RACE = "Inna rasa lub frakcja", WRONG_CLASS = "Inna klasa",
    MISSING_REPUTATION = "Za niska reputacja", EXCEED_REPUTATION = "Ograniczenie reputacji",
    PROFESSION_SKILL = "Wymagany skill profesji", PROFESSION_MISSING = "Wymagana profesja",
    PROFESSION_RANK = "Wymagana ranga profesji", PROFESSION_SPECIALIZATION = "Wymagana specjalizacja",
    EVENT_INACTIVE = "Wydarzenie nieaktywne", INACTIVE_DAILY = "Dziś niedostępny",
    MISSING_DAILY = "Brak dziennego zadania", SPELL_MISSING = "Brak wymaganej umiejętności",
    SPELL_KNOWN = "Umiejętność już znana", MISSING_ACHIEVEMENT = "Brak achievementu",
    BREADCRUMB_ACTIVE = "Najpierw oddaj skierowanie", BREADCRUMB_FOLLOWUP = "Następny etap już rozpoczęty",
    NEXTQUESTINCHAIN_ACTIVE_OR_COMPLETED = "Następny etap już rozpoczęty lub ukończony",
    EXCLUSIVE_COMPLETED = "Wybrano inny wariant", EXCLUSIVE_IN_QUEST_LOG = "Inny wariant w dzienniku",
    PARENT_INACTIVE = "Wymagany aktywny quest", PARENT_ACTIVE = "Sprawdź etap zadania",
    DISABLING_QUEST_COMPLETED = "Wyłączony przez inny quest", DISABLED_BY = "Blokuje go aktywny quest",
    ENABLING_QUEST_MISSING = "Brak zadania otwierającego", ARENA_RATING = "Wymagany ranking",
    BLACKLISTED = "Ukryty w bazie Questie", COMPLETED = "Questie zalicza; brak potwierdzenia gry",
    QUEST_LOG = "Questie widzi w dzienniku; sprawdź odczyt", UNKNOWN = "Brak pewnych danych",
}
Core.statusLabels = {
    done = "Ukończone", ready = "Do oddania", active = "W dzienniku", available = "Do wzięcia wg Questie",
    blocked = "Brak warunku", unknown = "Do sprawdzenia", excluded = "Niedostępne wg Questie",
}
Core.colors = {done = "73cf73", ready = "ffd100", active = "fff2ad", available = "ffffff",
    blocked = "d7a373", unknown = "b9b9cf", excluded = "888888"}
local order = {ready = 1, active = 2, available = 3, blocked = 4, unknown = 5, done = 6, excluded = 7}

-- Reviewed against QuestieDB 1.1.10 for Forever. The first turn-in has
-- a distinct objective or reward. See the README for the review boundaries.
Core.firstTurnInQuests = {
    [579] = true, -- Stormwind Library, Donyal Tovald’s book exchange
    [708] = true, -- The Black Box
    [1423] = true, -- The Lost Supplies
    [2882] = true, -- Cuergo's Gold
    [3382] = true, -- A Crew Under Fire
    [3861] = true, -- CLUCK!
    [4463] = true, [4481] = true, [4482] = true, [4483] = true, [4484] = true, -- Burning Steppes librams
    [4970] = true, [5201] = true, [5981] = true, -- distinct Winterspring Frostsaber objectives
    [5063] = true, [5067] = true, [5068] = true, -- Malyfous Darkhammer's three equipment quests
    [5122] = true, -- The Medallion of Faith, Stratholme
    [5150] = true, -- Dadanga is Hungry!
    [5421] = true, -- Fish in a Bucket
    [5582] = true, -- Healthy Dragon Scale, Scholomance
    [7483] = true, [7484] = true, [7485] = true, -- Dire Maul librams
    [7735] = true, -- Pristine Yeti Hide (Alliance)
    [7738] = true, -- Perfect Yeti Hide (Horde)
    [7838] = true, -- Arena Grandmaster
    [92067] = true, -- Feeding Time!, Blackmaw Hold
    [97583] = true, -- WRIGGLE.
}

function Core.Classify(q)
    local status
    local done = q.completed == true or (q.firstTurnIn and q.firstTurnInDone)
    -- A repeatable can be active again despite a historical completion flag.
    if q.active == true and q.repeatable == true then status = q.readyForTurnIn == true and "ready" or "active"
    elseif done then status = "done"
    elseif q.active == true then status = q.readyForTurnIn == true and "ready" or "active"
    elseif q.completed == nil then status = "unknown"
    elseif excluded[q.reason] then status = "excluded"
    elseif q.reason == "AVAILABLE" then status = "available"
    elseif blocked[q.reason] then status = "blocked"
    else status = "unknown" end

    -- An explicitly reviewed override can keep an important quest in the main list.
    local optional = q.optionalOverride
    if optional == nil then optional = type(q.breadcrumb) == "number" and q.breadcrumb > 0 end
    local group = "main"
    if q.repeatable and not q.firstTurnIn then group = "repeatable"
    elseif optional then group = "optional"
    elseif status == "excluded" then group = "excluded" end
    local progressStatus = q.firstTurnIn and done and "done" or status
    return status, group, progressStatus
end

function Core.Summarize(quests)
    local result = {rows = {}, total = 0, done = 0, ready = 0, readyAll = 0, active = 0, activeAll = 0, available = 0,
        blocked = 0, unknown = 0, optional = 0, repeatable = 0, excluded = 0}
    local seen = {}
    for _, q in ipairs(quests or {}) do
        if type(q.id) == "number" and not seen[q.id] then
            seen[q.id] = true
            local row = {}
            for k, v in pairs(q) do row[k] = v end
            row.status, row.group, row.progressStatus = Core.Classify(row)
            table.insert(result.rows, row)
            if row.status == "ready" then result.readyAll = result.readyAll + 1 end
            if row.status == "active" then result.activeAll = result.activeAll + 1 end
            if row.group == "main" then
                result.total = result.total + 1
                result[row.progressStatus] = result[row.progressStatus] + 1
            else result[row.group] = result[row.group] + 1 end
        end
    end
    table.sort(result.rows, function(a, b)
        if order[a.status] ~= order[b.status] then return order[a.status] < order[b.status] end
        if (a.level or 0) ~= (b.level or 0) then return (a.level or 0) < (b.level or 0) end
        if a.name ~= b.name then return a.name < b.name end
        return a.id < b.id
    end)
    if result.total > 0 then result.percent = 100 * result.done / result.total end
    return result
end

Core.ZONE_HIGHLIGHT_LIMIT = 3

function Core.ZoneHighlights(rows)
    local highlights = {}
    -- Summarize already orders turn-ins, active quests and available quests.
    for _, q in ipairs(rows) do
        if q.status == "ready" or q.status == "active"
            or (q.status == "available" and q.group == "main" and q.progressStatus ~= "done") then
            highlights[#highlights + 1] = q
            if #highlights == Core.ZONE_HIGHLIGHT_LIMIT then break end
        end
    end
    return highlights
end

function Core.Filter(summary, filter, search)
    local result = {}
    search = string.lower(search or "")
    for _, row in ipairs(summary.rows) do
        local progress = row.progressStatus or row.status
        local show = filter == "all"
            or (filter == "ready" and row.status == "ready")
            or (filter == "remaining" and row.group == "main" and progress ~= "done")
            or (filter == "done" and row.group == "main" and progress == "done")
            or (filter == "extra" and row.group ~= "main")
        if show and (search == "" or string.find(string.lower(row.name), search, 1, true)
            or string.find(tostring(row.id), search, 1, true)) then table.insert(result, row) end
    end
    return result
end
