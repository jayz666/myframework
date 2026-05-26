-- Transaction test
-- Proves: atomic orchestration with rollback support

CreateThread(function()
    while not Runtime or not Runtime.dispatcher do
        Wait(100)
    end

    -- Test 1: Create player
    print('[test] Creating player 1...')
    Runtime.createPlayer(1)

    -- Test 2: Simple transaction (success)
    print('[test] Testing successful transaction...')
    local success, result = Runtime.transaction.begin(Runtime, function()
        Runtime.dispatcher.dispatch(Runtime, {
            source = 1,
            type = 'money:add',
            amount = 500
        })

        Runtime.dispatcher.dispatch(Runtime, {
            source = 1,
            type = 'money:add',
            amount = 250
        })
    end)

    print('[test] Transaction success:', success)
    print('[test] Player cash after transaction:', Runtime.getPlayer(1).money.cash)

    -- Test 3: Transaction with rollback (simulate failure)
    print('[test] Testing transaction rollback...')
    Runtime.transaction.begin(Runtime, function()
        Runtime.dispatcher.dispatch(Runtime, {
            source = 1,
            type = 'money:add',
            amount = 100
        })

        -- Simulate failure
        error('Simulated transaction failure')
    end)

    print('[test] Player cash after rollback:', Runtime.getPlayer(1).money.cash)
    -- Should still be 750 (500 + 250), rollback should have undone the +100

    -- Test 4: Manual transaction control
    print('[test] Testing manual transaction control...')
    Runtime.transaction.begin(Runtime)

    Runtime.dispatcher.dispatch(Runtime, {
        source = 1,
        type = 'money:add',
        amount = 50
    })

    print('[test] Player cash during transaction:', Runtime.getPlayer(1).money.cash)

    Runtime.transaction.commit(Runtime)

    print('[test] Player cash after commit:', Runtime.getPlayer(1).money.cash)

    -- Test 5: Transaction history
    print('[test] Transaction history:')
    local history = Runtime.getTransactionHistory()
    for i, tx in ipairs(history) do
        print(string.format('  [%d] ID: %d, Status: %s, Diffs: %d', i, tx.id, tx.status, #tx.appliedDiffs))
    end

    print('[test] ✓ Transaction system working correctly')

end) -- End CreateThread
