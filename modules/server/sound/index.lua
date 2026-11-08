local Sound = {}

---@param position vector3
---@param dimension number
---@param range number
---@param audioName string
---@param audioRef string
function Sound.PlaySoundAt(position, dimension, range, audioName, audioRef)
    return exports.aquiver_lib:PlaySoundAt(position, dimension, range, audioName, audioRef)
end

return Sound
