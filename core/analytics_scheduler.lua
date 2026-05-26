-- Scheduler Analytics
-- Observer-only infrastructure for scheduler physiology
-- Tracks queue depth, tick duration, starvation events, delayed queue growth, task execution distribution, burst recovery timing
-- Analytics NEVER mutate state - pure telemetry consumers

SchedulerAnalytics = {}

-- Analytics data storage
local data = {
    queueDepthHistory = {},      -- Queue size over time
    tickDuration = {},           -- Tick execution time
    starvationEvents = {},       -- Delayed task starvation detection
    delayedQueueGrowth = {},     -- Delayed queue growth rate
    taskExecutionDistribution = {}, -- Task type distribution
    burstRecoveryTiming = {},    -- Post-burst recovery metrics
    amplificationWaves = {},      -- Dispatch amplification tracking
    pressurePropagation = {}     -- How pressure spreads through queues
}

-- Initialize scheduler analytics
function SchedulerAnalytics.init(runtime)
    runtime._schedulerAnalytics = data
    
    -- Subscribe to scheduler tick events
    runtime.events.onEvent(runtime, 'scheduler:tick', function(event)
        local tick = event.tick
        local stats = runtime.scheduler.getStats(runtime)
        
        -- Track queue depth
        data.queueDepthHistory[tick] = {
            immediate = stats.immediateQueueSize or 0,
            delayed = stats.delayedQueueSize or 0,
            total = (stats.immediateQueueSize or 0) + (stats.delayedQueueSize or 0)
        }
        
        -- Track tick duration (if available from event)
        if event.data and event.data.duration then
            data.tickDuration[tick] = event.data.duration
        end
        
        -- Track delayed queue growth rate
        if tick > 1 then
            local prevDelayed = data.queueDepthHistory[tick - 1].delayed
            local currentDelayed = data.queueDepthHistory[tick].delayed
            data.delayedQueueGrowth[tick] = currentDelayed - prevDelayed
        end
    end, 'scheduler_analytics')
    
    -- Subscribe to dispatch events for amplification tracking
    runtime.events.onEvent(runtime, 'dispatch:begin', function(event)
        local tick = event.tick
        if not data.amplificationWaves[tick] then
            data.amplificationWaves[tick] = 0
        end
        data.amplificationWaves[tick] = data.amplificationWaves[tick] + 1
    end, 'scheduler_analytics')
    
    -- Subscribe to task execution events
    runtime.events.onEvent(runtime, 'scheduler:task:execute', function(event)
        local tick = event.tick
        local taskType = event.data.type or 'unknown'
        
        if not data.taskExecutionDistribution[tick] then
            data.taskExecutionDistribution[tick] = {}
        end
        if not data.taskExecutionDistribution[tick][taskType] then
            data.taskExecutionDistribution[tick][taskType] = 0
        end
        data.taskExecutionDistribution[tick][taskType] = data.taskExecutionDistribution[tick][taskType] + 1
    end, 'scheduler_analytics')
    
    -- Subscribe to delayed task events for starvation detection
    runtime.events.onEvent(runtime, 'scheduler:delayed:execute', function(event)
        local tick = event.tick
        local delay = event.data.delay or 0
        
        -- Detect starvation (tasks delayed longer than expected)
        if delay > 1000 then -- 1 second threshold
            if not data.starvationEvents[tick] then
                data.starvationEvents[tick] = {}
            end
            table.insert(data.starvationEvents[tick], {
                taskId = event.data.taskId,
                delay = delay,
                severity = delay > 5000 and 'critical' or 'warning'
            })
        end
    end, 'scheduler_analytics')
    
    -- Subscribe to burst events for recovery timing
    runtime.events.onEvent(runtime, 'scheduler:burst:end', function(event)
        local tick = event.tick
        local burstStart = event.data.startTick
        
        data.burstRecoveryTiming[tick] = {
            burstStart = burstStart,
            burstEnd = tick,
            duration = tick - burstStart,
            queueDepthBefore = event.data.queueDepthBefore,
            queueDepthAfter = event.data.queueDepthAfter,
            recoveryTime = event.data.recoveryTime
        }
    end, 'scheduler_analytics')
end

-- Get queue depth history
function SchedulerAnalytics.getQueueDepthHistory(runtime)
    return data.queueDepthHistory
end

-- Get tick duration history
function SchedulerAnalytics.getTickDuration(runtime)
    return data.tickDuration
end

-- Get starvation events
function SchedulerAnalytics.getStarvationEvents(runtime)
    return data.starvationEvents
end

-- Get delayed queue growth rate
function SchedulerAnalytics.getDelayedQueueGrowth(runtime)
    return data.delayedQueueGrowth
end

-- Get task execution distribution
function SchedulerAnalytics.getTaskExecutionDistribution(runtime)
    return data.taskExecutionDistribution
end

-- Get burst recovery timing
function SchedulerAnalytics.getBurstRecoveryTiming(runtime)
    return data.burstRecoveryTiming
end

-- Get amplification waves
function SchedulerAnalytics.getAmplificationWaves(runtime)
    return data.amplificationWaves
end

-- Get pressure propagation data
function SchedulerAnalytics.getPressurePropagation(runtime)
    return data.pressurePropagation
end

-- Calculate scheduler health metrics
function SchedulerAnalytics.getHealthMetrics(runtime)
    local currentTick = runtime.scheduler.getTick(runtime)
    local stats = runtime.scheduler.getStats(runtime)
    
    -- Calculate average queue depth over last 100 ticks
    local avgQueueDepth = 0
    local sampleCount = 0
    for i = math.max(1, currentTick - 99), currentTick do
        if data.queueDepthHistory[i] then
            avgQueueDepth = avgQueueDepth + data.queueDepthHistory[i].total
            sampleCount = sampleCount + 1
        end
    end
    if sampleCount > 0 then
        avgQueueDepth = avgQueueDepth / sampleCount
    end
    
    -- Count starvation events in last 100 ticks
    local starvationCount = 0
    for i = math.max(1, currentTick - 99), currentTick do
        if data.starvationEvents[i] then
            starvationCount = starvationCount + #data.starvationEvents[i]
        end
    end
    
    -- Calculate amplification rate
    local amplificationRate = 0
    for i = math.max(1, currentTick - 9), currentTick do
        if data.amplificationWaves[i] then
            amplificationRate = amplificationRate + data.amplificationWaves[i]
        end
    end
    amplificationRate = amplificationRate / 10 -- Average over last 10 ticks
    
    return {
        currentTick = currentTick,
        immediateQueueSize = stats.immediateQueueSize or 0,
        delayedQueueSize = stats.delayedQueueSize or 0,
        avgQueueDepth = avgQueueDepth,
        starvationCount = starvationCount,
        amplificationRate = amplificationRate,
        health = avgQueueDepth < 50 and starvationCount < 5 and 'healthy' or 'degraded'
    }
end

-- Export analytics functions to Runtime
function SchedulerAnalytics.exportAPI(runtime)
    runtime.getSchedulerAnalytics = function()
        return SchedulerAnalytics.getHealthMetrics(runtime)
    end
    
    runtime.getSchedulerQueueHistory = function()
        return SchedulerAnalytics.getQueueDepthHistory(runtime)
    end
    
    runtime.getSchedulerStarvationEvents = function()
        return SchedulerAnalytics.getStarvationEvents(runtime)
    end
    
    runtime.getSchedulerBurstRecovery = function()
        return SchedulerAnalytics.getBurstRecoveryTiming(runtime)
    end
end
