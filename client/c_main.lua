--[[
    Author: AussieDropBear
    Desc: QBox random crate drops for players with flare marking upon landing
--]]

local QBCore = exports['qb-core']:GetCoreObject()
local crateEntity = nil
local crateBlip = nil
local isInteracted = false

RegisterNetEvent("Crate:Client:SpawnAirdropNPC", function()
    if DoesEntityExist(crateNPC) then return end
    local npcModel = Config.Settings['StartingPed']
    local npcCoords = Config.Settings['StartingPedCoords']

    RequestModel(npcModel)
    while not HasModelLoaded(npcModel) do Wait(10) end

    crateNPC = CreatePed(0, npcModel, npcCoords.x, npcCoords.y, npcCoords.z - 1.0, npcCoords.w, false, true)
    SetEntityInvincible(crateNPC, true)
    FreezeEntityPosition(crateNPC, true)
    SetBlockingOfNonTemporaryEvents(crateNPC, true)
    SetEntityAsMissionEntity(crateNPC, true, true)

    exports['ox_target']:addLocalEntity(crateNPC, {
        {
            label = "Request Airdrop",
            icon = "fa-solid fa-parachute-box",
            onSelect = function()
                TriggerServerEvent("Crate:Heist:TriggerDrop")
            end
        }
    })
end)
RegisterNetEvent('heist:crate:airdrop:hacktower', function()
    local coordsLaptop = Config.Settings['HackTargetCoords']
        exports.ox_target:addBoxZone({
        coords = coordsLaptop,
        size = vec3(3, 3, 3),
        name = zoneName,
        rotation = 0.0,
        debug = false,
        drawSprite = false,
        options = {
            {
                label = 'Hack Systems',
                name = 'Hack Systems',
                icon = 'fa-solid fa-box',
                onSelect = function()
                    TriggerServerEvent('crate:hack:laptop')
                end,
                distance = 2.0,
            },
        },
    })

    local stripBlip = AddBlipForCoord(Config.Settings['StripCoord'])
    SetBlipSprite(stripBlip, 90)
    SetBlipColour(stripBlip, 5)
    SetBlipScale(stripBlip, 0.8)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString("Search Area")
    EndTextCommandSetBlipName(stripBlip)

end)
RegisterNetEvent('crate:heist:finalstep', function()
        local coordsFinal = Config.Settings['FinalHackCoords']
        exports.ox_target:addBoxZone({
        coords = coordsFinal,
        size = vec3(3, 3, 3),
        name = zoneName,
        rotation = 0.0,
        debug = false,
        drawSprite = false,
        options = {
            {
                label = 'Cut Communications',
                name = 'Cut Communications',
                icon = 'fa-solid fa-box',
                onSelect = function()
                    TriggerServerEvent('crate:hack:finalhack')
                end,
                distance = 2.0,
            },
        },
    })

end)
lib.callback.register('crate:heist:hack', function()
    local resultPromise = promise.new()
    exports["hacking"]:hacking(
    function() -- success
        resultPromise:resolve({ result = 'success', info = "Player passed the airdrop hack" })
    end,
    function() -- failure
        resultPromise:resolve({ result = 'success', info = "Player failed the airdrop hack" }) -- make sure to change to failure before going to prod!
    end)
    local result = Citizen.Await(resultPromise)
    return result
end)
lib.callback.register('crate:hack:cut', function()
    local resultPromise = promise.new()
    TriggerEvent("Mx::StartMinigameElectricCircuit", '50%', '50%', '1.0', '30vmin', '1.ogg', function(success, info)
        resultPromise:resolve({ result = 'success', info = 'Crate Heist Cut Wires' })
        print("player did heist properly")
    end)
    local result = Citizen.Await(resultPromise)
    return result
end)

RegisterNetEvent('crateDrop:spawnCrateWithParachute', function()
    local planeModel = Config.Settings.PlaneModel
    local crateModel = Config.Settings.CrateModel
    local parachuteModel = Config.Settings.ParachuteModel
    local pilotModel = Config.Settings.PilotModel

    RequestModel(planeModel)
    RequestModel(crateModel)
    RequestModel(parachuteModel)
    RequestModel(pilotModel)

    while not HasModelLoaded(planeModel) or not HasModelLoaded(crateModel) or not HasModelLoaded(parachuteModel) or not HasModelLoaded(pilotModel) do
        Wait(100)
    end

    local dropCoords = Config.DropLocations[1] 
    local spawnDistance = Config.Settings.spawnHeight or 1000.0
    local spawnMultiplier = Config.Settings.spawnMultiply
    local flyHeight = Config.Settings.flyHeight or 250.0

    local spawnPos = vector3(
        dropCoords.x - (spawnDistance * spawnMultiplier),
        dropCoords.y,
        dropCoords.z + flyHeight
    )

    local targetPos = vector3(
        dropCoords.x + spawnDistance,
        dropCoords.y,
        dropCoords.z + flyHeight
    )

    local heading = GetHeadingFromVector_2d(targetPos.x - spawnPos.x, targetPos.y - spawnPos.y)

    local plane = CreateVehicle(planeModel, spawnPos.x, spawnPos.y, spawnPos.z, heading, true, false)
    SetEntityHeading(plane, heading)
    SetEntityAsMissionEntity(plane, true, true)
    SetVehicleDoorsLocked(plane, 2)
    SetVehicleEngineOn(plane, true, true, true)
    SetVehicleForwardSpeed(plane, 80.0)
    SetEntityInvincible(plane, true)

    local pilot = CreatePedInsideVehicle(plane, 1, pilotModel, -1, true, false)
    TaskVehicleDriveToCoord(pilot, plane, targetPos.x, targetPos.y, targetPos.z, 150.0, 0, GetEntityModel(plane), 262144, 10.0)

    local dropped = false
    CreateThread(function()
        while not dropped do
            Wait(50)
            if not DoesEntityExist(plane) then return end

            local planeCoords = GetEntityCoords(plane)
            local dist = #(vector2(planeCoords.x, planeCoords.y) - vector2(dropCoords.x, dropCoords.y))

            if dist < 10.0 then
                dropped = true

                local parachute = CreateObject(parachuteModel, planeCoords.x, planeCoords.y, planeCoords.z - 25, true, true, true)
                local crate = CreateObject(crateModel, planeCoords.x, planeCoords.y, planeCoords.z - 25, true, true, true)

                AttachEntityToEntity(crate, parachute, 0, 0.0, 0.0, -3.0, 0, 0, 0, false, false, false, false, 2, true)

                CreateThread(function()
                    while true do
                        Wait(0)
                        local z = GetEntityCoords(crate).z
                        if z <= dropCoords.z + 1.5 then
                            DetachEntity(crate, true, true)
                            DeleteEntity(parachute)
                            PlaceObjectOnGroundProperly(crate)

                            local flare = StartScriptFire(GetEntityCoords(crate), 1, false)
                            RequestNamedPtfxAsset("core")
                            while not HasNamedPtfxAssetLoaded("core") do Wait(10) end
                            UseParticleFxAssetNextCall("core")
                            StartParticleFxNonLoopedAtCoord("ent_sht_flare", GetEntityCoords(crate), 0.0, 0.0, 0.0, 1.0, false, false, false)

                            local crateBlip = AddBlipForEntity(crate)
                            SetBlipSprite(crateBlip, 478)
                            SetBlipColour(crateBlip, 5)
                            SetBlipScale(crateBlip, 0.8)
                            BeginTextCommandSetBlipName("STRING")
                            AddTextComponentString("Supply Crate")
                            EndTextCommandSetBlipName(crateBlip)

                            local isInteracted = false
                            exports.ox_target:addLocalEntity(crate, {
                                {
                                    label = "Loot Crate",
                                    icon = "fas fa-box",
                                    distance = 2.0,
                                    onSelect = function()
                                        if isInteracted then return end
                                        isInteracted = true
                                        local crateNetId = NetworkGetNetworkIdFromEntity(crate)
                                        local stashName = math.random(11111, 99999)
                                        local stashId = "crate_" .. stashName

                                        TriggerServerEvent("Crate:Server:OpenStash", stashId, crateNetId)
                                        QBCore.Functions.Notify("You looted the crate!", "success")
                                    end
                                }
                            })

                            break
                        else
                            SetEntityVelocity(parachute, 0.0, 0.0, -2.0)
                        end
                    end
                end)
            end
        end
    end)

    CreateThread(function()
        while not dropped do
            Wait(500)
        end
        Wait(3000)
        if DoesEntityExist(plane) then DeleteEntity(plane) end
        if DoesEntityExist(pilot) then DeleteEntity(pilot) end
    end)
end)

RegisterCommand("cratedrop", function()
    TriggerServerEvent("Crate:Heist:TriggerDrop")
end, false)
RegisterCommand("hacklaptop", function()
    TriggerEvent('heist:crate:airdrop:hacktower')
end, false)
RegisterCommand("cutwires", function()
    TriggerEvent('crate:heist:finalstep')
end, false)
RegisterCommand('spawncrate', function()
    TriggerEvent('crateDrop:spawnCrateWithParachute')
end)
RegisterCommand("cratejob", function()
    TriggerServerEvent('crate:hack:job')
end)

RegisterNetEvent("Crate:Client:OpenStash", function(stashId, crateNetId)
    local crate = NetworkGetEntityFromNetworkId(crateNetId)
    exports.ox_inventory:openInventory('stash', { id = stashId })
    CreateThread(function()
        Wait(1000) 

        while IsNuiFocused() do
            Wait(500)
        end

        if crate and DoesEntityExist(crate) then
            DeleteEntity(crate)
        end
    end)
end)

RegisterNetEvent("Crate:Client:SpawnNPC", function(coords)
    local model = Config.Settings['StartingPed']
    RequestModel(model)
    while not HasModelLoaded(model) do
        Wait(10)
    end
    local ped = CreatePed(0, model, coords.x, coords.y, coords.z, 0.0, true, false)
    SetEntityAsMissionEntity(ped, true, true)
    SetPedArmour(ped, 100)
    SetPedAsEnemy(ped, true)
    FreezeEntityPosition(ped, true)
    SetEntityInvincible(ped, true)
    SetBlockingOfNonTemporaryEvents(ped, true) 
end)
