fx_version 'cerulean'
game 'gta5'

lua54 'yes'

server_scripts {
    'core/utils.lua',
    'core/state.lua',
    'core/reducer.lua',
    'core/dispatcher.lua',
    'core/subscription.lua',
    'core/scheduler.lua',
    'core/replication.lua',
    'core/transaction.lua',
    'core/events.lua',
    'core/capability.lua',
    'core/plugin.lua',
    'core/ui.lua',
    'core/analytics_scheduler.lua',
    'core/analytics_replication.lua',
    'core/analytics_subscriptions.lua',
    'core/analytics_transactions.lua',
    'core/replay_journal.lua',
    'core/replay_timeline.lua',
    'core/replay_engine.lua',
    'core/replay_validator.lua',
    'core/intelligence_anomalies.lua',
    'core/intelligence_anticheat.lua',
    'core/intelligence_behavior.lua',
    'core/intelligence_health.lua',
    'core/governance.lua',
    'core/civilization_plugins.lua',
    'core/civilization_economics.lua',
    'core/federation.lua',

    'init.lua',

    'domains/**/*.lua',

    'examples/basic.lua',
    'examples/subscription.lua',
    'examples/transaction.lua',
    'examples/identity.lua',
    'examples/inventory.lua',
    'examples/ui.lua',
    'examples/entities.lua',

    'stress/scheduler_chaos.lua',
    'stress/entity_mass.lua',
    'stress/malicious_plugin.lua',
    'stress/replay_validation.lua',

    'devtools/state_inspector.lua',
    'devtools/event_timeline.lua',
    'devtools/replication_monitor.lua',
    'devtools/capability_audit.lua',
    'devtools/transaction_tracer.lua',
    'devtools/enforcement.lua',
    'devtools/runtime_analytics.lua',
    'devtools/replay_viewer.lua',
    'devtools/runtime_forensics.lua',
    'devtools/governance_civilization.lua'
}
