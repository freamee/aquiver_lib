local AttachmentSfx = lib.load("modules.client.attachment.AttachmentSfx")
local AttachmentPtfx = lib.load("modules.client.attachment.AttachmentPtfx")

local modelUsers = {}

local function sameVector(left, right)
    return left.x == right.x and left.y == right.y and left.z == right.z
end

local function getTargetPed(targetSource)
    local player = GetPlayerFromServerId(targetSource)

    if player == -1 or not NetworkIsPlayerActive(player) then
        return 0
    end

    local ped = GetPlayerPed(player)

    return ped ~= 0 and DoesEntityExist(ped) and ped or 0
end

---@class AQC_Attachment : OxClass
---@field private _targetSource number
---@field private _id string
---@field private _entity number?
---@field private _ped number
---@field private _data table
---@field private _generation number
---@field private _loading boolean
---@field private _destroyed boolean
---@field private _retryAt number
---@field private _releaseModel? fun()
---@field private _sfxList table
---@field private _ptfxList table
local Attachment = lib.class("AQC_Attachment")

---@param targetSource number
---@param id string
---@param data table
function Attachment:constructor(targetSource, id, data)
    self._id = id
    self._targetSource = targetSource
    self._data = data
    self._ped = 0
    self._generation = 0
    self._loading = false
    self._destroyed = false
    self._retryAt = 0
    self._sfxList = {}
    self._ptfxList = {}
end

function Attachment:getId()
    return self._id
end

function Attachment:getSource()
    return self._targetSource
end

function Attachment:getScriptId()
    return self._entity
end

function Attachment:isDestroyed()
    return self._destroyed
end

function Attachment:_attach()
    local data = self._data
    -- The server stores a bone ID (for example 57005), resolved for each new ped.
    local bone = data.boneIndex or -1
    if bone ~= -1 then
        bone = GetPedBoneIndex(self._ped, bone)
    end

    SetEntityCollision(self._entity, data.collision == true, false)

    AttachEntityToEntity(
        self._entity,
        self._ped,
        bone,
        data.position.x,
        data.position.y,
        data.position.z,
        data.rotation.x,
        data.rotation.y,
        data.rotation.z,
        false,
        false,
        data.collision == true,
        true,
        1,
        true
    )
end

function Attachment:_syncEffects()
    local sounds = {}

    for _, data in pairs(self._data.sfx or {}) do
        sounds[data.id] = true
        local effect = self._sfxList[data.id]

        if effect and (effect:isDestroyed() or effect:getAudioName() ~= data.audioName or effect:getAudioRef() ~= data.audioRef) then
            effect:destroy()
            effect = nil
        end

        if not effect then
            effect = AttachmentSfx:new(data.id, data.audioName, data.audioRef)
            self._sfxList[data.id] = effect
            local ok, err = pcall(effect.attach, effect, self)
            if not ok then
                effect:destroy()
                print(("[attachment:%s] %s"):format(self._id, err))
            end
        end
    end

    for id, effect in pairs(self._sfxList) do
        if not sounds[id] then
            effect:destroy()
            self._sfxList[id] = nil
        end
    end

    local particles = {}

    for _, data in pairs(self._data.ptfx or {}) do
        particles[data.id] = true
        local entry = self._ptfxList[data.id]
        if entry then
            local previous = entry.data
            if entry.effect:isDestroyed() or previous.dictionary ~= data.dictionary or previous.name ~= data.name
                or previous.scale ~= data.scale or not sameVector(previous.position, data.position)
                or not sameVector(previous.rotation, data.rotation) then
                entry.effect:destroy()
                self._ptfxList[data.id] = nil
                entry = nil
            end
        end

        if not entry then
            local effect = AttachmentPtfx:new(data.id, data.dictionary, data.name)
            entry = { effect = effect, data = data }
            self._ptfxList[data.id] = entry
            local entity = self._entity

            Citizen.CreateThread(function()
                if self._destroyed or self._entity ~= entity or effect:isDestroyed() then
                    return
                end

                local ok, err = pcall(effect.attach, effect, self, data.position, data.rotation, data.scale)
                if not ok then
                    effect:destroy()
                    print(("[attachment:%s] %s"):format(self._id, err))
                end
            end)
        end
    end

    for id, entry in pairs(self._ptfxList) do
        if not particles[id] then
            entry.effect:destroy()
            self._ptfxList[id] = nil
        end
    end
end

function Attachment:_despawn()
    self._generation = self._generation + 1
    self._loading = false

    if self._releaseModel then
        self._releaseModel()
    end

    for _, effect in pairs(self._sfxList) do
        effect:destroy()
    end

    for _, entry in pairs(self._ptfxList) do
        entry.effect:destroy()
    end

    self._sfxList = {}
    self._ptfxList = {}

    if self._entity and DoesEntityExist(self._entity) then
        DeleteEntity(self._entity)
    end

    self._entity = nil
    self._ped = 0
end

---@param ped number
function Attachment:_spawn(ped)
    self._ped = ped
    self._loading = true
    local generation = self._generation

    Citizen.CreateThread(function()
        local function cancelled()
            return self._destroyed or self._generation ~= generation or getTargetPed(self._targetSource) ~= ped
        end

        if cancelled() then
            if self._generation == generation then self:_despawn() end
            return
        end

        local release
        local ok, err = pcall(function()
            local model = self._data.modelHash
            model = type(model) == "string" and GetHashKey(model) or model
            if not IsModelInCdimage(model) or not IsModelValid(model) then
                error(("Invalid attachment model '%s'"):format(tostring(self._data.modelHash)))
            end

            modelUsers[model] = (modelUsers[model] or 0) + 1
            local released = false
            release = function()
                if released then return end
                released = true
                if self._releaseModel == release then self._releaseModel = nil end

                modelUsers[model] = modelUsers[model] - 1
                if modelUsers[model] == 0 then
                    modelUsers[model] = nil
                    SetModelAsNoLongerNeeded(model)
                end
            end
            self._releaseModel = release
            RequestModel(model)
            local startedAt = GetGameTimer()

            while not HasModelLoaded(model) do
                if cancelled() then return end
                if GetGameTimer() - startedAt >= 10000 then
                    error(("Timed out loading attachment model '%s'"):format(tostring(self._data.modelHash)))
                end
                Citizen.Wait(10)
            end

            if cancelled() then return end

            local position = GetEntityCoords(ped)
            local entity = CreateObjectNoOffset(model, position.x, position.y, position.z, false, false, false)
            if not entity or entity == 0 then
                error("Failed to create attachment object")
            end

            self._entity = entity
            self._loading = false
            self:_attach()
            self:_syncEffects()
        end)

        if release then release() end

        if self._generation == generation and (not ok or cancelled()) then
            self:_despawn()
            if not ok then
                self._retryAt = GetGameTimer() + 5000
                print(("[attachment:%s] %s"):format(self._id, err))
            end
        end
    end)
end

---@param data table
function Attachment:update(data)
    if self._destroyed then return end

    local modelChanged = self._data.modelHash ~= data.modelHash
    self._data = data
    self._retryAt = 0

    if modelChanged or (self._ped ~= 0 and getTargetPed(self._targetSource) ~= self._ped) then
        self:_despawn()
    elseif self._entity and DoesEntityExist(self._entity) then
        self:_attach()
        self:_syncEffects()
    end
end

---@param ped number
function Attachment:refresh(ped)
    if self._destroyed then return end

    if ped == 0 then
        if self._ped ~= 0 then self:_despawn() end
        return
    end

    if self._ped ~= ped or (self._entity and not DoesEntityExist(self._entity)) then
        self:_despawn()
    end

    if self._entity then
        if not IsEntityAttachedToEntity(self._entity, ped) then self:_attach() end
    elseif not self._loading and GetGameTimer() >= self._retryAt then
        self:_spawn(ped)
    end
end

function Attachment:destroy()
    if self._destroyed then return end
    self._destroyed = true
    self:_despawn()
end

return Attachment
