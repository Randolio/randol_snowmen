local Server = lib.load('sv_config')
local Strings = lib.load('strings')
local totalSnowmen = #Server.Snowmen
local playerCollects = {}

local function generateCollectables(cid)
    playerCollects[cid] = { completed = 0, snowmen = lib.table.deepclone(Server.Snowmen), paying = {} }
    return playerCollects[cid]
end

local function syncCollectables(src)
    local player = GetPlayer(src)
    if not player then return end

    local cid = GetPlyIdentifier(player)
    local data = playerCollects[cid] or generateCollectables(cid)
    TriggerClientEvent('randol_snowmen:client:sendCollectables', src, data.snowmen)
end

function PlayerHasLoaded(src)
    SetTimeout(4000, function()
        syncCollectables(src)
    end)
end

lib.callback.register('randol_snowmen:server:destroySnowman', function(source, index)
    if type(index) ~= 'number' or not math.tointeger(index) then return false end
    local entry = Server.Snowmen[index]
    if not entry then return false end

    local player = GetPlayer(source)
    if not player then return false end

    local cid = GetPlyIdentifier(player)
    local data = playerCollects[cid]
    if not data or data.paying[index] then return false end

    local ped = GetPlayerPed(source)
    if ped == 0 or not DoesEntityExist(ped) then return false end
    if #(GetEntityCoords(ped) - entry.coords) > 50.0 then return false end
    if not data.snowmen[index] then return true, data.completed, totalSnowmen end

    local amt = math.random(Server.Reward.min, Server.Reward.max)
    data.paying[index] = true
    local ok, paid = pcall(AddMoney, player, 'cash', amt)
    data.paying[index] = nil
    if not ok then
        warn(Strings.rewardFailed:format(source, paid))
        return false
    end
    if paid == false then return false end

    data.snowmen[index] = nil
    data.completed += 1
    return true, data.completed, totalSnowmen
end)

AddEventHandler('onResourceStart', function(resourceName)
    if cache.resource ~= resourceName then return end
    Wait(1000)

    for _, id in ipairs(GetPlayers()) do
        syncCollectables(tonumber(id))
    end
end)
