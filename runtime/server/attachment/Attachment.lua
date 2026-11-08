---@class S_Attachment : OxClass
---@field private _targetSource number
---@field private _id string
---@field private _modelHash string
---@field private _position vector3
---@field private _rotation vector3
---@field private _boneIndex number
---@field private _collision boolean
---@field private _sfxList table<string, S_AttachmentSfx>
---@field private _ptfxList table<string, S_AttachmentPtfx>
local Attachment = lib.class("S_Attachment")

---@param targetSource number
---@param id string
function Attachment:constructor(targetSource, id, modelHash, position, rotation)
    self._targetSource = targetSource
    self._id = id
    self._modelHash = modelHash
    self._position = position
    self._rotation = rotation
    self._boneIndex = -1
    self._collision = false
    self._sfxList={}
    self._ptfxList={}
end

function Attachment:getId()
    return self._id
end

function Attachment:getSource()
    return self._targetSource
end

---@param position? vector3
---@param rotation? vector3
---@param boneIndex? number
function Attachment:setOffset(position, rotation, boneIndex)
    return Service:setOffset(self._targetSource, self._id, position, rotation, boneIndex)
end

---@param newState boolean
function Attachment:setCollisionState(newState)
    if self:isDestroyed() then
        return false
    end

    self._collision = newState
    -- self:update()

    return true
end

function Attachment:getCollisionState()
    return self._collision
end

function Attachment:serialize()
    local ptfx = {}
    local sfx = {}

    for k,v in pairs(self._ptfxList) do
        ptfx[#ptfx+1] = v:serialize()
    end

    for k,v in pairs(self._sfxList) do
        sfx[#sfx+1] = v:serialize()
    end

    return {
        id = self:getId(),
        modelHash = self._modelHash,
        position = self._position,
        rotation = self._rotation,
        boneIndex = self._boneIndex,
        collision = self._collision,
        ptfx = ptfx,
        sfx = sfx
    }
end

function Attachment:destroy()
    -- return Service:destroy(self._targetSource, self._id)
end

return Attachment
