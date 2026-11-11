local Sound = require("runtime.server.sound.index")

require("runtime.server.frameworks.esx")
require("runtime.server.frameworks.qbcore")

exports("PlaySoundAt", function(...)
    return Sound.PlayAt(...)
end)
