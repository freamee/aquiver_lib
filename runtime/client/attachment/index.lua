local Attachment = require("runtime.client.attachment.Attachment")

local Service = {}

---@type table<number, table<string, AQC_Attachment>>
Service._attachments = {}

local eventPrefix = GetCurrentResourceName() .. "aqv:attachment:"
local revisions = {}
local clearRevisions = {}
local snapshotRevision = -1
local running = true

local function getRevision(targetSource, id)
    local playerRevisions = revisions[targetSource] or {}
    return math.max(snapshotRevision, clearRevisions[targetSource] or -1, playerRevisions[id] or -1)
end

local function setRevision(targetSource, id, revision)
    revisions[targetSource] = revisions[targetSource] or {}
    revisions[targetSource][id] = revision
end

local function remove(targetSource, id)
    local attachments = Service._attachments[targetSource]
    if not attachments then return end

    if attachments[id] then
        attachments[id]:destroy()
        attachments[id] = nil
    end

    if not next(attachments) then Service._attachments[targetSource] = nil end
end

local function publish(targetSource, id, data)
    local attachments = Service._attachments[targetSource] or {}
    if attachments[id] then
        attachments[id]:update(data)
    else
        attachments[id] = Attachment:new(targetSource, id, data)
    end
    Service._attachments[targetSource] = attachments
end

---@param targetSource number? Defaults to the local player.
---@param id string
---@return AQC_Attachment?
function Service.Get(targetSource, id)
    return Service.GetAll(targetSource)[id]
end

---@param targetSource number? Defaults to the local player.
---@return table<string, AQC_Attachment>
function Service.GetAll(targetSource)
    targetSource = targetSource or GetPlayerServerId(PlayerId())
    return Service._attachments[targetSource] or {}
end

---@param targetSource number? Defaults to the local player.
---@param id string
---@return boolean
function Service.Has(targetSource, id)
    return Service.Get(targetSource, id) ~= nil
end

-- Mutation methods request changes to the local player's server-owned attachments.
-- Requests are asynchronous; the server broadcast updates the cached instances.
local function request(operation, ...)
    if running then TriggerServerEvent(eventPrefix .. "request", operation, ...) end
end

---@param id string
---@param position vector3
---@param rotation vector3
---@param boneIndex number
function Service.Modify(id, position, rotation, boneIndex)
    request("Modify", id, position, rotation, boneIndex)
end

---@param id string
---@param boneIndex number
function Service.SetBoneIndex(id, boneIndex)
    request("SetBoneIndex", id, boneIndex)
end

---@param id string
---@param position vector3
function Service.SetPosition(id, position)
    request("SetPosition", id, position)
end

---@param id string
---@param rotation vector3
function Service.SetRotation(id, rotation)
    request("SetRotation", id, rotation)
end

---@param id string
---@param newState boolean
function Service.SetCollisionState(id, newState)
    request("SetCollisionState", id, newState)
end

---@param id string
---@param sfx string
---@param audioName string
---@param audioRef string
function Service.AddSfx(id, sfx, audioName, audioRef)
    request("AddSfx", id, sfx, audioName, audioRef)
end

---@param id string
---@param sfx string
function Service.RemoveSfx(id, sfx)
    request("RemoveSfx", id, sfx)
end

---@param id string
---@param ptfx string
---@param dictionary string
---@param name string
---@param position vector3
---@param rotation vector3
---@param scale number
function Service.AddPtfx(id, ptfx, dictionary, name, position, rotation, scale)
    request("AddPtfx", id, ptfx, dictionary, name, position, rotation, scale)
end

---@param id string
---@param ptfx string
function Service.RemovePtfx(id, ptfx)
    request("RemovePtfx", id, ptfx)
end

---@param id string
---@param ptfx string
---@param position vector3
---@param rotation vector3
---@param scale number
function Service.SetPtfxPosition(id, ptfx, position, rotation, scale)
    request("SetPtfxPosition", id, ptfx, position, rotation, scale)
end

---@param id string
function Service.Remove(id)
    request("Remove", id)
end

function Service.Clear()
    request("Clear")
end

RegisterNetEvent(eventPrefix .. "publish", function(targetSource, id, data, revision)
    if not running or revision <= getRevision(targetSource, id) then return end

    setRevision(targetSource, id, revision)
    publish(targetSource, id, data)
end)

RegisterNetEvent(eventPrefix .. "remove", function(targetSource, id, revision)
    if not running or revision <= getRevision(targetSource, id) then return end

    setRevision(targetSource, id, revision)
    remove(targetSource, id)
end)

RegisterNetEvent(eventPrefix .. "clear", function(targetSource, revision)
    if not running or revision <= math.max(snapshotRevision, clearRevisions[targetSource] or -1) then return end

    clearRevisions[targetSource] = revision
    local attachments = Service.GetAll(targetSource)
    for id in pairs(attachments) do
        if (revisions[targetSource] and revisions[targetSource][id] or -1) <= revision then
            remove(targetSource, id)
        end
    end
end)

RegisterNetEvent(eventPrefix .. "sync", function(snapshot, revision)
    if not running or revision <= snapshotRevision then return end

    -- Numeric source keys may arrive as strings after serialization.
    local players = {}
    for targetSource, attachments in pairs(snapshot) do
        players[tonumber(targetSource)] = attachments
    end

    for targetSource, attachments in pairs(Service._attachments) do
        local incoming = players[targetSource] or {}
        for id in pairs(attachments) do
            if not incoming[id] and (revisions[targetSource] and revisions[targetSource][id] or -1) <= revision then
                remove(targetSource, id)
            end
        end
    end

    for targetSource, attachments in pairs(players) do
        for id, data in pairs(attachments) do
            -- Keep any live update or deletion newer than this snapshot.
            if getRevision(targetSource, id) <= revision then
                publish(targetSource, id, data)
            end
        end
    end

    snapshotRevision = revision

    for targetSource, playerRevisions in pairs(revisions) do
        for id, value in pairs(playerRevisions) do
            if value <= revision then playerRevisions[id] = nil end
        end
        if not next(playerRevisions) then revisions[targetSource] = nil end
    end

    for targetSource, value in pairs(clearRevisions) do
        if value <= revision then clearRevisions[targetSource] = nil end
    end
end)

function Service.Destroy()
    running = false

    for _, attachments in pairs(Service._attachments) do
        for _, attachment in pairs(attachments) do attachment:destroy() end
    end

    Service._attachments = {}

    revisions = {}

    clearRevisions = {}
end

AddEventHandler("onResourceStop", function(resourceName)
    if resourceName == GetCurrentResourceName() then
        Service.Destroy()
    end
end)

Citizen.CreateThread(function()
    while running and not NetworkIsSessionStarted() do
        Citizen.Wait(250)
    end

    if not running then return end

    TriggerServerEvent(eventPrefix .. "requestSync")

    while running do
        for targetSource, attachments in pairs(Service._attachments) do
            local player = GetPlayerFromServerId(targetSource)
            local ped = 0
            if player ~= -1 and NetworkIsPlayerActive(player) then
                ped = GetPlayerPed(player)
                if ped == 0 or not DoesEntityExist(ped) then ped = 0 end
            end

            for _, attachment in pairs(attachments) do attachment:refresh(ped) end
        end

        Citizen.Wait(250)
    end
end)

return Service
