-- Runtime Plugin Civilization: Ecosystem Sociology
-- Plugin citizenship registry with trust scoring and orchestration reputation
-- CRITICAL: All metrics must be telemetry-derived, deterministic, replayable, inspectable
-- NEVER subjective moderation - civilization legitimacy depends on deterministic trust

local PluginCivilization = {}

-- Plugin citizenship registry
local citizenshipRegistry = {}

-- Plugin status levels
local statusLevels = {
    PROVISIONAL = 'provisional',
    CERTIFIED = 'certified',
    TRUSTED = 'trusted',
    AUDITED = 'audited',
    RESTRICTED = 'restricted',
    SANCTIONED = 'sanctioned',
    QUARANTINED = 'quarantined'
}

-- Trust scoring weights (configurable)
local trustWeights = {
    governanceViolations = -0.3,
    orchestrationStability = 0.2,
    topologyImpact = 0.15,
    replicationPressure = 0.1,
    schedulerBehavior = 0.15,
    transactionIntegrity = 0.15,
    authorityConsistency = 0.15
}

-- Reputation thresholds
local reputationThresholds = {
    trusted = 0.8,
    certified = 0.6,
    provisional = 0.4,
    restricted = 0.2,
    sanctioned = 0.1,
    quarantined = 0.0
}

-- Register plugin as citizen
function PluginCivilization.registerCitizen(pluginName, metadata)
    local citizen = {
        pluginName = pluginName,
        status = statusLevels.PROVISIONAL,
        registrationTimestamp = os.time(),
        metadata = metadata or {},
        
        -- Trust metrics
        trustScore = 0.5, -- Start at neutral
        reputationHistory = {},
        
        -- Reputation components
        metrics = {
            governanceViolations = 0,
            orchestrationStability = 0.5,
            topologyImpact = 0.5,
            replicationPressure = 0.5,
            schedulerBehavior = 0.5,
            transactionIntegrity = 0.5,
            authorityConsistency = 0.5
        },
        
        -- Governance history
        governanceHistory = [],
        
        -- Ecosystem lineage
        lineage = {
            creator = metadata.creator or 'unknown',
            certificationChain = {},
            dependencyTree = {}
        },
        
        -- Compliance scoring
        complianceScore = 0.5,
        complianceHistory = [],
        
        -- Lifecycle tracking
        lifecycle = {
            state = 'active',
            stateHistory = [],
            lastStateChange = os.time()
        }
    }
    
    citizenshipRegistry[pluginName] = citizen
    
    -- Log citizenship registration
    PluginCivilization.logCitizenEvent(pluginName, 'registered', {
        status = citizen.status,
        trustScore = citizen.trustScore
    })
    
    return citizen
end

-- Update plugin trust score based on telemetry
function PluginCivilization.updateTrustScore(pluginName, metricUpdates)
    local citizen = citizenshipRegistry[pluginName]
    if not citizen then
        return false, 'Plugin not registered as citizen'
    end
    
    -- Update metrics
    for metric, value in pairs(metricUpdates) do
        if citizen.metrics[metric] ~= nil then
            citizen.metrics[metric] = value
        end
    end
    
    -- Calculate new trust score (weighted average)
    local weightedSum = 0
    local totalWeight = 0
    
    for metric, weight in pairs(trustWeights) do
        local metricValue = citizen.metrics[metric] or 0.5
        weightedSum = weightedSum + (metricValue * weight)
        totalWeight = totalWeight + math.abs(weight)
    end
    
    local newTrustScore = totalWeight > 0 and (weightedSum / totalWeight) or 0.5
    citizen.trustScore = math.max(0, math.min(1, newTrustScore))
    
    -- Record in history
    table.insert(citizen.reputationHistory, {
        timestamp = os.time(),
        tick = Runtime.getTick(),
        trustScore = citizen.trustScore,
        metrics = table.clone(citizen.metrics)
    })
    
    -- Maintain history size
    if #citizen.reputationHistory > 100 then
        table.remove(citizen.reputationHistory, 1)
    end
    
    -- Update status based on trust score
    PluginCivilization.updateCitizenStatus(pluginName)
    
    -- Log trust update
    PluginCivilization.logCitizenEvent(pluginName, 'trust_updated', {
        trustScore = citizen.trustScore,
        metrics = metricUpdates
    })
    
    return true, citizen.trustScore
end

-- Update citizen status based on trust score
function PluginCivilization.updateCitizenStatus(pluginName)
    local citizen = citizenshipRegistry[pluginName]
    if not citizen then
        return false, 'Plugin not registered as citizen'
    end
    
    local oldStatus = citizen.status
    local newStatus = oldStatus
    
    -- Determine status based on trust score
    if citizen.trustScore >= reputationThresholds.trusted then
        newStatus = statusLevels.TRUSTED
    elseif citizen.trustScore >= reputationThresholds.certified then
        newStatus = statusLevels.CERTIFIED
    elseif citizen.trustScore >= reputationThresholds.provisional then
        newStatus = statusLevels.PROVISIONAL
    elseif citizen.trustScore >= reputationThresholds.restricted then
        newStatus = statusLevels.RESTRICTED
    elseif citizen.trustScore >= reputationThresholds.sanctioned then
        newStatus = statusLevels.SANCTIONED
    else
        newStatus = statusLevels.QUARANTINED
    end
    
    -- Update status if changed
    if newStatus ~= oldStatus then
        citizen.status = newStatus
        PluginCivilization.logCitizenEvent(pluginName, 'status_changed', {
            oldStatus = oldStatus,
            newStatus = newStatus,
            trustScore = citizen.trustScore
        })
    end
    
    return true, citizen.status
end

-- Manually set citizen status (for governance actions)
function PluginCivilization.setCitizenStatus(pluginName, status, reason)
    local citizen = citizenshipRegistry[pluginName]
    if not citizen then
        return false, 'Plugin not registered as citizen'
    end
    
    local oldStatus = citizen.status
    citizen.status = status
    
    -- Log status change
    PluginCivilization.logCitizenEvent(pluginName, 'status_changed', {
        oldStatus = oldStatus,
        newStatus = status,
        reason = reason,
        manual = true
    })
    
    return true
end

-- Record governance violation
function PluginCivilization.recordGovernanceViolation(pluginName, violationType, severity, details)
    local citizen = citizenshipRegistry[pluginName]
    if not citizen then
        return false, 'Plugin not registered as citizen'
    end
    
    local violation = {
        type = violationType,
        severity = severity,
        details = details,
        timestamp = os.time(),
        tick = Runtime.getTick()
    }
    
    table.insert(citizen.governanceHistory, violation)
    
    -- Update governance violations metric
    citizen.metrics.governanceViolations = citizen.metrics.governanceViolations + 1
    
    -- Recalculate trust score
    PluginCivilization.updateTrustScore(pluginName, {})
    
    -- Log violation
    PluginCivilization.logCitizenEvent(pluginName, 'governance_violation', {
        type = violationType,
        severity = severity
    })
    
    return true
end

-- Update compliance score
function PluginCivilization.updateComplianceScore(pluginName, complianceFactor)
    local citizen = citizenshipRegistry[pluginName]
    if not citizen then
        return false, 'Plugin not registered as citizen'
    end
    
    -- Update compliance score (exponential moving average)
    local alpha = 0.1 -- Smoothing factor
    citizen.complianceScore = (alpha * complianceFactor) + ((1 - alpha) * citizen.complianceScore)
    
    -- Record in history
    table.insert(citizen.complianceHistory, {
        timestamp = os.time(),
        tick = Runtime.getTick(),
        complianceScore = citizen.complianceScore
    })
    
    -- Maintain history size
    if #citizen.complianceHistory > 100 then
        table.remove(citizen.complianceHistory, 1)
    end
    
    -- Log compliance update
    PluginCivilization.logCitizenEvent(pluginName, 'compliance_updated', {
        complianceScore = citizen.complianceScore
    })
    
    return true, citizen.complianceScore
end

-- Update plugin lifecycle state
function PluginCivilization.updateLifecycleState(pluginName, newState, reason)
    local citizen = citizenshipRegistry[pluginName]
    if not citizen then
        return false, 'Plugin not registered as citizen'
    end
    
    local oldState = citizen.lifecycle.state
    
    -- Record state change in history
    table.insert(citizen.lifecycle.stateHistory, {
        oldState = oldState,
        newState = newState,
        timestamp = os.time(),
        tick = Runtime.getTick(),
        reason = reason
    })
    
    -- Update current state
    citizen.lifecycle.state = newState
    citizen.lifecycle.lastStateChange = os.time()
    
    -- Log lifecycle change
    PluginCivilization.logCitizenEvent(pluginName, 'lifecycle_changed', {
        oldState = oldState,
        newState = newState,
        reason = reason
    })
    
    return true
end

-- Add certification to lineage
function PluginCivilization.addCertification(pluginName, certificationLevel, certifier)
    local citizen = citizenshipRegistry[pluginName]
    if not citizen then
        return false, 'Plugin not registered as citizen'
    end
    
    local certification = {
        level = certificationLevel,
        certifier = certifier,
        timestamp = os.time()
    }
    
    table.insert(citizen.lineage.certificationChain, certification)
    
    -- Log certification
    PluginCivilization.logCitizenEvent(pluginName, 'certification_added', {
        level = certificationLevel,
        certifier = certifier
    })
    
    return true
end

-- Add dependency to lineage
function PluginCivilization.addDependency(pluginName, dependencyPlugin)
    local citizen = citizenshipRegistry[pluginName]
    if not citizen then
        return false, 'Plugin not registered as citizen'
    end
    
    table.insert(citizen.lineage.dependencyTree, dependencyPlugin)
    
    -- Log dependency
    PluginCivilization.logCitizenEvent(pluginName, 'dependency_added', {
        dependency = dependencyPlugin
    })
    
    return true
end

-- Get citizen information
function PluginCivilization.getCitizen(pluginName)
    return citizenshipRegistry[pluginName]
end

-- Get citizen status
function PluginCivilization.getCitizenStatus(pluginName)
    local citizen = citizenshipRegistry[pluginName]
    return citizen and citizen.status or nil
end

-- Get citizen trust score
function PluginCivilization.getTrustScore(pluginName)
    local citizen = citizenshipRegistry[pluginName]
    return citizen and citizen.trustScore or nil
end

-- Get citizen reputation history
function PluginCivilization.getReputationHistory(pluginName, limit)
    local citizen = citizenshipRegistry[pluginName]
    if not citizen then
        return nil
    end
    
    local history = citizen.reputationHistory
    if limit and #history > limit then
        local offset = #history - limit
        local result = {}
        for i = offset + 1, #history do
            table.insert(result, history[i])
        end
        return result
    end
    
    return history
end

-- Get citizen governance history
function PluginCivilization.getGovernanceHistory(pluginName, limit)
    local citizen = citizenshipRegistry[pluginName]
    if not citizen then
        return nil
    end
    
    local history = citizen.governanceHistory
    if limit and #history > limit then
        local offset = #history - limit
        local result = {}
        for i = offset + 1, #history do
            table.insert(result, history[i])
        end
        return result
    end
    
    return history
end

-- Get all citizens by status
function PluginCivilization.getCitizensByStatus(status)
    local citizens = {}
    for pluginName, citizen in pairs(citizenshipRegistry) do
        if citizen.status == status then
            table.insert(citizens, pluginName)
        end
    end
    return citizens
end

-- Get citizen event log
function PluginCivilization.getCitizenEventLog(pluginName, limit)
    local citizen = citizenshipRegistry[pluginName]
    if not citizen then
        return nil
    end
    
    local eventLog = citizen.eventLog or {}
    if limit and #eventLog > limit then
        local offset = #eventLog - limit
        local result = {}
        for i = offset + 1, #eventLog do
            table.insert(result, eventLog[i])
        end
        return result
    end
    
    return eventLog
end

-- Log citizen event (internal)
function PluginCivilization.logCitizenEvent(pluginName, eventType, eventData)
    local citizen = citizenshipRegistry[pluginName]
    if not citizen then
        return
    end
    
    if not citizen.eventLog then
        citizen.eventLog = {}
    end
    
    local event = {
        type = eventType,
        data = eventData,
        timestamp = os.time(),
        tick = Runtime.getTick()
    }
    
    table.insert(citizen.eventLog, event)
    
    -- Maintain event log size
    if #citizen.eventLog > 500 then
        table.remove(citizen.eventLog, 1)
    end
end

-- Get civilization overview
function PluginCivilization.getCivilizationOverview()
    local overview = {
        totalCitizens = 0,
        statusDistribution = {},
        averageTrustScore = 0,
        totalViolations = 0
    }
    
    for pluginName, citizen in pairs(citizenshipRegistry) do
        overview.totalCitizens = overview.totalCitizens + 1
        
        -- Status distribution
        overview.statusDistribution[citizen.status] = (overview.statusDistribution[citizen.status] or 0) + 1
        
        -- Trust score accumulation
        overview.averageTrustScore = overview.averageTrustScore + citizen.trustScore
        
        -- Violation accumulation
        overview.totalViolations = overview.totalViolations + citizen.metrics.governanceViolations
    end
    
    -- Calculate average trust score
    if overview.totalCitizens > 0 then
        overview.averageTrustScore = overview.averageTrustScore / overview.totalCitizens
    end
    
    return overview
end

-- Configure trust weights
function PluginCivilization.configureTrustWeight(metric, weight)
    if trustWeights[metric] ~= nil then
        trustWeights[metric] = weight
        return true
    end
    return false, 'Unknown metric'
end

-- Configure reputation thresholds
function PluginCivilization.configureReputationThreshold(status, threshold)
    if reputationThresholds[status] ~= nil then
        reputationThresholds[status] = threshold
        return true
    end
    return false, 'Unknown status'
end

-- Export module
return PluginCivilization
