local Entity = require("modules.client.classes.Entity")

---@class C_Ped : Entity
---@field private _entity number
local Ped = lib.class("C_Ped", Entity)

---@param modelHash string
---@param quaternion vector4
function Ped:constructor(modelHash, quaternion)
    self:super(
        CreatePed(
            1,
            modelHash,
            quaternion.x,
            quaternion.y,
            quaternion.z,
            quaternion.w,
            false,
            false
        )
    )
end

---@param newState boolean
function Ped:setInvincibleState(newState)
    SetEntityInvincible(self._entity, newState)
end

---@param newState boolean
function Ped:setBlockingOfNonTemporaryEvents(newState)
    SetBlockingOfNonTemporaryEvents(self._entity, newState)
end

---@param scenarioName string
function Ped:startScenario(scenarioName)
    TaskStartScenarioInPlace(
        self._entity,
        scenarioName,
        0,
        true
    )
end

return Ped
