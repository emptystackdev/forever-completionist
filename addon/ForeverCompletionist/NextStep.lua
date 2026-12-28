local _, KH = ...
local L = KH.Locale.Text
local NextStep = {}
KH.NextStep = NextStep

-- The same contacts can offer an optional introduction and, much later,
-- a return trip. Only the matching tablet delivery unlocks the latter.
local payments = {[3518] = 3562, [3541] = 3563, [3542] = 3564, [3561] = 3565}
local deliveries = {}
for delivery, payment in pairs(payments) do deliveries[payment] = delivery end

function NextStep.JedigaHint(q)
    if q.status == "done" or q.status == "excluded" then return end
    if q.breadcrumb == 3517 then return L("quest.jediga_intro") end
    if q.id == 3517 then return L("quest.jediga_tablets") end
    if payments[q.id] then
        local title = KH.Adapter.QuestTitle(payments[q.id])
        if title then return L("quest.jediga_delivery", title) end
    elseif deliveries[q.id] and q.status == "blocked" and q.reason == "NO_PREQUESTSINGLE" then
        local title = KH.Adapter.QuestTitle(deliveries[q.id])
        if title then
            return L(q.id == 3565 and "quest.jediga_payment" or "quest.jediga_contact", title)
        end
    end
end

function NextStep.RequiredQuest(step, title)
    local name = title or step.name
    if step.status == "active" then
        if step.id == 3517 then return L("next.jediga_tablets") end
        if payments[step.id] then
            local where = KH.Adapter.QuestFinish(step)[1]
            if where then return L("next.jediga_delivery", name, where) end
        end
        return L("next.in_log", name)
    end
    if step.status == "available" or step.status == "ready" then
        local ready = step.status == "ready"
        local where = ready and KH.Adapter.QuestFinish(step) or KH.Adapter.QuestStart(step, false)
        if #where == 1 then
            return L(ready and "next.turn_in_previous" or "next.pick_up_previous", name, where[1])
        end
        return L(ready and "next.turn_in_named" or "next.pick_up_named", name)
    end
end

function NextStep.Quest(q, detail, snapshot)
    if q.firstTurnIn and q.progressStatus == "done" and q.status == "available" then return end
    if q.status == "ready" and detail.finish[1] then return L("next.turn_in", detail.finish[1]) end
    if q.status == "available" then
        local lore = KH.QuestLore[q.id]
        if lore and lore.maulItem then return L("maul.next", lore.maulMob, lore.maulItem) end
        if lore and lore.pickupGuide then return end
        if detail.start[1] then return L("next.pick_up", detail.start[1]) end
    elseif q.status == "active" then
        local lore = KH.QuestLore[q.id]
        if lore and lore.maulItem and detail.finish[1] then return L("next.turn_in", detail.finish[1]) end
        if lore and lore.firstStop then return L(lore.firstStop.hint) end
        if lore and lore.placement then
            local placement = lore.placement
            local stage, count = KH.Adapter.PlacementStage(placement)
            if stage == "collect" then return L(placement.collect, count, placement.required) end
            if stage then return L(placement[stage]) end
            -- When the client cannot read bags, the card still shows the full instructions.
            return
        end
        local objectives = KH.Adapter.LiveObjectives(q)
        local route = lore and lore.approach
        if route and route.order then
            local done, byIndex = false, {}
            for _, objective in ipairs(objectives) do
                byIndex[objective.index] = objective
                done = done or objective.done
            end
            if not done and route.hint then return L(route.hint) end
            for _, index in ipairs(route.order) do
                local objective = byIndex[index]
                if objective and not objective.done then return objective.text end
            end
        end
        for _, objective in ipairs(objectives) do
            if not objective.done then return objective.text end
        end
        if #objectives == 0 then return detail.goals[1] end
    elseif q.status == "blocked" then
        if q.reason == "LEVEL_TOO_LOW" and q.requiredLevel then return L("next.level", q.requiredLevel) end
        if q.reason == "NO_PREQUESTSINGLE" then
            local path = KH.QuestProgress.PrerequisiteSteps(q, function(id)
                snapshot = snapshot or KH.Adapter.Snapshot()
                return KH.Adapter.CardQuest(id, snapshot)
            end)
            local first = path[1]
            local hint = first and NextStep.RequiredQuest(first)
            if hint then return hint, path end
        elseif q.reason == "NO_PREQUESTGROUP" and detail.prerequisites[1] then
            local required = detail.prerequisites[1].ids
            -- Only suggest a specific quest when there is a single prerequisite.
            if #detail.prerequisites == 1 and #required == 1 then
                local previous = KH.Adapter.CardQuest(required[1])
                if previous then return L("next.prerequisite", previous.name) end
            end
        end
    end
end

function NextStep.Recipe(entry, area)
    if entry.status == "owned" or entry.status == "inactive" then return end
    local count = C_Item and C_Item.GetItemCount or GetItemCount
    if entry.recipe.scroll and count and (count(entry.recipe.scroll, false) or 0) > 0 then
        return L("next.learn_scroll")
    end
    if entry.status == "unknown" then
        if entry.recipe.profession then return L("profession.open", KH.RecipeBook.Name(entry.recipe.profession)) end
        return L("next.open_cooking")
    end
    if entry.recipe.starter then return L("recipes.starter") end
    local sources = KH.Cooking.Sources(entry)
    if entry.bossNPC then
        for _, source in ipairs(sources) do
            if source.kind == "drop" and source.id == entry.bossNPC then
                return L("next.recipe.drop", source.title)
            end
        end
    end
    local chosen, where
    for _, source in ipairs(sources) do
        if not chosen then chosen, where = source, source.points[1] end
        for _, point in ipairs(source.points) do
            if area and point.area == area then chosen, where = source, point; break end
        end
        if area and where and where.area == area then break end
    end
    if chosen then
        local target = chosen.title
        if where then target = target .. " — " .. KH.Adapter.ZoneName(where.area) end
        return L("next.recipe." .. chosen.kind, target)
    end
end

function NextStep.Key(entry)
    if entry.location == "bank" then return L("next.bank", entry.name) end
    if entry.location == "unlocated" then return L("next.check_bank") end
    if entry.location == "unseen" and entry.id == 17191 then
        local complete = C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted
        if complete and complete(7044) then return L("next.celebras_ritual") end
    end
    if entry.location == "unseen" then return L("keys.first." .. entry.id) end
end
