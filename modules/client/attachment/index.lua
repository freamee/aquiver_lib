-- Attachment state and synchronization are owned by aquiver_lib runtime.
local Service = {}

---@param targetSource number
---@param id string
function Service.Get(targetSource, id)
    return exports.aquiver_lib:AttachmentGet(targetSource, id)
end

---@param targetSource number
function Service.GetAll(targetSource)
    return exports.aquiver_lib:AttachmentGetAll(targetSource)
end

---@param targetSource number
---@param id string
function Service.Has(targetSource, id)
    return exports.aquiver_lib:AttachmentHas(targetSource, id)
end

---@param id string
---@param position vector3
---@param rotation vector3
---@param boneIndex number
function Service.Modify(id, position, rotation, boneIndex)
    return exports.aquiver_lib:AttachmentModify(id, position, rotation, boneIndex)
end

---@param id string
---@param boneIndex number
function Service.SetBoneIndex(id, boneIndex)
    return exports.aquiver_lib:AttachmentSetBoneIndex(id, boneIndex)
end

---@param id string
---@param position vector3
function Service.SetPosition(id, position)
    return exports.aquiver_lib:AttachmentSetPosition(id, position)
end

---@param id string
---@param rotation vector3
function Service.SetRotation(id, rotation)
    return exports.aquiver_lib:AttachmentSetRotation(id, rotation)
end

---@param id string
---@param newState boolean
function Service.SetCollisionState(id, newState)
    return exports.aquiver_lib:AttachmentSetCollisionState(id, newState)
end

---@param id string
---@param sfx string
---@param audioName string
---@param audioRef string
---@return unknown
function Service.AddSfx(id, sfx, audioName, audioRef)
    return exports.aquiver_lib:AttachmentAddSfx(id, sfx, audioName, audioRef)
end

---@param id string
---@param sfx string
function Service.RemoveSfx(id, sfx)
    return exports.aquiver_lib:AttachmentRemoveSfx(id, sfx)
end

---@param id string
---@param ptfx string
---@param dictionary string
---@param name string
---@param position vector3
---@param rotation vector3
---@param scale number
function Service.AddPtfx(id, ptfx, dictionary, name, position, rotation, scale)
    return exports.aquiver_lib:AttachmentAddPtfx(id, ptfx, dictionary, name, position, rotation, scale)
end

---@param id string
---@param ptfx string
function Service.RemovePtfx(id, ptfx)
    return exports.aquiver_lib:AttachmentRemovePtfx(id, ptfx)
end

---@param id string
---@param ptfx string
---@param position vector3
---@param rotation vector3
---@param scale number
function Service.SetPtfxPosition(id, ptfx, position, rotation, scale)
    return exports.aquiver_lib:AttachmentSetPtfxPosition(id, ptfx, position, rotation, scale)
end

---@param id string
function Service.Remove(id)
    return exports.aquiver_lib:AttachmentRemove(id)
end

function Service.Clear()
    return exports.aquiver_lib:AttachmentClear()
end

return Service
