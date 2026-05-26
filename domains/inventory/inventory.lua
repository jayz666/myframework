-- Inventory domain reducer
-- PURE reducer - no DB calls, no networking, no side effects
-- Returns diffs only - state mutations handled centrally
-- Nested state structure: players.source.inventory.slots

Inventory = {}

-- Helper: Find empty slot in inventory
local function findEmptySlot(inventory)
    if not inventory.slots then return nil end
    for slotId, slot in pairs(inventory.slots) do
        if not slot or not slot.itemId then
            return slotId
        end
    end
    return nil
end

-- Helper: Find slot by item ID
local function findSlotByItem(inventory, itemId)
    if not inventory.slots then return nil end
    for slotId, slot in pairs(inventory.slots) do
        if slot and slot.itemId == itemId then
            return slotId
        end
    end
    return nil
end

-- Add item to inventory
-- Action: {source, type = 'inventory:addItem', itemId, quantity, metadata}
function Inventory.addItem(context, state, action)
    local source = action.source
    local inventory = state.players[source].inventory
    
    if not inventory then
        return nil -- Inventory doesn't exist
    end
    
    -- Find empty slot
    local slotId = findEmptySlot(inventory)
    if not slotId then
        return nil -- No empty slots
    end
    
    -- Create slot diff
    return {
        {
            path = 'players.' .. source .. '.inventory.slots.' .. slotId,
            value = {
                itemId = action.itemId,
                quantity = action.quantity or 1,
                metadata = action.metadata or {}
            }
        }
    }
end

-- Remove item from inventory
-- Action: {source, type = 'inventory:removeItem', slotId, quantity}
function Inventory.removeItem(context, state, action)
    local source = action.source
    local inventory = state.players[source].inventory
    local slotId = action.slotId
    
    if not inventory or not inventory.slots or not inventory.slots[slotId] then
        return nil -- Slot doesn't exist
    end
    
    local slot = inventory.slots[slotId]
    local quantityToRemove = action.quantity or slot.quantity
    
    if quantityToRemove >= slot.quantity then
        -- Remove entire slot
        return {
            {
                path = 'players.' .. source .. '.inventory.slots.' .. slotId,
                value = nil
            }
        }
    else
        -- Reduce quantity
        local updatedSlot = table.clone(slot)
        updatedSlot.quantity = slot.quantity - quantityToRemove
        
        return {
            {
                path = 'players.' .. source .. '.inventory.slots.' .. slotId,
                value = updatedSlot
            }
        }
    end
end

-- Move item between slots
-- Action: {source, type = 'inventory:moveItem', fromSlot, toSlot}
function Inventory.moveItem(context, state, action)
    local source = action.source
    local inventory = state.players[source].inventory
    local fromSlot = action.fromSlot
    local toSlot = action.toSlot
    
    if not inventory or not inventory.slots then
        return nil
    end
    
    local fromItem = inventory.slots[fromSlot]
    local toItem = inventory.slots[toSlot]
    
    if not fromItem then
        return nil -- Source slot empty
    end
    
    -- Swap items
    local diffs = {}
    
    -- Move fromItem to toSlot
    table.insert(diffs, {
        path = 'players.' .. source .. '.inventory.slots.' .. toSlot,
        value = fromItem
    })
    
    -- Move toItem to fromSlot (or clear if toItem was empty)
    table.insert(diffs, {
        path = 'players.' .. source .. '.inventory.slots.' .. fromSlot,
        value = toItem
    })
    
    return diffs
end

-- Update slot metadata
-- Action: {source, type = 'inventory:updateSlot', slotId, metadata}
function Inventory.updateSlot(context, state, action)
    local source = action.source
    local inventory = state.players[source].inventory
    local slotId = action.slotId
    
    if not inventory or not inventory.slots or not inventory.slots[slotId] then
        return nil
    end
    
    local slot = inventory.slots[slotId]
    local updatedSlot = table.clone(slot)
    
    -- Merge metadata
    for key, value in pairs(action.metadata) do
        updatedSlot.metadata[key] = value
    end
    
    return {
        {
            path = 'players.' .. source .. '.inventory.slots.' .. slotId,
            value = updatedSlot
        }
    }
end

-- Clear inventory
-- Action: {source, type = 'inventory:clear'}
function Inventory.clear(context, state, action)
    local source = action.source
    local inventory = state.players[source].inventory
    
    if not inventory then
        return nil
    end
    
    -- Clear all slots
    local diffs = {}
    if inventory.slots then
        for slotId in pairs(inventory.slots) do
            table.insert(diffs, {
                path = 'players.' .. source .. '.inventory.slots.' .. slotId,
                value = nil
            })
        end
    end
    
    return diffs
end

-- Initialize inventory structure
-- Action: {source, type = 'inventory:initialize', slotCount}
function Inventory.initialize(context, state, action)
    local source = action.source
    local slotCount = action.slotCount or 20
    
    -- Create empty slots
    local slots = {}
    for i = 1, slotCount do
        slots[i] = nil -- Empty slot
    end
    
    return {
        {
            path = 'players.' .. source .. '.inventory',
            value = {
                slots = slots,
                maxSlots = slotCount,
                version = 1
            }
        }
    }
end

return Inventory
