local isResourceRunning = require("runtime.shared.isResourceRunning")

if not isResourceRunning("qb-core") or isResourceRunning("qbx_core") or isResourceRunning("es_extended") then return end

local QBCore = exports["qb-core"]:GetCoreObject()

print("^4[Aquiver-CFX]^2 Framework: qb-core")

exports("GetCash", function(targetSource)
    local player = QBCore.Functions.GetPlayer(targetSource)
    return player and player.Functions.GetMoney("cash") or 0
end)

exports("AddCash", function(targetSource, count)
    local player = QBCore.Functions.GetPlayer(targetSource)
    if not player then return false end

    return player.Functions.AddMoney("cash", count, "aquiver_lib") == true
end)

exports("RemoveCash", function(targetSource, count)
    local player = QBCore.Functions.GetPlayer(targetSource)
    if not player or (player.Functions.GetMoney("cash") or 0) < count then return false end

    return player.Functions.RemoveMoney("cash", count, "aquiver_lib") == true
end)

exports("GetName", function(targetSource)
    local player = QBCore.Functions.GetPlayer(targetSource)
    local charinfo = player and player.PlayerData and player.PlayerData.charinfo

    if charinfo then
        local firstName = charinfo.firstname or charinfo.firstName
        local lastName = charinfo.lastname or charinfo.lastName

        if firstName and lastName then
            return firstName .. " " .. lastName
        end
    end

    return GetPlayerName(targetSource) or "Unknown"
end)

exports("GetIdentifier", function(targetSource)
    local player = QBCore.Functions.GetPlayer(targetSource)
    return (player and player.PlayerData and player.PlayerData.citizenid)
        or GetPlayerIdentifierByType(targetSource, "license")
end)

exports("Notification", function(targetSource, message, notificationType, title)
    local player = QBCore.Functions.GetPlayer(targetSource)
    if not player then return false end

    if notificationType == "inform" or notificationType == "info" then
        notificationType = "primary"
    end

    local text = title and { text = title, caption = message } or message
    player.Functions.Notify(text, notificationType or "primary")
    return true
end)
