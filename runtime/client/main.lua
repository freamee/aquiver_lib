local Cursor = require("runtime.client.cursor.GameCursor")
local Sound = require("runtime.client.sound.index")

local txd = CreateRuntimeTxd("aquiver_lib")
CreateRuntimeTextureFromImage(txd, "interaction_bg", "txd/interaction_bg.png")

RegisterFontFile("rajdhani-bold")
local font = RegisterFontId("Rajdhani")

print("Created Runtime Texture Image")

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
    return Cursor:set(...)
end)
exports("GetCursorState", function()
    return Cursor:get()
end)
exports("ToggleCursorState", function()
    return Cursor:toggle()
end)

-- ---@param position vector2
-- ---@param text string
-- ---@param scale number
-- ---@param center boolean
-- function DrawText2D(position, text, scale, center)
--     SetTextFont(font)
--     SetTextProportional(true)
--     SetTextColour(
--         255,
--         255,
--         255,
--         255
--     )
--     SetTextCentre(center)

--     SetTextOutline()
--     SetTextDropShadow()

--     BeginTextCommandDisplayText('STRING')
--     AddTextComponentSubstringPlayerName(text)
--     EndTextCommandDisplayText(position.x, position.y)
-- end

-- Citizen.CreateThread(function()
--     while true do
--         DrawText2D(vector2(0.5, 0.5), "ÁQÚWÜÚÓŰŰŰ", 1.0, true)

--         Citizen.Wait(0)
--     end
-- end)
