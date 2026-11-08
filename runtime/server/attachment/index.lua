local Attachment = require("runtime.server.attachment.Attachment")
local AttachmentPtfx = require("runtime.server.attachment.AttachmentPtfx")
local AttachmentSfx = require("runtime.server.attachment.AttachmentSfx")

local Service = {}

---@type table<number, table<string, S_Attachment>>
Service._attachments = {}

---@param targetSource number
---@param id string
---@param modelHash string
---@param position vector3
---@param rotation vector3
function Service.Create(targetSource, id, modelHash, position, rotation)
    local attachment = Attachment:new(targetSource, id, modelHash, position, rotation)
end

---@param targetSource number
---@param id string
function Service.Remove(targetSource, id)

end

---@param targetSource number
function Service.Clear(targetSource)
    if not Service._attachments[targetSource] then
        return false
    end

    Service._attachments[targetSource] = nil

    TriggerClientEvent(
        "aqv:attachment:clear",
        -1,
        targetSource
    )

    return true
end

---@param targetSource number
function Service.Get(targetSource)
    local attachments = Service._attachments[targetSource]
    return attachments and attachments[id] or nil
end

function Service.GetAll(targetSource)
    return Service._attachments[targetSource] or {}
end

return Service
