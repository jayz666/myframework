-- Runtime scheduler
-- Handles tick scheduling, queues, deferred execution
-- Becomes the runtime heartbeat for batching, replication, transactions

Scheduler = {}

-- Initialize scheduler with structured queues
function Scheduler.init(runtime)
    runtime._scheduler = {
        tick = 0,
        stats = {
            processed = 0,
            queued = 0
        },
        queues = {
            immediate = {
                first = 1,
                last = 0,
                items = {}
            },
            delayed = {}, -- tick -> {tasks}
            repeating = {} -- interval -> {tasks}
        }
    }
end

-- Queue a task for immediate execution
-- Example: Runtime.scheduleImmediate({type = 'subscription', fn = callback})
function Scheduler.queueImmediate(runtime, task)
    local queue = runtime._scheduler.queues.immediate
    
    queue.last = queue.last + 1
    queue.items[queue.last] = {
        id = queue.last,
        type = task.type or 'unknown',
        tick = runtime._scheduler.tick,
        owner = task.owner or 'unknown',
        fn = task.fn
    }
    
    runtime._scheduler.stats.queued = runtime._scheduler.stats.queued + 1
    
    runtime.events.emit(runtime, 'scheduler:queue', {task = queue.items[queue.last]}, 'debug', 'scheduler')
end

-- Queue a task for deferred execution after N ticks
-- Example: Runtime.scheduleDelayed({type = 'replication', fn = callback}, 5)
function Scheduler.queueDelayed(runtime, task, delay)
    local targetTick = runtime._scheduler.tick + delay
    
    if not runtime._scheduler.queues.delayed[targetTick] then
        runtime._scheduler.queues.delayed[targetTick] = {}
    end
    
    table.insert(runtime._scheduler.queues.delayed[targetTick], {
        id = runtime._scheduler.stats.queued + 1,
        type = task.type or 'unknown',
        tick = targetTick,
        owner = task.owner or 'unknown',
        fn = task.fn
    })
    
    runtime._scheduler.stats.queued = runtime._scheduler.stats.queued + 1
end

-- Process all queues on tick
function Scheduler.tick(runtime)
    runtime._scheduler.tick = runtime._scheduler.tick + 1
    local currentTick = runtime._scheduler.tick
    
    runtime.events.emit(runtime, 'scheduler:tick', {tick = currentTick}, 'debug', 'scheduler')
    
    -- Process immediate queue (head/tail indexing)
    local queue = runtime._scheduler.queues.immediate
    while queue.first <= queue.last do
        local task = queue.items[queue.first]
        queue.items[queue.first] = nil -- free memory
        queue.first = queue.first + 1
        
        if task and task.fn then
            task.fn()
            runtime._scheduler.stats.processed = runtime._scheduler.stats.processed + 1
        end
    end
    
    -- Reset immediate queue
    queue.first = 1
    queue.last = 0
    
    -- Process delayed queue for current tick
    local delayedTasks = runtime._scheduler.queues.delayed[currentTick]
    if delayedTasks then
        for _, task in ipairs(delayedTasks) do
            if task and task.fn then
                task.fn()
                runtime._scheduler.stats.processed = runtime._scheduler.stats.processed + 1
            end
        end
        runtime._scheduler.queues.delayed[currentTick] = nil
    end
    
    -- Future: process repeating queue
    
    -- Flush replication buffers (tick-based)
    for source, _ in pairs(runtime._replication.buffers) do
        local batch = runtime.replication.flush(runtime, source)
        runtime.events.emit(runtime, 'scheduler:flush', {source = source, batchSize = #batch}, 'debug', 'scheduler')
        -- Future: TriggerClientEvent with batch
    end
end

-- Get current tick
function Scheduler.getTick(runtime)
    return runtime._scheduler.tick
end

-- Get scheduler statistics
function Scheduler.getStats(runtime)
    return runtime._scheduler.stats
end

-- Global registration (no return - fxmanifest load order determines availability)
