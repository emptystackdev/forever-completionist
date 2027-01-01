local count = 0
local function test(name, fn)
    local ok, err = pcall(fn)
    if not ok then error("FAIL " .. name .. ": " .. tostring(err)) end
    count = count + 1
    print("OK " .. name)
end
local function eq(a, b) assert(a == b, tostring(a) .. " ~= " .. tostring(b)) end
local KH = {}
assert(loadfile(ADDON_PATH .. "Core.lua"))("ForeverCompletionist", KH)
assert(loadfile(ADDON_PATH .. "LocaleData.lua"))("ForeverCompletionist", KH)
assert(loadfile(ADDON_PATH .. "Locale.lua"))("ForeverCompletionist", KH)
test("the addon starts in English before account settings load", function()
    eq(KH.Locale.Current(), "enUS")
end)
-- Adapter tests below use Polish strings before the first simulated login.
KronikaAzerothPreferences = {locale = "plPL", ultraCompletionist = false}
assert(KH.Locale.Set(KronikaAzerothPreferences.locale))
local function quest(id, completed, reason, extra)
    local q = {id=id, name="Quest "..id, completed=completed, reason=reason, level=20}
    for k,v in pairs(extra or {}) do q[k]=v end
    return q
end
test("active quest with false flag is in log, not completed", function()
    local s = KH.Core.Summarize({quest(1,false,"QUEST_LOG",{active=true})})
    eq(s.active,1); eq(s.done,0); eq(s.percent,0)
end)

test("ready quests stay unfinished until turn-in and sort before active quests",function()
    local q=quest(2,false,"QUEST_LOG",{active=true,readyForTurnIn=true})
    local s=KH.Core.Summarize({quest(1,false,"QUEST_LOG",{active=true}),q})
    eq(s.ready,1);eq(s.readyAll,1);eq(s.active,1);eq(s.done,0);eq(s.percent,0);eq(s.rows[1].id,2)
    eq(#KH.Core.Filter(s,"ready",""),1);eq(#KH.Core.Filter(s,"done",""),0)
    q.completed=true;s=KH.Core.Summarize({q});eq(s.ready,0);eq(s.done,1);eq(s.percent,100)
end)

test("Stormwind Library gives one Ultra completion even after accepting the exchange again", function()
    local q = quest(579, false, "AVAILABLE", {repeatable = true})
    eq(KH.Core.Summarize({q}).total, 0)
    q.firstTurnIn = KH.Core.firstTurnInQuests[579]
    eq(KH.Core.Summarize({q}).total, 1)
    eq(KH.Core.Summarize({q}).done, 0)
    q.firstTurnInDone, q.active = true, true
    local repeated = KH.Core.Summarize({q})
    eq(repeated.done, 1)
    eq(repeated.total, 1)
end)

test("ready filter includes optional and repeated quests without inflating completion",function()
    local s=KH.Core.Summarize({quest(1,false,"QUEST_LOG",{active=true,readyForTurnIn=true,breadcrumb=2}),
        quest(2,true,"QUEST_LOG",{active=true,readyForTurnIn=true,repeatable=true})})
    eq(s.readyAll,2);eq(s.ready,0);eq(s.done,0);eq(s.total,0)
    eq(#KH.Core.Filter(s,"ready",""),2)
end)

test("objective completion without a quest in the log is not ready for turn-in",function()
    local s=KH.Core.Summarize({quest(1,false,"AVAILABLE",{readyForTurnIn=true})})
    eq(s.readyAll,0);eq(s.available,1)
end)
test("only game completion can increment completed", function()
    local s=KH.Core.Summarize({quest(1,false,"COMPLETED"),quest(2,true,"NO_PREQUESTSINGLE")})
    eq(s.done,1);eq(s.unknown,1);eq(s.total,2);eq(s.percent,50)
end)
test("breadcrumbs and repeatables do not dilute the main percentage",function()
    local s=KH.Core.Summarize({quest(1,true,"COMPLETED"),quest(2,false,"AVAILABLE",{breadcrumb=3}),quest(3,false,"AVAILABLE",{repeatable=true})})
    eq(s.total,1);eq(s.percent,100);eq(s.optional,1);eq(s.repeatable,1)
end)
test("exclusive alternative is excluded, never completed",function()
    local s=KH.Core.Summarize({quest(1,false,"EXCLUSIVE_COMPLETED"),quest(2,true,"COMPLETED")})
    eq(s.done,1);eq(s.excluded,1);eq(s.total,1)
end)
test("high level and missing requirements remain in denominator",function()
    local s=KH.Core.Summarize({quest(1,true,"COMPLETED"),quest(2,false,"LEVEL_TOO_LOW"),quest(3,false,"NO_PREQUESTGROUP")})
    eq(s.total,3);eq(s.blocked,2);assert(s.percent<34)
end)
test("failed API is unknown, never a confirmed missing quest",function()
    local s=KH.Core.Summarize({quest(1,nil,"AVAILABLE")});eq(s.unknown,1);eq(s.available,0)
end)
test("unknown future Questie reason stays unknown",function()
    eq(KH.Core.Summarize({quest(1,false,"NEW_REASON")}).unknown,1)
end)
test("no data is not 100 percent",function() eq(KH.Core.Summarize({}).percent,nil) end)
test("duplicates cannot inflate totals",function()
    local s=KH.Core.Summarize({quest(1,true,"COMPLETED"),quest(1,true,"COMPLETED")});eq(s.done,1);eq(s.total,1)
end)
test("filtering by ID and text is literal, with extra groups separate",function()
    local s=KH.Core.Summarize({quest(1361,false,"AVAILABLE",{breadcrumb=1362}),quest(1362,false,"AVAILABLE")})
    eq(#KH.Core.Filter(s,"remaining","136"),1);eq(#KH.Core.Filter(s,"extra","1361"),1)
    eq(#KH.Core.Filter(s,"all","["),0)
end)
test("summary does not mutate shared data",function()
    local q=quest(1,true,"COMPLETED");KH.Core.Summarize({q});eq(q.status,nil);eq(q.group,nil)
end)

-- Strict subset of the native widget API. In particular, EditBox has no GetStringHeight.
local methods={}
local widgets, named, timers = {}, {}, {}
local function widget(kind, name)
    local w={kind=kind,name=name,scripts={},shown=true,text="",height=0,points={}}
    setmetatable(w,{__index=function(_,k)
        local fn=methods[k]
        if not fn and k:match("^[A-Z]") then error("Unmodelled widget API "..kind..":"..k) end
        return fn
    end})
    table.insert(widgets,w);if name then named[name]=w end;return w
end
for _,name in ipairs({"SetClampedToScreen","SetMovable","SetUserPlaced","RegisterForDrag","StopMovingOrSizing","StartMoving",
    "SetStatusBarTexture","SetStatusBarColor","SetMinMaxValues","SetAllPoints","SetColorTexture","SetAutoFocus","SetMaxLetters","SetHighlightTexture",
    "SetFontObject","SetJustifyH","SetWordWrap","SetMultiLine","SetCursorPosition","HighlightText","SetOwner","AddLine","UpdateScrollChildRect",
    "SetShadowColor","SetShadowOffset","SetJustifyV","SetTextInsets"}) do
    methods[name]=function() end
end
function methods:SetFrameStrata(value) self.strata=value end
function methods:GetFrameStrata() return self.strata or (self.parent and self.parent:GetFrameStrata()) or "MEDIUM" end
function methods:SetFrameLevel(value) self.frameLevel=value end
function methods:GetFrameLevel() return self.frameLevel or (self.parent and self.parent:GetFrameLevel()+1) or 0 end
function methods:EnableMouse(enabled) self.mouseEnabled=enabled end
function methods:SetScript(name,fn) self.scripts[name]=fn end
function methods:HookScript(name, callback)
    local original = self.scripts[name]
    self.scripts[name] = function(...)
        if original then original(...) end
        callback(...)
    end
end
function methods:RegisterEvent(name)
    if name == "QUEST_QUERY_COMPLETE" then error("Unknown event: " .. name) end
    self.events=self.events or {};self.events[name]=true
end
function methods:UnregisterEvent(event)
    if self.events then self.events[event]=nil end
end
function methods:IsMouseOver() return self.hovered == true end
function methods:RegisterUnitEvent(event, unit)
    self:RegisterEvent(event)
    self.unitFilters = self.unitFilters or {}
    self.unitFilters[event] = unit
end
function methods:SetSize(w,h)
    assert(type(w)=="number" and type(h)=="number", "SetSize requires numeric width and height")
    local changed=self.width~=w or self.height~=h
    self.width=w;self.height=h
    if changed and self.scripts.OnSizeChanged then self.scripts.OnSizeChanged(self,w,h) end
end
function methods:SetWidth(w) self.width=w end
function methods:GetWidth() return self.width end
function methods:GetHeight() return self.height end
function methods:SetHeight(h)
    local changed=self.height~=h;self.height=h
    if changed and self.scripts.OnSizeChanged then self.scripts.OnSizeChanged(self,self.width,h) end
end
function methods:SetPoint(...) local p={...};self.point=p;self.points[p[1]]=p end
function methods:GetPoint() return unpack(self.point or {"CENTER",UIParent,"CENTER",0,0}) end
function methods:ClearAllPoints() self.point=nil;self.points={};self.allPoints=false end
function methods:SetTexture(path) self.texture=path end
function methods:GetTexture() return self.texture end
function methods:SetTexCoord(...) self.uv={...} end
function methods:SetVertexColor(...) self.vertexColor={...} end
function methods:SetBlendMode(mode) self.blendMode=mode end
function methods:SetDesaturated(value) self.desaturated=value end
function methods:SetAlpha(a) assert(a>=0 and a<=1);self.alpha=a end
function methods:SetTextColor(...) self.textColor={...} end
function methods:SetJustifyH(value) self.justifyH=value end
function methods:SetWordWrap(value) self.wordWrap=value end
function methods:SetSpacing(value) self.spacing=value end
function methods:SetColorTexture(...) self.color={...} end
function methods:SetBackdrop(data) self.backdrop = data end
function methods:SetBackdropBorderColor(...) self.borderColor = {...} end
function methods:SetGradient(direction, first, last) self.gradient={direction,first,last} end
function methods:SetStatusBarTexture(path) self:GetStatusBarTexture():SetTexture(path) end
function methods:SetStatusBarColor(...) self.barColor={...} end
function methods:GetStatusBarTexture()
    if not self.fillTexture then self.fillTexture = self:CreateTexture(nil, "ARTWORK") end
    return self.fillTexture
end
function methods:SetAllPoints() self.allPoints=true end
function methods:SetScale(s) self.scale=s end
function methods:SetFontString(caption) self.caption=caption end
function methods:SetText(s)
    self.text=s
    if self.caption then self.caption:SetText(s) end
    if self.scripts.OnTextChanged then self.scripts.OnTextChanged(self,false) end
end
function methods:GetText() return self.text end
function methods:SetValue(v) self.value=v end
function methods:SetEnabled(v) self.enabled=v end
function methods:SetChecked(v) self.checked=v end
function methods:GetChecked() return self.checked end
function methods:SetShown(v) if v then self:Show() else self:Hide() end end
function methods:IsShown() return self.shown end
function methods:IsVisible() return self.shown and (not self.parent or self.parent:IsVisible()) end
function methods:Show() self.shown=true end
function methods:Hide()
    local shown=self.shown
    self.shown=false
    if shown and self.scripts.OnHide then self.scripts.OnHide(self) end
end
function methods:ClearFocus() self.focus=false end
function methods:SetFocus() self.focus=true end
function methods:GetUnboundedStringWidth()
    assert(self.kind == "FontString")
    local text = self.text:gsub("[\128-\191]", "")
    return #text * select(2, self:GetFont()) * .62
end
function methods:GetEffectiveScale() return self.scale or 1 end
function methods:ClearModel() self.displayID, self.creatureID, self.unit = nil, nil, nil end
function methods:SetUnit(unit, _, nativeForm)
    self.unit, self.nativeForm = unit, nativeForm
    if self.scripts.OnModelLoaded then self.scripts.OnModelLoaded(self) end
end
function methods:RefreshUnit() self.unitRefreshed = true end
function methods:SetDisplayInfo(id) self.displayID = id end
function methods:SetCreature(id) self.creatureID = id end
function methods:SetRotation(angle) self.previewAngle = angle end
function methods:SetPortraitZoom(zoom) self.portraitZoom = zoom end
function methods:SetCamDistanceScale(scale) self.distanceScale = scale end
function methods:EnableMouseWheel(enabled) self.mouseWheelEnabled = enabled end
function methods:GetFont()
    if self.fontObject then return self.fontObject:GetFont() end
    return self.font or "native-font", self.fontSize or 12, self.fontFlags or ""
end
function methods:SetFont(path,size,flags) self.font=path;self.fontSize=size;self.fontFlags=flags;return true end
function methods:CopyFontObject(source) self:SetFont(source:GetFont()) end
function methods:SetFontObject(font) self.fontObject=font end
function methods:GetNormalFontObject() return self.normalFont or GameFontNormal end
function methods:GetHighlightFontObject() return self.highlightFont or GameFontHighlight end
function methods:GetDisabledFontObject() return self.disabledFont or GameFontDisable end
function methods:SetNormalFontObject(font) self.normalFont=font end
function methods:SetHighlightFontObject(font) self.highlightFont=font end
function methods:SetDisabledFontObject(font) self.disabledFont=font end
function methods:SetOwner(owner) self.owner = owner end
function methods:IsOwned(owner) return self.owner == owner end
function methods:ClearLines() self.tipLines=0 end
function methods:NumLines() return self.tipLines or 0 end
function methods:AddLine(text)
    self.tipLines=(self.tipLines or 0)+1
    local name=self.name.."TextLeft"..self.tipLines
    _G[name]=widget("FontString",name);_G[name]:SetText(text)
end
function methods:GetNumLines() local _,n=self.text:gsub("\n","");return n+1 end
function methods:GetStringHeight()
    assert(self.kind=="FontString")
    local measure=(self.fontSize or 12)*.56
    local wrap=self.width and self.wordWrap~=false
    local count=0
    for line in (self.text.."\n"):gmatch("(.-)\n") do
        count=count+(wrap and math.max(1,math.ceil(#line*measure/self.width)) or 1)
    end
    return count*(self.fontSize or 12)+math.max(0,count-1)*(self.spacing or 0)
end
function methods:SetScrollChild(child) self.child=child end
function methods:SetVerticalScroll(offset) self.scrollOffset = offset end
function methods:GetVerticalScroll() return self.scrollOffset or 0 end
function methods:GetVerticalScrollRange()
    return self.child and math.max(0, self.child.height - self.height) or 0
end
function methods:CreateFontString(name,layer,font)
    local w=widget("FontString",name);w.parent=self;w.layer=layer
    w.fontSize=font and font:find("Small") and 10 or 12
    return w
end
function methods:CreateTexture(name,layer,_,sublevel)
    local w=widget("Texture",name);w.parent=self;w.layer=layer;w.sublevel=sublevel or 0;return w
end
function CreateFont(name) return widget("Font",name) end
function CreateColor(...) return {...} end
GameFontNormal=CreateFont("GameFontNormal")
GameFontHighlight=CreateFont("GameFontHighlight")
GameFontDisable=CreateFont("GameFontDisable")
function CreateFrame(kind,name,parent,template)
    local f=widget(kind,name);f.parent=parent;f.template=template
    if template=="BasicFrameTemplateWithInset" then f.TitleText=widget("FontString");f.CloseButton=widget("Button") end
    return f
end
UIParent=widget("Frame","UIParent");GameTooltip=widget("Frame","GameTooltip")
UIParent:SetSize(1600,900)
C_Timer={After=function(_,fn)table.insert(timers,fn)end}
local clock=0
function GetTime() return clock end
local function flush() clock=clock+1;local run=timers;timers={};for _,fn in ipairs(run) do fn() end end
local function drain() for _=1,100 do if #timers==0 then return end;flush() end;error("Timers did not settle") end
local inCombat=false
function InCombatLockdown() return inCombat end
function UnitName() return "Mira", "Paprotnik" end
function UnitNameUnmodified() return "Mira", "Paprotnik" end
function RegionalUniqueNamesEnabled() return true end
function GetRealmName() return "TestRealm" end
-- Standard test character has two trades, an empty slot, and Cooking.
function GetProfessions() return 164, 171, nil, 185 end
function GetProfessionInfo(index) return "Test skill", nil, 1, 75, 0, 0, index end
function GetRealZoneText() return "The Barrens" end
function IsShiftKeyDown() return false end
function date() return "2026-11-14 22:00" end
SlashCmdList={}
UISpecialFrames={}
local completedIDs={1}
local activeIDs={[2]=true}
local readyIDs={}
C_QuestLog={
    GetAllCompletedQuestIDs=function()return completedIDs end,
    IsQuestFlaggedCompleted=function(id)for _,v in ipairs(completedIDs)do if v==id then return true end end return false end,
    IsOnQuest=function(id)return activeIDs[id] or false end,
    IsComplete=function(id)return readyIDs[id] or false end,
    GetNumQuestLogEntries=function()return 2 end,
    GetInfo=function(i)if i==1 then return {isHeader=true} else return {questID=2} end end,
}
C_Map={GetAreaInfo=function(id)return ({[17]="The Barrens",[14]="Durotar",[8]="Swamp of Sorrows",[33]="Stranglethorn Vale",[978]="Zul'Farrak"})[id] end,GetBestMapForUnit=function()return 1413 end}
local data={
    [1]={name="Done",questLevel=10},[2]={name="Active",questLevel=20},
    [3]={name="Future",questLevel=30},[4]={name="Optional",questLevel=30,breadcrumbForQuestId=3},
    [5]={name="Alliance only",questLevel=10,requiredRaces=1},
    [6]={name="Another zone",questLevel=10},
}
local reasons={AVAILABLE=0,COMPLETED=1,QUEST_LOG=2,NO_PREQUESTSINGLE=7,LEVEL_TOO_LOW=26}
local qdb={DoableStates=reasons,
    QueryQuestSingle=function(id,key)return data[id] and data[id][key]end,
    IsDoableVerbose=function(id)return "test reason",true,id==1 and 1 or id==2 and 2 or id==3 and 26 or 0 end,
    IsRepeatable=function()return false end,
}
local zoneMap={[17]={[1]=true,[2]=true,[3]=true,[4]=true,[5]=true},[14]={[1]=true,[6]=true}}
local zoneDB={GetZonesWithQuests=function()return zoneMap end,GetAreaIdByName=function()return 17 end,GetParentZoneId=function()return nil end}
zoneDB.GetUiMapIdByAreaId=function(_,id) return ({[17]=1413,[14]=1411,[8]=1435,[33]=1434,[357]=1444,[440]=1446,[10]=1431,[12]=1429,[1519]=1453})[id] end
zoneDB.GetRelevantZones=function(map)
    -- Includes a raid, battleground and Forever dungeon to test real category semantics.
    local lookup={[2]={[17]="The Barrens",[14]="Durotar"},[9]={[16911]="The Drowned City",[2717]="Molten Core"},
        [10]={[2597]="Alterac Valley"},[11]={[-82]="Shaman"}}
    local result={}
    for category,entries in pairs(lookup) do
        result[category]={}
        for id,name in pairs(entries) do if map[id] then result[category][id]=name end end
    end
    return result
end
local modules={QuestieDB=qdb,ZoneDB=zoneDB,QuestiePlayer={HasRequiredRace=function(mask)return mask~=1 end,HasRequiredClass=function()return true end},QuestieJourneyUtils={}}
QuestieLoader={ImportModule=function(_,name)return modules[name] end}
Questie={IsForever=true,started=true,API={isReady=true,RegisterOnReady=function(fn)fn()end,RegisterForQuestUpdates=function(fn)Questie.callback=fn end}}
assert(loadfile(ADDON_PATH.."Reputations.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."QuestieAdapter.lua"))("ForeverCompletionist",KH)
test("adapter uses live flags and class/race filtering without changing database",function()
    local s=KH.Adapter.Scan(17);eq(s.total,3);eq(s.done,1);eq(s.active,1);eq(s.blocked,1);eq(s.optional,1)
    assert(zoneMap[17][5]);eq(data[1].completed,nil)
end)

test("Applejack Still is an Alliance repeatable even when the database marks it available to Horde", function()
    local id = 91736
    local oldFaction, oldRepeatable = UnitFactionGroup, qdb.IsRepeatable
    local faction = "Horde"
    UnitFactionGroup = function() return faction end
    qdb.IsRepeatable = function(questID) return questID == id or oldRepeatable(questID) end
    data[id] = {name = "Applejack Still", zoneOrSort = 12, questLevel = 1}

    local snapshot = KH.Adapter.Snapshot()
    local card = KH.Adapter.CardQuest(id, snapshot)
    eq(card.status, "excluded")
    eq(card.reason, "WRONG_RACE")
    faction = "Alliance"
    local summary = KH.Core.Summarize({KH.Adapter.ReadQuest(id, snapshot)})
    eq(summary.total, 0)
    eq(summary.repeatable, 1)
    eq(#KH.Core.Filter(summary, "remaining"), 0)
    eq(KH.Core.Filter(summary, "extra")[1].id, id)

    data[id], UnitFactionGroup, qdb.IsRepeatable = nil, oldFaction, oldRepeatable
end)

test("Valor weapon quests count only for Alliance despite the obsolete QuestieDB masks",function()
    local area, grant, silvia = 10, 79362, 79363
    local horde = {[area] = {[6] = true, [grant] = true, [silvia] = true}}
    local alliance = {[area] = {[6] = true}}
    local faction = "Horde"
    local getFaction, getZones, isDoable = UnitFactionGroup, zoneDB.GetZonesWithQuests, qdb.IsDoableVerbose
    local readItem, readNPC = qdb.QueryItemSingle, qdb.QueryNPCSingle
    local savedCompleted = completedIDs
    UnitFactionGroup = function(unit) eq(unit, "player"); return faction end
    zoneDB.GetZonesWithQuests = function() return faction == "Horde" and horde or alliance end
    data[grant] = {name = "Grant's Shield", zoneOrSort = area, requiredRaces = 162, requiredClasses = 64,
        startedBy = {{6176}}, finishedBy = {{268, 6176}}}
    data[silvia] = {name = "Silvia's Sword", zoneOrSort = area, requiredRaces = 162, requiredClasses = 64,
        startedBy = {{6176}}, finishedBy = {{268, 6176}}}
    reasons.WRONG_RACE = 99
    qdb.IsDoableVerbose = function(id, ...)
        if faction == "Alliance" and (id == grant or id == silvia) then return "Old race mask", true, reasons.WRONG_RACE end
        return isDoable(id, ...)
    end
    qdb.QueryItemSingle = function(id, key)
        if key == "name" then return ({[281147] = "Grant's Shield", [281145] = "Silvia's Sword"})[id] end
    end
    qdb.QueryNPCSingle = function(id, key)
        if key == "name" then return ({[268] = "Sirra Von'Indi", [6176] = "Bath'rah the Windwatcher"})[id] end
    end

    local isolated = {Core = KH.Core, Locale = KH.Locale}
    local function loadAdapter()
        assert(loadfile(ADDON_PATH.."QuestieAdapter.lua"))("ForeverCompletionist", isolated)
        return isolated.Adapter
    end
    local function scanOverall(adapter)
        local overall
        adapter.ScanOverallAsync(function(summary, err) assert(not err); overall = summary end)
        drain()
        return overall
    end

    local adapter = loadAdapter()
    local summary = adapter.Scan(area)
    eq(summary.total, 1)
    eq(#summary.rows, 1)
    eq(scanOverall(adapter).total, 1)
    for _, id in ipairs({grant, silvia}) do
        local card = adapter.CardQuest(id)
        eq(card.status, "excluded")
        eq(card.reason, "WRONG_RACE")
    end

    faction = "Alliance"
    completedIDs = {grant}
    adapter = loadAdapter()
    summary = adapter.Scan(area)
    eq(summary.total, 3)
    eq(summary.done, 1)
    eq(scanOverall(adapter).total, 3)
    eq(alliance[area][grant], nil)
    eq(adapter.CardQuest(grant).status, "done")
    eq(adapter.CardQuest(silvia).status, "unknown")
    for _, id in ipairs({grant, silvia}) do
        local details = adapter.Details(adapter.CardQuest(id))
        eq(#details.start, 1)
        eq(details.start[1], "Przedmiot · " .. data[id].name)
        eq(#details.finish, 1)
        eq(details.finish[1], "NPC · Sirra Von'Indi")
    end

    UnitFactionGroup, zoneDB.GetZonesWithQuests, qdb.IsDoableVerbose = getFaction, getZones, isDoable
    qdb.QueryItemSingle, qdb.QueryNPCSingle = readItem, readNPC
    data[grant], data[silvia], reasons.WRONG_RACE, completedIDs = nil, nil, nil, savedCompleted
end)

test("Drowned City appears even when Questie's zone index omits its quests",function()
    local dungeonKH = {Core = KH.Core, Locale = KH.Locale}
    assert(loadfile(ADDON_PATH.."QuestieAdapter.lua"))("ForeverCompletionist", dungeonKH)
    local quests = {
        [95775] = "The Drowned City", [95776] = "The Only Good Brinescale...",
        [95789] = "Shady Saltseers", [95791] = "The Saltseer Captain", [96774] = "Ancient Gurubashi Idol",
    }
    for id, name in pairs(quests) do data[id] = {name = name, zoneOrSort = 0} end
    data[95787] = {name = "Take Two With Water", requiredRaces = 1}
    data[95788] = {name = "Magics of the Drowned City", requiredRaces = 1}
    local source = {
        [33] = {[1] = true, [2464] = true, [95791] = true},
        [215] = {[6] = true},
    }
    local getZones = zoneDB.GetZonesWithQuests
    zoneDB.GetZonesWithQuests = function() return source end
    local instanceInfo = GetInstanceInfo
    GetInstanceInfo = function() return "Localized dungeon", "party", 1, "", 5, nil, nil, 2970 end

    local adapter = dungeonKH.Adapter
    eq(adapter.CurrentZone(), 16550)
    eq(adapter.Scan(33).total, 1)
    eq(adapter.Scan(215).total, 1)
    local dungeon = adapter.Scan(16550)
    eq(dungeon.total, 5)
    for _, row in ipairs(dungeon.rows) do eq(adapter.QuestZone(row), "The Drowned City") end
    local overall
    adapter.ScanOverallAsync(function(summary, err) assert(not err); overall = summary end)
    drain()
    eq(overall.total, 7)
    eq(overall.zones[3].category, "dungeons")
    eq(overall.zones[3].zoneName, "The Drowned City")
    eq(overall.zones[3].total, 5)
    eq(source[33][95791], true)
    eq(source[16550], nil)

    zoneDB.GetZonesWithQuests = getZones
    GetInstanceInfo = instanceInfo
    for id in pairs(quests) do data[id] = nil end
    data[95787], data[95788] = nil, nil
end)

test("Shaper's Terrace objectives move to the dungeon without moving other Un'Goro quests", function()
    local dungeonKH = {Core = KH.Core, Locale = KH.Locale}
    assert(loadfile(ADDON_PATH.."QuestieAdapter.lua"))("ForeverCompletionist", dungeonKH)
    local area, exterior, ungoro = 16667, 16985, 490
    local questIDs = {95790, 95924, 95925, 95926, 95928, 97049}
    local source = {[exterior] = {}, [ungoro] = {[1] = true, [95924] = true}}
    for _, id in ipairs(questIDs) do
        data[id] = {name = "Terrace objective " .. id, zoneOrSort = exterior}
        source[exterior][id] = true
    end
    local getZones, instanceInfo = zoneDB.GetZonesWithQuests, GetInstanceInfo
    zoneDB.GetZonesWithQuests = function() return source end
    GetInstanceInfo = function() return "Localized dungeon", "party", 1, "", 5, nil, nil, 3001 end
    local adapter = dungeonKH.Adapter
    eq(adapter.CurrentZone(), area)
    eq(adapter.Scan(ungoro).total, 1)
    eq(adapter.Scan(exterior).total, 0)
    eq(adapter.Scan(area).total, #questIDs)
    local overall
    adapter.ScanOverallAsync(function(summary, err) assert(not err); overall = summary end)
    drain()
    eq(overall.total, 7)
    eq(overall.zones[2].category, "dungeons")
    eq(adapter.QuestZone(adapter.CardQuest(95924)), "The Shaper's Terrace")
    eq(source[ungoro][95924], true)
    zoneDB.GetZonesWithQuests, GetInstanceInfo = getZones, instanceInfo
    for _, id in ipairs(questIDs) do data[id] = nil end
end)

test("Krol'dok placeholder escorts are omitted unless the game records real progress", function()
    local dungeonKH = {Core = KH.Core, Locale = KH.Locale}
    assert(loadfile(ADDON_PATH.."QuestieAdapter.lua"))("ForeverCompletionist", dungeonKH)
    local area, placeholder, playable = 16842, 95056, 94972
    zoneMap[area] = {[placeholder] = true, [playable] = true}
    data[placeholder] = {name = "Krol'dok No More!", zoneOrSort = area}
    data[playable] = {name = "A Token of Vengeance", zoneOrSort = area}
    local adapter = dungeonKH.Adapter
    eq(adapter.Scan(area).total, 1)
    eq(adapter.CardQuest(placeholder).status, "excluded")
    activeIDs[placeholder] = true
    eq(adapter.Scan(area).total, 2)
    activeIDs[placeholder] = nil
    data[placeholder], data[playable], zoneMap[area] = nil, nil, nil
end)

test("Riverglades includes both Gelinda quests even when Questie omits one from its zone index",function()
    local area, clearEmOut, proofOfProfit, otherFaction = 16591, 95792, 95934, 95472
    local source = {[area] = {[proofOfProfit] = true}}
    local getZones, savedCompleted = zoneDB.GetZonesWithQuests, completedIDs
    zoneDB.GetZonesWithQuests = function() return source end
    data[clearEmOut] = {name = "Clear 'em Out", zoneOrSort = 0}
    data[proofOfProfit] = {name = "Proof of Profit", zoneOrSort = area}
    data[otherFaction] = {name = "Consolation Prize", requiredRaces = 1, zoneOrSort = 0}
    completedIDs = {clearEmOut, proofOfProfit, otherFaction}

    local isolated = {Core = KH.Core, Locale = KH.Locale}
    assert(loadfile(ADDON_PATH.."QuestieAdapter.lua"))("ForeverCompletionist", isolated)
    local adapter = isolated.Adapter
    local zone = adapter.Scan(area)
    eq(zone.total, 2)
    eq(zone.done, 2)
    eq(adapter.CardQuest(clearEmOut).zoneOrSort, area)
    eq(adapter.Index()[area][otherFaction], nil)
    eq(source[area][clearEmOut], nil)

    local overall
    adapter.ScanOverallAsync(function(summary, err) assert(not err); overall = summary end)
    drain()
    eq(overall.total, 2)
    eq(overall.done, 2)

    zoneDB.GetZonesWithQuests, completedIDs = getZones, savedCompleted
    data[clearEmOut], data[proofOfProfit], data[otherFaction] = nil, nil, nil
end)

test("Partially Digested Collar counts in Shen'dralas when Questie omits its category",function()
    local id, area = 93568, 16651
    local source = {[area] = {[6] = true}}
    local getZones, savedCompleted = zoneDB.GetZonesWithQuests, completedIDs
    zoneDB.GetZonesWithQuests = function() return source end
    data[id] = {name = "Partially Digested Collar", zoneOrSort = 0}

    local isolated = {Core = KH.Core, Locale = KH.Locale, QuestLore = {[id] = {description = "Collar lore"}}}
    assert(loadfile(ADDON_PATH.."QuestieAdapter.lua"))("ForeverCompletionist", isolated)
    local adapter = isolated.Adapter
    activeIDs[id], readyIDs[id] = true, true
    local zone = adapter.Scan(area)
    local ready = KH.Core.Filter(zone, "ready", tostring(id))
    eq(zone.total, 2)
    eq(#ready, 1)
    eq(ready[1].zoneOrSort, area)
    eq(adapter.CardQuest(id).zoneOrSort, area)
    eq(adapter.QuestLoreCounts()[area], 1)
    eq(source[area][id], nil)

    activeIDs[id], readyIDs[id] = nil, nil
    completedIDs = {id}
    local overall
    adapter.ScanOverallAsync(function(summary, err) assert(not err); overall = summary end)
    drain()
    eq(overall.total, 2)
    eq(overall.done, 1)
    eq(overall.zones[1].done, 1)

    zoneDB.GetZonesWithQuests, completedIDs = getZones, savedCompleted
    data[id] = nil
end)

test("Outcast Necromancers uses the Horde character's game progress despite Questie's race mask",function()
    local id, area = 92846, 16651
    data[id] = {name = "Outcast Necromancers", requiredRaces = 1, zoneOrSort = area}
    local source = {[area] = {[6] = true}}
    local getZones, isDoable = zoneDB.GetZonesWithQuests, qdb.IsDoableVerbose
    local savedCompleted = completedIDs
    zoneDB.GetZonesWithQuests = function() return source end
    reasons.WRONG_RACE = 99
    qdb.IsDoableVerbose = function(questID, ...)
        if questID == id then return "Faction requirement", true, reasons.WRONG_RACE end
        return isDoable(questID, ...)
    end

    local isolated = {Core = KH.Core, Locale = KH.Locale}
    assert(loadfile(ADDON_PATH.."QuestieAdapter.lua"))("ForeverCompletionist", isolated)
    local adapter = isolated.Adapter
    local function status(filter)
        local rows = KH.Core.Filter(adapter.Scan(area), filter, tostring(id))
        eq(#rows, 1)
        return rows[1].status
    end
    eq(status("remaining"), "unknown")
    activeIDs[id] = true
    eq(status("remaining"), "active")
    readyIDs[id] = true
    eq(status("ready"), "ready")
    activeIDs[id], readyIDs[id] = nil, nil
    completedIDs = {id}

    assert(loadfile(ADDON_PATH.."QuestieAdapter.lua"))("ForeverCompletionist", isolated)
    adapter = isolated.Adapter
    eq(status("done"), "done")
    local overall
    adapter.ScanOverallAsync(function(summary, err) assert(not err); overall = summary end)
    drain()
    eq(overall.total, 2)
    eq(overall.done, 1)
    eq(overall.zones[1].zoneID, area)
    eq(source[area][id], nil)

    data[id], reasons.WRONG_RACE = nil, nil
    completedIDs = savedCompleted
    zoneDB.GetZonesWithQuests, qdb.IsDoableVerbose = getZones, isDoable
end)

test("missed Valik is excluded after Infiltration is turned in",function()
    local savedCompleted = completedIDs
    data[535] = {name="Valik",questLevel=34}
    zoneMap[36] = {[6]=true,[535]=true}
    completedIDs = {1,6}
    activeIDs[533] = true
    local before = KH.Adapter.Scan(36)
    eq(before.total,2);eq(before.excluded,0);eq(before.percent,50)

    activeIDs[533] = nil
    completedIDs = {1,6,533}
    local after = KH.Adapter.Scan(36)
    eq(after.total,1);eq(after.done,1);eq(after.percent,100)
    eq(#KH.Core.Filter(after,"remaining","535"),0)
    local missed = KH.Core.Filter(after,"extra","535")[1]
    eq(missed.status,"excluded");eq(missed.completed,false)
    assert(missed.explanation:find("Infiltration",1,true))

    local overall
    KH.Adapter.ScanOverallAsync(function(summary,err)assert(not err);overall=summary end);drain()
    eq(overall.total,4);eq(overall.excluded,1)

    activeIDs[535] = true
    eq(KH.Core.Classify(KH.Adapter.ReadQuest(535,KH.Adapter.Snapshot())),"active")
    activeIDs[535] = nil
    completedIDs = {1,6,533,535}
    local finished = KH.Adapter.Scan(36)
    eq(finished.done,2);eq(finished.total,2);eq(finished.excluded,0)

    data[535], zoneMap[36], completedIDs = nil, nil, savedCompleted
end)

test("adapter distinguishes ready, unfinished and failed objective results",function()
    for _,state in ipairs({true,1,false,0,-1}) do
        readyIDs[2]=state
        local q=KH.Adapter.ReadQuest(2,KH.Adapter.Snapshot())
        eq(q.readyForTurnIn,state==true or state==1);eq(q.completed,false)
    end
    readyIDs[2]=nil;readyIDs[4]=true
    eq(KH.Adapter.ReadQuest(4,KH.Adapter.Snapshot()).readyForTurnIn,false);readyIDs[4]=nil
    local fn=C_QuestLog.IsComplete;C_QuestLog.IsComplete=function()error("API unavailable")end
    eq(KH.Adapter.ReadQuest(2,KH.Adapter.Snapshot()).readyForTurnIn,false);C_QuestLog.IsComplete=fn
end)
test("turn-in event bridges API update lag",function()
    KH.Adapter.NoteTurnIn(3);eq(KH.Adapter.Scan(17).done,2)
end)
test("missing completion APIs retain unknown states",function()
    local all,flag=C_QuestLog.GetAllCompletedQuestIDs,C_QuestLog.IsQuestFlaggedCompleted
    C_QuestLog.GetAllCompletedQuestIDs=function()error("offline")end;C_QuestLog.IsQuestFlaggedCompleted=nil
    local q=KH.Adapter.ReadQuest(4,KH.Adapter.Snapshot());eq(q.completed,nil)
    C_QuestLog.GetAllCompletedQuestIDs=all;C_QuestLog.IsQuestFlaggedCompleted=flag
end)
test("other game flavors are rejected",function()
    Questie.IsForever=false;eq(KH.Adapter.Ready(),false);Questie.IsForever=true
end)

test("zones without quests are absent from browsing, while repeatables and dungeon guides remain", function()
    local getZones, repeatable = zoneDB.GetZonesWithQuests, qdb.IsRepeatable
    zoneDB.GetZonesWithQuests = function()
        return {[12] = {[5] = true}, [14] = {[6] = true}, [2717] = {}}
    end
    qdb.IsRepeatable = function(id) return id == 6 or repeatable(id) end
    local isolated = {Core = KH.Core, Locale = KH.Locale}
    assert(loadfile(ADDON_PATH.."QuestieAdapter.lua"))("ForeverCompletionist", isolated)
    local adapter = isolated.Adapter

    local function verify(list)
        local found = {}
        for _, zone in ipairs(list) do found[zone.id] = true end
        eq(found[12], nil)
        eq(found[14], true)
        eq(found[2717], true)
    end
    verify(adapter.ZoneList())
    local overall
    adapter.ScanOverallAsync(function(summary, err) assert(not err); overall = summary end)
    drain()
    eq(#overall.zones, 2)
    verify(adapter.ZoneList(overall))
    eq(adapter.Scan(12).total, 0)
    eq(adapter.Scan(14).repeatable, 1)
    zoneDB.GetZonesWithQuests, qdb.IsRepeatable = getZones, repeatable
end)

test("overall scan counts each quest once across all zones using the same exclusions",function()
    local summary
    KH.Adapter.ScanOverallAsync(function(s,err)assert(not err);summary=s end)
    eq(summary,nil);drain()
    eq(summary.total,4);eq(summary.done,2);eq(summary.optional,1);eq(summary.percent,50)
    eq(KH.Adapter.Scan(17).total,3)
end)

test("overall scan yields in bounded batches and stops when combat starts",function()
    for id=1000,1050 do data[id]={name="Batch "..id,questLevel=20};zoneMap[14][id]=true end
    local read=KH.Adapter.ReadQuest;local calls=0
    KH.Adapter.ReadQuest=function(...)calls=calls+1;return read(...)end
    local result,message
    KH.Adapter.ScanOverallAsync(function(s,err)result=s;message=err end)
    flush();eq(calls,40);eq(result,nil);eq(message,nil)
    inCombat=true;flush();eq(calls,40);eq(result,nil);eq(message,"combat")
    inCombat=false;KH.Adapter.ReadQuest=read
    for id=1000,1050 do data[id]=nil;zoneMap[14][id]=nil end
end)

test("overall scan reports database errors rather than publishing a partial percentage",function()
    local read=KH.Adapter.ReadQuest
    KH.Adapter.ReadQuest=function()error("database failure")end
    local result,message
    KH.Adapter.ScanOverallAsync(function(s,err)result=s;message=err end)
    drain();eq(result,nil);assert(message:find("database failure",1,true))
    KH.Adapter.ReadQuest=read
end)
assert(loadfile(ADDON_PATH.."Skin.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."QuestLore.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."QuestNotes.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."ZoneLore.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."QuestStories.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."Compendium.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."BookData.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."Books.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."BookMap.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."CompanionData.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."Companions.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."MountData.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."Mounts.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."Toys.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."Tabards.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."GearSetData.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."GearSets.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."WeaponData.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."WeaponLooks.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."DungeonKeys.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."NextStep.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."QuestRewardData.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."QuestRewards.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."CookingData.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."ProfessionData.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."RecipeBook.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."RecipeTooltip.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."Cooking.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."DungeonRunStages.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."DungeonGuide.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."QuestProgress.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."RaidPrep.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."UI.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."StoryJournal.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."RaidCards.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."BossJournal.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."BossData.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."BossLoot.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."BossCards.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."InstanceLockouts.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."GearCards.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."WhatsNew.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."Chronicle.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."AchievementAlbum.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."AltStorage.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."AltPanels.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."Characters.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."StatisticsHistory.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."Statistics.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."StatisticsPanel.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."ExplorationData.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."FlightData.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."Flights.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."FlightMap.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."Explorer.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."Rares.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."LegacyExploration.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."Celebrations.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."Secrets.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."AchievementCatalog.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."Achievements.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."AchievementPanel.lua"))("ForeverCompletionist",KH)
assert(loadfile(ADDON_PATH.."Main.lua"))("ForeverCompletionist",KH)
test("slash commands register when obsolete quest event is rejected",function()
    eq(SLASH_FOREVERCOMPLETIONIST1,"/fc");eq(SLASH_FOREVERCOMPLETIONIST2,"/kh");eq(SLASH_FOREVERCOMPLETIONIST3,"/kronika")
    eq(SLASH_FOREVERCOMPLETIONIST4,"/aqc")
    eq(type(SlashCmdList.FOREVERCOMPLETIONIST),"function")
end)
local addonSlash = SlashCmdList.FOREVERCOMPLETIONIST
local events
for _,w in ipairs(widgets)do if w.events and w.events.PLAYER_LOGIN then events=w end end
local function event(name,...) events.scripts.OnEvent(events,name,...) end
test("login creates skinned collapsed panel and renders real snapshot",function()
    event("PLAYER_LOGIN");eq(KH.UI.frame.height,382)
    assert(KH.UI.progress.text:find("2 / 3",1,true));eq(KH.UI.details.shown,false)
end)

test("overall bar is independent of zone selection and updates asynchronously",function()
    eq(KH.UI.overallSummary,nil);eq(KH.UI.overallStats.readyAll.text,"Do oddania: —");drain()
    eq(KH.UI.zoneHeading.text,"Strefa");eq(KH.UI.overallHeading.text,"Postęp postaci")
    eq(KH.UI.overallSummary.total,4);eq(KH.UI.overallSummary.done,2)
    eq(KH.UI.overallBar.value,.5);assert(KH.UI.overallProgress.text:find("2 / 4",1,true))
    for channel,color in ipairs(KH.UI.bar.barColor) do eq(KH.UI.overallBar.barColor[channel],color) end
    eq(KH.UI.zoneStats.available.text,"Dostępne: 0");eq(KH.UI.overallStats.available.text,"Dostępne: 1")
    KH.settings.zoneID=14;KH.Refresh();drain()
    eq(KH.UI.summary.total,2);eq(KH.UI.overallSummary.total,4)
    eq(KH.UI.zoneStats.activeAll.text,"W toku: 0");eq(KH.UI.overallStats.activeAll.text,"W toku: 1")
    eq(KH.UI.listHeading.text,"Questy strefy: Durotar")
    KH.settings.zoneID=nil;KH.Refresh();drain()
end)

test("ordinary unchanged quest log updates reuse the overall result",function()
    local scan=KH.Adapter.ScanOverallAsync;local calls=0
    KH.Adapter.ScanOverallAsync=function(...)calls=calls+1;return scan(...)end
    event("QUEST_LOG_UPDATE");drain();KH.Refresh();drain();eq(calls,0)
    KH.Adapter.ScanOverallAsync=scan
end)

test("background scan preserves every displayed overall value until the new result",function()
    drain()
    local ui=KH.UI
    local text,extras,value,summary=ui.overallProgress.text,ui.overallExtras.text,ui.overallBar.value,ui.overallSummary
    local stats={}
    for key,label in pairs(ui.overallStats) do stats[key]=label.text end
    table.insert(completedIDs,6)
    KH.Refresh(true);flush()
    eq(ui.overallLoading,true);eq(ui.overallSummary,summary)
    for _=1,3 do
        ui.RenderOverall()
        eq(ui.overallProgress.text,text);eq(ui.overallExtras.text,extras);eq(ui.overallBar.value,value)
        for key,label in pairs(ui.overallStats) do eq(label.text,stats[key]) end
    end
    drain()
    eq(ui.overallSummary.done,3);eq(ui.overallBar.value,.75)
    assert(ui.overallProgress.text:find("3 / 4",1,true));eq(ui.overallLoading,false)
    table.remove(completedIDs);KH.Refresh(true);drain()
end)

test("initial scan and real errors remain visible while empty results refresh silently",function()
    local ui=KH.UI
    local saved=ui.overallSummary
    ui.UpdateOverall(nil);ui.SetOverallLoading()
    eq(ui.overallProgress.text,"Obliczanie…");eq(ui.overallBar.value,0)
    ui.UpdateOverall(KH.Core.Summarize({}))
    local text,extras=ui.overallProgress.text,ui.overallExtras.text
    ui.SetOverallLoading()
    eq(ui.overallProgress.text,text);eq(ui.overallExtras.text,extras)
    ui.UpdateOverall(nil,"Błąd odczytu — /fc debug")
    eq(ui.overallProgress.text,"Błąd odczytu — /fc debug");eq(ui.overallStats.activeAll.text,"W toku: —")
    ui.UpdateOverall(saved)
end)

test("overall scan interrupted by combat is resumed by the controller after combat",function()
    for id=1000,1050 do data[id]={name="Batch "..id,questLevel=20};zoneMap[14][id]=true end
    local text,extras=KH.UI.overallProgress.text,KH.UI.overallExtras.text
    KH.Refresh(true);flush();flush()
    inCombat=true;flush();eq(KH.UI.overallMessage,nil)
    eq(KH.UI.overallProgress.text,text);eq(KH.UI.overallExtras.text,extras)
    inCombat=false;event("PLAYER_REGEN_ENABLED");drain()
    eq(KH.UI.overallSummary.total,55);eq(KH.UI.overallMessage,nil)
    for id=1000,1050 do data[id]=nil;zoneMap[14][id]=nil end
    KH.Refresh(true);drain();eq(KH.UI.overallSummary.total,4)
end)

test("Polish font covers labels and every button state without changing game fonts",function()
    local expected="Interface\\AddOns\\ForeverCompletionist\\Fonts\\FacultyGlyphic-Regular.ttf"
    eq(KH.UI.frame.TitleText:GetFont(),expected);eq(KH.UI.progress:GetFont(),expected)
    eq(KH.UI.overallProgress:GetFont(),expected)
    eq(KH.UI.rows[1].name:GetFont(),expected);eq(KH.UI.search:GetFont(),expected)
    eq(KH.UI.expand:GetNormalFontObject():GetFont(),expected)
    eq(KH.UI.expand:GetHighlightFontObject():GetFont(),expected)
    eq(KH.UI.expand:GetDisabledFontObject():GetFont(),expected)
    eq(GameFontNormal:GetFont(),"native-font");eq(GameFontHighlight:GetFont(),"native-font")
    assert(KH.Locale.Set("enUS"))
    eq(KH.Skin.FontPath(), GameFontNormal:GetFont())
    eq(KH.Skin.FontPath("Quest progress"),GameFontNormal:GetFont())
    eq(KH.Skin.FontPath("Książki"),expected)
    assert(KH.Locale.Set("plPL"))
    eq(KH.Skin.FontPath(),expected)
end)

test("Polish tooltip is private and does not alter the global game tooltip",function()
    KH.UI.bar.scripts.OnEnter(KH.UI.bar)
    assert(KH.UI.tooltip~=GameTooltip);assert(KH.UI.tooltip:NumLines()>1)
    assert(ForeverCompletionistTooltipTextLeft2:GetFont():find("FacultyGlyphic",1,true))
    eq(GameTooltip:NumLines(),0)
    KH.UI.bar.scripts.OnLeave();eq(KH.UI.tooltip.shown,false)
end)
test("expand, filters, pagination and search work together",function()
    KH.UI.expand.scripts.OnClick();eq(KH.UI.frame.height,816);eq(KH.UI.details.shown,true)
    KH.UI.tabs[3].scripts.OnClick();eq(KH.UI.filter,"done");assert(KH.UI.rows[1].quest.completed)
    KH.UI.search.text="not a quest";KH.UI.search.scripts.OnTextChanged(KH.UI.search,true);assert(KH.UI.empty.shown)
    KH.UI.search.text="";KH.UI.search.scripts.OnTextChanged(KH.UI.search,true)
end)
test("zone picker changes selection and can return to current zone",function()
    KH.UI.OpenZones();assert(KH.UI.picker.shown)
    KH.UI.picker.rows[1].scripts.OnClick(KH.UI.picker.rows[1]);eq(KH.settings.zoneID,14)
    SlashCmdList.FOREVERCOMPLETIONIST("auto");eq(KH.settings.zoneID,nil);eq(KH.UI.summary.zoneID,17)
end)
test("details and report render using valid EditBox methods",function()
    KH.UI.QuestDetails(KH.UI.summary.rows[1])
    assert(KH.UI.questCard.copyText:find("Co zrobić",1,true) or KH.UI.questCard.copyText:find("Cel zadania",1,true))
    KH.UI.Report();assert(KH.UI.textWindow.box.text:find("The Barrens",1,true));assert(KH.UI.textWindow.box.height>=330)
    assert(KH.UI.textWindow.box:GetFont():find("FacultyGlyphic",1,true))
    assert(KH.UI.textWindow.TitleText:GetFont():find("FacultyGlyphic",1,true))
end)

test("the header shows the full character name while zone reports omit identifying details",function()
    local original=UnitNameUnmodified
    eq(KH.UI.frame.TitleText.text,"Forever Completionist")
    eq(KH.UI.character.text,"Mira Paprotnik")
    KH.UI.Report();assert(not KH.UI.textWindow.box.text:find("Mira Paprotnik",1,true))
    assert(not KH.UI.textWindow.box.text:find("TestRealm",1,true))
    assert(KH.UI.textWindow.box.text:find("Forever Completionist",1,true))
    UnitNameUnmodified=function()return "Aldona","Brzegowka" end
    KH.UI.Render();eq(KH.UI.character.text,"Aldona Brzegowka")
    KH.UI.Report();assert(not KH.UI.textWindow.box.text:find("Aldona Brzegowka",1,true))
    UnitNameUnmodified=original;KH.UI.Render()
end)

test("a completed quest card opens a GitHub report without the name, realm, or raw diagnostic text", function()
    local q = KH.Adapter.CardQuest(1)
    eq(q.status, "done")
    q.explanation = "Private server text for Mira Paprotnik at TestRealm"
    local addOns = C_AddOns
    C_AddOns = {GetAddOnMetadata = function(name, key)
        eq(key, "Version")
        return ({ForeverCompletionist = "0.13.0-beta.7", Questie = "test-questie", QuestieDB = "test-db"})[name]
    end}
    KH.UI.QuestDetails(q)
    assert(KH.UI.questCard.report:IsShown())
    KH.UI.questCard.report.scripts.OnClick()
    local dialog = KH.UI.textWindow
    local report = dialog.box:GetText()
    assert(dialog:IsShown() and dialog.issueField:IsShown() and dialog.box.focus)
    eq(dialog.issueField:GetText(), "https://github.com/emptystackdev/forever-completionist/issues/new?template=quest-report.yml")
    for _, expected in ipairs({"(#1)", "Status: done", "WoW quest flag: true", "Forever Completionist 0.13.0-beta.7", "QuestieDB test-db"}) do
        assert(report:find(expected, 1, true), expected)
    end
    assert(not report:find("Mira Paprotnik", 1, true))
    assert(not report:find("TestRealm", 1, true))
    assert(not report:find("Private server text", 1, true))
    KH.UI.Report()
    assert(not dialog.issueField:IsShown())
    KH.UI.OpenLanguage()
    assert(not KH.UI.questCard.report:IsShown())
    KH.UI.questCard:Hide()
    C_AddOns = addOns
end)

test("addon reports open from the header and slash command while waiting for quest data", function()
    local ui = KH.UI
    local savedError = KH.lastError
    Questie.started = false
    KH.lastError = "Private server text for Mira Paprotnik at TestRealm"
    KH.Refresh()
    assert(not ui.summary and ui.loading and ui.bugReport:IsShown())
    ui.bugReport.scripts.OnClick()
    local dialog = ui.textWindow
    local report = dialog.box:GetText()
    assert(dialog:IsShown() and dialog.issueField:IsShown() and dialog.box.focus)
    eq(dialog.TitleText:GetText(), "Zgłoś błąd addonu")
    eq(dialog.issueField:GetText(),
        "https://github.com/emptystackdev/forever-completionist/issues/new?template=addon-report.yml")
    assert(report:find("QuestieDB", 1, true))
    assert(report:find("View: zone | Zone data available: false", 1, true))
    for _, private in ipairs({"Mira Paprotnik", "TestRealm", "Private server text"}) do
        assert(not report:find(private, 1, true))
    end
    dialog:Hide()
    SlashCmdList.FOREVERCOMPLETIONIST("bug")
    assert(dialog:IsShown())
    eq(dialog.box:GetText(), report)
    dialog:Hide()
    KH.lastError = savedError
    Questie.started = true
    KH.Refresh()
end)

test("name fallback handles absent surnames, already joined names and realm-style naming",function()
    local original,regional=UnitNameUnmodified,RegionalUniqueNamesEnabled
    for _,surname in ipairs({false,""}) do
        UnitNameUnmodified=function()return "Mira",surname or nil end
        KH.UI.Render();eq(KH.UI.character.text,"Mira")
    end
    UnitNameUnmodified=function()return "Mira Paprotnik","Paprotnik" end
    KH.UI.Render();eq(KH.UI.character.text,"Mira Paprotnik")
    UnitNameUnmodified=nil;KH.UI.Render();eq(KH.UI.character.text,"Mira Paprotnik")
    UnitNameUnmodified=function()return "Mira","TestRealm" end
    RegionalUniqueNamesEnabled=function()return false end
    KH.UI.Render();eq(KH.UI.character.text,"Mira")
    UnitNameUnmodified,RegionalUniqueNamesEnabled=original,regional;KH.UI.Render()
end)
test("hide, show, scale and reset preserve per-character settings",function()
    KH.UI.frame.CloseButton.scripts.OnClick();eq(KH.settings.visible,false)
    SlashCmdList.FOREVERCOMPLETIONIST("");eq(KH.settings.visible,true)
    SlashCmdList.FOREVERCOMPLETIONIST("skala 0,85");eq(KH.settings.scale,.85)
    SlashCmdList.FOREVERCOMPLETIONIST("reset");eq(KH.settings.scale,1);eq(KH.settings.position,nil)
end)
test("combat defers database refresh until leaving combat",function()
    local old=KH.UI.summary;inCombat=true;event("QUEST_LOG_UPDATE");flush();eq(KH.UI.summary,old)
    inCombat=false;event("PLAYER_REGEN_ENABLED");flush();assert(KH.UI.summary~=old)
end)
test("unavailable Questie shows recovery message without crashing",function()
    Questie.started=false;KH.Refresh();eq(KH.UI.summary,nil);assert(KH.UI.extras.text:find("Czekam",1,true))
    eq(KH.UI.zoneStats.available.text,"Dostępne: —");eq(KH.UI.overallStats.available.text,"Dostępne: —")
    Questie.started=true;KH.Refresh();assert(KH.UI.summary)
end)

test("overall counters refresh when objectives become ready or incomplete without changing quest IDs",function()
    readyIDs[2]=true;event("QUEST_LOG_UPDATE");drain()
    eq(KH.UI.zoneStats.readyAll.text,"Do oddania: 1");eq(KH.UI.overallStats.readyAll.text,"Do oddania: 1")
    eq(KH.UI.overallStats.activeAll.text,"W toku: 0");eq(KH.UI.overallSummary.done,2)
    readyIDs[2]=false;event("QUEST_LOG_UPDATE");drain()
    eq(KH.UI.zoneStats.readyAll.text,"Do oddania: 0");eq(KH.UI.overallStats.readyAll.text,"Do oddania: 0")
    eq(KH.UI.overallStats.activeAll.text,"W toku: 1");eq(KH.UI.overallSummary.done,2)
end)

test("ready tab and counter update after objectives and then after handing in",function()
    readyIDs[2]=true;event("QUEST_LOG_UPDATE");flush()
    eq(KH.UI.summary.readyAll,1);eq(KH.UI.zoneStats.readyAll.text,"Do oddania: 1")
    KH.UI.tabs[2].scripts.OnClick();eq(KH.UI.filter,"ready");eq(KH.UI.rows[1].quest.id,2)
    KH.UI.Report();assert(KH.UI.textWindow.box.text:find("ready",1,true))
    event("QUEST_TURNED_IN",2);flush()
    eq(KH.UI.summary.readyAll,0);eq(KH.UI.summary.done,3);eq(KH.UI.summary.percent,100)
    eq(KH.UI.rows[1].quest,nil)
    drain();eq(KH.UI.overallSummary.done,3);eq(KH.UI.overallSummary.total,4);eq(KH.UI.overallBar.value,.75)
end)
-- Fresh addon instances exercise login before Questie is ready, rather than
-- simulating loading on a panel that has already read the database once.
local function freshSession(settings)
    drain()
    KronikaHordySettings=settings
    local instance={}
    local first=#widgets+1
    local toc = READ_TEST_SOURCE(ADDON_PATH .. "ForeverCompletionist.toc")
    for file in toc:gmatch("[^\r\n]+") do
        if file:match("^[%w_]+%.lua$") then assert(loadfile(ADDON_PATH..file))("ForeverCompletionist",instance) end
    end
    local frame
    for i=first,#widgets do
        local w=widgets[i]
        if w.events and w.events.PLAYER_LOGIN then frame=w end
    end
    return instance,function(name,...)frame.scripts.OnEvent(frame,name,...)end
end

test("profession quests follow the current character and preserve its quest history",function()
    local entries={
        [96873]={name="A Pain in the Neck"},
        [96874]={name="This Is Spinal Axe"},
        [95217]={name="The Quarry's Smith"},
        [96875]={name="Beasts of Thunder Ridge"},
        [99101]={name="Known profession, low skill",requiredSkill={165,200}},
        [99102]={name="Missing profession, low level",requiredSkill={333,50}},
        [99103]={name="Either profession rank",requiredRanks={{333,1},{165,1}}},
        [99104]={name="Negative rank",requiredRanks={{333,-1}}},
        [99105]={name="Questie reports missing profession"},
    }
    for id,record in pairs(entries) do
        record.zoneOrSort=14
        data[id],zoneMap[14][id]=record,true
    end
    local savedCompleted,savedDoable,savedHook=completedIDs,qdb.IsDoableVerbose,hooksecurefunc
    reasons.PROFESSION_SKILL,reasons.PROFESSION_MISSING=28,29
    qdb.IsDoableVerbose=function(id,...)
        if id==99101 or id==99102 or id==99105 then
            local reason=({[99101]=28,[99102]=26,[99105]=29})[id]
            return "",true,reason
        end
        return savedDoable(id,...)
    end
    completedIDs={1,95217}
    activeIDs[96875]=true
    local professions={[165]={"Leatherworking",150}}
    local module={
        GetPlayerProfessions=function() return professions end,
        Update=function(_,current) professions=current end,
    }
    local native=GetProfessions
    GetProfessions=nil
    modules.QuestieProfessions=module
    hooksecurefunc=function(owner,key,callback)
        local original=owner[key]
        owner[key]=function(...)
            original(...)
            callback(...)
        end
    end
    local instance,send=freshSession({zoneID=14})
    send("PLAYER_LOGIN");drain()
    local function check(id,status)
        for _,summary in ipairs({instance.UI.summary,instance.UI.overallSummary}) do
            local actual
            for _,row in ipairs(summary.rows) do if row.id==id then actual=row.status end end
            eq(actual,status)
        end
    end
    check(96873,nil);check(96874,nil)
    check(99102,nil);check(99105,nil)
    check(95217,"done");check(96875,"active")
    check(99101,"blocked");check(99103,"available");check(99104,"available")
    eq(instance.Adapter.CardQuest(96874).reason,"PROFESSION_MISSING")
    local total=instance.UI.summary.total
    professions={[164]={"Blacksmithing",1},[333]={"Enchanting",1}}
    module:Update(professions);drain()
    check(96873,"available");check(96874,"available");check(99102,"blocked")
    check(99101,nil);check(96875,"active")
    eq(instance.UI.summary.total,total+2)
    module:Update({});drain()
    check(96873,nil);check(96874,nil)
    check(95217,"done");check(96875,"active")

    modules.QuestieProfessions=nil
    GetProfessions=native
    hooksecurefunc,completedIDs,qdb.IsDoableVerbose=savedHook,savedCompleted,savedDoable
    reasons.PROFESSION_SKILL,reasons.PROFESSION_MISSING=nil,nil
    activeIDs[96875]=nil
    for id in pairs(entries) do data[id],zoneMap[14][id]=nil,nil end
end)

test("cold login blocks zone selection until Questie loads and restores saved view",function()
    local register=Questie.API.RegisterOnReady
    local readyCallback
    Questie.started=false;Questie.API.isReady=false
    Questie.API.RegisterOnReady=function(fn)readyCallback=fn end
    local instance,send=freshSession({zoneID=14,expanded=true})
    send("PLAYER_LOGIN")
    local ui=instance.UI
    eq(ui.zone.text,"Ładowanie danych…");eq(ui.zone.enabled,false)
    eq(ui.progress.text,"Ładowanie danych…");eq(ui.overallProgress.text,"Ładowanie danych…")
    eq(ui.zoneStats.activeAll.text,"W toku: —");eq(ui.overallStats.activeAll.text,"W toku: —")
    eq(ui.frame.height,816);eq(ui.details.shown,false)
    eq(ui.expand.enabled,false);eq(ui.report.enabled,false)
    eq(instance.settings.expanded,true);eq(instance.settings.zoneID,14)
    ui.zone.scripts.OnClick();SlashCmdList.FOREVERCOMPLETIONIST("strefa")
    eq(ui.picker,nil);eq(instance.settings.zoneID,14)
    send("QUEST_LOG_UPDATE");drain();eq(ui.zone.enabled,false)
    Questie.started=true;Questie.API.isReady=true;readyCallback()
    eq(ui.loading,false);eq(ui.zone.enabled,true);eq(ui.summary.zoneID,14)
    eq(ui.frame.height,816);eq(ui.details.shown,true)
    eq(ui.expand.enabled,true);eq(ui.report.enabled,true)
    local setLoading=ui.SetLoading
    ui.SetLoading=function()error("Ordinary refresh must not return to the startup state")end
    instance.Refresh();drain()
    ui.SetLoading=setLoading;Questie.API.RegisterOnReady=register
end)

test("cold login in combat waits and unlocks automatically after combat",function()
    local instance,send=freshSession({})
    inCombat=true;send("PLAYER_LOGIN")
    eq(instance.UI.zone.enabled,false);eq(instance.UI.zone.text,"Ładowanie danych…")
    assert(instance.UI.extras.text:find("po walce",1,true))
    SlashCmdList.FOREVERCOMPLETIONIST("strefa");eq(instance.UI.picker,nil)
    inCombat=false;send("PLAYER_REGEN_ENABLED");drain()
    eq(instance.UI.loading,false);eq(instance.UI.zone.enabled,true);assert(instance.UI.summary)
end)

test("failed first read shows an error, keeps zones locked and can be retried",function()
    for _,method in ipairs({"Snapshot","Scan"}) do
        local instance,send=freshSession({})
        local read=instance.Adapter[method]
        instance.Adapter[method]=function()error("First read failed")end
        send("PLAYER_LOGIN");drain()
        eq(instance.UI.loading,false);eq(instance.UI.zone.enabled,false)
        eq(instance.UI.zone.text,"Dane niedostępne")
        assert(instance.UI.extras.text:find("Błąd",1,true))
        SlashCmdList.FOREVERCOMPLETIONIST("strefa");eq(instance.UI.picker,nil)
        instance.Adapter[method]=read
        instance.UI.refresh.scripts.OnClick();drain()
        eq(instance.UI.zone.enabled,true);assert(instance.UI.summary)
    end
end)

test("unrecognized current area permits selection once the zone database is loaded",function()
    local instance,send=freshSession({})
    instance.Adapter.CurrentZone=function()return nil end
    send("PLAYER_LOGIN");drain()
    eq(instance.UI.loading,false);eq(instance.UI.zone.enabled,true)
    eq(instance.UI.zone.text,"Wybierz strefę")
    instance.UI.OpenZones();assert(instance.UI.picker.shown)
    instance.UI.picker.rows[1].scripts.OnClick(instance.UI.picker.rows[1])
    eq(instance.settings.zoneID,14);eq(instance.UI.summary.zoneID,14)
end)

test("unknown area does not unlock selection when the zone database failed to load",function()
    local instance,send=freshSession({})
    local current,index=instance.Adapter.CurrentZone,instance.Adapter.Index
    instance.Adapter.CurrentZone=function()return nil end
    instance.Adapter.Index=function()return nil,"Błąd bazy stref" end
    send("PLAYER_LOGIN");drain()
    eq(instance.UI.loading,false);eq(instance.UI.zone.enabled,false)
    eq(instance.UI.extras.text,"Błąd bazy stref")
    SlashCmdList.FOREVERCOMPLETIONIST("strefa");eq(instance.UI.picker,nil)
    instance.Adapter.CurrentZone=current;instance.Adapter.Index=index
    instance.Refresh(true);drain();eq(instance.UI.zone.enabled,true)
end)

-- Resolve real widget anchors for layout regression tests and the offline preview.
local function bounds(w, root)
    if w==root then return {x=0,y=0,w=w.width,h=w.height} end
    local parent=bounds(w.parent,root)
    if w.allPoints then return parent end
    local function fraction(anchor,vertical)
        if anchor:find(vertical and "TOP" or "LEFT") then return 0 end
        if anchor:find(vertical and "BOTTOM" or "RIGHT") then return 1 end
        return .5
    end
    local axes={{},{}}
    for _,p in pairs(w.points) do
        local relative,anchor,x,y
        if type(p[2])=="table" then relative,anchor,x,y=p[2],p[3],p[4] or 0,p[5] or 0
        else relative,anchor,x,y=w.parent,p[1],p[2] or 0,p[3] or 0 end
        local r=relative==w.parent and parent or bounds(relative,root)
        table.insert(axes[1],{fraction(p[1],false),r.x+r.w*fraction(anchor,false)+x})
        table.insert(axes[2],{fraction(p[1],true),r.y+r.h*fraction(anchor,true)-y})
    end
    local function solve(points,size,origin)
        local a=points[1]
        if not a then return origin,size end
        for i=2,#points do
            local b=points[i]
            if a[1]~=b[1] then size=(b[2]-a[2])/(b[1]-a[1]);break end
        end
        return a[2]-a[1]*size,size
    end
    local x,width=solve(axes[1],w.width or #w.text*6,parent.x)
    local y,height=solve(axes[2],w.height>0 and w.height or (w.kind=="FontString" and w:GetStringHeight() or 0),parent.y)
    return {x=x,y=y,w=width,h=height}
end

test("the addon title, character name and shortcuts have separate header lines",function()
    local ui=KH.UI
    eq(ui.frame.TitleText.justifyH,"LEFT");eq(ui.character.justifyH,"LEFT")
    eq(ui.frame.TitleText.height, 0)
    local title,character=bounds(ui.frame.TitleText,ui.frame),bounds(ui.character,ui.frame)
    eq(title.x,character.x)
    assert(title.x+title.w<=bounds(ui.frame.CloseButton,ui.frame).x)
    assert(character.y>=title.y+title.h)
    local zone = bounds(ui.currentZone, ui.frame)
    local portrait=bounds(ui.playerPortrait,ui.frame)
    eq(portrait.x,zone.x)
    assert(portrait.x+portrait.w+6<=character.x and portrait.y+portrait.h<zone.y)
    assert(character.x+character.w<=bounds(ui.frame.CloseButton,ui.frame).x)
    assert(character.y + character.h < zone.y)
    local tab = bounds(ui.viewTabs[1], ui.frame)
    assert(zone.y + zone.h < tab.y)
end)

test("dragging the scale grip keeps its anchor, fits the screen and saves on release", function()
    local addon, login = freshSession({scale = .8, locked = true})
    login("PLAYER_LOGIN")
    local frame, grip = addon.UI.frame, addon.UI.scaleGrip
    local left, top = 300, frame:GetHeight() * 1.25
    function frame:GetLeft() return left / self.scale end
    function frame:GetTop() return top / self.scale end
    local initialX, initialY = 250, 300
    local x, y = initialX, initialY
    local held = true
    local oldCursor, oldButton = GetCursorPosition, IsMouseButtonDown
    GetCursorPosition = function() return x, y end
    IsMouseButtonDown = function(button) eq(button, "LeftButton"); return held end
    UIParent:SetScale(.75)

    grip.scripts.OnMouseDown(grip, "RightButton")
    eq(grip.scripts.OnUpdate, nil)
    grip.scripts.OnMouseDown(grip, "LeftButton")
    x = initialX + frame:GetWidth() * .75 * .2
    y = initialY - frame:GetHeight() * .75 * .2
    grip.scripts.OnUpdate(grip)
    assert(math.abs(frame.scale - 1) < .00001)
    x, y = initialX + 2000, initialY - 2000
    grip.scripts.OnUpdate(grip)
    eq(frame.scale, 1.25)

    held = false
    grip.scripts.OnUpdate(grip)
    eq(grip.scripts.OnUpdate, nil)
    eq(addon.settings.scale, 1.25)
    local position = addon.settings.position
    eq(position.point, "TOPLEFT")
    eq(position.relativePoint, "BOTTOMLEFT")
    eq(position.x * frame.scale, left)
    eq(position.y * frame.scale, top)

    local reopened, reopen = freshSession(addon.settings)
    reopen("PLAYER_LOGIN")
    eq(reopened.UI.frame.scale, 1.25)
    eq(reopened.settings.position, position)
    SlashCmdList.FOREVERCOMPLETIONIST("scale 0.85")
    eq(reopened.settings.scale, .85)
    eq(reopened.UI.frame.scale, .85)

    UIParent:SetScale(1)
    GetCursorPosition, IsMouseButtonDown = oldCursor, oldButton
end)

test("window background fills available space at compact and expanded sizes",function()
    for _,f in ipairs({KH.UI.frame,KH.UI.picker,KH.UI.textWindow,KH.UI.questCard}) do
        local backdrop
        for _,w in ipairs(widgets) do
            if w.parent==f and w.layer=="BACKGROUND" and w.sublevel==-2 then backdrop=w;break end
        end
        assert(backdrop)
        local original=f.height
        for _,height in ipairs({original,original+300}) do
            f:SetHeight(height)
            local r=bounds(backdrop,f)
            eq(r.x,3);eq(r.y,3);eq(r.w,f.width-6);eq(r.h,height-6)
        end
        f:SetHeight(original)
    end
end)

test("controls and eight readable quest rows fit inside the frame",function()
    local ui=KH.UI
    for _,expanded in ipairs({false,true}) do
        KH.settings.expanded=expanded;ui.Layout()
        local controls={ui.zone,ui.bar,ui.overallBar,ui.expand,ui.lock,ui.refresh,ui.report}
        if expanded then
            for _,b in ipairs(ui.tabs) do table.insert(controls,b) end
            for _,row in ipairs(ui.rows) do table.insert(controls,row) end
            table.insert(controls,ui.search);table.insert(controls,ui.prev);table.insert(controls,ui.next);table.insert(controls,ui.foot)
        end
        for _,control in ipairs(controls) do
            local r=bounds(control,ui.frame)
            assert(r.x>=24 and r.x+r.w<=ui.frame.width-24)
            assert(r.y>=80 and r.y+r.h<=ui.frame.height-18)
        end
        eq(#ui.rows, 8)
        for _, row in ipairs(ui.rows) do
            local icon, title, status = bounds(row.icon, row), bounds(row.name, row), bounds(row.state, row)
            eq(row.icon.width, 22)
            assert(icon.x + icon.w < title.x)
            assert(title.y + title.h <= status.y and status.y + status.h < row.height)
        end
        for i=2,#ui.rows do
            local previous,current=bounds(ui.rows[i-1],ui.frame),bounds(ui.rows[i],ui.frame)
            assert(current.y>=previous.y+previous.h)
        end
    end
end)

test("selected tab marker follows filtering and auxiliary windows close",function()
    for i,tab in ipairs(KH.UI.tabs) do
        tab.scripts.OnClick()
        for j,other in ipairs(KH.UI.tabs) do eq(other.selected.shown,i==j) end
    end
    for _,f in ipairs({KH.UI.picker,KH.UI.textWindow,KH.UI.questCard}) do
        f:Show();f.CloseButton.scripts.OnClick();eq(f.shown,false)
    end
end)

test("overview reuses each quest read and Questie categories without changing shared data",function()
    zoneMap[16911]={[1]=true,[6]=true};zoneMap[2717]={[6]=true}
    zoneMap[2597]={[6]=true};zoneMap[-82]={[3]=true};zoneMap[99999]={[4]=true}
    local read,calls=KH.Adapter.ReadQuest,{}
    KH.Adapter.ReadQuest=function(id,...)calls[id]=(calls[id] or 0)+1;return read(id,...)end
    local result
    KH.Adapter.ScanOverallAsync(function(s,err)assert(not err);result=s end);drain()
    eq(result.total,4);eq(result.done,3)
    local groups={}
    for _,s in ipairs(result.zones) do
        groups[s.zoneID]=s.category
        local detail=KH.Adapter.Scan(s.zoneID)
        eq(s.total,detail.total);eq(s.done,detail.done);eq(s.percent,detail.percent)
    end
    -- Additional detail scans above are expected; verify a fresh scan alone reads once.
    calls={};KH.Adapter.ScanOverallAsync(function()end);drain()
    for id in pairs(data) do eq(calls[id],1) end
    eq(groups[17],"world");eq(groups[16911],"dungeons");eq(groups[2717],"dungeons")
    eq(groups[2597],"other");eq(groups[-82],"other");eq(groups[99999],"other")
    assert(zoneMap[16911][1]);eq(data[1].category,nil)
    KH.Adapter.ReadQuest=read
    for _,id in ipairs({16911,2717,2597,-82,99999}) do zoneMap[id]=nil end
end)

test("combat during zone aggregation never publishes a partial overview",function()
    for i=101,110 do zoneMap[i]={[6]=true} end
    local result,message
    KH.Adapter.ScanOverallAsync(function(s,err)result=s;message=err end)
    flush();eq(result,nil);flush();eq(result,nil)
    inCombat=true;flush();eq(result,nil);eq(message,"combat")
    inCombat=false
    for i=101,110 do zoneMap[i]=nil end
end)

local function overviewFixture()
    local summary=KH.Core.Summarize({})
    summary.zones={}
    local function area(id,name,category,done,total,unknown)
        local s=KH.Core.Summarize({})
        s.zoneID,s.zoneName,s.category=id,name,category
        s.done,s.total,s.unknown=done,total,unknown or 0
        s.percent=total>0 and done*100/total or nil
        table.insert(summary.zones,s)
    end
    area(17,"The Barrens","world",65,100)
    area(14,"Durotar","world",70,70)
    area(85,"Tirisfal Glades","world",99,100)
    area(130,"Silverpine Forest","world",49,50)
    area(406,"Stonetalon Mountains","world",30,40)
    area(215,"Mulgore","world",25,40)
    area(331,"Ashenvale","world",1,50)
    area(405,"Desolace","world",0,50)
    area(10,"Duskwood","world",0,20,20)
    area(11,"Wetlands","world",0,0)
    area(718,"Wailing Caverns","dungeons",6,6)
    area(16911,"The Drowned City","dungeons",0,8)
    area(-82,"Shaman","other",4,12)
    return summary
end

test("overview sorts completed first then progress with empty and unknown data last",function()
    local ui=KH.UI;ui.UpdateOverall(overviewFixture());ui.overviewGroup="world";ui.overviewQuery=""
    local list=ui.OverviewList()
    eq(list[1].zoneID,14);eq(list[2].zoneID,85);eq(list[3].zoneID,130);eq(list[8].zoneID,405)
    eq(list[9].zoneID,10);eq(list[10].zoneID,11)
    ui.overviewPage=2;ui.RenderOverview()
    eq(ui.overviewRows[1].percent.text,"—");assert(ui.overviewRows[1].count.text:find("niepełne dane",1,true))
    eq(ui.overviewRows[2].percent.text,"—");eq(ui.overviewRows[2].count.text,"Brak głównych questów")
    eq(ui.overallSummary.zones[1].zoneID,17) -- sorting cannot mutate the cached scan
end)

test("overview groups search and pagination keep world dungeons and other quests separate",function()
    local ui=KH.UI;ui.ShowView("overall");ui.overviewPage=1;ui.RenderOverview()
    eq(ui.overviewPages.text,"1–8 z 10");eq(ui.overviewNext.enabled,true)
    ui.overviewNext.scripts.OnClick();eq(ui.overviewPages.text,"9–10 z 10")
    ui.overviewTabs[2].scripts.OnClick();eq(ui.overviewPage,1)
    eq(#ui.OverviewList(),2);eq(ui.overviewRows[1].summary.zoneID,718)
    ui.overviewSearch:SetText("drowned");ui.overviewSearch.scripts.OnTextChanged(ui.overviewSearch,true)
    eq(#ui.OverviewList(),1);eq(ui.overviewRows[1].summary.zoneID,16911)
    ui.overviewSearch:SetText("");ui.overviewSearch.scripts.OnTextChanged(ui.overviewSearch,true)
    ui.overviewTabs[3].scripts.OnClick();eq(#ui.OverviewList(),1);eq(ui.overviewRows[1].summary.zoneID,-82)
end)

test("hiding finished categories persists, resets pagination, and keeps incomplete records", function()
    local ui = KH.UI
    local savedPrefs = KronikaAzerothPreferences.hideCompletedOverview
    ui.UpdateOverall(overviewFixture())
    ui.ShowView("overall")
    ui.overviewTabs[1].scripts.OnClick()
    ui.overviewPage = 2
    ui.overviewHideCompleted:SetChecked(true)
    ui.overviewHideCompleted.scripts.OnClick(ui.overviewHideCompleted)
    eq(KronikaAzerothPreferences.hideCompletedOverview, true)
    eq(ui.overviewPage, 1)
    eq(#ui.OverviewList(), 9)
    for _, zone in ipairs(ui.OverviewList()) do assert(zone.percent ~= 100 or zone.unknown > 0) end
    ui.overviewTabs[2].scripts.OnClick()
    eq(#ui.OverviewList(), 1)
    eq(ui.OverviewList()[1].zoneID, 16911)
    assert(ui.overviewHideCompleted:GetChecked())
    ui.overviewTabs[3].scripts.OnClick()
    eq(#ui.OverviewList(), 1)
    ui.overviewTabs[1].scripts.OnClick()
    ui.overviewHideCompleted:SetChecked(false)
    ui.overviewHideCompleted.scripts.OnClick(ui.overviewHideCompleted)
    eq(#ui.OverviewList(), 10)
    eq(KronikaAzerothPreferences.hideCompletedOverview, false)
    KronikaAzerothPreferences.hideCompletedOverview = savedPrefs
end)

test("companion catalog handles duplicate catches, unknown APIs, item search and optional purchases", function()
    local saved = C_PetJournal
    local rows, counts = KH.Companions.List(true, false, "")
    eq(#rows, 117)
    eq(counts.total, 117); eq(counts.ready, false)
    eq(#KH.Companions.List(true, false, "93"), 0)
    eq(KH.Companions.List(true, false, "5161")[1].status, "unknown")
    eq(#KH.Companions.List(true, true, ""), 0)
    local species = {a = 5121, b = 5121, paid = 5138, future = 6000, diablo = 93, murky = 107}
    local petIDs = {"a", "b", "paid", "future"}
    C_PetJournal = {
        GetOwnedPetIDs = function() return petIDs end,
        GetPetInfoTableByPetID = function(id)
            return {speciesID = species[id], name = id == "future" and "Brand New Pet" or nil}
        end,
    }
    rows, counts = KH.Companions.List(true, false, "")
    eq(#rows, 118); eq(counts.owned, 3); eq(counts.target, 80); eq(counts.ready, true)
    rows, counts = KH.Companions.List(false, true, "")
    eq(counts.total, 112); eq(counts.owned, 2); eq(counts.target, 74); eq(#rows, 72)
    eq(KH.Companions.List(true, false, "5140")[1].status, "unverified")
    eq(#KH.Companions.List(true, true, "5140"), 0)
    for _, id in ipairs({"92", "93", "94", "107", "121"}) do
        eq(#KH.Companions.List(true, false, id), 0)
    end
    eq(KH.Companions.List(true, false, "Mini Diablo")[1].id, 5161)
    eq(#KH.Companions.List(false, false, "Mini Diablo"), 0)
    eq(#KH.Companions.List(false, false, "Azurky"), 0)
    eq(#KH.Companions.List(false, false, "Shadowgale Squirrel"), 0)
    eq(#KH.Companions.List(false, false, "Musical Gustjumper"), 1)
    eq(#KH.Companions.List(false, false, "Bronze Whelpling"), 1)
    eq(KH.Companions.List(true, false, " 277508 ")[1].status, "owned")
    eq(KH.Companions.List(true, false, "284176")[1].id, 5172)
    eq(KH.Companions.List(true, false, "JEREMIAH PAYSON")[1].kind, "vendor")
    eq(#KH.Companions.List(true, false, "["), 0)
    for _, entry in ipairs(rows) do assert(entry.status == "missing") end
    petIDs[5], petIDs[6] = "diablo", "murky"
    rows, counts = KH.Companions.List(true, false, "")
    eq(#rows, 120); eq(counts.owned, 5); eq(counts.target, 82)
    eq(KH.Companions.List(true, false, "93")[1].status, "owned")
    eq(KH.Companions.List(true, false, "107")[1].status, "owned")
    eq(#KH.Companions.List(true, true, "93"), 0)
    local oldFaction = UnitFactionGroup
    UnitFactionGroup = function() return "Horde" end
    eq(#KH.Companions.List(true, true, "Prairie Chicken"), 0)
    local chicken, wholeAccount = KH.Companions.List(true, true, "Prairie Chicken", true)
    eq(chicken[1].id, 5004); eq(chicken[1].faction, "Alliance")
    local _, currentFaction = KH.Companions.List(true, true, "Prairie Chicken")
    eq(wholeAccount.target, currentFaction.target + 1)
    UnitFactionGroup = function() return "Alliance" end
    eq(KH.Companions.List(true, true, "Prairie Chicken")[1].id, 5004)
    local slime = KH.Companions.List(true, true, "Excitable Slime")[1]
    eq(slime.faction, nil)
    assert(KH.Companions.SourceText(slime):find("Hordy", 1, true))
    assert(KH.Companions.SourceText(slime):find("odkupić", 1, true))
    eq(KH.Companions.List(true, true, "Sprite Darter Hatchling")[1].faction, nil)
    UnitFactionGroup, C_PetJournal = oldFaction, saved
end)

test("pet slash command, saved purchase filter, pet cards, and journal events work together", function()
    local savedJournal, savedView = C_PetJournal, KH.settings.view
    local savedPref = KronikaAzerothPreferences.showPaidCompanions
    local ui, found = KH.UI, false
    local pets = ui.collections.companions
    C_PetJournal = {
        GetOwnedPetIDs = function() return found and {"pup"} or {} end,
        GetPetInfoTableByPetID = function() return {speciesID = 5121, name = "Prairie Wolf Pup"} end,
    }
    addonSlash("pets")
    eq(KH.settings.view, "companions"); eq(pets.panel.shown, true)
    eq(ui.collectionNav.count.text, "0 / 79")
    eq(ui.collectionNav.detail, "Postęp kolekcji 0 / 79")
    assert(pets.sourceCount.text:find("Katalog 117", 1, true))
    pets.showPaid:SetChecked(false)
    pets.showPaid.scripts.OnClick(pets.showPaid)
    eq(ui.collectionNav.count.text, "0 / 73")
    eq(KronikaAzerothPreferences.showPaidCompanions, false)
    pets.search:SetText("277508"); pets.search.scripts.OnTextChanged(pets.search, true)
    eq(pets.rows[1].entry.id, 5121)
    eq(pets.rows[1].itemIcon.texture, pets.rows[1].entry.icon or KH.Skin.CollectionIcon("companions"))
    eq(pets.rows[1].icon.texture, ui.rows[1].icon.texture)
    eq(pets.rows[1].icon.uv[1], 98 / 128)
    pets.rows[1].scripts.OnClick(pets.rows[1])
    eq(ui.questCard.TitleText.text, "Prairie Wolf Pup")
    assert(ui.questCard.copyText:find("Mayhoa Skyhoof", 1, true))
    assert(ui.questCard.actions[1].text:find("64.9, 38.6", 1, true))
    local preview = ui.questCard.collectionPreview
    eq(preview.model.creatureID, KH.CompanionData[5121].creature)
    eq(preview.icon.shown, true)
    assert(bounds(preview, ui.questCard).y + preview.height < bounds(ui.questCard.sections[1].title, ui.questCard).y)
    preview.model.scripts.OnModelLoaded(preview.model)
    eq(preview.model.portraitZoom, 0)
    eq(preview.model.distanceScale, 1.45)
    preview.model.scripts.OnMouseWheel(preview.model, -1)
    eq(preview.model.distanceScale, 1.45 * 1.25)
    eq(preview.icon.shown, false)
    eq(preview.hint.shown, true)
    local priorCursor, cursor = GetCursorPosition, 100
    GetCursorPosition = function() return cursor, 0 end
    preview.model.scripts.OnDragStart(preview.model)
    cursor = 140
    preview.model.scripts.OnUpdate(preview.model)
    assert(preview.model.previewAngle > .4)
    preview.model.scripts.OnDragStop(preview.model)
    eq(preview.model.scripts.OnUpdate, nil)
    GetCursorPosition = priorCursor
    found = true
    event("PET_JOURNAL_LIST_UPDATE")
    eq(ui.collectionNav.count.text, "1 / 73")
    eq(pets.rows[1].icon.uv[1], 34 / 128)
    assert(ui.questCard.meta.text:find("Zebrany", 1, true))
    ui.OpenBook(KH.LibraryData.books[1])
    eq(preview.shown, false)
    ui.questCard:Hide()
    pets.search:SetText("")
    KronikaAzerothPreferences.showPaidCompanions = savedPref
    C_PetJournal = savedJournal
    ui.ShowView(savedView)
end)

test("mount catalog follows the journal and separates paid, faction, class and unconfirmed mounts", function()
    local savedJournal, savedFaction, savedClass = C_MountJournal, UnitFactionGroup, UnitClass
    local savedPaid = KronikaAzerothPreferences.showPaidMounts
    local savedCompanionPaid = KronikaAzerothPreferences.showPaidCompanions
    local savedMountMissing = KronikaAzerothPreferences.onlyMissingMounts
    local savedScope = KronikaAzerothPreferences.collectionAccountWide
    KronikaAzerothPreferences.collectionAccountWide = nil
    local ui, savedView = KH.UI, KH.settings.view
    local mounts = ui.collections.mounts
    local records = {
        [97] = {"Swift Blue Raptor", 23241, false},
        [91] = {"Swift Palomino", 23227, true, true, 1},
        [3085] = {"Spectral Bear", 1302661, true},
        [84] = {"Summon Charger", 23214, false},
        [83] = {"Summon Dreadsteed", 23161, false},
        [3067] = {"Pack Kodo", 1301636, false},
        [3111] = {"Cerulean Prideclaw", 1309208, false},
        [2952] = {"Swift Empyrean Galestrider", 1286011, false},
        [7001] = {"Unreviewed mount", 55555, false},
        [7002] = {"[PH] Placeholder", 55556, false},
        [7003] = {"Owned variant", 55557, true, true},
        [7004] = {"Unavailable hidden variant", 55558, false, true},
    }
    local faction, class = "Horde", "SHAMAN"
    local canSummon, summonReason = false, "Requires Journeyman Riding"
    UnitFactionGroup = function() return faction end
    UnitClass = function() return class, class end
    C_MountJournal = nil
    local rows, counts = KH.Mounts.List(true, true, "")
    eq(#rows, 0); eq(counts.ready, false)
    C_MountJournal = {
        GetMountIDs = function() return {97, 91, 84, 83, 3111, 2952, 7001, 7002, 7003, 7004, 97} end,
        GetMountInfoByID = function(id)
            local record = records[id]
            if record then
                return record[1], record[2], 132253, nil, nil, 0, nil, record[5] ~= nil, record[5], record[4], record[3]
            end
        end,
        GetMountInfoExtraByID = function(id)
            if id == 97 then return 10191, "", "Mount Journal", false, 230, 4 end
        end,
        GetMountUsabilityByID = function(id, checkIndoors)
            eq(id, 97); eq(checkIndoors, false)
            return canSummon, summonReason
        end,
    }
    rows, counts = KH.Mounts.List(true, false, "")
    eq(#rows, 7); eq(counts.target, 6); eq(counts.owned, 2)
    eq(counts.ready, true); eq(counts.unknownSource, 2)
    local palomino = KH.Mounts.List(true, false, "palomino", true)[1]
    eq(palomino.status, "owned"); eq(palomino.faction, "Alliance")
    local bear, combined = KH.Mounts.List(true, false, "Spectral Bear", true)
    eq(#bear, 1); eq(bear[1].status, "owned"); eq(bear[1].faction, nil)
    eq(combined.target, 9); eq(combined.owned, 3)
    eq(#KH.Mounts.List(false, true, "", true), 4)
    eq(#KH.Mounts.List(true, true, ""), 4)
    eq(#KH.Mounts.List(false, true, ""), 2)
    eq(#KH.Mounts.List(true, false, "PALOMINO"), 0)
    eq(#KH.Mounts.List(true, false, "dreadsteed"), 0)
    faction, class = "Alliance", "PALADIN"
    eq(KH.Mounts.List(true, true, "3067")[1].point.title, "Huey Sunnydale")
    eq(KH.Mounts.List(true, true, "charger")[1].id, 84)
    eq(#KH.Mounts.List(true, false, "zjolnir"), 0)
    eq(KH.Mounts.List(true, false, "Spectral Bear")[1].status, "owned")
    faction, class = "Horde", "SHAMAN"

    addonSlash("mounts")
    eq(KH.settings.view, "mounts"); eq(mounts.panel.shown, true)
    mounts.showPaid:SetChecked(false); mounts.showPaid.scripts.OnClick(mounts.showPaid)
    eq(KronikaAzerothPreferences.showPaidMounts, false)
    eq(KronikaAzerothPreferences.showPaidCompanions, savedCompanionPaid)
    mounts.search:SetText("18788"); mounts.search.scripts.OnTextChanged(mounts.search, true)
    local row = mounts.rows[1]
    eq(row.entry.id, 97)
    eq(row.entry.spell, 23241)
    row.scripts.OnClick(row)
    eq(ui.questCard.TitleText.text, "Swift Blue Raptor")
    assert(ui.questCard.copyText:find("Raptor Riding", 1, true))
    assert(ui.questCard.copyText:find("Journeyman Riding", 1, true))
    assert(ui.questCard.actions[1].text:find("55.2, 75.6", 1, true))
    local preview = ui.questCard.collectionPreview
    eq(preview.model.displayID, 10191)
    preview.model.scripts.OnModelLoaded(preview.model)
    eq(preview.icon.shown, false)
    eq(preview.hint.shown, true)

    records[97][3] = true
    event("NEW_MOUNT_ADDED", 97)
    eq(row.entry.status, "owned")
    assert(ui.questCard.meta.text:find("Zebrany", 1, true))
    assert(ui.questCard.copyText:find(summonReason, 1, true))
    summonReason = nil
    row.scripts.OnClick(row)
    assert(ui.questCard.copyText:find(KH.Locale.Text("mounts.unusable"), 1, true))
    canSummon = true
    row.scripts.OnClick(row)
    assert(ui.questCard.copyText:find(KH.Locale.Text("mounts.usable"), 1, true))
    canSummon = nil
    row.scripts.OnClick(row)
    assert(not ui.questCard.copyText:find(KH.Locale.Text("mounts.usability"), 1, true))
    mounts.missing:SetChecked(true); mounts.missing.scripts.OnClick(mounts.missing)
    eq(row.shown, false)
    eq(KronikaAzerothPreferences.onlyMissingMounts, true)
    mounts.missing:SetChecked(false); mounts.missing.scripts.OnClick(mounts.missing)
    mounts.search:SetText("palomino"); mounts.search.scripts.OnTextChanged(mounts.search, true)
    eq(row.shown, false)
    mounts.scopeTabs[2].scripts.OnClick()
    eq(row.entry.status, "owned")
    assert(row.status.text:find("Przymierze", 1, true))
    assert(row.status.text:find("Zebrany na koncie", 1, true))
    eq(mounts.scopeTabs[2].selected.shown, true)
    ui.ShowView("companions")
    eq(ui.collections.companions.scopeTabs[2].selected.shown, true)
    ui.collections.companions.scopeTabs[1].scripts.OnClick()
    ui.ShowView("mounts")
    eq(row.shown, false)
    eq(mounts.scopeTabs[1].selected.shown, true)
    mounts.search:SetText("")
    KronikaAzerothPreferences.collectionAccountWide = savedScope
    UnitFactionGroup, UnitClass, C_MountJournal = savedFaction, savedClass, savedJournal
    KronikaAzerothPreferences.showPaidMounts = savedPaid
    KronikaAzerothPreferences.onlyMissingMounts = savedMountMissing
    ui.ShowView(savedView)
end)

test("pet cards switch species cameras and fall back when a scene has no pet actor", function()
    local savedJournal, savedMixin, createFrame = C_PetJournal, ModelSceneMixin, CreateFrame
    local pets = {[5094] = {camera = 1272, display = 361}, [70] = {camera = 1271, display = 1070}}
    C_PetJournal = {
        GetDisplayIDByIndex = function(id, index)
            eq(index, 1)
            return pets[id].display
        end,
        GetPetModelSceneInfoBySpeciesID = function(id) return pets[id].camera end,
    }
    ModelSceneMixin = {}
    local useActor = true
    CreateFrame = function(kind, name, parent, template)
        local frame = createFrame(kind, name, parent, template)
        if template == "ModelSceneMixinTemplate" then
            local wrapped = {Hide = function() frame.wrappedHidden = true end}
            local actor = {}
            local camera = {
                GetCameraType = function() return "OrbitCamera" end,
                SetTargetSpline = function(self, spline) self.spline = spline end,
                SetTarget = function(self, ...) self.target = {...} end,
                SetMinZoomDistance = function(self, value) self.minDistance = value end,
                SetMaxZoomDistance = function(self, value) self.maxDistance = value end,
                SetZoomDistance = function(self, value) self.distance = value end,
                SnapAllInterpolatedValues = function(self) self.snapped = true end,
                SynchronizeCamera = function(self) self.synced = true end,
            }
            function actor:SetModelByCreatureDisplayID(id) frame.display = id; return true end
            function actor:SetOnSizeChangedCallback(callback) self.onSizeChanged = callback end
            function actor:GetActiveBoundingBox()
                if self.bounds then return unpack(self.bounds) end
            end
            function actor:GetScale() return 1 end
            function actor:SetUseCenterForOrigin(...) self.center = {...} end
            function actor:SetPosition(...) self.position = {...} end
            frame.actor, frame.orbit = actor, camera
            function frame:GetActiveCamera() return camera end
            function frame:GetCameraFieldOfView() return math.pi / 3 end
            function frame:GetActorByTag(tag)
                if tag == "wrapped" then return wrapped end
                if tag == "unwrapped" and useActor then return actor end
            end
            function frame:TransitionToModelSceneID(id)
                self.camera = id
            end
            function frame:ClearScene()
                self.camera, self.display, self.wrappedHidden = nil, nil, nil
                self.actor.onSizeChanged = nil
            end
        end
        return frame
    end
    local ui = KH.UI
    ui.OpenCompanion(KH.Companions.List(true, false, "5094")[1])
    local preview = ui.questCard.collectionPreview
    local scene = preview.scene
    eq(scene.camera, 1272)
    eq(scene.display, 361)
    eq(scene.wrappedHidden, true)
    eq(scene.mouseWheelEnabled, true)
    eq(preview.model:IsShown(), false)
    eq(preview.icon:IsShown(), false)
    eq(preview.hint:IsShown(), true)
    scene.actor:onSizeChanged()
    eq(scene.orbit.distance, nil)
    scene.actor.bounds = {-1, -1, 0, 1, 1, 4}
    scene.actor:onSizeChanged()
    local largeDistance = scene.orbit.distance
    assert(largeDistance > 0 and scene.orbit.maxDistance > largeDistance and largeDistance > scene.orbit.minDistance)
    eq(scene.actor.center[3], true)
    eq(scene.actor.position[3], 0)
    eq(scene.orbit.target[3], 0)
    eq(scene.orbit.snapped, true); eq(scene.orbit.synced, true)
    eq(scene.actor.onSizeChanged, nil)

    ui.OpenCompanion(KH.Companions.List(true, false, "70")[1])
    eq(preview.scene, scene)
    eq(scene.camera, 1271)
    eq(scene.display, 1070)
    scene.actor.bounds = {-1, -1, 0, 1, 1, 1}
    scene.actor:onSizeChanged()
    assert(scene.orbit.distance < largeDistance)

    useActor = false
    ui.OpenCompanion(KH.Companions.List(true, false, "70")[1])
    eq(scene:IsShown(), false)
    eq(scene.camera, nil)
    eq(preview.model.displayID, 1070)
    eq(preview.icon:IsShown(), true)

    ui.questCard:Hide()
    C_PetJournal, ModelSceneMixin, CreateFrame = savedJournal, savedMixin, createFrame
end)

test("main tabs share their expanded height, pager position and list typography",function()
    local ui=KH.UI
    KH.settings.expanded=false;ui.filter="ready";ui.searchText="123";ui.page=2
    ui.ShowView("zone");eq(ui.frame.height,382);eq(ui.details.shown,false)
    ui.ShowView("overall");eq(ui.zonePanel.shown,false);eq(ui.overallPanel.shown,true)
    local height, pager = ui.frame.height, bounds(ui.overviewPrev, ui.frame)
    eq(height,816);eq(KH.settings.expanded,true);eq(ui.details.shown,false)
    local panels = {{"quests", ui.questPrev}, {"books", ui.bookPrev}, {"companions", ui.collections.companions.prev},
        {"mounts", ui.collections.mounts.prev}, {"zone", ui.prev}}
    for _, pair in ipairs(panels) do
        ui.ShowView(pair[1]);eq(ui.frame.height,height)
        local position = bounds(pair[2], ui.frame)
        eq(position.y, pager.y);eq(position.x, pager.x)
    end
    local lists = {{ui.rows, "state", ui.prev}, {ui.overviewRows, "count", ui.overviewPrev},
        {ui.questRows, "state", ui.questPrev}, {ui.bookRows, "status", ui.bookPrev}, {ui.collections.companions.rows, "status", ui.collections.companions.prev},
        {ui.collections.mounts.rows, "status", ui.collections.mounts.prev}}
    local fontPath, titleSize, titleFlags = ui.overviewRows[1].name:GetFont()
    local _, detailSize, detailFlags = ui.overviewRows[1].count:GetFont()
    eq(titleSize, 10);eq(detailSize, 11)
    for _, list in ipairs(lists) do
        local rows, detailKey, prev = unpack(list)
        for _, row in ipairs(rows) do
            local path, size, flags = row.name:GetFont()
            eq(path, fontPath);eq(size, titleSize);eq(flags, titleFlags)
            path, size, flags = row[detailKey]:GetFont()
            eq(path, fontPath);eq(size, detailSize);eq(flags, detailFlags)
            local title, detail = bounds(row.name, row), bounds(row[detailKey], row)
            assert(title.y + title.h <= detail.y and detail.y + detail.h < row.height)
        end
        local last = bounds(rows[#rows], ui.frame)
        assert(last.y + last.h < bounds(prev, ui.frame).y)
    end
    eq(ui.zonePanel.shown,true);eq(ui.overallPanel.shown,false)
    eq(ui.filter,"ready");eq(ui.searchText,"123")
    eq(ui.viewTabs[1].selected.shown,true);eq(ui.viewTabs[2].selected.shown,false)
    ui.expand.scripts.OnClick()
    eq(ui.frame.height,382);eq(ui.details.shown,false)
end)

test("clicking overview opens exact zone with current details and avoids stale search",function()
    local ui=KH.UI;ui.ShowView("overall");ui.overviewTabs[1].scripts.OnClick()
    inCombat=true;ui.overviewRows[1].scripts.OnClick(ui.overviewRows[1]);eq(KH.settings.view,"overall")
    inCombat=false;ui.overviewRows[1].scripts.OnClick(ui.overviewRows[1]);drain()
    eq(KH.settings.view,"zone");eq(KH.settings.zoneID,14);eq(KH.settings.expanded,true)
    eq(ui.summary.zoneID,14);eq(ui.filter,"remaining");eq(ui.searchText,"");eq(ui.page,1)
    eq(ui.details.shown,true);eq(ui.frame.height,816)
end)

test("background refresh leaves overview rows visible and errors do not pretend to be zero progress",function()
    local ui=KH.UI;ui.UpdateOverall(overviewFixture());ui.ShowView("overall")
    local old=ui.overviewRows[1].summary
    ui.SetOverallLoading();eq(ui.overviewRows[1].summary,old);eq(ui.overviewRows[1].shown,true)
    ui.UpdateOverall(nil,"Błąd odczytu — /fc debug")
    eq(ui.overviewRows[1].shown,false);eq(ui.overviewEmpty.text,"Błąd odczytu — /fc debug")
    local unknown=KH.Core.Summarize({quest(999,nil,"UNKNOWN")})
    ui.UpdateOverall(unknown);eq(ui.overallBar.value,0)
    assert(ui.overallProgress.text:find("niepełne dane",1,true))
    ui.UpdateOverall(overviewFixture())
end)

test("overview saved view is per character and startup does not expose zone selection",function()
    local ready=Questie.API.isReady;Questie.API.isReady=false
    local a,send=freshSession({view="overall",expanded=false});send("PLAYER_LOGIN")
    eq(a.settings.view,"overall");eq(a.UI.overallPanel.shown,true);eq(a.UI.zone.enabled,false)
    eq(a.UI.overviewRows[1].shown,false)
    Questie.API.isReady=ready;a.Refresh();drain();assert(a.UI.overallSummary.zones)
    local b,login=freshSession({view="invalid"});login("PLAYER_LOGIN");drain()
    eq(b.settings.view,"zone");eq(a.settings.view,"overall")
end)

test("current zone shortcut switches from another panel and restores automatic tracking", function()
    local ui = KH.UI
    local savedZone = KH.settings.zoneID
    local savedExpanded = KH.settings.expanded
    ui.OpenOverviewZone({zoneID = 14})
    ui.ShowView("books")
    ui.currentZone.scripts.OnClick()
    eq(KH.settings.view, "zone"); eq(KH.settings.zoneID, nil)
    eq(ui.summary.zoneID, 17); eq(ui.currentZone.caption.text, "The Barrens")
    eq(KH.settings.expanded, true)
    KH.settings.zoneID, KH.settings.expanded = savedZone, savedExpanded
    KH.Refresh()
end)

test("header shortcut, collection picker, and book controls fit without overlap", function()
    local ui = KH.UI
    local oldView = KH.settings.view
    ui.ShowView("books")
    local groups = {{ui.currentZone, ui.chronicleButton}, {ui.frame.TitleText, ui.bugReport, ui.settingsButton, ui.frame.CloseButton}, ui.viewTabs,
        {ui.collectionNav}, ui.bookTabs}
    local nav = bounds(ui.collectionNav, ui.frame)
    assert(nav.y > bounds(ui.viewTabs[1], ui.frame).y + ui.viewTabs[1].height)
    eq(ui.bookMapTabs,nil)
    assert(nav.y + nav.h < bounds(ui.bookTabs[1], ui.frame).y)
    eq(#ui.bookRows,13)
    local last = bounds(ui.bookRows[13], ui.frame)
    assert(last.y + last.h < bounds(ui.bookNext, ui.frame).y)
    local questSearch = bounds(ui.globalSearch, ui.frame)
    eq(ui.globalSearchHint:GetPoint(), "CENTER")
    eq(ui.globalSearchHint.justifyH, "CENTER")
    local shortcut = bounds(ui.currentZone, ui.frame)
    local questListSearch = bounds(ui.bookSearch, ui.frame)
    eq(questSearch.x, shortcut.x)
    eq(questSearch.x + questSearch.w, questListSearch.x + questListSearch.w + 6)
    assert(questSearch.y > shortcut.y + shortcut.h)
    assert(questSearch.y + questSearch.h < bounds(ui.viewTabs[1], ui.frame).y)
    local shortcutY = bounds(ui.currentZone, ui.frame).y
    for _, widget in ipairs(groups[1]) do eq(bounds(widget, ui.frame).y, shortcutY) end
    assert(bounds(ui.bugReport,ui.frame).y + ui.bugReport.height < shortcutY)
    eq(bounds(ui.bugReport,ui.frame).y,bounds(ui.settingsButton,ui.frame).y)
    for _, group in ipairs(groups) do
        local right = 0
        for _, widget in ipairs(group) do
            local rect = bounds(widget, ui.frame)
            assert(rect.x >= right)
            right = rect.x + rect.w
            assert(right <= ui.frame.width)
        end
    end
    for _, row in ipairs(ui.bookRows) do
        local rect = bounds(row, ui.frame)
        assert(rect.y + rect.h < ui.frame.height)
    end
    local search, firstBook = bounds(ui.bookSearch, ui.frame), bounds(ui.bookRows[1], ui.frame)
    assert(search.y + search.h < firstBook.y)
    local cells = {}
    local pin = ui.currentZone.icon
    assert(pin.texture:find("Media\\Icons.tga", 1, true))
    for i, tab in ipairs(ui.viewTabs) do
        eq(tab.icon.texture, pin.texture)
        local cell = tab.icon.uv[1] .. ":" .. tab.icon.uv[3]
        assert(not cells[cell])
        cells[cell] = true
        assert(i == 4 and tab.icon.vertexColor[1] > .9 or i ~= 4 and tab.icon.vertexColor[1] < .8)
    end
    assert(pin.uv[3] > ui.viewTabs[1].icon.uv[3])
    ui.ShowView(oldView)
end)

test("full navigation and filter captions fit in English and Polish", function()
    local savedPrefs, savedSettings = KronikaAzerothPreferences, KronikaHordySettings
    for _, locale in ipairs({"enUS", "plPL"}) do
        KronikaAzerothPreferences = {locale = locale, ultraCompletionist = false}
        local instance, login = freshSession({})
        login("PLAYER_LOGIN")
        local ui = instance.UI
        for _, group in ipairs({ui.viewTabs, ui.instanceTabs, ui.overviewTabs, ui.tabs, ui.questTabs, ui.bookTabs,
            ui.collections.mounts.scopeTabs, ui.collections.companions.scopeTabs, ui.collections.toys.scopeTabs}) do
            local edge = 0
            for _, tab in ipairs(group) do
                local rect = bounds(tab, ui.frame)
                local textWidth = bounds(tab.caption, ui.frame).w
                assert(textWidth >= tab.caption:GetUnboundedStringWidth(), locale .. ": " .. tab.caption.text)
                assert(rect.x >= edge)
                edge = rect.x + rect.w
            end
            assert(edge <= ui.frame.width)
        end
        drain()
    end
    KronikaAzerothPreferences, KronikaHordySettings = savedPrefs, savedSettings
end)

test("overview controls fit the frame without overlap",function()
    local ui=KH.UI;ui.ShowView("overall")
    local controls={ui.overviewSearch,ui.overviewPrev,ui.overviewNext,ui.overviewFoot,ui.overallBar,ui.lock,ui.refresh,
        ui.overallExtras,ui.worldLore,ui.reputations,ui.overviewHideCompleted,ui.overviewHideCompleted.captionButton}
    local extras,rep,lore=bounds(ui.overallExtras,ui.frame),bounds(ui.reputations,ui.frame),bounds(ui.worldLore,ui.frame)
    assert(rep.y==lore.y and rep.x>=lore.x+lore.w+5 and rep.y>=extras.y+extras.h+8)
    local search,filter=bounds(ui.overviewSearch,ui.frame),bounds(ui.overviewHideCompleted,ui.frame)
    assert(search.y==filter.y and search.x+search.w+8<=filter.x)
    for _,group in ipairs({ui.viewTabs,ui.overviewTabs,ui.overviewRows}) do
        for _,w in ipairs(group) do table.insert(controls,w) end
    end
    for _,w in ipairs(controls) do
        local r=bounds(w,ui.frame)
        assert(r.x>=24 and r.x+r.w<=ui.frame.width-24 and r.y>=80 and r.y+r.h<=ui.frame.height-18)
    end
    for i=2,#ui.overviewRows do
        local p,r=bounds(ui.overviewRows[i-1],ui.frame),bounds(ui.overviewRows[i],ui.frame)
        assert(r.y>=p.y+p.h)
    end
    for _, row in ipairs(ui.overviewRows) do
        local bar, count = bounds(row.bar, row), bounds(row.count, row)
        assert(bar.w > row.width * .65)
        assert(count.x > bar.x + bar.w and count.x - bar.x - bar.w <= 10)
        assert(count.y + count.h <= row.height)
    end
    ui.ShowView("zone")
end)

test("global quest list sorts confirmed gaps by level and filters quests that can be picked up",function()
    local entries={
        quest(301,false,"LEVEL_TOO_LOW",{name="Future",level=4}),
        quest(302,false,"AVAILABLE",{name="Available",level=9,zoneOrSort=14}),
        quest(303,false,"AVAILABLE",{name="Active",level=3,active=true}),
        quest(304,false,"AVAILABLE",{name="Ready",level=2,active=true,readyForTurnIn=true}),
        quest(305,false,"AVAILABLE",{name="Scaled",level=-1}),
        quest(306,true,"AVAILABLE",{name="Completed",level=1,active=true,repeatable=true}),
        quest(307,nil,"AVAILABLE",{name="Unconfirmed",level=1}),
        quest(308,false,"EXCLUSIVE_COMPLETED",{name="Exclusive",level=1,breadcrumb=309}),
        quest(309,false,"AVAILABLE",{name="Breadcrumb",level=9,breadcrumb=302}),
        quest(310,false,"BLACKLISTED",{name="Hidden",level=1}),
    }
    for i=1,10 do entries[#entries+1]=quest(320+i,false,"AVAILABLE",{name="Later "..i,level=15+i}) end
    local ui=KH.UI
    ui.UpdateOverall(KH.Core.Summarize(entries))
    ui.viewTabs[3].scripts.OnClick()
    eq(ui.questPanel.shown,true);eq(ui.overallPanel.shown,false);eq(ui.zonePanel.shown,false)
    eq(ui.viewTabs[3].selected.shown,true);eq(ui.questPages.text,"1–12 z 16")
    local function id(index) return ui.questRows[index].quest.id end
    eq(id(1),304);eq(id(2),303);eq(id(3),301);eq(id(4),302);eq(id(5),309)
    local readyColor, availableColor = ui.questRows[1].icon.vertexColor, ui.questRows[4].icon.vertexColor
    assert(readyColor[2] > readyColor[1])
    assert(availableColor[1] > availableColor[2])
    assert(ui.questRows[4].state.text:find("Durotar",1,true))
    ui.questNext.scripts.OnClick();eq(ui.questPages.text,"13–16 z 16");eq(id(4),305)
    assert(ui.questRows[4].name.text:find("[?]", 1, true))
    ui.questTabs[2].scripts.OnClick()
    eq(ui.questPage,1);eq(ui.questPages.text,"1–12 z 15")
    eq(id(1),304);eq(id(2),303);eq(id(3),302)
    ui.questTabs[3].scripts.OnClick()
    eq(ui.questPage,1);eq(ui.questPages.text,"1–1 z 1");eq(id(1),304)
    ui.questTabs[4].scripts.OnClick()
    eq(ui.questPage,1);eq(ui.questPages.text,"1–12 z 13")
    eq(id(1),302);eq(id(2),309)
    ui.questSearch:SetText("Durotar");ui.questSearch.scripts.OnTextChanged(ui.questSearch,true)
    eq(ui.questPages.text,"1–1 z 1");eq(id(1),302)
    ui.questSearch:SetText("302");ui.questSearch.scripts.OnTextChanged(ui.questSearch,true)
    eq(ui.questPages.text,"1–1 z 1");eq(id(1),302)
    ui.questRows[1].scripts.OnClick(ui.questRows[1])
    eq(ui.questCard.TitleText.text,"Available")
    assert(ui.questCard.meta.text:find("#302",1,true))
    assert(ui.questCard.meta.text:find("[9]",1,true))
    assert(ui.questCard.meta.text:find("Zaległe › Durotar",1,true))
    assert(ui.questRows[1].name.text:find("[9]",1,true))
    ui.questCard.previous()
    eq(ui.questFilter,"available");eq(ui.questSearch:GetText(),"302")
    local previous=ui.questRows[1].quest
    ui.SetOverallLoading()
    eq(ui.questRows[1].quest,previous)
    entries[2].active=true
    ui.UpdateOverall(KH.Core.Summarize(entries))
    eq(ui.questRows[1].shown,false);eq(ui.questEmpty.text,"Brak dopasowań.")
    ui.ShowView("zone")
end)

test("header search includes completed quests outside the current zone without changing view settings", function()
    local ui = KH.UI
    local previousZone, previousExpanded = KH.settings.zoneID, KH.settings.expanded
    ui.UpdateOverall(KH.Core.Summarize({
        quest(301, false, "LEVEL_TOO_LOW", {name = "The Needle Again", level = 4}),
        quest(302, true, "AVAILABLE", {name = "Needle", level = 9, zoneOrSort = 14}),
        quest(303, false, "AVAILABLE", {name = "Needle Supply", level = 3, active = true}),
        quest(304, false, "BLACKLISTED", {name = "Needle Test", level = 1}),
    }))
    ui.ShowView("zone")
    KH.settings.zoneID, KH.settings.expanded = 16591, false
    ui.Layout()
    local collapsedHeight = ui.frame.height
    local search = ui.globalSearch
    local function write(query)
        search:SetText(query)
        search.scripts.OnTextChanged(search, true)
    end
    write(" needle ")
    eq(ui.zonePanel.shown, false)
    eq(ui.questPanel.shown, true)
    assert(ui.frame.height > collapsedHeight)
    eq(ui.questRows[1].quest.id, 302)
    eq(ui.questRows[1].quest.status, "done")
    assert(ui.questRows[1].state.text:find("Durotar", 1, true))
    eq(ui.questRows[2].quest.id, 303)
    eq(ui.questRows[3].quest.id, 301)
    eq(ui.questRows[4].shown, false)
    eq(ui.questTabs[1].shown, false)
    eq(KH.settings.view, "zone")
    eq(KH.settings.zoneID, 16591)
    write("#302")
    eq(ui.questRows[1].quest.id, 302)
    eq(ui.questRows[2].shown, false)
    ui.questRows[1].scripts.OnClick(ui.questRows[1])
    eq(ui.questCard.TitleText.text, "Needle")
    ui.questCard.previous()
    eq(search:GetText(), "#302")
    search.scripts.OnEscapePressed(search)
    eq(ui.zonePanel.shown, true)
    eq(ui.frame.height, collapsedHeight)
    eq(search:GetText(), "")
    assert(ui.globalSearchHint.shown)
    KH.settings.zoneID, KH.settings.expanded = previousZone, previousExpanded
    ui.Layout()
end)

test("Recipe cards show the finished item's art and native effects, including late loads", function()
    local oldItems, oldTooltip, oldMixin, oldSpells = C_Item, C_TooltipInfo, Item, C_Spell
    local oldSources = KH.Cooking.Sources
    KH.Cooking.Sources = function() return {} end
    local collection = KH.UI.collections.recipes
    local function dish(id)
        return {id = id, name = KH.CookingData[id].name, recipe = KH.CookingData[id], status = "missing"}
    end
    local fish, stew = dish(7753), dish(2543)
    local cached, onLoad, effects = {}, {}, {}
    local function open(entry)
        KH.UI.OpenCollectionEntry(collection, entry)
        return KH.UI.questCard
    end
    C_Item = {GetItemIconByID = function(id)
        assert(id == fish.recipe.output or id == stew.recipe.output)
        return cached[id] and id + 10000
    end}
    C_TooltipInfo = {GetItemByID = function(id) return {lines = effects[id]} end}
    Item = {CreateFromItemID = function(_, id) return {
        IsItemDataCached = function() return cached[id] == true end,
        ContinueOnItemLoad = function(_, callback) onLoad[id] = callback end,
    } end}
    C_Spell = nil
    local card = open(fish)
    local first = card.sections[1]
    eq(first.body:GetText(), KH.Locale.Text("recipes.loading_product"))
    eq(card.sections[2].title:GetText(), KH.Locale.Text("recipes.ingredients"))
    local fishLoaded = assert(onLoad[4592])
    cached[733] = true
    effects[733] = {{leftText = "Użycie: Przywraca zdrowie. Po 10 sek. jedzenia zyskujesz premię do wytrzymałości."},
        {leftText = "Use: Another effect."}, {leftText = "Sell Price: 4"}}
    open(stew)
    cached[4592] = true
    effects[4592] = {{leftText = "Longjaw Mud Snapper"}, {leftText = "|cff00ff00Use: Restores health over time.|r"}}
    fishLoaded()
    eq(first.icon.texture, 10733)
    assert(first.paper:IsShown() and first.itemRim:IsShown() and not first.accent:IsShown())
    local rim, body = bounds(first.itemRim, first.frame), bounds(first.body, first.frame)
    assert(rim.x + rim.w <= body.x and rim.y + rim.h <= first.frame.height)
    eq(first.body:GetText(), "Przywraca zdrowie. Po 10 sek. jedzenia zyskujesz premię do wytrzymałości.\nAnother effect.")
    assert(not card.copyText:find("Sell Price", 1, true))
    cached[4592], effects[4592] = nil, nil
    open(fish)
    card.scroll:SetVerticalScroll(19)
    cached[4592], effects[4592] = true, {{leftText = "|cff00ff00Use: Restores health over time.|r"}}
    onLoad[4592]()
    eq(first.icon.texture, 14592)
    eq(first.body:GetText(), "Restores health over time.")
    eq(card.scroll:GetVerticalScroll(), 19)
    assert(card.copyText:find("Restores health over time.", 1, true))
    effects[4592] = {}
    C_Item.GetItemSpell = function(id) eq(id, 4592); return "Food", 433 end
    C_Spell = {GetSpellDescription = function(id) eq(id, 433); return "Food spell description" end}
    eq(select(2, KH.Cooking.Product(4592)), "Food spell description")
    local oldHyperlink = methods.SetHyperlink
    C_Item = {GetItemInfoInstant = function() return 4592, nil, nil, nil, 14592 end}
    C_TooltipInfo = nil
    methods.SetHyperlink = function(self, link)
        eq(link, "item:4592")
        self:AddLine("Longjaw Mud Snapper")
        self:AddLine("Use: Restores health over time.")
        self:AddLine("Sell Price: 4")
    end
    local icon, effect = KH.Cooking.Product(4592)
    eq(icon, 14592); eq(effect, "Restores health over time.")
    methods.SetHyperlink = oldHyperlink
    C_TooltipInfo = {GetItemByID = function() return {lines = {{leftText = "Requires Level 5"}}} end}
    open(fish)
    drain()
    eq(first.body:GetText(), KH.Locale.Text("recipes.no_effect"))
    card:Hide()
    C_Item, C_TooltipInfo, Item, C_Spell = oldItems, oldTooltip, oldMixin, oldSpells
    KH.Cooking.Sources = oldSources
end)

test("standalone recipe header moves the card and each Big Bear Steak vendor opens its own map", function()
    local oldSources, oldTomTom, oldOpen = KH.Cooking.Sources, TomTom, C_Map.OpenWorldMap
    local oldPosition = KH.settings.detailCardPosition
    local vendors = {
        { area=331, map=1440, x=50, y=66.6, title="Ulthaan" },
        { area=405, map=1443, x=40.5, y=79.3, title="Super-Seller 680" },
    }
    KH.Cooking.Sources = function()
        return {{kind="vendor", title=vendors[1].title, points={vendors[1]}},
                {kind="vendor", title=vendors[2].title, points={vendors[2]}}}
    end
    local recipe = KH.CookingData[3397]
    local entry = {id=3397, name=recipe.name, recipe=recipe, status="missing"}
    local ui = KH.UI
    local function open()
        ui.OpenCollectionEntry(ui.collections.recipes, entry)
        return ui.questCard
    end
    local card = open()
    local starts, stops = 0, 0
    card.StartMoving = function() starts = starts + 1 end
    card.StopMovingOrSizing = function() stops = stops + 1 end
    card.dragHandle.scripts.OnDragStart()
    card:ClearAllPoints()
    card:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 90, -65)
    card.dragHandle.scripts.OnDragStop()
    eq(starts, 1); eq(stops, 1)
    eq(KH.settings.detailCardPosition.x, 90); eq(KH.settings.detailCardPosition.y, -65)

    local mark, opened
    TomTom = {AddWaypoint=function(_, map, x, y, opts) mark = {map, x, y, opts.title}; return {} end}
    C_Map.OpenWorldMap = function(map) opened = map end
    for _, vendor in ipairs(vendors) do
        open()
        eq(card:GetPoint(), "TOPLEFT")
        mark, opened = nil, nil
        for _, row in ipairs(card.actions) do
            if row.shown and row.text:find(vendor.title, 1, true) then row.scripts.OnClick(row); break end
        end
        eq(opened, vendor.map); eq(mark[1], vendor.map); eq(mark[2], vendor.x / 100)
        eq(mark[3], vendor.y / 100); eq(mark[4], vendor.title); eq(card:IsShown(), false)
    end
    card.StartMoving, card.StopMovingOrSizing = nil, nil
    card:ClearAllPoints(); card:SetPoint("CENTER")
    KH.settings.detailCardPosition = oldPosition
    KH.Cooking.Sources, TomTom, C_Map.OpenWorldMap = oldSources, oldTomTom, oldOpen
end)

test("Cooking tracks learned spells per character, filters local sources, and maps the ingredient search result", function()
    local oldKnown, oldAPI, side = IsPlayerSpell, C_TradeSkillUI, UnitFactionGroup
    local oldNPC, oldItem, oldZone = qdb.QueryNPCSingle, qdb.QueryItemSingle, KH.Adapter.CurrentZone
    local oldMap = KH.Adapter.UiMap
    local oldSaved, oldScan, oldDB = KH.settings.cookingLearned, KH.settings.cookingScanned, KH.CookingData
    local oldOpen = KH.Compendium.OpenMap
    local scroll = oldDB[7753]
    eq(scroll.scroll, 6328)
    eq(scroll.ingredients[1][1], 6289)
    KH.CookingData = {[7753] = scroll, [2538] = oldDB[2538]}
    KH.settings.cookingLearned = nil
    UnitFactionGroup = function() return "Alliance" end
    KH.Adapter.CurrentZone = function() return 12 end
    KH.Adapter.UiMap = function(area) if area == 12 then return 1429 end end
    qdb.QueryItemSingle = function(id, key)
        if id == 6328 and key == "vendors" then return {66, 3086} end
        if id == 6289 and key == "name" then return "Raw Longjaw Mud Snapper" end
    end
    qdb.QueryNPCSingle = function(id, key)
        if key == "friendlyToFaction" then return id == 66 and "A" or "H" end
        if key == "name" then return "Tharynn Bouden" end
        if key == "spawns" then return {[12] = {{41.8, 67.1}}} end
    end
    IsPlayerSpell = function() return false end
    local ui = KH.UI
    ui.ShowCompact("recipes")
    local list = ui.collections.recipes
    list.search:SetText("raw longjaw mud snapper")
    list.search.scripts.OnTextChanged(list.search, true)
    eq(list.rows[1].entry.id, 7753)
    eq(list.rows[1].entry.status, "missing")
    eq(#KH.Cooking.Sources(list.rows[1].entry), 1)
    list.scopeTabs[2].scripts.OnClick()
    assert(ui.collectionNav.count:GetText():find("0 / 1", 1, true))
    list.rows[1].scripts.OnClick(list.rows[1])
    local spot
    KH.Compendium.OpenMap = function(points) spot = points[1]; return true end
    for _, action in ipairs(ui.questCard.actions) do
        if action.shown and action.text:find("Tharynn Bouden", 1, true) then action.action(); break end
    end
    assert(spot and spot.map == 1429 and spot.x == 41.8)
    local linked, learned = true, true
    C_TradeSkillUI = {
        IsTradeSkillLinked = function() return linked end,
        GetBaseProfessionInfo = function() return {professionID = 185} end,
        GetAllRecipeIDs = function() return {7753} end,
        GetRecipeInfo = function() return {learned = learned} end,
    }
    KH.Cooking.Scan()
    eq(KH.settings.cookingLearned, nil)
    linked = false
    event("NEW_RECIPE_LEARNED", 7753)
    drain()
    eq(list.rows[1].entry.status, "owned")
    assert(ui.collectionNav.count:GetText():find("100%", 1, true))
    assert(list.sourceCount:GetText():find("|cff73cf73", 1, true))
    eq(list.completeIcon.shown, true)
    eq(#KH.Cooking.List(nil, true, "6289", false, true), 0)
    local firstChar = KH.settings.cookingLearned
    KH.settings.cookingLearned = nil
    eq(KH.Cooking.List(nil, false, "6289")[1].status, "missing")
    eq(firstChar[7753], true)
    ui.ShowView("zone")
    list.zoneOnly = nil
    KH.CookingData, KH.settings.cookingLearned, KH.settings.cookingScanned = oldDB, oldSaved, oldScan
    qdb.QueryNPCSingle, qdb.QueryItemSingle = oldNPC, oldItem
    KH.Adapter.CurrentZone, KH.Adapter.UiMap, KH.Compendium.OpenMap = oldZone, oldMap, oldOpen
    IsPlayerSpell, C_TradeSkillUI, UnitFactionGroup = oldKnown, oldAPI, side
end)

test("collection tabs remember the last selected collection and refresh Toy Box ownership", function()
    local oldToyBox, oldHasToy, oldFaction = C_ToyBox, PlayerHasToy, UnitFactionGroup
    local oldAccountScope = KronikaAzerothPreferences.collectionAccountWide
    local owned = {[289439] = true}
    C_ToyBox = {GetToyInfo = function(id)
        if id == 279471 then return id, "Alcaz Operative Insignia" end
    end}
    PlayerHasToy = function(id) return owned[id] == true end
    UnitFactionGroup = function() return "Horde" end
    KronikaAzerothPreferences.collectionAccountWide = false
    local ui = KH.UI
    local rows, counts = KH.Toys.List(true, true, "", false)
    assert(counts.ready)
    eq(counts.owned, 1)
    eq(counts.target, 15)
    eq(#rows, 14)
    eq(#KH.Toys.List(false, false, "280740", false), 0)
    eq(#KH.Toys.List(true, false, "276896", false), 0)
    eq(KH.Toys.List(true, false, "276896", true)[1].faction, "Alliance")
    eq(#KH.Toys.List(true, false, "288185", true), 0)
    ui.ShowView("books")
    ui.collectionNav.scripts.OnClick()
    local tiles = ui.collectionMenu.tiles
    eq(tiles[1].selected.shown, true)
    tiles[4].scripts.OnClick(tiles[4])
    eq(ui.collectionMenu.shown,false)
    eq(ui.viewTabs[4].selected.shown, true)
    ui.ShowView("zone")
    eq(ui.collectionNav.shown, false)
    ui.viewTabs[4].scripts.OnClick(ui.viewTabs[4])
    eq(KH.settings.view, "toys")
    ui.collectionNav.scripts.OnClick()
    eq(tiles[4].selected.shown, true)
    ui.collectionNav.scripts.OnClick()
    local toys = ui.collections.toys
    toys.search:SetText("#279471")
    toys.search.scripts.OnTextChanged(toys.search, true)
    eq(toys.rows[1].entry.status, "missing")
    toys.rows[1].scripts.OnClick(toys.rows[1])
    eq(ui.questCard.TitleText.text, "Alcaz Operative Insignia")
    assert(not ui.questCard.collectionPreview or not ui.questCard.collectionPreview.shown)
    owned[279471] = true
    event("TOYS_UPDATED")
    eq(toys.rows[1].entry.status, "owned")
    eq(ui.questCard.collection.entry.status, "owned")
    ui.ShowView("zone")
    KronikaAzerothPreferences.collectionAccountWide = oldAccountScope
    C_ToyBox, PlayerHasToy, UnitFactionGroup = oldToyBox, oldHasToy, oldFaction
end)

test("details show start, objectives, item sources, turn-in and prerequisites without false coordinates",function()
    local savedNPC,savedObject,savedItem=qdb.QueryNPCSingle,qdb.QueryObjectSingle,qdb.QueryItemSingle
    local savedObjectives=C_QuestLog.GetQuestObjectives
    local barred=9876
    data[barred]={name="Follow the plans",questLevel=35,requiredLevel=30,zoneOrSort=17,
        startedBy={{11}},finishedBy={nil,{21}},objectivesText={"Retrieve the plans."},
        objectives={{{12}},{{22}},{{30},{32}}},sourceItemId=32,requiredSourceItems={31,32},preQuestSingle={1,6},
        preQuestGroup={3},triggerEnd={"Go to the tower",{[17]={{20.4,18.5}}}},nextQuestInChain=4}
    local npcs={
        [11]={name="Starter",spawns={[17]={{-1,-1},{25,51}},[14]={{11,12}}}},
        [12]={name="Foreman",spawns={[17]={{42.6,18.4}}},
            waypoints={[17]={{{42.6,18.4},{45.3,24.1},{47.5,29.9}}}}},
    }
    local objects={
        [21]={name="Finished bundle",spawns={[14]={{-1,-1}}}},
        [22]={name="Door",spawns={[17]={{43.3,20.3}}}},
        [23]={name="Lockbox",spawns={[17]={{47.8,22.3}}}},
    }
    local items={[30]={name="Plans",objectDrops={23}},[31]={name="Key",npcDrops={12}},[32]={name="Note",npcDrops={12}}}
    qdb.QueryNPCSingle=function(id,field) return npcs[id] and npcs[id][field] end
    qdb.QueryObjectSingle=function(id,field) return objects[id] and objects[id][field] end
    qdb.QueryItemSingle=function(id,field) return items[id] and items[id][field] end
    C_QuestLog.GetQuestObjectives=function() return {{text="1/1 Key",finished=true}} end
    activeIDs[6]=true
    local q=KH.Adapter.ReadQuest(barred,KH.Adapter.Snapshot())
    q.active=true;q.status="active"
    KH.UI.QuestDetails(q)
    local text=KH.UI.questCard.copyText
    for _,expected in ipairs({"min. poziom 30","Wymaga jednego z poniższych",
        "Done\nUkończone","Another zone\nW dzienniku","Wymaga wszystkich poniższych",
        "Gdzie wziąć\nNPC · Starter — The Barrens 25.0, 51.0 / Durotar 11.0, 12.0",
        "Co zrobić\nRetrieve the plans.","1/1 Key · gotowe","Cel · Foreman — The Barrens 42.6, 18.4",
        "Obiekt · Door — The Barrens 43.3, 20.3","Przedmiot · Plans\n  Obiekt · Lockbox — The Barrens 47.8, 22.3",
        "Potrzebny przedmiot · Key\n  Wypada z · Foreman","Potrzebny przedmiot · Note\n  Dostajesz przy przyjęciu",
        "Go to the tower — The Barrens 20.4, 18.5","Gdzie oddać\nObiekt · Finished bundle — Durotar",
        "Następny etap\nOptional\nDo wzięcia wg Questie"}) do
        assert(text:find(expected,1,true),expected)
    end
    assert(not text:find("-1.0",1,true))
    assert(not text:find("Przedmiot · Note",1,true))
    local card=KH.UI.questCard
    local points=KH.Adapter.Details(q).waypoints
    local battle=points.start
    eq(#battle,2);eq(battle[1].map,1413);eq(battle[2].map,1411)
    eq(points.objectives[3].x,47.5);eq(points.objectives[3].title,"Foreman · trasa")
    assert(not text:find("Kopiuj /way",1,true))
    local matchedWaypoint, matchedChain=false,false
    for _,control in ipairs(card.actions) do
        if control.shown and control.text:find("NPC · Starter",1,true) and not matchedWaypoint then
            eq(control.marker.text,"Mapa ›")
            control.scripts.OnClick(control)
            eq(KH.UI.textWindow.shown,false)
            eq(card.feedback.shown,true)
            eq(card.feedback.text,"Mapa nie przyjęła waypointu.")
            matchedWaypoint=true
        elseif control.shown and control.text:find("Optional\n",1,true) then
            control.scripts.OnClick(control)
            eq(card.TitleText.text,"Optional")
            card.back.scripts.OnClick()
            eq(card.TitleText.text,q.name)
            matchedChain=true
        end
    end
    assert(matchedWaypoint and matchedChain)
    KH.UI.questCard:Hide()
    data[barred]=nil
    activeIDs[6]=nil
    qdb.QueryNPCSingle,qdb.QueryObjectSingle,qdb.QueryItemSingle=savedNPC,savedObject,savedItem
    C_QuestLog.GetQuestObjectives=savedObjectives
end)

test("Elmpaw search areas and paladin clues open the selected waypoint on its own map", function()
    local locale = KH.Locale.Current()
    local savedTom, savedPoint = TomTom, UiMapPoint
    local savedOpen, savedCan, savedSet = C_Map.OpenWorldMap, C_Map.CanSetUserWaypointOnMap, C_Map.SetUserWaypoint
    local elmpaw = {id=91746, name="Elmpaw's Head", status="available", zoneOrSort=12}
    local darkness = {id=95771, name="A Taste of Darkness", status="available", zoneOrSort=12}
    local placed, opened = {}, nil
    local function record(map, x, y)
        placed[#placed + 1] = {map, x, y}
        return true
    end
    local function click(label)
        for _, button in ipairs(KH.UI.questCard.actions) do
            if button.shown and button.text == label then
                button.scripts.OnClick(button)
                return
            end
        end
        error("Missing map button: " .. label)
    end
    local function lastPin(map, x, y)
        local mark = placed[#placed]
        eq(mark[1], map); eq(mark[2], x/100); eq(mark[3], y/100); eq(opened, map)
    end
    C_Map.OpenWorldMap = function(map) opened = map end
    KH.Locale.Set("plPL")
    TomTom = {AddWaypoint=function(_, map, x, y) return record(map, x, y) end}
    KH.UI.QuestDetails(elmpaw)
    click(KH.Locale.Text("map.mark_search_areas"))
    eq(#placed, 2); eq(placed[1][2], .75); eq(placed[1][3], .38); lastPin(1429, 82, 85)

    TomTom = nil
    UiMapPoint = {CreateFromCoordinates=function(map, x, y) return {map, x, y} end}
    C_Map.CanSetUserWaypointOnMap = function() return true end
    C_Map.SetUserWaypoint = function(point) return record(unpack(point)) end
    for _, code in ipairs({"plPL", "enUS"}) do
        KH.Locale.Set(code)
        KH.UI.QuestDetails(elmpaw)
        click(KH.Locale.Text("map.elmpaw_lake")); lastPin(1429, 75, 38)
        click(KH.Locale.Text("map.elmpaw_tower")); lastPin(1429, 82, 85)
        KH.UI.QuestDetails(darkness)
        click(KH.Locale.Text("map.darkness_romulus")); lastPin(1453, 49.6, 45.8)
        click(KH.Locale.Text("map.darkness_note")); lastPin(1453, 45.2, 43.6)
        click(KH.Locale.Text("map.darkness_ada")); lastPin(1431, 4.4, 28.4)
    end
    darkness.status = "ready"
    KH.UI.QuestDetails(darkness)
    local detail = KH.Adapter.Details(darkness)
    click(detail.finish[1]); lastPin(1431, 4.4, 28.4)
    KH.UI.questCard:Hide()
    TomTom, UiMapPoint = savedTom, savedPoint
    C_Map.OpenWorldMap, C_Map.CanSetUserWaypointOnMap, C_Map.SetUserWaypoint = savedOpen, savedCan, savedSet
    KH.Locale.Set(locale)
end)

test("quest card shows the Polish entry, scales to fit and clears it for another quest",function()
    local swampIDs={698,699,1116,1389,1392,1393,1396,1398,1418,1421,1422,1423,1424,1425,
        1426,1427,1428,1429,1430,2622,2623,3374,3512,93176,93429,93430,93464,93585,93663,94929}
    for _,id in ipairs(swampIDs) do assert(KH.QuestLore[id].description~="",id) end
    local ui=KH.UI
    local previousScale=KH.settings.scale
    KH.settings.scale=1.5
    UIParent:SetSize(1024,680)
    ui.QuestDetails({id=93663,name="Lost in Transit",status="active",zoneOrSort=8,requiredLevel=30})
    local card=ui.questCard
    eq(card.TitleText.text,"Lost in Transit")
    eq(card.sections[1].title.text,"O co chodzi")
    local page, heading = bounds(card.scroll,card), bounds(card.sections[1].title,card)
    assert(heading.x>page.x and heading.x+heading.w<page.x+page.w)
    assert(card.sections[1].body.textColor[1]>.85)
    local title, meta = bounds(card.TitleText,card), bounds(card.meta,card)
    local _,metaSize=card.meta:GetFont()
    eq(metaSize,14)
    assert(meta.y>=title.y+title.h and meta.y-title.y-title.h<=8)
    assert(page.y>=meta.y+meta.h and page.y<=92, tostring(page.y))
    assert(card.sections[1].body.text:find("Gobliński kurier",1,true))
    assert(card.copyText:find("Mangled Corpse",1,true))
    assert(card.copyText:find("https://www.wowhead.com/forever/quest=93663",1,true))
    assert(card.height*card.scale<=UIParent.height-24)
    for _,w in ipairs(widgets) do
        if w.parent==card and w.kind=="Button" and w.text=="Treść do skopiowania" then
            w.scripts.OnClick()
            break
        end
    end
    eq(ui.textWindow.box.text,card.copyText);eq(ui.textWindow.box.focus,true)
    local longTitle="Find the Adventurer Who Went to the Far Side of the Mountains and Bring Back the Letter"
    ui.QuestDetails({id=1,name=longTitle,status="done",zoneOrSort=17})
    eq(card,ui.questCard)
    assert(not card.copyText:find("Gobliński kurier",1,true))
    eq(card.sections[1].title.text,"Cel zadania")
    assert(not card.copyText:find("Polskie tłumaczenie",1,true))
    eq(card.sections[4].title.text, KH.Locale.Text("reward.title"))
    local reward = card.sections[4]
    assert(reward.paper:IsShown() and reward.itemRim:IsShown() and not reward.accent:IsShown())
    assert(card.sections[1].accent:IsShown())
    if card.sections[1].paper then
        assert(not card.sections[1].paper:IsShown() and not card.sections[1].itemRim:IsShown())
    end
    assert(not card.sections[5].title.shown)
    local wrappedTitle, nextMeta = bounds(card.TitleText,card), bounds(card.meta,card)
    assert(nextMeta.y>meta.y and nextMeta.y>=wrappedTitle.y+wrappedTitle.h)
    eq(ui.textWindow.shown,false)
    card:Hide()
    KH.settings.scale=previousScale
    UIParent:SetSize(1600,900)
end)

test("the two Biting the Hand cards show the lore for their own quest IDs",function()
    local ui=KH.UI
    ui.QuestDetails({id=94961,name="Biting the Hand",status="active",zoneOrSort=16591})
    local card=ui.questCard
    eq(card.sections[1].title.text,"O co chodzi")
    assert(card.sections[1].body.text:find("kości z ich palców",1,true))
    assert(card.copyText:find("https://www.wowhead.com/forever/quest=94961",1,true))
    ui.QuestDetails({id=94963,name="Biting the Hand",status="active",zoneOrSort=16591})
    eq(card.sections[1].title.text,"O co chodzi")
    assert(card.sections[1].body.text:find("wydostać się z ruin",1,true))
    assert(card.copyText:find("https://www.wowhead.com/forever/quest=94963",1,true))
    assert(not card.copyText:find("https://www.wowhead.com/forever/quest=94961",1,true))
    card:Hide()
end)

test("Riverglades and Krol'dok lore covers every reviewed quest ID with a distinct description",function()
    -- QuestieDB 1.1.7 cross-checked with the Forever 1.60.1.71139 quest catalog.
    local riverglades = {
        93786, 93787, 93788, 93971, 93976, 94480, 94481, 94483, 94532, 94533, 94535,
        94556, 94613, 94614, 94615, 94617, 94618, 94668, 94669, 94670, 94672, 94678,
        94679, 94680, 94727, 94733, 94734, 94737, 94739, 94744, 94745, 94748, 94768,
        94829, 94832, 94842, 94843, 94857, 94858, 94861, 94877, 94879, 94881, 94884,
        94885, 94886, 94887, 94888, 94889, 94890, 94891, 94892, 94893, 94894, 94907,
        94923, 94924, 94925, 94926, 94927, 94928, 94931, 94961, 94962, 94963, 94964,
        94965, 94992, 94999, 95033, 95059, 95062, 95063, 95064, 95066, 95118, 95119,
        95120, 95121, 95122, 95123, 95124, 95147, 95148, 95156, 95162, 95163, 95165,
        95181, 95183, 95184, 95219, 95254, 95260, 95261, 95267, 95278, 95288, 95293,
        95294, 95295, 95296, 95312, 95321, 95322, 95325, 95326, 95327, 95329, 95330,
        95383, 95417, 95418, 95420, 95424, 95425, 95426, 95427, 95428, 95431, 95432,
        95433, 95472, 95561, 95562, 95601, 95602, 95603, 95613, 95615, 95642, 95643,
        95792, 95882, 95912, 95913, 95934, 95935, 95936, 95943, 95951, 95955, 95957,
        95961, 95975, 95982, 95983, 95984, 95986, 95988, 95991, 95992, 96009, 96015,
        96026, 96027, 96028, 96063, 96067, 96081, 96082, 96083, 96084, 96085, 96103,
        96104, 96105, 96107, 96108, 96109, 96125, 96126, 97884,
    }
    local kroldok = {
        94968, 94969, 94972, 94973, 94974, 94975, 94980, 94981, 94982, 94983, 94984,
        94997, 94998, 96771,
    }
    eq(#riverglades,173)
    eq(#kroldok,14)
    local seen = {}
    for _, ids in ipairs({riverglades, kroldok}) do
        for _, id in ipairs(ids) do
            local lore = KH.QuestLore[id]
            assert(lore and lore.description:find("%S"), "Missing lore for quest " .. id)
            assert(not seen[lore.description], "Repeated lore for quest " .. id)
            seen[lore.description] = id
        end
    end
end)

test("quest cards use an explicit lore source for each faction variant when supplied",function()
    local ui = KH.UI
    local cases = {{97487, "Hordy"}, {97489, "Przymierza"}}
    for _, variant in ipairs(cases) do
        local id, faction = variant[1], variant[2]
        ui.QuestDetails({id=id,name="Inn and Out",status="active",zoneOrSort=51})
        eq(ui.questCard.sections[1].title.text,"O co chodzi")
        assert(ui.questCard.sections[1].body.text:find(faction,1,true))
        assert(ui.questCard.copyText:find("https://legacyofwarcraft.com/db/forever/quest/" .. id .. ".html",1,true))
        assert(not ui.questCard.copyText:find("wowhead.com/forever/quest=" .. id,1,true))
    end
    ui.questCard:Hide()
end)

test("Gelinda's two cards show their own lore and link to the mining story",function()
    local ui = KH.UI
    local cases = {{95792, "Clear 'em Out", "smoki"}, {95934, "Proof of Profit", "cubic draconia"}}
    for _, info in ipairs(cases) do
        ui.QuestDetails({id=info[1],name=info[2],status="done",zoneOrSort=16591})
        eq(ui.questCard.sections[1].title.text,"O co chodzi")
        assert(ui.questCard.sections[1].body.text:find(info[3],1,true))
        assert(ui.questCard.copyText:find("Historia · Łowcy i wynalazcy Riverglades",1,true))
    end
    ui.questCard:Hide()
end)

test("Polish text is read through the Rosetta Stone API and its empty rows use local notes",function()
    local ui=KH.UI
    local requested
    ForeverRosettaStoneDB = {apiVersion=3,GetQuest=function(_,id,language)
        requested=language
        if id==6 then return {description="Witaj, $N!$B$GMów sąsiedzie:Mów sąsiadko;",summary="Sprawdź wiadomość.",hasAITranslation=true} end
        if id==636 then return {title="Legendy ziemi",description=" $B ",summary="   "} end
        if id==187 then return {description="Tekst Ajecka z polskiego katalogu.",summary="Cel z dziennika."} end
        if id==1 then return {description=" ",summary="Polski cel bez opisu."} end
    end}
    ui.QuestDetails({id=6,name="Another zone",status="available",zoneOrSort=14})
    local text=ui.questCard.copyText
    eq(requested,"plPL")
    assert(text:find("Witaj, "..ui.character.text.."!\nMów sąsiedzie",1,true))
    assert(text:find("Sprawdź wiadomość.",1,true))
    assert(text:find("tłumaczenie z pomocą AI",1,true))
    local lore = KH.QuestLore[636]
    KH.QuestLore[636] = nil
    ui.QuestDetails({id=636,name="Legends of the Earth",status="available",zoneOrSort=45})
    KH.QuestLore[636] = lore
    assert(ui.questCard.copyText:find("Shards of Myzrael",1,true))
    assert(ui.questCard.copyText:find("Źródło notatki",1,true))
    assert(not ui.questCard.copyText:find("Źródło tłumaczenia",1,true))
    ui.QuestDetails({id=1,name="Done",status="done",zoneOrSort=17})
    assert(ui.questCard.copyText:find("Cel zadania\nPolski cel bez opisu.",1,true))
    assert(not ui.questCard.copyText:find("Tekst zadania po polsku",1,true))
    ui.QuestDetails({id=187,name="Tiger Mastery",status="ready",zoneOrSort=33,requiredLevel=28})
    local card=ui.questCard
    eq(card.sections[1].title.text,"Gdzie oddać")
    eq(card.sections[2].title.text,"Cel zadania")
    eq(card.sections[3].title.text,"O co chodzi")
    local _,titleSize=card.TitleText:GetFont()
    eq(titleSize,28)
    assert(card.copyText:find("Ajeck Rouack sprawdza",1,true))
    assert(card.copyText:find("Tekst zadania po polsku\nTekst Ajecka z polskiego katalogu.",1,true))
    ForeverRosettaStoneDB=nil
    ui.questCard:Hide()
end)

test("map actions use real UI map IDs, cap duplicate pins, and fall back safely",function()
    local points={{map=1413,x=25,y=51,title="Patrol"},{map=1413,x=25,y=51,title="Patrol"},
        {map=1413,x=26,y=52,title="Patrol"},{map=1411,x=11,y=12,title="Patrol"}}
    local count, opened = 0
    TomTom={AddWaypoint=function(_,map,x,y,options)
        count=count+1;eq(map,1413);eq(options.persistent,false);eq(options.source,"Forever Completionist")
        eq(x,(24+count)/100);eq(y,(50+count)/100);return {}
    end}
    C_Map.OpenWorldMap=function(map) opened=map end
    eq(KH.Compendium.OpenMap(points),true);eq(count,2);eq(opened,1413)
    TomTom=nil
    C_Map.CanSetUserWaypointOnMap=function(map) return map==1413 end
    C_Map.SetUserWaypoint=function(point)
        eq(point[1],1413);eq(point[2],.25);eq(point[3],.51);count=count+1;return true
    end
    UiMapPoint={CreateFromCoordinates=function(...) return {...} end}
    eq(KH.Compendium.OpenMap(points),true);eq(count,3)
    eq(KH.Compendium.OpenMap({points[4]}),false)
    C_Map.SetUserWaypoint=function() return false end
    opened=nil
    eq(KH.Compendium.OpenMap(points),false);eq(opened,nil)
    UiMapPoint,C_Map.CanSetUserWaypointOnMap,C_Map.SetUserWaypoint,C_Map.OpenWorldMap=nil,nil,nil,nil
end)

test("library catalog covers 40 unique books and distinguishes character progress", function()
    local books, catalog = KH.Books, KH.LibraryData.books
    local items, quests = {}, {}
    eq(#catalog, 40)
    for _, book in ipairs(catalog) do
        assert(not items[book.item] and not quests[book.quest])
        items[book.item], quests[book.quest] = book, book
        for _, spot in ipairs(book.spots) do
            assert(KH.LibraryData.zones[spot.map])
            assert(spot.x >= 0 and spot.x <= 100 and spot.y >= 0 and spot.y <= 100)
        end
    end
    local oldItems, oldFlag = C_Item, C_QuestLog.IsQuestFlaggedCompleted
    C_Item = {GetItemCount = function(id, includesBank)
        eq(includesBank, true)
        return id == 209846 and 1 or 0
    end}
    C_QuestLog.IsQuestFlaggedCompleted = function(id) return id == 78142 end
    eq(books.Status(items[209845]), "delivered")
    eq(books.Status(items[209846]), "held")
    eq(books.Status(items[215817]), "missing")
    local _, delivered, held = books.List("all")
    eq(delivered, 1); eq(held, 1)
    local missing = books.List("missing")
    eq(#missing, 38)
    local loch = books.List("zone", 1432)
    assert(#loch >= 2)
    for _, row in ipairs(loch) do eq(row.zone, "Loch Modan") end
    local found, allDelivered, allHeld, total = books.List("all", nil, "  dEmOnS  ")
    eq(#found, 1);eq(found[1].name, "Demons and You")
    eq(allDelivered, delivered);eq(allHeld, held);eq(total, 40)
    eq(#books.List("zone", 1432, "demons"), 0)
    eq(#books.List("all", nil, "%"), 0)
    found = books.List("all", nil, "215817")
    eq(#found, 1);eq(found[1].book.item, 215817)
    eq(books.Recipient(items[209845], "Horde").title, "Owen Thadd")
    eq(books.Recipient(items[228134], "Alliance").title, "Jennea Cannon")

    local isolated = {LibraryData = KH.LibraryData}
    assert(loadfile(ADDON_PATH .. "Books.lua"))("ForeverCompletionist", isolated)
    isolated.Books.NoteTurnIn(79950)
    eq(isolated.Books.Status(items[215817]), "delivered")
    C_QuestLog.IsQuestFlaggedCompleted = nil
    eq(books.Status(items[215817]), "unknown")
    C_Item, C_QuestLog.IsQuestFlaggedCompleted = oldItems, oldFlag
end)

test("books command opens list, then a localized book card with waypoint actions", function()
    local ui = KH.UI
    local oldLocale, oldFaction = KH.Locale.Current(), UnitFactionGroup
    KH.Locale.Set("plPL")
    UnitFactionGroup = function() return "Horde" end
    addonSlash("books")
    eq(KH.settings.view, "books")
    eq(ui.bookPanel.shown, true); eq(ui.viewTabs[4].selected.shown, true)
    eq(ui.collectionNav.title.text, "Książki")
    assert(ui.collectionNav.count.text:find("/ 40", 1, true))
    ui.bookNext.scripts.OnClick()
    eq(ui.bookPage, 2)
    ui.bookTabs[2].scripts.OnClick()
    eq(ui.bookFilter, "missing")
    ui.bookNext.scripts.OnClick()
    eq(ui.bookPage, 2)
    ui.ToggleSettings()
    ui.settingsPanel.bookMapTabs[2].scripts.OnClick()
    ui.ToggleSettings()
    eq(ui.bookPage,2)
    eq(KH.settings.bookMapMode, "missing")
    local first = ui.bookRows[1]
    first.scripts.OnClick(first)
    eq(ui.questCard.back.shown, true)
    assert(ui.questCard.copyText:find("Gdzie znaleźć", 1, true))
    ui.questCard.previous()
    eq(ui.questCard.shown, false)
    eq(ui.bookFilter, "missing"); eq(ui.bookPage, 2)
    eq(ui.bookSearchHint.shown, true)
    local progress = ui.collectionNav.detail
    ui.bookSearch:SetText("Demons")
    ui.bookSearch.scripts.OnTextChanged(ui.bookSearch, true)
    eq(ui.bookPage, 1);eq(ui.bookSearchHint.shown, false)
    eq(ui.bookRows[1].entry.name, "Demons and You");eq(ui.bookRows[2].shown, false)
    eq(ui.collectionNav.detail, progress);eq(KH.settings.bookMapMode, "missing")
    ui.bookRows[1].scripts.OnClick(ui.bookRows[1])
    eq(ui.questCard.TitleText.text, "Demons and You")
    ui.questCard.previous()
    eq(ui.bookSearch:GetText(), "Demons");eq(ui.bookFilter, "missing")
    ui.bookSearch:SetText("nonexistent title")
    ui.bookSearch.scripts.OnTextChanged(ui.bookSearch, true)
    eq(ui.bookEmpty.text, "Brak dopasowań.");eq(ui.bookEmpty.shown, true)
    ui.bookSearch:SetText("")
    ui.bookSearch.scripts.OnTextChanged(ui.bookSearch, true)
    eq(ui.bookSearchHint.shown, true);eq(ui.bookRows[1].shown, true)
    ui.ToggleSettings()
    ui.settingsPanel.bookMapTabs[1].scripts.OnClick()
    ui.ToggleSettings()
    eq(KH.settings.bookMapMode, false)

    local target
    for _, book in ipairs(KH.LibraryData.books) do if book.item == 215817 then target = book end end
    ui.OpenBook(target)
    assert(ui.questCard.copyText:find("ławkę", 1, true))
    assert(ui.questCard.copyText:find("Owen Thadd", 1, true))
    local placed
    TomTom = {AddWaypoint = function(_, map, x, y)
        placed = {map, x, y}
        return {}
    end}
    ui.questCard.actions[1].action()
    eq(placed[1], 1443); eq(placed[2], 55.1 / 100); eq(placed[3], 26.2 / 100)
    eq(ui.questCard.shown, false)
    TomTom = nil
    UnitFactionGroup = oldFaction
    KH.Locale.Set(oldLocale)
end)

test("all book cards offer pickup waypoints, including the reported Feralas spot", function()
    local ui = KH.UI
    local oldLocale, oldFaction = KH.Locale.Current(), UnitFactionGroup
    KH.Locale.Set("plPL")
    UnitFactionGroup = function() return "Horde" end
    for _, book in ipairs(KH.LibraryData.books) do
        ui.OpenBook(book)
        local card = ui.questCard
        eq(card.sections[1].title.text, "Gdzie znaleźć")
        for index = 1, #book.spots + 1 do
            eq(card.actions[index].marker.text, "Mapa ›")
        end
        if book.item == 220347 then
            assert(card.copyText:find(KH.Locale.Text("books.uncertain_location"), 1, true))
            local mapID
            TomTom = {AddWaypoint = function(_, map, x, y)
                mapID = map
                eq(x, 50.6 / 100); eq(y, 15.7 / 100)
                return {}
            end}
            card.actions[1].action()
            eq(mapID, 1444)
            TomTom = nil
        end
    end
    ui.questCard:Hide()
    UnitFactionGroup = oldFaction
    KH.Locale.Set(oldLocale)
end)

test("world map pins follow missing books, ignore disputed coordinates and respect the toggle", function()
    local books = KH.Books
    local oldMapRect = C_Map.GetMapRectOnMap
    local oldInitializer = ForeverCompletionistInitializeLibraryBookPin
    local oldCreateMixin, oldMixin, oldTooltip = CreateFromMixins, Mixin, GameTooltip
    local added, mapID, captured = {}, 1436
    CreateFromMixins = function(source)
        local new = {}
        for key, value in pairs(source) do new[key] = value end
        return new
    end
    Mixin = function(frame, ...)
        for index = 1, select("#", ...) do
            for key, value in pairs(select(index, ...)) do frame[key] = value end
        end
    end
    GameTooltip = {IsOwned = function() return false end}
    MapCanvasPinMixin = {}
    local map = {
        AddDataProvider = function(_, provider) captured = provider end,
        GetMapID = function() return mapID end,
        IsShown = function() return true end,
        RemoveAllPinsByTemplate = function(_, template)
            eq(template, "ForeverCompletionistLibraryBookPinTemplate")
            added = {}
        end,
        AcquirePin = function(_, template, book, spot, x, y)
            eq(template, "ForeverCompletionistLibraryBookPinTemplate")
            added[#added + 1] = {book = book, spot = spot, x = x, y = y}
        end,
    }
    WorldMapFrame = map
    MapCanvasDataProviderMixin = {GetMap = function() return map end}
    C_Map.GetMapRectOnMap = function(_, continent)
        eq(continent, 1415)
        return .25, .75, .1, .9
    end
    local clicked
    local isolated = {LibraryData = KH.LibraryData, Books = {
        Status = function(book) return book.item == 209845 and "held" or "missing" end,
        PinPosition = books.PinPosition, Name = books.Name, ZoneName = books.ZoneName,
    }, Locale = KH.Locale, settings = {bookMapMode = "missing"},
        UI = setmetatable({OpenBook = function(book) clicked = book.item end}, {__index = KH.UI})}
    assert(loadfile(ADDON_PATH .. "BookMap.lua"))("ForeverCompletionist", isolated)
    isolated.Books.RefreshMap()
    eq(#added, 1); eq(added[1].book.item, 208860)
    eq(added[1].x, 52.7 / 100)
    local pin = {
        UseFrameLevelType = function() end,
        SetIgnoreGlobalPinScale = function(self, ignore) self.ignore = ignore end,
        SetScalingLimits = function(self, ...) self.scalingLimits = {...} end,
        ApplyCurrentScale = function(self) self.scaled = true end,
        Icon = {SetTexture = function() end, SetDesaturated = function() end},
        SetPosition = function(_, x, y) eq(x, added[1].x); eq(y, added[1].y) end,
    }
    ForeverCompletionistInitializeLibraryBookPin(pin)
    local marker = added[1]
    pin:OnAcquired(marker.book, marker.spot, marker.x, marker.y, "missing")
    eq(table.concat(pin.scalingLimits, ","), "1,1,1")
    eq(pin.ignore, true); eq(pin.scaled, true)
    pin:OnMouseEnter()
    eq(KH.UI.tooltip:IsOwned(pin), true)
    local hint = ForeverCompletionistTooltipTextLeft4
    eq(hint.text, KH.Locale.Text("books.open_card"))
    assert(hint:GetFont():find("FacultyGlyphic", 1, true))
    pin:OnClick("LeftButton")
    eq(clicked, 208860); eq(KH.UI.tooltip:IsShown(), false)
    pin:OnMouseEnter()
    pin:OnReleased()
    eq(pin.book, nil); eq(KH.UI.tooltip:IsShown(), false)

    mapID = 1415
    captured:OnMapChanged()
    assert(#added > 1)
    for _, pin in ipairs(added) do
        eq(KH.LibraryData.zones[pin.spot.map].continent, 1415)
        assert(pin.x >= .25 and pin.x <= .75 and pin.y >= .1 and pin.y <= .9)
    end
    mapID = 1444
    captured:OnMapChanged()
    eq(#added, 0)
    mapID = 1436
    isolated.settings.bookMapMode = "all"
    isolated.Books.RefreshMap()
    eq(#added, 2)
    isolated.settings.bookMapMode = false
    isolated.Books.RefreshMap()
    eq(#added, 0)

    local savedSettings = KronikaHordySettings
    local savedItems, savedCompleted = C_Item, C_QuestLog.IsQuestFlaggedCompleted
    local pickupCount = 0
    C_Item = {GetItemCount = function(id, includesBank)
        if id == 220346 then eq(includesBank, true) end
        return id == 220346 and pickupCount or 0
    end}
    C_QuestLog.IsQuestFlaggedCompleted = function() return false end
    mapID = 1446
    local instance, send = freshSession({bookMapMode="missing", bookMapModeChosen=true})
    send("PLAYER_LOGIN")

    local function hasTidesagesPin()
        for _, marker in ipairs(added) do
            if marker.book.item == 220346 then return true end
        end
        return false
    end
    eq(hasTidesagesPin(), true)
    local book
    for _, entry in ipairs(instance.LibraryData.books) do
        if entry.item == 220346 then book = entry; break end
    end
    instance.UI.OpenBook(book)
    local card, scroll = instance.UI.questCard, instance.UI.questCard.scroll
    local offset = 60
    scroll.GetVerticalScroll = function() return offset end
    scroll.GetVerticalScrollRange = function() return 100 end
    scroll.SetVerticalScroll = function(_, value) offset = value end

    local originalPins, originalCard = added, card.refreshLibrary
    send("BAG_UPDATE_DELAYED")
    eq(added, originalPins); eq(card.refreshLibrary, originalCard); eq(offset, 60)

    pickupCount = 1
    send("BAG_UPDATE_DELAYED")
    eq(hasTidesagesPin(), false)
    eq(card.meta.text, instance.Locale.Text("books.status.held"))
    eq(offset, 60)

    pickupCount = 0
    send("QUEST_TURNED_IN", book.quest)
    eq(hasTidesagesPin(), false)
    eq(card.meta.text, instance.Locale.Text("books.status.delivered"))
    eq(offset, 60)
    instance.UI.ToggleSettings()
    instance.UI.settingsPanel.bookMapTabs[3].scripts.OnClick()
    eq(hasTidesagesPin(), true)
    drain()
    KronikaHordySettings = savedSettings
    C_Item, C_QuestLog.IsQuestFlaggedCompleted = savedItems, savedCompleted

    WorldMapFrame, MapCanvasPinMixin, MapCanvasDataProviderMixin = nil, nil, nil
    C_Map.GetMapRectOnMap = oldMapRect
    CreateFromMixins, ForeverCompletionistInitializeLibraryBookPin = oldCreateMixin, oldInitializer
    Mixin, GameTooltip = oldMixin, oldTooltip
end)

test("library minimap markers follow movement, rotation, zoom and book progress", function()
    local savedMap, savedMinimapAPI, savedMinimap = C_Map, C_Minimap, Minimap
    local savedCVar, savedFacing, savedVector = GetCVar, GetPlayerFacing, CreateVector2D
    local savedCreate, savedInit, savedTooltip = CreateFrame, ForeverCompletionistInitializeLibraryBookPin, GameTooltip

    local pins, layer = {}, nil
    Minimap = widget("Minimap")
    Minimap:SetSize(200, 200)
    Minimap.GetFrameLevel = function() return 5 end
    CreateFrame = function(kind, name, parent, template)
        local f = savedCreate(kind, name, parent, template)
        if parent == Minimap then
            layer = f
            f.SetFrameLevel = function(_, level) eq(level, 10) end
        elseif template == "ForeverCompletionistLibraryBookMarkerTemplate" then
            f.Icon = f:CreateTexture(nil, "ARTWORK")
            f.Icon.SetDesaturated = function(texture, value) texture.desaturated = value end
            pins[#pins + 1] = f
        end
        return f
    end
    CreateVector2D = function(x, y)
        return {x = x, y = y, GetXY = function(self) return self.x, self.y end}
    end
    local map, position, radius, heading, ignoreRotation = 1436, CreateVector2D(.5, .5), 100, nil, false
    C_Map = {
        GetBestMapForUnit = function(unit) eq(unit, "player"); return map end,
        GetPlayerMapPosition = function(id, unit) eq(id, map); eq(unit, "player"); return position end,
        GetWorldPosFromMapPos = function(id, point)
            return id == 1436 and 0 or 1, CreateVector2D(1000 * (1 - point.y), 1000 * (1 - point.x))
        end,
    }
    C_Minimap = {
        GetViewRadius = function() return radius end,
        IsRotateMinimapIgnored = function() return ignoreRotation end,
    }
    GetCVar = function(name) eq(name, "rotateMinimap"); return heading and "1" or "0" end
    GetPlayerFacing = function() return heading end
    GameTooltip = {IsOwned = function() return false end}
    local catalog = {
        {item = 1, spots = {{map = 1436, x = 52, y = 49}}},
        {item = 2, spots = {{map = 1436, x = 48, y = 50}}},
        {item = 3, spots = {{map = 1436, x = 49, y = 51, uncertain = true}}},
        {item = 4, spots = {{map = 1413, x = 52, y = 49}}},
    }
    local states, clicked = {"missing", "held", "missing", "unknown"}
    local isolated = {
        LibraryData = {books = catalog}, Books = {Status = function(book) return states[book.item] end},
        Locale = KH.Locale, settings = {bookMapMode = "missing"},
        UI = {OpenBook = function(book) clicked = book.item end},
    }
    assert(loadfile(ADDON_PATH .. "BookMap.lua"))("ForeverCompletionist", isolated)
    isolated.Books.RefreshMap()
    eq(#pins, 2)
    eq(pins[1].book.item, 1)
    eq(pins[1].shown, true)
    eq(pins[2].shown, false)
    local function offsets(x, y)
        assert(math.abs(pins[1].point[4] - x) < .001)
        assert(math.abs(pins[1].point[5] - y) < .001)
    end
    offsets(20, 10)
    pins[1].scripts.OnClick(pins[1], "LeftButton")
    eq(clicked, 1)
    heading = math.pi / 2
    layer.scripts.OnUpdate(layer, .1)
    offsets(10, -20)
    ignoreRotation = true
    layer.scripts.OnUpdate(layer, .1)
    offsets(20, 10)
    radius = 10
    layer.scripts.OnUpdate(layer, .1)
    eq(pins[1].shown, false)
    radius = 100
    position = nil
    layer.scripts.OnUpdate(layer, .1)
    eq(pins[1].shown, false)
    position = CreateVector2D(.9, .9)
    layer.scripts.OnUpdate(layer, .1)
    eq(pins[1].shown, false)
    position = CreateVector2D(.5, .5)

    isolated.settings.bookMapMode = "all"
    isolated.Books.RefreshMap()
    eq(#pins, 3)
    eq(pins[2].book.item, 2)
    eq(pins[2].Icon.desaturated, true)
    eq(pins[2].shown, true)
    states[1] = "held"
    isolated.settings.bookMapMode = "missing"
    isolated.Books.RefreshMap()
    eq(pins[1].book.item, 4)
    for _, pin in ipairs(pins) do eq(pin.shown, false) end
    isolated.settings.bookMapMode = false
    isolated.Books.RefreshMap()
    eq(layer.shown, false)
    C_Map, C_Minimap, Minimap = savedMap, savedMinimapAPI, savedMinimap
    GetCVar, GetPlayerFacing, CreateVector2D = savedCVar, savedFacing, savedVector
    CreateFrame, ForeverCompletionistInitializeLibraryBookPin, GameTooltip = savedCreate, savedInit, savedTooltip
end)

test("Lost for Words keeps trail and objective pins separate in both languages",function()
    local id = 92878
    data[id] = {name = "Lost for Words", zoneOrSort = 357,
        triggerEnd = {"Namida Grimtotem", {[357] = {{66.8, 38.7}}}}}
    local quest = KH.Adapter.CardQuest(id)
    local card = KH.UI.questCard
    local originalLocale = KH.Locale.Current()
    local pin
    TomTom = {AddWaypoint = function(_, map, x, y)
        eq(map, 1444)
        pin = {x, y}
        return {}
    end}
    for _, locale in ipairs({"plPL", "enUS"}) do
        KH.Locale.Set(locale)
        KH.UI.QuestDetails(quest)
        assert(card.copyText:find("68.5, 39.6", 1, true))
        local labels = {[KH.Locale.Text("map.approach")] = {.685, .396},
            [KH.Locale.Text("map.objective")] = {.668, .387}}
        for _, control in ipairs(card.actions) do
            local expected = control.shown and labels[control.text]
            if expected then
                pin = nil
                control.scripts.OnClick(control)
                assert(pin and math.abs(pin[1] - expected[1]) < 0.000001)
                assert(math.abs(pin[2] - expected[2]) < 0.000001)
                labels[control.text] = nil
            end
        end
        eq(next(labels), nil)
    end
    TomTom, data[id] = nil, nil
    KH.Locale.Set(originalLocale)
    card:Hide()
end)

test("Tooga’s escort and Oasis cards show the pond in both languages", function()
    local savedNPC, savedTomTom, locale = qdb.QueryNPCSingle, TomTom, KH.Locale.Current()
    local escort, bonus = 1560, 97540
    data[escort] = {name = "Tooga's Quest", zoneOrSort = 440, startedBy = {{5955}}, finishedBy = {{6015}}}
    data[bonus] = {name = "Oasis", zoneOrSort = 440, startedBy = {{5955}}, finishedBy = {{5955}}}
    qdb.QueryNPCSingle = function(id, key)
        if key == "name" then return id == 5955 and "Tooga" or "Torta" end
        if key == "spawns" then return {[440] = id == 5955 and {{29.5, 60.5}} or {{66.6, 25.6}}} end
    end
    local recorded
    TomTom = {AddWaypoint = function(_, map, x, y)
        recorded = {map, x, y}
        return {}
    end}

    local expedition, oasis = KH.Adapter.CardQuest(escort), KH.Adapter.CardQuest(bonus)
    eq(KH.Adapter.Details(expedition).waypoints.finish[1].x, 66.6)
    assert(KH.Adapter.QuestStart(oasis)[1]:find("41.2, 54.3", 1, true))
    local card = KH.UI.questCard
    for _, language in ipairs({"plPL", "enUS"}) do
        KH.Locale.Set(language)
        for _, quest in ipairs({expedition, oasis}) do
            KH.UI.QuestDetails(quest)
            assert(card.copyText:find("Dunemaul Compound", 1, true))
            assert(card.copyText:find("41.2, 54.3", 1, true))
            recorded = nil
            for _, control in ipairs(card.actions) do
                local label = quest.id == escort and KH.Locale.Text("map.escort_stop") or "41.2, 54.3"
                if control.shown and control.text:find(label, 1, true) then
                    control.scripts.OnClick(control)
                    break
                end
            end
            assert(recorded and recorded[1] == 1446)
            assert(math.abs(recorded[2] - .412) < .000001 and math.abs(recorded[3] - .543) < .000001)
        end
    end

    qdb.QueryNPCSingle, TomTom = savedNPC, savedTomTom
    data[escort], data[bonus] = nil, nil
    KH.Locale.Set(locale)
    card:Hide()
end)

test("guide shows regional reading and dungeon phases with current character state",function()
    local ui=KH.UI
    ui.OpenGuide({zoneID=17,zoneName="The Barrens",rows={}})
    eq(ui.questCard.TitleText.text,"The Barrens")
    assert(ui.questCard.copyText:find("Crossroads",1,true))
    data[95775]={name="The Drowned City",zoneOrSort=16550}
    data[95787]={name="Take Two With Water",zoneOrSort=16550,requiredRaces=1}
    data[95773]={name="Enemies in the Water",zoneOrSort=33}
    data[95789]={name="Shady Saltseers",zoneOrSort=16550}
    data[95791]={name="The Saltseer Captain",zoneOrSort=16550}
    data[96078]={name="A Tale Spun Around the Fire",zoneOrSort=33}
    activeIDs[95789],readyIDs[95789]=true,true
    activeIDs[95791]=true
    local dungeon={zoneID=16550,zoneName="The Drowned City",rows={{id=95775},{id=95787},{id=95789}}}
    local groups=KH.DungeonGuide.Checklist(dungeon)
    eq(#groups.before,1);eq(groups.before[1].id,95775)
    eq(#groups.outside,1);eq(groups.outside[1].id,95773)
    eq(#groups.ready,1);eq(groups.ready[1].id,95789)
    eq(#groups.run,1);eq(groups.run[1].id,95791)
    eq(#groups.after,1);eq(groups.after[1].id,96078)
    ui.OpenGuide(dungeon)
    local text=ui.questCard.copyText
    for _,expected in ipairs({"Weź przed wyprawą","Cele przed wejściem","Enemies in the Water"}) do
        assert(text:find(expected,1,true),expected)
    end
    assert(not text:find("Take Two With Water",1,true))
    ui.questCard.navigation[3].scripts.OnClick(ui.questCard.navigation[3])
    assert(ui.questCard.copyText:find("Ciąg dalszy po wyprawie",1,true))
    assert(ui.questCard.copyText:find("Shady Saltseers",1,true))
    data[95775],data[95787],data[95773],data[95789],data[95791],data[96078]=nil,nil,nil,nil,nil,nil
    activeIDs[95789],readyIDs[95789],activeIDs[95791]=nil,nil,nil
    ui.questCard:Hide()
end)

test("Uldaman guide adapts the Horde necklace route to the current quest log",function()
    local ui = KH.UI
    local faction, getFaction = "Horde", UnitFactionGroup
    local isDungeon = zoneDB.IsDungeonZone
    local savedCompleted = completedIDs
    UnitFactionGroup = function() return faction end
    zoneDB.IsDungeonZone = function(area) return area == 1337 end
    local names = {[2283] = "Necklace Recovery", [2284] = "Necklace Recovery, Take 2",
        [2318] = "Translating the Journal", [2338] = "Translating the Journal",
        [2339] = "Find the Gems and Power Source", [2340] = "Deliver the Gems",
        [2341] = "Necklace Recovery, Take 3"}
    for id, name in pairs(names) do data[id] = {name = name, zoneOrSort = 1517, requiredRaces = 162} end
    local dungeon = {zoneID = 1337, zoneName = "Uldaman", rows = {}}
    ui.OpenGuide(dungeon)
    assert(ui.questCard.copyText:find("przed portalem", 1, true))
    activeIDs[2318] = true
    ui.OpenGuide(dungeon)
    assert(ui.questCard.copyText:find("Zabierz pamiętnik", 1, true))
    activeIDs[2318], activeIDs[2339] = nil, true
    ui.OpenGuide(dungeon)
    for _, target in ipairs({"Conspicuous Urn", "Shadowforge Cache", "Grimloka", "Archaedasa"}) do
        assert(ui.questCard.sections[1].body.text:find(target, 1, true), target)
    end
    ui.questCard.actions[1].action()
    eq(ui.questCard.TitleText.text, names[2339])
    readyIDs[2339] = true
    ui.questCard.previous()
    assert(ui.questCard.sections[1].body.text:find("Wróć do Jarkala", 1, true))
    assert(not ui.questCard.sections[1].body.text:find("Conspicuous Urn", 1, true))
    activeIDs[2339], readyIDs[2339] = nil, nil
    completedIDs = {1, 2283, 2284, 2318, 2338, 2339}
    ui.OpenGuide(dungeon)
    assert(ui.questCard.sections[1].body.text:find("Zanieś klejnoty", 1, true))
    table.insert(completedIDs, 2341)
    ui.OpenGuide(dungeon)
    assert(ui.questCard.sections[1].body.text:find("ukończony", 1, true))
    faction = "Alliance"
    ui.OpenGuide(dungeon)
    assert(not ui.questCard.copyText:find("Naszyjnik · kolejny krok", 1, true))
    assert(ui.questCard.copyText:find("Dyski Norgannona", 1, true))
    for id in pairs(names) do data[id] = nil end
    UnitFactionGroup, zoneDB.IsDungeonZone, completedIDs = getFaction, isDungeon, savedCompleted
    ui.questCard:Hide()
end)

test("quest view loads from saved settings, uses the same scan and fits the panel",function()
    local ready=Questie.API.isReady;Questie.API.isReady=false
    local instance,login=freshSession({view="quests"});login("PLAYER_LOGIN")
    local ui=instance.UI
    eq(instance.settings.view,"quests");eq(ui.questEmpty.text,"Ładowanie danych…")
    eq(ui.questTabs[2].enabled,false)
    Questie.API.isReady=ready;instance.Refresh();drain()
    eq(ui.questRows[1].quest.id,6);eq(ui.questRows[2].quest.id,2)
    eq(ui.questPages.text,"1–4 z 4")
    local cached=ui.overallSummary
    ui.ShowView("zone");ui.ShowView("overall");ui.ShowView("quests");drain()
    eq(ui.overallSummary,cached)
    local controls={ui.questSearch,ui.questPrev,ui.questNext,ui.questFoot,ui.lock,ui.refresh}
    local heading, pin = bounds(ui.questOrder, ui.frame), bounds(ui.lock, ui.frame)
    assert(heading.x + heading.w < pin.x)
    for _,group in ipairs({ui.viewTabs,ui.questTabs,ui.questRows}) do
        for _,w in ipairs(group) do table.insert(controls,w) end
    end
    for _,w in ipairs(controls) do
        local r=bounds(w,ui.frame)
        assert(r.x>=24 and r.x+r.w<=ui.frame.width-24 and r.y>=80 and r.y+r.h<=ui.frame.height-18)
    end
    for i=2,#ui.questRows do
        local p,r=bounds(ui.questRows[i-1],ui.frame),bounds(ui.questRows[i],ui.frame)
        assert(r.y>=p.y+p.h)
    end
end)

test("full chain follows the Horde path in both directions through optional leads and zone changes",function()
    local ui=KH.UI
    data[9001]={name="First",nextQuestInChain=9003,childQuests={9002,9003,9006},zoneOrSort=17}
    data[9002]={name="Before",breadcrumbForQuestId=9003,zoneOrSort=17}
    data[9003]={name="Middle",preQuestSingle={9001},breadcrumbs={9002},childQuests={9004},zoneOrSort=17}
    data[9004]={name="After",preQuestGroup={9003},nextQuestInChain=9005,zoneOrSort=14}
    data[9005]={name="Last",preQuestSingle={9004},zoneOrSort=8}
    data[9006]={name="Alliance branch",requiredRaces=1,zoneOrSort=14}
    -- A reverse link in both inputs is the same edge.
    local chain,position,limited,cycle=KH.QuestProgress.Chain(9003)
    eq(#chain,5);eq(position,3);eq(limited,false);eq(cycle,false)
    for i,number in ipairs({9001,9002,9003,9004,9005}) do eq(chain[i].quest.id,number) end
    ui.QuestDetails(KH.Adapter.CardQuest(9003))
    for _,control in ipairs(ui.questCard.actions) do
        if control.shown and control.text=="Pełny łańcuch" then control.scripts.OnClick(control);break end
    end
    local card=ui.questCard
    assert(card.meta.text:find("Wybrany etap 3 z 5",1,true))
    assert(card.copyText:find("Wybrany etap",1,true))
    assert(card.copyText:find("Swamp of Sorrows",1,true))
    assert(not card.copyText:find("Alliance branch",1,true))
    card.back.scripts.OnClick()
    assert(card.copyText:find("Pełny łańcuch",1,true))
    data[9005].nextQuestInChain=9001
    local cyclic,_,_,loops=KH.QuestProgress.Chain(9003)
    eq(#cyclic,5);eq(loops,true)
    for id=9001,9006 do data[id]=nil end
    card:Hide()
end)

test("completion view uses the main denominator and explains reputation and a missed Valik",function()
    local ui=KH.UI
    data[533]={name="Infiltration",zoneOrSort=17}
    data[535]={name="Valik",zoneOrSort=14}
    data[9010]={name="Magram task",requiredMinRep={93,9000},zoneOrSort=14}
    local entries={
        quest(1,true,"COMPLETED"),
        quest(9010,false,"MISSING_REPUTATION",{name="Magram task",zoneOrSort=14}),
        quest(535,false,"DISABLING_QUEST_COMPLETED",{name="Valik",explanation="Pominięty po oddaniu Infiltration (#533)."}),
    }
    local summary=KH.Core.Summarize(entries)
    summary.loaded,summary.zoneID,summary.zoneName=true,14,"Durotar"
    eq(summary.done,1);eq(summary.total,2)
    ui.OpenCompletion(summary)
    eq(ui.questCard.pageBefore.shown,false);eq(ui.questCard.pageAfter.shown,false)
    assert(ui.questCard.copyText:find("1 / 2",1,true))
    assert(ui.questCard.copyText:find("Honored",1,true))
    assert(not ui.questCard.copyText:find("Valik",1,true))
    for _,control in ipairs(ui.questCard.actions) do
        if control.shown and control.text:find("Pominięte i zamknięte",1,true) then control.scripts.OnClick(control);break end
    end
    assert(ui.questCard.copyText:find("Valik",1,true))
    assert(ui.questCard.copyText:find("Pominięty po oddaniu Infiltration (#533).",1,true))
    assert(not ui.questCard.copyText:find("Magram task",1,true))
    data[533],data[535],data[9010]=nil,nil,nil
    ui.questCard:Hide()
end)

test("Alcaz Prison and Maraudon guides surface quests from outside their instance areas",function()
    local fixtures = {
        [95284] = {name = "The Elite of the Elite", zoneOrSort = 15},
        [95309] = {name = "No Orc Left Behind", zoneOrSort = 15},
        [96335] = {name = "The Man in the Iron Chains", zoneOrSort = 16620},
        [7044] = {name = "Legends of Maraudon", zoneOrSort = 2100},
        [93404] = {name = "Rot and Regret", zoneOrSort = 2652},
        [93604] = {name = "Agamaggan's Blood", zoneOrSort = 2652},
    }
    for id, quest in pairs(fixtures) do data[id] = quest end
    local guide = KH.DungeonGuide
    local prison = {zoneID = 16620, zoneName = "Alcaz Prison", rows = {}}
    local alcaz = guide.Checklist(prison)
    eq(alcaz.preparation[1].id, 95284)
    eq(alcaz.before[1].id, 95309)
    eq(alcaz.inside[1].id, 96335)
    local originalIsDungeon = zoneDB.IsDungeonZone
    zoneDB.IsDungeonZone = function(area) return area == prison.zoneID end
    KH.UI.OpenGuide(prison)
    zoneDB.IsDungeonZone = originalIsDungeon
    assert(KH.UI.questCard.copyText:find("The Questionera", 1, true))
    local maraudon = guide.Checklist({zoneID = 2100, zoneName = "Maraudon", rows = {}})
    eq(maraudon.before[1].id, 93404)
    eq(maraudon.outside[1].id, 7044)
    local downs = guide.Checklist({zoneID = 722, zoneName = "Razorfen Downs", rows = {}})
    eq(downs.outside[1].id, 93604)
    for id in pairs(fixtures) do data[id] = nil end
    KH.UI.questCard:Hide()
end)

test("Alcaz opens a compact tracker and advances from Blazeroar to the Questioner", function()
    local instanceInfo, getArea, isDungeon = GetInstanceInfo, zoneDB.GetAreaIdByName, zoneDB.IsDungeonZone
    local savedSettings, savedPreferences = KronikaHordySettings, KronikaAzerothPreferences
    local area, mason, indoors = 16620, 96335, false
    local makePortrait = SetPortraitTextureFromCreatureDisplayID
    SetPortraitTextureFromCreatureDisplayID = function(texture, id) texture:SetTexture(id) end
    data[mason] = {name = "The Man in the Iron Chains", zoneOrSort = area}
    zoneMap[area] = {[mason] = true}
    GetInstanceInfo = function()
        return "Alcaz Prison", "none", nil, nil, nil, nil, nil, indoors and 2994 or 1
    end
    zoneDB.GetAreaIdByName = function() return 17 end
    zoneDB.IsDungeonZone = function(id) return id == area end
    KronikaAzerothPreferences = {locale = "plPL", completionModeChosen = true}

    local addon, send = freshSession({zoneID = 17, visible = false})
    send("PLAYER_LOGIN"); drain()
    assert(not addon.UI.DungeonRunVisible())
    indoors = true
    send("PLAYER_ENTERING_WORLD", false, false); drain()
    assert(addon.UI.DungeonTrackerVisible())
    assert(not addon.UI.DungeonRunVisible())
    local tracker = addon.UI.dungeonTracker
    eq(tracker.stepTitle.text, "Tidemistress Ca'zass")
    eq(tracker.direction.text, "")
    send("ENCOUNTER_END", 3410, "Tidemistress Ca'zass", 1, 5, 0); drain()
    eq(tracker.stepTitle.text, "Tidemistress Ca'zass")
    send("ENCOUNTER_END", 3410, "Tidemistress Ca'zass", 1, 5, 1); drain()
    eq(tracker.stepTitle.text, "Overseer Wrex")
    send("BOSS_KILL", 3403, "Overseer Wrex"); drain()
    eq(tracker.stepTitle.text, "Katerina the Cleaner")
    send("BOSS_KILL", 3418, "Katerina the Cleaner"); drain()
    eq(tracker.stepTitle.text, "Blazeroar")
    eq(tracker.detail.text, "Weź quest od Masona")
    eq(tracker.portrait.texture, 6374)
    eq(tracker.progress.text, "0/1")
    local timeline = tracker.timeline
    assert(tracker.width < 330 and tracker.height < 430)
    local expandedHeight = tracker.height
    eq(tracker.warning.shown, true)
    eq(tracker.warning.title.text, "Zostaw Questionera przy życiu")
    assert(bounds(tracker.warning, tracker).y < bounds(tracker.focus, tracker).y)
    eq(timeline.scroll.shown, true)
    eq(timeline.rows[2].text.text, "Overseer Wrex")
    eq(timeline.rows[3].text.text, "Katerina the Cleaner")
    eq(timeline.rows[4].text.text, "Blazeroar")
    eq(timeline.rows[4].highlight.shown, true)
    eq(timeline.rows[5].text.text, "The Questioner")
    eq(tracker.stops[5].state, "dungeon")
    timeline.toggle.scripts.OnClick()
    eq(timeline.scroll.shown, false)
    eq(addon.settings.dungeonTimelineCollapsed, true)
    assert(tracker.height < expandedHeight - 55)
    timeline.toggle.scripts.OnClick()
    eq(timeline.scroll.shown, true)
    tracker.plan.scripts.OnClick()
    eq(addon.UI.questCard.dungeonRun.phase, "run")
    eq(addon.settings.zoneID, 17)
    local card = addon.UI.questCard
    assert(card.copyText:find("Zostaw Questionera", 1, true))
    eq(card.navigation[2].icon.shown, true)
    eq(card.cover.art.texture, 6374)
    eq(card.sidebar.title.text, "Cała trasa")
    local currentStop
    for _, row in ipairs(card.sidebar.rows) do
        if row.active:IsShown() then currentStop = row.caption.text; break end
    end
    eq(currentStop, "Blazeroar")
    local left, right = bounds(card.sidebar, card), bounds(card.scroll, card)
    assert(left.x + left.w < right.x)
    eq(left.y, right.y)
    assert(bounds(card.cover, card).y + card.cover.height < bounds(card.navigation[1], card).y)
    eq(card.sections[1].trim.shown, true)
    eq(card.sections[2].bar.value, 0)
    eq(card.sections[3].title.text, "Blazeroar")
    eq(card.sections[3].portrait.texture, 6374)
    eq(card.actions[1].caption.text, "Weź quest od Masona")
    eq(card.actions[1].visualIcon.shown, true)
    local function stageCounts()
        local summary = addon.Adapter.Scan(area)
        local stages = {}
        for _, stage in ipairs(addon.DungeonGuide.Run(summary).stages) do
            stages[stage.title] = stage.pending
        end
        return stages
    end
    local before = stageCounts()
    eq(before.Blazeroar, 1)
    eq(before["The Questioner"], 0)

    addon.UI.questCard.scroll.GetVerticalScroll = function() return 0 end
    activeIDs[mason] = true
    send("QUEST_LOG_UPDATE"); drain()
    eq(tracker.stepTitle.text, "The Questioner")
    eq(tracker.portrait.texture, 140092)
    eq(tracker.warning.shown, false)
    eq(tracker.progress.text, "1/2")
    eq(tracker.stops[4].state, "done")
    eq(timeline.rows[4].highlight.shown, false)
    eq(timeline.rows[5].highlight.shown, true)
    assert(tracker.direction.text:find("okrągła sala", 1, true))
    local after = stageCounts()
    eq(after.Blazeroar, 0)
    eq(after["The Questioner"], 1)
    assert(not card.copyText:find("Zostaw Questionera", 1, true))
    eq(card.sections[1].bar.value, .5)
    eq(card.sections[2].title.text, "The Questioner")
    eq(card.actions[1].caption.text, "Zabierz Ornate Shackle Key")
    card.actions[1].action()
    eq(card.TitleText.text, data[mason].name)
    eq(card.sections[1].fill.shown, false)
    eq(card.navigation[2].shown, false)
    eq(card.sidebar:IsShown(), false)
    eq(card.cover:IsShown(), false)
    assert(card:GetWidth() < left.w + right.w)
    card.previous()
    eq(card.sidebar:IsShown(), true)
    eq(card.sections[2].title.text, "The Questioner")

    card:Hide()
    local folkar = 96369
    data[folkar] = {name = "Bad News for Folkar", zoneOrSort = area}
    activeIDs[folkar], readyIDs[folkar], readyIDs[mason] = true, true, true
    send("QUEST_LOG_UPDATE"); drain()
    eq(tracker.stepTitle.text, "Commander Folkar")
    eq(tracker.detail.text, "Oddaj Bad News for Folkar")
    eq(tracker.direction.text, "Górny poziom, w celach więziennych.")
    activeIDs[folkar], readyIDs[folkar] = nil, nil
    send("QUEST_TURNED_IN", folkar); drain()
    eq(tracker.stepTitle.text, "Mason Connery")
    eq(tracker.detail.text, "Uwolnij Masona")
    data[folkar], readyIDs[mason] = nil, nil

    tracker.CloseButton.scripts.OnClick()
    send("ZONE_CHANGED_NEW_AREA"); drain()
    assert(not addon.UI.DungeonTrackerVisible())
    assert(addon.UI.OpenDungeonTracker())
    assert(addon.UI.DungeonTrackerVisible())
    indoors = false
    send("PLAYER_ENTERING_WORLD", false, false); drain()
    assert(not addon.UI.DungeonTrackerVisible())
    indoors = true
    local reloaded, reload = freshSession(addon.settings)
    reload("PLAYER_LOGIN"); reload("PLAYER_ENTERING_WORLD", false, true); drain()
    assert(reloaded.UI.DungeonTrackerVisible())
    SetPortraitTextureFromCreatureDisplayID = nil
    assert(reloaded.UI.OpenDungeonTracker())
    eq(reloaded.UI.dungeonTracker.portrait.texture, "Interface\\Icons\\INV_Misc_Key_12")
    reloaded.UI.OpenDungeonShortcut()
    assert(reloaded.UI.DungeonRunVisible())
    reloaded.UI.questCard:Hide()
    local previousCompleted = completedIDs
    completedIDs, activeIDs[mason] = {mason}, nil
    reload("QUEST_TURNED_IN", mason); drain()
    local completedRun = reloaded.UI.dungeonTracker
    eq(completedRun.stepTitle.text, "Cele w środku zaliczone")
    eq(#completedRun.stops, 6)
    eq(completedRun.stops[2].state, "dungeon")
    eq(completedRun.stops[4].state, "done")
    eq(completedRun.stops[5].state, "done")
    eq(completedRun.stops[6].state, "done")
    eq(completedRun.progress.text, "3/3")
    completedIDs = previousCompleted

    local runGuide = reloaded.DungeonGuide.Run
    local objectiveCount = 7
    reloaded.DungeonGuide.Run = function()
        local row = {quest = {id = 10, status = "active"}, pending = true, objectives = {}}
        for i = 1, objectiveCount do
            row.objectives[i] = {text = "0/1 Objective " .. i, done = false}
        end
        local result = {stages = {}, ready = {}, unplaced = {}, inside = {}, ongoing = {row},
            pending = 10, bossesPending = 0}
        for i = 1, 9 do
            result.stages[i] = {title = "Stop " .. i, rows = {{quest = {id = i, status = "active"}, pending = true}}}
        end
        return result
    end
    local offset
    completedRun.timeline.scroll.SetVerticalScroll = function(_, value) offset = value end
    reloaded.UI.ShowDungeonTracker(completedRun.summary)
    eq(completedRun.timeline.scroll.height, 6 * 22)
    eq(completedRun.timeline.content.height, 9 * 22)
    local goals = completedRun.ongoingPanel
    eq(goals.scroll, nil)
    eq(goals.height, 31 + 7 * 21)
    local last = bounds(goals.rows[7], goals)
    assert(last.y + last.h <= goals.height)
    eq(goals.rows[7].text.text, "Objective 7")
    local ninth = completedRun.timeline.rows[9]
    ninth.scripts.OnClick(ninth)
    eq(completedRun.stepTitle.text, "Stop 9")
    eq(ninth.highlight.shown, true)
    eq(offset, 3 * 22)
    objectiveCount = 1
    reloaded.UI.ShowDungeonTracker(completedRun.summary)
    eq(goals.height, 31 + 21)
    eq(goals.rows[7].shown, false)
    reloaded.DungeonGuide.Run = runGuide

    reloaded.UI.frame:Show()
    reloaded.UI.settingsButton.scripts.OnClick()
    local auto = reloaded.UI.settingsPanel.dungeon
    eq(auto:GetChecked(), true)
    auto:SetChecked(false)
    auto.scripts.OnClick(auto)
    assert(not reloaded.UI.DungeonTrackerVisible())
    indoors = false
    reload("PLAYER_ENTERING_WORLD", false, false); drain()
    indoors = true
    reload("PLAYER_ENTERING_WORLD", false, false); drain()
    assert(not reloaded.UI.DungeonTrackerVisible())
    assert(reloaded.UI.OpenDungeonTracker())
    assert(reloaded.UI.DungeonTrackerVisible())

    activeIDs[mason], data[mason], zoneMap[area] = nil, nil, nil
    SetPortraitTextureFromCreatureDisplayID = makePortrait
    GetInstanceInfo, zoneDB.GetAreaIdByName, zoneDB.IsDungeonZone = instanceInfo, getArea, isDungeon
    KronikaHordySettings, KronikaAzerothPreferences = savedSettings, savedPreferences
    reloaded.UI.questCard:Hide()
    reloaded.UI.dungeonTracker:Hide()
end)

test("the Alcaz tracker separates counters collected along the way from the boss stop", function()
    local instanceInfo, objectives = GetInstanceInfo, C_QuestLog.GetQuestObjectives
    local savedSettings, savedPreferences = KronikaHordySettings, KronikaAzerothPreferences
    local area, payback, bandanas = 16620, 96332, 96334
    data[payback] = {name = "A Little Payback", zoneOrSort = area}
    data[bandanas] = {name = "Blood Red Bandanas", zoneOrSort = area}
    activeIDs[payback], activeIDs[bandanas] = true, true
    local headLooted, banners = false, 4
    C_QuestLog.GetQuestObjectives = function(id)
        if id == payback then
            return {{text = "15/15 Strashaz Soldiers slain", finished = true},
                {text = "Strashaz Enchantresses slain: 2/8", finished = false},
                {text = headLooted and "1/1 Ca'zass's Head" or "0/1 Ca'zass's Head", finished = headLooted}}
        elseif id == bandanas then
            return {{text = banners .. "/12 Blood Red Bandana", finished = false}}
        end
        return {}
    end
    GetInstanceInfo = function() return "Alcaz Prison", "party", nil, nil, nil, nil, nil, 2994 end
    KronikaAzerothPreferences = {locale = "plPL", completionModeChosen = true}

    local addon, send = freshSession({zoneID = 17, visible = false})
    send("PLAYER_LOGIN"); send("PLAYER_ENTERING_WORLD", false, false); drain()
    local tracker = addon.UI.dungeonTracker
    assert(tracker and tracker:IsShown())
    eq(#tracker.stops, 5)
    eq(tracker.stepTitle.text, "Tidemistress Ca'zass")
    eq(tracker.detail.text, "0/1 Ca'zass's Head")
    eq(tracker.ongoingPanel.shown, true)
    local focus = bounds(tracker.focus, tracker)
    local ongoing = bounds(tracker.ongoingPanel, tracker)
    local timeline = bounds(tracker.timeline.toggle, tracker)
    assert(focus.y + focus.h < ongoing.y and ongoing.y + ongoing.h < timeline.y)
    local goals = {}
    for _, row in ipairs(tracker.ongoingPanel.rows) do goals[row.text.text] = row.count.text end
    eq(goals["Strashaz Soldiers slain"], "15/15")
    eq(goals["Strashaz Enchantresses slain"], "2/8")
    eq(goals["Blood Red Bandana"], "4/12")
    eq(goals["Ca'zass's Head"], nil)

    headLooted, banners = true, 6
    send("QUEST_LOG_UPDATE"); drain()
    eq(tracker.stepTitle.text, "Overseer Wrex")
    eq(tracker.stops[1].state, "done")
    for _, row in ipairs(tracker.ongoingPanel.rows) do
        if row.text.text == "Blood Red Bandana" then eq(row.count.text, "6/12") end
    end
    eq(tracker.ongoingPanel.shown, true)
    tracker:Hide()

    GetInstanceInfo, C_QuestLog.GetQuestObjectives = instanceInfo, objectives
    data[payback], data[bandanas], activeIDs[payback], activeIDs[bandanas] = nil, nil, nil, nil
    KronikaHordySettings, KronikaAzerothPreferences = savedSettings, savedPreferences
end)

test("Remote Contact variants lead to Stealing Knowledge without inflating Azshara progress", function()
    local area, followup, variants = 16, 3517, {91734, 91735, 91737}
    local oldZone, oldCompleted = zoneMap[area], completedIDs
    local adapter = KH.Adapter
    data[followup] = {name="Stealing Knowledge", zoneOrSort=area}
    zoneMap[area] = {[followup]=true}
    for _, id in ipairs(variants) do
        data[id] = {name="Remote Contact", zoneOrSort=area}
        zoneMap[area][id] = true
    end
    data[91735].breadcrumbForQuestId = 0
    local before = adapter.Scan(area)
    eq(before.total, 1); eq(before.optional, 3); eq(#KH.QuestProgress.Missed(before), 0)
    for _, id in ipairs(variants) do
        eq(adapter.CardQuest(id).status, "available")
        eq(adapter.ChainLinks(id).breadcrumb, followup)
    end

    -- The log API can see #3517 before the quest list has refreshed.
    activeIDs[followup] = true
    local during = adapter.Scan(area)
    eq(during.active, 1); eq(during.done, 0)
    eq(#KH.Core.Filter(during, "extra"), 3)
    eq(#KH.Core.Filter(during, "remaining"), 1)
    eq(KH.Core.Filter(during, "remaining")[1].id, followup)
    local missed = KH.QuestProgress.Missed(during)
    eq(#missed, 3)
    for _, q in ipairs(missed) do
        eq(q.completed, false); eq(q.reason, "BREADCRUMB_FOLLOWUP")
        local _, detail, refs = adapter.CompletionCondition(q)
        assert(detail:find("Stealing Knowledge", 1, true)); eq(refs[1], followup)
    end
    local overall
    adapter.ScanOverallAsync(function(summary, err) assert(not err); overall = summary end)
    drain()
    eq(#KH.Core.Filter(overall, "remaining", "Remote Contact"), 0)
    eq(#KH.Core.Filter(overall, "extra", "Remote Contact"), 3)

    activeIDs[followup] = nil
    eq(adapter.CardQuest(91735).status, "available")
    local snapshot = adapter.Snapshot()
    snapshot.active[followup] = true
    eq(adapter.CardQuest(91735, snapshot).status, "excluded")
    completedIDs = {followup, 91734}
    local after = adapter.Scan(area)
    eq(after.total, 1); eq(after.done, 1); eq(after.percent, 100)
    eq(#KH.QuestProgress.Missed(after), 2)
    eq(adapter.CardQuest(91734).status, "done")
    activeIDs[91735] = true
    eq(adapter.CardQuest(91735).status, "active")
    activeIDs[91735] = nil
    eq(data[91735].breadcrumbForQuestId, 0)

    zoneMap[area], completedIDs, data[followup] = oldZone, oldCompleted, nil
    for _, id in ipairs(variants) do data[id] = nil end
end)

test("the Alcaz breadcrumb stays outside completion and closes after its follow-up",function()
    local breadcrumb, nextQuest, briefing, area = 95283, 95284, 95285, 15
    local savedCompleted, savedZone = completedIDs, zoneMap[area]
    data[breadcrumb] = {name="The Missing Kor'kron", zoneOrSort=area, breadcrumbForQuestId=0}
    data[nextQuest] = {name="The Elite of the Elite", zoneOrSort=area}
    data[briefing] = {name="Right Place, Wrong Time", zoneOrSort=area}
    zoneMap[area] = {[breadcrumb]=true, [nextQuest]=true, [briefing]=true}
    completedIDs = {}

    local adapter = KH.Adapter
    local before = adapter.CardQuest(breadcrumb)
    eq(before.status, "available"); eq(before.group, "optional")
    eq(adapter.ChainLinks(breadcrumb).breadcrumb, nextQuest)
    eq(data[breadcrumb].breadcrumbForQuestId, 0)
    activeIDs[nextQuest] = true
    eq(adapter.CardQuest(breadcrumb).status, "available")
    activeIDs[nextQuest] = nil

    completedIDs = {nextQuest, briefing}
    local after = adapter.Scan(area)
    eq(after.total, 2); eq(after.done, 2); eq(after.percent, 100)
    eq(#KH.Core.Filter(after, "remaining"), 0)
    local missed = KH.QuestProgress.Missed(after)
    eq(#missed, 1); eq(missed[1].id, breadcrumb); eq(missed[1].completed, false)
    eq(missed[1].reason, "BREADCRUMB_FOLLOWUP")
    local _, detail, references = adapter.CompletionCondition(missed[1])
    assert(detail:find("The Elite of the Elite", 1, true))
    eq(references[1], nextQuest)

    local overall
    adapter.ScanOverallAsync(function(summary, err) assert(not err); overall = summary end)
    drain()
    local remaining = KH.Core.Filter(overall, "remaining", tostring(breadcrumb))
    eq(#remaining, 0)

    activeIDs[breadcrumb] = true
    eq(adapter.CardQuest(breadcrumb).status, "active")
    activeIDs[breadcrumb] = nil
    completedIDs = {breadcrumb, nextQuest, briefing}
    eq(adapter.CardQuest(breadcrumb).status, "done")

    completedIDs, zoneMap[area] = savedCompleted, savedZone
    data[breadcrumb], data[nextQuest], data[briefing] = nil, nil, nil
end)

test("completion navigation has large high-contrast arrows and respects page bounds",function()
    local entries={}
    for id=1,21 do
        entries[id]=quest(9100+id,false,"AVAILABLE",{name="Quest "..id,zoneOrSort=14})
    end
    local summary=KH.Core.Summarize(entries)
    summary.zoneID,summary.zoneName=14,"Durotar"
    KH.UI.OpenCompletion(summary)
    local card=KH.UI.questCard
    local before,after=card.pageBefore,card.pageAfter
    for _,control in ipairs({before,after}) do
        eq(control.shown,true)
        assert(control.width>=40)
        local _,size=control:GetNormalFontObject():GetFont()
        assert(size>=20)
        local enabledColor=control:GetNormalFontObject().textColor
        local disabledColor=control:GetDisabledFontObject().textColor
        assert(enabledColor[1]>disabledColor[1] and enabledColor[1]>.9)
    end
    assert(card.meta.text:find("Strona 1 z 3",1,true))
    eq(before.enabled,false);eq(after.enabled,true)
    after.scripts.OnClick()
    assert(card.meta.text:find("Strona 2 z 3",1,true))
    eq(before.enabled,true);eq(after.enabled,true)
    after.scripts.OnClick()
    assert(card.meta.text:find("Strona 3 z 3",1,true))
    eq(before.enabled,true);eq(after.enabled,false)
    before.scripts.OnClick()
    assert(card.meta.text:find("Strona 2 z 3",1,true))
    card:Hide()
end)

test("zone guides keep regional lore separate from the quest journal",function()
    local ui=KH.UI
    local zone={zoneID=36,zoneName="Alterac Mountains",rows={}}
    ui.OpenGuide(zone)
    eq(ui.questCard.navigation[1].text,KH.Locale.Text("journal.open"))
    assert(not ui.questCard.copyText:find("Perenolde’owie i Syndicate",1,true))
    ui.questCard:Hide()
end)

test("all regional guides contain original chapters and references",function()
    local total, reviewed = 0, 0
    for area, lore in pairs(KH.ZoneLore) do
        assert(#lore.chapters >= 2 and #lore.sources >= 2, area)
        for _, chapter in ipairs(lore.chapters) do
            assert(chapter.title ~= "" and #chapter.text > 100, area)
        end
        total = total + 1
        if lore.reviewedQuestPackage then reviewed = reviewed + 1 end
    end
    eq(total,52);eq(reviewed,51)
    assert(KH.ZoneLore[41].noQuestPool)
end)

test("world lore catalog reports coverage across factions and links back to the same page",function()
    local ui, name = KH.UI, C_Map.GetAreaInfo
    C_Map.GetAreaInfo = function(area)
        if area == 16591 then return "Riverglades" end
        return name(area)
    end
    data[583] = {name="Welcome to the Jungle",zoneOrSort=33,requiredRaces=1}
    data[2878] = {name="Corrupted Songflower",zoneOrSort=361}
    data[3909] = {name="The Videre Elixir",zoneOrSort=490}
    data[94727] = {name="Digging for Answers",zoneOrSort=16591}
    ui.worldLore.scripts.OnClick(ui.worldLore)
    local card = ui.questCard
    eq(card.TitleText.text,"Historie krain")
    for _, line in ipairs({"Gotowe pakiety   51", "Częściowo opisane   0", "Bez opisów   0",
        "Bez własnej puli questów   1"}) do
        assert(card.copyText:find(line,1,true),line)
    end
    while not card.copyText:find("Riverglades",1,true) do
        assert(card.pageAfter.enabled)
        card.pageAfter.scripts.OnClick()
    end
    local catalogPage = card.meta.text
    local function click(text)
        for _,control in ipairs(card.actions) do
            if control.shown and control.text:find(text,1,true) then
                control.scripts.OnClick(control)
                return
            end
        end
        error("Missing action "..text)
    end
    click("Riverglades")
    eq(card.TitleText.text,"Riverglades")
    assert(card.copyText:find("Warcraft: Orcs & Humans",1,true))
    assert(card.copyText:find("Cost of Honor",1,true))
    click("Digging for Answers")
    eq(card.TitleText.text,"Digging for Answers")
    card.back.scripts.OnClick()
    eq(card.TitleText.text,"Riverglades")
    card.back.scripts.OnClick()
    eq(card.TitleText.text,"Historie krain")
    eq(card.meta.text,catalogPage)
    card:Hide()
    C_Map.GetAreaInfo = name
    data[583],data[2878],data[3909],data[94727] = nil,nil,nil,nil
end)

test("reverse links find a follow-up even when the first quest only appears in the later requirement",function()
    local adapter, ui = KH.Adapter, KH.UI
    qdb.QuestPointers={[9011]=true,[9012]=true,[9013]=true}
    data[9011]={name="Intro",zoneOrSort=17}
    data[9012]={name="Later",preQuestGroup={9011},zoneOrSort=14,nextQuestInChain=9013}
    data[9013]={name="Finish",zoneOrSort=8}
    ui.OpenChain(9011)
    eq(ui.questCard.TitleText.text,"Łańcuch questów")
    drain()
    eq(ui.questCard.TitleText.text,"Intro")
    local rows,position=KH.QuestProgress.Chain(9013)
    eq(#rows,3);eq(position,3);eq(rows[1].quest.id,9011);eq(rows[2].quest.id,9012)
    eq(adapter.ChainIndexPending(),false)
    qdb.QuestPointers=nil
    data[9011],data[9012],data[9013]=nil,nil,nil
    ui.questCard:Hide()
end)

-- Preview consumes the actual UI tree, geometry and texture UVs, not a second layout.
local function zulfarrakFixture(ally)
    local quests = {
        [2768]="Divino-matic Rod", [2865]="Scarab Shells", [3042]="Troll Temper", [2846]="Tiara of the Deep",
        [2770]="Gahz'rilla", [3520]="Screecher Spirits", [3527]="The Prophecy of Mosh'aru",
        [2933]="Venom Bottles", [2934]="Undamaged Venom Sac", [2935]="Consult Master Gadrin", [2936]="The Spider God",
        [2988]="Witherbark Cages", [2989]="The Altar of Zul", [2990]="Thadius Grimshade", [2991]="Nekrum's Medallion",
        [96775]="Zum'rah's Head", [96770]="The Witch Doctor's Head",
    }
    for id, name in pairs(quests) do
        local horde = id == 96775 or (id >= 2933 and id <= 2936)
        local alliance = id == 96770 or (id >= 2988 and id <= 2991)
        local race = ((horde and ally) or (alliance and not ally)) and 1 or 0
        data[id] = {name=name,zoneOrSort=978,requiredRaces=race,questLevel=45}
    end
    data[3527].preQuestSingle = {3520}
    local snapshot, inputs = KH.Adapter.Snapshot(), {}
    for id in pairs(quests) do
        local q = KH.Adapter.CardQuest(id, snapshot)
        if q and q.status ~= "excluded" then inputs[#inputs+1] = q end
    end
    local summary = KH.Core.Summarize(inputs)
    summary.zoneID, summary.zoneName, summary.loaded = 978, "Zul'Farrak", true
    return summary, quests
end

test("first run offers languages without Questie and saves a shared selection", function()
    local savedQuestie, prefs, settings = Questie, KronikaAzerothPreferences, KronikaHordySettings
    local savedReload, reloaded = ReloadUI, false
    Questie, KronikaAzerothPreferences, ReloadUI = nil, nil, function() reloaded = true end
    local instance, send = freshSession(nil)
    send("PLAYER_LOGIN")
    eq(instance.Locale.Current(), "enUS")
    eq(instance.settings.bookMapMode, "all")
    eq(instance.UI.viewTabs[2].caption.text, "Progress")
    assert(instance.UI.zoneError:find("Enable Questie and QuestieDB", 1, true))
    eq(instance.UI.questCard.TitleText.text, "Language")
    eq(instance.UI.questCard.actions[1].text, "English")
    eq(instance.UI.questCard.actions[2].text, "Polski")
    instance.UI.questCard.actions[2].action()
    eq(KronikaAzerothPreferences.locale, "plPL"); eq(reloaded, true)
    Questie, KronikaAzerothPreferences, KronikaHordySettings, ReloadUI = savedQuestie, prefs, settings, savedReload
    drain()
end)

test("dismissing the first language prompt keeps English across logins and alts", function()
    local prefs, settings, getLocale = KronikaAzerothPreferences, KronikaHordySettings, GetLocale
    KronikaAzerothPreferences, GetLocale = nil, function() return "enUS" end
    local first, login = freshSession(nil)
    login("PLAYER_LOGIN")
    eq(first.Locale.Current(), "enUS")
    eq(first.UI.questCard.TitleText.text, "Language")
    first.UI.questCard:Hide()
    first.UI.completionMode.save.scripts.OnClick()
    local returning, relog = freshSession(first.settings)
    relog("PLAYER_LOGIN")
    eq(returning.Locale.Current(), "enUS")
    eq(returning.UI.viewTabs[2].caption.text, "Progress")
    eq(KronikaAzerothPreferences.locale, "enUS")
    eq(KronikaAzerothPreferences.ultraCompletionist, false)
    local alt, altLogin = freshSession(nil)
    altLogin("PLAYER_LOGIN")
    eq(alt.Locale.Current(), "enUS")
    assert(not alt.UI.questCard or not alt.UI.questCard:IsShown())
    drain()
    KronikaAzerothPreferences, KronikaHordySettings, GetLocale = prefs, settings, getLocale
end)

test("existing character data cannot force Polish without a valid account language", function()
    local prefs, settings, getLocale = KronikaAzerothPreferences, KronikaHordySettings, GetLocale
    GetLocale = function() return "deDE" end
    for _, old in ipairs({false, {ultraCompletionist=true}, {locale="invalid", ultraCompletionist=true}}) do
        KronikaAzerothPreferences = old or nil
        local instance, login = freshSession({scale=.85})
        login("PLAYER_LOGIN")
        eq(instance.Locale.Current(), "enUS")
        eq(KronikaAzerothPreferences.locale, "enUS")
        eq(instance.settings.scale, .85)
        if old then eq(KronikaAzerothPreferences.ultraCompletionist, true) end
    end
    drain()
    KronikaAzerothPreferences, KronikaHordySettings, GetLocale = prefs, settings, getLocale
end)

test("the settings cog uses saved preferences and keeps scale and language controls in sync", function()
    local savedPrefs, savedSettings = KronikaAzerothPreferences, KronikaHordySettings
    for _, locale in ipairs({"plPL", "enUS"}) do
        KronikaAzerothPreferences = {locale = locale, ultraCompletionist = true}
        local addon, login = freshSession({scale = .85, autoDungeonPlan = false})
        login("PLAYER_LOGIN")
        local ui = addon.UI
        eq(ui.settingsPanel, nil)
        ui.settingsButton.scripts.OnClick()
        local panel = ui.settingsPanel
        eq(panel.TitleText.text, locale == "plPL" and "Ustawienia" or "Settings")
        eq(panel.ultra:GetChecked(), true)
        eq(panel.dungeon:GetChecked(), false)
        eq(panel.scaleValue.text, "85%")
        local right = 0
        for i, tab in ipairs(panel.bookMapTabs) do
            local box = bounds(tab, panel)
            assert(box.x >= right and box.y + box.h < panel.height)
            assert(box.w >= tab.caption:GetUnboundedStringWidth())
            eq(tab.selected:IsShown(),i==3)
            right = box.x + box.w
        end
        assert(right < panel.width)
        assert(bounds(panel.language, panel).y + panel.language.height <= panel.height)
        panel.scaleUp.scripts.OnClick()
        eq(addon.settings.scale, .9)
        eq(ui.frame.scale, .9)
        eq(panel.scaleValue.text, "90%")
        panel.scaleDown.scripts.OnClick()
        eq(addon.settings.scale, .85)
        SlashCmdList.FOREVERCOMPLETIONIST("scale 1.5")
        eq(panel.scaleValue.text, "150%")
        eq(panel.scaleUp.enabled, false)

        panel.dungeon:SetChecked(true)
        panel.dungeon.scripts.OnClick(panel.dungeon)
        eq(addon.settings.autoDungeonPlan, true)
        SlashCmdList.FOREVERCOMPLETIONIST("dungeon auto")
        eq(panel.dungeon:GetChecked(), false)
        panel.language.scripts.OnClick()
        eq(panel:IsShown(), false)
        eq(ui.questCard.TitleText.text, addon.Locale.Text("locale.title"))
        ui.questCard:Hide()
        ui.settingsButton.scripts.OnClick()
        eq(panel:IsShown(), true)
        ui.ShowView("dungeons")
        eq(panel:IsShown(), false)
        eq(ui.dungeonAuto, nil)
        ui.settingsButton.scripts.OnClick()
        ui.frame.CloseButton.scripts.OnClick()
        eq(panel:IsShown(), false)
    end
    drain()
    KronikaAzerothPreferences, KronikaHordySettings = savedPrefs, savedSettings
end)

test("book map defaults to all on upgrade and Settings remembers explicit choices per character", function()
    local savedSettings, savedInitializer = KronikaHordySettings, ForeverCompletionistInitializeLibraryBookPin
    local function open(config, expected, index)
        local instance, login = freshSession(config)
        login("PLAYER_LOGIN")
        eq(config.bookMapMode, expected)
        instance.UI.ToggleSettings()
        local tabs = instance.UI.settingsPanel.bookMapTabs
        eq(tabs[index].selected:IsShown(),true)
        return tabs
    end
    local config = {view="zone", bookMapMode="missing"}
    local tabs = open(config,"all",3)
    tabs[1].scripts.OnClick()
    eq(tabs[1].selected:IsShown(),true)
    tabs = open(config,false,1)
    tabs[2].scripts.OnClick()
    tabs = open(config,"missing",2)
    open({view="books"},"all",3)
    tabs = open(config,"missing",2)
    tabs[3].scripts.OnClick()
    open(config,"all",3)
    open({bookMapMode=false},false,1)
    drain()
    KronikaHordySettings, ForeverCompletionistInitializeLibraryBookPin = savedSettings, savedInitializer
end)

test("only missing is saved independently for mounts and pets", function()
    local savedSettings, savedPrefs = KronikaHordySettings, KronikaAzerothPreferences
    KronikaAzerothPreferences = {locale = "plPL"}
    local settings = {view = "companions"}
    local instance, send = freshSession(settings)
    send("PLAYER_LOGIN")
    local pets, mounts = instance.UI.collections.companions, instance.UI.collections.mounts
    eq(pets.missing:GetChecked(), false)
    pets.missing:SetChecked(true); pets.missing.scripts.OnClick(pets.missing)
    instance.UI.ShowView("mounts")
    eq(mounts.missing:GetChecked(), false)

    instance, send = freshSession(settings)
    send("PLAYER_LOGIN")
    mounts = instance.UI.collections.mounts
    eq(mounts.missing:GetChecked(), false)
    mounts.missing:SetChecked(true); mounts.missing.scripts.OnClick(mounts.missing)
    instance.UI.ShowView("companions")
    pets = instance.UI.collections.companions
    eq(pets.missing:GetChecked(), true)
    pets.missing:SetChecked(false); pets.missing.scripts.OnClick(pets.missing)
    instance.UI.ShowView("mounts")
    eq(mounts.missing:GetChecked(), true)
    drain()
    KronikaHordySettings, KronikaAzerothPreferences = savedSettings, savedPrefs
end)

test("Ultra is unchecked on first open, and saving the default skips later prompts", function()
    local prefs, settings = KronikaAzerothPreferences, KronikaHordySettings
    KronikaAzerothPreferences = nil
    local instance, send = freshSession(nil)
    send("PLAYER_LOGIN")
    eq(instance.UI.completionMode, nil)
    instance.UI.questCard.actions[1].action()
    eq(instance.UI.completionMode.option:GetChecked(), false)
    instance.UI.completionMode.save.scripts.OnClick()
    eq(KronikaAzerothPreferences.ultraCompletionist, false)
    eq(instance.UI.completionMode:IsShown(), false)
    local nextCharacter, login = freshSession({})
    login("PLAYER_LOGIN")
    eq(nextCharacter.UI.completionMode, nil)
    drain()
    KronikaAzerothPreferences, KronikaHordySettings = prefs, settings
end)

test("Ultra counts reviewed turn-ins once and preserves real and manual history per character", function()
    local prefs, settings = KronikaAzerothPreferences, KronikaHordySettings
    local savedRepeatable, savedCompleted = qdb.IsRepeatable, completedIDs
    local zone = 405
    local entries = {[5421] = "Fish in a Bucket", [7738] = "Perfect Yeti Hide",
        [7735] = "Pristine Yeti Hide", [7726] = "Refuel for the Zapping",
        [3567] = "To the Top", [7737] = "Gaining Acceptance",
        [92067] = "Feeding Time!", [96246] = "Blackmaw Pouches"}
    zoneMap[zone] = {}
    for id, name in pairs(entries) do
        data[id] = {name = name, zoneOrSort = zone, requiredRaces = id == 7735 and 1 or nil}
        zoneMap[zone][id] = true
    end
    qdb.IsRepeatable = function(id) return entries[id] ~= nil and id ~= 92067 and id ~= 96246 end
    KronikaAzerothPreferences = {locale = "plPL"}
    local character = {zoneID = zone, visible = false, expanded = true}
    local instance, send = freshSession(character)
    send("PLAYER_LOGIN")
    local ui = instance.UI
    eq(ui.completionMode, nil)
    SlashCmdList.FOREVERCOMPLETIONIST("")
    eq(ui.completionMode.option:GetChecked(), false)
    eq(ui.summary.total, 0)
    send("QUEST_TURNED_IN", 5421)
    drain()
    eq(character.firstTurnIns[5421], true)
    ui.completionMode.option:SetChecked(true)
    ui.completionMode.save.scripts.OnClick()
    drain()
    eq(ui.summary.total, 3)
    eq(ui.summary.done, 1)
    eq(ui.overallSummary.ultraCompletionist, true)
    eq(instance.Adapter.CardQuest(92067).firstTurnIn, true)
    eq(instance.Adapter.CardQuest(96246).group, "repeatable")
    ui.QuestDetails(instance.Adapter.CardQuest(7738))
    eq(ui.questCard.actions[1].text, "Oznacz jako zrobiony raz")
    ui.questCard.actions[1].action()
    eq(character.firstTurnIns[7738], "manual")
    eq(instance.Adapter.Snapshot().completed[7738], nil)
    eq(ui.summary.done, 2)
    eq(ui.rows[1].quest.id, 92067)
    eq(ui.questCard.actions[1].text, "Cofnij ręczne zaliczenie")
    ui.questCard.actions[1].action()
    eq(character.firstTurnIns[7738], nil)
    eq(ui.summary.done, 1)
    completedIDs = {1, 7738}
    instance.Refresh()
    eq(character.firstTurnIns[7738], true)
    eq(ui.summary.done, 2)
    completedIDs = savedCompleted
    activeIDs[5421], readyIDs[5421] = true, true
    instance.Refresh()
    eq(ui.summary.readyAll, 1)
    eq(#instance.Core.Filter(ui.summary, "remaining"), 1)
    eq(instance.Core.Filter(ui.summary, "remaining")[1].id, 92067)
    eq(#instance.Core.Filter(ui.summary, "ready"), 1)
    eq(#instance.Core.Filter(ui.summary, "done"), 2)
    activeIDs[5421], readyIDs[5421] = nil, nil
    local reloaded, login = freshSession(character)
    login("PLAYER_LOGIN")
    eq(reloaded.UI.summary.done, 2)
    eq(reloaded.UI.completionMode, nil)
    reloaded.UI.settingsButton.scripts.OnClick()
    local panel = reloaded.UI.settingsPanel
    eq(panel.ultra:GetChecked(), true)
    panel.ultra:SetChecked(false)
    panel.ultra.scripts.OnClick(panel.ultra)
    drain()
    eq(reloaded.UI.summary.total, 0)
    eq(reloaded.UI.overallSummary.ultraCompletionist, false)
    KronikaAzerothPreferences.ultraCompletionist = true
    local other, otherLogin = freshSession({zoneID = zone})
    otherLogin("PLAYER_LOGIN")
    eq(other.UI.summary.done, 0)
    eq(other.UI.summary.total, 3)
    drain()
    for id in pairs(entries) do data[id] = nil end
    zoneMap[zone], qdb.IsRepeatable = nil, savedRepeatable
    KronikaAzerothPreferences, KronikaHordySettings = prefs, settings
end)

test("a third catalog can use English fallback and regional guides have working English chapters", function()
    KH.LocaleBundles.deDE = {name="Deutsch", strings={["zone.label"]="Gebiet"}}
    assert(KH.Locale.Set("deDE"))
    eq(KH.Locale.Text("zone.label"), "Gebiet")
    eq(KH.Locale.Text("completion.title"), "What’s missing?")
    assert(KH.Locale.Set("enUS"))
    for id, original in pairs(KH.ZoneLore) do
        local guide, fallback = KH.Locale.Guide("zones", id, original)
        eq(fallback, false); eq(#guide.chapters, #original.chapters)
        assert(guide.chapters[1].title ~= original.chapters[1].title)
        eq(guide.chapters[1].quests, original.chapters[1].quests)
    end
    KH.Locale.Set("plPL")
    KH.LocaleBundles.deDE = nil
end)

test("Zul'Farrak and completion use the correct faction and quest stage", function()
    local savedFaction, savedCompleted = UnitFactionGroup, completedIDs
    local ui = KH.UI
    for _, faction in ipairs({"Horde", "Alliance"}) do
        local ally = faction == "Alliance"
        UnitFactionGroup = function() return faction end
        local current = ally and 2991 or 2936
        local ownHead = ally and "The Witch Doctor's Head" or "Zum'rah's Head"
        local otherHead = ally and "Zum'rah's Head" or "The Witch Doctor's Head"
        local ownChain = ally and "Nekrum's Medallion" or "The Spider God"
        local otherChain = ally and "The Spider God" or "Nekrum's Medallion"
        completedIDs = {2768}
        activeIDs[current] = true
        local summary, definitions = zulfarrakFixture(ally)
        eq(summary.done, 1)
        KH.Locale.Set(ally and "enUS" or "plPL")
        ui.OpenGuide(summary)
        local text = ui.questCard.copyText
        assert(text:find(ownHead, 1, true)); assert(not text:find(otherHead, 1, true))
        assert(text:find(ownChain, 1, true)); assert(not text:find(otherChain, 1, true))
        assert(text:find(ally and "stair defense" or "Tablet of Theka", 1, true))
        assert(text:find("Screecher Spirits", 1, true))
        readyIDs[current] = true; ui.OpenGuide(summary)
        assert(ui.questCard.copyText:find(ally and "Take the medallion back" or "Wróć do Master Gadrina", 1, true))
        assert(not ui.questCard.copyText:find("Divino-matic Rod\nUkończone", 1, true))
        ui.OpenCompletion(summary)
        text = ui.questCard.copyText
        assert(not text:find(otherHead, 1, true)); assert(not text:find(otherChain, 1, true))
        assert(not text:find("Divino-matic Rod", 1, true))
        activeIDs[current], readyIDs[current] = nil, nil
        for id in pairs(definitions) do data[id] = nil end
    end
    KH.Locale.Set("plPL")
    ui.questCard:Hide()
    UnitFactionGroup, completedIDs = savedFaction, savedCompleted
end)


test("run guide covers all 28 dungeons and the separate wings", function()
    local routes = KH.DungeonRunStages
    local unique, instanceInfo, bestMap = {}, GetInstanceInfo, C_Map.GetBestMapForUnit
    local ids = {16919, 2437, 16611, 1581, 718, 209, 719, 717, 16732, 16544, 133, 1717, 796, 16550,
        722, 16842, 1337, 978, 2100, 16620, 1477, 1584, 1583, 2557, 16554, 2017, 2057, 16667}
    for _, id in ipairs(ids) do
        assert(routes[id] and #routes[id] >= 2, id)
        assert(not unique[routes[id]], id)
        local route = routes[id]
        eq(route.area, id)
        unique[route] = true
        local hasPortrait = false
        for _, stage in ipairs(route) do
            if type(stage.display) == "number" and stage.display > 0 then hasPortrait = true end
        end
        assert(hasPortrait, route.name)
        GetInstanceInfo = function() return "", "none", nil, nil, nil, nil, nil, tostring(route.instance) end
        eq(KH.Adapter.CurrentDungeon(), id)
    end
    eq(#ids, 28)
    local catalog = KH.Adapter.DungeonList()
    eq(#catalog, 28)
    for _, dungeon in ipairs(catalog) do
        assert(dungeon.portrait and type(dungeon.portrait.display) == "number"
            and dungeon.portrait.display > 0 and dungeon.portrait.name ~= "", dungeon.name)
    end
    eq(routes[796].portrait.name, "High Inquisitor Whitemane")
    eq(routes[978].portrait.name, "Chief Ukorz Sandscalp")
    eq(routes[1337].portrait.name, "Archaedas")
    eq(routes[2100].portrait.name, "Princess Theradras")
    C_Map.GetBestMapForUnit = function() return 303 end
    eq(KH.Adapter.DungeonWing(796), "Library")
    C_Map.GetBestMapForUnit = function() return 240 end
    eq(KH.Adapter.DungeonWing(2557), "East")
    eq(KH.Adapter.DungeonWing(16620), nil)
    GetInstanceInfo, C_Map.GetBestMapForUnit = instanceInfo, bestMap
    local point = KH.Adapter.DungeonEntrance(16620, "Alcaz Prison")[1]
    eq(point.map, 1445)
    eq(point.x, 75.3)
    eq(point.y, 14.1)
    local listZones = zoneDB.GetZonesWithQuests
    zoneDB.GetZonesWithQuests = function()
        return {[1337] = {[1] = true}, [1517] = {[1] = true, [2] = true}}
    end
    local isolated = {Core = KH.Core, Locale = KH.Locale, DungeonRunStages = routes}
    assert(loadfile(ADDON_PATH .. "QuestieAdapter.lua"))("ForeverCompletionist", isolated)
    local uldaman = isolated.Adapter.Scan(1337)
    eq(#uldaman.rows, 2)
    zoneDB.GetZonesWithQuests = listZones
    for _, stages in pairs(routes) do
        local canonical = type(stages) == "table" and unique[stages]
        assert(canonical)
        for _, stage in ipairs(stages) do
            assert(type(stage[1]) == "string" and (#stage > 1 or stage.encounter))
        end
    end
    for area, count in pairs({[796] = 4, [1583] = 2, [2557] = 3, [2017] = 2, [2100] = 3}) do
        local run = KH.DungeonGuide.Run({zoneID = area, rows = {}})
        eq(#run.wings, count)
    end
    local ui = KH.UI
    local view, overall = KH.settings.view, ui.overallSummary
    local portrait = SetPortraitTextureFromCreatureDisplayID
    SetPortraitTextureFromCreatureDisplayID = function(texture, display) texture:SetTexture(display) end
    ui.overallSummary = KH.Core.Summarize({})
    ui.overallSummary.zones = {
        {zoneID = 16620, percent = 70, done = 7, total = 10, unknown = 0},
        {zoneID = 719, percent = 100, done = 8, total = 8, unknown = 0},
        {zoneID = 16554, percent = 20, done = 1, total = 5, unknown = 1},
    }
    ui.viewTabs[5].scripts.OnClick()
    eq(KH.settings.view, "dungeons")
    eq(ui.dungeonPanel.shown, true)
    eq(ui.dungeonHeading:IsShown(), true)
    eq(ui.dungeonStep:IsShown(), false)
    eq(ui.dungeonSearchHint:IsShown(), true)
    eq(ui.dungeonProgress.text, "1 z 28 na 100%")
    eq(ui.dungeonRows[1].boss, "Blazeroar")
    eq(ui.dungeonRows[1].portrait.texture, 6374)
    eq(ui.dungeonRows[2].boss, "Aku'mai")
    eq(ui.dungeonRows[2].portrait.texture, 2837)
    eq(ui.dungeonRows[1].bar.value, .7)
    eq(ui.dungeonRows[1].quests.text, "7 / 10 questów")
    eq(ui.dungeonRows[2].percent.text, "100%")
    eq(ui.dungeonRows[2].bar.value, 1)
    eq(ui.dungeonRows[3].percent.text, "—")
    eq(ui.dungeonRows[3].bar:IsShown(), false)
    local search = bounds(ui.dungeonSearch, ui.frame)
    eq(search.w, ui.dungeonRows[1].width)
    local tabs = bounds(ui.instanceTabs[1], ui.frame)
    assert(tabs.y + tabs.h < bounds(ui.dungeonHeading, ui.frame).y)
    local firstRow = bounds(ui.dungeonRows[1], ui.frame)
    local lastRow = bounds(ui.dungeonRows[#ui.dungeonRows], ui.frame)
    local pager = bounds(ui.dungeonPrev, ui.frame)
    assert(search.y + search.h < firstRow.y)
    assert(lastRow.y + lastRow.h < pager.y and pager.y + pager.h < ui.frame.height)
    assert(ui.dungeonPages.text:find("28", 1, true))
    ui.dungeonNext.scripts.OnClick()
    eq(ui.dungeonPage, 2)
    for _,term in ipairs({"ST","Sunken Temple","Atal","The Temple of Atal'Hakkar","Atal’Hakkar","1417"}) do
        ui.dungeonSearch:SetText(term)
        ui.dungeonSearch.scripts.OnTextChanged(ui.dungeonSearch, true)
        eq(ui.dungeonRows[1].area,1477)
        eq(ui.dungeonRows[1].name.text,"Sunken Temple")
        assert(not ui.dungeonRows[2]:IsShown())
    end
    eq(KH.Adapter.ZoneName(1417),"Sunken Temple")
    eq(KH.Adapter.ZoneName(1477),"Sunken Temple")
    ui.dungeonNext.scripts.OnClick()
    ui.dungeonSearch:SetText("  Alcaz  ")
    ui.dungeonSearch.scripts.OnTextChanged(ui.dungeonSearch, true)
    eq(ui.dungeonPage, 1)
    eq(ui.dungeonSearchHint:IsShown(), false)
    eq(ui.dungeonRows[1].area, 16620)
    eq(ui.dungeonRows[2].shown, false)
    ui.dungeonRows[1].scripts.OnClick(ui.dungeonRows[1])
    eq(ui.questCard.dungeonRun.phase, "prepare")
    eq(ui.questCard.sidebar.action.caption.text, "Mapa wejścia")
    eq(ui.questCard.sidebar.action:IsShown(), true)
    local openMap = KH.Compendium.OpenMap
    KH.Compendium.OpenMap = function(points)
        eq(points[1].map, 1445)
        return true
    end
    ui.questCard.sidebar.action.action()
    KH.Compendium.OpenMap = openMap
    ui.questCard.previous()
    assert(not ui.DungeonRunVisible())

    GetInstanceInfo = function() return "Alcaz Prison", "none", nil, nil, nil, nil, nil, 2994 end
    ui.RenderDungeons()
    eq(ui.dungeonHeading:IsShown(), false)
    eq(ui.dungeonCurrent:IsShown(), true)
    eq(ui.dungeonStep:IsShown(), true)
    ui.dungeonCurrent.scripts.OnClick(ui.dungeonCurrent)
    eq(ui.questCard.dungeonRun.phase, "run")
    ui.questCard.previous()
    GetInstanceInfo, SetPortraitTextureFromCreatureDisplayID = instanceInfo, portrait
    ui.dungeonSearch:SetText("")
    ui.dungeonSearch.scripts.OnTextChanged(ui.dungeonSearch, true)
    ui.overallSummary = overall
    ui.ShowView(view)
end)

test("Zul'Farrak separates the tablet click from the two live loot objectives", function()
    local faction, objectives = UnitFactionGroup, C_QuestLog.GetQuestObjectives
    local priorActive, priorReady = activeIDs, readyIDs
    UnitFactionGroup = function() return "Horde" end
    activeIDs = {[3527] = true, [2936] = true, [3042] = true, [2865] = true, [2768] = true}
    readyIDs = {[2936] = true, [2865] = true, [2768] = true}
    local secondDone = false
    C_QuestLog.GetQuestObjectives = function(id)
        if id == 3527 then
            return {{text = "1/1 First Mosh'aru Tablet", finished = true},
                {text = (secondDone and "1" or "0") .. "/1 Second Mosh'aru Tablet", finished = secondDone}}
        elseif id == 3042 then
            return {{text = "17/20 Troll Temper", finished = false}}
        end
        return {}
    end
    local summary, fixtures = zulfarrakFixture(false)
    local guide = KH.DungeonGuide
    local run = guide.Run(summary)
    eq(run.active, 2)
    eq(#run.ready, 3)
    local stages = {}
    for _, step in ipairs(run.stages) do stages[step.title] = step.rows end
    eq(stages["Theka the Martyr"][2].quest.id, 2936)
    assert(stages["Theka the Martyr"][3].detail:find("1/1 First Mosh'aru Tablet", 1, true))
    assert(not stages["Theka the Martyr"][3].detail:find("Second Mosh'aru Tablet", 1, true))
    assert(stages["Hydromancer Velratha"][1].detail:find("0/1 Second Mosh'aru Tablet", 1, true))

    local ui = KH.UI
    ui.OpenDungeonRun(summary)
    local scroller = ui.questCard.scroll
    scroller.GetVerticalScroll = function() return 19 end
    scroller.GetVerticalScrollRange = function() return 900 end
    assert(ui.questCard.copyText:find("17/20 Troll Temper", 1, true))
    local side = ui.questCard.sidebar
    local stops = {}
    for _, row in ipairs(side.rows) do
        if row:IsShown() then stops[row.caption.text] = row end
    end
    assert(stops["Hydromancer Velratha"])
    assert(stops["Witch Doctor Zum'rah"])
    eq(stops["Witch Doctor Zum'rah"].marker.text, "")
    side.scroll.GetVerticalScrollRange = function() return 900 end
    side.scroll:SetVerticalScroll(18)
    stops["Hydromancer Velratha"].action()
    eq(side.scroll:GetVerticalScroll(), 18)
    assert(ui.questCard.copyText:find("0/1 Second Mosh'aru Tablet", 1, true))
    secondDone, readyIDs[3527] = true, true
    ui.Update(summary)
    assert(ui.questCard.copyText:find("1/1 Second Mosh'aru Tablet", 1, true))
    eq(side.scroll:GetVerticalScroll(), 18)
    eq(side.action.caption.text, "Sprawdź przed wyjściem")
    side.action.action()
    eq(ui.questCard.dungeonRun.phase, "exit")
    assert(not ui.questCard.copyText:find("Second Mosh'aru Tablet", 1, true))
    ui.questCard.navigation[3].scripts.OnClick(ui.questCard.navigation[3])
    assert(ui.questCard.copyText:find("Gadgetzan (2)", 1, true))
    assert(ui.questCard.copyText:find("Steamwheedle Port (1)", 1, true))
    ui.questCard:Hide()
    scroller.GetVerticalScroll, scroller.GetVerticalScrollRange = nil, nil
    side.scroll.GetVerticalScrollRange = nil
    for id in pairs(fixtures) do data[id] = nil end
    UnitFactionGroup, C_QuestLog.GetQuestObjectives = faction, objectives
    activeIDs, readyIDs = priorActive, priorReady
end)

test("Maraudon routes show the correct scepter parts and filter each faction", function()
    local faction, objectives, priorActive = UnitFactionGroup, C_QuestLog.GetQuestObjectives, activeIDs
    local ids = {[7044] = "Legends of Maraudon", [7064] = "Corruption of Earth and Seed",
        [7065] = "Corruption of Earth and Seed", [93404] = "Rot and Regret"}
    for id, name in pairs(ids) do data[id] = {name = name, zoneOrSort = 2100, requiredRaces = 0} end
    activeIDs = {[7044] = true, [7064] = true, [93404] = true}
    C_QuestLog.GetQuestObjectives = function(id)
        if id == 7044 then
            return {{text = "0/1 Celebrian Diamond"}, {text = "1/1 Celebrian Rod", finished = true}}
        end
        return {}
    end
    local guide = KH.DungeonGuide
    local summary = {zoneID = 2100, zoneName = "Maraudon", rows = {}}
    local function stage(run, title)
        for _, candidate in ipairs(run.stages) do
            if candidate.title == title then return candidate end
        end
    end
    assert(stage(guide.Run(summary, "Orange"), "Noxxion").rows[1].detail:find("1/1 Celebrian Rod", 1, true))
    assert(stage(guide.Run(summary, "Purple"), "Lord Vyletongue").rows[1].detail:find("0/1 Celebrian Diamond", 1, true))
    local princess = guide.Run(summary, "Princess")
    eq(stage(princess, "Noxxion"), nil)
    eq(stage(princess, "Lord Vyletongue"), nil)
    eq(stage(princess, "Rotgrip").rows[1].quest.id, 93404)
    eq(stage(princess, "Princess Theradras").rows[1].quest.id, 7064)

    KH.UI.OpenDungeonRun(summary, nil, "Orange")
    local card, purple = KH.UI.questCard
    for _, row in ipairs(card.sidebar.rows) do
        if row:IsShown() and row.caption.text == "Fioletowe wejście" then purple = row; break end
    end
    assert(purple)
    purple.action()
    eq(card.dungeonRun.wing, "Purple")
    assert(card.copyText:find("0/1 Celebrian Diamond", 1, true))
    card.sidebar.action.action()
    eq(card.dungeonRun.phase, "exit")
    card.sidebar.action.action()
    eq(card.dungeonRun.phase, "run")
    eq(card.dungeonRun.wing, "Purple")
    card:Hide()

    UnitFactionGroup = function() return "Alliance" end
    data[7064].requiredRaces = 2
    activeIDs[7064], activeIDs[7065] = nil, true
    princess = guide.Run(summary, "Princess")
    eq(#stage(princess, "Princess Theradras").rows, 1)
    eq(stage(princess, "Princess Theradras").rows[1].quest.id, 7065)
    for id in pairs(ids) do data[id] = nil end
    UnitFactionGroup, C_QuestLog.GetQuestObjectives, activeIDs = faction, objectives, priorActive
end)



test("Chronicle and compact navigation stay independent and refresh in the current zone", function()
    local ui = KH.UI
    local level, faction, area = UnitLevel, UnitFactionGroup, KH.Adapter.CurrentZone
    local race, class = UnitRace, UnitClass
    local mapLayers, mapTextures = C_Map.GetMapArtLayers, C_Map.GetMapArtLayerTextures
    local loaded, priorZone, priorView = ui.overallSummary, KH.settings.zoneID, KH.settings.view
    UnitLevel = function() return 55 end
    UnitFactionGroup = function() return "Horde" end
    KH.Adapter.CurrentZone = function() return 17 end
    UnitRace = function() return "Troll" end
    UnitClass = function() return "Shaman", "SHAMAN" end
    C_Map.GetMapArtLayers = function(map)
        if map == 1413 then return {{layerWidth = 1200, layerHeight = 1800, tileWidth = 300, tileHeight = 300}} end
    end
    C_Map.GetMapArtLayerTextures = function()
        local files = {}
        for index = 1, 24 do files[index] = index + 100 end
        return files
    end
    KH.settings.zoneID = 14
    KH.Refresh()
    assert(ui.chronicle == nil)
    KH.settings.chronicleView = "character"
    ui.ShowCompact()
    ui.UpdateOverall({loaded = true, unknown = 0, excluded = 0, optional = 0, repeatable = 0, percent = 50, done = 38, total = 76})
    ui.chronicleButton.scripts.OnClick()
    local frame = ui.chronicle
    assert(frame:IsShown() and ui.frame:IsShown())
    eq(frame.zone.text, "The Barrens")
    eq(frame.character.text, "Mira Paprotnik")
    eq(frame.characterMeta.text, "Poziom 55  ·  Troll  ·  Shaman")
    local model
    for _, widget in ipairs(widgets) do
        if widget.kind == "PlayerModel" and widget.unit == "player" then model = widget end
    end
    assert(model and model.nativeForm)
    eq(model.previewAngle, -.27)
    frame.scripts.OnEvent(frame, "PLAYER_EQUIPMENT_CHANGED")
    assert(model.unitRefreshed)
    local sample = KH.Core.Summarize({
        quest(8001, false, "QUEST_LOG", {name = "Delivery", level = 34, active = true, readyForTurnIn = true}),
        quest(8002, false, "QUEST_LOG", {name = "In progress", level = 32, active = true}),
        quest(8003, false, "AVAILABLE", {name = "Available", level = 31}),
        quest(8004, false, "AVAILABLE", {name = "Repeat", level = 21, repeatable = true}),
        quest(8005, false, "LEVEL_TOO_LOW", {name = "Blocked", level = 58}),
    })
    sample.zoneID, sample.zoneName, sample.loaded = 17, "The Barrens", true
    KH.Chronicle.Refresh(frame, "Mira Paprotnik", 17, "The Barrens", sample, ui.overallSummary)
    eq(frame.highlights[1].name.text, "[34] Delivery")
    eq(frame.highlights[2].quest.id, 8002)
    eq(frame.highlights[3].quest.id, 8003)
    eq(frame.highlights[1].status.text, "Do oddania")
    assert(not frame.empty:IsShown())
    local compactSummary = ui.summary
    ui.summary = sample
    local originalCard = ui.questCard
    frame.highlights[1].scripts.OnClick(frame.highlights[1])
    eq(frame.page.TitleText.text, "Delivery")
    frame.pageBack.scripts.OnClick(frame.pageBack)
    frame.zoneAction.scripts.OnClick()
    eq(frame.page.TitleText.text, "The Barrens")
    frame.page.navigation[2].action()
    eq(frame.page.actions[1].text, "[34] Delivery")
    frame.page.actions[1].action()
    eq(frame.pageBack.text, "‹  Wróć do listy questów")
    frame.pageBack.scripts.OnClick(frame.pageBack)
    eq(frame.page.navigation[2].enabled, false)
    frame.pageBack.scripts.OnClick(frame.pageBack)
    eq(originalCard, ui.questCard)
    ui.summary = compactSummary
    local shelfY = bounds(frame.collections.books, frame).y
    local bottom = bounds(frame.collections.toys, frame)
    assert(bottom.y + bottom.h < frame:GetHeight())
    KH.Chronicle.Refresh(frame, "Mira Paprotnik", 17, "The Barrens", {rows = {}, loaded = true}, ui.overallSummary)
    assert(frame.empty:IsShown() and not frame.highlights[1]:IsShown())
    assert(bounds(frame.collections.books, frame).y < shelfY)
    eq(frame.percent.text, "50%")
    eq(frame.milestone.text, "Następny próg 55%  ·  Pozostało 4")
    eq(frame.portraitBackdrop.mapID, 1413)
    assert(next(frame.portraitBackdrop.tiles) and not frame.portraitBackdrop.fallback:IsShown())

    local standalone = ui.questCard
    frame.openGuide.scripts.OnClick()
    assert(frame:IsShown() and frame.page:IsShown() and not frame.dashboard:IsShown())
    eq(ui.questCard, standalone)
    eq(frame.page.parent, frame)
    eq(frame.page.TitleText.text, "The Barrens")
    eq(frame.pageBack.text, "‹  Wróć do przeglądu")
    eq(model.unit, nil)
    local history = frame.page.copyText
    local secondChapter = frame.page.sidebar.rows[2]
    assert(secondChapter:IsShown() and secondChapter.action)
    secondChapter.action()
    eq(frame.pageBack.text, "‹  Wróć do przeglądu")
    eq(frame.page.sections[1].title.text, KH.ZoneLore[17].chapters[2].title)
    eq(frame.page.sections[1].body.fontSize, 16)
    eq(frame.page.copyText, history)
    frame.page.sidebar.rows[1].action()
    eq(frame.page.sections[1].title.text, KH.ZoneLore[17].chapters[1].title)
    frame.pageBack.scripts.OnClick(frame.pageBack)
    assert(frame.dashboard:IsShown() and not frame.page:IsShown())
    eq(model.unit, "player")

    local alcaz = {zoneID = 16620, zoneName = "Alcaz Prison", rows = {}}
    ui.OpenGuide(alcaz, function() KH.Chronicle.ShowDashboard(frame) end, frame)
    eq(frame.page.TitleText.text, "Alcaz Prison")
    assert(ui.DungeonRunVisible() and not frame.dashboard:IsShown())
    frame.page.navigation[2].action()
    eq(frame.page.dungeonRun.phase, "run")
    ui.RefreshDungeonRun(alcaz)
    eq(frame.page.dungeonRun.phase, "run")
    eq(ui.questCard, standalone)
    frame.pageBack.scripts.OnClick(frame.pageBack)
    assert(frame.dashboard:IsShown() and not ui.DungeonRunVisible())

    local silithids=KH.QuestStories.byQuest[2862][1]
    local originalQuest = data[2862]
    data[2862] = {name = "War on the Woodpaw", zoneOrSort = 357}
    local compactWasShown = ui.frame:IsShown()
    ui.OpenStory(silithids, function() KH.Chronicle.ShowDashboard(frame) end, frame,
        KH.Locale.Text("chronicle.back_history"))
    local reader=frame.stories.reader.page
    eq(reader.TitleText.text, silithids.title)
    eq(reader.actions[1].text,"War on the Woodpaw")
    assert(not reader.copyText:find(silithids.chapters[1].text,1,true))
    reader.actions[1].action()
    local journalQuest=frame.stories.questPane.page
    eq(journalQuest.TitleText.text,"War on the Woodpaw")
    assert(journalQuest:IsVisible() and not frame.page:IsShown() and frame.stories.rows[1]:IsVisible())
    eq(ui.questCard, standalone)
    journalQuest.back.scripts.OnClick(journalQuest.back)
    assert(reader:IsVisible() and not journalQuest:IsVisible())
    eq(frame.stories.key,2862)
    frame.stories.back.scripts.OnClick(frame.stories.back)
    assert(frame.dashboard:IsShown() and not reader:IsVisible())
    eq(ui.frame:IsShown(), compactWasShown)
    eq(ui.questCard, standalone)
    data[2862] = originalQuest

    local viewportX, viewportY = UIParent:GetWidth(), UIParent:GetHeight()
    UIParent:SetSize(800, 560)
    ui.RenderChronicle()
    assert(frame:GetWidth() * frame.scale <= 768 and frame:GetHeight() * frame.scale <= 528)
    UIParent:SetSize(viewportX, viewportY)
    KH.Adapter.CurrentZone = function() return 14 end
    KH.Refresh()
    assert(frame.portraitBackdrop.fallback:IsShown())
    for _, tile in pairs(frame.portraitBackdrop.tiles) do assert(not tile:IsShown()) end
    eq(frame.zone.text, "Durotar")
    ui.UpdateOverall({loaded = false, unknown = 1, excluded = 0, optional = 0, repeatable = 0, percent = 100, done = 1, total = 1})
    eq(frame.percent.text, "—")
    eq(frame.bar.value, 0)
    frame.collections.mounts.scripts.OnClick()
    eq(KH.settings.view, "mounts")
    assert(ui.frame:IsShown() and frame:IsShown())
    addonSlash("")
    assert(frame:IsShown() and not ui.frame:IsShown())
    ui.UpdateOverall(nil)
    KH.QueueOverallRefresh(true)
    drain()
    assert(ui.overallSummary)
    frame.CloseButton.scripts.OnClick()
    assert(not frame:IsShown() and not ui.frame:IsShown())
    eq(model.unit, nil)
    addonSlash("chronicle")
    assert(frame:IsShown() and not ui.frame:IsShown())
    assert(frame.back == nil)
    frame.CloseButton.scripts.OnClick()
    assert(not ui.frame:IsShown() and not frame:IsShown())

    UnitLevel, UnitFactionGroup, KH.Adapter.CurrentZone = level, faction, area
    UnitRace, UnitClass = race, class
    C_Map.GetMapArtLayers, C_Map.GetMapArtLayerTextures = mapLayers, mapTextures
    KH.settings.zoneID = priorZone
    ui.UpdateOverall(loaded); ui.ShowView(priorView)
    KH.Refresh(); drain()
end)

test("Chronicle lights earned milestones only for newly confirmed turn-ins", function()
    local frame = KH.UI.chronicle
    local function display(done, states, ultra, unknown)
        local rows = {}
        for id, state in ipairs(states) do
            rows[id] = {id = id, group = "main", progressStatus = state}
        end
        KH.Chronicle.Refresh(frame, "Mira", nil, nil, nil, {loaded = true, unknown = unknown or 0,
            done = done, total = 200, percent = done / 2, rows = rows, ultraCompletionist = ultra})
    end
    local oldLevel = UnitLevel
    UnitLevel = function() return 34 end
    local meter = frame.bar
    display(0, {}, false)
    eq(meter.value, 0)
    assert(not meter.tip:IsShown() and meter.nextMark:IsShown())
    eq(meter.nextMark.point[4], meter:GetWidth() * 5 / 100)
    display(19, {"ready", "ready"}, false)
    eq(meter.value, .095)
    assert(meter.tip:IsShown())
    eq(meter.nextMark.point[4], meter:GetWidth() * 10 / 100)
    assert(not frame.reward:IsShown())
    frame.scripts.OnEvent(frame, "QUEST_TURNED_IN", 1)
    display(19, {"ready", "ready"}, false)
    assert(not frame.reward:IsShown())
    display(20, {"done", "ready"}, false)
    eq(frame.reward.text, "Zdobyty próg 10%!")
    eq(meter.nextMark.point[4], meter:GetWidth() * 15 / 100)
    assert(frame.glow:IsShown() and frame.reward:IsShown())
    frame.scripts.OnUpdate(frame, 4)
    display(20, {"done", "ready"}, false)
    assert(not frame.reward:IsShown() and not frame.glow:IsShown() and not frame.scripts.OnUpdate)
    frame.scripts.OnEvent(frame, "QUEST_TURNED_IN", 2)
    display(21, {"done", "done"}, false)
    eq(frame.reward.text, "Ukończone questy +1")
    display(200, {"done", "done"}, true)
    eq(frame.percent.text, "100%")
    eq(frame.milestone.text, "Wszystkie śledzone questy ukończone")
    eq(meter.value, 1)
    assert(not meter.tip:IsShown() and not meter.nextMark:IsShown() and meter.barColor[2] > meter.barColor[1])
    assert(not frame.reward:IsShown())
    display(200, {"done", "done"}, true, 1)
    eq(frame.percent.text, "—")
    eq(meter.value, 0)
    assert(not meter.tip:IsShown() and not meter.nextMark:IsShown())
    UnitLevel = oldLevel
end)

test("Achievement album ranks goals, awards confirmed completions, pages and reopens the original dashboard", function()
    local originalLevel, originalView, originalFaction = UnitLevel, KH.settings.chronicleView, UnitFactionGroup
    UnitLevel = function() return 34 end
    UnitFactionGroup = function() return "Horde" end
    KH.settings.chronicleView = nil
    KH.UI.OpenChronicle()
    local frame = KH.UI.chronicle
    KH.Chronicle.ShowDashboard(frame)
    local album = frame.album
    assert(album:IsShown() and not frame.dashboard:IsShown())
    local albumTab, characterTab = frame.viewTabs.album, frame.viewTabs.character
    eq(albumTab.text, KH.Locale.Text("album.title"))
    eq(characterTab.text, KH.Locale.Text("album.character"))
    assert(albumTab.selected:IsShown() and not albumTab.enabled)
    assert(characterTab.enabled and not characterTab.selected:IsShown())
    local first, second = bounds(albumTab, frame), bounds(characterTab, frame)
    assert(first.y == second.y and first.y > 54)
    assert(first.y + first.h < bounds(frame.progressHeader,frame).y)
    assert(first.x + first.w < second.x and second.x + second.w < bounds(frame.CloseButton, frame).x)
    local zones = {}
    for i = 1, 7 do
        zones[i] = {zoneID = 80000+i, zoneName = "Zone "..i, category = "world", done=i+1, total=10}
    end
    zones[8] = {zoneID=1176, zoneName="Zul'Farrak", category="dungeons", done=8, total=8}
    zones[9] = {zoneID=80009, zoneName="Unknown", category="world", done=10, total=10, unknown=1}
    local function refresh(ultra)
        KH.Chronicle.Refresh(frame, "Mira", nil, nil, nil, {done=88, total=100, percent=88, loaded=true,
            zones=zones, ultraCompletionist=ultra})
    end
    for _, tile in pairs(frame.collections) do tile.done, tile.total = nil, nil end
    refresh(false)
    eq(frame.percent.text, "88%")
    local sharedMeter = frame.bar
    assert(frame.progressHeader:IsVisible() and sharedMeter.parent == frame.progressHeader)
    assert(frame.character:IsVisible() and frame.characterMeta:IsVisible() and not frame.TitleText:IsShown())
    eq(frame.character.text, "Mira")
    local albumLeft = bounds(album.zoneMap.parent, frame)
    local albumRight = bounds(album.heading.parent, frame)
    eq(sharedMeter.value, .88)
    local function checkRowLabels(row)
        local middle = row:GetHeight() / 2
        for _, label in ipairs({row.name, row.count, row.percent}) do
            local rect = bounds(label, row)
            eq(rect.y + rect.h / 2, middle)
        end
        local name, count, percent = bounds(row.name, row), bounds(row.count, row), bounds(row.percent, row)
        -- Even in a compact row, the full icon frame stays inside the title gutter.
        assert(name.x >= row:GetWidth() * .05 + 10)
        assert(name.x + name.w + 8 <= count.x and count.x + count.w <= percent.x)
        local icon, check = bounds(row.iconRim, row), bounds(row.check, row)
        assert(icon.y >= 0 and icon.y + icon.h <= row:GetHeight() and icon.x + icon.w < name.x)
        assert(percent.x + percent.w < check.x and check.x + check.w < bounds(row.toggle, row).x)
        eq(row.count.justifyH, "RIGHT")
        eq(row.percent.justifyH, "RIGHT")
    end
    for _, widget in ipairs(widgets) do
        if widget.parent == album.tabs.world and widget.text == KH.Locale.Text("album.zones") then
            local rect = bounds(widget, album.tabs.world)
            eq(rect.y + rect.h / 2, album.tabs.world:GetHeight() / 2)
        end
    end
    checkRowLabels(album.rows[1])
    eq(album.rows[1].goal.name, "Zone 7")
    eq(album.rows[1].percent.text, "80%")
    assert(album.rows[1].panel:IsShown())
    album.rows[1].scripts.OnClick(album.rows[1])
    assert(not album.rows[1].panel:IsShown())
    refresh(false)
    assert(not album.rows[1].panel:IsShown())
    eq(album.rows[3].goal.name, "Zone 5")
    eq(album.rows[6].goal.name, "Zone 2")
    assert(not album.rows[7]:IsVisible())
    album.rows[6].scripts.OnClick(album.rows[6])
    local expanded = bounds(album.rows[6].panel, frame)
    assert(expanded.y + expanded.h < albumRight.y + albumRight.h)
    album.overview.completed.scripts.OnClick()
    eq(album.category, "earned")
    album.rows[1].scripts.OnClick(album.rows[1])
    eq(album.rows[1].percent.text,"100%")
    assert(album.rows[1].panel:IsShown() and album.rows[1].check:IsShown() and not album.seal:IsShown())
    eq(album.rows[1].goal.name, "Zul'Farrak")
    zones[7].done = 10
    refresh(false)
    eq(album.rows[1].goal.name, "Zone 7")
    assert(album.seal:IsShown() and album.seal.text:find("Zone 7", 1, true))
    zones[1].done = 10
    refresh(true)
    assert(not album.seal:IsShown())
    for i = 10, 13 do
        zones[i] = {zoneID=80000+i, zoneName="More "..i, category="world", done=0, total=10}
    end
    refresh(true)
    album.tabs.world.scripts.OnClick()
    local last = album.rows[11]
    checkRowLabels(last)
    assert(last:IsShown() and last.goal)
    local collapsed = bounds(last, frame)
    local footer = bounds(album.before, frame)
    assert(collapsed.y + collapsed.h < footer.y)
    last.scripts.OnClick(last)
    local detail = bounds(last.panel, frame)
    assert(last.panel:IsShown() and detail.y + detail.h < footer.y)
    local compact = bounds(last, frame)
    assert(compact.y < collapsed.y)
    last.scripts.OnClick(last)
    eq(bounds(last, frame).y, collapsed.y)
    album.after.scripts.OnClick()
    eq(album.page, 2)
    assert(not album.rows[2]:IsShown() and not album.after.enabled)
    eq(album.rows[1].goal.name, "Unknown")
    eq(album.rows[1].percent.text, "—")
    assert(not album.rows[1].check:IsShown())
    album.tabs.collections.scripts.OnClick()
    local book = KH.LibraryData.books[1]
    frame.collections.books.entries = {{book=book, name=book.title, status="held"}}
    local booksRow
    for _, row in ipairs(album.rows) do if row.goal and row.goal.id=="books" then booksRow=row end end
    booksRow.scripts.OnClick(booksRow)
    assert(booksRow.panel:IsShown() and not album.collection)
    booksRow.action.scripts.OnClick()
    eq(album.collection, "books")
    checkRowLabels(album.rows[1])
    assert(bounds(album.rows[1].name, album.rows[1]).w >= 400)
    album.rows[1].scripts.OnClick(album.rows[1])
    assert(album.rows[1].panel:IsShown())
    album.rows[1].action.scripts.OnClick()
    assert(frame.page:IsShown() and not album:IsShown())
    assert(not frame.progressHeader:IsVisible() and not frame.character:IsVisible())
    assert(frame.TitleText:IsVisible())
    assert(albumTab.selected:IsShown() and albumTab.enabled and characterTab.enabled)
    eq(frame.pageBack.text, "‹  Wróć do kolekcji")
    frame.pageBack.scripts.OnClick(frame.pageBack)
    assert(album:IsShown() and album.collection=="books")
    album.back.scripts.OnClick()
    assert(not album.collection)
    characterTab.scripts.OnClick()
    eq(KH.settings.chronicleView, "character")
    assert(frame.dashboard:IsShown() and not album:IsShown())
    assert(frame.progressHeader:IsVisible() and frame.bar == sharedMeter)
    assert(frame.character:IsVisible() and frame.characterMeta:IsVisible() and not frame.TitleText:IsShown())
    local left, right = bounds(frame.zone.parent, frame), bounds(frame.zoneAction.parent, frame)
    eq(left.x, albumLeft.x)
    eq(left.y, albumLeft.y)
    eq(left.h, albumLeft.h)
    eq(right.y, albumRight.y)
    eq(right.h, albumRight.h)
    eq(right.x + right.w + 15, albumRight.x + albumRight.w)
    eq(frame.bar.value, .88)
    local header = bounds(frame.progressHeader, frame)
    assert(header.y + header.h < bounds(frame.zone, frame).y)
    assert(characterTab.selected:IsShown() and not characterTab.enabled)
    assert(albumTab.enabled and not albumTab.selected:IsShown())
    KH.UI.OpenBook(book, nil, frame)
    assert(frame.page:IsShown())
    assert(characterTab.enabled and characterTab.selected:IsShown())
    characterTab.scripts.OnClick()
    assert(frame.dashboard:IsShown() and not frame.page:IsShown() and not frame.pageBack:IsShown())
    KH.UI.OpenBook(book, nil, frame)
    albumTab.scripts.OnClick()
    assert(album:IsShown() and not frame.dashboard:IsShown())
    assert(not frame.page:IsShown() and not frame.pageBack:IsShown())
    eq(KH.settings.chronicleView,"album")
    frame.CloseButton.scripts.OnClick()
    UnitLevel, KH.settings.chronicleView, UnitFactionGroup = originalLevel, originalView, originalFaction
end)

test("Chronicle recipe names fit inside the strip on every page, with or without a check", function()
    local originalView, originalLevel, originalFaction = KH.settings.chronicleView, UnitLevel, UnitFactionGroup
    UnitLevel = function() return 34 end
    UnitFactionGroup = function() return "Horde" end
    KH.settings.chronicleView = "album"
    KH.UI.OpenChronicle()
    local frame = KH.UI.chronicle
    local album = frame.album
    album.tabs.collections.scripts.OnClick()
    local entries = KH.Cooking.List(nil, false, "")
    for i, entry in ipairs(entries) do entry.status = i % 2 == 0 and "owned" or "missing" end
    frame.collections.recipes.entries = entries
    album.collection = "recipes"
    KH.AchievementAlbum.Render(frame)
    local checked, missing = 0, 0
    for page = 1, math.ceil(#entries / #album.rows) do
        if page > 1 then album.after.scripts.OnClick() end
        for _, row in ipairs(album.rows) do
            if row:IsVisible() then
                local title, count = bounds(row.name, row), bounds(row.count, row)
                assert(title.x >= 41 and title.x + title.w + 8 <= count.x)
                assert(row.name:GetUnboundedStringWidth() <= title.w, row.name.text)
                assert(row.count:GetUnboundedStringWidth() <= count.w)
                if row.check:IsShown() then checked = checked + 1 else missing = missing + 1 end
            end
        end
    end
    assert(checked > 0 and missing > 0)
    eq(checked + missing, #entries)
    album.tabs.overview.scripts.OnClick()
    frame.CloseButton.scripts.OnClick()
    KH.settings.chronicleView, UnitLevel, UnitFactionGroup = originalView, originalLevel, originalFaction
end)

test("Chronicle recommends eligible attunement from level 55 and resolves parallel skull quests", function()
    local ui = KH.UI
    local level, faction, read = UnitLevel, UnitFactionGroup, KH.Adapter.CardQuest
    local playerLevel, playerFaction = 54, "Horde"
    local status = {}
    local names = {[98325] = "Blood and Thunder", [4903] = "Warlord's Command", [4182] = "Dragonkin Menace",
        [6584] = "Chronalis", [6582] = "Scryer", [6583] = "Somnus", [6602] = "Blood of the Black Dragon Champion"}
    UnitLevel = function() return playerLevel end
    UnitFactionGroup = function() return playerFaction end
    KH.Adapter.CardQuest = function(id)
        return {id = id, name = names[id] or ("Quest " .. id), status = status[id] or "available"}
    end

    ui.OpenChronicle()
    local frame = ui.chronicle
    eq(frame.quest, nil)
    assert(not frame.raid:IsShown())
    playerLevel = 55
    KH.Refresh()
    eq(frame.raidQuest.text, "Blood and Thunder")
    assert(frame.raid:IsShown())
    local full = {loaded=true, done=1, total=4, highlights={}}
    for i = 1, 3 do full.highlights[i] = {id=i, name="Quest "..i, level=55, status="active"} end
    KH.Chronicle.Refresh(frame, "Mira", 17, "The Temple of Atal'Hakkar", full, ui.overallSummary, {})
    local panel = bounds(frame.zoneAction.parent, frame)
    local raid = bounds(frame.raid, frame)
    assert(frame.raid:IsVisible() and frame.highlights[3]:IsVisible())
    assert(raid.y + raid.h < bounds(frame.collections.books, frame).y)
    local zone = bounds(frame.zone, frame)
    assert(zone.y + zone.h < bounds(frame.zoneCount, frame).y)
    for _, tile in pairs(frame.collections) do
        local r = bounds(tile, frame)
        assert(r.x >= panel.x and r.x + r.w <= panel.x + panel.w)
        assert(r.y + r.h + 12 <= panel.y + panel.h)
        local title, count = bounds(tile.name, tile), bounds(tile.count, tile)
        assert(title.x + title.w < count.x and title.y + title.h < bounds(tile.bar, tile).y)
    end
    status[98325] = "blocked"
    KH.Refresh()
    assert(not frame.raid:IsShown())
    status[98325] = "done"
    KH.Refresh()
    eq(frame.raidQuest.text, "Warlord's Command")
    frame.raid.scripts.OnClick()
    assert(frame.page.copyText:find("Blood and Thunder", 1, true))
    assert(frame.page.copyText:find("Blood of the Black Dragon Champion", 1, true))
    assert(frame:IsShown() and frame.page:IsShown() and not frame.dashboard:IsShown())
    frame.pageBack.scripts.OnClick(frame.pageBack)
    assert(frame.dashboard:IsShown() and not frame.page:IsShown())

    status[6570], status[6584], status[6582] = "done", "done", "active"
    KH.Refresh()
    eq(frame.quest.id, 6582)
    status[6583] = "ready"
    KH.Refresh()
    eq(frame.quest.id, 6583)
    status[6602] = "done"
    KH.Refresh()
    assert(frame.attuned and not frame.raid:IsShown())
    playerFaction, playerLevel = "Alliance", 54
    KH.Refresh()
    assert(not frame.raid:IsShown())
    playerLevel = 55
    KH.Refresh()
    eq(frame.quest.id, 4182)
    assert(frame.raid:IsShown())
    eq(frame.raidQuest.text, "Dragonkin Menace")
    eq(frame.attuned, false)
    local compactWasShown = ui.frame:IsShown()
    frame.CloseButton.scripts.OnClick()
    assert(not frame:IsShown())
    eq(ui.frame:IsShown(), compactWasShown)
    UnitLevel, UnitFactionGroup, KH.Adapter.CardQuest = level, faction, read
    KH.Refresh(); drain()
end)

test("Chronicle drags from its title bar, saves a separate position, and resets to center", function()
    local level, faction, priorSettings = UnitLevel, UnitFactionGroup, KronikaHordySettings
    local oldSlash = SlashCmdList.FOREVERCOMPLETIONIST
    UnitLevel = function() return 55 end
    UnitFactionGroup = function() return "Horde" end
    local compactPosition = {point = "RIGHT", relativePoint = "RIGHT", x = -20, y = 41}
    local instance, send = freshSession({visible = false, position = compactPosition})
    send("PLAYER_LOGIN")
    instance.UI.OpenChronicle()
    local frame = instance.UI.chronicle
    local moving = false
    frame.StartMoving = function() moving = true end
    frame.StopMovingOrSizing = function() moving = false end
    frame.dragHandle.scripts.OnDragStart()
    eq(moving, true)
    frame:ClearAllPoints()
    frame:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 110, -152)
    frame.dragHandle.scripts.OnDragStop()
    eq(moving, false)
    local position = instance.settings.chroniclePosition
    eq(position.point, "TOPLEFT")
    eq(position.relativePoint, "TOPLEFT")
    eq(position.x, 110)
    eq(position.y, -152)
    eq(instance.settings.position, compactPosition)

    local reloaded, login = freshSession({visible = false, chroniclePosition = position})
    login("PLAYER_LOGIN")
    reloaded.UI.OpenChronicle()
    local reloadedFrame = reloaded.UI.chronicle
    local point, parent, relativePoint, x, y = reloadedFrame:GetPoint()
    eq(point, "TOPLEFT")
    eq(parent, UIParent)
    eq(relativePoint, "TOPLEFT")
    eq(x, 110)
    eq(y, -152)
    SlashCmdList.FOREVERCOMPLETIONIST("reset")
    eq(reloaded.settings.chroniclePosition, nil)
    eq(reloadedFrame:GetPoint(), "CENTER")

    drain()
    UnitLevel, UnitFactionGroup = level, faction
    KronikaHordySettings = priorSettings
    SlashCmdList.FOREVERCOMPLETIONIST = oldSlash
end)

test("minimap launcher toggles windows independently, saves its angle and can be hidden", function()
    local previousLevel, previousFaction = UnitLevel, UnitFactionGroup
    UnitFactionGroup = function() return "Horde" end
    UnitLevel = function() return 54 end
    local oldMap, oldCursor, oldShape = Minimap, GetCursorPosition, GetMinimapShape
    local oldSettings, oldPrefs = KronikaHordySettings, KronikaAzerothPreferences
    local oldClick, oldLevel = methods.RegisterForClicks, methods.SetFrameLevel
    methods.RegisterForClicks = function(w, ...) w.clicks = {...} end
    methods.SetFrameLevel = function(w, n) w.level = n end
    Minimap = widget("Minimap")
    Minimap:SetSize(180, 160)
    Minimap:SetScale(.75)
    Minimap.GetCenter = function() return 400, 200 end
    Minimap.GetFrameLevel = function() return 5 end
    GetCursorPosition = function() return 300, 225 end
    KronikaAzerothPreferences = {locale="enUS", completionModeChosen=true}
    local addon, send = freshSession({visible=false})
    send("PLAYER_LOGIN"); drain()
    local ui = addon.UI
    local b = ui.minimapButton
    assert(b:IsShown() and b.clicks[2]=="RightButtonUp")
    b.scripts.OnClick(b,"LeftButton")
    assert(ui.ChronicleVisible() and not ui.frame:IsShown())
    b.scripts.OnClick(b,"RightButton")
    assert(ui.ChronicleVisible() and ui.frame:IsShown())
    b.scripts.OnDragStart(b)
    b.scripts.OnUpdate(b)
    b.scripts.OnDragStop(b)
    assert(not b.scripts.OnUpdate and math.abs(b.point[4]) < .001 and math.abs(b.point[5] - 80) < .001)
    ui.chronicle:Hide()
    b.scripts.OnClick(b,"LeftButton")
    assert(not ui.ChronicleVisible())
    b.scripts.OnMouseDown(b)
    ui.ToggleSettings()
    local opt = ui.settingsPanel.minimap
    opt:SetChecked(false); opt.scripts.OnClick(opt)
    assert(not b:IsShown())
    local reloaded, login = freshSession(addon.settings)
    login("PLAYER_LOGIN"); drain()
    assert(not reloaded.UI.minimapButton:IsShown())
    reloaded.UI.ToggleSettings()
    opt=reloaded.UI.settingsPanel.minimap
    opt:SetChecked(true); opt.scripts.OnClick(opt)
    assert(reloaded.UI.minimapButton:IsShown() and math.abs(reloaded.UI.minimapButton.point[5] - 80)<.001)
    UnitLevel, UnitFactionGroup = previousLevel, previousFaction
    methods.RegisterForClicks, methods.SetFrameLevel = oldClick, oldLevel
    Minimap, GetCursorPosition, GetMinimapShape = oldMap, oldCursor, oldShape
    KronikaHordySettings, KronikaAzerothPreferences = oldSettings, oldPrefs
end)

if EXPORT_PREVIEW then
    if PREVIEW_QUEST == 978 then
        local settings, prefs = KH.settings, KronikaAzerothPreferences
        KronikaAzerothPreferences = {locale = "enUS"}
        local en, send = freshSession(settings)
        send("PLAYER_LOGIN"); drain()
        KH = en
        KronikaAzerothPreferences = prefs
    end
    KH.settings.expanded=true;KH.UI.loading=false;KH.UI.Layout()
    local entries={
        {93663,"Lost in Transit",35,"QUEST_LOG"},{1389,"Draenethyst Crystals",35,"QUEST_LOG",true},
        {93429,"Blood of My Blood",35,"AVAILABLE"},{93430,"Taking the Bait Back",35,"COMPLETED"},
        {93464,"The Visiting Mage",38,"NO_PREQUESTSINGLE"},{1393,"Galen's Escape",38,"AVAILABLE"},
        {1392,"Noboru the Cudgel",39,"AVAILABLE"},{698,"Lack of Surplus",40,"COMPLETED"},
        {1424,"Pool of Tears",43,"COMPLETED"},{1430,"Fresh Meat",44,"AVAILABLE"},
        {2622,"The Missing Orders",50,"LEVEL_TOO_LOW"},{3512,"In Eranikus' Own Words",55,"LEVEL_TOO_LOW"},
    }
    local samples={}
    for _,entry in ipairs(entries) do
        local id,name,level,reason=unpack(entry)
        data[id]={name=name,questLevel=level,zoneOrSort=8}
        samples[#samples+1]=quest(id,reason=="COMPLETED",reason,
            {name=name,level=level,requiredLevel=30,zoneOrSort=8,active=reason=="QUEST_LOG",readyForTurnIn=entry[5]})
    end
    data[93663].objectivesText={"Find the missing courier and deliver the shipment to The Harborage."}
    data[93663].startedBy={{900001}}
    data[93663].finishedBy={{900002}}
    qdb.QueryNPCSingle=function(id,key)
        local npcs={
            [900001]={name="Dar",spawns={[8]={{44.7,57.2}}}},
            [900002]={name="Magtoor",spawns={[8]={{26.0,31.4}}}},
        }
        return npcs[id] and npcs[id][key]
    end
    local s=KH.Core.Summarize(samples);s.zoneName="Swamp of Sorrows";s.zoneID=8;s.loaded=true
    KH.UI.filter="all";KH.UI.searchText="";KH.UI.page=1
    local overview=overviewFixture();overview.done,overview.total,overview.percent=415,2350,415/2350*100
    overview.activeAll,overview.readyAll,overview.available,overview.blocked=5,5,364,1562
    overview.optional,overview.repeatable,overview.excluded=69,423,5
    KH.UI.overviewGroup="world";KH.UI.overviewQuery="";KH.UI.overviewPage=1
    KH.UI.Update(s);KH.UI.UpdateOverall(overview)
    for _,q in ipairs(s.rows) do if q.id==93663 then KH.UI.QuestDetails(q);break end end
    if PREVIEW_QUEST == 187 or PREVIEW_QUEST == 583 then
        local ids = {185, 186, 187, 188, 190, 191, 192, 193, 194, 195, 196, 197}
        local series = {"Tiger Mastery", "Panther Mastery", "Raptor Mastery"}
        local examples = {}
        for index, id in ipairs(ids) do
            local name = series[math.ceil(index / 4)]
            local verb = index <= 2 and "COMPLETED" or index == 3 and "QUEST_LOG" or "AVAILABLE"
            data[id] = {name = name, zoneOrSort = 33, questLevel = 31 + (index - 1) % 4 * 2}
            examples[#examples + 1] = quest(id, index <= 2, verb, {name = name, zoneOrSort = 33,
                level = data[id].questLevel, requiredLevel = 28, active = index == 3, readyForTurnIn = index == 3})
        end
        data[187].startedBy, data[187].finishedBy = {{715}}, {{715}}
        data[187].preQuestSingle, data[187].nextQuestInChain = {186}, 188
        data[583] = {name = "Welcome to the Jungle", questLevel = 31, zoneOrSort = 33,
            startedBy = {{900003}}, finishedBy = {{900004}},
            objectivesText = {"Speak with Hemet Nesingwary"}, nextQuestInChain = 185}
        examples[#examples + 1] = quest(583, true, "COMPLETED", {
            name = data[583].name, level = 31, requiredLevel = 28, zoneOrSort = 33,
        })
        local npcs = {
            [715] = {name = "Ajeck Rouack", spawns = {[33] = {{35.6, 10.6}}}},
            [900003] = {name = "Barnil Stonepot", spawns = {[33] = {{35.7, 10.5}}}},
            [900004] = {name = "Hemet Nesingwary", spawns = {[33] = {{35.7, 10.8}}}},
        }
        qdb.QueryNPCSingle = function(id, key)
            local npc = npcs[id]
            return npc and npc[key] or nil
        end
        local stv = KH.Core.Summarize(examples)
        stv.zoneID, stv.zoneName = 33, "Stranglethorn Vale"
        KH.UI.Update(stv)
        for _, q in ipairs(stv.rows) do if q.id == PREVIEW_QUEST then KH.UI.QuestDetails(q); break end end
    end
    if PREVIEW_QUEST == 0 then KH.UI.OpenCompletion(s) end
    if PREVIEW_QUEST == 978 then
        UnitFactionGroup = function() return "Horde" end
        completedIDs, activeIDs, readyIDs = {3520, 2933, 2934, 2935}, {[2936]=true, [2770]=true}, {}
        local zf = zulfarrakFixture(false)
        KH.UI.Update(zf)
        KH.UI.OpenGuide(zf)
    end
    function PREVIEW_WIDGETS(root)
        local result={}
        for _,w in ipairs(widgets) do
            local p,visible=w,true
            while p and p~=root do visible=visible and p.shown;p=p.parent end
            if p==root then
                local r=bounds(w,root)
                local _,size=w:GetFont()
                local scroll=w.parent
                while scroll and scroll~=root and scroll.kind~="ScrollFrame" do scroll=scroll.parent end
                local crop=scroll and scroll~=root and bounds(scroll,root)
                local color=w.textColor
                if w.parent and w.parent.caption==w then
                    local font=w.parent.enabled==false and w.parent.disabledFont or w.parent.normalFont
                    color=font and font.textColor or color
                end
                table.insert(result,{kind=w.kind,template=w.template,text=w.text,visible=visible,
                    x=r.x,y=r.y,width=r.w,height=r.h,color=w.color,gradient=w.gradient,textColor=color,
                    scrollRange=w.child and w.child.height-r.h,
                    barColor=w.barColor,value=w.value,
                    layer=w.layer,sublevel=w.sublevel,fontSize=size,justifyH=w.justifyH,wordWrap=w.wordWrap,
                    spacing=w.spacing,buttonCaption=w.parent and w.parent.caption==w,scrollBounds=crop and {crop.x,crop.y,crop.w,crop.h}})
            end
        end
        return result
    end
    PREVIEW_KH=KH
end

test("Legacy pins follow undiscovered exploration criteria and recycled rows", function()
    local addon, send = freshSession({})
    send("PLAYER_LOGIN")
    local savedHook, savedNum, savedCriteria = hooksecurefunc, GetAchievementNumCriteria, GetAchievementCriteriaInfo

    local undiscovered, discovered = CreateFrame("Frame"), CreateFrame("Frame")
    for _, row in ipairs({undiscovered, discovered}) do
        row.Name = row:CreateFontString()
        row.Name:Show()
        row.Check = row:CreateTexture()
    end
    undiscovered.Name:SetText("Local Dolanaar")
    discovered.Name:SetText("Local Darnassus")
    undiscovered.Check:Hide()
    discovered.Check:Show()
    local dolanaarDone = false
    GetAchievementNumCriteria = function(id) eq(id, 842); return 2 end
    GetAchievementCriteriaInfo = function(id, index)
        eq(id, 842)
        if index == 1 then return "Local Dolanaar", 43, dolanaarDone, nil, nil, nil, nil, 86 end
        return "Local Darnassus", 43, true, nil, nil, nil, nil, 85
    end

    local objectives = CreateFrame("Frame")
    objectives.criteriaPool = {EnumerateActive = function() return pairs({[undiscovered] = true, [discovered] = true}) end}
    objectives.Display = function() end
    objectives:Show()
    LegacyChallengeObjectives = objectives
    local hooks = 0
    hooksecurefunc = function(frame, key, hook)
        hooks = hooks + 1
        local original = frame[key]
        frame[key] = function(obj, ...) original(obj, ...); hook(obj, ...) end
    end
    send("ADDON_LOADED", "Blizzard_LegacySystem")
    send("PLAYER_REGEN_ENABLED")
    eq(hooks, 1)
    objectives:Display(842)
    objectives.id = 842

    local pin
    for _, w in ipairs(widgets) do
        if w.kind == "Button" and w.parent == undiscovered then pin = w end
        assert(w.kind ~= "Button" or w.parent ~= discovered)
    end
    assert(pin and pin:IsShown())
    addon.Compendium.OpenMap = function(points)
        eq(#points, 1)
        eq(points[1].map, 1438)
        eq(points[1].title, "Local Dolanaar")
        eq(points[1].x, 56.26)
        eq(points[1].y, 60.34)
        return true
    end
    pin.scripts.OnClick(pin)
    dolanaarDone = true
    send("CRITERIA_UPDATE")
    eq(pin:IsShown(), false)
    eq(pin.destination, nil)

    dolanaarDone = false
    send("CRITERIA_UPDATE")
    eq(pin:IsShown(), true)
    objectives:Display(67000)
    objectives.id = 67000
    eq(pin:IsShown(), false)
    eq(pin.destination, nil)
    hooksecurefunc, GetAchievementNumCriteria, GetAchievementCriteriaInfo = savedHook, savedNum, savedCriteria
    LegacyChallengeObjectives = nil
end)

test("quest rewards follow the opened quest, preserve choices and update on a late load", function()
    local oldLocale = KH.Locale.Current()
    KH.Locale.Set("enUS")
    local saved = {}
    local function stub(name, value)
        saved[#saved + 1] = {name, _G[name]}
        _G[name] = value
    end
    local current, loaded = 93663, false
    local function verify(id) eq(id, current) end
    stub("HaveQuestData", function(id) verify(id); return loaded end)
    stub("GetQuestLogRewardXP", function(id) verify(id); return loaded and 1200 or 0 end)
    stub("GetQuestLogRewardMoney", function(id) verify(id); return loaded and 10203 or 0 end)
    stub("GetMoneyString", nil)
    stub("GetNumQuestLogRewards", function(id) verify(id); return loaded and 1 or 0 end)
    stub("GetNumQuestLogChoices", function(id) verify(id); return loaded and 2 or 0 end)
    stub("GetQuestLogRewardInfo", function(i,id) verify(id); eq(i,1); return "Thread", 0, 3 end)
    stub("GetQuestLogChoiceInfo", function(i,id) verify(id); return i == 1 and "Axe" or "Staff", 0, 1 end)
    stub("C_QuestInfoSystem", {GetQuestRewardSpells = function(id) verify(id); return loaded and {99} or {} end})
    stub("C_Spell", {GetSpellName = function() return "Campfire" end})
    local oldBase, oldRep = KH.Adapter.BaseQuestXP, KH.Adapter.QuestReputation
    KH.Adapter.BaseQuestXP = function(id) verify(id); return 1500 end
    KH.Adapter.QuestReputation = function() return {"Reputation · Example (+25)"} end
    local requested, oldRequest = nil, C_QuestLog.RequestLoadQuestByID
    C_QuestLog.RequestLoadQuestByID = function(id) requested = id end
    local ui = KH.UI
    ui.QuestDetails({id=current, name="Test quest", status="available"})
    eq(requested, current)
    local card = ui.questCard
    assert(card.copyText:find("1500 base XP", 1, true))
    assert(not card.copyText:find("\n0 XP", 1, true))
    loaded = true
    event("QUEST_DATA_LOAD_RESULT", current+1, true)
    assert(card.copyText:find("1500 base XP", 1, true))
    event("QUEST_DATA_LOAD_RESULT", current, true)
    for _, text in ipairs({"1200 XP","1g 2s 3c","You receive\n  3 × Thread","Choose one\n  Axe\n  Staff","Campfire","Example (+25)"}) do
        assert(card.copyText:find(text, 1, true), text)
    end
    assert(not card.copyText:find("base XP", 1, true))
    GetQuestLogRewardXP = function(id) verify(id); return 0 end
    assert(KH.QuestRewards.Text(current, true):find("0 XP", 1, true))
    card:Hide()
    C_QuestLog.RequestLoadQuestByID = oldRequest
    KH.Adapter.BaseQuestXP, KH.Adapter.QuestReputation = oldBase, oldRep
    for _, pair in ipairs(saved) do _G[pair[1]] = pair[2] end
    KH.Locale.Set(oldLocale)
end)

test("Westfall quest rewards survive empty log APIs, late item loads and changing cards", function()
    local locale, oldItem, oldNames = KH.Locale.Current(), C_Item, KH.Adapter.ItemName
    local oldFixed, oldChoices = GetNumQuestLogRewards, GetNumQuestLogChoices
    local oldLoaded, oldOnQuest = HaveQuestData, C_QuestLog.IsOnQuest
    KH.Locale.Set("enUS")
    HaveQuestData = function() return true end
    C_QuestLog.IsOnQuest = function() return false end
    GetNumQuestLogRewards = function() return 0 end
    GetNumQuestLogChoices = function() return 0 end
    KH.Adapter.ItemName = function() return nil end
    local names = {[1566] = "Edge of the People's Militia", [1480] = "Fist of the People's Militia",
        [12296] = "Spark of the People's Militia"}
    local requests = {}
    C_Item = {GetItemNameByID = function(id) return names[id] end,
        RequestLoadItemDataByID = function(id) requests[id] = (requests[id] or 0) + 1 end}

    local ui = KH.UI
    ui.QuestDetails({id = 14, name = "The People's Militia", status = "available"})
    local card = ui.questCard
    local choices = "Choose one\n  Edge of the People's Militia\n  Fist of the People's Militia\n  Spark of the People's Militia\n  "
    assert(card.copyText:find(choices .. "#270006", 1, true))
    eq(requests[270006], 1)
    names[270006] = "Boots of the People's Militia"
    event("ITEM_DATA_LOAD_RESULT", 270006, true)
    assert(card.copyText:find(choices .. names[270006], 1, true))
    assert(not card.copyText:find("You receive", 1, true))
    ui.QuestDetails({id = 12, name = "The People's Militia", status = "done"})
    event("ITEM_DATA_LOAD_RESULT", 270006, true)
    assert(not card.copyText:find("Choose one", 1, true))
    assert(not card.copyText:find("have not been verified", 1, true))

    -- A quest with both reward groups keeps its original stack sizes.
    local text = KH.QuestRewards.Text(103, true)
    assert(text:find("You receive\n  #955\n  #1180", 1, true))
    assert(text:find("Choose one\n  3 × #2455\n  3 × #118", 1, true))
    assert(KH.QuestRewards.Text(9000000, true):find("have not been verified", 1, true))
    card:Hide()
    C_Item, KH.Adapter.ItemName = oldItem, oldNames
    GetNumQuestLogRewards, GetNumQuestLogChoices = oldFixed, oldChoices
    HaveQuestData, C_QuestLog.IsOnQuest = oldLoaded, oldOnQuest
    KH.Locale.Set(locale)
end)

test("tabards track appearances, filter by faction and source, and open the dressing room", function()
    local oldWardrobe, oldFaction, oldDress = C_TransmogCollection, UnitFactionGroup, DressUpItemLink
    local side, owned, tried = "Alliance", {[23192]=true}, nil
    UnitFactionGroup = function() return side end
    C_TransmogCollection = {
        GetItemInfo = function(id) return id, id+1 end,
        GetAppearanceInfoBySource = function(source)
            return {appearanceIsCollected = owned[source-1] == true, sourceIsCollected = false}
        end,
    }
    DressUpItemLink = function(item) tried = item end
    local rows, counts = KH.Tabards.List(true, false, "Herod", false)
    eq(#rows, 1); eq(rows[1].id, 23192); eq(rows[1].status, "owned")
    eq(counts.total, 9); eq(counts.owned, 1); eq(counts.ready, true)
    rows, counts = KH.Tabards.List(true, true, "#23192", false)
    eq(#rows, 0); eq(counts.target, 9)
    rows, counts = KH.Tabards.List(true, true, "Darkspear Battle Tabard", true)
    eq(#rows, 1); eq(counts.target, 15)
    rows = KH.Tabards.List(true, false, "#272449", false); eq(#rows, 0)
    side = "Horde"
    rows = KH.Tabards.List(true, false, "#272449", false); eq(#rows, 1)
    local ui = KH.UI
    ui.ShowCompact("tabards")
    ui.OpenCollectionEntry(ui.collections.tabards, rows[1])
    local card = ui.questCard
    local preview
    for _, action in ipairs(card.actions) do
        if action.shown and action.caption:GetText() == KH.Locale.Text("tabards.try_on") then preview = action end
    end
    assert(preview); preview.scripts.OnClick(preview); eq(tried, "item:272449")
    owned[272449] = true
    event("TRANSMOG_COLLECTION_SOURCE_ADDED", 272450)
    eq(card.collection.entry.status, "owned")
    C_TransmogCollection = nil
    rows, counts = KH.Tabards.List(true, false, "#272449", false)
    eq(counts.ready, false); eq(rows[1].status, "unknown")
    rows = KH.Tabards.List(true, true, "#272449", false); eq(#rows, 0)
    card:Hide(); ui.ShowView("zone")
    C_TransmogCollection, UnitFactionGroup, DressUpItemLink = oldWardrobe, oldFaction, oldDress
end)

test("dungeon keys keep character history across bank visits and keyring moves", function()
    local items, container, quests, settings = C_Item, C_Container, C_QuestLog, KH.settings
    local carried, bank, ring, flags = {}, {}, {}, {}
    local bankVisible = false
    C_Item = {GetItemCount = function(id, includeBank)
        return (carried[id] or 0) + (includeBank and bankVisible and bank[id] or 0)
    end}
    C_Container = {GetContainerNumSlots = function() return #ring end,
        GetContainerItemID = function(_, slot) return ring[slot] end}
    C_QuestLog = {IsQuestFlaggedCompleted = function(id) return flags[id] end}
    KH.settings = {}
    local function key(id)
        return KH.DungeonKeys.List(nil, false, "#" .. id)[1]
    end
    eq(key(7146).location, "unseen")
    ring[1] = 7146
    KH.DungeonKeys.Scan()
    eq(key(7146).location, "ring")
    eq(#KH.DungeonKeys.List(nil, true, "#7146"), 0)
    ring[1], carried[7146] = nil, 1
    KH.DungeonKeys.Scan()
    eq(key(7146).location, "bags")
    flags[7046] = true
    KH.DungeonKeys.Scan()
    eq(key(17191).location, "unlocated")
    bankVisible, bank[17191] = true, 1
    KH.DungeonKeys.Scan("BANKFRAME_OPENED")
    eq(key(17191).location, "bank")
    eq(KH.NextStep.Key(key(17191)), KH.Locale.Text("next.bank", "Scepter of Celebras"))
    bankVisible = false
    KH.DungeonKeys.Scan("BANKFRAME_CLOSED")
    local history = KH.settings
    KH.settings = {}
    flags[7046] = false
    eq(key(17191).status, "missing")
    KH.settings = history
    eq(key(17191).location, "bank")
    bankVisible, bank[17191], carried[17191] = true, nil, 1
    KH.DungeonKeys.Scan("BANKFRAME_OPENED")
    eq(key(17191).location, "bags")
    carried[17191] = nil
    KH.DungeonKeys.Scan()
    eq(key(17191).status, "owned")
    eq(key(17191).location, "unlocated")
    eq(#KH.DungeonKeys.ForDungeon(2017), 2)
    eq(KH.DungeonKeys.ForDungeon(2100)[1].id, 17191)
    eq(#KH.DungeonKeys.List(nil, false, "Maraudon"), 1)
    C_Item, C_Container, C_QuestLog, KH.settings = items, container, quests, settings
    KH.DungeonKeys.Scan()
end)

test("next step uses quest state, unfinished objectives and the local recipe vendor", function()
    local live, sources = KH.Adapter.LiveObjectives, KH.Cooking.Sources
    local detail = {finish = {"NPC B"}, start = {"NPC A"}, goals = {"Fallback"}, prerequisites = {}}
    eq(KH.NextStep.Quest({id=1, status="ready"}, detail), KH.Locale.Text("next.turn_in", "NPC B"))
    eq(KH.NextStep.Quest({id=1, status="available"}, detail), KH.Locale.Text("next.pick_up", "NPC A"))
    eq(KH.NextStep.Quest({id=1, status="done"}, detail), nil)
    KH.Adapter.LiveObjectives = function() return {{text="Finished",done=true},{text="Collect 2 gems",done=false}} end
    eq(KH.NextStep.Quest({id=1, status="active"}, detail), "Collect 2 gems")
    KH.Cooking.Sources = function() return {
        {kind="vendor",title="Elsewhere",points={{area=40}}},
        {kind="vendor",title="Local",points={{area=33}}}} end
    local recipe = {recipe={},status="missing"}
    eq(KH.NextStep.Recipe(recipe,33), KH.Locale.Text("next.recipe.vendor", "Local — " .. KH.Adapter.ZoneName(33)))
    recipe.status = "owned"
    eq(KH.NextStep.Recipe(recipe,33),nil)
    KH.Adapter.LiveObjectives, KH.Cooking.Sources = live, sources
end)

test("Chronicle dungeon rows fit the pager, open in the same window and retain the page", function()
    local ui = KH.UI
    local oldView, oldScan, oldLevel, oldFaction = KH.settings.chronicleView, KH.Adapter.Scan, UnitLevel, UnitFactionGroup
    UnitLevel = function() return 55 end
    UnitFactionGroup = function() return "Horde" end
    KH.settings.chronicleView = "album"
    ui.OpenChronicle()
    local frame = ui.chronicle
    KH.Chronicle.ShowDashboard(frame)
    local zones = {}
    for area, route in pairs(KH.DungeonRunStages) do
        zones[#zones+1] = {zoneID=area,zoneName=route.name,category="dungeons",done=1,total=2}
    end
    local album = frame.album
    album.summary = {zones=zones,loaded=true}
    album.tabs.dungeons.scripts.OnClick()
    eq(album.heading.text, KH.Locale.Text("album.dungeon_quests"))
    eq(album.pages.text, KH.Locale.Text("pagination.range", 1, 11, #zones))
    eq(#album.rows, 11)
    eq(album.rows[1].percent:GetText(),"50%")
    eq(album.rows[1].check:IsShown(),false)
    for _, row in ipairs(album.rows) do
        eq(row.bar.value, .5)
        assert(row:IsVisible() and row.toggle.plan:IsVisible())
        assert(not row.toggle.down:IsVisible() and not row.panel:IsVisible())
        eq(row.caption.text, "")
        eq(row.height,32)
        eq(row.iconRim.width,27)
        eq(row.count.text, KH.Locale.Text("chronicle.fraction", 1, 2))
        local name, bar = bounds(row.name, row), bounds(row.bar, row)
        assert(name.x + name.w < bar.x and bar.x + bar.w < bounds(row.count,row).x)
        eq(bar.x, bounds(album.rows[1].bar, album.rows[1]).x)
    end
    local last = bounds(album.rows[#album.rows],frame)
    assert(last.y + last.h < bounds(album.before,frame).y)
    album.after.scripts.OnClick()
    eq(album.page,2)
    eq(album.pages.text, KH.Locale.Text("pagination.range", 12, math.min(22, #zones), #zones))
    local row = album.rows[1]
    local selected = row.goal.id
    KH.Adapter.Scan = function(area)
        eq(area,selected)
        return {zoneID=area,zoneName=row.goal.name,rows={},done=1,total=2}
    end
    row.scripts.OnClick(row)
    assert(frame.page:IsShown() and not album:IsShown())
    eq(frame.page.dungeonRun.summary.zoneID,selected)
    KH.Adapter.Scan = oldScan
    frame.pageBack.scripts.OnClick(frame.pageBack)
    eq(album.category,"dungeons")
    eq(album.page,2)
    eq(album.rows[1].goal.id,selected)
    eq(album:IsShown(),true)
    album.tabs.world.scripts.OnClick()
    eq(row:IsShown(),false)
    frame:Hide()
    KH.settings.chronicleView, UnitLevel, UnitFactionGroup = oldView, oldLevel, oldFaction
end)

test("keys shortcut, preparation link and live bank reminder use the same key card", function()
    local ui = KH.UI
    local items, settings = C_Item, KH.settings.dungeonKeys
    local inBank = true
    C_Item = {GetItemCount=function(id, includesBank)
        if id ~= 17191 then return 0 end
        return (includesBank or not inBank) and 1 or 0
    end}
    KH.settings.dungeonKeys = nil
    KH.DungeonKeys.Scan("BANKFRAME_OPENED")
    addonSlash("klucze")
    eq(KH.settings.view,"keys")
    local summary = {zoneID=2100,zoneName="Maraudon",rows={},total=0,done=0}
    ui.OpenDungeonPlan(summary,nil,{phase="prepare"})
    local card = ui.questCard
    eq(card.sections[1].title:GetText(), KH.Locale.Text("keys.plan"))
    local keyRow=card.sidebar.rows[1]
    eq(keyRow.marker.text,"0/1")
    eq(keyRow.hint.text,KH.Locale.Text("guide.plan_bank",1))
    local action = card.actions[1]
    eq(action:GetText(), "Scepter of Celebras")
    action.action()
    eq(card.collection.entry.id,17191)
    eq(card.sections.nextStep.body:GetText(),KH.Locale.Text("next.bank","Scepter of Celebras"))
    inBank = false
    KH.DungeonKeys.Scan()
    ui.RefreshCollection("keys")
    eq(card.collection.entry.location,"bags")
    eq(card.sections.nextStep.frame:IsShown(),false)
    card.previous()
    eq(card.dungeonRun.phase,"prepare")
    eq(keyRow.marker.text,"1/1");assert(not keyRow.hint:IsShown())
    card:Hide()
    C_Item, KH.settings.dungeonKeys = items, settings
    KH.DungeonKeys.Scan("BANKFRAME_CLOSED")
    ui.ShowView("zone")
end)

test("compact frames and collection meters use Chronicle artwork with a marker only for overall progress", function()
    local ui, skin = KH.UI, KH.Skin
    local meters = {ui.bar, ui.overallBar, ui.collectionNav.bar}
    for _, tile in ipairs(ui.collectionMenu.tiles) do meters[#meters+1] = tile.bar end
    eq(#meters, 14)
    for _, frame in ipairs({ui.frame, ui.picker, ui.questCard, ui.textWindow}) do
        eq(frame.wood.backdrop.edgeFile, ui.chronicle.wood.backdrop.edgeFile)
    end
    for _, bar in ipairs(meters) do
        eq(bar:GetStatusBarTexture().texture, ui.chronicle.bar:GetStatusBarTexture().texture)
        assert(bar.tip and bar.nextMark)
        if bar ~= ui.overallBar then assert(not bar.nextMark:IsShown()) end
    end
    local bar = skin.ChronicleMeter(ui.frame, 0, 0, 200, 16)
    skin.SetMeterProgress(bar, 49, skin.NextMilestone(49))
    eq(bar.value, .49)
    assert(bar.tip:IsShown() and bar.nextMark:IsShown())
    eq(bar.nextMark.point[4], 100)
    skin.SetMeterProgress(bar, 100, skin.NextMilestone(100))
    assert(not bar.tip:IsShown() and not bar.nextMark:IsShown())
    skin.SetMeterProgress(bar, nil, skin.NextMilestone(nil))
    eq(bar.value, 0)
    assert(not bar.tip:IsShown() and not bar.nextMark:IsShown())
end)

test("collection icons, both lines of text and status stay separate on every compact row", function()
    local lists = {KH.UI.bookRows}
    for _, list in pairs(KH.UI.collections) do lists[#lists+1] = list.rows end
    eq(#lists, 11)
    for _, rows in ipairs(lists) do
        eq(#rows, rows == KH.UI.bookRows and 13 or 12)
        for _, row in ipairs(rows) do
            local item, status = bounds(row.itemIcon, row), bounds(row.icon, row)
            assert(item.y >= 0 and item.y + item.h <= row.height)
            assert(status.x + status.w <= row.width - 16)
            for _, line in ipairs({row.name, row.status}) do
                local label = bounds(line, row)
                assert(item.x + item.w < label.x and label.x + label.w < status.x)
                assert(label.y >= 0 and label.y + label.h <= row.height)
            end
        end
    end
end)

test("reused recipe rows show the product, clear stale art and never scan a tooltip", function()
    local ui, list = KH.UI, KH.UI.collections.recipes
    local items, tooltips, view, provider, page = C_Item, C_TooltipInfo, KH.settings.view, list.provider, list.page
    local oldLocale = KH.Locale.Current()
    C_Item = {GetItemIconByID = function(id) if id == 4592 then return 14592 end end}
    C_TooltipInfo = {GetItemByID = function() error("tooltip scan in collection list") end}
    local entry = {id=7753, recipe={output=4592}, name="Longjaw Mud Snapper", status="missing"}
    list.provider = {List = function() return {entry}, {ready=true, owned=0, target=1} end}
    KH.settings.view, list.page = "recipes", 1
    local row = list.rows[1]
    for _, locale in ipairs({"plPL", "enUS"}) do
        KH.Locale.Set(locale)
        entry.recipe.output = 4592
        ui.RenderCollections()
        eq(row.itemIcon.texture, 14592)
        local status, count = row.icon.uv[1], #widgets
        entry.recipe.output = 733
        ui.RenderCollections()
        eq(row.itemIcon.texture, KH.Skin.CollectionIcon("recipes"))
        eq(row.icon.uv[1], status)
        eq(#widgets, count)
    end
    C_Item = {GetItemInfoInstant = function(id) return id, nil, nil, nil, id+1 end}
    eq(KH.Skin.CollectionIcon("books", {book={item=42}}), 43)
    eq(KH.Skin.CollectionIcon("toys", {item=87}), 88)
    eq(KH.Skin.CollectionIcon("mounts", {item=87, icon=99}), 99)
    C_Item, C_TooltipInfo, KH.settings.view, list.provider, list.page = items, tooltips, view, provider, page
    KH.Locale.Set(oldLocale)
end)

test("zone selector and picker have one matching strip without a second square edge", function()
    local ui = KH.UI
    local picker = ui.picker
    local controls = {ui.zone, picker.follow}
    eq(#picker.rows, 10)
    for _, row in ipairs(picker.rows) do
        controls[#controls+1] = row
        local icon, caption, percent = bounds(row.icon, row), bounds(row.caption, row), bounds(row.percent, row)
        assert(icon.x + icon.w < caption.x and caption.x + caption.w < percent.x)
        assert(percent.x + percent.w <= row.width - 10)
    end
    for _, control in ipairs(controls) do
        local count, background, hover = 0
        for _, w in ipairs(widgets) do
            if w.parent == control and w.kind == "Texture" then
                if w.layer == "BACKGROUND" then count, background = count + 1, w end
                if w.layer == "HIGHLIGHT" then hover = w end
            end
        end
        eq(count, 1)
        assert(background.texture:find("Category-Background", 1, true))
        eq(hover.texture, background.texture)
        for i = 1, 4 do eq(hover.uv[i], background.uv[i]) end
    end
    local title, arrow = bounds(ui.zone.caption, ui.zone), bounds(ui.zone.arrow, ui.zone)
    assert(title.x + title.w < arrow.x and arrow.x + arrow.w < ui.zone.width)
    assert(bounds(picker.rows[10], picker).y + picker.rows[10].height < bounds(picker.prev, picker).y)
end)

test("picker refreshes percentages and hides stale results while filtering and paging", function()
    local ui, f = KH.UI, KH.UI.picker
    local savedList, savedSummary, savedPage, savedQuery = f.list, ui.overallSummary, f.page, f.query
    local savedSearch, savedLocale = f.search:GetText(), KH.Locale.Current()
    local function search(text)
        f.search:SetText(text)
        f.search.scripts.OnTextChanged(f.search, true)
    end
    f.list = {}
    local zones = {}
    for i = 1, 11 do
        f.list[i] = {id=2000+i, name="Zone "..i}
        zones[i] = {zoneID=2000+i, category="world", percent=i*9}
    end
    zones[1].percent, zones[2].percent, zones[11].unknown = 100, 0, 1
    ui.overallSummary = {zones=zones}
    for _, locale in ipairs({"plPL", "enUS"}) do
        KH.Locale.Set(locale)
        search("")
        assert(f.searchHint:IsShown() and not f.empty:IsShown())
        eq(f.rows[1].percent.text, "100%"); eq(f.rows[2].percent.text, "0%")
        f.next.scripts.OnClick()
        eq(f.rows[1].zoneID, 2011); eq(f.rows[1].percent.text, "")
        assert(not f.rows[2]:IsShown())
        search("ZONE 5")
        eq(f.page, 1); eq(f.rows[1].percent.text, "45%")
        search("2003")
        eq(f.rows[1].zoneID, 2003)
        search("not-a-zone")
        assert(not f.searchHint:IsShown() and f.empty:IsShown() and not f.rows[1]:IsShown())
    end
    f.list, ui.overallSummary, f.page, f.query = savedList, savedSummary, savedPage, savedQuery
    f.search:SetText(savedSearch)
    KH.Locale.Set(savedLocale)
    ui.RenderZones()
end)

test("an already visible header replaces its login fallback when the player enters the world", function()
    local oldPortrait, oldExists, oldClass = SetPortraitTexture, UnitExists, UnitClass
    local ready, updates = false, 0
    UnitExists = function(unit) eq(unit, "player"); return ready end
    UnitClass = function() return "Paladin", "PALADIN" end
    SetPortraitTexture = function(texture, unit)
        eq(unit, "player"); updates = updates + 1; texture:SetTexture("player"..updates)
    end
    local frame = CreateFrame("Frame", nil, UIParent)
    local face = KH.Skin.PlayerPortrait(frame, 0, 0, 42)
    assert(face:GetTexture():find("PALADIN", 1, true))
    assert(frame.events.PLAYER_ENTERING_WORLD)
    eq(frame.unitFilters.UNIT_PORTRAIT_UPDATE, "player")
    ready = true
    frame.scripts.OnEvent(frame, "PLAYER_ENTERING_WORLD")
    eq(face:GetTexture(), "player1")
    frame.scripts.OnEvent(frame, "UNIT_PORTRAIT_UPDATE", "target")
    eq(updates, 1)
    frame.scripts.OnEvent(frame, "UNIT_PORTRAIT_UPDATE", "player")
    eq(face:GetTexture(), "player2")
    frame.scripts.OnShow(frame)
    eq(face:GetTexture(), "player3")
    SetPortraitTexture, UnitExists, UnitClass = oldPortrait, oldExists, oldClass
end)

do
    local function trip(run, setup)
        local level, side, areaName = UnitLevel, UnitFactionGroup, C_Map.GetAreaInfo
        local prefs, settings = KronikaAzerothPreferences, KronikaHordySettings
        local done, log, ready = completedIDs, activeIDs, readyIDs
        local doable, npc, canRace, canClass = qdb.IsDoableVerbose, qdb.QueryNPCSingle,
            modules.QuestiePlayer.HasRequiredRace, modules.QuestiePlayer.HasRequiredClass
        local oldZone, oldMap = zoneMap[16], zoneDB.GetUiMapIdByAreaId
        local original, player = {}, {side="Horde"}
        local fixtures = {
            [2721]={name="Kirith"}, [2743]={name="The Cover of Darkness",preQuestSingle={2721}},
            [2744]={name="The Demon Hunter",zoneOrSort=4,startedBy={{7572}},finishedBy={{7783}},preQuestSingle={2743}},
            [3568]={name="Seeping Corruption",zoneOrSort=1497,requiredRaces="Horde",startedBy={{8390}},finishedBy={{8390}}},
            [3517]={name="Stealing Knowledge",zoneOrSort=16},
            [3504]={name="Betrayed",zoneOrSort=16},
            [580]={name="Whiskey Slim's Lost Grog",zoneOrSort=33},
            [2932]={name="Grim Message",zoneOrSort=47,requiredRaces="Horde"},
            [1449]={name="To The Hinterlands",requiredRaces="Alliance",preQuestSingle={1448}},
            [1448]={name="In Search of The Temple",requiredRaces="Alliance"},
            [3661]={name="Favored of Elune?",requiredRaces="Alliance"},
            [81924]={name="Wisdom of the Guardians",requiredClasses=1024},
        }
        for _,id in ipairs({91734,91735,91737}) do
            fixtures[id]={name="Remote Contact",zoneOrSort=16,requiredRaces="Horde"}
        end
        for id,row in pairs(fixtures) do original[id]=data[id];data[id]=row end
        completedIDs,activeIDs,readyIDs={1},{[2]=true},{}
        UnitLevel=function()return 58 end
        UnitFactionGroup=function()return player.side end
        modules.QuestiePlayer.HasRequiredRace=function(mask)
            if type(mask)=="string" then return mask==player.side end
            return canRace(mask)
        end
        modules.QuestiePlayer.HasRequiredClass=function(mask)return mask~=1024 end
        C_Map.GetAreaInfo=function(id)
            return ({[16]="Azshara",[47]="The Hinterlands",[1497]="Undercity"})[id] or areaName(id)
        end
        zoneMap[16]={[3517]=true,[91734]=true,[91735]=true,[91737]=true}
        zoneDB.GetUiMapIdByAreaId=function(self,id)if id==16 then return 1447 end return oldMap(self,id) end
        qdb.IsDoableVerbose=function(id,returnText,...)
            local row=fixtures[id]
            if not row then return doable(id,returnText,...) end
            -- Questie Forever skips Decide() if the caller omits returnText.
            if not returnText then return "",false,reasons.AVAILABLE end
            if row.state then return "",false,row.state end
            if row.preQuestSingle and not C_QuestLog.IsQuestFlaggedCompleted(row.preQuestSingle[1]) then
                return "",false,reasons.NO_PREQUESTSINGLE
            end
            return "",true,reasons.AVAILABLE
        end
        local people={
            [7572]={"Fallen Hero of the Horde",8,34.3,66.1},[7783]={"Loramus Thalipedes",16,60.8,66.4},
            [8390]={"Chemist Cuely",1497,48.7,71.4},
        }
        qdb.QueryNPCSingle=function(id,key)
            local p=people[id]
            if p and key=="name" then return p[1] end
            if p and key=="spawns" then return {[p[2]]={{p[3],p[4]}}} end
        end
        local cleanup = setup and setup()
        local addon,send=freshSession({})
        send("PLAYER_LOGIN");drain()
        if not setup then
            addon.Adapter.WithTravelIndex(function(index) assert(index[16] and index[47]) end)
            drain()
        end
        run(addon,send,player,fixtures)
        drain()
        if cleanup then cleanup() end
        for id in pairs(fixtures) do data[id]=original[id] end
        zoneMap[16],zoneDB.GetUiMapIdByAreaId=oldZone,oldMap
        qdb.IsDoableVerbose,qdb.QueryNPCSingle=doable,npc
        modules.QuestiePlayer.HasRequiredRace,modules.QuestiePlayer.HasRequiredClass=canRace,canClass
        completedIDs,activeIDs,readyIDs=done,log,ready
        UnitLevel,UnitFactionGroup,C_Map.GetAreaInfo=level,side,areaName
        KronikaAzerothPreferences,KronikaHordySettings=prefs,settings
    end

    test("Before you go checks both factions, class, ambiguous links and unknown eligibility without changing zone totals",function()
        trip(function(a,send,player,quests)
            local plan=a.QuestProgress.Preparation
            eq(plan(17).count,0);eq(plan(978),nil)
            local h=plan(47)
            eq(h.count,2);eq(h.available[1].quest.id,580);eq(h.available[2].quest.id,2932)
            eq(a.Adapter.Scan(16).total,1)
            local az=plan(16)
            eq(#az.available,1);eq(az.available[1].quest.id,3568);eq(#az.optional,3)
            activeIDs[91735]=true
            eq(#plan(16).optional,0);eq(plan(16).log[1].quest.id,91735)
            activeIDs[3517]=true
            eq(plan(16).log[1].quest.id,91735)
            activeIDs[91735]=nil
            eq(#plan(16).optional,0)
            activeIDs[3517]=nil;completedIDs={1,91735}
            eq(#plan(16).optional,0);eq(#plan(16).log,0)
            completedIDs={1,3517}
            eq(#plan(16).optional,0);eq(a.Adapter.Scan(16).total,1)
            player.side="Alliance"
            local alliance=plan(47)
            eq(alliance.count,3);eq(alliance.blocked[1].steps[1].id,1448)
            eq(#plan(16).available,0)
            completedIDs={1,1448}
            eq(#plan(47).available,3)
            quests[580].state=999
            eq(plan(47).unknown[1].quest.id,580)
            quests[2744].preQuestSingle={2743,2721}
            eq(#plan(16).blocked[1].steps,0)
            quests[2744].preQuestSingle={2743};quests[2743].preQuestSingle={2744}
            eq(#plan(16).blocked[1].steps,1)
        end)
    end)

    test("Quest cards and Before you go follow Jediga's actual delivery before sending players for Andron's payment",function()
        local function setup()
            local oldNPC,doable,original=qdb.QueryNPCSingle,qdb.IsDoableVerbose,{}
            local nodes={
                [8587]={"Jediga",16,22.6,51.4},
                [6522]={"Andron Gant",1497,54.8,76.3},
            }
            qdb.QueryNPCSingle=function(id,key)
                local n=nodes[id]
                if not n then return oldNPC(id,key) end
                if key=="name" then return n[1] end
                if key=="spawns" then return {[n[2]]={{n[3],n[4]}}} end
            end
            data[3517].startedBy,data[3517].finishedBy={{8587}},{{8587}}
            local required={[3542]=3517,[3564]=3542}
            for id,pre in pairs(required) do
                original[id]=data[id]
                zoneMap[16][id]=true
                data[id]={name=id==3542 and "Delivery to Andron Gant" or "Andron's Payment to Jediga",
                    zoneOrSort=16,preQuestSingle={pre},startedBy={{id==3542 and 8587 or 6522}},
                    finishedBy={{id==3542 and 6522 or 8587}}}
            end
            qdb.IsDoableVerbose=function(id,returnText,...)
                if required[id] and returnText and not C_QuestLog.IsQuestFlaggedCompleted(required[id]) then
                    return "Questie client language",true,reasons.NO_PREQUESTSINGLE
                end
                return doable(id,returnText,...)
            end
            return function()
                for id in pairs(required) do data[id]=original[id] end
                qdb.QueryNPCSingle,qdb.IsDoableVerbose=oldNPC,doable
            end
        end
        trip(function(a)
            local ui,adapter,L=a.UI,a.Adapter,a.Locale.Text
            adapter.WithTravelIndex(function(index)assert(index[16])end);drain()
            local function paymentRow()
                local plan=a.QuestProgress.Preparation(16)
                for _,group in ipairs({"available","blocked","log","unknown","optional"}) do
                    for _,row in ipairs(plan[group]) do
                        if row.quest.id==3564 then return group,row end
                    end
                end
            end
            for _,code in ipairs({"enUS","plPL"}) do
                a.Locale.Set(code)
                completedIDs,activeIDs,readyIDs={1},{[3517]=true},{}
                local host
                if code=="plPL" then ui.OpenChronicle();host=ui.chronicle end
                local payment=adapter.CardQuest(3564)
                eq(payment.status,"blocked");eq(paymentRow(),nil)
                ui.QuestDetails(payment,nil,nil,host)
                local card=host and host.page or ui.questCard
                local function has(text)return card.copyText:find(text,1,true)~=nil end
                local function refresh()card.refreshQuestStep(adapter.Snapshot())end
                assert(has(L("next.jediga_tablets")) and has("Remote Contact") and has(L("chain.after_unlock")))
                assert(not has("Questie client language") and not has(L("quest.start")))
                assert(has("1. Stealing Knowledge") and has("2. Delivery to Andron Gant"))
                for _,button in ipairs(card.actions) do
                    assert(not button:IsShown() or not button.mapIcon:IsShown())
                end
                card.actions[1].action();eq(card.quest.id,3517);assert(has(L("quest.jediga_tablets")))
                card.previous();eq(card.quest.id,3564)
                readyIDs[3517]=true;refresh()
                assert(has(L("next.turn_in_previous","Stealing Knowledge",adapter.QuestFinish(adapter.CardQuest(3517))[1])))
                activeIDs[3517],readyIDs[3517],completedIDs=nil,nil,{1,3517};refresh()
                assert(has("1. Delivery to Andron Gant") and has("Jediga — Azshara"))
                eq(paymentRow(),nil)
                activeIDs[3542]=true;refresh()
                assert(has("Andron Gant — Undercity 54.8, 76.3"))
                readyIDs[3542]=true;refresh()
                local group,row=paymentRow()
                eq(group,"blocked");eq(row.steps[1].id,3542)
                assert(has(L("next.turn_in_previous","Delivery to Andron Gant",adapter.QuestFinish(row.steps[1])[1])))
                card.actions[1].action();eq(card.quest.id,3542)
                assert(has(L("quest.jediga_delivery","Andron's Payment to Jediga")))
                card.previous()
                activeIDs[3542],readyIDs[3542],completedIDs=nil,nil,{1,3517,3542};refresh()
                eq(paymentRow(),"available");eq(card.quest.status,"available")
                assert(has(L("quest.start")) and has("Andron Gant — Undercity") and not has(L("chain.unlock_order")))
                assert(not has(L("quest.jediga_contact","Delivery to Andron Gant")))
                activeIDs[3564],readyIDs[3564]=true,true;refresh()
                eq(paymentRow(),"log");eq(card.quest.status,"ready")
                assert(has(L("next.turn_in",adapter.QuestFinish(card.quest)[1])) and not has("Remote Contact"))
                activeIDs[3564],readyIDs[3564],completedIDs=nil,nil,{1,3517,3542,3564};refresh()
                eq(card.quest.status,"done");eq(paymentRow(),nil)
                card:Hide()
            end
        end,setup)
    end)

    test("Quest cards never pick an arbitrary prerequisite from alternatives, groups or cycles",function()
        trip(function(a,send,player,quests)
            local function check()
                local q=a.Adapter.CardQuest(2744)
                eq(q.status,"blocked")
                local hint,path=a.NextStep.Quest(q,a.Adapter.Details(q))
                eq(hint,nil);eq(path,nil)
            end
            quests[2744].preQuestSingle={2743,2721};check()
            quests[2744].preQuestSingle={2743};quests[2744].preQuestGroup={2721};check()
            quests[2744].preQuestGroup=nil;quests[2743].preQuestSingle={2744};check()
        end)
    end)

    test("Before you go follows Kirith to The Demon Hunter, preserves the pinned zone and refreshes the standalone card",function()
        trip(function(a,send)
            local ui,L=a.UI,a.Locale.Text
            a.Locale.Set("enUS")
            activeIDs[2721],activeIDs[3517]=true,true
            a.settings.zoneID=14
            ui.frame:Hide()
            SlashCmdList.FOREVERCOMPLETIONIST("prep azshara")
            local card=ui.questCard
            local function has(text)return card.copyText:find(text,1,true)~=nil end
            assert(has("Chemist Cuely") and has("Undercity") and has(L("prep.vials")))
            assert(has("Swamp of Sorrows 34.3, 66.1") and has("Loramus Thalipedes") and has("Azshara 60.8, 66.4"))
            assert(has("Kirith") and has("The Cover of Darkness") and not has("Remote Contact"))
            assert(has(L("prep.scope","Azshara",2)) and not has("Betrayed"))
            card.actions[2].action();eq(card.quest.id,2721)
            card.previous()
            local refresh=card.refreshQuestStep
            send("QUEST_LOG_UPDATE");drain();eq(card.refreshQuestStep,refresh)
            activeIDs[2721]=nil;completedIDs={1,2721}
            send("QUEST_LOG_UPDATE");drain()
            assert(not has("Kirith") and has("The Cover of Darkness"))
            card.actions[2].action();eq(card.quest.id,2743);card.previous()
            completedIDs={1,2721,2743}
            send("QUEST_LOG_UPDATE");drain()
            assert(not has(L("prep.blocked")) and has("The Demon Hunter"))
            card.actions[2].action();eq(card.quest.id,2744);card.previous()
            activeIDs[2744]=true;readyIDs[2744]=true
            send("QUEST_LOG_UPDATE");drain()
            assert(has(L("prep.log")) and has(L("status.ready")) and not has("Fallen Hero"))
            activeIDs[2744],readyIDs[2744]=nil,nil
            completedIDs={1,2721,2743,2744,3568}
            send("QUEST_LOG_UPDATE");drain()
            assert(has(L("prep.empty")) and not has("The Demon Hunter"))
            card.navigation[2].action()
            card.cardSearch.change("Hinterlands")
            card.actions[1].action();assert(has("Whiskey Slim's Lost Grog"))
            eq(a.settings.zoneID,14)
        end)
    end)

    test("Before you go opens from the picker, zone checklist and Chronicle and returns to the right host",function()
        trip(function(a,send,player,quests)
            local ui,L=a.UI,a.Locale.Text
            a.Locale.Set("plPL")
            ui.OpenZones();ui.picker.prep.scripts.OnClick()
            local card=ui.questCard
            eq(card.TitleText.text,L("prep.title"));assert(not ui.picker:IsShown())
            card.previous();assert(ui.picker:IsShown() and not card:IsShown())
            ui.picker:Hide()
            quests[580].name="Repeated title"
            quests[580].preQuestSingle={2932}
            quests[2932].name="Repeated title"
            SlashCmdList.FOREVERCOMPLETIONIST("wyprawa hinterlands")
            assert(card.copyText:find(L("prep.port"),1,true) and card.copyText:find("Repeated title #2932",1,true))
            ui.OpenZoneChecklist(a.Adapter.Scan(16))
            for _,b in ipairs(card.actions) do if b:IsShown() and b.caption.text==L("prep.title") then b.action();break end end
            eq(card.TitleText.text,L("prep.title"));card.previous();eq(card.TitleText.text,"Azshara")
            ui.OpenChronicle()
            local host=ui.chronicle
            ui.OpenChronicleZone(host,16)
            local page=host.page
            page.navigation[4].action();eq(page.TitleText.text,L("prep.title"))
            page.actions[1].action();eq(page.quest.id,3568)
            host.pageBack.action();eq(page.TitleText.text,L("prep.title"))
            host.pageBack.action();eq(page.TitleText.text,"Azshara")
            assert(not card:IsShown())
        end)
    end)

    local function routeFixtures()
        local oldMap, oldObject, oldItem = zoneMap[33], qdb.QueryObjectSingle, qdb.QueryItemSingle
        local oldParent, oldFriendly, oldNPC = zoneDB.GetParentZoneId, qdb.IsFriendlyToPlayer, qdb.QueryNPCSingle
        zoneMap[33]={}
        zoneDB.GetParentZoneId=function(_,id) if id==363 then return 14 end end
        local function row(id,fields)
            fields.name="Travel test "..id
            fields.zoneOrSort=33 -- All filed elsewhere, including the round trips.
            fields.startedBy=fields.startedBy or {{7572}}
            fields.finishedBy=fields.finishedBy or {{7572}}
            data[id]=fields
            zoneMap[33][id]=true
        end
        qdb.QueryObjectSingle=function(id,key)
            if key=="name" then return "Cache "..id end
            if key=="spawns" then return {[id]={{41,52}}} end
        end
        qdb.QueryItemSingle=function(id,key)
            if key=="name" then return "Loot "..id end
            if key=="vendors" and id==103 then return {7572} end
            if key=="objectDrops" then return id==102 and {14,17} or {14} end
        end
        qdb.QueryNPCSingle=function(id,key)
            if id==999 and key=="friendlyToFaction" then return "A" end
            if id==999 and key=="spawns" then return {[14]={{10,20}}} end
            return oldNPC(id,key)
        end
        qdb.IsFriendlyToPlayer=function(f)return f~="A" end
        row(65001,{finishedBy={nil,{363}},objectives={nil,{{14}}}})
        row(65002,{objectives={nil,{{14}}}})
        row(65003,{triggerEnd={"Signal here",{[14]={{4,5}}}}})
        row(65004,{objectives={nil,nil,{{101}}}})
        row(65005,{extraObjectives={{nil,1,"Inspect",0,{{"object",14}}}}})
        row(65006,{startedBy={{999,7572}},finishedBy={nil,{14}}})
        row(65007,{startedBy={nil,nil,{101}},finishedBy={{8390}}})
        row(65008,{startedBy={nil,{363}},finishedBy={nil,{14}}})
        row(65009,{objectives={nil,nil,{{102},{103},{104}}},sourceItemId=104})
        row(65010,{objectivesText={"Go to Durotar."}})
        row(65011,{startedBy={},finishedBy={nil,{14}}})
        row(65012,{startedBy={{7572},{14}},finishedBy={nil,{14}}})
        row(65013,{triggerEnd={"Bad pin",{[14]={{0,0}}}}})
        row(65014,{extraObjectives={{{[14]={{12,41}}},1,"Follow the trail"}}})
        for id=65015,65054 do row(id,{finishedBy={nil,{17}}}) end
        return function()
            for id in pairs(zoneMap[33]) do data[id]=nil end
            zoneMap[33],qdb.QueryObjectSingle,qdb.QueryItemSingle=oldMap,oldObject,oldItem
            zoneDB.GetParentZoneId,qdb.IsFriendlyToPlayer,qdb.QueryNPCSingle=oldParent,oldFriendly,oldNPC
        end
    end

    test("Before you go indexes real endpoints, targets, triggered objectives and zone-specific drops across world zones",function()
        trip(function(a)
            local progress,adapter=a.QuestProgress,a.Adapter
            assert(progress.HasDestination(14) and progress.HasDestination(17) and progress.HasDestination(16591))
            assert(not progress.HasDestination(978) and not progress.HasDestination(-82))
            local callbacks=0
            for i=1,2 do adapter.WithTravelIndex(function(idx)
                callbacks=callbacks+1
                assert(idx[14] and idx[17] and idx[1497])
            end) end
            eq(callbacks,0);drain();eq(callbacks,2)
            local r=adapter.TravelRoutes(14)
            eq(r[65001].kind,"finish");eq(r[65002].kind,2);eq(r[65003].target,"Signal here")
            eq(r[65004].kind,3);eq(r[65005].target,14);eq(r[65006].start.id,7572)
            eq(adapter.TravelRoutes(1497)[65007].start.area,14)
            for id=65008,65013 do eq(r[id],nil) end
            eq(r[65014].target,"Follow the trail")
            eq(progress.Preparation(14).count,7)
            eq(progress.Preparation(17).count,40)
            activeIDs[65003]=true;completedIDs={1,65002}
            local plan=progress.Preparation(14)
            eq(plan.count,6);eq(plan.log[1].quest.id,65003)
            eq(adapter.TravelRoutes(14),r)
        end,routeFixtures)
    end)

    test("Before you go checks the holiday calendar for the Barrens and keeps accepted quests and permanent Special quests",function()
        local events = {}
        local function setup()
            local oldMap,oldEvent,oldNPC=zoneMap[33],modules.QuestieEvent,qdb.QueryNPCSingle
            zoneMap[33],modules.QuestieEvent={},events
            local original={}
            local function route(id,name,sort,npc)
                original[id]=data[id]
                data[id]={name=name,zoneOrSort=sort,startedBy={{npc}},finishedBy={{npc}},
                    triggerEnd={"Visit Ratchet",{[17]={{63,38}}}}}
                zoneMap[33][id]=true
            end
            route(910,"Down at the Docks",-284,14444)
            route(911,"Gateway to the Frontier",-284,14444)
            route(3444,"The Stone Circle",440,7771)
            route(7926,"The Darkmoon Faire",1637,14843)
            route(9388,"Flickering Flames in Kalimdor",-369,16817)
            route(65055,"Permanent Special",-284,7572)
            route(65056,"Holiday filed by zone",33,7572)
            qdb.QueryNPCSingle=function(id,key)
                if key=="name" and id==14444 then return "Orcish Orphan" end
                if key=="spawns" then return {[id==7771 and 440 or 1637]={{70.9,25.6}}} end
                return oldNPC(id,key)
            end
            return function()
                for id in pairs(zoneMap[33]) do data[id]=original[id] end
                zoneMap[33],modules.QuestieEvent,qdb.QueryNPCSingle=oldMap,oldEvent,oldNPC
            end
        end
        trip(function(a)
            local adapter,plan=a.Adapter,a.QuestProgress.Preparation
            adapter.WithTravelIndex(function(index)assert(index[17][910] and index[17][9388])end)
            drain()
            -- The calendar has yet to initialize and Questie reports everything available.
            eq(adapter.CardQuest(910).status,"available")
            eq(plan(17).count,3)
            events.IsEventQuest=function(id)return id==65056 end
            events.IsEventActiveForQuest=function()error("calendar unavailable")end
            local off=plan(17)
            eq(off.count,2);eq(off.available[1].quest.id,3444);eq(off.available[2].quest.id,65055)
            local live={}
            events.IsEventActiveForQuest=function(id)return live[id]==true end
            eq(plan(17).signature,off.signature)
            live[910],live[911]=true,true
            local week=plan(17)
            eq(week.count,4);assert(week.signature~=off.signature)
            local row=week.available[1]
            eq(row.quest.id,910)
            local start,finish=adapter.TravelDirections(row.quest,17,row.route)
            assert(start:find("Orcish Orphan Whistle",1,true) and not start:find("70.9",1,true))
            eq(finish,"NPC · "..start)
            local details=adapter.Details(row.quest)
            eq(#details.waypoints.start,0);eq(#details.waypoints.finish,0)
            live={[7926]=true}
            eq(plan(17).available[2].quest.id,7926)
            live={[9388]=true}
            activeIDs[910],readyIDs[910]=true,true
            local summer=plan(17)
            eq(summer.count,4);eq(summer.log[1].quest.id,910);eq(summer.log[1].quest.status,"ready")
            eq(summer.available[2].quest.id,9388)
            eq(adapter.CardQuest(911).status,"available")
        end,setup)
    end)

    test("Before you go searches and pages any destination without a stale loading callback replacing another card",function()
        trip(function(a)
            a.Locale.Set("enUS")
            local slash=SlashCmdList.FOREVERCOMPLETIONIST
            slash("prep Durotar")
            local card=a.UI.questCard
            assert(card.copyText:find(a.Locale.Text("prep.loading"),1,true))
            slash("prep");drain()
            assert(card.cardSearch:IsShown() and card.pageAfter:IsShown())
            card.cardSearch.change("not a zone")
            assert(card.copyText:find(a.Locale.Text("search.no_matches"),1,true))
            card.cardSearch.change("barrens")
            card.actions[1].action()
            eq(card.pageNumber.text,"1 / 5")
            card.paging(1);eq(card.pageNumber.text,"2 / 5")
            card.actions[1].action();eq(card.quest.id,65023)
            card.previous();eq(card.pageNumber.text,"2 / 5")
            card.previous();eq(card.cardSearch:GetText(),"barrens")
            slash("prep 14");assert(card.copyText:find("Loot 101",1,true))
            assert(card.copyText:find("Follow the trail",1,true))
            slash("prep The Barrens");eq(card.pageNumber.text,"1 / 5")
            slash("wyprawa durotar");assert(card.copyText:find("Durotar",1,true))
            slash("prep nonsense");eq(card.cardSearch:GetText(),"nonsense")
        end,routeFixtures)
    end)
end

test("skipped Remote Contact cards link to Stealing Knowledge instead of sending the player back to Jes'rimon", function()
    local oldFaction = UnitFactionGroup
    UnitFactionGroup = function() return "Horde" end
    local oldLevel, prefs, settings = UnitLevel, KronikaAzerothPreferences, KronikaHordySettings
    UnitLevel = function() return 58 end
    local addon, send = freshSession({})
    send("PLAYER_LOGIN"); drain()
    local ui, adapter, L = addon.UI, addon.Adapter, addon.Locale.Text
    data[91735] = {name="Remote Contact", zoneOrSort=16, startedBy={{8659}}, finishedBy={{8587}}}
    data[3517] = {name="Stealing Knowledge", zoneOrSort=16}
    activeIDs[3517] = true
    for _, code in ipairs({"plPL", "enUS"}) do
        addon.Locale.Set(code)
        local host
        if code == "enUS" then ui.OpenChronicle(); host = ui.chronicle end
        ui.QuestDetails(adapter.CardQuest(91735), nil, nil, host)
        local card = host and host.page or ui.questCard
        local function has(text) return card.copyText:find(text, 1, true) ~= nil end
        assert(has(L("quest.skipped")) and has(L("quest.remote_contact_skipped")))
        assert(not has(L("quest.start")) and not has(L("quest.finish")))
        card.actions[1].action()
        assert(has("Stealing Knowledge") and has(L("status.active")))
        card:Hide()
    end
    activeIDs[3517], data[3517], data[91735] = nil, nil, nil
    UnitFactionGroup = oldFaction
    UnitLevel, KronikaAzerothPreferences, KronikaHordySettings = oldLevel, prefs, settings
end)

test("Grim Message separates skull drops, assembly, either village and the turn-in in both quest views", function()
    local oldFaction = UnitFactionGroup
    UnitFactionGroup = function() return "Horde" end
    local oldLevel, prefs, settings = UnitLevel, KronikaAzerothPreferences, KronikaHordySettings
    UnitLevel = function() return 57 end
    local addon, send = freshSession({})
    send("PLAYER_LOGIN"); drain()
    local ui, adapter, L = addon.UI, addon.Adapter, addon.Locale.Text
    local oldItems, oldNPC, oldItem, oldMap = C_Item, qdb.QueryNPCSingle, qdb.QueryItemSingle, adapter.UiMap
    local bags, points = {}, {}
    C_Item = setmetatable({GetItemCount = function(id, bank)
        if bank and (id == 9319 or id == 9320) then return 99 end
        return bags[id] or 0
    end}, {__index = oldItems or {}})
    activeIDs[2932] = true
    data[2932] = {name="Grim Message", zoneOrSort=47, questLevel=42, sourceItemId=15002,
        startedBy={{2497}}, finishedBy={{2497}}, requiredSourceItems={9319,9320},
        triggerEnd={"Place the grim message.", {[47]={{23.41,58.06}}}}}
    adapter.UiMap = function(area) if area == 47 then return 1425 end return oldMap(area) end
    qdb.QueryItemSingle = function(id, key)
        if key == "name" then return id == 9320 and "Witherbark Skull" or "Nimboya's Laden Pike" end
        if id == 9320 and key == "npcDrops" then return {2649} end
    end
    qdb.QueryNPCSingle = function(id, key)
        if key == "name" then return id == 2497 and "Nimboya" or "Witherbark Scalper" end
        if key == "spawns" then
            if id == 2497 then return {[33]={{32.16,27.72}}} end
            return {[47]={{22.43,57.72},{21.75,57.54}}}
        end
    end
    addon.Compendium.OpenMap = function(value) points = value; return true end
    for _, code in ipairs({"plPL","enUS"}) do
        addon.Locale.Set(code)
        local host
        if code == "enUS" then ui.OpenChronicle(); host = ui.chronicle end
        readyIDs[2932], bags[9320], bags[9319] = nil, 19, 0
        local q = adapter.CardQuest(2932)
        ui.QuestDetails(q, nil, nil, host)
        local card = host and host.page or ui.questCard
        local function has(text) return card.copyText:find(text, 1, true) ~= nil end
        local function village(index, name, x, y)
            card.actions[index].action()
            eq(#points,1); eq(points[1].map,1425); eq(points[1].x,x); eq(points[1].y,y)
            assert(points[1].title:find(name,1,true))
        end
        assert(has("19/20") and has("Witherbark Scalper") and has("Nimboya's Laden Pike"))
        card.actions[1].action(); eq(#points,2); eq(points[1].x,22.43)
        village(2,"Hiri'watha",31,57); village(3,"Zun'watha",23.41,58.06)
        local original = card.refreshQuestStep
        send("BAG_UPDATE_DELAYED"); eq(card.refreshQuestStep,original)
        bags[9320] = 20
        send("BAG_UPDATE_DELAYED")
        assert(has(L("quest.grim_assemble")) and not has("Witherbark Scalper"))
        bags[9320], bags[9319] = 0, 1
        send("BAG_UPDATE_DELAYED")
        assert(has(L("quest.grim_place")) and not has("0/20"))
        village(1,"Hiri'watha",31,57); village(2,"Zun'watha",23.41,58.06)
        bags[9319], readyIDs[2932] = 0, true
        send("QUEST_LOG_UPDATE"); drain()
        eq(card.quest.status,"ready"); assert(not has("Hiri'watha") and not has("0/20"))
        card.actions[1].action(); eq(#points,1); eq(points[1].map,1434); eq(points[1].x,32.16)
        card:Hide()
    end
    -- If bag counts aren't available, keep both choices and never invent a count.
    readyIDs[2932] = nil
    C_Item.GetItemCount = function() error("unavailable") end
    local q = adapter.CardQuest(2932)
    ui.QuestDetails(q)
    assert(ui.questCard.copyText:find("Nimboya's Pike",1,true))
    assert(not ui.questCard.copyText:find("0/20",1,true))
    eq(#adapter.Details(q).waypoints.placements,2)
    ui.questCard:Hide()
    q.status = "done"
    eq(adapter.Details(q).waypoints.placements,nil)
    eq(#adapter.Details(q).waypoints.objectives,0)
    readyIDs[2932], activeIDs[2932], data[2932] = nil, nil, nil
    C_Item, qdb.QueryNPCSingle, qdb.QueryItemSingle, adapter.UiMap = oldItems, oldNPC, oldItem, oldMap
    UnitFactionGroup = oldFaction
    UnitLevel, KronikaAzerothPreferences, KronikaHordySettings = oldLevel, prefs, settings
end)

test("Corrupted Sabers uses the carrier at the moonwell and returns to Winna only for the turn-in", function()
    local addon, send = freshSession({})
    send("PLAYER_LOGIN"); drain()
    local oldNPC, oldMap, oldObjectives = qdb.QueryNPCSingle, addon.Adapter.UiMap, C_QuestLog.GetQuestObjectives
    addon.Adapter.UiMap = function(area) if area == 361 then return 1448 end return oldMap(area) end
    data[4506] = {name="Corrupted Sabers", zoneOrSort=361, startedBy={{999}}, finishedBy={{999}},
        triggerEnd={"Return the corrupted cat to Winna Hazzard", {[361]={{34.3,52.3}}}}}
    qdb.QueryNPCSingle = function(_,field)
        if field=="name" then return "Winna Hazzard" elseif field=="spawns" then return {[361]={{34.2,52.3}}} end
    end
    C_QuestLog.GetQuestObjectives = function() return {{text="Return the corrupted cat to Winna Hazzard"}} end
    local q = {id=4506,name="Corrupted Sabers",active=true,status="active",level=54,zoneOrSort=361}
    local point
    addon.Compendium.OpenMap = function(points) point = points[1]; return true end
    for _, locale in ipairs({"plPL","enUS"}) do
        addon.Locale.Set(locale)
        local d = addon.Adapter.Details(q)
        eq(#d.waypoints.objectives,1)
        eq(d.waypoints.objectives[1].map,1448)
        eq(d.waypoints.finish[1].x,34.2)
        assert(addon.NextStep.Quest(q,d):find("Carrier",1,true))
        addon.UI.QuestDetails(q)
        local card = addon.UI.questCard
        card.actions[1].action()
        eq(point.x,32.3); eq(point.y,66.6)
        card.actions[2].action()
        eq(point.x,34.2); eq(point.y,52.3)
        q.status = "ready"
        addon.UI.QuestDetails(q)
        eq(#addon.Adapter.Details(q).waypoints.objectives,0)
        card.actions[1].action(); eq(point.x,34.2)
        assert(not card.copyText:find("32.3",1,true))
        q.status = "active"
    end
    data[4506], qdb.QueryNPCSingle, addon.Adapter.UiMap, C_QuestLog.GetQuestObjectives = nil, oldNPC, oldMap, oldObjectives
end)

test("Explorer reads live criteria, filters by place, never fakes a pin and refreshes an open card", function()
    local oldLevel = UnitLevel
    UnitLevel = function() return 34 end
    local num, info, achieve, faction = GetAchievementNumCriteria, GetAchievementCriteriaInfo, GetAchievementInfo, UnitFactionGroup
    local addon, send = freshSession({view="exploration"})
    local discovered = false
    UnitFactionGroup = function() return "Horde" end
    GetAchievementInfo = function() return nil,nil,nil,nil,nil,nil,nil,nil,nil,123 end
    GetAchievementNumCriteria = function(id) return id == 750 and 3 or 1 end
    GetAchievementCriteriaInfo = function(id,i)
        if id ~= 750 then return "Known",43,true,nil,nil,nil,nil,1 end
        if i==1 then return "Test Bay",43,discovered,nil,nil,nil,nil,461 end
        if i==2 then return "Known place",43,true,nil,nil,nil,nil,462 end
        return "Mystery",43,discovered,nil,nil,nil,nil,999999
    end
    send("PLAYER_LOGIN"); send("PLAYER_ENTERING_WORLD"); drain()
    local ui = addon.UI
    eq(addon.settings.view,"exploration")
    local rows, counts = addon.Explorer.List(nil,true,"test bay")
    eq(#rows,1);eq(counts.total,43);eq(counts.complete,42);eq(counts.target,45);eq(counts.owned,43)
    local zone=rows[1]
    eq(zone.done,1);eq(zone.total,3);eq(zone.icon,123);eq(zone.map,1413)
    eq(zone.places[3].point,nil)
    local marker
    addon.Compendium.OpenMap=function(points) marker=points[1];return true end
    ui.OpenExploration(zone)
    ui.questCard.actions[1].action()
    eq(marker.map,1413); eq(marker.x,61.57); eq(marker.title,"Test Bay")
    assert(ui.questCard.copyText:find("Mystery",1,true))
    eq(addon.Celebrations.frame,nil)
    discovered=true
    send("CRITERIA_UPDATE");send("CRITERIA_UPDATE");drain()
    eq(ui.questCard.collection.entry.done,3)
    eq(#addon.Explorer.List(nil,true,""),0)
    local toast=addon.Celebrations.frame
    assert(toast:IsShown())
    eq(bounds(toast, UIParent).y, 56)
    toast.scripts.OnUpdate(toast,4.1); assert(toast:IsShown())
    eq(bounds(toast, UIParent).y, 56)
    -- World exploration and first full collection share one medal banner.
    eq(toast.name.text,addon.Locale.Text("aw.exploration_all").."  (+1)")
    toast.scripts.OnUpdate(toast,4.1); assert(toast:IsShown())
    toast.scripts.OnUpdate(toast,3); eq(toast:IsShown(),false)
    ui.OpenChronicle()
    local chron=ui.chronicle
    eq(chron.collections.exploration.total,45)
    eq(chron.collections.exploration.done,45)
    ui.OpenCollectionEntry(ui.collections.exploration,addon.Explorer.ForMap(1413),function()end,chron)
    eq(chron.page:IsShown(),true)
    eq(chron.page.collection.entry.done,3)
    GetAchievementNumCriteria = function() return 0 end
    send("CRITERIA_UPDATE");drain()
    eq(chron.page.collection.entry.status,"unknown")
    eq(chron.collections.exploration.total,nil)
    eq(toast:IsShown(),false)
    GetAchievementNumCriteria, GetAchievementCriteriaInfo, GetAchievementInfo, UnitFactionGroup = num, info, achieve, faction
    UnitLevel = oldLevel
end)

test("Zone checklist follows the selected area, filters local sources and retains the quest denominator", function()
    local faction=UnitFactionGroup
    UnitFactionGroup=function()return "Horde" end
    local addon, send=freshSession({zoneID=14})
    send("PLAYER_LOGIN"); drain()
    local ui=addon.UI
    local summary=ui.summary
    local done,total=summary.done,summary.total
    local selected
    addon.Cooking.Sources=function(entry)
        if entry.id == 3397 then return {
            {kind="vendor",title="Remote vendor",points={{area=17,map=1413,x=20,y=20}}},
            {kind="vendor",title="Selected vendor",points={{area=14,map=1411,x=40,y=50},{area=14,map=1411,x=45,y=54}}}} end
        return {}
    end
    addon.Companions.List=function()
        return {{name="Test pet", id=3, point={map=1411},status="missing",kind="vendor"},
            {name="Elsewhere",id=4,point={map=1413},status="missing"},
            {name="No location",id=5,status="unverified"}}, {ready=true,total=3,owned=0,target=2}
    end
    local groups=addon.Explorer.LocalGroups(14)
    local found={}
    for _, g in ipairs(groups) do found[g.view]=g end
    eq(found.companions.total,1);eq(found.recipes.total,1)
    eq(found.companions.rows[1].name,"Test pet")
    ui.completion.scripts.OnClick()
    local card=ui.questCard
    eq(card.actions[1].meter.value,done/total)
    assert(card.copyText:find("Durotar",1,true))
    card.actions[1].action()
    assert(card.previous);eq(card.actions[1].meter:IsShown(),false)
    card.previous()
    assert(card.refreshChecklist)
    for _, control in ipairs(card.actions) do
        if control.shown and control.text:find(found.companions.title,1,true) then selected = control end
    end
    assert(selected);selected.action()
    assert(card.copyText:find("Test pet",1,true));assert(not card.copyText:find("Elsewhere",1,true))
    card.previous()
    addon.Adapter.CurrentZone=function() return 17 end
    addon.settings.cookingScanned=true
    ui.OpenZoneChecklist(summary, "recipes")
    card.actions[1].action()
    assert(card.collection.nextStep:find("Selected vendor",1,true))
    ui.RefreshBagSteps()
    assert(card.collection.nextStep:find("Selected vendor",1,true))
    assert(card.actions[1].text:find("Selected vendor",1,true))
    card.previous()
    assert(card.refreshChecklist)
    eq(summary.done,done);eq(summary.total,total)
    UnitFactionGroup=faction
end)

test("Celebrations require confirmed gains, respect filters, wait for combat and can be disabled", function()
    local addon,send=freshSession({})
    send("PLAYER_LOGIN");drain()
    local a=addon.Celebrations
    local zone={zoneID=17,zoneName="The Barrens",category="world",unknown=0,total=3,done=2}
    local sample={done=49,total=100,unknown=0,loaded=true,rows={{id=2,group="main",progressStatus="done"}},zones={zone}}
    a.Quests(sample)
    zone.done=3;sample.done=50
    a.Quests(sample)
    eq(a.frame,nil)
    sample.done=54;zone.done=2
    a.Quests(sample)
    inCombat=true
    a.NoteTurnIn(2);sample.done=55;zone.done=3
    a.Quests(sample);eq(a.frame,nil)
    inCombat=false;send("PLAYER_REGEN_ENABLED")
    local toast=a.frame
    eq(toast.name.text,"The Barrens")
    toast.scripts.OnUpdate(toast,4.1)
    eq(toast.bar.value,.55)
    toast.scripts.OnUpdate(toast,4.1);eq(toast:IsShown(),false)
    a.NoteTurnIn(2);sample.ultraCompletionist=true;sample.done=60
    a.Quests(sample);eq(toast:IsShown(),false)
    a.Toggle(false); a.Preview();eq(toast:IsShown(),false)
    a.Toggle(true);a.Preview();eq(toast:IsShown(),true)
    a.Toggle(false);eq(toast:IsShown(),false)
end)

test("Achievement toasts breathe twice, fade over seven seconds and reset for queued normal alerts", function()
    local addon,send=freshSession({})
    send("PLAYER_LOGIN");drain()
    local a=addon.Celebrations
    a.Preview(true)
    local f=a.frame
    local function step(dt) f.scripts.OnUpdate(f,dt) end
    local name=f.name.text
    eq(f.alpha,0);eq(f.rimLight.alpha,0);eq(f.iconLight.alpha,0)
    eq(f.glow:IsShown(),false);eq(f.iconLight.blendMode,"ADD")
    assert(f.rule:IsShown() and not f.bar:IsShown() and f.iconRim:IsShown())
    assert(f.iconRim.texture:find("UI-Achievement-IconFrame",1,true))
    eq(f.iconLight.texture,f.iconRim.texture)
    assert(f.spark.texture:find("Media\\Medals.tga",1,true))
    eq(f.sweep.texture,f.spark.texture)
    eq(f.width,416);eq(f.name.justifyH,"CENTER");eq(f.spark.alpha,0)
    a.Preview()
    step(.125);eq(f.alpha,.5)
    assert(f.sweep:IsShown())
    local startX=bounds(f.sweep,f).x
    step(1.125)
    local peak,icon=f.rimLight.alpha,f.iconLight.alpha
    assert(f.spark.alpha>0 and f.spark.alpha<.7 and f.sweep.alpha>0 and bounds(f.sweep,f).x>startX)
    assert(peak>.5 and peak<.6 and icon>.3 and icon<.4)
    eq(f.alpha,1)
    step(1.25);assert(f.rimLight.alpha<.001 and f.iconLight.alpha<.001)
    assert(not f.sweep:IsShown())
    step(1.25)
    assert(f.rimLight.alpha>0 and f.rimLight.alpha<peak)
    assert(f.iconLight.alpha>0 and f.iconLight.alpha<icon)
    step(1.25);eq(f.alpha,1);eq(f.rimLight.alpha,0);eq(f.iconLight.alpha,0)
    step(1.25);eq(f.alpha,1);eq(f.name.text,name)
    step(.375);eq(f.alpha,.5);eq(f.name.text,name)
    step(.375)
    assert(f:IsShown() and f.name.text~=name and f.glow:IsShown())
    assert(not f.rule:IsShown())
    assert(f.bar:IsShown() and f.iconRim:IsShown() and not f.sweep:IsShown())
    eq(f.width,368);eq(f.name.justifyH,"LEFT");eq(f.spark.alpha,0)
    eq(f.alpha,1);eq(f.rimLight.alpha,0);eq(f.iconLight.alpha,0)
    step(4);assert(not f:IsShown() and not f.scripts.OnUpdate)
    a.Achievement("Another medal",123,5)
    step(1.25);eq(f.rimLight.alpha,peak)
    a.Toggle(false);assert(not f:IsShown() and not f.scripts.OnUpdate)
    a.Toggle(true);a.Preview()
    eq(f.alpha,1);eq(f.rimLight.alpha,0);eq(f.iconLight.alpha,0)
    step(4);assert(not f:IsShown())
end)

test("Pending turn-ins outside the quest index stop requesting background scans", function()
    local addon,send=freshSession({visible=false})
    send("PLAYER_LOGIN");drain()
    local a=addon.Celebrations
    a.Quests({loaded=true,done=1,total=2,unknown=1})
    eq(a.NeedsScan(),false)
    a.NoteTurnIn(999999)
    eq(a.NeedsScan(),true)
    clock=clock+16
    eq(a.NeedsScan(),false)
end)

test("Seasonal category -404 has a localized name and ordinary categories use Questie Journey", function()
    local orig = modules.JourneyPlaces
    modules.JourneyPlaces = {GetZoneName = function(id)
        if id == -666 then return "Obozowanie" end
        if id == -82 then return "Shaman" end
        return ""
    end}
    local addon,send=freshSession({})
    send("PLAYER_LOGIN");drain()
    modules.JourneyPlaces = orig
    addon.Locale.Set("plPL")
    eq(addon.Adapter.ZoneName(-404),"Zimowa Uczta")
    eq(addon.Adapter.ZoneName(-666),"Obozowanie")
    eq(addon.Adapter.ZoneName(-82),"Shaman")
    eq(addon.Adapter.ZoneName(-99999),"Kategoria -99999")
    addon.Locale.Set("enUS")
    eq(addon.Adapter.ZoneName(-404),"Winter Veil")
    eq(addon.Adapter.ZoneName(-666),"Camping")
    eq(addon.Adapter.ZoneName(14),"Durotar")
end)

test("Camping in the Chronicle follows the addon language even if Questie supplies a different translation", function()
    local oldZones, oldCategories = zoneDB.GetZonesWithQuests, zoneDB.GetRelevantZones
    zoneDB.GetZonesWithQuests = function() return {[-666] = {[1] = true}} end
    local external = "Obozowanie"
    zoneDB.GetRelevantZones = function() return {[11] = {[-666] = external}} end
    local addon, send = freshSession({})
    send("PLAYER_LOGIN"); drain()
    for _, locale in ipairs({"enUS", "plPL"}) do
        external = locale == "enUS" and "Obozowanie" or "Camping"
        addon.Locale.Set(locale)
        local overall
        addon.Adapter.ScanOverallAsync(function(s, err) assert(not err); overall = s end)
        drain()
        local camping
        for _, zone in ipairs(overall.zones) do
            if zone.zoneID == -666 then camping = zone end
        end
        eq(camping.zoneName, locale == "enUS" and "Camping" or "Obozowanie")
        eq(camping.category, "other")
        eq(camping.total, 1)
    end
    zoneDB.GetZonesWithQuests, zoneDB.GetRelevantZones = oldZones, oldCategories
end)

test("Footer keeps Back, page controls, report and copy separate on a six-page checklist", function()
    local addon,send=freshSession({})
    send("PLAYER_LOGIN");drain()
    local ui=addon.UI
    local entries={}
    for id=1,54 do entries[id]=quest(9100+id,false,"AVAILABLE",{name="Quest "..id,zoneOrSort=14}) end
    local s=addon.Core.Summarize(entries)
    s.zoneID,s.zoneName,s.loaded=14,"Durotar",true
    for _,locale in ipairs({"plPL","enUS"}) do
        addon.Locale.Set(locale)
        local returned=false
        ui.OpenCompletion(s,nil,1,function() returned=true end)
        local card=ui.questCard
        local left,right=card.pageBefore,card.pageAfter
        eq(card.back.shown,true);eq(card.report.shown,false)
        eq(card.pageNumber.text,"1 / 6");eq(card.pageNumber.shown,true)
        local function x(w)
            eq(w.point[1],"BOTTOM")
            return card.width/2+w.point[4]-w.width/2
        end
        assert(card.back.point[2]+card.back.width<x(left))
        assert(x(left)+left.width<x(card.pageNumber))
        assert(x(card.pageNumber)+card.pageNumber.width<x(right))
        assert(x(right)+right.width<card.width+card.copy.point[2]-card.copy.width)
        right.scripts.OnClick()
        eq(card.pageNumber.text,"2 / 6")
        card.back.scripts.OnClick()
        eq(returned,true)
        ui.QuestDetails(s.rows[1],function() end)
        eq(card.report.shown,true);eq(card.pageNumber.shown,false)
        eq(card.back.text,addon.Locale.Text("panel.back"))
        eq(card.report.text,addon.Locale.Text("report.quest_title"))
        eq(card.copy.text,addon.Locale.Text("copy.button"))
        eq(left.shown,false);eq(right.shown,false)
        assert(card.back.point[2]+card.back.width<card.report.point[4])
        assert(card.report.point[4]+card.report.width<card.width+card.copy.point[2]-card.copy.width)
    end
end)

test("Completion alert has its own frame and an inset meter", function()
    local addon,send=freshSession({})
    send("PLAYER_LOGIN");drain()
    addon.Celebrations.Preview()
    local f=addon.Celebrations.frame
    assert(f.wood.backdrop.edgeFile:find("WoodBorder",1,true))
    assert(f.rim and f.rim.points.TOPLEFT and f.rim.points.BOTTOMRIGHT)
    assert(f.bar.point[2]+f.bar.width<f.width-10)
    assert(f.name.point[2]+f.name.width<f.width-10)
    f.scripts.OnUpdate(f,4.1);eq(f:IsShown(),false)
end)

test("Completion preview stays centered above the previous alert area on wide and standard displays", function()
    local addon, send = freshSession({})
    send("PLAYER_LOGIN"); drain()
    local width, height = UIParent:GetWidth(), UIParent:GetHeight()
    for _, size in ipairs({{1024, 680}, {1920, 1080}, {3440, 1440}}) do
        UIParent:SetSize(size[1], size[2])
        addon.Celebrations.Preview()
        local f = addon.Celebrations.frame
        local rect = bounds(f, UIParent)
        eq(rect.x + rect.w / 2, size[1] / 2)
        eq(rect.y, 56)
        assert(rect.y + rect.h < 158)
        f.scripts.OnUpdate(f, 4.1)
    end
    UIParent:SetSize(width, height)
end)

test("collection picker fits both languages, remembers a character's choice and dismisses cleanly", function()
    local oldFaction = UnitFactionGroup
    UnitFactionGroup = function() return "Horde" end
    local prefs, settings = KronikaAzerothPreferences, KronikaHordySettings
    for _, locale in ipairs({"plPL", "enUS"}) do
        KronikaAzerothPreferences = {locale = locale, ultraCompletionist = false}
        local addon, send = freshSession({view = "zone", lastCollectionView = "keys", visible = true})
        send("PLAYER_LOGIN"); drain()
        local ui = addon.UI
        ui.ShowView("collections")
        eq(addon.settings.view, "keys")
        local nav, menu = ui.collectionNav, ui.collectionMenu
        local search = ui.collections.keys.search
        search:SetText("17191")
        search.scripts.OnTextChanged(search, true)
        search:SetFocus()
        nav.scripts.OnClick()
        eq(search.focus, false)
        eq(nav.up.shown, true)
        eq(#menu.tiles, 11)
        local rare = bounds(menu.tiles[9],menu)
        local soon = bounds(menu.tiles[10],menu)
        eq(rare.w,menu.tiles[1].width)
        eq(soon.w,rare.w);eq(soon.h,rare.h);eq(soon.y,rare.y)
        eq(soon.x,bounds(menu.tiles[2],menu).x)
        assert(menu.placeholder and menu.tiles[11].scripts.OnClick)
        eq(menu.tiles[10].nameLabel.text,locale=="plPL" and "Punkty lotów" or "Flight paths")
        assert(menu.tiles[10].scripts.OnClick and menu.tiles[10].bar)
        eq(menu.tiles[8].nameLabel.text, locale == "plPL" and "Eksploracja" or "Exploration")
        assert(menu.tiles[7].count.text:find("/10$", 1))
        local popup = bounds(menu, ui.frame)
        for i, tile in ipairs(menu.tiles) do
            local rect = bounds(tile, ui.frame)
            eq(tile.check.shown, i == 7)
            assert(rect.x > popup.x and rect.x + rect.w < popup.x + popup.w)
            assert(rect.y > popup.y and rect.y + rect.h < popup.y + popup.h)
            if i % 2 == 0 then
                local left = bounds(menu.tiles[i-1], ui.frame)
                eq(left.y, rect.y)
                assert(left.x + left.w < rect.x)
            end
            if i > 2 then
                local above = bounds(menu.tiles[i-2], ui.frame)
                eq(above.x, rect.x)
                assert(above.y + above.h < rect.y)
            end
            local name, countLabel = bounds(tile.nameLabel, tile), bounds(tile.count, tile)
            assert(name.x + name.w < countLabel.x and tile.nameLabel:GetUnboundedStringWidth() <= name.w)
        end
        menu.hovered = true
        menu.scripts.OnEvent(menu, "GLOBAL_MOUSE_DOWN")
        eq(menu.shown, true)
        menu.hovered = false
        menu.scripts.OnEvent(menu, "GLOBAL_MOUSE_DOWN")
        eq(menu.shown, false)
        eq(menu.events.GLOBAL_MOUSE_DOWN, nil)
        eq(nav.down.shown, true)
        nav.scripts.OnClick()
        menu.tiles[8].scripts.OnClick(menu.tiles[8])
        eq(addon.settings.view, "exploration")
        eq(menu.shown, false)
        nav.scripts.OnClick()
        menu.tiles[7].scripts.OnClick(menu.tiles[7])
        eq(search:GetText(), "17191")
        nav.scripts.OnClick()
        ui.ShowView("zone")
        eq(menu.shown, false)
        ui.ShowView("collections")
        eq(addon.settings.view, "keys")
        eq(search:GetText(), "17191")
    end
    UnitFactionGroup = oldFaction
    KronikaAzerothPreferences, KronikaHordySettings = prefs, settings
end)

test("collection menu uses unfiltered totals and refreshes the changed tile only while open", function()
    local oldFaction = UnitFactionGroup
    UnitFactionGroup = function() return "Alliance" end
    local prefs, settings = KronikaAzerothPreferences, KronikaHordySettings
    KronikaAzerothPreferences = {locale = "enUS", ultraCompletionist = false}
    local addon, send = freshSession({view = "zone", lastCollectionView = "invalid", visible = true})
    send("PLAYER_LOGIN"); drain()
    local ui = addon.UI
    ui.ShowView("collections")
    eq(addon.settings.view, "books")
    ui.ShowView("keys")
    local nav, menu = ui.collectionNav, ui.collectionMenu
    local pets, owned, calls = ui.collections.companions, 4, 0
    KronikaAzerothPreferences[pets.paidPreference] = false
    KronikaAzerothPreferences[pets.missingPreference] = true
    KronikaAzerothPreferences.collectionAccountWide = true
    pets.provider.List = function(paid, missing, query, account)
        calls = calls + 1
        eq(paid, false); eq(missing, false); eq(query, ""); eq(account, true)
        return {}, {ready = owned ~= nil, owned = owned, target = 79}
    end
    local current = nav.count.text
    nav.scripts.OnClick()
    eq(menu.tiles[2].count.text, "4/79")
    ui.RefreshCollection("keys")
    eq(calls, 1)
    owned = 5
    ui.RefreshCollection("companions")
    eq(menu.tiles[2].count.text, "5/79")
    eq(nav.count.text, current)
    owned = nil
    ui.RefreshCollection("companions")
    eq(menu.tiles[2].count.text, "—")
    menu:Hide()
    ui.RefreshCollection("companions")
    eq(calls, 3)
    UnitFactionGroup = oldFaction
    KronikaAzerothPreferences, KronikaHordySettings = prefs, settings
end)

test("Reputations read signed standings, distinguish unknown data, cap at Exalted and filter PvP sides", function()
    local faction, modern, legacy, byIndex, count = UnitFactionGroup, C_Reputation, GetFactionInfoByID, GetFactionInfo, GetNumFactions
    local rep = KH.Reputations
    UnitFactionGroup = function() return "Horde" end
    GetFactionInfoByID, GetFactionInfo, GetNumFactions = nil, nil, nil
    C_Reputation = {
        GetNumFactions = function() return 5 end,
        GetFactionDataByIndex = function(i)
            return ({
                {factionID=10, name="Header", isHeader=true},
                {factionID=76, name="Orgrimmar", isHeader=true, isHeaderWithRep=true, reaction=8, currentStanding=42041},
                {factionID=576, name="Timbermaw Hold", reaction=3, currentReactionThreshold=-3000,
                    nextReactionThreshold=0, currentStanding=-850},
                {factionID=730, name="Stormpike Guard", reaction=4, currentStanding=0},
                {factionID=349, name="Ravenholdt", reaction=4, currentStanding=50},
            })[i]
        end,
        GetFactionDataByID = function(id)
            if id == 729 then return {reaction=7, currentStanding=41800} end
        end,
    }
    local featured, other = rep.List()
    eq(#featured,33);eq(#other,1);eq(other[1].id,349)
    local orgrimmar
    for _, row in ipairs(featured) do if row.id==76 then orgrimmar=row end end
    eq(orgrimmar.percent,100)
    eq(featured[1].done,2150);eq(featured[1].total,3000)
    eq(rep.Remaining(featured[1],5),3850);eq(rep.Remaining(featured[1],8),42850)
    eq(featured[2].rank,nil);eq(rep.Remaining(featured[2],5),nil)
    eq(featured[2].vendor.map,1420);eq(featured[5].id,729);eq(rep.Remaining(featured[5],8),200)
    eq(rep.Remaining(featured[5],6),0)
    UnitFactionGroup = function() return "Alliance" end
    C_Reputation = nil
    GetFactionInfoByID = function(id) if id==730 then return "Stormpike Guard","",5,3000,9000,3550 end end
    featured = rep.List()
    eq(featured[5].id,730);eq(featured[5].done,550);eq(featured[5].vendor.title,"Thanthaldis Snowgleam")
    eq(featured[2].vendor.map,1422)
    UnitFactionGroup, C_Reputation, GetFactionInfoByID, GetFactionInfo, GetNumFactions = faction, modern, legacy, byIndex, count
end)

test("Faction cards keep the Chronicle host, use Questie rewards and refresh without altering quest totals", function()
    local oldLevel = UnitLevel
    UnitLevel = function() return 56 end
    local oldSide, oldAPI, oldModule = UnitFactionGroup, C_Reputation, modules.QuestieReputation
    local prefs, settings = KronikaAzerothPreferences, KronikaHordySettings
    UnitFactionGroup = function() return "Horde" end
    local rank, standing = 7, 41200
    C_Reputation = {GetFactionDataByID = function(id)
        if id==729 then return {name="Frostwolf Clan",reaction=rank,currentStanding=standing} end
    end}
    modules.QuestieReputation = {GetReputationReward=function(id)
        if id==2 then return {{729,25},{529,-25}} end
    end}
    local addon, send = freshSession({})
    send("PLAYER_LOGIN");drain()
    local ui = addon.UI
    local total = ui.summary.total
    local point
    addon.Compendium.OpenMap = function(points) point = points[1]; return true end
    addon.Locale.Set("enUS")
    ui.reputations.scripts.OnClick()
    local card = ui.questCard
    assert(card.copyText:find("Frostwolf Clan",1,true) and not card.copyText:find("Stormpike",1,true))
    card.actions[5].action()
    assert(card.copyText:find("Don Julio's Band",1,true) and card.copyText:find("800 to Exalted",1,true))
    assert(card.copyText:find("Active   ·   +25",1,true))
    local oldTip, oldRef, link = GameTooltip, SetItemRef
    GameTooltip = {SetOwner=function() end, Show=function() end, Hide=function() end,
        SetHyperlink=function(_, value) link=value end}
    SetItemRef = function(value) link=value end
    local band
    for _, action in ipairs(card.actions) do if action.rewardItem==19325 then band=action end end
    band.scripts.OnEnter(band)
    eq(link, "item:19325")
    link=nil;band.action();eq(link,"item:19325")
    GameTooltip, SetItemRef = oldTip, oldRef
    card.actions[2].action()
    eq(point.map,1416);eq(point.x,62.8)
    card.actions[1].action()
    eq(card.quest.id,2)
    card.previous()
    inCombat = true
    standing = 41800
    send("UPDATE_FACTION");drain()
    assert(card.copyText:find("800 to Exalted",1,true))
    inCombat = false
    send("PLAYER_REGEN_ENABLED");drain()
    assert(card.copyText:find("200 to Exalted",1,true))
    rank, standing = 8, 42000
    send("UPDATE_FACTION");drain()
    assert(card.copyText:find("Highest standing reached",1,true))
    assert(not card.copyText:find("800 to Exalted",1,true))
    eq(ui.summary.total,total)
    card.previous()
    assert(card.actions[3].rewardItem==nil)
    card:Hide()
    addon.Locale.Set("plPL")
    SlashCmdList.FOREVERCOMPLETIONIST("reputacje")
    assert(card.copyText:find("Reputacje",1,true))
    card:Hide()
    ui.OpenChronicle()
    local frame = ui.chronicle
    local album = frame.album
    local categoryIcons = {}
    for key, tab in pairs(album.tabs) do
        local icon = tab.icon
        local glyph = icon.texture .. ":" .. table.concat(icon.uv, ",")
        assert(not categoryIcons[glyph], "Repeated Chronicle icon for " .. key)
        categoryIcons[glyph] = true
    end
    album.tabs.reputations.scripts.OnClick()
    local rep = album.panel.page
    assert(rep:IsVisible() and album:IsVisible() and not card:IsShown())
    assert(frame.dashboardHeader:IsVisible() and not album.list:IsVisible() and not frame.pageBack:IsShown())
    assert(not frame.page or not frame.page:IsShown())
    assert(album.tabs.dungeons:IsVisible() and not album.tabs.reputations.enabled)
    eq(rep:GetWidth(), album.panel:GetWidth())
    eq(rep:GetHeight(), album.panel:GetHeight())
    assert(rep.content:GetWidth() < rep:GetWidth() and rep.actions[1]:GetWidth() < rep.content:GetWidth())
    rep.scroll:SetVerticalScroll(42)
    rep.actions[1].action()
    assert(rep.copyText:find("Meilosh",1,true) and rep.copyText:find("Gorn One Eye",1,true))
    assert(rep.back:IsVisible() and album.tabs.dungeons:IsVisible() and frame.dashboardHeader:IsVisible())
    rep.back.scripts.OnClick()
    eq(rep.scroll:GetVerticalScroll(),42)
    rep.navigation[3].action()
    assert(not rep.navigation[3].enabled and not rep.copyText:find("Timbermaw Hold",1,true))
    rep.actions[1].action()
    assert(rep.copyText:find("Don Julio's Band",1,true))
    point = nil
    rep.actions[2].action()
    eq(point.map,1416)
    rep.scroll:SetVerticalScroll(86)
    rank, standing = 7, 41200
    send("UPDATE_FACTION");drain()
    assert(rep:IsVisible() and rep.copyText:find("800",1,true))
    eq(rep.scroll:GetVerticalScroll(),86)
    rep.actions[1].action()
    assert(frame.page:IsVisible() and not rep:IsVisible() and frame.pageBack:IsVisible())
    eq(frame.page.quest.id,2)
    rank, standing = 8, 42000
    send("UPDATE_FACTION");drain()
    assert(frame.page:IsVisible() and not album:IsVisible())
    frame.pageBack.action()
    assert(rep:IsVisible() and rep.copyText:find("Don Julio's Band",1,true))
    assert(rep.copyText:find(addon.Locale.Text("rep.maximum"),1,true))
    eq(rep.scroll:GetVerticalScroll(),86)
    rep.back.scripts.OnClick()
    assert(not rep.navigation[3].enabled and not rep.back:IsShown())
    album.tabs.dungeons.scripts.OnClick()
    send("UPDATE_FACTION");drain()
    assert(not rep:IsShown() and album.list:IsVisible() and album.heading:IsVisible())
    eq(album.category,"dungeons")
    frame.viewTabs.character.scripts.OnClick()
    assert(frame.dashboard:IsVisible() and not album:IsVisible())
    SlashCmdList.FOREVERCOMPLETIONIST("rep")
    assert(rep:IsVisible() and album:IsVisible() and not frame.dashboard:IsVisible())
    eq(album.category,"reputations")
    assert(not rep.navigation[1].enabled and not rep.back:IsShown())
    eq(ui.summary.total,total)
    UnitFactionGroup, C_Reputation, modules.QuestieReputation = oldSide, oldAPI, oldModule
    UnitLevel = oldLevel
    KronikaAzerothPreferences, KronikaHordySettings = prefs, settings
end)

test("The Maul separates the three trophy starts from the spectator and the final quest reward", function()
    local prefs, settings = KronikaAzerothPreferences, KronikaHordySettings
    local addon, send = freshSession({})
    send("PLAYER_LOGIN");drain()
    local point
    addon.Compendium.OpenMap = function(points) point = points[1]; return true end
    for _, locale in ipairs({"plPL", "enUS"}) do
        addon.Locale.Set(locale)
        for id, item in pairs({[97270]={"The Razza","Razza's Heart"},[99233]={"Skarr the Unbreakable","Skarr's Broken Gauntlet"},
            [99234]={"Mushgog","Mushgog's Crown of Thorns"}}) do
            data[id]={name="Brawl at the Maul",zoneOrSort=357,questLevel=60,requiredLevel=55}
            local q = addon.Adapter.CardQuest(id)
            local d = addon.Adapter.Details(q)
            assert(q.name:find(item[1],1,true) and d.start[1]:find(item[2],1,true))
            eq(data[id].name,"Brawl at the Maul")
            eq(#d.waypoints.start,0);eq(#d.waypoints.finish,1)
            assert(addon.NextStep.Quest(q,d):find(item[2],1,true))
            addon.UI.QuestDetails(q)
            local card = addon.UI.questCard
            assert(card.copyText:find("PvP",1,true) and not card.copyText:find(addon.Locale.Text("quest.no_start"),1,true))
            card.actions[1].action()
            eq(point.map,1444);eq(point.x,61.9);eq(point.y,30.1)
            q.status = "active"
            assert(addon.NextStep.Quest(q,d):find("Griniblix",1,true))
            addon.UI.QuestDetails(q)
            assert(not card.copyText:find(addon.Locale.Text("quest.start"),1,true))
            data[id]=nil
        end
        data[97271]={name="Maul or Nothing!",zoneOrSort=357}
        addon.UI.QuestDetails(addon.Adapter.CardQuest(97271))
        local text = addon.UI.questCard.copyText
        for _, name in ipairs({"Shen'dralar Relic","Razza's Heart","Skarr's Broken Gauntlet","Mushgog's Crown of Thorns","Griniblix"}) do
            assert(text:find(name,1,true))
        end
        assert(not text:find(addon.Locale.Text("reward.items_unknown"),1,true))
        data[97271]=nil
    end
    KronikaAzerothPreferences, KronikaHordySettings = prefs, settings
end)

test("Reputation and preview commands explain combat and disabled alerts without queuing a manual preview", function()
    local prefs, settings = KronikaAzerothPreferences, KronikaHordySettings
    local addon, send = freshSession({})
    send("PLAYER_LOGIN");drain()
    local messages, previousPrint = {}, print
    local run = SlashCmdList.FOREVERCOMPLETIONIST
    print = function(line) messages[#messages+1]=line end
    for _, locale in ipairs({"plPL","enUS"}) do
        addon.Locale.Set(locale)
        inCombat = true
        run("rep");run("preview")
        inCombat = false
        send("PLAYER_REGEN_ENABLED");drain()
        eq(#messages,2)
        assert(messages[1]:find("/fc rep",1,true))
        assert(messages[2]:find("/fc preview",1,true))
        assert(messages[1]:find(locale=="plPL" and "Po walce" or "after combat",1,true))
        assert(messages[2]:find(locale=="plPL" and "Po walce" or "after combat",1,true))
        assert(not addon.UI.questCard or not addon.UI.questCard:IsShown())
        assert(not addon.Celebrations.frame or not addon.Celebrations.frame:IsShown())
        addon.Celebrations.Toggle(false)
        run("preview")
        assert(messages[3]:find(addon.Locale.Text("celebrate.preview_disabled"),1,true))
        addon.Celebrations.Toggle(true)
        run("rep");run("preview")
        assert(addon.UI.questCard:IsShown() and addon.Celebrations.frame:IsShown())
        addon.UI.questCard:Hide()
        addon.Celebrations.frame.scripts.OnUpdate(addon.Celebrations.frame,4.1)
        eq(#messages,3)
        messages={}
    end
    print = previousPrint
    KronikaAzerothPreferences, KronikaHordySettings = prefs, settings
end)

test("Reputation catalog covers both sides, including PvP variants, and keeps each tier in route order", function()
    local oldSide = UnitFactionGroup
    local union, records = {}, 0
    for _,side in ipairs({"Horde","Alliance"}) do
        UnitFactionGroup = function() return side end
        local featured = KH.Reputations.List()
        local index, groups = {}, {}
        eq(#featured,33)
        for _, row in ipairs(featured) do
            local g, seen, last = row.guide, {}, 0
            assert((not g.side or side==g.side) and not index[row.id])
            assert(g.id==row.id and #g.rewards>0 and row.vendor and g.emblem>0)
            if row.vendor.map then
                assert(row.vendor.x>0 and row.vendor.x<100 and row.vendor.y>0 and row.vendor.y<100)
            end
            if not union[row.id] then records=records+#g.rewards end
            union[row.id], index[row.id] = true, seen
            groups[g.group]=(groups[g.group] or 0)+1
            for _, item in ipairs(g.rewards) do
                local rank,id,name = unpack(item)
                assert(id>0 and not seen[id] and name~="" and not name:match("Test Item"))
                assert(rank==0 or rank==-1 or (rank>=4 and rank<=8))
                local order=rank>0 and rank or 9-rank
                assert(order>=last,g.name.." is out of order")
                seen[id], last = item, order
            end
        end
        eq(groups.pvp,4);eq(groups.raids,5);eq(groups.cities,5)
        eq(index[2747][262801][1],6)
        eq(index[2758][280363][1],8)
        eq(index[92][249486][1],6);eq(index[93][249486][1],8)
        eq(index[2765][274379][1],7);eq(index[2765][274016][1],5)
        eq(index[909][19288][1],0)
        if side=="Horde" then
            assert(index[729] and index[2787] and index[630] and index[2587] and index[510])
            assert(not (index[730] or index[2740] or index[589] or index[509]))
            eq(index[889][21566].level,20);eq(index[889][21565].level,40)
            eq(index[2798][272078].level,28)
        else
            assert(index[730] and index[2740] and index[589] and index[2586] and index[509])
            assert(not (index[729] or index[2787] or index[630] or index[510]))
            eq(index[2799][271923].level,28);eq(index[2799][271907].level,58)
        end
    end
    local size=0
    for _ in pairs(union) do size=size+1 end
    eq(size,45);eq(records,934)
    UnitFactionGroup = oldSide
end)

test("Reputation tabs fit, jump to tiers, preserve the list and respect native riding and unconfirmed ranks", function()
    local oldSide, oldRace = UnitFactionGroup, UnitRace
    local prefs, settings = KronikaAzerothPreferences, KronikaHordySettings
    UnitFactionGroup = function() return "Horde" end
    UnitRace = function() return "Troll","Troll" end
    local addon, send = freshSession({})
    send("PLAYER_LOGIN");drain()
    for _,locale in ipairs({"plPL","enUS"}) do
        addon.Locale.Set(locale)
        addon.UI.OpenReputations()
        local card = addon.UI.questCard
        local function checkTabs(n)
            for i,t in ipairs(card.navigation) do
                eq(t.shown,i<=n)
                if i<=n then assert(t.width>=t.caption:GetUnboundedStringWidth()+28,t.caption.text) end
            end
        end
        checkTabs(6)
        card.navigation[3].action()
        assert(card.copyText:find("Frostwolf Clan",1,true) and not card.copyText:find("Timbermaw Hold",1,true))
        assert(card.actions[4].shown and not card.actions[5].shown)
        card.scroll:SetVerticalScroll(17)
        card.actions[1].action()
        checkTabs(5)
        card.navigation[5].action()
        assert(card.scroll:GetVerticalScroll()>0)
        card.navigation[1].action();eq(card.scroll:GetVerticalScroll(),0)
        card.previous()
        checkTabs(6)
        eq(card.scroll:GetVerticalScroll(),17)
        assert(card.copyText:find("Warsong Outriders",1,true) and not card.copyText:find("Timbermaw Hold",1,true))
        card.navigation[4].action()
        card.actions[2].action()
        checkTabs(5)
        assert(card.copyText:find(addon.Locale.Text("rep.unconfirmed"),1,true))
        assert(card.copyText:find("Rousing Seed Pod",1,true))
        card.previous()
        card.navigation[5].action()
        card.actions[2].action()
        checkTabs(0)
        assert(card.copyText:find(addon.Locale.Text("rep.native"),1,true))
        assert(card.copyText:find("Zjolnir",1,true))
        card.previous();card.actions[1].action()
        assert(not card.copyText:find(addon.Locale.Text("rep.native"),1,true))
        card:Hide()
    end
    UnitFactionGroup, UnitRace = oldSide, oldRace
    KronikaAzerothPreferences, KronikaHordySettings = prefs, settings
end)

test("Shadow Hold has a separate entrance pin, keeps objective markers and follows the tunnel past Pain", function()
    local prefs, settings = KronikaAzerothPreferences, KronikaHordySettings
    local addon, send = freshSession({})
    send("PLAYER_LOGIN");drain()
    local oldMap, oldObjectives, oldQuery = addon.Adapter.UiMap, C_QuestLog.GetQuestObjectives, qdb.QueryObjectSingle
    addon.Adapter.UiMap = function(area) if area == 361 then return 1448 end return oldMap(area) end
    local names = {"Pain","Malice","Suffering","Hatred"}
    local objects, objectives = {}, {}
    for i,name in ipairs(names) do
        objects[i]={i,name};objectives[i]={text=name,finished=false}
    end
    data[5165]={name="Dousing the Flames of Protection", zoneOrSort=361, objectives={{},objects}}
    qdb.QueryObjectSingle = function(id,field)
        if field=="name" then return names[id] elseif field=="spawns" then return {[361]={{36+id,56}}} end
    end
    C_QuestLog.GetQuestObjectives = function() return objectives end
    local q = {id=5165,name=data[5165].name,active=true,status="active",level=55,zoneOrSort=361}
    local points
    addon.Compendium.OpenMap = function(value) points=value; return true end
    for _, locale in ipairs({"plPL","enUS"}) do
        addon.Locale.Set(locale)
        q.status="active"
        for _,o in ipairs(objectives) do o.finished=false end
        addon.UI.QuestDetails(q)
        local card = addon.UI.questCard
        assert(card.copyText:find("Shadow Hold",1,true))
        card.actions[1].action()
        eq(#points,1);eq(points[1].map,1448);eq(points[1].x,35.3);eq(points[1].y,58.7)
        card.actions[2].action();eq(#points,4)
        local d=addon.Adapter.Details(q)
        for i,nextGoal in ipairs({"Hatred","Suffering","Malice"}) do
            objectives[({1,4,3})[i]].finished=true
            eq(addon.NextStep.Quest(q,d),nextGoal)
        end
        q.status="ready"
        addon.UI.QuestDetails(q)
        assert(not card.copyText:find("35.3, 58.7",1,true))
        for _,id in ipairs({5202,5203,5204,5242}) do
            local quest={id=id,name="Jaedenar",status="active",level=55,zoneOrSort=361}
            addon.UI.QuestDetails(quest)
            assert(card.copyText:find("35.3, 58.7",1,true))
            quest.status="ready"
            addon.UI.QuestDetails(quest)
            eq(card.copyText:find("35.3, 58.7",1,true)~=nil,id==5202)
        end
    end
    data[5165],addon.Adapter.UiMap,C_QuestLog.GetQuestObjectives,qdb.QueryObjectSingle=nil,oldMap,oldObjectives,oldQuery
    KronikaAzerothPreferences, KronikaHordySettings = prefs, settings
end)

do
    local function withRares(testFn)
        local oldLevel = UnitLevel
        UnitLevel = function() return 56 end
        local oldIDs, oldQuery, oldFaction, oldTime = qdb.NPCPointers, qdb.QueryNPCSingle, UnitFactionGroup, time
        local oldScanner, oldJournal = RareScannerDB, ForeverDungeonJournalCharacterDB
        local oldGuid, oldDead, oldSecret, oldInfo = UnitGUID, UnitIsDead, issecretvalue, C_CreatureInfo
        local prefs, settings = KronikaAzerothPreferences, KronikaHordySettings
        KronikaAzerothPreferences = {locale = "enUS", ultraCompletionist = false}
        local records = {
            [5829]={name="Snort the Heckler",zoneID=17,rank=4,minLevel=17,maxLevel=17,
                spawns={[17]={{-1,-1},{41,23},{41.3,23.5},{112,62}},[14]={{10,22}}},
                waypoints={[17]={{{42,23},{55,17}}}}},
            [5841]={name="Rocklance",zoneID=17,rank=2},
            [5826]={name="Geolord Mottle",zoneID=14,rank=4},
            [6489]={name="Ironspine",zoneID=796,rank=2,spawns={[796]={{-1,-1}}}},
            [247032]={name="Lyn the Ignored",zoneID=36,rank=2,spawns={[36]={{21,68}}}},
            [123]={name="Not rare",zoneID=17,rank=1},
            [124]={name="No zone",rank=2},
            [125]={name="Ally",zoneID=17,rank=4,friendlyToFaction="H"},
        }
        qdb.NPCPointers = {}
        for id in pairs(records) do qdb.NPCPointers[id] = true end
        qdb.QueryNPCSingle = function(id, key) return records[id] and records[id][key] end
        UnitFactionGroup = function() return "Horde" end
        time = function() return 12345 end
        C_CreatureInfo, RareScannerDB, ForeverDungeonJournalCharacterDB = nil, nil, nil
        local function start(saved)
            local addon, send = freshSession(saved or {view="rares"})
            send("PLAYER_LOGIN")
            drain()
            return addon, send
        end
        testFn(start, records)
        drain()
        qdb.NPCPointers, qdb.QueryNPCSingle, UnitFactionGroup, time = oldIDs, oldQuery, oldFaction, oldTime
        UnitLevel = oldLevel
        RareScannerDB, ForeverDungeonJournalCharacterDB = oldScanner, oldJournal
        UnitGUID, UnitIsDead, issecretvalue, C_CreatureInfo = oldGuid, oldDead, oldSecret, oldInfo
        KronikaAzerothPreferences, KronikaHordySettings = prefs, settings
    end

    test("rares count only per-character evidence and import confirmed dungeon runs, never sightings",function()
        withRares(function(start)
            RareScannerDB = {global={npc_counters={[5829]=3,[6489]=1,[123]=9}},char={Mira={rares_killed={[5841]=-1}}}}
            ForeverDungeonJournalCharacterDB = {runLog={runs={
                {dungeon="City of Dalaran",kills={{r=1,b="Lyn the Ignored",m="Lyn the Ignored",t=910}}},
                {dungeon="Scarlet Monastery: Graveyard",kills={{r=1,b="Ironspine",m="Ironspine",t=900}}},
                {rareSeen={Rocklance=812},dungeon="The Barrens",kills={{m="Rocklance",t=812}}},
            }}}
            local addon = start()
            local rares = addon.Rares
            local rows, counts = rares.List(nil,false,"",true)
            eq(#rows,4); eq(counts.owned,2); eq(counts.target,5);eq(counts.complete,2)
            eq(rows[1].id,17);eq(rows[1].total,2)
            local list = rares.List(nil,true,"#5829")
            eq(#list,1);eq(#list[1].mobs,1);eq(list[1].mobs[1].status,"account")
            eq(rares.Zone(796).mobs[1].value,900)
            eq(rares.Zone(16544).mobs[1].status,"journal")
            local spots, dungeon = rares.Points(rares.Zone(16544).mobs[1].rare)
            eq(dungeon,true);eq(spots[1].x,8.5)
            eq(addon.Celebrations.frame,nil)
            local saved = addon.settings
            ForeverDungeonJournalCharacterDB=nil
            local alt = start()
            eq(alt.Rares.Zone(796).done,0)
            local reload = start(saved)
            eq(reload.Rares.Zone(796).done,1)
            eq(RareScannerDB.global.npc_counters[5829],3)
        end)
    end)

    test("rare kills use group credit, ignore nearby deaths and secrets, and refresh after combat",function()
        withRares(function(start)
            local addon, send = start()
            local guid="Creature-0-1-2-3-5826-ABC"
            UnitGUID=function() return guid end
            UnitIsDead=function() return true end
            send("PLAYER_TARGET_CHANGED")
            send("UNIT_DIED",guid)
            eq(addon.Rares.Zone(14).mobs[1].status,"unknown")
            UnitIsDead=function() return false end
            send("NAME_PLATE_UNIT_ADDED","nameplate1")
            eq(addon.Rares.Zone(14).mobs[1].status,"seen")
            issecretvalue=function(x) return x=="hidden" end
            send("PARTY_KILL","player","hidden")
            send("PARTY_KILL","player","Pet-0-1-2-3-5826-ABC")
            send("PARTY_KILL","player","Creature-0-1-2-3-123-ABC")
            eq(addon.Rares.Zone(14).done,0)
            eq(addon.settings.rareHistory[123],nil)
            inCombat=true
            send("PARTY_KILL","player",guid)
            send("PARTY_KILL","player",guid)
            eq(addon.Rares.Zone(14).done,1)
            eq(addon.Celebrations.frame,nil)
            inCombat=false
            send("PLAYER_REGEN_ENABLED");drain()
            assert(addon.Celebrations.frame:IsShown())
            addon.Rares.Manual(5826)
            eq(addon.Rares.Zone(14).mobs[1].status,"kill")
            eq(#addon.Rares.List(nil,true,"Durotar"),0)
        end)
    end)

    test("rare catalog normalizes dungeon aliases, samples long paths and ignores conflicting journal entries",function()
        withRares(function(start, records)
            local function add(id, name, area)
                qdb.NPCPointers[id] = true
                records[id] = {name=name,zoneID=area,rank=2}
            end
            add(8923,"Panzor the Invincible",1585)
            add(9046,"Scarshield Quartermaster",10074)
            add(6228,"Dark Iron Ambassador",721)
            add(333,"Ironspine",796)
            local path = {}
            for i=1,90 do path[i] = {i,30} end
            records[5841].waypoints = {[17]={path}}
            ForeverDungeonJournalCharacterDB = {runLog={runs={
                {dungeon="Scarlet Monastery",kills={{r=1,b="Ironspine",m="Ironspine",t=901}}},
                {dungeon="Unknown",kills={{r=1,n=247032,b="Lyn the Ignored",t=910}}},
                {dungeon="Blackrock Depths",kills={{r=1,n=8923,b="Panzor the Invincible",t=926}}},
            }}}
            local rares = start().Rares
            eq(rares.Zone(1585).id,1584)
            eq(rares.Zone(1584).done,1)
            eq(rares.Zone(721).id,133)
            eq(rares.Zone(10074),nil)
            eq(rares.Zone(796).done,0)
            eq(rares.Zone(16544).done,0)
            local list = rares.List(nil,false,"#5841")
            local pts, dungeon, patrol = rares.Points(list[1].mobs[1].rare)
            eq(patrol,true);eq(dungeon,false)
            eq(#pts,6);eq(pts[1].x,1);eq(pts[2].x,90)
        end)
    end)

    test("rare list and Chronicle update artwork when a row changes from a dungeon to a zone and back",function()
        withRares(function(start)
            local oldInfo, oldPortrait = GetAchievementInfo, SetPortraitTextureFromCreatureDisplayID
            local function zoneInfo(id) return nil,nil,nil,nil,nil,nil,nil,nil,nil,10000+id end
            GetAchievementInfo = zoneInfo
            SetPortraitTextureFromCreatureDisplayID = function(icon,display) icon:SetTexture(display) end
            local addon = start({view="rares",chronicleView="album",visible=true})
            local ui, list = addon.UI, addon.UI.collections.rares
            local function search(query, expected)
                list.search:SetText(query)
                list.search.scripts.OnTextChanged(list.search,true)
                eq(list.rows[1].itemIcon.texture,expected)
            end
            search("Ironspine",2043)
            search("Snort",10750)
            eq(list.rows[1].itemIcon.portraitDisplay,nil)
            search("Ironspine",2043)
            search("Durotar",10728)
            GetAchievementInfo = nil
            search("Snort",addon.Skin.CollectionIcon("exploration"))
            SetPortraitTextureFromCreatureDisplayID = nil
            search("Ironspine","Interface\\Icons\\INV_Misc_Key_10")
            GetAchievementInfo,SetPortraitTextureFromCreatureDisplayID = zoneInfo,oldPortrait
            ui.OpenChronicle()
            local host=ui.chronicle
            host.album.tabs.collections.scripts.OnClick()
            host.album.collection="rares"
            addon.AchievementAlbum.Render(host)
            local checked = 0
            for _,row in ipairs(host.album.rows) do
                if row.goal and row.goal.id==17 then eq(row.icon.texture,10750);checked=checked+1 end
                if row.goal and row.goal.id==14 then eq(row.icon.texture,10728);checked=checked+1 end
            end
            eq(checked,2)
            GetAchievementInfo = oldInfo
        end)
    end)

    test("rare zone, model, patrol pins, undo and Chronicle back navigation work without optional addons",function()
        withRares(function(start)
            local addon, send = start({view="zone"})
            local ui, rares = addon.UI, addon.Rares
            local questTotal = ui.summary.total
            SlashCmdList.FOREVERCOMPLETIONIST("rares")
            eq(addon.settings.view,"rares")
            local list = ui.collections.rares
            list.search:SetText("snort")
            list.search.scripts.OnTextChanged(list.search,true)
            eq(list.rows[1].entry.id,17)
            list.rows[1].scripts.OnClick(list.rows[1])
            local card = ui.questCard
            assert(card.copyText:find("Snort",1,true) and not card.copyText:find("Rocklance",1,true))
            card.actions[1].action()
            eq(card.collectionPreview.model.creatureID,5829)
            local pin
            addon.Compendium.OpenMap=function(points) pin=points[1]; return true end
            card.actions[2].action()
            eq(pin.x,55);eq(pin.map,1413)
            card.actions[3].action()
            eq(rares.Zone(17).done,1);eq(card.collection.entry.status,"manual")
            card.actions[3].action()
            eq(rares.Zone(17).done,0)
            card.previous()
            eq(card.collection.entry.id,17)
            eq(card.collectionPreview:IsShown(),false)
            card:Hide()
            ui.OpenZoneChecklist(ui.summary)
            assert(card.copyText:find("Rares",1,true))
            eq(ui.summary.total,questTotal)
            card:Hide()
            ui.OpenChronicle()
            local host=ui.chronicle
            eq(host.collections.rares.total,5)
            local left = bounds(host.collections.rares,host)
            local right = bounds(host.collections.flights,host)
            eq(left.w,host.collections.books.width)
            eq(right.x,bounds(host.collections.exploration,host).x)
            eq(right.y,left.y);eq(right.w,left.w);eq(right.h,left.h)
            assert(right.y + right.h <= host.height)
            assert(host.collectionPlaceholder and host.collections.sets)
            local last = bounds(host.collections.sets, host)
            assert(last.y + last.h <= host.height)
            assert(host.collections.flights.scripts.OnClick)
            local album=host.album
            album.tabs.collections.scripts.OnClick()
            local function openMatching(test)
                for _,row in ipairs(album.rows) do
                    if row.goal and test(row.goal) then
                        row.scripts.OnClick(row)
                        row.action.scripts.OnClick(row.action)
                        return
                    end
                end
                error("No matching Chronicle goal")
            end
            openMatching(function(goal) return goal.id=="rares" end)
            eq(album.collection,"rares")
            openMatching(function(goal) return goal.id==17 and goal.total==2 end)
            host.page.actions[1].action()
            eq(host.page.collection.entry.name,"Rocklance")
            assert(not card:IsShown())
            host.pageBack.scripts.OnClick(host.pageBack)
            eq(host.page.collection.entry.name,"The Barrens")
            host.pageBack.scripts.OnClick(host.pageBack)
            eq(album.collection,"rares")
            assert(album:IsVisible())
        end)
    end)
end

do
    local function session(level, run, lang)
        local oldSettings, oldPrefs = KronikaHordySettings, KronikaAzerothPreferences
        local faction, playerLevel, class = UnitFactionGroup, UnitLevel, UnitClass
        local api, talents, oldRep = C_Item, GetTalentTabInfo, C_Reputation
        local complete, onQuest = C_QuestLog.IsQuestFlaggedCompleted, C_QuestLog.IsOnQuest
        local state = {side="Horde", class="SHAMAN", points={5,41,5}, level=level,
            bags={}, bank={}, done={}, active={}}
        UnitLevel = function() return state.level end
        UnitFactionGroup = function() return state.side end
        UnitClass = function() return state.class, state.class end
        GetTalentTabInfo = function(tab) return "Tree", 123, state.points[tab] end
        C_Item = setmetatable({GetItemCount=function(id, includeBank)
            return (state.bags[id] or 0) + (includeBank and state.bank[id] or 0)
        end}, {__index=api or {}})
        C_Reputation = {GetFactionDataByID=function(id)
            if id == 2819 and state.rank then return {reaction=state.rank,currentStanding=state.standing} end
        end}
        C_QuestLog.IsQuestFlaggedCompleted = function(id) return state.done[id] or (complete and complete(id)) end
        C_QuestLog.IsOnQuest = function(id) return state.active[id] or (onQuest and onQuest(id)) end
        KronikaAzerothPreferences = {locale=lang or "enUS"}
        local addon, send = freshSession({})
        send("PLAYER_LOGIN"); drain()
        addon.Compendium.OpenMap = function(points) state.point = points[1]; return true end
        run(addon, send, state)
        drain()
        UnitFactionGroup, UnitLevel, UnitClass = faction, playerLevel, class
        C_Item, GetTalentTabInfo, C_Reputation = api, talents, oldRep
        C_QuestLog.IsQuestFlaggedCompleted, C_QuestLog.IsOnQuest = complete, onQuest
        KronikaHordySettings, KronikaAzerothPreferences = oldSettings, oldPrefs
    end

    local function lockoutSession(lang, run)
        local oldTime, oldDate, oldFDJ = time, date, ForeverDungeonJournalCharacterDB
        local request, count, saved = RequestRaidInfo, GetNumSavedInstances, GetSavedInstanceInfo
        local server = {now=1800000000, calls=0, reads=0, rows={}}
        time=function() return server.now end
        date=function(format,stamp) return os.date("!"..format,stamp or server.now) end
        ForeverDungeonJournalCharacterDB=nil
        RequestRaidInfo=function() server.calls=server.calls+1 end
        GetNumSavedInstances=function() server.reads=server.reads+1;return #server.rows end
        GetSavedInstanceInfo=function(i)
            local r=server.rows[i]
            if r.fail then error("incomplete response") end
            return r.name,r.id,r.seconds,r.difficulty or 1,r.locked,r.extended,0,r.raid,40,r.mode,r.total,r.killed,false,r.map
        end
        session(60,function(a,send,state)
            state.side=lang=="plPL" and "Alliance" or "Horde"
            run(a,send,server,a.Locale.Text)
        end,lang)
        time,date,ForeverDungeonJournalCharacterDB=oldTime,oldDate,oldFDJ
        RequestRaidInfo,GetNumSavedInstances,GetSavedInstanceInfo=request,count,saved
    end

    test("Refresh and Boss journal share a row clear of the lockout summary in both languages",function()
        for _,lang in ipairs({"plPL","enUS"}) do
            lockoutSession(lang,function(a,send,s,L)
                a.UI.OpenBossJournal("resets")
                local page=a.UI.chronicle.album.panel.page
                local function checkHeader()
                    assert(page.headerAction:IsVisible() and page.back:IsVisible())
                    local refresh,back=bounds(page.headerAction,page),bounds(page.back,page)
                    local title,meta=bounds(page.TitleText,page),bounds(page.meta,page)
                    eq(refresh.y,back.y);eq(refresh.h,back.h)
                    assert(refresh.x+refresh.w+10<=back.x and back.x+back.w<=page.width-page.inset)
                    assert(title.x+title.w+10<=refresh.x and meta.x==title.x)
                    assert(meta.y>=back.y+back.h+8 and meta.y>=title.y+title.h)
                    assert(bounds(page.scroll,page).y>=meta.y+meta.h+4)
                end
                checkHeader()
                send("UPDATE_INSTANCE_INFO")
                assert(page.copyText:find(L("locks.active",0),1,true))
                checkHeader()
                page.headerAction.scripts.OnClick(page.headerAction)
                s.rows={{name="Onyxia's Lair",locked=true,seconds=3600,raid=true,id=1}}
                send("UPDATE_INSTANCE_INFO")
                checkHeader()
                page.back.scripts.OnClick(page.back)
                eq(page.TitleText.text,L("boss.title"))
                assert(not page.back:IsVisible())
            end)
        end
    end)

    test("Resets page through all 115 personal wins without a save and restore the selected day after a boss",function()
        for _,lang in ipairs({"plPL","enUS"}) do
            lockoutSession(lang,function(a,send,s,L)
                local wins=a.settings.bossJournal.wins
                for i=1,115 do
                    wins[i]={instance="Maraudon",boss="Princess Theradras",t=s.now-(116-i)*43200,fdj=i<114}
                end
                wins[115]={instance="Onyxia's Lair",boss="Onyxia",t=s.now-60,raid=true}
                a.BossJournal.Start()
                a.UI.OpenBossJournal("resets")
                local album=a.UI.chronicle.album
                local page=album.panel.page
                local function has(text) return page.copyText:find(text,1,true) end
                assert(has(L("locks.loading")) and has(L("locks.lifetime",115)))
                send("UPDATE_INSTANCE_INFO")
                assert(has(L("locks.empty")) and not has(L("locks.journals")))
                eq(page.actions[1].caption.text,"Onyxia")
                assert(page.actions[1].subline.text:find(a.displayName,1,true))
                assert(page.actions[3].subline.text:find("Forever Dungeon Journal",1,true))
                assert(not page.pageBefore.enabled)
                local count=0
                for p=1,20 do
                    eq(page.pageNumber.text,p.." / 20")
                    for _,b in ipairs(page.actions) do
                        if b:IsVisible() then
                            local win=wins[115-count]
                            eq(b.caption.text,win.boss)
                            assert(has(date("%Y-%m-%d",win.t)) and b.subline.text:find(date("%H:%M",win.t),1,true))
                            assert(b.subline.text:find(win.instance,1,true))
                            count=count+1
                        end
                    end
                    if p<20 then page.pageAfter.scripts.OnClick() end
                end
                eq(count,115);eq(s.calls,1);eq(s.reads,1)
                assert(not page.pageAfter.enabled and not page.actions[2].action)
                page.pageBefore.scripts.OnClick()
                page.scroll:SetVerticalScroll(40)
                page.actions[1].action()
                assert(album.tabs.bosses:IsVisible() and has(L("boss.kills",114)))
                eq(page.pageNumber.text,"14 / 15")
                assert(has(date("%Y-%m-%d  %H:%M",wins[7].t)))
                assert(not page.updateLockouts and not has(L("locks.history")))
                page.previous();send("UPDATE_INSTANCE_INFO")
                eq(page.pageNumber.text,"19 / 20");eq(page.scroll:GetVerticalScroll(),40)
                page.headerAction.action();send("UPDATE_INSTANCE_INFO")
                eq(page.pageNumber.text,"19 / 20");eq(page.scroll:GetVerticalScroll(),40)
                eq(#wins,115);eq(a.BossJournal.Snapshot().unique,2)
            end)
        end
    end)

    test("Resets retain wing and source during unavailable, active and expired saves without creating credits",function()
        lockoutSession("enUS",function(a,send,s,L)
            local request=RequestRaidInfo
            RequestRaidInfo=nil
            a.UI.OpenBossJournal("resets")
            local page=a.UI.chronicle.album.panel.page
            local function has(text) return page.copyText:find(text,1,true) end
            assert(has(L("locks.noWins")) and not page.pageAfter:IsVisible())
            a.settings.bossJournal.wins={{instance="Stratholme",wing="Stratholme: Undead",
                boss="Baron Rivendare",t=s.now-1000,fdj=true}}
            a.BossJournal.Start()
            page.headerAction.action()
            assert(has(L("locks.unavailable")) and not has(L("locks.noWins")))
            assert(has("Stratholme: Undead") and has("Forever Dungeon Journal"))
            eq(page.actions[1].caption.text,"Baron Rivendare")
            RequestRaidInfo=request
            s.rows={{name="Onyxia's Lair",locked=true,seconds=1,raid=true,id=1,total=1,killed=1}}
            page.headerAction.action();send("UPDATE_INSTANCE_INFO")
            assert(has(L("locks.journals"))<has(L("locks.history")))
            eq(page.actions[1].caption.text,"Onyxia's Lair")
            eq(page.actions[2].caption.text,"Baron Rivendare")
            s.now=s.now+2;clock=clock+2;page.headerAction.scripts.OnUpdate()
            assert(has(L("locks.loading")) and has("Baron Rivendare"))
            s.rows={};send("UPDATE_INSTANCE_INFO")
            eq(page.actions[1].caption.text,"Baron Rivendare")
            assert(not page.actions[2]:IsVisible() and not has("Onyxia's Lair"))
            eq(#a.settings.bossJournal.wins,1)
        end)
    end)

    test("Resets show confirmed IDs in time order and keep current progress separate from lifetime wins",function()
        for _,lang in ipairs({"plPL","enUS"}) do
            lockoutSession(lang,function(a,send,s,L)
                eq(s.calls,0)
                local j=a.BossJournal
                a.settings.bossJournal.wins={{instance="Maraudon",boss="Princess Theradras",t=s.now-72000}}
                j.Start()
                local before=j.Snapshot()
                eq(before.progress.recent.count,1)
                s.rows={
                    {name="Already over",locked=false,seconds=999,id=1},
                    {name="Unknown date",locked=true,id=2},
                    {name="Onyxia's Lair",locked=true,seconds=90000,raid=true,mode="40",id=3,extended=true},
                    {name="Maraudon",locked=true,seconds=3800,raid=false,total=9,killed=4,id=4},
                    {name="Stratholme: Living",locked=true,seconds=0,raid=false,id=5},
                }
                s.rows[6]=s.rows[4]
                SlashCmdList.FOREVERCOMPLETIONIST(lang=="plPL" and "resety" or "resets")
                local album=a.UI.chronicle.album
                local page=album.panel.page
                eq(album.category,"bosses");assert(album.tabs.bosses:IsVisible())
                eq(s.calls,1);eq(s.reads,0)
                local function has(text) return page.copyText:find(text,1,true) end
                assert(has(L("locks.loading")) and not has(L("locks.empty")))
                assert(not page.headerAction.enabled)
                send("UPDATE_INSTANCE_INFO")
                eq(s.reads,1);eq(s.calls,1);assert(page.headerAction.enabled)
                assert(has(L("locks.active",4)) and has(L("locks.rewards")))
                assert(not has("Already over") and not has(L("locks.partial")))
                assert(has("Maraudon")<has("Onyxia's Lair") and has("Onyxia's Lair")<has("Unknown date"))
                assert(has(L("locks.progress",4,9)) and has(L("locks.unknown")))
                assert(has(L("locks.when",date("%Y-%m-%d  %H:%M",s.now+3800),L("locks.hours",1,3))))
                eq(page.sections[1].kicker.text,L("locks.next"))
                assert(has(L("locks.lifetime",1)) and has(L("boss.kills",1)))
                eq(j.Snapshot(),before);eq(#a.settings.bossJournal.wins,1)
                eq(page.actions[1].caption.text,"Maraudon")
                eq(page.actions[3].caption.text,"Stratholme")
                assert(bounds(page.headerAction,page).x+page.headerAction.width<=bounds(page.back,page).x)
                assert(page.TitleText:GetUnboundedStringWidth()<=page.TitleText:GetWidth())
                assert(page.meta:GetUnboundedStringWidth()<=page.meta:GetWidth())
                page.actions[1].action()
                assert(not page.headerAction:IsShown() and not page.headerAction.scripts.OnUpdate)
                assert(has("Princess Theradras") and not has(L("locks.rewards")))
                send("UPDATE_INSTANCE_INFO");eq(s.reads,1)
                page.previous();eq(s.calls,2);send("UPDATE_INSTANCE_INFO")
                page.previous();eq(page.TitleText.text,L("boss.title"))
                assert(not page.updateLockouts and page.headerMeter:IsVisible())
            end)
        end
    end)

    test("An empty response, missing API, timeout, malformed entries and partial lists are distinct",function()
        lockoutSession("enUS",function(a,send,s,L)
            local request=RequestRaidInfo
            RequestRaidInfo=nil
            a.UI.OpenBossJournal("resets")
            local page=a.UI.chronicle.album.panel.page
            local function has(k) return page.copyText:find(L("locks."..k),1,true) end
            eq(s.calls,0);assert(has("unavailable") and not has("empty"))
            RequestRaidInfo=function() error("unsupported") end
            page.headerAction.action();assert(has("unavailable"))
            RequestRaidInfo=request
            page.headerAction.action();page.headerAction.action();eq(s.calls,1)
            clock=clock+9;page.headerAction.scripts.OnUpdate()
            assert(has("unavailable") and not has("empty") and page.headerAction.enabled)
            send("UPDATE_INSTANCE_INFO");assert(has("empty") and has("rewards"))
            local count=GetNumSavedInstances
            GetNumSavedInstances=function() error("unavailable") end
            send("UPDATE_INSTANCE_INFO");assert(has("unavailable") and not has("empty"))
            GetNumSavedInstances=count
            s.rows={{fail=true},{name="No flag",id=1,seconds=15},{name="",locked=true}}
            send("UPDATE_INSTANCE_INFO");assert(has("partial") and not has("empty"))
            s.rows[4]={name="Uncatalogued",locked=true,seconds=9,total=2,killed=3}
            s.rows[5]={name="Local name",locked=true,seconds=60,raid=false,map=349}
            send("UPDATE_INSTANCE_INFO")
            assert(has("partial") and has("soon") and not has("empty"))
            assert(page.copyText:find(L("locks.confirmed",2),1,true))
            assert(not page.copyText:find(L("locks.progress",3,2),1,true))
            eq(page.actions[1].caption.text,"Maraudon")
            assert(not page.actions[2] or not page.actions[2]:IsVisible())
            eq(a.BossJournal.Snapshot().unique,0)
        end)
    end)

    test("Visible reset countdown updates locally and expiry waits for a new answer, including in combat",function()
        lockoutSession("plPL",function(a,send,s,L)
            s.rows={{name="Molten Core",id=11,locked=true,raid=true,seconds=125}}
            SlashCmdList.FOREVERCOMPLETIONIST("lockouts")
            local page=a.UI.chronicle.album.panel.page
            send("UPDATE_INSTANCE_INFO")
            local function tick(n)
                s.now=s.now+n;clock=clock+n;page.headerAction.scripts.OnUpdate()
            end
            tick(61);eq(s.calls,1);eq(s.reads,1)
            assert(page.copyText:find(L("locks.minutes",1),1,true))
            tick(64);eq(s.calls,2)
            assert(page.copyText:find(L("locks.loading"),1,true) and not page.copyText:find("Molten Core",1,true))
            s.rows={};send("UPDATE_INSTANCE_INFO")
            assert(page.copyText:find(L("locks.empty"),1,true) and not page.headerAction.scripts.OnUpdate)
            inCombat=true;send("UPDATE_INSTANCE_INFO");eq(s.reads,2)
            inCombat=false;send("PLAYER_REGEN_ENABLED");eq(s.calls,3)
            send("UPDATE_INSTANCE_INFO");eq(s.reads,3)
            a.UI.chronicle:Hide();send("UPDATE_INSTANCE_INFO");eq(s.reads,3)
            eq(#a.settings.bossJournal.wins,0)
        end)
    end)

    test("The lockout shortcut leaves all five tabs intact and restores filters, search and pages",function()
        for _,lang in ipairs({"enUS","plPL"}) do
            lockoutSession(lang,function(a,send,s,L)
                a.UI.OpenBossJournal()
                local page=a.UI.chronicle.album.panel.page
                for _,index in ipairs({1,2,3,4,5}) do
                    page.navigation[index].action()
                    local button=page.headerAction
                    assert(button:IsVisible() and button.enabled and button.text==L("locks.button"))
                    assert(bounds(button,page).x>bounds(page.TitleText,page).x+page.TitleText:GetUnboundedStringWidth())
                    if page.headerFilter and page.headerFilter:IsVisible() then
                        assert(bounds(button,page).x+button.width<=bounds(page.headerFilter,page).x)
                    end
                    button.action();send("UPDATE_INSTANCE_INFO")
                    assert(not page.navigation[1]:IsVisible() and not page.cardSearch:IsVisible())
                    page.previous();assert(page.navigation[index].selected:IsVisible())
                end
                page.navigation[2].action()
                page.headerFilter.check.captionButton.scripts.OnClick()
                page.cardSearch:SetText("Maraudon");page.cardSearch.scripts.OnTextChanged(page.cardSearch,true)
                page.headerAction.action();page.previous()
                eq(page.cardSearch:GetText(),"Maraudon");assert(page.headerFilter.check:GetChecked())
                page.cardSearch:SetText("");page.cardSearch.scripts.OnTextChanged(page.cardSearch,true)
                page.navigation[4].action();page.pageAfter.scripts.OnClick()
                local first=page.actions[1].caption.text
                page.headerAction.action();page.previous()
                eq(page.actions[1].caption.text,first);assert(page.pageNumber.text:find("2 /",1,true))
                local text=page.copyText
                send("UPDATE_INSTANCE_INFO");eq(page.copyText,text)
            end)
        end
    end)

    test("Lockouts are read on demand, survive refresh in a long list and never leak into a reload",function()
        local w,h=UIParent:GetWidth(),UIParent:GetHeight()
        UIParent:SetSize(1024,768)
        lockoutSession("plPL",function(a,send,s,L)
            for i=1,20 do
                s.rows[i]={name="Long dungeon "..i,id=i,raid=false,seconds=120*i,locked=true}
            end
            inCombat=true;SlashCmdList.FOREVERCOMPLETIONIST("resety");eq(s.calls,0);inCombat=false
            a.UI.OpenBossJournal("resets")
            local page=a.UI.chronicle.album.panel.page
            send("UPDATE_INSTANCE_INFO")
            assert(page.scroll:GetVerticalScrollRange()>150)
            page.scroll:SetVerticalScroll(150)
            page.headerAction.action();send("UPDATE_INSTANCE_INFO")
            eq(page.scroll:GetVerticalScroll(),150)
            assert(page.copyText:find("Long dungeon 20",1,true))
            eq(a.settings.lockouts,nil);eq(KronikaAzerothPreferences.lockouts,nil)
            eq(#a.settings.bossJournal.wins,0)
            a.UI.chronicle:Hide()
            local fresh,notify=freshSession(a.settings)
            notify("PLAYER_LOGIN");drain()
            s.rows={}
            fresh.UI.OpenBossJournal("resets")
            local after=fresh.UI.chronicle.album.panel.page
            assert(not after.copyText:find("Long dungeon",1,true))
            notify("UPDATE_INSTANCE_INFO")
            assert(after.copyText:find(L("locks.empty"),1,true))
            assert(not after.copyText:find("Long dungeon",1,true))
        end)
        UIParent:SetSize(w,h)
    end)

    test("Boss journal imports only this character's dated FDJ credits, one per encounter per run",function()
        local oldTime, oldFDJ, account = time, ForeverDungeonJournalCharacterDB, ForeverDungeonJournalDB
        local ns=ForeverDungeonJournal_NS
        ForeverDungeonJournal_NS={DB={Uldaman={bosses={{name="Hidden add",runLogHidden=true}}}}}
        time=function() return 1800000000 end
        local first={dungeon="Uldaman",kills={
            {b="The Lost Dwarves",t=1700000000,loot={{name="Private"}}},
            {b="The Lost Dwarves",t=1700000010},{b="The Lost Dwarves",t=1700000012},
            {m="Trash",t=1700000045},{b="Archaedas",t=1700000060},
            {b="Hidden add",t=1700000013},{b="Inferred partner",c=1,t=1700000013},
            {b="Unknown"},{b="",t=1720000000},{b="Future",t=1800000001},false}}
        ForeverDungeonJournalDB={bossEvents={{name="Never import",last=1730000000}}}
        ForeverDungeonJournalCharacterDB={runLog={runs={first, first,
            {dungeon="Uldaman",kills={{b="The Lost Dwarves",t=1700001200}}},
            {dungeon="Scarlet Monastery: Library",kills={{b="Arcanist Doan",t=1750000060}}},
            {dungeon="Gnomeregan",kills={{m="Mob",t=1650000010}},finalKill=1650000010},
            {dungeon="Something",kills=false},false}}}
        session(57,function(addon)
            local journal=addon.BossJournal
            local s=journal.Snapshot()
            eq(s.unique,3);eq(s.imported,4);eq(#s.recent,4)
            eq(addon.settings.achievements.bosses_1,0)
            eq(addon.Achievements.Read().byID.bosses_25.done,3)
            eq(s.recent[1].instance,"Scarlet Monastery");eq(s.recent[1].wing,"Scarlet Monastery: Library")
            eq(s.byName.Gnomeregan.count,0)
            eq(s.byName.Uldaman.count,3)
            local wins=s.byName.Uldaman.byName["The Lost Dwarves"].wins
            eq(#wins,2);eq(wins[2].t,1700000012);eq(wins[2].loot,nil)
            eq(first.kills[1].loot[1].name,"Private")
            journal.Start();eq(#journal.Snapshot().recent,4)
            ForeverDungeonJournalCharacterDB=nil
            local previous=addon.settings
            addon.settings={}
            journal.Start();eq(#journal.Snapshot().recent,0)
            addon.settings=previous
            journal.Start();eq(#journal.Snapshot().recent,4)
        end)
        time,ForeverDungeonJournalCharacterDB,ForeverDungeonJournalDB=oldTime,oldFDJ,account
        ForeverDungeonJournal_NS=ns
    end)

    test("Boss journal rejects wipes and world kills, merges both event orders and survives reloads without FDJ",function()
        local oldTime,info,fdj,ns=time,GetInstanceInfo,ForeverDungeonJournalCharacterDB,ForeverDungeonJournal_NS
        local stamp=1800000000
        time=function() return stamp end
        ForeverDungeonJournalCharacterDB,ForeverDungeonJournal_NS=nil,nil
        session(57,function(addon,send)
            local name,kind,map="Elwynn Forest","none",0
            GetInstanceInfo=function() return name,kind,1,"",5,nil,nil,map end
            send("BOSS_KILL",1,"World")
            name,kind,map="Localized","party",70
            send("ENCOUNTER_END",5,"Archaedas",1,5,0)
            send("PARTY_KILL",nil,"Creature-0-0-0-0-1-0000")
            local j=addon.BossJournal
            eq(#j.Snapshot().recent,0)
            local awards=addon.settings.achievements
            eq(awards.bosses_1,nil)
            local alerts=0
            addon.Celebrations.Achievement=function(_,_,points)
                alerts=alerts+1;eq(points,alerts==1 and 5 or 15)
            end
            send("BOSS_KILL",5,"Archaedas")
            eq(awards.bosses_1,stamp);eq(alerts,1)
            stamp=stamp+1
            j.Start()
            send("ENCOUNTER_END",5,"Another locale",1,5,1)
            eq(#j.Snapshot().recent,1)
            stamp=stamp+500
            send("ENCOUNTER_END",5,"Archaedas",1,5,1)
            send("BOSS_KILL",5,"Archaedas")
            eq(j.Snapshot().byName.Uldaman.count,2)
            name,kind,map="Onyxia's Lair","raid",249
            send("ENCOUNTER_END",6,"Onyxia",1,40,true)
            send("BOSS_KILL",6,"Onyxia")
            eq(j.Snapshot().raids[1].name,name);eq(j.Snapshot().raids[1].count,1)
            eq(j.Snapshot().unique,2)
            name,kind,map="New instance","party",50000
            send("BOSS_KILL",5,"Archaedas")
            eq(j.Snapshot().unique,3)
            eq(alerts,2);eq(awards.raidBoss_1,stamp);eq(awards.clears_1,nil)
            eq(addon.Achievements.Read().byID.bosses_25.done,2)
            ForeverDungeonJournalCharacterDB={runLog={runs={{dungeon="Uldaman",kills={
                {b="Archaedas",t=1800000000},{b="Archaedas",t=1800000501},{b="Revelosh",t=1790000000}}}}}}
            j.Start()
            eq(j.Snapshot().imported,1);eq(#j.Snapshot().recent,5)
            name,kind,map="Alcaz Prison","party",2994
            ForeverDungeonJournal_NS={RUNLOG_ENCOUNTERS={[3403]={"Alcaz Prison","Overseer Wrex"}}}
            send("BOSS_KILL",3403,"Localized")
            eq(j.Snapshot().byName[name].bosses[1].name,"Overseer Wrex")
            GetInstanceInfo=info
        end)
        time,GetInstanceInfo,ForeverDungeonJournalCharacterDB,ForeverDungeonJournal_NS=oldTime,info,fdj,ns
    end)

    test("Boss journal keeps optional dungeon and raid catalogs separate from personal victories",function()
        local ns,info,fdj,clock=ForeverDungeonJournal_NS,GetInstanceInfo,ForeverDungeonJournalCharacterDB,time
        time=function() return 1800000000 end
        ForeverDungeonJournalCharacterDB=nil
        ForeverDungeonJournal_NS={
            DB={
                ["Scarlet Monastery: Library"]={bosses={{name="Arcanist Doan",aliases={"Doan"}},
                    {name="Houndmaster Loksey"},{name="Hidden",runLogHidden=true}}},
                ["Scarlet Monastery: Armory"]={bosses={{name="Herod"},{name="Herod"}}}
            },
            RAIDS={{page="Barrow Deeps",bosses={"Before","After"}}}
        }
        session(57,function(addon,send)
            local j=addon.BossJournal
            GetInstanceInfo=function() return "Scarlet Monastery","party",1,"",5,nil,nil,189 end
            send("BOSS_KILL",1,"Doan")
            local names=j.Unrecorded(j.Snapshot().byName["Scarlet Monastery"])
            eq(table.concat(names,", "),"Houndmaster Loksey, Herod")
            GetInstanceInfo=function() return "Barrow Deeps","raid",1,"",10 end
            send("BOSS_KILL",2,"Before")
            local raid=j.Snapshot().byName["The Barrow Deeps"]
            eq(table.concat(j.Unrecorded(raid)),"After");eq(raid.count,1)
            eq(j.Snapshot().unique,2)
            GetInstanceInfo=info
            addon.UI.OpenBossJournal()
            local page=addon.UI.chronicle.album.panel.page
            page.navigation[3].action()
            page.actions[1].action()
            assert(page.copyText:find("After",1,true))
            ForeverDungeonJournal_NS=nil
            eq(#j.Unrecorded(raid),0);eq(raid.count,1)
            addon.UI.chronicle:Hide()
        end)
        ForeverDungeonJournal_NS,GetInstanceInfo,ForeverDungeonJournalCharacterDB,time=ns,info,fdj,clock
    end)

    test("Boss journal counts each catalog encounter once across aliases, optional entries, new wins and reloads",function()
        local ns,info,fdj,clock=ForeverDungeonJournal_NS,GetInstanceInfo,ForeverDungeonJournalCharacterDB,time
        local now=1800000000
        time=function() return now end
        ForeverDungeonJournal_NS={DB={Uldaman={bosses={{name="Bonus boss"},{name="Olaf"}}}}}
        ForeverDungeonJournalCharacterDB={runLog={runs={
            {dungeon="Uldaman",kills={{b="Baelog",t=1700000000},{b="Outside",t=1700000050}}},
            {dungeon="Uldaman",kills={{b="The Lost Dwarves",t=1700010000}}},
            {dungeon="Other dungeon",kills={{b="Archaedas",t=1700020000}}},
        }}}
        session(57,function(addon,send)
            local journal=addon.BossJournal
            local function check(done,totalWins)
                local s=journal.Snapshot()
                eq(s.progress.recent.total,315);eq(s.progress.recent.done,done)
                eq(s.progress.recent.count,totalWins);eq(#s.recent,totalWins)
                eq(s.progress.dungeons.total,292);eq(s.progress.dungeons.done,done)
                eq(s.progress.raids.total,23);eq(s.progress.raids.done,0)
                eq(s.byName.Uldaman.total,8);eq(s.byName.Uldaman.done,done)
                eq(s.byName["Other dungeon"].total,0)
                eq(s.byName["Other dungeon"].done,0)
                return s.byName.Uldaman
            end
            local zone=check(1,4)
            eq(#zone.bosses,2);eq(#zone.byName["The Lost Dwarves"].wins,2)
            eq(addon.settings.bossJournal.wins[1].boss,"Baelog")
            GetInstanceInfo=function() return "Uldaman","party",1,"",5,nil,nil,70 end
            send("BOSS_KILL",123,"Olaf")
            send("ENCOUNTER_END",124,"The Lost Dwarves",1,5,1)
            check(1,5)
            now=now+120
            send("BOSS_KILL",234,"Archaedas")
            check(2,6)
            addon.UI.OpenBossJournal()
            local host=addon.UI.chronicle.album.panel
            addon.UI.ShowBossRecords(host,true,"Uldaman",function() end)
            eq(host.page.headerMeter.value,.25)
            eq(host.page.actions[2].caption.text,"The Lost Dwarves")
            host.page.actions[2].action()
            assert(host.page.copyText:find(addon.Locale.Text("boss.kills",3),1,true))
            host.page.previous()
            addon.UI.ShowBossRecords(host,true,"Other dungeon",function() end)
            assert(not host.page.headerMeter:IsVisible())
            ForeverDungeonJournal_NS=nil
            journal.Start();check(2,6)
            for i,boss in ipairs(addon.BossData.Uldaman) do
                now=now+120
                send("BOSS_KILL",100+i,boss[1])
            end
            check(8,14)
            addon.UI.ShowBossRecords(host,true,"Uldaman",function() end)
            eq(host.page.headerMeter.value,1)
            eq(host.page.headerMeter.barColor[2],.68)
        end)
        ForeverDungeonJournal_NS,GetInstanceInfo,ForeverDungeonJournalCharacterDB,time=ns,info,fdj,clock
    end)

    test("Boss journal fits both languages, pages history, keeps the album menu and returns to dungeon and raid plans",function()
        local oldTime, info, fdj = time, GetInstanceInfo, ForeverDungeonJournalCharacterDB
        time=function() return 1800000000 end
        for _,lang in ipairs({"plPL","enUS"}) do
            local runs={}
            for i=1,10 do runs[i]={dungeon="Maraudon",kills={{b="Princess Theradras",t=1710000000+i*500}}} end
            ForeverDungeonJournalCharacterDB={runLog={runs=runs}}
            session(57,function(addon,send)
                local ui,L=addon.UI,addon.Locale.Text
                ui.ShowCompact("dungeons")
                local shortcut=ui.instanceTabs[3]
                assert(shortcut:IsVisible() and shortcut.width>=shortcut.caption:GetUnboundedStringWidth()+26)
                shortcut.scripts.OnClick()
                local f=ui.chronicle
                local a=f.album
                local card=a.panel.page
                local function has(text) assert(card.copyText:find(text,1,true),text.." missing in "..card.copyText) end
                eq(a.category,"bosses");assert(a.tabs.bosses:IsVisible())
                local tab=bounds(a.tabs.bosses,f)
                assert(tab.y>bounds(a.tabs.raids,f).y+bounds(a.tabs.raids,f).h)
                assert(tab.y+tab.h<bounds(a.zoneMap,f).y)
                has(L("boss.progress", L("boss.fraction",1,315,"<1"),314,10));has("Forever Dungeon Journal")
                assert(card.headerMeter:IsVisible() and math.abs(card.headerMeter.value-1/315)<1e-8)
                assert(bounds(card.headerMeter,card).y>=bounds(card.meta,card).y+card.meta:GetHeight())
                assert(bounds(card.headerMeter,card).y+card.headerMeter:GetHeight()<bounds(card.navigation[1],card).y)
                card.pageAfter.scripts.OnClick()
                eq(card.pageNumber.text,"2 / 2")
                card.actions[1].action();has(L("boss.first",date()));has("Princess Theradras")
                assert(not card.headerMeter:IsVisible())
                card.previous();eq(card.pageNumber.text,"2 / 2")
                card.navigation[2].action()
                has(L("boss.progress",L("boss.fraction",1,292,"<1"),291,10))
                eq(card.actions[1].caption.text,"Maraudon")
                local row=card.actions[1]
                assert(row.tally:IsVisible() and math.abs(row.tally.bar.value-1/9)<1e-8)
                eq(row.tally.count.text,L("boss.fraction",1,9,11))
                local right=bounds(row.tally,row).x
                assert(bounds(row.caption,row).x+row.caption:GetWidth()<right)
                assert(bounds(row.subline,row).x+row.subline:GetWidth()<right)
                card.actions[1].action();has("Princess Theradras")
                assert(not row.tally:IsVisible())
                has(L("boss.progress", L("boss.fraction",1,9,11),8,10))
                card.actions[1].action();has(L("boss.kills",10))
                card.previous();card.previous()
                card.navigation[3].action()
                has("Onyxia's Lair");has(L("boss.noRecords"))
                has(L("boss.progress",L("boss.fraction",0,23,0),23,0))
                eq(card.headerMeter.value,0)
                GetInstanceInfo=function() return "Onyxia's Lair","raid",1,"",40,nil,nil,249 end
                inCombat=true
                send("BOSS_KILL",1084,"Onyxia")
                eq(addon.BossJournal.Snapshot().unique,2)
                has(L("boss.progress",L("boss.fraction",0,23,0),23,0))
                inCombat=false;send("PLAYER_REGEN_ENABLED")
                has(L("boss.progress",L("boss.fraction",1,23,4),22,1));eq(card.actions[1].caption.text,"Onyxia's Lair")
                eq(card.actions[1].tally.bar.value,1)
                eq(card.actions[1].tally.bar.barColor[2],.68)
                eq(card.actions[1].tally.count.text,L("boss.fraction",1,1,100))
                GetInstanceInfo=info
                ui.OpenRaids("onyxia")
                assert(not card.headerMeter:IsVisible() and not card.actions[1].tally:IsVisible())
                local link
                for _,b in ipairs(card.actions) do
                    if b:IsVisible() and b.caption.text==L("boss.title") then link=b end
                end
                assert(link);link.action();has("Onyxia")
                eq(a.category,"raids")
                a.tabs.bosses.scripts.OnClick();has("Princess Theradras")
                ui.OpenRaids("onyxia")
                link.action()
                card.previous();has("Drakefire Amulet")
                a.tabs.bosses.scripts.OnClick();has("Princess Theradras")
                a.tabs.dungeons.scripts.OnClick();assert(a.list:IsVisible() and not card:IsVisible())
                SlashCmdList.FOREVERCOMPLETIONIST(lang=="plPL" and "bossowie" or "bosses")
                has(L("boss.progress",L("boss.fraction",2,315,"<1"),313,11))
                f:Hide()
                ui.OpenDungeonPlan({zoneID=2100,zoneName="Maraudon",rows={},total=0,done=0},nil,{phase="prepare"})
                card=ui.questCard
                card.navigation[4].action();has("Princess Theradras")
                has(L("boss.progress",L("boss.fraction",1,9,11),8,10))
                card.previous();eq(card.dungeonRun.phase,"prepare")
                assert(not card.headerMeter:IsVisible())
                card:Hide()
                for _,q in ipairs({{644,"Prince Galen"},{2937,"Gadrin's Parchment"},{656,"Scroll of Myzrael"}}) do
                    assert(addon.Locale.Content("quests",q[1],addon.QuestLore[q[1]]).tip:find(q[2],1,true))
                end
            end,lang)
        end
        time,GetInstanceInfo,ForeverDungeonJournalCharacterDB=oldTime,info,fdj
    end)

    test("Boss portraits, preview controls and unseen encounters work in both languages without an external journal",function()
        local portrait,fdj,info,oldTime=SetPortraitTextureFromCreatureDisplayID,ForeverDungeonJournalCharacterDB,GetInstanceInfo,time
        ForeverDungeonJournalCharacterDB=nil
        time=function() return 1800000000 end
        GetInstanceInfo=function() return "Maraudon","party",1,"",5,nil,nil,349 end
        for _,lang in ipairs({"plPL","enUS"}) do
            SetPortraitTextureFromCreatureDisplayID=function(icon,id) icon:SetTexture(id) end
            session(57,function(addon,send)
                local ui,L=addon.UI,addon.Locale.Text
                local zones,count,stories=0,0,0
                for name,rows in pairs(addon.BossData) do
                    local setting="boss.setting."..name
                    assert(L(setting)~=setting and #L(setting)>30,setting)
                    assert(addon.BossJournal.Snapshot().byName[name],name)
                    zones=zones+1
                    local seen={}
                    for _,row in ipairs(rows) do
                        local id=row[1]:lower():gsub("’",""):gsub("[%s%p]","")
                        assert(not seen[id] and ((row.item and row.item>0) or (row[2]>0 and row[3]>0)),row[1])
                        seen[id]=true
                        count=count+1
                        local story="boss.story."..(row.story or row[2])
                        if L(story)~=story then stories=stories+1 end
                    end
                end
                eq(zones,31);eq(count,315);assert(stories>=190)
                ui.OpenBossJournal()
                local host=ui.chronicle.album.panel
                local page=host.page
                for name,rows in pairs(addon.BossData) do
                    ui.ShowBossRecords(host,true,name,function() end)
                    local catalog={}
                    for _,row in ipairs(rows) do catalog[row[1]]=row end
                    for i=1,#rows do
                        local n=(i-1)%8+1
                        if n==1 and i>1 then page.pageAfter.scripts.OnClick() end
                        local button=page.actions[n]
                        local row=catalog[button.caption.text]
                        assert(row and button:IsVisible() and button.bossBadge:IsVisible(),name.." / "..button.caption.text)
                        catalog[row[1]]=nil
                        button.action()
                        local profile=page.bossProfile
                        assert(profile:IsVisible() and not profile.body.text:find("boss.",1,true),row[1])
                        assert(profile.body:GetStringHeight()+profile.heading:GetStringHeight()+50<=profile:GetHeight(),row[1])
                        if row[3] then eq(profile.preview.model.displayID,row[3]) end
                        page.previous()
                    end
                    eq(next(catalog),nil)
                end
                eq(addon.BossJournal.Snapshot().unique,0)
                send("BOSS_KILL",123,"Princess Theradras")
                ui.OpenBossJournal()
                local a=ui.chronicle.album
                local card=a.panel.page
                eq(card.actions[1].bossBadge.art.portraitDisplay,12292)
                card.actions[1].action()
                local pane=card.bossProfile
                local preview=pane.preview
                local model=preview.model
                assert(pane:IsVisible() and preview.icon:IsVisible())
                eq(pane.body.text,L("boss.story.12201"))
                assert(card.copyText:find(pane.body.text,1,true))
                eq(model.displayID,12292)
                model.scripts.OnModelLoaded(model)
                assert(not preview.icon:IsVisible() and preview.hint:IsVisible())
                local scale=model.cameraScale
                model.scripts.OnMouseWheel(model,1)
                assert(model.cameraScale<scale)
                card.previous();assert(not pane:IsVisible())
                ui.ShowBossRecords(a.panel,true,"Sunken Temple",function() end)
                assert(card.actions[1].bossBadge:IsVisible())
                card.pageAfter.scripts.OnClick()
                local shade
                for _,b in ipairs(card.actions) do
                    if b:IsVisible() and b.caption.text=="Shade of Eranikus" then shade=b end
                end
                assert(shade);shade.action()
                eq(model.displayID,7806);eq(pane.body.text,L("boss.story.5709"))
                assert(card.copyText:find(L("boss.noRecords"),1,true))
                eq(addon.BossJournal.Snapshot().unique,1)
                ui.ShowBossRecords(a.panel,true,"Ruins of Lordaeron",function() end)
                for _,b in ipairs(card.actions) do
                    if b:IsVisible() and b.caption.text=="Lordaeron Captain" then b.action();break end
                end
                eq(pane.body.text,L("boss.story.captain"))
                assert(not model:IsVisible() and preview.icon:IsVisible() and not preview.hint:IsVisible())
                ui.ShowBossRecords(a.panel,true,"Hall of Thanes",function() end)
                for _,b in ipairs(card.actions) do
                    if b:IsVisible() and b.caption.text=="Plunder" then b.action();break end
                end
                eq(pane.body.text,L("boss.setting.Hall of Thanes"))
                assert(model:IsVisible() and model.displayID==142840)
                ui.ShowBossRecords(a.panel,true,"Sunken Temple",function() end)
                card.pageAfter.scripts.OnClick()
                SetPortraitTextureFromCreatureDisplayID=nil
                card.pageBefore.scripts.OnClick();card.pageAfter.scripts.OnClick()
                eq(card.pageNumber.text,"2 / 2")
                assert(not card.actions[1].bossBadge:IsVisible() and card.actions[1].visualIcon:IsVisible())
                ui.ShowBossRecords(a.panel,true,"Onyxia's Lair",function() end)
                model.SetDisplayInfo=function() error("display unavailable") end
                model.SetCreature=function() error("creature unavailable") end
                card.actions[1].action()
                assert(not model:IsVisible() and preview.icon:IsVisible() and not preview.hint:IsVisible())
                eq(addon.BossJournal.Snapshot().unique,1)
            end,lang)
        end
        SetPortraitTextureFromCreatureDisplayID,ForeverDungeonJournalCharacterDB,GetInstanceInfo,time=portrait,fdj,info,oldTime
    end)

    test("Boss journal filters missing encounters, keeps full totals and updates on the last kill",function()
        local ns,info,fdj,clock=ForeverDungeonJournal_NS,GetInstanceInfo,ForeverDungeonJournalCharacterDB,time
        time=function() return 1800000000 end
        ForeverDungeonJournal_NS={DB={Uldaman={bosses={{name="Bonus boss"},{name="Olaf"}}}}}
        ForeverDungeonJournalCharacterDB=nil
        for _,lang in ipairs({"plPL","enUS"}) do
            session(57,function(addon,send)
                local j,ui,L=addon.BossJournal,addon.UI,addon.Locale.Text
                local prefs=KronikaAzerothPreferences
                local old=prefs.onlyMissingBosses
                prefs.onlyMissingBosses=nil
                local wins=addon.settings.bossJournal.wins
                local function win(zone,name)
                    wins[#wins+1]={instance=zone,boss=name,t=1700000000+#wins*300}
                end
                for _,row in ipairs(addon.BossData.Uldaman) do
                    win("Uldaman",row[1]=="The Lost Dwarves" and "Olaf" or row[1])
                end
                for _,row in ipairs(addon.BossData.Maraudon) do
                    if row[1]~="Meshlok the Harvester" then win("Maraudon",row[1]) end
                end
                j.Start()
                local s=j.Snapshot()
                eq(#j.Missing(s),299);eq(#j.Missing(s,s.byName.Uldaman),0)
                ui.OpenBossJournal()
                local page=ui.chronicle.album.panel.page
                eq(page.navigation[4].caption.text,L("boss.missing",299))
                page.navigation[4].action()
                eq(page.actions[1].caption.text,"Meshlok the Harvester")
                assert(page.actions[1].subline.text:find("Maraudon",1,true))
                page.pageAfter.scripts.OnClick()
                local first=page.actions[1].caption.text
                page.actions[1].action();page.previous()
                eq(page.pageNumber.text,"2 / 38");eq(page.actions[1].caption.text,first)
                page.navigation[2].action()
                eq(page.actions[2].caption.text,"Uldaman")
                local c=page.headerFilter.check
                assert(not c:GetChecked())
                c.captionButton.scripts.OnClick()
                assert(c:GetChecked() and prefs.onlyMissingBosses)
                eq(page.actions[1].caption.text,"Maraudon")
                assert(not page.copyText:find("Uldaman",1,true))
                page.actions[1].action()
                eq(page.actions[1].caption.text,"Meshlok the Harvester")
                assert(not page.actions[2]:IsVisible() and not page.pageAfter:IsVisible())
                assert(math.abs(page.headerMeter.value-8/9)<1e-8)
                local filter=bounds(page.headerFilter,page)
                assert(filter.x+filter.w<=bounds(page.back,page).x)
                page.actions[1].action();assert(not page.headerFilter:IsVisible())
                page.previous();assert(c:GetChecked() and page.headerFilter:IsVisible())
                GetInstanceInfo=function() return "Maraudon","party",1,"",5,nil,nil,349 end
                send("BOSS_KILL",123,"Meshlok the Harvester")
                GetInstanceInfo=info
                assert(page.copyText:find(L("boss.complete"),1,true))
                eq(page.headerMeter.value,1)
                page.previous()
                assert(not page.copyText:find("Maraudon",1,true))
                eq(page.navigation[4].caption.text,L("boss.missing",298))
                page.navigation[3].action();assert(c:GetChecked())
                ui.chronicle:Hide()
                ui.OpenDungeonPlan({zoneID=2100,zoneName="Maraudon",rows={},total=0,done=0},nil,{phase="prepare"})
                local standalone=ui.questCard
                standalone.navigation[4].action()
                local check=standalone.headerFilter.check
                assert(check:GetChecked() and standalone.copyText:find(L("boss.complete"),1,true))
                check:SetChecked(false);check.scripts.OnClick(check)
                assert(standalone.pageAfter:IsVisible() and not prefs.onlyMissingBosses)
                standalone.previous();assert(not standalone.headerFilter:IsVisible())
                standalone:Hide()
                for _,row in ipairs(j.Missing(j.Snapshot())) do win(row.instance,row.name) end
                j.Start()
                ui.OpenBossJournal();page.navigation[4].action()
                eq(page.navigation[4].caption.text,L("boss.missing",0))
                assert(page.copyText:find(L("boss.completeAll"),1,true))
                eq(page.headerMeter.value,1)
                prefs.onlyMissingBosses=old
            end,lang)
        end
        ForeverDungeonJournal_NS,GetInstanceInfo,ForeverDungeonJournalCharacterDB,time=ns,info,fdj,clock
    end)

    test("Boss journal searches every encounter, preserves context and clears the shared card field",function()
        local ns,info,fdj,clock=ForeverDungeonJournal_NS,GetInstanceInfo,ForeverDungeonJournalCharacterDB,time
        local now=1800000000
        time=function() return now end
        ForeverDungeonJournal_NS,ForeverDungeonJournalCharacterDB=nil,nil
        for _,lang in ipairs({"plPL","enUS"}) do
            session(57,function(addon,send)
                local j,ui,L=addon.BossJournal,addon.UI,addon.Locale.Text
                local prefs=KronikaAzerothPreferences
                local old=prefs.onlyMissingBosses
                prefs.onlyMissingBosses=nil
                ui.OpenBossJournal()
                local page=ui.chronicle.album.panel.page
                local field=page.cardSearch
                local function typeQuery(value)
                    field:SetFocus()
                    field:SetText(value)
                    field.scripts.OnTextChanged(field,true)
                    assert(field.focus and field:IsVisible())
                    eq(field:GetText(),value)
                end
                local tab,bar,list=bounds(page.navigation[1],page),bounds(field,page),bounds(page.scroll,page)
                assert(bar.y>tab.y+tab.h and bar.y+bar.h<list.y)
                assert(bar.x==list.x and bar.w==list.w)
                assert(field.hint:IsVisible() and not field.clear:IsVisible())
                eq(field.hint.text,L("boss.search"))
                for _,term in ipairs({"ST","Sunken Temple","The Temple of Atal'Hakkar","Atal’Hakkar"}) do
                    typeQuery(term)
                    assert(page.actions[1].subline.text:find("Sunken Temple",1,true))
                    eq(field.count.text,L("boss.results",#addon.BossData["Sunken Temple"]))
                end
                local shade,place=j.FindDrop("The Temple of Atal'Hakkar","Shade of Eranikus")
                eq(place,"Sunken Temple");eq(shade.npc,5709)
                typeQuery("  olAF ")
                eq(page.navigation[1].caption.text,L("quest.all"))
                eq(page.actions[1].caption.text,"The Lost Dwarves")
                eq(field.count.text,L("boss.results",1))
                eq(j.Snapshot().unique,0)
                typeQuery("upper blackrock Drakk")
                eq(page.actions[1].caption.text,"General Drakkisath")
                typeQuery("Ghamoora")
                eq(page.actions[1].caption.text,"Ghamoo-ra")
                typeQuery("#12237")
                eq(page.actions[1].caption.text,"Meshlok the Harvester")
                assert(page.actions[1].subline.text:find("Maraudon",1,true))
                typeQuery("Maraudon")
                eq(field.count.text,L("boss.results",9))
                assert(field.clear:IsVisible() and not field.hint:IsVisible())
                page.pageAfter.scripts.OnClick()
                eq(page.pageNumber.text,"2 / 2")
                local first=page.actions[1].caption.text
                page.actions[1].action()
                assert(not field:IsVisible() and not field.focus)
                page.previous()
                eq(page.pageNumber.text,"2 / 2");eq(page.actions[1].caption.text,first)
                eq(field:GetText(),"Maraudon")
                page.navigation[3].action()
                eq(field.count.text,L("boss.results",0))
                assert(page.copyText:find(L("search.no_matches"),1,true))
                typeQuery("Onyxia")
                eq(page.actions[1].caption.text,"Onyxia")
                page.navigation[2].action()
                eq(field.count.text,L("boss.results",0))
                typeQuery("Princess Theradras")
                eq(page.actions[1].caption.text,"Princess Theradras")
                page.headerFilter.check.captionButton.scripts.OnClick()
                eq(field:GetText(),"Princess Theradras")
                eq(field.count.text,L("boss.results",1))
                GetInstanceInfo=function() return "Maraudon","party",1,"",5,nil,nil,349 end
                send("BOSS_KILL",123,"Princess Theradras")
                now=now+300;send("BOSS_KILL",123,"Princess Theradras")
                GetInstanceInfo=info
                eq(field.count.text,L("boss.results",0))
                assert(page.copyText:find(L("search.no_matches"),1,true))
                assert(not page.copyText:find(L("boss.complete"),1,true))
                page.navigation[4].action()
                eq(field.count.text,L("boss.results",0))
                typeQuery("maraudon")
                eq(field.count.text,L("boss.results",8))
                assert(math.abs(page.headerMeter.value-1/315)<1e-8)
                page.navigation[1].action()
                eq(field.count.text,L("boss.results",9))
                typeQuery("theradras")
                eq(field.count.text,L("boss.results",1))
                assert(page.actions[1].subline.text:find(L("boss.kills",2),1,true))
                typeQuery("%[")
                eq(field.count.text,L("boss.results",0))
                field.scripts.OnEscapePressed(field)
                eq(field:GetText(),"");eq(page.navigation[1].caption.text,L("boss.recent"))
                assert(field.hint:IsVisible() and not field.clear:IsVisible() and not field.focus)
                assert(page.actions[2]:IsVisible())
                ui.chronicle:Hide()
                ui.OpenDungeonPlan({zoneID=2100,zoneName="Maraudon",rows={},total=0,done=0},nil,{phase="prepare"})
                page=ui.questCard
                page.navigation[4].action();field=page.cardSearch
                typeQuery("Onyxia")
                eq(field.count.text,L("boss.results",0))
                typeQuery("mesh")
                eq(page.actions[1].caption.text,"Meshlok the Harvester")
                page.actions[1].action();page.previous()
                eq(field:GetText(),"mesh");assert(page.headerFilter.check:GetChecked())
                field.clear.scripts.OnClick()
                eq(field:GetText(),"");assert(not field.clear:IsVisible())
                page.previous();assert(not field:IsVisible())
                page:Hide()
                prefs.onlyMissingBosses=old
            end,lang)
        end
        ForeverDungeonJournal_NS,GetInstanceInfo,ForeverDungeonJournalCharacterDB,time=ns,info,fdj,clock
    end)

    test("Raid access checks level and carried amulet independently from the Onyxia chain", function()
        session(57,function(addon,send,s)
            local p = addon.RaidPrep
            local function enter(key)
                return p.Entry(key, p.Item(16309), {finished=true})
            end
            assert(not enter("barrow") and not enter("hyjal") and not enter("onyxia"))
            s.level=60
            assert(enter("barrow") and enter("hyjal") and not enter("onyxia"))
            eq(select(2,enter("onyxia")),addon.Locale.Text("raid.check"))
            s.bank[16309]=1
            eq(p.Item(16309).bank,nil)
            send("BANKFRAME_OPENED");send("BANKFRAME_CLOSED")
            eq(select(2,enter("onyxia")),addon.Locale.Text("raid.withdraw"))
            assert(not enter("onyxia"))
            s.bank[16309],s.bags[16309]=0,1
            send("BANKFRAME_OPENED");send("BANKFRAME_CLOSED")
            assert(enter("onyxia"))
            eq(p.Item(16309).bank,0)
        end)
    end)

    test("The inner prison recognizes each shard once and follows consumed quest materials",function()
        session(60,function(addon,send,s)
            local p = addon.RaidPrep
            local function stage(name) eq(p.Prison().step,name) end
            stage("collect");eq(p.Prison().remaining,nil)
            s.rank,s.standing=5,8500
            eq(p.Prison().remaining,500)
            for _,id in ipairs({277172,277175,277174,277178}) do s.bags[id]=2 end
            eq(p.Prison().found,4)
            s.bank[277179]=1
            send("BANKFRAME_OPENED");send("BANKFRAME_CLOSED")
            stage("bankShards");eq(p.Prison().found,4)
            s.bags[277179]=1;stage("combine")
            s.bags={[277154]=1};stage("useGem")
            s.active[96265]=true;stage("deliver")
            s.done[96265],s.bags[277154]=true,nil;stage("forge")
            s.rank,s.standing=6,9000
            eq(p.Prison().remaining,0)
            s.bags[12360]=1;assert(not p.Prison().materials[2].ready)
            s.bags[12360]=2;assert(p.Prison().materials[2].ready)
            s.done[96266]=true;stage("return")
            s.done[97252]=true;stage("locate")
            s.bags[277136]=1;stage("brooch")
            s.bags[277136],s.bank[277136]=nil,1
            send("BANKFRAME_OPENED");send("BANKFRAME_CLOSED")
            stage("bankKey")
        end)
    end)

    test("Raid supplies follow all nine classes, talent changes and a character-specific override",function()
        session(57,function(addon,send,s)
            local p=addon.RaidPrep
            eq(p.Supplies().spec,"enhancement")
            s.points={10,10,0};eq(p.Supplies().spec,"basic")
            addon.settings.raidSpec="tank";eq(p.Supplies().spec,"tank")
            s.class="MAGE";eq(p.Supplies().spec,"basic")
            addon.settings.raidSpec=nil
            for _,class in ipairs({"WARRIOR","PALADIN","HUNTER","ROGUE","PRIEST","SHAMAN","MAGE","WARLOCK","DRUID"}) do
                s.class=class
                for tab=1,3 do
                    s.points={0,0,0};s.points[tab]=30
                    local pack=p.Supplies()
                    eq(pack.spec,pack.options[tab]);assert(#pack.rows>=4)
                    local unique={}
                    for _,row in ipairs(pack.rows) do
                        assert(row.name and not unique[row.id]);unique[row.id]=true
                    end
                    local ony=p.Supplies("onyxia")
                    eq(#ony.rows,#pack.rows+1);eq(ony.rows[#ony.rows].id,13457)
                end
            end
            s.class="SHAMAN";s.points={0,41,10}
            s.bank[13444]=15
            send("BANKFRAME_OPENED");send("BANKFRAME_CLOSED")
            eq(p.Item(13444).bank,15);eq(p.Supplies().ready,0)
            s.bank[13444]=0
            send("BAG_UPDATE_DELAYED");eq(p.Item(13444).bank,15)
            s.bags[13444]=3
            eq(p.Supplies().ready,1)
            local settings=addon.settings
            addon.settings={};eq(p.Item(13444).bank,nil)
            addon.settings=settings
        end)
    end)

    test("Onyxia quest back navigation preserves the raid and scroll in both Chronicle views",function()
        session(57,function(addon,send,s)
            local ui, adapter = addon.UI,addon.Adapter
            adapter.CardQuest=function(id)
                return {id=id,name="Step "..id,level=60,status=id==98325 and "active" or "available"}
            end
            ui.QuestDetails=function(q,previous,context,host,backLabel)
                eq(q.id,98325)
                ui.Cards.Show(q.name,"",{},previous,nil,nil,nil,nil,{host=host,backLabel=backLabel})
            end
            ui.OpenRaids()
            local frame=ui.chronicle
            local album=frame.album
            local function navigate(card)
                assert(card.copyText:find("Step 98325",1,true))
                assert(card.scroll:GetVerticalScrollRange()>80)
                card.scroll:SetVerticalScroll(80)
                card.actions[1].action()
                assert(frame.page:IsVisible() and not album:IsVisible())
                frame.pageBack.scripts.OnClick(frame.pageBack)
                assert(card:IsVisible() and card.copyText:find("Step 98325",1,true))
                eq(card.scroll:GetVerticalScroll(),80)
            end
            album.panel.page.actions[3].action()
            navigate(album.panel.page)
            eq(album.category,"raids")
            addon.settings.chronicleView="character"
            addon.Chronicle.ShowDashboard(frame)
            frame.raid.scripts.OnClick()
            navigate(frame.page)
            frame.pageBack.scripts.OnClick(frame.pageBack)
            assert(frame.dashboard:IsVisible())
            frame:Hide()
        end)
    end)

    test("Instances keeps dungeon filters and shows raid requirements and the selected supplies build in both panels",function()
        for _,lang in ipairs({"plPL","enUS"}) do
            session(57,function(addon,send,s)
                local ui,L=addon.UI,addon.Locale.Text
                local original=addon.Adapter.CardQuest
                addon.Adapter.CardQuest=function(id,...)
                    if id==98325 then return {id=id,name="Blood and Thunder",status="available",level=55} end
                    return original(id,...)
                end
                ui.ShowCompact("dungeons")
                eq(ui.viewTabs[5].caption.text,L("instances.title"))
                ui.dungeonSearch:SetText("Alcaz")
                ui.dungeonSearch.scripts.OnTextChanged(ui.dungeonSearch,true)
                ui.instanceTabs[2].scripts.OnClick()
                local panel=ui.raidPanel
                local rows=panel.rows
                assert(ui.viewTabs[5].selected:IsVisible() and ui.instanceTabs[2].selected:IsVisible())
                assert(not ui.dungeonRows[1]:IsVisible() and not ui.dungeonSearch:IsVisible())
                eq(panel.title.text,L("raid.access",0))
                local edge=0
                for _,b in ipairs(rows) do
                    local r=bounds(b,panel)
                    assert(r.y>=edge and r.y+r.h<=panel.height)
                    assert(b.summary.title.width>=b.summary.title:GetUnboundedStringWidth())
                    edge=r.y+r.h
                end
                assert(rows[3].summary.detail.text:find("Blood and Thunder",1,true))
                assert(rows[4].summary.meta.text:find("Enhancement",1,true))
                eq(rows[4].summary.detail.text,L("raid.chooseSpec"))
                rows[4].scripts.OnClick(rows[4])
                local card=ui.chronicle.album.panel.page
                card.navigation[5].action()
                eq(rows[4].summary.meta.text,"Tank")
                card.previous()
                local box=bounds(card.scroll,card)
                local supplies=bounds(card.actions[4],card.content)
                assert(supplies.y+supplies.h<=box.h,"supplies below the fold")
                assert(card.actions[4].summary:IsVisible() and card.actions[4].summary.meter:IsVisible())
                card.actions[3].action()
                assert(not card.actions[1].summary:IsShown())
                ui.chronicle:Hide()
                s.bags[13446]=1; send("BAG_UPDATE_DELAYED")
                assert(rows[4].summary.meter.value>0)
                ui.instanceTabs[1].scripts.OnClick()
                eq(ui.dungeonSearch:GetText(),"Alcaz")
                assert(ui.dungeonSearch:IsVisible() and not panel:IsVisible())
                eq(ui.dungeonRows[1].area,16620)
            end,lang)
        end
    end)

    test("Raid pages stay inside the Chronicle and refresh after combat without changing quest progress",function()
        for _,lang in ipairs({"plPL","enUS"}) do
            session(57,function(addon,send,s)
                local ui,L=addon.UI,addon.Locale.Text
                local total=ui.summary.total
                local run=SlashCmdList.FOREVERCOMPLETIONIST
                local oldPrint=print
                local message
                print=function(text) message=text end
                inCombat=true;run("raids");inCombat=false;print=oldPrint
                eq(message,addon.displayName.." · "..L("raid.combat"))
                assert(not ui.ChronicleVisible())
                run(lang=="plPL" and "rajdy" or "raids")
                local frame=ui.chronicle
                local a=frame.album
                local card=a.panel.page
                local function has(text) assert(card.copyText:find(text,1,true),text.." missing in "..card.copyText) end
                assert(card:IsVisible() and a.tabs.raids:IsVisible() and not a.tabs.raids.enabled)
                eq(a.category,"raids")
                local guide, menu, tab = bounds(a.guide,frame), bounds(a.guide.parent,frame), bounds(a.tabs.raids,frame)
                assert(guide.y+guide.h<=menu.y+menu.h)
                assert(tab.y+tab.h<bounds(a.zoneMap,frame).y)
                has(L("raid.access",0))
                s.level=60;send("PLAYER_LEVEL_UP");drain()
                has(L("raid.access",2))
                inCombat=true;s.bags[16309]=1
                send("BAG_UPDATE_DELAYED");drain();has(L("raid.access",2))
                inCombat=false;send("PLAYER_REGEN_ENABLED");drain()
                has(L("raid.access",3))
                card.actions[1].action();has("Brooch of the Wardens")
                card.actions[1].action();eq(s.point.map,2482);eq(s.point.x,70.1)
                card.actions[2].action();eq(s.point.map,1452);eq(s.point.x,49.8)
                s.bags[277172]=1;send("BAG_UPDATE_DELAYED");has(L("raid.shards",1))
                card.previous();card.actions[2].action();has("Jereman")
                card.actions[1].action();eq(s.point.map,2482);eq(s.point.x,85.3)
                card.previous();card.actions[3].action();has("Drakefire Amulet")
                card.actions[1].action();eq(s.point.map,1445);eq(s.point.x,52.9)
                card.actions[2].action();has("Greater Fire Protection Potion");has("Enhancement")
                for i=1,5 do
                    local t=card.navigation[i]
                    assert(t:IsVisible() and t.width>=t.caption:GetUnboundedStringWidth()+28)
                end
                card.navigation[5].action();eq(addon.settings.raidSpec,"tank")
                send("SPELLS_CHANGED");has("Tank")
                card.navigation[1].action();eq(addon.settings.raidSpec,nil)
                card.previous();has("Drakefire Amulet")
                a.tabs.reputations.scripts.OnClick()
                assert(card.refreshReputations and not card.refreshRaids)
                a.tabs.raids.scripts.OnClick();has(L("raid.access",3))
                a.tabs.dungeons.scripts.OnClick()
                assert(not card:IsVisible() and a.list:IsVisible())
                frame:Hide()
                ui.ShowCompact("dungeons")
                ui.instanceTabs[2].scripts.OnClick()
                assert(ui.raidPanel:IsVisible() and not ui.dungeonSearch:IsVisible() and not frame:IsVisible())
                ui.raidPanel.rows[1].scripts.OnClick(ui.raidPanel.rows[1])
                eq(a.category,"raids");assert(card:IsVisible())
                has("Brooch of the Wardens")
                eq(ui.summary.total,total)
                frame:Hide()
            end,lang)
        end
    end)
end

do
    local function session(language, run)
        local oldSettings, oldPrefs = KronikaHordySettings, KronikaAzerothPreferences
        local guid, full, realm, zone = UnitGUID, UnitNameUnmodified, GetRealmName, GetRealZoneText
        local level, class, race, side, clock = UnitLevel, UnitClass, UnitRace, UnitFactionGroup, time
        local state = {guid = "Player-11-001", name = "Mira", surname = "Paprotnik", realm = "Realm A",
            zone = "The Barrens", level = 56, faction = "Horde"}
        UnitGUID = function(unit) if unit == "player" then return state.guid end end
        UnitNameUnmodified = function() return state.name, state.surname end
        GetRealmName = function() return state.realm end
        GetRealZoneText = function() return state.zone end
        UnitLevel = function() return state.level end
        UnitFactionGroup = function() return state.faction end
        UnitClass = function() return "Shaman", "SHAMAN" end
        UnitRace = function() return "Troll" end
        time = function() return 1797228000 end
        KronikaAzerothPreferences = {locale = language, ultraCompletionist = false, collectionAccountWide = true}
        local function login()
            local addon, send = freshSession({visible = false, alerts = false})
            send("PLAYER_LOGIN"); send("PLAYER_ENTERING_WORLD"); drain()
            return addon, send
        end
        run(login, state, KronikaAzerothPreferences)
        drain()
        UnitGUID, UnitNameUnmodified, GetRealmName, GetRealZoneText = guid, full, realm, zone
        UnitLevel, UnitClass, UnitRace, UnitFactionGroup, time = level, class, race, side, clock
        KronikaHordySettings, KronikaAzerothPreferences = oldSettings, oldPrefs
    end

    do
        local function withFlights(fn)
            local om,fdj,rxp,taxi=OpenMapCharDB,ForeverDungeonJournalCharacterDB,RXPCData,C_TaxiMap
            local num,name,kind=NumTaxiNodes,TaxiNodeName,TaxiNodeGetType
            OpenMapCharDB,ForeverDungeonJournalCharacterDB,RXPCData,C_TaxiMap=nil,nil,nil,nil
            NumTaxiNodes,TaxiNodeName,TaxiNodeGetType=nil,nil,nil
            fn()
            OpenMapCharDB,ForeverDungeonJournalCharacterDB,RXPCData,C_TaxiMap=om,fdj,rxp,taxi
            NumTaxiNodes,TaxiNodeName,TaxiNodeGetType=num,name,kind
        end

        test("Flight history merges character records by faction, survives imports and never copies guide guesses or account discovery",function()
            withFlights(function()
                C_TaxiMap={GetTaxiNodesForMap=function()return {
                    {nodeID=18,name="Bahía del Botín",isUndiscovered=false},
                    {nodeID=19,name="Bahía del Botín",isUndiscovered=false},
                    {nodeID=23,name="Orgrimmar, Durotar",isUndiscovered=false},
                } end}
                OpenMapCharDB={worldmap={flightsKnownV=2,flightsKnown={["Bahía del Botín"]=true,
                    ["Stormwind, Elwynn"]=true,["Nighthaven, Moonglade"]=true,["Frostwolf Keep, Alterac Valley"]=true}}}
                ForeverDungeonJournalCharacterDB={flightPointsVersion=2,
                    flightPoints={["booty bay, stranglethorn"]=true,["the sepulcher, silverpine forest"]=true}}
                RXPCData={flightPaths={[18]="Booty Bay, Stranglethorn",[22]="Thunder Bluff, Mulgore",[75]="Wrong"}}
                session("enUS",function(login,state)
                    local a=login()
                    local history=a.settings.flightHistory
                    local rows,c=a.Flights.List()
                    eq(c.target,34);eq(c.owned,2);eq(c.eastern.done,2);eq(c.kalimdor.done,0)
                    eq(history[18],"both");eq(history[19],nil);eq(history[10],"journal");eq(history[22],"guide")
                    eq(history[23],nil);eq(history[75],nil);eq(history[63],nil);eq(history[60],nil)
                    eq(a.settings.achievements.flights_1,0);eq(a.settings.achievements.flights_15,nil)
                    eq(#a.Flights.List(nil,true),11)
                    eq(a.Flights.List(nil,false,"Thunder Bluff")[1].status,"unknown")
                    eq(#a.Flights.List(nil,false,"Hyjal"),2)
                    eq(#a.Flights.ForMap(2482),2);eq(#a.Flights.ForMap(1428),1)
                    eq(a.Flights.Start(),false)
                    OpenMapCharDB,ForeverDungeonJournalCharacterDB,RXPCData=nil,nil,nil
                    a.Flights.Start()
                    eq(select(2,a.Flights.List()).owned,2)
                    state.faction="Alliance"
                    local alt=login()
                    local other,stats=alt.Flights.List()
                    eq(stats.owned,0);eq(stats.unknown,#other)
                    eq(#alt.Flights.List(nil,true),0);eq(alt.settings.achievements.flights_1,nil)
                    eq(alt.Flights.List(nil,false,"Booty Bay")[1].id,19)
                    eq(alt.Flights.List(nil,false,"Booty Bay")[1].status,"unknown")
                    eq(history[18],"both")
                end)
            end)
        end)

        test("Flight map ignores through-stops, malformed scans, mismatched continents and stale external records",function()
            withFlights(function()
                OpenMapCharDB={worldmap={flightsKnownV=1,flightsKnown={["Crossroads, The Barrens"]=true}}}
                ForeverDungeonJournalCharacterDB={flightPointsVersion=2,flightPoints={["bloodvenom post, felwood"]=true}}
                local slots={
                    {"Orgrimmar, Durotar","CURRENT"},{"Crossroads, The Barrens","DISTANT"},
                    {"Crossroads, The Barrens","REACHABLE"},{"Crossroads, The Barrens","DISTANT"},
                    {"Bloodvenom Post, Felwood","DISTANT"},{"Everlook, Winterspring","UNREACHABLE"},
                    {"Grom'gol, Stranglethorn","REACHABLE"},{"Thelsamar, Loch Modan","REACHABLE"},
                }
                NumTaxiNodes=function()return #slots end
                TaxiNodeName=function(i)return slots[i][1] end
                TaxiNodeGetType=function(i)return slots[i][2] end
                session("plPL",function(login)
                    local a,send=login()
                    local h=a.settings.flightHistory
                    eq(h[25],nil);eq(h[48],"journal")
                    send("TAXIMAP_OPENED");drain()
                    eq(h[25],"live");eq(h[48],"distant");eq(h[53],nil);eq(h[20],nil);eq(h[23],"live")
                    eq(select(2,a.Flights.List()).owned,2)
                    eq(a.Flights.Scan(),false)
                    a.Flights.Start();eq(h[48],"distant")
                    assert(ForeverDungeonJournalCharacterDB.flightPoints["bloodvenom post, felwood"])
                    slots={{"Gadgetzan, Tanaris","REACHABLE"}}
                    send("TAXIMAP_OPENED");drain();eq(h[40],nil)
                    NumTaxiNodes=function()error("not available")end
                    send("TAXIMAP_OPENED");drain();eq(h[23],"live")
                end)
            end)
        end)

        test("Missing flight pins are optional, local to the current map and update without changing book pins",function()
            withFlights(function()
                OpenMapCharDB={worldmap={flightsKnownV=2,flightsKnown={["Undercity, Tirisfal"]=true}}}
                C_TaxiMap={GetTaxiNodesForMap=function(map)
                    return map==1428 and {{nodeID=70,position={x=.56,y=.25}}} or {}
                end}
                session("enUS",function(login)
                    local a,send=login()
                    local oldMap,mixin,canvas,create=WorldMapFrame,MapCanvasPinMixin,MapCanvasDataProviderMixin,CreateFromMixins
                    local pins,provider,zone={},nil,1428
                    WorldMapFrame={
                        IsShown=function()return true end,
                        GetMapID=function()return zone end,
                        AddDataProvider=function(_,v)provider=v end,
                        RemoveAllPinsByTemplate=function(_,id)
                            eq(id,"ForeverCompletionistFlightPinTemplate")
                            pins={}
                        end,
                        AcquirePin=function(_,id,row,x,y)
                            eq(id,"ForeverCompletionistFlightPinTemplate")
                            pins[#pins+1]={id=row.id,x=x,y=y}
                        end,
                    }
                    MapCanvasPinMixin={}
                    MapCanvasDataProviderMixin={GetMap=function()return WorldMapFrame end}
                    CreateFromMixins=function(v)return {GetMap=v.GetMap}end
                    local list=a.UI.collections.flights
                    local toggle=list.pins.captionButton
                    a.Flights.RefreshMap();eq(provider,nil)
                    toggle.scripts.OnClick(toggle)
                    assert(a.settings.flightPins and provider)
                    eq(#pins,1);eq(pins[1].id,70);eq(pins[1].x,.56);eq(pins[1].y,.25)
                    zone=1446;provider:OnMapChanged();eq(#pins,0)
                    zone=1428;provider:OnMapChanged();eq(#pins,1)
                    NumTaxiNodes=function()return 1 end
                    TaxiNodeName=function()return "Flame Crest, Burning Steppes" end
                    TaxiNodeGetType=function()return "CURRENT" end
                    send("TAXIMAP_OPENED");drain()
                    eq(#pins,0)
                    toggle.scripts.OnClick(toggle);eq(a.settings.flightPins,false)
                    WorldMapFrame,MapCanvasPinMixin,MapCanvasDataProviderMixin,CreateFromMixins=oldMap,mixin,canvas,create
                end)
            end)
        end)

        test("Shared flight hubs show only direct connections for the current character's faction",function()
            withFlights(function()
                session("enUS",function(login,state)
                    for _,side in ipairs({"Horde","Alliance"}) do
                        state.faction=side
                        local a=login()
                        local flights=a.Flights
                        local all,counts=flights.List()
                        eq(counts.unknown,#all)
                        for _,row in ipairs(all) do
                            local seen={}
                            local connections=flights.Connections(row.id)
                            assert(#connections>0,row.name)
                            for _,dest in ipairs(connections) do
                                eq(dest.continent,row.continent)
                                assert(not seen[dest.id] and row.id~=dest.id)
                                seen[dest.id]=true
                                eq(dest.status,"unknown")
                            end
                        end
                        local links=flights.Connections(79)
                        eq(#links,2)
                        local ids={[links[1].id]=true,[links[2].id]=true}
                        assert(ids[side=="Horde" and 40 or 39] and ids[side=="Horde" and 72 or 73])
                        eq(#flights.Connections(side=="Horde" and 2 or 23),0)
                        eq(#flights.Connections(559),1);eq(flights.Connections(559)[1].id,3242)
                        eq(#flights.List(nil,true),0)
                    end
                end)
            end)
        end)

        test("Flight waypoint fallback projects the catalog onto the right zone and rejects the wrong world",function()
            withFlights(function()
                session("plPL",function(login)
                    local a=login()
                    local oldPos,oldVector=C_Map.GetWorldPosFromMapPos,CreateVector2D
                    CreateVector2D=function(x,y)return {GetXY=function()return x,y end}end
                    C_Map.GetWorldPosFromMapPos=function(map,pos)
                        local x,y=pos:GetXY()
                        return map==1428 and 0 or 1,CreateVector2D(-7000-2000*y,-1000-2500*x)
                    end
                    local p=a.Flights.Point(70)
                    eq(p.map,1428);assert(math.abs(p.x-47.5)<.001 and math.abs(p.y-25.2)<.001)
                    eq(a.Flights.Point(75),nil)
                    eq(a.Flights.Point(71),nil)
                    C_Map.GetWorldPosFromMapPos,CreateVector2D=oldPos,oldVector
                end)
            end)
        end)

        test("32 known Horde flights unlock only the correct continent and open the two remaining points in both languages",function()
            withFlights(function()
                local names={}
                for id,node in pairs(KH.FlightData) do
                    if node[4]~=1 and id~=70 and id~=75 then names[node[1]]=true end
                end
                OpenMapCharDB={worldmap={flightsKnownV=2,flightsKnown=names}}
                C_TaxiMap={GetTaxiNodesForMap=function(map)
                    if map==1428 then return {{nodeID=70,position={x=.56,y=.25},isUndiscovered=false}} end
                    return {}
                end}
                for _,lang in ipairs({"plPL","enUS"}) do
                    session(lang,function(login)
                        local a,send=login()
                        local ui,f=a.UI,a.Flights
                        local rows,c=f.List(nil,true)
                        eq(c.owned,32);eq(c.kalimdor.done,21);eq(c.kalimdor.total,21);eq(c.eastern.done,11);eq(c.eastern.total,13)
                        eq(#rows,2);eq(rows[1].id,70);eq(rows[2].id,75)
                        local ids=a.settings.achievements
                        eq(ids.westFlights_all,0);eq(ids.flights_15,0);eq(ids.eastFlights_all,nil);eq(ids.flights_all,nil)
                        local east=a.Achievements.Read().byID.eastFlights_all
                        eq(#east.details,13);eq(east.done,11);eq(east.total,13)
                        SlashCmdList.FOREVERCOMPLETIONIST(lang=="plPL" and "loty" or "fp")
                        local list=ui.collections.flights
                        eq(a.settings.view,"flights");eq(list.rows[1].entry.id,70)
                        eq(#list.scopeTabs,3)
                        list.scopeTabs[2].scripts.OnClick()
                        eq(list.rows[1].entry.continent,1414)
                        list.missing.captionButton.scripts.OnClick()
                        eq(list.rows[1].entry,nil);assert(list.empty:IsShown())
                        list.scopeTabs[3].scripts.OnClick()
                        eq(list.rows[1].entry.id,70);eq(list.rows[2].entry.id,75);eq(list.rows[3].entry,nil)
                        assert(KronikaAzerothPreferences.collectionAccountWide)
                        list.rows[2].scripts.OnClick(list.rows[2])
                        local card=ui.questCard
                        local links=f.Connections(75)
                        eq(#links,2);eq(links[1].id,21);eq(links[1].status,"owned")
                        eq(links[2].id,70);eq(links[2].status,"missing")
                        eq(card.collection.entry.id,75)
                        assert(card.copyText:find("Kargath",1,true))
                        card.actions[f.Point(75) and 3 or 2].action()
                        eq(card.collection.entry.id,70)
                        card.previous();eq(card.collection.entry.id,75)
                        card:Hide()
                        local selected
                        a.Compendium.OpenMap=function(points)selected=points[1];return true end
                        list.rows[1].scripts.OnClick(list.rows[1])
                        ui.questCard.actions[1].action()
                        eq(selected.map,1428);assert(math.abs(selected.x-56)<.001);eq(selected.y,25)
                        ui.questCard:Hide()
                        ui.OpenChronicle();local tile=ui.chronicle.collections.flights
                        eq(tile.done,32);eq(tile.total,34)
                        local slots={"Booty Bay, Stranglethorn","Thorium Point, Searing Gorge","Flame Crest, Burning Steppes"}
                        NumTaxiNodes=function()return #slots end
                        TaxiNodeName=function(i)return slots[i] end
                        TaxiNodeGetType=function(i)return i==1 and "CURRENT" or "REACHABLE" end
                        send("TAXIMAP_OPENED");drain()
                        eq(tile.done,34);eq(#f.List(nil,true),0)
                        eq(f.Connections(75)[1].status,"owned");eq(f.Connections(75)[2].status,"owned")
                        local roster=KronikaAzerothPreferences.characters[UnitGUID("player")]
                        eq(roster.collections.flights.done,34);eq(roster.collections.flights.total,34)
                        assert(ids.eastFlights_all>0 and ids.flights_all>0)
                        local score=a.Achievements.Read().points
                        send("TAXIMAP_OPENED");drain()
                        eq(a.Achievements.Read().points,score)
                    end)
                end
            end)
        end)
    end

    local function statsSession(language, run)
        session(language, function(login)
            local old = date
            local current = 1797336000
            time = function() return current end
            date = function(format, stamp) return os.date("!" .. format, stamp or current) end
            local function advance(days) current = current + days * 86400 end
            run(login, advance)
            date = old
        end)
    end

    test("Statistics count real repeat turn-ins, capture rewards and reset only the session on reload", function()
        statsSession("enUS", function(login, advance)
            local a, send = login()
            local s = a.Statistics.Read()
            eq(s.today.count,0);eq(s.tracked,1);eq(s.active,0)
            send("QUEST_TURNED_IN",1,500,10998)
            send("QUEST_TURNED_IN",1,0,0)
            send("QUEST_TURNED_IN",1,nil,nil)
            send("QUEST_LOG_UPDATE");send("PLAYER_ENTERING_WORLD");drain()
            s=a.Statistics.Read()
            eq(s.today.count,3);eq(s.today.xp,500);eq(s.today.xpKnown,2)
            eq(s.today.money,10998);eq(s.today.moneyKnown,2)
            eq(s.session.count,3);eq(s.all.count,3);eq(s.streak,1);eq(s.best.count,3)
            eq(s.week[7].data.count,3);eq(s.sum.count,3);eq(s.sum.xpKnown,2)
            local archive=a.settings.statistics.archive
            eq(archive.version,1);eq(#archive.live,3);eq(#archive.questie,0)
            eq(archive.live[1].id,1);eq(archive.live[1].stamp,time());eq(archive.live[1].level,56)
            eq(archive.live[1].xp,500);eq(archive.live[1].money,10998)
            eq(archive.live[2].xp,0);eq(archive.live[2].money,0)
            eq(archive.live[3].xp,nil);eq(archive.live[3].money,nil)
            local r, log = freshSession(a.settings)
            log("PLAYER_LOGIN");log("PLAYER_ENTERING_WORLD");drain()
            s=r.Statistics.Read()
            eq(s.today.count,3);eq(s.session.count,0);eq(s.all.money,10998)
            log("QUEST_TURNED_IN",1,700,25);drain()
            eq(r.Statistics.Read().session.count,1);eq(r.Statistics.Read().today.count,4)
            eq(#r.settings.statistics.archive.live,4)
            local alt = login()
            eq(alt.Statistics.Read().all.count,0);eq(alt.Statistics.Read().best.count,0)
            eq(#alt.settings.statistics.archive.live,0)
        end)
    end)

    test("Statistics retain every active day and every turn-in beyond the first four weeks", function()
        statsSession("enUS", function(login, advance)
            local a=login()
            local stats=a.Statistics
            local original=date("%Y-%m-%d")
            for i=1,9 do stats.TurnIn(i,100,1) end
            local s=stats.Read()
            eq(#s.today.recent,5);eq(s.today.recent[1].id,9);eq(s.today.recent[5].id,5)
            for i=1,32 do advance(1);stats.TurnIn(60+i,25,2) end
            s=stats.Read()
            eq(s.pages,5);eq(s.tracked,7);eq(s.active,7);eq(s.streak,33);eq(s.longest,33)
            eq(s.best.count,9);eq(s.record,original);eq(s.best.xp,900)
            eq(s.best.recent[1].id,9);eq(s.all.count,41)
            eq(s.sum.count,7);eq(s.sum.money,14);eq(s.sum.xp,175)
            eq(s.sum.recent[1].id,92);eq(s.sum.recent[5].id,88)
            eq(stats.Read(2).sum.recent[1].id,85)
            eq(stats.Read(12).page,5);eq(stats.Read(-1).page,1)
            local first=stats.Read(5)
            eq(first.tracked,5);eq(first.active,5);eq(first.sum.count,13);eq(first.sum.xp,1000)
            eq(first.week[3].day,original);eq(first.week[3].data.count,9)
            local n=0
            for _ in pairs(a.settings.statistics.days) do n=n+1 end
            eq(n,33);eq(a.settings.statistics.days[original].count,9)
            eq(#a.settings.statistics.archive.live,41);eq(a.settings.statistics.archive.live[1].id,1)
            advance(1);eq(stats.Read().streak,33);eq(stats.Read().today.count,0)
            advance(1);eq(stats.Read().streak,0)
            stats.TurnIn(1,0,0);eq(stats.Read().streak,1);eq(stats.Read().longest,33)
        end)
    end)

    test("Statistics migrate only recorded counts once and do not invent rewards or unlock goals", function()
        statsSession("plPL", function(login)
            local yesterday = date("%Y-%m-%d",time()-86400)
            local today = date("%Y-%m-%d")
            local old={days={[yesterday]=4,[today]=1},total=23,best=9,earned={world=5},goals={{name="Keep"}}}
            local a,send=freshSession({adventure=old,visible=false})
            send("PLAYER_LOGIN");send("PLAYER_ENTERING_WORLD");drain()
            local s=a.Statistics.Read()
            eq(s.all.count,23);eq(s.today.count,1);eq(s.tracked,2);eq(s.best.count,9);eq(s.record,nil)
            eq(s.all.xpKnown,0);eq(s.today.moneyKnown,0);eq(s.streak,2)
            eq(a.Goals,nil);eq(a.GoalsPanel,nil);eq(old.goals[1].name,"Keep")
            send("QUEST_TURNED_IN",1,100,0);drain()
            local nextAddon,again=freshSession(a.settings)
            again("PLAYER_LOGIN");again("PLAYER_ENTERING_WORLD");drain()
            s=nextAddon.Statistics.Read()
            eq(s.all.count,24);eq(s.all.xpKnown,1);eq(s.today.count,2)
            eq(s.today.moneyKnown,1);eq(s.today.money,0);eq(s.session.count,0)
            eq(#nextAddon.settings.statistics.archive.live,1)
            eq(old.total,23)
        end)
    end)

    local function journey(id, stamp, level)
        return {Event="Quest", SubType="Complete", Quest=id, Timestamp=stamp, Level=level or 12}
    end

    test("Statistics import only dated Journey turn-ins once and label sources per period", function()
        for _,lang in ipairs({"plPL","enUS"}) do
            statsSession(lang, function(login)
                local db,rxp=Questie.db,RXPCTrackingData
                local now, guid = time(),UnitGUID("player")
                local log={journey(1,now-30),journey(2,now-86400),journey(1,now-30),
                    journey(2,now-86390),journey(3,now-86200),journey(4,now-86400*35),
                    journey(1,now-86400*36,11),journey(6,now+1),journey(0,now-99),
                    journey(7,"unknown"),false,{Event="Quest", SubType="Accept", Quest=1, Timestamp=now-20}}
                Questie.db={char={guid=guid,journey=log}}
                RXPCTrackingData={profileKeys={["Mira Paprotnik"]="active",Mira="active"},profiles={
                    previous={trackedGuid=guid,levels={[12]={quests={A={[1]=100}}}}},
                    active={trackedGuid=guid,levels={
                        [11]={quests={A={[1]=200}}},
                        [12]={quests={A={[1]=340,[2]=120,[3]=90,[42]=123},B={[3]=90}}}}},
                    alt={trackedGuid="Player-11-222",levels={[12]={quests={A={[4]=300}}}}}}}
                local a,send=login()
                local s=a.Statistics.Read()
                eq(s.all.count,6);eq(s.all.historical,6);eq(s.all.xpKnown,2);eq(s.all.xp,540)
                eq(s.all.moneyKnown,0);eq(s.session.count,0);eq(s.today.count,1);eq(s.sum.historical,4)
                eq(s.sum.rested,1);eq(s.today.rested,1);eq(s.streak,2);eq(s.longest,2)
                eq(s.best.count,3);eq(s.pages,6);eq(s.all.recent[1].id,1);eq(#s.all.recent,5)
                eq(a.settings.statistics.days[s.first].count,1)
                local archive=a.settings.statistics.archive
                eq(#archive.questie,6);eq(#archive.live,0)
                eq(archive.questie[1].stamp,now-86400*36);eq(archive.questie[1].level,11)
                eq(archive.questie[1].xp,200);eq(archive.questie[1].money,nil);eq(archive.questie[1].index,nil)
                eq(archive.questie[3].xp,nil);eq(archive.questie[4].xp,nil)
                eq(a.Statistics.Read(6).sum.count,2);eq(a.Statistics.Read(6).sum.xpKnown,1)
                eq(log[1].xp,nil);eq(log[1].Timestamp,now-30)
                SlashCmdList.FOREVERCOMPLETIONIST("stats");drain()
                local p=a.UI.chronicle.statistics
                eq(p.cards.all.source,nil)
                eq(p.cards.all.caption.text,lang=="plPL" and "Od 09.11.2026" or "Since 2026-11-09")
                eq(p.cards.all.value.text,"6")
                local info,f=p.historyInfo,a.UI.chronicle
                local title,icon,prev=bounds(p.historyTitle,f),bounds(info,f),bounds(p.prev,f)
                assert(title.x+title.w<icon.x and icon.x+icon.w<prev.x)
                assert(info.icon.uv[3]>info.icon.uv[4])
                info.scripts.OnEnter(info)
                assert(a.UI.tooltip:IsShown())
                eq(ForeverCompletionistTooltipTextLeft1.text,lang=="plPL" and "Skąd pochodzą statystyki?" or "Where do these stats come from?")
                assert(ForeverCompletionistTooltipTextLeft2.text:find("Questie Journey",1,true))
                assert(ForeverCompletionistTooltipTextLeft3.text:find("0.30",1,true))
                eq(ForeverCompletionistTooltipTextLeft4.text,a.Locale.Text("stats.historyCount","6"))
                info.scripts.OnLeave(info)
                assert(not a.UI.tooltip:IsShown())
                assert(p.note.text:find("Questie") and p.note.text:find("RestedXP"))
                assert(p.recent[1].meta.text:find("Questie"))
                p.cards.session.scripts.OnClick()
                assert(not p.note.text:find("Questie"))
                p.cards.all.scripts.OnClick()
                eq(p.values.xp.text,"540+");eq(p.values.money.text,"—")
                a.UI.chronicle:Hide()
                send("QUEST_TURNED_IN",1,500,160)
                log[#log+1]=journey(1,now)
                a.Refresh();drain()
                s=a.Statistics.Read()
                eq(s.all.count,7);eq(s.all.historical,6);eq(s.session.count,1);eq(s.today.count,2)
                eq(s.all.recent[1].historical,nil);eq(s.all.money,160)
                local nextAddon,reload=freshSession(a.settings)
                reload("PLAYER_LOGIN");drain()
                s=nextAddon.Statistics.Read()
                eq(s.session.count,0);eq(s.all.count,7);eq(s.all.xp,1040);eq(s.all.rested,2)
                eq(#nextAddon.settings.statistics.archive.questie,6)
                eq(#nextAddon.settings.statistics.archive.live,1)
                Questie.db,RXPCTrackingData=db,rxp
            end)
        end
    end)

    test("Statistics read QuestieTrace once per character, including zero money, and keep live rewards separate", function()
        statsSession("enUS", function(login)
            local db,trace,core=Questie.db,QuestieTraceCharacter,QuestieTraceCore
            local now=time()
            Questie.db={char={guid=UnitGUID("player"),journey={journey(887,now-120),journey(890,now-100)}}}
            local a=login()
            -- Upgrade an archive that was imported before Trace support.
            local archive=a.settings.statistics.archive
            archive.traceRead=nil
            local calls=0
            local sessions={{encoded="bad"},{encoded="valid"}}
            QuestieTraceCharacter={sessions=sessions}
            QuestieTraceCore={DecodeExportPayload=function(key)
                calls=calls+1
                if key=="bad" then error("no decoder") end
                return {functions={GetServerTime={{v=now-148,t=2}}},events={
                    {e="QUEST_TURNED_IN",t=32,a={887,750,500}},
                    {e="QUEST_TURNED_IN",t=50,a={890,100,0}},
                    {e="QUEST_TURNED_IN",t=150,a={9,123,9999}}}}
            end}
            local b,send=freshSession(a.settings)
            send("PLAYER_LOGIN");eq(calls,0)
            b.Statistics.LoadHistory()
            inCombat=true;flush();eq(calls,0);inCombat=false
            send("QUEST_TURNED_IN",9,123,70)
            drain()
            eq(calls,2);eq(#sessions,2);eq(sessions[2].encoded,"valid")
            eq(archive.traceRead,true);eq(#archive.questie,2);eq(archive.questie[1].money,500)
            eq(archive.questie[2].money,0);eq(archive.live[1].money,70)
            local s=b.Statistics.Read()
            eq(s.today.count,3);eq(s.today.moneyKnown,3);eq(s.today.money,570);eq(s.today.traced,2)
            eq(s.sum.money,570);eq(s.sum.traced,2);eq(s.best.money,570);eq(s.all.money,570)
            eq(s.session.money,70);eq(s.session.count,1);eq(s.session.traced,0)
            SlashCmdList.FOREVERCOMPLETIONIST("stats");drain()
            assert(b.UI.chronicle.statistics.note.text:find("QuestieTrace"))
            sessions[3]={encoded="later"}
            local reloaded,again=freshSession(b.settings)
            again("PLAYER_LOGIN");drain()
            again("QUEST_TURNED_IN",9,123,90);drain()
            eq(calls,2);eq(reloaded.Statistics.Read().all.money,660)
            eq(reloaded.Statistics.Read().session.money,90)
            Questie.db,QuestieTraceCharacter,QuestieTraceCore=db,trace,core
        end)
    end)

    test("Statistics reject ambiguous, stale and inconsistent payouts and leave unavailable data unknown", function()
        statsSession("plPL", function(login)
            local db,trace,core,rxp=Questie.db,QuestieTraceCharacter,QuestieTraceCore,RXPCTrackingData
            local now,guid=time(),UnitGUID("player")
            Questie.db={char={guid=guid,journey={journey(1,now-100),journey(1,now-96),journey(2,now-80),
                journey(3,now-70),journey(4,now-60),journey(5,now-50),journey(6,now-30),journey(7,now-20)}}}
            RXPCTrackingData={profiles={active={trackedGuid=guid,levels={[12]={quests={A={[4]=200}}}}}}}
            QuestieTraceCharacter={sessions={{encoded="a"},{encoded="b"},{encoded="no clock"}}}
            local function payout(t,id,m) return {e="QUEST_TURNED_IN",t=t,a={id,100,m}} end
            QuestieTraceCore={DecodeExportPayload=function(key)
                local res={functions={GetServerTime={{v=now-100,t=0}}}}
                if key=="no clock" then return {events={payout(50,5,111)}} end
                res.events=key=="a" and {payout(2,1,1),payout(20,2,2),payout(37,3,3),payout(40,4,4),
                    payout(50,5,-5),payout(70,6,nil),payout(80,7,700)}
                    or {payout(21,2,2),{e="QUEST_ACCEPTED",t=80,a={7,100,90}}}
                return res
            end}
            local a=login()
            local s=a.Statistics.Read()
            eq(s.all.money,700);eq(s.all.moneyKnown,1);eq(s.all.count,8);eq(s.today.traced,1)
            eq(s.today.xp,200);eq(s.best.money,700);eq(s.session.count,0)
            SlashCmdList.FOREVERCOMPLETIONIST("stats");drain()
            assert(a.UI.chronicle.statistics.values.money.text:find("+",1,true))
            QuestieTraceCore=nil
            local other=login()
            eq(other.Statistics.Read().all.moneyKnown,0)
            eq(other.settings.statistics.archive.traceRead,true)
            Questie.db,QuestieTraceCharacter,QuestieTraceCore,RXPCTrackingData=db,trace,core,rxp
        end)
    end)

    test("Statistics protect the login boundary when Questie becomes ready after a live turn-in", function()
        statsSession("enUS", function(login)
            local db,register=Questie.db,Questie.API.RegisterOnReady
            local ready
            Questie.API.RegisterOnReady=function(fn) ready=fn end
            Questie.API.isReady=false
            local now=time()
            local a,send=login()
            send("QUEST_TURNED_IN",8,75,31)
            Questie.db={char={guid=UnitGUID("player"),journey={
                journey(8,now),journey(7,now-600),journey(6,now-86400)}}}
            Questie.API.isReady=true
            ready();drain()
            local s=a.Statistics.Read()
            eq(s.today.count,2);eq(s.session.count,1);eq(s.streak,2);eq(s.all.count,3)
            eq(s.today.recent[1].id,8);eq(s.today.recent[2].id,7);eq(s.all.recent[1].id,8)
            eq(s.all.xpKnown,1);eq(s.best.money,31);eq(s.best.historical,1)
            eq(#a.settings.statistics.archive.live,1);eq(#a.settings.statistics.archive.questie,2)
            Questie.db,Questie.API.RegisterOnReady=db,register
        end)
    end)

    local function restedLevel(day, quests, last)
        local function boundary(d, hour)
            return {year=2026,month=12,monthDay=d,hour=hour,minute=0}
        end
        return {quests={A=quests},timestamp={dateStarted=boundary(day,0),dateFinished=boundary(last or day,17)}}
    end

    test("RestedXP imports one dated row per unique missing quest and labels days without invented times", function()
        for _,lang in ipairs({"plPL","enUS"}) do
            statsSession(lang,function(login)
                local db,rxp=Questie.db,RXPCTrackingData
                local guid,now=UnitGUID("player"),time()
                local log={journey(1,now-86400,12),journey(1,now-86400,12),journey(2,now-86400,11),
                    journey(3,now-86400,12),journey(3,now-86390,12),journey(7,"unknown")}
                Questie.db={char={guid=guid,journey=log}}
                local levels={
                    [11]=restedLevel(13,{[8]=81,[9]=91}),
                    [12]=restedLevel(14,{[1]=100,[2]=200,[3]=300,[4]=400,[5]=500,[6]=600,[7]=700}),
                    [13]=restedLevel(14,{[6]=600,[10]=0,[11]=-50})}
                levels[12].quests.B={[5]=500}
                RXPCTrackingData={profiles={active={trackedGuid=guid,levels=levels}}}
                local a=login()
                local d,s=a.settings.statistics,a.Statistics.Read()
                eq(#d.archive.questie,4);eq(#d.archive.rested,3);eq(#d.archive.live,0)
                eq(s.all.count,7);eq(s.all.historical,7);eq(s.all.restedOnly,3)
                eq(s.all.xp,672);eq(s.all.xpKnown,4);eq(s.all.moneyKnown,0)
                eq(s.best.count,5);eq(s.sum.count,7);eq(s.sum.restedOnly,3);eq(s.streak,2)
                eq(s.session.count,0);eq(s.today.count,0)
                eq(d.archive.rested[1].id,8);eq(d.archive.rested[2].id,9);eq(d.archive.rested[3].id,4)
                eq(d.archive.rested[1].stamp,nil);eq(d.days["2026-12-13"].recent[1].clock,nil)
                eq(levels[11].quests.A[8],81);eq(#log,6)
                SlashCmdList.FOREVERCOMPLETIONIST("stats");drain()
                local p=a.UI.chronicle.statistics
                p.cards.all.scripts.OnClick()
                assert(p.note.text:find("Questie 4",1,true) and p.note.text:find("RestedXP 3",1,true))
                p.historyInfo.scripts.OnEnter(p.historyInfo)
                eq(ForeverCompletionistTooltipTextLeft5.text,"Questie 4  ·  RestedXP 3")
                p.historyInfo.scripts.OnLeave(p.historyInfo)
                p.rows[5].scripts.OnClick(p.rows[5])
                eq(p.values.count.text,"2");eq(p.values.xp.text,"172");eq(p.values.money.text,"—")
                eq(p.listHeading.text,a.Locale.Text("stats.recorded"))
                assert(p.recent[1].meta.text:find("RestedXP") and not p.recent[1].meta.text:find(":"))
                Questie.db,RXPCTrackingData=db,rxp
            end)
        end
    end)

    test("RestedXP upgrade keeps archived IDs, live repeats and payouts through repeated reloads", function()
        statsSession("enUS",function(login,advance)
            local db,rxp=Questie.db,RXPCTrackingData
            local now,guid=time(),UnitGUID("player")
            Questie.db={char={guid=guid,journey={journey(1,now-86400*2)}}}
            RXPCTrackingData=nil
            local a,send=login()
            send("QUEST_TURNED_IN",2,100,10);send("QUEST_TURNED_IN",2,120,20);drain()
            local d=a.settings.statistics
            -- A 0.30.0 save, including a Journey row no longer in the source.
            d.all.restedOnly=nil;d.best.restedOnly=nil
            for _,b in pairs(d.days) do b.restedOnly=nil end
            Questie.db.char.journey={journey(3,now-86400,11)}
            local levels={[10]=restedLevel(13,{[1]=10,[2]=20,[3]=30,[4]=40}),
                [11]=restedLevel(15,{[5]=50})}
            RXPCTrackingData={profiles={active={trackedGuid=guid,levels=levels}}}
            advance(3)
            for i=1,3 do
                local instance,again=freshSession(a.settings)
                again("PLAYER_LOGIN");again("PLAYER_ENTERING_WORLD");drain()
                for j=1,10 do instance.Statistics.LoadHistory() end
                local s=instance.Statistics.Read()
                eq(s.all.count,4);eq(s.all.xp,260);eq(s.all.money,30);eq(s.all.moneyKnown,2)
                eq(s.all.restedOnly,1);eq(s.all.historical,2);eq(s.session.count,0)
                eq(#d.archive.rested,1);eq(d.archive.rested[1].id,4)
                eq(#d.archive.questie,1);eq(#d.archive.live,2);eq(s.best.count,2)
                levels[10].quests.A[6]=600
            end
            Questie.db,RXPCTrackingData=db,rxp
        end)
    end)

    test("RestedXP rejects ambiguous days, reversed times, malformed dates and incomplete levels", function()
        statsSession("enUS",function(login)
            local db,rxp=Questie.db,RXPCTrackingData
            local guid=UnitGUID("player")
            Questie.db={char={guid=guid,journey={}}}
            local levels={[1]=restedLevel(2,{[1]=1},3),[2]=restedLevel(4,{[2]=2}),
                [3]=restedLevel(5,{[3]=3}),[4]=restedLevel(6,{[4]=4}),
                [5]=restedLevel(7,{[5]=5}),[6]=restedLevel(8,{[6]=6}),
                [7]=restedLevel(9,{[7]=7}),[8]=restedLevel(15,{[8]=8}),
                [9]=restedLevel(16,{[9]=9}),[10]=restedLevel(14,{[10]=10,[11]=11}),
                [11]=restedLevel(14,{[11]=11},15)}
            levels[2].timestamp.dateStarted=nil
            levels[3].timestamp.dateFinished=nil
            levels[4].timestamp.dateStarted.hour=19
            levels[5].timestamp.dateFinished.minute=60
            levels[6].timestamp.dateStarted.year="2026"
            for _,t in pairs(levels[7].timestamp) do t.year=2025;t.month=2;t.monthDay=29 end
            RXPCTrackingData={profiles={active={trackedGuid=guid,levels=levels}}}
            local a=login()
            eq(a.Statistics.Read().all.count,1);eq(a.Statistics.Read().all.xp,10)
            eq(a.settings.statistics.archive.rested[1].day,"2026-12-14")
            Questie.db,RXPCTrackingData=db,rxp
        end)
    end)

    test("History arriving after a RestedXP-only start cannot duplicate earlier quests", function()
        statsSession("plPL",function(login)
            local db,rxp=Questie.db,RXPCTrackingData
            local guid=UnitGUID("player")
            Questie.db={char={guid=guid}}
            RXPCTrackingData={profiles={active={trackedGuid=guid,levels={[11]=restedLevel(14,{[1]=150})}}}}
            local a=login()
            eq(a.Statistics.Read().all.count,1)
            Questie.db.char.journey={journey(1,time()-86400,11),journey(2,time()-2*86400,10)}
            for i=1,2 do
                local b,again=freshSession(a.settings)
                again("PLAYER_LOGIN");drain()
                eq(b.Statistics.Read().all.count,2);eq(b.Statistics.Read().all.xp,150)
                eq(#b.settings.statistics.archive.questie,1);eq(#b.settings.statistics.archive.rested,1)
                eq(b.settings.statistics.archive.questie[1].id,2)
            end
            Questie.db,RXPCTrackingData=db,rxp
        end)
    end)

    test("RestedXP respects delayed Journey, live hand-ins during loading, and the original cutoff day", function()
        statsSession("enUS",function(login)
            local db,rxp,register=Questie.db,RXPCTrackingData,Questie.API.RegisterOnReady
            local guid,now,ready=UnitGUID("player"),time()
            Questie.API.RegisterOnReady=function(fn) ready=fn end
            Questie.API.isReady=false
            Questie.db=nil
            RXPCTrackingData={profiles={active={trackedGuid=guid,levels={
                [10]=restedLevel(13,{[1]=100,[2]=200,[3]=300,[4]=400}),
                [11]=restedLevel(15,{[5]=500})}}}}
            local a,send=login()
            send("QUEST_TURNED_IN",1,150,20)
            Questie.db={char={guid=guid,journey={journey(2,now-86400,10),journey(3,now,11)}}}
            Questie.API.isReady=true
            ready();drain()
            local s=a.Statistics.Read()
            eq(s.all.count,3);eq(s.all.xp,750);eq(s.all.money,20)
            eq(s.session.count,1);eq(s.session.xp,150);eq(s.today.count,1)
            eq(s.all.historical,2);eq(s.all.restedOnly,1)
            eq(a.settings.statistics.archive.rested[1].id,4)
            Questie.db,RXPCTrackingData,Questie.API.RegisterOnReady=db,rxp,register
        end)
    end)

    test("RestedXP rejects a reused name, ambiguous profiles and pre-archive counters", function()
        statsSession("enUS",function(login)
            local db,rxp=Questie.db,RXPCTrackingData
            local guid=UnitGUID("player")
            Questie.db={char={guid=guid,journey={}}}
            local p={trackedGuid=guid,levels={[11]=restedLevel(14,{[1]=150})}}
            RXPCTrackingData={profiles={active=p,other=p}}
            eq(login().Statistics.Read().all.count,0)
            RXPCTrackingData.profiles.other=nil
            p.trackedGuid="wrong"
            eq(login().Statistics.Read().all.count,0)
            p.trackedGuid=guid;Questie.db.char.guid="wrong"
            eq(login().Statistics.Read().all.count,0)
            Questie.db.char.guid=guid
            local a,send=freshSession({visible=false,adventure={days={["2026-12-14"]=1},total=1,best=1}})
            send("PLAYER_LOGIN");drain()
            eq(a.Statistics.Read().all.count,1);eq(a.Statistics.Read().all.xpKnown,0)
            Questie.db,RXPCTrackingData=db,rxp
        end)
    end)

    test("History ignores foreign characters, undated RestedXP rows and duplicate prototype days", function()
        statsSession("enUS", function(login)
            local db,rxp=Questie.db,RXPCTrackingData
            local now,guid=time(),UnitGUID("player")
            RXPCTrackingData={profiles={active={trackedGuid=guid,levels={[12]={quests={A={[1]=30}}}}}}}
            Questie.db={char={guid=guid}}
            eq(login().Statistics.Read().all.count,0)
            Questie.db.char={guid="Player-11-444",journey={journey(1,now-86400),journey(2,now-120)}}
            eq(login().Statistics.Read().all.count,0)
            Questie.db.char.guid=guid
            RXPCTrackingData.profiles.active.trackedGuid="Player-11-444"
            local a,send=freshSession({visible=false,adventure={days={[date("%Y-%m-%d")]=1},total=1,best=1}})
            send("PLAYER_LOGIN");drain()
            local s=a.Statistics.Read()
            eq(s.all.count,2);eq(s.all.historical,2);eq(s.all.xpKnown,0);eq(s.streak,2);eq(s.today.count,1)
            eq(s.today.recent[1].id,2)
            Questie.db,RXPCTrackingData=db,rxp
        end)
    end)

    test("Statistics backfill a counted day after an earlier import only on an exact Journey match", function()
        statsSession("enUS", function()
            local db,rxp=Questie.db,RXPCTrackingData
            local now,guid,today=time(),UnitGUID("player"),date("%Y-%m-%d")
            local rows={journey(5,now-86400),journey(887,now-65,16)}
            Questie.db={char={guid=guid,journey=rows}}
            local xp={[887]=750,[895]=1150,[97253]=1050,[890]=100,[1492]=440,[892]=100}
            RXPCTrackingData={profiles={active={trackedGuid=guid,levels={[16]={quests={Barrens=xp}}}}}}
            local old={days={[today]=6},total=6,best=6}
            local a,send=freshSession({visible=false,adventure=old})
            send("PLAYER_LOGIN");drain()
            local d=a.settings.statistics
            eq(d.all.count,7);eq(#d.archive.questie,1);eq(d.days[today].xpKnown,0)
            for i,id in ipairs({895,97253,890,1492,892}) do
                rows[#rows+1]=journey(id,now-60+(i==4 and 3 or i),16)
            end
            rows[#rows+1]=rows[2]
            for i=1,2 do
                local nextAddon,again=freshSession(a.settings)
                again("PLAYER_LOGIN");drain()
                local s=nextAddon.Statistics.Read()
                eq(s.today.count,6);eq(s.today.xpKnown,6);eq(s.today.xp,3590);eq(s.today.moneyKnown,0)
                eq(s.all.count,7);eq(s.all.xp,3590);eq(s.all.historical,7);eq(s.session.count,0)
                eq(s.best.xp,3590);eq(s.sum.xp,3590);eq(s.all.recent[1].id,892);eq(#s.today.recent,5)
                eq(#d.archive.questie,7);eq(d.archive.questie[5].id,890);eq(d.archive.questie[6].id,1492)
                eq(old.total,6);eq(old.days[today],6)
            end
            Questie.db,RXPCTrackingData=db,rxp
        end)
    end)

    test("Statistics preserve same-day live rewards and reject excess Journey entries on a counted day", function()
        statsSession("enUS", function()
            local db,rxp=Questie.db,RXPCTrackingData
            local now,guid,today=time(),UnitGUID("player"),date("%Y-%m-%d")
            RXPCTrackingData={profiles={active={trackedGuid=guid,levels={[12]={quests={A={[1]=30,[2]=90}}}}}}}
            Questie.db=nil
            local a,send=freshSession({visible=false,adventure={days={[today]=1},total=1,best=1}})
            send("PLAYER_LOGIN");drain()
            send("QUEST_TURNED_IN",2,100,70);drain()
            local rows={journey(1,now-120),journey(2,now),journey(3,now-40)}
            Questie.db={char={guid=guid,journey=rows}}
            a.Statistics.LoadHistory()
            eq(a.Statistics.Read().today.xp,100);eq(#a.settings.statistics.archive.questie,0)
            rows[3]=nil
            local nextAddon,again=freshSession(a.settings)
            again("PLAYER_LOGIN");drain()
            local s=nextAddon.Statistics.Read()
            eq(s.today.count,2);eq(s.today.xp,130);eq(s.today.money,70);eq(s.today.moneyKnown,1)
            eq(s.today.recent[1].id,2);eq(s.today.recent[2].id,1);eq(s.all.rested,1)
            eq(#a.settings.statistics.archive.live,1);eq(#a.settings.statistics.archive.questie,1)
            Questie.db,RXPCTrackingData=db,rxp
        end)
    end)

    test("Statistics recover a pre-archive import without counting it again or importing live turn-ins", function()
        statsSession("enUS",function(login, advance)
            local db=Questie.db
            local now=time()
            local rows={journey(1,now-400*86400),journey(2,now-60)}
            Questie.db={char={guid=UnitGUID("player"),journey=rows}}
            local a=login()
            local d=a.settings.statistics
            d.archive=nil
            d.days[d.first]=nil
            rows[3]=journey(3,now)
            advance(1)
            local nextAddon,send=freshSession(a.settings)
            send("PLAYER_LOGIN");drain()
            local s=nextAddon.Statistics.Read(99)
            eq(s.pages,58);eq(s.sum.count,1);eq(s.all.count,2);eq(s.session.count,0)
            eq(#d.archive.questie,2);eq(#d.archive.live,0);eq(d.days[d.first].count,1)
            send("QUEST_TURNED_IN",4,200,101);drain()
            Questie.db=nil
            local again,load=freshSession(a.settings)
            load("PLAYER_LOGIN");drain()
            eq(again.Statistics.Read().all.count,3);eq(again.Statistics.Read(58).sum.count,1)
            eq(#d.archive.questie,2);eq(#d.archive.live,1);eq(d.archive.live[1].money,101)
            Questie.db=db
        end)
    end)

    test("Statistics allow paging to an old, isolated day and back in the Chronicle", function()
        statsSession("plPL",function(login, advance)
            local a=login()
            local start=date("%Y-%m-%d")
            a.Statistics.TurnIn(1,500,130)
            advance(42)
            SlashCmdList.FOREVERCOMPLETIONIST("stats");drain()
            local f=a.UI.chronicle
            local p=f.statistics
            for i=1,6 do assert(p.prev.enabled);p.prev.scripts.OnClick() end
            eq(p.index,7);assert(not p.prev.enabled);eq(p.values.xp.text,"500")
            eq(p.rows[7].key,start);eq(p.recent[1].questID,1)
            p.cards.today.scripts.OnClick()
            eq(p.index,1);eq(p.values.count.text,"0");assert(not p.next.enabled)
            f:Hide()
        end)
    end)

    test("A partial Journey cannot replace an older import or change its totals", function()
        statsSession("enUS",function(login)
            local db=Questie.db
            local now=time()
            local rows={journey(1,now-90*86400),journey(2,now-120)}
            Questie.db={char={guid=UnitGUID("player"),journey=rows}}
            local a=login()
            local d=a.settings.statistics
            d.archive=nil
            d.days[d.first]=nil
            rows[2]=nil
            local b,send=freshSession(a.settings)
            send("PLAYER_LOGIN");drain()
            eq(#d.archive.questie,0);eq(b.Statistics.Read().all.count,2)
            send("QUEST_TURNED_IN",3,0,500);drain()
            eq(#d.archive.live,1);eq(d.archive.live[1].money,500);eq(b.Statistics.Read().all.count,3)
            Questie.db=db
        end)
    end)

    local function medalModel()
        local a = {Locale = KH.Locale, UI = {collections = {}}, settings = {statistics = {
            archive = {questie = {}, rested = {}, live = {}}, best = {count = 0}, longest = 0}},
            RaidPrep = KH.RaidPrep, Adapter = {UiMap = function(id) return 100 + id end},
            Celebrations = {}, Reputations = {}}
        local notices = {}
        a.Celebrations.Achievement = function(name, icon, points)
            notices[#notices + 1] = {name = name, icon = icon, points = points}
        end
        for _, name in ipairs({"AchievementCatalog", "Achievements"}) do
            assert(loadfile(ADDON_PATH .. name .. ".lua"))("ForeverCompletionist", a)
        end
        a.Achievements.Professions({order={164,197}, Active=function()return true end, Name=tostring,
            Count=function()return 0,450,0 end},true)
        a.Achievements.History()
        return a, a.Achievements, a.settings.achievements, notices
    end

    local function medalSummary()
        return {loaded = true, unknown = 0, total = 2401, done = 1221,
            raidFlags = {}, rows = {}, zones = {
            {category="world", zoneID=14, continent="kalimdor", zoneName="Durotar", done=54, total=55},
            {category="world", zoneID=12, continent="eastern", zoneName="Elwynn", done=10, total=10},
            {category="world", zoneID=17, continent="kalimdor", zoneName="Barrens", done=9, total=11},
            {category="dungeons", zoneID=33, zoneName="Dungeon", done=5, total=5},
            {category="other", zoneID=-1, zoneName="Other", done=1, total=1}}}
    end

    test("Recipe catalog joins every scroll to a unique spell and preserves the Cooking denominator",function()
        session("enUS",function(login)
            local a=login()
            local book=a.RecipeBook
            local spells,items,count,scrolls={},{},0,0
            eq(#book.order,13)
            for _,prof in ipairs(book.order) do
                local _,size=book.Count(prof)
                local found=0
                for id,recipe in pairs(book.Catalog(prof)) do
                    assert(not spells[id] and #recipe.ingredients>0)
                    eq(recipe.profession or 185,prof)
                    eq(book.Lookup(id),recipe)
                    if recipe.scroll then
                        assert(not items[recipe.scroll])
                        items[recipe.scroll]=true
                        eq(book.ForScroll(recipe.scroll),id)
                        scrolls=scrolls+1
                    end
                    spells[id]=true
                    count=count+1
                    found=found+1
                end
                eq(size,book.Active(prof) and found or 0)
                for _,lang in ipairs({"plPL","enUS"}) do assert(a.LocaleBundles[lang].strings["profession."..prof]) end
            end
            eq(count,2513);eq(scrolls,1808);eq(select(2,book.Count(185)),130)
            eq(book.ForScroll(6328),7753);eq(book.ForScroll(3873),3511);eq(book.ForScroll(217278),439124)
            local rows=a.Cooking.List(nil,false,"Golden Scale Cuirass",false,false,nil,164)
            eq(#rows,2);assert(rows[1].name~=rows[2].name)
            eq(a.Cooking.List(nil,false,"#11610",false,false,nil,164)[1].recipe.requiresSpell,9787)
            eq(#a.Cooking.List(nil,false,"#11610"),0)
        end)
    end)

    test("Existing Cooking knowledge, medals and preferences survive the first profession import and reload",function()
        session("plPL",function(_,state,prefs)
            local api,known=C_TradeSkillUI,IsPlayerSpell
            C_TradeSkillUI,IsPlayerSpell=nil,nil
            local old={cookingScanned=true,cookingLearned={[7753]=true},achievements={recipes_10=123456},visible=false}
            local a,send=freshSession(old)
            send("PLAYER_LOGIN");drain()
            eq(a.RecipeBook.Selected(),185)
            eq(a.RecipeBook.Count(185),1)
            eq(a.RecipeBook.Status(2538,a.CookingData[2538]),"missing")
            eq(prefs.characters[state.guid].knownRecipes[7753],true)
            eq(old.achievements.recipes_10,123456)
            old.recipeTooltips,old.recipeProfession=false,164
            send("NEW_RECIPE_LEARNED",3511);drain()
            local b,again=freshSession(old)
            again("PLAYER_LOGIN");drain()
            eq(b.RecipeBook.Selected(),164);eq(b.settings.recipeTooltips,false)
            eq(b.RecipeBook.Count(164),1);eq(b.RecipeBook.Count(185),1)
            eq(b.settings.achievements.recipes_10,123456)
            eq(prefs.characters[state.guid].knownRecipes[3511],true)
            eq(prefs.characters[state.guid].knownRecipes[7753],true)
            C_TradeSkillUI,IsPlayerSpell=api,known
        end)
    end)

    test("Only personal trade windows update progress and late or partial results cannot erase a newly learned spell",function()
        session("enUS",function(login,state,prefs)
            local api,known=C_TradeSkillUI,IsPlayerSpell
            IsPlayerSpell=function(id) return id==7753 end
            local a,send=login()
            local book=a.RecipeBook
            local owner=prefs.characters[state.guid]
            eq(owner.knownRecipes[7753],true)
            local function status(id) return book.Status(id,book.Lookup(id)) end
            eq(status(3511),"unknown")
            local source,ready,skills="linked",true,{[3511]=false,[439124]=true}
            C_TradeSkillUI={
                GetBaseProfessionInfo=function()return {professionID=2938,skillLevel=195} end,
                IsTradeSkillReady=function()return ready end,
                IsTradeSkillLinked=function()return source=="linked" end,
                IsTradeSkillGuild=function()return source=="guild" end,
                IsTradeSkillNPC=function()return source=="npc" end,
                GetAllRecipeIDs=function()return {3511,439124,7753,99999999} end,
                GetRecipeInfo=function(id)return {learned=skills[id]} end,
            }
            for _,kind in ipairs({"linked","guild","npc"}) do
                source=kind;book.Scan();eq(status(439124),"unknown")
            end
            source,ready="self",false
            book.Scan();eq(status(439124),"unknown")
            ready=true
            send("TRADE_SKILL_SHOW");drain()
            eq(status(3511),"missing");eq(status(439124),"owned")
            eq(book.Count(164),1);eq(owner.knownRecipes[3511],nil);eq(owner.knownRecipes[439124],true)
            eq(#a.Cooking.List(nil,true,"Golden Scale Cuirass",false,false,nil,164),1)
            local oldItems=C_Item
            C_Item={GetItemCount=function(item) return item==3873 and 1 or 0 end}
            send("BAG_UPDATE_DELAYED");drain()
            local plan=a.Cooking.List(nil,true,"#3873",false,false,nil,164)[1]
            eq(a.NextStep.Recipe(plan),a.Locale.Text("next.learn_scroll"))
            eq(status(3511),"missing");eq(book.Count(164),1);eq(owner.knownRecipes[3511],nil)
            C_Item=oldItems
            skills[439124]=nil
            send("NEW_RECIPE_LEARNED",3511);send("TRADE_SKILL_LIST_UPDATE");drain()
            eq(book.Count(164),2);eq(status(3511),"owned");eq(status(439124),"owned")
            skills[3511]=true
            send("NEW_RECIPE_LEARNED",3511);drain()
            eq(owner.knownRecipes[3511],true);eq(book.Count(164),2)
            eq(book.Count(185),1);eq(#book.Alts(3511),0)
            state.guid="Player-11-002";state.name="Other"
            local b=login()
            eq(b.RecipeBook.Status(3511,b.ProfessionData[3511]),"unknown")
            eq(#b.RecipeBook.Alts(3511),1)
            assert(b.RecipeBook.Alts(3511)[1]:find("Mira",1,true))
            eq(prefs.characters[state.guid].knownRecipes[3511],nil)
            C_TradeSkillUI,IsPlayerSpell=api,known
        end)
    end)

    test("Profession chooser, text filters, local sources and enchantment cards work in both languages",function()
        for _,lang in ipairs({"enUS","plPL"}) do
            session(lang,function(login)
                local a=login()
                local ui=a.UI
                SlashCmdList.FOREVERCOMPLETIONIST(lang=="enUS" and "professions" or "profesje")
                local list=ui.collections.recipes
                assert(list.professions:IsShown())
                local left=bounds(list.missing.captionButton,ui.frame)
                local right=bounds(list.professionButton,ui.frame)
                assert(left.x+left.w+5<=right.x)
                for _,tile in pairs(list.professions.tiles) do
                    local box=bounds(tile,list.professions)
                    assert(box.x>=0 and box.y>=0 and box.x+box.w<=list.professions.width and box.y+box.h<=list.professions.height)
                end
                list.professions.tiles[164].scripts.OnClick()
                eq(list.professions:IsShown(),false);eq(a.RecipeBook.Selected(),164)
                assert(list.professionButton:GetText():find(a.RecipeBook.Name(164),1,true))
                list.search:SetText("3873");list.search.scripts.OnTextChanged(list.search,true)
                eq(list.rows[1].entry.id,3511)
                a.Adapter.CurrentZone=function() return 14 end
                a.Cooking.Sources=function(e)
                    if e.id~=3511 then return {} end
                    return {{kind="vendor",title="Test vendor",points={{area=14,map=1411,x=23,y=48}}}}
                end
                list.scopeTabs[2].scripts.OnClick()
                eq(list.rows[1].entry.id,3511);eq(list.rows[2].entry,nil)
                list.rows[1].scripts.OnClick(list.rows[1])
                assert(ui.questCard.copyText:find("Test vendor",1,true))
                ui.questCard:Hide()
                list.scopeTabs[1].scripts.OnClick()
                list.professionButton.scripts.OnClick()
                list.professions.tiles[333].scripts.OnClick()
                eq(list.search:GetText(),"")
                list.search:SetText("#7418");list.search.scripts.OnTextChanged(list.search,true)
                eq(list.rows[1].entry.id,7418);eq(list.rows[1].entry.recipe.output,nil)
                list.rows[1].scripts.OnClick(list.rows[1])
                assert(ui.questCard.copyText:find("Inferior Stamina",1,true))
                assert(not ui.questCard.copyText:find(a.RecipeBook.Name(185),1,true))
                ui.questCard:Hide()
                ui.SelectProfession(185);eq(a.RecipeBook.Selected(),185)
                eq(#a.Cooking.List(false,false,""),130)
            end)
        end
    end)

    test("Recipe tooltips in both API paths skip products and hidden scanners, deduplicate and show alts with Shift",function()
        for _,modern in ipairs({true,false}) do
            session("enUS",function(login,state,prefs)
                local tip,processor,enum,shift,secret=GameTooltip,TooltipDataProcessor,Enum,IsShiftKeyDown,issecretvalue
                local post,held,item,lines=nil,false,3873,{}
                GameTooltip=CreateFrame("GameTooltip","TestRecipeTip",UIParent)
                function GameTooltip:IsForbidden()return false end
                function GameTooltip:GetItem()return "Test", "item:"..item..":0" end
                function GameTooltip:AddDoubleLine(left,right)lines[#lines+1]=left.." "..right end
                IsShiftKeyDown=function() return held end
                issecretvalue=function(x)return x==987654 end
                Enum={TooltipDataType={Item=0}}
                TooltipDataProcessor=modern and {AddTooltipPostCall=function(kind,fn)eq(kind,0);post=fn end} or nil
                local a=login()
                GameTooltip:Show()
                local function hover()
                    if modern then post(GameTooltip,{id=item})
                    else GameTooltip.scripts.OnTooltipSetItem(GameTooltip) end
                end
                a.RecipeTooltip.Add(UIParent,{id=3873})
                if modern then post(GameTooltip,{id=987654}) end
                item=3845;hover();eq(#lines,0)
                prefs.characters["Player-11-777"]={name="Irek",realm="Realm B",knownRecipes={[3511]=true}}
                item=3873;hover();hover();eq(#lines,1)
                assert(lines[1]:find("Not checked",1,true))
                held=true;a.RecipeTooltip.Update()
                local popup=named.ForeverCompletionistRecipeAlts
                assert(popup:IsShown());eq(popup:NumLines(),2)
                eq(ForeverCompletionistRecipeAltsTextLeft2:GetText(),"Irek (Realm B)")
                held=false;a.RecipeTooltip.Update();eq(popup:IsShown(),false)
                GameTooltip.scripts.OnTooltipCleared(GameTooltip)
                a.RecipeBook.NoteLearned(3511)
                hover();eq(#lines,2);assert(lines[2]:find("Learned",1,true) and lines[2]:find("1/507",1,true))
                item=6328;hover();eq(#lines,3);assert(lines[3]:find("Cooking",1,true))
                a.UI.ToggleSettings()
                local toggle=a.UI.settingsPanel.recipes
                assert(toggle:GetChecked())
                toggle:SetChecked(false);toggle.scripts.OnClick(toggle)
                item=3873;hover();eq(#lines,3)
                GameTooltip,TooltipDataProcessor,Enum,IsShiftKeyDown,issecretvalue=tip,processor,enum,shift,secret
            end)
        end
    end)

    test("Trade medals count each profession independently, import silently and ignore duplicate learning events",function()
        session("enUS",function(login)
            local a=login()
            local notices={}
            a.Celebrations.Achievement=function(name)notices[#notices+1]=name end
            local ids={}
            for _,prof in ipairs({164,171}) do
                ids[prof]={}
                for id in pairs(a.RecipeBook.Catalog(prof)) do
                    if #ids[prof]<50 then table.insert(ids[prof],id) end
                end
                for i=1,24 do a.settings.tradeRecipes[ids[prof][i]]=true end
            end
            a.RecipeBook.Start()
            eq(#notices,0);eq(a.settings.achievements.trade_25,nil)
            a.RecipeBook.NoteLearned(ids[164][25]);a.RecipeBook.NoteLearned(ids[164][25])
            eq(#notices,1);assert(a.settings.achievements.trade_25>0)
            for _,prof in ipairs({164,171}) do
                for i=25,50 do a.settings.tradeRecipes[ids[prof][i]]=true end
            end
            a.RecipeBook.Start()
            eq(a.settings.achievements.workshop_2,0);eq(#notices,1)
            eq(a.settings.achievements.trade_75,nil)
            eq(a.settings.achievements.recipes_25,nil)
        end)
    end)

    test("Both profession grids follow the character and keep dimmed catalogs clickable",function()
        for _,language in ipairs({"enUS","plPL"}) do
            session(language,function(login)
                local native=GetProfessions
                GetProfessions=function() return 165,393,nil,356,185,129 end
                local a,send=login()
                local ui,b=a.UI,a.RecipeBook
                local initial={185,129,165,393,356,171,164,333,202,197,186,182,40}
                local function check(grid,order,n)
                    local last
                    for i,id in ipairs(order) do
                        local tile=grid.tiles[id]
                        local rect=bounds(tile,grid)
                        if i%2==0 then
                            eq(rect.y,last.y);assert(rect.x>last.x+last.w)
                        elseif last then
                            assert(rect.x<last.x and rect.y>last.y+last.h)
                        end
                        assert(rect.x>=0 and rect.y>=0 and rect.x+rect.w<=grid.width and rect.y+rect.h<=grid.height)
                        eq(tile.name:GetText(),b.Name(id))
                        assert(tile.name:GetUnboundedStringWidth()<=tile.name.width)
                        eq(tile.icon.desaturated,i>n)
                        if i<=n then eq(tile.alpha,1) else assert(tile.alpha>0 and tile.alpha<1) end
                        if i>n then
                            eq(tile.count:GetText(),a.Locale.Text("profession.catalog"))
                            assert(not tile.bar or not tile.bar:IsShown())
                        end
                        last=rect
                    end
                end
                local original=table.concat(b.order,",")
                SlashCmdList.FOREVERCOMPLETIONIST("professions")
                local picker=ui.collections.recipes.professions
                check(picker,initial,5)
                picker.tiles[182].scripts.OnClick()
                eq(b.Selected(),182)
                ui.collections.recipes.showProfessions()
                check(picker,initial,5)
                assert(picker.tiles[182].selected:IsShown())
                picker:Hide()
                ui.OpenChronicle()
                local frame=ui.chronicle
                local album=frame.album
                album.tabs.professions.scripts.OnClick()
                local p=album.professions
                assert(p.grid:IsVisible() and not p.list:IsVisible() and not album.list:IsVisible())
                assert(p.note:GetUnboundedStringWidth()<=p.note.width)
                check(p.grid,initial,5)
                local last=0
                local map=bounds(album.zoneMap,frame)
                for _,key in ipairs({"overview","world","dungeons","other","collections","professions","sets",
                    "earned","reputations","raids","bosses","secrets"}) do
                    local r=bounds(album.tabs[key],frame)
                    local title=album.tabs[key].name
                    assert(title:GetUnboundedStringWidth()<=title:GetWidth(),title.text)
                    assert(last+4<=r.y and r.y+r.h<map.y and r.h>=27)
                    last=r.y+r.h
                end
                local left,right=bounds(album.zoneLink,frame),bounds(album.guide,frame)
                assert(left.y==right.y and left.y>map.y+map.h and left.x+left.w<right.x)
                eq(left.x,map.x);eq(right.x+right.w,map.x+map.w)
                local zoneName=frame.zone:GetText()
                frame.zone:SetText("The Temple of Atal'Hakkar")
                a.AchievementAlbum.Render(frame)
                local zone=bounds(album.zone,frame)
                assert(zone.y+zone.h<=map.y+map.h)
                frame.zone:SetText(zoneName);a.AchievementAlbum.Render(frame)
                p.grid.tiles[182].scripts.OnClick()
                eq(p.profession,182);eq(p.list.missing.enabled,false)
                assert(p.list.rows[1].entry.status=="inactive")
                p.list.back.scripts.OnClick()
                GetProfessions=function() return 182,nil,185 end
                send("SKILL_LINES_CHANGED");drain()
                local changed={185,182,129,171,164,333,202,165,197,186,393,356,40}
                check(p.grid,changed,2)
                eq(table.concat(b.order,","),original)
                frame:Hide()
                ui.collections.recipes.showProfessions()
                check(picker,changed,2)
                GetProfessions=native
            end)
        end
    end)

    test("Chronicle profession lists retain page and search through recipe details without changing compact filters",function()
        session("enUS",function(login,_,prefs)
            local a=login()
            local ui,b=a.UI,a.RecipeBook
            local function click(button) button.scripts.OnClick(button) end
            ui.SelectProfession(185)
            ui.collections.recipes.search:SetText("Steak")
            prefs.onlyMissingRecipes=true
            b.NoteLearned(3511)
            ui.OpenChronicle()
            local f=ui.chronicle
            local album=f.album
            click(album.tabs.professions)
            local p=album.professions
            local list=p.list
            assert(p.grid.tiles[164].bar:IsShown() and p.grid.tiles[164].bar.value>0)
            click(p.grid.tiles[164])
            assert(list:IsVisible() and not p.grid:IsVisible() and album.tabs.dungeons:IsVisible())
            eq(p.profession,164);eq(list.page,1);eq(list.search:GetText(),"")
            assert(not list.missing:GetChecked() and list.missing.enabled)
            local last=bounds(list.rows[#list.rows],album.panel)
            local nextPage=bounds(list.next,album.panel)
            assert(last.y+last.h<nextPage.y and nextPage.y+nextPage.h<=album.panel.height)
            click(list.next);eq(list.page,2)
            local second=list.rows[1].entry
            click(list.rows[1]);assert(f.page:IsVisible() and f.pageBack.text:find("Back to recipes",1,true))
            click(f.pageBack)
            eq(list.page,2);eq(list.rows[1].entry.id,second.id)
            list.search:SetText("#3873");list.search.scripts.OnTextChanged(list.search,true)
            eq(list.page,1);eq(list.rows[1].entry.id,3511)
            click(list.rows[1]);click(f.pageBack)
            eq(list.search:GetText(),"#3873")
            click(list.missing.captionButton)
            assert(list.empty:IsVisible() and not list.rows[1]:IsVisible())
            click(list.back);click(p.grid.tiles[333])
            eq(list.search:GetText(),"");eq(list.missing.enabled,false)
            assert(not list.missing:GetChecked() and list.rows[1]:IsVisible())
            click(album.tabs.reputations);assert(not p:IsVisible() and album.panel.page:IsVisible())
            click(album.tabs.professions);assert(p.grid:IsVisible() and not album.panel.page:IsVisible())
            click(album.tabs.collections);assert(album.list:IsVisible() and not p:IsVisible())
            click(f.viewTabs.achievements)
            local medals=f.achievements
            medals.selected,medals.criteriaPage="trade_25",1
            a.AchievementPanel.Render(medals)
            local step=medals.detail.lines[1]
            eq(step.step.view,"profession")
            eq(step.icon.texture,a.RecipeBook.Icon(step.step.item))
            click(step)
            assert(list:IsVisible() and not medals:IsVisible() and album.tabs.professions:IsVisible())
            eq(p.profession,step.step.item)
            eq(b.Selected(),185);eq(ui.collections.recipes.search:GetText(),"Steak")
            eq(prefs.onlyMissingRecipes,true)
        end)
    end)

    test("Only trained professions and attainable thresholds affect the active achievement denominator",function()
        session("plPL",function(login,state,prefs)
            local native=GetProfessions
            GetProfessions=function() return 2938,nil,2946,nil,2939 end
            local a,send=login()
            local b,ui=a.RecipeBook,a.UI
            assert(b.Active(164) and b.Active(186) and b.Active(185))
            eq(b.Active(171),false)
            local score=a.Achievements.Read()
            eq(score.total,102);eq(score.maximum,2175)
            eq(score.byID.collections_all.total,10)
            assert(score.byID.recipes_all and score.byID.chef_all and score.byID.picnic_all)
            eq(score.byID.workshop_2,nil)
            eq(#score.byID.trade_25.details,1);eq(score.byID.trade_25.details[1].item,164)
            eq(score.byID.trade_250.details[1].item,164)
            -- Neither historical knowledge nor selecting a catalog is membership.
            for id in pairs(b.Catalog(171)) do a.settings.tradeRecipes[id]=true end
            b.Sync()
            prefs.onlyMissingRecipes=true
            ui.SelectProfession(171)
            local list=ui.collections.recipes
            eq(list.rows[1].entry.status,"inactive");eq(list.missing.enabled,false)
            list.showProfessions()
            eq(list.professions.tiles[171].count:GetText(),"Katalog")
            list.professions:Hide()
            eq(ui.collectionNav.count:GetText(),"—")
            local rows,counts=a.Cooking.List(nil,true,"",nil,nil,nil,171)
            eq(counts.target,0);eq(counts.owned,0);eq(counts.ready,false);eq(#rows,0)
            eq(a.NextStep.Recipe(list.rows[1].entry),nil)
            eq(prefs.characters[state.guid].knownRecipes[list.rows[1].entry.id],nil)
            for _,g in ipairs(a.Explorer.LocalGroups(14)) do assert(g.view~="recipes") end
            eq(a.Achievements.Read().total,score.total)
            ui.SelectProfession(164);assert(list.missing.enabled and list.missing:GetChecked())
            GetProfessions=function() return nil,2943,nil,2942 end
            send("SKILL_LINES_CHANGED");drain()
            score=a.Achievements.Read()
            eq(score.total,92);eq(score.maximum,1965)
            eq(score.byID.trade_25.details[1].item,129)
            eq(score.byID.trade_75,nil)
            eq(score.byID.collections_all.total,9)
            eq(score.byID.recipes_all,nil);eq(score.byID.chef_all,nil);eq(score.byID.picnic_all,nil)
            GetProfessions=native
        end)
    end)

    test("A profession change retires old data, keeps medals and refreshes the open detail without changing its identity",function()
        session("enUS",function(login,state,prefs)
            local native=GetProfessions
            local a,send=login()
            local book=a.RecipeBook
            local id=3511
            local spells={id}
            for spell in pairs(book.Catalog(164)) do
                if spell~=id and #spells<25 then spells[#spells+1]=spell end
            end
            for _,spell in ipairs(spells) do book.NoteLearned(spell) end
            eq(book.Count(164),25)
            local earned=a.settings.achievements.trade_25
            assert(earned and prefs.characters[state.guid].knownRecipes[id])
            SlashCmdList.FOREVERCOMPLETIONIST("ach");drain()
            local p=a.UI.chronicle.achievements
            p.selected,p.criteriaPage="trade_250",1;a.AchievementPanel.Render(p);assert(p.detail:IsShown())
            GetProfessions=function()return nil,nil,185 end
            send("SKILL_LINES_CHANGED");drain()
            eq(p.selected,nil);eq(p.detail:IsShown(),false)
            eq(book.Count(164),0);eq(prefs.characters[state.guid].knownRecipes[id],nil)
            eq(a.Achievements.Read().byID.trade_25,nil)
            eq(a.settings.achievements.trade_25,earned)
            p.selected="mounts_5";a.AchievementPanel.Render(p)
            GetProfessions=function()return 164,nil,185 end
            send("SKILL_LINES_CHANGED");drain()
            eq(p.detail.medal.row.id,"mounts_5")
            eq(book.Count(164),0)
            eq(a.Achievements.Read().byID.trade_25.earned,earned)
            local previous=GetProfessionInfo
            GetProfessionInfo=function()error("skill list not available")end
            send("SKILL_LINES_CHANGED");drain()
            assert(book.Active(164))
            GetProfessions,GetProfessionInfo=native,previous
        end)
    end)

    test("Absent professions cannot block collections or grant fake completion while loading",function()
        session("enUS",function(login)
            local native=GetProfessions
            GetProfessions=nil
            local a,send=login()
            eq(a.RecipeBook.Active(185),nil)
            SlashCmdList.FOREVERCOMPLETIONIST("professions")
            local tile=a.UI.collections.recipes.professions.tiles[185]
            eq(tile.count:GetText(),"—");eq(tile.alpha,1);eq(tile.icon.desaturated,false)
            eq(a.Achievements.Read().byID.collections_all.total,nil)
            for _,view in ipairs({"mounts","companions","toys","tabards"}) do
                a.UI.collections[view].provider.List=function() return {},{ready=true,owned=1,target=1} end
            end
            local function complete()
                for _,view in ipairs({"mounts","companions","toys","tabards","books","keys"}) do
                    a.Achievements.Collection(view,{},1,1,true)
                end
                a.Achievements.Collection("flights",{{name="FP",status="owned",continent=1414}},1,1,true)
                a.Achievements.Collection("exploration",{{status="owned",map=14,name="Test",done=1,total=1}},1,1,true)
                a.Achievements.Collection("rares",{{id=14,name="Test",total=1,mobs={{status="kill"}}}},1,1,true)
            end
            complete()
            eq(a.settings.achievements.collections_all,nil)
            GetProfessions=function()return nil,nil,nil,nil,nil end
            send("SKILL_LINES_CHANGED");drain()
            complete()
            local score=a.Achievements.Read()
            eq(score.total,91);eq(score.maximum,1960)
            eq(score.byID.collections_all.done,9);eq(score.byID.collections_all.total,9)
            eq(score.byID.collections_all.earned,0)
            eq(#score.byID.collections_all.details,9)
            eq(score.byID.trade_25,nil);eq(score.byID.workshop_2,nil)
            eq(select(2,a.UI.CollectionSnapshot("recipes")),nil)
            GetProfessions=native
        end)
    end)

    test("Achievement catalog has 103 stable medals, unique icons, translations and three secrets", function()
        local before = KH.Locale.Current()
        for _, lang in ipairs({"enUS", "plPL"}) do
            KH.Locale.Set(lang)
            local _, model = medalModel()
            local book = model.Read()
            eq(book.total,103);eq(book.maximum,2200);eq(book.points,0)
            local ids, icons, hidden = {}, {}, 0
            for i, row in ipairs(book.rows) do
                local spec = KH.AchievementCatalog[i]
                assert(not ids[row.id] and not icons[spec[5]])
                ids[row.id], icons[spec[5]] = true, true
                local locale = KH.LocaleBundles[lang].strings
                assert(locale["aw."..row.id] and locale["aw.how."..(spec[6] and row.id or row.metric)])
                assert(not row.description:find("%%d"))
                if row.hidden then
                    hidden = hidden + 1
                    eq(row.details,nil);eq(row.done,nil);eq(row.total,nil)
                    eq(row.name,locale["aw.secret"])
                end
            end
            eq(hidden,3)
        end
        KH.Locale.Set(before)
    end)

    test("Old progress is silent, unavailable or empty data awards nothing, continents use only the correct quest groups", function()
        local a, m, ids, notices = medalModel()
        local s=medalSummary()
        s.unknown=2;m.Quests(s);eq(next(ids),nil)
        s.unknown=0;s.zones[1].loaded=false;m.Quests(s);eq(next(ids),nil)
        s.zones[1].loaded=true;m.Quests(s)
        eq(ids.quests_1000,0);eq(ids.eastern_all,0);eq(ids.kalimdor_all,nil)
        eq(ids.dungeons_all,0);eq(ids.quests_all,nil);eq(ids.world_5,nil)
        m.Collection("keys",{},0,0,true);eq(ids.keys_all,nil)
        m.Collection("keys",{},5,10,true);m.Collection("books",{},14,40,true)
        eq(ids.bookkeys_all,0);eq(#notices,0)
        local score=m.Read().points
        for _=1,15 do m.Quests(s);m.Collection("books",{},14,40,true) end
        eq(score,m.Read().points);eq(#notices,0)
        local alt, other=medalModel()
        eq(other.Read().points,0)
        alt.settings.achievements=ids
        other.Quests(s);eq(other.Read().points,score)
        s.zones[1].done=55;s.zones[3].done=11
        s.ultraCompletionist=true;m.TurnIn(99);m.Quests(s)
        eq(ids.loremaster_all,0);eq(#notices,0)
    end)

    test("One real turn-in can unlock several medals but shows one banner, once, and only for the correct faction", function()
        session("enUS",function(_,state)
            local a,m,ids,notices=medalModel()
            local s=medalSummary()
            s.done=99;s.raidFlags[6502]=true;m.Quests(s)
            eq(ids.onyxia_1,nil);eq(#notices,0)
            state.level=60
            local race=UnitRace
            UnitRace=function() return "Troll","Troll" end
            a.Adapter.Index=function() return {[14]={[5]=true}} end
            m.TurnIn(5)
            s.done=100;s.zones[1].done=55;s.rows={{id=5,group="main",progressStatus="done"}}
            s.raidFlags[6602],s.raidFlags[97252]=true,true
            m.Quests(s)
            eq(ids.quests_100,time());eq(ids.home_1,time());eq(ids.raid_all,time())
            eq(#notices,1);eq(notices[1].points,135)
            m.TurnIn(5);m.Quests(s);eq(#notices,1)
            local _,nextModel,other=medalModel()
            state.faction="Alliance"
            s.raidFlags[6502]=nil;nextModel.Quests(s)
            eq(other.home_1,nil);eq(other.onyxia_1,nil)
            s.raidFlags[6502]=true;nextModel.Quests(s);eq(other.onyxia_1,0)
            UnitRace=race
        end)
    end)

    test("Mixed challenges match the same outdoor zone and require documented rare kills", function()
        local a,m,ids=medalModel()
        local s=medalSummary()
        m.Quests(s)
        local rare={{id=12, name="Elwynn", total=1, mobs={{status="account"}}},
            {id=33, name="Dungeon", dungeon=true,total=1,mobs={{status="journal"}}}}
        local explored={{map=114,name="Durotar",status="owned",done=5,total=5}}
        m.Collection("exploration",explored,5,10,true)
        for _, state in ipairs({"account","seen","manual","unknown","kill"}) do
            rare[1].mobs[1].status=state
            m.Collection("rares",rare,2,2,true)
            eq(ids.perfect_1,nil)
            if state~="kill" then eq(ids.hunting_1,nil);eq(ids.rares_all,nil) end
        end
        eq(ids.hunting_1,0);eq(ids.rares_all,0)
        explored[1].map=112;m.Collection("exploration",explored,5,10,true)
        eq(ids.perfect_1,0)
    end)

    test("Collection toggles cannot create achievements and city reputation never treats missing data as exalted", function()
        session("plPL",function(_,_,prefs)
            local a,m,ids=medalModel()
            a.UI.collections.mounts={paidPreference="shop",provider={List=function(paid,_,_,wide)
                assert(not wide and not paid)
                return {},{owned=4,target=28,ready=true}
            end}}
            prefs.shop=true
            m.Collection("mounts",{},35,35,true)
            eq(ids.mounts_5,nil);eq(ids.mounts_all,nil)
            local city={group="cities"}
            local rows={{name="A",guide=city,rank=8},{name="B",guide=city}}
            a.Reputations.List=function() return rows,{{name="C",rank=7}} end
            m.Reputations(true);eq(ids.cities_all,nil);eq(ids.exalted_1,0)
            rows[2].rank=8;m.Reputations();eq(ids.cities_all,time())
        end)
    end)

    test("History and real turn-ins combine exactly once for daily, streak and cross-zone challenges",function()
        statsSession("enUS",function()
            local a,m,ids,notices=medalModel()
            local stats=a.settings.statistics
            stats.longest=7;stats.best.count=50
            local s=medalSummary()
            s.rows={{id=11,zoneOrSort=14},{id=12,zoneOrSort=17},{id=13,zoneOrSort=12}}
            for i=1,23 do stats.archive.questie[i]={stamp=time(),id=11} end
            stats.archive.rested[1]={day=date("%Y-%m-%d"),id=12}
            stats.archive.live[1]={stamp=time()-86400,id=13}
            m.History();m.Quests(s)
            eq(ids.streak_7,0);eq(ids.best_50,0);eq(ids.busy_1,nil)
            m.History();m.Quests(s);eq(ids.busy_1,nil);eq(#notices,0)
            stats.archive.live[2]={stamp=time(),id=13}
            m.TurnIn(13);m.Quests(s)
            eq(ids.busy_1,time());eq(#notices,1)
            m.Quests(s);eq(#notices,1)
        end)
    end)

    test("Chronicle cards reset native frames, parchment, icons and meters between achievement filters",function()
        for _,lang in ipairs({"plPL","enUS"}) do
            statsSession(lang,function(login)
                local a=login()
                local _,model,ids=medalModel()
                model.Quests(medalSummary())
                ids.quests_10=time()
                a.Achievements.Read=model.Read
                local points=model.Read().points
                a.AchievementPanel.Open()
                local p=a.UI.chronicle.achievements
                local function click(button) button.scripts.OnClick(button) end
                local function verify(card)
                    local row=card.row
                    local earned=row.earned~=nil
                    assert(card.iconRim.texture:find("UI-Achievement-IconFrame",1,true))
                    assert(card.band.texture:find("Parchment-Horizontal",1,true))
                    eq(card.band:IsShown(),earned)
                    eq(card.icon.desaturated,not earned)
                    eq(card.icon.alpha,row.hidden and .45 or earned and 1 or .84)
                    eq(card.bar:IsShown(),not row.hidden and (earned or row.done~=nil))
                    if earned then
                        eq(card.bar.value,1)
                        assert(card.bar.barColor[2]>card.bar.barColor[1])
                    elseif card.bar:IsShown() and row.ratio<1 then
                        assert(card.bar.barColor[2]<card.bar.barColor[1])
                    end
                    eq(card.score.justifyH,"RIGHT")
                    eq(card.score.text,a.Locale.Text("aw.points",row.points))
                    local title,score=bounds(card.title,card),bounds(card.score,card)
                    local bar,progress=bounds(card.bar,card),bounds(card.progress,card)
                    local description=bounds(card.description,card)
                    assert(card.description:GetStringHeight()<=description.h,card.description.text)
                    assert(title.x+title.w<score.x and score.x+score.w<bounds(card.arrow,card).x)
                    assert(description.x+description.w<=score.x+score.w)
                    assert(description.y+description.h<progress.y and bar.x+bar.w<progress.x)
                    assert(card.score:GetUnboundedStringWidth()<=card.score.width)
                    assert(card.title:GetUnboundedStringWidth()<=card.title.width)
                end
                for _,c in ipairs(p.overview.cards) do if c:IsVisible() then verify(c) end end
                click(p.nav.quest)
                local reused=p.list.cards[1]
                eq(reused.row.earned,time())
                verify(reused)
                eq(p.list.cards[2].row.earned,0)
                eq(p.list.cards[2].progress.text,a.Locale.Text("aw.earned"))
                click(reused)
                verify(p.detail.medal)
                assert(not p.detail.medal.arrow:IsShown())
                click(p.detail.back)
                click(p.list.filters.missing)
                verify(reused)
                assert(reused.bar:IsVisible() and reused.arrow:IsShown())
                click(p.nav.hidden)
                verify(reused)
                assert(not reused.arrow:IsShown() and not reused.enabled)
                eq(reused.progress.text,"?")
                local visited=0
                for _,tab in pairs(p.nav) do
                    click(tab)
                    if p.list:IsVisible() then
                        repeat
                            for _,c in ipairs(p.list.cards) do
                                if c:IsVisible() then verify(c);visited=visited+1 end
                            end
                            if not p.next:IsShown() or not p.next.enabled then break end
                            click(p.next)
                        until false
                    end
                end
                eq(visited,103)
                eq(model.Read().points,points)
            end)
        end
    end)

    test("Achievement header separates points and medals and caps milestones at the character limit",function()
        for _,lang in ipairs({"plPL","enUS"}) do
            statsSession(lang,function(login)
                local a=login()
                local _,model=medalModel()
                local book=model.Read()
                a.Achievements.Read=function() return book end
                a.AchievementPanel.Open()
                local p=a.UI.chronicle.achievements
                local hero=p.score.parent
                local function verify(points,maximum,earned,total,target)
                    book.points,book.maximum,book.earned,book.total=points,maximum,earned,total
                    a.AchievementPanel.Render(p)
                    eq(p.score.text,tostring(points))
                    eq(p.maximum.text,"/ "..maximum)
                    eq(p.count.text,a.Locale.Text("aw.counter",earned,total))
                    eq(p.percent.text,math.floor(100*earned/total).."%")
                    assert(math.abs(p.bar.value-earned/total)<1e-8)
                    local hint=target and a.Locale.Text("aw.milestone",target-points,target)
                        or a.Locale.Text("aw.all_points")
                    eq(p.milestone.text,hint)
                    eq(p.milestone.textColor[2]>p.milestone.textColor[1],target==nil)
                    for _,label in ipairs({p.scoreCaption,p.score,p.maximum,p.milestone,p.count,p.percent}) do
                        local box=bounds(label,hero)
                        assert(label:GetUnboundedStringWidth()<=box.w,label.text)
                        assert(box.y>=0 and box.y+box.h<=hero.height and box.x+box.w<=hero.width)
                    end
                    local caption,score,limit=bounds(p.scoreCaption,hero),bounds(p.score,hero),bounds(p.maximum,hero)
                    local milestone,divider=bounds(p.milestone,hero),bounds(p.separator,hero)
                    local count,percent,bar=bounds(p.count,hero),bounds(p.percent,hero),bounds(p.bar,hero)
                    assert(caption.y+caption.h<score.y and score.y+score.h<milestone.y)
                    assert(score.x+score.w<limit.x and limit.x+limit.w<divider.x)
                    assert(milestone.x+milestone.w<divider.x and divider.x+divider.w<count.x)
                    assert(count.x+count.w<percent.x and math.max(count.y+count.h,percent.y+percent.h)<bar.y)
                end
                verify(0,1975,0,92,50)
                verify(105,1975,11,92,150)
                eq(p.milestone.text,lang=="plPL" and "Jeszcze 45 pkt do 150" or "45 points to reach 150")
                p.nav.quest.scripts.OnClick(p.nav.quest)
                p.list.filters.missing.scripts.OnClick(p.list.filters.missing)
                eq(p.score.text,"105");eq(p.percent.text,"11%")
                verify(150,1975,14,92,200)
                verify(1950,1975,91,92,1975)
                verify(1975,1975,92,92,nil)
                verify(1975,2000,92,93,2000)
                verify(2195,2200,102,103,2200)
                verify(2200,2200,103,103,nil)
                verify(2000,2000,93,93,nil)
            end)
        end
    end)

    test("Achievement sidebar keeps its totals across filters and shows selection independently of completion",function()
        for _,lang in ipairs({"plPL","enUS"}) do
            statsSession(lang,function(login)
                local a=login()
                local _,model,ids=medalModel()
                model.Quests(medalSummary())
                a.Achievements.Read=model.Read
                a.AchievementPanel.Open()
                local p=a.UI.chronicle.achievements
                local function click(button) button.scripts.OnClick(button) end
                local function verify(selected)
                    local book=model.Read()
                    local icons,seen={},0
                    for key,tab in pairs(p.nav) do
                        seen=seen+1
                        local texture=tab.icon.texture
                        assert(texture:find("Interface\\Icons\\",1,true) and not icons[texture])
                        icons[texture]=true
                        eq(tab.active:IsShown(),key==selected)
                        eq(tab.accent:IsShown(),key==selected)
                        eq(tab.enabled,key~=selected or p.selected~=nil)
                        local icon,name=bounds(tab.icon,tab),bounds(tab.name,tab)
                        assert(icon.x+icon.w<name.x and tab.name:GetUnboundedStringWidth()<=name.w,tab.name.text)
                        if key=="overview" then
                            assert(not tab.bar and not tab.count and not tab.check)
                        else
                            local group=book.categories[key]
                            local done=group.done==group.total
                            eq(tab.check:IsShown(),done)
                            eq(tab.bar.value,group.done/group.total)
                            eq(tab.bar.barColor[2]>tab.bar.barColor[1],done)
                            eq(tab.count.text,a.Locale.Text("chronicle.fraction",group.done,group.total))
                            local bar,count,check=bounds(tab.bar,tab),bounds(tab.count,tab),bounds(tab.check,tab)
                            assert(name.x+name.w<check.x and check.x+check.w<=tab.width)
                            assert(name.y+name.h<count.y and check.y+check.h<count.y)
                            assert(bar.x+bar.w<count.x and count.x+count.w<=tab.width)
                            assert(count.y+count.h<=tab.height and tab.count:GetUnboundedStringWidth()<=count.w)
                        end
                    end
                    eq(seen,9)
                end
                verify("overview")
                click(p.nav.quest);verify("quest")
                click(p.list.filters.missing);verify("quest")
                click(p.list.cards[1]);verify("quest")
                click(p.nav.quest);assert(not p.selected)
                local last
                for _,row in ipairs(model.Read().rows) do
                    if row.category=="collection" then ids[row.id]=0;last=row.id end
                end
                click(p.nav.collection);verify("collection")
                assert(p.nav.collection.check:IsShown())
                click(p.nav.hidden);verify("hidden")
                assert(not p.list.cards[1].enabled)
                ids[last]=nil
                a.AchievementPanel.Render(p)
                verify("hidden")
                assert(not p.nav.collection.check:IsShown())
            end)
        end
    end)

    test("Achievement details reuse zone art, rank only unfinished goals and keep the nearest highlight on page one",function()
        for _,lang in ipairs({"plPL","enUS"}) do
            statsSession(lang,function(login)
                local a=login()
                local _,model,ids=medalModel()
                local s=medalSummary()
                for i=1,5 do
                    table.insert(s.zones,{category="world",zoneID=900+i,zoneName="Area "..i,done=i,total=10})
                end
                model.Quests(s)
                a.Achievements.Read=model.Read
                a.AchievementPanel.Open()
                local p=a.UI.chronicle.achievements
                local lines=p.detail.lines
                local function show(id)
                    p.selected,p.criteriaPage=id,1
                    a.AchievementPanel.Render(p)
                end
                local iconForMap=a.Explorer.IconForMap
                a.Explorer.IconForMap=function() return 388800 end
                show("world_10")
                a.Explorer.IconForMap=iconForMap
                local first=lines[1]
                eq(first.label.text,"Durotar");eq(first.icon.texture,388800)
                eq(first.value.text,"54 / 55")
                assert(first.closest:IsVisible() and first.band:IsVisible() and first.arrow:IsVisible())
                eq(first.closest.text,a.Locale.Text("aw.closest"))
                assert(first.bar:IsVisible() and not first.check:IsVisible())
                eq(first.bar.value,54/55)
                for i=2,6 do assert(not lines[i].closest:IsShown()) end
                local name,tag,value=bounds(first.label,first),bounds(first.closest,first),bounds(first.value,first)
                local bar,arrow=bounds(first.bar,first),bounds(first.arrow,first)
                assert(name.x+name.w<tag.x and tag.x+tag.w<value.x and value.x+value.w<arrow.x)
                assert(name.y+name.h<bar.y and bar.y+bar.h<first.height and bar.x+bar.w<arrow.x)
                p.next.scripts.OnClick(p.next)
                eq(p.criteriaPage,2)
                assert(not first.closest:IsShown() and not first.band:IsShown() and not lines[3]:IsShown())
                eq(lines[2].label.text,"Elwynn")
                assert(lines[2].check:IsShown() and lines[2].bar.barColor[2]>lines[2].bar.barColor[1])
                ids.world_10=0
                show("world_10");assert(not first.closest:IsShown())
                show("quests_2000")
                assert(not first.closest:IsShown() and not first.arrow:IsShown() and not first.bar:IsShown())
                assert(p.detail.medal.bar:IsVisible())
            end)
        end
    end)

    test("Achievement details clear recycled portraits, distinguish unknown data and show progress of prerequisite medals",function()
        statsSession("enUS",function(login)
            local a=login()
            local source,model=medalModel()
            local s=medalSummary()
            table.insert(s.zones,{category="dungeons",zoneID=16919,zoneName="Hall of Thanes",done=3,total=4})
            model.Quests(s)
            model.Collection("keys",{{name="Workshop Key",icon=55511,status="owned"},
                {name="Crescent Key",icon=55512,status="missing"}},5,10,true)
            model.Collection("sets",{{name="Unknown set",done=1,total=8,unknown=7}},0,1,true)
            source.Reputations.List=function()
                return {{name="Orgrimmar",guide={group="cities"},rank=7},
                    {name="Thunder Bluff",guide={group="cities"},rank=8}},{}
            end
            model.Reputations(true)
            local points=model.Read().points
            a.Achievements.Read=model.Read
            a.AchievementPanel.Open()
            local p=a.UI.chronicle.achievements
            local one,two=p.detail.lines[1],p.detail.lines[2]
            local function show(id)
                p.selected,p.criteriaPage=id,1
                a.AchievementPanel.Render(p)
                eq(p.selected,id)
            end
            local portrait=SetPortraitTextureFromCreatureDisplayID
            SetPortraitTextureFromCreatureDisplayID=function(texture,id) texture:SetTexture(id) end
            show("dungeons_10")
            eq(one.icon.portraitDisplay,a.DungeonRunStages[16919].portrait.display)
            eq(one.bar.value,.75)
            show("keys_all")
            eq(one.icon.texture,55512);eq(one.icon.portraitDisplay,nil);eq(one.icon.uv[1],.07)
            assert(one.arrow:IsShown() and not one.bar:IsShown() and not one.closest:IsShown())
            assert(not one.check:IsShown() and two.check:IsShown() and not two.bar:IsShown())
            show("dungeons_10")
            eq(one.icon.texture,a.DungeonRunStages[16919].portrait.display)
            SetPortraitTextureFromCreatureDisplayID=portrait
            show("sets_1")
            eq(one.value.text,"—");assert(not one.bar:IsShown() and not one.check:IsShown())
            show("collections_all")
            eq(one.icon.texture,a.Skin.CollectionIcon("keys"))
            eq(one.bar.value,.5)
            assert(one.closest:IsShown() and not one.arrow:IsShown())
            show("cities_all")
            eq(one.value.text,"Revered");eq(two.value.text,"Exalted")
            assert(not one.bar:IsShown() and not one.closest:IsShown() and two.check:IsShown())
            show("keymaster_all")
            local book=model.Read()
            eq(one.icon.texture,book.byID.keys_all.icon);eq(one.bar.value,.5)
            eq(two.icon.texture,book.byID.dungeons_10.icon);eq(two.bar.value,.1)
            assert(one.closest:IsShown() and not one.arrow:IsShown())
            eq(book.byID.keymaster_all.done,0);eq(book.byID.keymaster_all.details[1].total,1)
            eq(book.points,points)
        end)
    end)

    test("Achievement tabs, filter, criteria, shortcut, return path and preview work in PL and EN",function()
        for _,lang in ipairs({"plPL","enUS"}) do
            statsSession(lang,function(login)
                local a,send=login()
                local slash=SlashCmdList.FOREVERCOMPLETIONIST
                local function click(button) button.scripts.OnClick(button) end
                inCombat=true;slash("ach");eq(a.UI.chronicle,nil);inCombat=false
                slash(lang=="enUS" and "achievements" or "osiagniecia");drain()
                local f=a.UI.chronicle
                local p=f.achievements
                assert(p:IsVisible() and p.overview:IsVisible() and not f.album:IsVisible())
                assert(not f.viewTabs.achievements.badge:IsShown() and f.viewTabs.statistics.badge:IsShown())
                click(p.nav.collection);click(p.next);eq(p.page,2)
                click(p.list.filters.missing);eq(p.page,1);eq(p.filter,"missing")
                click(p.nav.hidden);eq(p.filter,"all")
                assert(not p.list.cards[1].enabled and not p.list.cards[1].bar:IsShown())
                a.Achievements.Quests(medalSummary())
                click(p.nav.world);click(p.next)
                local card=p.list.cards[5]
                eq(card.row.id,"world_10")
                click(card);eq(p.detail.lines[1].label.text,"Durotar")
                local target
                local real=a.UI.OpenChronicleZone
                a.UI.OpenChronicleZone=function(host,id,filter)
                    eq(host,f);eq(filter,"remaining");target=id
                end
                click(p.detail.lines[1]);eq(target,14);a.UI.OpenChronicleZone=real
                click(p.detail.back);eq(p.page,2)
                click(f.viewTabs.statistics);assert(not p:IsVisible())
                slash("ach");assert(p:IsVisible())
                a.Celebrations.Toggle(true)
                local score=a.Achievements.Read().points
                slash("preview ach")
                local toast=a.Celebrations.frame
                assert(toast and toast:IsShown());eq(toast.name.text,a.Locale.Text("aw.world_10"))
                eq(a.Achievements.Read().points,score)
                toast.scripts.OnUpdate(toast,7.1);inCombat=true
                a.Celebrations.Achievement("Later",123,5);assert(not toast:IsShown())
                inCombat=false;send("PLAYER_REGEN_ENABLED");eq(toast.name.text,"Later")
                a.Celebrations.Toggle(false);assert(not toast:IsShown())
                f:Hide()
            end)
        end
    end)

    test("All original 93 medals and 2000 points are reachable independently of bosses and world discoveries",function()
        session("enUS",function(_,state)
            local a,m,ids,notices=medalModel()
            local s = {loaded=true,done=2399,total=2400,unknown=0,zones={},rows={},raidFlags={[6602]=true,[97252]=true}}
            local exp,rare,cities={},{},{}
            local race=UnitRace
            UnitRace=function()return "Troll","Troll" end
            state.level=60
            a.Adapter.Index=function() return {[14]={[1]=true}} end
            for i=1,10 do
                local area = 13+i
                local name = "Zone "..i
                s.zones[#s.zones+1]={zoneID=area,category="world",continent=i<5 and "kalimdor" or "eastern",
                    zoneName=name,done=i==1 and 9 or 10,total=10}
                s.zones[#s.zones+1]={zoneID=i+100,category="dungeons",zoneName=name,done=10,total=10}
                s.rows[i]={id=i,zoneOrSort=area,group="main",progressStatus="done"}
                exp[i]={map=100+area,name=name,done=30,total=30,status="owned"}
                rare[i]={id=area,name=name,total=10,mobs={}}
                for j=1,10 do rare[i].mobs[j]={status="kill"} end
                if i<=5 then cities[i]={name=name,rank=8,guide={group="cities"}} end
            end
            a.Reputations.List=function() return cities,{} end
            m.Reputations(true)
            local stats=a.settings.statistics
            stats.best.count,stats.longest=65,30
            for i=1,65 do stats.archive.live[i]={stamp=time(),id=i%7+1} end
            m.History();m.Quests(s)
            for _,key in ipairs({"mounts","companions","toys","tabards"}) do
                a.UI.collections[key]={provider={List=function()return {},{ready=true,owned=55,target=55} end}}
                m.Collection(key,{},55,55,true)
            end
            for _,key in ipairs({"books","recipes","keys"}) do m.Collection(key,{},130,130,true) end
            m.Collection("rares",rare,100,100,true)
            m.Collection("exploration",exp,300,300,true)
            local flights={}
            for i=1,34 do flights[i]={status="owned",name="Flight "..i,continent=i<=21 and 1414 or 1415} end
            m.Collection("flights",flights,34,34,true)
            m.Collection("sets",{},5,10,true)
            m.Professions({order={164,197}, Active=function()return true end, Name=tostring, Count=function()return 270,450,450 end},true)
            eq(#notices,0);eq(ids.perfect_1,0);eq(ids.perfect_10,nil)
            eq(ids.forever_all,nil);eq(ids.home_1,nil)
            s.zones[1].done=10;s.done=2400
            m.TurnIn(1);m.Quests(s)
            local full=m.Read()
            eq(full.earned,93);eq(full.points,2000);eq(#notices,1)
            local extra={bosses=true,clears=true,raidBoss=true,plaguelands=true,discoveries=true}
            for _, row in ipairs(full.rows) do
                if row.earned then eq(row.ratio,1) else assert(extra[row.metric],row.id) end
            end
            ids.forever_all,ids.home_1=nil,nil
            local other,b=medalModel()
            other.settings.achievements=ids
            b.History();eq(b.Read().earned,92);eq(ids.forever_all,0)
            UnitRace=race
        end)
    end)

    test("Gear wardrobe reads both live chest probes and falls back only with a valid appearance",function()
        local old=C_TransmogCollection
        local probes={[2870]={64064,157016,true}, [276739]={63895,309762,true},
            [16666]={68041,162981,false}, [16667]={68042,162982,false}}
        C_TransmogCollection={
            GetItemInfo=function(id) if probes[id] then return unpack(probes[id],1,2) end end,
            GetAppearanceInfoBySource=function(source)
                if source==157016 or source==309762 then return {appearanceIsCollected=true} end
            end,
            PlayerHasTransmog=function(id) return probes[id] and probes[id][3] or false end,
        }
        local piece=KH.GearSets.Piece
        for id,data in pairs(probes) do
            eq(piece({kind="t0",items={id}},1).status,data[3] and "owned" or "missing")
        end
        eq(piece({kind="t0",items={16669}},1).status,"unknown")
        C_TransmogCollection.GetItemInfo=function() error("Wardrobe still loading") end
        eq(piece({kind="t0",items={16669}},1).status,"unknown")
        C_TransmogCollection=old
    end)

    test("Gear catalog covers every class and faction, all sources, filters and partial wardrobe data",function()
        session("enUS",function(login,state)
            local api=C_TransmogCollection
            C_TransmogCollection=nil
            local a=login()
            local sets=a.GearSets
            local rows,counts=sets.List(false,true)
            eq(#rows,0);eq(counts.ready,false)
            local seen={}
            eq(#a.GearCatalog,118)
            for _,set in ipairs(a.GearCatalog) do
                local row=sets.Read(set)
                assert(not seen[row.id]);seen[row.id]=true
                eq(row.unknown,row.total)
                for _,p in ipairs(row.pieces) do
                    assert(p.source and (p.vendor or p.drops[1]))
                    if p.token then assert(p.quest and a.BossJournal.Find(p.drops[1][1],p.drops[1][2])) end
                    if p.base then assert(p.quest and a.GearDrops[p.base]) end
                end
            end
            local unlocked={[16668]=true,[16669]=true,[16670]=true,[16671]=true,[16672]=true}
            C_TransmogCollection={PlayerHasTransmog=function(id) return unlocked[id]==true end}
            rows,counts=sets.List(nil,true,"the elements")
            eq(#rows,1);eq(rows[1].done,5);eq(rows[1].percent,62);eq(rows[1].missing,3)
            eq(counts.target,16);eq(counts.owned,0)
            eq(#sets.List(nil,true,"General Drakkisath",nil,2),4)
            eq(#sets.List(nil,true,"",nil,3),3)
            eq(#sets.List(nil,true,"",nil,4),6)
            eq(#sets.List(nil,true,"",nil,1,true),88)
            eq(#sets.List(nil,false,"Field Marshal",nil,4,true),0)
            state.faction="Alliance"
            eq(#sets.List(nil,false,"Field Marshal",nil,4,true),15)
            eq(#sets.List(nil,false,"Warlord's",nil,4,true),0)
            unlocked[16666],unlocked[16667],unlocked[16673]=true,true,true
            rows,counts=sets.List(nil,true,"the elements")
            eq(#rows,0);eq(counts.owned,1)
            C_TransmogCollection=api
        end)
    end)

    test("Gear cards preview item links, filter pieces, navigate to the correct boss and refresh on unlock",function()
        session("enUS",function(login,state,prefs)
            local api=C_TransmogCollection
            C_TransmogCollection={PlayerHasTransmog=function(id) return id~=16666 and id~=16667 end}
            local oldTry,oldClear=methods.TryOn,methods.Undress
            function methods:Undress() self.outfit={} end
            function methods:TryOn(link) self.outfit[#self.outfit+1]=link end
            local a,send=login()
            eq(a.settings.achievements.sets_5,0)
            local ui=a.UI
            SlashCmdList.FOREVERCOMPLETIONIST("sets")
            eq(a.settings.view,"sets")
            local panel=ui.collections.sets
            panel.search:SetText("16666");ui.RenderCollections()
            local row=panel.rows[1].entry
            eq(row.name,"The Elements");eq(row.done,6)
            ui.OpenCollectionEntry(panel,row)
            local card=ui.questCard
            local model=card.gearPane.model
            eq(model.unit,"player");eq(#model.outfit,8);eq(model.outfit[3],"item:16666")
            card.headerFilter.change(true)
            eq(card.actions[1].rewardItem,16667);eq(card.actions[2].rewardItem,16666)
            assert(not card.actions[3]:IsShown())
            card.actions[2].action()
            assert(not card.gearPane:IsShown() and card.copyText:find("General Drakkisath",1,true))
            card.actions[2].action()
            assert(card.copyText:find("General Drakkisath",1,true))
            card.previous();card.previous()
            assert(card.gearPane:IsShown() and card.headerFilter.check:GetChecked())
            C_TransmogCollection.PlayerHasTransmog=function()return true end
            send("TRANSMOG_COLLECTION_SOURCE_ADDED");drain()
            assert(card.copyText:find("8/8",1,true));assert(not card.actions[1]:IsShown())
            panel.scopeTabs[3].scripts.OnClick()
            eq(panel.scope,3);eq(panel.page,1)
            C_TransmogCollection=api
            methods.TryOn,methods.Undress=oldTry,oldClear
        end)
    end)

    local function questCardViews(run)
        local width,height=UIParent:GetWidth(),UIParent:GetHeight()
        for _,language in ipairs({"plPL","enUS"}) do
            if language=="plPL" then UIParent:SetSize(1024,680) else UIParent:SetSize(1920,1080) end
            session(language,function(login,state)
                if language=="enUS" then state.faction="Alliance" end
                local a=login()
                a.UI.news:Hide()
                run(a,nil)
                a.UI.OpenChronicle()
                run(a,a.UI.chronicle)
                a.UI.chronicle:Hide()
            end)
        end
        UIParent:SetSize(width,height)
    end

    test("Outdoor directions cover the intended Forever quests in both languages",function()
        session("plPL",function(login)
            local a=login()
            local total,pinned=0,0
            for id,paths in pairs(a.QuestRoutes) do
                assert(paths.available and paths.active and not paths.done)
                assert(not (a.QuestLore[id] and a.QuestLore[id].approach))
                total=total+1
                if #paths.active.points>0 then pinned=pinned+1 end
                for _,route in pairs(paths) do
                    assert(route.area>0)
                    for _,lang in ipairs({"plPL","enUS"}) do
                        local strings=a.LocaleBundles[lang].strings
                        assert(strings[route.hint] and strings[route.hint]~="")
                        for _,point in ipairs(route.points) do
                            local role,name,x,y=unpack(point)
                            assert(strings["pin."..role] and name~="" and x>0 and x<100 and y>0 and y<100)
                        end
                    end
                end
            end
            eq(total,105);eq(pinned,102)
            assert(not a.QuestRoutes[92070] and not a.QuestRoutes[98823])
            assert(a.QuestRoutes[96335].ready and not a.QuestRoutes[96334].ready)
        end)
    end)

    test("Gate and portal use the surface map, keep the objective and disappear on return",function()
        local id=92066
        local old=data[id]
        data[id]={name="The Twin Bears",zoneOrSort=16554,triggerEnd={"Totem",{[17]={{41,52}}}}}
        questCardViews(function(a,host)
            local map,open=a.Adapter.UiMap,a.Compendium.OpenMap
            local placed
            a.Adapter.UiMap=function(area) return area==16 and 1447 or map(area) end
            a.Compendium.OpenMap=function(points) placed=points;return true end
            local q=a.Adapter.CardQuest(id)
            q.status,q.active="active",true
            a.UI.QuestDetails(q,nil,nil,host)
            local card=host and host.page or a.UI.questCard
            local function has(key) return card.copyText:find(a.Locale.Text(key),1,true) end
            assert(has("route.title") and has("route.blackmaw"))
            for i,role in ipairs({"entrance","portal","objective"}) do
                local b=card.actions[i]
                eq(b.pinRole.text,a.Locale.Text("pin."..role))
                assert(b:IsShown() and b.pinRole:IsShown())
                b.action()
                eq(#placed,1)
                eq(placed[1].x,({38.5,35,41})[i])
                eq(placed[1].y,({33.3,23.4,52})[i])
                if i<3 then eq(placed[1].map,1447) end
            end
            a.Adapter.UiMap=function(area) if area~=16 then return map(area) end end
            a.UI.QuestDetails(q,nil,nil,host)
            assert(has("route.blackmaw") and card.copyText:find("35.0, 23.4",1,true))
            eq(card.actions[1].pinRole.text,a.Locale.Text("pin.objective"))
            assert(not card.actions[2]:IsShown())
            a.Adapter.UiMap,a.Compendium.OpenMap=map,open
            for _,status in ipairs({"ready","done","blocked","excluded"}) do
                q.status,q.active=status,status=="ready"
                a.UI.QuestDetails(q,nil,nil,host)
                assert(not has("route.title"))
            end
            card:Hide()
        end)
        data[id]=old
    end)

    test("Routes distinguish quest givers above the skull, cellar turn-ins and text-only caves",function()
        questCardViews(function(a,host)
            local map=a.Adapter.UiMap
            a.Adapter.UiMap=function(area) return area==16591 and 2548 or map(area) end
            local function show(id,status,hint)
                local q={id=id,name="Route",zoneOrSort=17,status=status,active=status~="available"}
                a.UI.QuestDetails(q,nil,nil,host)
                local card=host and host.page or a.UI.questCard
                assert(card.copyText:find(a.Locale.Text("route."..hint),1,true))
                return card
            end
            for _,id in ipairs({1486,1487}) do
                show(id,"available","wailing_eye")
                show(id,"active","wailing")
                show(id,"ready","wailing_eye")
            end
            local card=show(94727,"ready","sunnyglade")
            eq(card.actions[1].pinRole.text,a.Locale.Text("pin.entrance"))
            show(891,"active","northwatch")
            for i=1,3 do eq(card.actions[i].pinRole.text,a.Locale.Text("pin.landmark")) end
            for _,status in ipairs({"active","ready"}) do
                show(2721,status,"kirith")
                for _,b in ipairs(card.actions) do
                    assert(not b:IsShown() or not b.pinRole or not b.pinRole:IsShown())
                end
            end
            a.Adapter.UiMap=map
            card:Hide()
        end)
    end)

    test("Short next steps stay above the scroll, long ones wrap inside it and reused cards reset",function()
        local id,oldObjectives=701100,C_QuestLog.GetQuestObjectives
        data[id]={name="A changing objective",zoneOrSort=17}
        activeIDs[id]=true
        questCardViews(function(a,host)
            local objective="2/5"
            C_QuestLog.GetQuestObjectives=function(key)
                if key==id then return {{text="Done",finished=true},{text=objective}} end
            end
            local ui=a.UI
            ui.QuestDetails(a.Adapter.CardQuest(id),nil,nil,host)
            local card=host and host.page or ui.questCard
            local pin=card.sections.pinnedStep
            assert(pin.frame:IsShown() and pin.frame.parent==card)
            if not host then
                assert(card:GetWidth()*card:GetEffectiveScale()<=UIParent:GetWidth()-24)
                assert(card:GetHeight()*card:GetEffectiveScale()<=UIParent:GetHeight()-24)
            end
            eq(pin.body.text,objective)
            local h,p,s=bounds(card.meta,card),bounds(pin.frame,card),bounds(card.scroll,card)
            assert(h.y+h.h<p.y and p.y+p.h<s.y and s.h>250)
            card.scroll:SetVerticalScroll(19)
            card.refreshQuestRewards(true)
            eq(card.scroll:GetVerticalScroll(),19)
            objective=string.rep("very long objective ",40)
            card.refreshQuestStep(a.Adapter.Snapshot())
            assert(not pin.frame:IsShown())
            local step=card.sections.nextStep
            assert(step.frame:IsShown() and step.frame.parent==card.content)
            eq(step.body.text,objective)
            assert(step.frame:GetHeight()>step.body:GetStringHeight())
            objective="4/5"
            card.refreshQuestStep(a.Adapter.Snapshot())
            eq(pin.body.text,objective)
            assert(pin.frame:IsShown() and not step.frame:IsShown())
            local _,copies=card.copyText:gsub(a.Locale.Text("next.title"),"")
            eq(copies,1)
            ui.QuestDetails(a.Adapter.CardQuest(1),nil,nil,host)
            assert(not pin.frame:IsShown() and not step.frame:IsShown())
            assert(bounds(card.scroll,card).y<s.y)
            card:Hide()
        end)
        data[id],activeIDs[id],C_QuestLog.GetQuestObjectives=nil,nil,oldObjectives
    end)

    test("Quest pins keep separate icons, labels, wrapping and destinations in both card hosts",function()
        local id=5165
        local oldNPC,oldQuest=qdb.QueryNPCSingle,data[id]
        data[id]={name="Dousing the Flames of Protection",zoneOrSort=361,finishedBy={{701201}},
            startedBy={{701202}},triggerEnd={"Brazier",{[17]={{41,52}}}}}
        qdb.QueryNPCSingle=function(key,field)
            if key==701201 or key==701202 then
                if field=="name" then return string.rep("Very long name ",5)..key end
                if field=="spawns" then return {[17]={{key==701201 and 35 or 66,42}}} end
            elseif oldNPC then return oldNPC(key,field) end
        end
        questCardViews(function(a,host)
            local map=a.Adapter.UiMap
            a.Adapter.UiMap=function(area) return area==361 and 1448 or map(area) end
            local points
            a.Compendium.OpenMap=function(value) points=value;return true end
            local q=a.Adapter.CardQuest(id)
            q.status,q.active="active",true
            a.UI.QuestDetails(q,nil,nil,host)
            local card=host and host.page or a.UI.questCard
            local icons={}
            for i,role in ipairs({"entrance","objective","finish","pickup"}) do
                local b=card.actions[i]
                eq(b.pinRole.text,a.Locale.Text("pin."..role))
                assert(b.pinRole:IsShown() and b.visualIcon:IsShown() and b.mapIcon:IsShown())
                local uv=table.concat(b.visualIcon.uv,",")
                assert(not icons[uv]);icons[uv]=true
                local r,t,m=bounds(b.pinRole,b),bounds(b.caption,b),bounds(b.mapIcon,b)
                assert(r.x+r.w<t.x and t.x+t.w<m.x and t.h+10<=b:GetHeight())
                b.action()
                eq(#points,1);eq(points[1].x,({35.3,41,35,66})[i])
            end
            q.status="ready"
            a.UI.QuestDetails(q,nil,nil,host)
            eq(card.actions[1].pinRole.text,a.Locale.Text("pin.finish"))
            eq(card.sections.pinnedStep.body.text,a.Locale.Text("next.turn_in",a.Adapter.QuestFinish(q)[1]))
            local separate=data[id].startedBy
            data[id].startedBy=data[id].finishedBy
            q.status,q.active="available",false
            a.UI.QuestDetails(q,nil,nil,host)
            data[id].startedBy=separate
            local shared=card.actions[3]
            eq(shared.pinRole.text,a.Locale.Text("pin.both"))
            assert(shared:GetHeight()>=shared.pinRole:GetStringHeight()+12)
            assert(not card.actions[4]:IsShown())
            a.UI.Cards.Show("Other","",{{actions={{label="Generic",run=function()end}}}},nil,nil,nil,nil,nil,{host=host})
            local b=card.actions[1]
            assert(not b.pinRole:IsShown() and not b.mapIcon:IsShown() and not b.focusLine:IsShown())
            a.Adapter.UiMap=map
            card:Hide()
        end)
        qdb.QueryNPCSingle,data[id]=oldNPC,oldQuest
    end)

    test("Long chains distinguish selected and logged steps, cycle branches and refresh on turn-in",function()
        local base,info,count=702000,C_QuestLog.GetInfo,C_QuestLog.GetNumQuestLogEntries
        for i=1,30 do
            data[base+i]={name="Stage "..i,zoneOrSort=17,childQuests=i==1 and {base+2,base+16}
                or (i~=15 and i~=30) and {base+i+1} or nil}
        end
        questCardViews(function(a,host)
            local entries={base+12,base+22}
            C_QuestLog.GetNumQuestLogEntries=function() return #entries end
            C_QuestLog.GetInfo=function(i) return {questID=entries[i]} end
            readyIDs[base+22]=true
            local ui,L=a.UI,a.Locale.Text
            ui.OpenChain(base+1,nil,host)
            local card=host and host.page or ui.questCard
            local scroll=card.scroll
            local function at(i)
                eq(scroll:GetVerticalScroll(),math.min(card.actions[i].offset,scroll:GetVerticalScrollRange()))
            end
            assert(scroll:GetVerticalScroll()>0)
            at(12)
            eq(card.navigation[1].text,L("chain.jump_log",2))
            for _,i in ipairs({1,12,22}) do assert(card.actions[i].focusLine:IsShown()) end
            assert(not card.actions[2].focusLine:IsShown())
            assert(card.actions[12].subline.text:find(L("status.active"),1,true))
            assert(card.actions[22].subline.text:find(L("status.ready"),1,true))
            card.navigation[1].action();at(22)
            card.navigation[1].action();at(12)
            card.navigation[2].action();at(1)
            card.actions[18].action();eq(card.quest.id,base+18)
            card.previous();at(18)
            local refresh=card.refreshQuestStep
            refresh(a.Adapter.Snapshot());eq(card.refreshQuestStep,refresh);at(18)
            entries[3]=base+200
            refresh(a.Adapter.Snapshot());at(18)
            entries={base+22}
            card.refreshQuestStep(a.Adapter.Snapshot());at(22)
            assert(not card.actions[12].focusLine:IsShown())
            eq(card.navigation[1].text,L("chain.jump_log",1))
            entries={};readyIDs[base+22]=nil
            card.refreshQuestStep(a.Adapter.Snapshot())
            assert(not card.navigation[1]:IsShown() and not card.actions[22].focusLine:IsShown())
            card:Hide()
            C_QuestLog.GetInfo,C_QuestLog.GetNumQuestLogEntries=info,count
        end)
        for i=1,30 do data[base+i]=nil end
    end)

    test("Copy dialog covers a full guide, releases focus and stays above book cards",function()
        for _,language in ipairs({"plPL","enUS"}) do
            session(language,function(login)
                local a=login()
                local ui=a.UI
                ui.news:Hide()
                ui.OpenGuide({zoneID=1638,zoneName="Thunder Bluff",rows={}})
                local card=ui.questCard
                card.scroll:SetVerticalScroll(31)
                card.copy.scripts.OnClick()
                local copy=ui.textWindow
                eq(copy:GetFrameStrata(),"FULLSCREEN_DIALOG")
                assert(copy.mouseEnabled and copy.box.focus and copy:IsShown())
                eq(copy.box.text,card.copyText)
                copy.CloseButton.scripts.OnClick()
                assert(not copy.box.focus and card:IsShown())
                eq(card.scroll:GetVerticalScroll(),31)
                ui.OpenBook(a.LibraryData.books[1])
                eq(card:GetFrameStrata(),"FULLSCREEN_DIALOG")
                ui.TextWindow("Report","details","https://example.org")
                assert(copy:GetFrameLevel()>card.scroll:GetFrameLevel())
                copy.issueField:SetFocus()
                copy:Hide()
                assert(not copy.issueField.focus)
                card.copy.scripts.OnClick()
                assert(copy:IsShown() and copy:GetFrameLevel()>card.scroll:GetFrameLevel())
                assert(not copy.issueField:IsShown())
            end)
        end
    end)

    test("Zone picker and copy dialog never interleave with a guide, in either direction",function()
        session("plPL",function(login)
            local a=login()
            local ui=a.UI
            ui.news:Hide()
            local area={zoneID=3,zoneName="Badlands",rows={}}
            ui.OpenGuide(area)
            local card=ui.questCard
            ui.OpenZones()
            local picker=ui.picker
            eq(picker:GetFrameStrata(),"FULLSCREEN_DIALOG")
            assert(picker:IsShown() and picker.mouseEnabled)
            picker.search:SetFocus()
            picker.CloseButton.scripts.OnClick()
            assert(not picker.search.focus and card:IsShown())
            ui.OpenZones()
            card.copy.scripts.OnClick()
            assert(not picker:IsShown() and ui.textWindow:IsShown())
            ui.OpenZones()
            assert(not ui.textWindow:IsShown() and picker:IsShown())
            ui.OpenGuide(area)
            assert(card:IsShown() and not picker:IsShown())
            card.copy.scripts.OnClick()
            ui.ToggleSettings()
            assert(ui.settingsPanel:IsShown() and not ui.textWindow:IsShown())
            ui.OpenZones()
            assert(not ui.settingsPanel:IsShown() and picker:IsShown())
            picker.rows[1].scripts.OnClick(picker.rows[1])
            assert(not picker:IsShown() and not card:IsShown())
            ui.OpenZones()
            a.WhatsNew.Show()
            assert(not picker:IsShown() and ui.news:IsShown())
            ui.OpenGuide(area)
            assert(card:IsShown() and not ui.news:IsShown())
            ui.OpenCompletionMode()
            assert(ui.completionMode:IsShown())
            ui.TextWindow("Report","Report body")
            assert(ui.textWindow:IsShown() and not ui.completionMode:IsShown())
        end)
    end)

    test("Story journal lays out The Black Shield beside its list and preserves the chapter through chain and map actions",function()
        for _,language in ipairs({"plPL","enUS"}) do
            session(language,function(login)
                local a=login()
                local ui,j,adapter,L=a.UI,a.StoryJournal,a.Adapter,a.Locale.Text
                ui.news:Hide()
                local snap=adapter.Snapshot()
                snap.active,snap.completed={},{}
                adapter.Snapshot=function() return snap end
                local old,oldFollow=data[1251],data[1261]
                data[1251]={name="The Black Shield",questLevel=35,requiredLevel=30,zoneOrSort=15,
                    nextQuestInChain=1261}
                data[1261]={name="The Black Shield, Part Two",zoneOrSort=15,preQuestSingle={1251}}
                local read,details,name=adapter.CardQuest,adapter.Details,adapter.ZoneName
                adapter.ZoneName=function(id) if id==15 then return "Dustwallow Marsh" end;return name(id) end
                local status="blocked"
                adapter.CardQuest=function(id,s)
                    local q=read(id,s)
                    if id==1251 then q.status,q.reason=status,"LEVEL_TOO_LOW" end
                    return q
                end
                adapter.Details=function(q)
                    local v=details(q)
                    if q.id==1251 then
                        v.start={"Black Shield — Dustwallow Marsh 29.6, 48.6"}
                        v.finish={"Krog — Dustwallow Marsh 36.4, 31.9"}
                        v.waypoints.start={{x=29.6,y=48.6,map=1445}}
                        v.waypoints.finish={{x=36.4,y=31.9,map=1445}}
                    end
                    return v
                end
                ui.OpenStoryJournal("#1251")
                local host=ui.chronicle
                local p=host.stories
                eq(p.shelf,"stories")
                local page=p.reader.page
                page.scroll:SetHeight(120)
                page.scroll:SetVerticalScroll(41)
                local function click(frame,text)
                    for _,b in ipairs(frame.actions) do
                        if b:IsVisible() and b.text==text then b.action();return end
                    end
                    error("Missing action "..text)
                end
                click(page,"The Black Shield")
                local q=p.questPane.page
                eq(q.TitleText.text,"The Black Shield")
                eq(q.journalHeader.state.text,L("status.blocked"))
                eq(q.journalHeader.chapter.text,L("journal.chapter",1))
                eq(q.sections.pinnedStep.body.text,L("next.level",30))
                assert(not q.meta.text:find(L("journal.tab"),1,true))
                assert(q.meta.text:find("Dustwallow Marsh",1,true))
                assert(q.meta.text:find("#1251",1,true))
                local left,right=bounds(p.rows[1],host),bounds(q,host)
                assert(left.x+left.w<right.x and right.w==p.reader:GetWidth())
                local function layout()
                    local icon,title,meta=bounds(q.journalHeader.icon,q),bounds(q.TitleText,q),bounds(q.meta,q)
                    local step,scroll=bounds(q.sections.pinnedStep.frame,q),bounds(q.scroll,q)
                    assert(icon.x+icon.w<title.x and title.y+title.h<=meta.y)
                    assert(meta.y+meta.h<step.y and step.y+step.h<scroll.y and scroll.h>200)
                    local back,report,copy=bounds(q.back,q),bounds(q.report,q),bounds(q.copy,q)
                    assert(back.x+back.w<report.x and report.x+report.w<copy.x)
                    assert(back.y==report.y and back.y==copy.y and scroll.y+scroll.h<back.y)
                end
                layout()
                local pins={}
                for _,b in ipairs(q.actions) do if b:IsVisible() and b.mapIcon:IsShown() then pins[#pins+1]=b end end
                eq(#pins,2)
                eq(pins[1].pinRole.text,L("pin.pickup"));eq(pins[2].pinRole.text,L("pin.finish"))
                eq(pins[1].text,"Black Shield\nDustwallow Marsh 29.6, 48.6")
                eq(pins[2].text,"Krog\nDustwallow Marsh 36.4, 31.9")
                local x
                a.Compendium.OpenMap=function(points) x=points[1].x;return false,"combat" end
                pins[1].action();eq(x,29.6);assert(q.feedback:IsVisible())
                pins[2].action();eq(x,36.4)
                q.copy.scripts.OnClick()
                eq(ui.textWindow.box.text,q.copyText)
                assert(q.copyText:find(L("status.blocked"),1,true))
                ui.textWindow:Hide()
                q.report.scripts.OnClick();assert(ui.textWindow:IsShown());ui.textWindow:Hide()
                click(q,L("chain.full"));drain()
                assert(host.pageBack:IsVisible() and not p:IsShown())
                host.pageBack.scripts.OnClick(host.pageBack)
                assert(q:IsVisible() and not host.pageBack:IsShown())
                eq(p.query,"#1251")
                data[1251].name=string.rep("The Black Shield ",6)
                status="ready"
                ui.Update(adapter.Scan(17,snap),snap)
                eq(q.journalHeader.state.text,L("status.ready"))
                assert(q.TitleText:GetStringHeight()>20)
                layout()
                ui.RefreshQuestRewards(1251,true)
                assert(q.copyText:find(L("status.ready"),1,true))
                q.back.scripts.OnClick(q.back)
                assert(page:IsVisible() and not q:IsVisible())
                eq(page.scroll:GetVerticalScroll(),41)
                eq(p.query,"#1251")
                page.actions[1].action()
                assert(q:IsVisible())
                p.shelves.regions.scripts.OnClick()
                assert(not q:IsVisible())
                data[1251],data[1261]=old,oldFollow
            end)
        end
    end)

    test("Story journal covers every quest-linked zone including the Redridge epilogue",function()
        for _,language in ipairs({"plPL","enUS"}) do
            session(language,function(login)
                local a=login()
                local j,ui=a.StoryJournal,a.UI
                ui.news:Hide()
                local snap=a.Adapter.Snapshot()
                snap.active,snap.completed={},{}
                a.Adapter.Snapshot=function() return snap end
                local zones=j.List(snap,"all","","regions")
                eq(#zones,51)
                local total=0
                for _,row in ipairs(zones) do
                    local s=row.story
                    assert(s.area~=41)
                    eq(row.progress.count,0)
                    local g,fallback=a.Locale.Guide("zones",s.area,a.ZoneLore[s.area])
                    assert(not fallback)
                    eq(#s.chapters,#g.chapters)
                    for i,chapter in ipairs(s.chapters) do
                        local source=row.progress.chapters[i].source
                        local id=s.chapters[source].quests[1]
                        local ready={active={[id]=true},completed={}}
                        eq(j.Progress(s,ready).count,0)
                        ready.completed[id]=true
                        eq(j.Progress(s,ready).chapters[i].proof,id)
                        if s.area==44 and i==2 then eq(source,1) end
                        total=total+1
                    end
                end
                eq(total,105)
                ui.OpenGuide({zoneID=1638,zoneName="Thunder Bluff",rows={}})
                ui.questCard.navigation[1].action()
                local p=ui.chronicle.stories
                eq(p.shelf,"regions");eq(p.key,-1638)
                local card=p.reader.page
                assert(not card.copy:IsShown())
                snap.completed[1131]=true;snap.signature="zone"
                j.Render(p,snap)
                local g=a.Locale.Guide("zones",1638,a.ZoneLore[1638])
                assert(card.copyText:find(g.chapters[1].text,1,true))
                assert(card.copyText:find(g.chapters[2].text,1,true))
                card.copy.scripts.OnClick()
                snap.signature="background update";j.Render(p,snap)
                assert(ui.textWindow:IsShown() and ui.textWindow.box.focus)
                ui.textWindow:Hide()
                p.back.scripts.OnClick(p.back)
                assert(ui.questCard:IsShown() and not ui.chronicle:IsShown())
            end)
        end
    end)

    test("Story journal builds character chains lazily, merges variants, separates branches and hides locked text",function()
        for _,language in ipairs({"plPL","enUS"}) do
            session(language,function(login)
                local a=login()
                local ui,j=a.UI,a.StoryJournal
                ui.news:Hide()
                local snap=a.Adapter.Snapshot()
                snap.active,snap.completed={[70102]=true},{}
                a.Adapter.Snapshot=function() return snap end
                local old=qdb.QuestPointers
                qdb.QuestPointers={}
                local function add(id,name,prev,nextID)
                    qdb.QuestPointers[id]=true
                    data[id]={name=name,zoneOrSort=17,preQuestSingle=prev,nextQuestInChain=nextID,
                        objectivesText={"Secret objective "..id}}
                end
                add(70101,"First",nil,70102)
                add(70102,"Second",{70101},70103)
                add(70103,"Left",{70102})
                add(70104,"Right",{70102})
                add(70105,"Omitted",{70102});data[70105].requiredRaces=1
                add(70106,"Loop",nil,70107);add(70107,"Loop",nil,70106)
                add(70108,"Alone",nil,70108)
                add(70109,"Find me")
                add(70110,"Find me")
                add(70111,"Gather",{70109,70110})
                add(70112,"Gather",{70109,70110})
                add(70113,"Isolated")
                add(70114,"Same title",{70113})
                add(70115,"Same title",{70113})
                add(70116,"Ending",{70114})
                add(70117,"Ending",{70115})
                local seen=0
                local read=a.Adapter.JournalQuest
                a.Adapter.JournalQuest=function(id) seen=seen+1;return read(id) end
                ui.OpenStoryJournal()
                local p=ui.chronicle.stories
                eq(seen,0)
                p.shelves.chains.scripts.OnClick()
                p.shelves.regions.scripts.OnClick()
                drain();eq(seen,0);eq(p.shelf,"regions")
                p.shelves.chains.scripts.OnClick()
                drain();eq(seen,17)
                eq(#j.List(snap,"all","","chains"),6)
                eq(#j.List(snap,"all","Second","chains"),3)
                eq(#j.List(snap,"log","","chains"),3)
                eq(#j.List(snap,"unlocked","","chains"),0)
                eq(#j.List(snap,"all","#70105","chains"),0)
                eq(#j.List(snap,"all","#70106","chains"),0)
                local paths=j.List(snap,"all","#70112","chains")
                eq(#paths,1)
                local route=paths[1].story
                eq(#route.chapters,2)
                eq(#route.chapters[1].quests,2)
                eq(#route.chapters[2].quests,2)
                eq(#j.List(snap,"all","Ending","chains"),2)
                p.search:SetText("#70112");p.search.scripts.OnTextChanged(p.search,true)
                local card=p.reader.page
                assert(not card.copy:IsShown() and card.copyText=="")
                snap.completed[70110]=true;snap.signature="one";j.Render(p,snap)
                eq(j.Progress(route,snap).count,1)
                assert(card.copyText:find("Secret objective 70110",1,true))
                assert(not card.copyText:find("Secret objective 70112",1,true))
                snap.completed[70112]=true;snap.signature="two";j.Render(p,snap)
                eq(j.Progress(route,snap).count,2)
                assert(card.copyText:find("Secret objective 70112",1,true))
                p.shelves.stories.scripts.OnClick()
                ui.OpenStoryJournal("#70112")
                eq(p.shelf,"chains");eq(p.key,route.key)
                ui.OpenStoryJournal("#1131")
                eq(p.shelf,"regions");eq(p.key,-1638)
                eq(seen,17)
                qdb.QuestPointers=old
                for id=70101,70117 do data[id]=nil end
            end)
        end
    end)

    test("Story journal checks all 82 chapters, including prologues, separately in both languages",function()
        for _,language in ipairs({"plPL","enUS"}) do
            session(language,function(login)
                local a=login()
                local j=a.StoryJournal
                local empty={active={},completed={},loaded=false}
                local rows=j.List(empty,"all","")
                eq(#rows,34)
                local seen,total={},0
                for _,row in ipairs(rows) do
                    local story=row.story
                    assert(not seen[story.key]);seen[story.key]=true
                    local guide,fallback=a.Locale.Guide("stories",story.key,story)
                    assert(not fallback);eq(guide.title,row.title)
                    eq(#guide.chapters,#story.chapters)
                    eq(row.progress.count,0)
                    for i,chapter in ipairs(guide.chapters) do
                        eq(chapter.quests,story.chapters[i].quests)
                        if language=="enUS" then assert(chapter.text~=story.chapters[i].text) end
                        local source=row.progress.chapters[i].source
                        local linked=guide.chapters[source].quests
                        local id=linked[#linked]
                        local active={active={[id]=true},completed={},firstTurnIns={[id]="manual"}}
                        eq(j.Progress(story,active).count,0)
                        active.completed[id]=true
                        eq(j.Progress(story,active).chapters[i].proof,id)
                        total=total+1
                    end
                    local sources=j.Sources(story)
                    assert(#sources>0)
                    for _,source in ipairs(sources) do
                        assert(type(source)=="string" and not source:find("journal.source.",1,true))
                    end
                end
                eq(total,82)
                eq(#j.List(empty,"unlocked",""),0)
                eq(#j.List(empty,"log",""),0)
                eq(#j.List(empty,"all","[%"),0)
                eq(#j.List(empty,"all","#2862"),1)
                if language=="plPL" then eq(#j.List(empty,"all","TRZY PROBY W DZUNGLI"),1) end
                local source=j.Sources(a.QuestStories.byQuest[533][1])[1]
                assert(source:find(language=="enUS" and "Tides of Darkness" or "Fale Ciemności",1,true))
                assert(source:find("https://",1,true))
            end)
        end
    end)

    test("Story journal locks the text, sources, copy and quest context until turn-in and keeps alts separate",function()
        for _,language in ipairs({"plPL","enUS"}) do
            session(language,function(login,state)
                local a=login()
                a.UI.news:Hide()
                local j=a.StoryJournal
                local story=a.QuestStories.byQuest[2862][1]
                local book=a.Locale.Guide("stories",story.key,story)
                local snap=a.Adapter.Snapshot()
                snap.completed={};snap.active={[992]=true};snap.signature="ready"
                a.Adapter.Snapshot=function()return snap end
                local orig=a.Adapter.CardQuest
                local old=data[992]
                data[992]={name="Well investigation",zoneOrSort=440}
                a.Adapter.CardQuest=function(id,s)
                    local q=orig(id,s)
                    if id==992 and not snap.completed[992] then q.status="ready" end
                    return q
                end
                inCombat=true;SlashCmdList.FOREVERCOMPLETIONIST("stories")
                assert(not a.UI.ChronicleVisible())
                inCombat=false
                SlashCmdList.FOREVERCOMPLETIONIST(language=="plPL" and "historie #2862" or "stories #2862")
                local host=a.UI.chronicle
                local p=host.stories
                local card=p.reader.page
                assert(p:IsVisible() and host.viewTabs.stories.selected:IsShown())
                eq(p.search:GetText(),"#2862")
                eq(card.TitleText.text,book.title)
                eq(card.copyText,"");assert(not card.copy:IsShown())
                for i,chapter in ipairs(book.chapters) do
                    assert(not card.sections[i].title.text:find(chapter.title,1,true))
                    eq(card.sections[i].body.text,"")
                    eq(card.sections[i].kicker.text,a.Locale.Text("journal.locked",i))
                end
                eq(j.Context(992,snap),nil)
                eq(card.actions[1].text,"Well investigation")
                card.actions[1].action()
                local quest=p.questPane.page
                eq(quest.TitleText.text,"Well investigation")
                assert(not quest.copyText:find(book.chapters[2].text,1,true))
                assert(p:IsVisible() and p.rows[1]:IsVisible() and p.search:IsVisible())
                assert(p.questPane:IsVisible() and not p.reader:IsShown())
                eq(quest.journalHeader.chapter.text,a.Locale.Text("journal.chapter",2))
                eq(quest.journalHeader.state.text,a.Locale.Text("status.ready"))
                assert(not host.pageBack:IsShown() and not host.pageTrail:IsShown())
                assert(quest.back:IsVisible() and quest.copy:IsVisible() and quest.report:IsVisible())
                quest.back.scripts.OnClick(quest.back)
                assert(not p.questPane:IsVisible() and p.reader:IsVisible())
                eq(p.key,2862);eq(p.query,"#2862")
                assert(p:IsVisible())
                snap.completed[992]=true;snap.active={};snap.signature="turned in"
                j.Render(p,snap)
                eq(j.Context(992,snap).text,book.chapters[2].text)
                assert(card.copy:IsShown())
                eq(card.sections[2].title.text,book.chapters[2].title)
                eq(card.sections[2].body.text,book.chapters[2].text)
                assert(card.copyText:find(book.chapters[2].text,1,true))
                for _,i in ipairs({1,3}) do
                    assert(not card.copyText:find(book.chapters[i].title,1,true))
                    assert(not card.copyText:find(book.chapters[i].text,1,true))
                    eq(card.sections[i].body.text,"")
                end
                assert(not card.sections[4] or not card.sections[4].frame:IsShown())
                snap.completed={[2862]=true,[992]=true,[4496]=true}
                snap.signature="finished";j.Render(p,snap)
                assert(card.sections[4].frame:IsShown())
                for _,chapter in ipairs(book.chapters) do assert(card.copyText:find(chapter.text,1,true)) end
                data[992]=old
                host:Hide()
                state.guid="Player-11-002"
                local alt=login()
                SlashCmdList.FOREVERCOMPLETIONIST("stories #2862")
                eq(alt.UI.chronicle.stories.reader.page.copyText,"")
            end)
        end
    end)

    test("Story journal keeps the Whelgar and Farholde chapters earned by this character only",function()
        session("plPL",function(login)
            local a=login()
            a.UI.news:Hide()
            local j=a.StoryJournal
            local snap=a.Adapter.Snapshot()
            snap.completed={[95664]=true};snap.active={[95603]=true};snap.signature="partial"
            a.Adapter.Snapshot=function()return snap end
            SlashCmdList.FOREVERCOMPLETIONIST("historie #299")
            local host=a.UI.chronicle
            local p=host.stories
            local card=p.reader.page
            local story=a.QuestStories.byQuest[299][1]
            eq(card.sections[1].body.text,"")
            assert(card.sections[2].body.text:find(story.chapters[2].text,1,true))
            assert(card.sections[2].body.text:find("#95664",1,true))
            assert(card.meta.text:find("Odkryte rozdziały  1/2",1,true))
            assert(not card.copyText:find(story.chapters[1].title,1,true))
            SlashCmdList.FOREVERCOMPLETIONIST("historie #94613")
            eq(p.key,94613)
            eq(card.sections[2].body.text,"")
            eq(card.copyText,"")
            snap.completed[95603]=true;snap.active={};snap.signature="farholde"
            j.Render(p,snap)
            eq(card.sections[2].title.text,"Kaplica i lazaret")
            eq(card.sections[3].body.text,"")
            host:Hide()
        end)
    end)

    test("Story journal keeps a later turn-in independent and updates as soon as the game reports it",function()
        session("enUS",function(login)
            local a=login()
            a.UI.news:Hide()
            SlashCmdList.FOREVERCOMPLETIONIST("stories #2862")
            local p=a.UI.chronicle.stories
            local card=p.reader.page
            local story=a.QuestStories.byQuest[2862][1]
            local book=a.Locale.Guide("stories",story.key,story)
            eq(card.copyText,"")
            a.Adapter.NoteTurnIn(4496)
            a.UI.RenderChronicle(a.Adapter.Snapshot())
            eq(card.sections[3].title.text,book.chapters[3].title)
            eq(card.sections[1].body.text,"");eq(card.sections[2].body.text,"")
            eq(a.StoryJournal.Progress(story,a.Adapter.Snapshot()).count,1)
            p.tabs.unlocked.scripts.OnClick(p.tabs.unlocked)
            eq(p.key,2862)
            a.UI.chronicle:Hide()
        end)
    end)

    test("Story journal keeps the library in view without forcing a zone or stacking screens",function()
        session("enUS",function(login)
            local a=login()
            local ui=a.UI
            ui.news:Hide()
            local old=a.Adapter.ZoneName
            a.Adapter.ZoneName=function(id)if id==357 then return "Feralas" end;return old(id) end
            ui.OpenChronicle();drain()
            local host=ui.chronicle
            local area={zoneID=17,zoneName="The Barrens",rows={}}
            ui.OpenGuide(area,function()a.Chronicle.ShowDashboard(host)end,host)
            local page=host.page
            local entry=page.sidebar.rows[#a.ZoneLore[17].chapters+1]
            assert(not entry or not entry:IsShown())
            host.viewTabs.stories.scripts.OnClick(host.viewTabs.stories)
            local p=host.stories
            eq(p.pageText.text,"1–7 / 34")
            assert(not page:IsShown() and not host.pageBack:IsShown())
            p.after.scripts.OnClick(p.after)
            eq(p.pageText.text,"8–14 / 34")
            p.rows[4].scripts.OnClick(p.rows[4])
            eq(p.rows[4].key,p.key)
            eq(p.rows[4].title.text,p.reader.page.TitleText.text)
            assert(p.rows[4].band:IsShown())
            p.search:SetText("FeRaLas");p.search.scripts.OnTextChanged(p.search,true)
            local found=false
            for _,r in ipairs(p.rows) do if r.key==2862 then found=true end end
            assert(found)
            p.search:SetText("##nothing");p.search.scripts.OnTextChanged(p.search,true)
            assert(p.empty:IsVisible() and not p.reader:IsShown())
            p.reset.scripts.OnClick(p.reset)
            eq(p.pageText.text,"1–7 / 34")
            host.viewTabs.character.scripts.OnClick(host.viewTabs.character)
            assert(host.dashboard:IsShown() and not p:IsShown())
            host:Hide()
        end)
    end)

    do
        local function expedition(language, faction, fn)
            session(language,function(login,state,prefs)
                local saved, oldActive, items, questDB = completedIDs, activeIDs, C_Item, Questie and Questie.db
                local bag, bank, flags = {}, {}, {}
                completedIDs,activeIDs = {1}, {[2]=true}
                state.faction=faction
                local original=C_QuestLog.IsQuestFlaggedCompleted
                C_QuestLog.IsQuestFlaggedCompleted=function(id)
                    if flags[id]~=nil then return flags[id] end
                    return original(id)
                end
                C_Item=setmetatable({GetItemCount=function(id,include)
                    return (bag[id] or 0) + (include and bank[id] or 0)
                end},{__index=items or {}})
                fn(login,state,bag,bank,flags,prefs)
                drain()
                if Questie then Questie.db=questDB end
                C_QuestLog.IsQuestFlaggedCompleted=original
                completedIDs,activeIDs,C_Item=saved,oldActive,items
            end)
        end

        local function choose(card,label)
            for _,b in ipairs(card.actions) do
                if b:IsVisible() and b.text==label then b.action();return end
            end
            error("Missing action "..label.." in "..card.copyText)
        end

        local function noPin(page)
            assert(not page.copyText:find("%d+%.%d+,%s*%d+%.%d+"))
            for _,row in ipairs(page.actions) do assert(not row:IsVisible() or not row.mapIcon:IsShown()) end
        end

        local function open(a)
            SlashCmdList.FOREVERCOMPLETIONIST("secrets")
            return a.UI.chronicle.album.panel.page
        end

        local function medalClick(button)
            assert(button:IsVisible() and button.enabled~=false)
            button.scripts.OnClick(button)
        end

        local function medalPane(f)
            local p=f.achievements
            local page=p.body.page
            assert(p:IsVisible() and p.score:IsVisible() and p.nav[p.group].accent:IsVisible())
            assert(page:IsVisible() and page.back:IsVisible() and page.parent==p.body)
            assert(not f.pageBack:IsShown() and not f.pageTrail:IsShown() and not (f.page and f.page:IsShown()))
            assert(not p.list:IsShown() and not p.detail:IsShown() and not p.overview:IsShown())
            assert(not p.prev:IsShown() and not p.next:IsShown() and not p.pageText:IsShown())
            local card,side,hero=bounds(page,f),bounds(p.nav[p.group],f),bounds(p.bar,f)
            assert(card.x>side.x+side.w and card.y>hero.y+hero.h)
            eq(card.w,p.body:GetWidth());eq(card.h,p.body:GetHeight())
            local title,back=bounds(page.TitleText,page),bounds(page.back,page)
            assert(title.x+title.w<back.x and back.x+back.w<=card.w)
            return page
        end

        test("Rare medals keep Alterac, creature models, map pins and live credit beside the category list",function()
            local oldIDs,oldQuery,scanner=qdb.NPCPointers,qdb.QueryNPCSingle,RareScannerDB
            local area,map=C_Map.GetAreaInfo,zoneDB.GetUiMapIdByAreaId
            C_Map.GetAreaInfo=function(id) if id==36 then return "Alterac Mountains" end return area(id) end
            zoneDB.GetUiMapIdByAreaId=function(self,id) if id==36 then return 1416 end return map(self,id) end
            local records={}
            qdb.NPCPointers={}
            local function add(id,zone,name)
                records[id]={name=name,zoneID=zone,rank=4,spawns={[zone]={{34,52}}}}
                qdb.NPCPointers[id]=true
            end
            for i,name in ipairs({"Araga","Cranky Benj","Gravis Slipknot","Jimmy the Bleeder",
                "Lo’Grosh","Narillasanz","Skhowl","Stone Fury"}) do add(8000+i,36,name) end
            for _,zone in ipairs({17,14,8,33,357,440,10,12}) do add(9000+zone,zone,"Another rare") end
            qdb.QueryNPCSingle=function(id,key) return records[id] and records[id][key] end
            RareScannerDB={global={npc_counters={[8004]=2}}}
            for _,language in ipairs({"plPL","enUS"}) do
                expedition(language,"Horde",function(login,_,_,_,_,prefs)
                    local a,send=login()
                    local L=a.Locale.Text
                    prefs.onlyMissingRares=true
                    a.AchievementPanel.Open("rare")
                    local f=a.UI.chronicle
                    local p=f.achievements
                    medalClick(p.list.filters.missing)
                    medalClick(p.list.cards[2]);eq(p.selected,"rares_10")
                    local function alterac()
                        for _,line in ipairs(p.detail.lines) do
                            if line.step and line.step.item.id==36 then return line end
                        end
                    end
                    local line=assert(alterac())
                    medalClick(line)
                    local page=medalPane(f)
                    eq(page.TitleText.text,"Alterac Mountains");eq(page.meta.text,L("rares.fraction",0,8,0))
                    eq(page.back.text,"‹  "..L("aw.back_medal"))
                    assert(page.copyText:find("RareScanner × 2",1,true))
                    local offset=math.min(28,page.scroll:GetVerticalScrollRange())
                    assert(offset>0);page.scroll:SetVerticalScroll(offset)
                    choose(page,"Jimmy the Bleeder")
                    eq(medalPane(f),page);eq(page.collectionPreview.model.creatureID,8004)
                    eq(page.collectionPreview:GetWidth(),page.textWidth)
                    eq(page.back.text,"‹  "..L("aw.back_zone"))
                    local pin
                    a.Compendium.OpenMap=function(points) pin=points[1];return true end
                    page.actions[1].action();eq(pin.map,1416);eq(pin.x,34);eq(pin.y,52)
                    choose(page,L("rares.mark"));eq(medalPane(f),page)
                    eq(page.collection.entry.status,"manual");eq(a.Rares.Zone(36).done,1)
                    assert(page.copyText:find(L("aw.rare_credit"),1,true))
                    medalClick(page.back);eq(medalPane(f),page)
                    eq(page.meta.text,L("rares.fraction",0,8,0));eq(page.scroll:GetVerticalScroll(),offset)
                    assert(page.copyText:find(L("rares.remaining",8),1,true))
                    assert(not page.collectionPreview:IsShown())
                    choose(page,"Jimmy the Bleeder");choose(page,L("rares.undo"))
                    eq(page.collection.entry.status,"account")
                    send("PARTY_KILL","player","Creature-0-1-2-3-8004-ABC");drain()
                    eq(medalPane(f),page);eq(page.collection.entry.status,"kill")
                    medalClick(page.back);eq(page.meta.text,L("rares.fraction",1,8,12))
                    send("PARTY_KILL","player","Creature-0-1-2-3-8001-ABC");drain()
                    eq(medalPane(f),page);eq(page.meta.text,L("rares.fraction",2,8,25))
                    medalClick(page.back);eq(p.selected,"rares_10");eq(p.filter,"missing")
                    eq(alterac().step.done,2);assert(p.detail:IsVisible() and not page:IsShown())
                    medalClick(p.next);eq(p.criteriaPage,2);medalClick(p.detail.lines[1]);eq(medalPane(f),page)
                    medalClick(page.back);eq(p.criteriaPage,2)
                    medalClick(p.detail.lines[1]);medalClick(p.nav.instance)
                    assert(p.list:IsVisible() and not page:IsShown());eq(prefs.onlyMissingRares,true)
                    medalClick(p.list.cards[2]);medalClick(p.detail.lines[1])
                    eq(medalPane(f),page);assert(page.bossProfile:IsVisible() and not page.collectionPreview:IsShown())
                    f:Hide()
                end)
            end
            qdb.NPCPointers,qdb.QueryNPCSingle,RareScannerDB=oldIDs,oldQuery,scanner
            C_Map.GetAreaInfo,zoneDB.GetUiMapIdByAreaId=area,map
        end)

        test("Last Rites opens a set and its source inside the medal panel and keeps the original Back path",function()
            local api=C_TransmogCollection
            local try,clear=methods.TryOn,methods.Undress
            function methods:Undress() self.outfit={} end
            function methods:TryOn(link) self.outfit[#self.outfit+1]=link end
            C_TransmogCollection={PlayerHasTransmog=function() return false end}
            for _,side in ipairs({"Horde","Alliance"}) do
                expedition(side=="Alliance" and "plPL" or "enUS",side,function(login)
                    local cls=side=="Alliance" and "PALADIN" or "SHAMAN"
                    UnitClass=function() return cls,cls end
                    local a=login()
                    a.AchievementPanel.Open("instance")
                    local f=a.UI.chronicle
                    local p=f.achievements
                    medalClick(p.list.filters.missing)
                    medalClick(p.list.cards[2]);eq(p.selected,"plaguelands_all")
                    medalClick(p.detail.lines[2])
                    local page=medalPane(f)
                    local id=cls=="PALADIN" and 16728 or 16668
                    eq(page.actions[1].rewardItem,id)
                    page.actions[1].action()
                    assert(medalPane(f).gearPane:IsVisible())
                    eq(page.actions[1].rewardItem,id)
                    eq(page.back.text,"‹  "..a.Locale.Text("loot.backBoss"))
                    a.UI.RefreshCollection("sets")
                    eq(medalPane(f).actions[1].rewardItem,id)
                    page.actions[1].action();eq(medalPane(f).actions[1].rewardItem,id)
                    page.actions[2].action();eq(medalPane(f).TitleText.text,"Baron Rivendare")
                    medalClick(page.back);eq(medalPane(f).actions[1].rewardItem,id)
                    medalClick(page.back);assert(medalPane(f).gearPane:IsVisible())
                    medalClick(page.back);assert(medalPane(f).bossProfile:IsVisible())
                    medalClick(page.back);eq(p.selected,"plaguelands_all")
                    assert(p.detail:IsVisible() and not page:IsVisible())
                end)
            end
            C_TransmogCollection,methods.TryOn,methods.Undress=api,try,clear
        end)

        test("Baron Rivendare stays next to the medal sidebar through refresh, Back and category changes",function()
            for _,language in ipairs({"plPL","enUS"}) do
                expedition(language,"Horde",function(login)
                    local a=login()
                    a.AchievementPanel.Open("instance")
                    local f=a.UI.chronicle
                    local p=f.achievements
                    medalClick(p.list.filters.missing)
                    medalClick(p.list.cards[2]);eq(p.selected,"plaguelands_all")
                    local baron=p.detail.lines[2]
                    eq(baron.step.item.boss,"Baron Rivendare")
                    medalClick(baron)
                    local page=medalPane(f)
                    eq(page.TitleText.text,"Baron Rivendare")
                    assert(page.bossProfile:IsVisible())
                    eq(page.back.text,"‹  "..a.Locale.Text("aw.back_medal"))
                    local wins=a.settings.bossJournal.wins
                    wins[#wins+1]={instance="Stratholme",boss="Baron Rivendare",t=1700000000}
                    a.BossJournal.Start();a.Achievements.Bosses(true);a.UI.RefreshBossJournal(true)
                    eq(medalPane(f),page);eq(page.TitleText.text,"Baron Rivendare")
                    medalClick(page.back);eq(p.selected,"plaguelands_all");eq(p.filter,"missing")
                    assert(p.detail:IsVisible() and not page:IsShown())
                    eq(p.detail.lines[3].step.item.boss,"Baron Rivendare");assert(p.detail.lines[3].check:IsVisible())
                    medalClick(p.detail.lines[3]);medalClick(p.nav.world)
                    eq(p.group,"world");assert(p.list:IsVisible() and not page:IsShown())
                    medalClick(p.list.cards[1]);medalClick(p.detail.lines[1]);eq(medalPane(f),page)
                    assert(not page.bossProfile:IsShown());noPin(page)
                    medalClick(p.nav.world);assert(p.list:IsVisible() and not page:IsShown())
                    f:Hide()
                end)
            end
        end)

        test("Discovery medals open a protected clue, preserve Back and combine the live award with the discovery",function()
            for _,side in ipairs({"Horde","Alliance"}) do
                expedition(side=="Horde" and "plPL" or "enUS",side,function(login,state,bag)
                    local a,send=login()
                    local L=a.Locale.Text
                    local ids=a.settings.achievements
                    a.AchievementPanel.Open("world")
                    local f=a.UI.chronicle
                    local p=f.achievements
                    medalClick(p.list.cards[1]);eq(p.selected,"discoveries_1")
                    local line
                    for _,b in ipairs(p.detail.lines) do
                        if b.step and b.step.name=="Cozy Sleeping Bag" then line=b end
                    end
                    medalClick(line)
                    local page=medalPane(f)
                    assert(page:IsVisible());eq(page.TitleText.text,"Cozy Sleeping Bag");noPin(page)
                    eq(page.back.text,"‹  "..L("aw.back_medal"))
                    choose(page,L("secret.reveal"))
                    assert(page.actions[1].mapIcon:IsShown())
                    eq(ids.discoveries_1,nil);eq(a.Secrets.Progress(),0)
                    medalClick(page.back)
                    assert(p.detail:IsVisible());eq(p.selected,"discoveries_1")
                    medalClick(line);noPin(page)
                    a.Celebrations.Toggle(true)
                    send("QUEST_TURNED_IN",79976,0,0);drain()
                    eq(medalPane(f),page);eq(page.back.text,"‹  "..L("aw.back_medal"))
                    assert(page.copyText:find(L("secret.found"),1,true));noPin(page)
                    assert(ids.discoveries_1>0)
                    local toast=a.Celebrations.frame
                    assert(toast:IsShown() and toast.medal)
                    assert(toast.title.text:find(L("aw.discoveries_1"),1,true))
                    assert(toast.title.text:find("+"..L("aw.points",5),1,true))
                    assert(toast.name.text:find("Cozy Sleeping Bag",1,true))
                    bag[211527]=1;send("BAG_UPDATE_DELAYED");send("QUEST_TURNED_IN",79976,0,0);drain()
                    toast.scripts.OnUpdate(toast,8)
                    assert(not toast:IsShown());eq(a.Achievements.Read().byID.discoveries_3.done,1)
                    medalClick(page.back)
                    eq(p.selected,"discoveries_1");assert(p.detail.medal.row.earned)
                    f:Hide()
                end)
            end
        end)

        test("Dungeon medals keep the boss filter local and go straight to a final encounter or named target",function()
            for _,language in ipairs({"plPL","enUS"}) do
                expedition(language,"Horde",function(login,_,_,_,_,prefs)
                    local a=login()
                    local wins=a.settings.bossJournal.wins
                    local function addWin(name)
                        wins[#wins+1]={instance="Ragefire Chasm",boss=name,t=1700000000+#wins*300}
                        a.BossJournal.Start();a.Achievements.Bosses(true)
                    end
                    addWin("Unlisted add");eq(a.settings.achievements.bosses_1,nil)
                    addWin("Bazzalan");addWin("Bazzalan");addWin("Oggleflint")
                    prefs.onlyMissingBosses=nil
                    a.AchievementPanel.Open("instance")
                    local f=a.UI.chronicle
                    local p=f.achievements
                    medalClick(p.list.cards[4]);eq(p.selected,"clears_1")
                    local line=p.detail.lines[1]
                    eq(line.step.name,"Ragefire Chasm");eq(line.step.done,2);eq(line.step.total,4)
                    medalClick(line)
                    local page=medalPane(f)
                    assert(page.headerFilter.check:GetChecked());eq(prefs.onlyMissingBosses,nil)
                    eq(page.actions[1].caption.text,"Jergosh the Invoker")
                    local back="‹  "..a.Locale.Text("aw.back_medal")
                    eq(page.back.text,back)
                    page.actions[1].action();eq(medalPane(f),page);assert(page.back.text~=back)
                    medalClick(page.back)
                    eq(page.back.text,back);assert(page.headerFilter.check:GetChecked())
                    page.headerFilter.check.captionButton.scripts.OnClick()
                    eq(prefs.onlyMissingBosses,nil);assert(not page.headerFilter.check:GetChecked())
                    medalClick(page.back);eq(p.selected,"clears_1")
                    assert(p.detail:IsVisible() and p.next:IsVisible() and not page:IsVisible())
                    medalClick(p.next);eq(p.criteriaPage,2);medalClick(line);eq(medalPane(f),page)
                    medalClick(page.back);eq(p.criteriaPage,2)
                    medalClick(p.prev)
                    addWin("Jergosh the Invoker")
                    eq(line.step.item.boss,"Taragaman the Hungerer")
                    medalClick(line);eq(page.TitleText.text,"Taragaman the Hungerer")
                    medalClick(page.back);eq(p.selected,"clears_1")
                    addWin("Taragaman the Hungerer");eq(a.settings.achievements.clears_1,0)
                    medalClick(p.detail.back);medalClick(p.list.cards[2])
                    eq(p.selected,"plaguelands_all");eq(line.step.item.boss,"Balnazzar")
                    medalClick(line);eq(page.TitleText.text,"Balnazzar");eq(page.back.text,back)
                    medalClick(page.back);eq(p.selected,"plaguelands_all")
                    f:Hide()
                end)
            end
        end)

        test("Confirmed history adds exactly ten medals and 200 points once and preserves every older award",function()
            expedition("enUS","Horde",function(login,state,bag,bank)
                local a=login()
                local ids=a.settings.achievements
                local previous={}
                local extra={bosses=true,clears=true,raidBoss=true,plaguelands=true,discoveries=true}
                local count,points=0,0
                for _,spec in ipairs(a.AchievementCatalog) do
                    local key,threshold=spec[2],spec[3]
                    if not extra[key] then
                        local id=key.."_"..(threshold==0 and "all" or threshold)
                        count,points=count+1,points+spec[4]
                        ids[id]=1700000000+count
                        previous[id]=ids[id]
                    end
                end
                eq(count,93);eq(points,2000)
                local before=a.Achievements.Read()
                eq(before.points,before.maximum-200)
                local wins=a.settings.bossJournal.wins
                for zone,entries in pairs(a.BossData) do
                    for _,row in ipairs(entries) do
                        wins[#wins+1]={instance=zone,boss=row[1],t=1700000000+#wins*300}
                    end
                end
                for _,entry in ipairs(a.Secrets.Tracked()) do bank[entry.item.item]=1 end
                a.Celebrations.Achievement=function() error("replayed achievement") end
                a.Celebrations.Discovery=function() error("replayed discovery") end
                for i=1,2 do
                    a.BossJournal.Start();a.Achievements.Bosses(true)
                    a.Secrets.Start()
                    local after=a.Achievements.Read()
                    eq(after.earned,before.earned+10);eq(after.points,before.points+200)
                    for id,date in pairs(previous) do eq(ids[id],date) end
                    eq(ids.plaguelands_all,0);eq(ids.discoveries_all,0)
                    eq(after.byID.discoveries_all.total,7)
                end
            end)
        end)

        test("Secrets backfill the entire sleeping bag from the final quest and retire coordinate visits",function()
            for _,lang in ipairs({"plPL","enUS"}) do
                expedition(lang,"Horde",function(login,state,bag,bank,flags,prefs)
                    completedIDs={1,79976}
                    flags[79976]=false -- the list arrived before individual flags
                    local settings={visible=false,alerts=true,secretVisits={ashes=true,wagon=true,camp=true,wall=true,engine=true}}
                    local a,send=freshSession(settings)
                    send("PLAYER_LOGIN");send("PLAYER_ENTERING_WORLD");drain()
                    local n,total=a.Secrets.Progress()
                    eq(n,1);eq(total,7)
                    eq(a.settings.achievements.discoveries_1,0)
                    assert(not a.Celebrations.frame)
                    local page=open(a)
                    eq(page.actions[1].text,"Cozy Sleeping Bag")
                    assert(page.copyText:find("This Must Be The Place",1,true))
                    page.actions[1].action()
                    noPin(page)
                    assert(page.copyText:find("Eagle's Fist",1,true))
                    assert(not page.copyText:find(a.Locale.Text("secret.reveal"),1,true))
                    page.previous()
                    page.headerFilter.check.captionButton.scripts.OnClick()
                    eq(page.actions[1].text,"Traveler's Cache")
                    assert(not page.copyText:find("Cozy Sleeping Bag",1,true))
                    eq(prefs.secretTurnIns,nil);eq(prefs.secretItems,nil)
                    a.UI.chronicle:Hide()
                    completedIDs={1}
                    local loaded,event=freshSession(settings)
                    event("PLAYER_LOGIN");event("PLAYER_ENTERING_WORLD");drain()
                    eq(loaded.Secrets.Progress(),1)
                    assert(not loaded.Celebrations.frame)
                    state.guid="Player-11-002"
                    local alt=login()
                    eq(alt.Secrets.Progress(),0)
                    eq(alt.settings.achievements.discoveries_1,nil)
                end)
            end
        end)

        test("Secrets restore six Horde turn-ins as one reward and three library finds from a prior archive only",function()
            expedition("plPL","Horde",function(login)
                local a=login()
                local ids={78145,79007,79192,79980,79974,79975,79976,79947,78147}
                for _,id in ipairs(ids) do table.insert(a.settings.statistics.archive.questie,{id=id}) end
                local loaded,send=freshSession(a.settings)
                send("PLAYER_LOGIN");send("PLAYER_ENTERING_WORLD");drain()
                local L=loaded.Locale.Text
                local page=open(loaded)
                eq(loaded.Secrets.Progress(),4)
                eq(loaded.settings.secretItems[211527],nil)
                eq(loaded.settings.secretTurnIns[79976],true)
                assert(page.copyText:find(L("secret.questDone","This Must Be The Place"),1,true))
                page.actions[1].action();noPin(page)
                page.previous();page.headerFilter.check.captionButton.scripts.OnClick()
                assert(not page.copyText:find("Cozy Sleeping Bag",1,true))
                page.navigation[2].action()
                eq(page.actions[1].text,"Nar'thalas Almanac, Vol. 74")
                assert(not page.actions[2]:IsVisible())
                loaded.UI.chronicle:Hide()
            end)
        end)

        test("Secrets use character-specific Questie history, archive, bank reward or server flag without replaying alerts",function()
            expedition("plPL","Horde",function(login,state,bag,bank,flags)
                local a=login()
                local announced=0
                a.Celebrations.Discovery=function() announced=announced+1 end
                local original=a.Adapter.Scan(17)
                local rows={{Event="Quest",SubType="Complete",Quest=79976,Timestamp=time()-1}}
                Questie.db={char={guid="other",journey=rows}}
                a.Secrets.Sync();eq(a.Secrets.Progress(),0)
                Questie.db.char.guid=state.guid
                rows[1].SubType="Accept"
                a.Secrets.Sync();eq(a.Secrets.Progress(),0)
                rows[2]={Event="Quest",SubType="Complete",Quest=79976,Timestamp=time()-1}
                a.Secrets.Sync();eq(a.Secrets.Progress(),1)
                a.settings.statistics.archive.questie={{id=79976},{id=78145}}
                a.settings.statistics.archive.live={{id=78145},{id=78124}}
                a.Secrets.Sync();eq(a.Secrets.Progress(),3)
                local after=a.Adapter.Scan(17)
                eq(original.done,after.done);eq(original.total,after.total)
                eq(announced,0)
                Questie.db=nil
                flags[79976]=true
                local b=login();eq(b.Secrets.Progress(),1)
                flags[79976]=false;bank[211527]=1
                local c=login();eq(c.Secrets.Progress(),1)
                local page=open(c);page.actions[1].action();noPin(page)
                assert(page.copyText:find(c.Locale.Text("secret.itemDone","Cozy Sleeping Bag"),1,true))
                c.UI.chronicle:Hide()
            end)
        end)

        test("Secrets follow actual faction pickups, handoffs and turn-ins, with no route after the finale",function()
            for _,side in ipairs({"Horde","Alliance"}) do
                expedition(side=="Horde" and "plPL" or "enUS",side,function(login,state,bag)
                    local a,send=login()
                    local L=a.Locale.Text
                    local h=side=="Horde"
                    local ids={h and 79007 or 79008,79192,79980,79974,79975,79976}
                    local spots={h and "ashes" or "wagon",h and "wagon" or "ashes","litter","mound","eagle","wall","satchel"}
                    local maps={h and 1413 or 1436,h and 1436 or 1413,1442,1442,1432,1417,1417}
                    local page=open(a);page.actions[1].action()
                    local alerts=0
                    a.Celebrations.Discovery=function(name,icon,n,total)
                        eq(name,"Cozy Sleeping Bag");eq(n,1);eq(total,7);alerts=alerts+1
                    end
                    local pin
                    a.Compendium.OpenMap=function(points)pin=points[1];return true end
                    for i,id in ipairs(ids) do
                        eq(a.Secrets.Progress(),0)
                        noPin(page)
                        assert(page.copyText:find(L("secret."..spots[i]..".1"),1,true))
                        choose(page,L("secret.reveal"))
                        page.actions[1].action();eq(pin.map,maps[i])
                        activeIDs[id]=true
                        send("QUEST_ACCEPTED",1,id);drain()
                        noPin(page)
                        assert(page.copyText:find(L("secret."..spots[i+1]..".1"),1,true))
                        choose(page,L("secret.reveal"))
                        assert(page.copyText:find(L("secret."..spots[i+1]..".where"),1,true))
                        page.actions[1].action();eq(pin.map,maps[i+1])
                        choose(page,L("secret.hide"))
                        activeIDs[id]=nil
                        send("QUEST_TURNED_IN",id,10,0);drain()
                    end
                    noPin(page)
                    eq(alerts,1);eq(a.Secrets.Progress(),1)
                    bag[211527]=1;send("BAG_UPDATE_DELAYED");send("QUEST_TURNED_IN",79976,10,0);drain()
                    eq(alerts,1);eq(a.Secrets.Progress(),1)
                    a.UI.chronicle:Hide()
                end)
            end
        end)

        test("Secrets resume a partial chain without earlier flags and never credit an active or abandoned finale",function()
            expedition("enUS","Horde",function(login,state,bag,bank,flags)
                flags[79008]=true;flags[80001]=true
                local a,send=login()
                local page=open(a)
                local L=a.Locale.Text
                page.actions[1].action();assert(page.copyText:find(L("secret.ashes.1"),1,true))
                activeIDs[79974]=true;send("QUEST_LOG_UPDATE");drain()
                assert(page.copyText:find(L("secret.eagle.1"),1,true))
                activeIDs[79974]=nil;flags[79975]=true;activeIDs[79976]=true
                send("QUEST_LOG_UPDATE");drain()
                assert(page.copyText:find(L("secret.satchel.1"),1,true))
                activeIDs[79976]=nil;send("QUEST_REMOVED",79976);drain()
                assert(page.copyText:find(L("secret.wall.1"),1,true))
                eq(a.Secrets.Progress(),0)
                inCombat=true;send("QUEST_TURNED_IN",79976,10,0);eq(a.Secrets.Progress(),1)
                inCombat=false;send("PLAYER_REGEN_ENABLED");drain()
                assert(page.copyText:find(L("secret.found"),1,true));noPin(page)
                a.UI.chronicle:Hide()
            end)
        end)

        test("Secrets keep copy and map spoiler-safe in the Chronicle, with separate unscored leads",function()
            for _,lang in ipairs({"plPL","enUS"}) do
                expedition(lang,"Horde",function(login)
                    local a=login()
                    local ui,L=a.UI,a.Locale.Text
                    ui.SetScale(lang=="plPL" and .6 or 1)
                    ui.ShowCompact("exploration")
                    local list=ui.collections.exploration
                    local b=list.secrets
                    assert(b:IsVisible() and b.width>=b.caption:GetUnboundedStringWidth()+12)
                    local left=bounds(list.missing.captionButton,ui.frame)
                    assert(left.x+left.w+5<=bounds(b,ui.frame).x)
                    b.scripts.OnClick()
                    local frame=ui.chronicle
                    local album=frame.album
                    local page=album.panel.page
                    eq(album.category,"secrets")
                    assert(not album.tabs.secrets.enabled and album.tabs.secrets:IsVisible())
                    local tab=bounds(album.tabs.secrets,frame)
                    local above=bounds(album.tabs.bosses,frame)
                    assert(tab.y>above.y+above.h and tab.y+tab.h<bounds(album.zoneMap,frame).y)
                    assert(page:IsVisible() and page.headerMeter:IsVisible())
                    assert(page.TitleText:GetUnboundedStringWidth()<page.TitleText:GetWidth())
                    eq(page.headerMeter.value,0)
                    for group,keys in ipairs({{"ashes","camp","sewer"},{"engine","stairs","bridges","crypt"},{"volcano","page"}}) do
                        page.navigation[group].action()
                        eq(page.headerFilter:IsVisible(),group~=3)
                        eq(page.headerMeter:IsVisible(),group~=3)
                        for i,key in ipairs(keys) do
                            page.actions[i].action()
                            assert(page.back:IsVisible() and not page.headerFilter:IsVisible())
                            local prefix="secret."..key.."."
                            for j=1,3 do
                                if j>1 then choose(page,L("secret.next",j)) end
                                for k=1,3 do eq(not not page.copyText:find(L(prefix..k),1,true),k<=j) end
                                assert(not page.copyText:find(L(prefix.."where"),1,true))
                                noPin(page)
                            end
                            choose(page,L("secret.reveal"))
                            local solution=assert(page.copyText:find(L(prefix.."where"),1,true))
                            assert(solution<page.copyText:find(L(prefix.."1"),1,true))
                            assert(page.actions[1].mapIcon:IsVisible())
                            assert(not page.copyText:find("secret%.[a-z]"),page.copyText)
                            choose(page,L("secret.hide"));noPin(page)
                            choose(page,L("secret.reveal"));page.previous();noPin(page)
                            page.actions[i].action();noPin(page)
                            assert(page.copyText:find(L(prefix.."3"),1,true))
                            choose(page,L("secret.reset"));noPin(page)
                            eq(a.settings.secretHints[key],nil)
                            page.previous()
                        end
                    end
                    eq(a.Secrets.Progress(),0)
                    album.tabs.bosses.scripts.OnClick()
                    assert(not page.refreshSecrets and page.refreshBossJournal)
                    album.tabs.secrets.scripts.OnClick()
                    eq(page.TitleText.text,L("secret.title"))
                    assert(not page.refreshBossJournal and page.refreshSecrets)
                    frame:Hide()
                end)
            end
        end)

        test("Secrets use character keyring items without adding them to dungeon key totals",function()
            expedition("enUS","Horde",function(login)
                local old=C_Container
                local ring={221324,281358}
                C_Container={GetContainerNumSlots=function()return #ring end,
                    GetContainerItemID=function(_,i)return ring[i] end}
                local a,send=login()
                local page=open(a)
                eq(a.Secrets.Progress(),1)
                eq(a.settings.dungeonKeys.earned[281358],nil)
                eq(a.settings.dungeonKeys.earned[221324],nil)
                page.actions[2].action()
                assert(page.copyText:find(a.Locale.Text("secret.coast.1"),1,true))
                choose(page,a.Locale.Text("secret.reveal"))
                ring={}
                send("BAG_UPDATE_DELAYED");drain()
                noPin(page)
                assert(page.copyText:find(a.Locale.Text("secret.camp.1"),1,true))
                eq(a.Secrets.Progress(),1)
                C_Container=old
                a.UI.chronicle:Hide()
            end)
        end)

        test("Secrets require final items, advance on keys, distinguish bank and ignore stale position data",function()
            expedition("plPL","Horde",function(login,state,bag,bank,flags)
                local a,send=login()
                local L=a.Locale.Text
                local page=open(a)
                local alerts=0
                a.Celebrations.Discovery=function()alerts=alerts+1 end
                for _,v in ipairs({{2,221324,281347,"camp","coast"},{3,281350,281358,"sewer","sleeper"}}) do
                    local i,key,loot,start,goal=unpack(v)
                    page.actions[i].action()
                    assert(page.copyText:find(L("secret."..start..".1"),1,true))
                    choose(page,L("secret.reveal"))
                    bank[key]=1;send("BANKFRAME_OPENED");drain()
                    noPin(page)
                    assert(page.copyText:find("bank",1,true))
                    bank[key]=0;bag[key]=1;send("BAG_UPDATE_DELAYED");drain()
                    assert(page.copyText:find(L("secret."..goal..".1"),1,true))
                    noPin(page)
                    choose(page,L("secret.reveal"))
                    eq(a.Secrets.Progress(),i-2)
                    bag[loot]=1;bag[key]=0;send("BAG_UPDATE_DELAYED");drain()
                    eq(a.Secrets.Progress(),i-1);eq(alerts,i-1);noPin(page)
                    bag[loot]=nil;send("BAG_UPDATE_DELAYED");drain()
                    eq(a.Secrets.Progress(),i-1);eq(alerts,i-1)
                    page.previous()
                end
                page.navigation[2].action()
                page.headerFilter.check.captionButton.scripts.OnClick()
                bag[209847]=1;send("BAG_UPDATE_DELAYED");drain()
                eq(a.Secrets.Progress(),3)
                eq(page.actions[1].text,"Nar'thalas Almanac, Vol. 74")
                send("QUEST_TURNED_IN",78145,10,0);drain()
                eq(a.Secrets.Progress(),3);eq(alerts,3)
                flags[78124]=true;flags[78147]=true;flags[79947]=true;flags[79976]=true
                send("QUEST_LOG_UPDATE");drain()
                eq(a.Secrets.Progress(),7);eq(page.headerMeter.value,1)
                assert(page.copyText:find(L("secret.complete"),1,true))
                eq(alerts,3)
                a.UI.chronicle:Hide()
            end)
        end)
    end

    do
        local function click(button) button.scripts.OnClick(button) end

        local function progress(run)
            for _, language in ipairs({"plPL", "enUS"}) do
                session(language, function(login)
                    local a = login()
                    a.settings.chronicleView = "album"
                    a.UI.OpenChronicle(); drain()
                    local frame = a.UI.chronicle
                    local album = frame.album
                    local originalScan = a.Adapter.Scan
                    local target = {id=2, name="Active", level=20, completed=false, active=true}
                    local function scan()
                        return a.Core.Summarize({
                            {id=1, name="Done", completed=true},
                            {id=4, name="Optional", completed=false, breadcrumb=3, reason="AVAILABLE"},
                            {id=6, name="Already counted", active=true, repeatable=true, firstTurnIn=true, firstTurnInDone=true},
                            target,
                        })
                    end
                    local function refresh()
                        album.snapshot = a.Adapter.Snapshot()
                        album.summary = {loaded=true, zones={
                            {zoneID=811, zoneName="Completed", category="world", done=42, total=42},
                            {zoneID=812, zoneName="Nearly there", category="world", done=2, total=3},
                            {zoneID=813, zoneName="Loading", category="world", done=0, total=7, unknown=1},
                        }}
                        a.AchievementAlbum.Render(frame)
                    end
                    a.Adapter.Scan = function(id, snapshot)
                        if id == 812 then return scan() end
                        return originalScan(id, snapshot)
                    end
                    album.selectCategory("world")
                    refresh()
                    run(a, frame, album, target, refresh, scan)
                    a.Adapter.Scan = originalScan
                    frame:Hide()
                end)
            end
        end

        test("Progress category art, selected edge, count and meter columns fit in both languages", function()
            progress(function(a, frame, album)
                local seen, count = {}, 0
                for key, tab in pairs(album.tabs) do
                    local art, name = bounds(tab.icon, tab), bounds(tab.name, tab)
                    assert(tab.icon.texture:find("Interface\\Icons\\", 1, true))
                    assert(not seen[tab.icon.texture])
                    seen[tab.icon.texture], count = true, count + 1
                    assert(art.x + art.w < name.x and name.x + name.w < tab.width)
                    assert(tab.name:GetUnboundedStringWidth() <= name.w, tab.name.text)
                    eq(tab.accent:IsVisible(), key == "world")
                    eq(tab.band:IsVisible(), key == "world")
                end
                eq(count, 12)
                album.summary.zones[1].zoneName = "The Valley of the Ancient Giants"
                a.AchievementAlbum.Render(frame)
                local done, near, pending = unpack(album.rows, 1, 3)
                for _, row in ipairs({done, near, pending}) do
                    for _, part in ipairs({"bar", "count", "percent", "toggle"}) do
                        eq(bounds(row[part], row).x, bounds(done[part], done).x)
                    end
                    if row.bar:IsVisible() then
                        local name, bar = bounds(row.name, row), bounds(row.bar, row)
                        assert(name.x + name.w < bar.x and bar.x + bar.w < bounds(row.count, row).x)
                    end
                end
                assert(done.check:IsVisible() and done.icon:IsVisible() and done.iconRim:IsVisible())
                eq(done.bar.value, 1)
                assert(done.name:GetUnboundedStringWidth() <= done.name:GetWidth())
                eq(near.bar.value, 2/3)
                assert(not pending.bar:IsVisible() and pending.percent.text == "—")
                click(near)
                assert(near.toggle.up:IsVisible() and not near.toggle.down:IsVisible())
                click(done)
                assert(not near.openQuest:IsVisible() and not done.openQuest:IsVisible())
                assert(near.toggle.down:IsVisible() and not near.toggle.up:IsVisible())
                assert(not near.lastQuest)
                click(pending)
                assert(not pending.openQuest:IsVisible() and not pending.bar:IsVisible())
            end)
        end)

        test("Overview counts finished goals, separates unverified data and opens the three filtered lists", function()
            progress(function(a, frame, album)
                local L = a.Locale.Text
                local zones = album.summary.zones
                zones[4] = {zoneID=821,zoneName="Dungeon",category="dungeons",done=8,total=8}
                zones[5] = {zoneID=822,zoneName="Other",category="other",done=10,total=10}
                for _,tile in pairs(frame.collections) do tile.done,tile.total = 0,10 end
                frame.collections.books.done = 10
                frame.collections.keys.done = nil
                album.selectCategory("overview")
                local top = album.overview
                local tiles = top.tiles
                assert(top:IsVisible() and top.completed:IsVisible())
                eq(album.heading.text,L("album.earned"))
                eq(tiles.world.value.text,L("chronicle.fraction",1,3))
                eq(tiles.world.pending.text,L("album.pending",1))
                eq(tiles.world.bar.value,1/3)
                eq(tiles.dungeons.value.text,L("chronicle.fraction",1,1))
                eq(tiles.dungeons.bar.value,1)
                eq(tiles.dungeons.pending.text,"")
                eq(tiles.collections.pending.text,L("album.pending",1))
                eq(album.rows[1].goal.id,812)
                assert(album.rows[1].panel:IsVisible() and not album.rows[2]:IsVisible())
                local right = 0
                for _,key in ipairs({"world","dungeons","collections"}) do
                    local tile = tiles[key]
                    local r = bounds(tile,frame)
                    assert(right < r.x and r.y + r.h < bounds(top.subtitle,frame).y)
                    right = r.x + r.w
                    click(tile)
                    eq(album.category,key)
                    assert(not top:IsVisible() and not top.completed:IsVisible())
                    if key == "collections" then
                        local n = 0
                        for _,row in ipairs(album.rows) do if row:IsVisible() then n = n + 1 end end
                        eq(tile.value.text,L("chronicle.fraction",1,n))
                    end
                    album.selectCategory("overview")
                end
                zones[3].unknown = 0
                zones[3].done = zones[3].total
                zones[4].loaded = false
                a.AchievementAlbum.Render(frame)
                eq(tiles.world.value.text,L("chronicle.fraction",2,3))
                eq(tiles.world.pending.text,"")
                eq(tiles.dungeons.value.text,"—")
                assert(not tiles.dungeons.bar:IsVisible())
                zones[2].done = 3
                a.AchievementAlbum.Render(frame)
                eq(top.subtitle.text,L("album.start"))
                assert(not album.rows[1].check:IsVisible())
                click(top.completed)
                eq(album.category,"earned")
                eq(album.rows[1].goal.id,812)
                assert(not top:IsVisible())
            end)
        end)

        test("Framed art stays visible across completion, with a dedicated check column for zones and dungeons", function()
            progress(function(a, frame, album)
                local function checkLayout(row, earned)
                    local rim, art = bounds(row.iconRim, row), bounds(row.icon, row)
                    local title, percent = bounds(row.name, row), bounds(row.percent, row)
                    local mark, arrow = bounds(row.check, row), bounds(row.toggle, row)
                    assert(row.icon:IsVisible() and row.iconRim:IsVisible() and row.icon.texture)
                    assert(rim.x < art.x and art.x + art.w < rim.x + rim.w)
                    assert(rim.y >= 0 and rim.y + rim.h <= row.height and rim.x + rim.w < title.x)
                    eq(row.name.justifyH, "LEFT")
                    eq(row.check:IsVisible(), earned)
                    assert(mark.x >= percent.x + percent.w + 4 and mark.x + mark.w + 4 <= arrow.x)
                    eq(mark.y + mark.h / 2, row.height / 2)
                    return mark.x
                end
                local first = album.rows[1]
                local zoneHeight, zoneIcon = first.height, first.iconRim.width
                local zoneFrame, zoneMark = first.iconRim.texture, first.check.texture
                local zonePitch = bounds(album.rows[2],frame).y - bounds(first,frame).y
                local x = checkLayout(first, true)
                eq(checkLayout(album.rows[2], false), x)
                eq(checkLayout(album.rows[3], false), x)
                local zones = album.summary.zones
                for i = 1, 2 do
                    zones[#zones+1] = {zoneID=830+i, zoneName="Dungeon "..i, category="dungeons", done=2-i, total=1}
                end
                album.selectCategory("dungeons")
                local dungeon = album.rows[1]
                eq(checkLayout(dungeon, true), x)
                eq(checkLayout(album.rows[2], false), x)
                eq(album.heading.text, a.Locale.Current() == "plPL" and "Questy w dungeonach" or "Dungeon quests")
                eq(album.tabs.dungeons.name.text, a.Locale.Text("dungeon.list"))
                eq(dungeon.height,zoneHeight)
                eq(dungeon.iconRim.width,zoneIcon)
                eq(dungeon.iconRim.texture,zoneFrame)
                eq(dungeon.check.texture,zoneMark)
                eq(bounds(album.rows[2],frame).y - bounds(dungeon,frame).y, zonePitch)
                assert(dungeon.toggle.plan:IsVisible() and not dungeon.toggle.down:IsVisible())
                local art = dungeon.icon.texture
                zones[4].done = 0
                a.AchievementAlbum.Render(frame)
                eq(checkLayout(dungeon, false), x)
                eq(dungeon.icon.texture, art)
                album.selectCategory("world")
                assert(not first.toggle.plan:IsVisible() and first.toggle.down:IsVisible())
                click(first)
                assert(first.panel:IsVisible() and first.toggle.up:IsVisible())
            end)
        end)

        test("The last counted quest shows its live objective, opens inside Progress and returns to the expanded zone", function()
            progress(function(a, frame, album, target)
                local objectives = C_QuestLog.GetQuestObjectives
                local text = "0/2 Herbs"
                C_QuestLog.GetQuestObjectives = function(id)
                    if id == 2 then return {{text="1/1 Complete",finished=true},{text=text,finished=false}} end
                end
                local row = album.rows[2]
                click(row)
                eq(row.detail.text, a.Locale.Text("album.last", target.name))
                eq(row.preview.text, text)
                eq(row.lastQuest.id, 2)
                assert(row.openQuest:IsVisible() and row.action:IsVisible())
                local hint, card, list = bounds(row.preview,row.panel), bounds(row.openQuest,row.panel), bounds(row.action,row.panel)
                assert(hint.y + hint.h < card.y and card.y + card.h < row.panel.height)
                assert(card.x + card.w < list.x and list.x + list.w < row.panel.width)
                text = "1/2 Herbs"
                a.AchievementAlbum.Render(frame)
                eq(row.preview.text, text)
                inCombat = true; click(row.openQuest); inCombat = false
                assert(album:IsVisible())
                click(row.openQuest)
                assert(frame.page:IsVisible() and frame.pageBack:IsVisible() and not album:IsVisible())
                assert(frame.pageBack.text:find(a.Locale.Text("album.back_progress"),1,true))
                click(frame.pageBack)
                eq(album.category, "world")
                assert(row.panel:IsVisible() and row.openQuest:IsVisible())
                eq(row.preview.text, text)
                C_QuestLog.GetQuestObjectives = objectives
            end)
        end)

        test("Progress returns to page two, then clears the last quest when a different goal is expanded", function()
            progress(function(a, frame, album)
                local zones = album.summary.zones
                for i = 1, 10 do
                    zones[#zones+1] = {zoneID=900+i, zoneName="Done "..i, category="world", done=1, total=1}
                end
                a.AchievementAlbum.Render(frame)
                click(album.after)
                local row = album.rows[1]
                eq(row.goal.id, 812)
                click(row)
                click(row.openQuest)
                click(frame.pageBack)
                eq(album.page, 2)
                assert(row.openQuest:IsVisible() and row.lastQuest.id == 2)
                click(album.before)
                click(row)
                assert(not row.lastQuest and not row.openQuest:IsVisible() and row.check:IsVisible())
                click(album.after)
                eq(row.goal.id, 812)
                assert(not row.panel:IsVisible())
            end)
        end)

        test("Progress follows pickup, turn-in and level requirements without guessing from stale scans", function()
            progress(function(a, frame, album, target, refresh, scan)
                local row, L = album.rows[2], a.Locale.Text
                local original = a.Adapter.Details
                a.Adapter.Details = function(q)
                    if q.id == 2 then return {start={"Scout"},finish={"Captain"},goals={},prerequisites={}} end
                    return original(q)
                end
                target.readyForTurnIn = true
                click(row)
                eq(row.preview.text, L("next.turn_in","Captain"))
                target.readyForTurnIn, target.active, target.reason = nil, false, "AVAILABLE"
                refresh()
                eq(row.preview.text, L("next.pick_up","Scout"))
                target.reason, target.requiredLevel = "LEVEL_TOO_LOW", 60
                refresh()
                eq(row.preview.text, L("next.level",60))
                a.Adapter.Scan = function() local z = scan(); z.loaded = false; return z end
                refresh()
                assert(not row.lastQuest and not row.openQuest:IsVisible() and row.action:IsVisible())
                eq(row.preview.text, L("loading.unavailable"))
                a.Adapter.Scan = function() return scan() end
                target.completed = true
                refresh()
                assert(not row.lastQuest and not row.openQuest:IsVisible())
                album.summary.zones[2].done = 3
                a.AchievementAlbum.Render(frame)
                assert(row.check:IsVisible() and not row.openQuest:IsVisible())
                eq(row.percent.text, "100%")
                a.Adapter.Details = original
            end)
        end)
    end

    test("Loot links cover every reviewed direct drop once per boss, with the right class, armor and wing",function()
        session("enUS",function(login,state)
            local api,unit=C_TransmogCollection,UnitClass
            C_TransmogCollection={PlayerHasTransmog=function() return false end}
            local a=login()
            local loot=a.BossLoot
            local expected,seen,items,bosses,zones={},{},{},{},{}
            local function pair(npc,item) return npc.."/"..item end
            for id,drop in pairs(a.GearDrops) do
                for i=2,#drop do
                    local wing,name=unpack(drop[i])
                    local zone=wing:find("Blackrock Spire",1,true) and "Blackrock Spire" or wing:match("^[^:]+")
                    if name~="Trash Drops" then
                        local info=assert(a.BossJournal.Find(zone,name),name)
                        eq(info.wing or zone,wing)
                        eq(a.BossJournal.FindDrop(wing,name),info)
                        expected[pair(info.npc,id)]=true
                    end
                end
            end
            local skills={}
            for _,prof in ipairs(a.RecipeBook.order) do skills[prof]=true end
            a.RecipeBook.SetActive(skills)
            a.settings.cookingLearned,a.settings.cookingChecked={},{}
            for npc,scrolls in pairs(a.BossRecipeDrops) do
                for _,item in ipairs(scrolls) do
                    local spell=assert(a.RecipeBook.ForScroll(item))
                    local data=a.RecipeBook.Lookup(spell)
                    eq(data.scroll,item)
                    if data.profession then a.settings.tradeRecipes[spell]=false
                    else a.settings.cookingLearned[spell]=nil;a.settings.cookingChecked[spell]=true end
                    local found=0
                    for _,source in ipairs(loot.RecipeSources(item,"Horde")) do
                        if source.info.npc==npc then found=found+1 end
                    end
                    eq(found,1)
                    assert(not expected[pair(npc,item)])
                    expected[pair(npc,item)]=true
                end
            end
            for _,cls in ipairs({"WARRIOR","SHAMAN","HUNTER","PALADIN","ROGUE","DRUID","MAGE","WARLOCK","PRIEST"}) do
                UnitClass=function() return cls,cls end
                state.faction=cls=="PALADIN" and "Alliance" or "Horde"
                for _,src in ipairs(loot.List()) do
                    local unique={}
                    bosses[src.info.npc]=true
                    zones[src.instance]=true
                    assert(src.info.npc~=6906 or state.faction=="Horde")
                    for _,entry in ipairs(src.missing) do
                        local id=pair(src.info.npc,entry.item)
                        assert(expected[id] and not unique[id],id)
                        if entry.gearSet then
                            assert(entry.gearSet.kind=="dungeon" or entry.gearSet.kind=="t0")
                            if entry.gearSet.cls then eq(entry.gearSet.cls,cls) end
                        end
                        eq(entry.status,"missing")
                        unique[id],seen[id],items[entry.item]=true,true,true
                    end
                end
                if cls=="SHAMAN" or cls=="PALADIN" then
                    local shaman=cls=="SHAMAN"
                    eq(#loot.List("#16667"),shaman and 1 or 0)
                    eq(#loot.List("#16727"),shaman and 0 or 1)
                    eq(#loot.List("Bloodmail"),shaman and 6 or 0)
                    eq(#loot.List("Deathbone"),shaman and 0 or 6)
                    eq(#loot.List("16671"),0)
                    eq(#loot.List("Living Rivendare"),0)
                    eq(#loot.List("undead rivendare"),1)
                end
            end
            local function size(t) local n=0;for _ in pairs(t) do n=n+1 end;return n end
            eq(size(items),303);eq(size(bosses),166);eq(size(seen),1285);eq(size(zones),25)
            for k in pairs(expected) do assert(seen[k],k) end
            assert(not loot.ForBoss("Onyxia's Lair","Onyxia"))
            assert(not loot.ForBoss("Scholomance","Baron Rivendare"))
            assert(not loot.ForBoss("Stratholme","Trash Drops"))
            C_TransmogCollection,UnitClass=api,unit
        end)
    end)

    test("Shared dungeon recipes keep every source and lead back to the selected boss in both languages",function()
        for _,language in ipairs({"plPL","enUS"}) do
            session(language,function(login,state)
                local a,send=login()
                local ui,book,loot=a.UI,a.RecipeBook,a.BossLoot
                local skills={[333]=true,[185]=true,[202]=true}
                book.PlayerSkills=function() return skills end
                book.SetActive(skills)
                local shared=book.ForScroll(273103)
                local cooking=book.ForScroll(273102)
                eq(book.ForScroll(274049),1293088);eq(book.ForScroll(7192),8895)
                a.settings.tradeRecipes[shared]=false
                a.settings.tradeRecipes[8895]=false
                a.settings.tradeRecipes[1293088]=false
                a.settings.cookingLearned,a.settings.cookingChecked={},{[cooking]=true}
                local source=a.Adapter.CookingSources
                a.Adapter.CookingSources=function(recipe)
                    if recipe.scroll==273103 then
                        return {{kind="vendor",id=77,title="Vendor",points={}},
                            {kind="drop",id=246020,title="Shade",points={{area=99,x=5,y=6}}}}
                    end
                end
                eq(#loot.List("274049"),1);eq(#loot.List("7192"),1)
                eq(#loot.List("Pusillin"),0)
                assert(loot.ForBoss("Dire Maul","Pusillin").pending[185])
                local drops,s=loot.List("273103")
                eq(#drops,2);eq(drops[1].info.npc,246020);eq(drops[2].info.npc,4421)
                local sources=a.Cooking.Sources({id=shared,recipe=book.Lookup(shared)})
                eq(#sources,3);eq(sources[1].kind,"vendor");eq(sources[2].points[1].area,99)
                assert(sources[2].title:find("City of Dalaran",1,true))
                assert(sources[3].title:find("Razorfen Kraul",1,true))
                local _,all=loot.List()
                eq(s.total,all.total);eq(s.done,all.done)
                ui.OpenBossJournal("loot")
                local page=ui.chronicle.album.panel.page
                local field=page.cardSearch
                local function search(q)
                    field:SetText(q);field.scripts.OnTextChanged(field,true)
                end
                search("273103")
                page.actions[2].action()
                eq(page.TitleText.text,"Charlga Razorflank")
                eq(page.actions[1].rewardItem,273103)
                page.actions[1].action()
                assert(page.collection.nextStep:find("Charlga Razorflank",1,true))
                assert(page.copyText:find("Shade of the Archmage",1,true))
                send("NEW_RECIPE_LEARNED",shared);drain()
                eq(#loot.List("273103"),0)
                local _,after=loot.List()
                eq(after.done,all.done+1);eq(after.total,all.total)
                page.previous();page.previous();eq(field:GetText(),"273103")
                search("273102")
                eq(page.actions[1].text,"Cookie")
                page.actions[1].action();eq(page.actions[1].rewardItem,273102)
                page.actions[1].action();eq(page.collection.entry.id,cooking)
                assert(page.collection.nextStep:find("The Deadmines",1,true))
                send("NEW_RECIPE_LEARNED",cooking);drain()
                eq(#loot.List("273102"),0)
                assert(a.settings.cookingLearned[cooking] and not a.settings.tradeRecipes[cooking])
                a.Adapter.CookingSources=source
            end)
        end
    end)

    test("Loot resolves full dungeon and wing names, filters faction and prioritizes searched drops",function()
        session("enUS",function(login,state)
            local a=login()
            local loot,book=a.BossLoot,a.RecipeBook
            book.SetActive({[164]=true,[165]=true,[171]=true,[182]=true})
            local scrolls={251400,252896,12835,12834,13519,273106}
            for _,item in ipairs(scrolls) do a.settings.tradeRecipes[book.ForScroll(item)]=false end
            eq(#loot.List("Lower Blackrock Spire 12835"),1)
            eq(#loot.List("Upper Blackrock Spire 12835"),0)
            eq(#loot.List("Upper Blackrock Spire 12834"),1)
            eq(#loot.List("Lower Blackrock Spire 12834"),0)
            eq(#loot.List("Excavation Site: Wetlands 273106"),1)
            eq(#loot.List("251400"),15)
            eq(#loot.List("The Lost Dwarves"),1)
            local dwarves=loot.ForBoss("Uldaman","Baelog","252896")
            eq(#dwarves.missing,2);eq(dwarves.missing[1].item,252896)
            state.faction="Alliance"
            eq(#loot.List("251400"),14);eq(#loot.List("The Lost Dwarves"),0)
            assert(not loot.ForBoss("Uldaman","Baelog"))
            eq(#loot.RecipeSources(251400,"Alliance"),14)
            eq(#loot.RecipeSources(251400,"Horde"),15)
            local read=a.Adapter.CookingSources
            a.Adapter.CookingSources=function() return {{kind="drop",id=6906,title="Baelog",points={}}} end
            local id=book.ForScroll(251400)
            local sources=a.Cooking.Sources({id=id,recipe=book.Lookup(id)})
            eq(#sources,14)
            for _,source in ipairs(sources) do assert(source.id~=6906) end
            a.Adapter.CookingSources=read
            book.SetActive({})
            for _,item in ipairs(scrolls) do eq(#loot.List(tostring(item)),0) end
        end)
    end)

    test("Loot keeps unknowns separate, ignores inactive skills and updates the recipe card without Questie data",function()
        session("plPL",function(login,state,prefs)
            local api=C_TransmogCollection
            C_TransmogCollection=nil
            local a,send=login()
            local book,loot,L=a.RecipeBook,a.BossLoot,a.Locale.Text
            local skills={[171]=true}
            book.PlayerSkills=function() return skills end
            book.SetActive(skills)
            a.settings.tradeRecipes[17637]=nil
            a.settings.recipeScans[171]=nil
            a.settings.tradeRecipes[18458]=false
            local rows,s=loot.List()
            eq(#rows,0);assert(s.pending.sets and s.pending[171] and not s.pending[197])
            SlashCmdList.FOREVERCOMPLETIONIST("lupy")
            local album=a.UI.chronicle.album
            local page=album.panel.page
            assert(page.copyText:find(L("loot.wardrobe"),1,true))
            assert(page.copyText:find(L("profession.open",book.Name(171)),1,true))
            assert(not page.copyText:find(L("loot.collected"),1,true))
            a.settings.tradeRecipes[17637]=false
            a.UI.RefreshCollection("recipes")
            eq(#loot.List("Ras Frostwhisperer"),1)
            eq(#loot.List("13521"),1);eq(#loot.List("17637"),1)
            eq(#loot.List("Robe of the Void"),0)
            eq(page.actions[1].text,"Ras Frostwhisper")
            page.actions[1].action()
            eq(page.actions[1].rewardItem,13521)
            local read=a.Adapter.CookingSources
            a.Adapter.CookingSources=function() return nil end
            page.actions[1].action()
            eq(page.collection.entry.id,17637)
            assert(page.copyText:find("Ras Frostwhisper",1,true))
            assert(page.copyText:find("Scholomance",1,true))
            local entry=page.collection.entry
            a.Adapter.CookingSources=function() return {{kind="drop",id=10508,title="Ras",points={}},
                {kind="vendor",id=77,title="Other",points={}}} end
            local sources=a.Cooking.Sources(entry)
            eq(#sources,2);eq(sources[2].kind,"vendor")
            assert(sources[1].title:find("Scholomance",1,true))
            a.Adapter.CookingSources=read
            assert(album.tabs.bosses:IsVisible() and page:IsVisible())
            send("NEW_RECIPE_LEARNED",17637);drain()
            eq(page.collection.entry.status,"owned")
            eq(#loot.List("13521"),0)
            page.previous();eq(page.TitleText.text,"Ras Frostwhisper")
            -- The Alchemy Laboratory blueprint still needs verification.
            assert(not page.copyText:find(L("loot.collected"),1,true))
            assert(page.copyText:find(L("profession.open",book.Name(171)),1,true))
            a.settings.tradeRecipes[book.ForScroll(273112)]=true
            a.UI.RefreshCollection("recipes")
            assert(page.copyText:find(L("loot.collected"),1,true))
            page.previous()
            local _,progress=loot.List()
            eq(progress.done,2)
            assert(progress.unknown>0 and page.meta.text:find(L("loot.partial",2,progress.total,progress.unknown),1,true))
            assert(page.headerMeter:IsVisible() and math.abs(page.headerMeter.value-2/progress.total)<1e-8)
            assert(not page.actions[1]:IsVisible())
            book.SetActive({});eq(#loot.List(),0)
            assert(not loot.ForBoss("Scholomance","Ras Frostwhisper"))
            C_TransmogCollection=api
        end)
    end)

    test("Standalone loot waits for player data, keeps the model on unrelated updates and checks the scroll in bags",function()
        session("enUS",function(login)
            local a=login()
            local ui,book,L=a.UI,a.RecipeBook,a.Locale.Text
            local active,items=book.Active,C_Item
            book.Active=function() return nil end
            local closed=false
            ui.ShowGearBoss(nil,"Scholomance","Ras Frostwhisper",function() closed=true end)
            local page=ui.questCard
            assert(page.copyText:find(L("loot.loading"),1,true))
            assert(not page.copyText:find(L("loot.collected"),1,true))
            book.Active=active
            book.SetActive({[171]=true})
            a.settings.tradeRecipes[17637]=false
            ui.RefreshCollection("recipes")
            eq(page.actions[1].rewardItem,13521)
            local original=page.refreshBossJournal
            ui.RefreshCollection("recipes");ui.RefreshCollection("sets")
            eq(page.refreshBossJournal,original)
            page.actions[1].action()
            assert(page.collection.entry.id==17637 and not ui.ChronicleVisible())
            C_Item=setmetatable({GetItemCount=function(id) return id==13521 and 1 or 0 end},{__index=items or {}})
            ui.RefreshBagSteps()
            eq(page.collection.nextStep,L("next.learn_scroll"))
            eq(#a.BossLoot.List("13521"),1)
            page.previous()
            eq(page.TitleText.text,"Ras Frostwhisper")
            page.previous();assert(closed)
            C_Item=items
        end)
    end)

    test("Krastinov opens his five drops, shared loot counts once and the journal layout stays fixed",function()
        local try,clear=methods.TryOn,methods.Undress
        function methods:Undress() self.outfit={} end
        function methods:TryOn(link) self.outfit[#self.outfit+1]=link end
        for _,language in ipairs({"plPL","enUS"}) do
            session(language,function(login,state)
                state.faction="Alliance"
                UnitClass=function() return "Paladin","PALADIN" end
                local api,owned=C_TransmogCollection,{}
                C_TransmogCollection={PlayerHasTransmog=function(id) return owned[id]==true end}
                local a,send=login()
                a.RecipeBook.PlayerSkills=function() return {} end
                a.RecipeBook.SetActive({})
                local ui,L=a.UI,a.Locale.Text
                ui.OpenBossJournal()
                local frame=ui.chronicle
                local album=frame.album
                local page=album.panel.page
                local function click(button)
                    assert(button:IsVisible())
                    button.scripts.OnClick(button)
                end
                click(page.navigation[4])
                local nav,search=bounds(page.navigation[1],page),bounds(page.cardSearch,page)
                click(page.navigation[5])
                eq(bounds(page.navigation[1],page).y,nav.y)
                eq(bounds(page.cardSearch,page).y,search.y)
                local rows,s=a.BossLoot.List()
                eq(#rows,13);eq(s.total,14);eq(s.done,0);eq(s.unknown,0)
                assert(page.headerMeter:IsVisible());eq(page.headerMeter.value,0)
                assert(page.meta.text:find(L("loot.progress",L("boss.fraction",0,14,0)),1,true))
                local field=page.cardSearch
                field:SetText("Deathbone");field.scripts.OnTextChanged(field,true)
                local doctor="Doctor Theolen Krastinov"
                for _,index in ipairs({1,1,2}) do
                    local title=index==1 and doctor or "Instructor Malicia"
                    eq(page.actions[index].text,title)
                    click(page.actions[index])
                    eq(page.TitleText.text,title)
                    assert(page.bossProfile:IsVisible() and page.bossProfile.preview:GetWidth()>0)
                    assert(album.tabs.bosses:IsVisible() and not page.cardSearch:IsVisible())
                    assert(not page.copyText:find(L("loot.targets",6),1,true))
                    for i,id in ipairs({14624,14622,14620,14623,14621}) do
                        eq(page.actions[i].rewardItem,id)
                    end
                    assert(not page.actions[6]:IsVisible())
                    click(page.actions[1])
                    eq(page.TitleText.text,"Deathbone Guardian")
                    page.previous();eq(page.TitleText.text,title)
                    page.previous();eq(page.actions[1].text,doctor)
                    assert(not page.bossProfile:IsVisible() and page.headerMeter:IsVisible())
                end
                field:SetText("noresult");field.scripts.OnTextChanged(field,true)
                assert(not page.actions[1]:IsVisible())
                owned[14624]=true
                send("TRANSMOG_COLLECTION_UPDATED");drain()
                eq(field:GetText(),"noresult");assert(math.abs(page.headerMeter.value-1/14)<1e-8)
                rows,s=a.BossLoot.List("14624")
                eq(#rows,0);eq(s.done,1);eq(s.total,14)
                for _,boss in ipairs(a.BossLoot.List()) do
                    for _,drop in ipairs(boss.missing) do owned[drop.item]=true end
                end
                ui.RefreshCollection("sets")
                eq(page.headerMeter.value,1)
                field:SetText("");field.scripts.OnTextChanged(field,true)
                assert(page.copyText:find(L("loot.collected"),1,true))
                C_TransmogCollection=api
            end)
        end
        methods.TryOn,methods.Undress=try,clear
    end)

    test("Loot search survives a kill, set drill-down, wardrobe updates, combat and a saved history reload",function()
        local try,clear=methods.TryOn,methods.Undress
        function methods:Undress() self.outfit={} end
        function methods:TryOn(link) self.outfit[#self.outfit+1]=link end
        for _,language in ipairs({"plPL","enUS"}) do
            session(language,function(login,state,prefs)
                local api,instance,log=C_TransmogCollection,GetInstanceInfo,ForeverDungeonJournalCharacterDB
                ForeverDungeonJournalCharacterDB=nil
                local got={}
                C_TransmogCollection={PlayerHasTransmog=function(id) return got[id]==true end}
                local a,send=login()
                local ui,L=a.UI,a.Locale.Text
                a.RecipeBook.PlayerSkills=function() return {[171]=true} end
                a.RecipeBook.SetActive(a.RecipeBook.PlayerSkills())
                a.settings.tradeRecipes[17637]=false
                prefs.onlyMissingBosses=true
                inCombat=true;SlashCmdList.FOREVERCOMPLETIONIST("loot");inCombat=false
                assert(not ui.ChronicleVisible())
                SlashCmdList.FOREVERCOMPLETIONIST("bosses")
                local album=ui.chronicle.album
                local page=album.panel.page
                page.navigation[5].action()
                for i=1,5 do
                    local tab=page.navigation[i]
                    local b=bounds(tab,page)
                    assert(b.w>=tab.caption:GetUnboundedStringWidth()+26 and b.x+b.w<=page:GetWidth())
                end
                assert(page.headerMeter:IsVisible() and page.cardSearch:IsVisible())
                eq(page.cardSearch.hint.text,L("loot.search"))
                page.pageAfter.scripts.OnClick()
                eq(page.pageNumber.text,"2 / 3")
                page.actions[1].action();page.previous()
                eq(page.pageNumber.text,"2 / 3")
                local field=page.cardSearch
                local q="undead #16668"
                field:SetFocus();field:SetText(q);field.scripts.OnTextChanged(field,true)
                eq(page.actions[1].text,"Baron Rivendare")
                eq(field.count.text,L("boss.results",1))
                local before=page.refreshLoot
                ui.RefreshCollection("recipes")
                eq(page.refreshLoot,before);assert(field.focus)
                GetInstanceInfo=function() return "Stratholme","party",1,"",5,nil,nil,329 end
                send("BOSS_KILL",123,"Baron Rivendare");drain()
                eq(a.BossJournal.Snapshot().unique,1)
                eq(page.actions[1].text,"Baron Rivendare")
                eq(field:GetText(),q)
                page.actions[1].action()
                assert(page.copyText:find(L("boss.kills",1),1,true))
                eq(page.actions[1].rewardItem,16668)
                page.scroll.GetVerticalScrollRange=function() return 500 end
                page.scroll:SetVerticalScroll(73)
                page.actions[1].action()
                assert(page.gearPane:IsVisible() and album.tabs.bosses:IsVisible())
                eq(page.TitleText.text,"The Elements");eq(page.actions[1].rewardItem,16668)
                page.actions[1].action()
                eq(page.actions[1].rewardItem,16668)
                page.previous();page.previous()
                eq(page.scroll:GetVerticalScroll(),73)
                eq(page.TitleText.text,"Baron Rivendare")
                page.previous();eq(field:GetText(),q)
                got[16668]=true
                inCombat=true;send("TRANSMOG_COLLECTION_UPDATED");drain()
                assert(page.actions[1]:IsVisible())
                inCombat=false;send("PLAYER_REGEN_ENABLED");drain()
                eq(field:GetText(),q);eq(field.count.text,L("boss.results",0))
                assert(not page.actions[1]:IsVisible())
                assert(prefs.onlyMissingBosses)
                eq(#a.settings.bossJournal.wins,1)
                local again,start=freshSession(a.settings)
                start("PLAYER_LOGIN");start("PLAYER_ENTERING_WORLD");drain()
                eq(again.BossJournal.Snapshot().unique,1)
                eq(#again.settings.bossJournal.wins,1)
                eq(#again.BossLoot.List("16668"),0)
                C_TransmogCollection,GetInstanceInfo,ForeverDungeonJournalCharacterDB=api,instance,log
            end)
        end
        methods.TryOn,methods.Undress=try,clear
    end)

    test("Preparation index counts the actual rows, flags blocked quests and jumps to the right section",function()
        for _,language in ipairs({"plPL","enUS"}) do
            session(language,function(login)
                local a=login()
                local ui,L=a.UI,a.Locale.Text
                local q={id=701,name="Before the raid",status="available"}
                local blocked={id=702,name="Requires a key",status="blocked"}
                local active={id=703,name="In the log",status="active"}
                a.DungeonGuide.Checklist=function()
                    return {before={q,blocked},outside={},preparation={},run={active},uncertain={},optional={}},
                        nil,{{title="Step",body="Check the entrance",quest=q}}
                end
                a.DungeonKeys.ForDungeon=function()return {}end
                a.Adapter.QuestStart=function()return {"Town"}end
                ui.OpenDungeonPlan({zoneID=2100,zoneName="Maraudon",rows={}},nil,{phase="prepare"})
                local page=ui.questCard
                local rows=page.sidebar.rows
                eq(page.sidebar.title.text,L("guide.plan_checklist"))
                eq(rows[1].caption.text,L("guide.plan_pickup"));eq(rows[1].marker.text,"2")
                eq(rows[1].hint.text,L("guide.plan_locked",1))
                eq(rows[2].caption.text,L("quest.in_progress"));eq(rows[2].marker.text,"1")
                eq(rows[3].caption.text,"Step");eq(rows[3].marker.text,"")
                page.scroll.GetVerticalScrollRange=function()return 800 end
                rows[1].action()
                eq(page.scroll:GetVerticalScroll(),page.sections[2].offset)
                assert(page.sections[2].offset>0)
                rows[2].action()
                eq(page.scroll:GetVerticalScroll(),page.sections[3].offset)
                page:Hide()
            end)
        end
    end)

    test("Dungeon routes use encounter names in this instance and count shared loot once at a stop",function()
        session("enUS",function(login)
            local a=login()
            local loot=a.BossLoot
            local paired={sourceName="Immol'thar / Prince Tortheldrin"}
            local other={sourceName="Ras Frostwhisper",display=14173}
            local stops=loot.ForRoute("Dire Maul",{paired,other})
            eq(#stops[paired].bosses,2);eq(stops[other],nil)
            eq(stops[paired].bosses[1].info.name,"Immol'thar")
            eq(stops[paired].bosses[2].info.name,"Prince Tortheldrin")
            local shared={sourceName="Doctor Theolen Krastinov / Instructor Malicia / Instructor Malicia"}
            local unknown={sourceName="Great Ossuary"}
            a.GearSets.Piece=function(set,index)
                return {name="Test item",status="missing"}
            end
            a.RecipeBook.SetActive({})
            stops=loot.ForRoute("Scholomance",{shared,unknown})
            eq(stops[unknown],nil);eq(#stops[shared].bosses,2)
            eq(#stops[shared].bosses[1].drops.missing,5)
            eq(#stops[shared].bosses[2].drops.missing,5)
            eq(stops[shared].missing,5)
            local empty={sourceName="Warosh / Urok Doomhowl"}
            eq(loot.ForRoute("Blackrock Spire",{empty})[empty].bosses[1].info.name,"Urok Doomhowl")
        end)
    end)

    test("Plan portraits and loot refresh from profession data without adding objectives or showing unknown drops as missing",function()
        for _,language in ipairs({"plPL","enUS"}) do
            session(language,function(login)
                local portrait,api=SetPortraitTextureFromCreatureDisplayID,C_TransmogCollection
                SetPortraitTextureFromCreatureDisplayID=function(texture,id)texture:SetTexture(id)end
                C_TransmogCollection=nil
                local a=login()
                local ui,book,L=a.UI,a.RecipeBook,a.Locale.Text
                local skills={[171]=true}
                book.PlayerSkills=function()return skills end
                book.SetActive(skills)
                a.settings.tradeRecipes[17637]=nil
                a.settings.recipeScans[171]=nil
                local summary={zoneID=2057,zoneName="Scholomance",rows={}}
                local pending=a.DungeonGuide.Run(summary).pending
                ui.OpenDungeonRun(summary)
                local page,ras=ui.questCard
                for _,row in ipairs(page.sidebar.rows) do
                    if row.caption.text=="Ras Frostwhisper" then ras=row end
                end
                eq(ras.badge.art.portraitDisplay,7919)
                eq(ras.hint.text,L("guide.plan_check"))
                ras.action()
                assert(page.copyText:find(L("guide.plan_unchecked"),1,true))
                local saved=page.refreshLoot
                ui.RefreshCollection("sets");ui.RefreshCollection("recipes")
                eq(saved,page.refreshLoot)
                eq(ras.caption.text,"Ras Frostwhisper")
                a.settings.tradeRecipes[17637]=false
                ui.RefreshCollection("recipes")
                eq(ras.hint.text,L("guide.plan_missing",1))
                eq(page.actions[1].rewardItem,13521)
                eq(page.actions[1].text,L("guide.plan_drops",1))
                page.actions[1].action()
                eq(page.TitleText.text,"Ras Frostwhisper");eq(page.actions[1].rewardItem,13521)
                page.previous()
                eq(page.dungeonRun.stage,"Ras Frostwhisper")
                a.settings.tradeRecipes[17637]=true
                ui.RefreshCollection("recipes")
                assert(not ras.hint:IsShown() or ras.hint.text==L("guide.plan_check"))
                assert(not page.actions[1].rewardItem)
                eq(a.DungeonGuide.Run(summary).pending,pending)
                SetPortraitTextureFromCreatureDisplayID=nil
                ui.RefreshDungeonRun(summary)
                assert(not ras.badge:IsShown() and ras.icon:IsShown())
                page:Hide()
                SetPortraitTextureFromCreatureDisplayID,C_TransmogCollection=portrait,api
            end)
        end
    end)

    test("Inside keeps the wing, stop and both scroll offsets across boss, quest, list, phase and exit returns in both hosts",function()
        session("plPL",function(login)
            local quests,old=activeIDs,data[7044]
            data[7044]={name="Legends of Maraudon",zoneOrSort=2100,requiredRaces=0}
            activeIDs={[7044]=true}
            local a=login()
            local ui=a.UI
            local summary={zoneID=2100,zoneName="Maraudon",rows={}}
            for _,chronicle in ipairs({false,true}) do
                if chronicle then ui.OpenChronicle() end
                local host=chronicle and ui.chronicle or nil
                local function back()
                    if host then host.pageBack.scripts.OnClick(host.pageBack) else ui.questCard.previous() end
                end
                ui.OpenDungeonPlan(summary,nil,{phase="run",wing="Purple",host=host})
                local page=host and host.page or ui.questCard
                local side=page.sidebar
                local function check()
                    eq(page.dungeonRun.phase,"run");eq(page.dungeonRun.wing,"Purple")
                    eq(page.dungeonRun.stage,"Lord Vyletongue")
                    eq(page.scroll:GetVerticalScroll(),56);eq(side.scroll:GetVerticalScroll(),78)
                    if host then assert(host.page:IsVisible() and not ui.questCard:IsShown()) end
                end
                page.scroll.GetVerticalScrollRange=function()return 500 end
                side.scroll.GetVerticalScrollRange=function()return 300 end
                side.scroll:SetVerticalScroll(78)
                for _,row in ipairs(side.rows) do
                    if row:IsShown() and row.caption.text=="Lord Vyletongue" then row.action();break end
                end
                page.scroll:SetVerticalScroll(56)
                check()
                eq(page.actions[1].text,"Legends of Maraudon")
                page.actions[1].action()
                eq(page.quest.id,7044)
                page.scroll:SetVerticalScroll(4);side.scroll:SetVerticalScroll(1)
                back();check()
                page.actions[2].action()
                eq(page.TitleText.text,"Lord Vyletongue")
                page.scroll:SetVerticalScroll(9)
                back();check()
                page.navigation[4].action()
                back();check()
                side.action.action();eq(page.dungeonRun.phase,"exit")
                ui.RefreshDungeonRun(summary)
                side.action.action();check()
                page.navigation[1].action();eq(page.dungeonRun.phase,"prepare")
                page.navigation[2].action();check()
                local function wing(name)
                    for _,row in ipairs(side.rows) do
                        if row:IsShown() and row.caption.text==a.DungeonGuide.WingName(name) then
                            return row.action()
                        end
                    end
                    error("Missing wing "..name)
                end
                wing("Orange")
                eq(page.dungeonRun.wing,"Orange");eq(page.dungeonRun.stage,nil)
                eq(page.scroll:GetVerticalScroll(),0);eq(side.scroll:GetVerticalScroll(),0)
                wing("Purple");check()
                page.scroll.GetVerticalScrollRange=function()return 16 end
                ui.RefreshDungeonRun(summary)
                eq(page.scroll:GetVerticalScroll(),16)
                page:Hide()
            end
            activeIDs,data[7044]=quests,old
        end)
    end)

    test("All dungeon plans fit the sidebar in English and Polish and release pooled portraits on return to preparation",function()
        for _,language in ipairs({"plPL","enUS"}) do
            session(language,function(login)
                local a=login()
                local portrait=SetPortraitTextureFromCreatureDisplayID
                SetPortraitTextureFromCreatureDisplayID=function(texture,id)texture:SetTexture(id)end
                local count,portraits=0,0
                for area,route in pairs(a.DungeonRunStages) do
                    if area==route.area then
                        count=count+1
                        local summary={zoneID=area,zoneName=route.name,rows={}}
                        a.UI.OpenDungeonRun(summary)
                        local page=a.UI.questCard
                        for _,phase in ipairs({"run","prepare"}) do
                            if phase=="prepare" then page.navigation[1].action() end
                            local bottom=0
                            for _,row in ipairs(page.sidebar.rows) do
                                if row:IsShown() then
                                    local b=bounds(row,page.sidebar.content)
                                    assert(b.y>=bottom);bottom=b.y+b.h
                                    local cap=bounds(row.caption,row)
                                    assert(cap.y>=0 and cap.y+cap.h<=row.height and cap.w>0)
                                    if row.badge and row.badge:IsShown() then
                                        eq(phase,"run")
                                        portraits=portraits+1
                                        local badge,icon=bounds(row.badge,row),bounds(row.icon,row)
                                        assert(badge.x+badge.w<cap.x and cap.x+cap.w<icon.x)
                                    end
                                    if row.hint and row.hint:IsShown() then
                                        local hint=bounds(row.hint,row)
                                        assert(hint.y>=cap.y+cap.h and hint.y+hint.h<=row.height)
                                    end
                                    if row.marker.text~="" then assert(cap.x+cap.w<=bounds(row.marker,row).x) end
                                end
                            end
                            assert(bottom<=page.sidebar.content.height)
                        end
                    end
                end
                eq(count,28);assert(portraits>=100)
                a.UI.questCard:Hide()
                SetPortraitTextureFromCreatureDisplayID=portrait
            end)
        end
    end)

    test("Release notes appear once per account and open weapon looks",function()
        for _,language in ipairs({"plPL","enUS"}) do
            session(language,function(login,state,prefs)
                prefs.lastNews="0.46.0"
                local a,send=login()
                local f=a.UI.news
                assert(f and f:IsShown())
                eq(prefs.lastNews,"0.47.0")
                assert(f.TitleText.text:find("0.47.0",1,true))
                f.dismiss.scripts.OnClick()
                send("PLAYER_ENTERING_WORLD");drain();assert(not f:IsShown())
                state.guid="Player-11-002"
                local alt=login()
                assert(not alt.UI.news)
                SlashCmdList.FOREVERCOMPLETIONIST("news")
                local manual=alt.UI.news
                assert(manual:IsShown())
                alt.UI.QuestDetails(alt.Adapter.CardQuest(1))
                manual.open.scripts.OnClick()
                assert(not manual:IsShown())
                assert(not alt.UI.questCard:IsShown())
                local album=alt.UI.chronicle.album
                eq(album.category,"sets")
                local list=album.gear.list
                local picker=album.gear.weaponPicker
                assert(picker:IsVisible() and #picker.tiles==18)
                picker.tiles[1].scripts.OnClick()
                eq(list.title:GetText(),alt.Locale.Text("weapons.type.TwoHAxe"))
                eq(list.pickWeapon:GetText(),alt.Locale.Text("panel.back"))
                assert(list:IsVisible() and list.rows[1].entry.weapon)
            end)
        end
    end)

    test("News leaves first login alone and waits for combat to end before marking an upgrade as read",function()
        session("enUS",function(login,state,prefs)
            local a,send=login()
            a.UI.news:Hide()
            prefs.lastNews=nil
            a.WhatsNew.Start(prefs,false)
            a.WhatsNew.Schedule();drain()
            assert(not a.UI.news:IsShown())
            prefs.lastNews="0.34.1"
            a.WhatsNew.Start(prefs,true)
            a.WhatsNew.Schedule();inCombat=true;drain()
            eq(prefs.lastNews,"0.34.1");assert(not a.UI.news:IsShown())
            inCombat=false;send("PLAYER_REGEN_ENABLED");drain()
            assert(a.UI.news:IsShown());eq(prefs.lastNews,"0.47.0")
        end)
    end)

    test("Gear set details work in the Chronicle and link to upgrades, tokens and faction vendors without a 3D model",function()
        session("plPL",function(login,state,prefs)
            local api=C_TransmogCollection
            C_TransmogCollection={PlayerHasTransmog=function()return false end}
            local a=login()
            local ui=a.UI
            ui.OpenChronicle();drain()
            local host=ui.chronicle
            eq(host.collections.sets.total,16)
            eq(#host.collections.sets.entries,16)
            local create=CreateFrame
            CreateFrame=function(kind,...)
                if kind=="DressUpModel" then error("model unavailable") end
                return create(kind,...)
            end
            local function open(query,scope)
                local row=a.GearSets.List(false,true,query,false,scope)[1]
                ui.OpenCollectionEntry(ui.collections.sets,row,function()a.Chronicle.ShowDashboard(host)end,host)
                assert(host.page.gearPane.fallback:IsShown())
                host.page.actions[1].action()
                return host.page
            end
            local page=open("Five Thunders",2)
            eq(page.actions[2].rewardItem,16667)
            assert(page.copyText:find("Saving the Best for Last",1,true))
            page=open("#279033",3)
            eq(page.actions[2].rewardItem,279033)
            assert(page.copyText:find("Onyxia",1,true))
            page=open("Warlord's",4)
            assert(page.copyText:find("Lady Palanseer",1,true))
            assert(page.copyText:find("Emboldened Seal",1,true))
            CreateFrame=create
            C_TransmogCollection=api
        end)
    end)

    test("News waits for an open card and does not interrupt the next character",function()
        session("enUS",function(login,state,prefs)
            local a=login()
            a.UI.news:Hide()
            prefs.lastNews=nil
            a.WhatsNew.Start(prefs,true)
            a.UI.Cards.Show("Test","",{})
            a.WhatsNew.Schedule();drain()
            assert(not a.UI.news:IsShown() and prefs.lastNews==nil)
            a.UI.questCard:Hide();drain()
            assert(a.UI.news:IsShown())
            eq(prefs.lastNews,"0.47.0")
            assert(not login().UI.news)
        end)
    end)

    test("All 18 weapon families have unique sources, matching journal links and no guesses without the wardrobe",function()
        session("enUS",function(login)
            local a=login()
            local api=C_TransmogCollection
            C_TransmogCollection=nil
            local looks=a.WeaponLooks
            eq(#looks.families,18)
            local seen,total,bosses={},0,0
            for index,category in ipairs(looks.families) do
                local rows,count=looks.List(false,"",index)
                eq(#rows,#category.items);eq(count.items,#rows);eq(count.unknown,#rows)
                eq(count.verified,0);eq(#looks.List(true,"",index),0)
                for _,row in ipairs(rows) do
                    local part=row.sources[1]
                    eq(#row.sources,1);eq(part.status,"unknown");eq(row.item,part.item)
                    assert(not seen[part.item] and part.route~="" and not part.route:find("weapons.",1,true))
                    seen[part.item]=true;total=total+1
                    if part.boss then
                        assert(a.BossJournal.FindDrop(part.zone,part.boss),part.zone.." / "..part.boss)
                        bosses=bosses+1
                    end
                end
            end
            eq(total,2472);assert(bosses>150);assert(seen[250612]);assert(#looks.List(false,"Blacksmithing")>=5)
            eq(looks.List(false,"Winterspring")[1].item,284257)
            assert(#looks.List(false,"BLACKROCK DEPTHS")>=2)
            eq(#looks.List(false,"["),0);eq(#looks.List(false,"  7717 "),1)
            eq(#a.GearSets.scopes,4)
            C_TransmogCollection=api
        end)
    end)

    test("A shared weapon visual counts once even with two sources, including when searching the second one",function()
        session("enUS",function(login)
            local a=login()
            local api=C_TransmogCollection
            local appearances={[6687]=100,[7717]=100,[17730]=101}
            local state={[6687]=false,[7717]=true,[17730]=false}
            C_TransmogCollection={
                GetItemInfo=function(id) return appearances[id],id+1000 end,
                GetAppearanceInfoBySource=function(id)
                    return {appearanceIsCollected=state[id-1000],sourceIsCollected=false}
                end,
                PlayerHasTransmog=function() return false end,
            }
            local looks=a.WeaponLooks
            local rows,count=looks.List()
            eq(#rows,131);eq(count.verified,2);eq(count.owned,1);eq(count.unknown,129)
            eq(#rows[1].sources,2);eq(rows[1].status,"owned")
            local matches=looks.List(false,"herod")
            eq(#matches,1);eq(matches[1].item,7717);eq(matches[1].visualID,100)
            eq(matches[1].sources[2].sourceID,8717)
            eq(#looks.List(true),1);eq(looks.List(true)[1].item,17730)
            state[7717]=false
            eq(#looks.List(true),2)
            state[7717]=nil;C_TransmogCollection.PlayerHasTransmog=nil
            eq(looks.Find(6687).status,"unknown");eq(#looks.List(true),1)
            appearances[7717]=102
            eq(#looks.List(),132)
            C_TransmogCollection=api
        end)
    end)

    test("Reef Axe and Waveslicer can share a wardrobe entry, but identical icons alone never merge items",function()
        session("enUS",function(login)
            local a=login()
            local api,items=C_TransmogCollection,C_Item
            C_Item={GetItemIconByID=function() return 555 end}
            local same=false
            C_TransmogCollection={
                GetItemInfo=function(id)
                    if id==6905 then return 42,101 end
                    if id==18324 then return same and 42 or 43,102 end
                end,
                GetAppearanceInfoBySource=function(id) return {appearanceIsCollected=true} end,
            }
            local looks=a.WeaponLooks
            eq(#looks.List(),132)
            same=true
            local one=looks.List(false,"Gelihast")[1]
            local two=looks.List(false,"Hydrospawn")[1]
            eq(one.item,6905);eq(two.item,18324)
            eq(one.visualID,two.visualID);eq(#two.sources,2)
            eq(two.sources[1].sourceID,101);eq(two.sources[2].sourceID,102)
            C_TransmogCollection,C_Item=api,items
        end)
    end)

    test("Weapon IDs with absent, invalid or failed wardrobe results stay separate and never count as missing",function()
        session("plPL",function(login)
            local a=login()
            local api=C_TransmogCollection
            C_TransmogCollection={
                GetItemInfo=function(id)
                    if id==6687 then error("no visual yet") end
                    if id==7717 then return "100",5 end
                    if id==17730 then return 101,10 end
                    if id==11816 then return 102,11 end
                    if id==11931 then return 103,12 end
                    return 0,5
                end,
                GetAppearanceInfoBySource=function(id)
                    if id==10 then error("not ready") end
                    if id==12 then return {appearanceIsCollected=true,sourceIsCollected=false} end
                    return {sourceIsCollected=true}
                end,
                PlayerHasTransmogByItemInfo=function(id) return id==11816 end,
            }
            local rows,count=a.WeaponLooks.List()
            eq(#rows,132);eq(count.unknown,130);eq(count.owned,2)
            eq(#a.WeaponLooks.List(true),0)
            eq(a.WeaponLooks.Find(17730).visualID,101)
            assert(#a.WeaponLooks.List(false,"kowalstwo")>=5)
            C_TransmogCollection=api
        end)
    end)

    test("A wardrobe-only source can arrive late and never duplicates a shipped look or leaks across families",function()
        session("enUS",function(login)
            local a=login()
            local api,enums=C_TransmogCollection,Enum
            local ready=false
            Enum={TransmogCollectionType={TwoHAxe=15,OneHAxe=14}}
            C_TransmogCollection={
                GetCategoryAppearances=function(cat)
                    if cat==15 then return {{visualID=812},{visualID=813,isHideVisual=true},{visualID=814}} end
                end,
                GetAllAppearanceSources=function(id)
                    if id==812 then return {101,102,103,103} end
                    if id==814 then error("not available") end
                end,
                GetSourceItemID=function(source)
                    if source==101 then return 7717 end
                    if source==102 then return 700001 end
                    if source==103 and ready then return 700002 end
                end,
                GetCategoryForItem=function(source) return source==102 and 14 or 15 end,
                GetItemInfo=function(id)
                    if id==7717 then return 812,101 end
                    if id==700002 then return 812,103 end
                    if id==700003 then return 814,104 end
                end,
                GetAppearanceInfoBySource=function() return {appearanceIsCollected=true} end,
            }
            local looks=a.WeaponLooks
            local rows,count=looks.List()
            eq(count.items,132);eq(count.owned,1)
            ready=true
            C_TransmogCollection.GetAppearanceSources=function(visual,kind)
                if visual==814 and kind==15 then return {{sourceID=104,itemID=700003,categoryID=15}} end
                if visual==813 then return {{sourceID=105,itemID=700004}} end
            end
            rows,count=looks.List()
            eq(count.items,134);eq(#rows,133);eq(count.owned,2)
            eq(#looks.List(false,"700002"),1);eq(#looks.Find(7717).sources,2)
            eq(looks.Find(700001),nil);eq(looks.Find(700004),nil)
            eq(#looks.List(false,"700002",2),0)
            eq(select(2,looks.List()).items,134)
            C_TransmogCollection,Enum=api,enums
        end)
    end)

    test("Wardrobe tiles share list totals, deduplicate visual IDs and refresh after learning or losing a source",function()
        session("plPL",function(login)
            local a,send=login()
            local api=C_TransmogCollection
            local known=false
            local visuals={[6687]=801,[7717]=801,[17730]=802}
            local other=a.WeaponLooks.families[2].items[1][1]
            visuals[other]=803
            C_TransmogCollection={
                GetItemInfo=function(id) if visuals[id] then return visuals[id],id+30 end end,
                GetAppearanceInfoBySource=function(id)
                    return {appearanceIsCollected=id==7717+30 or (id==17730+30 and known)}
                end,
            }
            SlashCmdList.FOREVERCOMPLETIONIST("bron");drain()
            local browser=a.UI.chronicle.album.gear
            local picker,list=browser.weaponPicker,browser.list
            eq(picker.tiles[1].count.text,"1 / 2")
            eq(picker.tiles[2].count.text,"0 / 1")
            eq(picker.tiles[3].count.text,"—")
            picker.tiles[1].scripts.OnClick()
            list.missing.captionButton.scripts.OnClick()
            list.search:SetText("17730");list.search.scripts.OnTextChanged(list.search,true)
            eq(list.count.text,"1 / 2")
            list.pickWeapon.scripts.OnClick()
            eq(picker.tiles[1].count.text,list.count.text)
            known=true
            send("TRANSMOG_COLLECTION_SOURCE_ADDED",17760);drain()
            eq(picker.tiles[1].count.text,"2 / 2")
            known=false
            send("TRANSMOG_COLLECTION_SOURCE_REMOVED",17760);drain()
            eq(picker.tiles[1].count.text,"1 / 2")
            C_TransmogCollection=nil
            send("TRANSMOG_COLLECTION_UPDATED");drain()
            for _,tile in ipairs(picker.tiles) do eq(tile.count.text,"—") end
            C_TransmogCollection=api
        end)
    end)

    test("Weapon summaries read one family at a time, stop while hidden and reuse results on return",function()
        session("enUS",function(login)
            local a=login()
            local api=C_TransmogCollection
            local browser,looks
            local calls,active,requests=0,false,0
            C_TransmogCollection={
                GetItemInfo=function(id)
                    if active then calls=calls+1 end
                    return id,id
                end,
                GetAppearanceInfoBySource=function() return {appearanceIsCollected=true} end,
            }
            SlashCmdList.FOREVERCOMPLETIONIST("weapons")
            browser,looks=a.UI.chronicle.album.gear,a.WeaponLooks
            local picker=browser.weaponPicker
            local request=a.GearSets.Request
            a.GearSets.Request=function() requests=requests+1 end
            active=true
            eq(picker.tiles[1].count.text,"…")
            flush()
            eq(calls,#looks.families[1].items)
            eq(picker.tiles[1].count.text,"132 / 132")
            eq(picker.tiles[2].count.text,"…")
            picker:Hide();drain()
            eq(calls,132)
            browser.showWeapons();drain()
            eq(calls,2472);eq(requests,0)
            for i,tile in ipairs(picker.tiles) do
                local n=#looks.families[i].items
                eq(tile.count.text,n.." / "..n)
                assert(tile.count:GetUnboundedStringWidth()<=tile.count.width)
            end
            browser.refresh();drain();eq(calls,2472)
            active=false
            a.GearSets.Request=request
            C_TransmogCollection=api
        end)
    end)

    test("All has one weapon overview with unique progress, a route back, and independent set totals",function()
        for _,language in ipairs({"plPL","enUS"}) do
            session(language,function(login)
                local a,send=login()
                local api=C_TransmogCollection
                local looks=a.WeaponLooks
                local other=looks.families[2].items[1][1]
                local views={[6687]=801,[7717]=801,[17730]=802,[other]=801}
                local learned=false
                C_TransmogCollection={
                    GetItemInfo=function(id) if views[id] then return views[id],id+30 end end,
                    GetAppearanceInfoBySource=function(id)
                        return {appearanceIsCollected=id==7717+30 or (id==17730+30 and learned)}
                    end,
                }
                a.UI.OpenChronicle();a.UI.chronicle.album.selectCategory("sets")
                local browser=a.UI.chronicle.album.gear
                local list,picker=browser.list,browser.weaponPicker
                local first=list.rows[1]
                assert(first.entry.weaponIndex and list.rows[2].entry.gearSet)
                eq(first.progress.text,"…");drain()
                eq(first.progress.text,"1 / 2");eq(first.bar.value,.5)
                eq(list.count.text,a.Locale.Text("sets.tab").."  ·  —")
                assert(list.tip:GetUnboundedStringWidth()<=list.tip.width)
                assert(list.count:GetUnboundedStringWidth()<=list.count.width)
                assert(first.group:GetUnboundedStringWidth()<=first.group.width)
                first.scripts.OnClick(first)
                assert(picker:IsVisible());eq(picker.tiles[1].count.text,"1 / 2")
                picker.back.scripts.OnClick()
                eq(list.scope,1);eq(list.page,1);assert(list:IsVisible())
                for i=2,4 do
                    list.tabs[i].scripts.OnClick()
                    for _,row in ipairs(list.rows) do assert(not row.entry or row.entry.gearSet) end
                end
                list.tabs[1].scripts.OnClick()
                list.missing.captionButton.scripts.OnClick()
                assert(first.entry.weaponIndex)
                learned=true
                send("TRANSMOG_COLLECTION_UPDATED");drain()
                assert(not first.entry or not first.entry.weaponIndex)
                list.missing.captionButton.scripts.OnClick()
                eq(first.progress.text,"2 / 2")
                C_TransmogCollection=nil
                send("TRANSMOG_COLLECTION_UPDATED");drain()
                eq(first.progress.text,"—");assert(not first.bar:IsShown())
                C_TransmogCollection=api
            end)
        end
    end)

    test("All searches across weapon types, ignores superseded searches and reopens the same results",function()
        session("enUS",function(login)
            local a=login()
            local api,try,clear,sheath=C_TransmogCollection,methods.TryOn,methods.Undress,methods.SetSheathed
            function methods:TryOn(link) self.tried=link end
            function methods:Undress() end
            function methods:SetSheathed() end
            C_TransmogCollection={
                GetItemInfo=function(id) if id==7717 then return 703,101 end end,
                GetAppearanceInfoBySource=function() return {appearanceIsCollected=false} end,
            }
            a.UI.OpenChronicle();a.UI.chronicle.album.selectCategory("sets")
            local browser=a.UI.chronicle.album.gear
            local list=browser.list
            local function typeQuery(value)
                list.search:SetText(value)
                list.search.scripts.OnTextChanged(list.search,true)
            end
            typeQuery("Corpsemaker");flush()
            typeQuery("Ravager");drain()
            local row=list.rows[1]
            assert(row.entry.weapon and row.entry.item==7717 and not row.bar:IsShown())
            eq(row.entry.name,"Ravager");eq(list.scope,1)
            row.scripts.OnClick(row)
            eq(browser.page.gearPane.slots[1].item,7717)
            eq(browser.page.gearPane.model.tried,"item:7717")
            eq(browser.page.back:GetText(),"‹  Back to results")
            browser.page.back.scripts.OnClick()
            assert(list:IsVisible());eq(list.search:GetText(),"Ravager");eq(row.entry.item,7717)
            typeQuery("#7717");eq(row.entry.item,7717)
            typeQuery("Herod");drain()
            local found=false
            for _,r in ipairs(list.rows) do if r.entry and r.entry.item==7717 then found=true end end
            assert(found)
            typeQuery(tostring(a.WeaponLooks.families[18].items[1][1]))
            assert(row.entry.weapon);eq(row.entry.item,a.WeaponLooks.families[18].items[1][1])
            typeQuery("2H axes");drain()
            assert(list.next.enabled)
            list.next.scripts.OnClick()
            local anchor=row.entry.item
            row.scripts.OnClick(row)
            browser.page.back.scripts.OnClick()
            eq(list.page,2);eq(row.entry.item,anchor);eq(list.search:GetText(),"2H axes")
            typeQuery("Kang the Decapitator");drain()
            eq(row.entry.item,2291)
            list.missing.captionButton.scripts.OnClick();drain()
            assert(list.empty:IsShown())
            typeQuery("Ravager");drain();eq(row.entry.item,7717)
            typeQuery("The Elements")
            list.tabs[2].scripts.OnClick();drain()
            eq(list.scope,2)
            for _,r in ipairs(list.rows) do assert(not r.entry or r.entry.gearSet) end
            C_TransmogCollection,methods.TryOn,methods.Undress,methods.SetSheathed=api,try,clear,sheath
        end)
    end)

    test("Weapon Back climbs from one-handed axes to types and then All without cycling or losing filters",function()
        for _,language in ipairs({"plPL","enUS"}) do
            session(language,function(login)
                local a=login()
                local api=C_TransmogCollection
                C_TransmogCollection={
                    GetItemInfo=function(id) return id,id end,
                    GetAppearanceInfoBySource=function() return {appearanceIsCollected=false} end,
                }
                a.UI.OpenChronicle();a.UI.chronicle.album.selectCategory("sets");drain()
                local browser=a.UI.chronicle.album.gear
                local list,picker=browser.list,browser.weaponPicker
                list.classes.captionButton.scripts.OnClick()
                list.missing.captionButton.scripts.OnClick()
                local first=list.rows[1]
                assert(first.entry.weaponIndex)
                first.scripts.OnClick(first)
                picker.tiles[2].scripts.OnClick()
                eq(list.title.text,a.Locale.Text("weapons.type.OneHAxe"))
                eq(list.pickWeapon:GetText(),a.Locale.Text("panel.back"))
                list.search:SetText("axe");list.search.scripts.OnTextChanged(list.search,true)
                list.pickWeapon.scripts.OnClick()
                assert(picker:IsVisible() and not list:IsShown())
                picker.back.scripts.OnClick()
                assert(list:IsVisible() and not picker:IsShown() and list.tabs[1].selected:IsShown())
                eq(list.scope,1);eq(list.search:GetText(),"")
                assert(list.classes:GetChecked() and list.missing:GetChecked() and first.entry.weaponIndex)
                list.missing.captionButton.scripts.OnClick()
                list.search:SetText(a.WeaponLooks.Title(1));list.search.scripts.OnTextChanged(list.search,true)
                drain()
                list.next.scripts.OnClick();eq(list.page,2)
                local anchor=first.entry.item
                list.tabs[5].scripts.OnClick()
                for _,family in ipairs({2,5}) do
                    picker.tiles[family].scripts.OnClick()
                    list.pickWeapon.scripts.OnClick()
                end
                picker.back.scripts.OnClick()
                eq(list.scope,1);eq(list.page,2);eq(first.entry.item,anchor)
                eq(list.search:GetText(),a.WeaponLooks.Title(1))
                list.search:SetText("");list.search.scripts.OnTextChanged(list.search,true)
                list.tabs[2].scripts.OnClick()
                list.tabs[5].scripts.OnClick()
                picker.tiles[3].scripts.OnClick()
                list.pickWeapon.scripts.OnClick();picker.back.scripts.OnClick()
                eq(list.scope,2);assert(list.tabs[2].selected:IsShown())
                C_TransmogCollection=api
            end)
        end
    end)

    test("All weapon families fit, switch and return inside the Chronicle in Polish and English",function()
        for _,lang in ipairs({"plPL","enUS"}) do
            session(lang,function(login)
                local a=login()
                SlashCmdList.FOREVERCOMPLETIONIST("weapons")
                local browser=a.UI.chronicle.album.gear
                local picker,list=browser.weaponPicker,browser.list
                eq(#picker.tiles,18)
                for i,tile in ipairs(picker.tiles) do
                    assert(picker:IsVisible() and not list:IsVisible())
                    local b=bounds(tile,browser)
                    assert(b.x>=0 and b.y>=0 and b.x+b.w<=browser.width and b.y+b.h<=browser.height)
                    assert(tile.name:GetUnboundedStringWidth()<=tile.name.width)
                    eq(tile.name.text,a.WeaponLooks.Title(i))
                    local title,count,arrow=bounds(tile.name,tile),bounds(tile.count,tile),bounds(tile.arrow,tile)
                    assert(title.x+title.w+6<=count.x and count.x+count.w+6<=arrow.x)
                    tile.scripts.OnClick()
                    eq(list.family,i);eq(list.rows[1].entry.family,i)
                    eq(list.title:GetText(),tile.name.text)
                    assert(list.title:IsVisible() and list.title:GetUnboundedStringWidth()<=list.title.width)
                    eq(list.pickWeapon:GetText(),a.Locale.Text("panel.back"))
                    assert(list.pickWeapon:IsVisible() and list.pickWeapon.caption:GetUnboundedStringWidth()<list.pickWeapon.width)
                    local heading,back,previous=bounds(list.title,browser),bounds(list.pickWeapon,browser),bounds(picker.back,browser)
                    eq(back.x+back.w,previous.x+previous.w);eq(back.y,previous.y)
                    local edge=heading.x+heading.w
                    for _,tab in ipairs(list.tabs) do
                        local b=bounds(tab,browser)
                        assert(edge<=b.x and tab.caption:GetUnboundedStringWidth()<b.w)
                        edge=b.x+b.w
                    end
                    assert(edge+10<=back.x)
                    assert(list.weaponInfo:IsVisible() and list:IsVisible() and not picker:IsShown())
                    list.weaponInfo.scripts.OnEnter(list.weaponInfo)
                    eq(ForeverCompletionistTooltipTextLeft2.text,a.Locale.Text("weapons.selection"))
                    list.weaponInfo.scripts.OnLeave(list.weaponInfo)
                    list.pickWeapon.scripts.OnClick()
                end
                picker.back.scripts.OnClick()
                eq(list.scope,1);assert(list:IsVisible() and not picker:IsShown())
                assert(not list.weaponInfo:IsVisible() and not list.pickWeapon:IsShown())
                eq(list.title.text,a.Locale.Text("sets.tab"))
                local last=bounds(list.tabs[#list.tabs],browser)
                eq(last.x+last.w,browser.width-16)
            end)
        end
    end)

    test("Two-handed axes keep the category menu, rotate on the player and link to a boss and back in both languages",function()
        for _,lang in ipairs({"plPL","enUS"}) do
            session(lang,function(login)
                local api,try,clear,sheath=C_TransmogCollection,methods.TryOn,methods.Undress,methods.SetSheathed
                local equipped,clears,sheathed=nil,0,nil
                function methods:TryOn(link) equipped=link end
                function methods:Undress() clears=clears+1 end
                function methods:SetSheathed(flag) sheathed=flag end
                local a,send=login()
                local shared=false
                C_TransmogCollection={
                    GetItemInfo=function(id)
                        if id==6687 or (id==7717 and shared) then return 111,id+1 end
                        if id==7717 then return 222,id+1 end
                    end,
                    GetAppearanceInfoBySource=function(source)
                        return {appearanceIsCollected=source==6688}
                    end,
                }
                SlashCmdList.FOREVERCOMPLETIONIST(lang=="plPL" and "bron" or "weapons")
                local album=a.UI.chronicle.album
                local browser=album.gear
                browser.weaponPicker.tiles[1].scripts.OnClick()
                local list=browser.list
                eq(album.category,"sets");eq(list.scope,5)
                assert(list:IsVisible() and not list.classes:IsVisible() and not list.classes.captionButton:IsVisible())
                for _,tab in ipairs(list.tabs) do assert(tab.caption:GetUnboundedStringWidth()<tab.width) end
                assert(list.tip:GetUnboundedStringWidth()<=list.tip.width)
                list.next.scripts.OnClick();eq(list.page,2)
                list.missing.captionButton.scripts.OnClick()
                eq(list.page,1);eq(list.rows[1].entry.item,7717)
                assert(not list.rows[1].bar:IsShown() and not list.rows[2]:IsShown())
                list.search:SetText("Herod");list.search.scripts.OnTextChanged(list.search,true)
                list.rows[1].scripts.OnClick(list.rows[1])
                local page=browser.page
                eq(equipped,"item:7717");eq(clears,0);eq(sheathed,false)
                assert(page:IsVisible() and album.tabs.sets:IsVisible())
                assert(page.copyText:find("#222",1,true) and page.copyText:find("#7718",1,true))
                local pane=page.gearPane
                eq(pane.slots[1].item,7717);assert(not pane.slots[2]:IsShown())
                eq(page.back:GetText(),lang=="plPL" and "‹  Wróć do broni" or "‹  Back to weapons")
                local model=pane.model
                assert(model.width>model.height*1.35 and model.width<=pane.width-180)
                assert(model.mouseWheelEnabled);eq(model.distanceScale,1.8)
                model.scripts.OnMouseWheel(model,-100);eq(model.distanceScale,3)
                model.scripts.OnMouseWheel(model,100);eq(model.distanceScale,1)
                model.angle=1
                model.scripts.OnMouseUp(model,"RightButton");eq(model.angle,0);eq(model.distanceScale,1.8)
                pane.model.angle=1.2
                shared=true
                send("TRANSMOG_COLLECTION_UPDATED");drain()
                eq(pane.model.angle,1.2);eq(pane.slots[1].item,7717)
                assert(page.copyText:find("#111",1,true) and page.copyText:find("Ramtusk",1,true))
                eq(page.actions[2].rewardItem,7717)
                page.actions[2].action()
                assert(page.refreshBossJournal and page.TitleText.text:find("Herod",1,true) and album.tabs.sets:IsVisible())
                page.back.scripts.OnClick()
                assert(page.gearPane:IsVisible());eq(page.gearPane.slots[1].item,7717)
                page.back.scripts.OnClick()
                assert(list:IsVisible() and list.empty:IsShown());eq(list.search:GetText(),"Herod")
                list.tabs[1].scripts.OnClick()
                assert(list.classes.captionButton:IsVisible() and list.rows[1].entry.weaponIndex)
                assert(list.rows[2].entry.gearSet and list.rows[2].bar:IsShown())
                eq(list.search:GetText(),"");assert(not list.missing:GetChecked())
                list.tabs[5].scripts.OnClick()
                browser.weaponPicker.tiles[1].scripts.OnClick()
                eq(list.search:GetText(),"Herod");assert(list.missing:GetChecked())
                list.missing.captionButton.scripts.OnClick()
                eq(list.rows[1].entry.status,"owned")
                eq(list.rows[1].entry.item,7717)
                C_TransmogCollection,methods.TryOn,methods.Undress,methods.SetSheathed=api,try,clear,sheath
            end)
        end
    end)

    test("Weapons respect combat and a rejected preview never shows the original weapon as a new look",function()
        session("plPL",function(login)
            local a=login()
            local try,clear,sheath=methods.TryOn,methods.Undress,methods.SetSheathed
            function methods:SetSheathed() end
            local result=2
            function methods:TryOn() return result end
            function methods:Undress() end
            inCombat=true
            SlashCmdList.FOREVERCOMPLETIONIST("BROŃ")
            assert(not a.UI.ChronicleVisible())
            inCombat=false
            SlashCmdList.FOREVERCOMPLETIONIST("BROŃ")
            local browser=a.UI.chronicle.album.gear
            browser.weaponPicker.tiles[1].scripts.OnClick()
            local row=browser.list.rows[1]
            row.scripts.OnClick(row)
            local pane=browser.page.gearPane
            assert(pane.fallback:IsVisible() and not pane.model:IsShown())
            browser.page.back.scripts.OnClick()
            result=0
            row.scripts.OnClick(row)
            assert(pane.model:IsVisible() and not pane.fallback:IsShown())
            methods.TryOn,methods.Undress,methods.SetSheathed=try,clear,sheath
        end)
    end)

    test("Late weapon data refreshes the selected card without losing the item or requiring a model",function()
        session("enUS",function(login)
            local api,items,create=C_TransmogCollection,C_Item,CreateFrame
            local a,send=login()
            CreateFrame=function(kind,...)
                if kind=="DressUpModel" then error("model unavailable") end
                return create(kind,...)
            end
            local loaded,requests=false,0
            C_Item={
                IsItemDataCachedByID=function(id) return id~=7717 or loaded end,
                RequestLoadItemDataByID=function(id) if id==7717 then requests=requests+1 end end,
                GetItemNameByID=function(id) if id==7717 and loaded then return "Cached axe" end end,
            }
            C_TransmogCollection={GetItemInfo=function(id)
                if id==7717 and loaded then return 112,5000 end
            end,PlayerHasTransmogByItemInfo=function() return true end}
            SlashCmdList.FOREVERCOMPLETIONIST("broń")
            local browser=a.UI.chronicle.album.gear
            browser.weaponPicker.tiles[1].scripts.OnClick()
            browser.refresh();eq(requests,1)
            local row=browser.list.rows[2]
            row.scripts.OnClick(row)
            local page=browser.page
            eq(page.TitleText.text,"Ravager");assert(page.gearPane.fallback:IsShown())
            loaded=true;send("ITEM_DATA_LOAD_RESULT",7717,true);drain()
            eq(page.TitleText.text,"Cached axe");assert(page.copyText:find("#112",1,true))
            eq(a.WeaponLooks.List(false,"Ravager")[1].item,7717)
            eq(a.WeaponLooks.List(false,"#7717")[1].name,"Cached axe")
            eq(page.gearPane.slots[1].item,7717);eq(requests,1)
            C_TransmogCollection,C_Item,CreateFrame=api,items,create
        end)
    end)

    test("Gear hover never re-dresses the model or takes over the global tooltip, badges and arrows have dedicated space",function()
        session("enUS",function(login)
            local api,hyperlink=C_TransmogCollection,methods.SetHyperlink
            local oldTry,oldClear=methods.TryOn,methods.Undress
            local clears,tips,link=0,0
            local owned={[16671]=true,[16672]=true,[16673]=true}
            C_TransmogCollection={PlayerHasTransmog=function(id)return owned[id] or false end}
            function methods:Undress() clears=clears+1 end
            function methods:TryOn() end
            function methods:SetHyperlink(id)
                assert(self~=GameTooltip)
                tips=tips+1;link=id
            end
            local a,send=login()
            local ui=a.UI
            ui.ShowCompact("sets")
            local row=ui.collections.sets.rows[1]
            eq(row.entry.name,"The Elements")
            row.scripts.OnEnter(row);row.scripts.OnLeave(row)
            assert(not ui.tooltip or not ui.tooltip:IsShown())
            row.scripts.OnClick(row)
            local card=ui.questCard
            local pane=card.gearPane
            local model=pane.model
            eq(clears,1)
            for _,slot in ipairs(pane.slots) do
                local b,m=bounds(slot,pane),bounds(slot.mark,pane)
                assert(m.x>=4 and m.x+m.w<=pane.width-4)
                assert(m.x+m.w<b.x or m.x>b.x+b.w)
                assert(m.y>=b.y and m.y+m.h<=b.y+b.h)
                slot.scripts.OnEnter(slot);slot.scripts.OnLeave(slot)
            end
            local button=card.actions[1]
            local mark=bounds(button.arrow,button)
            assert(button.arrow:IsVisible() and not button.marker:IsShown())
            assert(mark.x+mark.w<=button.width-12 and mark.x>bounds(button.subline,button).x+button.subline.width)
            button.scripts.OnEnter(button);button.scripts.OnLeave(button)
            drain();eq(tips,0)
            local slot=pane.slots[3]
            slot.scripts.OnEnter(slot);drain()
            eq(tips,1);eq(link,"item:16666")
            slot.scripts.OnLeave(slot)
            button.scripts.OnEnter(button);drain()
            eq(tips,2);eq(link,"item:16667")
            button.scripts.OnLeave(button)
            model.angle=1.25
            card.headerFilter.change(true)
            owned[16666]=true
            for i=1,5 do send("TRANSMOG_COLLECTION_UPDATED") end
            drain()
            eq(clears,1);eq(model.angle,1.25)
            assert(card.copyText:find("4/8",1,true))
            local other=a.GearSets.List(false,false,"The Gladiator")[1]
            ui.OpenGearSet(other)
            eq(clears,2);eq(model.angle,0)
            C_TransmogCollection,methods.SetHyperlink=api,hyperlink
            methods.TryOn,methods.Undress=oldTry,oldClear
        end)
    end)

    test("Gear preview scales its full-body viewport with the shorter Chronicle pane",function()
        session("enUS",function(login)
            local oldTry,oldClear=methods.TryOn,methods.Undress
            function methods:Undress() end
            function methods:TryOn() end
            local ui=login().UI
            ui.ShowCompact("sets")
            local row=ui.collections.sets.rows[1]
            row.scripts.OnClick(row)
            local standalone=ui.questCard.gearPane
            ui.questCard:Hide()
            ui.OpenChronicle()
            ui.chronicle.album.selectCategory("sets")
            local browser=ui.chronicle.album.gear
            local first=browser.list.rows[2]
            assert(first.entry.gearSet)
            first.scripts.OnClick(first)
            local embedded=browser.page.gearPane
            assert(embedded.model.height<standalone.model.height)
            assert(embedded.model.width<standalone.model.width)
            for _,pane in ipairs({standalone,embedded}) do
                local b=bounds(pane.model,pane)
                assert(b.w<=b.h*1.1 and b.w>=b.h)
                eq(b.y*2+b.h,pane.height)
                eq(b.x*2+b.w,pane.width)
                eq(pane.model.portraitZoom,0)
            end
            methods.TryOn,methods.Undress=oldTry,oldClear
        end)
    end)

    test("Gear browser, model, item and boss stay in the Chronicle with working back links in both languages",function()
        for _,lang in ipairs({"plPL","enUS"}) do
            session(lang,function(login)
                local api=C_TransmogCollection
                C_TransmogCollection={PlayerHasTransmog=function(id)return id==16671 or id==16672 or id==16673 end}
                local create=CreateFrame
                CreateFrame=function(kind,...)
                    if kind=="DressUpModel" then error("model unavailable") end
                    return create(kind,...)
                end
                local a=login()
                local ui=a.UI
                local launch=ui.chronicleButton
                eq(launch:GetText(),lang=="plPL" and "Otwórz Kronikę" or "Open Chronicle")
                assert(launch.caption:GetUnboundedStringWidth() <= launch.caption.width)
                local r=bounds(launch,ui.frame)
                assert(r.x+r.w==bounds(ui.globalSearch,ui.frame).x+ui.globalSearch.width)
                launch.scripts.OnClick(launch)
                local host=ui.chronicle
                host.viewTabs.character.scripts.OnClick()
                host.collections.sets.scripts.OnClick()
                local album=host.album
                local browser=album.gear
                local list=browser.list
                eq(album.category,"sets")
                assert(list:IsVisible() and album.tabs.sets:IsVisible() and not album.list:IsVisible())
                assert(not ui.frame:IsShown() and not host.pageBack:IsShown())
                local last=bounds(list.rows[8],browser)
                assert(last.y+last.h<bounds(list.prev,browser).y)
                list.next.scripts.OnClick();eq(list.page,2)
                list.tabs[4].scripts.OnClick();eq(list.page,1);eq(list.scope,4)
                list.classes.captionButton.scripts.OnClick()
                assert(list.next.enabled)
                list.tabs[2].scripts.OnClick()
                list.missing.captionButton.scripts.OnClick()
                list.search:SetText("16666")
                list.search.scripts.OnTextChanged(list.search,true)
                local row=list.rows[1]
                eq(row.entry.name,"The Elements");eq(row.entry.percent,37)
                eq(row.bar.value,.37)
                row.scripts.OnClick(row)
                local page=browser.page
                assert(page:IsVisible() and page.gearPane:IsVisible() and not list:IsShown())
                assert(page.headerFilter.check:GetChecked() and album.tabs.sets:IsVisible())
                assert(bounds(page.headerFilter,page).x+page.headerFilter.width<bounds(page.back,page).x)
                page.gearPane.slots[3].scripts.OnClick(page.gearPane.slots[3])
                assert(page.copyText:find("General Drakkisath",1,true))
                page.actions[2].action()
                assert(page.refreshBossJournal and page:IsVisible() and album.tabs.sets:IsVisible())
                page.back.scripts.OnClick()
                eq(page.actions[1].rewardItem,16666)
                page.back.scripts.OnClick()
                assert(page.gearPane:IsVisible())
                page.back.scripts.OnClick()
                assert(list:IsVisible() and not page:IsVisible())
                eq(list.scope,2);eq(list.search:GetText(),"16666")
                assert(list.classes:GetChecked() and list.missing:GetChecked())
                album.tabs.bosses.scripts.OnClick()
                assert(not browser:IsVisible() and album.panel.page:IsVisible())
                album.tabs.sets.scripts.OnClick()
                assert(list:IsVisible() and not album.panel.page:IsVisible())
                CreateFrame,C_TransmogCollection=create,api
            end)
        end
    end)

    test("Chronicle gives six tabs distinct icons and marks each new feature once across characters", function()
        for _,lang in ipairs({"plPL","enUS"}) do
            session(lang,function(login,state,prefs)
                local a=login()
                local ui=a.UI
                assert(ui.chronicleButton.new:IsShown())
                ui.OpenChronicle()
                local f=ui.chronicle
                local stats=f.viewTabs.statistics
                assert(stats.badge:IsVisible() and not f.statistics and not prefs.seenStatistics)
                local first=bounds(f.viewTabs.album,f)
                local drag,brand,close=bounds(f.dragHandle,f),bounds(f.brand,f),bounds(f.CloseButton,f)
                assert(drag.y+drag.h<first.y and brand.y+brand.h<first.y and close.y+close.h<first.y)
                assert(brand.x+brand.w+8<=close.x and f.brand:GetUnboundedStringWidth()<=brand.w)
                assert(bounds(f.character,f).x+bounds(f.character,f).w<brand.x)
                local last,icons=0,{}
                for _,key in ipairs({"album","character","characters","statistics","achievements","stories"}) do
                    local t=f.viewTabs[key]
                    local b,c,h,icon=bounds(t,f),bounds(t.caption,f),bounds(t.hint,f),bounds(t.icon,f)
                    assert(last<b.x and b.w==first.w and b.y==first.y and b.h==first.h)
                    last=b.x+b.w
                    assert(icon.x+icon.w<c.x and c.x==h.x and c.y+c.h<h.y and h.y+h.h<b.y+b.h)
                    assert(c.x+c.w<=last and h.x+h.w<=last and t.hint.text==a.Locale.Text("chronicle.nav."..key))
                    if key~="stories" then assert(t.icon.texture:find("Chronicle.tga",1,true)) end
                    assert(t.caption:GetUnboundedStringWidth()<=c.w,t.caption.text)
                    assert(t.hint:GetUnboundedStringWidth()<=h.w,t.hint.text)
                    local uv=table.concat(t.icon.uv,",")
                    assert(not icons[uv]);icons[uv]=true
                    if key=="statistics" or key=="achievements" then
                        assert(c.y+c.h<bounds(t.badge,f).y and t.badge:IsVisible())
                        assert(h.x+t.hint:GetUnboundedStringWidth()<bounds(t.badge,f).x)
                    end
                    t.scripts.OnClick(t)
                    for other,tab in pairs(f.viewTabs) do
                        eq(tab.selected:IsShown(),other==key)
                        eq(tab.band:IsShown(),other==key)
                    end
                    local top=key=="stories" and f.stories.reader or key=="achievements" and f.achievements.score or key=="statistics" and f.statistics.cards.today or key=="characters" and f.roster.summary or f.progressHeader
                    assert(top:IsVisible() and first.y+first.h<bounds(top,f).y)
                end
                eq(last,f.width-first.x)
                assert(prefs.seenStatistics and prefs.seenAchievements and not stats.badge:IsShown() and not ui.chronicleButton.new:IsShown())
                f:Hide()
                state.guid="Player-2-00000099"
                local alt=login()
                alt.UI.OpenChronicle()
                assert(not alt.UI.chronicleButton.new:IsShown() and not alt.UI.chronicle.viewTabs.statistics.badge:IsShown())
                assert(not alt.UI.chronicle.statistics)
                alt.UI.chronicle:Hide()
            end)
        end
    end)

    test("Statistics switch periods, open quest cards and return to the same chart in both languages", function()
        for _,lang in ipairs({"plPL","enUS"}) do
            statsSession(lang,function(login,advance)
                local a,send=login()
                local command=lang=="plPL" and "statystyki" or "stats"
                inCombat=true;SlashCmdList.FOREVERCOMPLETIONIST(command)
                assert(not a.UI.ChronicleVisible())
                assert(a.UI.chronicleButton.new:IsShown())
                inCombat=false
                a.Statistics.TurnIn(1,101,0)
                advance(8)
                send("QUEST_TURNED_IN",1,1250,350)
                send("QUEST_TURNED_IN",1)
                SlashCmdList.FOREVERCOMPLETIONIST(command);drain()
                local f=a.UI.chronicle
                local p=f.statistics
                local function click(b) b.scripts.OnClick(b) end
                assert(p:IsVisible() and not f.progressHeader:IsVisible() and not f.album:IsVisible())
                assert(not f.viewTabs.statistics.badge:IsShown() and f.viewTabs.achievements.badge:IsShown() and a.UI.chronicleButton.new:IsShown())
                assert(not f.album.tabs.goals)
                eq(p.values.xp.text,"1 250+");eq(p.cards.today.value.text,"2")
                eq(p.cards.all.value.text,"3");eq(p.recent[1].questID,1)
                p.historyInfo.scripts.OnEnter(p.historyInfo)
                eq(ForeverCompletionistTooltipTextLeft4.text,a.Locale.Text("stats.historyCount","0"))
                p.historyInfo.scripts.OnHide(p.historyInfo)
                assert(not a.UI.tooltip:IsShown())
                assert(p.prev.enabled and not p.next.enabled and p.tabs.count.line:IsVisible())
                click(p.tabs.xp);click(p.prev)
                eq(p.index,2);eq(p.selection,"sum");eq(p.values.xp.text,"101")
                eq(p.recent[1].title.text,"Done");assert(not p.prev.enabled)
                click(p.recent[1])
                assert(not p:IsVisible() and f.pageBack:IsVisible())
                local nav,back,card=bounds(f.viewTabs.album,f),bounds(f.pageBack,f),bounds(f.page,f)
                assert(nav.y+nav.h<back.y and back.y+back.h<card.y and card.y+card.h<f.height)
                assert(f.viewTabs.statistics.enabled and f.viewTabs.statistics.selected:IsVisible())
                click(f.pageBack)
                eq(p.index,2);eq(p.metric,"xp");assert(p:IsVisible())
                click(p.next);click(p.rows[6])
                assert(p.empty:IsVisible());eq(p.values.money.text,"—")
                click(p.week);eq(p.values.count.text,"2")
                click(p.cards.session);eq(p.values.count.text,"3")
                click(p.cards.today);eq(p.index,1);eq(p.selection,"today")
                advance(1);p.scripts.OnUpdate(p,16)
                eq(p.cards.today.value.text,"0");eq(p.rows[6].key,date("%Y-%m-%d",time()-86400))
                click(f.viewTabs.characters);assert(f.roster:IsVisible() and not p:IsVisible())
                click(f.viewTabs.album);assert(f.album:IsVisible() and not p:IsVisible())
                click(f.viewTabs.character);assert(f.dashboard:IsVisible() and not p:IsVisible())
                click(f.viewTabs.statistics);assert(p:IsVisible() and not f.dashboard:IsVisible())
                local recent,footer=bounds(p.recent[5],f),bounds(p.summary.quests.bar,f)
                assert(recent.y+recent.h<footer.y and footer.y+footer.h<f.height-40)
                f:Hide()
            end)
        end
    end)

    test("Character snapshots work with alerts and windows off and keep only verified personal counts", function()
        session("enUS", function(login, state, prefs)
            local addon, send = login()
            local c = prefs.characters[state.guid]
            eq(c.name, "Mira Paprotnik"); eq(c.realm, "Realm A"); eq(c.level, 56)
            eq(c.quests.done, addon.UI.overallSummary.done)
            eq(c.quests.total, addon.UI.overallSummary.total)
            eq(c.quests.rows, nil); eq(c.quests.zones, nil)
            assert(not addon.UI.HasVisibleWindow())
            local model = addon.Characters
            local sample = {loaded=true,done=8,total=16,unknown=0,ultraCompletionist=true,zones={
                {category="world",zoneName="Partial",done=1,total=3},
                {category="world",zoneName="Near",done=9,total=10},
                {category="world",zoneName="Closest",done=13,total=14},
                {category="world",zoneName="New",done=0,total=6},
                {category="world",zoneName="Finished",done=5,total=5},
                {category="dungeons",zoneName="Dungeon",done=7,total=7},
                {category="other",zoneName="Profession",done=8,total=8},
                {category="dungeons",zoneName="Empty",done=0,total=0}}}
            model.Quests(sample)
            local q = c.quests
            eq(q.done,8); eq(q.total,16); eq(q.ultra,true);eq(q.updated,time())
            eq(q.world.done,1);eq(q.world.total,5);eq(q.dungeons.done,1);eq(q.dungeons.total,1)
            eq(#q.near,2);eq(q.near[1].name,"Closest");eq(q.near[2].name,"Near")
            sample.zones[3].done=14;eq(q.near[1].done,13)
            sample.loaded=false;model.Quests(sample)
            sample.loaded=true;sample.unknown=2;model.Quests(sample)
            sample.unknown=0;sample.zones[5].unknown=1;model.Quests(sample)
            eq(c.quests,q)
            model.Collection("keys",4,10);model.Collection("keys",nil,nil)
            model.Collection("mounts",1,2);model.Collection("toys",1,2)
            model.Collection("companions",2,3);model.Collection("tabards",1,2)
            eq(c.collections.keys.done,4)
            for _, key in ipairs({"mounts","toys","companions","tabards"}) do eq(c.collections[key],nil) end
            state.level=57; send("PLAYER_LEVEL_UP",57);drain();eq(c.level,57)
            state.zone="Felwood";send("ZONE_CHANGED_NEW_AREA");drain();eq(c.zone,"Felwood")
            send("QUEST_TURNED_IN",2);drain();eq(c.quests.done,addon.UI.overallSummary.done)
            send("PLAYER_LOGOUT")
        end)
    end)

    test("Characters recover after logging in during combat or waiting for a usable player GUID", function()
        session("enUS", function(login, state, prefs)
            inCombat=true
            local addon, send = login()
            inCombat=false
            eq(prefs.characters,nil)
            send("PLAYER_REGEN_ENABLED");drain()
            local c=prefs.characters[state.guid]
            eq(c.quests.done,addon.UI.overallSummary.done)
            assert(c.collections.keys)
            assert(not addon.UI.HasVisibleWindow())
        end)
        session("plPL", function(login, state, prefs)
            state.guid="Creature-12-123"
            local addon, send=login()
            SlashCmdList.FOREVERCOMPLETIONIST("postacie");drain()
            local p=addon.UI.chronicle.roster
            assert(p.waiting:IsVisible() and not p.summary:IsVisible())
            eq(prefs.characters,nil)
            state.guid="Player-12-123"
            send("ZONE_CHANGED_NEW_AREA");drain()
            assert(not p.waiting:IsVisible() and p.summary:IsVisible())
            eq(p.selected,state.guid)
            eq(prefs.characters[state.guid].quests.total,addon.UI.overallSummary.total)
            addon.UI.chronicle:Hide()
        end)
    end)

    test("Characters sharing names stay separate and viewing an alt never switches live quest or collection data", function()
        session("plPL", function(login, state, prefs)
            local first = login()
            first.Characters.Quests({loaded=true,done=11,total=100,zones={}})
            first.Characters.Collection("keys",2,10)
            first.Characters.Collection("flights",32,34)
            local old = prefs.characters[state.guid]
            state.guid="Player-12-007";state.realm="Realm B";state.faction="Alliance"
            local addon = login()
            local active = prefs.characters[state.guid]
            assert(old~=active);eq(old.name,active.name);eq(old.faction,"Horde")
            SlashCmdList.FOREVERCOMPLETIONIST("postacie");drain()
            local f=addon.UI.chronicle
            local p=f.roster
            assert(p:IsVisible() and not f.progressHeader:IsVisible() and not f.album:IsVisible())
            eq(p.selected,state.guid);eq(p.heading.text,"Postacie (2)")
            eq(p.counters.flights.count.text,"—");assert(p.counters.flights.icon.texture:find("Gryphon"))
            eq(p.realm.text,"Realm B")
            local live=addon.UI.overallSummary
            p.rows[2].scripts.OnClick(p.rows[2]);eq(p.percent.text,"11%");eq(p.realm.text,"Realm A")
            addon.Characters.Collection("keys",5,10)
            addon.Characters.Quests({loaded=true,done=99,total=100,zones={}})
            addon.Characters.Render(p)
            eq(p.percent.text,"11%");eq(p.counters.keys.count.text,"2 / 10")
            eq(p.counters.flights.count.text,"32 / 34");assert(p.counters.flights.icon.texture:find("Wyvern"))
            eq(active.collections.flights,nil)
            eq(active.collections.keys.done,5);eq(active.quests.done,99)
            eq(addon.UI.overallSummary,live);eq(addon.settings.visible,false)
            f.viewTabs.character.scripts.OnClick()
            assert(not p:IsVisible() and f.dashboard:IsVisible() and f.progressHeader:IsVisible())
            f.viewTabs.characters.scripts.OnClick()
            eq(p.realm.text,"Realm A")
            addon.UI.OpenRaids()
            assert(f.album:IsVisible() and not p:IsVisible() and f.progressHeader:IsVisible())
            SlashCmdList.FOREVERCOMPLETIONIST("alts")
            assert(p:IsVisible() and not f.album:IsVisible())
            state.name="Newname";addon.Characters.Identify();eq(active.name,"Newname Paprotnik")
            eq(old.name,"Mira Paprotnik")
            f:Hide()
        end)
    end)

    test("Characters tab fits the Chronicle, changes pages and keeps the selected character when sorted", function()
        for _,lang in ipairs({"plPL","enUS"}) do
            session(lang, function(login, state, prefs)
                local addon = login()
                for i=1,12 do
                    prefs.characters["Player-11-"..i]={name="Test "..i, level=i, quests={done=20-i,total=20}}
                end
                prefs.characters.bad="broken"
                inCombat=true;SlashCmdList.FOREVERCOMPLETIONIST("characters")
                assert(not addon.UI.ChronicleVisible())
                inCombat=false;SlashCmdList.FOREVERCOMPLETIONIST("characters");drain()
                local f=addon.UI.chronicle
                local p=f.roster
                eq(p.rows[1].id,state.guid);eq(p.rows[2].name.text,"Test 12")
                assert(not p.prev.enabled and p.next.enabled)
                p.next.scripts.OnClick()
                eq(p.name.text,"Test 3");assert(p.prev.enabled and not p.next.enabled)
                assert(not p.rows[4]:IsVisible());eq(p.rows[4].id,nil)
                p.progress.scripts.OnClick()
                eq(p.name.text,"Test 3");eq(p.rows[2].name.text,"Test 1")
                eq(p.rows[1].id,state.guid);assert(p.rows[4].selected:IsVisible())
                local a,b=bounds(f.viewTabs.character,f),bounds(f.viewTabs.characters,f)
                assert(a.x+a.w<b.x and b.x+b.w<bounds(f.viewTabs.statistics,f).x)
                local last,pager=bounds(p.rows[10],f),bounds(p.prev,f)
                assert(last.y+last.h<pager.y and pager.y+pager.h<f.height-40)
                local bar,count=bounds(p.counters.keys.bar,f),bounds(p.counters.keys.count,f)
                assert(bar.x+bar.w<count.x and count.x+count.w<=884)
                local keys,flights=bounds(p.counters.keys.icon,f),bounds(p.counters.flights.icon,f)
                assert(keys.y+keys.h<flights.y and flights.y+flights.h<bounds(p.updated,f).y)
                f:Hide()
            end)
        end
    end)
    local function altSession(language, run)
        session(language, function(login, state, prefs)
            local money, container, bank, enum, item, coins = GetMoney, C_Container, C_Bank, Enum, C_Item, GetMoneyString
            local data = {money=0, reads=0, slots={}, sizes={[0]=6,[5]=2,[6]=5,[7]=3}, access=true,
                tabs={{ID=6},{ID=7},{ID=7}}, now=time(), seen={}}
            time = function() return data.now end
            GetMoney = function() data.reads=data.reads+1;return data.money end
            GetMoneyString = nil
            Enum = setmetatable({BankType={Character=0,Account=2},BagIndex={ReagentBag=5, CharacterBankTab_1=6,
                CharacterBankTab_2=7,AccountBankTab_1=15}}, {__index=enum or {}})
            C_Bank = {
                CanViewBank=function(kind) return kind==0 and data.access end,
                FetchPurchasedBankTabData=function(kind) if kind==0 then return data.tabs end end,
            }
            C_Item = setmetatable({
                GetItemNameByID=function(id)
                    return ({[2318]="Light Leather",[2320]="Coarse Thread",[999855]="Rare Thread"})[id]
                end,
                GetItemInfoInstant=function(id) return id,nil,nil,nil,nil,id==999855 and 7 or 4 end,
            }, {__index=item or {}})
            C_Container = {
                GetContainerNumSlots=function(bag)
                    data.seen[bag]=true
                    data.reads=data.reads+1
                    return data.sizes[bag] or 0
                end,
                GetContainerItemInfo=function(bag,slot) return (data.slots[bag] or {})[slot] end,
                GetContainerNumFreeSlots=function(bag)
                    local free=data.sizes[bag]
                    for _ in pairs(data.slots[bag] or {}) do free=free-1 end
                    return free
                end,
            }
            function data.stack(bag,slot,n,id)
                data.slots[bag]=data.slots[bag] or {}
                data.slots[bag][slot]=n and {itemID=id or 2318, stackCount=n} or nil
            end
            function data.click(b) b.scripts.OnClick(b) end
            function data.search(m,query)
                m.search:SetText(query)
                m.search.scripts.OnTextChanged(m.search,true)
            end
            run(login,state,prefs,data)
            drain()
            GetMoney,C_Container,C_Bank,Enum,C_Item,GetMoneyString = money,container,bank,enum,item,coins
        end)
    end

    test("Wallet coverage starts unknown, counts real zero and carries copper across GUIDs without using quest earnings",function()
        altSession("enUS",function(login,s,prefs,d)
            local old = {name="Mira Paprotnik",realm="Realm B",level=45,quests={done=7,total=10},
                collections={keys={done=4,total=11}}}
            prefs.characters={["Player-12-123"]=old}
            local a,send=login()
            local c=prefs.characters[s.guid]
            eq(c.money,0);eq(old.money,nil)
            local u=a.UI
            a.Characters.Open()
            local p=u.chronicle.roster
            eq(p.overview.coverage.text,a.Locale.Text("characters.coverage",1,2))
            eq(p.rows[1].amount.text,"0g 0s 0c");eq(p.rows[2].amount.text,"—")
            eq(p.rows[2].meta.text:find("Realm B",1,true)~=nil,true)
            eq(a.AltStorage.Total({{data=old}}),nil)
            d.money=9999;d.now=d.now+60;send("PLAYER_MONEY")
            eq(c.money,9999);eq(c.moneyUpdated,d.now)
            d.click(p.rows[2]);eq(p.percent.text,"70%");eq(p.counters.keys.count.text,"4 / 11")
            eq(p.overview.money.text,"—")
            d.money=10099;send("PLAYER_MONEY");eq(c.money,10099);eq(old.money,nil)
            u.chronicle:Hide()
            s.guid="Player-12-123";s.realm="Realm B";s.faction="Alliance";d.money=9901
            a,send=login()
            a.Characters.Open()
            p=a.UI.chronicle.roster
            eq(old.money,9901);eq(c.money,10099)
            eq(p.overview.total.text,"2g 0s 0c")
            d.click(p.gold);eq(p.rows[1].id,"Player-11-001");eq(p.selected,s.guid)
            d.money=0;send("PLAYER_MONEY");eq(p.overview.total.text,"1g 0s 99c")
            d.money=nil;send("PLAYER_MONEY");eq(old.money,0)
            d.money=-1;send("PLAYER_MONEY");eq(old.money,0)
            eq(c.money,10099)
            a.UI.chronicle:Hide()
        end)
    end)

    test("Forever bag and character bank snapshots replace split and transferred stacks, excluding account tabs and equipment",function()
        altSession("plPL",function(login,s,prefs,d)
            d.stack(0,1,6);d.stack(0,2,1,999854);d.stack(5,1,3)
            d.stack(6,1,2);d.stack(7,2,1);d.stack(15,1,400)
            local a,send=login()
            local c=prefs.characters[s.guid]
            eq(c.bags.free,5);eq(c.bags.slots,8);eq(c.bags.items[2318],9);eq(c.bags.items[999854],nil)
            eq(c.bank,nil);eq(d.seen[6],nil)
            local rows={{data=c}}
            local function result() return a.AltStorage.Materials(rows,{},"2318")[1] end
            eq(result().total,9);eq(result().known,0)
            d.stack(0,1,4);d.stack(0,3,2)
            send("BAG_UPDATE_DELAYED");send("BAG_UPDATE_DELAYED");drain()
            eq(c.bags.free,4);eq(result().total,9)
            send("BANKFRAME_OPENED");drain()
            eq(c.bank.items[2318],3);eq(result().total,12);eq(result().known,1);eq(d.seen[15],nil)
            d.now=d.now+90;d.stack(0,3,nil);d.stack(6,1,4)
            send("PLAYERBANKSLOTS_CHANGED",1);send("BAG_UPDATE_DELAYED");send("BANKFRAME_CLOSED");drain()
            eq(c.bags.items[2318],7);eq(c.bank.items[2318],5);eq(result().total,12)
            local visited=c.bank.updated
            d.now=d.now+3600;d.stack(6,1,nil);d.stack(0,1,1)
            send("BAG_UPDATE_DELAYED");drain()
            eq(result().total,9);eq(c.bank.updated,visited);eq(c.bags.updated,d.now)
            send("PLAYER_LOGOUT");drain()
            a,send=login()
            eq(c.bank.updated,visited);eq(result().total,9)
            d.stack(0,1,nil);d.stack(5,1,nil)
            send("BAG_UPDATE_DELAYED");drain()
            eq(a.AltStorage.Quantity(c,"bags",2318),0);eq(result().total,5)
            d.access=false;send("BANKFRAME_OPENED");drain();send("BANKFRAME_CLOSED");drain()
            eq(c.bank.updated,visited);eq(result().total,5)
            d.access=true;d.tabs={{ID=6},{ID=15}}
            send("BANKFRAME_OPENED");drain()
            eq(c.bank.updated,visited);eq(d.seen[15],nil)
            d.tabs=nil;C_Bank.FetchPurchasedBankTabIDs=function() return {6,7} end
            send("BANK_TABS_CHANGED",0);drain()
            eq(c.bank.updated,d.now);eq(result().total,1)
        end)
    end)

    test("Unconfirmed bank transfers keep the last visit and never add a withdrawn stack twice",function()
        altSession("enUS",function(login,s,prefs,d)
            d.stack(6,1,10)
            local a,send=login()
            local c=prefs.characters[s.guid]
            send("BANKFRAME_OPENED");drain()
            local old=c.bank
            d.stack(6,1,nil);d.stack(0,1,10);d.sizes[6]=0
            send("BAG_UPDATE_DELAYED");send("BANKFRAME_CLOSED");drain()
            eq(c.bank,old);eq(a.AltStorage.Quantity(c,"bank",2318),nil)
            eq(a.AltStorage.Materials({{data=c}},{},"2318")[1].total,10)
            d.sizes[6]=5;send("BANKFRAME_OPENED");drain()
            eq(a.AltStorage.Quantity(c,"bank",2318),0)
            eq(a.AltStorage.Materials({{data=c}},{},"2318")[1].total,10)
            send("BANKFRAME_CLOSED");drain()
            d.slots[0][1].isLocked=true;d.slots[0][1].stackCount=1
            send("BAG_UPDATE_DELAYED");drain();eq(c.bags.items[2318],10)
            d.slots[0][1].isLocked=false;send("BAG_UPDATE_DELAYED");drain()
            eq(c.bags.items[2318],1)
        end)
    end)

    test("Alt reads wait for combat and identity, never rescan on render or commit a timer after logout",function()
        altSession("enUS",function(login,s,prefs,d)
            local a,send=login()
            local c=prefs.characters[s.guid]
            local old=c.bags
            a.Characters.Open()
            local p=a.UI.chronicle.roster
            local reads=d.reads
            for i=1,5 do a.Characters.Render(p) end
            d.click(p.switch.materials);d.search(p.materials,"2318")
            eq(d.reads,reads)
            d.money=400;d.stack(0,1,8)
            inCombat=true;send("PLAYER_MONEY");send("BAG_UPDATE_DELAYED");drain()
            eq(c.money,0);eq(c.bags,old)
            inCombat=false;send("PLAYER_REGEN_ENABLED");drain()
            eq(c.money,400);eq(c.bags.items[2318],8)
            s.guid=nil;d.money=500;send("PLAYER_MONEY");eq(c.money,400)
            s.guid="Player-11-001";d.stack(0,1,2)
            send("BAG_UPDATE_DELAYED");send("PLAYER_LOGOUT");drain()
            eq(c.bags.items[2318],8)
            a.UI.chronicle:Hide()
        end)
    end)

    test("Materials search keeps separate per-alt bag and bank readings and flags incomplete sums in both languages",function()
        for _,language in ipairs({"plPL","enUS"}) do
            altSession(language,function(login,s,prefs,d)
                d.stack(0,1,12);d.stack(6,3,8);d.stack(5,1,4,999855)
                local a,send=login()
                send("BANKFRAME_OPENED");drain();send("BANKFRAME_CLOSED");drain()
                local first=prefs.characters[s.guid]
                d.now=d.now+7200
                s.guid="Player-12-445";s.realm="Realm B";s.faction="Alliance"
                d.stack(0,1,2);d.stack(6,3,nil);d.stack(5,1,nil)
                a,send=login()
                SlashCmdList.FOREVERCOMPLETIONIST("alts")
                local p=a.UI.chronicle.roster
                eq(p.overview.rows[1].bank.text,"—");eq(p.overview.rows[1].bags.text,"2")
                d.click(p.overview.rows[1])
                local m=p.materials
                assert(m:IsVisible() and not p.details:IsVisible())
                eq(m.focus,2318);eq(m.rows[1].realm.text,"Realm B");eq(m.rows[2].realm.text,"Realm A")
                eq(m.rows[1].bank.text,"—");eq(m.rows[2].bank.text,"8")
                eq(m.rows[1].bags.text,"2");eq(m.rows[2].bags.text,"12")
                eq(m.total.text,a.Locale.Text("characters.quantity","22+"))
                eq(m.rows[2].bankDate.text,date("%Y-%m-%d  %H:%M",first.bank.updated))
                d.click(m.back);d.search(m,"  LEathEr ")
                eq(m.rows[1].stock.text,"22+");eq(m.rows[1].id,2318);assert(not m.rows[2]:IsShown())
                d.search(m,"999855");eq(m.rows[1].stock.text,"4+")
                d.search(m,"2320");eq(m.rows[1].stock.text,"0+")
                d.search(m,"not a reagent");assert(m.empty:IsVisible() and not m.rows[1]:IsVisible())
                d.search(m,"2318");d.click(m.rows[1])
                send("BANKFRAME_OPENED");drain()
                eq(m.rows[1].bank.text,"0");eq(m.total.text,a.Locale.Text("characters.quantity","22"))
                d.click(m.rows[2]);eq(p.selected,"Player-11-001")
                d.click(m.back);eq(m.query,"2318")
                d.click(p.switch.progress);assert(p.details:IsVisible() and not m:IsVisible())
                eq(p.selected,"Player-11-001");d.click(p.switch.overview)
                eq(p.overview.rows[1].bank.text,"8")
                a.UI.chronicle:Hide()
            end)
        end
    end)

    test("Characters stay in the Chronicle and preserve navigation, selection and sorting in both languages",function()
        for _,language in ipairs({"plPL","enUS"}) do
            altSession(language,function(login,s,prefs,d)
                local a=login()
                for i=1,13 do
                    prefs.characters["Player-15-"..i]={name="Scout "..i, realm="Realm "..i, money=i*100, level=15-i}
                end
                local u=a.UI
                u.frame:Show();drain()
                assert(not u.altsButton and not u.quickAlts)
                assert(u.chronicleButton:IsVisible() and u.viewTabs[1]:IsVisible())
                eq(#u.viewTabs,5)
                local name=bounds(u.character,u.frame)
                assert(name.w>250 and name.y+name.h<bounds(u.currentZone,u.frame).y)
                u.globalSearch:SetText("Test");u.globalSearch.scripts.OnTextChanged(u.globalSearch,true)
                drain()
                local zone,query,page,height=a.settings.zoneID,u.globalQuery,u.globalSearchPage,u.frame.height
                d.click(u.chronicleButton);drain()
                d.click(u.chronicle.viewTabs.characters);drain()
                local p=u.chronicle.roster
                assert(p.overview:IsVisible())
                d.click(p.gold);eq(p.selected,s.guid)
                assert(p.prev.enabled)
                d.click(p.prev);eq(p.rows[1].id,"Player-15-13")
                d.click(p.next);d.click(p.rows[2])
                local selected=p.rows[2].id
                eq(p.selected,selected);eq(p.view,"overview")
                d.click(p.switch.materials);eq(p.selected,selected)
                d.click(p.switch.progress);eq(p.selected,selected)
                assert(p.prev.enabled and p.details:IsVisible())
                u.chronicle:Hide()
                assert(u.viewTabs[1]:IsVisible())
                eq(u.frame.height,height);eq(a.settings.zoneID,zone);eq(u.globalQuery,query);eq(u.globalSearchPage,page)
                u.frame:Hide()
            end)
        end
    end)

    test("Material coverage is one roster summary even with no matches and updates when a bank is checked",function()
        for _,language in ipairs({"plPL","enUS"}) do
            altSession(language,function(login,s,prefs,d)
                d.stack(0,1,7);d.stack(0,2,12,2320)
                local a,send=login()
                send("BANKFRAME_OPENED");drain();send("BANKFRAME_CLOSED");drain()
                s.guid="Player-13-456";s.realm="Realm B"
                a,send=login()
                for i=1,9 do prefs.characters["Player-14-"..i]={name="Alt"..i} end
                a.Characters.Open()
                local p=a.UI.chronicle.roster
                d.click(p.switch.materials)
                local m=p.materials
                local check=a.Locale.Text("characters.checked",1,11)
                assert(m.meta.text:find(check,1,true) and not m.col2:IsVisible())
                assert(not m.rows[1].checked and not m.rows[2].checked)
                eq(m.rows[1].stock.text,"24+");eq(m.rows[2].stock.text,"14+")
                d.search(m,"not a match")
                assert(m.empty:IsVisible() and m.meta.text:find(check,1,true))
                d.search(m,"2318");d.click(m.rows[1])
                assert(m.col2:IsVisible() and m.rows[1].bags:IsVisible() and m.rows[1].bank:IsVisible())
                send("BANKFRAME_OPENED");drain()
                d.click(m.back);a.Characters.Render(p)
                assert(not m.col2:IsVisible() and m.meta.text:find(a.Locale.Text("characters.checked",2,11),1,true))
                eq(m.rows[1].stock.text,"14+")
                a.UI.chronicle:Hide()
            end)
        end
    end)

    test("Empty purchased bank slots, incomplete tab lists and delayed bank events stay conservative",function()
        altSession("enUS",function(login,s,prefs,d)
            local inv=GetInventoryItemID
            GetInventoryItemID=function(_,slot)
                if slot~=70 and inv then return inv("player",slot) end
            end
            d.sizes[7]=0;d.stack(6,1,7)
            C_Bank.FetchNumPurchasedBankTabs=function() return 2 end
            C_Bank.BankBagTypeAndIDToInvSlot=function(kind,slot)
                if kind==0 and slot==2 then return 69 end
            end
            local a,send=login()
            local c=prefs.characters[s.guid]
            send("BANKFRAME_OPENED");drain()
            eq(c.bank.items[2318],7)
            local visit=c.bank.updated
            d.tabs={{ID=6}}
            d.now=d.now+60
            d.stack(6,1,nil);d.stack(0,1,7)
            send("BAG_UPDATE",0);send("BANKFRAME_CLOSED");send("BAG_UPDATE_DELAYED");drain()
            eq(c.bank.updated,visit);eq(a.AltStorage.Quantity(c,"bank",2318),nil)
            eq(a.AltStorage.Materials({{data=c}},{},"2318")[1].total,7)
            send("BANKFRAME_OPENED");drain();eq(c.bank.updated,visit)
            d.tabs={{ID=6},{ID=7}}
            send("BANK_TABS_CHANGED",0);drain()
            eq(c.bank.updated,d.now);eq(a.AltStorage.Quantity(c,"bank",2318),0)
            GetInventoryItemID=inv
        end)
    end)

    test("Materials pages keep the query, find late item names and follow an alt beyond page one",function()
        altSession("enUS",function(login,s,prefs,d)
            d.sizes[0]=12
            local name=C_Item.GetItemNameByID
            local ready=false
            C_Item.GetItemNameByID=function(id)
                if id>=901001 and id<=901010 and ready then return "Twine "..id end
                return name(id)
            end
            local info=C_Item.GetItemInfoInstant
            C_Item.GetItemInfoInstant=function(id)
                if id>=901001 and id<=901010 then return id,nil,nil,nil,nil,7 end
                return info(id)
            end
            for i=1,10 do d.stack(0,i,i,901000+i) end
            local a,send=login()
            for i=1,12 do prefs.characters["Player-14-"..i]={name="Scout"..i,level=i} end
            a.Characters.Open("Player-14-1","materials")
            local p=a.UI.chronicle.roster
            local m=p.materials
            d.search(m,"twine");assert(m.empty:IsVisible())
            ready=true;send("ITEM_DATA_LOAD_RESULT",901001,true);drain()
            assert(m.next.enabled and not m.empty:IsVisible())
            d.click(m.next);eq(m.page,2)
            d.click(m.rows[1])
            eq(m.focus,901002);eq(m.detailPage,2);assert(m.rows[5].selected:IsVisible())
            eq(m.rows[5].bags.text,"—");eq(m.rows[5].bank.text,"—")
            d.click(m.prev);eq(m.detailPage,1);eq(m.rows[1].bags.text,"2")
            d.stack(0,2,nil)
            send("BAG_UPDATE_DELAYED");drain()
            eq(m.rows[1].bags.text,"0")
            d.click(m.back);eq(m.query,"twine");eq(m.page,2)
            d.click(m.clear);eq(m.page,1);eq(m.query,"")
            a.UI.chronicle:Hide()
        end)
    end)

    test("The alt overview and search fit the original Chronicle right pane in Polish and English",function()
        for _,language in ipairs({"plPL","enUS"}) do
            altSession(language,function(login,s,prefs,d)
                d.stack(0,1,1)
                local a=login()
                a.Characters.Open()
                local p=a.UI.chronicle.roster
                local function before(x,y,root)
                    if root==p or root==p.materials then root=a.UI.chronicle end
                    local first,second=bounds(x,root),bounds(y,root)
                    assert(first.x+first.w<=second.x)
                end
                before(p.heading,p.level,p)
                before(p.level,p.progress,p)
                before(p.progress,p.gold,p)
                before(p.realm,p.switch.overview,p.summary)
                before(p.switch.overview,p.switch.progress,p.summary)
                before(p.switch.progress,p.switch.materials,p.summary)
                before(p.rows[1].name,p.rows[1].amount,p.rows[1])
                local m=p.materials
                d.click(p.switch.materials)
                before(m.title,m.search,m)
                before(m.rows[1].title,m.rows[1].stock,m.rows[1])
                assert(m.rows[1].title:GetWidth()>=340)
                local last=bounds(m.rows[8],a.UI.chronicle)
                assert(last.y+last.h<bounds(m.next,a.UI.chronicle).y)
                d.click(m.rows[1])
                before(m.rows[1].name,m.rows[1].bags,m.rows[1])
                before(m.rows[1].bagDate,m.rows[1].bankDate,m.rows[1])
                before(m.title,m.back,m)
                before(m.meta,m.total,m)
                a.UI.chronicle:Hide()
            end)
        end
    end)
end

print(string.format("PASS: %d checks (Lua %s)",count,_VERSION))
