-- Runtime Federation: Distributed Orchestration Civilization Coordination
-- Enable multiple governed deterministic runtime civilizations to coordinate coherently
-- CRITICAL: Federation must NEVER centralize orchestration authority - each runtime remains fully sovereign deterministic civilization
-- Federation only enables coordination, lineage verification, replay exchange, governance diplomacy, topology cooperation
--
-- Philosophy: Distributed civilization coordination while preserving runtime sovereignty
-- Federation is diplomacy, NOT centralized control

local RuntimeFederation = {}

-- Federation registry
local federationState = {
    -- Runtime identity
    runtimeIdentity = {
        id = nil,
        version = nil,
        sovereigntyTimestamp = nil,
        governanceFingerprint = nil
    },
    
    -- Federation lineage
    federationLineage = {
        parentRuntime = nil,
        childRuntimes = {},
        federationChain = []
    },
    
    -- Inter-runtime trust
    trustRegistry = {},
    
    -- Federation treaties
    treaties = {},
    
    -- Orchestration synchronization agreements
    syncAgreements = {},
    
    -- Replay coherence exchange
    replayExchange = {},
    
    -- Topology diplomacy
    topologyDiplomacy = {},
    
    -- Governance federation
    governanceFederation = {}
}

-- Federation policies (configurable)
local federationPolicies = {
    -- Sovereignty protection
    sovereigntyProtection = true,
    allowAuthorityBypass = false,
    allowOrchestrationOverride = false,
    
    -- Trust requirements
    minimumTrustScore = 0.6,
    requireGovernanceVerification = true,
    requireReplayCoherence = true,
    
    -- Federation behavior
    autoAcceptTreaties = false,
    requireTreatyRatification = true,
    allowTopologyExchange = true,
    allowReplayExchange = true
}

-- Initialize runtime identity
function RuntimeFederation.initializeIdentity(runtimeId, metadata)
    if federationState.runtimeIdentity.id then
        return false, 'Runtime identity already initialized'
    end
    
    federationState.runtimeIdentity = {
        id = runtimeId,
        version = Runtime.version,
        sovereigntyTimestamp = os.time(),
        governanceFingerprint = RuntimeFederation.calculateGovernanceFingerprint(),
        metadata = metadata or {}
    }
    
    -- Log identity initialization
    RuntimeFederation.logFederationEvent('identity_initialized', {
        runtimeId = runtimeId,
        version = Runtime.version
    })
    
    return true, federationState.runtimeIdentity
end

-- Calculate governance fingerprint (for lineage verification)
function RuntimeFederation.calculateGovernanceFingerprint()
    local fingerprint = {
        policies = Runtime.governance.getAllPolicies(),
        budgetConfig = {},
        topologyQuotas = {}
    }
    
    -- Capture budget configuration
    for budgetType, budget in pairs(Runtime.governance.getStatusReport().budgets) do
        fingerprint.budgetConfig[budgetType] = budget.quota
    end
    
    -- Capture topology quotas
    for quotaType, limit in pairs(Runtime.governance.getStatusReport().topologyQuotas) do
        fingerprint.topologyQuotas[quotaType] = limit
    end
    
    return fingerprint
end

-- Get runtime identity
function RuntimeFederation.getIdentity()
    return federationState.runtimeIdentity
end

-- Establish federation lineage
function RuntimeFederation.establishLineage(parentRuntimeId, parentGovernanceFingerprint)
    if not federationPolicies.sovereigntyProtection then
        return false, 'Sovereignty protection disabled'
    end
    
    -- Verify parent governance compatibility
    if federationPolicies.requireGovernanceVerification then
        local compatibility = RuntimeFederation.verifyGovernanceCompatibility(parentGovernanceFingerprint)
        if not compatibility then
            return false, 'Governance incompatibility detected'
        end
    end
    
    federationState.federationLineage.parentRuntime = parentRuntimeId
    federationState.federationLineage.parentGovernanceFingerprint = parentGovernanceFingerprint
    federationState.federationLineage.lineageTimestamp = os.time()
    
    -- Add to federation chain
    table.insert(federationState.federationLineage.federationChain, {
        runtimeId = parentRuntimeId,
        timestamp = os.time(),
        governanceFingerprint = parentGovernanceFingerprint
    })
    
    -- Log lineage establishment
    RuntimeFederation.logFederationEvent('lineage_established', {
        parentRuntime = parentRuntimeId
    })
    
    return true
end

-- Register child runtime
function RuntimeFederation.registerChildRuntime(childRuntimeId, childGovernanceFingerprint)
    if not federationPolicies.sovereigntyProtection then
        return false, 'Sovereignty protection disabled'
    end
    
    -- Verify child governance compatibility
    if federationPolicies.requireGovernanceVerification then
        local compatibility = RuntimeFederation.verifyGovernanceCompatibility(childGovernanceFingerprint)
        if not compatibility then
            return false, 'Governance incompatibility detected'
        end
    end
    
    federationState.federationLineage.childRuntimes[childRuntimeId] = {
        governanceFingerprint = childGovernanceFingerprint,
        registrationTimestamp = os.time(),
        trustScore = 0.5 -- Start neutral
    }
    
    -- Log child registration
    RuntimeFederation.logFederationEvent('child_registered', {
        childRuntime = childRuntimeId
    })
    
    return true
end

-- Verify governance compatibility
function RuntimeFederation.verifyGovernanceCompatibility(otherGovernanceFingerprint)
    local localFingerprint = RuntimeFederation.calculateGovernanceFingerprint()
    
    -- Check policy compatibility
    local policyCompatibility = true
    for policy, value in pairs(localFingerprint.policies) do
        if otherGovernanceFingerprint.policies and otherGovernanceFingerprint.policies[policy] ~= value then
            -- Allow some policy differences
            if policy ~= 'budgetEnforcement' and policy ~= 'topologyEnforcement' then
                policyCompatibility = false
            end
        end
    end
    
    return policyCompatibility
end

-- Establish inter-runtime trust
function RuntimeFederation.establishTrust(runtimeId, trustScore, trustMetadata)
    if trustScore < 0 or trustScore > 1 then
        return false, 'Trust score must be between 0 and 1'
    end
    
    federationState.trustRegistry[runtimeId] = {
        trustScore = trustScore,
        metadata = trustMetadata or {},
        timestamp = os.time(),
        trustHistory = []
    }
    
    -- Log trust establishment
    RuntimeFederation.logFederationEvent('trust_established', {
        runtimeId = runtimeId,
        trustScore = trustScore
    })
    
    return true
end

-- Update inter-runtime trust
function RuntimeFederation.updateTrust(runtimeId, newTrustScore, reason)
    local trust = federationState.trustRegistry[runtimeId]
    if not trust then
        return false, 'Trust relationship not found'
    end
    
    local oldScore = trust.trustScore
    trust.trustScore = newTrustScore
    
    -- Record in history
    table.insert(trust.trustHistory, {
        oldScore = oldScore,
        newScore = newTrustScore,
        reason = reason,
        timestamp = os.time()
    })
    
    -- Maintain history size
    if #trust.trustHistory > 50 then
        table.remove(trust.trustHistory, 1)
    end
    
    -- Log trust update
    RuntimeFederation.logFederationEvent('trust_updated', {
        runtimeId = runtimeId,
        oldScore = oldScore,
        newScore = newTrustScore,
        reason = reason
    })
    
    return true
end

-- Get inter-runtime trust
function RuntimeFederation.getTrust(runtimeId)
    return federationState.trustRegistry[runtimeId]
end

-- Create federation treaty
function RuntimeFederation.createTreaty(treatyId, partnerRuntimeId, treatyTerms)
    if federationState.treaties[treatyId] then
        return false, 'Treaty ID already exists'
    end
    
    local treaty = {
        id = treatyId,
        partnerRuntime = partnerRuntimeId,
        terms = treatyTerms,
        status = 'pending',
        createdAt = os.time(),
        ratifiedAt = nil,
        expiresAt = nil
    }
    
    federationState.treaties[treatyId] = treaty
    
    -- Log treaty creation
    RuntimeFederation.logFederationEvent('treaty_created', {
        treatyId = treatyId,
        partnerRuntime = partnerRuntimeId
    })
    
    return true, treaty
end

-- Ratify treaty
function RuntimeFederation.ratifyTreaty(treatyId)
    local treaty = federationState.treaties[treatyId]
    if not treaty then
        return false, 'Treaty not found'
    end
    
    if treaty.status ~= 'pending' then
        return false, 'Treaty already processed'
    end
    
    treaty.status = 'active'
    treaty.ratifiedAt = os.time()
    
    -- Log treaty ratification
    RuntimeFederation.logFederationEvent('treaty_ratified', {
        treatyId = treatyId
    })
    
    return true
end

-- Revoke treaty
function RuntimeFederation.revokeTreaty(treatyId, reason)
    local treaty = federationState.treaties[treatyId]
    if not treaty then
        return false, 'Treaty not found'
    end
    
    treaty.status = 'revoked'
    treaty.revokedAt = os.time()
    treaty.revocationReason = reason
    
    -- Log treaty revocation
    RuntimeFederation.logFederationEvent('treaty_revoked', {
        treatyId = treatyId,
        reason = reason
    })
    
    return true
end

-- Get treaty
function RuntimeFederation.getTreaty(treatyId)
    return federationState.treaties[treatyId]
end

-- Get all treaties
function RuntimeFederation.getAllTreaties()
    return federationState.treaties
end

-- Create orchestration synchronization agreement
function RuntimeFederation.createSyncAgreement(agreementId, partnerRuntimeId, syncConfig)
    if federationState.syncAgreements[agreementId] then
        return false, 'Sync agreement already exists'
    end
    
    local agreement = {
        id = agreementId,
        partnerRuntime = partnerRuntimeId,
        config = syncConfig,
        status = 'pending',
        createdAt = os.time(),
        activatedAt = nil
    }
    
    federationState.syncAgreements[agreementId] = agreement
    
    -- Log sync agreement creation
    RuntimeFederation.logFederationEvent('sync_agreement_created', {
        agreementId = agreementId,
        partnerRuntime = partnerRuntimeId
    })
    
    return true, agreement
end

-- Activate sync agreement
function RuntimeFederation.activateSyncAgreement(agreementId)
    local agreement = federationState.syncAgreements[agreementId]
    if not agreement then
        return false, 'Sync agreement not found'
    end
    
    if agreement.status ~= 'pending' then
        return false, 'Sync agreement already processed'
    end
    
    agreement.status = 'active'
    agreement.activatedAt = os.time()
    
    -- Log sync agreement activation
    RuntimeFederation.logFederationEvent('sync_agreement_activated', {
        agreementId = agreementId
    })
    
    return true
end

-- Exchange replay data
function RuntimeFederation.exchangeReplay(partnerRuntimeId, replayData)
    if not federationPolicies.allowReplayExchange then
        return false, 'Replay exchange disabled'
    end
    
    local trust = federationState.trustRegistry[partnerRuntimeId]
    if not trust or trust.trustScore < federationPolicies.minimumTrustScore then
        return false, 'Insufficient trust for replay exchange'
    end
    
    federationState.replayExchange[partnerRuntimeId] = {
        replayData = replayData,
        timestamp = os.time(),
        verified = true
    }
    
    -- Log replay exchange
    RuntimeFederation.logFederationEvent('replay_exchanged', {
        partnerRuntime = partnerRuntimeId
    })
    
    return true
end

-- Get replay data from partner
function RuntimeFederation.getReplayData(partnerRuntimeId)
    return federationState.replayExchange[partnerRuntimeId]
end

-- Establish topology diplomacy
function RuntimeFederation.establishTopologyDiplomacy(partnerRuntimeId, topologyAgreement)
    if not federationPolicies.allowTopologyExchange then
        return false, 'Topology exchange disabled'
    end
    
    federationState.topologyDiplomacy[partnerRuntimeId] = {
        agreement = topologyAgreement,
        timestamp = os.time(),
        status = 'active'
    }
    
    -- Log topology diplomacy
    RuntimeFederation.logFederationEvent('topology_diplomacy_established', {
        partnerRuntime = partnerRuntimeId
    })
    
    return true
end

-- Get topology diplomacy
function RuntimeFederation.getTopologyDiplomacy(partnerRuntimeId)
    return federationState.topologyDiplomacy[partnerRuntimeId]
end

-- Establish governance federation
function RuntimeFederation.establishGovernanceFederation(partnerRuntimeId, governanceAgreement)
    federationState.governanceFederation[partnerRuntimeId] = {
        agreement = governanceAgreement,
        timestamp = os.time(),
        status = 'active'
    }
    
    -- Log governance federation
    RuntimeFederation.logFederationEvent('governance_federation_established', {
        partnerRuntime = partnerRuntimeId
    })
    
    return true
end

-- Get governance federation
function RuntimeFederation.getGovernanceFederation(partnerRuntimeId)
    return federationState.governanceFederation[partnerRuntimeId]
end

-- Get federation overview
function RuntimeFederation.getFederationOverview()
    return {
        identity = federationState.runtimeIdentity,
        lineage = federationState.federationLineage,
        trustCount = table.count(federationState.trustRegistry),
        treatyCount = table.count(federationState.treaties),
        syncAgreementCount = table.count(federationState.syncAgreements),
        childRuntimeCount = table.count(federationState.federationLineage.childRuntimes)
    }
end

-- Log federation event
function RuntimeFederation.logFederationEvent(eventType, eventData)
    local event = {
        type = eventType,
        data = eventData,
        timestamp = os.time(),
        tick = Runtime.getTick()
    }
    
    -- Log to runtime events
    if Runtime.events then
        Runtime.events.emit('federation_event', event)
    end
end

-- Configure federation policy
function RuntimeFederation.configurePolicy(policyName, value)
    if federationPolicies[policyName] ~= nil then
        federationPolicies[policyName] = value
        RuntimeFederation.logFederationEvent('policy_changed', {
            policy = policyName,
            value = value
        })
        return true
    end
    return false, 'Unknown policy'
end

-- Get federation policy
function RuntimeFederation.getPolicy(policyName)
    return federationPolicies[policyName]
end

-- Get all federation policies
function RuntimeFederation.getAllPolicies()
    return federationPolicies
end

-- Export module
return RuntimeFederation
