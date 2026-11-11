local Cursor = require("runtime.client.cursor.GameCursor")
local Sound = require("runtime.client.sound.index")

local txd = CreateRuntimeTxd("aquiver_lib")
CreateRuntimeTextureFromImage(txd, "interaction_bg", "txd/interaction_bg.png")

-- Sound
exports("PlaySoundAt", function(...)
    return Sound.PlayAt(...)
end)
exports("PlaySoundAtNet", function(...)
    return Sound.PlayAtNet(...)
end)
RegisterNetEvent("aqv:sound:playAt", function(...)
    return Sound.PlayAt(...)
end)

-- Cursor
exports("SetCursorState", function(...)
    return Cursor.Set(...)
end)
exports("GetCursorState", function()
    return Cursor.Get()
end)
exports("ToggleCursorState", function()
    return Cursor.Toggle()
end)
