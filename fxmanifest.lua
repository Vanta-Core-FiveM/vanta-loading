fx_version 'cerulean'
game 'gta5'
lua54 'yes'
name 'vanta-loading'
author 'Vanta Core (based on qb-loading by Kakarot)'
description 'Loading screen for Vanta Core in the Vanta look: server name, tips and keys from config, no external CDNs'
version '2.0.0'
repository 'https://github.com/Vanta-Core-FiveM/vanta-loading'

provide 'qb-loading'

server_scripts {
    'config.lua',
    'server/main.lua',
}

files {
    'html/index.html',
    'html/vanta.css',
    'html/loading.css',
    'html/app.js',
    'assets/images/*.png',
    'assets/audio/*.mp3',
}

loadscreen 'html/index.html'
loadscreen_cursor 'yes'
-- vanta-multicharacter (and vanta-core on character load) call ShutdownLoadingScreenNui when the
-- character menu is ready, so the screen stays up until then.
loadscreen_manual_shutdown 'yes'
