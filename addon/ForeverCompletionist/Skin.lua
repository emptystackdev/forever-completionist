local addonName, KH = ...
local Skin = {}
KH.Skin = Skin

local ICON_ATLAS = "Interface\\AddOns\\" .. addonName .. "\\Media\\Icons.tga"
local FACTION_BANNER = "Interface\\AddOns\\" .. addonName .. "\\Media\\Reputations.tga"
local CHRONICLE_ICONS = "Interface\\AddOns\\" .. addonName .. "\\Media\\Chronicle.tga"

local FONT_DIR = "Interface\\AddOns\\" .. addonName .. "\\Fonts\\"

local polishLetters = {"Ą","ą","Ć","ć","Ę","ę","Ń","ń","Ś","ś","Ź","ź","Ż","ż"}
function Skin.FontPath(content)
    local locale = KH.Locale.Current()
    local polish = FONT_DIR .. "FacultyGlyphic-Regular.ttf"
    if locale == "plPL" then return polish end
    if locale == "enUS" then
        -- Some lore chapters still fall back to Polish in the English reader.
        if content and content:find("[\196\197]") then
            for _, letter in ipairs(polishLetters) do
                if content:find(letter, 1, true) then return polish end
            end
        end
        return STANDARD_TEXT_FONT or GameFontNormal:GetFont()
    end
    return FONT_DIR .. "NotoSerif-Regular.ttf"
end

local palette = {
    ground = {.067, .053, .042},
    inset = {.044, .035, .028},
    row = {.119, .090, .061},
    header = {.193, .133, .077},
    brass = {.390, .279, .145},
    amber = {.746, .540, .285},
    gold = {.993, .798, .468},
    ivory = {.962, .918, .846},
    muted = {.747, .677, .566},
}

-- Zero-based cells in the 4 × 4 atlas drawn by addon/build_icons.py.
local iconCells = {
    zone = 0, overall = 1, quests = 2, books = 3, stories = 3,
    pin = 4, report = 5, ready = 6, available = 7, info = 7,
    active = 8, done = 9, blocked = 10, dungeon = 11, held = 12, companions = 13, mounts = 14, search = 15,
}
local iconColors = {
    pin = palette.gold, ready = {.50, .90, .60}, available = palette.gold,
    active = palette.ivory, done = {.45, .81, .45}, held = palette.ivory,
}

local chronicleCells = {album = 0, character = 1, characters = 2, statistics = 3, achievements = 4, professions = 5}

function Skin.SetIcon(texture, key, selected)
    local index = chronicleCells[key]
    if index then
        local x, y = index % 4 * 32, math.floor(index / 4) * 32
        texture:SetTexture(CHRONICLE_ICONS)
        texture:SetTexCoord((x + 2) / 128, (x + 30) / 128, (y + 2) / 64, (y + 30) / 64)
        texture:SetVertexColor(unpack(selected and palette.gold or palette.muted))
        return
    end
    if key == "sets" then
        texture:SetTexture(Skin.CollectionIcon("sets"))
        texture:SetTexCoord(.07, .93, .07, .93)
        return
    end
    if key == "raids" then
        texture:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcon_8")
        texture:SetTexCoord(0, 1, 0, 1)
        texture:SetVertexColor(unpack(selected and palette.gold or palette.ivory))
        return
    end
    if key == "reputations" then
        texture:SetTexture(FACTION_BANNER)
        texture:SetTexCoord(2 / 32, 30 / 32, 2 / 32, 30 / 32)
        texture:SetVertexColor(unpack(selected and palette.gold or palette.muted))
        return
    end
    local cell = iconCells[key] or iconCells.quests
    local column, row = cell % 4, math.floor(cell / 4)
    texture:SetTexture(ICON_ATLAS)
    -- Sample inside each cell's transparent padding.
    local top, bottom = (row * 32 + 2) / 128, (row * 32 + 30) / 128
    -- Flip the circled exclamation mark to get a dotted i.
    if key == "info" then top, bottom = bottom, top end
    texture:SetTexCoord((column * 32 + 2) / 128, (column * 32 + 30) / 128, top, bottom)
    texture:SetVertexColor(unpack(selected and palette.gold or iconColors[key] or palette.muted))
end

Skin.buttonThemes = {
    section = {fill = palette.row, border = palette.brass, text = palette.ivory,
        highlight = palette.gold, disabled = palette.gold},
    standard = {fill = palette.row, border = palette.brass, text = palette.ivory,
        highlight = palette.gold, disabled = palette.muted},
    primary = {fill = {.289, .188, .088}, border = palette.amber, text = palette.ivory,
        highlight = palette.gold, disabled = palette.muted},
    action = {text = palette.ivory, highlight = palette.gold, disabled = palette.muted},
    strip = {text = palette.ivory, highlight = palette.gold, disabled = palette.muted},
    quiet = {text = palette.muted, highlight = palette.gold, disabled = palette.brass},
    tab = {text = palette.muted, highlight = palette.gold, disabled = palette.gold},
}

local function square(parent, layer, color, alpha, sublevel)
    local texture = parent:CreateTexture(nil, layer, nil, sublevel)
    texture:SetColorTexture(color[1], color[2], color[3], alpha or 1)
    return texture
end

local function blend(parent, layer, direction, first, last, sublevel)
    local texture = square(parent, layer, first, 1, sublevel)
    if type(texture.SetGradient) == "function" and type(CreateColor) == "function" then
        texture:SetColorTexture(1, 1, 1, 1)
        texture:SetGradient(direction, CreateColor(first[1], first[2], first[3], 1),
            CreateColor(last[1], last[2], last[3], 1))
    end
    return texture
end

local collectionIcons = {
    rares = "Ability_Hunter_SniperShot",
    flights = "Ability_Mount_Wyvern_01",
    weapons = "INV_Axe_04",
    sets = "INV_Chest_Chain_03",
    exploration = "INV_Misc_Map_01",
    books = "INV_Misc_Book_09", companions = "INV_Box_PetCarrier_01", mounts = "Ability_Mount_RidingHorse",
    toys = "INV_Misc_Toy_02", recipes = "INV_Misc_Food_15", tabards = "INV_Shirt_GuildTabard_01", keys = "INV_Misc_Key_14",
}

-- Resolve artwork only for a visible row. Don't scan tooltips or wait for item data.
function Skin.CollectionIcon(view, entry)
    if view == "flights" then
        local zone = entry and entry.map and KH.Explorer.IconForMap(entry.map)
        if zone then return zone end
        local faction = entry and entry.faction or (UnitFactionGroup and UnitFactionGroup("player"))
        if faction == "Alliance" then
            return "Interface\\Icons\\Ability_Mount_Gryphon_01"
        end
    end
    if entry then
        local icon = entry.icon
        local item = entry.recipe and entry.recipe.output or entry.book and entry.book.item or entry.item
        if not icon and item then
            local lookup = (C_Item and C_Item.GetItemIconByID) or GetItemIcon
            local instant = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
            icon = lookup and lookup(item)
            if not icon and instant then icon = select(5, instant(item)) end
        end
        if icon and icon ~= 0 and icon ~= "" then return icon end
        if entry.recipe and entry.recipe.profession then
            return (C_Spell and C_Spell.GetSpellTexture and C_Spell.GetSpellTexture(entry.id))
                or KH.RecipeBook.Icon(entry.recipe.profession)
        end
    end
    return "Interface\\Icons\\" .. (collectionIcons[view] or "INV_Misc_QuestionMark")
end

local ART = "Interface\\AchievementFrame\\UI-Achievement-"

local function art(parent, key, width, height, x, y, layer)
    local region = parent:CreateTexture(nil, layer or "ARTWORK")
    region:SetTexture(ART .. key)
    region:SetSize(width, height)
    region:SetPoint("TOPLEFT", x, y)
    return region
end

function Skin.Badge(parent, x, y, size)
    local shield = art(parent, "Shields", size, size, x, y)
    shield:SetTexCoord(0, .5, 0, .5)
    return shield
end

function Skin.Band(parent, file, tint, anchor, alpha)
    local texture = parent:CreateTexture(nil, "BACKGROUND", nil, 1)
    texture:SetAllPoints(anchor or parent)
    texture:SetTexture(ART .. file)
    texture:SetTexCoord(.03, .97, .08, .89)
    texture:SetVertexColor(tint, tint, tint, alpha or 1)
    return texture
end

function Skin.ListStrip(parent, tint)
    local strip = Skin.Band(parent, "Category-Background", tint)
    -- Trim the transparent vertical padding around the native category artwork.
    strip:SetTexCoord(0, .664, .12, .88)
    return strip
end

function Skin.Edge(parent, path, size)
    local border = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    border:SetAllPoints()
    border:SetBackdrop({edgeFile = path, edgeSize = size})
    border:EnableMouse(false)
    return border
end

function Skin.IconRim(parent, x, y, size)
    local rim = art(parent, "IconFrame", size, size, x, y, "OVERLAY")
    rim:SetTexCoord(0, .5625, 0, .5625)
    return rim
end

function Skin.FramedIcon(parent, x, y, size)
    local inner = math.floor(size * .72)
    local inset = math.floor((size - inner) / 2)
    local icon = parent:CreateTexture(nil, "ARTWORK")
    icon:SetPoint("TOPLEFT", x + inset, y - inset)
    icon:SetSize(inner, inner)
    return icon, Skin.IconRim(parent, x, y, size)
end

function Skin.SmallMeter(parent, x, y, w, h)
    local meter = CreateFrame("StatusBar", nil, parent)
    meter:SetPoint("TOPLEFT", x, y)
    meter:SetSize(w, h)
    Skin.Bar(meter)
    meter:SetMinMaxValues(0, 1)
    return meter
end

function Skin.JournalFrame(frame, texturedHeader)
    frame.wood = Skin.Edge(frame, ART .. "WoodBorder", 14)
    if not texturedHeader then return end
    Skin.Band(frame, "Parchment-Horizontal", .30, frame.headerFill, .48)
end

function Skin.PlayerPortrait(parent, x, y, size)
    local face = parent:CreateTexture(nil, "ARTWORK")
    face:SetPoint("TOPLEFT", x, y)
    face:SetSize(size, size)
    local function refresh()
        if SetPortraitTexture and (not UnitExists or UnitExists("player")) then
            SetPortraitTexture(face, "player")
        elseif UnitClass then
            local _, class = UnitClass("player")
            if class then face:SetTexture("Interface\\Icons\\ClassIcon_" .. class) end
        end
    end
    -- The compact window can already be visible before the player model is ready.
    parent:RegisterEvent("PLAYER_ENTERING_WORLD")
    parent:RegisterUnitEvent("UNIT_PORTRAIT_UPDATE", "player")
    parent:HookScript("OnEvent", function(_, event, unit)
        if event == "PLAYER_ENTERING_WORLD" or (event == "UNIT_PORTRAIT_UPDATE" and unit == "player") then
            refresh()
        end
    end)
    parent:HookScript("OnShow", refresh)
    refresh()
    return face
end

-- A consistent chevron independent of the width and weight of the localized font.
function Skin.RightArrow(parent, inset)
    local arrow = CreateFrame("Frame", nil, parent)
    arrow:SetSize(9, 14)
    arrow:SetPoint("RIGHT", -inset, 0)
    arrow:EnableMouse(false)
    for i = 0, 6 do
        for _, edge in ipairs({"TOPLEFT", "BOTTOMLEFT"}) do
            local line = square(arrow, "OVERLAY", palette.gold)
            line:SetSize(3, 1)
            line:SetPoint(edge, i, edge == "TOPLEFT" and -i or i)
        end
    end
    return arrow
end

function Skin.DownArrow(parent, up)
    local marker = CreateFrame("Frame", nil, parent)
    marker:SetSize(7, 4)
    for i = 0, 3 do
        local line = square(marker, "OVERLAY", palette.gold)
        line:SetPoint("TOP", 0, up and i - 3 or -i)
        line:SetSize(7 - 2 * i, 1)
    end
    return marker
end

local function compactStrip(button, layer)
    local strip = button:CreateTexture(nil, layer)
    strip:SetAllPoints()
    strip:SetTexture(ART .. "Category-Background")
    -- Crop the transparent padding equally for the normal and hover states.
    strip:SetTexCoord(.026, .638, .14, .77)
    return strip
end

function Skin.Button(button, style)
    local theme = Skin.buttonThemes[style or "standard"]
    if style == "strip" then
        compactStrip(button, "BACKGROUND"):SetVertexColor(.82, .82, .82)
        local hover = compactStrip(button, "HIGHLIGHT")
        hover:SetVertexColor(1, .84, .56, .64)
        button:SetHighlightTexture(hover)
        return
    end
    if theme and theme.fill then
        blend(button, "BACKGROUND", "VERTICAL", palette.brass, theme.border, -2):SetAllPoints()
        local fill = blend(button, "BACKGROUND", "VERTICAL", palette.inset, theme.fill, -1)
        fill:SetPoint("TOPLEFT", 1, -1)
        fill:SetPoint("BOTTOMRIGHT", -1, 1)
        local highlight = square(button, "BACKGROUND", palette.gold, .13)
        highlight:SetPoint("TOPLEFT", 1, -1)
        highlight:SetPoint("TOPRIGHT", -1, -1)
        highlight:SetHeight(1)
    end
    local hover = square(button, "HIGHLIGHT", palette.gold, .12)
    hover:SetAllPoints()
    button:SetHighlightTexture(hover)
end

function Skin.Field(field)
    square(field, "BACKGROUND", palette.brass, 1, -2):SetAllPoints()
    local fill = square(field, "BACKGROUND", palette.inset, 1, -1)
    fill:SetPoint("TOPLEFT", 1, -1)
    fill:SetPoint("BOTTOMRIGHT", -1, 1)
end

function Skin.ListRow(row)
    Skin.Button(row, "subtle")
    -- Leave names on a dark field. The lit left edge anchors the status or item icon.
    blend(row, "BACKGROUND", "HORIZONTAL", palette.row, palette.ground, -1):SetAllPoints()
    Skin.Band(row, "Parchment-Horizontal", .22, nil, .36)
    local edge = square(row, "ARTWORK", palette.brass, .40)
    edge:SetPoint("BOTTOMLEFT", 0, 0)
    edge:SetPoint("BOTTOMRIGHT", 0, 0)
    edge:SetHeight(1)
end

function Skin.Frame(name, parent, headerHeight)
    local f = CreateFrame("Frame", name, parent)
    headerHeight = headerHeight or 70
    local rim = blend(f, "BACKGROUND", "VERTICAL", palette.brass, palette.amber, -4)
    rim:SetAllPoints()
    local bevel = square(f, "BACKGROUND", palette.inset, 1, -3)
    bevel:SetPoint("TOPLEFT", 1, -1)
    bevel:SetPoint("BOTTOMRIGHT", -1, 1)
    local ground = square(f, "BACKGROUND", palette.ground, 1, -2)
    ground:SetPoint("TOPLEFT", 3, -3)
    ground:SetPoint("BOTTOMRIGHT", -3, 3)
    f.headerFill = blend(f, "BACKGROUND", "HORIZONTAL", palette.header, palette.ground, -1)
    f.headerFill:SetPoint("TOPLEFT", 3, -3)
    f.headerFill:SetPoint("TOPRIGHT", -3, -3)
    f.headerRule = square(f, "ARTWORK", palette.brass, .85)
    f.headerRule:SetHeight(1)
    Skin.HeaderHeight(f, headerHeight)
    local trim = blend(f, "ARTWORK", "VERTICAL", palette.brass, palette.gold)
    trim:SetPoint("TOPLEFT", 3, -11)
    trim:SetSize(2, 37)
    local shine = blend(f, "ARTWORK", "HORIZONTAL", palette.gold, palette.brass)
    shine:SetPoint("TOPLEFT", 1, -1)
    shine:SetSize(97, 1)

    f.TitleText = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    f.TitleText:SetFont(Skin.FontPath(), 21, "")
    f.TitleText:SetPoint("TOPLEFT", 36, -21)
    f.TitleText:SetPoint("TOPRIGHT", -49, -21)
    f.TitleText:SetJustifyH("LEFT")
    f.TitleText:SetWordWrap(false)
    f.TitleText:SetHeight(27)
    f.TitleText:SetTextColor(unpack(palette.gold))

    local close = CreateFrame("Button", nil, f)
    close:SetSize(24, 24)
    close:SetPoint("TOPRIGHT", -15, -17)
    Skin.Button(close, "subtle")
    local caption = close:CreateFontString(nil, "OVERLAY")
    caption:SetFont(Skin.FontPath(), 18, "")
    caption:SetPoint("CENTER")
    caption:SetTextColor(unpack(palette.ivory))
    caption:SetText("×")
    close:SetScript("OnClick", function() f:Hide() end)
    f.CloseButton = close
    return f
end

function Skin.DraggableHeader(frame, positionKey)
    local drag = CreateFrame("Frame", nil, frame)
    drag:SetPoint("TOPLEFT", 5, -5)
    drag:SetPoint("TOPRIGHT", -48, -5)
    drag:SetHeight(52)
    drag:EnableMouse(true)
    drag:RegisterForDrag("LeftButton")
    frame.dragHandle = drag

    local moving = false
    local function stopMoving()
        if not moving then return end
        moving = false
        frame:StopMovingOrSizing()
        frame:SetUserPlaced(false)
        local point, _, relativePoint, x, y = frame:GetPoint(1)
        KH.settings[positionKey] = {point = point, relativePoint = relativePoint, x = x or 0, y = y or 0}
    end
    drag:SetScript("OnDragStart", function()
        frame:StartMoving()
        moving = true
    end)
    drag:SetScript("OnDragStop", stopMoving)
    frame:HookScript("OnHide", stopMoving)
end

function Skin.HeaderHeight(frame, height)
    frame.headerFill:SetHeight(height - 3)
    frame.headerRule:ClearAllPoints()
    frame.headerRule:SetPoint("TOPLEFT", 3, -height)
    frame.headerRule:SetPoint("TOPRIGHT", -3, -height)
end

function Skin.Page(page)
    square(page, "BACKGROUND", palette.brass, .60, -2):SetAllPoints()
    local ground = blend(page, "BACKGROUND", "VERTICAL", palette.inset, palette.ground, -1)
    ground:SetPoint("TOPLEFT", 1, -1)
    ground:SetPoint("BOTTOMRIGHT", -1, 1)
end

function Skin.CardAction(row)
    blend(row, "BACKGROUND", "HORIZONTAL", palette.row, palette.ground, -1):SetAllPoints()
    local rule = square(row, "ARTWORK", palette.brass, .55)
    rule:SetPoint("BOTTOMLEFT")
    rule:SetPoint("BOTTOMRIGHT")
    rule:SetHeight(1)
end

-- Decorative only. Keep the spare cell out of selection, progress and alerts.
function Skin.CollectionPlaceholder(parent, left, gap, menu)
    local tile = CreateFrame("Frame", nil, parent)
    tile:SetPoint("TOPLEFT", left, "TOPRIGHT", gap, 0)
    tile:SetSize(left:GetWidth(), left:GetHeight())
    if menu then Skin.Field(tile) else Skin.CardAction(tile) end
    local icon = Skin.FramedIcon(tile, menu and 2 or 3, menu and -2 or -1, menu and 40 or 30)
    icon:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")
    icon:SetTexCoord(.07, .93, .07, .93)
    icon:SetVertexColor(.58, .54, .48)
    local caption = tile:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    caption:SetPoint("LEFT", menu and 44 or 40, 0)
    caption:SetFont(Skin.FontPath(), menu and 12 or 13, "")
    Skin.Label(caption, "GameFontDisableSmall")
    caption:SetText(KH.Locale.Text("collections.soon"))
    tile.caption = caption
    return tile
end

function Skin.SectionAccent(frame)
    local accent = blend(frame, "ARTWORK", "VERTICAL", palette.brass, palette.gold)
    accent:SetPoint("TOPLEFT", -8, -1)
    accent:SetSize(2, 13)
    return accent
end

function Skin.CardPanel(panel)
    local fill = square(panel, "BACKGROUND", palette.header, .86, -2)
    fill:SetAllPoints()
    local trim = square(panel, "ARTWORK", palette.amber)
    trim:SetPoint("TOPLEFT")
    trim:SetPoint("BOTTOMLEFT")
    trim:SetWidth(3)
    return fill, trim, Skin.Band(panel, "Parchment-Horizontal", .28, nil, .40)
end

function Skin.MedalGlint(parent, x, y, w, h)
    local texture = parent:CreateTexture(nil, "OVERLAY")
    texture:SetTexture("Interface\\AddOns\\" .. addonName .. "\\Media\\Medals.tga")
    texture:SetPoint("TOPLEFT", x, y)
    texture:SetSize(w, h)
    texture:SetBlendMode("ADD")
    return texture
end

function Skin.AchievementFrame(frame)
    -- Inset the bright edge so the wood corners stay visible on dark scenery.
    Skin.JournalFrame(frame)
    local function inset(texture, n)
        texture:SetPoint("TOPLEFT", n, -n)
        texture:SetPoint("BOTTOMRIGHT", -n, n)
        return texture
    end
    square(frame, "BACKGROUND", palette.inset, 1, -7):SetAllPoints()
    frame.rim = inset(blend(frame, "BACKGROUND", "VERTICAL", palette.amber, palette.gold, -6), 4)
    -- The opaque inset above this layer keeps the pulse off the text and parchment.
    frame.rimLight = inset(square(frame, "BACKGROUND", {1, .93, .66}, 1, -5), 4)
    inset(square(frame, "BACKGROUND", palette.inset, 1, -4), 6)
    inset(square(frame, "BACKGROUND", palette.brass, 1, -3), 8)
    local paper = inset(blend(frame, "BACKGROUND", "HORIZONTAL", palette.header, palette.ground, -2), 9)
    Skin.Band(frame, "Parchment-Horizontal", .33, paper, .50)
end

function Skin.Bar(bar)
    bar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
    local rim = square(bar, "BACKGROUND", palette.amber, 1, -2)
    rim:SetPoint("TOPLEFT", -1, 1)
    rim:SetPoint("BOTTOMRIGHT", 1, -1)
    square(bar, "BACKGROUND", palette.inset, 1, -1):SetAllPoints()
end

function Skin.Progress(bar, complete)
    if complete then bar:SetStatusBarColor(.251, .483, .318)
    else bar:SetStatusBarColor(.730, .490, .200) end
end

function Skin.ChronicleMeter(parent, x, y, width, height)
    local bar = CreateFrame("StatusBar", nil, parent)
    bar:SetPoint("TOPLEFT", x, y)
    bar:SetSize(width, height)
    bar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
    bar:SetMinMaxValues(0, 1)
    local rim = blend(bar, "BACKGROUND", "VERTICAL", palette.brass, palette.amber, -3)
    rim:SetPoint("TOPLEFT", -2, 2)
    rim:SetPoint("BOTTOMRIGHT", 2, -2)
    local lip = square(bar, "BACKGROUND", palette.ground, 1, -2)
    lip:SetPoint("TOPLEFT", -1, 1)
    lip:SetPoint("BOTTOMRIGHT", 1, -1)
    blend(bar, "BACKGROUND", "VERTICAL", palette.row, palette.inset, -1):SetAllPoints()

    -- Keep the face of the meter open; quarter marks only cut into its lower edge.
    for quarter = 1, 3 do
        local notch = square(bar, "OVERLAY", palette.ivory, .55)
        notch:SetPoint("BOTTOM", bar, "BOTTOMLEFT", bar:GetWidth() * quarter / 4, 0)
        notch:SetSize(1, 3)
    end
    local tip = square(bar, "OVERLAY", palette.gold, .95, 1)
    tip:SetPoint("TOPRIGHT", bar:GetStatusBarTexture(), "TOPRIGHT")
    tip:SetPoint("BOTTOMRIGHT", bar:GetStatusBarTexture(), "BOTTOMRIGHT")
    tip:SetWidth(1)
    tip:Hide()
    bar.tip = tip

    local marker = Skin.DownArrow(bar)
    marker:Hide()
    bar.nextMark = marker
    return bar
end

function Skin.NextMilestone(percent)
    if percent and percent < 100 then return math.min(100, (math.floor(percent / 5) + 1) * 5) end
end

function Skin.SetMeterProgress(meter, percent, nextMilestone)
    local fraction = percent and percent / 100 or 0
    meter:SetValue(fraction)
    if fraction == 1 then meter:SetStatusBarColor(.34, .68, .43)
    else meter:SetStatusBarColor(.91, .61, .22) end
    meter.tip:SetShown(fraction > 0 and fraction < 1)
    meter.nextMark:SetShown(nextMilestone ~= nil)
    if nextMilestone then
        meter.nextMark:ClearAllPoints()
        meter.nextMark:SetPoint("BOTTOM", meter, "TOPLEFT", meter:GetWidth() * nextMilestone / 100, 1)
    end
end

function Skin.Divider(parent, x, y, width)
    local line = square(parent, "ARTWORK", palette.brass, .72)
    line:SetPoint("TOPLEFT", x, y)
    line:SetSize(width, 1)
    return line
end

function Skin.Label(text, font, page)
    local heading = font == "GameFontNormal" or font == "GameFontNormalSmall"
    local color = font == "GameFontDisableSmall" and palette.muted or heading and palette.gold or palette.ivory
    text:SetTextColor(unpack(color))
    text:SetShadowColor(0, 0, 0, page and 0 or .6)
    text:SetShadowOffset(0, -1)
end

function Skin.Selected(button)
    local mark = square(button, "OVERLAY", palette.gold)
    mark:SetPoint("BOTTOM")
    mark:SetWidth(30)
    mark:SetHeight(2)
    return mark
end
