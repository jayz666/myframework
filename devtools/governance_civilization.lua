-- Governance Civilization Tooling: Runtime Institutional Infrastructure
-- Civilization observability infrastructure for governance legitimacy visibility
-- CRITICAL: This tooling must NEVER become governance authority
-- Tooling inspects, visualizes, reconstructs, correlates, audits - NEVER sanctions automatically, throttles automatically, mutates governance, overrides law, or adapts orchestration
--
-- Philosophy: Preserve civilization legitimacy visibility through institutional observability

-- Initialize governance civilization tooling when Runtime is available
CreateThread(function()
    while not Runtime or not Runtime.governance or not Runtime.civilization do
        Wait(100)
    end

    -- /runtime_governance_report - Comprehensive governance status
    RegisterCommand('runtime_governance_report', function(source, args, rawCommand)
        local report = Runtime.governance.getStatusReport()
        
        print('[governance] === Runtime Governance Report ===')
        print('[governance] Timestamp:', os.date('%Y-%m-%d %H:%M:%S'))
        print('[governance] Tick:', Runtime.getTick())
        print('[governance]')
        print('[governance] CERTIFICATIONS:')
        for pluginName, cert in pairs(report.certifications) do
            print(string.format('[governance]   %s: %s (Level: %s, Violations: %d)',
                pluginName, cert.status, cert.level, cert.violations))
        end
        print('[governance]')
        print('[governance] BUDGETS:')
        for budgetType, budget in pairs(report.budgets) do
            print(string.format('[governance]   %s: Quota %d, Active Plugins: %d',
                budgetType, budget.quota, table.count(budget.usage)))
        end
        print('[governance]')
        print('[governance] TOPOLOGY QUOTAS:')
        for quotaType, limit in pairs(report.topologyQuotas) do
            print(string.format('[governance]   %s: %d', quotaType, limit))
        end
        print('[governance]')
        print('[governance] SANCTIONS:')
        local totalSanctions = 0
        for pluginName, sanctions in pairs(report.sanctions) do
            totalSanctions = totalSanctions + #sanctions
            print(string.format('[governance]   %s: %d active sanctions', pluginName, #sanctions))
        end
        print(string.format('[governance] Total Active Sanctions: %d', totalSanctions))
        print('[governance]')
        print('[governance] AUDIT TRAIL SIZE:', report.auditTrailSize)
        print('[governance] ======================================')
    end, true)
    
    -- /runtime_citizens - View plugin citizenship registry
    RegisterCommand('runtime_citizens', function(source, args, rawCommand)
        local statusFilter = args[1]
        local overview = Runtime.civilization.plugins.getCivilizationOverview()
        
        print('[citizenship] === Plugin Citizenship Registry ===')
        print('[citizenship] Total Citizens:', overview.totalCitizens)
        print('[citizenship] Average Trust Score:', string.format('%.2f', overview.averageTrustScore))
        print('[citizenship] Total Violations:', overview.totalViolations)
        print('[citizenship]')
        print('[citizenship] Status Distribution:')
        for status, count in pairs(overview.statusDistribution) do
            print(string.format('[citizenship]   %s: %d', status, count))
        end
        print('[citizenship]')
        
        if statusFilter then
            print('[citizenship] Citizens with status:', statusFilter)
            local citizens = Runtime.civilization.plugins.getCitizensByStatus(statusFilter)
            for _, pluginName in ipairs(citizens) do
                local citizen = Runtime.civilization.plugins.getCitizen(pluginName)
                print(string.format('[citizenship]   %s: Trust %.2f, Compliance %.2f',
                    pluginName, citizen.trustScore, citizen.complianceScore))
            end
        else
            print('[citizenship] All Citizens:')
            for pluginName, citizen in pairs(Runtime.civilization.plugins.citizenshipRegistry) do
                print(string.format('[citizenship]   %s: %s, Trust %.2f, Compliance %.2f',
                    pluginName, citizen.status, citizen.trustScore, citizen.complianceScore))
            end
        end
        print('[citizenship] ======================================')
    end, true)
    
    -- /runtime_sanctions - View ecosystem sanctions
    RegisterCommand('runtime_sanctions', function(source, args, rawCommand)
        local pluginFilter = args[1]
        
        print('[sanctions] === Ecosystem Sanctions ===')
        
        if pluginFilter then
            local sanctions = Runtime.governance.getSanctions(pluginFilter)
            print('[sanctions] Sanctions for:', pluginFilter)
            for _, sanction in ipairs(sanctions) do
                print(string.format('[sanctions]   %s: %s - %s (Status: %s)',
                    os.date('%H:%M:%S', sanction.timestamp), sanction.type, sanction.reason, sanction.status))
            end
        else
            local report = Runtime.governance.getStatusReport()
            print('[sanctions] All Active Sanctions:')
            for pluginName, sanctions in pairs(report.sanctions) do
                print(string.format('[sanctions]   %s: %d sanctions', pluginName, #sanctions))
                for _, sanction in ipairs(sanctions) do
                    if sanction.status == 'active' then
                        print(string.format('[sanctions]     %s: %s - %s',
                            os.date('%H:%M:%S', sanction.timestamp), sanction.type, sanction.reason))
                    end
                end
            end
        end
        print('[sanctions] ======================================')
    end, true)
    
    -- /runtime_trust_topology - View trust topology map
    RegisterCommand('runtime_trust_topology', function(source, args, rawCommand)
        local pluginFilter = args[1]
        
        print('[trust] === Trust Topology Map ===')
        
        if pluginFilter then
            local citizen = Runtime.civilization.plugins.getCitizen(pluginFilter)
            if not citizen then
                print('[trust] Plugin not found in citizenship registry')
                return
            end
            
            print('[trust] Plugin:', pluginFilter)
            print(string.format('[trust] Status: %s', citizen.status))
            print(string.format('[trust] Trust Score: %.2f', citizen.trustScore))
            print(string.format('[trust] Compliance Score: %.2f', citizen.complianceScore))
            print('[trust]')
            print('[trust] Reputation Components:')
            for metric, value in pairs(citizen.metrics) do
                print(string.format('[trust]   %s: %.2f', metric, value))
            end
            print('[trust]')
            print('[trust] Governance Violations:', citizen.metrics.governanceViolations)
        else
            local overview = Runtime.civilization.plugins.getCivilizationOverview()
            print('[trust] Ecosystem Trust Overview:')
            print(string.format('[trust] Average Trust Score: %.2f', overview.averageTrustScore))
            print('[trust]')
            print('[trust] Trust Distribution:')
            for pluginName, citizen in pairs(Runtime.civilization.plugins.citizenshipRegistry) do
                local statusSymbol = citizen.trustScore >= 0.8 and '★★' or (citizen.trustScore >= 0.6 and '★' or '☆')
                print(string.format('[trust]   %s %s: %.2f (%s)', statusSymbol, pluginName, citizen.trustScore, citizen.status))
            end
        end
        print('[trust] ======================================')
    end, true)
    
    -- /runtime_economy - View orchestration economy dashboard
    RegisterCommand('runtime_economy', function(source, args, rawCommand)
        local pluginFilter = args[1]
        
        print('[economy] === Orchestration Economy Dashboard ===')
        
        if pluginFilter then
            local footprint = Runtime.civilization.economics.getPluginFootprint(pluginFilter)
            if not footprint then
                print('[economy] Plugin footprint not found')
                return
            end
            
            print('[economy] Plugin:', pluginFilter)
            print(string.format('[economy] Scheduler Cost: %.2f', footprint.schedulerCost))
            print(string.format('[economy] Replication Cost: %.2f', footprint.replicationCost))
            print(string.format('[economy] Subscription Cost: %.2f', footprint.subscriptionCost))
            print(string.format('[economy] Transaction Cost: %.2f', footprint.transactionCost))
            print(string.format('[economy] Topology Pressure: %.2f', footprint.topologyPressure))
            print(string.format('[economy] Total Economic Impact: %.2f', footprint.totalEconomicImpact))
        else
            local overview = Runtime.civilization.economics.getEconomicOverview()
            print('[economy] Ecosystem Economic Overview:')
            print(string.format('[economy] Total Scheduler Cost: %.2f', overview.totalSchedulerCost))
            print(string.format('[economy] Total Replication Cost: %.2f', overview.totalReplicationCost))
            print(string.format('[economy] Total Subscription Cost: %.2f', overview.totalSubscriptionCost))
            print(string.format('[economy] Total Transaction Cost: %.2f', overview.totalTransactionCost))
            print(string.format('[economy] Total Topology Pressure: %.2f', overview.totalTopologyPressure))
            print(string.format('[economy] Active Plugins: %d', overview.pluginCount))
            print('[economy]')
            print('[economy] Top Consumers:')
            for resourceType, consumers in pairs(overview.topConsumers) do
                print(string.format('[economy]   %s:', resourceType))
                for i, consumer in ipairs(consumers) do
                    if i <= 5 then -- Show top 5
                        print(string.format('[economy]     %s: %.2f', consumer.plugin, consumer.cost))
                    end
                end
            end
        end
        print('[economy] ======================================')
    end, true)
    
    -- /runtime_budget_pressure - View budget utilization
    RegisterCommand('runtime_budget_pressure', function(source, args, rawCommand)
        local pluginFilter = args[1]
        
        print('[budget] === Budget Utilization ===')
        
        if pluginFilter then
            local budgets = {'scheduler', 'replication', 'subscription', 'transaction'}
            print('[budget] Plugin:', pluginFilter)
            for _, budgetType in ipairs(budgets) do
                local usage = Runtime.governance.getBudgetUsage(pluginFilter, budgetType)
                if usage then
                    local utilization = (usage.used / usage.quota) * 100
                    print(string.format('[budget]   %s: %d/%d (%.1f%% utilized)',
                        budgetType, usage.used, usage.quota, utilization))
                end
            end
        else
            local report = Runtime.governance.getStatusReport()
            print('[budget] Budget Overview:')
            for budgetType, budget in pairs(report.budgets) do
                local totalUsed = 0
                for _, used in pairs(budget.usage) do
                    totalUsed = totalUsed + used
                end
                local utilization = (totalUsed / budget.quota) * 100
                print(string.format('[budget]   %s: %d/%d used (%.1f%%), %d active plugins',
                    budgetType, totalUsed, budget.quota, utilization, table.count(budget.usage)))
            end
        end
        print('[budget] ======================================')
    end, true)
    
    -- /runtime_topology_pressure - View topology pressure analysis
    RegisterCommand('runtime_topology_pressure', function(source, args, rawCommand)
        local pluginFilter = args[1]
        
        print('[topology] === Topology Pressure Analysis ===')
        
        if pluginFilter then
            local pressure = Runtime.civilization.economics.getTopologyPressure(pluginFilter)
            if not pressure then
                print('[topology] Plugin topology pressure not found')
                return
            end
            
            print('[topology] Plugin:', pluginFilter)
            print(string.format('[topology] Current Pressure: %.2f', pressure.current))
            print('[topology]')
            print('[topology] Pressure History (Last 10):')
            local history = pressure.history
            local startIdx = #history - 10
            if startIdx < 1 then startIdx = 1 end
            for i = startIdx, #history do
                local entry = history[i]
                print(string.format('[topology]   Tick %d: %.2f', entry.tick, entry.pressure))
            end
        else
            print('[topology] Ecosystem Topology Pressure:')
            local totalPressure = 0
            local pluginCount = 0
            for pluginName, pressure in pairs(Runtime.civilization.economics.economicState.topologyPressure) do
                totalPressure = totalPressure + pressure.current
                pluginCount = pluginCount + 1
                print(string.format('[topology]   %s: %.2f', pluginName, pressure.current))
            end
            if pluginCount > 0 then
                print(string.format('[topology] Average Topology Pressure: %.2f', totalPressure / pluginCount))
            end
        end
        print('[topology] ======================================')
    end, true)
    
    -- /runtime_civilization_health - Comprehensive civilization health report
    RegisterCommand('runtime_civilization_health', function(source, args, rawCommand)
        print('[civilization] === Runtime Civilization Health Report ===')
        print('[civilization] Timestamp:', os.date('%Y-%m-%d %H:%M:%S'))
        print('[civilization] Tick:', Runtime.getTick())
        print('[civilization]')
        
        -- Governance Health
        print('[civilization] GOVERNANCE HEALTH:')
        local govReport = Runtime.governance.getStatusReport()
        local certCount = table.count(govReport.certifications)
        local sanctionCount = 0
        for _, sanctions in pairs(govReport.sanctions) do
            sanctionCount = sanctionCount + #sanctions
        end
        print(string.format('[civilization]   Certified Plugins: %d', certCount))
        print(string.format('[civilization]   Active Sanctions: %d', sanctionCount))
        print(string.format('[civilization]   Audit Trail Size: %d', govReport.auditTrailSize))
        
        -- Citizenship Health
        print('[civilization]')
        print('[civilization] CITIZENSHIP HEALTH:')
        local civOverview = Runtime.civilization.plugins.getCivilizationOverview()
        print(string.format('[civilization]   Total Citizens: %d', civOverview.totalCitizens))
        print(string.format('[civilization]   Average Trust Score: %.2f', civOverview.averageTrustScore))
        print(string.format('[civilization]   Total Violations: %d', civOverview.totalViolations))
        print('[civilization]   Status Distribution:')
        for status, count in pairs(civOverview.statusDistribution) do
            print(string.format('[civilization]     %s: %d', status, count))
        end
        
        -- Economic Health
        print('[civilization]')
        print('[civilization] ECONOMIC HEALTH:')
        local econOverview = Runtime.civilization.economics.getEconomicOverview()
        print(string.format('[civilization]   Total Economic Impact: %.2f',
            econOverview.totalSchedulerCost + econOverview.totalReplicationCost +
            econOverview.totalSubscriptionCost + econOverview.totalTransactionCost +
            econOverview.totalTopologyPressure))
        print(string.format('[civilization]   Active Economic Participants: %d', econOverview.pluginCount))
        
        -- Intelligence Health
        print('[civilization]')
        print('[civilization] INTELLIGENCE HEALTH:')
        local healthReport = Runtime.intelligence.health.getOverallHealth()
        print(string.format('[civilization]   Overall Health Score: %.2f (%s)',
            healthReport.score, healthReport.classification))
        
        -- Replay Health
        print('[civilization]')
        print('[civilization] REPLAY HEALTH:')
        local journal = Runtime.replayJournal.getJournal()
        local journalSize = 0
        for _ in pairs(journal) do journalSize = journalSize + 1 end
        print(string.format('[civilization]   Journal Entries: %d', journalSize))
        print(string.format('[civilization]   Timeline Available: %s',
            Runtime.replayTimeline.isAvailable() and 'YES' or 'NO'))
        
        print('[civilization]')
        print('[civilization] ======================================')
        print('[civilization] Civilization Health Report Complete')
    end, true)
    
    print('[governance_civilization] Runtime governance civilization tooling initialized')
    print('[governance_civilization] Commands: /runtime_governance_report, /runtime_citizens, /runtime_sanctions, /runtime_trust_topology, /runtime_economy, /runtime_budget_pressure, /runtime_topology_pressure, /runtime_civilization_health')
end)
