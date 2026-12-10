local _, KH = ...
local L = KH.Locale.Text
local Cooking = {}
KH.Cooking = Cooking


local directQuest = {[24801] = 8313} -- Sharing the Knowledge, Silithus
local ingredientAliases = {[6289] = "Raw Longjaw Mud Snapper błotny kłapacz długoszczęki blotny klapacz dlugoszczeki"}
local sources, sourceFaction, sourceLocale = {}, nil, nil

local function itemName(id)
    return (C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(id))
        or KH.Adapter.CookingItemName(id) or ("#" .. id)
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

function Cooking.List(_, onlyMissing, query, _, zoneOnly)
    local area = zoneOnly and KH.Adapter.CurrentZone()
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
