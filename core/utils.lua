-- PURE path utilities for runtime state manipulation
-- No side effects, no framework logic

Utils = {}

-- Split dot-notation path into keys
-- Example: splitPath('players.1.money.cash') -> {'players', '1', 'money', 'cash'}
function Utils.splitPath(path)
    if not path then return {} end
    
    local keys = {}
    for key in path:gmatch('[^%.]+') do
        keys[#keys + 1] = key
    end
    
    return keys
end

-- Get value from object using dot-notation path
-- Example: getPath(obj, 'players.1.money.cash')
function Utils.getPath(obj, path)
    if not obj or not path then return nil end
    
    local keys = Utils.splitPath(path)
    local current = obj
    
    for _, key in ipairs(keys) do
        if type(current) == 'table' then
            current = current[key]
        else
            return nil
        end
    end
    
    return current
end

-- Set value in object using dot-notation path
-- Creates intermediate tables as needed
-- Example: setPath(obj, 'players.1.money.cash', 500)
function Utils.setPath(obj, path, value)
    if not obj or not path then return false end
    
    local keys = Utils.splitPath(path)
    local current = obj
    
    for i = 1, #keys - 1 do
        local key = keys[i]
        
        -- Type protection: don't overwrite non-table values
        if current[key] ~= nil and type(current[key]) ~= 'table' then
            return false
        end
        
        if current[key] == nil then
            current[key] = {}
        end
        
        current = current[key]
    end
    
    current[keys[#keys]] = value
    return true
end

-- Apply array of diffs to state
-- Example: applyDiffs(state, {{path = 'players.1.money.cash', value = 500}})
function Utils.applyDiffs(state, diffs)
    if not state or not diffs then return false end
    
    for _, diff in ipairs(diffs) do
        Utils.setPath(state, diff.path, diff.value)
    end
    
    return true
end

-- Deep clone an object
function Utils.deepClone(obj)
    if type(obj) ~= 'table' then return obj end
    
    local clone = {}
    for key, value in pairs(obj) do
        clone[key] = Utils.deepClone(value)
    end
    
    return clone
end

-- Shallow copy an object
function Utils.shallowCopy(obj)
    if type(obj) ~= 'table' then return obj end
    
    local copy = {}
    for key, value in pairs(obj) do
        copy[key] = value
    end
    
    return copy
end

-- Check if value is a table
function Utils.isTable(value)
    return type(value) == 'table'
end

-- Check if path matches pattern (supports wildcards)
-- Canonical matcher used by subscriptions, replication, permissions
-- Example: matchPath('players.*.money.cash', 'players.1.money.cash') -> true
function Utils.matchPath(pattern, path)
    -- Exact match
    if pattern == path then return true end
    
    -- Wildcard match
    local patternParts = Utils.splitPath(pattern)
    local pathParts = Utils.splitPath(path)
    
    if #patternParts ~= #pathParts then return false end
    
    for i = 1, #patternParts do
        if patternParts[i] ~= '*' and patternParts[i] ~= pathParts[i] then
            return false
        end
    end
    
    return true
end

-- Global registration (no return - fxmanifest load order determines availability)
