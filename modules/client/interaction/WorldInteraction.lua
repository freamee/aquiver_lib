local InteractionPromptService = require("modules.client.interaction.InteractionPromptService")

---@class WorldInteractionDefinition
---@field position vector3|fun(): vector3
---@field title? string|fun(): string Target name displayed above the actions.
---@field content InteractionPromptItem[]|fun(): InteractionPromptItem[]
---@field distanceToInteract? number Interaction distance in meters.
---@field entity? number|fun(): number? Entity used for aiming and outlining.
---@field distanceToShow? number Defaults to 4.5 metres.
---@field holdDuration? number Defaults to 1000 ms; zero means a tap.
---@field canInteract? fun(viewer: vector3): boolean
---@field activate fun(action: string|number)

---@class WorldInteraction : OxClass, WorldInteractionDefinition
---For a single point: AQC.Interaction.WorldInteraction:new({ position = coords, content = items,
---    activate = onAction }):register("unique-name")
---Position, entity, title and content can be getters for moving/dynamic targets.
local WorldInteraction = lib.class("WorldInteraction")

---@param definition WorldInteractionDefinition
function WorldInteraction:constructor(definition)
    self.position = definition.position
    self.title = definition.title
    self.content = definition.content
    self.distanceToInteract = definition.distanceToInteract
    self.entity = definition.entity
    self.activate = definition.activate
    self.distanceToShow = definition.distanceToShow
    self.holdDuration = definition.holdDuration
    self.canInteract = definition.canInteract
end

local function resolve(value)
    if type(value) == "function" then return value() end
    return value
end

function WorldInteraction:getPosition()
    return resolve(self.position)
end

function WorldInteraction:getEntity()
    return resolve(self.entity)
end

function WorldInteraction:getContent()
    return resolve(self.content)
end

function WorldInteraction:getTitle()
    return resolve(self.title)
end

function WorldInteraction:isAvailable(viewer)
    return not self.canInteract or self.canInteract(viewer)
end

function WorldInteraction:canActivate(viewer)
    return self:isAvailable(viewer)
        and #(viewer - self:getPosition()) <= (self.distanceToInteract or 2.0)
end

---Register a fixed or dynamic single target without a provider callback.
function WorldInteraction:register(name)
    if self._name and self._name ~= name then self:remove() end

    self._name = name

    InteractionPromptService:register(name, self)

    return self
end

function WorldInteraction:remove()
    if not self._name then return end

    InteractionPromptService:remove(self._name, self)

    self._name = nil
end

return WorldInteraction
