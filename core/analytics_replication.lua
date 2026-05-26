-- Replication Analytics
-- Observer-only infrastructure for replication topology
-- Tracks active replication routes, replication density, ownership migration frequency, buffer growth, flush pressure, topology hotzones
-- Analytics NEVER mutate state - pure telemetry consumers

ReplicationAnalytics = {}

-- Analytics data storage
local data = {
    activeRoutes = {},           -- Active replication subscriptions per client
    replicationDensity = {},    -- Replication frequency per path
    ownershipMigration = {},    -- Ownership transfer tracking
    bufferGrowth = {},          -- Replication buffer size over time
    flushPressure = {},         -- Flush timing and batch sizes
    topologyHotzones = {},      -- High-frequency replication paths
    bandwidthTopology = {}      -- Replication bandwidth per client
}

-- Initialize replication analytics
function ReplicationAnalytics.init(runtime)
    runtime._replicationAnalytics = data
    
    -- Subscribe to replication queue events
    runtime.events.onEvent(runtime, 'replication:queue', function(event)
        local source = event.data.source
        local path = event.data.diff.path
        local tick = event.tick
        
        -- Track active routes
        if not data.activeRoutes[source] then
            data.activeRoutes[source] = {
                paths = {},
                lastSeen = tick
            }
        end
        data.activeRoutes[source].lastSeen = tick
        data.activeRoutes[source].paths[path] = (data.activeRoutes[source].paths[path] or 0) + 1
        
        -- Track replication density
        if not data.replicationDensity[path] then
            data.replicationDensity[path] = 0
        end
        data.replicationDensity[path] = data.replicationDensity[path] + 1
        
        -- Track topology hotzones
        if data.replicationDensity[path] > 100 then
            if not data.topologyHotzones[path] then
                data.topologyHotzones[path] = {
                    detectedAt = tick,
                    peakDensity = data.replicationDensity[path]
                }
            else
                data.topologyHotzones[path].peakDensity = math.max(
                    data.topologyHotzones[path].peakDensity,
                    data.replicationDensity[path]
                )
            end
        end
    end, 'replication_analytics')
    
    -- Subscribe to replication flush events
    runtime.events.onEvent(runtime, 'scheduler:flush', function(event)
        local source = event.data.source
        local batchSize = event.data.batchSize
        local tick = event.tick
        
        -- Track flush pressure
        if not data.flushPressure[tick] then
            data.flushPressure[tick] = {}
        end
        data.flushPressure[tick][source] = {
            batchSize = batchSize,
            timestamp = tick
        }
        
        -- Track buffer growth
        if not data.bufferGrowth[source] then
            data.bufferGrowth[source] = {}
        end
        data.bufferGrowth[source][tick] = batchSize
    end, 'replication_analytics')
    
    -- Subscribe to ownership migration events
    runtime.events.onEvent(runtime, 'entity:ownership:transfer', function(event)
        local from = event.data.from
        local to = event.data.to
        local tick = event.tick
        
        if not data.ownershipMigration[tick] then
            data.ownershipMigration[tick] = {}
        end
        table.insert(data.ownershipMigration[tick], {
            from = from,
            to = to,
            entityId = event.data.entityId
        })
    end, 'replication_analytics')
    
    -- Subscribe to player drop events for route cleanup
    runtime.events.onEvent(runtime, 'player:dropped', function(event)
        local source = event.data.source
        local tick = event.tick
        
        -- Mark route as inactive
        if data.activeRoutes[source] then
            data.activeRoutes[source].inactive = true
            data.activeRoutes[source].droppedAt = tick
        end
    end, 'replication_analytics')
end

-- Get active replication routes
function ReplicationAnalytics.getActiveRoutes(runtime)
    local active = {}
    for source, routeData in pairs(data.activeRoutes) do
        if not routeData.inactive then
            active[source] = routeData
        end
    end
    return active
end

-- Get replication density
function ReplicationAnalytics.getReplicationDensity(runtime)
    return data.replicationDensity
end

-- Get ownership migration history
function ReplicationAnalytics.getOwnershipMigration(runtime)
    return data.ownershipMigration
end

-- Get buffer growth data
function ReplicationAnalytics.getBufferGrowth(runtime)
    return data.bufferGrowth
end

-- Get flush pressure
function ReplicationAnalytics.getFlushPressure(runtime)
    return data.flushPressure
end

-- Get topology hotzones
function ReplicationAnalytics.getTopologyHotzones(runtime)
    return data.topologyHotzones
end

-- Get bandwidth topology
function ReplicationAnalytics.getBandwidthTopology(runtime)
    -- Calculate bandwidth per client based on buffer growth
    local bandwidth = {}
    for source, history in pairs(data.bufferGrowth) do
        local total = 0
        local count = 0
        for tick, size in pairs(history) do
            total = total + size
            count = count + 1
        end
        if count > 0 then
            bandwidth[source] = {
                averageBatchSize = total / count,
                totalReplicated = total,
                active = not data.activeRoutes[source].inactive
            }
        end
    end
    return bandwidth
end

-- Calculate replication health metrics
function ReplicationAnalytics.getHealthMetrics(runtime)
    local activeRoutes = ReplicationAnalytics.getActiveRoutes(runtime)
    local hotzones = ReplicationAnalytics.getTopologyHotzones(runtime)
    local bandwidth = ReplicationAnalytics.getBandwidthTopology(runtime)
    
    local activeClientCount = 0
    for _ in pairs(activeRoutes) do
        activeClientCount = activeClientCount + 1
    end
    
    local hotzoneCount = 0
    for _ in pairs(hotzones) do
        hotzoneCount = hotzoneCount + 1
    end
    
    return {
        activeClients = activeClientCount,
        hotzoneCount = hotzoneCount,
        bandwidthTopology = bandwidth,
        health = hotzoneCount < 10 and 'healthy' or 'degraded'
    }
end

-- Export analytics functions to Runtime
function ReplicationAnalytics.exportAPI(runtime)
    runtime.getReplicationAnalytics = function()
        return ReplicationAnalytics.getHealthMetrics(runtime)
    end
    
    runtime.getReplicationRoutes = function()
        return ReplicationAnalytics.getActiveRoutes(runtime)
    end
    
    runtime.getReplicationHotzones = function()
        return ReplicationAnalytics.getTopologyHotzones(runtime)
    end
    
    runtime.getReplicationBandwidth = function()
        return ReplicationAnalytics.getBandwidthTopology(runtime)
    end
end
