AQC = {}

AQC.Entity = require("modules.client.classes.index")
AQC.Animation = require("modules.client.animation.index")
AQC.Graphics = require("modules.client.game.Graphics")
AQC.Game = require("modules.client.game.Game")
AQC.GameplayCamera = require("modules.client.game.GameplayCamera")

---@param newState boolean
AQC.SetCursorState = function(newState)
    return exports.aquiver_lib:SetCursorState(newState)
end
AQC.GetCursorState = function()
    return exports.aquiver_lib:GetCursorState()
end
AQC.ToggleCursorState = function()
    return exports.aquiver_lib:ToggleCursorState()
end
