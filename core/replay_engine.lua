-- Replay Engine
-- Runtime time travel for deterministic orchestration archaeology
-- Pause runtime, rewind timeline, replay transactions, inspect historical state, step orchestration forward/backward
-- Observer-only infrastructure - never mutates actual runtime state

ReplayEngine = {}

-- Engine state
local engine = {
    mode = 'live',           -- 'live', 'paused', 'replay', 'inspect'
    savedState = nil,        -- Snapshot of live state before replay
    savedTick = 0,           -- Snapshot of tick before replay
    replayTick = 0,          -- Current replay tick
    replaySpeed = 1,         -- Replay speed multiplier
    autoReplay = false,      -- Auto-advance replay
    breakpoints = {}         -- Tick breakpoints for inspection
}

-- Initialize replay engine
function ReplayEngine.init(runtime)
    runtime._replayEngine = engine
    
    print('[replay_engine] Runtime time travel engine initialized')
end

-- Save current runtime state snapshot
function ReplayEngine.saveSnapshot(runtime)
    engine.savedState = runtime.state.deepCopy(runtime._state)
    engine.savedTick = runtime.scheduler.getTick(runtime)
    
    print('[replay_engine] State snapshot saved at tick ' .. engine.savedTick)
end

-- Restore runtime state from snapshot
function ReplayEngine.restoreSnapshot(runtime)
    if not engine.savedState then
        return false, 'No snapshot available'
    end
    
    -- Restore state
    runtime._state = runtime.state.deepCopy(engine.savedState)
    
    -- Restore tick
    runtime.scheduler.setTick(runtime, engine.savedTick)
    
    print('[replay_engine] State snapshot restored to tick ' .. engine.savedTick)
    return true
end

-- Pause runtime (freeze orchestration)
function ReplayEngine.pause(runtime)
    if engine.mode == 'paused' then
        return false, 'Already paused'
    end
    
    engine.mode = 'paused'
    runtime.scheduler.pause(runtime)
    
    print('[replay_engine] Runtime paused at tick ' .. runtime.scheduler.getTick(runtime))
    return true
end

-- Resume runtime
function ReplayEngine.resume(runtime)
    if engine.mode ~= 'paused' then
        return false, 'Not paused'
    end
    
    engine.mode = 'live'
    runtime.scheduler.resume(runtime)
    
    print('[replay_engine] Runtime resumed')
    return true
end

-- Enter replay mode
function ReplayEngine.enterReplayMode(runtime, startTick, endTick)
    if engine.mode == 'replay' then
        return false, 'Already in replay mode'
    end
    
    -- Save current state
    ReplayEngine.saveSnapshot(runtime)
    
    -- Load journal for replay
    runtime.replayLoadJournal(startTick, endTick)
    
    -- Reset timeline
    runtime.replayReset()
    
    engine.mode = 'replay'
    engine.replayTick = startTick
    
    print('[replay_engine] Entered replay mode (tick ' .. startTick .. ' to ' .. endTick .. ')')
    return true
end

-- Exit replay mode and restore live state
function ReplayEngine.exitReplayMode(runtime)
    if engine.mode ~= 'replay' then
        return false, 'Not in replay mode'
    end
    
    -- Restore snapshot
    local success, err = ReplayEngine.restoreSnapshot(runtime)
    if not success then
        return false, err
    end
    
    engine.mode = 'live'
    engine.replayTick = 0
    
    print('[replay_engine] Exited replay mode, restored live state')
    return true
end

-- Step forward in replay
function ReplayEngine.stepForward(runtime)
    if engine.mode ~= 'replay' then
        return false, 'Not in replay mode'
    end
    
    local success, entry = runtime.replayStepForward()
    if success then
        engine.replayTick = entry.tick
    end
    
    return success, entry
end

-- Step backward in replay
function ReplayEngine.stepBackward(runtime)
    if engine.mode ~= 'replay' then
        return false, 'Not in replay mode'
    end
    
    local success, entry = runtime.replayStepBackward()
    if success then
        engine.replayTick = entry.tick
    end
    
    return success, entry
end

-- Jump to specific tick in replay
function ReplayEngine.jumpToTick(runtime, targetTick)
    if engine.mode ~= 'replay' then
        return false, 'Not in replay mode'
    end
    
    local success, tick = runtime.replayJumpToTick(targetTick)
    if success then
        engine.replayTick = tick
    end
    
    return success, tick
end

-- Get historical state at current replay position
function ReplayEngine.getHistoricalState(runtime)
    if engine.mode ~= 'replay' then
        return nil, 'Not in replay mode'
    end
    
    return runtime.replayGetState()
end

-- Inspect state at specific tick (without leaving replay mode)
function ReplayEngine.inspectTick(runtime, targetTick)
    if engine.mode ~= 'replay' then
        return nil, 'Not in replay mode'
    end
    
    -- Save current position
    local currentPosition = runtime.replayGetPosition()
    
    -- Jump to target tick
    local success = runtime.replayJumpToTick(targetTick)
    if not success then
        return nil, 'Failed to jump to tick'
    end
    
    -- Get state at target tick
    local state = runtime.replayGetState()
    
    -- Restore position
    runtime.replayJumpToTick(currentPosition.tick)
    
    return state
end

-- Set replay speed
function ReplayEngine.setReplaySpeed(runtime, speed)
    engine.replaySpeed = speed
    print('[replay_engine] Replay speed set to ' .. speed .. 'x')
    return true
end

-- Toggle auto-replay
function ReplayEngine.toggleAutoReplay(runtime)
    engine.autoReplay = not engine.autoReplay
    print('[replay_engine] Auto-replay ' .. (engine.autoReplay and 'enabled' or 'disabled'))
    return true
end

-- Add breakpoint at tick
function ReplayEngine.addBreakpoint(runtime, tick)
    engine.breakpoints[tick] = true
    print('[replay_engine] Breakpoint added at tick ' .. tick)
    return true
end

-- Remove breakpoint at tick
function ReplayEngine.removeBreakpoint(runtime, tick)
    engine.breakpoints[tick] = nil
    print('[replay_engine] Breakpoint removed at tick ' .. tick)
    return true
end

-- Clear all breakpoints
function ReplayEngine.clearBreakpoints(runtime)
    engine.breakpoints = {}
    print('[replay_engine] All breakpoints cleared')
    return true
end

-- Get engine status
function ReplayEngine.getStatus(runtime)
    return {
        mode = engine.mode,
        savedTick = engine.savedTick,
        replayTick = engine.replayTick,
        replaySpeed = engine.replaySpeed,
        autoReplay = engine.autoReplay,
        breakpointCount = #engine.breakpoints,
        timelinePosition = runtime.replayGetPosition(),
        timelineStats = runtime.replayGetStats()
    }
end

-- Export engine API to Runtime
function ReplayEngine.exportAPI(runtime)
    runtime.replayPause = function()
        return ReplayEngine.pause(runtime)
    end
    
    runtime.replayResume = function()
        return ReplayEngine.resume(runtime)
    end
    
    runtime.replayEnter = function(startTick, endTick)
        return ReplayEngine.enterReplayMode(runtime, startTick, endTick)
    end
    
    runtime.replayExit = function()
        return ReplayEngine.exitReplayMode(runtime)
    end
    
    runtime.replayStep = function()
        return ReplayEngine.stepForward(runtime)
    end
    
    runtime.replayStepBack = function()
        return ReplayEngine.stepBackward(runtime)
    end
    
    runtime.replayRewind = function(tick)
        return ReplayEngine.jumpToTick(runtime, tick)
    end
    
    runtime.replayGetHistoricalState = function()
        return ReplayEngine.getHistoricalState(runtime)
    end
    
    runtime.replayInspectTick = function(tick)
        return ReplayEngine.inspectTick(runtime, tick)
    end
    
    runtime.replaySetSpeed = function(speed)
        return ReplayEngine.setReplaySpeed(runtime, speed)
    end
    
    runtime.replayToggleAuto = function()
        return ReplayEngine.toggleAutoReplay(runtime)
    end
    
    runtime.replayAddBreakpoint = function(tick)
        return ReplayEngine.addBreakpoint(runtime, tick)
    end
    
    runtime.replayRemoveBreakpoint = function(tick)
        return ReplayEngine.removeBreakpoint(runtime, tick)
    end
    
    runtime.replayClearBreakpoints = function()
        return ReplayEngine.clearBreakpoints(runtime)
    end
    
    runtime.replayGetStatus = function()
        return ReplayEngine.getStatus(runtime)
    end
end
