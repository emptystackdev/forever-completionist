local _, KH = ...
local F, UI = KH.Flights, KH.UI
local template = "ForeverCompletionistFlightPinTemplate"
local provider
local Pin = {}

function Pin:OnAcquired(row, x, y)
    self.row = row
    self.Icon:SetTexture(KH.Skin.CollectionIcon("flights"))
    self:SetPosition(x, y)
    self:ApplyCurrentScale()
end

function Pin:OnMouseEnter()
    if self.row then UI.ShowTooltip(self, self.row.name, {F.Label(self.row), F.SourceText(self.row)}) end
end

function Pin:OnMouseLeave()
    if UI.tooltip and UI.tooltip:IsOwned(self) then UI.HideTooltip() end
end

function Pin:OnReleased()
    self:OnMouseLeave()
    self.row = nil
end

function Pin:OnClick(button)
    if self.row and button == "LeftButton" and not InCombatLockdown() then
        self:OnMouseLeave()
        UI.OpenCollectionEntry(UI.collections.flights, self.row)
    end
end

function Pin:CheckMouseButtonPassthrough(...)
    if not self.passthrough and not InCombatLockdown() and MapCanvasPinMixin.CheckMouseButtonPassthrough then
        MapCanvasPinMixin.CheckMouseButtonPassthrough(self, ...)
        self.passthrough = true
    end
end

function ForeverCompletionistInitializeFlightPin(frame)
    Mixin(frame, MapCanvasPinMixin, Pin)
    frame:UseFrameLevelType("PIN_FRAME_LEVEL_AREA_POI")
    frame:SetIgnoreGlobalPinScale(true)
    frame:SetScalingLimits(1, 1, 1)
end

-- Opt in separately from book markers. Never paint unchecked points as missing.
local function createProvider()
    provider = CreateFromMixins(MapCanvasDataProviderMixin)
    function provider:RemoveAllData()
        self:GetMap():RemoveAllPinsByTemplate(template)
    end
    function provider:RefreshAllData()
        self:RemoveAllData()
        local canvas = self:GetMap()
        local map = canvas:GetMapID()
        if not map or KH.settings.flightPins ~= true then return end
        local rows = F.List(nil, true)
        for _, row in ipairs(rows) do
            if row.map == map or row.continent == map then
                local point = F.Point(row.id)
                if point then
                    local x, y = KH.Books.PinPosition(point, map)
                    if x then canvas:AcquirePin(template, row, x, y) end
                end
            end
        end
    end
    provider.OnMapChanged = provider.RefreshAllData
    WorldMapFrame:AddDataProvider(provider)
end

function F.RefreshMap()
    if not provider and KH.settings.flightPins == true and not InCombatLockdown()
        and WorldMapFrame and MapCanvasPinMixin and MapCanvasDataProviderMixin then
        createProvider()
    end
    if provider and WorldMapFrame:IsShown() then provider:RefreshAllData() end
end
