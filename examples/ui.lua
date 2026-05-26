-- Runtime-Native UI Example
-- Demonstrates reactive UI orchestration through subscriptions
-- State changes → replicated diffs → UI subscriptions react automatically

CreateThread(function()
    while not Runtime or not Runtime.ui do
        Wait(100)
    end

    print('[example:ui] Starting runtime-native UI test')

    -- Test 1: Register UI channel
    print('[example:ui] Test 1: Registering inventory UI channel')
    Runtime.ui.registerUIChannel(Runtime, 'inventory', {
    maxSlots = 20,
    version = 1,
    slots = {}
})

print('[example:ui] Inventory channel registered')

-- Test 2: Subscribe player to UI channel
print('[example:ui] Test 2: Subscribing player 1 to inventory UI')
Runtime.ui.subscribeUI(Runtime, 1, 'inventory')

print('[example:ui] Player 1 subscribed to inventory UI')

-- Test 3: Update UI channel state
print('[example:ui] Test 3: Updating inventory UI state')
Runtime.ui.updateUI(Runtime, 'inventory', {
    slots = {
        {id = 1, item = 'water', quantity = 5},
        {id = 2, item = 'bread', quantity = 3}
    }
})

print('[example:ui] Inventory UI state updated')

-- Test 4: Get UI channel state
print('[example:ui] Test 4: Getting inventory UI state')
local uiState = Runtime.ui.getUIState(Runtime, 'inventory')

if uiState then
    print('[example:ui] UI State:', json.encode(uiState))
end

-- Test 5: Subscribe to inventory state changes (reactive UI)
print('[example:ui] Test 5: Setting up reactive UI subscription for inventory')
Runtime.subscription.subscribe(Runtime, 'players.1.inventory.*', function(change)
    print('[example:ui] Reactive UI update triggered')
    print('[example:ui]   Path:', change.path)
    print('[example:ui]   Value:', json.encode(change.value))
    
    -- Update UI channel automatically
    Runtime.ui.updateUI(Runtime, 'inventory', {
        lastUpdate = os.time(),
        lastChange = change.path
    })
end, 'example_ui_reactive')

print('[example:ui] Reactive UI subscription active')

-- Test 6: Trigger reactive UI update via inventory change
print('[example:ui] Test 6: Triggering reactive UI update via inventory dispatch')
Runtime.dispatcher.dispatch(Runtime, {
    source = 1,
    resource = 'example_ui',
    type = 'inventory:addItem',
    itemId = 'medkit',
    quantity = 1
})

print('[example:ui] Inventory dispatch sent (should trigger UI update)')

-- Test 7: Transactional UI update
print('[example:ui] Test 7: Transactional UI update (atomic UI transition)')
Runtime.transaction(function()
    Runtime.dispatcher.dispatch(Runtime, {
        source = 1,
        resource = 'example_ui',
        type = 'inventory:removeItem',
        slotId = 1,
        quantity = 2
    })
    
    Runtime.dispatcher.dispatch(Runtime, {
        source = 1,
        resource = 'example_ui',
        type = 'inventory:addItem',
        itemId = 'bandage',
        quantity = 1
    })
    
    -- UI updates atomically after transaction commits
end)

print('[example:ui] Transactional UI update completed')

-- Test 8: Get player UI subscriptions
print('[example:ui] Test 8: Getting player UI subscriptions')
local subs = Runtime.ui.getPlayerUISubscriptions(Runtime, 1)

for channel, sub in pairs(subs) do
    print(string.format('[example:ui]   Channel: %s, Subscribed: %d', channel, sub.subscribedAt))
end

-- Test 9: Get all UI channels
print('[example:ui] Test 9: Getting all UI channels')
local channels = Runtime.ui.getAllUIChannels(Runtime)

for name, channel in pairs(channels) do
    print(string.format('[example:ui]   Channel: %s, Version: %d', name, channel.version))
end

-- Test 10: Unsubscribe player from UI channel
print('[example:ui] Test 10: Unsubscribing player 1 from inventory UI')
Runtime.ui.unsubscribeUI(Runtime, 1, 'inventory')

print('[example:ui] Player 1 unsubscribed from inventory UI')

print('[example:ui] Runtime-native UI test complete')
print('[example:ui] Commands: /runtime_state, /runtime_timeline 10, /runtime_events')

end) -- End CreateThread
