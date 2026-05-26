-- Runtime Intelligence: Orchestration Anomaly Detection
-- Detects impossible orchestration patterns through observer-only analysis
-- CRITICAL: This module NEVER mutates state, NEVER dispatches actions, NEVER enforces anything
-- This is observer-only cognition infrastructure - intelligence observes, never governs

local IntelligenceAnomalies = {}

-- Anomaly detection registry
local anomalies = {
    scheduler = {},
    replication = {},
    transaction = {},
    capability = {}
}

-- Detection thresholds (configurable)
local thresholds = {
    -- Scheduler thresholds
    scheduler = {
        starvationThreshold = 100, -- ticks without processing
        queueGrowthThreshold = 1000, -- max queue size before anomaly
        recursiveDepthThreshold = 50, -- max recursive task depth
        burstPropagationThreshold = 100, -- tasks in burst window
        recoveryFailureThreshold = 10 -- consecutive recovery failures
    },
    -- Replication thresholds
    replication = {
        densityThreshold = 10000, -- max diffs per tick
        fanoutThreshold = 100, -- max recipients per diff
        migrationStormThreshold = 50, -- ownership changes per tick
        bufferAmplificationThreshold = 5, -- buffer growth multiplier
        flushAsymmetryThreshold = 10 -- flush time variance (ticks)
    },
    -- Transaction thresholds
    transaction = {
        rollbackChainThreshold = 10, -- max consecutive rollbacks
        replayDivergenceThreshold = 1, -- any replay divergence is anomaly
        timingVarianceThreshold = 1000, -- ms variance for similar transactions
        nestedDepthThreshold = 20, -- max nested transaction depth
        authorityInconsistencyThreshold = 1 -- any authority inconsistency is anomaly
    },
    -- Capability thresholds
    capability = {
        denialRateThreshold = 0.5, -- 50% denial rate is suspicious
        escalationChainThreshold = 5, -- max capability grants in chain
        bypassSignatureThreshold = 1, -- any bypass signature is anomaly
        topologyInvalidityThreshold = 1 -- any invalid topology is anomaly
    }
}

-- Rolling window for anomaly detection
local detectionWindow = {
    size = 100, -- ticks
    data = {}
}

-- Scheduler anomaly detection
function IntelligenceAnomalies.detectSchedulerAnomalies(schedulerStats)
    local detected = {}

    -- Detect starvation signatures
    if schedulerStats.idleTicks > thresholds.scheduler.starvationThreshold then
        table.insert(detected, {
            type = 'scheduler_starvation',
            severity = 'high',
            data = {
                idleTicks = schedulerStats.idleTicks,
                threshold = thresholds.scheduler.starvationThreshold
            },
            timestamp = os.time(),
            tick = Runtime.getTick()
        })
    end

    -- Detect impossible queue growth
    if schedulerStats.queueSize > thresholds.scheduler.queueGrowthThreshold then
        table.insert(detected, {
            type = 'scheduler_queue_explosion',
            severity = 'critical',
            data = {
                queueSize = schedulerStats.queueSize,
                threshold = thresholds.scheduler.queueGrowthThreshold
            },
            timestamp = os.time(),
            tick = Runtime.getTick()
        })
    end

    -- Detect recursive amplification
    if schedulerStats.maxRecursiveDepth > thresholds.scheduler.recursiveDepthThreshold then
        table.insert(detected, {
            type = 'scheduler_recursive_amplification',
            severity = 'high',
            data = {
                depth = schedulerStats.maxRecursiveDepth,
                threshold = thresholds.scheduler.recursiveDepthThreshold
            },
            timestamp = os.time(),
            tick = Runtime.getTick()
        })
    end

    -- Detect burst propagation instability
    if schedulerStats.burstTaskCount > thresholds.scheduler.burstPropagationThreshold then
        table.insert(detected, {
            type = 'scheduler_burst_instability',
            severity = 'medium',
            data = {
                burstCount = schedulerStats.burstTaskCount,
                threshold = thresholds.scheduler.burstPropagationThreshold
            },
            timestamp = os.time(),
            tick = Runtime.getTick()
        })
    end

    -- Detect recovery collapse
    if schedulerStats.consecutiveRecoveryFailures > thresholds.scheduler.recoveryFailureThreshold then
        table.insert(detected, {
            type = 'scheduler_recovery_collapse',
            severity = 'critical',
            data = {
                failures = schedulerStats.consecutiveRecoveryFailures,
                threshold = thresholds.scheduler.recoveryFailureThreshold
            },
            timestamp = os.time(),
            tick = Runtime.getTick()
        })
    end

    -- Store detected anomalies
    for _, anomaly in ipairs(detected) do
        table.insert(anomalies.scheduler, anomaly)
        print('[intelligence:anomalies] SCHEDULER ANOMALY DETECTED:', anomaly.type, anomaly.severity)
    end

    return detected
end

-- Replication anomaly detection
function IntelligenceAnomalies.detectReplicationAnomalies(replicationStats)
    local detected = {}

    -- Detect impossible replication density
    if replicationStats.diffsPerTick > thresholds.replication.densityThreshold then
        table.insert(detected, {
            type = 'replication_density_explosion',
            severity = 'critical',
            data = {
                diffsPerTick = replicationStats.diffsPerTick,
                threshold = thresholds.replication.densityThreshold
            },
            timestamp = os.time(),
            tick = Runtime.getTick()
        })
    end

    -- Detect invalid topology fanout
    if replicationStats.maxFanout > thresholds.replication.fanoutThreshold then
        table.insert(detected, {
            type = 'replication_invalid_fanout',
            severity = 'high',
            data = {
                fanout = replicationStats.maxFanout,
                threshold = thresholds.replication.fanoutThreshold
            },
            timestamp = os.time(),
            tick = Runtime.getTick()
        })
    end

    -- Detect ownership migration storms
    if replicationStats.ownershipMigrations > thresholds.replication.migrationStormThreshold then
        table.insert(detected, {
            type = 'replication_migration_storm',
            severity = 'high',
            data = {
                migrations = replicationStats.ownershipMigrations,
                threshold = thresholds.replication.migrationStormThreshold
            },
            timestamp = os.time(),
            tick = Runtime.getTick()
        })
    end

    -- Detect buffer amplification
    if replicationStats.bufferGrowthMultiplier > thresholds.replication.bufferAmplificationThreshold then
        table.insert(detected, {
            type = 'replication_buffer_amplification',
            severity = 'medium',
            data = {
                multiplier = replicationStats.bufferGrowthMultiplier,
                threshold = thresholds.replication.bufferAmplificationThreshold
            },
            timestamp = os.time(),
            tick = Runtime.getTick()
        })
    end

    -- Detect flush asymmetry
    if replicationStats.flushTimeVariance > thresholds.replication.flushAsymmetryThreshold then
        table.insert(detected, {
            type = 'replication_flush_asymmetry',
            severity = 'medium',
            data = {
                variance = replicationStats.flushTimeVariance,
                threshold = thresholds.replication.flushAsymmetryThreshold
            },
            timestamp = os.time(),
            tick = Runtime.getTick()
        })
    end

    -- Store detected anomalies
    for _, anomaly in ipairs(detected) do
        table.insert(anomalies.replication, anomaly)
        print('[intelligence:anomalies] REPLICATION ANOMALY DETECTED:', anomaly.type, anomaly.severity)
    end

    return detected
end

-- Transaction anomaly detection
function IntelligenceAnomalies.detectTransactionAnomalies(transactionStats)
    local detected = {}

    -- Detect impossible rollback chains
    if transactionStats.consecutiveRollbacks > thresholds.transaction.rollbackChainThreshold then
        table.insert(detected, {
            type = 'transaction_rollback_chain',
            severity = 'high',
            data = {
                rollbacks = transactionStats.consecutiveRollbacks,
                threshold = thresholds.transaction.rollbackChainThreshold
            },
            timestamp = os.time(),
            tick = Runtime.getTick()
        })
    end

    -- Detect replay divergence (any divergence is anomaly)
    if transactionStats.replayDivergenceCount > thresholds.transaction.replayDivergenceThreshold then
        table.insert(detected, {
            type = 'transaction_replay_divergence',
            severity = 'critical',
            data = {
                divergences = transactionStats.replayDivergenceCount,
                threshold = thresholds.transaction.replayDivergenceThreshold
            },
            timestamp = os.time(),
            tick = Runtime.getTick()
        })
    end

    -- Detect transaction timing impossibilities
    if transactionStats.timingVariance > thresholds.transaction.timingVarianceThreshold then
        table.insert(detected, {
            type = 'transaction_timing_impossibility',
            severity = 'medium',
            data = {
                variance = transactionStats.timingVariance,
                threshold = thresholds.transaction.timingVarianceThreshold
            },
            timestamp = os.time(),
            tick = Runtime.getTick()
        })
    end

    -- Detect nested orchestration signatures
    if transactionStats.maxNestedDepth > thresholds.transaction.nestedDepthThreshold then
        table.insert(detected, {
            type = 'transaction_nested_orchestration',
            severity = 'high',
            data = {
                depth = transactionStats.maxNestedDepth,
                threshold = thresholds.transaction.nestedDepthThreshold
            },
            timestamp = os.time(),
            tick = Runtime.getTick()
        })
    end

    -- Detect authority inconsistencies (any inconsistency is anomaly)
    if transactionStats.authorityInconsistencies > thresholds.transaction.authorityInconsistencyThreshold then
        table.insert(detected, {
            type = 'transaction_authority_inconsistency',
            severity = 'critical',
            data = {
                inconsistencies = transactionStats.authorityInconsistencies,
                threshold = thresholds.transaction.authorityInconsistencyThreshold
            },
            timestamp = os.time(),
            tick = Runtime.getTick()
        })
    end

    -- Store detected anomalies
    for _, anomaly in ipairs(detected) do
        table.insert(anomalies.transaction, anomaly)
        print('[intelligence:anomalies] TRANSACTION ANOMALY DETECTED:', anomaly.type, anomaly.severity)
    end

    return detected
end

-- Capability anomaly detection
function IntelligenceAnomalies.detectCapabilityAnomalies(capabilityStats)
    local detected = {}

    -- Detect suspicious denial patterns
    if capabilityStats.denialRate > thresholds.capability.denialRateThreshold then
        table.insert(detected, {
            type = 'capability_suspicious_denials',
            severity = 'medium',
            data = {
                denialRate = capabilityStats.denialRate,
                threshold = thresholds.capability.denialRateThreshold
            },
            timestamp = os.time(),
            tick = Runtime.getTick()
        })
    end

    -- Detect capability escalation chains
    if capabilityStats.escalationChainLength > thresholds.capability.escalationChainThreshold then
        table.insert(detected, {
            type = 'capability_escalation_chain',
            severity = 'high',
            data = {
                chainLength = capabilityStats.escalationChainLength,
                threshold = thresholds.capability.escalationChainThreshold
            },
            timestamp = os.time(),
            tick = Runtime.getTick()
        })
    end

    -- Detect orchestration bypass signatures (any bypass is anomaly)
    if capabilityStats.bypassSignatures > thresholds.capability.bypassSignatureThreshold then
        table.insert(detected, {
            type = 'capability_bypass_signature',
            severity = 'critical',
            data = {
                signatures = capabilityStats.bypassSignatures,
                threshold = thresholds.capability.bypassSignatureThreshold
            },
            timestamp = os.time(),
            tick = Runtime.getTick()
        })
    end

    -- Detect invalid authority topology (any invalidity is anomaly)
    if capabilityStats.topologyInvalidities > thresholds.capability.topologyInvalidityThreshold then
        table.insert(detected, {
            type = 'capability_invalid_topology',
            severity = 'critical',
            data = {
                invalidities = capabilityStats.topologyInvalidities,
                threshold = thresholds.capability.topologyInvalidityThreshold
            },
            timestamp = os.time(),
            tick = Runtime.getTick()
        })
    end

    -- Store detected anomalies
    for _, anomaly in ipairs(detected) do
        table.insert(anomalies.capability, anomaly)
        print('[intelligence:anomalies] CAPABILITY ANOMALY DETECTED:', anomaly.type, anomaly.severity)
    end

    return detected
end

-- Comprehensive anomaly detection (orchestration impossibility detection)
function IntelligenceAnomalies.detectAllAnomalies()
    local currentTick = Runtime.getTick()
    
    -- Collect runtime statistics
    local schedulerStats = Runtime.getSchedulerStats() or {}
    local replicationStats = Runtime.getReplicationStats() or {}
    local transactionStats = Runtime.getTransactionStats() or {}
    local capabilityStats = Runtime.getCapabilityStats() or {}

    -- Detect anomalies across all subsystems
    local schedulerAnomalies = IntelligenceAnomalies.detectSchedulerAnomalies(schedulerStats)
    local replicationAnomalies = IntelligenceAnomalies.detectReplicationAnomalies(replicationStats)
    local transactionAnomalies = IntelligenceAnomalies.detectTransactionAnomalies(transactionStats)
    local capabilityAnomalies = IntelligenceAnomalies.detectCapabilityAnomalies(capabilityStats)

    -- Store in detection window
    table.insert(detectionWindow.data, {
        tick = currentTick,
        scheduler = schedulerAnomalies,
        replication = replicationAnomalies,
        transaction = transactionAnomalies,
        capability = capabilityAnomalies,
        timestamp = os.time()
    })

    -- Maintain window size
    if #detectionWindow.data > detectionWindow.size then
        table.remove(detectionWindow.data, 1)
    end

    -- Return comprehensive anomaly report
    return {
        tick = currentTick,
        timestamp = os.time(),
        totalAnomalies = #schedulerAnomalies + #replicationAnomalies + #transactionAnomalies + #capabilityAnomalies,
        scheduler = schedulerAnomalies,
        replication = replicationAnomalies,
        transaction = transactionAnomalies,
        capability = capabilityAnomalies
    }
end

-- Get anomaly history
function IntelligenceAnomalies.getAnomalyHistory(category)
    if category then
        return anomalies[category] or {}
    end
    return anomalies
end

-- Get detection window data
function IntelligenceAnomalies.getDetectionWindow()
    return detectionWindow.data
end

-- Clear anomaly history (observer-only - does NOT affect runtime state)
function IntelligenceAnomalies.clearAnomalyHistory()
    anomalies = {
        scheduler = {},
        replication = {},
        transaction = {},
        capability = {}
    }
    detectionWindow.data = {}
end

-- Configure detection thresholds
function IntelligenceAnomalies.configureThresholds(category, newThresholds)
    if thresholds[category] then
        for key, value in pairs(newThresholds) do
            thresholds[category][key] = value
        end
    end
end

-- Get current thresholds
function IntelligenceAnomalies.getThresholds()
    return thresholds
end

-- Export module
return IntelligenceAnomalies
