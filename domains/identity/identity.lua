-- Identity domain reducer
-- PURE reducer - no DB calls, no networking, no side effects
-- Returns diffs only - state mutations handled centrally

Identity = {}

-- Create session reducer
-- Action: {source, type = 'identity:createSession', name, identifiers}
function Identity.createSession(context, state, action)
    local source = action.source
    
    -- Return diffs for session creation
    return {
        {
            path = 'sessions.' .. source,
            value = {
                source = source,
                name = action.name or 'Unknown',
                identifiers = action.identifiers or {},
                connectedAt = os.time(),
                lastSeen = os.time(),
                status = 'active'
            }
        }
    }
end

-- Update session reducer
-- Action: {source, type = 'identity:updateSession', updates}
function Identity.updateSession(context, state, action)
    local source = action.source
    local session = state.sessions[source]
    
    if not session then
        return nil -- Session doesn't exist
    end
    
    -- Merge updates into session
    local updatedSession = table.clone(session)
    for key, value in pairs(action.updates) do
        updatedSession[key] = value
    end
    updatedSession.lastSeen = os.time()
    
    return {
        {
            path = 'sessions.' .. source,
            value = updatedSession
        }
    }
end

-- Delete session reducer
-- Action: {source, type = 'identity:deleteSession'}
function Identity.deleteSession(context, state, action)
    local source = action.source
    
    return {
        {
            path = 'sessions.' .. source,
            value = nil
        }
    }
end

-- Set session status reducer
-- Action: {source, type = 'identity:setStatus', status}
function Identity.setStatus(context, state, action)
    local source = action.source
    local session = state.sessions[source]
    
    if not session then
        return nil
    end
    
    local updatedSession = table.clone(session)
    updatedSession.status = action.status
    updatedSession.lastSeen = os.time()
    
    return {
        {
            path = 'sessions.' .. source,
            value = updatedSession
        }
    }
end

-- Hydrate session from persistence data
-- Action: {source, type = 'identity:hydrateSession', data}
function Identity.hydrateSession(context, state, action)
    local source = action.source
    local session = state.sessions[source]
    
    if not session then
        return nil
    end
    
    -- Merge hydration data into session
    local hydratedSession = table.clone(session)
    for key, value in pairs(action.data) do
        hydratedSession[key] = value
    end
    hydratedSession.hydratedAt = os.time()
    
    return {
        {
            path = 'sessions.' .. source,
            value = hydratedSession
        }
    }
end

return Identity
