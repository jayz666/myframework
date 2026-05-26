-- Runtime Intelligence: Predictive Anti-Cheat
-- Detects orchestration impossibility through observer-only analysis
-- CRITICAL: This module NEVER mutates state, NEVER dispatches actions, NEVER enforces anything
-- This is observer-only cognition infrastructure - intelligence observes, never governs
--
-- Philosophy: Cheats are modeled as impossible orchestration states
-- NOT signature-based detection, but architectural impossibility detection

local IntelligenceAntiCheat = {}

-- Anti-cheat detection registry
local detections = {
    orchestration = {},
    authority = {},
    replication = {},
    timeline = {},
    transaction = {}
}

-- Detection thresholds (configurable)
local thresholds = {
    -- Orchestration impossibility thresholds
    orchestration = {
        impossibleStateTransitionThreshold = 1, -- any impossible transition is detection
        invalidActionSequenceThreshold = 1, -- any invalid sequence is detection
        impossibleTopologyThreshold = 1, -- any impossible topology is detection
        causalityViolationThreshold = 1, -- any causality violation is detection
        stateDivergenceThreshold = 1 -- any state divergence is detection
    },
    -- Authority flow thresholds
    authority = {
        invalidLineageThreshold = 1, -- any invalid lineage is detection
        privilegeEscalationThreshold = 1, -- any escalation is detection
        ownershipViolationThreshold = 1, -- any ownership violation is detection
        capabilityForgeryThreshold = 1, -- any forgery is detection
        bypassDetectionThreshold = 1 -- any bypass is detection
    },
    -- Replication inconsistency thresholds
    replication = {
        impossibleReplicationThreshold = 1, -- any impossible replication is detection
        stateDesyncThreshold = 1, -- any desync is detection
        invalidFanoutThreshold = 1, -- any invalid fanout is detection
        bufferManipulationThreshold = 1, -- any manipulation is detection
        timingAnomalyThreshold = 100 -- ms variance threshold
    },
    -- Timeline divergence thresholds
    timeline = {
        replayDivergenceThreshold = 1, -- any replay divergence is detection
        tickDesyncThreshold = 1, -- any tick desync is detection
        causalityBreakThreshold = 1, -- any causality break is detection
        historicalInconsistencyThreshold = 1, -- any inconsistency is detection
        timelineManipulationThreshold = 1 -- any manipulation is detection
    },
    -- Transaction impossibility thresholds
    transaction = {
        impossibleRollbackThreshold = 1, -- any impossible rollback is detection
        stateMutationThreshold = 1, -- any unauthorized mutation is detection
        timingImpossibilityThreshold = 1000, -- ms variance threshold
        nestedViolationThreshold = 1, -- any nested violation is detection
        atomicityViolationThreshold = 1 -- any atomicity violation is detection
    }
}

-- Rolling window for anti-cheat detection
local detectionWindow = {
    size = 200, -- ticks
    data = {}
}

-- Orchestration impossibility detection
function IntelligenceAntiCheat.detectOrchestrationImpossibility(orchestrationData)
    local detected = {}

    -- Detect impossible state transitions
    if orchestrationData.impossibleStateTransitions > thresholds.orchestration.impossibleStateTransitionThreshold then
        table.insert(detected, {
            type = 'orchestration_impossible_state_transition',
            severity = 'critical',
            data = {
                transitions = orchestrationData.impossibleStateTransitions,
                fromState = orchestrationData.fromState,
                toState = orchestrationData.toState
            },
            timestamp = os.time(),
            tick = Runtime.getTick()
        })
    end

    -- Detect invalid action sequences
    if orchestrationData.invalidActionSequences > thresholds.orchestration.invalidActionSequenceThreshold then
        table.insert(detected, {
            type = 'orchestration_invalid_action_sequence',
            severity = 'critical',
            data = {
                sequences = orchestrationData.invalidActionSequences,
                sequence = orchestrationData.sequence
            },
            timestamp = os.time(),
            tick = Runtime.getTick()
        })
    end

    -- Detect impossible topology
    if orchestrationData.impossibleTopology > thresholds.orchestration.impossibleTopologyThreshold then
        table.insert(detected, {
            type = 'orchestration_impossible_topology',
            severity = 'critical',
            data = {
                topology = orchestrationData.topology,
                violation = orchestrationData.topologyViolation
            },
            timestamp = os.time(),
            tick = Runtime.getTick()
        })
    end

    -- Detect causality violations
    if orchestrationData.causalityViolations > thresholds.orchestration.causalityViolationThreshold then
        table.insert(detected, {
            type = 'orchestration_causality_violation',
            severity = 'critical',
            data = {
                violations = orchestrationData.causalityViolations,
                cause = orchestrationData.cause,
                effect = orchestrationData.effect
            },
            timestamp = os.time(),
            tick = Runtime.getTick()
        })
    end

    -- Detect state divergence
    if orchestrationData.stateDivergence > thresholds.orchestration.stateDivergenceThreshold then
        table.insert(detected, {
            type = 'orchestration_state_divergence',
            severity = 'high',
            data = {
                divergence = orchestrationData.stateDivergence,
                expectedState = orchestrationData.expectedState,
                actualState = orchestrationData.actualState
            },
            timestamp = os.time(),
            tick = Runtime.getTick()
        })
    end

    -- Store detected violations
    for _, detection in ipairs(detected) do
        table.insert(detections.orchestration, detection)
        print('[intelligence:anticheat] ORCHESTRATION IMPOSSIBILITY DETECTED:', detection.type, detection.severity)
    end

    return detected
end

-- Invalid authority flow detection
function IntelligenceAntiCheat.detectInvalidAuthorityFlow(authorityData)
    local detected = {}

    -- Detect invalid lineage
    if authorityData.invalidLineage > thresholds.authority.invalidLineageThreshold then
        table.insert(detected, {
            type = 'authority_invalid_lineage',
            severity = 'critical',
            data = {
                lineage = authorityData.lineage,
                expectedOwner = authorityData.expectedOwner,
                actualOwner = authorityData.actualOwner
            },
            timestamp = os.time(),
            tick = Runtime.getTick()
        })
    end

    -- Detect privilege escalation
    if authorityData.privilegeEscalation > thresholds.authority.privilegeEscalationThreshold then
        table.insert(detected, {
            type = 'authority_privilege_escalation',
            severity = 'critical',
            data = {
                escalation = authorityData.privilegeEscalation,
                fromCapability = authorityData.fromCapability,
                toCapability = authorityData.toCapability
            },
            timestamp = os.time(),
            tick = Runtime.getTick()
        })
    end

    -- Detect ownership violations
    if authorityData.ownershipViolations > thresholds.authority.ownershipViolationThreshold then
        table.insert(detected, {
            type = 'authority_ownership_violation',
            severity = 'critical',
            data = {
                violations = authorityData.ownershipViolations,
                resource = authorityData.resource,
                claimedOwner = authorityData.claimedOwner,
                actualOwner = authorityData.actualOwner
            },
            timestamp = os.time(),
            tick = Runtime.getTick()
        })
    end

    -- Detect capability forgery
    if authorityData.capabilityForgery > thresholds.authority.capabilityForgeryThreshold then
        table.insert(detected, {
            type = 'authority_capability_forgery',
            severity = 'critical',
            data = {
                forgery = authorityData.capabilityForgery,
                claimedCapability = authorityData.claimedCapability,
                source = authorityData.source
            },
            timestamp = os.time(),
            tick = Runtime.getTick()
        })
    end

    -- Detect bypass attempts
    if authorityData.bypassAttempts > thresholds.authority.bypassDetectionThreshold then
        table.insert(detected, {
            type = 'authority_bypass_attempt',
            severity = 'critical',
            data = {
                attempts = authorityData.bypassAttempts,
                bypassedCapability = authorityData.bypassedCapability,
                source = authorityData.source
            },
            timestamp = os.time(),
            tick = Runtime.getTick()
        })
    end

    -- Store detected violations
    for _, detection in ipairs(detected) do
        table.insert(detections.authority, detection)
        print('[intelligence:anticheat] AUTHORITY VIOLATION DETECTED:', detection.type, detection.severity)
    end

    return detected
end

-- Replication inconsistency detection
function IntelligenceAntiCheat.detectReplicationInconsistency(replicationData)
    local detected = {}

    -- Detect impossible replication
    if replicationData.impossibleReplication > thresholds.replication.impossibleReplicationThreshold then
        table.insert(detected, {
            type = 'replication_impossible_replication',
            severity = 'critical',
            data = {
                replication = replicationData.impossibleReplication,
                path = replicationData.path,
                value = replicationData.value
            },
            timestamp = os.time(),
            tick = Runtime.getTick()
        })
    end

    -- Detect state desync
    if replicationData.stateDesync > thresholds.replication.stateDesyncThreshold then
        table.insert(detected, {
            type = 'replication_state_desync',
            severity = 'high',
            data = {
                desync = replicationData.stateDesync,
                serverState = replicationData.serverState,
                clientState = replicationData.clientState
            },
            timestamp = os.time(),
            tick = Runtime.getTick()
        })
    end

    -- Detect invalid fanout
    if replicationData.invalidFanout > thresholds.replication.invalidFanoutThreshold then
        table.insert(detected, {
            type = 'replication_invalid_fanout',
            severity = 'high',
            data = {
                fanout = replicationData.invalidFanout,
                recipients = replicationData.recipients,
                path = replicationData.path
            },
            timestamp = os.time(),
            tick = Runtime.getTick()
        })
    end

    -- Detect buffer manipulation
    if replicationData.bufferManipulation > thresholds.replication.bufferManipulationThreshold then
        table.insert(detected, {
            type = 'replication_buffer_manipulation',
            severity = 'critical',
            data = {
                manipulation = replicationData.bufferManipulation,
                bufferSize = replicationData.bufferSize,
                expectedSize = replicationData.expectedSize
            },
            timestamp = os.time(),
            tick = Runtime.getTick()
        })
    end

    -- Detect timing anomalies
    if replicationData.timingAnomaly > thresholds.replication.timingAnomalyThreshold then
        table.insert(detected, {
            type = 'replication_timing_anomaly',
            severity = 'medium',
            data = {
                anomaly = replicationData.timingAnomaly,
                expectedTime = replicationData.expectedTime,
                actualTime = replicationData.actualTime
            },
            timestamp = os.time(),
            tick = Runtime.getTick()
        })
    end

    -- Store detected violations
    for _, detection in ipairs(detected) do
        table.insert(detections.replication, detection)
        print('[intelligence:anticheat] REPLICATION INCONSISTENCY DETECTED:', detection.type, detection.severity)
    end

    return detected
end

-- Timeline divergence detection
function IntelligenceAntiCheat.detectTimelineDivergence(timelineData)
    local detected = {}

    -- Detect replay divergence
    if timelineData.replayDivergence > thresholds.timeline.replayDivergenceThreshold then
        table.insert(detected, {
            type = 'timeline_replay_divergence',
            severity = 'critical',
            data = {
                divergence = timelineData.replayDivergence,
                replayState = timelineData.replayState,
                liveState = timelineData.liveState
            },
            timestamp = os.time(),
            tick = Runtime.getTick()
        })
    end

    -- Detect tick desync
    if timelineData.tickDesync > thresholds.timeline.tickDesyncThreshold then
        table.insert(detected, {
            type = 'timeline_tick_desync',
            severity = 'high',
            data = {
                desync = timelineData.tickDesync,
                expectedTick = timelineData.expectedTick,
                actualTick = timelineData.actualTick
            },
            timestamp = os.time(),
            tick = Runtime.getTick()
        })
    end

    -- Detect causality breaks
    if timelineData.causalityBreaks > thresholds.timeline.causalityBreakThreshold then
        table.insert(detected, {
            type = 'timeline_causality_break',
            severity = 'critical',
            data = {
                breaks = timelineData.causalityBreaks,
                brokenCausality = timelineData.brokenCausality
            },
            timestamp = os.time(),
            tick = Runtime.getTick()
        })
    end

    -- Detect historical inconsistencies
    if timelineData.historicalInconsistencies > thresholds.timeline.historicalInconsistencyThreshold then
        table.insert(detected, {
            type = 'timeline_historical_inconsistency',
            severity = 'critical',
            data = {
                inconsistencies = timelineData.historicalInconsistencies,
                historicalState = timelineData.historicalState,
                reconstructedState = timelineData.reconstructedState
            },
            timestamp = os.time(),
            tick = Runtime.getTick()
        })
    end

    -- Detect timeline manipulation
    if timelineData.timelineManipulation > thresholds.timeline.timelineManipulationThreshold then
        table.insert(detected, {
            type = 'timeline_manipulation',
            severity = 'critical',
            data = {
                manipulation = timelineData.timelineManipulation,
                manipulatedTick = timelineData.manipulatedTick,
                originalTick = timelineData.originalTick
            },
            timestamp = os.time(),
            tick = Runtime.getTick()
        })
    end

    -- Store detected violations
    for _, detection in ipairs(detected) do
        table.insert(detections.timeline, detection)
        print('[intelligence:anticheat] TIMELINE DIVERGENCE DETECTED:', detection.type, detection.severity)
    end

    return detected
end

-- Transaction impossibility detection
function IntelligenceAntiCheat.detectTransactionImpossibility(transactionData)
    local detected = {}

    -- Detect impossible rollbacks
    if transactionData.impossibleRollbacks > thresholds.transaction.impossibleRollbackThreshold then
        table.insert(detected, {
            type = 'transaction_impossible_rollback',
            severity = 'critical',
            data = {
                rollbacks = transactionData.impossibleRollbacks,
                transactionId = transactionData.transactionId,
                stateBefore = transactionData.stateBefore,
                stateAfter = transactionData.stateAfter
            },
            timestamp = os.time(),
            tick = Runtime.getTick()
        })
    end

    -- Detect unauthorized state mutation
    if transactionData.unauthorizedMutation > thresholds.transaction.stateMutationThreshold then
        table.insert(detected, {
            type = 'transaction_unauthorized_mutation',
            severity = 'critical',
            data = {
                mutation = transactionData.unauthorizedMutation,
                mutatedPath = transactionData.mutatedPath,
                authority = transactionData.authority
            },
            timestamp = os.time(),
            tick = Runtime.getTick()
        })
    end

    -- Detect timing impossibilities
    if transactionData.timingImpossibility > thresholds.transaction.timingImpossibilityThreshold then
        table.insert(detected, {
            type = 'transaction_timing_impossibility',
            severity = 'high',
            data = {
                impossibility = transactionData.timingImpossibility,
                expectedDuration = transactionData.expectedDuration,
                actualDuration = transactionData.actualDuration
            },
            timestamp = os.time(),
            tick = Runtime.getTick()
        })
    end

    -- Detect nested violations
    if transactionData.nestedViolations > thresholds.transaction.nestedViolationThreshold then
        table.insert(detected, {
            type = 'transaction_nested_violation',
            severity = 'high',
            data = {
                violations = transactionData.nestedViolations,
                depth = transactionData.depth,
                violationType = transactionData.violationType
            },
            timestamp = os.time(),
            tick = Runtime.getTick()
        })
    end

    -- Detect atomicity violations
    if transactionData.atomicityViolations > thresholds.transaction.atomicityViolationThreshold then
        table.insert(detected, {
            type = 'transaction_atomicity_violation',
            severity = 'critical',
            data = {
                violations = transactionData.atomicityViolations,
                transactionId = transactionData.transactionId,
                partialCommit = transactionData.partialCommit
            },
            timestamp = os.time(),
            tick = Runtime.getTick()
        })
    end

    -- Store detected violations
    for _, detection in ipairs(detected) do
        table.insert(detections.transaction, detection)
        print('[intelligence:anticheat] TRANSACTION IMPOSSIBILITY DETECTED:', detection.type, detection.severity)
    end

    return detected
end

-- Comprehensive anti-cheat detection (orchestration impossibility detection)
function IntelligenceAntiCheat.detectAllViolations()
    local currentTick = Runtime.getTick()
    
    -- Collect runtime data from analytics and replay systems
    local orchestrationData = Runtime.getOrchestrationData() or {}
    local authorityData = Runtime.getAuthorityData() or {}
    local replicationData = Runtime.getReplicationIntegrityData() or {}
    local timelineData = Runtime.getTimelineIntegrityData() or {}
    local transactionData = Runtime.getTransactionIntegrityData() or {}

    -- Detect violations across all subsystems
    local orchestrationViolations = IntelligenceAntiCheat.detectOrchestrationImpossibility(orchestrationData)
    local authorityViolations = IntelligenceAntiCheat.detectInvalidAuthorityFlow(authorityData)
    local replicationViolations = IntelligenceAntiCheat.detectReplicationInconsistency(replicationData)
    local timelineViolations = IntelligenceAntiCheat.detectTimelineDivergence(timelineData)
    local transactionViolations = IntelligenceAntiCheat.detectTransactionImpossibility(transactionData)

    -- Store in detection window
    table.insert(detectionWindow.data, {
        tick = currentTick,
        orchestration = orchestrationViolations,
        authority = authorityViolations,
        replication = replicationViolations,
        timeline = timelineViolations,
        transaction = transactionViolations,
        timestamp = os.time()
    })

    -- Maintain window size
    if #detectionWindow.data > detectionWindow.size then
        table.remove(detectionWindow.data, 1)
    end

    -- Return comprehensive violation report
    return {
        tick = currentTick,
        timestamp = os.time(),
        totalViolations = #orchestrationViolations + #authorityViolations + #replicationViolations + #timelineViolations + #transactionViolations,
        orchestration = orchestrationViolations,
        authority = authorityViolations,
        replication = replicationViolations,
        timeline = timelineViolations,
        transaction = transactionViolations
    }
end

-- Get detection history
function IntelligenceAntiCheat.getDetectionHistory(category)
    if category then
        return detections[category] or {}
    end
    return detections
end

-- Get detection window data
function IntelligenceAntiCheat.getDetectionWindow()
    return detectionWindow.data
end

-- Clear detection history (observer-only - does NOT affect runtime state)
function IntelligenceAntiCheat.clearDetectionHistory()
    detections = {
        orchestration = {},
        authority = {},
        replication = {},
        timeline = {},
        transaction = {}
    }
    detectionWindow.data = {}
end

-- Configure detection thresholds
function IntelligenceAntiCheat.configureThresholds(category, newThresholds)
    if thresholds[category] then
        for key, value in pairs(newThresholds) do
            thresholds[category][key] = value
        end
    end
end

-- Get current thresholds
function IntelligenceAntiCheat.getThresholds()
    return thresholds
end

-- Export module
return IntelligenceAntiCheat
