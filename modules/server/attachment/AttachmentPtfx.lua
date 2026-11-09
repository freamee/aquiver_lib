---@class AQ_AttachmentPtfx : OxClass
---@field private _id string
---@field private _dictionary string
---@field private _name string
---@field private _position vector3
---@field private _rotation vector3
---@field private _scale number
local AttachmentPtfx = lib.class("AQ_AttachmentPtfx")

---@param id string
---@param dictionary string
---@param name string
function AttachmentPtfx:constructor(id, dictionary, name)
    self._id = id
    self._dictionary = dictionary
    self._name = name
    self._position = vector3(0, 0, 0)
    self._rotation = vector3(0, 0, 0)
    self._scale = 1.0
end

function AttachmentPtfx:getId()
    return self._id
end

---@param scale number
function AttachmentPtfx:setScale(scale)
    self._scale = scale
end

---@param position vector3
function AttachmentPtfx:setPosition(position)
    self._position = position
end

---@param rotation vector3
function AttachmentPtfx:setRotation(rotation)
    self._rotation = rotation
end

function AttachmentPtfx:serialize()
    return {
        id = self._id,
        dictionary = self._dictionary,
        name = self._name,
        position = self._position,
        rotation = self._rotation,
        scale = self._scale
    }
end

return AttachmentPtfx
