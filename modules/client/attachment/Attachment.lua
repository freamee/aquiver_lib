local Prop = require("modules.client.classes.Prop")
local AttachmentSfx = require("modules.client.attachment.AttachmentSfx")
local AttachmentPtfx = require("modules.client.attachment.AttachmentPtfx")

---@class AQC_Attachment : OxClass
---@field private _targetSource number
---@field private _id string
---@field private _prop C_Prop
local Attachment = lib.class("AQC_Attachment")

---@param targetSource number
---@param id string
function Attachment:constructor(targetSource, id)
    self._id = id
    self._targetSource = targetSource
end

function Attachment:destroy()

end

return Attachment
