if GetResourceState('qb-core') ~= 'started' then return end

local QBCore = exports['qb-core']:GetCoreObject()

function GetPlayer(id)
    return QBCore.Functions.GetPlayer(id)
end

function GetPlyIdentifier(Player)
    return Player.PlayerData.citizenid
end

function AddMoney(Player, moneyType, amount)
    return Player.Functions.AddMoney(moneyType, amount, 'collected-snowman')
end

RegisterNetEvent('QBCore:Server:OnPlayerLoaded', function()
    PlayerHasLoaded(source)
end)