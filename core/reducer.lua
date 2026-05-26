-- Domain-separated reducer registry
-- Reducers are PURE functions that return diffs, not mutate state
-- Reducer signature: reducer(context, state, action) -> diffs

Reducer = {}

-- Initialize reducer registry with domain separation
function Reducer.init(runtime)
    runtime.reducers = {}
end

-- Register a reducer for an action type within a domain
-- Example: Runtime.registerReducer('economy', 'money:add', function(context, state, action) ... end)
function Reducer.register(runtime, domain, actionType, reducerFn)
    -- Initialize domain if not exists
    if not runtime.reducers[domain] then
        runtime.reducers[domain] = {}
    end
    
    -- Duplicate registration protection
    if runtime.reducers[domain][actionType] then
        error(string.format('Reducer already registered: %s.%s', domain, actionType))
    end
    
    -- Store reducer with metadata
    runtime.reducers[domain][actionType] = {
        fn = reducerFn,
        domain = domain,
        action = actionType
    }
end

-- Check if reducer exists
function Reducer.exists(runtime, domain, actionType)
    if not runtime.reducers[domain] then
        return false
    end
    return runtime.reducers[domain][actionType] ~= nil
end

-- Get reducer for action type
function Reducer.get(runtime, domain, actionType)
    if not Reducer.exists(runtime, domain, actionType) then
        return nil
    end
    return runtime.reducers[domain][actionType]
end

-- Validate action structure
function Reducer.validateAction(action)
    if not action then
        return false, 'Action is nil'
    end
    
    if not action.type or type(action.type) ~= 'string' then
        return false, 'Action must have a string type field'
    end
    
    return true, nil
end

-- Global registration (no return - fxmanifest load order determines availability)
