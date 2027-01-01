local addonName, KH = ...
local L = KH.Locale.Text
local eventFrame = CreateFrame("Frame")
local pending, queued, started = false, false, false
local reputationsDirty = false
local overallQueued, overallRunning, overallDirty = false, false, false
local overallSignature, lastOverallAt
local dungeonZone, dungeonLocationDirty
local alerts = KH.Celebrations
local characters, rosterDirty = KH.Characters, false

local function needsOverall()
    return rosterDirty or KH.UI.HasVisibleWindow() or alerts.NeedsScan()
end

local function refreshDungeonTracker(summary, snapshot)
    local ui = KH.UI
    if not snapshot.loaded or not (dungeonLocationDirty or ui.DungeonTrackerVisible()) then return end
    local area = KH.Adapter.CurrentDungeon()
    local entered = dungeonLocationDirty and area and area ~= dungeonZone
    if area ~= dungeonZone then KH.DungeonGuide.ClearBossDefeats(dungeonZone) end
    dungeonZone, dungeonLocationDirty = area, false
    ui.HideDungeonTrackerExcept(area)
    local autoOpen = entered and KH.settings.autoDungeonPlan
    if not area or not (autoOpen or ui.DungeonTrackerVisible()) then return end
    if not summary or summary.zoneID ~= area then
        local ok, instanceSummary = pcall(KH.Adapter.Scan, area, snapshot)
        if not ok or not instanceSummary then return end
        summary = instanceSummary
    end
    ui.ShowDungeonTracker(summary, snapshot, autoOpen)
end

function KH.QueueOverallRefresh(force)
    if not started or not needsOverall() then overallDirty = true; return end
    if overallRunning then overallDirty = true; return end
    if overallQueued then return end
    overallQueued = true
    local delay = force and 0 or math.max(.8, lastOverallAt and 3 - (GetTime() - lastOverallAt) or 0)
    C_Timer.After(delay, function()
        overallQueued = false
        if not needsOverall() then overallDirty = true; return end
        if InCombatLockdown() then overallDirty = true; pending = true; return end
        local ready, err = KH.Adapter.Ready()
        if not ready then KH.UI.UpdateOverall(nil, err); return end
        overallRunning, overallDirty = true, false
        local recording = rosterDirty
        rosterDirty = false
        KH.UI.SetOverallLoading()
        local function complete(summary, message)
            overallRunning = false
            if message == "combat" then
                rosterDirty = rosterDirty or recording
                overallDirty, pending = true, true
                local waitingMessage = not KH.UI.overallSummary and L("loading.after_combat") or nil
                KH.UI.UpdateOverall(KH.UI.overallSummary, waitingMessage)
                return
            end
            lastOverallAt = GetTime()
            if summary and (summary.ultraCompletionist == true) ~= (KronikaAzerothPreferences.ultraCompletionist == true) then
                rosterDirty = rosterDirty or recording
                KH.QueueOverallRefresh(true)
                return
            elseif summary then
                -- A later quest log update can supply the missing completion flags.
                if recording and not summary.loaded then rosterDirty = true end
                characters.Quests(summary)
                alerts.Quests(summary)
                -- A turn-in during this scan belongs to the next snapshot.
                if not rosterDirty then KH.Achievements.Quests(summary) end
                KH.UI.UpdateOverall(summary)
            else
                KH.lastError = tostring(message)
                KH.UI.UpdateOverall(nil, L("loading.read_error_debug"))
            end
            if overallDirty then KH.QueueOverallRefresh() end
        end
        local ok, message = pcall(KH.Adapter.ScanOverallAsync, complete)
        if not ok then complete(nil, tostring(message)) end
    end)
end

function KH.Refresh(forceOverall)
    if not started then return end
    if InCombatLockdown() then
        pending = true
        if not KH.UI.zoneReady then KH.UI.SetLoading(L("loading.first_after_combat")) end
        return
    end
    -- UnitLevel may still report the old value during PLAYER_LEVEL_UP.
    if (rosterDirty or dungeonLocationDirty or KH.UI.ChronicleVisible()) and characters.Identify() then
        KH.RecipeBook.Sync()
        -- Login may have happened in combat, before the character was identifiable.
        rosterDirty = true
        alerts.Prime()
    end
    local ready, err, state = KH.Adapter.Ready()
    if not ready then
        if state == "loading" then KH.UI.SetLoading(err) else KH.UI.Error(err) end
        KH.UI.UpdateOverall(nil, err)
        return
    end
    if KH.Statistics.LoadHistory() then
        rosterDirty = true
        KH.Achievements.History()
        if KH.UI.chronicle then KH.StatisticsPanel.Render(KH.UI.chronicle.statistics) end
    end
    KH.Rares.Start()
    local readOK, snapshot = pcall(KH.Adapter.Snapshot)
    if not readOK then
        KH.lastError = tostring(snapshot)
        KH.UI.Error(L("loading.log_error")); return
    end
    KH.Secrets.Sync(snapshot)
    if KH.RecipeBook.SetActive(snapshot.professions) then
        alerts.Collection("recipes", true)
        KH.UI.RefreshCollection("recipes")
    end
    if forceOverall or rosterDirty or overallSignature ~= snapshot.signature
        or (not overallRunning and not overallQueued and (overallDirty or not KH.UI.overallSummary)) then
        overallSignature = snapshot.signature
        KH.QueueOverallRefresh(forceOverall)
    end
    local zoneID = KH.settings.zoneID or KH.Adapter.CurrentZone()
    if not zoneID then
        -- A loaded database can still lack the player's current area. Allow
        -- manual selection only after verifying the zone index is readable.
        local map, message = KH.Adapter.Index()
        KH.UI.Error(map and L("loading.unrecognized_zone") or message, map ~= nil, snapshot)
        refreshDungeonTracker(nil, snapshot)
        return
    end
    local ok, summary, message = pcall(KH.Adapter.Scan, zoneID, snapshot)
    if not ok then
        KH.lastError = tostring(summary)
        KH.UI.Error(L("loading.questie_error"))
    elseif summary then
        if KH.settings.zoneID and #summary.rows == 0 and not KH.Adapter.IsDungeon(zoneID) then
            KH.settings.zoneID = nil
            KH.Refresh()
        else
            KH.UI.Update(summary, snapshot)
            refreshDungeonTracker(summary, snapshot)
        end
    else KH.UI.Error(message) end
end

function KH.QueueRefresh()
    if queued or not started then return end
    queued = true
    C_Timer.After(.8, function()
        queued = false
        if reputationsDirty and not InCombatLockdown() then
            reputationsDirty = false
            KH.Achievements.Reputations()
            KH.UI.RefreshReputations()
        end
        KH.UI.RefreshRaids()
        if needsOverall() or KH.UI.DungeonRunVisible() or KH.UI.DungeonTrackerVisible()
            or dungeonLocationDirty then KH.Refresh() end
    end)
end

local bookStatuses = {}

local function refreshLibrary()
    local changed
    for _, book in ipairs(KH.LibraryData.books) do
        local status = KH.Books.Status(book)
        if bookStatuses[book.item] ~= status then
            bookStatuses[book.item] = status
            changed = changed or {}
            changed[book.item] = true
        end
    end
    if changed then
        alerts.Collection("books")
        KH.Books.RefreshMap()
        KH.UI.RefreshLibrary(changed)
    end
end

local function init()
    if started then return end
    local hasCharacterSettings = type(KronikaHordySettings) == "table"
    local prefs = type(KronikaAzerothPreferences) == "table" and KronikaAzerothPreferences or {}
    KronikaAzerothPreferences = prefs
    KH.WhatsNew.Start(prefs, hasCharacterSettings or next(prefs) ~= nil)
    local hasLanguage = KH.Locale.Set(prefs.locale)
    if not hasLanguage then
        -- Character settings also exist after dismissing the first-run picker.
        -- Save the displayed language even if the player skips the prompt.
        if not KH.Locale.Set(GetLocale and GetLocale()) then KH.Locale.Set("enUS") end
        prefs.locale = KH.Locale.Current()
    end
    local s = hasCharacterSettings and KronikaHordySettings or {}
    KronikaHordySettings = s
    s.scale = type(s.scale) == "number" and math.max(KH.UI.MIN_SCALE, math.min(KH.UI.MAX_SCALE, s.scale)) or 1
    s.expanded = s.expanded == true; s.locked = s.locked == true
    if s.view ~= "overall" and s.view ~= "quests" and s.view ~= "books"
        and s.view ~= "companions" and s.view ~= "mounts" and s.view ~= "toys" and s.view ~= "recipes"
        and s.view ~= "tabards" and s.view ~= "keys" and s.view ~= "exploration" and s.view ~= "rares" and s.view ~= "flights"
        and s.view ~= "dungeons" and s.view ~= "raids" and s.view ~= "sets" then
        s.view = "zone"
    end
    if s.view ~= "zone" then s.expanded = true end
    s.visible = s.visible ~= false
    s.autoDungeonPlan = s.autoDungeonPlan ~= false
    -- Older installs wrote "missing" by default. Keep explicit choices
    -- and legacy hidden pins, which were never an automatic default.
    if s.bookMapMode ~= false and not (s.bookMapModeChosen and s.bookMapMode == "missing") then
        s.bookMapMode = "all"
    end
    if type(s.firstTurnIns) ~= "table" then s.firstTurnIns = {} end
    if type(s.cookingLearned) ~= "table" then s.cookingLearned, s.cookingScanned = nil, nil end
    if type(s.raidBank) ~= "table" then s.raidBank = nil end
    if type(s.zoneID) ~= "number" then s.zoneID = nil end
    local anchors = {CENTER=true,TOP=true,BOTTOM=true,LEFT=true,RIGHT=true,TOPLEFT=true,TOPRIGHT=true,BOTTOMLEFT=true,BOTTOMRIGHT=true}
    for _, key in ipairs({"position", "dungeonTrackerPosition", "chroniclePosition", "detailCardPosition"}) do
        local p = s[key]
        if type(p) ~= "table" or not anchors[p.point] or not anchors[p.relativePoint]
            or type(p.x) ~= "number" or type(p.y) ~= "number" then s[key] = nil end
    end
    KH.settings = s; started = true
    KH.BossJournal.Start()
    KH.Achievements.Bosses(true)
    KH.Statistics.Start()
    KH.Achievements.History()
    rosterDirty = characters.Identify()
    KH.RecipeBook.Start()
    KH.RecipeTooltip.Install()
    KH.DungeonKeys.Scan()
    KH.Flights.Start()
    KH.UI.Create()
    KH.Secrets.Start()
    KH.UI.RefreshMinimapButton()
    KH.LegacyExploration.Attach()
    refreshLibrary()
    local registered = false
    if Questie and Questie.API and type(Questie.API.RegisterOnReady) == "function" then
        registered = pcall(Questie.API.RegisterOnReady, function()
            KH.Refresh()
            if type(Questie.API.RegisterForQuestUpdates) == "function" then
                Questie.API.RegisterForQuestUpdates(function() KH.QueueRefresh() end)
            end
        end)
    end
    KH.Refresh()
    if not hasLanguage and not hasCharacterSettings then KH.UI.OpenLanguage(KH.UI.MaybeOpenCompletionMode)
    else KH.UI.MaybeOpenCompletionMode() end
    if not registered then
        local tries = 0
        local function retry()
            tries = tries + 1
            if KH.Adapter.Ready() then KH.Refresh()
            elseif tries < 30 then C_Timer.After(1, retry) end
        end
        C_Timer.After(1, retry)
    end
end

-- Register commands before event subscriptions so diagnostics remain reachable
-- even if a future client removes another event.
SLASH_FOREVERCOMPLETIONIST1 = "/fc"
SLASH_FOREVERCOMPLETIONIST2 = "/kh"
SLASH_FOREVERCOMPLETIONIST3 = "/kronika"
SLASH_FOREVERCOMPLETIONIST4 = "/aqc"
function KH.SetDungeonPlanAuto(enabled)
    KH.settings.autoDungeonPlan = enabled
    if not enabled then KH.UI.HideDungeonTrackerExcept(nil) end
    KH.UI.RefreshSettings()
end

function KH.UI.ToggleCompact()
    KH.settings.visible = not KH.UI.frame:IsShown()
    KH.UI.frame:SetShown(KH.settings.visible)
    if KH.settings.visible then
        KH.Refresh(); KH.UI.MaybeOpenCompletionMode(); KH.UI.RenderCollections()
    end
end

SlashCmdList.FOREVERCOMPLETIONIST = function(msg)
    if not started then init() end
    -- Locale-dependent string.lower can corrupt individual UTF-8 bytes in /fc broń.
    local command, value = string.match(msg or "", "^(%S*)%s*(.*)$")
    command = command:gsub("[A-Z]", string.lower):gsub("Ń","ń")
    value = value:gsub("[A-Z]", string.lower)
    if command == "reset" then
        KH.settings.position = nil; KH.settings.visible = true
        if KH.UI.ChronicleVisible() then KH.UI.chronicle:Hide() end
        KH.Chronicle.ResetPosition()
        KH.settings.detailCardPosition = nil
        local card = KH.UI.questCard
        if card then
            card:ClearAllPoints()
            card:SetPoint("CENTER")
        end
        KH.UI.SetScale(1)
        KH.UI.frame:ClearAllPoints(); KH.UI.frame:SetPoint("CENTER", UIParent, "CENTER", 370, 120)
        KH.UI.frame:Show(); KH.Refresh(); KH.UI.MaybeOpenCompletionMode()
    elseif command == "skala" or command == "scale" then
        local n = tonumber((value:gsub(",", ".")))
        if n and n >= KH.UI.MIN_SCALE and n <= KH.UI.MAX_SCALE then
            KH.UI.SetScale(n)
        else print(L("command.scale_help")) end
    elseif command == "strefa" or command == "zone" then KH.UI.OpenZones()
    elseif command == "secrets" or command == "sekrety" then KH.UI.OpenSecrets()
    elseif command == "stories" or command == "historie" then
        KH.UI.OpenStoryJournal(value)
    elseif command == "prep" or command == "wyprawa" then
        KH.UI.OpenPreparation(value:match("^%s*(.-)%s*$"))
    elseif command == "chronicle" or command == "kronika" then KH.UI.OpenChronicle()
    elseif command == "alts" or command == "characters" or command == "postacie" then characters.Open()
    elseif command == "ach" or command == "achievements" or command == "osiagniecia" then KH.AchievementPanel.Open()
    elseif command == "stats" or command == "statistics" or command == "statystyki" then KH.StatisticsPanel.Open()
    elseif command == "dungeon" or command == "dungeony" then
        if value == "auto" then
            KH.SetDungeonPlanAuto(not KH.settings.autoDungeonPlan)
            print(L(KH.settings.autoDungeonPlan and "guide.plan_auto_on" or "guide.plan_auto_off"))
        elseif value == "step" then
            if not KH.UI.OpenDungeonTracker() then print(L("guide.tracker_inside_only")) end
        else KH.UI.OpenDungeonShortcut() end
    elseif command == "auto" then KH.settings.zoneID = nil; KH.Refresh()
    elseif command == "raport" or command == "report" then KH.UI.Report()
    elseif command == "bug" or command == "blad" then KH.UI.OpenBugReport()
    elseif command == "books" or command == "ksiazki" then KH.UI.OpenBooks()
    elseif command == "pets" or command == "kompaniony" then KH.UI.ShowCompact("companions")
    elseif command == "mounts" or command == "wierzchowce" then KH.UI.ShowCompact("mounts")
    elseif command == "toys" or command == "zabawki" then KH.UI.ShowCompact("toys")
    elseif command == "professions" or command == "profesje" then
        KH.UI.ShowCompact("recipes")
        KH.UI.collections.recipes.showProfessions()
    elseif command == "recipes" or command == "przepisy" then KH.UI.ShowCompact("recipes")
    elseif command == "tabards" or command == "tabardy" then KH.UI.ShowCompact("tabards")
    elseif command == "sets" or command == "zestawy" then KH.UI.ShowCompact("sets")
    elseif command == "weapons" or command == "bron" or command == "broń" then KH.UI.OpenWeaponLooks()
    elseif command == "news" or command == "nowosci" then KH.WhatsNew.Show()
    elseif command == "keys" or command == "klucze" then KH.UI.ShowCompact("keys")
    elseif command == "explore" or command == "eksploracja" then KH.UI.ShowCompact("exploration")
    elseif command == "flights" or command == "fp" or command == "loty" then KH.UI.ShowCompact("flights")
    elseif command == "rares" or command == "rare" or command == "rzadkie" then KH.UI.ShowCompact("rares")
    elseif command == "raids" or command == "raid" or command == "rajdy" then KH.UI.OpenRaids()
    elseif command == "bosses" or command == "bossowie" or command == "journal" then KH.UI.OpenBossJournal()
    elseif command == "resets" or command == "resety" or command == "lockouts" then KH.UI.OpenBossJournal("resets")
    elseif command == "loot" or command == "lupy" or command == "łupy" then KH.UI.OpenBossJournal("loot")
    elseif command == "rep" or command == "reputations" or command == "reputacje" then
        KH.UI.OpenReputations(KH.UI.ChronicleVisible() and KH.UI.chronicle or nil)
    elseif command == "preview" then alerts.Preview(value == "ach")
    elseif command == "here" or command == "tutaj" then
        KH.Refresh()
        KH.UI.OpenZoneChecklist(KH.UI.summary)
    elseif command == "language" or command == "jezyk" then KH.UI.OpenLanguage()
    elseif command == "debug" then print(KH.displayName .. " · " .. (KH.lastError or L("command.no_errors")))
    elseif command == "help" or command == "pomoc" then
        print(L("command.help"))
    else
        KH.UI.ToggleCompact()
    end
end

local dirty, refreshQueued = {}, false
local function collectionChanged(view)
    if not started then return end
    if view == "sets" then KH.WeaponLooks.InvalidateCounts() end
    -- Keep journal callbacks synchronous while browsing a collection.
    -- Legacy criteria and wardrobe item data arrive in bursts. Refresh them once per batch.
    if view ~= "exploration" and view ~= "sets" and not InCombatLockdown() and KH.UI.HasVisibleWindow() then
        dirty[view] = nil
        alerts.Collection(view)
        KH.UI.RefreshCollection(view)
        if not next(dirty) then return end
    else
        dirty[view] = true
    end
    if refreshQueued or InCombatLockdown() then return end
    refreshQueued = true
    C_Timer.After(.35, function()
        refreshQueued = false
        if InCombatLockdown() then return end
        local batch = dirty
        dirty = {}
        for key in pairs(batch) do
            alerts.Collection(key)
            KH.UI.RefreshCollection(key)
        end
    end)
end

function KH.RaresChanged()
    collectionChanged("rares")
end

local recipesQueued = false
local function refreshRecipes()
    if not started or recipesQueued then return end
    recipesQueued = true
    C_Timer.After(.15, function()
        recipesQueued = false
        local changed = KH.RecipeBook.SetActive(KH.RecipeBook.PlayerSkills())
        KH.Cooking.Scan()
        alerts.Collection("recipes", changed)
        if KH.UI.ChronicleVisible() or KH.UI.collectionMenu:IsShown() or (KH.UI.questCard and KH.UI.questCard.refreshLoot and KH.UI.questCard:IsVisible())
            or (KH.settings.view == "recipes" and KH.UI.HasVisibleWindow()) then
            KH.UI.RefreshCollection("recipes")
        else KH.UI.RefreshChecklist() end
    end)
end

eventFrame:SetScript("OnEvent", function(_, event, ...)
    if started then KH.AltStorage.Event(event, ...) end
    if event == "UPDATE_FACTION" or event == "QUEST_TURNED_IN" or event == "QUEST_ACCEPTED"
        or event == "QUEST_REMOVED" or event == "PLAYER_ENTERING_WORLD" then reputationsDirty = true end
    if started and (event == "UPDATE_INSTANCE_INFO" or event == "PLAYER_REGEN_ENABLED"
        or event == "PLAYER_ENTERING_WORLD") then
        local frame = KH.UI.chronicle
        local page = frame and frame.album.panel.page
        if page and page.updateLockouts and page:IsVisible() then page.updateLockouts(event) end
    end
    if event == "PLAYER_LOGIN" then init()
    elseif event == "PLAYER_LOGOUT" then
        if started then characters.Identify() end
    elseif event == "ADDON_LOADED" then
        if started and ... == "Blizzard_WorldMap" then KH.Books.RefreshMap(); KH.Flights.RefreshMap()
        elseif ... == "Blizzard_LegacySystem" then KH.LegacyExploration.Attach() end
    elseif event == "TRADE_SKILL_SHOW" or event == "TRADE_SKILL_LIST_UPDATE" or event == "NEW_RECIPE_LEARNED" or event == "SPELLS_CHANGED" then
        if started and event == "SPELLS_CHANGED" then KH.UI.RefreshRaids() end
        if started and event == "NEW_RECIPE_LEARNED" then KH.Cooking.NoteLearned(...) end
        refreshRecipes()
    elseif event == "TAXIMAP_OPENED" then
        if started then
            local changed, first = KH.Flights.Scan()
            if changed then
                if first then alerts.Collection("flights", true) end
                collectionChanged("flights")
            end
        end
    elseif event == "PARTY_KILL" then
        if started then KH.Rares.OnKill(...) end
    elseif event == "PLAYER_TARGET_CHANGED" or event == "UPDATE_MOUSEOVER_UNIT" or event == "NAME_PLATE_UNIT_ADDED" then
        if started then
            KH.Rares.OnUnit(event == "PLAYER_TARGET_CHANGED" and "target" or event == "UPDATE_MOUSEOVER_UNIT" and "mouseover" or ...)
        end
    elseif event == "CRITERIA_UPDATE" then
        KH.Explorer.Invalidate()
        KH.LegacyExploration.Refresh()
        collectionChanged("exploration")
    elseif event == "PET_JOURNAL_LIST_UPDATE" or event == "NEW_PET_ADDED" then
        collectionChanged("companions")
    elseif event == "NEW_MOUNT_ADDED" then
        collectionChanged("mounts")
    elseif event == "QUEST_DATA_LOAD_RESULT" then
        if started then
            local id, success = ...
            KH.UI.RefreshQuestRewards(id, success == true)
        end
    elseif event == "ITEM_DATA_LOAD_RESULT" then
        local id, success = ...
        local tracked = KH.Tabards.OnItemData(id, success)
        if KH.GearSets.OnItemData(id) and success then collectionChanged("sets") end
        if started and success then
            KH.UI.RefreshQuestRewards(nil, false, id)
            if tracked then collectionChanged("tabards") end
        end
    elseif event == "TRANSMOG_COLLECTION_UPDATED" or event == "TRANSMOG_COLLECTION_SOURCE_ADDED"
        or event == "TRANSMOG_COLLECTION_SOURCE_REMOVED" then
        collectionChanged("tabards")
        collectionChanged("sets")
    elseif event == "TOYS_UPDATED" then
        collectionChanged("toys")
    elseif event == "PLAYER_ENTERING_WORLD" then
        KH.WeaponLooks.InvalidateCounts()
        dungeonLocationDirty = true
        if started then
            KH.WhatsNew.Schedule()
            if characters.Identify() then KH.RecipeBook.Sync(); rosterDirty = true end
            KH.Explorer.Invalidate()
            KH.Flights.Start()
            KH.Flights.RefreshMap()
            KH.DungeonKeys.Scan()
            KH.Secrets.Items(false)
            alerts.Prime()
            KH.Achievements.Reputations(true)
            refreshLibrary()
            if KH.UI.HasVisibleWindow() then
                KH.UI.RenderCollections()
                KH.UI.RefreshCollectionMenu()
                KH.Chronicle.RefreshCollections(KH.UI.chronicle)
            end
        end
        KH.QueueRefresh()
    elseif event == "ZONE_CHANGED_NEW_AREA" then
        dungeonLocationDirty = true
        if started and (KH.settings.view == "recipes" or KH.settings.view == "rares")
            and KH.UI.HasVisibleWindow() then KH.UI.RenderCollections() end
        KH.QueueRefresh()
    elseif event == "BAG_UPDATE_DELAYED" or event == "BANKFRAME_OPENED" or event == "BANKFRAME_CLOSED"
        or event == "PLAYERBANKSLOTS_CHANGED" or event == "PLAYER_EQUIPMENT_CHANGED" then
        if started then
            KH.RaidPrep.BankEvent(event)
            KH.UI.RefreshRaids()
            local changed = KH.DungeonKeys.Scan(event)
            if event ~= "PLAYER_EQUIPMENT_CHANGED" then KH.Secrets.Items(event == "BAG_UPDATE_DELAYED") end
            if changed then alerts.Collection("keys"); KH.UI.RefreshCollection("keys") end
            if event == "BAG_UPDATE_DELAYED" then KH.UI.RefreshBagSteps() end
            if event == "BAG_UPDATE_DELAYED" or event == "BANKFRAME_OPENED" then refreshLibrary() end
            if (event == "BAG_UPDATE_DELAYED" or changed) and (KH.UI.DungeonRunVisible() or KH.UI.DungeonTrackerVisible()) then
                KH.QueueRefresh()
            end
        end
    elseif event == "ENCOUNTER_END" or event == "BOSS_KILL" then
        local encounter, name, _, _, success = ...
        if started and (event == "BOSS_KILL" or success == 1 or success == true) then
            if KH.BossJournal.Record(encounter, name) then
                KH.Achievements.Bosses(false)
                KH.UI.RefreshBossJournal(true)
            end
            if KH.DungeonGuide.NoteBossDefeat(KH.Adapter.CurrentDungeon(), encounter) then KH.QueueRefresh() end
        end
    elseif event == "QUEST_TURNED_IN" then
        if started then
            KH.Statistics.TurnIn(...)
            alerts.NoteTurnIn(...)
            KH.Achievements.TurnIn(...)
            rosterDirty = true
        end
        KH.Adapter.NoteTurnIn(...)
        KH.Books.NoteTurnIn(...)
        if started then KH.Secrets.TurnIn(...) end
        if started and KH.DungeonKeys.Scan(event, ...) then
            alerts.Collection("keys")
            KH.UI.RefreshCollection("keys")
        end
        refreshLibrary()
        KH.QueueRefresh()
    elseif event == "PLAYER_REGEN_ENABLED" then
        KH.UI.RefreshBossJournal()
        KH.UI.RefreshRaids()
        if reputationsDirty then KH.QueueRefresh() end
        if next(dirty) then collectionChanged(next(dirty)) end
        if started then KH.Secrets.Sync(); alerts.Play(); KH.WhatsNew.Schedule() end
        if pending then pending = false; KH.QueueRefresh() end
        KH.Books.RefreshMap()
        KH.Flights.RefreshMap()
        KH.LegacyExploration.Attach()
    elseif event == "PLAYER_LEVEL_UP" or event == "UPDATE_FACTION" or event == "SKILL_LINES_CHANGED" then
        if event == "PLAYER_LEVEL_UP" and started then rosterDirty = true end
        if event == "SKILL_LINES_CHANGED" then refreshRecipes() end
        overallDirty = true; KH.QueueRefresh()
    else KH.QueueRefresh() end
end)
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:RegisterEvent("PLAYER_LOGOUT")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("CRITERIA_UPDATE")
eventFrame:RegisterEvent("BAG_UPDATE_DELAYED")
eventFrame:RegisterEvent("PET_JOURNAL_LIST_UPDATE")
eventFrame:RegisterEvent("NEW_PET_ADDED")
eventFrame:RegisterEvent("NEW_MOUNT_ADDED")
eventFrame:RegisterEvent("TOYS_UPDATED")
for _, event in ipairs({"BAG_UPDATE", "PLAYER_MONEY", "PLAYER_LEAVING_WORLD", "PLAYERBANKBAGSLOTS_CHANGED", "BANK_TABS_CHANGED",
    "TAXIMAP_OPENED", "PARTY_KILL", "PLAYER_TARGET_CHANGED", "UPDATE_MOUSEOVER_UNIT", "NAME_PLATE_UNIT_ADDED",
    "QUEST_DATA_LOAD_RESULT", "ITEM_DATA_LOAD_RESULT", "TRANSMOG_COLLECTION_UPDATED",
    "TRANSMOG_COLLECTION_SOURCE_ADDED", "TRANSMOG_COLLECTION_SOURCE_REMOVED"}) do
    pcall(eventFrame.RegisterEvent, eventFrame, event)
end
eventFrame:RegisterEvent("SPELLS_CHANGED")
eventFrame:RegisterEvent("TRADE_SKILL_LIST_UPDATE")
eventFrame:RegisterEvent("TRADE_SKILL_SHOW")
pcall(eventFrame.RegisterEvent, eventFrame, "NEW_RECIPE_LEARNED")
eventFrame:RegisterEvent("BANKFRAME_OPENED")
eventFrame:RegisterEvent("BANKFRAME_CLOSED")
eventFrame:RegisterEvent("PLAYERBANKSLOTS_CHANGED")
eventFrame:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
eventFrame:RegisterEvent("QUEST_TURNED_IN")
eventFrame:RegisterEvent("ENCOUNTER_END")
eventFrame:RegisterEvent("BOSS_KILL")
pcall(eventFrame.RegisterEvent, eventFrame, "UPDATE_INSTANCE_INFO")
eventFrame:RegisterEvent("QUEST_LOG_UPDATE")
eventFrame:RegisterEvent("QUEST_ACCEPTED")
eventFrame:RegisterEvent("QUEST_REMOVED")
-- QUEST_QUERY_COMPLETE is obsolete; the current client rejects registration.
-- Completed flags are reread on quest updates and when entering the world.
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:RegisterEvent("ZONE_CHANGED_NEW_AREA")
eventFrame:RegisterEvent("PLAYER_LEVEL_UP")
eventFrame:RegisterEvent("UPDATE_FACTION")
eventFrame:RegisterEvent("SKILL_LINES_CHANGED")
eventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
