-- Entity domain example/test
-- Demonstrates runtime-native entity orchestration
-- Entities as authoritative state actors, not mutable GTA wrappers

CreateThread(function()
    while not Runtime or not Runtime.dispatcher do
        Wait(100)
    end

    print('[example:entities] Starting entity domain test')

    -- Test 1: Create entity
    print('[example:entities] Test 1: Creating vehicle entity')
    local success, result = Runtime.dispatcher.dispatch(Runtime, {
    type = 'entities:create',
    entityType = 'vehicle',
    position = {x = 100.0, y = 200.0, z = 30.0},
    rotation = {x = 0, y = 0, z = 90},
    metadata = {
        model = 'adder',
        color = 'red',
        plate = 'ABC123'
    }
})

if success then
    print('[example:entities] Entity created successfully')
    print('[example:entities]   Entity ID:', result.metadata.id)
else
    print('[example:entities] Entity creation failed:', result.message)
end

-- Test 2: Create another entity
print('[example:entities] Test 2: Creating ped entity')
success, result = Runtime.dispatch({
    type = 'entities:create',
    entityType = 'ped',
    position = {x = 105.0, y = 205.0, z = 30.0},
    rotation = {x = 0, y = 0, z = 0},
    metadata = {
        model = 'mp_m_freemode_01',
        health = 100
    }
})

if success then
    print('[example:entities] Ped entity created successfully')
end

-- Test 3: Update entity
print('[example:entities] Test 3: Updating entity position')
success, result = Runtime.dispatch({
    type = 'entities:move',
    entityId = 1,
    position = {x = 110.0, y = 210.0, z = 30.0},
    rotation = {x = 0, y = 0, z = 180}
})

if success then
    print('[example:entities] Entity moved successfully')
end

-- Test 4: Check entity state
print('[example:entities] Test 4: Checking entity state')
local state = Runtime.getState()
local entity = state.entities[1]

if entity then
    print('[example:entities] Entity found:')
    print('[example:entities]   Type:', entity.type)
    print('[example:entities]   Position:', json.encode(entity.position))
    print('[example:entities]   Status:', entity.status)
else
    print('[example:entities] Entity not found')
end

-- Test 5: Transfer entity ownership
print('[example:entities] Test 5: Transferring entity ownership')
success, result = Runtime.dispatch({
    type = 'entities:transferOwnership',
    entityId = 1,
    newOwner = 1
})

if success then
    print('[example:entities] Ownership transferred successfully')
end

-- Test 6: Transactional entity operations
print('[example:entities] Test 6: Transactional entity operations')
Runtime.transaction(function()
    Runtime.dispatch({
        type = 'entities:move',
        entityId = 1,
        position = {x = 120.0, y = 220.0, z = 30.0}
    })
    
    Runtime.dispatch({
        type = 'entities:update',
        entityId = 1,
        updates = {
            metadata = {color = 'blue'}
        }
    })
end)

print('[example:entities] Transaction completed')

-- Test 7: Set entity status
print('[example:entities] Test 7: Setting entity status')
success, result = Runtime.dispatch({
    type = 'entities:setStatus',
    entityId = 1,
    status = 'inactive'
})

if success then
    print('[example:entities] Entity status updated')
end

-- Test 8: Subscribe to entity changes (reactive entity orchestration)
print('[example:entities] Test 8: Setting up reactive entity subscription')
Runtime.subscription.subscribe(Runtime, 'entities.*', function(change)
    print('[example:entities] Entity change detected')
    print('[example:entities]   Path:', change.path)
    if change.value then
        print('[example:entities]   Type:', change.value.type)
        print('[example:entities]   Status:', change.value.status)
    else
        print('[example:entities]   Entity deleted')
    end
end, 'example_entities_reactive')

print('[example:entities] Reactive entity subscription active')

-- Test 9: Trigger reactive update
print('[example:entities] Test 9: Triggering reactive entity update')
Runtime.dispatch({
    type = 'entities:update',
    entityId = 2,
    updates = {
        metadata = {health = 50}
    }
})

print('[example:entities] Entity dispatch sent (should trigger reactive update)')

-- Test 10: Delete entity
print('[example:entities] Test 10: Deleting entity')
success, result = Runtime.dispatch({
    type = 'entities:delete',
    entityId = 2
})

if success then
    print('[example:entities] Entity deleted successfully')
end

-- Test 11: Check entity replication
print('[example:entities] Test 11: Setting up entity replication')
Runtime.replicationSubscribe(1, 'entities.*')
print('[example:entities] Entity replication subscription created')

-- Test 12: Event timeline
print('[example:entities] Test 12: Checking entity events')
local entityEvents = Runtime.getEventHistoryByCategory('dispatch')
print('[example:entities] Dispatch events:', #entityEvents)

print('[example:entities] Entity domain test complete')
print('[example:entities] Commands: /runtime_state, /runtime_timeline 10, /runtime_events')

end) -- End CreateThread
