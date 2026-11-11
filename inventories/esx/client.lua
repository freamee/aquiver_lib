local isResourceRunning = require("runtime.shared.isResourceRunning")

if not isResourceRunning("es_extended")
    or isResourceRunning("ox_inventory")
    or isResourceRunning("qb-inventory")
    or isResourceRunning("ps-inventory")
    or isResourceRunning("qs-inventory") then
    return
end

local ESX = exports.es_extended:getSharedObject()

local function getCount(id)
    local playerData = ESX.GetPlayerData()
    local count = 0
    for _, item in pairs(playerData and playerData.inventory or {}) do
        if item.name == id then count = count + item.count end
    end
    return count
end

exports("HasInventoryItem", function(id)
    return getCount(id) > 0
end)

exports("GetInventoryItemCount", getCount)
