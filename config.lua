--[[
    Author: AussieDropBear
    Desc: QBox random crate drops for players
--]]
Config = {}

Config.Settings = {
    ['Cooldown'] = 5000, -- 60 Minutes per dorp
    ['HackATCItem'] = 'airdroplaptop',
    ['CommsCutItem'] = 'wire_cutters',
    ['ParachuteModel'] = 'p_parachute1_mp_dec', -- parachute model
    ['CrateModel'] = 'prop_lev_crate_01', -- the model for the crate
    ['PlaneModel'] = 'cuban800', -- plane model
    ['PilotModel'] = 's_m_m_pilot_01', -- pilot model
    ['spawnHeight'] = 5.0, -- how high the crate/plane spawns must be lower then flyHeight
    ['flyHeight'] = 50.0, -- fly height of the plane
    ['spawnMultiply'] = 5, -- (spawns plane further from the target location for more realisim)
    ['NotificationAlready'] = { title = 'Airdrop', description = "I don't have any locations.", type = 'inform', duration = 5000 }, -- notifaction if airdrop alrdy active
    ['StartingPed'] = 's_m_y_blackops_01',
    ['StartingPedCoords'] = vector4(1785.03, 3895.97, 34.39, 197.34),
    ['HackTargetCoords'] = vector3(1702.6, 3291.6, 49.73),
    ['FinalHackCoords'] = vector3(1712.5, 3307.29, 41.18),
    ['StripCoord'] = vector3(1446.52, 3175.35, 40.41)
}
Config.DropLocations = {
        vector3(498.72, 5594.74, 795.52),
        vector3(2541.34, 4805.77, 33.58),
        vector3(3639.92, 5671.14, 8.79),
        vector3(-986.31, 1569.5, 270.89)
}

Config.Rewards = {
    DroppedWeapons = {
        { name = 'weapon_combatpistol', amount = 1 },
        { name = 'weapon_microsmg', amount = 1 },
    },
    DroppedItems = {
        { name = 'lockpick', amount = 2 },
        { name = 'bandage', amount = 5 },
        { name = 'radio', amount = 1 },
    }
}
