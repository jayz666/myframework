-- Action dispatch pipeline
-- Only: validate → locate → execute → apply diffs → emit event
-- Returns structured results, never errors directly

Dispatcher = {}

-- Parse action type into domain and action
-- Example: 'money:add' -> domain='money', action='add'
local function parseActionType(actionType)
    local separator = actionType:find(':')
    if separator then
        return actionType:sub(1, separator - 1), actionType:sub(separator + 1)
    end
    return nil, actionType
end

-- Dispatch an action through the runtime
-- Example: Runtime.dispatch({source = 1, type = 'money:add', amount = 500})
function Dispatcher.dispatch(runtime, action)
    -- Emit dispatch:begin event
    runtime.events.emit(runtime, 'dispatch:begin', {action = action}, 'info', 'dispatch')
    
    -- 1. Validate action
    local valid, err = runtime.reducer.validateAction(action)
    if not valid then
        runtime.events.emit(runtime, 'dispatch:error', {action = action, error = err}, 'error', 'dispatch')
        return false, {
            code = 'INVALID_ACTION',
            message = err
        }
    end
    
    -- Parse action type to extract domain
    local domain, actionName = parseActionType(action.type)
    if not domain then
        runtime.events.emit(runtime, 'dispatch:error', {action = action, error = 'Invalid action type'}, 'error', 'dispatch')
        return false, {
            code = 'INVALID_ACTION_TYPE',
            message = 'Action type must be in format: domain:action'
        }
    end
    
    -- Check capability for dispatch authority
    local owner = action.resource or tostring(action.source or 'unknown')
    local requiredCapability = 'dispatch.' .. domain
    if not runtime.capability.check(runtime, owner, requiredCapability) then
        runtime.events.emit(runtime, 'dispatch:error', {
            action = action,
            error = 'Capability denied',
            owner = owner,
            requiredCapability = requiredCapability
        }, 'error', 'dispatch')
        return false, {
            code = 'CAPABILITY_DENIED',
            message = string.format('Capability denied: %s required for dispatch.%s', requiredCapability, domain)
        }
    end
    
    -- Create action metadata (deterministic ID)
    runtime.state.runtime.actionId = (runtime.state.runtime.actionId or 0) + 1
    local metadata = {
        id = runtime.state.runtime.actionId,
        timestamp = os.time(),
        source = action.source,
        domain = domain,
        type = action.type
    }
    
    -- 2. Locate reducer
    local reducer = runtime.reducer.get(runtime, domain, actionName)
    
    if not reducer then
        runtime.events.emit(runtime, 'dispatch:error', {action = action, metadata = metadata, error = 'No reducer found'}, 'error', 'dispatch')
        return false, {
            code = 'NO_REDUCER',
            message = string.format('No reducer for action: %s.%s', domain, actionName)
        }
    end
    
    -- 3. Execute reducer with minimal context
    local context = {
        metadata = metadata
    }
    
    local result = reducer.fn(context, runtime.state, action)
    
    -- 4. Capture old values and apply diffs centrally
    local diffs = result and result.diffs or result
    if diffs then
        -- Capture old values before applying diffs
        for _, diff in ipairs(diffs) do
            diff.old = runtime.utils.getPath(runtime.state, diff.path)
        end
        
        -- Apply diffs
        runtime.utils.applyDiffs(runtime.state, diffs)
        runtime.state.runtime.version = runtime.state.runtime.version + 1
        
        -- Check if transaction is active
        if runtime.transaction.isActive(runtime) then
            -- Record diffs for rollback
            for _, diff in ipairs(diffs) do
                runtime.transaction.recordDiff(runtime, diff)
            end
            
            -- Buffer notifications (don't execute until commit)
            runtime.transaction.queueNotification(runtime, function()
                runtime.subscription.notify(runtime, diffs, metadata)
            end)
            
            -- Buffer replication (don't queue until commit)
            for _, diff in ipairs(diffs) do
                runtime.transaction.queueReplication(runtime, diff, metadata)
            end
        else
            -- 5. Queue subscription notifications for deferred execution
            runtime.scheduler.queueImmediate(runtime, {
                type = 'subscription',
                owner = 'dispatcher',
                fn = function()
                    runtime.subscription.notify(runtime, diffs, metadata)
                end
            })
        end
    end
    
    -- Emit dispatch:complete event
    runtime.events.emit(runtime, 'dispatch:complete', {action = action, metadata = metadata, result = result, diffs = diffs}, 'info', 'dispatch')
    
    return true, {
        metadata = metadata,
        result = result
    }
end

-- Global registration (no return - fxmanifest load order determines availability)
