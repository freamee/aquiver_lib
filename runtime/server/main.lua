local Sound = require("runtime.server.sound.index")

exports("PlaySoundAt", function(...)
    return Sound.PlayAt(...)
end)
