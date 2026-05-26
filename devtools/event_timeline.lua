-- Runtime Devtools: Event Timeline
-- Live event stream visualization
-- Demonstrates runtime observability infrastructure

-- Track recent events for timeline display
local recentEvents = {}
local maxRecentEvents = 50

-- Wait for Runtime to be initialized
CreateThread(function()
    while not Runtime or not Runtime.events do
        Wait(100)
    end

    -- Subscribe to all events for timeline
    Runtime.events.onEvent(Runtime, 'dispatch:begin', function(event)
    table.insert(recentEvents, {
        type = 'dispatch:begin',
        tick = event.tick,
        action = event.data.action.type,
        source = event.data.action.source
    })
    if #recentEvents > maxRecentEvents then table.remove(recentEvents, 1) end
end, 'event_timeline')

Runtime.events.onEvent(Runtime, 'dispatch:complete', function(event)
    table.insert(recentEvents, {
        type = 'dispatch:complete',
        tick = event.tick,
        action = event.data.action.type,
        source = event.data.action.source,
        diffs = #event.data.diffs or 0
    })
    if #recentEvents > maxRecentEvents then table.remove(recentEvents, 1) end
end, 'event_timeline')

Runtime.events.onEvent(Runtime, 'transaction:begin', function(event)
    table.insert(recentEvents, {
        type = 'transaction:begin',
        tick = event.tick,
        txId = event.data.transaction.id
    })
    if #recentEvents > maxRecentEvents then table.remove(recentEvents, 1) end
end, 'event_timeline')

Runtime.events.onEvent(Runtime, 'transaction:commit', function(event)
    table.insert(recentEvents, {
        type = 'transaction:commit',
        tick = event.tick,
        txId = event.data.transaction.id,
        diffs = #event.data.transaction.appliedDiffs
    })
    if #recentEvents > maxRecentEvents then table.remove(recentEvents, 1) end
end, 'event_timeline')

Runtime.events.onEvent(Runtime, 'transaction:rollback', function(event)
    table.insert(recentEvents, {
        type = 'transaction:rollback',
        tick = event.tick,
        txId = event.data.transaction.id
    })
    if #recentEvents > maxRecentEvents then table.remove(recentEvents, 1) end
end, 'event_timeline')

Runtime.events.onEvent(Runtime, 'replication:queue', function(event)
    table.insert(recentEvents, {
        type = 'replication:queue',
        tick = event.tick,
        source = event.data.source,
        path = event.data.diff.path
    })
    if #recentEvents > maxRecentEvents then table.remove(recentEvents, 1) end
end, 'event_timeline')

Runtime.events.onEvent(Runtime, 'replication:flush', function(event)
    table.insert(recentEvents, {
        type = 'replication:flush',
        tick = event.tick,
        source = event.data.source,
        batchSize = event.data.batchSize
    })
    if #recentEvents > maxRecentEvents then table.remove(recentEvents, 1) end
end, 'event_timeline')

Runtime.events.onEvent(Runtime, 'capability:denied', function(event)
    table.insert(recentEvents, {
        type = 'capability:denied',
        tick = event.tick,
        owner = event.data.owner,
        capability = event.data.capability
    })
    if #recentEvents > maxRecentEvents then table.remove(recentEvents, 1) end
end, 'event_timeline')

end) -- End CreateThread

-- Command to show event timeline
RegisterCommand('runtime_timeline', function(source, args, rawCommand)
    local count = tonumber(args[1]) or 10
    local startIdx = math.max(1, #recentEvents - count + 1)
    
    print('[event_timeline] === Event Timeline (Last ' .. count .. ') ===')
    print('[event_timeline] Current Tick:', Runtime.getTick())
    print('[event_timeline]')
    
    for i = startIdx, #recentEvents do
        local evt = recentEvents[i]
        local line = string.format('[event_timeline] [Tick %d] %s', evt.tick, evt.type)
        
        if evt.action then line = line .. ' | Action: ' .. evt.action end
        if evt.source then line = line .. ' | Source: ' .. evt.source end
        if evt.txId then line = line .. ' | TX: ' .. evt.txId end
        if evt.diffs then line = line .. ' | Diffs: ' .. evt.diffs end
        if evt.batchSize then line = line .. ' | Batch: ' .. evt.batchSize end
        if evt.owner then line = line .. ' | Owner: ' .. evt.owner end
        if evt.capability then line = line .. ' | Cap: ' .. evt.capability end
        if evt.path then line = line .. ' | Path: ' .. evt.path end
        
        print(line)
    end
    
    print('[event_timeline] =========================================')
end, true)

-- Command to show event stats
RegisterCommand('runtime_events', function(source, args, rawCommand)
    local stats = Runtime.getEventStats()
    local history = Runtime.getEventHistory()
    
    print('[event_timeline] === Event Statistics ===')
    print('[event_timeline] Total Events:', stats.totalEvents)
    print('[event_timeline] History Size:', stats.historySize)
    print('[event_timeline] Listener Count:', stats.listenerCount)
    print('[event_timeline] ===========================')
    
    -- Show breakdown by category
    local categories = {}
    for _, event in ipairs(history) do
        categories[event.category] = (categories[event.category] or 0) + 1
    end
    
    print('[event_timeline] By Category:')
    for cat, count in pairs(categories) do
        print(string.format('[event_timeline]   %s: %d', cat, count))
    end
end, true)

print('[devtools] Event timeline initialized')
print('[devtools] Commands: /runtime_timeline [count], /runtime_events')
