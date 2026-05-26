-- Runtime Devtools: Replication Monitor
-- Buffer stats, flush timing, dropped diffs
-- Demonstrates replication observability

-- Rate limiting for console output
local lastFlushLog = 0
local flushLogInterval = 10 -- Only log flush every 10 ticks

-- Wait for Runtime to be initialized
CreateThread(function()
    while not Runtime or not Runtime.events do
        Wait(100)
    end

    -- Subscribe to replication events
    Runtime.events.onEvent(Runtime, 'replication:queue', function(event)
    local data = event.data
    print('[replication_monitor] Diff queued')
    print('[replication_monitor]   Source:', data.source)
    print('[replication_monitor]   Path:', data.diff.path)
    print('[replication_monitor]   Tick:', event.tick)
end, 'replication_monitor')

Runtime.events.onEvent(Runtime, 'replication:drop', function(event)
    local data = event.data
    print('[replication_monitor] *** DIFF DROPPED ***')
    print('[replication_monitor]   Source:', data.source)
    print('[replication_monitor]   Path:', data.diff.path)
    print('[replication_monitor]   Tick:', event.tick)
end, 'replication_monitor')

Runtime.events.onEvent(Runtime, 'scheduler:flush', function(event)
    local data = event.data
    local currentTick = event.tick

    -- Only log flush if there's actual data or at rate-limited intervals
    if data.batchSize > 0 or (currentTick - lastFlushLog >= flushLogInterval) then
        print('[replication_monitor] Flush executed')
        print('[replication_monitor]   Source:', data.source)
        print('[replication_monitor]   Batch Size:', data.batchSize)
        print('[replication_monitor]   Tick:', currentTick)
        lastFlushLog = currentTick
    end
end, 'replication_monitor')

end) -- End CreateThread

-- Command to show replication stats
RegisterCommand('runtime_replication', function(source, args, rawCommand)
    local stats = Runtime.getReplicationStats()
    
    print('[replication_monitor] === Replication Statistics ===')
    print('[replication_monitor] Queued:', stats.queued)
    print('[replication_monitor] Flushed:', stats.flushed)
    print('[replication_monitor] Dropped:', stats.dropped)
    print('[replication_monitor] =================================')
end, true)

-- Command to show buffer size for a client
RegisterCommand('runtime_buffer', function(source, args, rawCommand)
    local target = tonumber(args[1]) or source
    local bufferSize = Runtime.getReplicationBufferSize(target)
    
    print('[replication_monitor] === Buffer Size:', target, '===')
    print('[replication_monitor] Queued Diffs:', bufferSize)
    print('[replication_monitor] =============================')
end, true)

-- Command to show recent replication events
RegisterCommand('runtime_replog', function(source, args, rawCommand)
    local count = tonumber(args[1]) or 20
    local history = Runtime.getEventHistoryByCategory('replication')
    local startIdx = math.max(1, #history - count + 1)
    
    print('[replication_monitor] === Replication Event Log (Last ' .. count .. ') ===')
    for i = startIdx, #history do
        local evt = history[i]
        local line = string.format('[replication_monitor] [Tick %d] %s', evt.tick, evt.name)
        
        if evt.data.source then line = line .. ' | Source: ' .. evt.data.source end
        if evt.data.batchSize then line = line .. ' | Batch: ' .. evt.data.batchSize end
        if evt.data.diff and evt.data.diff.path then line = line .. ' | Path: ' .. evt.data.diff.path end
        
        print(line)
    end
    print('[replication_monitor] ===========================================')
end, true)

print('[devtools] Replication monitor initialized')
print('[devtools] Commands: /runtime_replication, /runtime_buffer [id], /runtime_replog [count]')
