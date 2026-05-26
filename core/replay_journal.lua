-- Replay Journal
-- Append-only observer infrastructure for deterministic orchestration recording
-- Records dispatches, metadata, diffs, transactions, scheduler tick, timestamps, capability decisions
-- Journal is NEVER authoritative - pure telemetry consumer

ReplayJournal = {}

-- Journal data storage (append-only ring buffer)
local journal = {
    entries = {
        first = 1,
        last = 0,
        items = {}
    },
    maxSize = 10000,  -- Max entries to keep
    entryId = 0,
    tickIndex = {},   -- tick -> entry IDs
    transactionIndex = {} -- transaction ID -> entry IDs
}

-- Initialize replay journal
function ReplayJournal.init(runtime)
    runtime._replayJournal = journal
    
    -- Subscribe to dispatch events
    runtime.events.onEvent(runtime, 'dispatch:begin', function(event)
        local entry = {
            id = journal.entryId + 1,
            type = 'dispatch',
            tick = event.tick,
            timestamp = event.timestamp or os.time(),
            data = {
                action = event.data.action,
                source = event.data.action.source,
                actionType = event.data.action.type,
                metadata = event.data.action.metadata
            }
        }
        ReplayJournal.append(runtime, entry)
    end, 'replay_journal')
    
    -- Subscribe to dispatch complete events (with diffs)
    runtime.events.onEvent(runtime, 'dispatch:complete', function(event)
        local entry = {
            id = journal.entryId + 1,
            type = 'dispatch_complete',
            tick = event.tick,
            timestamp = event.timestamp or os.time(),
            data = {
                actionId = event.data.actionId,
                diffs = event.data.diffs,
                result = event.data.result
            }
        }
        ReplayJournal.append(runtime, entry)
    end, 'replay_journal')
    
    -- Subscribe to transaction events
    runtime.events.onEvent(runtime, 'transaction:begin', function(event)
        local entry = {
            id = journal.entryId + 1,
            type = 'transaction_begin',
            tick = event.tick,
            timestamp = event.timestamp or os.time(),
            data = {
                id = event.data.id,
                owner = event.data.owner,
                domain = event.data.domain
            }
        }
        ReplayJournal.append(runtime, entry)
        
        -- Index by transaction ID
        journal.transactionIndex[event.data.id] = journal.transactionIndex[event.data.id] or {}
        table.insert(journal.transactionIndex[event.data.id], entry.id)
    end, 'replay_journal')
    
    runtime.events.onEvent(runtime, 'transaction:commit', function(event)
        local entry = {
            id = journal.entryId + 1,
            type = 'transaction_commit',
            tick = event.tick,
            timestamp = event.timestamp or os.time(),
            data = {
                id = event.data.id,
                diffs = event.data.diffs
            }
        }
        ReplayJournal.append(runtime, entry)
    end, 'replay_journal')
    
    runtime.events.onEvent(runtime, 'transaction:rollback', function(event)
        local entry = {
            id = journal.entryId + 1,
            type = 'transaction_rollback',
            tick = event.tick,
            timestamp = event.timestamp or os.time(),
            data = {
                id = event.data.id,
                reason = event.data.reason,
                inverseDiffs = event.data.inverseDiffs
            }
        }
        ReplayJournal.append(runtime, entry)
    end, 'replay_journal')
    
    -- Subscribe to capability decisions
    runtime.events.onEvent(runtime, 'capability:grant', function(event)
        local entry = {
            id = journal.entryId + 1,
            type = 'capability_grant',
            tick = event.tick,
            timestamp = event.timestamp or os.time(),
            data = {
                owner = event.data.owner,
                capability = event.data.capability,
                reason = event.data.reason
            }
        }
        ReplayJournal.append(runtime, entry)
    end, 'replay_journal')
    
    runtime.events.onEvent(runtime, 'capability:deny', function(event)
        local entry = {
            id = journal.entryId + 1,
            type = 'capability_deny',
            tick = event.tick,
            timestamp = event.timestamp or os.time(),
            data = {
                owner = event.data.owner,
                capability = event.data.capability,
                reason = event.data.reason
            }
        }
        ReplayJournal.append(runtime, entry)
    end, 'replay_journal')
    
    -- Subscribe to state change events
    runtime.events.onEvent(runtime, 'state:change', function(event)
        local entry = {
            id = journal.entryId + 1,
            type = 'state_change',
            tick = event.tick,
            timestamp = event.timestamp or os.time(),
            data = {
                path = event.data.path,
                oldValue = event.data.oldValue,
                newValue = event.data.newValue,
                metadata = event.data.metadata
            }
        }
        ReplayJournal.append(runtime, entry)
    end, 'replay_journal')
    
    print('[replay_journal] Append-only journal initialized (max size: ' .. journal.maxSize .. ')')
end

-- Append entry to journal (append-only operation)
function ReplayJournal.append(runtime, entry)
    journal.entryId = entry.id
    journal.entries.last = journal.entries.last + 1
    journal.entries.items[journal.entries.last] = entry
    
    -- Index by tick
    if not journal.tickIndex[entry.tick] then
        journal.tickIndex[entry.tick] = {}
    end
    table.insert(journal.tickIndex[entry.tick], entry.id)
    
    -- Enforce ring buffer size
    if journal.entries.last - journal.entries.first >= journal.maxSize then
        -- Remove oldest entry from tick index
        local oldestEntry = journal.entries.items[journal.entries.first]
        if journal.tickIndex[oldestEntry.tick] then
            for i, id in ipairs(journal.tickIndex[oldestEntry.tick]) do
                if id == oldestEntry.id then
                    table.remove(journal.tickIndex[oldestEntry.tick], i)
                    break
                end
            end
            if #journal.tickIndex[oldestEntry.tick] == 0 then
                journal.tickIndex[oldestEntry.tick] = nil
            end
        end
        
        journal.entries.items[journal.entries.first] = nil
        journal.entries.first = journal.entries.first + 1
    end
end

-- Get entry by ID
function ReplayJournal.getEntry(runtime, entryId)
    return journal.entries.items[entryId]
end

-- Get entries for a specific tick
function ReplayJournal.getEntriesForTick(runtime, tick)
    local entryIds = journal.tickIndex[tick]
    if not entryIds then
        return {}
    end
    
    local entries = {}
    for _, entryId in ipairs(entryIds) do
        table.insert(entries, journal.entries.items[entryId])
    end
    return entries
end

-- Get entries for a transaction
function ReplayJournal.getEntriesForTransaction(runtime, transactionId)
    local entryIds = journal.transactionIndex[transactionId]
    if not entryIds then
        return {}
    end
    
    local entries = {}
    for _, entryId in ipairs(entryIds) do
        table.insert(entries, journal.entries.items[entryId])
    end
    return entries
end

-- Get entries in a tick range
function ReplayJournal.getEntriesInRange(runtime, startTick, endTick)
    local entries = {}
    for tick = startTick, endTick do
        local tickEntries = ReplayJournal.getEntriesForTick(runtime, tick)
        for _, entry in ipairs(tickEntries) do
            table.insert(entries, entry)
        end
    end
    return entries
end

-- Get journal statistics
function ReplayJournal.getStats(runtime)
    local entryCount = journal.entries.last - journal.entries.first + 1
    local tickCount = 0
    for _ in pairs(journal.tickIndex) do
        tickCount = tickCount + 1
    end
    local txCount = 0
    for _ in pairs(journal.transactionIndex) do
        txCount = txCount + 1
    end
    
    return {
        entryCount = entryCount,
        tickCount = tickCount,
        transactionCount = txCount,
        firstEntryId = journal.entries.first,
        lastEntryId = journal.entries.last,
        maxSize = journal.maxSize,
        utilization = entryCount / journal.maxSize
    }
end

-- Export journal API to Runtime
function ReplayJournal.exportAPI(runtime)
    runtime.getReplayEntry = function(entryId)
        return ReplayJournal.getEntry(runtime, entryId)
    end
    
    runtime.getReplayEntriesForTick = function(tick)
        return ReplayJournal.getEntriesForTick(runtime, tick)
    end
    
    runtime.getReplayEntriesForTransaction = function(transactionId)
        return ReplayJournal.getEntriesForTransaction(runtime, transactionId)
    end
    
    runtime.getReplayEntriesInRange = function(startTick, endTick)
        return ReplayJournal.getEntriesInRange(runtime, startTick, endTick)
    end
    
    runtime.getReplayJournalStats = function()
        return ReplayJournal.getStats(runtime)
    end
end
