-- Runtime capability system
-- Authority contracts for orchestration operations
-- NOT gameplay ACLs - governs runtime authority boundaries only

Capability = {}

-- Initialize capability system
function Capability.init(runtime)
    runtime._capabilities = {
        grants = {},  -- owner -> {capability -> {grantedBy, timestamp, reason}}
        stats = {
            granted = 0,
            checked = 0,
            denied = 0,
            revoked = 0
        }
    }
end

-- Grant a capability to an owner
-- Example: Runtime.grantCapability('economy_resource', 'dispatch.money', 'admin', 'Economy domain access')
function Capability.grant(runtime, owner, capability, grantedBy, reason)
    if not runtime._capabilities.grants[owner] then
        runtime._capabilities.grants[owner] = {}
    end
    
    runtime._capabilities.grants[owner][capability] = {
        grantedBy = grantedBy or 'system',
        timestamp = os.time(),
        reason = reason or 'No reason provided'
    }
    
    runtime._capabilities.stats.granted = runtime._capabilities.stats.granted + 1
    
    runtime.events.emit(runtime, 'capability:granted', {
        owner = owner,
        capability = capability,
        grantedBy = grantedBy,
        reason = reason
    }, 'info', 'capability')
end

-- Revoke a capability from an owner
function Capability.revoke(runtime, owner, capability, revokedBy)
    if runtime._capabilities.grants[owner] then
        local existing = runtime._capabilities.grants[owner][capability]
        if existing then
            runtime._capabilities.grants[owner][capability] = nil
            runtime._capabilities.stats.revoked = runtime._capabilities.stats.revoked + 1
            
            runtime.events.emit(runtime, 'capability:revoked', {
                owner = owner,
                capability = capability,
                revokedBy = revokedBy or 'system'
            }, 'info', 'capability')
        end
    end
end

-- Check if an owner has a capability (supports wildcards)
-- Returns true/false, emits event on denial and success
function Capability.check(runtime, owner, capability)
    runtime._capabilities.stats.checked = runtime._capabilities.stats.checked + 1
    
    local hasCapability = false
    local matchedCapability = nil
    
    if runtime._capabilities.grants[owner] then
        -- Check exact match first
        if runtime._capabilities.grants[owner][capability] then
            hasCapability = true
            matchedCapability = capability
        else
            -- Check wildcard matches
            for grantedCap in pairs(runtime._capabilities.grants[owner]) do
                if Capability.matchesWildcard(grantedCap, capability) then
                    hasCapability = true
                    matchedCapability = grantedCap
                    break
                end
            end
        end
    end
    
    -- Emit events for observability
    if hasCapability then
        runtime.events.emit(runtime, 'capability:checked', {
            owner = owner,
            capability = capability,
            matchedCapability = matchedCapability,
            result = true
        }, 'debug', 'capability')
    else
        runtime._capabilities.stats.denied = runtime._capabilities.stats.denied + 1
        runtime.events.emit(runtime, 'capability:denied', {
            owner = owner,
            capability = capability
        }, 'warning', 'capability')
    end
    
    return hasCapability
end

-- Check if a capability pattern matches a capability (wildcard support)
-- Example: matchesWildcard('dispatch.*', 'dispatch.money') -> true
function Capability.matchesWildcard(pattern, capability)
    if pattern == capability then
        return true
    end
    
    -- Wildcard match
    local patternParts = {}
    for part in pattern:gmatch('[^%.]+') do
        table.insert(patternParts, part)
    end
    
    local capabilityParts = {}
    for part in capability:gmatch('[^%.]+') do
        table.insert(capabilityParts, part)
    end
    
    if #patternParts ~= #capabilityParts then
        return false
    end
    
    for i = 1, #patternParts do
        if patternParts[i] ~= '*' and patternParts[i] ~= capabilityParts[i] then
            return false
        end
    end
    
    return true
end

-- Check if an owner has any capability in a category
-- Example: checkCategory('economy_resource', 'dispatch') checks dispatch.* capability
function Capability.checkCategory(runtime, owner, category)
    if not runtime._capabilities.grants[owner] then
        return false
    end
    
    for capability in pairs(runtime._capabilities.grants[owner]) do
        if capability:sub(1, #category) == category then
            return true
        end
    end
    
    return false
end

-- Get all capabilities for an owner with metadata
function Capability.getOwnerCapabilities(runtime, owner)
    if not runtime._capabilities.grants[owner] then
        return {}
    end
    
    local capabilities = {}
    for capability, metadata in pairs(runtime._capabilities.grants[owner]) do
        table.insert(capabilities, {
            capability = capability,
            grantedBy = metadata.grantedBy,
            timestamp = metadata.timestamp,
            reason = metadata.reason
        })
    end
    
    return capabilities
end

-- Remove all capabilities for an owner (cleanup)
function Capability.removeOwner(runtime, owner)
    runtime._capabilities.grants[owner] = nil
end

-- Get capability statistics
function Capability.getStats(runtime)
    return runtime._capabilities.stats
end

-- Global registration (no return - fxmanifest load order determines availability)
