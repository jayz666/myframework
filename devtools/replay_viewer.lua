-- Replay Viewer
-- Devtool interface for replay infrastructure
-- Commands for runtime time travel and orchestration archaeology

-- Command: Start replay mode
RegisterCommand('runtime_replay_start', function(source, args, rawCommand)
    local startTick = tonumber(args[1]) or 1
    local endTick = tonumber(args[2]) or Runtime.scheduler.getTick(Runtime)
    
    local success, err = Runtime.replayEnter(startTick, endTick)
    if success then
        print('[replay] Replay mode started (tick ' .. startTick .. ' to ' .. endTick .. ')')
    else
        print('[replay] Failed to start replay: ' .. (err or 'unknown error'))
    end
end, true)

-- Command: Stop replay mode
RegisterCommand('runtime_replay_stop', function(source, args, rawCommand)
    local success, err = Runtime.replayExit()
    if success then
        print('[replay] Replay mode stopped, live state restored')
    else
        print('[replay] Failed to stop replay: ' .. (err or 'unknown error'))
    end
end, true)

-- Command: Rewind to specific tick
RegisterCommand('runtime_rewind', function(source, args, rawCommand)
    local targetTick = tonumber(args[1])
    if not targetTick then
        print('[replay] Usage: /runtime_rewind [tick]')
        return
    end
    
    local success, tick = Runtime.replayRewind(targetTick)
    if success then
        print('[replay] Rewound to tick ' .. tick)
    else
        print('[replay] Failed to rewind: ' .. (tick or 'unknown error'))
    end
end, true)

-- Command: Step forward
RegisterCommand('runtime_step', function(source, args, rawCommand)
    local count = tonumber(args[1]) or 1
    
    for i = 1, count do
        local success, entry = Runtime.replayStep()
        if success then
            print('[replay] Step ' .. i .. ': tick ' .. entry.tick .. ', type: ' .. entry.type)
        else
            print('[replay] Step ' .. i .. ': ' .. (entry or 'end of timeline'))
            break
        end
    end
end, true)

-- Command: Step backward
RegisterCommand('runtime_step_back', function(source, args, rawCommand)
    local count = tonumber(args[1]) or 1
    
    for i = 1, count do
        local success, entry = Runtime.replayStepBack()
        if success then
            print('[replay] Step back ' .. i .. ': tick ' .. entry.tick .. ', type: ' .. entry.type)
        else
            print('[replay] Step back ' .. i .. ': ' .. (entry or 'start of timeline'))
            break
        end
    end
end, true)

-- Command: Show replay timeline
RegisterCommand('runtime_replay_timeline', function(source, args, rawCommand)
    local position = Runtime.replayGetPosition()
    local stats = Runtime.replayGetStats()
    
    print('[replay] === Replay Timeline ===')
    print('[replay] Current Tick:', position.tick)
    print('[replay] Position:', position.position .. ' / ' .. position.totalEntries)
    print('[replay] Progress:', string.format('%.1f%%', position.progress * 100))
    print('[replay] Transactions:', stats.transactionCount)
    print('[replay] Committed:', stats.committedTransactions)
    print('[replay] Rolled Back:', stats.rolledBackTransactions)
    print('[replay] =========================')
end, true)

-- Command: Show diff at current position
RegisterCommand('runtime_replay_diff', function(source, args, rawCommand)
    local state = Runtime.replayGetHistoricalState()
    if not state then
        print('[replay] No historical state available (not in replay mode)')
        return
    end
    
    print('[replay] === Historical State ===')
    print('[replay] Type:', type(state))
    
    -- Show top-level keys
    if type(state) == 'table' then
        local keyCount = 0
        for k, v in pairs(state) do
            keyCount = keyCount + 1
            if keyCount <= 10 then
                print('[replay]  ' .. tostring(k) .. ':', type(v))
            end
        end
        if keyCount > 10 then
            print('[replay]  ... and ' .. (keyCount - 10) .. ' more')
        end
    end
    print('[replay] =========================')
end, true)

-- Command: Show transaction details
RegisterCommand('runtime_replay_tx', function(source, args, rawCommand)
    local txId = args[1]
    if not txId then
        print('[replay] Usage: /runtime_replay_tx [transaction_id]')
        return
    end
    
    local transactions = Runtime.replayGetTransactions()
    local tx = transactions[txId]
    
    if not tx then
        print('[replay] Transaction not found: ' .. txId)
        return
    end
    
    print('[replay] === Transaction Details ===')
    print('[replay] ID:', tx.id)
    print('[replay] Owner:', tx.owner)
    print('[replay] Domain:', tx.domain)
    print('[replay] State:', tx.state)
    print('[replay] Begin Tick:', tx.beginTick)
    print('[replay] End Tick:', tx.endTick or 'N/A')
    if tx.reason then
        print('[replay] Reason:', tx.reason)
    end
    print('[replay] Diffs:', #tx.diffs)
    print('[replay] ===========================')
end, true)

-- Command: Inspect specific tick
RegisterCommand('runtime_inspect_tick', function(source, args, rawCommand)
    local targetTick = tonumber(args[1])
    if not targetTick then
        print('[replay] Usage: /runtime_inspect_tick [tick]')
        return
    end
    
    local state = Runtime.replayInspectTick(targetTick)
    if not state then
        print('[replay] Failed to inspect tick ' .. targetTick)
        return
    end
    
    print('[replay] === State at Tick ' .. targetTick .. ' ===')
    print('[replay] Type:', type(state))
    
    if type(state) == 'table' then
        local keyCount = 0
        for k, v in pairs(state) do
            keyCount = keyCount + 1
            if keyCount <= 10 then
                print('[replay]  ' .. tostring(k) .. ':', type(v))
            end
        end
        if keyCount > 10 then
            print('[replay]  ... and ' .. (keyCount - 10) .. ' more')
        end
    end
    print('[replay] ===============================')
end, true)

-- Command: Show replay status
RegisterCommand('runtime_replay_status', function(source, args, rawCommand)
    local status = Runtime.replayGetStatus()
    
    print('[replay] === Replay Engine Status ===')
    print('[replay] Mode:', status.mode)
    print('[replay] Saved Tick:', status.savedTick)
    print('[replay] Replay Tick:', status.replayTick)
    print('[replay] Replay Speed:', status.replaySpeed .. 'x')
    print('[replay] Auto-Replay:', status.autoReplay and 'enabled' or 'disabled')
    print('[replay] Breakpoints:', status.breakpointCount)
    print('[replay] Timeline Position:', status.timelinePosition.tick)
    print('[replay] Timeline Progress:', string.format('%.1f%%', status.timelinePosition.progress * 100))
    print('[replay] =============================')
end, true)

-- Command: Pause runtime
RegisterCommand('runtime_pause', function(source, args, rawCommand)
    local success, err = Runtime.replayPause()
    if success then
        print('[replay] Runtime paused')
    else
        print('[replay] Failed to pause: ' .. (err or 'unknown error'))
    end
end, true)

-- Command: Resume runtime
RegisterCommand('runtime_resume', function(source, args, rawCommand)
    local success, err = Runtime.replayResume()
    if success then
        print('[replay] Runtime resumed')
    else
        print('[replay] Failed to resume: ' .. (err or 'unknown error'))
    end
end, true)

-- Command: Validate replay consistency
RegisterCommand('runtime_validate_replay', function(source, args, rawCommand)
    local startTick = tonumber(args[1]) or 1
    local endTick = tonumber(args[2]) or Runtime.scheduler.getTick(Runtime)
    
    print('[replay] Validating replay consistency (tick ' .. startTick .. ' to ' .. endTick .. ')...')
    local result = Runtime.validateReplayConsistency(startTick, endTick)
    
    print('[replay] === Validation Result ===')
    print('[replay] Consistent:', result.consistent and 'YES' or 'NO')
    print('[replay] Inconsistencies:', #result.inconsistencies)
    
    if #result.inconsistencies > 0 then
        print('[replay] First 5 issues:')
        for i = 1, math.min(5, #result.inconsistencies) do
            local issue = result.inconsistencies[i]
            print('[replay]  ' .. i .. '. ' .. issue.type .. ' at tick ' .. issue.tick)
        end
    end
    print('[replay] ===========================')
end, true)

-- Command: Run full validation
RegisterCommand('runtime_validate_full', function(source, args, rawCommand)
    local startTick = tonumber(args[1]) or 1
    local endTick = tonumber(args[2]) or Runtime.scheduler.getTick(Runtime)
    
    print('[replay] Running full validation suite (tick ' .. startTick .. ' to ' .. endTick .. ')...')
    local result = Runtime.runFullValidation(startTick, endTick)
    
    print('[replay] === Full Validation Result ===')
    print('[replay] Overall Valid:', result.overallValid and 'YES' or 'NO')
    print('[replay] Replay Consistent:', result.replayConsistency.consistent and 'YES' or 'NO')
    print('[replay] Orchestration Coherent:', result.orchestrationCoherence.coherent and 'YES' or 'NO')
    print('[replay] State Restoration:', result.stateRestoration.matches and 'YES' or 'NO')
    print('[replay] ===============================')
end, true)

-- Command: Show journal stats
RegisterCommand('runtime_journal_stats', function(source, args, rawCommand)
    local stats = Runtime.getReplayJournalStats()
    
    print('[replay] === Journal Statistics ===')
    print('[replay] Entry Count:', stats.entryCount)
    print('[replay] Tick Count:', stats.tickCount)
    print('[replay] Transaction Count:', stats.transactionCount)
    print('[replay] First Entry ID:', stats.firstEntryId)
    print('[replay] Last Entry ID:', stats.lastEntryId)
    print('[replay] Max Size:', stats.maxSize)
    print('[replay] Utilization:', string.format('%.1f%%', stats.utilization * 100))
    print('[replay] ===========================')
end, true)

print('[replay_viewer] Replay viewer devtool initialized')
print('[replay_viewer] Commands: /runtime_replay_start, /runtime_replay_stop, /runtime_rewind, /runtime_step, /runtime_step_back, /runtime_replay_timeline, /runtime_replay_diff, /runtime_replay_tx, /runtime_inspect_tick, /runtime_replay_status, /runtime_pause, /runtime_resume, /runtime_validate_replay, /runtime_validate_full, /runtime_journal_stats')
