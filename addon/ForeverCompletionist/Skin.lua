local addonName, KH = ...
local Skin = {}
KH.Skin = Skin

local ICON_ATLAS = "Interface\\AddOns\\" .. addonName .. "\\Media\\Icons.tga"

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
    zone = 0, overall = 1, quests = 2, books = 3,
    pin = 4, report = 5, ready = 6, available = 7,
    active = 8, done = 9, blocked = 10, dungeon = 11, held = 12, companions = 13, mounts = 14, search = 15,
}
local iconColors = {
    pin = palette.gold, ready = {.50, .90, .60}, available = palette.gold,
    active = palette.ivory, done = {.45, .81, .45}, held = palette.ivory,
}

function Skin.SetIcon(texture, key, selected)
    local cell = iconCells[key] or iconCells.quests
    local column, row = cell % 4, math.floor(cell / 4)
    texture:SetTexture(ICON_ATLAS)
    -- Sample inside each cell's transparent padding.
    texture:SetTexCoord((column * 32 + 2) / 128, (column * 32 + 30) / 128,
        (row * 32 + 2) / 128, (row * 32 + 30) / 128)
    texture:SetVertexColor(unpack(selected and palette.gold or iconColors[key] or palette.muted))
end

Skin.buttonThemes = {
    standard = {fill = palette.row, border = palette.brass, text = palette.ivory,
        highlight = palette.gold, disabled = palette.muted},
    primary = {fill = {.289, .188, .088}, border = palette.amber, text = palette.ivory,
        highlight = palette.gold, disabled = palette.muted},
    action = {text = palette.ivory, highlight = palette.gold, disabled = palette.muted},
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

function Skin.Button(button, style)
    local theme = Skin.buttonThemes[style or "standard"]
    if theme and theme.fill then
        square(button, "BACKGROUND", theme.border, 1, -2):SetAllPoints()
        local fill = square(button, "BACKGROUND", theme.fill, 1, -1)
        fill:SetPoint("TOPLEFT", 1, -1)
        fill:SetPoint("BOTTOMRIGHT", -1, 1)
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
    square(row, "BACKGROUND", palette.row, .52):SetAllPoints()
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
    square(row, "BACKGROUND", palette.row, .65, -1):SetAllPoints()
    local rule = square(row, "ARTWORK", palette.brass, .55)
    rule:SetPoint("BOTTOMLEFT")
    rule:SetPoint("BOTTOMRIGHT")
    rule:SetHeight(1)
end

function Skin.CardPanel(panel)
    local fill = square(panel, "BACKGROUND", palette.header, .86, -2)
    fill:SetAllPoints()
    local trim = square(panel, "ARTWORK", palette.amber)
    trim:SetPoint("TOPLEFT")
    trim:SetPoint("BOTTOMLEFT")
    trim:SetWidth(3)
    return fill, trim
end

function Skin.Bar(bar)
    bar:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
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

    local marker = CreateFrame("Frame", nil, bar)
    marker:SetSize(7, 4)
    for i = 0, 3 do
        local line = square(marker, "OVERLAY", palette.gold)
        line:SetPoint("TOP", 0, -i)
        line:SetSize(7 - 2 * i, 1)
    end
    marker:Hide()
    bar.nextMark = marker
    return bar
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
