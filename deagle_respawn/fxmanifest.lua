fx_version 'cerulean'

game 'gta5'

name 'deagle_respawn'
author 'cursor-agent'
description 'Respawn players inside deagle zone using spawnmanager'
version '1.0.0'

lua54 'yes'

shared_scripts {
    'config.lua'
}

client_scripts {
    '@es_extended/locale.lua',
    'client.lua'
}

server_scripts {
    '@mysql-async/lib/MySQL.lua',
    '@es_extended/locale.lua',
    'server.lua'
}

dependencies {
    'spawnmanager',
    'es_extended'
}