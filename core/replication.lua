-- Replication orchestration
-- Domain-agnostic diff replication with client channels and buffering
-- Replication is a subscriber, not direct from dispatch

Replication = {}

-- Initialize replication system
function Replication.init(runtime)
    runtime._replication = {
        channels = {},      -- channelId -> {pattern, subscribers}
        buffers = {},        -- client source -> {first, last, items}
        stats = {
            queued = 0,
            flushed = 0,
            dropped = 0
        },
        channelId = 0,
        maxBufferSize = 1000 -- Safety limit per client
    }
end

-- Subscribe a client to a replication channel
-- Example: Runtime.replicationSubscribe(1, 'players.1.money.*')
function Replication.subscribe(runtime, source, pathPattern)
    -- Find or create channel
    local channelId
    for id, channel in pairs(runtime._replication.channels) do
        if channel.pattern == pathPattern then
            channelId = id
            break
        end
    end
    
    if not channelId then
        runtime._replication.channelId = runtime._replication.channelId + 1
        channelId = runtime._replication.channelId
        runtime._replication.channels[channelId] = {
            id = channelId,
            pattern = pathPattern,
            subscribers = {}
        }
    end
    
    runtime._replication.channels[channelId].subscribers[source] = true
    
    -- Initialize client buffer
    if not runtime._replication.buffers[source] then
        runtime._replication.buffers[source] = {
            first = 1,
            last = 0,
            items = {}
        }
    end
    
    return channelId
end

-- Unsubscribe client from channel
function Replication.unsubscribe(runtime, source, pathPattern)
    for channelId, channel in pairs(runtime._replication.channels) do
        if channel.pattern == pathPattern then
            channel.subscribers[source] = nil
            break
        end
    end
end

-- Queue diff for replication (subscriber callback)
function Replication.queueDiff(runtime, diff, metadata)
    -- Find matching channels
    for channelId, channel in pairs(runtime._replication.channels) do
        if Utils.matchPath(channel.pattern, diff.path) then
            for source in pairs(channel.subscribers) do
                -- Add to client buffer with metadata
                local buffer = runtime._replication.buffers[source]
                if buffer then
                    -- Check buffer size limit
                    if buffer.last - buffer.first + 1 >= runtime._replication.maxBufferSize then
                        runtime._replication.stats.dropped = runtime._replication.stats.dropped + 1
                        runtime.events.emit(runtime, 'replication:drop', {source = source, diff = diff}, 'warning', 'replication')
                    else
                        buffer.last = buffer.last + 1
                        buffer.items[buffer.last] = {
                            path = diff.path,
                            value = diff.value,
                            old = diff.old,
                            tick = runtime._scheduler.tick,
                            actionId = metadata.id,
                            timestamp = metadata.timestamp
                        }
                        runtime._replication.stats.queued = runtime._replication.stats.queued + 1
                        runtime.events.emit(runtime, 'replication:queue', {source = source, diff = diff}, 'debug', 'replication')
                    end
                end
            end
        end
    end
end

-- Flush replication buffer for a client
-- Returns batched diffs for networking
function Replication.flush(runtime, source)
    local buffer = runtime._replication.buffers[source]
    if not buffer or buffer.first > buffer.last then
        return {}
    end
    
    local batch = {}
    while buffer.first <= buffer.last do
        table.insert(batch, buffer.items[buffer.first])
        buffer.items[buffer.first] = nil
        buffer.first = buffer.first + 1
    end
    
    -- Reset buffer
    buffer.first = 1
    buffer.last = 0
    
    runtime._replication.stats.flushed = runtime._replication.stats.flushed + #batch
    
    return batch
end

-- Get buffer size for client
function Replication.getBufferSize(runtime, source)
    local buffer = runtime._replication.buffers[source]
    if not buffer then return 0 end
    return buffer.last - buffer.first + 1
end

-- Get replication statistics
function Replication.getStats(runtime)
    return runtime._replication.stats
end

-- Remove client buffer (cleanup on disconnect)
function Replication.removeClient(runtime, source)
    runtime._replication.buffers[source] = nil
    
    -- Remove from all channels
    for channelId, channel in pairs(runtime._replication.channels) do
        channel.subscribers[source] = nil
    end
end

-- Global registration (no return - fxmanifest load order determines availability)
