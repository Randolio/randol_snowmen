local Server = lib.load('sv_config')
local playerCollects = {}

local function generateCollectables(cid)
    playerCollects[cid] = { completed = 0, snowmen = lib.table.deepclone(Server.Snowmen) }
    return playerCollects[cid]
end

function PlayerHasLoaded(id)
    local src = id
    SetTimeout(4000, function()
        local player = GetPlayer(src)
        if not player then return end

        local cid = GetPlyIdentifier(player)
        local data = playerCollects[cid] or generateCollectables(cid)
        
        if not data or data.completed == 25 then return end
        TriggerClientEvent('randol_snowmen:client:sendCollectables', src, data.snowmen)
    end)
end

lib.callback.register('randol_snowmen:server:destroySnowman', function(source, index)
    local player = GetPlayer(source)
    if not player or not index then return false end

    local cid = GetPlyIdentifier(player)
    local data = playerCollects[cid]
    if not data or data.completed == 25 then return false end

    local entry = data.snowmen[index]
    if not entry then return false end

    local pos = GetEntityCoords(GetPlayerPed(source))
    if #(pos - entry.coords) > 50.0 then return false end

    data.snowmen[index] = nil
    data.completed += 1

    local amt = math.random(Server.Reward.min, Server.Reward.max)
    AddMoney(player, 'cash', amt)

    return true, data.completed
end)

AddEventHandler('onResourceStart', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    Wait(1000)

    local players = GetActivePlayers()
    if #players == 0 then return end

    for i = 1, #players do
        local src = players[i]
        local ply = GetPlayer(src)
        if ply then
            local cid = GetPlyIdentifier(ply)
            local data = generateCollectables(cid)
            TriggerClientEvent( 'randol_snowmen:client:sendCollectables', src, data.snowmen)
        end
    end
end)
