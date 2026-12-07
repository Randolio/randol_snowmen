if not lib.checkDependency('ND_Core', '2.0.0') then return end

NDCore = {}

lib.load('@ND_Core.init')

function GetPlayer(id)
    return NDCore.getPlayer(id)
end

function GetPlyIdentifier(Player)
    return Player.id
end

function AddMoney(Player, moneyType, amount)
    return Player.addMoney(moneyType, amount)
end

AddEventHandler('ND:characterLoaded', function(character)
    if not character then return end
    PlayerHasLoaded(character.source)
end)