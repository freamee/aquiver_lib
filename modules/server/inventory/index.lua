local Inventory = {}

---@param targetSource number
---@param id string
---@param count number
---@param metadata? table
---@param slot? number
---@return boolean success
---@return table|string|nil response
function Inventory.AddItem(targetSource, id, count, metadata, slot)
    return exports.aquiver_lib:AddInventoryItem(targetSource, id, count, metadata, slot)
end

---@param targetSource number
---@param id string
---@param count number
---@param metadata? table
---@param slot? number
---@return boolean success
---@return string? reason
function Inventory.RemoveItem(targetSource, id, count, metadata, slot)
    return exports.aquiver_lib:RemoveInventoryItem(targetSource, id, count, metadata, slot)
end

---@param targetSource number
---@param id string
---@return boolean
function Inventory.HasItem(targetSource, id)
    return exports.aquiver_lib:HasInventoryItem(targetSource, id)
end

---@param targetSource number
---@param id string
---@param count number
---@param metadata? table
---@return boolean success
---@return string? reason
function Inventory.CanCarryItem(targetSource, id, count, metadata)
    return exports.aquiver_lib:CanCarryItem(targetSource, id, count, metadata)
end

---@param targetSource number
---@param id string
---@return number
function Inventory.GetItemCount(targetSource, id)
    return exports.aquiver_lib:GetInventoryItemCount(targetSource, id)
end

return Inventory
