local _, KH = ...
local L = KH.Locale.Text
local Cooking = {}
KH.Cooking = Cooking


local directQuest = {[24801] = 8313} -- Sharing the Knowledge, Silithus
local ingredientAliases = {[6289] = "Raw Longjaw Mud Snapper błotny kłapacz długoszczęki blotny klapacz dlugoszczeki"}
local sources, sourceFaction, sourceLocale = {}, nil, nil

local function itemName(id)
    return (C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(id))
        or KH.Adapter.ItemName(id) or ("#" .. id)
end

local productScanner

local function useText(text)
    if type(text) ~= "string" then return end
    text = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
    for _, prefix in ipairs({ITEM_SPELL_TRIGGER_ONUSE or "Use:", "Use:", "Użycie:", "Użyj:"}) do
        if prefix ~= "" and text:sub(1, #prefix) == prefix then
            local effect = text:sub(#prefix + 1):match("^%s*(.-)%s*$")
            if effect ~= "" then return effect end
        end
    end
end

function Cooking.Product(itemID)
    local instant = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
    local icon = C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(itemID)
    if not icon and instant then icon = select(5, instant(itemID)) end
    local effects = {}
    local function collect(text)
        local effect = useText(text)
        if effect then effects[#effects + 1] = effect end
    end
    if C_TooltipInfo and C_TooltipInfo.GetItemByID then
        local data = C_TooltipInfo.GetItemByID(itemID)
        for _, line in ipairs(data and data.lines or {}) do
            collect(line.leftText)
        end
    elseif instant then
        productScanner = productScanner or CreateFrame("GameTooltip", "ForeverCompletionistCookingScan", UIParent, "GameTooltipTemplate")
        productScanner:SetOwner(UIParent, "ANCHOR_NONE")
        productScanner:ClearLines()
        productScanner:SetHyperlink("item:" .. itemID)
        for i = 2, productScanner:NumLines() do
            local line = _G["ForeverCompletionistCookingScanTextLeft" .. i]
            if line then collect(line:GetText()) end
        end
        productScanner:Hide()
    end
    if #effects > 0 then return icon, table.concat(effects, "\n") end
    local itemSpell = (C_Item and C_Item.GetItemSpell) or GetItemSpell
    local description = (C_Spell and C_Spell.GetSpellDescription) or GetSpellDescription
    if itemSpell and description then
        local _, spellID = itemSpell(itemID)
        local effect = spellID and description(spellID)
        if effect and effect ~= "" then return icon, effect end
    end
    return icon
end

function Cooking.Ingredients(entry)
    local list = {}
    for _, pair in ipairs(entry.recipe.ingredients) do
        list[#list + 1] = pair[2] .. " × " .. itemName(pair[1])
    end
    return table.concat(list, "\n")
end

function Cooking.Sources(entry)
    local faction, locale = UnitFactionGroup("player"), KH.Locale.Current()
    if faction ~= sourceFaction or locale ~= sourceLocale then
        sources, sourceFaction, sourceLocale = {}, faction, locale
    end
    if not sources[entry.id] then
        sources[entry.id] = KH.Adapter.CookingSources(entry.recipe, directQuest[entry.id])
    end
    return sources[entry.id] or {}
end

function Cooking.SourceText(entry)
    if entry.recipe.starter then return L("recipes.starter") end
    local labels, seen = {}, {}
    for _, source in ipairs(Cooking.Sources(entry)) do
        if not seen[source.kind] then
            seen[source.kind] = true
            labels[#labels + 1] = L("recipes.source." .. source.kind)
        end
    end
    if #labels > 0 then return table.concat(labels, " · ") end
    if entry.recipe.scroll then return L("recipes.scroll_unknown", itemName(entry.recipe.scroll)) end
    return L("recipes.unverified")
end

-- Some client builds expose learned trade spells only while viewing the player's own profession.
-- Keep that observation on this character; purchasing a scroll is never a learning event.
function Cooking.Scan()
    local api = C_TradeSkillUI
    if not KH.settings or not api or not api.GetBaseProfessionInfo or not api.GetAllRecipeIDs or not api.GetRecipeInfo then return end
    if (api.IsTradeSkillLinked and api.IsTradeSkillLinked()) or (api.IsTradeSkillGuild and api.IsTradeSkillGuild()) then return end
    local info = api.GetBaseProfessionInfo()
    if not info or (info.professionID ~= 185 and info.parentProfessionID ~= 185) then return end
    local ids = api.GetAllRecipeIDs()
    if not ids or #ids == 0 then return end
    local learned = KH.settings.cookingLearned or {}
    local observed = false
    for _, id in ipairs(ids) do
        if KH.CookingData[id] then
            local recipe = api.GetRecipeInfo(id)
            if recipe and type(recipe.learned) == "boolean" then
                observed = true
                learned[id] = recipe.learned or nil
            end
        end
    end
    if observed then
        KH.settings.cookingLearned = learned
        KH.settings.cookingScanned = true
    end
end

function Cooking.NoteLearned(id)
    if KH.settings and KH.CookingData[id] then
        local learned = KH.settings.cookingLearned or {}
        learned[id] = true
        KH.settings.cookingLearned = learned
    end
end

local function status(id)
    if KH.settings and KH.settings.cookingLearned and KH.settings.cookingLearned[id] then return "owned" end
    local known = IsPlayerSpell and IsPlayerSpell(id)
    if known == true then return "owned" end
    if known == false or (KH.settings and KH.settings.cookingScanned) then return "missing" end
    return "unknown"
end

local function inArea(entry, area)
    if not area then return false end
    for _, src in ipairs(Cooking.Sources(entry)) do
        for _, point in ipairs(src.points) do
            if point.area == area then return true end
        end
    end
    return false
end

local function matches(entry, query)
    if query == "" then return true end
    local lower = strlower or string.lower
    local function has(text) return lower(text):find(query, 1, true) end
    local id = tonumber(query:match("^#?(%d+)$"))
    if has(entry.name) or has(entry.recipe.name) or (id and (id == entry.id or id == entry.recipe.output or id == entry.recipe.scroll)) then return true end
    for _, ingredient in ipairs(entry.recipe.ingredients) do
        if id == ingredient[1] or has(itemName(ingredient[1])) or has(ingredientAliases[ingredient[1]] or "") then return true end
    end
    return false
end

function Cooking.List(_, onlyMissing, query, _, zoneOnly, selectedArea)
    local area = zoneOnly and (selectedArea or KH.Adapter.CurrentZone())
    query = (strlower or string.lower)((query or ""):match("^%s*(.-)%s*$"))
    local rows, counts = {}, {total = 0, target = 0, owned = 0, ready = true, unknownSource = 0, area = area}
    for id, data in pairs(KH.CookingData) do
        local entry = {id = id, recipe = data, name = data.name, status = status(id)}
        if not zoneOnly or inArea(entry, area) then
            counts.total = counts.total + 1
            counts.target = counts.target + 1
            if entry.status == "owned" then counts.owned = counts.owned + 1 end
            if entry.status == "unknown" then counts.ready = false end
            if (not onlyMissing or entry.status == "missing") and matches(entry, query) then rows[#rows + 1] = entry end
        end
    end
    table.sort(rows, function(a, b)
        if a.name ~= b.name then return a.name < b.name end
        return a.id < b.id
    end)
    return rows, counts
end
