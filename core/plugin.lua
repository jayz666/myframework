-- Plugin SDK
-- Scoped orchestration capabilities for plugins
-- Prevents kernel internal access
-- Enforces capability-based authority
-- No direct state mutation
-- No direct networking

Plugin = {}

-- Plugin registry
local plugins = {}

-- Create scoped plugin API
function Plugin.create(runtime, pluginName)
    -- Check if plugin already exists
    if plugins[pluginName] then
        return plugins[pluginName]
    end
    
    -- Create scoped API
    local plugin = {
        name = pluginName,
        -- Scoped dispatch (with capability check)
        dispatch = function(action)
            -- Inject plugin name as resource
            action.resource = pluginName
            
            -- Runtime handles capability check automatically
            return runtime.dispatch(action)
        end,
        
        -- Scoped subscribe (with owner tracking)
        subscribe = function(path, callback)
            return runtime.subscribe(path, callback, pluginName)
        end,
        
        -- Scoped unsubscribe
        unsubscribe = function(id)
            return runtime.unsubscribe(id)
        end,
        
        -- Scoped transaction
        transaction = function(fn)
            return runtime.transaction(fn)
        end,
        
        -- Scoped scheduleImmediate
        scheduleImmediate = function(task)
            task.owner = pluginName
            return runtime.scheduleImmediate(task)
        end,
        
        -- Scoped scheduleDelayed
        scheduleDelayed = function(task, delay)
            task.owner = pluginName
            return runtime.scheduleDelayed(task, delay)
        end,
        
        -- Read-only state access (deep clone)
        getState = function()
            return runtime.getState()
        end,
        
        -- Read-only player state
        getPlayer = function(source)
            return runtime.getPlayer(source)
        end,
        
        -- Scoped replication subscribe
        replicationSubscribe = function(source, pathPattern)
            return runtime.replicationSubscribe(source, pathPattern)
        end,
        
        -- Scoped replication unsubscribe
        replicationUnsubscribe = function(source, pathPattern)
            return runtime.replicationUnsubscribe(source, pathPattern)
        end,
        
        -- Read-only replication stats
        getReplicationStats = function()
            return runtime.getReplicationStats()
        end,
        
        -- Read-only scheduler stats
        getSchedulerStats = function()
            return runtime.getSchedulerStats()
        end,
        
        -- Read-only event history
        getEventHistory = function()
            return runtime.getEventHistory()
        end,
        
        -- Read-only event stats
        getEventStats = function()
            return runtime.getEventStats()
        end,
        
        -- Read-only transaction history
        getTransactionHistory = function()
            return runtime.getTransactionHistory()
        end,
        
        -- Read-only capability stats
        getCapabilityStats = function()
            return runtime.getCapabilityStats()
        end,
        
        -- Check own capabilities
        checkCapability = function(capability)
            return runtime.checkCapability(pluginName, capability)
        end,
        
        -- Get own capabilities
        getCapabilities = function()
            return runtime.getOwnerCapabilities(pluginName)
        end
    }
    
    -- Register plugin
    plugins[pluginName] = plugin
    
    -- Emit plugin creation event
    runtime.events.emit(runtime, 'plugin:created', {
        plugin = pluginName,
        timestamp = os.time()
    }, 'info', 'runtime')
    
    return plugin
end

-- Remove plugin (cleanup)
function Plugin.remove(runtime, pluginName)
    -- Unsubscribe all plugin subscriptions
    runtime.offEventOwner(pluginName)
    
    -- Remove from registry
    plugins[pluginName] = nil
    
    -- Emit plugin removal event
    runtime.events.emit(runtime, 'plugin:removed', {
        plugin = pluginName,
        timestamp = os.time()
    }, 'info', 'runtime')
end

-- Get plugin info
function Plugin.getInfo(pluginName)
    return plugins[pluginName]
end

-- List all plugins
function Plugin.list()
    local pluginList = {}
    for name, plugin in pairs(plugins) do
        table.insert(pluginList, {
            name = name,
            timestamp = plugin.timestamp
        })
    end
    return pluginList
end

-- Global registration (no return - fxmanifest load order determines availability)
