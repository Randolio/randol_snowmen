if GetResourceState('es_extended') ~= 'started' then return end

local ESX = exports['es_extended']:getSharedObject()

function GetPlayer(id)
    return ESX.GetPlayerFromId(id)
end

function GetPlyIdentifier(xPlayer)
    return xPlayer.identifier
end

function AddMoney(xPlayer, moneyType, amount)
    local account = moneyType == 'cash' and 'money' or moneyType
    return xPlayer.addAccountMoney(account, amount, 'collected-snowman')
end

AddEventHandler('esx:playerLoaded', function(source)
    PlayerHasLoaded(source)
end)