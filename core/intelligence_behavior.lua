-- Runtime Intelligence: Behavior Modeling
-- Models normal orchestration physiology to detect topology deviation
-- CRITICAL: This module NEVER mutates state, NEVER dispatches actions, NEVER enforces anything
-- This is observer-only cognition infrastructure - intelligence observes, never governs
--
-- Philosophy: Learn what healthy orchestration looks like, then detect deviation
-- This is the foundation of runtime cognition - understanding orchestration physiology

local IntelligenceBehavior = {}

-- Behavior baseline models (learned from runtime observation)
local baselines = {
    scheduler = {
        queueSize = {mean = 0, variance = 0, samples = {}},
        taskThroughput = {mean = 0, variance = 0, samples = {}},
        idleRatio = {mean = 0, variance = 0, samples = {}},
        recursiveDepth = {mean = 0, variance = 0, samples = {}},
        burstFrequency = {mean = 0, variance = 0, samples = {}}
    },
    transaction = {
        throughput = {mean = 0, variance = 0, samples = {}},
        rollbackRate = {mean = 0, variance = 0, samples = {}},
        duration = {mean = 0, variance = 0, samples = {}},
        nestingDepth = {mean = 0, variance = 0, samples = {}},
        atomicity = {mean = 0, variance = 0, samples = {}}
    },
    replication = {
        diffRate = {mean = 0, variance = 0, samples = {}},
        fanoutRatio = {mean = 0, variance = 0, samples = {}},
        bufferUtilization = {mean = 0, variance = 0, samples = {}},
        flushLatency = {mean = 0, variance = 0, samples = {}},
        ownershipStability = {mean = 0, variance = 0, samples = {}}
    },
    subscription = {
        density = {mean = 0, variance = 0, samples = {}},
        activationRate = {mean = 0, variance = 0, samples = {}},
        pathComplexity = {mean = 0, variance = 0, samples = {}},
        cascadeDepth = {mean = 0, variance = 0, samples = {}},
        reactivity = {mean = 0, variance = 0, samples = {}}
    },
    orchestration = {
        dispatchRhythm = {mean = 0, variance = 0, samples = {}},
        stateMutationRate = {mean = 0, variance = 0, samples = {}},
        eventFlow = {mean = 0, variance = 0, samples = {}},
        capabilityUsage = {mean = 0, variance = 0, samples = {}},
        topologyStability = {mean = 0, variance = 0, samples = {}}
    }
}

-- Deviation detection thresholds (configurable)
local deviationThresholds = {
    scheduler = {
        queueSize = 3.0, -- standard deviations
        taskThroughput = 3.0,
        idleRatio = 3.0,
        recursiveDepth = 3.0,
        burstFrequency = 3.0
    },
    transaction = {
        throughput = 3.0,
        rollbackRate = 3.0,
        duration = 3.0,
        nestingDepth = 3.0,
        atomicity = 3.0
    },
    replication = {
        diffRate = 3.0,
        fanoutRatio = 3.0,
        bufferUtilization = 3.0,
        flushLatency = 3.0,
        ownershipStability = 3.0
    },
    subscription = {
        density = 3.0,
        activationRate = 3.0,
        pathComplexity = 3.0,
        cascadeDepth = 3.0,
        reactivity = 3.0
    },
    orchestration = {
        dispatchRhythm = 3.0,
        stateMutationRate = 3.0,
        eventFlow = 3.0,
        capabilityUsage = 3.0,
        topologyStability = 3.0
    }
}

-- Rolling window for behavior learning
local learningWindow = {
    size = 500, -- ticks
    data = {}
}

-- Minimum samples required for baseline establishment
local minSamples = 100

-- Statistical helper: calculate mean
local function calculateMean(samples)
    if #samples == 0 then return 0 end
    local sum = 0
    for _, value in ipairs(samples) do
        sum = sum + value
    end
    return sum / #samples
end

-- Statistical helper: calculate variance
local function calculateVariance(samples, mean)
    if #samples == 0 then return 0 end
    local sum = 0
    for _, value in ipairs(samples) do
        sum = sum + (value - mean) ^ 2
    end
    return sum / #samples
end

-- Statistical helper: calculate standard deviation
local function calculateStdDev(variance)
    return math.sqrt(variance)
end

-- Statistical helper: detect deviation (z-score)
local function detectDeviation(value, mean, variance, threshold)
    if variance == 0 then return false, 0 end
    local stdDev = calculateStdDev(variance)
    local zScore = math.abs((value - mean) / stdDev)
    return zScore > threshold, zScore
end

-- Update baseline model with new sample
local function updateBaseline(model, metric, value)
    if not model[metric] then
        model[metric] = {mean = 0, variance = 0, samples = {}}
    end
    
    local baseline = model[metric]
    table.insert(baseline.samples, value)
    
    -- Maintain sample window
    if #baseline.samples > learningWindow.size then
        table.remove(baseline.samples, 1)
    end
    
    -- Recalculate statistics
    baseline.mean = calculateMean(baseline.samples)
    baseline.variance = calculateVariance(baseline.samples, baseline.mean)
end

-- Scheduler behavior modeling
function IntelligenceBehavior.modelSchedulerBehavior(schedulerData)
    local deviations = {}
    
    -- Model queue size
    updateBaseline(baselines.scheduler, 'queueSize', schedulerData.queueSize)
    local isDeviating, zScore = detectDeviation(
        schedulerData.queueSize,
        baselines.scheduler.queueSize.mean,
        baselines.scheduler.queueSize.variance,
        deviationThresholds.scheduler.queueSize
    )
    if isDeviating and #baselines.scheduler.queueSize.samples > minSamples then
        table.insert(deviations, {
            metric = 'scheduler_queueSize',
            value = schedulerData.queueSize,
            baseline = baselines.scheduler.queueSize.mean,
            zScore = zScore,
            severity = zScore > 5.0 and 'critical' or (zScore > 4.0 and 'high' or 'medium')
        })
    end
    
    -- Model task throughput
    updateBaseline(baselines.scheduler, 'taskThroughput', schedulerData.taskThroughput)
    isDeviating, zScore = detectDeviation(
        schedulerData.taskThroughput,
        baselines.scheduler.taskThroughput.mean,
        baselines.scheduler.taskThroughput.variance,
        deviationThresholds.scheduler.taskThroughput
    )
    if isDeviating and #baselines.scheduler.taskThroughput.samples > minSamples then
        table.insert(deviations, {
            metric = 'scheduler_taskThroughput',
            value = schedulerData.taskThroughput,
            baseline = baselines.scheduler.taskThroughput.mean,
            zScore = zScore,
            severity = zScore > 5.0 and 'critical' or (zScore > 4.0 and 'high' or 'medium')
        })
    end
    
    -- Model idle ratio
    updateBaseline(baselines.scheduler, 'idleRatio', schedulerData.idleRatio)
    isDeviating, zScore = detectDeviation(
        schedulerData.idleRatio,
        baselines.scheduler.idleRatio.mean,
        baselines.scheduler.idleRatio.variance,
        deviationThresholds.scheduler.idleRatio
    )
    if isDeviating and #baselines.scheduler.idleRatio.samples > minSamples then
        table.insert(deviations, {
            metric = 'scheduler_idleRatio',
            value = schedulerData.idleRatio,
            baseline = baselines.scheduler.idleRatio.mean,
            zScore = zScore,
            severity = zScore > 5.0 and 'critical' or (zScore > 4.0 and 'high' or 'medium')
        })
    end
    
    -- Model recursive depth
    updateBaseline(baselines.scheduler, 'recursiveDepth', schedulerData.recursiveDepth)
    isDeviating, zScore = detectDeviation(
        schedulerData.recursiveDepth,
        baselines.scheduler.recursiveDepth.mean,
        baselines.scheduler.recursiveDepth.variance,
        deviationThresholds.scheduler.recursiveDepth
    )
    if isDeviating and #baselines.scheduler.recursiveDepth.samples > minSamples then
        table.insert(deviations, {
            metric = 'scheduler_recursiveDepth',
            value = schedulerData.recursiveDepth,
            baseline = baselines.scheduler.recursiveDepth.mean,
            zScore = zScore,
            severity = zScore > 5.0 and 'critical' or (zScore > 4.0 and 'high' or 'medium')
        })
    end
    
    -- Model burst frequency
    updateBaseline(baselines.scheduler, 'burstFrequency', schedulerData.burstFrequency)
    isDeviating, zScore = detectDeviation(
        schedulerData.burstFrequency,
        baselines.scheduler.burstFrequency.mean,
        baselines.scheduler.burstFrequency.variance,
        deviationThresholds.scheduler.burstFrequency
    )
    if isDeviating and #baselines.scheduler.burstFrequency.samples > minSamples then
        table.insert(deviations, {
            metric = 'scheduler_burstFrequency',
            value = schedulerData.burstFrequency,
            baseline = baselines.scheduler.burstFrequency.mean,
            zScore = zScore,
            severity = zScore > 5.0 and 'critical' or (zScore > 4.0 and 'high' or 'medium')
        })
    end
    
    return deviations
end

-- Transaction behavior modeling
function IntelligenceBehavior.modelTransactionBehavior(transactionData)
    local deviations = {}
    
    -- Model throughput
    updateBaseline(baselines.transaction, 'throughput', transactionData.throughput)
    local isDeviating, zScore = detectDeviation(
        transactionData.throughput,
        baselines.transaction.throughput.mean,
        baselines.transaction.throughput.variance,
        deviationThresholds.transaction.throughput
    )
    if isDeviating and #baselines.transaction.throughput.samples > minSamples then
        table.insert(deviations, {
            metric = 'transaction_throughput',
            value = transactionData.throughput,
            baseline = baselines.transaction.throughput.mean,
            zScore = zScore,
            severity = zScore > 5.0 and 'critical' or (zScore > 4.0 and 'high' or 'medium')
        })
    end
    
    -- Model rollback rate
    updateBaseline(baselines.transaction, 'rollbackRate', transactionData.rollbackRate)
    isDeviating, zScore = detectDeviation(
        transactionData.rollbackRate,
        baselines.transaction.rollbackRate.mean,
        baselines.transaction.rollbackRate.variance,
        deviationThresholds.transaction.rollbackRate
    )
    if isDeviating and #baselines.transaction.rollbackRate.samples > minSamples then
        table.insert(deviations, {
            metric = 'transaction_rollbackRate',
            value = transactionData.rollbackRate,
            baseline = baselines.transaction.rollbackRate.mean,
            zScore = zScore,
            severity = zScore > 5.0 and 'critical' or (zScore > 4.0 and 'high' or 'medium')
        })
    end
    
    -- Model duration
    updateBaseline(baselines.transaction, 'duration', transactionData.duration)
    isDeviating, zScore = detectDeviation(
        transactionData.duration,
        baselines.transaction.duration.mean,
        baselines.transaction.duration.variance,
        deviationThresholds.transaction.duration
    )
    if isDeviating and #baselines.transaction.duration.samples > minSamples then
        table.insert(deviations, {
            metric = 'transaction_duration',
            value = transactionData.duration,
            baseline = baselines.transaction.duration.mean,
            zScore = zScore,
            severity = zScore > 5.0 and 'critical' or (zScore > 4.0 and 'high' or 'medium')
        })
    end
    
    -- Model nesting depth
    updateBaseline(baselines.transaction, 'nestingDepth', transactionData.nestingDepth)
    isDeviating, zScore = detectDeviation(
        transactionData.nestingDepth,
        baselines.transaction.nestingDepth.mean,
        baselines.transaction.nestingDepth.variance,
        deviationThresholds.transaction.nestingDepth
    )
    if isDeviating and #baselines.transaction.nestingDepth.samples > minSamples then
        table.insert(deviations, {
            metric = 'transaction_nestingDepth',
            value = transactionData.nestingDepth,
            baseline = baselines.transaction.nestingDepth.mean,
            zScore = zScore,
            severity = zScore > 5.0 and 'critical' or (zScore > 4.0 and 'high' or 'medium')
        })
    end
    
    -- Model atomicity
    updateBaseline(baselines.transaction, 'atomicity', transactionData.atomicity)
    isDeviating, zScore = detectDeviation(
        transactionData.atomicity,
        baselines.transaction.atomicity.mean,
        baselines.transaction.atomicity.variance,
        deviationThresholds.transaction.atomicity
    )
    if isDeviating and #baselines.transaction.atomicity.samples > minSamples then
        table.insert(deviations, {
            metric = 'transaction_atomicity',
            value = transactionData.atomicity,
            baseline = baselines.transaction.atomicity.mean,
            zScore = zScore,
            severity = zScore > 5.0 and 'critical' or (zScore > 4.0 and 'high' or 'medium')
        })
    end
    
    return deviations
end

-- Replication behavior modeling
function IntelligenceBehavior.modelReplicationBehavior(replicationData)
    local deviations = {}
    
    -- Model diff rate
    updateBaseline(baselines.replication, 'diffRate', replicationData.diffRate)
    local isDeviating, zScore = detectDeviation(
        replicationData.diffRate,
        baselines.replication.diffRate.mean,
        baselines.replication.diffRate.variance,
        deviationThresholds.replication.diffRate
    )
    if isDeviating and #baselines.replication.diffRate.samples > minSamples then
        table.insert(deviations, {
            metric = 'replication_diffRate',
            value = replicationData.diffRate,
            baseline = baselines.replication.diffRate.mean,
            zScore = zScore,
            severity = zScore > 5.0 and 'critical' or (zScore > 4.0 and 'high' or 'medium')
        })
    end
    
    -- Model fanout ratio
    updateBaseline(baselines.replication, 'fanoutRatio', replicationData.fanoutRatio)
    isDeviating, zScore = detectDeviation(
        replicationData.fanoutRatio,
        baselines.replication.fanoutRatio.mean,
        baselines.replication.fanoutRatio.variance,
        deviationThresholds.replication.fanoutRatio
    )
    if isDeviating and #baselines.replication.fanoutRatio.samples > minSamples then
        table.insert(deviations, {
            metric = 'replication_fanoutRatio',
            value = replicationData.fanoutRatio,
            baseline = baselines.replication.fanoutRatio.mean,
            zScore = zScore,
            severity = zScore > 5.0 and 'critical' or (zScore > 4.0 and 'high' or 'medium')
        })
    end
    
    -- Model buffer utilization
    updateBaseline(baselines.replication, 'bufferUtilization', replicationData.bufferUtilization)
    isDeviating, zScore = detectDeviation(
        replicationData.bufferUtilization,
        baselines.replication.bufferUtilization.mean,
        baselines.replication.bufferUtilization.variance,
        deviationThresholds.replication.bufferUtilization
    )
    if isDeviating and #baselines.replication.bufferUtilization.samples > minSamples then
        table.insert(deviations, {
            metric = 'replication_bufferUtilization',
            value = replicationData.bufferUtilization,
            baseline = baselines.replication.bufferUtilization.mean,
            zScore = zScore,
            severity = zScore > 5.0 and 'critical' or (zScore > 4.0 and 'high' or 'medium')
        })
    end
    
    -- Model flush latency
    updateBaseline(baselines.replication, 'flushLatency', replicationData.flushLatency)
    isDeviating, zScore = detectDeviation(
        replicationData.flushLatency,
        baselines.replication.flushLatency.mean,
        baselines.replication.flushLatency.variance,
        deviationThresholds.replication.flushLatency
    )
    if isDeviating and #baselines.replication.flushLatency.samples > minSamples then
        table.insert(deviations, {
            metric = 'replication_flushLatency',
            value = replicationData.flushLatency,
            baseline = baselines.replication.flushLatency.mean,
            zScore = zScore,
            severity = zScore > 5.0 and 'critical' or (zScore > 4.0 and 'high' or 'medium')
        })
    end
    
    -- Model ownership stability
    updateBaseline(baselines.replication, 'ownershipStability', replicationData.ownershipStability)
    isDeviating, zScore = detectDeviation(
        replicationData.ownershipStability,
        baselines.replication.ownershipStability.mean,
        baselines.replication.ownershipStability.variance,
        deviationThresholds.replication.ownershipStability
    )
    if isDeviating and #baselines.replication.ownershipStability.samples > minSamples then
        table.insert(deviations, {
            metric = 'replication_ownershipStability',
            value = replicationData.ownershipStability,
            baseline = baselines.replication.ownershipStability.mean,
            zScore = zScore,
            severity = zScore > 5.0 and 'critical' or (zScore > 4.0 and 'high' or 'medium')
        })
    end
    
    return deviations
end

-- Subscription behavior modeling
function IntelligenceBehavior.modelSubscriptionBehavior(subscriptionData)
    local deviations = {}
    
    -- Model density
    updateBaseline(baselines.subscription, 'density', subscriptionData.density)
    local isDeviating, zScore = detectDeviation(
        subscriptionData.density,
        baselines.subscription.density.mean,
        baselines.subscription.density.variance,
        deviationThresholds.subscription.density
    )
    if isDeviating and #baselines.subscription.density.samples > minSamples then
        table.insert(deviations, {
            metric = 'subscription_density',
            value = subscriptionData.density,
            baseline = baselines.subscription.density.mean,
            zScore = zScore,
            severity = zScore > 5.0 and 'critical' or (zScore > 4.0 and 'high' or 'medium')
        })
    end
    
    -- Model activation rate
    updateBaseline(baselines.subscription, 'activationRate', subscriptionData.activationRate)
    isDeviating, zScore = detectDeviation(
        subscriptionData.activationRate,
        baselines.subscription.activationRate.mean,
        baselines.subscription.activationRate.variance,
        deviationThresholds.subscription.activationRate
    )
    if isDeviating and #baselines.subscription.activationRate.samples > minSamples then
        table.insert(deviations, {
            metric = 'subscription_activationRate',
            value = subscriptionData.activationRate,
            baseline = baselines.subscription.activationRate.mean,
            zScore = zScore,
            severity = zScore > 5.0 and 'critical' or (zScore > 4.0 and 'high' or 'medium')
        })
    end
    
    -- Model path complexity
    updateBaseline(baselines.subscription, 'pathComplexity', subscriptionData.pathComplexity)
    isDeviating, zScore = detectDeviation(
        subscriptionData.pathComplexity,
        baselines.subscription.pathComplexity.mean,
        baselines.subscription.pathComplexity.variance,
        deviationThresholds.subscription.pathComplexity
    )
    if isDeviating and #baselines.subscription.pathComplexity.samples > minSamples then
        table.insert(deviations, {
            metric = 'subscription_pathComplexity',
            value = subscriptionData.pathComplexity,
            baseline = baselines.subscription.pathComplexity.mean,
            zScore = zScore,
            severity = zScore > 5.0 and 'critical' or (zScore > 4.0 and 'high' or 'medium')
        })
    end
    
    -- Model cascade depth
    updateBaseline(baselines.subscription, 'cascadeDepth', subscriptionData.cascadeDepth)
    isDeviating, zScore = detectDeviation(
        subscriptionData.cascadeDepth,
        baselines.subscription.cascadeDepth.mean,
        baselines.subscription.cascadeDepth.variance,
        deviationThresholds.subscription.cascadeDepth
    )
    if isDeviating and #baselines.subscription.cascadeDepth.samples > minSamples then
        table.insert(deviations, {
            metric = 'subscription_cascadeDepth',
            value = subscriptionData.cascadeDepth,
            baseline = baselines.subscription.cascadeDepth.mean,
            zScore = zScore,
            severity = zScore > 5.0 and 'critical' or (zScore > 4.0 and 'high' or 'medium')
        })
    end
    
    -- Model reactivity
    updateBaseline(baselines.subscription, 'reactivity', subscriptionData.reactivity)
    isDeviating, zScore = detectDeviation(
        subscriptionData.reactivity,
        baselines.subscription.reactivity.mean,
        baselines.subscription.reactivity.variance,
        deviationThresholds.subscription.reactivity
    )
    if isDeviating and #baselines.subscription.reactivity.samples > minSamples then
        table.insert(deviations, {
            metric = 'subscription_reactivity',
            value = subscriptionData.reactivity,
            baseline = baselines.subscription.reactivity.mean,
            zScore = zScore,
            severity = zScore > 5.0 and 'critical' or (zScore > 4.0 and 'high' or 'medium')
        })
    end
    
    return deviations
end

-- Orchestration behavior modeling
function IntelligenceBehavior.modelOrchestrationBehavior(orchestrationData)
    local deviations = {}
    
    -- Model dispatch rhythm
    updateBaseline(baselines.orchestration, 'dispatchRhythm', orchestrationData.dispatchRhythm)
    local isDeviating, zScore = detectDeviation(
        orchestrationData.dispatchRhythm,
        baselines.orchestration.dispatchRhythm.mean,
        baselines.orchestration.dispatchRhythm.variance,
        deviationThresholds.orchestration.dispatchRhythm
    )
    if isDeviating and #baselines.orchestration.dispatchRhythm.samples > minSamples then
        table.insert(deviations, {
            metric = 'orchestration_dispatchRhythm',
            value = orchestrationData.dispatchRhythm,
            baseline = baselines.orchestration.dispatchRhythm.mean,
            zScore = zScore,
            severity = zScore > 5.0 and 'critical' or (zScore > 4.0 and 'high' or 'medium')
        })
    end
    
    -- Model state mutation rate
    updateBaseline(baselines.orchestration, 'stateMutationRate', orchestrationData.stateMutationRate)
    isDeviating, zScore = detectDeviation(
        orchestrationData.stateMutationRate,
        baselines.orchestration.stateMutationRate.mean,
        baselines.orchestration.stateMutationRate.variance,
        deviationThresholds.orchestration.stateMutationRate
    )
    if isDeviating and #baselines.orchestration.stateMutationRate.samples > minSamples then
        table.insert(deviations, {
            metric = 'orchestration_stateMutationRate',
            value = orchestrationData.stateMutationRate,
            baseline = baselines.orchestration.stateMutationRate.mean,
            zScore = zScore,
            severity = zScore > 5.0 and 'critical' or (zScore > 4.0 and 'high' or 'medium')
        })
    end
    
    -- Model event flow
    updateBaseline(baselines.orchestration, 'eventFlow', orchestrationData.eventFlow)
    isDeviating, zScore = detectDeviation(
        orchestrationData.eventFlow,
        baselines.orchestration.eventFlow.mean,
        baselines.orchestration.eventFlow.variance,
        deviationThresholds.orchestration.eventFlow
    )
    if isDeviating and #baselines.orchestration.eventFlow.samples > minSamples then
        table.insert(deviations, {
            metric = 'orchestration_eventFlow',
            value = orchestrationData.eventFlow,
            baseline = baselines.orchestration.eventFlow.mean,
            zScore = zScore,
            severity = zScore > 5.0 and 'critical' or (zScore > 4.0 and 'high' or 'medium')
        })
    end
    
    -- Model capability usage
    updateBaseline(baselines.orchestration, 'capabilityUsage', orchestrationData.capabilityUsage)
    isDeviating, zScore = detectDeviation(
        orchestrationData.capabilityUsage,
        baselines.orchestration.capabilityUsage.mean,
        baselines.orchestration.capabilityUsage.variance,
        deviationThresholds.orchestration.capabilityUsage
    )
    if isDeviating and #baselines.orchestration.capabilityUsage.samples > minSamples then
        table.insert(deviations, {
            metric = 'orchestration_capabilityUsage',
            value = orchestrationData.capabilityUsage,
            baseline = baselines.orchestration.capabilityUsage.mean,
            zScore = zScore,
            severity = zScore > 5.0 and 'critical' or (zScore > 4.0 and 'high' or 'medium')
        })
    end
    
    -- Model topology stability
    updateBaseline(baselines.orchestration, 'topologyStability', orchestrationData.topologyStability)
    isDeviating, zScore = detectDeviation(
        orchestrationData.topologyStability,
        baselines.orchestration.topologyStability.mean,
        baselines.orchestration.topologyStability.variance,
        deviationThresholds.orchestration.topologyStability
    )
    if isDeviating and #baselines.orchestration.topologyStability.samples > minSamples then
        table.insert(deviations, {
            metric = 'orchestration_topologyStability',
            value = orchestrationData.topologyStability,
            baseline = baselines.orchestration.topologyStability.mean,
            zScore = zScore,
            severity = zScore > 5.0 and 'critical' or (zScore > 4.0 and 'high' or 'medium')
        })
    end
    
    return deviations
end

-- Comprehensive behavior modeling (orchestration physiology learning)
function IntelligenceBehavior.modelAllBehaviors()
    local currentTick = Runtime.getTick()
    
    -- Collect runtime data from analytics systems
    local schedulerData = Runtime.getSchedulerBehaviorData() or {}
    local transactionData = Runtime.getTransactionBehaviorData() or {}
    local replicationData = Runtime.getReplicationBehaviorData() or {}
    local subscriptionData = Runtime.getSubscriptionBehaviorData() or {}
    local orchestrationData = Runtime.getOrchestrationBehaviorData() or {}
    
    -- Model behavior across all subsystems
    local schedulerDeviations = IntelligenceBehavior.modelSchedulerBehavior(schedulerData)
    local transactionDeviations = IntelligenceBehavior.modelTransactionBehavior(transactionData)
    local replicationDeviations = IntelligenceBehavior.modelReplicationBehavior(replicationData)
    local subscriptionDeviations = IntelligenceBehavior.modelSubscriptionBehavior(subscriptionData)
    local orchestrationDeviations = IntelligenceBehavior.modelOrchestrationBehavior(orchestrationData)
    
    -- Store in learning window
    table.insert(learningWindow.data, {
        tick = currentTick,
        scheduler = schedulerDeviations,
        transaction = transactionDeviations,
        replication = replicationDeviations,
        subscription = subscriptionDeviations,
        orchestration = orchestrationDeviations,
        timestamp = os.time()
    })
    
    -- Maintain window size
    if #learningWindow.data > learningWindow.size then
        table.remove(learningWindow.data, 1)
    end
    
    -- Return comprehensive deviation report
    return {
        tick = currentTick,
        timestamp = os.time(),
        totalDeviations = #schedulerDeviations + #transactionDeviations + #replicationDeviations + #subscriptionDeviations + #orchestrationDeviations,
        scheduler = schedulerDeviations,
        transaction = transactionDeviations,
        replication = replicationDeviations,
        subscription = subscriptionDeviations,
        orchestration = orchestrationDeviations
    }
end

-- Get baseline models
function IntelligenceBehavior.getBaselines(category)
    if category then
        return baselines[category] or {}
    end
    return baselines
end

-- Get learning window data
function IntelligenceBehavior.getLearningWindow()
    return learningWindow.data
end

-- Clear baseline models (observer-only - does NOT affect runtime state)
function IntelligenceBehavior.clearBaselines()
    baselines = {
        scheduler = {
            queueSize = {mean = 0, variance = 0, samples = {}},
            taskThroughput = {mean = 0, variance = 0, samples = {}},
            idleRatio = {mean = 0, variance = 0, samples = {}},
            recursiveDepth = {mean = 0, variance = 0, samples = {}},
            burstFrequency = {mean = 0, variance = 0, samples = {}}
        },
        transaction = {
            throughput = {mean = 0, variance = 0, samples = {}},
            rollbackRate = {mean = 0, variance = 0, samples = {}},
            duration = {mean = 0, variance = 0, samples = {}},
            nestingDepth = {mean = 0, variance = 0, samples = {}},
            atomicity = {mean = 0, variance = 0, samples = {}}
        },
        replication = {
            diffRate = {mean = 0, variance = 0, samples = {}},
            fanoutRatio = {mean = 0, variance = 0, samples = {}},
            bufferUtilization = {mean = 0, variance = 0, samples = {}},
            flushLatency = {mean = 0, variance = 0, samples = {}},
            ownershipStability = {mean = 0, variance = 0, samples = {}}
        },
        subscription = {
            density = {mean = 0, variance = 0, samples = {}},
            activationRate = {mean = 0, variance = 0, samples = {}},
            pathComplexity = {mean = 0, variance = 0, samples = {}},
            cascadeDepth = {mean = 0, variance = 0, samples = {}},
            reactivity = {mean = 0, variance = 0, samples = {}}
        },
        orchestration = {
            dispatchRhythm = {mean = 0, variance = 0, samples = {}},
            stateMutationRate = {mean = 0, variance = 0, samples = {}},
            eventFlow = {mean = 0, variance = 0, samples = {}},
            capabilityUsage = {mean = 0, variance = 0, samples = {}},
            topologyStability = {mean = 0, variance = 0, samples = {}}
        }
    }
    learningWindow.data = {}
end

-- Configure deviation thresholds
function IntelligenceBehavior.configureThresholds(category, newThresholds)
    if deviationThresholds[category] then
        for key, value in pairs(newThresholds) do
            deviationThresholds[category][key] = value
        end
    end
end

-- Get current thresholds
function IntelligenceBehavior.getThresholds()
    return deviationThresholds
end

-- Check if baseline is established
function IntelligenceBehavior.isBaselineEstablished(category, metric)
    if not baselines[category] or not baselines[category][metric] then
        return false
    end
    return #baselines[category][metric].samples >= minSamples
end

-- Export module
return IntelligenceBehavior
