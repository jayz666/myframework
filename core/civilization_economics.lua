-- Runtime Economics: Resource Civilization Economics
-- Orchestration pressure valuation and resource law
-- CRITICAL: Economics must measure orchestration pressure, NOT hardware utilization
-- Economics observes, models, scores, values, analyzes - NEVER throttles directly, mutates orchestration, bypasses scheduler, or overrides governance law
--
-- Philosophy: Civilization resource physics for sustainable ecosystem growth
-- This prevents orchestration monopolies, topology abuse, replication overconsumption, scheduler exhaustion

local RuntimeEconomics = {}

-- Economic registry
local economicState = {
    -- Orchestration cost models
    costModels = {
        scheduler = {baseCost = 1.0, complexityMultiplier = 0.1},
        replication = {baseCost = 2.0, fanoutMultiplier = 0.5},
        subscription = {baseCost = 0.5, cascadeMultiplier = 0.2},
        transaction = {baseCost = 5.0, complexityMultiplier = 0.3}
    },
    
    -- Resource consumption tracking
    consumption = {
        scheduler = {},
        replication = {},
        subscription = {},
        transaction = {}
    },
    
    -- Topology pressure valuation
    topologyPressure = {},
    
    -- Plugin resource footprints
    pluginFootprints = {},
    
    -- Economic history
    economicHistory = []
}

-- Cost calculation weights (configurable)
local costWeights = {
    -- Scheduler cost factors
    queueDepth = 0.3,
    taskComplexity = 0.2,
    recursionDepth = 0.2,
    executionTime = 0.3,
    
    -- Replication cost factors
    fanoutCount = 0.4,
    diffSize = 0.3,
    bufferPressure = 0.2,
    topologyComplexity = 0.1,
    
    -- Subscription cost factors
    pathComplexity = 0.3,
    cascadeDepth = 0.3,
    reactivity = 0.2,
    observerDensity = 0.2,
    
    -- Transaction cost factors
    actionCount = 0.3,
    diffComplexity = 0.3,
    rollbackRisk = 0.2,
    duration = 0.2
}

-- Calculate scheduler orchestration cost
function RuntimeEconomics.calculateSchedulerCost(pluginName, schedulerData)
    local costModel = economicState.costModels.scheduler
    local cost = costModel.baseCost
    
    -- Queue depth factor
    local queueDepthCost = (schedulerData.queueSize or 0) * costWeights.queueDepth * costModel.complexityMultiplier
    cost = cost + queueDepthCost
    
    -- Task complexity factor
    local taskComplexityCost = (schedulerData.taskComplexity or 1) * costWeights.taskComplexity * costModel.complexityMultiplier
    cost = cost + taskComplexityCost
    
    -- Recursion depth factor
    local recursionCost = (schedulerData.recursionDepth or 0) * costWeights.recursionDepth * costModel.complexityMultiplier
    cost = cost + recursionCost
    
    -- Execution time factor
    local executionCost = (schedulerData.executionTime or 0) * costWeights.executionTime * costModel.complexityMultiplier
    cost = cost + executionCost
    
    -- Record consumption
    RuntimeEconomics.recordConsumption(pluginName, 'scheduler', cost)
    
    return {
        cost = cost,
        breakdown = {
            queueDepth = queueDepthCost,
            taskComplexity = taskComplexityCost,
            recursion = recursionCost,
            execution = executionCost
        }
    }
end

-- Calculate replication bandwidth economy cost
function RuntimeEconomics.calculateReplicationCost(pluginName, replicationData)
    local costModel = economicState.costModels.replication
    local cost = costModel.baseCost
    
    -- Fanout count factor
    local fanoutCost = (replicationData.fanoutCount or 0) * costWeights.fanoutCount * costModel.fanoutMultiplier
    cost = cost + fanoutCost
    
    -- Diff size factor
    local diffSizeCost = (replicationData.diffSize or 0) * costWeights.diffSize * costModel.fanoutMultiplier
    cost = cost + diffSizeCost
    
    -- Buffer pressure factor
    local bufferPressureCost = (replicationData.bufferPressure or 0) * costWeights.bufferPressure * costModel.fanoutMultiplier
    cost = cost + bufferPressureCost
    
    -- Topology complexity factor
    local topologyCost = (replicationData.topologyComplexity or 1) * costWeights.topologyComplexity * costModel.fanoutMultiplier
    cost = cost + topologyCost
    
    -- Record consumption
    RuntimeEconomics.recordConsumption(pluginName, 'replication', cost)
    
    return {
        cost = cost,
        breakdown = {
            fanout = fanoutCost,
            diffSize = diffSizeCost,
            bufferPressure = bufferPressureCost,
            topology = topologyCost
        }
    }
end

-- Calculate subscription cost weighting
function RuntimeEconomics.calculateSubscriptionCost(pluginName, subscriptionData)
    local costModel = economicState.costModels.subscription
    local cost = costModel.baseCost
    
    -- Path complexity factor
    local pathComplexityCost = (subscriptionData.pathComplexity or 1) * costWeights.pathComplexity * costModel.cascadeMultiplier
    cost = cost + pathComplexityCost
    
    -- Cascade depth factor
    local cascadeDepthCost = (subscriptionData.cascadeDepth or 0) * costWeights.cascadeDepth * costModel.cascadeMultiplier
    cost = cost + cascadeDepthCost
    
    -- Reactivity factor
    local reactivityCost = (subscriptionData.reactivity or 1) * costWeights.reactivity * costModel.cascadeMultiplier
    cost = cost + reactivityCost
    
    -- Observer density factor
    local observerDensityCost = (subscriptionData.observerDensity or 0) * costWeights.observerDensity * costModel.cascadeMultiplier
    cost = cost + observerDensityCost
    
    -- Record consumption
    RuntimeEconomics.recordConsumption(pluginName, 'subscription', cost)
    
    return {
        cost = cost,
        breakdown = {
            pathComplexity = pathComplexityCost,
            cascadeDepth = cascadeDepthCost,
            reactivity = reactivityCost,
            observerDensity = observerDensityCost
        }
    }
end

-- Calculate transaction cost analysis
function RuntimeEconomics.calculateTransactionCost(pluginName, transactionData)
    local costModel = economicState.costModels.transaction
    local cost = costModel.baseCost
    
    -- Action count factor
    local actionCountCost = (transactionData.actionCount or 0) * costWeights.actionCount * costModel.complexityMultiplier
    cost = cost + actionCountCost
    
    -- Diff complexity factor
    local diffComplexityCost = (transactionData.diffComplexity or 1) * costWeights.diffComplexity * costModel.complexityMultiplier
    cost = cost + diffComplexityCost
    
    -- Rollback risk factor
    local rollbackRiskCost = (transactionData.rollbackRisk or 0) * costWeights.rollbackRisk * costModel.complexityMultiplier
    cost = cost + rollbackRiskCost
    
    -- Duration factor
    local durationCost = (transactionData.duration or 0) * costWeights.duration * costModel.complexityMultiplier
    cost = cost + durationCost
    
    -- Record consumption
    RuntimeEconomics.recordConsumption(pluginName, 'transaction', cost)
    
    return {
        cost = cost,
        breakdown = {
            actionCount = actionCountCost,
            diffComplexity = diffComplexityCost,
            rollbackRisk = rollbackRiskCost,
            duration = durationCost
        }
    }
end

-- Record resource consumption
function RuntimeEconomics.recordConsumption(pluginName, resourceType, cost)
    if not economicState.consumption[resourceType][pluginName] then
        economicState.consumption[resourceType][pluginName] = {
            totalCost = 0,
            operationCount = 0,
            history = {}
        }
    end
    
    local consumption = economicState.consumption[resourceType][pluginName]
    consumption.totalCost = consumption.totalCost + cost
    consumption.operationCount = consumption.operationCount + 1
    
    -- Record in history
    table.insert(consumption.history, {
        cost = cost,
        timestamp = os.time(),
        tick = Runtime.getTick()
    })
    
    -- Maintain history size
    if #consumption.history > 100 then
        table.remove(consumption.history, 1)
    end
end

-- Calculate topology pressure valuation
function RuntimeEconomics.calculateTopologyPressure(pluginName, topologyData)
    local pressure = 0
    
    -- Fanout amplification pressure
    local fanoutPressure = (topologyData.fanoutCount or 0) * 0.5
    pressure = pressure + fanoutPressure
    
    -- Depth complexity pressure
    local depthPressure = (topologyData.depth or 0) * 0.3
    pressure = pressure + depthPressure
    
    -- Cross-connectivity pressure
    local crossConnectPressure = (topologyData.crossConnections or 0) * 0.2
    pressure = pressure + crossConnectPressure
    
    -- Record topology pressure
    economicState.topologyPressure[pluginName] = {
        current = pressure,
        history = economicState.topologyPressure[pluginName] and economicState.topologyPressure[pluginName].history or {}
    }
    
    table.insert(economicState.topologyPressure[pluginName].history, {
        pressure = pressure,
        timestamp = os.time(),
        tick = Runtime.getTick()
    })
    
    -- Maintain history size
    if #economicState.topologyPressure[pluginName].history > 100 then
        table.remove(economicState.topologyPressure[pluginName].history, 1)
    end
    
    return {
        pressure = pressure,
        breakdown = {
            fanout = fanoutPressure,
            depth = depthPressure,
            crossConnect = crossConnectPressure
        }
    }
end

-- Calculate plugin resource footprint
function RuntimeEconomics.calculatePluginFootprint(pluginName)
    local footprint = {
        schedulerCost = 0,
        replicationCost = 0,
        subscriptionCost = 0,
        transactionCost = 0,
        topologyPressure = 0,
        totalEconomicImpact = 0
    }
    
    -- Aggregate scheduler consumption
    local schedulerConsumption = economicState.consumption.scheduler[pluginName]
    if schedulerConsumption then
        footprint.schedulerCost = schedulerConsumption.totalCost
    end
    
    -- Aggregate replication consumption
    local replicationConsumption = economicState.consumption.replication[pluginName]
    if replicationConsumption then
        footprint.replicationCost = replicationConsumption.totalCost
    end
    
    -- Aggregate subscription consumption
    local subscriptionConsumption = economicState.consumption.subscription[pluginName]
    if subscriptionConsumption then
        footprint.subscriptionCost = subscriptionConsumption.totalCost
    end
    
    -- Aggregate transaction consumption
    local transactionConsumption = economicState.consumption.transaction[pluginName]
    if transactionConsumption then
        footprint.transactionCost = transactionConsumption.totalCost
    end
    
    -- Aggregate topology pressure
    local topologyData = economicState.topologyPressure[pluginName]
    if topologyData then
        footprint.topologyPressure = topologyData.current
    end
    
    -- Calculate total economic impact
    footprint.totalEconomicImpact = footprint.schedulerCost + footprint.replicationCost + 
                                      footprint.subscriptionCost + footprint.transactionCost + 
                                      footprint.topologyPressure
    
    -- Store footprint
    economicState.pluginFootprints[pluginName] = footprint
    
    return footprint
end

-- Get plugin resource footprint
function RuntimeEconomics.getPluginFootprint(pluginName)
    return economicState.pluginFootprints[pluginName]
end

-- Get resource consumption
function RuntimeEconomics.getConsumption(pluginName, resourceType)
    if resourceType then
        return economicState.consumption[resourceType][pluginName]
    end
    
    -- Return all consumption for plugin
    local allConsumption = {}
    for type, consumption in pairs(economicState.consumption) do
        allConsumption[type] = consumption[pluginName]
    end
    return allConsumption
end

-- Get topology pressure
function RuntimeEconomics.getTopologyPressure(pluginName)
    return economicState.topologyPressure[pluginName]
end

-- Get economic overview
function RuntimeEconomics.getEconomicOverview()
    local overview = {
        totalSchedulerCost = 0,
        totalReplicationCost = 0,
        totalSubscriptionCost = 0,
        totalTransactionCost = 0,
        totalTopologyPressure = 0,
        pluginCount = 0,
        topConsumers = {
            scheduler = {},
            replication = {},
            subscription = {},
            transaction = {}
        }
    }
    
    -- Aggregate totals and identify top consumers
    for pluginName, footprint in pairs(economicState.pluginFootprints) do
        overview.pluginCount = overview.pluginCount + 1
        overview.totalSchedulerCost = overview.totalSchedulerCost + footprint.schedulerCost
        overview.totalReplicationCost = overview.totalReplicationCost + footprint.replicationCost
        overview.totalSubscriptionCost = overview.totalSubscriptionCost + footprint.subscriptionCost
        overview.totalTransactionCost = overview.totalTransactionCost + footprint.transactionCost
        overview.totalTopologyPressure = overview.totalTopologyPressure + footprint.topologyPressure
        
        -- Track top consumers
        table.insert(overview.topConsumers.scheduler, {plugin = pluginName, cost = footprint.schedulerCost})
        table.insert(overview.topConsumers.replication, {plugin = pluginName, cost = footprint.replicationCost})
        table.insert(overview.topConsumers.subscription, {plugin = pluginName, cost = footprint.subscriptionCost})
        table.insert(overview.topConsumers.transaction, {plugin = pluginName, cost = footprint.transactionCost})
    end
    
    -- Sort top consumers
    for resourceType, consumers in pairs(overview.topConsumers) do
        table.sort(consumers, function(a, b) return a.cost > b.cost end)
        -- Keep top 10
        if #consumers > 10 then
            for i = 11, #consumers do
                consumers[i] = nil
            end
        end
    end
    
    return overview
end

-- Configure cost model
function RuntimeEconomics.configureCostModel(resourceType, parameter, value)
    if economicState.costModels[resourceType] then
        economicState.costModels[resourceType][parameter] = value
        return true
    end
    return false, 'Unknown resource type'
end

-- Configure cost weight
function RuntimeEconomics.configureCostWeight(weightName, value)
    if costWeights[weightName] ~= nil then
        costWeights[weightName] = value
        return true
    end
    return false, 'Unknown weight'
end

-- Record economic event in history
function RuntimeEconomics.recordEconomicEvent(eventType, pluginName, eventData)
    local event = {
        type = eventType,
        plugin = pluginName,
        data = eventData,
        timestamp = os.time(),
        tick = Runtime.getTick()
    }
    
    table.insert(economicState.economicHistory, event)
    
    -- Maintain history size
    if #economicState.economicHistory > 1000 then
        table.remove(economicState.economicHistory, 1)
    end
end

-- Get economic history
function RuntimeEconomics.getEconomicHistory(pluginName, limit)
    local history = economicState.economicHistory
    
    if pluginName then
        local filtered = {}
        for _, event in ipairs(history) do
            if event.plugin == pluginName then
                table.insert(filtered, event)
            end
        end
        history = filtered
    end
    
    if limit and #history > limit then
        local offset = #history - limit
        local result = {}
        for i = offset + 1, #history do
            table.insert(result, history[i])
        end
        return result
    end
    
    return history
end

-- Export module
return RuntimeEconomics
