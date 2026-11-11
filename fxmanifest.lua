fx_version 'cerulean'
game 'gta5'
version "2.0"
lua54 "yes"

provide {

}

shared_scripts {
    '@ox_lib/init.lua',
}

dependency 'ox_lib'

client_scripts {
    "runtime/client/main.lua"
}

server_scripts {
    "runtime/server/main.lua",

    "inventories/ox_inventory/server.lua"
}

files {
    "txd/**/*",

    -- Runtime
    "runtime/client/**/*",

    -- Modules
    "modules/client/**/*",
    "modules/shared/**/*"
}
