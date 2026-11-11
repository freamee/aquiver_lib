local isResourceRunning = require("runtime.shared.isResourceRunning")

if not isResourceRunning("ps-inventory")
    or isResourceRunning("ox_inventory")
    or isResourceRunning("qb-inventory") then
    return
end

-- Project Sloth Inventory v2 exports.
local function getCount(targetSource, id)
    local count = 0
    for _, item in pairs(exports["ps-inventory"]:GetPlayerInventory(targetSource) or {}) do
        if item.name == id then count = count + item.amount end
    end
    return count
end

exports("AddInventoryItem", function(targetSource, id, count, metadata)
    return exports["ps-inventory"]:AddItem(targetSource, id, count, nil, metadata, "aquiver_lib")
end)

exports("RemoveInventoryItem", function(targetSource, id, count)
    -- V2 can remove an undersized stack and still return true; select one that fits.
    for _, item in pairs(exports["ps-inventory"]:GetPlayerInventory(targetSource) or {}) do
        if item.name == id and item.amount >= count then
            return exports["ps-inventory"]:RemoveItem(targetSource, id, count, item.slot)
        end
    end
    return false
end)

exports("HasInventoryItem", function(targetSource, id)
    return getCount(targetSource, id) > 0
end)

exports("CanCarryItem", function(targetSource, id, count)
    -- The provider checks weight; AddItem also checks slot availability.
    if not exports["ps-inventory"]:ItemExists(id) then return false end
    return exports["ps-inventory"]:CanCarryItem(targetSource, id, count)
end)

exports("GetInventoryItemCount", getCount)
