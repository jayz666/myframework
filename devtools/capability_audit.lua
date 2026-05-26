-- Runtime Devtools: Capability Audit
-- Authority tracing, denial telemetry
-- Demonstrates capability observability

-- Wait for Runtime to be initialized
CreateThread(function()
    while not Runtime or not Runtime.events do
        Wait(100)
    end

    -- Subscribe to capability events
    Runtime.events.onEvent(Runtime, 'capability:granted', function(event)
    local data = event.data
    print('[capability_audit] Capability granted')
    print('[capability_audit]   Owner:', data.owner)
    print('[capability_audit]   Capability:', data.capability)
    print('[capability_audit]   Granted By:', data.grantedBy)
    print('[capability_audit]   Reason:', data.reason)
end, 'capability_audit')

Runtime.events.onEvent(Runtime, 'capability:revoked', function(event)
    local data = event.data
    print('[capability_audit] Capability revoked')
    print('[capability_audit]   Owner:', data.owner)
    print('[capability_audit]   Capability:', data.capability)
    print('[capability_audit]   Revoked By:', data.revokedBy)
end, 'capability_audit')

Runtime.events.onEvent(Runtime, 'capability:denied', function(event)
    local data = event.data
    print('[capability_audit] *** CAPABILITY DENIED ***')
    print('[capability_audit]   Owner:', data.owner)
    print('[capability_audit]   Capability:', data.capability)
    print('[capability_audit]   Tick:', event.tick)
end, 'capability_audit')

Runtime.events.onEvent(Runtime, 'capability:checked', function(event)
    local data = event.data
    if data.result then
        print('[capability_audit] Capability checked: GRANTED')
        print('[capability_audit]   Owner:', data.owner)
        print('[capability_audit]   Capability:', data.capability)
        print('[capability_audit]   Matched:', data.matchedCapability)
    end
end, 'capability_audit')

end) -- End CreateThread

-- Command to show capability stats
RegisterCommand('runtime_caps', function(source, args, rawCommand)
    local stats = Runtime.getCapabilityStats()
    
    print('[capability_audit] === Capability Statistics ===')
    print('[capability_audit] Granted:', stats.granted)
    print('[capability_audit] Checked:', stats.checked)
    print('[capability_audit] Denied:', stats.denied)
    print('[capability_audit] Revoked:', stats.revoked)
    print('[capability_audit] =================================')
end, true)

-- Command to show capabilities for an owner
RegisterCommand('runtime_owner_caps', function(source, args, rawCommand)
    local owner = args[1] or tostring(source)
    local caps = Runtime.getOwnerCapabilities(owner)
    
    print('[capability_audit] === Capabilities for:', owner, '===')
    if #caps == 0 then
        print('[capability_audit] No capabilities granted')
    else
        for i, cap in ipairs(caps) do
            print(string.format('[capability_audit] [%d] %s', i, cap.capability))
            print(string.format('[capability_audit]     Granted By: %s', cap.grantedBy))
            print(string.format('[capability_audit]     Reason: %s', cap.reason))
        end
    end
    print('[capability_audit] ===================================')
end, true)

-- Command to show recent capability events
RegisterCommand('runtime_caplog', function(source, args, rawCommand)
    local count = tonumber(args[1]) or 20
    local history = Runtime.getEventHistoryByCategory('capability')
    local startIdx = math.max(1, #history - count + 1)
    
    print('[capability_audit] === Capability Event Log (Last ' .. count .. ') ===')
    for i = startIdx, #history do
        local evt = history[i]
        local line = string.format('[capability_audit] [Tick %d] %s', evt.tick, evt.name)
        
        if evt.data.owner then line = line .. ' | Owner: ' .. evt.data.owner end
        if evt.data.capability then line = line .. ' | Cap: ' .. evt.data.capability end
        if evt.data.grantedBy then line = line .. ' | By: ' .. evt.data.grantedBy end
        if evt.data.revokedBy then line = line .. ' | By: ' .. evt.data.revokedBy end
        
        print(line)
    end
    print('[capability_audit] ===========================================')
end, true)

-- Command to grant a capability (admin)
RegisterCommand('runtime_grant', function(source, args, rawCommand)
    if #args < 2 then
        print('[capability_audit] Usage: /runtime_grant [owner] [capability] [reason]')
        return
    end
    
    local owner = args[1]
    local capability = args[2]
    local reason = args[3] or 'Admin grant'
    
    Runtime.grantCapability(owner, capability, 'admin:' .. tostring(source), reason)
    print('[capability_audit] Granted:', capability, 'to', owner)
end, true)

-- Command to revoke a capability (admin)
RegisterCommand('runtime_revoke', function(source, args, rawCommand)
    if #args < 2 then
        print('[capability_audit] Usage: /runtime_revoke [owner] [capability]')
        return
    end
    
    local owner = args[1]
    local capability = args[2]
    
    Runtime.revokeCapability(owner, capability, 'admin:' .. tostring(source))
    print('[capability_audit] Revoked:', capability, 'from', owner)
end, true)

print('[devtools] Capability audit initialized')
print('[devtools] Commands: /runtime_caps, /runtime_owner_caps [owner], /runtime_caplog [count]')
print('[devtools] Admin: /runtime_grant [owner] [cap] [reason], /runtime_revoke [owner] [cap]')
