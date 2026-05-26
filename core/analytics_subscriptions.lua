-- Subscription Analytics
-- Observer-only infrastructure for subscription fanout analysis
-- Tracks fanout depth, recursive chains, amplification loops, hot subscriptions, observer pressure
-- Analytics NEVER mutate state - pure telemetry consumers

SubscriptionAnalytics = {}

-- Analytics data storage
local data = {
    fanoutDepth = {},            -- Subscription depth per path
    recursiveChains = {},        -- Recursive dispatch chain tracking
    amplificationLoops = {},     -- Amplification loop detection
    hotSubscriptions = {},      -- High-frequency subscriptions
    observerPressure = {},       -- Observer load per path
    topologyExplosions = {},     -- Subscription explosion detection
    orchestrationCascades = {}  -- Cascading dispatch tracking
}

-- Initialize subscription analytics
function SubscriptionAnalytics.init(runtime)
    runtime._subscriptionAnalytics = data
    
    -- Subscribe to subscription creation events
    runtime.events.onEvent(runtime, 'subscription:create', function(event)
        local path = event.data.path
        local owner = event.data.owner
        local tick = event.tick
        
        -- Track fanout depth
        if not data.fanoutDepth[path] then
            data.fanoutDepth[path] = 0
        end
        data.fanoutDepth[path] = data.fanoutDepth[path] + 1
        
        -- Track observer pressure
        if not data.observerPressure[path] then
            data.observerPressure[path] = 0
        end
        data.observerPressure[path] = data.observerPressure[path] + 1
        
        -- Detect topology explosions
        if data.fanoutDepth[path] > 100 then
            if not data.topologyExplosions[path] then
                data.topologyExplosions[path] = {
                    detectedAt = tick,
                    peakFanout = data.fanoutDepth[path]
                }
            else
                data.topologyExplosions[path].peakFanout = math.max(
                    data.topologyExplosions[path].peakFanout,
                    data.fanoutDepth[path]
                )
            end
        end
        
        -- Track hot subscriptions
        if data.observerPressure[path] > 50 then
            if not data.hotSubscriptions[path] then
                data.hotSubscriptions[path] = {
                    detectedAt = tick,
                    pressure = data.observerPressure[path]
                }
            else
                data.hotSubscriptions[path].pressure = data.observerPressure[path]
            end
        end
    end, 'subscription_analytics')
    
    -- Subscribe to subscription removal events
    runtime.events.onEvent(runtime, 'subscription:remove', function(event)
        local path = event.data.path
        local tick = event.tick
        
        if data.fanoutDepth[path] then
            data.fanoutDepth[path] = math.max(0, data.fanoutDepth[path] - 1)
        end
        
        if data.observerPressure[path] then
            data.observerPressure[path] = math.max(0, data.observerPressure[path] - 1)
        end
    end, 'subscription_analytics')
    
    -- Subscribe to dispatch events for recursive chain tracking
    runtime.events.onEvent(runtime, 'dispatch:begin', function(event)
        local actionType = event.data.action.type
        local tick = event.tick
        
        -- Track recursive chains (same action type in rapid succession)
        if not data.recursiveChains[tick] then
            data.recursiveChains[tick] = {}
        end
        
        if not data.recursiveChains[tick][actionType] then
            data.recursiveChains[tick][actionType] = 0
        end
        data.recursiveChains[tick][actionType] = data.recursiveChains[tick][actionType] + 1
        
        -- Detect amplification loops
        if data.recursiveChains[tick][actionType] > 10 then
            if not data.amplificationLoops[actionType] then
                data.amplificationLoops[actionType] = {
                    detectedAt = tick,
                    peakAmplification = data.recursiveChains[tick][actionType]
                }
            else
                data.amplificationLoops[actionType].peakAmplification = math.max(
                    data.amplificationLoops[actionType].peakAmplification,
                    data.recursiveChains[tick][actionType]
                )
            end
        end
    end, 'subscription_analytics')
    
    -- Subscribe to cascade events
    runtime.events.onEvent(runtime, 'dispatch:cascade', function(event)
        local tick = event.tick
        local depth = event.data.depth or 0
        
        if not data.orchestrationCascades[tick] then
            data.orchestrationCascades[tick] = {
                maxDepth = depth,
                cascadeCount = 1
            }
        else
            data.orchestrationCascades[tick].maxDepth = math.max(
                data.orchestrationCascades[tick].maxDepth,
                depth
            )
            data.orchestrationCascades[tick].cascadeCount = data.orchestrationCascades[tick].cascadeCount + 1
        end
    end, 'subscription_analytics')
end

-- Get fanout depth
function SubscriptionAnalytics.getFanoutDepth(runtime)
    return data.fanoutDepth
end

-- Get recursive chains
function SubscriptionAnalytics.getRecursiveChains(runtime)
    return data.recursiveChains
end

-- Get amplification loops
function SubscriptionAnalytics.getAmplificationLoops(runtime)
    return data.amplificationLoops
end

-- Get hot subscriptions
function SubscriptionAnalytics.getHotSubscriptions(runtime)
    return data.hotSubscriptions
end

-- Get observer pressure
function SubscriptionAnalytics.getObserverPressure(runtime)
    return data.observerPressure
end

-- Get topology explosions
function SubscriptionAnalytics.getTopologyExplosions(runtime)
    return data.topologyExplosions
end

-- Get orchestration cascades
function SubscriptionAnalytics.getOrchestrationCascades(runtime)
    return data.orchestrationCascades
end

-- Calculate subscription health metrics
function SubscriptionAnalytics.getHealthMetrics(runtime)
    local explosionCount = 0
    for _ in pairs(data.topologyExplosions) do
        explosionCount = explosionCount + 1
    end
    
    local loopCount = 0
    for _ in pairs(data.amplificationLoops) do
        loopCount = loopCount + 1
    end
    
    local hotSubscriptionCount = 0
    for _ in pairs(data.hotSubscriptions) do
        hotSubscriptionCount = hotSubscriptionCount + 1
    end
    
    return {
        topologyExplosions = explosionCount,
        amplificationLoops = loopCount,
        hotSubscriptions = hotSubscriptionCount,
        health = explosionCount < 5 and loopCount < 3 and 'healthy' or 'degraded'
    }
end

-- Export analytics functions to Runtime
function SubscriptionAnalytics.exportAPI(runtime)
    runtime.getSubscriptionAnalytics = function()
        return SubscriptionAnalytics.getHealthMetrics(runtime)
    end
    
    runtime.getSubscriptionFanout = function()
        return SubscriptionAnalytics.getFanoutDepth(runtime)
    end
    
    runtime.getSubscriptionHotzones = function()
        return SubscriptionAnalytics.getHotSubscriptions(runtime)
    end
    
    runtime.getSubscriptionCascades = function()
        return SubscriptionAnalytics.getOrchestrationCascades(runtime)
    end
end
