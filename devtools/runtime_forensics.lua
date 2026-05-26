-- Runtime Forensics: Orchestration Archaeology Infrastructure
-- Causal orchestration investigation through observer-only analysis
-- CRITICAL: This module NEVER mutates state, NEVER dispatches actions, NEVER enforces anything
-- This is observer-only cognition infrastructure - intelligence observes, never governs
--
-- Philosophy: Reconstruct orchestration causality historically
-- This is distributed runtime archaeology - incident reconstruction capability

local RuntimeForensics = {}

-- Forensics data registry
local forensicsData = {
    anomalies = {},
    entityTraces = {},
    playerTraces = {},
    transactionTraces = {},
    replicationTraces = {},
    orchestrationReports = {}
}

-- Register forensics commands
function RuntimeForensics.init(Runtime)
    -- /runtime_anomaly_log - View detected anomalies
    RegisterCommand('runtime_anomaly_log', function(source, args, rawCommand)
        local category = args[1]
        local limit = tonumber(args[2]) or 50
        
        local anomalies = Runtime.intelligence.anomalies.getAnomalyHistory(category)
        local count = 0
        
        print('[forensics] Anomaly Log (Category: ' .. (category or 'ALL') .. ')')
        print('[forensics] ======================================')
        
        for i = #anomalies, 1, -1 do
            if count >= limit then break end
            local anomaly = anomalies[i]
            print(string.format('[forensics] [%d] %s | Severity: %s | Tick: %d | Time: %s',
                i, anomaly.type, anomaly.severity, anomaly.tick, os.date('%H:%M:%S', anomaly.timestamp)))
            print('[forensics]   Data: ' .. json.encode(anomaly.data))
            count = count + 1
        end
        
        print('[forensics] Total anomalies shown: ' .. count)
    end, true)
    
    -- /runtime_trace_entity - Trace entity orchestration history
    RegisterCommand('runtime_trace_entity', function(source, args, rawCommand)
        local entityId = tonumber(args[1])
        local startTick = tonumber(args[2]) or 0
        local endTick = tonumber(args[3]) or Runtime.getTick()
        
        if not entityId then
            print('[forensics] Usage: /runtime_trace_entity [entityId] [startTick] [endTick]')
            return
        end
        
        print('[forensics] Entity Trace: Entity ' .. entityId)
        print('[forensics] Tick Range: ' .. startTick .. ' - ' .. endTick)
        print('[forensics] ======================================')
        
        -- Query replay journal for entity-related actions
        local journal = Runtime.replayJournal.getJournal()
        local entityActions = {}
        
        for tick, entry in pairs(journal) do
            if tick >= startTick and tick <= endTick then
                if entry.action and entry.action.entityId == entityId then
                    table.insert(entityActions, {
                        tick = tick,
                        action = entry.action,
                        timestamp = entry.timestamp
                    })
                end
            end
        end
        
        print('[forensics] Total entity actions: ' .. #entityActions)
        
        for _, actionEntry in ipairs(entityActions) do
            print(string.format('[forensics] Tick %d | %s | %s',
                actionEntry.tick,
                actionEntry.action.type,
                os.date('%H:%M:%S', actionEntry.timestamp)))
            print('[forensics]   Action: ' .. json.encode(actionEntry.action))
        end
    end, true)
    
    -- /runtime_trace_player - Trace player orchestration history
    RegisterCommand('runtime_trace_player', function(source, args, rawCommand)
        local playerId = tonumber(args[1])
        local startTick = tonumber(args[2]) or 0
        local endTick = tonumber(args[3]) or Runtime.getTick()
        
        if not playerId then
            print('[forensics] Usage: /runtime_trace_player [playerId] [startTick] [endTick]')
            return
        end
        
        print('[forensics] Player Trace: Player ' .. playerId)
        print('[forensics] Tick Range: ' .. startTick .. ' - ' .. endTick)
        print('[forensics] ======================================')
        
        -- Query replay journal for player-related actions
        local journal = Runtime.replayJournal.getJournal()
        local playerActions = {}
        
        for tick, entry in pairs(journal) do
            if tick >= startTick and tick <= endTick then
                if entry.action and entry.action.source == playerId then
                    table.insert(playerActions, {
                        tick = tick,
                        action = entry.action,
                        timestamp = entry.timestamp
                    })
                end
            end
        end
        
        print('[forensics] Total player actions: ' .. #playerActions)
        
        for _, actionEntry in ipairs(playerActions) do
            print(string.format('[forensics] Tick %d | %s | %s',
                actionEntry.tick,
                actionEntry.action.type,
                os.date('%H:%M:%S', actionEntry.timestamp)))
            print('[forensics]   Action: ' .. json.encode(actionEntry.action))
        end
        
        -- Show capability denials for player
        local capabilityEvents = Runtime.events.getHistoryByName('capability:denied')
        print('[forensics] Capability Denials: ' .. #capabilityEvents)
        
        for _, event in ipairs(capabilityEvents) do
            if event.data and event.data.source == playerId then
                print(string.format('[forensics] Denied: %s | Tick: %d | Reason: %s',
                    event.data.capability, event.tick, event.data.reason or 'Unknown'))
            end
        end
    end, true)
    
    -- /runtime_trace_transaction - Trace transaction orchestration chain
    RegisterCommand('runtime_trace_transaction', function(source, args, rawCommand)
        local transactionId = tonumber(args[1])
        
        if not transactionId then
            print('[forensics] Usage: /runtime_trace_transaction [transactionId]')
            return
        end
        
        print('[forensics] Transaction Trace: TX ' .. transactionId)
        print('[forensics] ======================================')
        
        -- Get transaction history
        local txHistory = Runtime.getTransactionHistory()
        local transaction = nil
        
        for _, tx in ipairs(txHistory) do
            if tx.id == transactionId then
                transaction = tx
                break
            end
        end
        
        if not transaction then
            print('[forensics] Transaction not found')
            return
        end
        
        print(string.format('[forensics] ID: %d | Status: %s | Start Tick: %d | End Tick: %d',
            transaction.id, transaction.status, transaction.startTick, transaction.endTick))
        print(string.format('[forensics] Duration: %dms | Actions: %d | Diffs: %d',
            transaction.duration, #transaction.actions, #transaction.appliedDiffs))
        
        print('[forensics] Transaction Actions:')
        for i, action in ipairs(transaction.actions) do
            print(string.format('[forensics]   [%d] %s | Source: %s',
                i, action.type, action.source))
        end
        
        print('[forensics] Applied Diffs:')
        for i, diff in ipairs(transaction.appliedDiffs) do
            print(string.format('[forensics]   [%d] %s | Old: %s | New: %s',
                i, diff.path, json.encode(diff.old), json.encode(diff.value)))
        end
        
        -- Query replay journal for transaction-related entries
        local journal = Runtime.replayJournal.getJournal()
        local txEntries = {}
        
        for tick, entry in pairs(journal) do
            if entry.transactionId == transactionId then
                table.insert(txEntries, {
                    tick = tick,
                    entry = entry
                })
            end
        end
        
        print('[forensics] Journal Entries: ' .. #txEntries)
        
        for _, txEntry in ipairs(txEntries) do
            print(string.format('[forensics] Tick %d | Type: %s',
                txEntry.tick, txEntry.entry.type))
        end
    end, true)
    
    -- /runtime_trace_replication - Trace replication topology history
    RegisterCommand('runtime_trace_replication', function(source, args, rawCommand)
        local pathPattern = args[1] or '*'
        local startTick = tonumber(args[2]) or 0
        local endTick = tonumber(args[3]) or Runtime.getTick()
        
        print('[forensics] Replication Trace: ' .. pathPattern)
        print('[forensics] Tick Range: ' .. startTick .. ' - ' .. endTick)
        print('[forensics] ======================================')
        
        -- Query replay journal for replication-related entries
        local journal = Runtime.replayJournal.getJournal()
        local replicationEntries = {}
        
        for tick, entry in pairs(journal) do
            if tick >= startTick and tick <= endTick then
                if entry.type == 'replication' then
                    if pathPattern == '*' or string.match(entry.path or '', pathPattern) then
                        table.insert(replicationEntries, {
                            tick = tick,
                            entry = entry
                        })
                    end
                end
            end
        end
        
        print('[forensics] Total replication events: ' .. #replicationEntries)
        
        for _, repEntry in ipairs(replicationEntries) do
            print(string.format('[forensics] Tick %d | Path: %s | Recipients: %d',
                repEntry.tick, repEntry.entry.path or 'N/A', repEntry.entry.recipientCount or 0))
            if repEntry.entry.diff then
                print('[forensics]   Diff: ' .. json.encode(repEntry.entry.diff))
            end
        end
        
        -- Show replication statistics
        local repStats = Runtime.getReplicationStats()
        print('[forensics] Current Replication Stats:')
        print(string.format('[forensics]   Total Diffs: %d | Buffer Size: %d | Flush Count: %d',
            repStats.totalDiffs or 0, repStats.bufferSize or 0, repStats.flushCount or 0))
    end, true)
    
    -- /runtime_orchestration_report - Comprehensive orchestration investigation
    RegisterCommand('runtime_orchestration_report', function(source, args, rawCommand)
        local startTick = tonumber(args[1]) or 0
        local endTick = tonumber(args[2]) or Runtime.getTick()
        
        print('[forensics] Orchestration Report')
        print('[forensics] Tick Range: ' .. startTick .. ' - ' .. endTick)
        print('[forensics] ======================================')
        
        -- Scheduler Analysis
        print('[forensics] SCHEDULER ANALYSIS:')
        local schedulerStats = Runtime.getSchedulerStats()
        print(string.format('[forensics]   Current Tick: %d | Queue Size: %d | Throughput: %d',
            Runtime.getTick(), schedulerStats.queueSize or 0, schedulerStats.throughput or 0))
        print(string.format('[forensics]   Idle Ticks: %d | Recursive Depth: %d',
            schedulerStats.idleTicks or 0, schedulerStats.maxRecursiveDepth or 0))
        
        -- Transaction Analysis
        print('[forensics] TRANSACTION ANALYSIS:')
        local txHistory = Runtime.getTransactionHistory()
        local txCount = 0
        local rollbackCount = 0
        
        for _, tx in ipairs(txHistory) do
            if tx.startTick >= startTick and tx.startTick <= endTick then
                txCount = txCount + 1
                if tx.status == 'rolledback' then
                    rollbackCount = rollbackCount + 1
                end
            end
        end
        
        print(string.format('[forensics]   Transactions: %d | Rollbacks: %d | Rollback Rate: %.2f%%',
            txCount, rollbackCount, txCount > 0 and (rollbackCount / txCount * 100) or 0))
        
        -- Replication Analysis
        print('[forensics] REPLICATION ANALYSIS:')
        local repStats = Runtime.getReplicationStats()
        print(string.format('[forensics]   Total Diffs: %d | Buffer Size: %d | Flush Count: %d',
            repStats.totalDiffs or 0, repStats.bufferSize or 0, repStats.flushCount or 0))
        
        -- Anomaly Analysis
        print('[forensics] ANOMALY ANALYSIS:')
        local anomalies = Runtime.intelligence.anomalies.getAnomalyHistory()
        local anomalyCount = 0
        local criticalCount = 0
        
        for _, anomaly in ipairs(anomalies) do
            if anomaly.tick >= startTick and anomaly.tick <= endTick then
                anomalyCount = anomalyCount + 1
                if anomaly.severity == 'critical' then
                    criticalCount = criticalCount + 1
                end
            end
        end
        
        print(string.format('[forensics]   Total Anomalies: %d | Critical: %d',
            anomalyCount, criticalCount))
        
        -- Anti-Cheat Analysis
        print('[forensics] ANTI-CHEAT ANALYSIS:')
        local violations = Runtime.intelligence.anticheat.getDetectionHistory()
        local violationCount = 0
        
        for _, violation in ipairs(violations.orchestration or {}) do
            if violation.tick >= startTick and violation.tick <= endTick then
                violationCount = violationCount + 1
            end
        end
        
        print(string.format('[forensics]   Orchestration Violations: %d', violationCount))
        
        -- Behavior Baseline Status
        print('[forensics] BEHAVIOR BASELINE STATUS:')
        local baselines = Runtime.intelligence.behavior.getBaselines()
        
        for category, metrics in pairs(baselines) do
            print('[forensics]   ' .. category .. ':')
            for metric, baseline in pairs(metrics) do
                local established = Runtime.intelligence.behavior.isBaselineEstablished(category, metric)
                print(string.format('[forensics]     %s: Baseline %s | Samples: %d | Mean: %.2f',
                    metric, established and 'ESTABLISHED' or 'LEARNING', #baseline.samples, baseline.mean))
            end
        end
        
        -- Replay Consistency
        print('[forensics] REPLAY CONSISTENCY:')
        local journal = Runtime.replayJournal.getJournal()
        local journalSize = 0
        for _ in pairs(journal) do journalSize = journalSize + 1 end
        
        print(string.format('[forensics]   Journal Entries: %d | Timeline Available: %s',
            journalSize, Runtime.replayTimeline.isAvailable() and 'YES' or 'NO'))
        
        print('[forensics] ======================================')
        print('[forensics] Report Complete')
    end, true)
    
    print('[forensics] Runtime forensics initialized')
    print('[forensics] Commands: /runtime_anomaly_log, /runtime_trace_entity, /runtime_trace_player, /runtime_trace_transaction, /runtime_trace_replication, /runtime_orchestration_report')
end

-- Initialize forensics when Runtime is available
CreateThread(function()
    while not Runtime do
        Wait(100)
    end
    RuntimeForensics.init(Runtime)
end)

-- Export module
return RuntimeForensics
