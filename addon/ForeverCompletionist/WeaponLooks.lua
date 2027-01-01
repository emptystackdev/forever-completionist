local _, KH = ...
local L, lower = KH.Locale.Text, strlower or string.lower
local Looks = {families=KH.WeaponCatalog, revision=0}
KH.WeaponLooks = Looks

-- Short fallback names for the original sample while the client's item
-- cache warms up. Other names use the game or the installed QuestieDB.
local names = {
    [6687]="Corpsemaker", [7717]="Ravager", [17730]="Gatorbite Axe",
    [11816]="Angerforge's Battle Axe", [11931]="Dreadforge Retaliator",
    [13285]="The Blackrock Slicer", [6905]="Reef Axe", [18324]="Waveslicer",
    [250612]="Charged Mithril Battleaxe", [12769]="Bleakwood Hew",
    [12775]="Huge Thorium Battleaxe", [11607]="Dark Iron Sunderer", [250617]="Stormcarver",
    [284257]="Icesworn Decapitator", [13003]="Lord Alexander's Battle Axe",
    [2291]="Kang the Decapitator",
}

local function positive(id)
    return type(id) == "number" and id > 0 and id < math.huge and id == math.floor(id)
end

local function safe(fn, ...)
    if not fn then return end
    local ok, value = pcall(fn, ...)
    if ok then return value end
end

local function validName(name)
    return type(name) == "string" and name:find("%S") and name or nil
end

function Looks.Title(index)
    return L("weapons.type." .. Looks.families[index or 1].key)
end

-- Keep the shipped catalog independent of the player's class and wardrobe
-- filters. Expand one family at a time without changing native filters.
local familyOf, extras, seenVisual, bosses = {}, {}, {}, {}
local function indexCatalog()
    if next(familyOf) then return end
    for family, spec in ipairs(Looks.families) do
        extras[family], seenVisual[family] = {}, {}
        for _, row in ipairs(spec.items) do familyOf[row[1]] = family end
    end
    for instance, rows in pairs(KH.BossData) do
        for _, row in ipairs(rows) do
            if row[2] then bosses[row[2]] = {zone=row[5] or instance, name=row[1]} end
        end
    end
end

local function discover(family)
    local api = C_TransmogCollection
    local kinds = Enum and Enum.TransmogCollectionType
    local category = kinds and kinds[Looks.families[family].key]
    if not category or not api or not (api.GetAllAppearanceSources or api.GetAppearanceSources) then return end
    local visuals = safe(api.GetCategoryAppearances, category)
    if type(visuals) ~= "table" then return end
    for _, info in ipairs(visuals) do
        local visual = type(info) == "table" and info.visualID
        if positive(visual) and not info.isHideVisual and not seenVisual[family][visual] then
            local sources = safe(api.GetAllAppearanceSources,visual)
            if type(sources) ~= "table" or #sources == 0 then
                sources = safe(api.GetAppearanceSources,visual,category)
            end
            if type(sources) == "table" and #sources > 0 then
                local complete = true
                for _, entry in ipairs(sources) do
                    local details = type(entry) == "table" and entry
                    local source = details and details.sourceID or entry
                    local item = details and details.itemID
                    if not positive(item) and positive(source) then item = safe(api.GetSourceItemID,source) end
                    if not positive(item) then
                        complete = false
                    elseif not familyOf[item] then
                        local kind = details and details.categoryID
                        if not kind and positive(source) then kind = safe(api.GetCategoryForItem,source) end
                        if not kind or kind == category then
                            familyOf[item] = family
                            local list = extras[family]
                            list[#list+1] = {item, "unspecified"}
                        end
                    end
                end
                seenVisual[family][visual] = complete
            end
        end
    end
end

local function route(part, data)
    local id, kind, from, area, side = unpack(data)
    local boss = kind == "drop" and bosses[from]
    local text
    if boss then
        part.zone, part.boss = boss.zone, boss.name
        text = boss.name .. "  ·  " .. boss.zone
    elseif id == 284257 then
        text = "General Colbatann  ·  Winterspring"
    else
        local name = positive(from) and validName(KH.Adapter.WeaponSourceName(kind,from))
        text = L("weapons." .. kind)
        if name then text = text .. "  ·  " .. name end
        if positive(area) then
            local place = KH.Adapter.ZoneName(area)
            if place and not place:find(L("zone.category_prefix"),1,true) then text = text .. "  ·  " .. place end
        end
    end
    if side == 1 or side == 2 then text = text .. "  ·  " .. L(side == 1 and "weapons.alliance" or "weapons.horde") end
    return text
end

local function appearance(item)
    local api = C_TransmogCollection
    if not api or not api.GetItemInfo then return nil, nil, "unknown" end
    local ok, visual, source = pcall(api.GetItemInfo, item)
    if not ok or not positive(visual) then return nil, nil, "unknown" end
    if not positive(source) then source = nil end
    local known, owned = pcall(KH.Tabards.AppearanceState, item, visual, source)
    if not known or type(owned) ~= "boolean" then return visual, source, "unknown" end
    return visual, source, owned and "owned" or "missing"
end

local function weapon(data, visual, source, status)
    local item = data[1]
    local part = {item=item, weapon=true, visualID=visual, sourceID=source, status=status}
    if C_Item and C_Item.GetItemNameByID and
        (not C_Item.IsItemDataCachedByID or C_Item.IsItemDataCachedByID(item)) then
        part.name = validName(C_Item.GetItemNameByID(item))
    end
    part.name = part.name or names[item] or validName(KH.Adapter.ItemName(item)) or ("#" .. item)
    part.route = route(part,data)
    return part
end

-- Keep verified IDs in memory so All can merge visuals shared by types.
-- No item requests, names or Questie lookups are needed for counters.
local totals, visuals, overview = {}, {}, nil
function Looks.InvalidateCounts()
    totals, visuals, overview = {}, {}, nil
    Looks.revision = Looks.revision + 1
end

local function merged(a, b)
    if a == "owned" or b == "owned" then return "owned" end
    if a == "unknown" or b == "unknown" then return "unknown" end
    return "missing"
end

local function groups(family, countsOnly)
    local rows, byVisual, byItem = {}, {}, {}
    local function append(data)
        local visual, source, status = appearance(data[1])
        local row = byVisual[visual]
        if not row then
            row = {status="missing"}
            if not countsOnly then
                row.weapon, row.family, row.sources, row.visualID = true, family, {}, visual
            end
            rows[#rows+1] = row
            if visual then byVisual[visual] = row end
        end
        row.status = merged(row.status, status)
        if countsOnly then return end
        local part = weapon(data, visual, source, status)
        row.sources[#row.sources+1] = part
        byItem[part.item] = row
    end
    for _, data in ipairs(Looks.families[family].items) do append(data) end
    for _, data in ipairs(extras[family]) do append(data) end
    local counts = {owned=0, verified=0, unknown=0, items=#Looks.families[family].items + #extras[family]}
    for _, row in ipairs(rows) do
        if row.status == "unknown" then
            counts.unknown = counts.unknown + 1
        else
            counts.verified = counts.verified + 1
            if row.status == "owned" then counts.owned = counts.owned + 1 end
        end
    end
    local states = {}
    for id, row in pairs(byVisual) do states[id] = row.status end
    totals[family], visuals[family], overview = counts, states, nil
    return rows, byItem, counts
end

function Looks.Counts(family, cachedOnly)
    if not totals[family] and not cachedOnly then
        indexCatalog()
        discover(family)
        groups(family, true)
    end
    return totals[family]
end

-- Never mix weapon visuals with completed gear sets or report a partial
-- sum as final while the remaining types are being read.
function Looks.Overview()
    if overview then return overview end
    for i in ipairs(Looks.families) do if not totals[i] then return end end
    local unique = {}
    local counts = {owned=0, verified=0, unknown=0}
    for i, family in ipairs(visuals) do
        counts.unknown = counts.unknown + totals[i].unknown
        for id, status in pairs(family) do unique[id] = merged(unique[id],status) end
    end
    for _, status in pairs(unique) do
        if status ~= "unknown" then counts.verified = counts.verified + 1 end
        if status == "owned" then counts.owned = counts.owned + 1 end
    end
    overview = counts
    return overview
end

function Looks.Fraction(counts)
    if not counts then return "…" end
    return counts.verified > 0 and L("chronicle.fraction",counts.owned,counts.verified) or "—"
end

function Looks.Find(item)
    indexCatalog()
    local family = familyOf[item]
    if not family then return end
    local _, byItem = groups(family)
    local look = byItem[item]
    for _, part in ipairs(look.sources) do
        KH.GearSets.Request(part.item)
        if part.sourceID and not part.boss and C_TransmogCollection then
            local drops = safe(C_TransmogCollection.GetAppearanceSourceDrops, part.sourceID)
            if type(drops) == "table" then
                for _, drop in ipairs(drops) do
                    if type(drop) == "table" and validName(drop.instance) and validName(drop.encounter) then
                        part.route = drop.encounter .. "  ·  " .. drop.instance
                        part.boss, part.zone = drop.encounter, drop.instance
                        break
                    end
                end
            end
        end
    end
    return look
end

function Looks.List(onlyMissing, query, family, exactItem)
    family = family or 1
    indexCatalog()
    discover(family)
    local all, _, counts = groups(family)
    local rows = {}
    local term = lower((query or ""):match("^%s*(.-)%s*$"))
    for _, row in ipairs(all) do
        if not onlyMissing or row.status == "missing" then
            for _, part in ipairs(row.sources) do
                local haystack = part.name .. " " .. (names[part.item] or "") .. " #" .. part.item .. " " .. part.route
                if exactItem == part.item or (not exactItem and (term == "" or lower(haystack):find(term, 1, true))) then
                    row.item, row.name, row.group = part.item, part.name, part.route
                    if #row.sources > 1 then row.group = L("weapons.routes",#row.sources) .. "  ·  " .. row.group end
                    rows[#rows+1] = row
                    break
                end
            end
        end
    end
    return rows, counts
end

-- The Chronicle's All tab also searches the weapon catalog. A known ID
-- needs only its own family. For text, debounce typing and visit one type
-- per frame. Keep just the matching labels and item anchors for paging.
function Looks.SearchAll(query, missing, active, finished)
    indexCatalog()
    local term = lower(query:match("^%s*(.-)%s*$"))
    local item = tonumber(term:match("^#?(%d+)$"))
    local family = item and familyOf[item]
    local results, seen = {}, {}
    local function scan(i)
        local title = Looks.Title(i)
        local byType = lower(title):find(term,1,true)
        for _, row in ipairs(Looks.List(missing, byType and "" or term, i, item)) do
            if not seen[row.visualID] then
                if row.visualID then seen[row.visualID] = true end
                results[#results+1] = {weapon=true, item=row.item, name=row.name, status=row.status,
                    group=title .. "  ·  " .. row.group}
            end
        end
    end
    if family then
        scan(family)
        return results
    end
    local i = 1
    local function step()
        if not active() then return end
        scan(i)
        i = i + 1
        if i <= #Looks.families then C_Timer.After(0, step) else finished(results) end
    end
    C_Timer.After(.12, step)
end
