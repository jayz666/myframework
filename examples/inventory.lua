-- Inventory domain example/test
-- Demonstrates nested state, atomic transactions, replication batching, reactive UI

CreateThread(function()
    while not Runtime or not Runtime.dispatcher do
        Wait(100)
    end

    print('[example:inventory] Starting inventory domain test')

    -- Test 1: Initialize inventory for player 1
    print('[example:inventory] Test 1: Initializing inventory for player 1')
    local success, result = Runtime.dispatcher.dispatch(Runtime, {
    source = 1,
    resource = 'example_inventory',
    type = 'inventory:initialize',
    slotCount = 10
})

if success then
    print('[example:inventory] Inventory initialized')
else
    print('[example:inventory] Initialization failed:', result.message)
end

-- Test 2: Add item to inventory
print('[example:inventory] Test 2: Adding item to slot 1')
success, result = Runtime.dispatch({
    source = 1,
    resource = 'example_inventory',
    type = 'inventory:addItem',
    itemId = 'water',
    quantity = 5,
    metadata = {quality = 100}
})

if success then
    print('[example:inventory] Item added successfully')
end

-- Test 3: Add another item
print('[example:inventory] Test 3: Adding another item')
success, result = Runtime.dispatch({
    source = 1,
    resource = 'example_inventory',
    type = 'inventory:addItem',
    itemId = 'bread',
    quantity = 3,
    metadata = {quality = 80}
})

if success then
    print('[example:inventory] Item added successfully')
end

-- Test 4: Check inventory state
print('[example:inventory] Test 4: Checking inventory state')
local state = Runtime.getState()
local inventory = state.players[1].inventory

if inventory then
    print('[example:inventory] Inventory found:')
    print('[example:inventory]   Max Slots:', inventory.maxSlots)
    print('[example:inventory]   Version:', inventory.version)
    for slotId, slot in pairs(inventory.slots) do
        if slot then
            print(string.format('[example:inventory]   Slot %d: %s x%d', slotId, slot.itemId, slot.quantity))
        end
    end
end

-- Test 5: Atomic transaction - add and remove
print('[example:inventory] Test 5: Atomic transaction (add + remove)')
Runtime.transaction(function()
    -- Add item
    Runtime.dispatch({
        source = 1,
        resource = 'example_inventory',
        type = 'inventory:addItem',
        itemId = 'medkit',
        quantity = 1
    })
    
    -- Remove water
    Runtime.dispatch({
        source = 1,
        resource = 'example_inventory',
        type = 'inventory:removeItem',
        slotId = 1,
        quantity = 2
    })
end)

print('[example:inventory] Transaction completed')

-- Test 6: Move item between slots
print('[example:inventory] Test 6: Moving item between slots')
success, result = Runtime.dispatch({
    source = 1,
    resource = 'example_inventory',
    type = 'inventory:moveItem',
    fromSlot = 2,
    toSlot = 5
})

if success then
    print('[example:inventory] Item moved successfully')
end

-- Test 7: Transaction with rollback simulation
print('[example:inventory] Test 7: Transaction with rollback')
local txSuccess, txResult = Runtime.transaction(function()
    Runtime.dispatch({
        source = 1,
        resource = 'example_inventory',
        type = 'inventory:addItem',
        itemId = 'weapon_pistol',
        quantity = 1
    })
    
    -- Simulate error that would trigger rollback
    error('Simulated error for rollback test')
end)

if not txSuccess then
    print('[example:inventory] Transaction rolled back as expected:', txResult)
end

-- Test 8: Reactive UI subscription
print('[example:inventory] Test 8: Setting up reactive UI subscription')
local subId = Runtime.subscription.subscribe(Runtime, 'players.1.inventory.slots.*', function(change)
    print('[example:inventory] UI Update:', change.path)
    if change.value then
        print('[example:inventory]   Item:', change.value.itemId, 'Qty:', change.value.quantity)
    else
        print('[example:inventory]   Slot cleared')
    end
end, 'example_inventory_ui')

print('[example:inventory] Subscription ID:', subId)

-- Test 9: Trigger UI update
print('[example:inventory] Test 9: Triggering UI update')
Runtime.dispatch({
    source = 1,
    resource = 'example_inventory',
    type = 'inventory:updateSlot',
    slotId = 1,
    metadata = {quality = 90}
})

-- Test 10: Replication subscription
print('[example:inventory] Test 10: Setting up replication')
Runtime.replicationSubscribe(1, 'players.1.inventory.*')
print('[example:inventory] Replication subscription created')

-- Test 11: Check transaction history
print('[example:inventory] Test 11: Checking transaction history')
local txHistory = Runtime.getTransactionHistory()
print('[example:inventory] Total transactions:', #txHistory)

-- Test 12: Event timeline
print('[example:inventory] Test 12: Checking inventory events')
local inventoryEvents = Runtime.getEventHistoryByCategory('dispatch')
print('[example:inventory] Dispatch events:', #inventoryEvents or 0)

end) -- End CreateThread


print('[example:inventory] Inventory domain test complete')
print('[example:inventory] Commands: /runtime_state, /runtime_player 1, /runtime_timeline 10')
