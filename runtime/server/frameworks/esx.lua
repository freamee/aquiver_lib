local resourceState = GetResourceState("es_extended")

if resourceState ~= "started" and resourceState ~= "starting" then
    return
end

local ESX = exports.es_extended:getSharedObject()

print("^4[Aquiver-CFX]^2 Framework: es_extended")

exports("GetCash", function(targetSource)
    local player = ESX.GetPlayerFromId(targetSource)

    if player then
        return player.getMoney()
    end

    return 0
end)

exports("AddCash", function(targetSource, count)
    local player = ESX.GetPlayerFromId(targetSource)

    if player then
        return player.addMoney(count)
    end

    return false
end)

exports("RemoveCash", function(targetSource, count)
    local player = ESX.GetPlayerFromId(targetSource)

    if player then
        return player.removeMoney(count)
    end

    return false
end)

exports("GetName", function(targetSource)
    local player = ESX.GetPlayerFromId(targetSource)

    if player then
        return player.getName()
    end

    return GetPlayerName(targetSource)
end)

exports("GetIdentifier", function(targetSource)
    local player = ESX.GetPlayerFromId(targetSource)

    if player then
        return player.getIdentifier()
    end

    return GetPlayerIdentifierByType(targetSource, "license")
end)

exports("Notification", function(targetSource, message, type, title)
    local player = ESX.GetPlayerFromId(targetSource)

    if player then
        return player.showNotification(message, type, nil, title)
    end
end)
