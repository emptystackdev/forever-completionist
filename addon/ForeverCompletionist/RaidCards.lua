local _, KH = ...
local L, UI = KH.Locale.Text, KH.UI
local showCard, addSection = UI.Cards.Show, UI.Cards.AddSection
local addLocation, questAction = UI.Cards.AddLocation, UI.Cards.QuestAction

function UI.OpenRaids(selected, supplies)
    if InCombatLockdown() then
        print(KH.displayName .. " · " .. L("raid.combat"))
        return
    end
    UI.OpenChronicle()
    local album = UI.chronicle.album
    if album.panel.page then album.panel.page:Hide() end
    album.selectCategory("raids")
    if selected or supplies then UI.RenderRaids(UI.chronicle, selected, supplies) end
end

local function onyxiaChain(snapshot)
    local prep = KH.RaidPrep
    if not snapshot and KH.Adapter.Ready() then snapshot = KH.Adapter.Snapshot() end
    return prep.Chain(prep.routes[UnitFactionGroup("player")], snapshot)
end

local function specName(pack)
    if pack.spec == "basic" then return L("raid.basic") .. " (" .. L("raid.auto") .. ")" end
    local name = L("raid.spec." .. pack.spec)
    return pack.manual and name or name .. " (" .. L("raid.auto") .. ")"
end

local function suppliesLink(open, selected)
    local pack = KH.RaidPrep.Supplies(selected)
    return {label = L("raid.pack"), run = function() open(selected, true) end,
        visual = {icon = pack.ready == #pack.rows and "done" or "held", art = "INV_Misc_Bag_10",
            count = L("raid.count", pack.ready, #pack.rows), meta = specName(pack),
            detail = L("raid.chooseSpec"), progress = pack.ready * 100 / #pack.rows}}
end

-- Both lists use the same order, status and next action. Never count the
-- Barrow Deeps inner door or suggested supplies as an entry requirement.
function UI.RaidOverview(open, snapshot)
    local prep = KH.RaidPrep
    local rows, ready = {}, 0
    local amulet = prep.Item(16309)
    local level = UnitLevel("player") or 0
    local chain = level >= 55 and not amulet.ready and onyxiaChain(snapshot) or {}
    for _, key in ipairs({"barrow", "hyjal", "onyxia"}) do
        local data = prep.raids[key]
        local canEnter = prep.Entry(key, amulet, chain)
        local status = L(canEnter and "raid.ready" or "raid.from60")
        if canEnter then ready = ready + 1 end
        local zone = data.entrances[1].zone
        if data.entrances[2] then zone = zone .. " / " .. data.entrances[2].zone end
        local hint = L("raid." .. key)
        local icon = canEnter and "done" or "blocked"
        if key == "onyxia" then
            if amulet.ready then hint = L("raid.amulet")
            elseif (amulet.bank or 0) > 0 then hint, icon = L("raid.withdraw"), "held"
            elseif chain.finished then hint = L("raid.check")
            elseif chain.next then hint, icon = L("next.title") .. "  ·  " .. chain.next.name, "pin"
            elseif level >= 55 then hint = L("raid.need") end
            if not canEnter and level >= 60 then status = L("raid.keyMissing") end
        end
        rows[#rows + 1] = {label = data.name, run = function() open(key) end,
            visual = {icon = icon, art = data.icon, count = L("raid.players", data.size),
                meta = zone .. "  ·  " .. status, detail = hint}}
    end
    rows[#rows + 1] = suppliesLink(open)
    return rows, ready
end

-- The album keeps its category list. The character sheet also offers a
-- direct route into Onyxia, with the same content and its own Back action.
function UI.RenderRaids(frame, selected, supplies, offset, fromSheet)
    if InCombatLockdown() then return end
    local prep = KH.RaidPrep
    local panel = fromSheet and frame or frame.album.panel
    local raid = prep.raids[selected]
    local sections, tabs, previous, card = {}, nil, nil, nil
    local title = raid and raid.name or L("raid.title")
    local green, gold = {.37, .77, .44}, {.88, .61, .23}
    local function open(key, packing, scroll)
        UI.RenderRaids(frame, key, packing, scroll, fromSheet)
    end
    local function back()
        if supplies then open(selected)
        elseif fromSheet then KH.Chronicle.ShowDashboard(frame)
        else open() end
    end
    if raid or supplies then previous = back end
    local function itemRow(item)
        local id = item.id
        local quantity = item.bags and tostring(item.bags) or "?"
        local seen = item.bank and L("raid.bank", item.bank) or L("raid.unknownBank")
        local info = L("raid.bags", quantity) .. "  ·  " .. seen
        if item.needed > 1 then info = info .. "  ·  " .. L("raid.needCount", item.needed) end
        return {label = item.name, rewardItem = id,
            visual = {icon = item.ready and "done" or "available", texture = item.icon, detail = info,
                color = item.ready and green or gold, marker = item.ready and L("raid.packed") or quantity .. "/" .. item.needed},
            run = function()
                if SetItemRef then SetItemRef("item:" .. id, "[" .. item.name .. "]", "LeftButton") end
            end}
    end
    local function itemList(rows)
        local actions = {}
        for _, entry in ipairs(rows) do actions[#actions + 1] = itemRow(entry) end
        return actions
    end
    local function point(heading, spot, name)
        local coords = ("%s  %.1f, %.1f"):format(spot.zone, spot.x, spot.y)
        addLocation(sections, heading, coords, {{map = spot.map, x = spot.x, y = spot.y, title = name}}, panel)
    end
    if supplies then
        local pack = prep.Supplies(selected)
        local spec, packed = specName(pack), L("raid.count", pack.ready, #pack.rows)
        title = L("raid.pack")
        tabs = {}
        local function choice(key, caption)
            tabs[#tabs + 1] = {label = caption, icon = "held", selected = pack.manual == key,
                run = function()
                    if InCombatLockdown() then return end
                    KH.settings.raidSpec = key
                    UI.RenderCompactRaids()
                    open(selected, true)
                end}
        end
        choice(nil, L("raid.auto"))
        for _, key in ipairs(pack.options) do choice(key, L("raid.spec." .. key)) end
        addSection(sections, spec .. "  ·  " .. packed, L("raid.optional"), nil,
            {kicker = raid and raid.name or L("raid.shared"), icon = "held", progress = pack.ready / #pack.rows})
        if not KH.settings.raidBank then addSection(sections, nil, L("raid.bankHint")) end
        local missing, ready = {}, {}
        for _, row in ipairs(pack.rows) do
            local dest = row.ready and ready or missing
            dest[#dest + 1] = itemRow(row)
        end
        addSection(sections, L("raid.missing"), nil, missing)
        addSection(sections, L("raid.carried"), nil, ready)
    elseif not raid then
        local rows, ready = UI.RaidOverview(open)
        addSection(sections, L("raid.access", ready), nil, rows,
            {icon = "raids", progress = ready / 3})
    else
        local amulet = prep.Item(16309)
        local chain = selected == "onyxia" and onyxiaChain() or {}
        local canEnter, status = prep.Entry(selected, amulet, chain)
        local hint = L("raid." .. selected .. "Hint")
        if selected == "onyxia" then
            if amulet.ready then hint = L("raid.amulet")
            elseif (amulet.bank or 0) > 0 then hint = L("raid.withdraw")
            elseif chain.finished then hint = L("raid.check") end
        end
        if status == hint then hint = L("raid.onyxiaHint") end
        addSection(sections, status, hint, nil, {kicker = L("raid.size", raid.size),
            art = raid.icon, color = canEnter and green or gold})
        local function raidQuest(q)
            local scroll
            local function returnToRaid()
                if fromSheet then open(selected, false, scroll)
                else KH.Chronicle.ShowDashboard(frame) end
            end
            local action = questAction(q, returnToRaid, nil, nil, nil, frame, raid.name)
            -- On the character sheet the quest reuses this very same scroller.
            if fromSheet then
                local run = action.run
                action.run = function()
                    scroll = card.scroll:GetVerticalScroll()
                    run()
                end
            end
            return action
        end
        if selected == "onyxia" and not amulet.ready and not chain.finished and chain.next
            and (amulet.bank or 0) == 0 and (UnitLevel("player") or 0) >= 55 then
            addSection(sections, L("next.title"), nil, {raidQuest(chain.next)})
        end
        for i, spot in ipairs(raid.entrances) do
            point(i == 1 and L("raid.entrance") or nil, spot, raid.name)
        end
        addSection(sections, nil, nil, {suppliesLink(open, selected)})
        if selected == "onyxia" then
            addSection(sections, L("raid.key"), nil, {itemRow(amulet)})
            local steps = {}
            for _, step in ipairs(chain.quests) do
                local q = step.quest
                if q then
                    local state = KH.Adapter.CompletionCondition(q) or L("status." .. q.status)
                    if step.parallel then state = state .. "  ·  " .. L("raid.parallel") end
                    local current = q == chain.next
                    local action = raidQuest(q)
                    action.label = q.name
                    action.visual = {icon = step.done and "done" or current and "pin" or "quests",
                        detail = state, color = current and gold or nil}
                    steps[#steps + 1] = action
                end
            end
            local detail = #steps == 0 and L("loading.waiting") or #steps < chain.total and L("raid.partial") or nil
            addSection(sections, L("chain.title") .. "  ·  " .. chain.done .. " / " .. chain.total, detail, steps,
                {icon = chain.finished and "done" or "quests", progress = chain.total > 0 and chain.done / chain.total or nil})
        elseif selected == "barrow" then
            local lock = prep.Prison()
            local parts = lock.step == "collect" or lock.step == "combine" or lock.step == "bankShards"
            addSection(sections, L("raid.prison"), L("raid.step." .. lock.step),
                {itemRow(lock.key)}, {icon = lock.key.ready and "done" or "blocked"})
            if parts then
                addSection(sections, L("raid.shards", lock.found), nil, itemList(lock.shards),
                    {icon = "quests", progress = lock.found / 5})
            end
            if not lock.key.ready and lock.step ~= "bankKey" and lock.step ~= "locate" then
                local rep = KH.Reputations
                local rank = lock.watchers and rep.ranks[lock.watchers.rank] or L("rep.unknown")
                local needed = lock.remaining and (lock.remaining == 0 and L("rep.unlocked")
                    or L("rep.short", lock.remaining)) or L("rep.unknown")
                local stage = lock.step
                if stage == "useGem" or stage == "deliver" or stage == "bankGem" then
                    addSection(sections, nil, nil, {itemRow(lock.gem)})
                end
                if lock.watchers and lock.watchers.vendor then
                    point("Thera Duskwhisper  ·  Nelanna Keeneye", lock.watchers.vendor, "Thera Duskwhisper / Nelanna Keeneye")
                end
                if stage ~= "return" then
                    addSection(sections, "The Watchers  ·  " .. rank .. "  ·  " .. needed, L("raid.forge"),
                        itemList(lock.materials), {icon = "reputations"})
                end
            end
        elseif selected == "hyjal" then
            addSection(sections, L("raid.inside"), L("raid.hyjalRoute"), nil, {icon = "zone"})
        end
        addSection(sections, nil, nil, {{label = L("boss.title"), visual = {icon = "album"}, run = function()
            local scroll = card.scroll:GetVerticalScroll()
            UI.ShowBossRecords(panel, not fromSheet, raid.name, function() open(selected, false, scroll) end)
        end}})
    end
    card = showCard(title, "", sections, previous, nil, nil, nil, tabs,
        {host = panel, embedded = not fromSheet, backLabel = supplies and raid and raid.name or L("chronicle.back_overview")})
    if offset then card.scroll:SetVerticalScroll(math.min(offset, card.scroll:GetVerticalScrollRange())) end
    card.refreshRaids = function() open(selected, supplies, card.scroll:GetVerticalScroll()) end
end

function UI.RefreshRaids()
    if InCombatLockdown() then return end
    UI.RenderCompactRaids()
    if not UI.ChronicleVisible() then return end
    local frame = UI.chronicle
    local page = frame.album:IsShown() and frame.album.panel.page or frame.page
    if page and page:IsVisible() and page.refreshRaids then page.refreshRaids() end
end
