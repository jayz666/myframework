-- Runtime-Native UI System
-- Reactive UI orchestration through subscriptions
-- UI becomes observer-driven, not imperative
-- State changes → replicated diffs → UI subscriptions react automatically

UI = {}

-- Initialize UI system
function UI.init(runtime)
    runtime._ui = {
        channels = {},  -- UI state channels (ui.inventory, ui.phone, etc.)
        subscriptions = {}  -- UI subscriptions per player
    }
end

-- Register UI channel
-- Example: UI.registerChannel('inventory', {maxSlots = 20, version = 1})
function UI.registerChannel(runtime, channelName, initialState)
    if not runtime._ui.channels[channelName] then
        runtime._ui.channels[channelName] = {
            name = channelName,
            state = initialState or {},
            version = 1
        }
        
        if runtime.events then
            runtime.events.emit(runtime, 'ui:channel:created', {
                channel = channelName,
                state = initialState
            }, 'info', 'ui')
        end
    end
    
    return runtime._ui.channels[channelName]
end

-- Subscribe player to UI channel
-- Example: UI.subscribePlayer(1, 'inventory')
function UI.subscribePlayer(runtime, source, channelName)
    if not runtime._ui.subscriptions[source] then
        runtime._ui.subscriptions[source] = {}
    end
    
    if not runtime._ui.subscriptions[source][channelName] then
        -- Subscribe to state changes for this channel
        local path = 'ui.' .. channelName
        local subId = runtime.subscribe(path, function(change)
            -- Send UI update to player
            UI.sendUpdate(runtime, source, channelName, change)
        end, 'ui_' .. channelName)
        
        runtime._ui.subscriptions[source][channelName] = {
            subId = subId,
            channel = channelName,
            subscribedAt = os.time()
        }
        
        -- Send initial state
        local channel = runtime._ui.channels[channelName]
        UI.sendFullState(runtime, source, channelName, channel.state)
        
        runtime.events.emit(runtime, 'ui:player:subscribed', {
            source = source,
            channel = channelName
        }, 'info', 'ui')
    end
    
    return runtime._ui.subscriptions[source][channelName]
end

-- Unsubscribe player from UI channel
function UI.unsubscribePlayer(runtime, source, channelName)
    if runtime._ui.subscriptions[source] and runtime._ui.subscriptions[source][channelName] then
        local sub = runtime._ui.subscriptions[source][channelName]
        runtime.unsubscribe(sub.subId)
        runtime._ui.subscriptions[source][channelName] = nil
        
        runtime.events.emit(runtime, 'ui:player:unsubscribed', {
            source = source,
            channel = channelName
        }, 'info', 'ui')
    end
end

-- Unsubscribe player from all UI channels
function UI.unsubscribePlayerAll(runtime, source)
    if runtime._ui.subscriptions[source] then
        for channelName, sub in pairs(runtime._ui.subscriptions[source]) do
            runtime.unsubscribe(sub.subId)
        end
        runtime._ui.subscriptions[source] = nil
    end
end

-- Update UI channel state
-- Example: UI.updateChannel('inventory', {slots = {...}})
function UI.updateChannel(runtime, channelName, updates)
    local channel = runtime._ui.channels[channelName]
    if not channel then
        return nil, 'Channel not found'
    end
    
    -- Merge updates into channel state
    for key, value in pairs(updates) do
        channel.state[key] = value
    end
    channel.version = channel.version + 1
    
    -- Emit update event (triggers subscriptions)
    runtime.events.emit(runtime, 'ui:channel:updated', {
        channel = channelName,
        state = channel.state,
        version = channel.version
    }, 'info', 'ui')
    
    return channel
end

-- Send UI update to player
function UI.sendUpdate(runtime, source, channelName, change)
    -- In production, this would send NUI message
    -- For demo, we log the update
    print('[ui] Update sent to player', source, 'channel:', channelName)
    print('[ui]   Path:', change.path)
    print('[ui]   Value:', json.encode(change.value))
    
    -- NUI: SendNUIMessage({
    --     type = 'ui:update',
    --     channel = channelName,
    --     change = change
    -- })
end

-- Send full UI state to player
function UI.sendFullState(runtime, source, channelName, state)
    print('[ui] Full state sent to player', source, 'channel:', channelName)
    print('[ui]   State:', json.encode(state))
    
    -- NUI: SendNUIMessage({
    --     type = 'ui:fullState',
    --     channel = channelName,
    --     state = state
    -- })
end

-- Get UI channel state
function UI.getChannelState(runtime, channelName)
    local channel = runtime._ui.channels[channelName]
    return channel and channel.state or nil
end

-- Get player UI subscriptions
function UI.getPlayerSubscriptions(runtime, source)
    return runtime._ui.subscriptions[source] or {}
end

-- Get all UI channels
function UI.getAllChannels(runtime)
    return runtime._ui.channels
end

-- Global registration (no return - fxmanifest load order determines availability)
