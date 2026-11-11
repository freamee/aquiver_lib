local isResourceRunning = require("runtime.shared.isResourceRunning")

if not isResourceRunning("qb-core")
    or isResourceRunning("qbx_core")
    or isResourceRunning("ox_inventory")
    or isResourceRunning("qb-inventory")
    or isResourceRunning("ps-inventory")
    or isResourceRunning("qs-inventory")
    or isResourceRunning("es_extended") then
    return
end

-- Legacy QB inventory methods; modern QBCore needs a separate inventory resource.
local QBCore = exports["qb-core"]:GetCoreObject()

local function getCount(targetSource, id)
    local player = QBCore.Functions.GetPlayer(targetSource)
    local count = 0
    for _, item in pairs(player and player.PlayerData.items or {}) do
        if item.name == id then count = count + item.amount end
    end
    return count
end

exports("AddInventoryItem", function(targetSource, id, count, metadata, slot)
    local player = QBCore.Functions.GetPlayer(targetSource)
    if not player or not player.Functions.AddItem then return false end
    return player.Functions.AddItem(id, count, slot or false, metadata or false)
end)

exports("RemoveInventoryItem", function(targetSource, id, count)
    local player = QBCore.Functions.GetPlayer(targetSource)
    if not player or not player.Functions.RemoveItem then return false end
    for _, item in pairs(player.PlayerData.items or {}) do
        if item.name == id and item.amount >= count then
            return player.Functions.RemoveItem(id, count, item.slot)
        end
    end
    return false
end)

exports("HasInventoryItem", function(targetSource, id)
    return getCount(targetSource, id) > 0
end)

exports("CanCarryItem", function(targetSource, id, count)
    local player = QBCore.Functions.GetPlayer(targetSource)
    if not player then return false end
    local canCarry = player.Functions.CanCarryItem or player.Functions.CanAddItem
    return canCarry and canCarry(id, count) or false
end)

exports("GetInventoryItemCount", getCount)
