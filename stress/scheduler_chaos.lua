-- Runtime Torture Environment: Phase 1 - Scheduler Destruction
-- Intentionally create catastrophic orchestration pressure
-- Goal: Find where philosophy breaks under pressure

-- Wait for Runtime to be initialized
CreateThread(function()
    while not Runtime or not Runtime.subscription do
        Wait(100)
    end
    print('[stress:scheduler] Starting scheduler destruction test')

    -- Test 1: Subscription explosion
    print('[stress:scheduler] Test 1: Subscription explosion (1000 subscriptions)')
    local subscriptionIds = {}

    for i = 1, 1000 do
        local subId = Runtime.subscription.subscribe(Runtime, 'players.1.money', function(change)
            -- Do nothing - just creating subscription pressure
        end, 'stress_subscription_' .. i)
        table.insert(subscriptionIds, subId)
    end

    print('[stress:scheduler] Created', #subscriptionIds, 'subscriptions')

    -- Test 2: Dispatch spam
    print('[stress:scheduler] Test 2: Dispatch spam (1000 rapid dispatches)')
    local dispatchCount = 0

    for i = 1, 1000 do
        Runtime.dispatcher.dispatch(Runtime, {
            source = 1,
            resource = 'stress_scheduler',
            type = 'money:set',
            amount = math.random(100, 1000)
        })
        dispatchCount = dispatchCount + 1
    end

    print('[stress:scheduler] Dispatched', dispatchCount, 'actions')

    -- Test 3: Transaction storm
    print('[stress:scheduler] Test 3: Transaction storm (100 rapid transactions)')
    local txCount = 0

    for i = 1, 100 do
        Runtime.transaction.begin(Runtime, function()
            Runtime.dispatcher.dispatch(Runtime, {
                source = 1,
                resource = 'stress_scheduler',
                type = 'money:set',
                amount = 100
            })
            Runtime.dispatcher.dispatch(Runtime, {
                source = 1,
                resource = 'stress_scheduler',
                type = 'inventory:addItem',
                itemId = 'test_item',
                quantity = 1
            })
        end)
        txCount = txCount + 1
    end

    print('[stress:scheduler] Executed', txCount, 'transactions')

    -- Test 4: Delayed task pileup
    print('[stress:scheduler] Test 4: Delayed task pileup (1000 delayed tasks)')
    local taskCount = 0

    for i = 1, 1000 do
        Runtime.scheduleDelayed({
            type = 'stress_task',
            owner = 'stress_scheduler',
            fn = function()
                -- Do nothing - just creating queue pressure
            end
        }, math.random(1, 100))
        taskCount = taskCount + 1
    end

    print('[stress:scheduler] Scheduled', taskCount, 'delayed tasks')

    -- Test 5: Immediate task flood
    print('[stress:scheduler] Test 5: Immediate task flood (1000 immediate tasks)')
    local immediateCount = 0

    for i = 1, 1000 do
        Runtime.scheduleImmediate({
            type = 'stress_immediate',
            owner = 'stress_scheduler',
            fn = function()
                -- Do nothing - just creating queue pressure
            end
        })
        immediateCount = immediateCount + 1
    end

    print('[stress:scheduler] Scheduled', immediateCount, 'immediate tasks')

    -- Test 6: Recursive orchestration attempt (should be detected)
    print('[stress:scheduler] Test 6: Recursive orchestration attempt')
    Runtime.subscribe('players.1.money', function(change)
        -- Try to dispatch from within subscription (recursive orchestration)
        Runtime.dispatch({
            source = 1,
            resource = 'stress_scheduler',
            type = 'money:set',
            amount = 1
        })
    end, 'stress_recursive')

    Runtime.dispatch({
        source = 1,
        resource = 'stress_scheduler',
        type = 'money:set',
        amount = 500
    })

    print('[stress:scheduler] Recursive orchestration attempt completed')

    -- Test 7: Check scheduler stats after chaos
    print('[stress:scheduler] Test 7: Checking scheduler stats after chaos')
    Wait(100) -- Wait for scheduler to process

    local stats = Runtime.getSchedulerStats()
    print('[stress:scheduler] Scheduler stats:')
    print('[stress:scheduler]   Tick:', stats.tick)
    print('[stress:scheduler]   Immediate queue size:', stats.immediateQueueSize)
    print('[stress:scheduler]   Delayed queue size:', stats.delayedQueueSize)
    print('[stress:scheduler]   Total processed:', stats.totalProcessed)
    print('[stress:scheduler]   Total failed:', stats.totalFailed)

    -- Test 8: Check event timeline
    print('[stress:scheduler] Test 8: Checking event timeline')
    local events = Runtime.getEventHistoryByCategory('scheduler')
    print('[stress:scheduler] Scheduler events:', #events)

    -- Test 9: Cleanup subscriptions
    print('[stress:scheduler] Test 9: Cleaning up subscriptions')
    for _, subId in ipairs(subscriptionIds) do
        Runtime.unsubscribe(subId)
    end

    print('[stress:scheduler] Subscriptions cleaned up')

    -- Test 10: Check final scheduler state
    print('[stress:scheduler] Test 10: Checking final scheduler state')
    local finalStats = Runtime.getSchedulerStats()
    print('[stress:scheduler] Final scheduler stats:')
    print('[stress:scheduler]   Tick:', finalStats.tick)
    print('[stress:scheduler]   Immediate queue size:', finalStats.immediateQueueSize)
    print('[stress:scheduler]   Delayed queue size:', finalStats.delayedQueueSize)
    print('[stress:scheduler]   Total processed:', finalStats.totalProcessed)
    print('[stress:scheduler]   Total failed:', finalStats.totalFailed)

    print('[stress:scheduler] Scheduler destruction test complete')
    print('[stress:scheduler] Commands: /runtime_timeline 50, /runtime_events, /runtime_scheduler_stats')
end)
