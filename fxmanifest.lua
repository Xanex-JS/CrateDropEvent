--[[
    Author: AussieDropBear
    Desc: QBox random crate drops for players
--]]

fx_version 'cerulean'
game 'gta5'

description 'QBox Crate drop made by aussiedropbear'
version '1.0.0'

client_script {
    'client/c_main.lua',
    'client/c_targets.lua',
    'config.lua'
}

shared_script {
    '@ox_lib/init.lua',
    'config.lua'
}

server_script {
    '@oxmysql/lib/MySQL.lua',
    'server/s_main.lua'
}

lua54 'yes'