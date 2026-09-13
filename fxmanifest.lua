fx_version 'cerulean'
game 'gta5'

author 'Tu Nombre / Tu Servidor'
description 'Sistema Standalone de Mochilas e Inventario Extendido con Props Visuales'
version '1.0.0'

lua54 'yes'

ui_page 'ui/index.html'

files {
    'ui/index.html',
    'ui/style.css',
    'ui/script.js'
}

shared_scripts {
    'config.lua'
}

client_scripts {
    'bridge/client.lua',
    'client/main.lua'
}

server_scripts {
    'bridge/server.lua',
    'server/main.lua'
}

exports {
    'GetEquippedBag',
    'GetBagContents'
}

server_exports {
    'GetPlayerBagData'
}
