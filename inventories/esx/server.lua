local isResourceRunning = require("runtime.shared.isResourceRunning")

if not isResourceRunning("es_extended")
    or isResourceRunning("ox_inventory")
    or isResourceRunning("qb-inventory")
    or isResourceRunning("ps-inventory")
    or isResourceRunning("qs-inventory") then
    return
end

local ESX = exports.es_extended:getSharedObject()

local function getCount(targetSource, id)
    local player = ESX.GetPlayerFromId(targetSource)
    local item = player and player.getInventoryItem(id)
    return item and item.count or 0
end

exports("AddInventoryItem", function(targetSource, id, count)
    local player = ESX.GetPlayerFromId(targetSource)
    if not player or not player.getInventoryItem(id) or not player.canCarryItem(id, count) then
        return false
    end
    player.addInventoryItem(id, count)
    return true
end)

exports("RemoveInventoryItem", function(targetSource, id, count)
    local player = ESX.GetPlayerFromId(targetSource)
    if not player or getCount(targetSource, id) < count then return false end
    player.removeInventoryItem(id, count)
    return true
end)

exports("HasInventoryItem", function(targetSource, id)
    return getCount(targetSource, id) > 0
end)

exports("CanCarryItem", function(targetSource, id, count)
    local player = ESX.GetPlayerFromId(targetSource)
    return player and player.getInventoryItem(id) and player.canCarryItem(id, count) or false
end)

exports("GetInventoryItemCount", getCount)
