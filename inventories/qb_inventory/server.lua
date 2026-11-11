local isResourceRunning = require("runtime.shared.isResourceRunning")

if not isResourceRunning("qb-inventory") or isResourceRunning("ox_inventory") then return end

exports("AddInventoryItem", function(targetSource, id, count, metadata, slot)
    return exports["qb-inventory"]:AddItem(targetSource, id, count, slot or false, metadata or false, "aquiver_lib")
end)

exports("RemoveInventoryItem", function(targetSource, id, count)
    return exports["qb-inventory"]:RemoveItem(targetSource, id, count, false, "aquiver_lib")
end)

exports("HasInventoryItem", function(targetSource, id)
    return exports["qb-inventory"]:GetItemCount(targetSource, id) > 0
end)

exports("CanCarryItem", function(targetSource, id, count)
    return exports["qb-inventory"]:CanAddItem(targetSource, id, count)
end)

exports("GetInventoryItemCount", function(targetSource, id)
    return exports["qb-inventory"]:GetItemCount(targetSource, id)
end)
