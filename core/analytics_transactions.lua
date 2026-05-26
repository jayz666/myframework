-- Transaction Analytics
-- Observer-only infrastructure for transaction timelines
-- Tracks transaction duration, rollback frequency, transaction clustering, orchestration grouping, replay consistency
-- Analytics NEVER mutate state - pure telemetry consumers

TransactionAnalytics = {}

-- Analytics data storage
local data = {
    durationHistory = {},        -- Transaction execution time
    rollbackFrequency = {},     -- Rollback rate tracking
    clusteringBehavior = {},    -- Transaction grouping by domain
    orchestrationGrouping = {}, -- Transaction grouping by owner
    replayConsistency = {},     -- Determinism validation
    transactionFlow = {}        -- Transaction lifecycle tracking
}

-- Initialize transaction analytics
function TransactionAnalytics.init(runtime)
    runtime._transactionAnalytics = data
    
    -- Subscribe to transaction begin events
    runtime.events.onEvent(runtime, 'transaction:begin', function(event)
        local txId = event.data.id
        local tick = event.tick
        
        data.transactionFlow[txId] = {
            id = txId,
            beginTick = tick,
            state = 'active',
            owner = event.data.owner,
            domain = event.data.domain
        }
        
        if not data.durationHistory[txId] then
            data.durationHistory[txId] = {
                beginTick = tick,
                state = 'active'
            }
        end
    end, 'transaction_analytics')
    
    -- Subscribe to transaction commit events
    runtime.events.onEvent(runtime, 'transaction:commit', function(event)
        local txId = event.data.id
        local tick = event.tick
        
        if data.transactionFlow[txId] then
            data.transactionFlow[txId].endTick = tick
            data.transactionFlow[txId].state = 'committed'
            data.transactionFlow[txId].duration = tick - data.transactionFlow[txId].beginTick
        end
        
        if data.durationHistory[txId] then
            data.durationHistory[txId].endTick = tick
            data.durationHistory[txId].state = 'committed'
            data.durationHistory[txId].duration = tick - data.durationHistory[txId].beginTick
        end
        
        -- Track clustering by domain
        local domain = event.data.domain
        if domain then
            if not data.clusteringBehavior[domain] then
                data.clusteringBehavior[domain] = {
                    count = 0,
                    totalDuration = 0
                }
            end
            data.clusteringBehavior[domain].count = data.clusteringBehavior[domain].count + 1
            if data.durationHistory[txId].duration then
                data.clusteringBehavior[domain].totalDuration = data.clusteringBehavior[domain].totalDuration + data.durationHistory[txId].duration
            end
        end
        
        -- Track orchestration grouping by owner
        local owner = event.data.owner
        if owner then
            if not data.orchestrationGrouping[owner] then
                data.orchestrationGrouping[owner] = {
                    count = 0,
                    committed = 0,
                    rolledBack = 0
                }
            end
            data.orchestrationGrouping[owner].count = data.orchestrationGrouping[owner].count + 1
            data.orchestrationGrouping[owner].committed = data.orchestrationGrouping[owner].committed + 1
        end
    end, 'transaction_analytics')
    
    -- Subscribe to transaction rollback events
    runtime.events.onEvent(runtime, 'transaction:rollback', function(event)
        local txId = event.data.id
        local tick = event.tick
        local reason = event.data.reason
        
        if data.transactionFlow[txId] then
            data.transactionFlow[txId].endTick = tick
            data.transactionFlow[txId].state = 'rolled_back'
            data.transactionFlow[txId].duration = tick - data.transactionFlow[txId].beginTick
            data.transactionFlow[txId].reason = reason
        end
        
        if data.durationHistory[txId] then
            data.durationHistory[txId].endTick = tick
            data.durationHistory[txId].state = 'rolled_back'
            data.durationHistory[txId].duration = tick - data.durationHistory[txId].beginTick
        end
        
        -- Track rollback frequency per tick
        if not data.rollbackFrequency[tick] then
            data.rollbackFrequency[tick] = 0
        end
        data.rollbackFrequency[tick] = data.rollbackFrequency[tick] + 1
        
        -- Track orchestration grouping by owner
        local owner = event.data.owner
        if owner then
            if not data.orchestrationGrouping[owner] then
                data.orchestrationGrouping[owner] = {
                    count = 0,
                    committed = 0,
                    rolledBack = 0
                }
            end
            data.orchestrationGrouping[owner].count = data.orchestrationGrouping[owner].count + 1
            data.orchestrationGrouping[owner].rolledBack = data.orchestrationGrouping[owner].rolledBack + 1
        end
    end, 'transaction_analytics')
    
    -- Subscribe to replay events for consistency validation
    runtime.events.onEvent(runtime, 'transaction:replay', function(event)
        local txId = event.data.id
        local tick = event.tick
        local consistent = event.data.consistent
        
        if not data.replayConsistency[txId] then
            data.replayConsistency[txId] = {}
        end
        
        data.replayConsistency[txId] = {
            replayedAt = tick,
            consistent = consistent,
            originalDuration = data.durationHistory[txId] and data.durationHistory[txId].duration
        }
    end, 'transaction_analytics')
end

-- Get transaction duration history
function TransactionAnalytics.getDurationHistory(runtime)
    return data.durationHistory
end

-- Get rollback frequency
function TransactionAnalytics.getRollbackFrequency(runtime)
    return data.rollbackFrequency
end

-- Get clustering behavior
function TransactionAnalytics.getClusteringBehavior(runtime)
    return data.clusteringBehavior
end

-- Get orchestration grouping
function TransactionAnalytics.getOrchestrationGrouping(runtime)
    return data.orchestrationGrouping
end

-- Get replay consistency
function TransactionAnalytics.getReplayConsistency(runtime)
    return data.replayConsistency
end

-- Get transaction flow
function TransactionAnalytics.getTransactionFlow(runtime)
    return data.transactionFlow
end

-- Calculate transaction health metrics
function TransactionAnalytics.getHealthMetrics(runtime)
    local currentTick = runtime.scheduler.getTick(runtime)
    
    -- Count rollbacks in last 100 ticks
    local recentRollbacks = 0
    for i = math.max(1, currentTick - 99), currentTick do
        if data.rollbackFrequency[i] then
            recentRollbacks = recentRollbacks + data.rollbackFrequency[i]
        end
    end
    
    -- Calculate average transaction duration
    local totalDuration = 0
    local txCount = 0
    for txId, txData in pairs(data.durationHistory) do
        if txData.duration then
            totalDuration = totalDuration + txData.duration
            txCount = txCount + 1
        end
    end
    local avgDuration = txCount > 0 and (totalDuration / txCount) or 0
    
    -- Calculate rollback rate
    local totalCommitted = 0
    local totalRolledBack = 0
    for owner, ownerData in pairs(data.orchestrationGrouping) do
        totalCommitted = totalCommitted + ownerData.committed
        totalRolledBack = totalRolledBack + ownerData.rolledBack
    end
    local totalTransactions = totalCommitted + totalRolledBack
    local rollbackRate = totalTransactions > 0 and (totalRolledBack / totalTransactions) or 0
    
    -- Check replay consistency
    local consistentReplays = 0
    local totalReplays = 0
    for txId, replayData in pairs(data.replayConsistency) do
        totalReplays = totalReplays + 1
        if replayData.consistent then
            consistentReplays = consistentReplays + 1
        end
    end
    local consistencyRate = totalReplays > 0 and (consistentReplays / totalReplays) or 1.0
    
    return {
        recentRollbacks = recentRollbacks,
        avgDuration = avgDuration,
        rollbackRate = rollbackRate,
        consistencyRate = consistencyRate,
        totalTransactions = totalTransactions,
        health = recentRollbacks < 10 and rollbackRate < 0.1 and consistencyRate > 0.95 and 'healthy' or 'degraded'
    }
end

-- Export analytics functions to Runtime
function TransactionAnalytics.exportAPI(runtime)
    runtime.getTransactionAnalytics = function()
        return TransactionAnalytics.getHealthMetrics(runtime)
    end
    
    runtime.getTransactionHistory = function()
        return TransactionAnalytics.getTransactionFlow(runtime)
    end
    
    runtime.getTransactionClustering = function()
        return TransactionAnalytics.getClusteringBehavior(runtime)
    end
    
    runtime.getTransactionReplayStats = function()
        return TransactionAnalytics.getReplayConsistency(runtime)
    end
end
