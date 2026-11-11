local isResourceRunning = require("runtime.shared.isResourceRunning")

if not isResourceRunning("qs-inventory")
    or isResourceRunning("ox_inventory")
    or isResourceRunning("qb-inventory")
    or isResourceRunning("ps-inventory") then
    return
end

local function getCount(targetSource, id)
    return exports["qs-inventory"]:GetItemTotalAmount(targetSource, id) or 0
end

exports("AddInventoryItem", function(targetSource, id, count, metadata, slot)
    local before = getCount(targetSource, id)
    local success = exports["qs-inventory"]:AddItem(targetSource, id, count, slot, metadata)
    if success ~= nil then return success end
    return getCount(targetSource, id) == before + count
end)

exports("RemoveInventoryItem", function(targetSource, id, count)
    for _, item in pairs(exports["qs-inventory"]:GetItemsByName(targetSource, id) or {}) do
        if item.amount >= count then
            local before = getCount(targetSource, id)
            local success = exports["qs-inventory"]:RemoveItem(targetSource, id, count, item.slot)
            if success ~= nil then return success end
            return getCount(targetSource, id) == before - count
        end
    end
    return false
end)

exports("HasInventoryItem", function(targetSource, id)
    return getCount(targetSource, id) > 0
end)

exports("CanCarryItem", function(targetSource, id, count)
    return exports["qs-inventory"]:CanCarryItem(targetSource, id, count)
end)

exports("GetInventoryItemCount", getCount)
