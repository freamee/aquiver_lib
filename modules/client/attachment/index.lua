-- Attachment state and synchronization are owned by aquiver_lib runtime.
local Service = {}

function Service.Get(targetSource, id)
    return exports.aquiver_lib:AttachmentGet(targetSource, id)
end

function Service.GetAll(targetSource)
    return exports.aquiver_lib:AttachmentGetAll(targetSource)
end

function Service.Has(targetSource, id)
    return exports.aquiver_lib:AttachmentHas(targetSource, id)
end

function Service.Modify(id, position, rotation, boneIndex)
    return exports.aquiver_lib:AttachmentModify(id, position, rotation, boneIndex)
end

function Service.SetBoneIndex(id, boneIndex)
    return exports.aquiver_lib:AttachmentSetBoneIndex(id, boneIndex)
end

function Service.SetPosition(id, position)
    return exports.aquiver_lib:AttachmentSetPosition(id, position)
end

function Service.SetRotation(id, rotation)
    return exports.aquiver_lib:AttachmentSetRotation(id, rotation)
end

function Service.SetCollisionState(id, newState)
    return exports.aquiver_lib:AttachmentSetCollisionState(id, newState)
end

function Service.AddSfx(id, sfx, audioName, audioRef)
    return exports.aquiver_lib:AttachmentAddSfx(id, sfx, audioName, audioRef)
end

function Service.RemoveSfx(id, sfx)
    return exports.aquiver_lib:AttachmentRemoveSfx(id, sfx)
end

function Service.AddPtfx(id, ptfx, dictionary, name)
    return exports.aquiver_lib:AttachmentAddPtfx(id, ptfx, dictionary, name)
end

function Service.RemovePtfx(id, ptfx)
    return exports.aquiver_lib:AttachmentRemovePtfx(id, ptfx)
end

function Service.SetPtfxPosition(id, ptfx, position, rotation, scale)
    return exports.aquiver_lib:AttachmentSetPtfxPosition(id, ptfx, position, rotation, scale)
end

function Service.Remove(id)
    return exports.aquiver_lib:AttachmentRemove(id)
end

function Service.Clear()
    return exports.aquiver_lib:AttachmentClear()
end

return Service
