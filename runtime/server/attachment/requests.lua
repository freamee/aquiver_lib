local function stringArgument(value)
    if type(value) == "string" and #value > 0 and #value <= 128 then
        return value
    end
end

local function finiteNumber(value)
    -- These values are eventually passed to natives as 32-bit floats.
    local maximum = 3.4028234663852886e38
    return type(value) == "number" and value == value and value >= -maximum and value <= maximum
end

local function vectorArgument(value)
    local valueType = type(value)
    if valueType ~= "vector3" and valueType ~= "table" then return end
    if not finiteNumber(value.x) or not finiteNumber(value.y) or not finiteNumber(value.z) then return end

    return vector3(value.x, value.y, value.z)
end

local function boneArgument(value)
    if finiteNumber(value) and value % 1 == 0 and value >= -1 and value <= 65535 then
        return value
    end
end

local function booleanArgument(value)
    if type(value) == "boolean" then return value end
end

local function scaleArgument(value)
    if finiteNumber(value) and value > 0 then return value end
end

-- Only these operations may be requested by clients, always for their own source.
local operations = {
    Modify = { vectorArgument, vectorArgument, boneArgument },
    SetBoneIndex = { boneArgument },
    SetPosition = { vectorArgument },
    SetRotation = { vectorArgument },
    SetCollisionState = { booleanArgument },
    AddSfx = { stringArgument, stringArgument, stringArgument },
    RemoveSfx = { stringArgument },
    AddPtfx = { stringArgument, stringArgument, stringArgument, vectorArgument, vectorArgument, scaleArgument },
    RemovePtfx = { stringArgument },
    SetPtfxPosition = { stringArgument, vectorArgument, vectorArgument, scaleArgument },
    Remove = {},
    Clear = {}
}

---@param service table
---@param eventPrefix string
return function(service, eventPrefix)
    RegisterNetEvent(eventPrefix .. "request", function(operation, id, ...)
        if type(operation) ~= "string" then return end
        local validators = operations[operation]
        if not validators then return end

        -- The target is supplied by FiveM, never accepted from the request payload.
        local targetSource = tonumber(source)
        if not targetSource or targetSource <= 0 then return end

        if operation == "Clear" then
            if id ~= nil or select("#", ...) ~= 0 then return end
            if next(service.GetAll(targetSource)) then service.Clear(targetSource) end
            return
        end

        if not stringArgument(id) or not service.Get(targetSource, id) then return end
        if select("#", ...) ~= #validators then return end

        local arguments = { ... }
        for index, validate in ipairs(validators) do
            local value = validate(arguments[index])
            if value == nil then return end
            arguments[index] = value
        end

        service[operation](targetSource, id, table.unpack(arguments, 1, #validators))
    end)
end
