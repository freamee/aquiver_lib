local Framework = {}

---@param targetSource number
---@return number
function Framework.GetCash(targetSource)
    return exports.aquiver_lib:GetCash(targetSource)
end

---@param targetSource number
---@param count number
---@return boolean
function Framework.AddCash(targetSource, count)
    return exports.aquiver_lib:AddCash(targetSource, count)
end

---@param targetSource number
---@param count number
---@return boolean
function Framework.RemoveCash(targetSource, count)
    return exports.aquiver_lib:RemoveCash(targetSource, count)
end

---@param targetSource number
---@return string
function Framework.GetName(targetSource)
    return exports.aquiver_lib:GetName(targetSource)
end

---@param targetSource number
---@return string?
function Framework.GetIdentifier(targetSource)
    return exports.aquiver_lib:GetIdentifier(targetSource)
end

---@param targetSource number
---@param message string
---@param notificationType? string
---@param title? string
---@return boolean
function Framework.Notification(targetSource, message, notificationType, title)
    return exports.aquiver_lib:Notification(targetSource, message, notificationType, title)
end

return Framework
