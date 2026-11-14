---@class AQC_AttachmentSfx : OxClass
---@field private _id string
---@field private _audioName string
---@field private _audioRef string
---@field private _soundId number?
---@field private _destroyed boolean
local AttachmentSfx = lib.class("AQC_AttachmentSfx")

---@param id string
---@param audioName string
---@param audioRef string
function AttachmentSfx:constructor(id, audioName, audioRef)
    self._id = id
    self._audioName = audioName
    self._audioRef = audioRef
    self._destroyed = false
end

function AttachmentSfx:getId()
    return self._id
end

function AttachmentSfx:getAudioName()
    return self._audioName
end

function AttachmentSfx:getAudioRef()
    return self._audioRef
end

function AttachmentSfx:isDestroyed()
    return self._destroyed
end

---@param attachment AQC_Attachment
---@return boolean
function AttachmentSfx:attach(attachment)
    self:stop()

    if self:isDestroyed() or attachment:isDestroyed() then
        return false
    end

    local entity = attachment:getScriptId()

    if not entity or not DoesEntityExist(entity) then
        return false
    end

    self._soundId = GetSoundId()

    PlaySoundFromEntity(
        self._soundId,
        self._audioName,
        entity,
        self._audioRef,
        false,
        0
    )

    return true
end

function AttachmentSfx:stop()
    if self._soundId ~= nil then
        StopSound(self._soundId)
        ReleaseSoundId(self._soundId)
        self._soundId = nil
    end
end

function AttachmentSfx:destroy()
    self._destroyed = true
    self:stop()
end

return AttachmentSfx
