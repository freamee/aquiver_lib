---@class AQ_AttachmentSfx : OxClass
---@field private _id string
---@field private _audioName string
---@field private _audioRef string
local AttachmentSfx = lib.class("AQ_AttachmentSfx")

---@param id string
---@param audioName string
---@param audioRef string
function AttachmentSfx:constructor(id, audioName, audioRef)
    self._id = id
    self._audioName = audioName
    self._audioRef = audioRef
end

function AttachmentSfx:getId()
    return self._id
end

function AttachmentSfx:serialize()
    return {
        id = self._id,
        audioName = self._audioName,
        audioRef = self._audioRef
    }
end

return AttachmentSfx
