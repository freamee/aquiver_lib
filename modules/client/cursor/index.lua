local Cursor = {}

---@param newState boolean
function Cursor.Set(newState)
    return exports.aquiver_lib:SetCursorState(newState)
end

function Cursor.Get()
    return exports.aquiver_lib:GetCursorState()
end

function Cursor.Toggle()
    return exports.aquiver_lib:ToggleCursorState()
end

return Cursor
