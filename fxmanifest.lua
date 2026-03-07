fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'HUZ0'
description 'HZ Library helps in common tasks that need to be repeated, such as modern ox_lib notifications.'



client_scripts { 'client/**/*.lua' }
server_scripts { 'server/**/*.lua', '@oxmysql/lib/MySQL.lua' }
shared_scripts { '@ox_lib/init.lua', 'config.lua', 'shared/**/*.lua' }


dependency 'ox_lib'