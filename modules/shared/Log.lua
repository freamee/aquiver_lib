local Enabled = false

---@param str string
local function Out(str)
    if not Enabled then
        return
    end

    print(
        ("^4[Aquiver-CFX]^2: %s"):format(str)
    )
end

return {
    Enabled = Enabled,
    Out = Out
}
