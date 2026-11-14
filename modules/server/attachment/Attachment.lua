local AttachmentSfx = lib.load("modules.server.attachment.AttachmentSfx")
local AttachmentPtfx = lib.load("modules.server.attachment.AttachmentPtfx")

---@class AQ_Attachment : OxClass
---@field private _targetSource number
---@field private _id string
---@field private _modelHash string
---@field private _position vector3
---@field private _rotation vector3
---@field private _boneIndex number
---@field private _collision boolean
---@field private _sfxList table<string, AQ_AttachmentSfx>
---@field private _ptfxList table<string, AQ_AttachmentPtfx>
local Attachment = lib.class("AQ_Attachment")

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
    self._sfxList = {}
    self._ptfxList = {}
end

function Attachment:getId()
    return self._id
end

function Attachment:getSource()
    return self._targetSource
end

---@param position vector3
function Attachment:setPosition(position)
    self._position = position
end

---@param rotation vector3
function Attachment:setRotation(rotation)
    self._rotation = rotation
end

---@param boneIndex number
function Attachment:setBoneIndex(boneIndex)
    self._boneIndex = boneIndex
end

---@param id string
---@param audioName string
---@param audioRef string
function Attachment:addSfx(id, audioName, audioRef)
    local sfx = AttachmentSfx:new(id, audioName, audioRef)

    self._sfxList[sfx:getId()] = sfx

    return sfx
end

---@param id string
function Attachment:getSfx(id)
    return self._sfxList[id]
end

---@param id string
function Attachment:removeSfx(id)
    self._sfxList[id] = nil
end

---@param id string
---@param dictionary string
---@param name string
function Attachment:addPtfx(id, dictionary, name)
    local ptfx = AttachmentPtfx:new(id, dictionary, name)

    self._ptfxList[ptfx:getId()] = ptfx

    return ptfx
end

---@param id string
function Attachment:getPtfx(id)
    return self._ptfxList[id]
end

---@param id string
function Attachment:removePtfx(id)
    self._ptfxList[id] = nil
end

---@param newState boolean
function Attachment:setCollisionState(newState)
    self._collision = newState
end

function Attachment:getCollisionState()
    return self._collision
end

function Attachment:serialize()
    local ptfx = {}
    local sfx = {}

    for k, v in pairs(self._ptfxList) do
        ptfx[#ptfx + 1] = v:serialize()
    end

    for k, v in pairs(self._sfxList) do
        sfx[#sfx + 1] = v:serialize()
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

return Attachment
