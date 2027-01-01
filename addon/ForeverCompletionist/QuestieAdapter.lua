local _, KH = ...
local L = KH.Locale.Text
local A = {}
KH.Adapter = A
local db, zones, player, names, journeyPlaces, reputation, professions
local index, reasons, questXP, questEvents
local reverseChains, chainCallbacks
local turnedIn = {}
local uiMaps = {}
-- Valik can only be accepted while Infiltration is in the quest log.
local requiredActiveQuest = {[535] = 533}
-- QuestieDB can omit these optional links. Remote Contact closes as soon
-- as Stealing Knowledge is in the log, while the Alcaz lead closes on turn-in.
local remoteContact = {followup = 3517, closeOnAccept = true, explanation = "quest.remote_contact_skipped"}
local breadcrumbRules = {
    [91734] = remoteContact, -- Andron Gant
    [91735] = remoteContact, -- Jes'rimon
    [91737] = remoteContact, -- Magatha Grimtotem
    [95283] = {followup = 95284, explanation = "quest.korkron_closed"},
}
-- Confirmed in the Horde quest log despite the Alliance-only mask in QuestieDB.
local outcastNecromancers = 92846
-- QuestieDB omits the category for this item-started Shen'dralas quest.
local partiallyDigestedCollar, shendralas = 93568, 16651
-- Forever reuses the Season of Discovery IDs for these Alliance quests.
-- QuestieDB can still restrict them to Horde shamans and list Bath'rah.
local duskwood = 10
local valorQuestStarters = {
    [79362] = {nil, nil, {281147}}, -- Grant's Shield
    [79363] = {nil, nil, {281145}}, -- Silvia's Sword
}
local valorQuestFinisher = {{268}} -- Sirra Von'Indi
-- QuestieDB's race mask can expose this Alliance repeatable to Horde.
local applejackStill = 91736
-- These Riverglades quest records have no ZoneOrSort in QuestieDB 1.1.7.
-- The zone index fallback can omit their IDs, even if the quests are done.
local riverglades = 16591
local rivergladesQuests = {
    [95260] = true, -- Terrors From the Deep
    [95296] = true, -- Shipping and Handling, Powderfuse Port
    [95312] = true, -- Coming to Collect
    [95327] = true, -- All's Well That Ends Well
    [95383] = true, -- Shipping and Handling, Steamwheedle Port
    [95472] = true, -- Consolation Prize
    [95792] = true, -- Clear 'em Out
}
-- Profession gates missing from some Forever records (ATT data fix #2669).
local starterProfessions = {
    [95217] = 164, -- The Quarry's Smith: Blacksmithing
    [96873] = 333, -- A Pain in the Neck: Enchanting
    [96874] = 164, -- This Is Spinal Axe: Blacksmithing
    [96875] = 165, -- Beasts of Thunder Ridge: Leatherworking
}
-- Confirmed repeatables whose flags are missing in QuestieDB 1.1.10.
local repeatableOverrides = {
    [86747] = true, -- Legashi Horns, repeat turn-in
    [92067] = true, -- Feeding Time!
    [96246] = true, -- Blackmaw Pouches, repeat of 97327
}
-- Placeholder and removed entries can survive in the provider's zone index.
-- Leave any quest that the game actually knows about in the character's history.
local unavailableQuests = {
    [3504] = true, -- Retired Betrayed introduction
    [94969] = true, [95056] = true, -- Krol'dok No More! escorts
    [98426] = true, -- REUSEME
}

-- The Drowned City can be absent from Questie's zone index. Shaper's Terrace
-- objectives are filed under exterior area 16985 instead of dungeon area 16667.
local dungeonOverrides = {
    [16550] = {instanceID = 2970, name = "The Drowned City", quests = {
        [95775] = true, [95776] = true, [95787] = true, [95788] = true, [95789] = true,
        [95791] = true, [96774] = true, [97130] = true,
    }},
    [16667] = {instanceID = 3001, name = "The Shaper's Terrace", quests = {
        [95790] = true, [95924] = true, [95925] = true, [95926] = true, [95928] = true, [97049] = true,
    }},
}

local function call(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, value = pcall(fn, ...)
    if ok then return value end
end

local function query(id, field)
    local starter = valorQuestStarters[id]
    if starter then
        if field == "startedBy" then return starter end
        if field == "finishedBy" then return valorQuestFinisher end
    end
    local value = call(db.QueryQuestSingle, id, field)
    if field == "breadcrumbForQuestId" and (value == nil or value == 0) and breadcrumbRules[id] then
        return breadcrumbRules[id].followup
    end
    return value
end

local function skillLine(id)
    return KH.RecipeBook and KH.RecipeBook.Parent(id) or id
end

local function missingProfession(id, known)
    if not known then return false end
    local skill = query(id, "requiredSkill")
    if type(skill) == "table" and type(skill[1]) == "number" and skill[1] > 0 then
        return not known[skillLine(skill[1])]
    end
    local ranks = query(id, "requiredRanks")
    if type(ranks) == "table" and #ranks > 0 then
        for _, rank in ipairs(ranks) do
            -- Positive rank requirements are alternatives. A negative rank does
            -- not require the character to know its profession.
            if type(rank) ~= "table" or type(rank[1]) ~= "number"
                or type(rank[2]) ~= "number" or rank[2] <= 0 or known[skillLine(rank[1])] then return false end
        end
        return true
    end
    local starterSkill = starterProfessions[id]
    return starterSkill ~= nil and not known[starterSkill]
end

local function questNameForCharacter(id)
    local name = query(id, "name")
    if type(name) ~= "string" or name == "" then return nil end
    local lore = KH.QuestLore and KH.QuestLore[id]
    if lore and lore.maulMob then name = name .. " · " .. lore.maulMob end
    if valorQuestStarters[id] or id == applejackStill then
        if call(UnitFactionGroup, "player") == "Alliance" then return name end
        return nil, "WRONG_RACE"
    end
    local race = call(player.HasRequiredRace, query(id, "requiredRaces"))
    local class = call(player.HasRequiredClass, query(id, "requiredClasses"))
    if class == false then return nil, "WRONG_CLASS" end
    if race == false and id ~= outcastNecromancers then return nil, "WRONG_RACE" end
    return name
end

function A.Ready()
    if not Questie or Questie.IsForever ~= true then return false, L("loading.questie_required") end
    if not Questie.started or not Questie.API or not Questie.API.isReady then
        return false, L("loading.questie"), "loading"
    end
    if not db then
        local ok = pcall(function()
            db = QuestieLoader:ImportModule("QuestieDB")
            zones = QuestieLoader:ImportModule("ZoneDB")
            player = QuestieLoader:ImportModule("QuestiePlayer")
            names = call(QuestieLoader.ImportModule, QuestieLoader, "QuestieJourneyUtils")
            journeyPlaces = call(QuestieLoader.ImportModule, QuestieLoader, "JourneyPlaces")
        end)
        if not ok or not db or type(db.QueryQuestSingle) ~= "function" or not player
            or type(player.HasRequiredRace) ~= "function" or type(player.HasRequiredClass) ~= "function"
            or not zones or type(zones.GetZonesWithQuests) ~= "function" then
            db = nil
            return false, L("loading.questie_incompatible")
        end
        reputation = call(QuestieLoader.ImportModule, QuestieLoader, "QuestieReputation")
        professions = call(QuestieLoader.ImportModule, QuestieLoader, "QuestieProfessions")
        questXP = call(QuestieLoader.ImportModule, QuestieLoader, "QuestXP")
        questEvents = call(QuestieLoader.ImportModule, QuestieLoader, "QuestieEvent")
        -- Questie debounces skill events before updating its cached professions.
        if professions and type(professions.Update) == "function" and KH.QueueRefresh then
            call(hooksecurefunc, professions, "Update", KH.QueueRefresh)
        end
        reasons = {}
        for name, value in pairs(db.DoableStates or {}) do reasons[value] = name end
    end
    return true
end

-- Questie category labels can be translated by another addon, independently
-- of the language selected in Forever Completionist.
local categoryLabels = {[-404] = "zone.winter_veil", [-666] = "zone.camping"}

-- Questie's corrected ID map is shared. Consumers must never modify it.
function A.RareIndex()
    if db and type(db.NPCPointers) == "table" and type(db.QueryNPCSingle) == "function" then
        return db.NPCPointers, db.QueryNPCSingle
    end
end

-- The map calls instance 109 The Temple of Atal'Hakkar. Use the same
-- display name as the dungeon finder and journal for both area IDs.
local function isSunkenTemple(id)
    local route = KH.DungeonRunStages and KH.DungeonRunStages[id]
    return route and route.instance == 109
end

function A.MatchesZone(id, name, query, dungeonList)
    if query == "st" and dungeonList then return isSunkenTemple(id) end
    if name:lower():find(query,1,true) or tostring(id):find(query,1,true) then return true end
    if isSunkenTemple(id) then
        local term = query:gsub("’",""):gsub("'","")
        return term == "st" or term == "1417" or term ~= "" and
            ("the temple of atalhakkar"):find(term,1,true) ~= nil
    end
    return false
end

function A.ZoneName(id)
    if isSunkenTemple(id) then return KH.DungeonRunStages[id].name end
    if categoryLabels[id] then return L(categoryLabels[id]) end
    local name = id and id > 0 and call(C_Map.GetAreaInfo, id)
    if name and name ~= "" then return name end
    if dungeonOverrides[id] then return dungeonOverrides[id].name end
    if id and id < 0 and journeyPlaces then
        name = call(journeyPlaces.GetZoneName, id)
        if type(name) == "string" and name ~= "" then return name end
    end
    name = names and call(names.GetZoneName, names, id)
    local route = KH.DungeonRunStages and KH.DungeonRunStages[id]
    return (name ~= "" and name) or (route and route.name) or (L("zone.category_prefix") .. tostring(id))
end

local function groupDungeon(map, area, questIDs)
    local dungeon = {}
    for id in pairs(questIDs) do
        if questNameForCharacter(id) then dungeon[id] = true end
    end
    if not next(dungeon) then return map end

    local grouped = {}
    for areaID, quests in pairs(map) do
        local remaining
        for id in pairs(dungeon) do
            if quests[id] then
                remaining = {}
                break
            end
        end
        if remaining then
            for id, included in pairs(quests) do
                if not dungeon[id] then remaining[id] = included end
            end
            if next(remaining) then grouped[areaID] = remaining end
        else
            grouped[areaID] = quests
        end
    end
    for id, included in pairs(grouped[area] or {}) do dungeon[id] = included end
    grouped[area] = dungeon
    return grouped
end

local function includeQuestsInZone(map, questIDs, areaID)
    if type(areaID) ~= "number" or areaID <= 0 then return map end
    areaID = call(zones.GetParentZoneId, zones, areaID) or areaID
    local quests = map[areaID] or {}
    local added = {}
    for id in pairs(questIDs) do
        if quests[id] == nil and questNameForCharacter(id) then added[id] = true end
    end
    if not next(added) then return map end

    local grouped = {}
    for id, entries in pairs(map) do grouped[id] = entries end
    for id, included in pairs(quests) do added[id] = included end
    grouped[areaID] = added
    return grouped
end

function A.Index()
    if index then return index end
    local ready, err = A.Ready()
    if not ready then return nil, err end
    local ok, result = pcall(zones.GetZonesWithQuests, false)
    if not ok or type(result) ~= "table" then return nil, L("loading.zone_error") end
    for area, dungeon in pairs(dungeonOverrides) do result = groupDungeon(result, area, dungeon.quests) end
    result = includeQuestsInZone(result, {[outcastNecromancers] = true}, query(outcastNecromancers, "zoneOrSort"))
    result = includeQuestsInZone(result, valorQuestStarters, duskwood)
    result = includeQuestsInZone(result, {[partiallyDigestedCollar] = true}, shendralas)
    index = includeQuestsInZone(result, rivergladesQuests, riverglades)
    return index
end

function A.ZoneList(overall)
    local list = {}
    if overall and overall.zones then
        for _, zone in ipairs(overall.zones) do list[#list + 1] = {id = zone.zoneID, name = zone.zoneName} end
    else
        local map, err = A.Index()
        if not map then return nil, err end
        for id, quests in pairs(map) do
            local hasQuest = false
            for questID in pairs(quests) do
                if questNameForCharacter(questID) and not unavailableQuests[questID] then
                    hasQuest = true
                    break
                end
            end
            if hasQuest or A.IsDungeon(id) then list[#list + 1] = {id = id, name = A.ZoneName(id)} end
        end
    end
    table.sort(list, function(a, b) return a.name < b.name end)
    return list
end

function A.DungeonList()
    local list = {}
    for area, route in pairs(KH.DungeonRunStages) do
        if route.area == area then
            list[#list + 1] = {id = area, name = A.ZoneName(area), portrait = route.portrait}
        end
    end
    table.sort(list, function(a, b) return a.name < b.name end)
    return list
end

function A.CurrentZone()
    local ready = A.Ready()
    if not ready then return nil end
    local instanceID = type(GetInstanceInfo) == "function" and select(8, GetInstanceInfo())
    local dungeon = KH.DungeonAreasByInstance and KH.DungeonAreasByInstance[tonumber(instanceID)]
    if dungeon then return dungeon end
    local zoneName = GetRealZoneText()
    for area, dungeon in pairs(dungeonOverrides) do
        if instanceID == dungeon.instanceID or zoneName == dungeon.name then return area end
    end
    local id = call(zones.GetAreaIdByName, zones, zoneName)
    if not id then
        local mapID = call(C_Map.GetBestMapForUnit, "player")
        if mapID then id = call(zones.GetAreaIdByUiMapId, zones, mapID) end
    end
    if id then return call(zones.GetParentZoneId, zones, id) or id end
end

function A.NoteTurnIn(id)
    if type(id) ~= "number" or id <= 0 then return end
    turnedIn[id] = true
    if KH.Core.firstTurnInQuests[id] and KH.settings then
        KH.settings.firstTurnIns[id] = true
    end
end

function A.SetFirstTurnIn(id, marked)
    local q = A.CardQuest(id)
    if not q or not q.firstTurnIn or q.group ~= "main" then return end
    if marked and not q.firstTurnInDone then
        KH.settings.firstTurnIns[id] = "manual"
    elseif not marked and q.firstTurnInManual then
        KH.settings.firstTurnIns[id] = nil
    else return end
    return true
end

function A.Snapshot()
    local completed, active = {}, {}
    local list = call(C_QuestLog.GetAllCompletedQuestIDs)
    local loaded = type(list) == "table"
    if loaded then
        for _, id in ipairs(list) do if type(id) == "number" then completed[id] = true end end
    end
    -- QUEST_TURNED_IN can arrive before the completed-ID list updates.
    for id in pairs(turnedIn) do completed[id] = true end
    local firstTurnIns, firstTurnInSignature = {}, {}
    local recorded = KH.settings and KH.settings.firstTurnIns
    if recorded then
        for id in pairs(KH.Core.firstTurnInQuests) do
            if completed[id] or call(C_QuestLog.IsQuestFlaggedCompleted, id) == true then
                recorded[id] = true
            end
            if recorded[id] == true or recorded[id] == "manual" then
                firstTurnIns[id] = recorded[id]
                firstTurnInSignature[#firstTurnInSignature + 1] = id .. (recorded[id] == "manual" and "m" or "g")
            end
        end
    end
    table.sort(firstTurnInSignature)
    local n = call(C_QuestLog.GetNumQuestLogEntries)
    if type(n) == "number" then
        for i = 1, n do
            local info = call(C_QuestLog.GetInfo, i)
            if info and not info.isHeader and info.questID and info.questID > 0 then active[info.questID] = true end
        end
    end
    local completedIDs, activeIDs, readyIDs = {}, {}, {}
    for id in pairs(completed) do table.insert(completedIDs, id) end
    for id in pairs(active) do
        table.insert(activeIDs, id)
        local complete = call(C_QuestLog.IsComplete, id)
        if complete == true or complete == 1 then table.insert(readyIDs, id) end
    end
    table.sort(completedIDs); table.sort(activeIDs); table.sort(readyIDs)
    local known, professionRanks = nil, {}
    local current = professions and call(professions.GetPlayerProfessions, professions)
    if type(current) == "table" then
        known = {}
        for skillID, skill in pairs(current) do
            known[skillID] = true
            professionRanks[#professionRanks + 1] = skillID .. "=" .. tostring(skill[2])
        end
    end
    if KH.RecipeBook then known = KH.RecipeBook.PlayerSkills(known) end
    if known then
        for id in pairs(known) do professionRanks[#professionRanks + 1] = "+" .. id end
        table.sort(professionRanks)
    end
    local signature = table.concat(completedIDs, ",") .. ":" .. table.concat(activeIDs, ",")
        .. ":" .. table.concat(readyIDs, ",") .. ":" .. (known and table.concat(professionRanks, ",") or "?")
        .. ":" .. table.concat(firstTurnInSignature, ",")
    local ultra = KronikaAzerothPreferences and KronikaAzerothPreferences.ultraCompletionist == true
    return {completed = completed, active = active, loaded = loaded, signature = signature, professions = known,
        firstTurnIns = firstTurnIns, ultraCompletionist = ultra == true}
end

function A.QuestZone(q)
    local area = q.zoneOrSort
    if type(area) == "number" and area ~= 0 then return A.ZoneName(area) end
end

function A.UiMap(area)
    if not zones or type(area) ~= "number" or area <= 0 then return nil end
    if uiMaps[area] == nil then
        local map = call(zones.GetUiMapIdByAreaId, zones, area)
        uiMaps[area] = type(map) == "number" and map > 0 and map or false
    end
    return uiMaps[area] or nil
end

local function questArea(id)
    for area, dungeon in pairs(dungeonOverrides) do if dungeon.quests[id] then return area end end
    if rivergladesQuests[id] then return riverglades end
    if id == partiallyDigestedCollar then return shendralas end
    return query(id, "zoneOrSort")
end

function A.QuestLoreCounts()
    local ready, err = A.Ready()
    if not ready then return nil, err end

    local counts = {}
    for id, entry in pairs(KH.Locale.QuestEntries(KH.QuestLore)) do
        if entry.description and entry.description ~= "" then
            local area = questArea(id)
            if type(area) == "number" and area > 0 then
                local parent = call(zones.GetParentZoneId, zones, area) or area
                counts[parent] = (counts[parent] or 0) + 1
            end
        end
    end
    return counts
end

function A.ReadQuest(id, snapshot)
    local name, unavailable = questNameForCharacter(id)
    if not name then return nil, unavailable end
    local completed = snapshot.completed[id] == true
    if not completed then
        local flag = call(C_QuestLog.IsQuestFlaggedCompleted, id)
        if type(flag) == "boolean" then completed = flag
        elseif not snapshot.loaded then completed = nil end
    end
    local active = snapshot.active[id] == true or call(C_QuestLog.IsOnQuest, id) == true
    if unavailableQuests[id] and not active and completed ~= true then return nil, "BLACKLISTED" end
    if completed == false and not active and missingProfession(id, snapshot.professions) then
        return nil, "PROFESSION_MISSING"
    end
    -- Objective completion is distinct from the permanently turned-in flag.
    -- Never mark an unaccepted quest ready, even if IsComplete returns true.
    local objectivesComplete = active and call(C_QuestLog.IsComplete, id)
    local readyForTurnIn = objectivesComplete == true or objectivesComplete == 1
    -- Questie Forever only records the first unmet condition when returnText
    -- is true. Otherwise even a missing prerequisite falls through to AVAILABLE.
    -- Use its reason code and our own translations for the selected language.
    local ok, _, _, state = pcall(db.IsDoableVerbose, id, true, true, false)
    local reason = ok and reasons[state] or "UNKNOWN"
    if completed == false and not active and reason == "PROFESSION_MISSING" then return nil, reason end
    local explanation
    if (id == outcastNecromancers and reason == "WRONG_RACE")
        or (valorQuestStarters[id] and (reason == "WRONG_RACE" or reason == "WRONG_CLASS")) then
        reason = "UNKNOWN"
    end
    local parentID = requiredActiveQuest[id]
    if completed == false and not active and parentID and not snapshot.active[parentID]
        and call(C_QuestLog.IsOnQuest, parentID) ~= true
        and (snapshot.completed[parentID] or call(C_QuestLog.IsQuestFlaggedCompleted, parentID) == true) then
        reason = "DISABLING_QUEST_COMPLETED"
        explanation = L("quest.valik_closed")
    end
    local breadcrumb = query(id, "breadcrumbForQuestId")
    local rule = breadcrumbRules[id]
    if rule and breadcrumb == rule.followup and completed == false and not active
        and (snapshot.completed[breadcrumb] or call(C_QuestLog.IsQuestFlaggedCompleted, breadcrumb) == true
            or (rule.closeOnAccept and (snapshot.active[breadcrumb] or call(C_QuestLog.IsOnQuest, breadcrumb) == true))) then
        reason = "BREADCRUMB_FOLLOWUP"
        explanation = L(rule.explanation)
    end
    local scheduled = call(db.IsDailyQuest, id) == true or call(db.IsWeeklyQuest, id) == true
        or call(db.IsMonthlyQuest, id) == true
    local repeatable = scheduled or repeatableOverrides[id] == true or call(db.IsRepeatable, id) == true
    local tracked = KH.Core.firstTurnInQuests[id] == true and repeatable and not scheduled and reason ~= "BLACKLISTED"
    local firstTurnInRecord = tracked and snapshot.firstTurnIns and snapshot.firstTurnIns[id]
    return {id = id, name = name, level = query(id, "questLevel"), requiredLevel = query(id, "requiredLevel"),
        zoneOrSort = questArea(id),
        completed = completed, active = active, readyForTurnIn = readyForTurnIn,
        reason = reason or "UNKNOWN", repeatable = repeatable,
        firstTurnIn = tracked and snapshot.ultraCompletionist == true,
        tracksFirstTurnIn = tracked,
        firstTurnInDone = tracked and (completed == true or firstTurnInRecord == true or firstTurnInRecord == "manual"),
        firstTurnInManual = firstTurnInRecord == "manual",
        breadcrumb = breadcrumb, explanation = explanation}
end

-- Historical rows need a title only. Build the full card on click.
function A.QuestTitle(id)
    if not db then return end
    local name = query(id, "name")
    if type(name) == "string" and name ~= "" then return name end
end

-- The journal indexes titles and explicit links, never thousands of full
-- cards. Use the same race/class checks and corrected areas as quest details.
function A.JournalIDs()
    if not A.Ready() then return end
    if type(db.QuestPointers) == "table" and next(db.QuestPointers) then return db.QuestPointers end
    local zones = A.Index()
    if not zones then return end
    local ids = {}
    for _, quests in pairs(zones) do
        for id in pairs(quests) do ids[id] = true end
    end
    return ids
end

function A.JournalQuest(id)
    if unavailableQuests[id] then return end
    local name = questNameForCharacter(id)
    if name then
        return name, questArea(id), query(id, "nextQuestInChain"),
            query(id, "preQuestSingle"), query(id, "preQuestGroup")
    end
end

function A.JournalText(id)
    local entry = KH.Locale.Content("quests", id, KH.QuestLore[id])
    if entry and entry.description and entry.description ~= "" then return entry.description end
    if not db then return end
    local goal = query(id, "objectivesText")
    if type(goal) == "table" then
        local lines = {}
        for _, line in ipairs(goal) do
            if type(line) == "string" and line ~= "" then lines[#lines+1] = line end
        end
        goal = table.concat(lines, " ")
    end
    if type(goal) == "string" and goal ~= "" then return L("journal.objective", goal) end
end

function A.CardQuest(id, snapshot)
    local name = query(id, "name")
    if type(name) ~= "string" or name == "" then return nil end
    local quest, unavailable = A.ReadQuest(id, snapshot or A.Snapshot())
    if not quest then
        return {id = id, name = name, status = "excluded",
            reason = unavailable or "UNKNOWN",
            zoneOrSort = questArea(id), requiredLevel = query(id, "requiredLevel")}
    end
    quest.status, quest.group, quest.progressStatus = KH.Core.Classify(quest)
    return quest
end

function A.Scan(zoneID, snapshot)
    local map, err = A.Index()
    if not map then return nil, err end
    snapshot = snapshot or A.Snapshot()
    local quests, seen = {}, {}
    local route = KH.DungeonRunStages and KH.DungeonRunStages[zoneID]
    for _, area in ipairs(route and route.area == zoneID and route.areas or {zoneID}) do
        for id in pairs(map[area] or {}) do
            if not seen[id] then
                seen[id] = true
                local q = A.ReadQuest(id, snapshot)
                if q then quests[#quests + 1] = q end
            end
        end
    end
    local summary = KH.Core.Summarize(quests)
    summary.zoneID, summary.zoneName = zoneID, A.ZoneName(zoneID)
    summary.loaded, summary.ultraCompletionist = snapshot.loaded, snapshot.ultraCompletionist
    return summary
end

function A.IsDungeon(area)
    local route = KH.DungeonRunStages and KH.DungeonRunStages[area]
    if dungeonOverrides[area] or area == 978 or area == 1176 or (route and route.area == area) then return true end
    if not zones or not area then return false end
    if call(zones.IsDungeonZone, area) == true then return true end
    local categories = call(zones.GetRelevantZones, {[area] = true}) or {}
    return (categories[9] or {})[area] ~= nil
end

function A.CurrentDungeon()
    if type(GetInstanceInfo) ~= "function" then return end
    local name, instanceType, _, _, _, _, _, instanceID = GetInstanceInfo()
    local area = KH.DungeonAreasByInstance and KH.DungeonAreasByInstance[tonumber(instanceID)]
    if area then return area end
    if instanceType ~= "party" and not ((instanceType == "none" or instanceType == nil)
        and type(IsInInstance) == "function" and IsInInstance()) then return end

    local mapped = zones and name and call(zones.GetAreaIdByName, zones, name)
    if not A.IsDungeon(mapped) then mapped = A.CurrentZone() end
    if A.IsDungeon(mapped) then
        local route = KH.DungeonRunStages and KH.DungeonRunStages[mapped]
        return route and route.area or mapped
    end
end

function A.DungeonWing(area)
    local route = KH.DungeonRunStages and KH.DungeonRunStages[area]
    if route and route.mapWings then
        local map = call(C_Map.GetBestMapForUnit, "player")
        return route.mapWings[map]
    end
end

-- Scan the union of all Questie categories, not a sum of zone percentages.
-- Small batches yield to the game; an interrupted scan is restarted after combat.
function A.ScanOverallAsync(callback)
    local map, err = A.Index()
    if not map then callback(nil, err); return end
    local ids, seen = {}, {}
    for _, group in pairs(map) do
        for id in pairs(group) do
            if not seen[id] then seen[id] = true; table.insert(ids, id) end
        end
    end
    table.sort(ids)
    local snapshot, quests, byID, cursor = A.Snapshot(), {}, {}, 1
    -- Use Questie's own category metadata; never invent a Classic dungeon list.
    local categories = call(zones.GetRelevantZones, map) or {}
    local metadata, areaIDs = {}, {}
    for category, entries in pairs(categories) do
        for id, name in pairs(entries) do
            metadata[id] = {continent = category == 1 and "eastern" or category == 2 and "kalimdor" or nil,
                name = (categoryLabels[id] or isSunkenTemple(id)) and A.ZoneName(id) or name, group = category == 9 and "dungeons"
                or (category >= 1 and category <= 8 and id > 0) and "world" or "other"}
        end
    end
    for _, dungeon in ipairs({16550, 16667, 978, 1176}) do
        if map[dungeon] then metadata[dungeon] = {name = A.ZoneName(dungeon), group = "dungeons"} end
    end
    for id in pairs(map) do table.insert(areaIDs, id) end
    table.sort(areaIDs)
    local overall, areaCursor = nil, 1
    local function areasStep()
        if InCombatLockdown() then callback(nil, "combat"); return end
        local ok, message = pcall(function()
            -- Aggregation also yields; all rows come from the same game snapshot.
            local last = math.min(areaCursor + 3, #areaIDs)
            for i = areaCursor, last do
                local id, areaQuests = areaIDs[i], {}
                for questID in pairs(map[id]) do
                    if byID[questID] then table.insert(areaQuests, byID[questID]) end
                end
                local meta = metadata[id]
                if #areaQuests > 0 or (meta and meta.group == "dungeons") then
                    local s = KH.Core.Summarize(areaQuests)
                    s.zoneID, s.zoneName = id, meta and meta.name or A.ZoneName(id)
                    s.category = meta and meta.group or "other"
                    s.continent = meta and meta.continent
                    s.highlights = KH.Core.ZoneHighlights(s.rows)
                    s.rows = nil -- detail view reads its own current snapshot on demand
                    s.loaded = snapshot.loaded
                    table.insert(overall.zones, s)
                end
            end
            areaCursor = last + 1
        end)
        if not ok then callback(nil, tostring(message)); return end
        if areaCursor <= #areaIDs then C_Timer.After(.01, areasStep)
        else callback(overall) end -- publish only a complete, consistent result
    end
    local function step()
        if InCombatLockdown() then callback(nil, "combat"); return end
        local ok, message = pcall(function()
            local last = math.min(cursor + 39, #ids)
            for i = cursor, last do
                local q = A.ReadQuest(ids[i], snapshot)
                if q then table.insert(quests, q); byID[q.id] = q end
            end
            cursor = last + 1
        end)
        if not ok then callback(nil, tostring(message)); return end
        if cursor <= #ids then C_Timer.After(.01, step)
        else
            local success, summary = pcall(KH.Core.Summarize, quests)
            if success then
                overall = summary; overall.zones = {}; overall.loaded = snapshot.loaded
                overall.ultraCompletionist = snapshot.ultraCompletionist
                -- Retain only the end flags, not another copy of the quest log.
                overall.raidFlags = {}
                local route = KH.RaidPrep and KH.RaidPrep.routes[UnitFactionGroup and UnitFactionGroup("player")]
                if route then
                    for _, id in ipairs({route.stages[#route.stages], 97252}) do
                        overall.raidFlags[id] = snapshot.completed[id] or call(C_QuestLog.IsQuestFlaggedCompleted, id) == true
                    end
                end
                C_Timer.After(.01, areasStep)
            else callback(nil, tostring(summary)) end
        end
    end
    C_Timer.After(0, step)
end

local function validCoordinates(x, y)
    return type(x) == "number" and type(y) == "number" and x >= 0 and x <= 100 and y >= 0 and y <= 100
        and (x > 0 or y > 0)
end

function A.DungeonEntrance(area, title)
    local points = {}
    for _, entrance in ipairs(zones and call(zones.GetDungeonLocation, zones, area) or {}) do
        local entranceArea, x, y = entrance[1], entrance[2], entrance[3]
        local map = A.UiMap(entranceArea)
        if map and validCoordinates(x, y) then
            points[#points + 1] = {map = map, area = entranceArea, x = x, y = y, title = title}
        end
    end
    local route = KH.DungeonRunStages and KH.DungeonRunStages[area]
    if #points == 0 and route and route.entrance then
        local map, x, y = unpack(route.entrance)
        points[1] = {map = map, x = x, y = y, title = title}
    end
    return points
end

local function sortedAreas(entries, preferredArea)
    local areas = {}
    for area in pairs(entries) do
        if type(area) == "number" then table.insert(areas, area) end
    end
    table.sort(areas, function(a, b)
        if a == preferredArea then return b ~= preferredArea end
        return b ~= preferredArea and a < b
    end)
    return areas
end

local function locations(spawns, preferredArea, points, title)
    if type(spawns) ~= "table" then return "" end
    local places = {}
    for _, area in ipairs(sortedAreas(spawns, preferredArea)) do
        local place = A.ZoneName(area)
        local first
        for _, point in ipairs(spawns[area]) do
            local x, y = point[1], point[2]
            if validCoordinates(x, y) then
                if not first then
                    first = true
                    place = string.format("%s %.1f, %.1f", place, x, y)
                end
                if not points or #points >= 18 then break end
                local map = A.UiMap(area)
                if map then
                    points[#points + 1] = {map = map, area = area, x = x, y = y, title = title}
                end
            end
        end
        table.insert(places, place)
        if #places == 3 then break end
    end
    return #places > 0 and " — " .. table.concat(places, " / ") or ""
end

-- Questie lists the orphanage for the summoned companions. A fixed pin
-- there would be misleading both on pickup and on the way back.
local orphanWhistles = {[14444] = "Orcish Orphan Whistle", [14305] = "Human Orphan Whistle"}

local function entity(read, id, area, fallback, points)
    local name = call(read, id, "name") or fallback or ("ID " .. id)
    if read == db.QueryNPCSingle and orphanWhistles[id] then
        return L("quest.orphan_whistle", name, orphanWhistles[id])
    end
    if points and read == db.QueryNPCSingle then
        local routes = call(read, id, "waypoints") or {}
        -- Sample the recorded patrol across its length so map pins are useful
        -- even when Questie stores many closely spaced points.
        for _, routeArea in ipairs(sortedAreas(routes, area)) do
            local map = A.UiMap(routeArea)
            for _, route in ipairs(map and routes[routeArea] or {}) do
                for i = 1, #route, math.max(1, math.ceil(#route / 6)) do
                    if #points >= 18 then break end
                    local x, y = route[i][1], route[i][2]
                    if validCoordinates(x, y) then
                        points[#points + 1] = {map = map, area = routeArea, x = x, y = y, title = name .. L("map.route_suffix")}
                    end
                end
            end
        end
    end
    return name .. locations(call(read, id, "spawns"), area, points, name)
end

local function itemSources(lines, id, area, points)
    local limit = 5
    local sources = {
        {"objectDrops", db.QueryObjectSingle, L("quest.object")},
        {"npcDrops", db.QueryNPCSingle, L("quest.dropped_by")},
        {"vendors", db.QueryNPCSingle, L("quest.sold_by")},
        {"itemDrops", db.QueryItemSingle, L("quest.contained_in")},
    }
    for _, source in ipairs(sources) do
        for _, sourceID in ipairs(call(db.QueryItemSingle, id, source[1]) or {}) do
            if limit == 0 then
                table.insert(lines, L("quest.more_item_sources"))
                return
            end
            table.insert(lines, "  " .. source[3] .. " · " .. entity(source[2], sourceID, area, nil, points))
            limit = limit - 1
        end
    end
end

local function endpoints(data, area, showSources, points)
    local lines = {}
    if type(data) ~= "table" then return lines end
    for i, kind in ipairs({"NPC", L("quest.object"), L("quest.item")}) do
        local read = ({db.QueryNPCSingle, db.QueryObjectSingle, db.QueryItemSingle})[i]
        for _, id in ipairs(data[i] or {}) do
            local text = i == 3 and (call(read, id, "name") or ("ID " .. id)) or entity(read, id, area, nil, points)
            table.insert(lines, kind .. " · " .. text)
            if i == 3 and showSources then itemSources(lines, id, area, points) end
        end
    end
    return lines
end

local function questEndpoints(q, field, showSources, points)
    local lore = KH.QuestLore and KH.QuestLore[q.id]
    if field == "startedBy" and lore and lore.maulItem then
        return {L("maul.start", lore.maulItem, lore.maulMob)}
    end
    if field == "startedBy" and showSources and lore and lore.pickupGuide then
        local lines = {}
        for _, spot in ipairs(lore.pickupGuide) do
            local title = L(spot.label)
            lines[#lines + 1] = title
            if points then
                points[#points + 1] = {map = spot.map, x = spot.x, y = spot.y, title = title}
            end
        end
        return lines
    end
    local spot = lore and lore.endpoints
    if spot then
        local spawns = {[spot.area] = {{spot.x, spot.y}}}
        return {"NPC · " .. spot.name .. locations(spawns, spot.area, points, spot.name)}
    end
    return endpoints(query(q.id, field), q.zoneOrSort, showSources, points)
end

-- Keep acquisition data in Questie so Forever corrections apply without an addon release.
function A.ItemName(id)
    return A.Ready() and call(db.QueryItemSingle, id, "name") or nil
end

function A.WeaponSourceName(kind, id)
    if not id or not A.Ready() then return end
    if kind == "quest" or kind == "questVendor" then return A.QuestTitle(id) end
    if kind == "object" then return call(db.QueryObjectSingle, id, "name") end
    local lookup = db.QueryNPCSingle
    return call(lookup, id, "name")
end

function A.CookingSources(recipe, questID)
    if not A.Ready() then return nil end
    local sources, seen = {}, {}
    local side = call(UnitFactionGroup, "player")
    local function add(kind, id, read, questTitle)
        local key = kind .. ":" .. id .. ":" .. (questTitle or "")
        if seen[key] then return end
        seen[key] = true
        if read == db.QueryNPCSingle and kind ~= "drop" then
            local friendly = call(read, id, "friendlyToFaction")
            if (friendly == "A" and side == "Horde") or (friendly == "H" and side == "Alliance") then return end
        end
        local name = call(read, id, "name") or ("#" .. id)
        local source = {kind = kind, id = id, title = questTitle and (questTitle .. " · " .. name) or name, points = {}}
        local spawns = call(read, id, "spawns") or {}
        for _, area in ipairs(sortedAreas(spawns)) do
            for _, pos in ipairs(spawns[area]) do
                if validCoordinates(pos[1], pos[2]) then
                    source.points[#source.points + 1] = {area = area, map = A.UiMap(area),
                        x = pos[1], y = pos[2], title = name}
                    break
                end
            end
        end
        sources[#sources + 1] = source
    end
    local function quest(id)
        local name = questNameForCharacter(id)
        if not name then return end
        local starts = query(id, "startedBy") or {}
        if not next(starts[1] or {}) and not next(starts[2] or {}) then
            sources[#sources + 1] = {kind = "quest", title = name, points = {}}
        end
        for _, npc in ipairs(starts[1] or {}) do add("quest", npc, db.QueryNPCSingle, name) end
        for _, object in ipairs(starts[2] or {}) do add("quest", object, db.QueryObjectSingle, name) end
    end
    for _, npc in ipairs(recipe.trainers or {}) do add("trainer", npc, db.QueryNPCSingle) end
    if questID then quest(questID) end
    if recipe.scroll then
        local function from(field) return call(db.QueryItemSingle, recipe.scroll, field) or {} end
        for _, npc in ipairs(from("vendors")) do add("vendor", npc, db.QueryNPCSingle) end
        for _, id in ipairs(from("questRewards")) do quest(id) end
        for _, npc in ipairs(from("npcDrops")) do add("drop", npc, db.QueryNPCSingle) end
        for _, obj in ipairs(from("objectDrops")) do add("object", obj, db.QueryObjectSingle) end
        for _, item in ipairs(from("itemDrops")) do add("container", item, db.QueryItemSingle) end
    end
    return sources
end

function A.QuestStart(q, showSources)
    return questEndpoints(q, "startedBy", showSources)
end

function A.StartsInArea(id, expectedArea)
    local start = query(id, "startedBy")
    if type(start) ~= "table" then return nil end
    local hasArea = false
    for i, read in ipairs({db.QueryNPCSingle, db.QueryObjectSingle}) do
        for _, entityID in ipairs(start[i] or {}) do
            for area in pairs(call(read, entityID, "spawns") or {}) do
                if type(area) == "number" and area > 0 then
                    if area == expectedArea or call(zones.GetParentZoneId, zones, area) == expectedArea then
                        return true
                    end
                    hasArea = true
                end
            end
        end
    end
    if hasArea and #(start[3] or {}) == 0 then return false end
end

function A.ChainLinks(id)
    return {
        one = query(id, "preQuestSingle"),
        all = query(id, "preQuestGroup"),
        active = requiredActiveQuest[id] or query(id, "parentQuest"),
        enabling = query(id, "availableStartingWith"),
        next = query(id, "nextQuestInChain"),
        children = query(id, "childQuests"),
        breadcrumb = query(id, "breadcrumbForQuestId"),
        breadcrumbs = query(id, "breadcrumbs"),
    }
end

function A.ChainIndexPending()
    return not reverseChains and db and type(db.QuestPointers) == "table"
end

function A.WithChainIndex(callback)
    if not A.ChainIndexPending() then callback(reverseChains or {}); return end
    if chainCallbacks then
        chainCallbacks[#chainCallbacks + 1] = callback
        return
    end
    chainCallbacks = {callback}
    local result, ids, cursor = {}, {}, 1
    for id in pairs(db.QuestPointers) do
        if type(id) == "number" and id > 0 then ids[#ids + 1] = id end
    end
    table.sort(ids)
    local function inverse(id, field, related)
        if type(id) ~= "number" or id <= 0 then return end
        local entry = result[id] or {}
        entry[field] = entry[field] or {}
        table.insert(entry[field], related)
        result[id] = entry
    end
    local function step()
        for i = cursor, math.min(cursor + 79, #ids) do
            local id = ids[i]
            local links = A.ChainLinks(id)
            for _, parent in ipairs(links.one or {}) do inverse(parent, "children", id) end
            for _, parent in ipairs(links.all or {}) do inverse(parent, "children", id) end
            inverse(links.active, "children", id)
            inverse(links.enabling, "children", id)
            inverse(links.next, "previous", id)
            inverse(links.breadcrumb, "breadcrumbs", id)
        end
        cursor = cursor + 80
        if cursor <= #ids then C_Timer.After(.01, step); return end
        local callbacks = chainCallbacks
        reverseChains, chainCallbacks = result, nil
        for _, notify in ipairs(callbacks) do notify(result) end
    end
    C_Timer.After(0, step)
end

function A.ReverseChainLinks(id)
    return reverseChains and reverseChains[id]
end

local function endpointZone(q, field)
    local entry = query(q.id, field)
    if type(entry) ~= "table" then return nil end
    local preferred = q.zoneOrSort
    local first
    for index, read in ipairs({db.QueryNPCSingle, db.QueryObjectSingle}) do
        for _, entityID in ipairs(entry[index] or {}) do
            local spawns = call(read, entityID, "spawns")
            for _, area in ipairs(sortedAreas(spawns or {}, preferred)) do
                local parent = call(zones.GetParentZoneId, zones, area) or area
                if parent == preferred then return A.ZoneName(parent) end
                first = first or parent
            end
        end
    end
    return first and A.ZoneName(first) or nil
end

function A.StartZone(q)
    return endpointZone(q, "startedBy")
end

function A.FinishZone(q)
    return endpointZone(q, "finishedBy")
end

function A.QuestFinish(q)
    return endpoints(query(q.id, "finishedBy"), q.zoneOrSort)
end

-- IsDoableVerbose only checks the calendar for blacklisted quests. The
-- Forever DB can report AVAILABLE before the event calendar has loaded.
local holidaySorts = {
    [-22] = true, [-364] = true, [-366] = true, [-369] = true, -- Seasonal, Darkmoon, Lunar, Midsummer
    [-378] = true, [-402] = true, [-404] = true, -- Children's Week, Harvest Festival, Winter Veil
}
-- The two Darkmoon announcements are filed under their capital cities.
local holidayIntroductions = {[7905] = true, [7926] = true, [172] = true, [1468] = true}

function A.InactiveTravelEvent(q)
    local holiday = holidaySorts[q.zoneOrSort] or holidayIntroductions[q.id]
        or call(questEvents and questEvents.IsEventQuest, q.id)
    if not holiday and q.zoneOrSort == -284 then
        -- "Special" also includes permanent quests, such as library books.
        local start = query(q.id, "startedBy")
        holiday = start and start[1] and orphanWhistles[start[1][1]]
    end
    return holiday and call(questEvents and questEvents.IsEventActiveForQuest, q.id) ~= true
end

-- Use the same world categories as the Chronicle. Seed them with the zone
-- stories as well, so a zone without native quests still has a destination.
local travelZones, travelIndex, travelPending
function A.TravelZones()
    if travelZones then return travelZones end
    local map = A.Index()
    if not map then return {} end
    local candidates, known = {}, {}
    for id in pairs(map) do if id > 0 then candidates[id] = true end end
    for id in pairs(KH.ZoneLore or {}) do candidates[id] = true end
    travelZones = {}
    local categories = call(zones.GetRelevantZones, candidates) or {}
    for category, entries in pairs(categories) do
        for id, name in pairs(entries) do
            known[id] = true
            if category >= 1 and category <= 8 and id > 0 and not A.IsDungeon(id) then
                travelZones[id] = name
            end
        end
    end
    for id in pairs(KH.ZoneLore or {}) do
        if not known[id] and not A.IsDungeon(id) then travelZones[id] = A.ZoneName(id) end
    end
    for id in pairs(travelZones) do
        local parent = call(zones.GetParentZoneId, zones, id)
        if parent and parent ~= id and travelZones[parent] then travelZones[id] = nil end
    end
    return travelZones
end

local function travelArea(id)
    if type(id) == "number" and id > 0 then return call(zones.GetParentZoneId, zones, id) or id end
end

-- Record actual spawns, including dungeon starts. A quest category by itself
-- says nothing about where the player needs to travel.
local function travelSpawns(spawns, visit)
    if type(spawns) ~= "table" then return end
    for id, points in pairs(spawns) do
        local area = travelArea(id)
        if area and type(points) == "table" then
            for _, point in ipairs(points) do
                if type(point) == "table" and validCoordinates(point[1], point[2]) then
                    visit(area)
                    break
                end
            end
        end
    end
end

local function travelEntity(kind, id, visit, friendly)
    local read = kind == 1 and db.QueryNPCSingle or db.QueryObjectSingle
    if friendly and kind == 1 and db.IsFriendlyToPlayer
        and call(db.IsFriendlyToPlayer, call(read, id, "friendlyToFaction")) == false then return end
    travelSpawns(call(read, id, "spawns"), visit)
end

-- Common drops and purchasable supplies are not reliable travel directions.
-- Only use drops tied to a single area, even if several mobs drop the item.
local function travelItem(id)
    if not db.QueryItemSingle or not id then return end
    if next(call(db.QueryItemSingle, id, "vendors") or {}) then return end
    local area, ambiguous
    local function collect(zone)
        if area and zone ~= area then ambiguous = true end
        area = zone
    end
    for kind, field in ipairs({"npcDrops", "objectDrops"}) do
        local sources = call(db.QueryItemSingle, id, field) or {}
        if #sources > 20 then return end
        for _, source in ipairs(sources) do
            travelEntity(kind, source, collect)
            if ambiguous then return end
        end
    end
    return area
end

local function travelEndpoints(id, field, visit)
    local data = query(id, field) or {}
    for kind = 1, 2 do
        for _, entry in ipairs(data[kind] or {}) do
            travelEntity(kind, entry, function(area) visit(area, kind, entry) end, true)
        end
    end
    if field == "startedBy" then
        for _, item in ipairs(data[3] or {}) do
            local area = travelItem(item)
            if area then visit(area, 3, item) end
        end
    end
end

local function indexTravelQuest(result, id)
    if unavailableQuests[id] then return end
    local starts, first = {}
    travelEndpoints(id, "startedBy", function(area, kind, entry)
        starts[area] = true
        if not first or area < first.area then first = {area = area, kind = kind, id = entry} end
    end)
    if not first then return end
    local function add(area, kind, target)
        if result[area] and not starts[area] and not result[area][id] then
            result[area][id] = {start = first, kind = kind, target = target}
        end
    end
    -- Prefer a turn-in over an objective, and keep only one row per quest.
    travelEndpoints(id, "finishedBy", function(area, kind, entry)
        add(area, "finish", {kind = kind, id = entry})
    end)
    local trigger = query(id, "triggerEnd")
    if type(trigger) == "table" then travelSpawns(trigger[2], function(area) add(area, "trigger", trigger[1]) end) end
    for _, extra in ipairs(query(id, "extraObjectives") or {}) do
        travelSpawns(extra[1], function(area) add(area, "trigger", extra[3]) end)
        for _, ref in ipairs(extra[5] or {}) do
            local kind = ref[1] == "monster" and 1 or ref[1] == "object" and 2
            if kind then travelEntity(kind, ref[2], function(area) add(area, kind, ref[2]) end) end
        end
    end
    local objectives = query(id, "objectives") or {}
    for kind = 1, 3 do
        for _, obj in ipairs(objectives[kind] or {}) do
            local target = obj[1]
            if kind < 3 then
                travelEntity(kind, target, function(area) add(area, kind, target) end)
            elseif target ~= query(id, "sourceItemId") then
                add(travelItem(target), kind, target)
            end
        end
    end
end

-- Build once, only when requested. Re-evaluate the log and eligibility on
-- every visit. Never cache a character's availability in this location index.
function A.WithTravelIndex(callback)
    if travelIndex then callback(travelIndex); return end
    if travelPending then travelPending[#travelPending + 1] = callback; return end
    local map, err = A.Index()
    if not map then callback(nil, err); return end
    travelPending = {callback}
    local result, seen, ids, cursor = {}, {}, {}, 1
    for area in pairs(A.TravelZones()) do result[area] = {} end
    for _, group in pairs(map) do
        for id in pairs(group) do
            if not seen[id] then seen[id] = true; ids[#ids + 1] = id end
        end
    end
    local function step()
        if InCombatLockdown() then C_Timer.After(.5, step); return end
        local last = math.min(cursor + 39, #ids)
        local ok, message = pcall(function()
            for i = cursor, last do indexTravelQuest(result, ids[i]) end
        end)
        if not ok then
            KH.lastError = tostring(message)
            local callbacks = travelPending
            travelPending = nil
            for _, notify in ipairs(callbacks) do notify(nil, L("loading.questie_error")) end
            return
        end
        cursor = last + 1
        if cursor <= #ids then C_Timer.After(.01, step); return end
        local callbacks = travelPending
        travelIndex, travelPending = result, nil
        for _, notify in ipairs(callbacks) do notify(result) end
    end
    step()
end

function A.TravelRoutes(area)
    return travelIndex and travelIndex[area]
end

function A.TravelDirections(q, area, route)
    local function point(entry, preferred)
        local read = ({db.QueryNPCSingle, db.QueryObjectSingle, db.QueryItemSingle})[entry.kind]
        if entry.kind == 3 then
            return (call(read, entry.id, "name") or L("quest.item")) .. " — " .. A.ZoneName(preferred)
        end
        return entity(read, entry.id, preferred)
    end
    if not route then return A.QuestStart(q, false)[1], A.QuestFinish(q)[1] end
    local start = point(route.start, route.start.area)
    if route.kind == "finish" then return start, point(route.target, area) end
    local target
    if route.kind == "trigger" then target = type(route.target) == "string" and route.target or nil
    else
        local read = ({db.QueryNPCSingle, db.QueryObjectSingle, db.QueryItemSingle})[route.kind]
        target = call(read, route.target, "name")
    end
    return start, A.QuestFinish(q)[1], target
end

function A.LiveObjectives(q)
    local result = {}
    if not q.active then return result end
    for index, objective in ipairs(call(C_QuestLog.GetQuestObjectives, q.id) or {}) do
        if type(objective.text) == "string" and objective.text ~= "" then
            result[#result + 1] = {
                index = index,
                text = objective.text,
                done = objective.finished == true or objective.finished == 1,
            }
        end
    end
    return result
end

local function reputationRequirement(id, field)
    local raw = query(id, field)
    if type(raw) ~= "table" or type(raw[1]) ~= "number" or type(raw[2]) ~= "number" then return nil end
    local faction = reputation and call(reputation.GetFactionName, raw[1]) or (L("quest.faction_prefix") .. raw[1])
    for rank, threshold in ipairs(KH.Reputations.thresholds) do
        if raw[2] == threshold then return faction .. " · " .. KH.Reputations.ranks[rank] end
    end
    return faction .. L("quest.threshold") .. raw[2] .. L("quest.points_suffix")
end

function A.CompletionCondition(q)
    local reason = q.reason
    if q.status ~= "blocked" and q.status ~= "excluded" and q.status ~= "unknown" then
        return L("status." .. q.status)
    end
    local label = KH.Locale.Reason(reason) or L("status." .. q.status)
    local references, extra = nil, nil
    if reason == "MISSING_REPUTATION" then
        extra = reputationRequirement(q.id, "requiredMinRep")
    elseif reason == "EXCEED_REPUTATION" then
        extra = reputationRequirement(q.id, "requiredMaxRep")
    elseif reason == "LEVEL_TOO_LOW" and q.requiredLevel and q.requiredLevel > 0 then
        extra = L("quest.min_level") .. q.requiredLevel
    elseif reason == "DISABLING_QUEST_COMPLETED" then
        references = {requiredActiveQuest[q.id] or query(q.id, "availableUntilCompleted")}
        extra = requiredActiveQuest[q.id] and q.explanation or nil
    elseif reason == "EXCLUSIVE_COMPLETED" or reason == "EXCLUSIVE_IN_QUEST_LOG" then
        references = query(q.id, "exclusiveTo")
    elseif reason == "NO_PREQUESTSINGLE" then
        references = query(q.id, "preQuestSingle")
    elseif reason == "NO_PREQUESTGROUP" then
        references = query(q.id, "preQuestGroup")
    elseif reason == "PARENT_INACTIVE" then
        references = {requiredActiveQuest[q.id] or query(q.id, "parentQuest")}
    elseif reason == "ENABLING_QUEST_MISSING" then
        references = {query(q.id, "availableStartingWith")}
    elseif reason == "NEXTQUESTINCHAIN_ACTIVE_OR_COMPLETED" then
        references = {query(q.id, "nextQuestInChain")}
    elseif reason == "BREADCRUMB_FOLLOWUP" then
        references = {q.breadcrumb}
        extra = breadcrumbRules[q.id] and q.explanation or nil
    elseif reason == "DISABLED_BY" then
        references = {query(q.id, "disabledByQuest")}
    end
    return label, extra, references
end

function A.BaseQuestXP(id)
    local row = questXP and questXP.db and questXP.db[id]
    return type(row) == "table" and type(row[2]) == "number" and row[2] > 0 and row[2] or nil
end

local function reputationRewards(id)
    return reputation and call(reputation.GetReputationReward, id) or {}
end

function A.ReputationQuests(factionID)
    local rows = {}
    if not A.Ready() or not reputation then return rows end
    local snapshot = A.Snapshot()
    for id in pairs(snapshot.active) do
        for _, pair in ipairs(reputationRewards(id)) do
            if pair[1] == factionID and type(pair[2]) == "number" and pair[2] > 0 then
                local q = A.CardQuest(id, snapshot)
                if q then rows[#rows + 1] = {quest = q, points = pair[2]} end
                break
            end
        end
    end
    table.sort(rows, function(a, b)
        if a.points ~= b.points then return a.points > b.points end
        return a.quest.id < b.quest.id
    end)
    return rows
end

function A.QuestReputation(id)
    local lines = {}
    for _, pair in ipairs(reputationRewards(id)) do
        if type(pair[2]) == "number" and pair[2] ~= 0 then
            local name = call(reputation.GetFactionName, pair[1]) or (L("quest.faction_prefix") .. pair[1])
            lines[#lines + 1] = L("reward.rep", name, string.format("%+d", pair[2]))
        end
    end
    return lines
end

-- Assembling a quest item consumes its materials, so check the finished item first.
function A.PlacementStage(placement)
    local count = C_Item and C_Item.GetItemCount or GetItemCount
    local carried = call(count, placement.item, false)
    if not carried then return end
    if carried > 0 then return "place" end
    local materials = call(count, placement.material, false)
    if not materials then return end
    if materials >= placement.required then return "assemble" end
    return "collect", materials
end

function A.Details(q)
    local goals, objectives, requirements, prerequisites, followups = {}, {}, {}, {}, {}
    local waypoints = {start = {}, objectives = {}, finish = {}}
    local lore = KH.QuestLore and KH.QuestLore[q.id]
    local placement = lore and lore.placement
    local data = not placement and query(q.id, "objectives")
    local providedItem = query(q.id, "sourceItemId")
    local description = query(q.id, "objectivesText")
    if type(description) == "string" then description = {description} end
    if type(description) == "table" then
        for _, line in ipairs(description) do
            if type(line) == "string" and line ~= "" then table.insert(goals, line) end
        end
    end
    for _, objective in ipairs(A.LiveObjectives(q)) do
        table.insert(objectives, objective.text .. (objective.done and L("quest.objective_done_suffix") or ""))
    end
    local seenItems = {}
    local function objectiveItem(id, kind, fallback)
        if seenItems[id] then return end
        seenItems[id] = true
        table.insert(objectives, kind .. " · " .. (call(db.QueryItemSingle, id, "name") or fallback or ("ID " .. id)))
        if id == providedItem then table.insert(objectives, L("quest.provided_item"))
        else itemSources(objectives, id, q.zoneOrSort, waypoints.objectives) end
    end
    if placement then
        -- Keep the drop locations separate from each single-destination map action.
        if q.status ~= "ready" and q.status ~= "done" then
            local stage = q.status == "active" and A.PlacementStage(placement)
            if not stage or stage == "collect" then
                objectiveItem(placement.material, L("quest.needed_item"))
            end
            waypoints.placements = {}
            for _, site in ipairs(placement.sites) do
                table.insert(waypoints.placements, {map = placement.map, x = site.x, y = site.y,
                    title = L(placement.label, site.name, site.x, site.y)})
            end
        end
    else
        for _, id in ipairs(query(q.id, "requiredSourceItems") or {}) do
            objectiveItem(id, L("quest.needed_item"))
        end
    end
    for i, kind in ipairs({L("quest.target"), L("quest.object"), L("quest.item")}) do
        for _, objective in ipairs(type(data) == "table" and data[i] or {}) do
            local id = objective[1]
            if i == 3 then
                objectiveItem(id, kind, objective[2])
            else
                local read = i == 1 and db.QueryNPCSingle or db.QueryObjectSingle
                table.insert(objectives, kind .. " · " .. entity(read, id, q.zoneOrSort, objective[2], waypoints.objectives))
            end
        end
    end
    local trigger = query(q.id, "triggerEnd")
    local first = lore and lore.firstStop
    if first and q.status ~= "ready" and q.status ~= "done" then
        waypoints.objectives = {{map = first.map, x = first.x, y = first.y, title = L(first.label)}}
    elseif not first and not placement and type(trigger) == "table" and type(trigger[1]) == "string" then
        table.insert(objectives, trigger[1] .. locations(trigger[2], q.zoneOrSort, waypoints.objectives, q.name))
    end

    local function questRelation(list, label, ids, seen)
        if type(ids) ~= "table" then return end
        local related = {}
        seen = seen or {}
        for _, id in ipairs(ids) do
            if type(id) == "number" and id > 0 and id ~= q.id and not seen[id] then
                seen[id] = true
                related[#related + 1] = id
            end
        end
        if #related > 0 then list[#list + 1] = {title = label, ids = related} end
    end
    local reason = KH.Locale.Reason(q.reason)
    if reason and (q.status == "blocked" or q.status == "excluded" or q.status == "unknown") then
        table.insert(requirements, reason)
        if type(q.explanation) == "string" and q.explanation ~= "" then table.insert(requirements, q.explanation) end
    end
    questRelation(prerequisites, L("chain.requires_one"), query(q.id, "preQuestSingle"))
    questRelation(prerequisites, L("chain.requires_all"), query(q.id, "preQuestGroup"))
    local seen = {}
    questRelation(followups, L("chain.breadcrumb_to"), {q.breadcrumb}, seen)
    questRelation(followups, L("chain.next_quest"), {query(q.id, "nextQuestInChain")}, seen)
    questRelation(followups, L("chain.followups"), query(q.id, "childQuests"), seen)

    return {
        start = questEndpoints(q, "startedBy", true, waypoints.start),
        goals = goals,
        objectives = objectives,
        finish = questEndpoints(q, "finishedBy", false, waypoints.finish),
        requirements = requirements,
        prerequisites = prerequisites,
        followups = followups,
        waypoints = waypoints,
    }
end
