local _, KH = ...
local UI, Skin, L, Sets = KH.UI, KH.Skin, KH.Locale.Text, KH.GearSets
local show, add = UI.Cards.Show, UI.Cards.AddSection
local colors = {owned={.39,.83,.47}, missing={1,.72,.24}, unknown={.69,.67,.64}}

-- Let the pointer settle. The shared GameTooltip may also be owned by other addons.
local hover, gearTip
function UI.HideGearHover(owner)
    if not hover or hover.owner ~= owner then return end
    hover = nil
    if gearTip then gearTip:Hide() end
end

function UI.GearHover(owner, id)
    if hover then UI.HideGearHover(hover.owner) end
    local request = {owner=owner}
    hover = request
    C_Timer.After(.18, function()
        if hover ~= request or not owner:IsVisible() then return end
        if not gearTip then
            gearTip = CreateFrame("GameTooltip","ForeverCompletionistGearTooltip",UIParent,"GameTooltipTemplate")
            gearTip:EnableMouse(false)
        end
        gearTip:SetOwner(owner,"ANCHOR_RIGHT")
        gearTip:ClearLines()
        if id then gearTip:SetHyperlink("item:" .. id)
        elseif owner.weapon then
            gearTip:AddLine(L("pets.rotate_model"),1,.82,0)
            gearTip:AddLine(L("weapons.reset"),.95,.95,.95)
        else gearTip:AddLine(L("chronicle.rotate_character"),1,.82,0) end
        gearTip:Show()
    end)
end

local function gearIcon(entry)
    return Skin.CollectionIcon(entry.weapon and "weapons" or "sets", entry)
end

-- A two-hander swings beyond the shoulders. DressUpModel frames by width,
-- so widening its viewport alone would crop the head and feet even more.
local function frameOutfit(model, pane, weapon)
    local height = pane:GetHeight() - 6
    local width = math.min(math.floor(height * (weapon and 1.45 or 1.08)), pane:GetWidth() - 180)
    model:SetSize(width, height)
    model.defaultDistance = weapon and 1.8 or 1
    model.cameraScale = model.defaultDistance
    model:EnableMouseWheel(weapon == true)
end

local function dress(model)
    -- Keep the player's armour on when previewing just a weapon.
    if not model.weapon then model:Undress() end
    model.pendingItems = {}
    for _, piece in ipairs(model.gearPieces) do
        if C_Item and C_Item.IsItemDataCachedByID and not C_Item.IsItemDataCachedByID(piece.item) then
            model.pendingItems[piece.item] = true
        end
        -- DressUpModel treats a number as a source ID. This is an item ID.
        local applied = model:TryOn("item:" .. piece.item)
        -- A pending item can finish loading. A rejected one would leave the
        -- character's original weapon on screen and give a misleading preview.
        if model.weapon then
            local reason = Enum and Enum.ItemTryOnReason
            if applied == false or applied == (reason and reason.WrongRace or 1)
                or applied == (reason and reason.NotEquippable or 2) then return false end
        end
    end
    if model.weapon and model.SetSheathed then pcall(model.SetSheathed,model,false,false) end
    model:SetCamDistanceScale(model.cameraScale)
    model:SetRotation(model.angle, false)
    return true
end

local function applyOutfit(model)
    if model.dressing or not model.gearPieces then return end
    model.dressing = true
    local ok, dressed = pcall(dress,model)
    model.dressing = false
    model.fallback:SetShown(not (ok and dressed))
    if model.weapon and not (ok and dressed) then model:Hide() end
end

local function updateModel(pane, row)
    local model = pane.model
    if model and model.setID == row.id then
        -- A wardrobe refresh or a filter change only affects the text and badges.
        -- Retry individual pieces that arrived late without clearing the outfit.
        for id in pairs(model.pendingItems or {}) do
            if C_Item and C_Item.IsItemDataCachedByID and C_Item.IsItemDataCachedByID(id) then
                model.pendingItems[id] = nil
                if model.weapon then
                    applyOutfit(model)
                    return
                end
                pcall(model.TryOn, model, "item:" .. id)
            end
        end
        return
    end
    pane.fallback:SetTexture(gearIcon(row))
    pane.fallback:Show()
    if not model then return end
    if model.weapon and not row.weapon and model.SetSheathed then pcall(model.SetSheathed,model,true) end
    model.weapon = row.weapon
    frameOutfit(model, pane, row.weapon)
    model.angle, model.gearPieces, model.setID = 0, row.pieces, row.id
    model.dressing, model.awaitingLoad = true, true
    model:Show()
    local ok = pcall(model.SetUnit, model, "player", false, true)
    model.dressing = false
    if ok then applyOutfit(model) else model:Hide() end
end

local function makePreview(card)
    local pane = CreateFrame("Frame", nil, card.content)
    pane:SetPoint("TOPLEFT", 15, -15)
    local compact = card:GetHeight() < 540
    pane:SetSize(card.textWidth, compact and 220 or 252)
    pane.pitch = compact and 52 or 58
    Skin.CardPanel(pane)
    pane.fallback = pane:CreateTexture(nil, "ARTWORK")
    pane.fallback:SetSize(96,96)
    pane.fallback:SetPoint("CENTER")
    local ok, model = pcall(CreateFrame,"DressUpModel",nil,pane)
    if ok and model and model.TryOn and model.Undress and model.SetUnit then
        pane.model = model
        model.fallback = pane.fallback
        model:SetScript("OnModelLoaded",function(self)
            if not self.awaitingLoad then return end
            self.awaitingLoad = false
            applyOutfit(self)
        end)
        model:SetPoint("CENTER")
        model:SetPortraitZoom(0)
        model:EnableMouse(true)
        model:RegisterForDrag("LeftButton")
        model.angle = 0
        model:SetScript("OnEnter", function(self) UI.GearHover(self) end)
        model:SetScript("OnLeave", UI.HideGearHover)
        local function stop(self) self:SetScript("OnUpdate", nil) end
        model:SetScript("OnMouseWheel", function(self, delta)
            if not self.weapon then return end
            self.cameraScale = math.max(1, math.min(3, self.cameraScale * 1.12 ^ -delta))
            self:SetCamDistanceScale(self.cameraScale)
        end)
        model:SetScript("OnMouseUp", function(self, key)
            if not self.weapon or key ~= "RightButton" then return end
            stop(self)
            self.angle, self.cameraScale = 0, self.defaultDistance
            self:SetRotation(self.angle, false)
            self:SetCamDistanceScale(self.cameraScale)
        end)
        model:SetScript("OnDragStop", stop)
        model:SetScript("OnHide", function(self)
            stop(self)
            UI.HideGearHover(self)
            self.setID, self.gearPieces, self.awaitingLoad = nil, nil, nil
        end)
        model:SetScript("OnDragStart", function(self)
            UI.HideGearHover(self)
            self.cursor = GetCursorPosition()
            self:SetScript("OnUpdate", function(m)
                local x = GetCursorPosition()
                m.angle = m.angle + (x - m.cursor) * .015 / m:GetEffectiveScale()
                m.cursor = x
                m:SetRotation(m.angle, false)
            end)
        end)
    end
    pane.slots = {}
    for i = 1, 8 do
        local slot = CreateFrame("Button", nil, pane)
        slot:SetSize(48,48)
        slot.icon = Skin.FramedIcon(slot,0,0,48)
        slot.icon:SetTexCoord(.07,.93,.07,.93)
        slot.mark = slot:CreateTexture(nil,"OVERLAY")
        slot.mark:SetSize(20,20)
        slot:SetScript("OnClick",function(self) UI.HideGearHover(self); self.open() end)
        slot:SetScript("OnEnter",function(self) UI.GearHover(self,self.item) end)
        slot:SetScript("OnLeave",UI.HideGearHover)
        slot:SetScript("OnHide",UI.HideGearHover)
        pane.slots[i] = slot
    end
    return pane
end

function UI.GearPreview(card, preview)
    if not preview then
        if card.gearPane then
            if card.gearPane.model then card.gearPane.model.setID, card.gearPane.model.gearPieces = nil, nil end
            card.gearPane:Hide()
        end
        return 0
    end
    local pane = card.gearPane or makePreview(card)
    card.gearPane = pane
    pane:Show()
    local row = preview.row
    updateModel(pane,row)
    local half = math.ceil(row.total / 2)
    for i, slot in ipairs(pane.slots) do
        local piece = row.pieces[i]
        slot:SetShown(piece ~= nil)
        if piece then
            local left = i <= half
            local count, pos = left and half or row.total - half, left and i or i - half
            slot:ClearAllPoints()
            slot:SetPoint(left and "LEFT" or "RIGHT", left and 31 or -31, ((count + 1)/2 - pos)*pane.pitch)
            slot.mark:ClearAllPoints()
            if left then slot.mark:SetPoint("RIGHT",slot,"LEFT",-5,0)
            else slot.mark:SetPoint("LEFT",slot,"RIGHT",5,0) end
            if slot.item ~= piece.item then UI.HideGearHover(slot) end
            slot.item = piece.item
            slot.open = function() preview.open(i) end
            slot.icon:SetTexture(gearIcon(piece))
            local tint = piece.status == "owned" and 1 or .69
            slot.icon:SetVertexColor(tint,tint,tint)
            Skin.SetIcon(slot.mark,piece.status == "owned" and "done" or piece.status == "missing" and "available" or "blocked")
        end
    end
    return pane:GetHeight() + 12
end

local function itemAction(part, label, detail, open)
    return {label=label, rewardItem=part.item, gearItem=part.item, visual={icon="available",
        texture=gearIcon(part), detail=detail, color=colors[part.status]}, run=open}
end

local function trackSet(card, host, reopen)
    card.refreshGearSet = reopen
    -- A collection reached from a boss lives inside the caller's panel.
    -- Standalone cards and the gear browser already refresh their own sets.
    if host and host ~= UI.chronicle and not host.gearBrowser then
        card.refreshLoot = function(view)
            if not view or view == "sets" then reopen() end
        end
    end
end

local function partCard(set, index, previous, host)
    local piece = Sets.Piece(set,index)
    local sections = {}
    local function reopen() partCard(set,index,previous,host) end
    local function link(id)
        return function() if SetItemRef then SetItemRef("item:" .. id,"[" .. id .. "]","LeftButton") end end
    end
    local actions = {itemAction(piece,piece.name,L("sets." .. piece.status) .. "  ·  #" .. piece.item,link(piece.item))}
    if piece.base or piece.token then
        local id = piece.base or piece.token
        Sets.Request(id)
        local name = KH.GearDrops[id] and KH.GearDrops[id][1] or (C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(id))
        actions[2] = itemAction({item=id},name or "#" .. id,L(piece.base and "sets.base" or "sets.token"),link(id))
    end
    add(sections,nil,nil,actions)
    if piece.quest then
        add(sections,L("sets.quest"),piece.quest .. "\n" .. L(piece.base and "sets.upgradeHint" or "sets.raidHint"))
    end
    if piece.vendor then
        UI.Cards.AddLocation(sections,L("sets.vendor"),piece.source,{piece.vendor},host)
        add(sections,L("sets.cost"),L(set.kind == "elite" and "sets.seal" or "sets.marks"))
    end
    for _, pair in ipairs(piece.drops or {}) do
        local zone, name = pair[1], pair[2]
        local boss, instance = KH.BossJournal.FindDrop(zone, name)
        if boss then
            add(sections,zone,nil,{{label=boss.name,visual={icon="dungeon",display=boss.display,detail=L("sets.journal")},
                run=function() UI.ShowGearBoss(host,instance,boss.name,reopen) end}})
        else
            add(sections,zone,name)
        end
    end
    local card = show(piece.name,set.name,sections,previous,nil,nil,nil,nil,{host=host,embedded=host and host ~= UI.chronicle})
    trackSet(card, host, reopen)
end

function UI.OpenGearSet(entry, previous, host, missing, offset, focus)
    local row = Sets.Read(entry.gearSet)
    local sections, actions, card = {}, {}
    if missing == nil then missing = KronikaAzerothPreferences.onlyMissingSets == true end
    local function open(index)
        local scroll = card.scroll:GetVerticalScroll()
        partCard(row.gearSet,index,function() UI.OpenGearSet(row,previous,host,missing,scroll,focus) end,host)
    end
    for i, piece in ipairs(row.pieces) do
        Sets.Request(piece.item)
        if not missing or piece.status == "missing" then
            local action = itemAction(piece,piece.name,L("sets." .. piece.status) .. "  ·  " .. piece.source,
                function() open(i) end)
            if piece.item == focus then table.insert(actions, 1, action)
            else actions[#actions+1] = action end
        end
    end
    if row.unknown > 0 then add(sections,nil,L("sets.waiting")) end
    add(sections,L("sets.pieces"),#actions == 0 and L("sets.none") or nil,actions)
    local filter = {label=L("pets.only_missing"), checked=missing,
        change=function(value) UI.OpenGearSet(row,previous,host,value,nil,focus) end}
    card = show(row.name,Sets.SourceText(row),sections,previous,nil,nil,nil,nil,
        {host=host,embedded=host and host ~= UI.chronicle,headerProgress=row.unknown == 0 and row.percent or nil,headerFilter=filter,
            backLabel=focus and L("loot.backBoss") or nil,
            gearPreview={row=row,open=open}})
    if offset then card.scroll:SetVerticalScroll(math.min(offset,card.scroll:GetVerticalScrollRange())) end
    trackSet(card, host, function() UI.OpenGearSet(row,previous,host,missing,card.scroll:GetVerticalScroll(),focus) end)
end

function UI.OpenWeaponLooks()
    if InCombatLockdown() then
        print(KH.displayName .. " · " .. L("quest.open_after_combat"))
        return
    end
    UI.OpenChronicle()
    local album = UI.chronicle.album
    if album.panel.page then album.panel.page:Hide() end
    album.selectCategory("sets")
    album.gear.showWeapons()
end

local function openItem(id)
    if SetItemRef then SetItemRef("item:" .. id,"[" .. id .. "]","LeftButton") end
end

function UI.OpenWeaponLook(item, previous, host, offset)
    local look = KH.WeaponLooks.Find(item)
    if not look then return previous() end
    local sections, actions, selected, card = {}, {}
    local function reopen()
        UI.OpenWeaponLook(item, previous, host, card.scroll:GetVerticalScroll())
    end
    for _, part in ipairs(look.sources) do
        if part.item == item then selected = part end
        local label = part.name
        if label ~= "#" .. part.item then label = label .. "  ·  #" .. part.item end
        if part.sourceID then label = label .. "  ·  " .. L("weapons.source",part.sourceID) end
        local function visit()
            if part.boss then
                local boss, instance = KH.BossJournal.FindDrop(part.zone, part.boss)
                if boss then
                    local scroll = card.scroll:GetVerticalScroll()
                    return UI.ShowGearBoss(host, instance, boss.name, function()
                        UI.OpenWeaponLook(item, previous, host, scroll)
                    end)
                end
            end
            openItem(part.item)
        end
        local action = itemAction(part,label,part.route,visit)
        action.visual.color = colors[look.status]
        actions[#actions+1] = action
    end
    add(sections,L("weapons.obtain",#actions),nil,actions)
    local identity = look.visualID and L("weapons.visual",look.visualID) or L("weapons.pending")
    local subtitle = KH.WeaponLooks.Title(look.family) .. "  ·  " .. L("weapons." .. look.status) .. "  ·  " .. identity
    local preview = {id="weapon:" .. item, weapon=true, item=item, total=1,
        pieces={{item=item, weapon=true, status=look.status}}}
    card = show(selected.name,subtitle,sections,previous,nil,nil,nil,nil,
        {host=host,embedded=true,backLabel=L(host.list.scope == 1 and "weapons.backResults" or "weapons.back"),
            gearPreview={row=preview,open=function() openItem(item) end}})
    if offset then card.scroll:SetVerticalScroll(math.min(offset,card.scroll:GetVerticalScrollRange())) end
    trackSet(card,host,reopen)
end
