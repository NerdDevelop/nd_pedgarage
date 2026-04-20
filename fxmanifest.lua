fx_version 'cerulean'
game 'gta5'
lua54 'yes'


author 'Nerd Developer'
description 'Ped Vhicle'
version '1.0.0'

shared_scripts {
    'config.lua'
}

client_scripts{
    'client.lua'
}

server_script 'server.lua'


dependencies {
    'qb-core',
    'qb-target',
    'qb-menu'
}
