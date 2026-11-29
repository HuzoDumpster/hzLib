fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'HUZ0'
description 'Shared base for hze scripts'
version '2.0.0'

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua',
    'shared/*.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/framework/esx.lua',
    'server/framework/qbox.lua',
    'server/framework/qb.lua',
    'server/crossFrameworkActions.lua',
    'server/player.lua',
    'server/items.lua',
    'server/vehicles.lua',
    'server/buckets.lua',
    'server/logs.lua',
    'server/notifications.lua',
    'server/getClosest.lua',
    'server/random.lua',
}

client_scripts {
    'client/framework/esx.lua',
    'client/framework/qbox.lua',
    'client/framework/qb.lua',
    'client/player.lua',
    'client/buckets.lua',
    'client/notifications.lua',
    'client/ui.lua',
    'client/target.lua',
    'client/interactions.lua',
    'client/getClosest.lua',
    'client/textures.lua',
    'client/random.lua',
}

files {
    'init.lua',
    'web/icons/*.png',
}

dependencies {
    'ox_lib',
    'oxmysql',
}

escrow_ignore {
    'init.lua',
    'config.lua',
}
