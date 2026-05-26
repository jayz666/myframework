-- Path-based reactive subscriptions
-- Supports wildcards: players.*.money.cash

Subscription = {}

-- Initialize subscription registry with structured organization
function Subscription.init(runtime)
    runtime._subscriptions = {
        ids = {},
        paths = {}
    }
    runtime._subscriptionId = 0
end

-- Subscribe to a path
-- Returns subscription ID for unsubscribe
-- Example: Runtime.subscribe('players.*.money.cash', callback, owner)
function Subscription.subscribe(runtime, path, callback, owner)
    runtime._subscriptionId = runtime._subscriptionId + 1
    local id = runtime._subscriptionId
    
    local subscription = {
        id = id,
        path = path,
        callback = callback,
        owner = owner or 'unknown'
    }
    
    -- Store by ID
    runtime._subscriptions.ids[id] = subscription
    
    -- Store by path for optimization
    if not runtime._subscriptions.paths[path] then
        runtime._subscriptions.paths[path] = {}
    end
    table.insert(runtime._subscriptions.paths[path], id)
    
    return id
end

-- Unsubscribe by ID
function Subscription.unsubscribe(runtime, id)
    local sub = runtime._subscriptions.ids[id]
    if not sub then return end
    
    -- Remove from paths index
    local pathSubs = runtime._subscriptions.paths[sub.path]
    if pathSubs then
        for i, subId in ipairs(pathSubs) do
            if subId == id then
                table.remove(pathSubs, i)
                break
            end
        end
    end
    
    -- Remove from IDs
    runtime._subscriptions.ids[id] = nil
end

-- Notify subscribers about diffs
-- Callback receives: {path, value, old, metadata}
function Subscription.notify(runtime, diffs, metadata)
    for id, sub in pairs(runtime._subscriptions.ids) do
        for _, diff in ipairs(diffs) do
            if Utils.matchPath(sub.path, diff.path) then
                sub.callback({
                    path = diff.path,
                    value = diff.value,
                    old = diff.old,
                    metadata = metadata
                })
            end
        end
    end
end

-- Global registration (no return - fxmanifest load order determines availability)
