local Input = require("modules.client.interaction.InteractionPromptInput")
local View = require("modules.client.interaction.InteractionPromptView")

---@class InteractionPromptOptions
---@field title? string Target name displayed above the actions.
---@field key? string Keycap label, defaults to "E".
---@field hint? string Fallback when the action label is empty, defaults to "PRESS".
---@field rawKey? integer Keyboard virtual key code, defaults to 0x45 (E).
---@field holdDuration? number Milliseconds to hold the control. Zero or omitted means a tap.
---@field targetId? string|number Stable identity for a movable prompt target. Defaults to its position.
---@field distanceToShow? number Fade-out distance in metres, defaults to 4.5.
---@field distanceToInteract? number Distance at which the prompt becomes active, defaults to 1.8.
---@field viewerPosition? vector3 Reuse the player's coordinates when drawing several prompts.

---@class InteractionPromptItem
---@field id string|number Value returned when the item is activated.
---@field label string
---@field holdDuration? number Overrides the menu's hold duration in milliseconds.

local DEFAULT_OPTIONS = {}
local prompt = {}

local function hidePrompt()
    Input:reset()
    return false, false
end

local function getOpacity(distance, distanceToShow, distanceToInteract)
    local fadeDistance = math.max(0.1, distanceToShow - distanceToInteract)
    local progress = math.min(1.0, (distanceToShow - distance) / fadeDistance)
    return progress * progress * (3.0 - 2.0 * progress)
end

---Draw a world-anchored DUI prompt. Call every frame while the target is relevant.
---@param position vector3
---@param items InteractionPromptItem[]
---@param options? InteractionPromptOptions
---@return boolean inRange
---@return false|string|number triggered The activated item ID, or false.
---@return string|number|nil selectedId Currently selected menu item's id.
local function DrawInteractionPrompt(position, items, options)
    if IsNuiFocused() or IsPauseMenuActive() then return hidePrompt() end

    options = options or DEFAULT_OPTIONS
    local distanceToShow = options.distanceToShow or 4.5
    local viewerPosition = options.viewerPosition or GetEntityCoords(PlayerPedId())
    local distance = #(viewerPosition - position)
    if distance >= distanceToShow then return hidePrompt() end

    local visible, x, y = GetScreenCoordFromWorldCoord(position.x, position.y, position.z)
    if not visible then return hidePrompt() end

    local distanceToInteract = math.min(options.distanceToInteract or 1.8, distanceToShow)
    local inRange = distance <= distanceToInteract
    local opacity = getOpacity(distance, distanceToShow, distanceToInteract)
    local alpha = math.floor(opacity * 255 + 0.5)
    if alpha == 0 or not View:isReady() or #items == 0 then return hidePrompt() end

    local target = options.targetId or position
    local item, labels, selected = Input:selectItem(target, items, inRange)
    local triggered, duration, holdStart, holdCompleted = Input:activate(target, item, options, inRange)

    prompt.title = options.title or ""
    prompt.key = options.key or "E"
    prompt.label = item.label
    prompt.hint = options.hint or "PRESS"
    prompt.active = inRange
    prompt.items = labels
    prompt.selected = selected
    prompt.holdDuration = duration
    prompt.holdStart = holdStart
    prompt.holdCompleted = holdCompleted
    View:draw(x, y, opacity, alpha, prompt)

    return inRange, triggered and item.id or false, item.id
end

return DrawInteractionPrompt
