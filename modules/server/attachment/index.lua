local Attachment = require("modules.server.attachment.Attachment")

local Service = {}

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
end

---@param targetSource number
function Service.Clear(targetSource)
    Service._attachments[targetSource] = nil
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
function Service.AddPtfx(targetSource, id, ptfx, dictionary, name)
    local attachment = Service.Get(targetSource, id)

    if attachment then
        attachment:addPtfx(ptfx, dictionary, name)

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
            GetCurrentResourceName() .. "aqv:attachment:publish",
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

return Service
