local snowmen = {}
local storedPoints = {}

local function showMidsizedMessage(title, msg)
    local scaleform = lib.requestScaleformMovie('MIDSIZED_MESSAGE', 10000)
    BeginScaleformMovieMethod(scaleform, 'SHOW_COND_SHARD_MESSAGE')
    PushScaleformMovieMethodParameterString(title)
    PushScaleformMovieMethodParameterString(msg)
    EndScaleformMovieMethod()

    local sec = 4
    while sec > 0 do
        Wait(0)
        sec -= 0.01
        DrawScaleformMovieFullscreen(scaleform, 255, 255, 255, 255)
    end
    SetScaleformMovieAsNoLongerNeeded(scaleform)
end

local function isSnowmanStored(entity)
    if not next(snowmen) then return false end
    for index, data in pairs(snowmen) do
        if data.object == entity then 
            return index
        end
    end
    return false
end

local function spawnSnowman(index, data)
    lib.requestModel(data.model, 15000)
    snowmen[index] = {}
    snowmen[index].object = CreateObject(data.model, data.coords.x, data.coords.y, data.coords.z, false, false, false)
    SetEntityAsMissionEntity(snowmen[index].object, true, true)
    FreezeEntityPosition(snowmen[index].object, true)
    SetModelAsNoLongerNeeded(data.model)
    while not RequestScriptAudioBank('DLC_CM2022/CM2022_FREEMODE_01', false, -1) do Wait(0) end
    snowmen[index].soundId = GetSoundId()
    PlaySoundFromCoord(snowmen[index].soundId, 'Attract', data.coords.x, data.coords.y, data.coords.z, 'Snowmen_Colllectible_Sounds', false, 0, false)
    SetEntityOnlyDamagedByPlayer(snowmen[index].object, true)
    SetEntityRecordsCollisions(snowmen[index].object, true)
end

local function removeSnowman(index)
    if snowmen[index].object and DoesEntityExist(snowmen[index].object) then
        DeleteEntity(snowmen[index].object)
    end
    if snowmen[index].soundId then
        StopSound(snowmen[index].soundId)
        ReleaseSoundId(snowmen[index].soundId)
        snowmen[index].soundId = nil
    end
    ReleaseNamedScriptAudioBank('DLC_CM2022/CM2022_FREEMODE_01')
    snowmen[index] = nil
end

local function deleteAllSnowmen()
    if next(snowmen) then
        for _, data in pairs(snowmen) do
            if DoesEntityExist(data.object) then 
                DeleteEntity(data.object) 
            end
            if data.soundId then
                StopSound(data.soundId)
                ReleaseSoundId(data.soundId)
                data.soundId = nil
            end
        end
        table.wipe(snowmen)
    end
    if next(storedPoints) then
        for _, point in pairs(storedPoints) do
            if point then point:remove() end
        end
        table.wipe(storedPoints)
    end
end

function OnPlayerUnload()
    deleteAllSnowmen()
end

RegisterNetEvent('randol_snowmen:client:sendCollectables', function(data)
    if GetInvokingResource() or not next(data) or not hasPlyLoaded() then return end
    for index, v in pairs(data) do
        storedPoints[index] = lib.points.new({
            coords = v.coords,
            distance = 50,
            onEnter = function()
                spawnSnowman(index, v)
            end,
            onExit = function()
                removeSnowman(index)
            end,
        })
    end
end)

AddEventHandler('onResourceStop', function(resourceName) 
    if GetCurrentResourceName() == resourceName then
        deleteAllSnowmen()
    end 
end)

AddEventHandler('entityDamaged', function(entity)
    local index = isSnowmanStored(entity)
	if not index then return end
    SetEntityHealth(entity, 0)
    if not snowmen[index].dead then
        snowmen[index].dead = true
        local coords = GetEntityCoords(entity)
        AddOwnedExplosion(cache.ped, coords.x, coords.y, coords.z, 18, 0.03, false, true, 0.0)
        if snowmen[index].soundId then
            StopSound(snowmen[index].soundId)
            ReleaseSoundId(snowmen[index].soundId)
            snowmen[index].soundId = nil
        end
        PlaySoundFromEntity(-1, 'Collect', cache.ped, 'Snowmen_Colllectible_Sounds', 0, 0)
        local success, completed = lib.callback.await('randol_snowmen:server:destroySnowman', false, index)
        if success then
            removeSnowman(index)
            if storedPoints[index] then storedPoints[index]:remove() storedPoints[index] = nil end
            showMidsizedMessage('SNOWMEN', ('%s/25 Snowmen destroyed'):format(completed))
        end
    end

end)
