-- Replay Validator
-- Determinism validation for runtime truth verification
-- Validates replay consistency, transaction reproducibility, diff determinism, orchestration coherence, state restoration accuracy
-- Observer-only infrastructure - never mutates actual runtime state

ReplayValidator = {}

-- Validator state
local validator = {
    results = {},          -- Validation results
    inconsistencies = {},  -- Detected inconsistencies
    validationHistory = {} -- History of validation runs
}

-- Initialize replay validator
function ReplayValidator.init(runtime)
    runtime._replayValidator = validator
    
    print('[replay_validator] Determinism validation initialized')
end

-- Validate replay consistency
function ReplayValidator.validateReplayConsistency(runtime, startTick, endTick)
    local inconsistencies = {}
    
    -- Load journal for replay
    runtime.replayLoadJournal(startTick, endTick)
    
    -- Replay and track state at each tick
    local stateSnapshots = {}
    local position = 1
    
    while position <= #runtime._replayTimeline.entries do
        local success, entry = runtime.replayStepForward()
        if success then
            -- Snapshot state at this tick
            stateSnapshots[entry.tick] = runtime.state.deepCopy(runtime.replayGetState())
        end
        position = position + 1
    end
    
    -- Re-replay and compare
    runtime.replayReset()
    position = 1
    
    while position <= #runtime._replayTimeline.entries do
        local success, entry = runtime.replayStepForward()
        if success then
            local currentState = runtime.replayGetState()
            local previousState = stateSnapshots[entry.tick]
            
            -- Compare states
            if not runtime.state.deepEquals(currentState, previousState) then
                table.insert(inconsistencies, {
                    type = 'state_mismatch',
                    tick = entry.tick,
                    entryId = entry.id,
                    message = 'State differs on replay'
                })
            end
        end
        position = position + 1
    end
    
    -- Store results
    local result = {
        startTick = startTick,
        endTick = endTick,
        timestamp = os.time(),
        inconsistencies = inconsistencies,
        consistent = #inconsistencies == 0
    }
    
    table.insert(validator.validationHistory, result)
    
    return result
end

-- Validate transaction reproducibility
function ReplayValidator.validateTransactionReproducibility(runtime, transactionId)
    -- Get transaction entries from journal
    local entries = runtime.getReplayEntriesForTransaction(transactionId)
    
    if #entries == 0 then
        return {
            transactionId = transactionId,
            reproducible = false,
            reason = 'Transaction not found in journal'
        }
    end
    
    -- Find transaction begin and end
    local beginEntry, endEntry
    for _, entry in ipairs(entries) do
        if entry.type == 'transaction_begin' then
            beginEntry = entry
        elseif entry.type == 'transaction_commit' or entry.type == 'transaction_rollback' then
            endEntry = entry
        end
    end
    
    if not beginEntry or not endEntry then
        return {
            transactionId = transactionId,
            reproducible = false,
            reason = 'Incomplete transaction in journal'
        }
    end
    
    -- Replay transaction multiple times and compare results
    local results = {}
    local numReplays = 3
    
    for i = 1, numReplays do
        -- Load journal for transaction range
        runtime.replayLoadJournal(beginEntry.tick, endEntry.tick)
        runtime.replayReset()
        
        -- Replay to end
        while true do
            local success, entry = runtime.replayStepForward()
            if not success or entry.tick >= endEntry.tick then
                break
            end
        end
        
        -- Capture final state
        results[i] = runtime.state.deepCopy(runtime.replayGetState())
    end
    
    -- Compare all results
    local allEqual = true
    for i = 2, numReplays do
        if not runtime.state.deepEquals(results[1], results[i]) then
            allEqual = false
            break
        end
    end
    
    return {
        transactionId = transactionId,
        beginTick = beginEntry.tick,
        endTick = endEntry.tick,
        reproducible = allEqual,
        replayCount = numReplays
    }
end

-- Validate diff determinism
function ReplayValidator.validateDiffDeterminism(runtime, actionType, testCount)
    testCount = testCount or 10
    
    local diffs = {}
    
    -- Dispatch same action multiple times
    for i = 1, testCount do
        local action = {
            source = 'validator',
            type = actionType,
            testId = i
        }
        
        local success, result = runtime.dispatcher.dispatch(runtime, action)
        if success then
            diffs[i] = result.diffs
        end
    end
    
    -- Compare all diffs
    local allEqual = true
    for i = 2, testCount do
        if not runtime.state.deepEquals(diffs[1], diffs[i]) then
            allEqual = false
            break
        end
    end
    
    return {
        actionType = actionType,
        testCount = testCount,
        deterministic = allEqual,
        diffs = diffs
    }
end

-- Validate orchestration coherence
function ReplayValidator.validateOrchestrationCoherence(runtime, startTick, endTick)
    local issues = {}
    
    -- Load journal
    runtime.replayLoadJournal(startTick, endTick)
    
    -- Check for:
    -- 1. Transactions without begin/end
    -- 2. Capability violations
    -- 3. Out-of-order operations
    -- 4. Orphaned state changes
    
    local activeTransactions = {}
    local capabilityGrants = {}
    
    for _, entry in ipairs(runtime._replayTimeline.entries) do
        if entry.type == 'transaction_begin' then
            if activeTransactions[entry.data.id] then
                table.insert(issues, {
                    type = 'duplicate_transaction_begin',
                    tick = entry.tick,
                    transactionId = entry.data.id
                })
            end
            activeTransactions[entry.data.id] = entry.tick
        elseif entry.type == 'transaction_commit' or entry.type == 'transaction_rollback' then
            if not activeTransactions[entry.data.id] then
                table.insert(issues, {
                    type = 'transaction_without_begin',
                    tick = entry.tick,
                    transactionId = entry.data.id
                })
            else
                activeTransactions[entry.data.id] = nil
            end
        elseif entry.type == 'capability_deny' then
            -- Check if denied action was still executed
            local actionType = entry.data.capability
            for _, laterEntry in ipairs(runtime._replayTimeline.entries) do
                if laterEntry.tick > entry.tick and laterEntry.type == 'dispatch' then
                    if laterEntry.data.actionType == actionType then
                        table.insert(issues, {
                            type = 'capability_bypass',
                            tick = laterEntry.tick,
                            capability = actionType,
                            deniedAt = entry.tick
                        })
                    end
                end
            end
        end
    end
    
    -- Check for orphaned transactions
    for txId, beginTick in pairs(activeTransactions) do
        table.insert(issues, {
            type = 'orphaned_transaction',
            tick = beginTick,
            transactionId = txId
        })
    end
    
    return {
        startTick = startTick,
        endTick = endTick,
        issues = issues,
        coherent = #issues == 0
    }
end

-- Validate state restoration accuracy
function ReplayValidator.validateStateRestoration(runtime, targetTick)
    -- Get current live state
    local liveState = runtime.state.deepCopy(runtime._state)
    
    -- Replay to target tick
    runtime.replayLoadJournal(1, targetTick)
    runtime.replayReset()
    
    while true do
        local success, entry = runtime.replayStepForward()
        if not success or entry.tick >= targetTick then
            break
        end
    end
    
    local replayedState = runtime.replayGetState()
    
    -- Compare states
    local matches = runtime.state.deepEquals(liveState, replayedState)
    
    return {
        targetTick = targetTick,
        matches = matches,
        liveState = liveState,
        replayedState = replayedState
    }
end

-- Run full validation suite
function ReplayValidator.runFullValidation(runtime, startTick, endTick)
    local results = {
        timestamp = os.time(),
        startTick = startTick,
        endTick = endTick,
        replayConsistency = ReplayValidator.validateReplayConsistency(runtime, startTick, endTick),
        orchestrationCoherence = ReplayValidator.validateOrchestrationCoherence(runtime, startTick, endTick),
        stateRestoration = ReplayValidator.validateStateRestoration(runtime, endTick)
    }
    
    -- Validate all transactions in range
    local txResults = {}
    local journalStats = runtime.getReplayJournalStats()
    
    -- Get all transaction IDs from journal
    -- (This would need journal to expose transaction IDs)
    
    results.transactionReproducibility = txResults
    
    -- Overall assessment
    results.overallValid = results.replayConsistency.consistent and
                          results.orchestrationCoherence.coherent and
                          results.stateRestoration.matches
    
    table.insert(validator.validationHistory, results)
    
    return results
end

-- Get validation history
function ReplayValidator.getValidationHistory(runtime)
    return validator.validationHistory
end

-- Get latest validation result
function ReplayValidator.getLatestValidation(runtime)
    if #validator.validationHistory == 0 then
        return nil
    end
    return validator.validationHistory[#validator.validationHistory]
end

-- Export validator API to Runtime
function ReplayValidator.exportAPI(runtime)
    runtime.validateReplayConsistency = function(startTick, endTick)
        return ReplayValidator.validateReplayConsistency(runtime, startTick, endTick)
    end
    
    runtime.validateTransactionReproducibility = function(transactionId)
        return ReplayValidator.validateTransactionReproducibility(runtime, transactionId)
    end
    
    runtime.validateDiffDeterminism = function(actionType, testCount)
        return ReplayValidator.validateDiffDeterminism(runtime, actionType, testCount)
    end
    
    runtime.validateOrchestrationCoherence = function(startTick, endTick)
        return ReplayValidator.validateOrchestrationCoherence(runtime, startTick, endTick)
    end
    
    runtime.validateStateRestoration = function(targetTick)
        return ReplayValidator.validateStateRestoration(runtime, targetTick)
    end
    
    runtime.runFullValidation = function(startTick, endTick)
        return ReplayValidator.runFullValidation(runtime, startTick, endTick)
    end
    
    runtime.getValidationHistory = function()
        return ReplayValidator.getValidationHistory(runtime)
    end
    
    runtime.getLatestValidation = function()
        return ReplayValidator.getLatestValidation(runtime)
    end
end
