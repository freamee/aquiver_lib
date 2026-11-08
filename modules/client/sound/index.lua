local Sound = {}

---@param position vector3
---@param range number
---@param audioName string
---@param audioRef string
function Sound.PlaySoundAt(position, range, audioName, audioRef)
    exports.aquiver_lib:PlaySoundAt(position, range, audioName, audioRef)
end

--- Sends an event to the server and broadcast it to the nearby players in range.
---@param position vector3
---@param range number
---@param audioName string
---@param audioRef string
function Sound.PlaySoundAtNet(position, range, audioName, audioRef)
    return exports.aquiver_lib:PlaySoundAtNet(position, range, audioName, audioRef)
end

return Sound
