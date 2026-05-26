-- Inventory domain initialization
-- Registers inventory reducers with the runtime

-- Register inventory reducers
Runtime.registerReducer('inventory', 'addItem', Inventory.addItem)
Runtime.registerReducer('inventory', 'removeItem', Inventory.removeItem)
Runtime.registerReducer('inventory', 'moveItem', Inventory.moveItem)
Runtime.registerReducer('inventory', 'updateSlot', Inventory.updateSlot)
Runtime.registerReducer('inventory', 'clear', Inventory.clear)
Runtime.registerReducer('inventory', 'initialize', Inventory.initialize)

print('[inventory] Reducers registered')
