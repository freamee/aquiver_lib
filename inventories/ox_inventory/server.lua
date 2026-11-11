local isResourceRunning = require("runtime.shared.isResourceRunning")

if not isResourceRunning("ox_inventory") then return end

exports("AddInventoryItem", function(targetSource, id, count, metadata, slot)
    return exports.ox_inventory:AddItem(targetSource, id, count, metadata, slot)
end)

exports("RemoveInventoryItem", function(targetSource, id, count, metadata, slot)
    return exports.ox_inventory:RemoveItem(targetSource, id, count, metadata, slot)
end)

exports("HasInventoryItem", function(targetSource, id)
    return exports.ox_inventory:GetItemCount(targetSource, id) > 0
end)

exports("CanCarryItem", function(targetSource, id, count, metadata)
    return exports.ox_inventory:CanCarryItem(targetSource, id, count, metadata)
end)

exports("GetInventoryItemCount", function(targetSource, id)
    return exports.ox_inventory:GetItemCount(targetSource, id)
end)
