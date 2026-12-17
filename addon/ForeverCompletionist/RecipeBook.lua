local _, KH = ...
local L = KH.Locale.Text
local Book = {}
KH.RecipeBook = Book

-- Stable parent skill lines, irrespective of the language of the client.
Book.order = {185, 129, 171, 164, 333, 202, 165, 197, 186, 182, 393, 356, 40}
local aliases = {[2937]=171,[2938]=164,[2939]=185,[2940]=333,[2941]=202,[2942]=129,
    [2943]=356,[2944]=182,[2945]=165,[2946]=186,[2947]=393,[2948]=197,[2988]=40}
local icons = {[185]="INV_Misc_Food_15", [129]="Spell_Holy_SealOfSacrifice", [171]="Trade_Alchemy",
    [164]="Trade_BlackSmithing", [333]="Trade_Engraving", [202]="Trade_Engineering",
    [165]="Trade_LeatherWorking", [197]="Trade_Tailoring", [186]="Trade_Mining",
    [182]="Trade_Herbalism", [393]="INV_Misc_Pelt_Wolf_01", [356]="Trade_Fishing",
    [40]="Trade_BrewPoison"}
local recipes, scrolls, sizes, names = {}, {}, {}, {}
for _, prof in ipairs(Book.order) do
    recipes[prof], sizes[prof], names[prof] = {}, 0, {}
end
local function index(id, data, prof)
    recipes[prof][id] = data
    sizes[prof] = sizes[prof] + 1
    names[prof][data.name] = (names[prof][data.name] or 0) + 1
    if data.scroll then scrolls[data.scroll] = id end
end
for id, data in pairs(KH.CookingData) do index(id, data, 185) end
for id, data in pairs(KH.ProfessionData) do index(id, data, data.profession) end

function Book.Name(prof) return L("profession." .. (prof or 185)) end
function Book.Parent(line) return aliases[line] or line end
function Book.Icon(prof) return "Interface\\Icons\\" .. icons[prof] end
-- Membership comes from the character, never the picker or saved recipe IDs.
-- nil means that the client has not returned a usable skill list yet.
local active
function Book.Active(prof)
    if active then return active[prof] == true end
end

-- Keep the familiar order within each group. Scans and catalog browsing do
-- not change the order, even when a trained profession has no known recipes.
function Book.Ordered()
    local trained, other = {}, {}
    for _, prof in ipairs(Book.order) do
        local group = Book.Active(prof) and trained or other
        group[#group + 1] = prof
    end
    for _, prof in ipairs(other) do trained[#trained + 1] = prof end
    return trained
end

local function readSlots(...)
    if select("#", ...) == 0 then return end
    local known = {}
    -- Empty primary and secondary slots leave holes in the return tuple.
    for i = 1, select("#", ...) do
        local slot = select(i, ...)
        if slot then
            local name, _, rank, _, _, _, line = GetProfessionInfo(slot)
            if not name or type(rank) ~= "number" then return end
            line = Book.Parent(line)
            if not recipes[line] then
                for _, id in ipairs(Book.order) do
                    if name == KH.LocaleBundles.enUS.strings["profession." .. id] or name == Book.Name(id) then
                        line = id
                        break
                    end
                end
            end
            if not line then return end
            if rank > 0 then known[line] = true end
        end
    end
    return known
end

function Book.PlayerSkills(fallback)
    local known
    if GetProfessions and GetProfessionInfo then
        local ok, slots = pcall(function() return readSlots(GetProfessions()) end)
        if ok then known = slots end
    end
    -- Preserve other skill lines (e.g. riding) that can gate Questie quests.
    if fallback then
        local native = known ~= nil
        known = known or {}
        for id in pairs(fallback) do
            local line = Book.Parent(id)
            if not native or not recipes[line] or line == 40 then known[line] = true end
        end
    end
    -- Poisons can appear in the rogue's skills outside the profession slots.
    local skills = C_SkillInfo
    if known and not known[40] and skills and skills.GetNumSkillLines and skills.GetSkillLineInfo
        and UnitClass and select(2, UnitClass("player")) == "ROGUE" then
        for i = 1, skills.GetNumSkillLines() or 0 do
            local info = skills.GetSkillLineInfo(i)
            if info and not info.isHeader and Book.Parent(info.skillID) == 40 and (info.rank or 0) > 0 then
                known[40] = true
                break
            end
        end
    end
    return known
end

function Book.Selected()
    local id = KH.settings.recipeProfession
    if recipes[id] then return id end
    for _, prof in ipairs(Book.order) do
        if Book.Active(prof) then return prof end
    end
    return 185
end
function Book.Catalog(prof)
    if prof == 185 then return KH.CookingData end
    return recipes[prof]
end
function Book.Lookup(id) return KH.CookingData[id] or KH.ProfessionData[id] end
function Book.ForScroll(itemID) return scrolls[itemID] end
function Book.Title(id, data)
    if names[data.profession or 185][data.name] and names[data.profession or 185][data.name] > 1 then
        return data.name .. "  #" .. id
    end
    return data.name
end

-- Keep the old per-character Cooking table. New trade spells use a separate
-- table with explicit true/false observations. Absence means not checked.
local function learned(prof)
    if prof == 185 then return KH.settings.cookingLearned end
    return KH.settings.tradeRecipes
end
local function store(id, prof, value)
    local s = KH.settings
    if prof == 185 then
        s.cookingLearned = s.cookingLearned or {}
        s.cookingLearned[id] = value or nil
        s.cookingChecked = s.cookingChecked or {}
        s.cookingChecked[id] = true
    else
        s.tradeRecipes = s.tradeRecipes or {}
        s.tradeRecipes[id] = value
    end
end

local function player()
    local id = UnitGUID and UnitGUID("player")
    if type(id) == "string" and not (issecretvalue and issecretvalue(id)) and id:match("^Player%-") then return id end
end
local function roster()
    local prefs = KronikaAzerothPreferences
    return prefs and type(prefs.characters) == "table" and prefs.characters
end

-- Store only confirmed positive IDs for the alt lookup. Build a fresh table
-- rather than sharing a SavedVariables reference between account and character.
function Book.Sync()
    local entries, guid = roster(), player()
    local current = guid and entries and entries[guid]
    if not active or type(current) ~= "table" or not KH.settings then return end
    if not active[185] and current.collections then current.collections.recipes = nil end
    local saved = {}
    for _, key in ipairs({"cookingLearned", "tradeRecipes"}) do
        for id, known in pairs(KH.settings[key] or {}) do
            local data = known == true and Book.Lookup(id)
            if data and active[data.profession or 185] then saved[id] = true end
        end
    end
    current.knownRecipes = saved
end

function Book.Alts(id)
    local list, current = {}, player()
    if not current then return list end
    local realm = GetRealmName and GetRealmName()
    for guid, alt in pairs(roster() or {}) do
        if guid ~= current and type(alt) == "table" and type(alt.name) == "string"
            and type(alt.knownRecipes) == "table" and alt.knownRecipes[id] == true then
            local suffix = type(alt.realm) == "string" and alt.realm ~= realm and (" (" .. alt.realm .. ")") or ""
            list[#list + 1] = alt.name .. suffix
        end
    end
    table.sort(list)
    return list
end

local totals, recent = {}, {}
function Book.Status(id, data)
    local prof = data.profession or 185
    if not active then return "unknown" end
    if not active[prof] then return "inactive" end
    local saved = learned(prof)
    if saved and saved[id] == true then return "owned" end
    if saved and saved[id] == false then return "missing" end
    if prof == 185 and KH.settings.cookingChecked and KH.settings.cookingChecked[id] then return "missing" end
    if (prof == 185 or (KH.settings.recipeScans and KH.settings.recipeScans[prof])) and IsPlayerSpell then
        local known = IsPlayerSpell(id)
        if known == true then return "owned" end
        if known == false then return "missing" end
    end
    -- 0.31 saved one flag for a full Cooking scan, not per-recipe negatives.
    if prof == 185 and KH.settings.cookingScanned and not (KH.settings.recipeScans and KH.settings.recipeScans[185]) then
        return "missing"
    end
    return "unknown"
end

function Book.Count(prof)
    if not Book.Active(prof) then return 0, 0, 0 end
    if not totals[prof] then
        local count, checked = 0, 0
        for id, data in pairs(Book.Catalog(prof)) do
            local status = Book.Status(id, data)
            if status == "owned" then count = count + 1 end
            if status ~= "unknown" then checked = checked + 1 end
        end
        totals[prof] = {count, sizes[prof], checked}
    end
    return unpack(totals[prof])
end

local function publish(silent)
    Book.Sync()
    KH.Achievements.Professions(Book, silent)
end

function Book.SetActive(lines)
    if not lines then return false end
    local nextActive, changed = {}, not active
    for _, prof in ipairs(Book.order) do
        if lines[prof] then nextActive[prof] = true end
        if active and active[prof] ~= nextActive[prof] then changed = true end
    end
    if not changed then return false end

    local s = KH.settings
    for _, prof in ipairs(Book.order) do
        if nextActive[prof] and not (active and active[prof]) then
            -- A previously abandoned profession needs a fresh skill book.
            -- Leave earned medals alone. Never infer ownership from an old scan.
            if s.inactiveProfessions[prof] then
                s.recipeScans[prof] = nil
                if prof == 185 then
                    s.cookingLearned, s.cookingChecked, s.cookingScanned = nil, {}, nil
                else
                    for id in pairs(Book.Catalog(prof)) do s.tradeRecipes[id] = nil end
                end
            end
            s.inactiveProfessions[prof] = nil
            if IsPlayerSpell then
                for id in pairs(Book.Catalog(prof)) do
                    if IsPlayerSpell(id) == true then store(id, prof, true) end
                end
            end
        elseif not nextActive[prof] and ((active and active[prof]) or s.recipeScans[prof]) then
            s.inactiveProfessions[prof] = true
            if s.recipeProfession == prof then s.recipeProfession = nil end
        end
    end
    active, totals, recent = nextActive, {}, {}
    publish(true)
    return true
end

function Book.Start()
    totals, recent, active = {}, {}, nil
    local s = KH.settings
    for _, field in ipairs({"tradeRecipes", "cookingChecked", "recipeScans", "inactiveProfessions"}) do
        if type(s[field]) ~= "table" then s[field] = {} end
    end
    Book.SetActive(Book.PlayerSkills())
end

function Book.NoteLearned(id)
    if not KH.settings or (issecretvalue and issecretvalue(id)) then return end
    local data = Book.Lookup(id)
    if not data then return end
    local prof = data.profession or 185
    if not Book.Active(prof) then Book.SetActive(Book.PlayerSkills()) end
    if not Book.Active(prof) then return end
    recent[id] = GetTime() + 2
    store(id, prof, true)
    totals[prof] = nil
    publish(false)
    return prof
end

-- Ignore linked, guild, NPC and filtered trade views. Never clear a recipe
-- merely because it was absent in a partial list or not loaded this frame.
function Book.Scan()
    local api = C_TradeSkillUI
    if not KH.settings or not api or not api.GetBaseProfessionInfo or not api.GetAllRecipeIDs or not api.GetRecipeInfo then return end
    if (api.IsTradeSkillLinked and api.IsTradeSkillLinked()) or (api.IsTradeSkillGuild and api.IsTradeSkillGuild())
        or (api.IsTradeSkillNPC and api.IsTradeSkillNPC()) then return end
    if api.IsTradeSkillReady and not api.IsTradeSkillReady() then return end
    local ok, info = pcall(api.GetBaseProfessionInfo)
    if not ok or not info or info.skillLevel == 0 then return end
    local prof = Book.Parent(info.parentProfessionID)
    if not recipes[prof] then prof = Book.Parent(info.professionID) end
    local valid, ids = pcall(api.GetAllRecipeIDs)
    if not valid or type(ids) ~= "table" or #ids == 0 then return end
    if not recipes[prof] then
        -- Some Forever windows report an alternate profession identifier.
        -- Require the catalog to agree on a single skill line.
        prof = nil
        for _, id in ipairs(ids) do
            local data = Book.Lookup(id)
            if data then
                local line = data.profession or 185
                if prof and prof ~= line then return end
                prof = line
            end
        end
    end
    if not Book.Active(prof) then return end
    local s, observed, changed = KH.settings, false, false
    local now = GetTime()
    for _, id in ipairs(ids) do
        if Book.Catalog(prof)[id] then
            local available, result = pcall(api.GetRecipeInfo, id)
            if available and result and type(result.learned) == "boolean" then
                -- NEW_RECIPE_LEARNED can precede a stale list update.
                local value = result.learned or (recent[id] ~= nil and recent[id] > now)
                if recent[id] and now >= recent[id] then recent[id] = nil end
                local old = learned(prof)
                local before = old and old[id]
                if prof == 185 and before == nil and s.cookingChecked and s.cookingChecked[id] then before = false end
                if before ~= value then changed = true end
                store(id, prof, value)
                observed = true
            end
        end
    end
    if not observed then return end
    if prof == 185 then s.cookingScanned = true end
    s.recipeScans = s.recipeScans or {}
    local first = not s.recipeScans[prof]
    s.recipeScans[prof] = true
    if changed or first then
        totals[prof] = nil
        publish(first)
    end
    return prof
end
