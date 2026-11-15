local Sound = require("runtime.server.sound.index")
local Attachment = require("runtime.server.attachment.index")

for _, operation in ipairs({
    "Create", "Modify", "SetBoneIndex", "SetPosition", "SetRotation", "SetCollisionState",
    "AddSfx", "RemoveSfx", "AddPtfx", "RemovePtfx", "SetPtfxPosition", "Remove", "Clear",
    "Has", "Get", "GetAll", "Publish"
}) do
    exports("Attachment" .. operation, Attachment[operation])
end

exports("PlaySoundAt", function(...)
    return Sound.PlayAt(...)
end)

RegisterNetEvent("aqv:sound:playNet", function(position, range, audioName, audioRef)
    local playerSource = source
    local dimension = GetPlayerRoutingBucket(playerSource)

    Sound.PlayAt(
        position,
        dimension,
        range,
        audioName,
        audioRef
    )
end)
