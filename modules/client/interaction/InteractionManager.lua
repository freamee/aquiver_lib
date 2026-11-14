local Interaction = require("modules.client.interaction.Interaction")
local Tick = require("modules.shared.Tick")

local Service = {}
---@type table<string, AQC_Interaction>
Service._entities = {}
Service._tick = Tick:new(function()
    Service.onTick()
end, 0)

---@param options InteractionOptions
function Service.Create(options)
    assert(not Service._entities[options.id], "Interaction already exists.")

    local interaction = Interaction:new(options)

    Service._entities[interaction.id] = interaction

    return interaction
end

---@param id string
function Service.Remove(id)
    Service._entities[id] = nil
end

---@param id string
function Service.Get(id)
    return Service._entities[id]
end

function Service.onTick()
    local sleep = 250

    local localPed = PlayerPedId()
    local localPosition = GetEntityCoords(localPed)


    Citizen.Wait(sleep)
end

return Service

-- CreateThread(function()
--     while true do
--         local sleep = 250

--         local ped = PlayerPedId()
--         local playerPosition = GetEntityCoords(ped)

--         local visible = {}
--         local closestHovered = nil
--         local closestDistance = math.huge

--         local cursorX, cursorY = GetNuiCursorPosition()
--         local resolutionX, resolutionY = GetActiveScreenResolution()

--         if resolutionX > 0 and resolutionY > 0 then
--             cursorX = cursorX / resolutionX
--             cursorY = cursorY / resolutionY
--         end

--         local aspectRatio = GetScreenAspectRatio(false)

--         for _, interaction in pairs(Manager._interactions) do
--             if interaction.enabled then
--                 local distance = #(playerPosition - interaction.position)

--                 if distance < interaction.distance then
--                     local success, x, y = GetScreenCoordFromWorldCoord(
--                         interaction.position.x,
--                         interaction.position.y,
--                         interaction.position.z
--                     )

--                     if success then
--                         sleep = 0

--                         local alpha = math.floor(
--                             (1.0 - distance / interaction.distance) * 255
--                         )

--                         local width = interaction.scale / aspectRatio
--                         local height = interaction.scale

--                         local hovering =
--                             cursorX >= x - width / 2 and
--                             cursorX <= x + width / 2 and
--                             cursorY >= y - height / 2 and
--                             cursorY <= y + height / 2

--                         visible[#visible + 1] = {
--                             interaction = interaction,
--                             position = vector2(x, y),
--                             distance = distance,
--                             alpha = alpha
--                         }

--                         if hovering and distance < closestDistance then
--                             closestHovered = interaction
--                             closestDistance = distance
--                         end
--                     end
--                 end
--             end
--         end

--         for _, data in ipairs(visible) do
--             local interaction = data.interaction
--             local hovering = closestHovered == interaction

--             local color = hovering
--                 and Color:new(50, 50, 50, data.alpha)
--                 or Color:new(25, 25, 25, data.alpha)

--             Graphics.DrawSprite2D(
--                 "aquiver_cfx",
--                 "interaction_bg",
--                 data.position,
--                 interaction.scale,
--                 color
--             )

--             if interaction.sprite then
--                 local sprite = interaction.sprite

--                 local spriteColor = sprite.color or { 255, 255, 255, 255 }
--                 local spriteAlpha = math.floor(
--                     spriteColor[4] * data.alpha / 255
--                 )

--                 Graphics.DrawSprite2D(
--                     sprite.dict,
--                     sprite.name,
--                     data.position,
--                     interaction.scale * (sprite.scale or 0.75),
--                     Color:new(
--                         spriteColor[1],
--                         spriteColor[2],
--                         spriteColor[3],
--                         spriteAlpha
--                     )
--                 )
--             end

--             if hovering and interaction.text then
--                 Graphics.DrawText2D(
--                     vector2(cursorX + 0.02, cursorY + 0.02),
--                     interaction.text,
--                     0.2,
--                     true
--                 )
--             end
--         end

--         if closestHovered then
--             if IsDisabledControlJustPressed(0, 24) then
--                 closestHovered:click()
--             end
--         end

--         Wait(sleep)
--     end
-- end)

-- return Manager
