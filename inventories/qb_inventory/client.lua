local isResourceRunning = require("runtime.shared.isResourceRunning")

if not isResourceRunning("qb-inventory") or isResourceRunning("ox_inventory") then return end

local QBCore = exports["qb-core"]:GetCoreObject()

local function getCount(id)
    local playerData = QBCore.Functions.GetPlayerData()
    local count = 0
    for _, item in pairs(playerData and playerData.items or {}) do
        if item.name == id then count = count + item.amount end
    end
    return count
end

exports("HasInventoryItem", function(id)
    return getCount(id) > 0
end)

exports("GetInventoryItemCount", getCount)
