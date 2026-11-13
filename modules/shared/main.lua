AQ = {}

AQ.Debug = false

AQ.Math = require("modules.shared.math.index")
AQ.Animation = require("modules.shared.animation.index")
AQ.Timing = require("modules.shared.timing.index")
AQ.Tick = require("modules.shared.Tick")
AQ.SmoothNumber = require("modules.shared.SmoothNumber")
AQ.Color = require("modules.shared.Color")
AQ.Log = require("modules.shared.Log")

AQ.IsShowcaseServer = function()
    return GetConvarBool("aquiver_showcase_server", false)
end
