local _, KH = ...
local Book, L = KH.RecipeBook, KH.Locale.Text
local Tips = {}
KH.RecipeTooltip = Tips

local active, listener, panel
local shown = setmetatable({}, {__mode = "k"})
local function hide(tooltip)
    if active == tooltip then
        active = nil
        if listener then listener:UnregisterEvent("MODIFIER_STATE_CHANGED") end
        if panel then panel:Hide() end
    end
    shown[tooltip] = nil
end

function Tips.Update()
    if panel then panel:Hide() end
    local entry = active and shown[active]
    if not entry or KH.settings.recipeTooltips == false or not IsShiftKeyDown or not IsShiftKeyDown()
        or not active:IsShown() or InCombatLockdown() then return end
    if not panel then
        panel = CreateFrame("GameTooltip", "ForeverCompletionistRecipeAlts", UIParent, "GameTooltipTemplate")
        panel:SetClampedToScreen(true)
    end
    panel:SetOwner(active, "ANCHOR_NONE")
    panel:ClearAllPoints()
    panel:SetPoint("TOPLEFT", active, "BOTTOMLEFT", 0, -3)
    panel:ClearLines()
    panel:AddLine(L("profession.knownBy"), 1, .81, .37)
    for i, name in ipairs(entry.names) do
        if i > 12 then panel:AddLine("+" .. (#entry.names - 12)); break end
        panel:AddLine(name, .53, .88, .53)
    end
    panel:Show()
end

local function item(tooltip, data)
    local id = data and data.id
    if issecretvalue and issecretvalue(id) then return end
    if not id and tooltip.GetItem then
        local _, link = tooltip:GetItem()
        if type(link) == "string" and not (issecretvalue and issecretvalue(link)) then
            id = tonumber(link:match("item:(%d+)"))
        end
    end
    return id
end

function Tips.Add(tooltip, data)
    -- Avoid hidden scanners, recipe product scans and other addons' private tips.
    if not KH.settings or KH.settings.recipeTooltips == false or not tooltip
        or (tooltip ~= GameTooltip and tooltip ~= ItemRefTooltip)
        or (tooltip.IsForbidden and tooltip:IsForbidden()) then return end
    local id = Book.ForScroll(item(tooltip, data))
    if not id then hide(tooltip); return end
    if shown[tooltip] and shown[tooltip].id == id then return end
    hide(tooltip)
    local recipe = Book.Lookup(id)
    local prof = recipe.profession or 185
    local status = Book.Status(id, recipe)
    local owned, total, checked = Book.Count(prof)
    local text = "FC  ·  " .. Book.Name(prof)
    if checked > 0 then
        text = text .. ("  %d/%d (%d%%)"):format(owned, total, math.floor(100 * owned / total))
    end
    local color = status == "owned" and "|cff78df85" or status == "missing" and "|cffffc456" or "|cffbcbcbc"
    local label = status == "unknown" and L("profession.unknown") or L("recipes.status." .. status)
    tooltip:AddDoubleLine(text, color .. label .. "|r", 1, .82, .44, 1, 1, 1)
    local names = Book.Alts(id)
    shown[tooltip] = {id = id, names = names}
    if #names > 0 then
        tooltip:AddLine(L("profession.shift", #names), .84, .77, .63)
        active = tooltip
        if listener then listener:RegisterEvent("MODIFIER_STATE_CHANGED") end
        Tips.Update()
    end
end

function Tips.Install()
    if listener then return end
    local modern = TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall
        and Enum and Enum.TooltipDataType and Enum.TooltipDataType.Item
    if not GameTooltip and not ItemRefTooltip then return end
    listener = CreateFrame("Frame")
    listener:SetScript("OnEvent", Tips.Update)
    local function attach(tt)
        if not tt or not tt.HookScript then return end
        pcall(tt.HookScript, tt, "OnTooltipCleared", hide)
        tt:HookScript("OnHide", hide)
        tt:HookScript("OnShow", function(self)
            if active == self then Tips.Update() end
        end)
        if not modern then tt:HookScript("OnTooltipSetItem", function(self) Tips.Add(self) end) end
    end
    attach(GameTooltip)
    attach(ItemRefTooltip)
    if modern then TooltipDataProcessor.AddTooltipPostCall(modern, Tips.Add) end
end
