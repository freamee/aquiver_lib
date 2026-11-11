local Inventory = {}

---@param id string
---@return number
function Inventory.GetItemCount(id)
    return exports.aquiver_lib:GetInventoryItemCount(id)
end

---@param id string
---@return boolean
function Inventory.HasItem(id)
    return exports.aquiver_lib:HasInventoryItem(id)
end

return Inventory
