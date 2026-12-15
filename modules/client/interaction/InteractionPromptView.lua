local View = {}
local TEXTURE_WIDTH, TEXTURE_HEIGHT = 768, 480
local SCREEN_MARGIN = 0.015
local RESOURCE = GetCurrentResourceName()

local dui, ready, token
local lastPrompt = {}
local lastMenuLabels

AddEventHandler("aquiver_lib:interactionPromptReady", function(readyToken)
    if token and readyToken == token then ready = true end
end)

function View:isReady()
    if not dui then
        token = ("%s:%d"):format(RESOURCE, GetGameTimer())
        dui = lib.dui:new({
            url = "https://cfx-nui-aquiver_lib/dui/interaction-prompt/index.html?token=" .. token,
            width = TEXTURE_WIDTH,
            height = TEXTURE_HEIGHT,
            debug = false
        })
    end
    return ready and IsDuiAvailable(dui.duiObject)
end

local function updatePrompt(prompt)
    local menuLabels = table.concat(prompt.items, "\0")
    if prompt.title == lastPrompt.title
        and prompt.key == lastPrompt.key
        and prompt.label == lastPrompt.label
        and prompt.hint == lastPrompt.hint
        and prompt.active == lastPrompt.active
        and prompt.selected == lastPrompt.selected
        and prompt.holdDuration == lastPrompt.holdDuration
        and prompt.holdStart == lastPrompt.holdStart
        and prompt.holdCompleted == lastPrompt.holdCompleted
        and menuLabels == lastMenuLabels then
        return
    end

    local message = {
        action = "setPrompt",
        title = prompt.title,
        key = prompt.key,
        label = prompt.label,
        hint = prompt.hint,
        active = prompt.active,
        items = prompt.items,
        selected = prompt.selected,
        holdDuration = prompt.holdDuration,
        holdStart = prompt.holdStart,
        holdCompleted = prompt.holdCompleted
    }
    dui:sendMessage(message)
    lastPrompt = message
    lastMenuLabels = menuLabels
end

local function clampToScreen(coordinate, size)
    local margin = SCREEN_MARGIN + size / 2
    return math.max(margin, math.min(coordinate, 1 - SCREEN_MARGIN - size / 2))
end

function View:draw(x, y, opacity, alpha, prompt)
    updatePrompt(prompt)

    local scale = 0.92 + 0.08 * opacity
    local unit = 0.0561 * scale / 128
    local height = unit * TEXTURE_HEIGHT
    local width = height * (TEXTURE_WIDTH / TEXTURE_HEIGHT) / GetAspectRatio(false)

    local itemCount = #prompt.items
    local contentHeight = itemCount > 1 and (itemCount * 94 + 16) or 128

    if prompt.title ~= "" then contentHeight = contentHeight + 48 end

    x = clampToScreen(x, width)
    y = clampToScreen(y - 0.025, unit * contentHeight)

    DrawSprite(dui.dictName, dui.txtName, x, y, width, height, 0.0, 255, 255, 255, alpha)
end

return View
