-- Runtime Governance Layer: Formal Orchestration Law
-- Runtime constitutional engineering for civilization coherence preservation
-- CRITICAL: Governance enforces orchestration law but NEVER mutates state directly
-- Governance validates, sanctions, arbitrates - but orchestration remains authoritative
--
-- Philosophy: Preserve deterministic orchestration legitimacy under ecosystem evolution pressure
-- This is civilization law, not orchestration control

local RuntimeGovernance = {}

-- Governance registry
local governanceState = {
    -- Plugin certification registry
    certifications = {},
    
    -- Orchestration budgets
    budgets = {
        scheduler = {quota = 1000, usage = {}},
        replication = {quota = 5000, usage = {}},
        subscription = {quota = 100, usage = {}},
        transaction = {quota = 50, usage = {}}
    },
    
    -- Topology quotas
    topologyQuotas = {
        maxFanout = 100,
        maxDepth = 20,
        maxSubscriptions = 1000,
        maxEntities = 500
    },
    
    -- Authority lineage registry
    authorityLineage = {},
    
    -- Ecosystem sanctions
    sanctions = {},
    
    -- Governance audit trail
    auditTrail = {}
}

-- Governance policies (configurable)
local policies = {
    -- Budget enforcement
    budgetEnforcement = true,
    budgetViolationPenalty = 'warning', -- warning, throttle, suspend
    
    -- Topology enforcement
    topologyEnforcement = true,
    topologyViolationPenalty = 'warning',
    
    -- Certification requirements
    certificationRequired = true,
    certificationLevel = 'standard', -- basic, standard, advanced
    
    -- Authority verification
    authorityVerification = true,
    authorityLineageRequired = true,
    
    -- Sanction policies
    sanctionThreshold = 3, -- violations before escalation
    sanctionEscalation = true
}

-- Plugin certification system
function RuntimeGovernance.certifyPlugin(pluginName, certificationLevel, metadata)
    if not certificationLevel then
        certificationLevel = policies.certificationLevel
    end
    
    local certification = {
        pluginName = pluginName,
        level = certificationLevel,
        timestamp = os.time(),
        metadata = metadata or {},
        status = 'active',
        violations = 0,
        lastAudit = os.time()
    }
    
    governanceState.certifications[pluginName] = certification
    
    -- Log certification
    RuntimeGovernance.logAudit({
        type = 'certification',
        plugin = pluginName,
        level = certificationLevel,
        action = 'certified'
    })
    
    return certification
end

function RuntimeGovernance.revokeCertification(pluginName, reason)
    local certification = governanceState.certifications[pluginName]
    if not certification then
        return false, 'Plugin not certified'
    end
    
    certification.status = 'revoked'
    certification.revocationReason = reason
    certification.revocationTimestamp = os.time()
    
    -- Log revocation
    RuntimeGovernance.logAudit({
        type = 'certification',
        plugin = pluginName,
        action = 'revoked',
        reason = reason
    })
    
    return true
end

function RuntimeGovernance.getCertification(pluginName)
    return governanceState.certifications[pluginName]
end

function RuntimeGovernance.isCertified(pluginName)
    local cert = governanceState.certifications[pluginName]
    return cert and cert.status == 'active'
end

-- Orchestration budget enforcement
function RuntimeGovernance.checkBudget(pluginName, budgetType, amount)
    if not policies.budgetEnforcement then
        return true, 'Budget enforcement disabled'
    end
    
    local budget = governanceState.budgets[budgetType]
    if not budget then
        return false, 'Unknown budget type'
    end
    
    local usage = budget.usage[pluginName] or 0
    local remaining = budget.quota - usage
    
    if amount > remaining then
        -- Budget violation
        RuntimeGovernance.handleBudgetViolation(pluginName, budgetType, amount, remaining)
        return false, 'Budget exceeded'
    end
    
    return true, remaining
end

function RuntimeGovernance.recordBudgetUsage(pluginName, budgetType, amount)
    local budget = governanceState.budgets[budgetType]
    if not budget then
        return false, 'Unknown budget type'
    end
    
    budget.usage[pluginName] = (budget.usage[pluginName] or 0) + amount
    return true
end

function RuntimeGovernance.resetBudget(pluginName, budgetType)
    local budget = governanceState.budgets[budgetType]
    if not budget then
        return false, 'Unknown budget type'
    end
    
    budget.usage[pluginName] = 0
    return true
end

function RuntimeGovernance.getBudgetUsage(pluginName, budgetType)
    local budget = governanceState.budgets[budgetType]
    if not budget then
        return nil
    end
    
    return {
        quota = budget.quota,
        used = budget.usage[pluginName] or 0,
        remaining = budget.quota - (budget.usage[pluginName] or 0)
    }
end

function RuntimeGovernance.handleBudgetViolation(pluginName, budgetType, requested, available)
    -- Log violation
    RuntimeGovernance.logAudit({
        type = 'budget_violation',
        plugin = pluginName,
        budget = budgetType,
        requested = requested,
        available = available,
        action = policies.budgetViolationPenalty
    })
    
    -- Apply penalty based on policy
    if policies.budgetViolationPenalty == 'throttle' then
        RuntimeGovernance.applySanction(pluginName, 'throttle', 'Budget violation')
    elseif policies.budgetViolationPenalty == 'suspend' then
        RuntimeGovernance.applySanction(pluginName, 'suspend', 'Budget violation')
    end
end

-- Topology quota enforcement
function RuntimeGovernance.checkTopologyQuota(pluginName, quotaType, value)
    if not policies.topologyEnforcement then
        return true, 'Topology enforcement disabled'
    end
    
    local quota = governanceState.topologyQuotas[quotaType]
    if not quota then
        return false, 'Unknown quota type'
    end
    
    if value > quota then
        -- Topology violation
        RuntimeGovernance.handleTopologyViolation(pluginName, quotaType, value, quota)
        return false, 'Topology quota exceeded'
    end
    
    return true, quota
end

function RuntimeGovernance.handleTopologyViolation(pluginName, quotaType, requested, limit)
    -- Log violation
    RuntimeGovernance.logAudit({
        type = 'topology_violation',
        plugin = pluginName,
        quota = quotaType,
        requested = requested,
        limit = limit,
        action = policies.topologyViolationPenalty
    })
    
    -- Apply penalty
    if policies.topologyViolationPenalty == 'throttle' then
        RuntimeGovernance.applySanction(pluginName, 'throttle', 'Topology violation')
    elseif policies.topologyViolationPenalty == 'suspend' then
        RuntimeGovernance.applySanction(pluginName, 'suspend', 'Topology violation')
    end
end

-- Authority lineage verification
function RuntimeGovernance.registerAuthorityLineage(pluginName, authoritySource, capability)
    if not policies.authorityLineageRequired then
        return true
    end
    
    local lineage = {
        plugin = pluginName,
        source = authoritySource,
        capability = capability,
        timestamp = os.time(),
        verified = true
    }
    
    governanceState.authorityLineage[pluginName .. ':' .. capability] = lineage
    
    -- Log lineage registration
    RuntimeGovernance.logAudit({
        type = 'authority_lineage',
        plugin = pluginName,
        source = authoritySource,
        capability = capability,
        action = 'registered'
    })
    
    return true
end

function RuntimeGovernance.verifyAuthorityLineage(pluginName, capability)
    if not policies.authorityVerification then
        return true, 'Authority verification disabled'
    end
    
    local lineage = governanceState.authorityLineage[pluginName .. ':' .. capability]
    if not lineage then
        return false, 'No authority lineage found'
    end
    
    return lineage.verified, lineage
end

-- Ecosystem sanctions
function RuntimeGovernance.applySanction(pluginName, sanctionType, reason)
    local sanction = {
        plugin = pluginName,
        type = sanctionType,
        reason = reason,
        timestamp = os.time(),
        status = 'active'
    }
    
    -- Add to sanctions registry
    if not governanceState.sanctions[pluginName] then
        governanceState.sanctions[pluginName] = {}
    end
    table.insert(governanceState.sanctions[pluginName], sanction)
    
    -- Log sanction
    RuntimeGovernance.logAudit({
        type = 'sanction',
        plugin = pluginName,
        sanction = sanctionType,
        reason = reason,
        action = 'applied'
    })
    
    -- Escalate if threshold reached
    if policies.sanctionEscalation then
        local violationCount = #governanceState.sanctions[pluginName]
        if violationCount >= policies.sanctionThreshold then
            RuntimeGovernance.escalateSanction(pluginName, violationCount)
        end
    end
    
    return sanction
end

function RuntimeGovernance.escalateSanction(pluginName, violationCount)
    -- Log escalation
    RuntimeGovernance.logAudit({
        type = 'sanction_escalation',
        plugin = pluginName,
        violationCount = violationCount,
        action = 'escalated'
    })
    
    -- Apply escalated sanction (e.g., temporary suspension)
    RuntimeGovernance.applySanction(pluginName, 'suspend', 'Sanction threshold exceeded')
end

function RuntimeGovernance.liftSanction(pluginName, sanctionId)
    local sanctions = governanceState.sanctions[pluginName]
    if not sanctions then
        return false, 'No sanctions found for plugin'
    end
    
    for _, sanction in ipairs(sanctions) do
        if sanction.id == sanctionId then
            sanction.status = 'lifted'
            sanction.liftedTimestamp = os.time()
            
            -- Log sanction lift
            RuntimeGovernance.logAudit({
                type = 'sanction',
                plugin = pluginName,
                sanction = sanction.type,
                action = 'lifted'
            })
            
            return true
        end
    end
    
    return false, 'Sanction not found'
end

function RuntimeGovernance.getSanctions(pluginName)
    return governanceState.sanctions[pluginName] or {}
end

-- Governance audit trail
function RuntimeGovernance.logAudit(entry)
    entry.id = #governanceState.auditTrail + 1
    entry.tick = Runtime.getTick()
    entry.timestamp = os.time()
    
    table.insert(governanceState.auditTrail, entry)
    
    -- Maintain audit trail size
    if #governanceState.auditTrail > 1000 then
        table.remove(governanceState.auditTrail, 1)
    end
end

function RuntimeGovernance.getAuditTrail(pluginName, limit)
    local trail = {}
    
    for _, entry in ipairs(governanceState.auditTrail) do
        if not pluginName or entry.plugin == pluginName then
            table.insert(trail, entry)
        end
    end
    
    -- Return most recent entries
    if limit and #trail > limit then
        local offset = #trail - limit
        local result = {}
        for i = offset + 1, #trail do
            table.insert(result, trail[i])
        end
        return result
    end
    
    return trail
end

-- Governance arbitration
function RuntimeGovernance.arbitrateDispute(disputeType, involvedParties, evidence)
    local arbitration = {
        id = #governanceState.auditTrail + 1,
        type = disputeType,
        parties = involvedParties,
        evidence = evidence,
        timestamp = os.time(),
        status = 'pending',
        decision = nil
    }
    
    -- Log arbitration
    RuntimeGovernance.logAudit({
        type = 'arbitration',
        arbitrationId = arbitration.id,
        disputeType = disputeType,
        parties = involvedParties,
        action = 'initiated'
    })
    
    return arbitration
end

function RuntimeGovernance.renderArbitrationDecision(arbitrationId, decision, reasoning)
    -- Log decision
    RuntimeGovernance.logAudit({
        type = 'arbitration',
        arbitrationId = arbitrationId,
        decision = decision,
        reasoning = reasoning,
        action = 'decided'
    })
    
    return true
end

-- Policy configuration
function RuntimeGovernance.configurePolicy(policyName, value)
    if policies[policyName] ~= nil then
        policies[policyName] = value
        RuntimeGovernance.logAudit({
            type = 'policy_change',
            policy = policyName,
            value = value,
            action = 'configured'
        })
        return true
    end
    return false, 'Unknown policy'
end

function RuntimeGovernance.getPolicy(policyName)
    return policies[policyName]
end

function RuntimeGovernance.getAllPolicies()
    return policies
end

-- Budget configuration
function RuntimeGovernance.configureBudget(budgetType, quota)
    if governanceState.budgets[budgetType] then
        governanceState.budgets[budgetType].quota = quota
        RuntimeGovernance.logAudit({
            type = 'budget_change',
            budget = budgetType,
            quota = quota,
            action = 'configured'
        })
        return true
    end
    return false, 'Unknown budget type'
end

-- Topology quota configuration
function RuntimeGovernance.configureTopologyQuota(quotaType, limit)
    if governanceState.topologyQuotas[quotaType] ~= nil then
        governanceState.topologyQuotas[quotaType] = limit
        RuntimeGovernance.logAudit({
            type = 'topology_quota_change',
            quota = quotaType,
            limit = limit,
            action = 'configured'
        })
        return true
    end
    return false, 'Unknown quota type'
end

-- Governance status report
function RuntimeGovernance.getStatusReport()
    return {
        certifications = governanceState.certifications,
        budgets = governanceState.budgets,
        topologyQuotas = governanceState.topologyQuotas,
        sanctions = governanceState.sanctions,
        policies = policies,
        auditTrailSize = #governanceState.auditTrail
    }
end

-- Export module
return RuntimeGovernance
