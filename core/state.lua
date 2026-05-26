-- Centralized authoritative runtime state
-- State structure: Runtime.state.players[source], Runtime.state.runtime

State = {}

-- Initialize state structure with runtime metadata
function State.init(runtime)
    runtime.state = {
        players = {},
        runtime = {
            version = 0,
            ticks = 0
        }
    }
end

-- Check if player state exists
function State.hasPlayer(runtime, source)
    return runtime.state.players[source] ~= nil
end

-- Create player state entry
-- Returns existing state if already present
-- Example: Runtime.createPlayer(1)
function State.createPlayer(runtime, source)
    if State.hasPlayer(runtime, source) then
        return runtime.state.players[source]
    end
    
    runtime.state.players[source] = {}
    return runtime.state.players[source]
end

-- Remove player state entry
-- Example: Runtime.removePlayer(1)
function State.removePlayer(runtime, source)
    runtime.state.players[source] = nil
end

-- Global registration (no return - fxmanifest load order determines availability)
