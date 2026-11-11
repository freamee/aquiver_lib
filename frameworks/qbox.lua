local isResourceRunning = require("runtime.shared.isResourceRunning")

if not isResourceRunning("qbx_core") then return end

print("^4[Aquiver-CFX]^2 Framework: qbx_core")

exports("GetCash", function(targetSource)
    return exports.qbx_core:GetMoney(targetSource, "cash") or 0
end)

exports("AddCash", function(targetSource, count)
    return exports.qbx_core:AddMoney(targetSource, "cash", count, "aquiver_lib") == true
end)

exports("RemoveCash", function(targetSource, count)
    if (exports.qbx_core:GetMoney(targetSource, "cash") or 0) < count then return false end

    return exports.qbx_core:RemoveMoney(targetSource, "cash", count, "aquiver_lib") == true
end)

exports("GetName", function(targetSource)
    local player = exports.qbx_core:GetPlayer(targetSource)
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
    local player = exports.qbx_core:GetPlayer(targetSource)
    return (player and player.PlayerData and player.PlayerData.citizenid)
        or GetPlayerIdentifierByType(targetSource, "license")
end)

exports("Notification", function(targetSource, message, notificationType, title)
    if not exports.qbx_core:GetPlayer(targetSource) then return false end

    if notificationType == "info" or notificationType == "primary" then
        notificationType = "inform"
    end

    exports.qbx_core:Notify(targetSource, title or message, notificationType or "inform", nil, title and message or nil)
    return true
end)
