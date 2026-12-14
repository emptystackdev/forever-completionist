local _, KH = ...
local L = KH.Locale.Text
local Prep = {}
KH.RaidPrep = Prep

-- Forever 1.60.1. Entry requirements and internal gates are separate.
-- References and the date of the data review are in the packaged README.
Prep.raids = {
    barrow = {name = "The Barrow Deeps", size = 10, icon = "INV_Misc_Key_10",
        entrances = {{map = 2482, zone = "Mount Hyjal", x = 70.1, y = 62.0},
                     {map = 1452, zone = "Winterspring", x = 49.8, y = 47.0}}},
    hyjal = {name = "Hyjal Summit", size = 20, icon = "Spell_Nature_Regeneration",
        entrances = {{map = 2482, zone = "Mount Hyjal", x = 85.3, y = 33.1}}},
    onyxia = {name = "Onyxia's Lair", size = 40, icon = "INV_Misc_Head_Dragon_01",
        entrances = {{map = 1445, zone = "Dustwallow Marsh", x = 52.9, y = 77.6}}},
}

-- Blood and Thunder precedes Warlord's Command in Forever. The first
-- three Test of Skulls quests can be completed in any order.
Prep.routes = {
    Horde = {stages = {98325, 4903, 4941, 4974, 6566, 6567, 6568, 6569, 6570, {6584, 6582, 6583}, 6585, 6601, 6602}},
    Alliance = {stages = {4182, 4183, 4184, 4185, 4186, 4223, 4224, 4241, 4242, 4264, 4282, 4322, 6402, 6403, 6501, 6502}},
}

local priority = {ready = 4, active = 3, available = 2, blocked = 1}
function Prep.Chain(route, snapshot)
    local result = {quests = {}, done = 0, total = 0, finished = false}
    if not route or not snapshot then return result end
    for i, stage in ipairs(route.stages) do
        local first, complete = nil, true
        for _, id in ipairs(type(stage) == "table" and stage or {stage}) do
            local q = KH.Adapter.CardQuest(id, snapshot)
            local done = q and q.status == "done" or snapshot.completed and snapshot.completed[id]
            result.total = result.total + 1
            if done then
                result.done = result.done + 1
            else
                complete = false
                if q and (not first or (priority[q.status] or 0) > (priority[first.status] or 0)) then first = q end
            end
            result.quests[#result.quests + 1] = {id = id, quest = q, done = done, parallel = type(stage) == "table"}
        end
        -- A later confirmed step supersedes gaps in the quest log. Never
        -- grant credit for missing IDs or a partially completed skull stage.
        if complete then
            result.next = nil
        elseif first and (not result.next or (priority[first.status] or 0) >= 3) then
            result.next = first
        end
        if i == #route.stages then result.finished = complete end
    end
    return result
end

function Prep.Recommend(chain)
    return chain.next and (priority[chain.next.status] or 0) >= priority.available
end

local items = {
    [16309] = "Drakefire Amulet", [277136] = "Brooch of the Wardens",
    [277172] = "Corrupted Chillhowl Shard", [277174] = "Corrupted Dreadspinner Shard",
    [277175] = "Corrupted Tangleclaw Shard", [277178] = "Corrupted Sorrowful Shard",
    [277179] = "Corrupted Amethrax Shard", [277154] = "Corrupted Gemstone",
    [277153] = "Intricate Filigree", [12360] = "Arcanite Bar", [16203] = "Greater Eternal Essence",
    [13444] = "Major Mana Potion", [13446] = "Major Healing Potion", [13457] = "Greater Fire Protection Potion",
    [13442] = "Mighty Rage Potion", [13510] = "Flask of the Titans", [13511] = "Flask of Distilled Wisdom",
    [13512] = "Flask of Supreme Power", [13452] = "Elixir of the Mongoose", [250329] = "Elixir of the Phalanx",
    [250333] = "Greater Cleric's Elixir", [250341] = "Greater Mageblood Elixir", [13454] = "Greater Arcane Elixir",
    [250343] = "Elixir of Nature Power", [9264] = "Elixir of Shadow Power",
    [6373] = "Elixir of Firepower", [17708] = "Elixir of Frost Power", [12820] = "Winterfall Firewater",
    [13928] = "Grilled Squid", [13933] = "Lobster Stew",
    [249870] = "Sage's Tea", [250081] = "Clam Linguine", [20452] = "Smoked Desert Dumplings",
    [250067] = "Bat Hachee", [12217] = "Dragonbreath Chili",
}

-- The bank count can be unavailable or stale away from the bank.
-- Persist only a complete observation while the character's bank is open.
local openBank
function Prep.BankEvent(event)
    if event == "BANKFRAME_CLOSED" then openBank = nil; return end
    if event == "BANKFRAME_OPENED" then openBank = KH.settings end
    if not openBank or openBank ~= KH.settings then return end
    local count = C_Item and C_Item.GetItemCount or GetItemCount
    if not count then return end
    local bank = {}
    for id in pairs(items) do
        local bags, total = count(id, false), count(id, true)
        if not bags or not total or total < bags then return end
        if total > bags then bank[id] = total - bags end
    end
    KH.settings.raidBank = bank
end

function Prep.Item(id, needed)
    local count = C_Item and C_Item.GetItemCount or GetItemCount
    local bags = count and count(id, false)
    local bank = KH.settings.raidBank
    if id == 16309 and IsEquippedItem and IsEquippedItem(id) then bags = math.max(1, bags or 0) end
    return {id = id, name = (C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(id)) or items[id],
        icon = C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(id),
        bags = bags, bank = bank and (bank[id] or 0), needed = needed or 1,
        ready = bags ~= nil and bags >= (needed or 1)}
end

function Prep.Entry(key, amulet, chain)
    local level = UnitLevel("player")
    if not level or level < 60 then return false, L("raid.level") end
    if key ~= "onyxia" or amulet.ready then return true, L("raid.enter") end
    if (amulet.bank or 0) > 0 then return false, L("raid.withdraw") end
    if chain.finished or amulet.bags == nil then return false, L("raid.check") end
    return false, L("raid.need")
end

local function questFlags(id)
    local log = C_QuestLog
    local done = log and log.IsQuestFlaggedCompleted or IsQuestFlaggedCompleted
    return done and done(id), log and log.IsOnQuest and log.IsOnQuest(id)
end

function Prep.Prison()
    local key, gem = Prep.Item(277136), Prep.Item(277154)
    local record = {key = key, gem = gem, shards = {}, found = 0, stored = 0,
        materials = {Prep.Item(277153), Prep.Item(12360, 2), Prep.Item(16203)}}
    for _, row in ipairs(KH.Reputations.List()) do
        if row.id == 2819 then
            record.watchers = row
            record.remaining = KH.Reputations.Remaining(row, 6)
            break
        end
    end
    for _, id in ipairs({277172, 277175, 277174, 277178, 277179}) do
        local shard = Prep.Item(id)
        record.shards[#record.shards + 1] = shard
        if shard.ready then record.found = record.found + 1
        elseif (shard.bank or 0) > 0 then record.stored = record.stored + 1 end
    end
    local first, active = questFlags(96265)
    local second, crafting = questFlags(96266)
    local final, returning = questFlags(97252)
    if key.ready then record.step = "brooch"
    elseif (key.bank or 0) > 0 then record.step = "bankKey"
    elseif final then record.step = "locate"
    elseif second or returning then record.step = "return"
    elseif first or crafting then record.step = "forge"
    elseif active then record.step = "deliver"
    elseif gem.ready then record.step = "useGem"
    elseif (gem.bank or 0) > 0 then record.step = "bankGem"
    elseif record.found == 5 then record.step = "combine"
    elseif record.found + record.stored == 5 then record.step = "bankShards"
    else record.step = "collect" end
    return record
end

-- Practical starting lists, one of each. They are never entry requirements.
-- Tab order follows the Forever talent window. Hybrid tanks can override it.
local profiles = {
    WARRIOR = {"arms", "fury", "protection"}, PALADIN = {"holy", "protection", "retribution"},
    DRUID = {"balance", "feral", "restoration", "tank"}, SHAMAN = {"elemental", "enhancement", "restoration", "tank"},
    MAGE = {"arcane", "fire", "frost"}, WARLOCK = {"affliction", "demonology", "destruction"},
    PRIEST = {"discipline", "holy", "shadow"}, HUNTER = {"beast", "marks", "survival"},
    ROGUE = {"assassination", "combat", "subtlety"},
}
local tank = {13446, 13510, 250329, 250081}
local healer = {13444, 13511, 250333, 250341, 249870}
local melee = {13446, 13510, 13452, 12820, 13928}
local warrior = {13442, 13510, 13452, 12820, 20452}
local hunter = {13444, 13510, 13452, 12820, 13928}
local caster = {13444, 13512, 13454, 13933}
local shadow = {13444, 13512, 13454, 9264, 13933}
local lists = {
    arms = warrior, fury = warrior, protection = tank, tank = tank,
    holy = healer, discipline = healer, restoration = healer,
    shadow = shadow, affliction = shadow, demonology = shadow,
    assassination = melee, combat = melee, subtlety = melee,
    beast = hunter, marks = hunter, survival = hunter,
    retribution = {13444, 13512, 13452, 12820, 20452, 12217},
    enhancement = {13444, 13512, 13452, 13454, 12820, 250067, 12217},
    elemental = {13444, 13512, 13454, 250343, 13933},
    feral = {13442, 13510, 13452, 12820, 13928},
    fire = {13444, 13512, 13454, 6373, 13933},
    frost = {13444, 13512, 13454, 17708, 13933},
    arcane = caster, balance = caster, destruction = caster,
    basic = {13446, 250081},
}

local function detect()
    if not GetTalentTabInfo then return end
    local best, highest = nil, 0
    for i = 1, 3 do
        local ok, name, _, points, _, alternate = pcall(GetTalentTabInfo, i)
        if not ok then return end
        if type(name) == "number" then points = alternate end
        if type(points) ~= "number" or points < 0 or points > 51 then return end
        if points > highest then best, highest = i, points
        elseif points == highest then best = nil end
    end
    return best
end

function Prep.Supplies(raid)
    local class = UnitClass and select(2, UnitClass("player"))
    local options = profiles[class] or {}
    local manual = KH.settings.raidSpec
    local selected
    for _, key in ipairs(options) do
        if key == manual then selected = key end
    end
    local spec = selected or options[detect()] or "basic"
    local result = {spec = spec, manual = selected, options = options, rows = {}, ready = 0}
    local function add(id)
        local entry = Prep.Item(id)
        result.rows[#result.rows + 1] = entry
        if entry.ready then result.ready = result.ready + 1 end
    end
    for _, id in ipairs(lists[spec]) do add(id) end
    if lists[spec] == tank and (class == "SHAMAN" or class == "PALADIN") then add(13444) end
    if raid == "onyxia" then add(13457) end
    return result
end
