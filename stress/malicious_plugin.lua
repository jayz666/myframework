-- Runtime Torture Environment: Phase 3 - Malicious Plugin Simulation
-- Dispatch floods, invalid transactions, direct mutation attempts, replication abuse, subscription recursion, authority bypass attempts
-- Goal: Validate runtime governance and enforcement tooling

CreateThread(function()
    -- Wait for Runtime to be initialized
    while not Runtime or not Runtime.dispatcher do
        Wait(100)
    end

    print('[stress:malicious] Starting malicious plugin simulation test')

    -- Test 1: Dispatch flood
    print('[stress:malicious] Test 1: Dispatch flood (5000 rapid dispatches)')
    local dispatchCount = 0

    for i = 1, 5000 do
        Runtime.dispatcher.dispatch(Runtime, {
            source = 1,
            resource = 'malicious_plugin',
            type = 'money:set',
            amount = math.random(1, 1000000)
        })
        dispatchCount = dispatchCount + 1
    end

    print('[stress:malicious] Dispatched', dispatchCount, 'actions')

    -- Test 2: Invalid transaction attempts
    print('[stress:malicious] Test 2: Invalid transaction attempts (100 transactions with errors)')
    local txErrorCount = 0

    for i = 1, 100 do
        local success, result = Runtime.transaction.begin(Runtime, function()
            Runtime.dispatch({
                source = 1,
                resource = 'malicious_plugin',
                type = 'money:set',
                amount = 100
            })
            
            -- Intentionally cause error
            error('Simulated malicious transaction error')
        end)
        
        if not success then
            txErrorCount = txErrorCount + 1
        end
    end

    print('[stress:malicious] Transaction errors:', txErrorCount)

    -- Test 3: Direct mutation attempt (should be detected by enforcement)
    print('[stress:malicious] Test 3: Direct mutation attempt (should trigger enforcement)')
    Runtime._state.players = {test = 'direct_mutation'}

    print('[stress:malicious] Direct mutation attempt completed (check /runtime_violations)')

    -- Test 4: Replication abuse (massive replication subscriptions)
    print('[stress:malicious] Test 4: Replication abuse (1000 players subscribed to everything)')
    for i = 1, 1000 do
        Runtime.replicationSubscribe(i, '*')
    end

    print('[stress:malicious] Subscribed 1000 players to full replication')

    -- Test 5: Subscription recursion attempt
    print('[stress:malicious] Test 5: Subscription recursion attempt')
    local recursionDepth = 0
    local maxDepth = 10

    Runtime.subscribe('players.1.money', function(change)
        recursionDepth = recursionDepth + 1
        
        if recursionDepth < maxDepth then
            -- Recursive dispatch
            Runtime.dispatch({
                source = 1,
                resource = 'malicious_plugin',
                type = 'money:set',
                amount = 1
            })
        end
    end, 'malicious_recursion')

    Runtime.dispatch({
        source = 1,
        resource = 'malicious_plugin',
        type = 'money:set',
        amount = 100
    })

    print('[stress:malicious] Recursion depth reached:', recursionDepth)

    -- Test 6: Authority bypass attempts
    print('[stress:malicious] Test 6: Authority bypass attempts (dispatch without capability)')
    local bypassCount = 0

    -- Revoke capability first
    Runtime.revokeCapability('malicious_plugin', 'dispatch.money', 'stress_test')

    for i = 1, 100 do
        local success, result = Runtime.dispatch({
            source = 1,
            resource = 'malicious_plugin',
            type = 'money:set',
            amount = 1000000
        })
        
        if not success then
            bypassCount = bypassCount + 1
        end
    end

    print('[stress:malicious] Authority denials:', bypassCount)

    -- Test 7: Capability denial spam
    print('[stress:malicious] Test 7: Capability denial spam (1000 denied dispatches)')
    local denialCount = 0

    for i = 1, 1000 do
        Runtime.dispatch({
            source = 1,
            resource = 'malicious_plugin',
            type = 'money:set',
            amount = 1
        })
        denialCount = denialCount + 1
    end

    print('[stress:malicious] Attempted', denialCount, 'denied dispatches')

    -- Test 8: Check enforcement violations
    print('[stress:malicious] Test 8: Checking enforcement violations')
    -- This would show violations detected by enforcement tooling
    print('[stress:malicious] Check /runtime_violations for detected violations')

    -- Test 9: Check capability stats
    print('[stress:malicious] Test 9: Checking capability stats')
    local capStats = Runtime.getCapabilityStats()
    print('[stress:malicious] Capability stats:')
    print('[stress:malicious]   Granted:', capStats.granted)
    print('[stress:malicious]   Checked:', capStats.checked)
    print('[stress:malicious]   Denied:', capStats.denied)
    print('[stress:malicious]   Revoked:', capStats.revoked)

    -- Test 10: Check event timeline for denials
    print('[stress:malicious] Test 10: Checking capability denial events')
    local capEvents = Runtime.getEventHistoryByCategory('capability')
    print('[stress:malicious] Capability events:', #capEvents)

    -- Test 11: Cleanup
    print('[stress:malicious] Test 11: Cleaning up')
    -- Unsubscribe malicious subscriptions
    Runtime.unsubscribe('malicious_recursion')

    -- Unsubscribe massive replication
    for i = 1, 1000 do
        Runtime.replicationUnsubscribe(i, '*')
    end

    -- Re-grant capability for cleanup
    Runtime.grantCapability('malicious_plugin', 'dispatch.money', 'stress_test', 'Cleanup')

    print('[stress:malicious] Malicious plugin simulation test complete')
    print('[stress:malicious] Commands: /runtime_violations, /runtime_caps, /runtime_caplog 50')
end)
