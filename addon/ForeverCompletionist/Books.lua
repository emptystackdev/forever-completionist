local _, KH = ...
local data = KH.LibraryData
local Books = {}
KH.Books = Books

local turnedIn, bookQuests = {}, {}
for _, book in ipairs(data.books) do bookQuests[book.quest] = true end

function Books.NoteTurnIn(questID)
    if bookQuests[questID] then turnedIn[questID] = true end
end

function Books.Status(book)
    local completed = C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted
    local flag = completed and completed(book.quest)
    if turnedIn[book.quest] or flag == true then return "delivered" end
    local countItems = C_Item and C_Item.GetItemCount
    local count = countItems and countItems(book.item, true)
    if count and count > 0 then return "held" end
    if flag == false and count == 0 then return "missing" end
    return "unknown"
end

function Books.Name(book)
    local name = C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(book.item)
    return name or book.title
end

function Books.ZoneName(map)
    local info = C_Map and C_Map.GetMapInfo and C_Map.GetMapInfo(map)
    return (info and info.name) or (data.zones[map] and data.zones[map].name) or tostring(map)
end

function Books.Recipient(book, faction)
    local recipients = book.late and data.recipients.late or data.recipients.librarian
    return recipients[faction]
end

local function isInZone(book, map)
    for _, spot in ipairs(book.spots) do
        if spot.map == map then return true end
    end
    return false
end

function Books.List(filter, map, query)
    local rows, delivered, held = {}, 0, 0
    query = string.lower((query or ""):match("^%s*(.-)%s*$"))
    for _, book in ipairs(data.books) do
        local status = Books.Status(book)
        if status == "delivered" then delivered = delivered + 1
        elseif status == "held" then held = held + 1 end
        local include = filter == "all"
            or (filter == "missing" and (status == "missing" or status == "unknown"))
            or (filter == "zone" and isInZone(book, map))
        if include then
            local name = Books.Name(book)
            if query == "" or tostring(book.item) == query or name:lower():find(query, 1, true)
                or book.title:lower():find(query, 1, true) then
                local zone = Books.ZoneName(filter == "zone" and map or book.spots[1].map)
                rows[#rows + 1] = {book = book, name = name, status = status, zone = zone}
            end
        end
    end
    table.sort(rows, function(a, b)
        if a.zone ~= b.zone then return a.zone < b.zone end
        if a.name ~= b.name then return a.name < b.name end
        return a.book.item < b.book.item
    end)
    return rows, delivered, held, #data.books
end

function Books.PinPosition(spot, map)
    if spot.uncertain then return end
    local x, y = spot.x / 100, spot.y / 100
    if spot.map == map then return x, y end
    local zone = data.zones[spot.map]
    if (spot.continent or (zone and zone.continent)) ~= map or not (C_Map and C_Map.GetMapRectOnMap) then return end
    local left, right, top, bottom = C_Map.GetMapRectOnMap(spot.map, map)
    if left and right and top and bottom and right > left and bottom > top then
        return left + (right - left) * x, top + (bottom - top) * y
    end
end
