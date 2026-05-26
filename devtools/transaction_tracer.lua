-- Runtime Devtools: Transaction Tracer
-- Transaction history, rollback visualization
-- Demonstrates transaction observability

-- Wait for Runtime to be initialized
CreateThread(function()
    while not Runtime or not Runtime.events do
        Wait(100)
    end

    -- Subscribe to transaction events
    Runtime.events.onEvent(Runtime, 'transaction:begin', function(event)
    local tx = event.data.transaction
    print('[transaction_tracer] Transaction started:', tx.id)
    print('[transaction_tracer]   Timestamp:', tx.timestamp)
end, 'transaction_tracer')

Runtime.events.onEvent(Runtime, 'transaction:commit', function(event)
    local tx = event.data.transaction
    print('[transaction_tracer] Transaction committed:', tx.id)
    print('[transaction_tracer]   Diffs applied:', #tx.appliedDiffs)
    print('[transaction_tracer]   Notifications flushed:', #tx.queuedNotifications)
    print('[transaction_tracer]   Replication queued:', #tx.queuedReplication)
end, 'transaction_tracer')

Runtime.events.onEvent(Runtime, 'transaction:rollback', function(event)
    local tx = event.data.transaction
    print('[transaction_tracer] *** Transaction rolled back:', tx.id, '***')
    print('[transaction_tracer]   Diffs reversed:', #tx.inverseDiffs)
    print('[transaction_tracer]   Notifications cancelled:', #tx.queuedNotifications)
    print('[transaction_tracer]   Replication cancelled:', #tx.queuedReplication)
end, 'transaction_tracer')

end) -- End CreateThread

-- Command to show transaction history
RegisterCommand('runtime_tx_history', function(source, args, rawCommand)
    local history = Runtime.getTransactionHistory()
    
    print('[transaction_tracer] === Transaction History ===')
    print('[transaction_tracer] Total Transactions:', #history)
    print('[transaction_tracer]')
    
    for i, tx in ipairs(history) do
        local status = tx.status:upper()
        print(string.format('[transaction_tracer] [%d] TX:%d | %s | Diffs:%d | Time:%d', 
            i, tx.id, status, #tx.appliedDiffs, tx.timestamp))
    end
    
    print('[transaction_tracer] =================================')
end, true)

-- Command to show transaction details
RegisterCommand('runtime_tx', function(source, args, rawCommand)
    local txId = tonumber(args[1])
    local history = Runtime.getTransactionHistory()
    
    if not txId then
        print('[transaction_tracer] Usage: /runtime_tx [transaction_id]')
        return
    end
    
    local tx = nil
    for _, t in ipairs(history) do
        if t.id == txId then
            tx = t
            break
        end
    end
    
    if not tx then
        print('[transaction_tracer] Transaction not found:', txId)
        return
    end
    
    print('[transaction_tracer] === Transaction Details:', tx.id, '===')
    print('[transaction_tracer] Status:', tx.status)
    print('[transaction_tracer] Timestamp:', tx.timestamp)
    print('[transaction_tracer] Applied Diffs:', #tx.appliedDiffs)
    print('[transaction_tracer] Inverse Diffs:', #tx.inverseDiffs)
    print('[transaction_tracer] Buffered Notifications:', #tx.queuedNotifications)
    print('[transaction_tracer] Buffered Replication:', #tx.queuedReplication)
    
    if #tx.appliedDiffs > 0 then
        print('[transaction_tracer] --- Applied Diffs ---')
        for i, diff in ipairs(tx.appliedDiffs) do
            print(string.format('[transaction_tracer]   [%d] %s: %s -> %s', i, diff.path, tostring(diff.old), tostring(diff.value)))
        end
    end
    
    if #tx.inverseDiffs > 0 then
        print('[transaction_tracer] --- Inverse Diffs (for rollback) ---')
        for i, diff in ipairs(tx.inverseDiffs) do
            print(string.format('[transaction_tracer]   [%d] %s: %s -> %s', i, diff.path, tostring(diff.old), tostring(diff.value)))
        end
    end
    
    print('[transaction_tracer] ===================================')
end, true)

-- Command to show recent transaction events
RegisterCommand('runtime_txlog', function(source, args, rawCommand)
    local count = tonumber(args[1]) or 20
    local history = Runtime.getEventHistoryByCategory('transaction')
    local startIdx = math.max(1, #history - count + 1)
    
    print('[transaction_tracer] === Transaction Event Log (Last ' .. count .. ') ===')
    for i = startIdx, #history do
        local evt = history[i]
        local line = string.format('[transaction_tracer] [Tick %d] %s', evt.tick, evt.name)
        
        if evt.data.transaction then
            line = line .. ' | TX: ' .. evt.data.transaction.id
            line = line .. ' | Status: ' .. evt.data.transaction.status
        end
        
        print(line)
    end
    print('[transaction_tracer] ===========================================')
end, true)

-- Command to check if transaction is active
RegisterCommand('runtime_tx_active', function(source, args, rawCommand)
    local active = Runtime.transactionActive()
    
    if active then
        local tx = Runtime.transactionBegin() -- Get current without starting new
        print('[transaction_tracer] Transaction ACTIVE:', tx.id)
    else
        print('[transaction_tracer] No active transaction')
    end
end, true)

print('[devtools] Transaction tracer initialized')
print('[devtools] Commands: /runtime_tx_history, /runtime_tx [id], /runtime_txlog [count], /runtime_tx_active')
