local addonName, KH = ...

KH.displayName = C_AddOns and C_AddOns.GetAddOnMetadata and C_AddOns.GetAddOnMetadata(addonName, "Title")
    or "Forever Completionist"

local Locale = {}
KH.Locale = Locale

local bundles = KH.LocaleBundles
local active = "enUS"

function Locale.Set(code)
    if type(code) ~= "string" or not bundles[code] then return false end
    active = code
    return true
end

function Locale.Current()
    return active
end

function Locale.Text(key, ...)
    local text = bundles[active].strings[key] or bundles.enUS.strings[key] or key
    if select("#", ...) > 0 then return text:format(...) end
    return text
end

function Locale.Reason(reason)
    if not reason then return end
    local key = "reason." .. reason
    if bundles.enUS.strings[key] then return Locale.Text(key) end
end

function Locale.Languages()
    local languages = {}
    for code, bundle in pairs(bundles) do
        languages[#languages + 1] = {code = code, name = bundle.name}
    end
    table.sort(languages, function(a, b) return a.name < b.name end)
    return languages
end

function Locale.Content(section, key, polish)
    if active == "plPL" then return polish end
    local id = tostring(key)
    local catalog = bundles[active][section]
    local english = bundles.enUS[section]
    return (catalog and catalog[id]) or (english and english[id])
end

function Locale.QuestEntries(polish)
    if active == "plPL" then return polish end
    local quests = {}
    for id, entry in pairs(bundles.enUS.quests or {}) do quests[tonumber(id)] = entry end
    for id, entry in pairs(bundles[active].quests or {}) do quests[tonumber(id)] = entry end
    return quests
end

function Locale.Guide(section, key, original)
    if not original then return end
    local translated = Locale.Content(section, key, original)
    if not translated then return original, true end
    if translated == original then return original, false end
    local chapters = {}
    for i, chapter in ipairs(translated.chapters) do
        chapters[i] = {title = chapter.title, text = chapter.text,
            quests = original.chapters[i] and original.chapters[i].quests}
    end
    return {title = translated.title or original.title, chapters = chapters, sources = original.sources}, false
end
