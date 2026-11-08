local CFXClient = {}

CFXClient.Entity = require("modules.client.classes.index")
CFXClient.Animation = require("modules.client.animation.index")
CFXClient.Graphics = require("modules.client.game.Graphics")
CFXClient.Game = require("modules.client.game.Game")
CFXClient.GameplayCamera = require("modules.client.game.GameplayCamera")

---@param newState boolean
CFXClient.SetCursorState = function(newState)
    return exports.aquiver_lib:SetCursorState(newState)
end
CFXClient.GetCursorState = function()
    return exports.aquiver_lib:GetCursorState()
end
CFXClient.ToggleCursorState = function()
    return exports.aquiver_lib:ToggleCursorState()
end

return CFXClient
