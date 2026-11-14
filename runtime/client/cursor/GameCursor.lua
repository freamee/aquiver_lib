local GameCursor = {}
GameCursor._currentState = false

function GameCursor.Set(newState)
    if GameCursor._currentState == newState then return end

    GameCursor._currentState = newState

    TriggerEvent("aqv::onCursorStateChange", newState)

    Citizen.CreateThread(function()
        while GameCursor._currentState do
            if not IsNuiFocused() then
                SetMouseCursorThisFrame()
            end

            DisableAllControlActions(0)

            EnableControlAction(0, 30, true)
            EnableControlAction(0, 31, true)

            Citizen.Wait(0)
        end
    end)
end

function GameCursor.Get()
    return GameCursor._currentState
end

function GameCursor.Toggle()
    return GameCursor.Set(not GameCursor.Get())
end

RegisterCommand("AQV_TOGGLE_GAME_CURSOR_STATE", function()
    GameCursor.Toggle()
end, false)

RegisterKeyMapping("AQV_TOGGLE_GAME_CURSOR_STATE", "Game Interact Cursor", "keyboard", "m")

return GameCursor
