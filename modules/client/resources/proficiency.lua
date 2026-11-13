local Proficiency = {}

function Proficiency.IsResourceStarted()
    return GetResourceState("aqv_proficiency") == "started"
end

function Proficiency.IsReady()
    return Proficiency.IsResourceStarted()
end

---@param id string
function Proficiency.Get(id)
    return exports.aqv_proficiency:get(id)
end

function Proficiency.GetAll()
    return exports.aqv_proficiency:getAll()
end

---@param id string
function Proficiency.Serialize(id)
    return exports.aqv_proficiency:serialize(id)
end

function Proficiency.SerializeAll()
    return exports.aqv_proficiency:serializeAll()
end

function Proficiency.GetPoints()
    return exports.aqv_proficiency:getPoints()
end

---@param id string
function Proficiency.GetLevel(id)
    return exports.aqv_proficiency:getLevel(id)
end

return Proficiency
