-- Entity domain initialization
-- Registers entity reducers with the runtime

-- Register entity reducers
Runtime.registerReducer('entities', 'create', Entities.create)
Runtime.registerReducer('entities', 'update', Entities.update)
Runtime.registerReducer('entities', 'delete', Entities.delete)
Runtime.registerReducer('entities', 'setStatus', Entities.setStatus)
Runtime.registerReducer('entities', 'move', Entities.move)
Runtime.registerReducer('entities', 'transferOwnership', Entities.transferOwnership)

print('[entities] Reducers registered')
