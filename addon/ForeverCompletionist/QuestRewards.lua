local _, KH = ...
local L = KH.Locale.Text
local Rewards = {}
KH.QuestRewards = Rewards

local function read(fn, ...)
    if type(fn) ~= "function" then return end
    local ok, value = pcall(fn, ...)
    if ok then return value end
end

local function itemLabel(id, name, quantity, pending)
    if not name or name == "" then
        name = read(C_Item and C_Item.GetItemNameByID or GetItemInfo, id)
        if not name or name == "" then
            pending[id] = true
            name = KH.Adapter.ItemName(id) or (id == 277559 and "Shen'dralar Relic") or ("#" .. id)
        end
    end
    return (quantity and quantity > 1 and (quantity .. " × ") or "") .. name
end

function Rewards.RequestItems(pending, previous)
    if not (C_Item and C_Item.RequestLoadItemDataByID) then return end
    for id in pairs(pending) do
        if type(id) == "number" and not (previous and previous[id]) then
            read(C_Item.RequestLoadItemDataByID, id)
        end
    end
end

-- Some log APIs return zero for a quest outside the log, even after its title,
-- XP and money have loaded. Never select a quest in Blizzard's log to read it.
local function addItems(lines, pending, id, countFn, itemFn, heading, recorded, knownQuest)
    local items = {}
    local count = read(countFn, id)
    if type(count) ~= "number" then count = nil end
    local complete = count ~= nil
    for index = 1, count or 0 do
        local ok, name, _, quantity, _, _, itemID = pcall(itemFn, index, id)
        if ok and ((type(name) == "string" and name ~= "") or (type(itemID) == "number" and itemID > 0)) then
            items[#items + 1] = itemLabel(itemID, name, quantity, pending)
        else
            complete = false
        end
    end
    if recorded and (#items == 0 or not complete) then
        items, complete = {}, true
        for offset = 1, #recorded, 2 do
            items[#items + 1] = itemLabel(recorded[offset], nil, recorded[offset + 1], pending)
        end
    elseif knownQuest and count == nil then
        complete = true
    elseif not complete and count and count > 0 then
        pending.any = true
    end
    if #items > 0 then lines[#lines + 1] = L(heading) .. "\n  " .. table.concat(items, "\n  ") end
    return complete, #items
end

function Rewards.Loaded(id)
    return read(HaveQuestData, id) == true
end

function Rewards.Text(id, loaded)
    local lines, pending = {}, {}
    -- While loading, the client can also return zero for a quest that awards XP.
    local xp = read(GetQuestLogRewardXP, id)
    if type(xp) == "number" and (xp > 0 or loaded and xp == 0) then
        lines[#lines + 1] = L("reward.xp", xp)
    else
        local base = KH.Adapter.BaseQuestXP(id)
        lines[#lines + 1] = base and L("reward.base_xp", base) or L("reward.xp_unknown")
    end
    local money = read(GetQuestLogRewardMoney, id)
    if type(money) == "number" and money > 0 then
        lines[#lines + 1] = L("reward.money", read(GetMoneyString, money) or L("reward.coins",
            math.floor(money / 10000), math.floor(money / 100) % 100, money % 100))
    end
    local record = KH.QuestItemRewards and KH.QuestItemRewards[id]
    if record == nil and KH.QuestLore and KH.QuestLore[id] then record = KH.QuestLore[id].reward end
    local inLog = read(C_QuestLog and C_QuestLog.IsOnQuest, id)
    local fixed, fixedCount = addItems(lines, pending, id, GetNumQuestLogRewards, GetQuestLogRewardInfo,
        "reward.items", record and record.items, record ~= nil)
    local choices, choiceCount = addItems(lines, pending, id, GetNumQuestLogChoices, GetQuestLogChoiceInfo,
        "reward.choice", record and record.choices, record ~= nil)
    local spells = read(C_QuestInfoSystem and C_QuestInfoSystem.GetQuestRewardSpells, id)
    for _, spell in ipairs(spells or {}) do
        local name = read(C_Spell and C_Spell.GetSpellName or GetSpellInfo, spell)
        lines[#lines + 1] = L("reward.spell", name or ("#" .. spell))
    end
    for _, value in ipairs(KH.Adapter.QuestReputation(id)) do lines[#lines + 1] = value end
    if not loaded or not fixed or not choices then
        lines[#lines + 1] = L("reward.unavailable")
    elseif record == nil and inLog ~= true and fixedCount + choiceCount == 0 then
        lines[#lines + 1] = L("reward.items_unknown")
    end
    return table.concat(lines, "\n"), pending
end
