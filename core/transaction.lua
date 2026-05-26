-- Transaction layer for atomic orchestration
-- Tracks diffs, buffers notifications/replication, rollback via inverse diffs
-- NOT database-style transactions - runtime orchestration transactions

Transaction = {}

-- Initialize transaction system
function Transaction.init(runtime)
    runtime._transaction = {
        active = false,
        current = nil,
        history = {},
        transactionId = 0
    }
end

-- Begin a new transaction
-- Returns transaction context
function Transaction.begin(runtime)
    if runtime._transaction.active then
        runtime.events.emit(runtime, 'transaction:error', {error = 'Transaction already active'}, 'error', 'transaction')
        return nil, 'Transaction already active'
    end
    
    runtime._transaction.transactionId = runtime._transaction.transactionId + 1
    
    runtime._transaction.current = {
        id = runtime._transaction.transactionId,
        timestamp = os.time(),
        appliedDiffs = {},      -- Diffs applied during transaction
        inverseDiffs = {},      -- Inverse diffs for rollback
        queuedNotifications = {}, -- Subscription notifications buffered
        queuedReplication = {},  -- Replication diffs buffered
        status = 'active'
    }
    
    runtime._transaction.active = true
    
    runtime.events.emit(runtime, 'transaction:begin', {transaction = runtime._transaction.current}, 'info', 'transaction')
    
    return runtime._transaction.current
end

-- Commit the current transaction
-- Flushes all buffered operations atomically
function Transaction.commit(runtime)
    if not runtime._transaction.active then
        runtime.events.emit(runtime, 'transaction:error', {error = 'No active transaction'}, 'error', 'transaction')
        return false, 'No active transaction'
    end
    
    local tx = runtime._transaction.current
    tx.status = 'committed'
    
    -- Flush buffered notifications
    for _, notification in ipairs(tx.queuedNotifications) do
        notification.fn()
    end
    
    -- Flush buffered replication
    for _, diff in ipairs(tx.queuedReplication) do
        runtime.replication.queueDiff(runtime, diff, diff.metadata)
    end
    
    -- Add to history
    table.insert(runtime._transaction.history, tx)
    
    -- Reset transaction state
    runtime._transaction.current = nil
    runtime._transaction.active = false
    
    runtime.events.emit(runtime, 'transaction:commit', {transaction = tx}, 'info', 'transaction')
    
    return true, tx
end

-- Rollback the current transaction
-- Uses inverse diffs to undo changes
function Transaction.rollback(runtime)
    if not runtime._transaction.active then
        runtime.events.emit(runtime, 'transaction:error', {error = 'No active transaction'}, 'error', 'transaction')
        return false, 'No active transaction'
    end
    
    local tx = runtime._transaction.current
    
    -- Apply inverse diffs to rollback state changes
    for _, inverseDiff in ipairs(tx.inverseDiffs) do
        runtime.utils.setPath(runtime._state, inverseDiff.path, inverseDiff.value)
    end
    
    -- Clear buffered notifications (don't execute)
    tx.queuedNotifications = {}
    
    -- Clear buffered replication (don't queue)
    tx.queuedReplication = {}
    
    tx.status = 'rolledback'
    
    -- Add to history
    table.insert(runtime._transaction.history, tx)
    
    -- Reset transaction state
    runtime._transaction.current = nil
    runtime._transaction.active = false
    
    runtime.events.emit(runtime, 'transaction:rollback', {transaction = tx}, 'warning', 'transaction')
    
    return true, tx
end

-- Record a diff and its inverse within the current transaction
function Transaction.recordDiff(runtime, diff)
    if not runtime._transaction.active then
        return false
    end
    
    local tx = runtime._transaction.current
    
    -- Record applied diff
    table.insert(tx.appliedDiffs, diff)
    
    -- Record inverse diff for rollback
    table.insert(tx.inverseDiffs, {
        path = diff.path,
        value = diff.old,  -- Inverse: restore old value
        old = diff.value
    })
    
    return true
end

-- Queue a subscription notification during transaction
function Transaction.queueNotification(runtime, notificationFn)
    if not runtime._transaction.active then
        return false
    end
    
    table.insert(runtime._transaction.current.queuedNotifications, {
        fn = notificationFn
    })
    
    return true
end

-- Queue a replication diff during transaction
function Transaction.queueReplication(runtime, diff, metadata)
    if not runtime._transaction.active then
        return false
    end
    
    table.insert(runtime._transaction.current.queuedReplication, {
        path = diff.path,
        value = diff.value,
        old = diff.old,
        metadata = metadata
    })
    
    return true
end

-- Get current transaction context
function Transaction.getCurrent(runtime)
    return runtime._transaction.current
end

-- Check if transaction is active
function Transaction.isActive(runtime)
    return runtime._transaction.active
end

-- Get transaction history
function Transaction.getHistory(runtime)
    return runtime._transaction.history
end

-- Global registration (no return - fxmanifest load order determines availability)
