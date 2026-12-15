fx_version 'cerulean'
game 'gta5'
version "2.0"
lua54 "yes"

-- A tokenless page is transparent. DUI instances use this resource's NUI callback.
ui_page "dui/interaction-prompt/index.html"

provide {

}

shared_scripts {
    "@ox_lib/init.lua"
}

dependencies {
    'ox_lib'
}

client_scripts {
    "runtime/client/main.lua",

    "inventories/ox_inventory/client.lua",
    "inventories/qb_inventory/client.lua",
    "inventories/ps_inventory/client.lua",
    "inventories/qs_inventory/client.lua",
    "inventories/esx/client.lua",
    "inventories/qbcore/client.lua"
}

server_scripts {
    "runtime/server/main.lua",

    "frameworks/qbox.lua",
    "frameworks/esx.lua",
    "frameworks/qbcore.lua",
    "frameworks/standalone.lua",

    "inventories/ox_inventory/server.lua",
    "inventories/qb_inventory/server.lua",
    "inventories/ps_inventory/server.lua",
    "inventories/qs_inventory/server.lua",
    "inventories/esx/server.lua",
    "inventories/qbcore/server.lua"
}

files {
    "txd/**/*",
    "dui/interaction-prompt/*",

    -- Runtime
    "runtime/client/**/*",
    "runtime/shared/**/*",

    -- Modules
    "modules/client/**/*",
    "modules/shared/**/*"
}
