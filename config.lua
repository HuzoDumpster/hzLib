Config = {}

Config.Debug = false
Config.Framework = 'auto'

Config.FrameworkNames = {
    ESX = 'es_extended',
    QB = 'qb-core',
    QBOX = 'qbx_core',
}
Config.InventoryNames = {
    OX_Inventory = 'ox_inventory',
    QS_Inventory = 'qs-inventory',
}

Config.Buckets = {
    min        = 1000,
    max        = 60000,
    reserved   = { 0 },
    lockdown   = 'relaxed',
    population = false,
}

Config.Admin = {
    ace    = 'hzelib.admin',
    groups = { 'admin', 'superadmin' },
}

Config.Logs = {
    resource = 'logs',
}

Config.VehicleKeys = 'auto'
