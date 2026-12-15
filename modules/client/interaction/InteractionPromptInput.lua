local Input = {}
local MAX_VISIBLE_ITEMS = 4
local BLOCKED_MENU_CONTROLS = { 172, 173, 241, 242, 14, 15, 16, 17, 261, 262 }

local hold
local menu = {}

function Input:reset()
    hold = nil
    menu.frame = nil
end

local function wheelPressed(control)
    return IsControlJustPressed(0, control) or IsDisabledControlJustPressed(0, control)
end

local function playFeedback(name)
    PlaySoundFrontend(-1, name, "HUD_FRONTEND_DEFAULT_SOUNDSET", true)
end

local function navigate(index, itemCount)
    for _, control in ipairs(BLOCKED_MENU_CONTROLS) do
        DisableControlAction(0, control, true)
    end

    if IsRawKeyPressed(0x26) or wheelPressed(241) then
        return math.max(1, index - 1)
    end
    if IsRawKeyPressed(0x28) or wheelPressed(242) then
        return math.min(itemCount, index + 1)
    end
    return index
end

function Input:selectItem(target, items, inRange)
    local frame = GetFrameCount()
    local index = 1
    if menu.frame and frame <= menu.frame + 1 and menu.target == target then
        for i, item in ipairs(items) do
            if item.id == menu.itemId then
                index = i
                break
            end
        end
    else
        hold = nil
    end

    if inRange and #items > 1 then
        local nextIndex = navigate(index, #items)
        if nextIndex ~= index then playFeedback("NAV_UP_DOWN") end
        index = nextIndex
    end

    local item = items[index]
    if menu.itemId ~= item.id then hold = nil end
    menu.target, menu.frame, menu.itemId = target, frame, item.id

    local first = math.max(1, math.min(index - 1, #items - MAX_VISIBLE_ITEMS + 1))
    local last = math.min(#items, first + MAX_VISIBLE_ITEMS - 1)
    local labels = {}
    for i = first, last do
        labels[#labels + 1] = items[i].label
    end
    return item, labels, index - first + 1
end

local function updateInput(target, label, rawKey, duration, inRange)
    if not inRange then
        hold = nil
        return false
    end

    local pressed = IsRawKeyPressed(rawKey)
    if duration == 0 then
        hold = nil
        return pressed
    end

    local frame = GetFrameCount()
    if hold and (frame > hold.frame + 1 or (pressed and frame ~= hold.frame)
            or hold.target ~= target or hold.label ~= label
            or hold.rawKey ~= rawKey or hold.duration ~= duration) then
        hold = nil
    end
    if not (pressed or IsRawKeyDown(rawKey)) then
        hold = nil
        return false
    end

    local now = GetGameTimer()
    if not hold then
        if not pressed then return false end
        hold = { target = target, label = label, rawKey = rawKey, duration = duration, startedAt = now }
        playFeedback("CONTINUE")
    end

    hold.frame = frame
    if hold.completed or now - hold.startedAt < duration then return false end

    hold.completed = true
    return true
end

function Input:activate(target, item, options, inRange)
    local duration = item.holdDuration or options.holdDuration or 0
    if not (duration > 0 and duration < math.huge) then duration = 0 end

    local rawKey = options.rawKey or 0x45
    local triggered = updateInput(target, item.label, rawKey, duration, inRange)
    if triggered then playFeedback("SELECT") end

    return triggered, duration, hold and hold.startedAt, hold and hold.completed == true or false
end

return Input
