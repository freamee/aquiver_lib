-- ---@class AQ_Interaction
-- ---@field id string
-- ---@field position vector3
-- ---@field distance number
-- ---@field scale number
-- ---@field enabled boolean
-- ---@field sprite? table
-- ---@field text? string
-- ---@field onClick? fun(self: AQ_Interaction)n

---@class InteractionOptions
---@field id string
---@field position vector3
---@field distance number
---@field scale number
---@field enabled boolean
---@field spriteDictionary string
---@field spriteName string

---@class AQC_Interaction : OxClass
---@field id string
---@field position vector3
---@field distance number
---@field scale number
---@field enabled boolean
---@field spriteDictionary string
---@field spriteName string
local Interaction = lib.class("AQC_Interaction")

---@param options InteractionOptions
function Interaction:constructor(options)
    self.id = assert(options.id, "Interaction position is required.")
    self.position = assert(options.position, "Interaction position is required.")
    self.spriteDictionary = assert(options.spriteDictionary, "Interaction sprite is required.")
    self.spriteName = assert(options.spriteName, "Interaction sprite is required.")

    self.distance = options.distance or 5.0
    self.scale = options.scale or 0.035
    self.enabled = options.enabled or true
end

function Interaction:setSprite(dictionary, name)
    self.spriteDictionary = dictionary
    self.spriteName = name

    return self
end

return Interaction
