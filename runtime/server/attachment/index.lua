local Attachment = require("runtime.server.attachment.Attachment")

local Service = {}
local eventPrefix = GetCurrentResourceName() .. "aqv:attachment:"

---@type table<number, table<string, AQ_Attachment>>
Service._attachments = {}
Service._revision = 0

---@param targetSource number
---@param id string
---@param modelHash string
---@param position vector3
---@param rotation vector3
---@param boneIndex number
function Service.Create(targetSource, id, modelHash, position, rotation, boneIndex)
    local entities = Service.GetAll(targetSource)

    local attachment = Attachment:new(targetSource, id, modelHash, position, rotation)

    attachment:setBoneIndex(boneIndex)

    entities[attachment:getId()] = attachment

    Service._attachments[targetSource] = entities

    Service.Publish(targetSource, id)

    return attachment
end

---@param targetSource number
---@param id string
function Service.Remove(targetSource, id)
    local entities = Service.GetAll(targetSource)

    entities[id] = nil

    if not next(entities) then
        Service._attachments[targetSource] = nil
    end

    Service._revision = Service._revision + 1
    TriggerClientEvent(eventPrefix .. "remove", -1, targetSource, id, Service._revision)
end

---@param targetSource number
function Service.Clear(targetSource)
    Service._attachments[targetSource] = nil

    Service._revision = Service._revision + 1
    TriggerClientEvent(eventPrefix .. "clear", -1, targetSource, Service._revision)
end

---@param targetSource number
---@param id string
---@param position vector3
---@param rotation vector3
---@param boneIndex number
function Service.Modify(targetSource, id, position, rotation, boneIndex)
    local attachment = Service.Get(targetSource, id)

    if attachment then
        attachment:setPosition(position)
        attachment:setRotation(rotation)
        attachment:setBoneIndex(boneIndex)

        Service.Publish(targetSource, id)

        return true
    end

    return false
end

---@param targetSource number
---@param id string
---@param boneIndex number
function Service.SetBoneIndex(targetSource, id, boneIndex)
    local attachment = Service.Get(targetSource, id)

    if attachment then
        attachment:setBoneIndex(boneIndex)

        Service.Publish(targetSource, id)

        return true
    end

    return false
end

---@param targetSource number
---@param id string
---@param position vector3
function Service.SetPosition(targetSource, id, position)
    local attachment = Service.Get(targetSource, id)

    if attachment then
        attachment:setPosition(position)

        Service.Publish(targetSource, id)

        return true
    end

    return false
end

---@param targetSource number
---@param id string
---@param rotation vector3
function Service.SetRotation(targetSource, id, rotation)
    local attachment = Service.Get(targetSource, id)

    if attachment then
        attachment:setRotation(rotation)

        Service.Publish(targetSource, id)

        return true
    end

    return false
end

---@param targetSource number
---@param id string
---@param newState boolean
function Service.SetCollisionState(targetSource, id, newState)
    local attachment = Service.Get(targetSource, id)

    if attachment then
        attachment:setCollisionState(newState)

        Service.Publish(targetSource, id)

        return true
    end

    return false
end

---@param targetSource number
---@param id string
---@param sfx string
---@param audioName string
---@param audioRef string
function Service.AddSfx(targetSource, id, sfx, audioName, audioRef)
    local attachment = Service.Get(targetSource, id)

    if attachment then
        attachment:addSfx(sfx, audioName, audioRef)

        Service.Publish(targetSource, id)

        return true
    end

    return false
end

---@param targetSource number
---@param id string
---@param sfx string
function Service.RemoveSfx(targetSource, id, sfx)
    local attachment = Service.Get(targetSource, id)

    if attachment then
        attachment:removeSfx(sfx)

        Service.Publish(targetSource, id)

        return true
    end

    return false
end

---@param targetSource number
---@param id string
---@param ptfx string
---@param dictionary string
---@param name string
---@param position? vector3
---@param rotation? vector3
---@param scale? number
function Service.AddPtfx(targetSource, id, ptfx, dictionary, name, position, rotation, scale)
    local attachment = Service.Get(targetSource, id)

    if attachment then
        local particle = attachment:addPtfx(ptfx, dictionary, name)

        if position ~= nil then particle:setPosition(position) end
        if rotation ~= nil then particle:setRotation(rotation) end
        if scale ~= nil then particle:setScale(scale) end

        Service.Publish(targetSource, id)

        return true
    end

    return false
end

---@param targetSource number
---@param id string
---@param ptfx string
function Service.RemovePtfx(targetSource, id, ptfx)
    local attachment = Service.Get(targetSource, id)

    if attachment then
        attachment:removePtfx(ptfx)

        Service.Publish(targetSource, id)

        return true
    end

    return false
end

---@param targetSource number
---@param id string
---@param ptfx string
---@param position vector3
---@param rotation vector3
---@param scale number
function Service.SetPtfxPosition(targetSource, id, ptfx, position, rotation, scale)
    local attachment = Service.Get(targetSource, id)

    if attachment then
        local particle = attachment:getPtfx(ptfx)

        if particle then
            particle:setPosition(position)
            particle:setRotation(rotation)
            particle:setScale(scale)

            Service.Publish(targetSource, id)

            return true
        end

        return false
    end

    return false
end

---@param targetSource number
---@param id string
function Service.Has(targetSource, id)
    return Service.Get(targetSource, id) ~= nil
end

---@param targetSource number
---@param id string
function Service.Get(targetSource, id)
    return Service.GetAll(targetSource)[id]
end

---@param targetSource number
function Service.GetAll(targetSource)
    return Service._attachments[targetSource] or {}
end

---@param targetSource number
---@param id string
function Service.Publish(targetSource, id)
    local attachment = Service.Get(targetSource, id)

    if attachment then
        Service._revision = Service._revision + 1

        TriggerClientEvent(
            eventPrefix .. "publish",
            -1,
            targetSource,
            id,
            attachment:serialize(),
            Service._revision
        )

        return true
    end

    return false
end

require("runtime.server.attachment.requests")(Service, eventPrefix)

RegisterNetEvent(eventPrefix .. "requestSync", function()
    local snapshot = {}

    for targetSource, attachments in pairs(Service._attachments) do
        local entities = {}

        for id, attachment in pairs(attachments) do
            entities[id] = attachment:serialize()
        end

        snapshot[targetSource] = entities
    end

    TriggerClientEvent(eventPrefix .. "sync", source, snapshot, Service._revision)
end)

AddEventHandler("playerDropped", function()
    Service.Clear(source)
end)

return Service
