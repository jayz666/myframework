-- Runtime Intelligence: Health Scoring
-- Measures orchestration coherence through observer-only analysis
-- CRITICAL: This module NEVER mutates state, NEVER dispatches actions, NEVER enforces anything
-- This is observer-only cognition infrastructure - intelligence observes, never governs
--
-- Philosophy: Measure orchestration physiological integrity, NOT hardware utilization
-- Health scoring observes, models, classifies, predicts, warns - NEVER controls

local IntelligenceHealth = {}

-- Health score registry
local healthScores = {
    scheduler = {current = 0, history = {}},
    replication = {current = 0, history = {}},
    transaction = {current = 0, history = {}},
    subscription = {current = 0, history = {}},
    orchestration = {current = 0, history = {}},
    replay = {current = 0, history = {}},
    governance = {current = 0, history = {}},
    cognition = {current = 0, history = {}}
}

-- Health scoring windows
local scoringWindow = {
    size = 100, -- ticks
    data = {}
}

-- Health thresholds (configurable)
local healthThresholds = {
    critical = 0.3,
    warning = 0.6,
    healthy = 0.8,
    optimal = 0.95
}

-- Scheduler health scoring
function IntelligenceHealth.scoreSchedulerHealth(schedulerData)
    local score = 1.0
    local factors = {}
    
    -- Queue equilibrium factor
    local queueEquilibrium = 1.0 - math.min(schedulerData.queueSize / 1000, 1.0)
    factors.queueEquilibrium = queueEquilibrium
    score = score * queueEquilibrium
    
    -- Starvation recovery factor
    local starvationRecovery = 1.0 - math.min(schedulerData.idleTicks / 50, 1.0)
    factors.starvationRecovery = starvationRecovery
    score = score * starvationRecovery
    
    -- Burst absorption factor
    local burstAbsorption = 1.0 - math.min(schedulerData.burstTaskCount / 500, 1.0)
    factors.burstAbsorption = burstAbsorption
    score = score * burstAbsorption
    
    -- Recursion stability factor
    local recursionStability = 1.0 - math.min(schedulerData.maxRecursiveDepth / 50, 1.0)
    factors.recursionStability = recursionStability
    score = score * recursionStability
    
    -- Orchestration cadence factor
    local cadenceStability = 1.0 - math.min(schedulerData.throughputVariance / 100, 1.0)
    factors.cadenceStability = cadenceStability
    score = score * cadenceStability
    
    return {
        score = score,
        factors = factors,
        classification = IntelligenceHealth.classifyHealth(score)
    }
end

-- Replication health scoring
function IntelligenceHealth.scoreReplicationHealth(replicationData)
    local score = 1.0
    local factors = {}
    
    -- Topology stability factor
    local topologyStability = 1.0 - math.min(replicationData.topologyInstability / 10, 1.0)
    factors.topologyStability = topologyStability
    score = score * topologyStability
    
    -- Replication symmetry factor
    local replicationSymmetry = 1.0 - math.min(replicationData.asymmetry / 5, 1.0)
    factors.replicationSymmetry = replicationSymmetry
    score = score * replicationSymmetry
    
    -- Buffer coherence factor
    local bufferCoherence = 1.0 - math.min(replicationData.bufferGrowth / 10, 1.0)
    factors.bufferCoherence = bufferCoherence
    score = score * bufferCoherence
    
    -- Ownership migration equilibrium factor
    local migrationEquilibrium = 1.0 - math.min(replicationData.ownershipMigrations / 50, 1.0)
    factors.migrationEquilibrium = migrationEquilibrium
    score = score * migrationEquilibrium
    
    -- Fanout pressure factor
    local fanoutPressure = 1.0 - math.min(replicationData.maxFanout / 100, 1.0)
    factors.fanoutPressure = fanoutPressure
    score = score * fanoutPressure
    
    return {
        score = score,
        factors = factors,
        classification = IntelligenceHealth.classifyHealth(score)
    }
end

-- Transaction health scoring
function IntelligenceHealth.scoreTransactionHealth(transactionData)
    local score = 1.0
    local factors = {}
    
    -- Atomicity integrity factor
    local atomicityIntegrity = 1.0 - math.min(transactionData.atomicityViolations / 10, 1.0)
    factors.atomicityIntegrity = atomicityIntegrity
    score = score * atomicityIntegrity
    
    -- Rollback consistency factor
    local rollbackConsistency = 1.0 - math.min(transactionData.rollbackRate / 0.5, 1.0)
    factors.rollbackConsistency = rollbackConsistency
    score = score * rollbackConsistency
    
    -- Replay reproducibility factor
    local replayReproducibility = 1.0 - math.min(transactionData.replayDivergence / 5, 1.0)
    factors.replayReproducibility = replayReproducibility
    score = score * replayReproducibility
    
    -- Orchestration coherence factor
    local orchestrationCoherence = 1.0 - math.min(transactionData.coherenceViolations / 10, 1.0)
    factors.orchestrationCoherence = orchestrationCoherence
    score = score * orchestrationCoherence
    
    -- Timing equilibrium factor
    local timingEquilibrium = 1.0 - math.min(transactionData.timingVariance / 1000, 1.0)
    factors.timingEquilibrium = timingEquilibrium
    score = score * timingEquilibrium
    
    return {
        score = score,
        factors = factors,
        classification = IntelligenceHealth.classifyHealth(score)
    }
end

-- Subscription health scoring
function IntelligenceHealth.scoreSubscriptionHealth(subscriptionData)
    local score = 1.0
    local factors = {}
    
    -- Cascade stability factor
    local cascadeStability = 1.0 - math.min(subscriptionData.cascadeDepth / 20, 1.0)
    factors.cascadeStability = cascadeStability
    score = score * cascadeStability
    
    -- Amplification pressure factor
    local amplificationPressure = 1.0 - math.min(subscriptionData.amplificationRate / 10, 1.0)
    factors.amplificationPressure = amplificationPressure
    score = score * amplificationPressure
    
    -- Observer density factor
    local observerDensity = 1.0 - math.min(subscriptionData.density / 1000, 1.0)
    factors.observerDensity = observerDensity
    score = score * observerDensity
    
    -- Topology recursion factor
    local topologyRecursion = 1.0 - math.min(subscriptionData.recursiveDepth / 10, 1.0)
    factors.topologyRecursion = topologyRecursion
    score = score * topologyRecursion
    
    -- Reactive coherence factor
    local reactiveCoherence = 1.0 - math.min(subscriptionData.reactivityVariance / 100, 1.0)
    factors.reactiveCoherence = reactiveCoherence
    score = score * reactiveCoherence
    
    return {
        score = score,
        factors = factors,
        classification = IntelligenceHealth.classifyHealth(score)
    }
end

-- Orchestration health scoring
function IntelligenceHealth.scoreOrchestrationHealth(orchestrationData)
    local score = 1.0
    local factors = {}
    
    -- Dispatch rhythm stability factor
    local rhythmStability = 1.0 - math.min(orchestrationData.rhythmVariance / 50, 1.0)
    factors.rhythmStability = rhythmStability
    score = score * rhythmStability
    
    -- State mutation equilibrium factor
    local mutationEquilibrium = 1.0 - math.min(orchestrationData.mutationRate / 100, 1.0)
    factors.mutationEquilibrium = mutationEquilibrium
    score = score * mutationEquilibrium
    
    -- Event flow coherence factor
    local eventFlowCoherence = 1.0 - math.min(orchestrationData.eventFlowVariance / 100, 1.0)
    factors.eventFlowCoherence = eventFlowCoherence
    score = score * eventFlowCoherence
    
    -- Capability usage stability factor
    local capabilityStability = 1.0 - math.min(orchestrationData.capabilityVariance / 10, 1.0)
    factors.capabilityStability = capabilityStability
    score = score * capabilityStability
    
    -- Topology stability factor
    local topologyStability = 1.0 - math.min(orchestrationData.topologyInstability / 5, 1.0)
    factors.topologyStability = topologyStability
    score = score * topologyStability
    
    return {
        score = score,
        factors = factors,
        classification = IntelligenceHealth.classifyHealth(score)
    }
end

-- Replay health scoring
function IntelligenceHealth.scoreReplayHealth(replayData)
    local score = 1.0
    local factors = {}
    
    -- Deterministic reconstruction accuracy factor
    local reconstructionAccuracy = 1.0 - math.min(replayData.reconstructionErrors / 10, 1.0)
    factors.reconstructionAccuracy = reconstructionAccuracy
    score = score * reconstructionAccuracy
    
    -- Timeline consistency factor
    local timelineConsistency = 1.0 - math.min(replayData.timelineDivergence / 5, 1.0)
    factors.timelineConsistency = timelineConsistency
    score = score * timelineConsistency
    
    -- Causality continuity factor
    local causalityContinuity = 1.0 - math.min(replayData.causalityBreaks / 5, 1.0)
    factors.causalityContinuity = causalityContinuity
    score = score * causalityContinuity
    
    -- Divergence absence factor
    local divergenceAbsence = 1.0 - math.min(replayData.divergenceCount / 10, 1.0)
    factors.divergenceAbsence = divergenceAbsence
    score = score * divergenceAbsence
    
    return {
        score = score,
        factors = factors,
        classification = IntelligenceHealth.classifyHealth(score)
    }
end

-- Governance health scoring
function IntelligenceHealth.scoreGovernanceHealth(governanceData)
    local score = 1.0
    local factors = {}
    
    -- Authority consistency factor
    local authorityConsistency = 1.0 - math.min(governanceData.authorityViolations / 10, 1.0)
    factors.authorityConsistency = authorityConsistency
    score = score * authorityConsistency
    
    -- Capability enforcement factor
    local capabilityEnforcement = 1.0 - math.min(governanceData.enforcementFailures / 10, 1.0)
    factors.capabilityEnforcement = capabilityEnforcement
    score = score * capabilityEnforcement
    
    -- Bypass absence factor
    local bypassAbsence = 1.0 - math.min(governanceData.bypassAttempts / 5, 1.0)
    factors.bypassAbsence = bypassAbsence
    score = score * bypassAbsence
    
    return {
        score = score,
        factors = factors,
        classification = IntelligenceHealth.classifyHealth(score)
    }
end

-- Cognition health scoring
function IntelligenceHealth.scoreCognitionHealth(cognitionData)
    local score = 1.0
    local factors = {}
    
    -- Baseline establishment factor
    local baselineEstablishment = cognitionData.baselinesEstablished / cognitionData.totalBaselines
    factors.baselineEstablishment = baselineEstablishment
    score = score * baselineEstablishment
    
    -- Anomaly detection accuracy factor
    local detectionAccuracy = 1.0 - math.min(cognitionData.falsePositives / 10, 1.0)
    factors.detectionAccuracy = detectionAccuracy
    score = score * detectionAccuracy
    
    -- Behavior modeling stability factor
    local modelingStability = 1.0 - math.min(cognitionData.modelingVariance / 0.5, 1.0)
    factors.modelingStability = modelingStability
    score = score * modelingStability
    
    return {
        score = score,
        factors = factors,
        classification = IntelligenceHealth.classifyHealth(score)
    }
end

-- Classify health score
function IntelligenceHealth.classifyHealth(score)
    if score >= healthThresholds.optimal then
        return 'OPTIMAL'
    elseif score >= healthThresholds.healthy then
        return 'HEALTHY'
    elseif score >= healthThresholds.warning then
        return 'WARNING'
    elseif score >= healthThresholds.critical then
        return 'CRITICAL'
    else
        return 'FAILURE'
    end
end

-- Comprehensive health scoring (orchestration physiological integrity measurement)
function IntelligenceHealth.scoreAllHealth()
    local currentTick = Runtime.getTick()
    
    -- Collect runtime data from analytics and intelligence systems
    local schedulerData = Runtime.getSchedulerHealthData() or {}
    local replicationData = Runtime.getReplicationHealthData() or {}
    local transactionData = Runtime.getTransactionHealthData() or {}
    local subscriptionData = Runtime.getSubscriptionHealthData() or {}
    local orchestrationData = Runtime.getOrchestrationHealthData() or {}
    local replayData = Runtime.getReplayHealthData() or {}
    local governanceData = Runtime.getGovernanceHealthData() or {}
    local cognitionData = Runtime.getCognitionHealthData() or {}
    
    -- Score health across all subsystems
    local schedulerHealth = IntelligenceHealth.scoreSchedulerHealth(schedulerData)
    local replicationHealth = IntelligenceHealth.scoreReplicationHealth(replicationData)
    local transactionHealth = IntelligenceHealth.scoreTransactionHealth(transactionData)
    local subscriptionHealth = IntelligenceHealth.scoreSubscriptionHealth(subscriptionData)
    local orchestrationHealth = IntelligenceHealth.scoreOrchestrationHealth(orchestrationData)
    local replayHealth = IntelligenceHealth.scoreReplayHealth(replayData)
    local governanceHealth = IntelligenceHealth.scoreGovernanceHealth(governanceData)
    local cognitionHealth = IntelligenceHealth.scoreCognitionHealth(cognitionData)
    
    -- Update health scores
    healthScores.scheduler.current = schedulerHealth.score
    healthScores.replication.current = replicationHealth.score
    healthScores.transaction.current = transactionHealth.score
    healthScores.subscription.current = subscriptionHealth.score
    healthScores.orchestration.current = orchestrationHealth.score
    healthScores.replay.current = replayHealth.score
    healthScores.governance.current = governanceHealth.score
    healthScores.cognition.current = cognitionHealth.score
    
    -- Store in history
    for category, healthData in pairs(healthScores) do
        table.insert(healthData.history, {
            tick = currentTick,
            score = healthData.current,
            timestamp = os.time()
        })
        
        -- Maintain history window
        if #healthData.history > scoringWindow.size then
            table.remove(healthData.history, 1)
        end
    end
    
    -- Calculate overall runtime health (weighted average)
    local overallHealth = (
        schedulerHealth.score * 0.15 +
        replicationHealth.score * 0.15 +
        transactionHealth.score * 0.15 +
        subscriptionHealth.score * 0.10 +
        orchestrationHealth.score * 0.15 +
        replayHealth.score * 0.15 +
        governanceHealth.score * 0.10 +
        cognitionHealth.score * 0.05
    )
    
    -- Store in scoring window
    table.insert(scoringWindow.data, {
        tick = currentTick,
        overall = overallHealth,
        scheduler = schedulerHealth,
        replication = replicationHealth,
        transaction = transactionHealth,
        subscription = subscriptionHealth,
        orchestration = orchestrationHealth,
        replay = replayHealth,
        governance = governanceHealth,
        cognition = cognitionHealth,
        timestamp = os.time()
    })
    
    -- Maintain window size
    if #scoringWindow.data > scoringWindow.size then
        table.remove(scoringWindow.data, 1)
    end
    
    -- Return comprehensive health report
    return {
        tick = currentTick,
        timestamp = os.time(),
        overall = {
            score = overallHealth,
            classification = IntelligenceHealth.classifyHealth(overallHealth)
        },
        scheduler = schedulerHealth,
        replication = replicationHealth,
        transaction = transactionHealth,
        subscription = subscriptionHealth,
        orchestration = orchestrationHealth,
        replay = replayHealth,
        governance = governanceHealth,
        cognition = cognitionHealth
    }
end

-- Get health scores
function IntelligenceHealth.getHealthScores(category)
    if category then
        return healthScores[category] or {}
    end
    return healthScores
end

-- Get scoring window data
function IntelligenceHealth.getScoringWindow()
    return scoringWindow.data
end

-- Get current overall health
function IntelligenceHealth.getOverallHealth()
    if #scoringWindow.data == 0 then
        return {score = 0, classification = 'UNKNOWN'}
    end
    local latest = scoringWindow.data[#scoringWindow.data]
    return latest.overall
end

-- Clear health history (observer-only - does NOT affect runtime state)
function IntelligenceHealth.clearHealthHistory()
    for category, healthData in pairs(healthScores) do
        healthData.history = {}
    end
    scoringWindow.data = {}
end

-- Configure health thresholds
function IntelligenceHealth.configureThresholds(newThresholds)
    for key, value in pairs(newThresholds) do
        if healthThresholds[key] ~= nil then
            healthThresholds[key] = value
        end
    end
end

-- Get current thresholds
function IntelligenceHealth.getThresholds()
    return healthThresholds
end

-- Export module
return IntelligenceHealth
