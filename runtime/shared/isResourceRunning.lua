local function isResourceRunning(resource)
    local state = GetResourceState(resource)
    return state == "started" or state == "starting"
end

return isResourceRunning
