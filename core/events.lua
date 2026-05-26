-- Internal runtime event stream
-- Structured orchestration events for observability, NOT FiveM events
-- Events are observability streams ONLY - never mutate state or orchestrate logic

Events = {}

-- Initialize event system
function Events.init(runtime)
    runtime._events = {
        listeners = {},     -- eventName -> {listenerId -> {id, owner, callback}}
        history = {
            first = 1,
            last = 0,
            items = {}
        },
        historySize = 1000,
        eventId = 0,
        listenerId = 0
    }
end

-- Emit an event
-- Example: events.emit('dispatch:complete', {actionId, metadata, result}, 'info', 'dispatch')
function Events.emit(runtime, eventName, data, level, category)
    -- Record event in history (ring buffer)
    runtime._events.eventId = runtime._events.eventId + 1
    local event = {
        id = runtime._events.eventId,
        name = eventName,
        data = data,
        level = level or 'info',
        category = category or 'runtime',
        timestamp = os.time(),
        tick = runtime._scheduler.tick
    }
    
    -- Add to history (ring buffer indexing)
    local history = runtime._events.history
    history.last = history.last + 1
    history.items[history.last] = event
    
    -- Remove oldest if over limit
    if history.last - history.first + 1 > runtime._events.historySize then
        history.items[history.first] = nil
        history.first = history.first + 1
    end
    
    -- Notify listeners (synchronous for MVP, future: scheduler queue)
    local listeners = runtime._events.listeners[eventName]
    if listeners then
        for listenerId, listener in pairs(listeners) do
            listener.callback(event)
        end
    end
end

-- Subscribe to an event
-- Returns listener ID for unsubscribe
-- Example: events.on('dispatch:complete', callback, 'devtools')
function Events.on(runtime, eventName, callback, owner)
    runtime._events.listenerId = runtime._events.listenerId + 1
    local listenerId = runtime._events.listenerId
    
    if not runtime._events.listeners[eventName] then
        runtime._events.listeners[eventName] = {}
    end
    
    runtime._events.listeners[eventName][listenerId] = {
        id = listenerId,
        owner = owner or 'unknown',
        callback = callback
    }
    
    return listenerId
end

-- Unsubscribe from an event by listener ID
function Events.off(runtime, eventName, listenerId)
    local listeners = runtime._events.listeners[eventName]
    if not listeners then return end
    
    listeners[listenerId] = nil
end

-- Unsubscribe all listeners for an owner
function Events.offOwner(runtime, owner)
    for eventName, listeners in pairs(runtime._events.listeners) do
        for listenerId, listener in pairs(listeners) do
            if listener.owner == owner then
                listeners[listenerId] = nil
            end
        end
    end
end

-- Get event history
function Events.getHistory(runtime)
    local history = runtime._events.history
    local result = {}
    
    for i = history.first, history.last do
        table.insert(result, history.items[i])
    end
    
    return result
end

-- Get event history filtered by name
function Events.getHistoryByName(runtime, eventName)
    local history = runtime._events.history
    local filtered = {}
    
    for i = history.first, history.last do
        local event = history.items[i]
        if event.name == eventName then
            table.insert(filtered, event)
        end
    end
    
    return filtered
end

-- Get event history filtered by category
function Events.getHistoryByCategory(runtime, category)
    local history = runtime._events.history
    local filtered = {}
    
    for i = history.first, history.last do
        local event = history.items[i]
        if event.category == category then
            table.insert(filtered, event)
        end
    end
    
    return filtered
end

-- Get event history filtered by level
function Events.getHistoryByLevel(runtime, level)
    local history = runtime._events.history
    local filtered = {}
    
    for i = history.first, history.last do
        local event = history.items[i]
        if event.level == level then
            table.insert(filtered, event)
        end
    end
    
    return filtered
end

-- Clear event history
function Events.clearHistory(runtime)
    runtime._events.history = {
        first = 1,
        last = 0,
        items = {}
    }
end

-- Get event statistics
function Events.getStats(runtime)
    local history = runtime._events.history
    local listenerCount = 0
    
    for _, listeners in pairs(runtime._events.listeners) do
        listenerCount = listenerCount + #listeners
    end
    
    return {
        totalEvents = runtime._events.eventId,
        historySize = history.last - history.first + 1,
        listenerCount = listenerCount
    }
end

-- Global registration (no return - fxmanifest load order determines availability)
