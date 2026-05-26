# Myserver Runtime Standards

**Runtime Constitution** - These standards are enforced to prevent ecosystem entropy and maintain architectural purity.

---

## Reducer Rules

**MANDATORY:**
- PURE only - no side effects
- Deterministic only - same input = same output
- Diff return only - never mutate state directly
- No async operations
- No I/O operations (DB, files, network)
- No networking calls
- No external API calls
- No random values
- No time-based logic (use context metadata)

**FORBIDDEN:**
- Direct state mutation
- Database queries
- HTTP requests
- TriggerClientEvent/TriggerServerEvent
- Exports
- Global variable access
- File I/O
- os.execute, os.time inside reducer logic

**CORRECT:**
```lua
function MyReducer(context, state, action)
    return {
        {
            path = 'players.1.money',
            value = 1000
        }
    }
end
```

**INCORRECT:**
```lua
function MyReducer(context, state, action)
    state.players[1].money = 1000  -- FORBIDDEN: direct mutation
    MySQL.query(...)  -- FORBIDDEN: I/O
    TriggerClientEvent(...)  -- FORBIDDEN: networking
end
```

---

## State Rules

**MANDATORY:**
- Normalized structure
- Domain-owned paths
- No hidden mutation
- No cached mutable mirrors
- Immutable diffs (old/new values)
- Centralized mutation through dispatcher

**PATH CONVENTIONS:**
- `players.{source}.{domain}.{path}` - Player state
- `sessions.{source}.{path}` - Session state
- `entities.{id}.{path}` - Entity state
- `runtime.{path}` - Runtime metadata

**FORBIDDEN:**
- Direct state access outside runtime
- Mutable state mirrors
- State mutation outside dispatcher
- Hidden state in global variables
- State caching without invalidation

**CORRECT:**
```lua
-- Read state through runtime API
local state = Runtime.getState()
local money = state.players[1].money

-- Mutate through dispatch only
Runtime.dispatch({
    source = 1,
    type = 'money:set',
    amount = 1000
})
```

**INCORRECT:**
```lua
-- FORBIDDEN: Direct mutation
Runtime._state.players[1].money = 1000

-- FORBIDDEN: Mutable mirrors
local playerState = Runtime._state.players[1]
playerState.money = 1000
```

---

## Replication Rules

**MANDATORY:**
- Replication through subscriptions only
- No direct networking
- No manual sync events
- No TriggerClientEvent for state sync
- Replication channels for selective sync
- Buffer-based batching

**FORBIDDEN:**
- TriggerClientEvent for state changes
- Manual replication logic
- Bypassing replication queues
- Direct network calls from domains
- State sync outside replication system

**CORRECT:**
```lua
-- Subscribe client to replication channel
Runtime.replicationSubscribe(source, 'players.1.inventory.*')

-- State changes auto-replicate via subscription
Runtime.dispatch({
    source = 1,
    type = 'inventory:addItem',
    itemId = 'water'
})
```

**INCORRECT:**
```lua
-- FORBIDDEN: Manual networking
Runtime.dispatch({...})
TriggerClientEvent('inventory:update', source, data)

-- FORBIDDEN: Bypassing replication
Runtime.replicationSend(source, data)
```

---

## Transaction Rules

**MANDATORY:**
- Multi-step mutations MUST use transactions
- No partial mutation orchestration
- Atomic commit/rollback
- Buffered side effects
- Transaction history for replay

**FORBIDDEN:**
- Multi-step mutations without transactions
- Partial state updates
- Manual rollback logic
- Side effects outside transaction buffering

**CORRECT:**
```lua
Runtime.transaction(function()
    Runtime.dispatch({type = 'inventory:removeItem', ...})
    Runtime.dispatch({type = 'inventory:addItem', ...})
    Runtime.dispatch({type = 'money:set', ...})
end)
-- All commit atomically or rollback on error
```

**INCORRECT:**
```lua
-- FORBIDDEN: Multi-step without transaction
Runtime.dispatch({type = 'inventory:removeItem', ...})
Runtime.dispatch({type = 'inventory:addItem', ...})
-- If second fails, first is not rolled back
```

---

## Capability Rules

**MANDATORY:**
- Dispatch requires capability check
- Authority enforced by runtime
- Wildcard capabilities for plugins
- Grant metadata (who, when, why)
- Denial telemetry

**FORBIDDEN:**
- Bypassing capability checks
- Direct dispatch without authority
- Capability escalation
- Anonymous capability grants

**CORRECT:**
```lua
-- Grant capability
Runtime.grantCapability('banking_plugin', 'dispatch.money', 'admin', 'Banking operations')

-- Dispatch checks capability automatically
Runtime.dispatch({
    source = 1,
    resource = 'banking_plugin',
    type = 'money:add',
    amount = 500
})
```

**INCORRECT:**
```lua
-- FORBIDDEN: Bypassing authority
Runtime.dispatch({
    source = 1,
    type = 'money:add',
    amount = 5000000  -- No capability check
})
```

---

## Subscription Rules

**MANDATORY:**
- Subscriptions for reactivity only
- No state mutation in callbacks
- No dispatch in callbacks (use scheduler)
- Wildcard support for flexibility
- Owner tracking for cleanup

**FORBIDDEN:**
- State mutation in subscription callbacks
- Dispatch in callbacks (creates loops)
- Infinite callback chains
- Unsubscribed callbacks causing leaks

**CORRECT:**
```lua
-- Subscribe to state changes
Runtime.subscribe('players.1.money', function(change)
    -- Update UI only - no state mutation
    SendNUIMessage({type = 'moneyUpdate', value = change.value})
end, 'ui_system')
```

**INCORRECT:**
```lua
-- FORBIDDEN: State mutation in callback
Runtime.subscribe('players.1.money', function(change)
    Runtime.dispatch({type = 'money:set', ...})  -- Creates loop
end)
```

---

## Persistence Rules

**MANDATORY:**
- Persistence as reactive observer
- Subscribe to state changes
- Queue DB operations
- No DB calls in reducers
- No DB calls in lifecycle handlers

**FORBIDDEN:**
- DB calls in reducers
- DB calls in dispatch pipeline
- Synchronous persistence
- Direct DB from domains

**CORRECT:**
```lua
-- Subscribe to identity changes
Runtime.subscribe('sessions.*', function(change)
    -- Queue DB operation
    persistenceQueue.save(change)
end, 'identity_persistence')
```

**INCORRECT:**
```lua
-- FORBIDDEN: DB in reducer
function MyReducer(context, state, action)
    MySQL.query(...)  -- FORBIDDEN
    return diffs
end
```

---

## Plugin Rules

**MANDATORY:**
- Plugins use scoped API only
- No kernel internal access
- Capability-based authority
- No direct state mutation
- No direct networking

**FORBIDDEN:**
- Accessing Runtime._ internals
- Bypassing capability system
- Direct state mutation
- Direct networking calls

**CORRECT:**
```lua
-- Plugin uses scoped API
local runtime = Runtime.plugin('my_plugin')
runtime.dispatch({type = 'money:add', ...})
runtime.subscribe('players.1.money', callback)
```

**INCORRECT:**
```lua
-- FORBIDDEN: Kernel internal access
Runtime._state.players[1].money = 1000
Runtime._scheduler.queueImmediate(...)
```

---

## Enforcement

**Violations are detected by:**
- State mutation detector tooling
- Reducer purity validator
- Networking violation scanner
- Capability denial telemetry
- Event stream analysis

**Consequences:**
- Runtime warnings
- Capability revocation
- Plugin isolation
- Ecosystem rejection

---

## Philosophy

**The runtime is:**
- An execution substrate
- A deterministic orchestration platform
- An authority enforcement layer
- An observability infrastructure

**The runtime is NOT:**
- A framework with helper APIs
- A collection of convenience functions
- A callback orchestration system
- A mutable state manager

**Domains are:**
- Small declarative orchestration modules
- PURE reducer declarations
- State transformation logic only

**Domains are NOT:**
- Mini-frameworks
- Service locators
- Export trees
- Mutable object managers

---

**These standards are enforced to prevent ecosystem entropy.**
