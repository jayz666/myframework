-- Identity domain initialization
-- Registers identity reducers with the runtime

-- Register identity reducers
Runtime.registerReducer('identity', 'createSession', Identity.createSession)
Runtime.registerReducer('identity', 'updateSession', Identity.updateSession)
Runtime.registerReducer('identity', 'deleteSession', Identity.deleteSession)
Runtime.registerReducer('identity', 'setStatus', Identity.setStatus)
Runtime.registerReducer('identity', 'hydrateSession', Identity.hydrateSession)

print('[identity] Reducers registered')
