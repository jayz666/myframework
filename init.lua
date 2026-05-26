-- Runtime initialization
-- Minimal kernel setup with protected internals
-- Modules are loaded via fxmanifest deterministic order, not require()

-- Debug: Check if modules are loaded
print('[init] Utils:', type(Utils))
print('[init] State:', type(State))
print('[init] Reducer:', type(Reducer))
print('[init] Dispatcher:', type(Dispatcher))
print('[init] Subscription:', type(Subscription))
print('[init] Scheduler:', type(Scheduler))
print('[init] Replication:', type(Replication))
print('[init] Transaction:', type(Transaction))
print('[init] Events:', type(Events))
print('[init] Capability:', type(Capability))
print('[init] Plugin:', type(Plugin))
print('[init] UI:', type(UI))
print('[init] SchedulerAnalytics:', type(SchedulerAnalytics))
print('[init] ReplicationAnalytics:', type(ReplicationAnalytics))
print('[init] SubscriptionAnalytics:', type(SubscriptionAnalytics))
print('[init] TransactionAnalytics:', type(TransactionAnalytics))
print('[init] ReplayJournal:', type(ReplayJournal))
print('[init] ReplayTimeline:', type(ReplayTimeline))
print('[init] ReplayEngine:', type(ReplayEngine))
print('[init] ReplayValidator:', type(ReplayValidator))
print('[init] IntelligenceAnomalies:', type(IntelligenceAnomalies))
print('[init] IntelligenceAntiCheat:', type(IntelligenceAntiCheat))
print('[init] IntelligenceBehavior:', type(IntelligenceBehavior))
print('[init] IntelligenceHealth:', type(IntelligenceHealth))
print('[init] RuntimeGovernance:', type(RuntimeGovernance))
print('[init] PluginCivilization:', type(PluginCivilization))
print('[init] RuntimeEconomics:', type(RuntimeEconomics))
print('[init] RuntimeFederation:', type(RuntimeFederation))

-- Internal modules (loaded in fxmanifest order)
local utils = Utils
local state = State
local reducer = Reducer
local dispatcher = Dispatcher
local subscription = Subscription
local scheduler = Scheduler
local replication = Replication
local transaction = Transaction
local events = Events
local capability = Capability
local plugin = Plugin
local ui = UI
local schedulerAnalytics = SchedulerAnalytics
local replicationAnalytics = ReplicationAnalytics
local subscriptionAnalytics = SubscriptionAnalytics
local transactionAnalytics = TransactionAnalytics
local replayJournal = ReplayJournal
local replayTimeline = ReplayTimeline
local replayEngine = ReplayEngine
local replayValidator = ReplayValidator
local intelligenceAnomalies = IntelligenceAnomalies
local intelligenceAntiCheat = IntelligenceAntiCheat
local intelligenceBehavior = IntelligenceBehavior
local intelligenceHealth = IntelligenceHealth
local runtimeGovernance = RuntimeGovernance
local pluginCivilization = PluginCivilization
local runtimeEconomics = RuntimeEconomics
local runtimeFederation = RuntimeFederation

-- Runtime instance
Runtime = {
    version = '0.0.1',
    boot = {}
}

-- Make Runtime globally accessible
_G.Runtime = Runtime

-- Internal state (protected)
Runtime._state = {}

-- Initialize state structure with metadata
state.init(Runtime)

-- Initialize reducer registry
reducer.init(Runtime)

-- Initialize subscription registry
subscription.init(Runtime)

-- Initialize scheduler
scheduler.init(Runtime)

-- Initialize replication
replication.init(Runtime)

-- Initialize transaction
transaction.init(Runtime)

-- Initialize events
events.init(Runtime)

-- Initialize capability
capability.init(Runtime)

-- Initialize UI system
ui.init(Runtime)

-- Initialize analytics systems (observer-only infrastructure)
schedulerAnalytics.init(Runtime)
replicationAnalytics.init(Runtime)
subscriptionAnalytics.init(Runtime)
transactionAnalytics.init(Runtime)

-- Export analytics APIs to Runtime
schedulerAnalytics.exportAPI(Runtime)
replicationAnalytics.exportAPI(Runtime)
subscriptionAnalytics.exportAPI(Runtime)
transactionAnalytics.exportAPI(Runtime)

-- Initialize replay systems (observer-only infrastructure)
replayJournal.init(Runtime)
replayTimeline.init(Runtime)
replayEngine.init(Runtime)
replayValidator.init(Runtime)

-- Export replay APIs to Runtime
replayJournal.exportAPI(Runtime)
replayTimeline.exportAPI(Runtime)
replayEngine.exportAPI(Runtime)
replayValidator.exportAPI(Runtime)

-- Initialize intelligence systems (observer-only cognition infrastructure)
-- Note: IntelligenceAnomalies is stateless and doesn't require init()

-- Export intelligence APIs to Runtime
Runtime.intelligence = {
    anomalies = intelligenceAnomalies,
    anticheat = intelligenceAntiCheat,
    behavior = intelligenceBehavior,
    health = intelligenceHealth
}

-- Export governance API to Runtime
Runtime.governance = runtimeGovernance

-- Export civilization API to Runtime
Runtime.civilization = {
    plugins = pluginCivilization,
    economics = runtimeEconomics
}

-- Export federation API to Runtime
Runtime.federation = runtimeFederation

-- Store module references in Runtime for internal use
Runtime.utils = utils
Runtime.state = state
Runtime.reducer = reducer
Runtime.dispatcher = dispatcher
Runtime.subscription = subscription
Runtime.scheduler = scheduler
Runtime.replication = replication
Runtime.transaction = transaction
Runtime.events = events
Runtime.capability = capability
Runtime.plugin = plugin
Runtime.ui = ui
Runtime.schedulerAnalytics = schedulerAnalytics
Runtime.replicationAnalytics = replicationAnalytics
Runtime.subscriptionAnalytics = subscriptionAnalytics
Runtime.transactionAnalytics = transactionAnalytics
Runtime.replayJournal = replayJournal
Runtime.replayTimeline = replayTimeline
Runtime.replayEngine = replayEngine
Runtime.replayValidator = replayValidator
Runtime.intelligenceAnomalies = intelligenceAnomalies
Runtime.intelligenceAntiCheat = intelligenceAntiCheat
Runtime.intelligenceBehavior = intelligenceBehavior
Runtime.intelligenceHealth = intelligenceHealth
Runtime.runtimeGovernance = runtimeGovernance
Runtime.pluginCivilization = pluginCivilization
Runtime.runtimeEconomics = runtimeEconomics
Runtime.runtimeFederation = runtimeFederation

-- Public API: Create plugin
Runtime.plugin = function(pluginName)
    return plugin.create(Runtime, pluginName)
end

-- Public API: Remove plugin
Runtime.removePlugin = function(pluginName)
    return plugin.remove(Runtime, pluginName)
end

-- Public API: List plugins
Runtime.listPlugins = function()
    return plugin.list()
end

-- UI: Register channel
Runtime.registerUIChannel = function(channelName, initialState)
    return ui.registerChannel(Runtime, channelName, initialState)
end

-- UI: Subscribe player to channel
Runtime.subscribeUI = function(source, channelName)
    return ui.subscribePlayer(Runtime, source, channelName)
end

-- UI: Unsubscribe player from channel
Runtime.unsubscribeUI = function(source, channelName)
    return ui.unsubscribePlayer(Runtime, source, channelName)
end

-- UI: Unsubscribe player from all channels
Runtime.unsubscribeUIAll = function(source)
    return ui.unsubscribePlayerAll(Runtime, source)
end

-- UI: Update channel state
Runtime.updateUI = function(channelName, updates)
    return ui.updateChannel(Runtime, channelName, updates)
end

-- UI: Get channel state
Runtime.getUIState = function(channelName)
    return ui.getChannelState(Runtime, channelName)
end

-- UI: Get player subscriptions
Runtime.getPlayerUISubscriptions = function(source)
    return ui.getPlayerSubscriptions(Runtime, source)
end

-- UI: Get all channels
Runtime.getAllUIChannels = function()
    return ui.getAllChannels(Runtime)
end

-- --- PUBLIC API ONLY ---

-- Create player state entry
Runtime.createPlayer = function(source)
    return state.createPlayer(Runtime, source)
end

-- Remove player state entry
Runtime.removePlayer = function(source)
    return state.removePlayer(Runtime, source)
end

-- Check if player exists
Runtime.hasPlayer = function(source)
    return state.hasPlayer(Runtime, source)
end

-- Get read-only state access (returns deep clone to protect internal state)
Runtime.getState = function()
    return utils.deepClone(Runtime._state)
end

-- Get player state
Runtime.getPlayer = function(source)
    return Runtime._state.players[source]
end

-- Register reducer (boot-time API, not runtime gameplay API)
Runtime.registerReducer = function(domain, actionType, reducerFn)
    return reducer.register(Runtime, domain, actionType, reducerFn)
end

-- Dispatch action
Runtime.dispatch = function(action)
    return dispatcher.dispatch(Runtime, action)
end

-- Subscribe to path changes
Runtime.subscribe = function(path, callback, owner)
    return subscription.subscribe(Runtime, path, callback, owner)
end

-- Unsubscribe by ID
Runtime.unsubscribe = function(id)
    return subscription.unsubscribe(Runtime, id)
end

-- Schedule immediate task
Runtime.scheduleImmediate = function(task)
    return scheduler.queueImmediate(Runtime, task)
end

-- Schedule delayed task
Runtime.scheduleDelayed = function(task, delay)
    return scheduler.queueDelayed(Runtime, task, delay)
end

-- Get scheduler tick
Runtime.getTick = function()
    return scheduler.getTick(Runtime)
end

-- Get scheduler stats
Runtime.getSchedulerStats = function()
    return scheduler.getStats(Runtime)
end

-- Replication: Subscribe client to channel
Runtime.replicationSubscribe = function(source, pathPattern)
    return replication.subscribe(Runtime, source, pathPattern)
end

-- Replication: Unsubscribe client from channel
Runtime.replicationUnsubscribe = function(source, pathPattern)
    return replication.unsubscribe(Runtime, source, pathPattern)
end

-- Replication: Get buffer size for client
Runtime.getReplicationBufferSize = function(source)
    return replication.getBufferSize(Runtime, source)
end

-- Replication: Get replication statistics
Runtime.getReplicationStats = function()
    return replication.getStats(Runtime)
end

-- Replication: Remove client (cleanup on disconnect)
Runtime.replicationRemoveClient = function(source)
    return replication.removeClient(Runtime, source)
end

-- Transaction: Begin a new transaction
Runtime.transaction = function(fn)
    local tx, err = transaction.begin(Runtime)
    if not tx then
        return false, err
    end
    
    -- Execute transaction function
    local success, result = pcall(fn)
    
    if success then
        return transaction.commit(Runtime)
    else
        transaction.rollback(Runtime)
        return false, result
    end
end

-- Transaction: Begin transaction manually
Runtime.transactionBegin = function()
    return transaction.begin(Runtime)
end

-- Transaction: Commit current transaction
Runtime.transactionCommit = function()
    return transaction.commit(Runtime)
end

-- Transaction: Rollback current transaction
Runtime.transactionRollback = function()
    return transaction.rollback(Runtime)
end

-- Transaction: Check if transaction is active
Runtime.transactionActive = function()
    return transaction.isActive(Runtime)
end

-- Transaction: Get transaction history
Runtime.getTransactionHistory = function()
    return transaction.getHistory(Runtime)
end

-- Events: Subscribe to an event
Runtime.onEvent = function(eventName, callback, owner)
    return events.on(Runtime, eventName, callback, owner)
end

-- Events: Unsubscribe from an event
Runtime.offEvent = function(eventName, listenerId)
    return events.off(Runtime, eventName, listenerId)
end

-- Events: Unsubscribe all listeners for an owner
Runtime.offEventOwner = function(owner)
    return events.offOwner(Runtime, owner)
end

-- Events: Get event history
Runtime.getEventHistory = function()
    return events.getHistory(Runtime)
end

-- Events: Get event history by name
Runtime.getEventHistoryByName = function(eventName)
    return events.getHistoryByName(Runtime, eventName)
end

-- Events: Get event history by category
Runtime.getEventHistoryByCategory = function(category)
    return events.getHistoryByCategory(Runtime, category)
end

-- Events: Get event history by level
Runtime.getEventHistoryByLevel = function(level)
    return events.getHistoryByLevel(Runtime, level)
end

-- Events: Clear event history
Runtime.clearEventHistory = function()
    return events.clearHistory(Runtime)
end

-- Events: Get event statistics
Runtime.getEventStats = function()
    return events.getStats(Runtime)
end

-- Capability: Grant a capability to an owner
Runtime.grantCapability = function(owner, capability, grantedBy, reason)
    return capability.grant(Runtime, owner, capability, grantedBy, reason)
end

-- Capability: Revoke a capability from an owner
Runtime.revokeCapability = function(owner, capability, revokedBy)
    return capability.revoke(Runtime, owner, capability, revokedBy)
end

-- Capability: Check if an owner has a capability
Runtime.checkCapability = function(owner, capability)
    return capability.check(Runtime, owner, capability)
end

-- Capability: Check if an owner has any capability in a category
Runtime.checkCapabilityCategory = function(owner, category)
    return capability.checkCategory(Runtime, owner, category)
end

-- Capability: Get all capabilities for an owner
Runtime.getOwnerCapabilities = function(owner)
    return capability.getOwnerCapabilities(Runtime, owner)
end

-- Capability: Remove all capabilities for an owner
Runtime.removeOwnerCapabilities = function(owner)
    return capability.removeOwner(Runtime, owner)
end

-- Capability: Get capability statistics
Runtime.getCapabilityStats = function()
    return capability.getStats(Runtime)
end

-- Tick handler (called by FiveM)
CreateThread(function()
    while true do
        scheduler.tick(Runtime)
        Wait(0)
    end
end)

print('[runtime] initialized v' .. Runtime.version)
