local resourceState = GetResourceState("ox_inventory")

if resourceState ~= "started" and resourceState ~= "starting" then
    return
end

print("^4[Aquiver-CFX]^2 Inventory: ox_inventory")

exports("AddInventoryItem", function(targetSource, id, count)
    return exports.ox_inventory:AddItem(targetSource, id, count)
end)

exports("RemoveInventoryItem", function(targetSource, id, count)
    return exports.ox_inventory:RemoveItem(targetSource, id, count)
end)

exports("HasInventoryItem", function(targetSource, id)
    return exports.ox_inventory:GetItemCount(targetSource, id) > 0
end)

exports("CanCarryItem", function(targetSource, id, count)
    return exports.ox_inventory:CanCarryItem(targetSource, id, count)
end)

exports("GetInventoryItemCount", function(targetSource, id)
    return exports.ox_inventory:GetItemCount(targetSource, id)
end)
