local _, KH = ...
local L = KH.Locale.Text
local Rewards = {}
KH.QuestRewards = Rewards

local function read(fn, ...)
    if type(fn) ~= "function" then return end
    local ok, value = pcall(fn, ...)
    if ok then return value end
end

-- All reward queries use the supplied quest ID. Selecting a different quest
-- in the player's log would also change Blizzard's UI and other addons.
local function addItems(lines, pending, id, countFn, itemFn, heading)
    local count = read(countFn, id)
    if type(count) ~= "number" then return false end
    local items, complete = {}, true
    for index = 1, count do
        local ok, name, _, quantity, _, _, itemID = pcall(itemFn, index, id)
        if ok and ((type(name) == "string" and name ~= "") or (type(itemID) == "number" and itemID > 0)) then
            if not name or name == "" then
                name = read(C_Item and C_Item.GetItemNameByID, itemID)
                if not name then
                    pending[itemID] = true
                    name = "#" .. itemID
                end
            end
            items[#items + 1] = (quantity and quantity > 1 and (quantity .. " × ") or "") .. name
        else
            pending.any = true
            complete = false
        end
    end
    if #items > 0 then lines[#lines + 1] = L(heading) .. "\n  " .. table.concat(items, "\n  ") end
    return complete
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
    local fixed = addItems(lines, pending, id, GetNumQuestLogRewards, GetQuestLogRewardInfo, "reward.items")
    local choices = addItems(lines, pending, id, GetNumQuestLogChoices, GetQuestLogChoiceInfo, "reward.choice")
    local spells = read(C_QuestInfoSystem and C_QuestInfoSystem.GetQuestRewardSpells, id)
    for _, spell in ipairs(spells or {}) do
        local name = read(C_Spell and C_Spell.GetSpellName or GetSpellInfo, spell)
        lines[#lines + 1] = L("reward.spell", name or ("#" .. spell))
    end
    for _, value in ipairs(KH.Adapter.QuestReputation(id)) do lines[#lines + 1] = value end
    if not loaded or not fixed or not choices then lines[#lines + 1] = L("reward.unavailable") end
    return table.concat(lines, "\n"), pending
end
