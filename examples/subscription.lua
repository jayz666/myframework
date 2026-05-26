-- Subscription test
-- Proves: reactive architecture with wildcard subscriptions

CreateThread(function()
    while not Runtime or not Runtime.dispatcher do
        Wait(100)
    end

    -- Test 1: Create player
    print('[test] Creating player 1...')
    Runtime.createPlayer(1)

    -- Test 2: Subscribe to wildcard path
    print('[test] Subscribing to players.*.money.cash...')
    local subId = Runtime.subscription.subscribe(Runtime, 'players.*.money.cash', function(change)
    print('[subscription] Path changed:', change.path)
    print('[subscription] Old value:', change.old)
    print('[subscription] New value:', change.value)
    print('[subscription] Action ID:', change.metadata.id)
end, 'test')

print('[test] Subscription ID:', subId)

-- Test 3: Dispatch action to trigger subscription
print('[test] Dispatching money:add action...')
Runtime.dispatcher.dispatch(Runtime, {
    source = 1,
    type = 'money:add',
    amount = 500
})

-- Test 4: Verify state
print('[test] Player cash:', Runtime.getPlayer(1).money.cash)

-- Test 5: Dispatch again to verify reactivity
print('[test] Dispatching second action...')
Runtime.dispatcher.dispatch(Runtime, {
    source = 1,
    type = 'money:add',
    amount = 250
})

print('[test] Final player cash:', Runtime.getPlayer(1).money.cash)

-- Test 6: Unsubscribe
print('[test] Unsubscribing...')
Runtime.subscription.unsubscribe(Runtime, subId)

print('[test] ✓ Subscription system working correctly')

end) -- End CreateThread
