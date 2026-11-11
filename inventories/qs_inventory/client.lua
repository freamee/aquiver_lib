local isResourceRunning = require("runtime.shared.isResourceRunning")

if not isResourceRunning("qs-inventory")
    or isResourceRunning("ox_inventory")
    or isResourceRunning("qb-inventory")
    or isResourceRunning("ps-inventory") then
    return
end

local function getCount(id)
    return exports["qs-inventory"]:Search(id) or 0
end

exports("HasInventoryItem", function(id)
    return getCount(id) > 0
end)

exports("GetInventoryItemCount", getCount)
