local Proficiency = {}

function Proficiency.IsResourceStarted()
    return GetResourceState("aqv_proficiency") == "started"
end

function Proficiency.IsReady()
    return Proficiency.IsResourceStarted()
end

---@param id string
function Proficiency.Serialize(id)
    return exports.aqv_proficiency:serialize(id)
end

function Proficiency.SerializeAll()
    return exports.aqv_proficiency:serializeAll()
end

return Proficiency
