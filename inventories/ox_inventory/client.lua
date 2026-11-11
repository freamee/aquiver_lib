local isResourceRunning = require("runtime.shared.isResourceRunning")

if not isResourceRunning("ox_inventory") then return end

local function getCount(id)
    return exports.ox_inventory:GetItemCount(id) or 0
end

exports("HasInventoryItem", function(id)
    return getCount(id) > 0
end)

exports("GetInventoryItemCount", getCount)
