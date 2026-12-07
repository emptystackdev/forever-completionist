local addonName, KH = ...
local L = KH.Locale.Text
local eventFrame = CreateFrame("Frame")
local pending, queued, started = false, false, false
local overallQueued, overallRunning, overallDirty = false, false, false
local overallSignature, lastOverallAt

function KH.QueueOverallRefresh(force)
    if not started or not KH.settings.visible then overallDirty = true; return end
    if overallRunning then overallDirty = true; return end
    if overallQueued then return end
    overallQueued = true
    local delay = force and 0 or math.max(.8, lastOverallAt and 3 - (GetTime() - lastOverallAt) or 0)
    C_Timer.After(delay, function()
        overallQueued = false
        if not KH.settings.visible then overallDirty = true; return end
        if InCombatLockdown() then overallDirty = true; pending = true; return end
        local ready, err = KH.Adapter.Ready()
        if not ready then KH.UI.UpdateOverall(nil, err); return end
        overallRunning, overallDirty = true, false
        KH.UI.SetOverallLoading()
        local function complete(summary, message)
            overallRunning = false
            if message == "combat" then
                overallDirty, pending = true, true
                local waitingMessage = not KH.UI.overallSummary and L("loading.after_combat") or nil
                KH.UI.UpdateOverall(KH.UI.overallSummary, waitingMessage)
                return
            end
            lastOverallAt = GetTime()
            if summary and (summary.ultraCompletionist == true) ~= (KronikaAzerothPreferences.ultraCompletionist == true) then
                KH.QueueOverallRefresh(true)
                return
            elseif summary then KH.UI.UpdateOverall(summary)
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
    local ready, err, state = KH.Adapter.Ready()
    if not ready then
        if state == "loading" then KH.UI.SetLoading(err) else KH.UI.Error(err) end
        KH.UI.UpdateOverall(nil, err)
        return
    end
    local readOK, snapshot = pcall(KH.Adapter.Snapshot)
    if not readOK then
        KH.lastError = tostring(snapshot)
        KH.UI.Error(L("loading.log_error")); return
    end
    if forceOverall or overallSignature ~= snapshot.signature
        or (not overallRunning and not overallQueued and (overallDirty or not KH.UI.overallSummary)) then
        overallSignature = snapshot.signature
        KH.QueueOverallRefresh(forceOverall)
    end
    local zoneID = KH.settings.zoneID or KH.Adapter.CurrentZone()
    if not zoneID then
        -- A loaded database can still lack the player's current area. Allow
        -- manual selection only after verifying the zone index is readable.
        local map, message = KH.Adapter.Index()
        KH.UI.Error(map and L("loading.unrecognized_zone") or message, map ~= nil)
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
            KH.UI.Update(summary)
        end
    else KH.UI.Error(message) end
end

function KH.QueueRefresh()
    if queued or not started then return end
    queued = true
    C_Timer.After(.8, function()
        queued = false
        if KH.settings.visible or KH.UI.DungeonRunVisible() then KH.Refresh() end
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
        KH.Books.RefreshMap()
        KH.UI.RefreshLibrary(changed)
    end
end

local function init()
    if started then return end
    local upgrading = type(KronikaHordySettings) == "table"
    local prefs = type(KronikaAzerothPreferences) == "table" and KronikaAzerothPreferences or {}
    KronikaAzerothPreferences = prefs
    local firstRun = not KH.Locale.Set(prefs.locale)
    if firstRun then
        local locale = upgrading and "plPL" or (GetLocale and GetLocale() or "enUS")
        if not KH.Locale.Set(locale) then KH.Locale.Set("enUS") end
        if upgrading then prefs.locale = "plPL" end
    end
    local s = type(KronikaHordySettings) == "table" and KronikaHordySettings or {}
    KronikaHordySettings = s
    s.scale = type(s.scale) == "number" and math.max(KH.UI.MIN_SCALE, math.min(KH.UI.MAX_SCALE, s.scale)) or 1
    s.expanded = s.expanded == true; s.locked = s.locked == true
    if s.view ~= "overall" and s.view ~= "quests" and s.view ~= "books"
        and s.view ~= "companions" and s.view ~= "mounts" and s.view ~= "toys" then s.view = "zone" end
    if s.view ~= "zone" then s.expanded = true end
    s.visible = s.visible ~= false
    -- Older installs saved "all" even when the player had not chosen it.
    if s.bookMapMode == nil or (s.bookMapMode == "all" and not s.bookMapModeChosen) then
        s.bookMapMode = "missing"
    end
    if type(s.firstTurnIns) ~= "table" then s.firstTurnIns = {} end
    if type(s.zoneID) ~= "number" then s.zoneID = nil end
    local p = s.position
    local anchors = {CENTER=true,TOP=true,BOTTOM=true,LEFT=true,RIGHT=true,TOPLEFT=true,TOPRIGHT=true,BOTTOMLEFT=true,BOTTOMRIGHT=true}
    if type(p) ~= "table" or not anchors[p.point] or not anchors[p.relativePoint] or type(p.x) ~= "number" or type(p.y) ~= "number" then s.position = nil end
    KH.settings = s; started = true
    KH.UI.Create()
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
    if firstRun and not upgrading then KH.UI.OpenLanguage(KH.UI.MaybeOpenCompletionMode)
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
SlashCmdList.FOREVERCOMPLETIONIST = function(msg)
    if not started then init() end
    msg = string.lower(msg or "")
    local command, value = string.match(msg, "^(%S*)%s*(.*)$")
    if command == "reset" then
        KH.settings.position = nil; KH.settings.scale = 1; KH.settings.visible = true
        KH.UI.frame:SetScale(1); KH.UI.frame:ClearAllPoints(); KH.UI.frame:SetPoint("CENTER", UIParent, "CENTER", 370, 120)
        KH.UI.frame:Show(); KH.Refresh(); KH.UI.MaybeOpenCompletionMode()
    elseif command == "skala" or command == "scale" then
        local n = tonumber((value:gsub(",", ".")))
        if n and n >= KH.UI.MIN_SCALE and n <= KH.UI.MAX_SCALE then
            KH.settings.scale = n
            KH.UI.frame:SetScale(n)
        else print(L("command.scale_help")) end
    elseif command == "strefa" or command == "zone" then KH.UI.OpenZones()
    elseif command == "auto" then KH.settings.zoneID = nil; KH.Refresh()
    elseif command == "raport" or command == "report" then KH.UI.Report()
    elseif command == "bug" or command == "blad" then KH.UI.OpenBugReport()
    elseif command == "books" or command == "ksiazki" then KH.UI.OpenBooks()
    elseif command == "pets" or command == "kompaniony" then KH.UI.ShowCollection("companions")
    elseif command == "mounts" or command == "wierzchowce" then KH.UI.ShowCollection("mounts")
    elseif command == "toys" or command == "zabawki" then KH.UI.ShowCollection("toys")
    elseif command == "language" or command == "jezyk" then KH.UI.OpenLanguage()
    elseif command == "debug" then print(KH.displayName .. " · " .. (KH.lastError or L("command.no_errors")))
    elseif command == "help" or command == "pomoc" then
        print(L("command.help"))
    else
        KH.settings.visible = not KH.UI.frame:IsShown()
        KH.UI.frame:SetShown(KH.settings.visible)
        if KH.settings.visible then
            KH.Refresh(); KH.UI.MaybeOpenCompletionMode(); KH.UI.RenderCollections()
        end
    end
end

eventFrame:SetScript("OnEvent", function(_, event, ...)
    if event == "PLAYER_LOGIN" then init()
    elseif event == "ADDON_LOADED" then
        if started and ... == "Blizzard_WorldMap" then KH.Books.RefreshMap()
        elseif ... == "Blizzard_LegacySystem" then KH.LegacyExploration.Attach() end
    elseif event == "CRITERIA_UPDATE" then
        KH.LegacyExploration.Refresh()
    elseif event == "PET_JOURNAL_LIST_UPDATE" or event == "NEW_PET_ADDED" then
        if started and KH.settings.visible then KH.UI.RefreshCollection("companions") end
    elseif event == "NEW_MOUNT_ADDED" then
        if started and KH.settings.visible then KH.UI.RefreshCollection("mounts") end
    elseif event == "TOYS_UPDATED" then
        if started and KH.settings.visible then KH.UI.RefreshCollection("toys") end
    elseif event == "PLAYER_ENTERING_WORLD" then
        if started then
            refreshLibrary()
            if KH.settings.visible then KH.UI.RenderCollections() end
        end
        KH.QueueRefresh()
    elseif event == "BAG_UPDATE_DELAYED" or event == "BANKFRAME_OPENED" then
        if started then refreshLibrary() end
    elseif event == "QUEST_TURNED_IN" then
        KH.Adapter.NoteTurnIn(...)
        KH.Books.NoteTurnIn(...)
        refreshLibrary()
        KH.QueueRefresh()
    elseif event == "PLAYER_REGEN_ENABLED" then
        if pending then pending = false; KH.QueueRefresh() end
        KH.Books.RefreshMap()
        KH.LegacyExploration.Attach()
    elseif event == "PLAYER_LEVEL_UP" or event == "UPDATE_FACTION" or event == "SKILL_LINES_CHANGED" then
        overallDirty = true; KH.QueueRefresh()
    else KH.QueueRefresh() end
end)
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("CRITERIA_UPDATE")
eventFrame:RegisterEvent("BAG_UPDATE_DELAYED")
eventFrame:RegisterEvent("PET_JOURNAL_LIST_UPDATE")
eventFrame:RegisterEvent("NEW_PET_ADDED")
eventFrame:RegisterEvent("NEW_MOUNT_ADDED")
eventFrame:RegisterEvent("TOYS_UPDATED")
eventFrame:RegisterEvent("BANKFRAME_OPENED")
eventFrame:RegisterEvent("QUEST_TURNED_IN")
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
