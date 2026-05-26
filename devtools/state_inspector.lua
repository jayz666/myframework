-- Runtime Devtools: State Inspector
-- Live state viewer using event telemetry
-- Demonstrates runtime observability infrastructure

-- Wait for Runtime to be initialized
CreateThread(function()
    while not Runtime or not Runtime.events do
        Wait(100)
    end

    -- Subscribe to dispatch:complete events to track state changes
    Runtime.events.onEvent(Runtime, 'dispatch:complete', function(event)
    local data = event.data
    local action = data.action
    local metadata = data.metadata
    local diffs = data.diffs
    
    if diffs and #diffs > 0 then
        print('[state_inspector] Action dispatched:', action.type)
        print('[state_inspector]   Action ID:', metadata.id)
        print('[state_inspector]   Source:', metadata.source)
        print('[state_inspector]   Domain:', metadata.domain)
        print('[state_inspector]   Diffs:', #diffs)
        
        for i, diff in ipairs(diffs) do
            print(string.format('[state_inspector]     [%d] %s: %s -> %s', i, diff.path, tostring(diff.old), tostring(diff.value)))
        end
    end
end, 'state_inspector')

-- Subscribe to transaction events
Runtime.events.onEvent(Runtime, 'transaction:commit', function(event)
    local tx = event.data.transaction
    print('[state_inspector] Transaction committed:', tx.id)
    print('[state_inspector]   Diffs applied:', #tx.appliedDiffs)
    print('[state_inspector]   Notifications flushed:', #tx.queuedNotifications)
    print('[state_inspector]   Replication queued:', #tx.queuedReplication)
end, 'state_inspector')

Runtime.events.onEvent(Runtime, 'transaction:rollback', function(event)
    local tx = event.data.transaction
    print('[state_inspector] Transaction rolled back:', tx.id)
    print('[state_inspector]   Diffs reversed:', #tx.inverseDiffs)
end, 'state_inspector')

end) -- End CreateThread

-- Print current state snapshot on command
RegisterCommand('runtime_state', function(source, args, rawCommand)
    local state = Runtime.getState()
    print('[state_inspector] === Runtime State Snapshot ===')
    print('[state_inspector] Version:', state.runtime.version)
    print('[state_inspector] Action ID:', state.runtime.actionId)
    print('[state_inspector] Players:', table.concat(table.keys(state.players or {}), ', '))
    print('[state_inspector] =================================')
end, true)

-- Print player state
RegisterCommand('runtime_player', function(source, args, rawCommand)
    local target = tonumber(args[1]) or source
    local player = Runtime.getPlayer(target)
    
    if player then
        print('[state_inspector] === Player State:', target, '===')
        print('[state_inspector] Money:', json.encode(player.money or {}))
        print('[state_inspector] ===============================')
    else
        print('[state_inspector] Player not found:', target)
    end
end, true)

print('[devtools] State inspector initialized')
print('[devtools] Commands: /runtime_state, /runtime_player [id]')
