-- Attachment state and synchronization are owned by aquiver_lib runtime.
local Service = {}

function Service.Create(targetSource, id, modelHash, position, rotation, boneIndex)
    return exports.aquiver_lib:AttachmentCreate(targetSource, id, modelHash, position, rotation, boneIndex)
end

function Service.Remove(targetSource, id)
    return exports.aquiver_lib:AttachmentRemove(targetSource, id)
end

function Service.Clear(targetSource)
    return exports.aquiver_lib:AttachmentClear(targetSource)
end

function Service.Modify(targetSource, id, position, rotation, boneIndex)
    return exports.aquiver_lib:AttachmentModify(targetSource, id, position, rotation, boneIndex)
end

function Service.SetBoneIndex(targetSource, id, boneIndex)
    return exports.aquiver_lib:AttachmentSetBoneIndex(targetSource, id, boneIndex)
end

function Service.SetPosition(targetSource, id, position)
    return exports.aquiver_lib:AttachmentSetPosition(targetSource, id, position)
end

function Service.SetRotation(targetSource, id, rotation)
    return exports.aquiver_lib:AttachmentSetRotation(targetSource, id, rotation)
end

function Service.SetCollisionState(targetSource, id, newState)
    return exports.aquiver_lib:AttachmentSetCollisionState(targetSource, id, newState)
end

function Service.AddSfx(targetSource, id, sfx, audioName, audioRef)
    return exports.aquiver_lib:AttachmentAddSfx(targetSource, id, sfx, audioName, audioRef)
end

function Service.RemoveSfx(targetSource, id, sfx)
    return exports.aquiver_lib:AttachmentRemoveSfx(targetSource, id, sfx)
end

function Service.AddPtfx(targetSource, id, ptfx, dictionary, name, position, rotation, scale)
    return exports.aquiver_lib:AttachmentAddPtfx(targetSource, id, ptfx, dictionary, name, position, rotation, scale)
end

function Service.RemovePtfx(targetSource, id, ptfx)
    return exports.aquiver_lib:AttachmentRemovePtfx(targetSource, id, ptfx)
end

function Service.SetPtfxPosition(targetSource, id, ptfx, position, rotation, scale)
    return exports.aquiver_lib:AttachmentSetPtfxPosition(targetSource, id, ptfx, position, rotation, scale)
end

function Service.Has(targetSource, id)
    return exports.aquiver_lib:AttachmentHas(targetSource, id)
end

function Service.Get(targetSource, id)
    return exports.aquiver_lib:AttachmentGet(targetSource, id)
end

function Service.GetAll(targetSource)
    return exports.aquiver_lib:AttachmentGetAll(targetSource)
end

function Service.Publish(targetSource, id)
    return exports.aquiver_lib:AttachmentPublish(targetSource, id)
end

return Service
