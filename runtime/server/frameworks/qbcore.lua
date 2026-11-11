local resourceState = GetResourceState("qb-core")

if resourceState ~= "started" and resourceState ~= "starting" then
    return
end

print("^4[Aquiver-CFX]^2 Framework: qb-core")

local QBCore = exports["qb-core"]:GetCoreObject()

exports("GetCash", function(targetSource)
    local player = QBCore.Functions.GetPlayer(targetSource)

    if player then
        return player.Functions.GetMoney("cash")
    end

    return 0
end)

exports("AddCash", function(targetSource, count)
    local player = QBCore.Functions.GetPlayer(targetSource)

    if player then
        return player.Functions.AddMoney("cash", count)
    end

    return false
end)

exports("RemoveCash", function(targetSource, count)
    local player = QBCore.Functions.GetPlayer(targetSource)

    if player then
        return player.Functions.RemoveMoney("cash", count)
    end

    return false
end)

exports("GetName", function(targetSource)
    local player = QBCore.Functions.GetPlayer(targetSource)

    if not player or not player.PlayerData or not player.PlayerData.charinfo then
        return GetPlayerName(targetSource) or "Unknown"
    end

    local charinfo = player.PlayerData.charinfo
    local firstName = charinfo.firstName
    local lastName = charinfo.lastName

    if firstName and lastName then
        return firstName .. " " .. lastName
    end

    return GetPlayerName(targetSource) or "Unknown"
end)

exports("GetIdentifier", function(targetSource)
    local player = QBCore.Functions.GetPlayer(targetSource)

    if player then
        return player.PlayerData.citizenid
    end

    return GetPlayerIdentifierByType(targetSource, "license")
end)

exports("Notification", function(targetSource, message, type, title)
    local player = QBCore.Functions.GetPlayer(targetSource)

    if player then
        return player.Functions.Notify(message, type)
    end
end)
