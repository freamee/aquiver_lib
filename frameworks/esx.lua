local isResourceRunning = require("runtime.shared.isResourceRunning")

if not isResourceRunning("es_extended") or isResourceRunning("qbx_core") then return end

local ESX = exports.es_extended:getSharedObject()

print("^4[Aquiver-CFX]^2 Framework: es_extended")

exports("GetCash", function(targetSource)
    local player = ESX.GetPlayerFromId(targetSource)
    return player and player.getMoney() or 0
end)

exports("AddCash", function(targetSource, count)
    local player = ESX.GetPlayerFromId(targetSource)
    if not player then return false end

    -- ESX's money methods return nil after a successful mutation.
    return player.addMoney(count, "aquiver_lib") ~= false
end)

exports("RemoveCash", function(targetSource, count)
    local player = ESX.GetPlayerFromId(targetSource)
    if not player or player.getMoney() < count then return false end

    return player.removeMoney(count, "aquiver_lib") ~= false
end)

exports("GetName", function(targetSource)
    local player = ESX.GetPlayerFromId(targetSource)
    return (player and player.getName()) or GetPlayerName(targetSource) or "Unknown"
end)

exports("GetIdentifier", function(targetSource)
    local player = ESX.GetPlayerFromId(targetSource)
    return (player and player.getIdentifier()) or GetPlayerIdentifierByType(targetSource, "license")
end)

exports("Notification", function(targetSource, message, notificationType, title)
    local player = ESX.GetPlayerFromId(targetSource)
    if not player then return false end

    if notificationType == "inform" or notificationType == "primary" then
        notificationType = "info"
    end

    player.showNotification(message, notificationType or "info", nil, title)
    return true
end)
