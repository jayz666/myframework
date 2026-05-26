-- Economy domain reducers
-- PURE functions that return diffs, not mutate state

-- Register money:add reducer
Runtime.registerReducer('money', 'add', function(context, state, action)
    -- Validate action
    if type(action.amount) ~= 'number' then
        return {
            success = false,
            error = 'INVALID_AMOUNT'
        }
    end
    
    -- Check if player exists
    if not state.players[action.source] then
        return {
            success = false,
            error = 'PLAYER_NOT_FOUND'
        }
    end
    
    -- Get current cash value using path utility
    local path = string.format('players.%s.money.cash', action.source)
    local current = Utils.getPath(state, path) or 0
    
    -- Return structured diffs
    return {
        domain = 'money',
        success = true,
        diffs = {
            {
                path = path,
                value = current + action.amount
            }
        }
    }
end)
