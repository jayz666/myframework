-- Identity lifecycle orchestration
-- Handles FiveM player events and dispatches identity actions
-- Reactive orchestration - no callback spaghetti

-- Grant identity capability to runtime for lifecycle
Runtime.grantCapability('identity_lifecycle', 'dispatch.identity', 'system', 'Identity lifecycle orchestration')

-- Player connecting - create session
AddEventHandler('playerConnecting', function(name, setKickReason, deferrals)
    local source = source
    deferrals.defer()
    
    -- Wait a moment for connection to stabilize
    Wait(0)
    
    -- Get identifiers
    local identifiers = GetPlayerIdentifiers(source)
    
    -- Dispatch session creation
    local success, result = Runtime.dispatch({
        source = source,
        resource = 'identity_lifecycle',
        type = 'identity:createSession',
        name = name,
        identifiers = identifiers
    })
    
    if success then
        print('[identity] Session created for:', name, source)
        deferrals.done()
    else
        print('[identity] Failed to create session:', result.message)
        deferrals.done('Failed to create session')
    end
end)

-- Player joining - set status to active
AddEventHandler('playerJoining', function()
    local source = source
    
    Runtime.dispatch({
        source = source,
        resource = 'identity_lifecycle',
        type = 'identity:setStatus',
        status = 'active'
    })
end)

-- Player dropping - set status to disconnected
AddEventHandler('playerDropped', function(reason)
    local source = source
    
    Runtime.dispatch({
        source = source,
        resource = 'identity_lifecycle',
        type = 'identity:setStatus',
        status = 'disconnected'
    })
    
    print('[identity] Player disconnected:', source, reason)
end)

-- Resource starting - initialize identity state structure
AddEventHandler('onResourceStart', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    
    -- Initialize sessions structure if not exists
    local state = Runtime.getState()
    if not state.sessions then
        -- This will be handled by state initialization in core/state.lua
        print('[identity] Runtime state initialized')
    end
    
    print('[identity] Lifecycle handlers registered')
end)

print('[identity] Lifecycle orchestration initialized')
