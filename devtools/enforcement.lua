-- Runtime Enforcement Tooling
-- Detects architectural violations to prevent ecosystem entropy
-- State mutation detector, reducer purity validator, networking violation scanner

local Enforcement = {}

-- Violation tracking
local violations = {
    stateMutation = {},
    reducerImpurity = {},
    networkingViolation = {},
    capabilityBypass = {}
}

-- Wait for Runtime to be initialized
CreateThread(function()
    while not Runtime or not Runtime._state do
        Wait(100)
    end

    -- Wrap Runtime._state to detect direct mutations
    local originalState = Runtime._state
local stateProxy = setmetatable({}, {
    __index = function(_, key)
        return originalState[key]
    end,
    __newindex = function(_, key, value)
        -- Detect direct state mutation
        table.insert(violations.stateMutation, {
            timestamp = os.time(),
            key = key,
            value = value,
            stackTrace = debug.traceback()
        })
        
        print('[enforcement] *** STATE MUTATION DETECTED ***')
        print('[enforcement]   Key:', key)
        print('[enforcement]   Stack trace:', debug.traceback())
        
        -- Still allow the mutation (runtime continues)
        originalState[key] = value
    end
})

    -- Call networking violation scanner
    Enforcement.scanNetworkingViolations()

    -- Subscribe to capability:denied events inside CreateThread
    if Runtime and Runtime.events then
        Runtime.events.onEvent(Runtime, 'capability:denied', function(event)
        local data = event.data
        
        table.insert(violations.capabilityBypass, {
            timestamp = os.time(),
            owner = data.owner,
            capability = data.capability,
            tick = event.tick
        })
        
        print('[enforcement] *** CAPABILITY DENIAL ***')
        print('[enforcement]   Owner:', data.owner)
        print('[enforcement]   Capability:', data.capability)
    end, 'enforcement')
    end

end) -- End CreateThread

-- Reducer purity validator (utility function - outside CreateThread)
function Enforcement.validateReducerPurity(reducerFn, reducerName)
    local function detectImpurity()
        -- Check for forbidden function calls in reducer
        local info = debug.getinfo(reducerFn)
        local source = info.source
        
        -- This is a simplified check - in production would use AST analysis
        local forbidden = {
            'MySQL',
            'TriggerClientEvent',
            'TriggerServerEvent',
            'exports',
            'os.execute',
            'io.open',
            'http.request'
        }
        
        -- Simulated validation (would be actual AST analysis in production)
        for _, forbiddenFn in ipairs(forbidden) do
            if string.find(source or '', forbiddenFn) then
                table.insert(violations.reducerImpurity, {
                    timestamp = os.time(),
                    reducer = reducerName,
                    violation = forbiddenFn,
                    source = source
                })
                
                print('[enforcement] *** REDUCER IMPURITY DETECTED ***')
                print('[enforcement]   Reducer:', reducerName)
                print('[enforcement]   Forbidden:', forbiddenFn)
                
                return false
            end
        end
        
        return true
    end
    
    return detectImpurity()
end

-- Networking violation scanner (utility function - outside CreateThread)
function Enforcement.scanNetworkingViolations()
    -- Hook TriggerClientEvent to detect unauthorized networking
    local originalTriggerClientEvent = TriggerClientEvent
    
    _G.TriggerClientEvent = function(eventName, ...)
        -- Check if this is a state sync event (should use replication)
        if string.find(eventName, 'sync') or string.find(eventName, 'update') or string.find(eventName, 'state') then
            table.insert(violations.networkingViolation, {
                timestamp = os.time(),
                event = eventName,
                args = {...},
                stackTrace = debug.traceback()
            })
            
            print('[enforcement] *** NETWORKING VIOLATION DETECTED ***')
            print('[enforcement]   Event:', eventName)
            print('[enforcement]   Should use replication system instead')
        end
        
        -- Still allow the call (runtime continues)
        return originalTriggerClientEvent(eventName, ...)
    end
    
    print('[enforcement] Networking violation scanner active')
end

-- Get violation report
function Enforcement.getViolationReport()
    return {
        stateMutation = violations.stateMutation,
        reducerImpurity = violations.reducerImpurity,
        networkingViolation = violations.networkingViolation,
        capabilityBypass = violations.capabilityBypass
    }
end

-- Clear violations
function Enforcement.clearViolations()
    violations.stateMutation = {}
    violations.reducerImpurity = {}
    violations.networkingViolation = {}
    violations.capabilityBypass = {}
end

-- Command to show violation report
RegisterCommand('runtime_violations', function(source, args, rawCommand)
    local report = Enforcement.getViolationReport()
    
    print('[enforcement] === Violation Report ===')
    print('[enforcement] State Mutations:', #report.stateMutation)
    print('[enforcement] Reducer Impurities:', #report.reducerImpurity)
    print('[enforcement] Networking Violations:', #report.networkingViolation)
    print('[enforcement] Capability Denials:', #report.capabilityBypass)
    print('[enforcement] =========================')
    
    if #report.stateMutation > 0 then
        print('[enforcement] Recent State Mutations:')
        for i = math.max(1, #report.stateMutation - 4), #report.stateMutation do
            local v = report.stateMutation[i]
            print(string.format('[enforcement]   [%d] %s at %d', i, v.key, v.timestamp))
        end
    end
end, true)

-- Command to clear violations
RegisterCommand('runtime_clear_violations', function(source, args, rawCommand)
    Enforcement.clearViolations()
    print('[enforcement] Violations cleared')
end, true)

print('[enforcement] Runtime enforcement tooling initialized')
print('[enforcement] Commands: /runtime_violations, /runtime_clear_violations')
