-- Replay Timeline
-- Timeline reconstruction from journal for deterministic orchestration replay
-- Rebuilds state from journal, replays tick-by-tick, reconstructs transactions, rebuilds replication flow, restores orchestration topology
-- Observer-only infrastructure - never mutates actual runtime state

ReplayTimeline = {}

-- Timeline state (isolated from actual runtime)
local timeline = {
    state = {},           -- Reconstructed state
    tick = 0,             -- Current replay tick
    position = 0,         -- Current journal position
    entries = {},         -- Loaded journal entries
    transactions = {},    -- Reconstructed transactions
    replication = {},     -- Reconstructed replication flow
    active = false        -- Is replay active
}

-- Initialize replay timeline
function ReplayTimeline.init(runtime)
    runtime._replayTimeline = timeline
    
    print('[replay_timeline] Timeline reconstruction initialized')
end

-- Load journal entries for replay
function ReplayTimeline.loadJournal(runtime, startTick, endTick)
    local entries = runtime.getReplayEntriesInRange(startTick, endTick)
    timeline.entries = entries
    timeline.position = 1
    timeline.tick = startTick
    timeline.state = {}
    timeline.transactions = {}
    timeline.replication = {}
    
    print('[replay_timeline] Loaded ' .. #entries .. ' journal entries for replay (tick ' .. startTick .. ' to ' .. endTick .. ')')
end

-- Reset timeline to initial state
function ReplayTimeline.reset(runtime)
    timeline.state = {}
    timeline.tick = 0
    timeline.position = 1
    timeline.transactions = {}
    timeline.replication = {}
    timeline.active = false
end

-- Reconstruct state from a single entry
function ReplayTimeline.applyEntry(runtime, entry)
    if entry.type == 'dispatch_complete' then
        -- Apply diffs to reconstructed state
        for _, diff in ipairs(entry.data.diffs) do
            ReplayTimeline.applyDiff(runtime, diff)
        end
    elseif entry.type == 'state_change' then
        -- Apply state change directly
        ReplayTimeline.applyStateChange(runtime, entry.data)
    elseif entry.type == 'transaction_begin' then
        -- Start transaction in timeline
        timeline.transactions[entry.data.id] = {
            id = entry.data.id,
            owner = entry.data.owner,
            domain = entry.data.domain,
            beginTick = entry.tick,
            state = 'active',
            diffs = {}
        }
    elseif entry.type == 'transaction_commit' then
        -- Commit transaction in timeline
        if timeline.transactions[entry.data.id] then
            timeline.transactions[entry.data.id].state = 'committed'
            timeline.transactions[entry.data.id].endTick = entry.tick
            timeline.transactions[entry.data.id].diffs = entry.data.diffs
            
            -- Apply transaction diffs
            for _, diff in ipairs(entry.data.diffs) do
                ReplayTimeline.applyDiff(runtime, diff)
            end
        end
    elseif entry.type == 'transaction_rollback' then
        -- Rollback transaction in timeline
        if timeline.transactions[entry.data.id] then
            timeline.transactions[entry.data.id].state = 'rolled_back'
            timeline.transactions[entry.data.id].endTick = entry.tick
            timeline.transactions[entry.data.id].reason = entry.data.reason
        end
    elseif entry.type == 'dispatch' then
        -- Record dispatch in timeline (no state change)
        -- Dispatches are recorded for reconstruction analysis
    end
end

-- Apply a diff to reconstructed state
function ReplayTimeline.applyDiff(runtime, diff)
    local path = diff.path
    local value = diff.value
    local operation = diff.operation or 'set'
    
    if operation == 'set' then
        ReplayTimeline.setPath(runtime, path, value)
    elseif operation == 'delete' then
        ReplayTimeline.deletePath(runtime, path)
    elseif operation == 'increment' then
        local current = ReplayTimeline.getPath(runtime, path) or 0
        ReplayTimeline.setPath(runtime, path, current + value)
    elseif operation == 'decrement' then
        local current = ReplayTimeline.getPath(runtime, path) or 0
        ReplayTimeline.setPath(runtime, path, current - value)
    end
end

-- Apply state change directly
function ReplayTimeline.applyStateChange(runtime, data)
    ReplayTimeline.setPath(runtime, data.path, data.newValue)
end

-- Set a path in reconstructed state
function ReplayTimeline.setPath(runtime, path, value)
    local parts = {}
    for part in string.gmatch(path, '[^%.]+') do
        table.insert(parts, part)
    end
    
    local current = timeline.state
    for i = 1, #parts - 1 do
        local part = parts[i]
        if not current[part] then
            current[part] = {}
        end
        current = current[part]
    end
    
    current[parts[#parts]] = value
end

-- Get a path from reconstructed state
function ReplayTimeline.getPath(runtime, path)
    local parts = {}
    for part in string.gmatch(path, '[^%.]+') do
        table.insert(parts, part)
    end
    
    local current = timeline.state
    for i = 1, #parts do
        local part = parts[i]
        if not current[part] then
            return nil
        end
        current = current[part]
    end
    
    return current
end

-- Delete a path from reconstructed state
function ReplayTimeline.deletePath(runtime, path)
    local parts = {}
    for part in string.gmatch(path, '[^%.]+') do
        table.insert(parts, part)
    end
    
    if #parts == 0 then
        return
    end
    
    local current = timeline.state
    for i = 1, #parts - 1 do
        local part = parts[i]
        if not current[part] then
            return
        end
        current = current[part]
    end
    
    current[parts[#parts]] = nil
end

-- Step forward one entry
function ReplayTimeline.stepForward(runtime)
    if timeline.position > #timeline.entries then
        return false, 'End of timeline'
    end
    
    local entry = timeline.entries[timeline.position]
    ReplayTimeline.applyEntry(runtime, entry)
    timeline.position = timeline.position + 1
    timeline.tick = entry.tick
    
    return true, entry
end

-- Step backward one entry
function ReplayTimeline.stepBackward(runtime)
    if timeline.position <= 1 then
        return false, 'Start of timeline'
    end
    
    -- Reset and replay up to position - 1
    local targetPosition = timeline.position - 1
    ReplayTimeline.reset(runtime)
    
    for i = 1, targetPosition do
        if i <= #timeline.entries then
            ReplayTimeline.applyEntry(runtime, timeline.entries[i])
            timeline.position = i + 1
            timeline.tick = timeline.entries[i].tick
        end
    end
    
    return true, timeline.entries[timeline.position - 1]
end

-- Jump to specific tick
function ReplayTimeline.jumpToTick(runtime, targetTick)
    -- Find first entry at or after target tick
    local targetPosition = 1
    for i, entry in ipairs(timeline.entries) do
        if entry.tick >= targetTick then
            targetPosition = i
            break
        end
    end
    
    -- Reset and replay up to target position
    ReplayTimeline.reset(runtime)
    
    for i = 1, targetPosition do
        if i <= #timeline.entries then
            ReplayTimeline.applyEntry(runtime, timeline.entries[i])
            timeline.position = i + 1
            timeline.tick = timeline.entries[i].tick
        end
    end
    
    return true, timeline.tick
end

-- Get current reconstructed state
function ReplayTimeline.getState(runtime)
    return timeline.state
end

-- Get current timeline position
function ReplayTimeline.getPosition(runtime)
    return {
        tick = timeline.tick,
        position = timeline.position,
        totalEntries = #timeline.entries,
        progress = timeline.position / #timeline.entries
    }
end

-- Get reconstructed transactions
function ReplayTimeline.getTransactions(runtime)
    return timeline.transactions
end

-- Get timeline statistics
function ReplayTimeline.getStats(runtime)
    local txCount = 0
    local committedCount = 0
    local rolledBackCount = 0
    
    for _, tx in pairs(timeline.transactions) do
        txCount = txCount + 1
        if tx.state == 'committed' then
            committedCount = committedCount + 1
        elseif tx.state == 'rolled_back' then
            rolledBackCount = rolledBackCount + 1
        end
    end
    
    return {
        tick = timeline.tick,
        position = timeline.position,
        totalEntries = #timeline.entries,
        transactionCount = txCount,
        committedTransactions = committedCount,
        rolledBackTransactions = rolledBackCount,
        active = timeline.active
    }
end

-- Export timeline API to Runtime
function ReplayTimeline.exportAPI(runtime)
    runtime.replayLoadJournal = function(startTick, endTick)
        return ReplayTimeline.loadJournal(runtime, startTick, endTick)
    end
    
    runtime.replayReset = function()
        return ReplayTimeline.reset(runtime)
    end
    
    runtime.replayStepForward = function()
        return ReplayTimeline.stepForward(runtime)
    end
    
    runtime.replayStepBackward = function()
        return ReplayTimeline.stepBackward(runtime)
    end
    
    runtime.replayJumpToTick = function(tick)
        return ReplayTimeline.jumpToTick(runtime, tick)
    end
    
    runtime.replayGetState = function()
        return ReplayTimeline.getState(runtime)
    end
    
    runtime.replayGetPosition = function()
        return ReplayTimeline.getPosition(runtime)
    end
    
    runtime.replayGetTransactions = function()
        return ReplayTimeline.getTransactions(runtime)
    end
    
    runtime.replayGetStats = function()
        return ReplayTimeline.getStats(runtime)
    end
end
