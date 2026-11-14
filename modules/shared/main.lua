AQ = {}

AQ.Debug = false

AQ.Math = lib.load("modules.shared.math.index")
AQ.Animation = lib.load("modules.shared.animation.index")
AQ.Timing = lib.load("modules.shared.timing.index")
AQ.Tick = lib.load("modules.shared.Tick")
AQ.SmoothNumber = lib.load("modules.shared.SmoothNumber")
AQ.Color = lib.load("modules.shared.Color")
AQ.Log = lib.load("modules.shared.Log")

AQ.IsShowcaseServer = function()
    return GetConvarBool("aquiver_showcase_server", false)
end
