-- Entity domain reducer
-- PURE reducer - no DB calls, no networking, no side effects
-- Returns diffs only - state mutations handled centrally
-- Runtime-native state actors, not mutable GTA wrappers

Entities = {}

-- Create entity reducer
-- Action: {type = 'entities:create', entityType, position, rotation, metadata}
function Entities.create(context, state, action)
    local entityId = action.entityId or (state.runtime.entityId or 0) + 1
    
    return {
        {
            path = 'entities.' .. entityId,
            value = {
                id = entityId,
                type = action.entityType,
                position = action.position or {x = 0, y = 0, z = 0},
                rotation = action.rotation or {x = 0, y = 0, z = 0},
                metadata = action.metadata or {},
                createdAt = os.time(),
                lastSeen = os.time(),
                status = 'active'
            }
        },
        {
            path = 'runtime.entityId',
            value = entityId
        }
    }
end

-- Update entity reducer
-- Action: {type = 'entities:update', entityId, updates}
function Entities.update(context, state, action)
    local entityId = action.entityId
    local entity = state.entities[entityId]
    
    if not entity then
        return nil
    end
    
    local updatedEntity = table.clone(entity)
    for key, value in pairs(action.updates) do
        updatedEntity[key] = value
    end
    updatedEntity.lastSeen = os.time()
    
    return {
        {
            path = 'entities.' .. entityId,
            value = updatedEntity
        }
    }
end

-- Delete entity reducer
-- Action: {type = 'entities:delete', entityId}
function Entities.delete(context, state, action)
    local entityId = action.entityId
    
    return {
        {
            path = 'entities.' .. entityId,
            value = nil
        }
    }
end

-- Set entity status reducer
-- Action: {type = 'entities:setStatus', entityId, status}
function Entities.setStatus(context, state, action)
    local entityId = action.entityId
    local entity = state.entities[entityId]
    
    if not entity then
        return nil
    end
    
    local updatedEntity = table.clone(entity)
    updatedEntity.status = action.status
    updatedEntity.lastSeen = os.time()
    
    return {
        {
            path = 'entities.' .. entityId,
            value = updatedEntity
        }
    }
end

-- Move entity reducer
-- Action: {type = 'entities:move', entityId, position, rotation}
function Entities.move(context, state, action)
    local entityId = action.entityId
    local entity = state.entities[entityId]
    
    if not entity then
        return nil
    end
    
    local updatedEntity = table.clone(entity)
    updatedEntity.position = action.position or entity.position
    updatedEntity.rotation = action.rotation or entity.rotation
    updatedEntity.lastSeen = os.time()
    
    return {
        {
            path = 'entities.' .. entityId,
            value = updatedEntity
        }
    }
end

-- Transfer entity ownership reducer
-- Action: {type = 'entities:transferOwnership', entityId, newOwner}
function Entities.transferOwnership(context, state, action)
    local entityId = action.entityId
    local entity = state.entities[entityId]
    
    if not entity then
        return nil
    end
    
    local updatedEntity = table.clone(entity)
    updatedEntity.owner = action.newOwner
    updatedEntity.lastSeen = os.time()
    
    return {
        {
            path = 'entities.' .. entityId,
            value = updatedEntity
        }
    }
end

return Entities
