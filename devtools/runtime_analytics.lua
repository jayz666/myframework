-- Runtime Analytics Dashboard
-- Devtool interface for core analytics modules
-- Observer-only infrastructure - uses core analytics modules

CreateThread(function()
    while not Runtime or not Runtime.getSchedulerAnalytics do
        Wait(100)
    end

-- Commands for analytics access using core analytics modules
RegisterCommand('runtime_heatmap', function(source, args, rawCommand)
    local analytics = Runtime.getSchedulerAnalytics()
    local queueHistory = Runtime.getSchedulerQueueHistory()
    
    print('[analytics] === Scheduler Heatmap ===')
    print('[analytics] Current Tick:', analytics.currentTick)
    print('[analytics] Immediate Queue:', analytics.immediateQueueSize)
    print('[analytics] Delayed Queue:', analytics.delayedQueueSize)
    print('[analytics] Average Queue Depth:', analytics.avgQueueDepth)
    print('[analytics] Starvation Events:', analytics.starvationCount)
    print('[analytics] Amplification Rate:', analytics.amplificationRate)
    print('[analytics] Health:', analytics.health)
    print('[analytics] ===========================')
end, true)

RegisterCommand('runtime_pressure', function(source, args, rawCommand)
    local analytics = Runtime.getSchedulerAnalytics()
    
    print('[analytics] === Runtime Pressure ===')
    print('[analytics] Immediate Queue:', analytics.immediateQueueSize)
    print('[analytics] Delayed Queue:', analytics.delayedQueueSize)
    print('[analytics] Average Queue Depth:', analytics.avgQueueDepth)
    print('[analytics] Starvation Events:', analytics.starvationCount)
    print('[analytics] Amplification Rate:', analytics.amplificationRate)
    print('[analytics] Health:', analytics.health)
    print('[analytics] =========================')
end, true)

RegisterCommand('runtime_topology', function(source, args, rawCommand)
    local analytics = Runtime.getReplicationAnalytics()
    local routes = Runtime.getReplicationRoutes()
    local hotzones = Runtime.getReplicationHotzones()
    local bandwidth = Runtime.getReplicationBandwidth()
    
    print('[analytics] === Replication Topology ===')
    print('[analytics] Active Clients:', analytics.activeClients)
    print('[analytics] Hotzone Count:', analytics.hotzoneCount)
    print('[analytics] Health:', analytics.health)
    
    local routeCount = 0
    for _ in pairs(routes) do routeCount = routeCount + 1 end
    print('[analytics] Active Routes:', routeCount)
    
    local hotzoneCount = 0
    for _ in pairs(hotzones) do hotzoneCount = hotzoneCount + 1 end
    print('[analytics] Hot Zones:', hotzoneCount)
    print('[analytics] =============================')
end, true)

RegisterCommand('runtime_fanout', function(source, args, rawCommand)
    local analytics = Runtime.getSubscriptionAnalytics()
    local fanout = Runtime.getSubscriptionFanout()
    local hotzones = Runtime.getSubscriptionHotzones()
    local cascades = Runtime.getSubscriptionCascades()
    
    print('[analytics] === Subscription Fanout ===')
    print('[analytics] Topology Explosions:', analytics.topologyExplosions)
    print('[analytics] Amplification Loops:', analytics.amplificationLoops)
    print('[analytics] Hot Subscriptions:', analytics.hotSubscriptions)
    print('[analytics] Health:', analytics.health)
    
    local pathCount = 0
    for _ in pairs(fanout) do pathCount = pathCount + 1 end
    print('[analytics] Total Paths:', pathCount)
    print('[analytics] ============================')
end, true)

RegisterCommand('runtime_replay_stats', function(source, args, rawCommand)
    local analytics = Runtime.getTransactionAnalytics()
    local history = Runtime.getTransactionHistory()
    local clustering = Runtime.getTransactionClustering()
    local replayStats = Runtime.getTransactionReplayStats()
    
    print('[analytics] === Transaction Replay Stats ===')
    print('[analytics] Recent Rollbacks:', analytics.recentRollbacks)
    print('[analytics] Average Duration:', analytics.avgDuration)
    print('[analytics] Rollback Rate:', analytics.rollbackRate)
    print('[analytics] Consistency Rate:', analytics.consistencyRate)
    print('[analytics] Total Transactions:', analytics.totalTransactions)
    print('[analytics] Health:', analytics.health)
    
    local txCount = 0
    for _ in pairs(history) do txCount = txCount + 1 end
    print('[analytics] Transaction History Size:', txCount)
    print('[analytics] =================================')
end, true)

print('[analytics] Runtime analytics dashboard ready')
print('[analytics] Commands: /runtime_heatmap, /runtime_pressure, /runtime_topology, /runtime_fanout, /runtime_replay_stats')

end) -- End CreateThread
