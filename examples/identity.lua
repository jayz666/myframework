-- Identity domain example/test
-- Demonstrates identity lifecycle, hydration, persistence, and capabilities

CreateThread(function()
    while not Runtime or not Runtime.dispatcher do
        Wait(100)
    end

    print('[example:identity] Starting identity domain test')

    -- Test 1: Create a session manually
    print('[example:identity] Test 1: Creating session for source 999')
    local success, result = Runtime.dispatcher.dispatch(Runtime, {
    source = 999,
    resource = 'example_identity',
    type = 'identity:createSession',
    name = 'TestPlayer',
    identifiers = {'license:abc123', 'discord:456'}
})

if success then
    print('[example:identity] Session created successfully')
    print('[example:identity] Action ID:', result.metadata.id)
else
    print('[example:identity] Session creation failed:', result.message)
end

-- Test 2: Update session
print('[example:identity] Test 2: Updating session')
success, result = Runtime.dispatch({
    source = 999,
    resource = 'example_identity',
    type = 'identity:updateSession',
    updates = {
        customField = 'test_value',
        playtime = 1200
    }
})

if success then
    print('[example:identity] Session updated successfully')
end

-- Test 3: Check session state
print('[example:identity] Test 3: Checking session state')
local state = Runtime.getState()
local session = state.sessions[999]

if session then
    print('[example:identity] Session found:')
    print('[example:identity]   Name:', session.name)
    print('[example:identity]   Status:', session.status)
    print('[example:identity]   Custom Field:', session.customField)
else
    print('[example:identity] Session not found')
end

-- Test 4: Test capability denial (without capability)
print('[example:identity] Test 4: Testing capability denial')
Runtime.grantCapability('example_identity', 'dispatch.economy', 'system', 'Test grant')

success, result = Runtime.dispatch({
    source = 999,
    resource = 'example_identity',
    type = 'identity:updateSession',
    updates = {test = 'should fail'}
})

-- This should work since we have dispatch.identity capability
if success then
    print('[example:identity] Dispatch succeeded (has capability)')
end

-- Test 5: Test transaction with identity
print('[example:identity] Test 5: Transaction with identity operations')
Runtime.transaction(function()
    Runtime.dispatch({
        source = 999,
        resource = 'example_identity',
        type = 'identity:updateSession',
        updates = {transactionField = 'test'}
    })
    
    Runtime.dispatch({
        source = 999,
        resource = 'example_identity',
        type = 'identity:setStatus',
        status = 'testing'
    })
end)

print('[example:identity] Transaction completed')

-- Test 6: Check transaction history
print('[example:identity] Test 6: Checking transaction history')
local txHistory = Runtime.getTransactionHistory()
print('[example:identity] Total transactions:', #txHistory)

-- Test 7: Test replication subscription
print('[example:identity] Test 7: Subscribing to identity replication')
Runtime.replicationSubscribe(999, 'sessions.999.*')
print('[example:identity] Replication subscription created')

-- Test 8: Test event timeline
print('[example:identity] Test 8: Checking event timeline')
local identityEvents = Runtime.getEventHistoryByCategory('dispatch')
print('[example:identity] Dispatch events:', #identityEvents or 0)

print('[example:identity] Identity domain test complete')
print('[example:identity] Commands: /identity_save [id], /identity_hydrate [id], /identity_setdata [id] [key] [value]')

end) -- End CreateThread
