local CFXShared = {}

CFXShared.Debug = false

CFXShared.Math = require("modules.shared.math.index")
CFXShared.Animation = require("modules.shared.animation.index")
CFXShared.Timing = require("modules.shared.timing.index")
CFXShared.Tick = require("modules.shared.Tick")
CFXShared.SmoothNumber = require("modules.shared.SmoothNumber")
CFXShared.Color = require("modules.shared.Color")

CFXShared.IsShowcaseServer = function()
    return GetConvarBool("aquiver_showcase_server", false)
end

return CFXShared
