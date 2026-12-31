local _, KH = ...
local L = KH.Locale.Text

local Guide = {}
KH.DungeonGuide = Guide

local bossDefeats = {}

function Guide.NoteBossDefeat(area, encounter)
    if not area or type(encounter) ~= "number" then return false end
    for _, stage in ipairs(KH.DungeonRunStages[area] or {}) do
        if stage.encounter == encounter then
            local defeated = bossDefeats[area] or {}
            bossDefeats[area] = defeated
            defeated[encounter] = true
            return true
        end
    end
    return false
end

function Guide.ClearBossDefeats(area)
    if area then bossDefeats[area] = nil end
end

local plans = {
    [16919] = {
        before = {96403, 96394, 96393},
        preparation = {96391},
        inside = {96395, 98423},
        note = "guide.thanes_note",
    },
    [2437] = {
        before = {5722, 5723, 5725, 5728, 5761},
        preparation = {5726, 5727},
        inside = {5724},
        note = "guide.ragefire_note",
    },
    [16611] = {
        before = {92401, 92421, 92422, 95216},
        preparation = {356, 99156, 447, 450, 451},
        inside = {92415, 95189, 95195, 95204, 95250, 97288},
        after = {97289, 97290, 97291, 97292},
        note = "guide.lordaeron_note",
    },
    [1581] = {
        before = {166, 214, 2040, 92753},
        preparation = {65, 132, 135, 141, 142, 155, 92752},
        outside = {167, 168},
        inside = {373},
        optional = {95036, 1654},
        after = {389, 391},
        note = "guide.deadmines_note",
    },
    [718] = {
        before = {914, 962, 1486, 1487, 1491},
        inside = {6981},
        outside = {959},
        note = "guide.wailing_note",
    },
    [209] = {
        before = {1013, 1014, 1098, 1740},
        optional = {1654, 78261, 95036},
        after = {78307},
        note = "guide.shadowfang_note",
    },
    [719] = {
        before = {971, 1198, 1199, 1275, 6563, 6565, 6921, 1740},
        optional = {6562, 3765, 1654, 95036},
        outside = {6564},
        inside = {1200, 6561, 6922, 78916, 78917},
        note = "guide.blackfathom_note",
    },
    [717] = {
        before = {377, 378, 386, 387, 388, 391},
        preparation = {166, 373, 389, 303},
        note = "guide.stockade_note",
    },
    [796] = {
        before = {1048, 1049, 1050, 1053, 1113, 1160, 96800},
        optional = {1951, 6141, 78676, 78699, 79946},
        inside = {1051, 79963, 79970},
        after = {1394},
        note = "guide.scarlet_note",
    },
    [133] = {
        before = {2841, 2924, 2926, 2928, 2929, 2930, 2962},
        preparation = {2842, 2843, 2923, 2925, 2927, 2931},
        outside = {2922},
        inside = {2904, 2945, 2951, 2952, 80324, 80325},
        after = {2947, 2948, 2949, 2950},
        note = "guide.gnomer_note",
    },
    [1717] = {
        before = {1101, 1102, 1109, 1221, 79360, 96264},
        inside = {1142, 1144, 6522},
        optional = {1701, 1782, 1838, 1848, 79442, 96016},
        note = "guide.kraul_note",
    },
    [722] = {
        before = {3341, 3636, 96773, 97196},
        outside = {6521, 6626, 93604},
        inside = {3523, 3525},
        note = "guide.downs_note",
    },
    [1337] = {
        before = {2258, 2284, 2339, 1139, 2200, 2398},
        preparation = {704, 707, 2198, 2199},
        optional = {1956},
        outside = {17, 721, 722, 2283, 2418, 709, 2202, 2342, 1360},
        inside = {2318, 2201, 2204, 2240, 2278},
        after = {2338, 2340, 2341, 2361, 2279, 2280, 2439, 2440},
        noteTitle = "guide.uldaman_discs",
        note = "guide.uldaman_note",
        route = {
            faction = "Horde",
            title = "guide.uldaman_route_title",
            complete = "guide.uldaman_route_done",
            steps = {
                {2283, "guide.uldaman_step1",
                    ready = "guide.uldaman_step1_ready"},
                {2284, "guide.uldaman_step2"},
                {2318, "guide.uldaman_step3"},
                {2338, "guide.uldaman_step4"},
                {2339, "guide.uldaman_step5",
                    active = "guide.uldaman_step5_active",
                    ready = "guide.uldaman_step5_ready",
                    targets = {
                        "guide.uldaman_topaz",
                        "guide.uldaman_ruby",
                        "guide.uldaman_sapphire",
                        "guide.uldaman_power",
                    }},
                {2340, "guide.uldaman_step6"},
                {2341, "guide.uldaman_step7"},
            },
        },
    },
    [978] = {
        before = {2768, 2865, 3042, 2846, 2770, 3527, 2936, 2991, 96770, 96775},
        preparation = {3520, 2933, 2934, 2935, 2988, 2989, 2990},
        optional = {2769, 2861, 2864, 80526, 80411, 82084},
        after = {4787, 2937, 2992, 2993},
        noteTitle = "guide.zf_pickup",
        note = "guide.zf_pickup_body",
        factionNote = {Horde = "guide.zf_pickup_horde", Alliance = "guide.zf_pickup_alliance"},
        tips = {
            {"guide.zf_mallet", "guide.zf_mallet_body"},
            {"guide.zf_inside", "guide.zf_inside_body"},
        },
        routes = {
            {
                title = "guide.zf_mosh_title",
                complete = "guide.zf_mosh_done",
                steps = {
                    {3520, "guide.zf_mosh_start", active = "guide.zf_mosh_feralas", ready = "guide.zf_mosh_turnin"},
                    {3527, "guide.zf_mosh_pickup", active = "guide.zf_mosh_inside", ready = "guide.zf_mosh_finish"},
                },
            },
            {
                faction = "Horde",
                title = "guide.zf_spider_title",
                complete = "guide.zf_spider_done",
                steps = {
                    {2933, "guide.zf_venom_bottle"},
                    {2934, "guide.zf_venom_sac", ready = "guide.zf_venom_turnin"},
                    {2935, "guide.zf_gadrin"},
                    {2936, "guide.zf_spider_pickup", active = "guide.zf_spider_inside", ready = "guide.zf_spider_finish"},
                },
            },
            {
                faction = "Alliance",
                title = "guide.zf_nekrum_title",
                complete = "guide.zf_nekrum_done",
                steps = {
                    {2988, "guide.zf_cages"},
                    {2989, "guide.zf_altar"},
                    {2990, "guide.zf_thadius"},
                    {2991, "guide.zf_nekrum_pickup", active = "guide.zf_nekrum_inside", ready = "guide.zf_nekrum_finish"},
                },
            },
        },
    },
    [2100] = {
        before = {7028, 7029, 7041, 7064, 7065, 7067, 93404, 96776},
        optional = {81790},
        outside = {7044, 7068, 7070},
        inside = {7046, 7066},
        note = "guide.maraudon_note",
        tips = {{"guide.maraudon_khans_title", "guide.run_mara_khans"}},
    },
    [16544] = {
        before = {92456, 92457, 92458, 92489, 96984, 96986, 96988},
        outside = {544, 545, 92434},
        inside = {96987},
        note = "guide.dalaran_note",
    },
    [16550] = {
        before = {95775, 95776, 95787, 95788, 95789, 95791, 96774, 97130},
        outside = {95773},
        after = {96078, 95798, 95799},
        note = "guide.drowned_note",
    },
    [16620] = {
        before = {95262, 95309, 96332, 96334, 96381, 96772},
        preparation = {95194, 95284, 95285},
        optional = {95283},
        inside = {95263, 95454, 96369, 95483, 96335, 96337},
        after = {96376, 96377, 96379},
        note = "guide.alcaz_note",
    },
    [16732] = {
        before = {95697, 95646, 95647, 95772, 98815},
        preparation = {95663, 95737},
        outside = {95682},
        inside = {95795, 95809, 95664, 95810},
        after = {98823, 98824},
        note = "guide.maw_note",
    },
    [16842] = {
        before = {94968, 94972, 94975, 94982, 94983, 94984, 96771, 94998},
        inside = {94973, 94980},
        after = {94974, 94981},
        note = "guide.kroldok_note",
    },
    [1477] = {
        before = {1445, 1446, 1475, 3446, 3447, 3528, 4143, 4146},
        preparation = {3380, 1424, 1429, 1444, 1469, 3444, 3445, 3520, 3527, 4787},
        optional = {9053, 8232, 8253, 8418, 8257, 8236, 8413, 8422, 8425},
        inside = {3373},
        after = {3374, 3512},
        note = "guide.sunken_note",
    },
    [1584] = {
        before = {3802, 3907, 3981, 4024, 4063, 4081, 4082, 4123, 4126, 4132, 4134, 4136,
            4241, 4263, 4286, 4341, 4362, 4003, 7201, 7848, 97197},
        preparation = {3701, 3702, 3801, 3906, 4022, 4061, 4062, 4121, 4122, 4128,
            4133, 4182, 4262, 4324},
        optional = {81790, 9015},
        inside = {3982, 4201, 4264, 4282, 4322, 4083, 4342, 7604, 82062},
        after = {4001, 4002, 4004, 4242, 4361, 4363},
        note = "guide.brd_note",
    },
    [1583] = {
        before = {4701, 4724, 4729, 4735, 4764, 4768, 4788, 4862, 4866, 4903, 4974, 4981,
            5081, 5102, 5127, 6502, 6569, 6602, 7761},
        preparation = {4726, 4734, 4766, 4769, 4907, 98325},
        optional = {8966, 8989, 8995},
        outside = {4743},
        inside = {4742, 4867, 4982, 5001, 5047, 5089, 5160},
        after = {4765, 4983, 5002},
        note = "guide.spire_note",
    },
    [2557] = {
        before = {5247, 5526, 7441, 7481, 7482, 7488, 7489},
        preparation = {5246, 5527},
        optional = {7492, 7494, 7631, 7643, 8967, 8990},
        inside = {5518, 5525, 7461, 7462, 7463, 7483, 7484, 7485, 7498, 7499,
            7500, 7501, 7502, 7503, 7504, 7505, 7506, 7507, 7703, 98685},
        after = {7508},
        note = "guide.dire_note",
    },
    [16554] = {
        before = {92065, 92066, 92069, 92343, 92344, 97173, 97198, 97327},
        preparation = {92345, 92346},
        optional = {96246, 99187},
        inside = {92067, 92070},
        note = "guide.blackmaw_note",
    },
    [2017] = {
        before = {5212, 5213, 5214, 5243, 5251, 5263, 5282, 5463, 5848, 6163, 8945},
        preparation = {5281, 5462, 5846, 5961},
        optional = {84330, 8968, 8991},
        inside = {5122, 5125, 5262},
        note = "guide.strath_note",
    },
    [2057] = {
        before = {4771, 5341, 5343, 5382, 5384, 5466, 5515, 5529},
        preparation = {5463, 5464, 5465, 5531},
        optional = {7629, 7647, 8258, 97169, 8969, 8992},
        inside = {5582},
        note = "guide.scholo_note",
    },
    [16667] = {
        before = {95924, 95925, 95926, 95928, 97049},
        inside = {95790},
        note = "guide.shaper_note",
    },
}
plans[721] = plans[133]
plans[491] = plans[1717]
plans[1517] = plans[1337]
plans[10033] = plans[1337]
plans[1176] = plans[978]
plans[10000] = plans[2100]
plans[1417] = plans[1477]
plans[16985] = plans[16667]

local journalNames = {
    [796] = {"Scarlet Monastery: Graveyard", "Scarlet Monastery: Library",
        "Scarlet Monastery: Armory", "Scarlet Monastery: Cathedral"},
    [1583] = {"Lower Blackrock Spire", "Upper Blackrock Spire"},
    [2017] = {"Stratholme: Living", "Stratholme: Undead"},
    [2557] = {"Dire Maul: East", "Dire Maul: West", "Dire Maul: North"},
    [1417] = {"Sunken Temple"},
    [1477] = {"Sunken Temple"},
    [16919] = {"Hall of Thanes"},
    [16667] = {"Shaper's Terrace"},
    [16985] = {"Shaper's Terrace"},
}
Guide.JournalNames = journalNames

local phases = {"before", "preparation", "optional", "outside", "inside", "run", "uncertain", "after", "ready"}

local function nextRouteStep(route, quests)
    if route.faction and (not UnitFactionGroup or UnitFactionGroup("player") ~= route.faction) then return end
    local last = quests[route.steps[#route.steps][1]]
    if last and last.status == "done" then return {title = L(route.title), body = L(route.complete)} end

    -- A later quest in the log takes precedence when the earlier flags are incomplete.
    local step, quest
    for _, candidate in ipairs(route.steps) do
        local q = quests[candidate[1]]
        if q and (q.status == "active" or q.status == "ready" or (not step and q.status == "available")) then
            step, quest = candidate, q
        end
    end
    if not step then return end
    local body = L(step[quest.status] or step[2])
    if step.targets and quest.status ~= "ready" then
        for _, key in ipairs(step.targets) do body = body .. "\n" .. L(key) end
    end
    return {title = L(route.title), body = body, quest = quest}
end

function Guide.Checklist(summary, snapshot)
    local adapter = KH.Adapter
    snapshot = snapshot or adapter.Snapshot()
    local plan = plans[summary.zoneID] or {}
    local groups, quests = {}, {}
    for _, phase in ipairs(phases) do groups[phase] = {} end

    local function add(id, phase)
        if quests[id] ~= nil then return end
        local q = adapter.CardQuest(id, snapshot)
        quests[id] = q or false
        if not q or q.status == "excluded" or q.status == "done" then return end
        if q.status == "ready" then phase = "ready" end
        if not phase then
            local inside = adapter.StartsInArea(id, summary.zoneID)
            phase = inside == true and "inside" or inside == false and "before" or "uncertain"
        end
        if q.status == "active" and (phase == "before" or phase == "inside") then phase = "run" end
        table.insert(groups[phase], q)
    end

    for _, phase in ipairs(phases) do
        for _, id in ipairs(plan[phase] or {}) do add(id, phase) end
    end

    -- Read only the journal's quest IDs and documented starting locations.
    local namespace = _G.ForeverDungeonJournal_NS
    local journal = type(namespace) == "table" and namespace.DB
    if type(journal) == "table" then
        for _, name in ipairs(journalNames[summary.zoneID] or {summary.zoneName}) do
            for _, entry in ipairs(journal[name] and journal[name].quests or {}) do
                if type(entry.id) == "number" then
                    add(entry.id, entry.startsInDungeon and "inside" or nil)
                end
            end
        end
    end
    for _, q in ipairs(summary.rows) do add(q.id) end

    local steps = {}
    for _, route in ipairs(plan.routes or {plan.route}) do
        local step = nextRouteStep(route, quests)
        if step then steps[#steps + 1] = step end
    end
    local note = plan.note and L(plan.note)
    if note and plan.factionNote and UnitFactionGroup then
        local factionKey = plan.factionNote[UnitFactionGroup("player")]
        if factionKey then note = note .. "\n" .. L(factionKey) end
    end
    return groups, note, steps, plan.noteTitle and L(plan.noteTitle), plan.tips, quests
end

local function stageTitle(title)
    if title:find("guide.", 1, true) == 1 then return L(title) end
    return title
end

function Guide.WingName(wing)
    local key = wing:lower():gsub(" ", "_")
    return L("guide.run_wing_" .. key)
end

local function matchesTarget(objective, target)
    if type(target) == "number" then return objective.index == target end
    local text = objective.text:lower():gsub("’", "'")
    return text:find(target:lower(), 1, true) ~= nil
end

local function goalRow(q, goal, live)
    local spec = type(goal) == "table" and goal
    local target = spec and spec[2]
    local hint = spec and spec[3] and L(spec[3])
    local lines, tracked = {}, {}
    local known, missing = false, false
    for _, objective in ipairs(live) do
        if (not target or matchesTarget(objective, target))
            and not (spec and spec.except and matchesTarget(objective, spec.except)) then
            known, missing = true, missing or not objective.done
            lines[#lines + 1] = objective.text .. (objective.done and L("quest.objective_done_suffix") or "")
            tracked[#tracked + 1] = objective
        end
    end
    if spec and spec.item then
        local count = C_Item and C_Item.GetItemCount or GetItemCount
        local value = count and count(spec.item)
        if spec.replacedBy and count and (count(spec.replacedBy) or 0) > 0 then value = 1 end
        known, missing = type(value) == "number", value == 0
        lines = known and {L(missing and "guide.plan_item_missing" or "guide.plan_item_collected")} or {}
    end
    if hint then table.insert(lines, 1, hint) end
    local needsAcceptance = q.status == "available" and not (spec and (spec.inLog or spec.turnIn))
    local pending = needsAcceptance
        or q.status == "active" and not (spec and (spec.accept or spec.turnIn)) and (not known or missing)
        or q.status == "ready" and spec and (spec.turnIn == true or spec.onSite == true)
    local complete = not pending and (q.status == "ready"
        or q.status == "active" and (spec and spec.accept or known and not missing))
    return {quest = q, pending = pending, complete = complete, objectives = tracked,
        label = spec and spec.label and L(spec.label), detail = #lines > 0 and table.concat(lines, "\n") or nil}
end

local turnInStops = {
    [2768] = "Gadgetzan", [2865] = "Gadgetzan", [3042] = "Gadgetzan",
    [3527] = "Steamwheedle Port", [2770] = "Shimmering Flats",
    [2936] = "Sen'jin Village", [96775] = "Gev'rek",
    [95775] = "Grom'gol Base Camp", [95776] = "Grom'gol Base Camp",
    [95789] = "Booty Bay", [95791] = "Booty Bay",
    [2202] = "Kargath", [2339] = "Kargath",
}

function Guide.TurnIns(quests)
    local groups, byLocation = {}, {}
    for _, q in ipairs(quests) do
        local location = turnInStops[q.id] or KH.Adapter.FinishZone(q) or L("guide.run_finish_unknown")
        if not byLocation[location] then
            local group = {location = location, quests = {}}
            byLocation[location] = group
            groups[#groups + 1] = group
        end
        local entries = byLocation[location].quests
        entries[#entries + 1] = q
    end
    return groups
end

function Guide.Run(summary, wing, snapshot, options)
    snapshot = snapshot or KH.Adapter.Snapshot()
    options = options or {}
    local groups, _, _, _, _, quests = Guide.Checklist(summary, snapshot)
    local stages = (KH.DungeonRunStages or {})[summary.zoneID] or {}
    local result = {stages = {}, wings = {}, active = 0, pending = 0, bossesPending = 0, ready = groups.ready,
        inside = {}, unplaced = {}, ongoing = {}}
    local cleared = bossDefeats[summary.zoneID] or {}
    local returning
    if summary.zoneID == 16620 then
        local mason, folkar = quests[96335], quests[96369]
        if mason and (mason.status == "available" or mason.status == "blocked") then
            result.warning = true
        end
        returning = cleared.returning or (mason and (mason.status == "active" or mason.status == "ready"))
            or (folkar and (folkar.status == "active" or folkar.status == "ready"))
        if returning and KH.Adapter.CurrentDungeon() == summary.zoneID then
            cleared.returning = true
            bossDefeats[summary.zoneID] = cleared
        end
    end
    local eligible, covered, objectives, wings = {}, {}, {}, {}
    for _, q in ipairs(groups.run) do eligible[q.id] = true end
    for _, q in ipairs(groups.ready) do eligible[q.id] = true end
    for _, q in ipairs(groups.inside) do eligible[q.id] = true end

    for _, stage in ipairs(stages) do
        local stageWing = stage.wing
        local sharedEntrance = stageWing == "Both entrances"
        if stageWing and not sharedEntrance and not wings[stageWing] then
            result.wings[#result.wings + 1] = stageWing
            wings[stageWing] = true
        end
        if not wing or not stageWing or wing == stageWing or (sharedEntrance and wing ~= "Princess") then
            local rows, pending = {}, 0
            for index = 2, #stage do
                local goal = stage[index]
                local id = type(goal) == "table" and goal[1] or goal
                local quest = quests[id]
                if quest == nil then
                    quest = KH.Adapter.CardQuest(id, snapshot) or false
                    quests[id] = quest
                end
                -- Explicit in-run stops can also cover quest chains listed under
                -- outside preparation, e.g. the scepter parts in Maraudon.
                if quest and (eligible[id] or quest.status == "active" or quest.status == "ready") then
                    covered[id] = true
                    if not objectives[id] then objectives[id] = KH.Adapter.LiveObjectives(quest) end
                    local row = goalRow(quest, goal, objectives[id])
                    rows[#rows + 1] = row
                    if row.pending then pending = pending + 1 end
                elseif options.includeCompleted and quest and quest.status == "done" then
                    rows[#rows + 1] = {quest = quest, complete = true}
                end
            end
            if stage[1] == "guide.run_trash" or stage.ongoing then
                for _, row in ipairs(rows) do result.ongoing[#result.ongoing + 1] = row end
                result.pending = result.pending + pending
            elseif #rows > 0 or stage.encounter or options.includeIdle then
                local defeated = cleared[stage.encounter] == true
                local bossPending = stage.encounter and not defeated and not returning and not stage.returnOnly and #rows == 0
                local title = stageTitle(stage[1])
                if stageWing and not wing then title = Guide.WingName(stageWing) .. " / " .. title end
                result.stages[#result.stages + 1] = {
                    title = title, sourceName = stage[1], note = stage.note and L(stage.note), rows = rows, pending = pending,
                    art = stage.art, wing = stage.wing, display = stage.display,
                    direction = stage.direction and L(stage.direction), encounter = stage.encounter, defeated = defeated,
                    bossPending = bossPending,
                }
                result.pending = result.pending + pending
                if bossPending then result.bossesPending = result.bossesPending + 1 end
            end
        end
    end

    for _, quest in ipairs(groups.inside) do
        if not covered[quest.id] and not wing and quest.status == "available" then
            result.inside[#result.inside + 1] = quest
            result.pending = result.pending + 1
        end
    end
    if not wing then
        for _, phase in ipairs({"run", "uncertain"}) do
            for _, quest in ipairs(groups[phase]) do
                if quest.status == "active" and not covered[quest.id] then
                    local row = goalRow(quest, quest.id, KH.Adapter.LiveObjectives(quest))
                    result.unplaced[#result.unplaced + 1] = row
                    if row.pending then result.pending = result.pending + 1 end
                    covered[quest.id] = true
                end
            end
        end
    end
    for id in pairs(covered) do
        if quests[id].status == "active" then result.active = result.active + 1 end
    end
    return result
end
