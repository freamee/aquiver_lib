local DrawInteractionPrompt = require("modules.client.interaction.DrawInteractionPrompt")
local OutlineService = require("modules.client.interaction.OutlineService")
local Selector = require("modules.client.interaction.WorldInteractionSelector")

local Service = {}
local PROMPT_DISTANCE = Selector.PROMPT_DISTANCE
local ACTIVATION_DISTANCE = Selector.ACTIVATION_DISTANCE
local HOLD_DURATION = 1000

local providers = {}
local running = false
local selection = {}
local promptOptions = {}
local aimOrigin, aimDirection, aimRay, aimEntity
local reticleOpacity = 0.0
---@type (fun(ped: number): boolean)|nil
local availabilityCheck

---Add an application-level availability check for prompts and activation.
---@param check? fun(ped: number): boolean
function Service:setAvailabilityCheck(check)
    availabilityCheck = check
end

local function drawReticle(visible, inRange)
    local target = visible and (inRange and 0.9 or 0.4) or 0.0
    local step = GetFrameTime() / 0.15
    if reticleOpacity < target then
        reticleOpacity = math.min(target, reticleOpacity + step)
    else
        reticleOpacity = math.max(target, reticleOpacity - step)
    end
    if reticleOpacity <= 0.0 then return end

    if not HasStreamedTextureDictLoaded("mpinventory") then
        RequestStreamedTextureDict("mpinventory", false)
        return
    end

    local width, height = GetActiveScreenResolution()
    local alpha = math.floor(reticleOpacity * 200)

    DrawSprite(
        "mpinventory",
        "in_world_circle",
        0.5,
        0.5,
        8 / width,
        8 / height,
        0.0,
        255,
        255,
        255,
        alpha
    )
end

local function updateAim(ped)
    aimOrigin = GetFinalRenderedCamCoord()
    local rotation = GetFinalRenderedCamRot(2)
    local pitch, yaw = math.rad(rotation.x), math.rad(rotation.z)
    aimDirection = vector3(-math.sin(yaw) * math.cos(pitch), math.cos(yaw) * math.cos(pitch), math.sin(pitch))
    if aimRay then
        local status, hit, _, _, entity = GetShapeTestResult(aimRay)
        if status == 1 then return end
        aimEntity = status == 2 and (hit == true or hit == 1) and entity or nil
    end
    local destination = aimOrigin + aimDirection * 10.0
    aimRay = StartShapeTestRay(aimOrigin.x, aimOrigin.y, aimOrigin.z,
        destination.x, destination.y, destination.z, 19, ped, 7)
end

---@param position vector3
---@param entity? number
---@return number
function Service:getAimDistance(position, entity)
    if not aimOrigin then return math.huge end
    if entity and entity == aimEntity then return -1 end
    local offset = position - aimOrigin
    local along = offset.x * aimDirection.x + offset.y * aimDirection.y + offset.z * aimDirection.z
    if along <= 0 then return math.huge end
    return #(offset - aimDirection * along)
end

local selector = Selector:new(function(position, entity) return Service:getAimDistance(position, entity) end,
    function() return selection.id end)

local function canUsePrompts(ped)
    return not IsNuiFocused() and not IsPauseMenuActive()
        and not IsEntityDead(ped) and not IsPedRagdoll(ped)
        and (not availabilityCheck or availabilityCheck(ped))
end

local function collectCandidates(viewer, canInteract)
    for name, registration in pairs(providers) do
        local source = registration.source
        local interaction
        -- Legacy callbacks may still update props/status while prompts are blocked.
        if type(source) == "function" then
            interaction = source(viewer, canInteract)
        elseif canInteract then
            interaction = source
        end
        if canInteract and interaction and interaction:isAvailable(viewer) then
            selector:consider(name, interaction:getPosition(),
                interaction.getEntity, interaction,
                interaction.distanceToInteract, interaction.distanceToShow, name)
        end
    end
end

local function clearAim()
    aimOrigin, aimDirection, aimRay, aimEntity = nil, nil, nil, nil
end

local function rememberSelection(candidate)
    selection.id = candidate and candidate.id
    selection.provider = candidate and candidate.context
end

local function activate(name, registration, interaction, action)
    registration.pending = true
    Citizen.CreateThread(function()
        local ok, err = pcall(function()
            if providers[name] ~= registration or not canUsePrompts(PlayerPedId()) then return end

            local currentViewer = GetEntityCoords(PlayerPedId())
            if interaction:canActivate(currentViewer) then
                interaction.activate(action)
            end
        end)
        registration.pending = false
        if not ok then
            print(("WorldInteraction '%s' failed: %s"):format(name, err))
        end
    end)
end

local function showPrompt(candidate, viewer)
    local name = candidate.context
    local registration = providers[name]
    local interaction = candidate.target
    promptOptions.targetId = candidate.id
    promptOptions.title = interaction:getTitle()
    promptOptions.viewerPosition = viewer
    promptOptions.distanceToShow = interaction.distanceToShow or PROMPT_DISTANCE
    promptOptions.distanceToInteract = interaction.distanceToInteract or ACTIVATION_DISTANCE
    promptOptions.holdDuration = interaction.holdDuration or HOLD_DURATION

    local inRange, action = DrawInteractionPrompt(candidate.position, interaction:getContent(), promptOptions)
    drawReticle(true, inRange)

    local outlineEntity
    if inRange and not action and not registration.pending then
        outlineEntity = candidate.entity
    end
    OutlineService:set(Service, outlineEntity)

    if action and not registration.pending then
        activate(name, registration, interaction, action)
    end
end

local function update()
    local ped = PlayerPedId()
    local viewer = GetEntityCoords(ped)
    local canInteract = canUsePrompts(ped)

    selector:reset(viewer)
    if canInteract then
        updateAim(ped)
    else
        clearAim()
    end
    collectCandidates(viewer, canInteract)

    local candidate = selector:getCandidate()
    rememberSelection(candidate)
    if candidate then
        showPrompt(candidate, viewer)
        return
    end

    if not canInteract then reticleOpacity = 0.0 end
    drawReticle(false, false)
    OutlineService:clear(Service)
end

---@param name string
---@param provider WorldInteraction|fun(viewer: vector3, canInteract: boolean): WorldInteraction?
function Service:register(name, provider)
    providers[name] = { source = provider, pending = false }
    if running then return end

    running = true
    Citizen.CreateThread(function()
        while next(providers) do
            update()
            Citizen.Wait(0)
        end
        running = false
    end)
end

---@param name string
---@param expected? any Only remove this exact registration (safe after replacement).
function Service:remove(name, expected)
    local registration = providers[name]
    if not registration or (expected and registration.source ~= expected) then return end
    providers[name] = nil
    if selection.provider == name then
        rememberSelection(nil)
        OutlineService:clear(self)
    end
    if not next(providers) then
        clearAim()
        reticleOpacity = 0.0
        selector:reset(nil)
    end
end

return Service
