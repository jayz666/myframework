-- Basic runtime test
-- Proves: action → reducer → diff → centralized apply

-- Test 1: Create player
print('[test] Creating player 1...')
Runtime.createPlayer(1)
print('[test] Player created:', Runtime.hasPlayer(1))

-- Test 2: Dispatch money:add action
print('[test] Dispatching money:add action...')
local success, result = Runtime.dispatch({
    source = 1,
    type = 'money:add',
    amount = 500
})

print('[test] Dispatch success:', success)
if success then
    print('[test] Action ID:', result.metadata.id)
    print('[test] State version:', Runtime.getState().runtime.version)
else
    print('[test] Dispatch failed:', result.code, result.message)
end

-- Test 3: Verify state mutation using getPlayer()
print('[test] Verifying state mutation...')
local player = Runtime.getPlayer(1)
local cash = player.money.cash
print('[test] Player cash:', cash)

-- Expected output: 500
if cash == 500 then
    print('[test] ✓ SUCCESS: Runtime architecture working correctly')
else
    print('[test] ✗ FAILED: Expected 500, got ' .. tostring(cash))
end
