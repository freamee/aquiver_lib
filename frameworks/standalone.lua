local isResourceRunning = require("runtime.shared.isResourceRunning")

if isResourceRunning("qbx_core") or isResourceRunning("es_extended") or isResourceRunning("qb-core") then return end

print("^4[Aquiver-CFX]^2 Framework: standalone")

exports("GetCash", function()
    return 0
end)

exports("AddCash", function()
    return false
end)

exports("RemoveCash", function()
    return false
end)

exports("GetName", function(targetSource)
    return GetPlayerName(targetSource) or "Unknown"
end)

exports("GetIdentifier", function(targetSource)
    return GetPlayerIdentifierByType(targetSource, "license")
end)

exports("Notification", function(targetSource, message, notificationType, title)
    if not GetPlayerName(targetSource) then return false end

    if notificationType == "info" or notificationType == "primary" then
        notificationType = "inform"
    end

    TriggerClientEvent("ox_lib:notify", targetSource, {
        title = title,
        description = message,
        type = notificationType or "inform",
    })

    return true
end)
