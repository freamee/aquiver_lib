-- Keep a dictionary requested until all waiting particles have finished loading.
local assetUsers = {}

local function releaseAsset(dictionary)
    local remaining = assetUsers[dictionary] - 1

    if remaining > 0 then
        assetUsers[dictionary] = remaining
        return
    end

    assetUsers[dictionary] = nil
    RemoveNamedPtfxAsset(dictionary)
end

---@class AQC_AttachmentPtfx : OxClass
---@field private _id string
---@field private _dictionary string
---@field private _name string
---@field private _handle number?
---@field private _generation number
---@field private _releaseAsset? fun()
---@field private _destroyed boolean
local AttachmentPtfx = lib.class("AQC_AttachmentPtfx")

---@param id string
---@param dictionary string
---@param name string
function AttachmentPtfx:constructor(id, dictionary, name)
    self._id = id
    self._dictionary = dictionary
    self._name = name
    self._generation = 0
    self._destroyed = false
end

function AttachmentPtfx:getId()
    return self._id
end

function AttachmentPtfx:isDestroyed()
    return self._destroyed
end

function AttachmentPtfx:getDictionary()
    return self._dictionary
end

function AttachmentPtfx:getName()
    return self._name
end

function AttachmentPtfx:_requestAsset()
    local dictionary = self._dictionary
    assetUsers[dictionary] = (assetUsers[dictionary] or 0) + 1

    -- Each start releases only its own request, even if a newer start is loading.
    local released = false
    local release

    release = function()
        if released then
            return
        end

        released = true
        if self._releaseAsset == release then
            self._releaseAsset = nil
        end

        releaseAsset(dictionary)
    end

    self._releaseAsset = release
    RequestNamedPtfxAsset(dictionary)

    return release
end

---@param attachment AQC_Attachment
---@param position vector3
---@param rotation vector3
---@param scale? number
---@return boolean
function AttachmentPtfx:attach(attachment, position, rotation, scale)
    self:stop()

    if self:isDestroyed() or attachment:isDestroyed() then
        return false
    end

    local entity = attachment:getScriptId()
    if not entity or not DoesEntityExist(entity) then
        return false
    end

    local generation = self._generation
    local function cancelled()
        if self:isDestroyed() or self._generation ~= generation then
            return true
        end

        if attachment:isDestroyed() or attachment:getScriptId() ~= entity then
            return true
        end

        return not DoesEntityExist(entity)
    end

    local release = self:_requestAsset()
    local startedAt = GetGameTimer()

    while not HasNamedPtfxAssetLoaded(self._dictionary) do
        if cancelled() then
            release()
            return false
        end

        if GetGameTimer() - startedAt >= 10000 then
            release()
            error(("Timed out loading particle dictionary '%s'"):format(self._dictionary), 2)
        end

        Citizen.Wait(10)
    end

    if cancelled() then
        release()
        return false
    end

    UseParticleFxAsset(self._dictionary)

    self._handle = StartParticleFxLoopedOnEntity(
        self._name,
        entity,
        position.x,
        position.y,
        position.z,
        rotation.x,
        rotation.y,
        rotation.z,
        scale or 1.0,
        false,
        false,
        false
    )

    release()

    if not self._handle or self._handle == 0 then
        self._handle = nil
        error(("Failed to start particle '%s'"):format(self._name), 2)
    end

    return true
end

---@param attachment AQC_Attachment
---@param position vector3
---@param rotation vector3
---@param scale? number
---@return boolean
function AttachmentPtfx:startOn(attachment, position, rotation, scale)
    return self:attach(attachment, position, rotation, scale)
end

function AttachmentPtfx:stop()
    self._generation = self._generation + 1

    if self._releaseAsset then
        self._releaseAsset()
    end

    if self._handle ~= nil then
        StopParticleFxLooped(self._handle, false)
        self._handle = nil
    end
end

function AttachmentPtfx:destroy()
    if self:isDestroyed() then
        return
    end

    self._destroyed = true
    self:stop()
end

return AttachmentPtfx
