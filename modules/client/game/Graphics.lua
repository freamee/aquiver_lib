local Color = require("modules.shared.Color")

local Graphics = {}

---@param position vector2
---@param text string
---@param scale number
---@param center boolean
---@param color? Color
function Graphics:drawTextThisFrame2D(position, text, scale, center, color)
    color = color or Color:new(255, 255, 255, 255)

    SetTextScale(0.0, scale)
    SetTextProportional(true)
    SetTextColour(
        color:getR(),
        color:getG(),
        color:getB(),
        color:getA()
    )
    SetTextCentre(center)

    SetTextOutline()
    SetTextDropShadow()

    BeginTextCommandDisplayText('STRING')
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayText(position.x, position.y)
end

---@param position vector3
---@param text string
---@param scale number
---@param center boolean
---@param color? Color
function Graphics:drawTextThisFrame3D(position, text, scale, center, color)
    color = color or Color:new(255, 255, 255, 255)

    SetTextScale(0.0, scale)
    SetTextProportional(true)
    SetTextColour(
        color:getR(),
        color:getG(),
        color:getB(),
        color:getA()
    )
    SetTextCentre(center)

    SetTextOutline()
    SetTextDropShadow()

    BeginTextCommandDisplayText('STRING')
    AddTextComponentSubstringPlayerName(text)
    SetDrawOrigin(position.x, position.y, position.z, 0)
    EndTextCommandDisplayText(0.0, 0.0)
    ClearDrawOrigin()
end

---@param type number
---@param position vector3
---@param scale? vector3
---@param color? Color
---@param rotation? vector3
---@param direction? vector3
---@param bobUpAndDown? boolean
---@param faceCamera? boolean
---@param rotate? boolean
function Graphics:drawMarker(type, position, scale, color, rotation, direction, bobUpAndDown, faceCamera, rotate)
    scale = scale or vector3(1.0, 1.0, 1.0)
    color = color or Color:new(255, 255, 255, 255)
    rotation = rotation or vector3(0, 0, 0)
    direction = direction or vector(0, 0, 0)
    bobUpAndDown = bobUpAndDown or false
    faceCamera = faceCamera or false
    rotate = rotate or false

    DrawMarker(
        type,
        position.x,
        position.y,
        position.z,
        direction.x,
        direction.y,
        direction.z,
        rotation.x,
        rotation.y,
        rotation.z,
        scale.x,
        scale.y,
        scale.z,
        color:getR(),
        color:getG(),
        color:getB(),
        color:getA(),
        bobUpAndDown,
        faceCamera,
        2,
        rotate,
        nil,
        nil,
        false
    )
end

---@param textureDict string
---@param textureName string
---@param position vector3
---@param scale number
---@param color Color
---@param heading? number
function Graphics:drawSprite3D(textureDict, textureName, position, scale, color, heading)
    local result, screenX, screenY = GetScreenCoordFromWorldCoord(position.x, position.y, position.z)

    if not result then return end

    local camPos = GetFinalRenderedCamCoord()

    local distance = #(camPos - position)

    scale = (scale / distance) * 5

    self:drawSprite2D(textureDict, textureName, vector2(screenX, screenY), scale, color, heading)
end

---@param textureDict string
---@param textureName string
---@param position vector2
---@param scale number
---@param color Color
---@param heading? number
function Graphics:drawSprite2D(textureDict, textureName, position, scale, color, heading)
    color = color or Color:new(255, 255, 255, 255)
    heading = heading or 0

    local textureResolution = GetTextureResolution(textureDict, textureName)
    local screenX, screenY = GetScreenActiveResolution()
    local baseSize = 32

    local scaleWidth = (baseSize / textureResolution.x) * scale
    local scaleHeight = (baseSize / textureResolution.y) * scale

    local screenScaleWidth = scaleWidth * (textureResolution.x / screenX)
    local screenScaleHeight = scaleHeight * (textureResolution.y / screenY)

    if HasStreamedTextureDictLoaded(textureDict) then
        DrawSprite(
            textureDict,
            textureName,
            position.x,
            position.y,
            screenScaleWidth,
            screenScaleHeight,
            heading,
            color:getR(),
            color:getG(),
            color:getB(),
            color:getA()
        )
    else
        RequestStreamedTextureDict(textureDict, true)
    end
end

---@param position vector3
---@param percentage number
---@param width? number
---@param height? number
---@param border? number
---@param color? Color
---@param bgColor? Color
function Graphics:drawBar3D(position, percentage, width, height, border, color, bgColor)
    local result, screenX, screenY = GetScreenCoordFromWorldCoord(
        position.x,
        position.y,
        position.z
    )

    if result then
        self:drawBar2D(
            vector2(screenX, screenY),
            percentage,
            width,
            height,
            border,
            color,
            bgColor
        )
    end
end

---@param position vector2
---@param percentage number
---@param width? number
---@param height? number
---@param border? number
---@param color? Color
---@param bgColor? Color
function Graphics:drawBar2D(position, percentage, width, height, border, color, bgColor)
    width             = width or 0.03
    height            = height or 0.0065
    border            = border or 0.001
    color             = color or Color:new(255, 255, 255, 255)
    bgColor           = bgColor or Color:new(25, 25, 25, 200)
    percentage        = percentage or 0

    local aspectRatio = GetScreenAspectRatio(false)

    local x, y        = table.unpack(position)

    width             = width / aspectRatio

    -- Border
    DrawRect(
        x,
        y,
        width + border * 2,
        height + border * 2,
        bgColor:getR(),
        bgColor:getG(),
        bgColor:getB(),
        bgColor:getA()
    )

    -- Background
    DrawRect(x, y, width, height, 15, 15, 15, a)

    -- Content
    DrawRect(
        x - (width / 2) * (1 - percentage / 100),
        y,
        (width * percentage) / 100,
        height,
        color:getR(),
        color:getG(),
        color:getB(),
        color:getA()
    )
end

---@param position vector3
---@param scale number
---@param cb fun()
---@param sprite? [string, string, number, [number, number, number, number]]
---@param text? string
---@param interactionDistance? number
function Graphics:drawInteractive3D(position, scale, cb, sprite, text, interactionDistance)
    local response, screenX, screenY = GetScreenCoordFromWorldCoord(position.x, position.y, position.z)

    if response then
        self:drawInteractive2D(
            position,
            vector2(screenX, screenY),
            scale,
            cb,
            sprite,
            text,
            interactionDistance
        )
    end
end

---@param worldPosition vector3
---@param position vector2
---@param scale number
---@param cb fun()
---@param sprite? [string, string, number, [number, number, number, number]]
---@param text? string
---@param interactionDistance? number
function Graphics:drawInteractive2D(worldPosition, position, scale, cb, sprite, text, interactionDistance)
    interactionDistance = interactionDistance or 5.0

    local localPed = PlayerPedId()
    local localPosition = GetEntityCoords(localPed)
    local distanceTo = #(localPosition - worldPosition)

    local alpha = math.floor((1.0 - math.min(distanceTo / interactionDistance, 1.0)) * 255)

    if alpha <= 0 then
        return
    end

    local aspectRatio = GetScreenAspectRatio(false)
    local width = scale / aspectRatio
    local height = scale

    local cursorX, cursorY = GetNuiCursorPosition()
    local screenX, screenY = GetActiveScreenResolution()

    cursorX = cursorX / screenX
    cursorY = cursorY / screenY

    local isHovering =
        cursorX >= position.x - width / 2 and
        cursorX <= position.x + width / 2 and
        cursorY >= position.y - height / 2 and
        cursorY <= position.y + height / 2

    local drawColor = isHovering and Color:new(50, 50, 50, alpha) or Color:new(25, 25, 25, alpha)

    self:drawSprite2D(
        "aquiver_cfx",
        "interaction_bg",
        position,
        0.75,
        drawColor
    )

    if sprite then
        local textureDict, textureName, spriteScale, spriteColor = table.unpack(sprite)

        spriteColor = {
            spriteColor[1],
            spriteColor[2],
            spriteColor[3],
            alpha
        }

        self:drawSprite2D(
            textureDict,
            textureName,
            position,
            spriteScale,
            Color:new(spriteColor[1], spriteColor[2], spriteColor[3], spriteColor[4])
        )
    end

    if isHovering then
        if text then
            self:drawTextThisFrame2D(
                vector2(cursorX + 0.02, cursorY + 0.02),
                text,
                0.2,
                true
            )
        end

        if IsDisabledControlJustPressed(0, 24) then
            cb()
        end
    end
end

return Graphics
