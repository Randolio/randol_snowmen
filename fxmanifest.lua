fx_version 'cerulean'
game 'gta5'

author 'Randolio'
description 'Snowmen'

shared_scripts {
    '@ox_lib/init.lua',
}

client_scripts {
    'bridge/client/**.lua',
    'cl_snowmen.lua',
}

server_scripts {
    'bridge/server/**.lua',
    'sv_config.lua',
    'sv_snowmen.lua',
}

files {
    'strings.lua',
}

lua54 'yes'