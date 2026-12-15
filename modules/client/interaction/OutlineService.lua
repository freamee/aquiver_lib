local OutlineService = {}
---@type { owner: any, entity: number, priority: number }|nil
local current
local SHADER = 1

---@private
function OutlineService:reset()
    if current and DoesEntityExist(current.entity) then
        SetEntityDrawOutline(current.entity, false)
    end

    current = nil
end

---Release only this caller's selection, without clearing another service's outline.
---@param owner any Stable caller identity (service table or string).
function OutlineService:clear(owner)
    if current and current.owner == owner then
        self:reset()
    end
end

---Call before destroying a highlighted prop.
function OutlineService:clearEntity(entity)
    if current and current.entity == entity then
        self:reset()
    end
end

---@param owner any Stable caller identity.
---@param entity? number Script handle; nil clears this owner's selection.
---@param priority? number Higher priorities take precedence.
function OutlineService:set(owner, entity, priority)
    if not entity or entity == 0 or not DoesEntityExist(entity) then
        self:clear(owner)
        return
    end

    if current and not DoesEntityExist(current.entity) then
        self:reset()
    end

    priority = priority or 0

    if current and current.owner ~= owner and current.priority > priority then
        return
    end

    if current and (current.entity ~= entity or current.owner ~= owner) then
        self:reset()
    end

    SetEntityDrawOutlineShader(SHADER)
    SetEntityDrawOutlineColor(94, 207, 196, 255)
    SetEntityDrawOutline(entity, true)

    current = {
        owner = owner,
        entity = entity,
        priority = priority
    }
end

AddEventHandler("onResourceStop", function(resource)
    if resource == GetCurrentResourceName() then
        OutlineService:reset()
    end
end)

return OutlineService
