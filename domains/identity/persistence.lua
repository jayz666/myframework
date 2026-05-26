-- Identity persistence observer
-- Reactive DB saves via subscriptions - NOT inside reducers
-- Subscribes to identity state changes and queues persistence operations

-- Persistence queue (in-memory for demo - would be DB in production)
local persistenceQueue = {}
local queueProcessing = false

-- Subscribe to identity session changes
Runtime.subscribe('sessions.*', function(change)
    local path = change.path
    local value = change.value
    local old = change.old
    
    -- Extract source from path (sessions.1 -> 1)
    local source = path:match('sessions%.(%d+)')
    
    if not source then return end
    
    -- Queue persistence operation
    local operation = {
        type = value and 'save' or 'delete',
        source = source,
        data = value,
        timestamp = os.time()
    }
    
    table.insert(persistenceQueue, operation)
    
    print('[identity:persistence] Queued:', operation.type, 'for source:', source)
    
    -- Process queue if not already processing
    if not queueProcessing then
        queueProcessing = true
        Runtime.scheduleImmediate({
            type = 'persistence_flush',
            owner = 'identity_persistence',
            fn = flushPersistenceQueue
        })
    end
end, 'identity_persistence')

-- Flush persistence queue
function flushPersistenceQueue()
    print('[identity:persistence] Flushing queue, operations:', #persistenceQueue)
    
    while #persistenceQueue > 0 do
        local operation = table.remove(persistenceQueue, 1)
        
        -- In production, this would be actual DB operations
        -- For demo, we just log the operation
        if operation.type == 'save' then
            print('[identity:persistence] SAVED:', operation.source, 'at', operation.timestamp)
            -- DB: UPDATE sessions SET data = ? WHERE source = ?
        elseif operation.type == 'delete' then
            print('[identity:persistence] DELETED:', operation.source, 'at', operation.timestamp)
            -- DB: DELETE FROM sessions WHERE source = ?
        end
    end
    
    queueProcessing = false
end

-- Manual persistence trigger (for testing)
RegisterCommand('identity_save', function(source, args, rawCommand)
    local target = tonumber(args[1]) or source
    local session = Runtime.getState().sessions[target]
    
    if session then
        table.insert(persistenceQueue, {
            type = 'save',
            source = target,
            data = session,
            timestamp = os.time()
        })
        
        print('[identity:persistence] Manual save queued for:', target)
    else
        print('[identity:persistence] Session not found:', target)
    end
end, true)

print('[identity] Persistence observer initialized')
