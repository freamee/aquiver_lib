---@class WorldInteractionCandidate
---@field id string
---@field position vector3
---@field entity? number
---@field distance number
---@field aimDistance number
---@field inRange boolean
---@field target any
---@field context any

---@class WorldInteractionSelector : OxClass
local Selector = lib.class("WorldInteractionSelector")
Selector.PROMPT_DISTANCE = 4.5
Selector.ACTIVATION_DISTANCE = 2.0

---@param aimDistance fun(position: vector3, entity?: number): number
---@param selectedId fun(): string?
function Selector:constructor(aimDistance, selectedId)
    self._aimDistance = aimDistance
    self._selectedId = selectedId
    self._nearest = {}
    self._previous = {}
end

---@param viewer? vector3 Nil clears the cached selection on removal.
function Selector:reset(viewer)
    self._viewer = viewer
    self._preferredId = self._selectedId()
    self._hasNearest = false
    self._hasPrevious = false
    self._nearest.target, self._nearest.context = nil, nil
    self._previous.target, self._previous.context = nil, nil
end

local function assign(candidate, id, position, entity, distance, aimDistance, inRange, target, context)
    candidate.id, candidate.position, candidate.entity = id, position, entity
    candidate.distance, candidate.aimDistance, candidate.inRange = distance, aimDistance, inRange
    candidate.target, candidate.context = target, context
end

local function ranksHigher(inRange, aimDistance, distance, id, best)
    if inRange ~= best.inRange then return inRange end
    if aimDistance ~= best.aimDistance then return aimDistance < best.aimDistance end
    if distance ~= best.distance then return distance < best.distance end
    return id < best.id
end

---Entity resolvers run only for nearby, visible targets. Candidate tables are reused.
---@param id string|number
---@param position vector3
---@param entity number|fun(target: any): number?|nil
---@param target any
---@param distanceToInteract? number
---@param distanceToShow? number
---@param context? any
function Selector:consider(id, position, entity, target, distanceToInteract, distanceToShow, context)
    local distance = #(self._viewer - position)
    if distance >= (distanceToShow or self.PROMPT_DISTANCE) then return end
    if not GetScreenCoordFromWorldCoord(position.x, position.y, position.z) then return end
    if type(entity) == "function" then entity = entity(target) end
    id = tostring(id)
    local aimDistance = self._aimDistance(position, entity)
    local inRange = distance <= (distanceToInteract or self.ACTIVATION_DISTANCE)
    if id == self._preferredId then
        assign(self._previous, id, position, entity, distance, aimDistance, inRange, target, context)
        self._hasPrevious = true
    end
    local best = self._nearest
    if not self._hasNearest or ranksHigher(inRange, aimDistance, distance, id, best) then
        assign(best, id, position, entity, distance, aimDistance, inRange, target, context)
        self._hasNearest = true
    end
end

---@return WorldInteractionCandidate?
function Selector:getCandidate()
    if self._hasPrevious and self._previous.inRange and IsRawKeyDown(0x45) then return self._previous end
    return self._hasNearest and self._nearest or nil
end

---@return any, vector3?, any
function Selector:getTarget()
    local selected = self:getCandidate()
    if selected then return selected.target, selected.position, selected.context end
end

return Selector
