---@class AQC_AttachmentSfx : OxClass
---@field private _id string
---@field private _audioName string
---@field private _audioRef string
---@field private _soundId number?
local AttachmentSfx = lib.class("AQC_AttachmentSfx")

---@param id string
---@param audioName string
---@param audioRef string
function AttachmentSfx:constructor(id, audioName, audioRef)
    self._id = id
    self._audioName = audioName
    self._audioRef = audioRef
end

-- function AttachmentSfx:attach()
--     self:stop()

--     if self:isDestroyed() or element:isDestroyed() then
--         return false
--     end

--     local entity = element:getScriptId()
--     if not entity or not DoesEntityExist(entity) then
--         return false
--     end

--     self._soundId = GetSoundId()
--     if self._soundId == -1 then
--         self._soundId = nil
--         error(("No sound ID available for '%s'"):format(self._audioName), 2)
--     end

--     PlaySoundFromEntity(
--         self._soundId,
--         self._audioName,
--         entity,
--         self._audioRef,
--         false,
--         0
--     )

--     return true
-- end

-- function AttachmentSfx:stop()
--     if self._soundId ~= nil then
--         StopSound(self._soundId)
--         ReleaseSoundId(self._soundId)
--         self._soundId = nil
--     end
-- end

-- function AttachmentSfx:destroy()
--     self:stop()
-- end

return AttachmentSfx
