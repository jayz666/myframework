-- Identity state hydration
-- Dispatch-based hydration pipeline - NOT inside reducers
-- Simulates loading player data from persistence and hydrating runtime state

-- Simulated persistence store (in-memory for demo)
local persistenceStore = {}

-- Simulate loading from database
local function loadFromPersistence(source)
    -- In production, this would query the actual database
    -- For demo, return simulated data or nil if not found
    return persistenceStore[source]
end

-- Hydrate a player session on connection
function hydratePlayerSession(source)
    -- Load from persistence
    local persistedData = loadFromPersistence(source)
    
    if not persistedData then
        print('[identity:hydration] No persisted data for:', source)
        return false
    end
    
    -- Dispatch hydration action (state mutation through dispatch only)
    local success, result = Runtime.dispatch({
        source = source,
        resource = 'identity_hydration',
        type = 'identity:hydrateSession',
        data = persistedData
    })
    
    if success then
        print('[identity:hydration] Hydrated session for:', source)
        return true
    else
        print('[identity:hydration] Failed to hydrate:', result.message)
        return false
    end
end

-- Hook into player joining to trigger hydration
AddEventHandler('playerJoining', function()
    local source = source
    
    -- Schedule hydration with slight delay to ensure session exists
    Runtime.scheduleDelayed({
        type = 'hydration',
        owner = 'identity_hydration',
        fn = function()
            hydratePlayerSession(source)
        end
    }, 5) -- 5 ticks delay
end)

-- Manual hydration trigger (for testing)
RegisterCommand('identity_hydrate', function(source, args, rawCommand)
    local target = tonumber(args[1]) or source
    
    -- Simulate some persisted data
    persistenceStore[target] = {
        customField = 'test_value',
        lastLogin = os.time(),
        playtime = 3600
    }
    
    print('[identity:hydration] Simulated persisted data for:', target)
    
    local success = hydratePlayerSession(target)
    
    if success then
        print('[identity:hydration] Hydration successful')
    else
        print('[identity:hydration] Hydration failed')
    end
end, true)

-- Set persisted data manually (for testing)
RegisterCommand('identity_setdata', function(source, args, rawCommand)
    local target = tonumber(args[1]) or source
    local key = args[2]
    local value = args[3]
    
    if not key or not value then
        print('[identity:hydration] Usage: /identity_setdata [id] [key] [value]')
        return
    end
    
    if not persistenceStore[target] then
        persistenceStore[target] = {}
    end
    
    persistenceStore[target][key] = value
    
    print('[identity:hydration] Set persisted data:', target, key, value)
end, true)

print('[identity] Hydration pipeline initialized')
