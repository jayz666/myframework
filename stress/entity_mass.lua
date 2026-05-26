-- Runtime Torture Environment: Phase 2 - Massive Entity Simulation
-- Thousands of entities, ownership migrations, sleeping/waking, replication culling
-- Goal: Test distributed simulation integrity

CreateThread(function()
    -- Wait for Runtime to be initialized
    while not Runtime or not Runtime.dispatcher do
        Wait(100)
    end

    print('[stress:entity] Starting massive entity simulation test')

    -- Test 1: Spawn thousands of entities
    print('[stress:entity] Test 1: Spawning 1000 entities')
    local entityCount = 0

    for i = 1, 1000 do
        local success, result = Runtime.dispatcher.dispatch(Runtime, {
            type = 'entities:create',
            entityType = 'vehicle',
            position = {
                x = math.random(0, 5000),
                y = math.random(0, 5000),
                z = math.random(0, 100)
            },
            rotation = {x = 0, y = 0, z = math.random(0, 360)},
            metadata = {
                model = 'adder',
                color = 'stress_test'
            }
        })
        
        if success then
            entityCount = entityCount + 1
        end
    end

    print('[stress:entity] Spawned', entityCount, 'entities')

    -- Test 2: Rapid ownership migrations
    print('[stress:entity] Test 2: Rapid ownership migrations (500 transfers)')
    local transferCount = 0

    for i = 1, 500 do
        local entityId = math.random(1, entityCount)
        local newOwner = math.random(1, 100)
        
        Runtime.dispatch({
            type = 'entities:transferOwnership',
            entityId = entityId,
            newOwner = newOwner
        })
        
        transferCount = transferCount + 1
    end

    print('[stress:entity] Executed', transferCount, 'ownership transfers')

    -- Test 3: Entity movement storms
    print('[stress:entity] Test 3: Entity movement storms (1000 rapid moves)')
    local moveCount = 0

    for i = 1, 1000 do
        local entityId = math.random(1, entityCount)
        
        Runtime.dispatch({
            type = 'entities:move',
            entityId = entityId,
            position = {
                x = math.random(0, 5000),
                y = math.random(0, 5000),
                z = math.random(0, 100)
            },
            rotation = {x = 0, y = 0, z = math.random(0, 360)}
        })
        
        moveCount = moveCount + 1
    end

    print('[stress:entity] Executed', moveCount, 'entity moves')

    -- Test 4: Entity status changes (sleeping/waking simulation)
    print('[stress:entity] Test 4: Entity status changes (500 status toggles)')
    local statusCount = 0

    for i = 1, 500 do
        local entityId = math.random(1, entityCount)
        local status = math.random(1, 2) == 1 and 'active' or 'inactive'
        
        Runtime.dispatch({
            type = 'entities:setStatus',
            entityId = entityId,
            status = status
        })
        
        statusCount = statusCount + 1
    end

    print('[stress:entity] Executed', statusCount, 'status changes')

    -- Test 5: Subscribe to all entity changes (massive subscription pressure)
    print('[stress:entity] Test 5: Subscribing to all entity changes')
    local entitySubId = Runtime.subscribe('entities.*', function(change)
        -- Just creating subscription pressure
    end, 'stress_entity_sub')

    print('[stress:entity] Entity subscription created')

    -- Test 6: Replication pressure simulation
    print('[stress:entity] Test 6: Replication pressure simulation (subscribe 100 players to entities)')
    for i = 1, 100 do
        Runtime.replicationSubscribe(i, 'entities.*')
    end

    print('[stress:entity] Subscribed 100 players to entity replication')

    -- Test 7: Check entity state
    print('[stress:entity] Test 7: Checking entity state')
    local state = Runtime.getState()
    local activeEntities = 0
    local inactiveEntities = 0

    for id, entity in pairs(state.entities) do
        if entity.status == 'active' then
            activeEntities = activeEntities + 1
        else
            inactiveEntities = inactiveEntities + 1
        end
    end

    print('[stress:entity] Total entities:', activeEntities + inactiveEntities)
    print('[stress:entity]   Active:', activeEntities)
    print('[stress:entity]   Inactive:', inactiveEntities)

    -- Test 8: Transactional entity operations
    print('[stress:entity] Test 8: Transactional entity operations (100 transactions)')
    local txCount = 0

    for i = 1, 100 do
        Runtime.transaction.begin(Runtime, function()
            local entityId = math.random(1, entityCount)
            
            Runtime.dispatcher.dispatch(Runtime, {
                type = 'entities:move',
                entityId = entityId,
                position = {x = 100, y = 100, z = 30}
            })
            
            Runtime.dispatcher.dispatch(Runtime, {
                type = 'entities:transferOwnership',
                entityId = entityId,
                newOwner = 1
            })
        end)
        
        txCount = txCount + 1
    end

    print('[stress:entity] Executed', txCount, 'entity transactions')

    -- Test 9: Check replication stats
    print('[stress:entity] Test 9: Checking replication stats')
    local repStats = Runtime.getReplicationStats()
    print('[stress:entity] Replication stats:')
    print('[stress:entity]   Total queued:', repStats.totalQueued)
    print('[stress:entity]   Total flushed:', repStats.totalFlushed)
    print('[stress:entity]   Total dropped:', repStats.totalDropped)

    -- Test 10: Check scheduler stats
    print('[stress:entity] Test 10: Checking scheduler stats')
    local schedStats = Runtime.getSchedulerStats()
    print('[stress:entity] Scheduler stats:')
    print('[stress:entity]   Tick:', schedStats.tick)
    print('[stress:entity]   Immediate queue size:', schedStats.immediateQueueSize)
    print('[stress:entity]   Delayed queue size:', schedStats.delayedQueueSize)
    print('[stress:entity]   Total processed:', schedStats.totalProcessed)

    -- Test 11: Cleanup
    print('[stress:entity] Test 11: Cleaning up')
    Runtime.unsubscribe(entitySubId)

    for i = 1, 100 do
        Runtime.replicationUnsubscribe(i, 'entities.*')
    end

    print('[stress:entity] Massive entity simulation test complete')
    print('[stress:entity] Commands: /runtime_state, /runtime_timeline 50, /runtime_replication')
end)
