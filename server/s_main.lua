--[[
    Author: AussieDropBear
    Desc: QBox random crate drops for players
--]]
local QBCore = exports['qb-core']:GetCoreObject()
local currentDropLocation = nil

AddEventHandler("playerJoining", function()
    TriggerClientEvent("Crate:Client:SpawnAirdropNPC", source)
end)

AddEventHandler("onResourceStart", function(resource)
    if resource ~= GetCurrentResourceName() then return end
    Wait(1000)
        TriggerClientEvent("Crate:Client:SpawnAirdropNPC", -1)
end)

RegisterNetEvent('crate:hack:laptop', function()
    local item = Config.Settings['HackATCItem'] 
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return end

        if Player.Functions.GetItemByName(item) then
                hasValidItem = true
        else
            TriggerClientEvent('QBCore:Notify', source, "You cannot do this!.", "error")
            return
        end

    lib.callback('crate:heist:hack', source, function(result)
            if result.result == 'success' then
                print(("Player %d succeeded at minigame. Info: %s"):format(source, result.info or "none"))
                    TriggerClientEvent('crate:heist:finalstep', -1)
            else
                print(("Player %d failed the minigame. Info: %s"):format(source, result and result.info or "none"))
                return
            end
        end)
end)

RegisterNetEvent('crate:hack:job', function()
    local PlayerIsCopEMS = QBCore.Functions.GetPlayer(source).PlayerData.job.name
    print("Player Job:", PlayerIsCopEMS)
end)

RegisterNetEvent('crate:hack:finalhack', function()
        local spawnLocations = Config.DropLocations
        local randomSpawn = spawnLocations[math.random(#spawnLocations)]
        local PlayerIsCopEMS = QBCore.Functions.GetPlayer(source).PlayerData.job.name
        
        local item = Config.Settings['CommsCutItem'] 
        local Player = QBCore.Functions.GetPlayer(source)
        if not Player then return end

        if Player.Functions.GetItemByName(item) then
                hasValidItem = true
        else
            TriggerClientEvent('QBCore:Notify', source, "You cannot do this!.", "error")
            return
        end

        if PlayerIsCopEMS == 'police' or PlayerIsCopEMS == 'ems' then TriggerClientEvent('QBCore:Notify', source, "You are either a COP or EMS lmao.", "error") return end

        lib.callback('crate:hack:cut', source, function(result)
                if result.result == 'success' then
                print(("Player %d succeeded at minigame. Info: %s"):format(source, result.info or "none"))
                TriggerClientEvent('QBCore:Notify', source, "Transmission towers have been cut!.", "success")
                TriggerClientEvent("crateDrop:spawnCrateWithParachute", -1, randomSpawn)
            else
                    print(("Player %d failed the minigame. Info: %s"):format(source, result and result.info or "none"))
                end
            end)

end)

RegisterNetEvent('Crate:Heist:TriggerDrop', function()
    local CoolDown = Config.Settings['Cooldown']
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return end

    if DropActive then 
        TriggerClientEvent('ox_lib:notify', src, Config.Settings['NotificationAlready'])
        return
    end

    TriggerClientEvent('ox_lib:notify', src, {
            title = "Airdrop",
            description = "Goto the marked location",
            type = "success"
    })

    TriggerClientEvent('heist:crate:airdrop:hacktower', -1)
    DropActive = true 
    currentDropLocation = randomSpawn

    SetTimeout(CoolDown, function()
        DropActive = false
        currentDropLocation = nil
    end)
end)

local function generateStashId()
    return ("crate_%d"):format(math.random(11111, 99999))
end
RegisterNetEvent("Crate:Server:OpenStash", function(stashId, crateNetId)
    local src = source
    local label = "Supply Crate"

    exports.ox_inventory:RegisterStash(stashId, label, 30, 50000)

    for _, weapon in ipairs(Config.Rewards.DroppedWeapons or {}) do
        exports.ox_inventory:AddItem(stashId, weapon.name, weapon.amount)
    end

    for _, item in ipairs(Config.Rewards.DroppedItems or {}) do
        exports.ox_inventory:AddItem(stashId, item.name, item.amount)
    end

    TriggerClientEvent("Crate:Client:OpenStash", src, stashId, crateNetId)
end)





