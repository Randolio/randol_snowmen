local Strings = lib.load('strings')
local snowmen = {}
local storedPoints = {}
local pendingClaims = {}
local audioBank = 'DLC_CM2022/CM2022_FREEMODE_01'
local soundSet = 'Snowmen_Colllectible_Sounds'
local audioLoaded = false

local function showMidsizedMessage(title, msg)
    local scaleform = lib.requestScaleformMovie('MIDSIZED_MESSAGE', 10000)
    BeginScaleformMovieMethod(scaleform, 'SHOW_COND_SHARD_MESSAGE')
    ScaleformMovieMethodAddParamPlayerNameString(title)
    ScaleformMovieMethodAddParamPlayerNameString(msg)
    EndScaleformMovieMethod()

    local deadline = GetGameTimer() + 4000
    while GetGameTimer() < deadline do
        DrawScaleformMovieFullscreen(scaleform, 255, 255, 255, 255)
        Wait(0)
    end
    SetScaleformMovieAsNoLongerNeeded(scaleform)
end

local function removeSnowman(index)
    local snowman = snowmen[index]
    if not snowman then return end

    snowmen[index] = nil
    if snowman.object and DoesEntityExist(snowman.object) then
        DeleteEntity(snowman.object)
    end
    if snowman.soundId then
        StopSound(snowman.soundId)
        ReleaseSoundId(snowman.soundId)
    end
    if audioLoaded and not next(snowmen) then
        ReleaseNamedScriptAudioBank(audioBank)
        audioLoaded = false
    end
end

local function spawnSnowman(index, point)
    if not point or storedPoints[index] ~= point or snowmen[index] then return end

    local snowman = { coords = point.coords }
    snowmen[index] = snowman
    CreateThread(function()
        local model, coords = point.model, point.coords
        local loaded, err = pcall(lib.requestModel, model, 15000)
        if not loaded then
            if snowmen[index] == snowman then removeSnowman(index) end
            warn(err)
            return
        end
        if snowmen[index] ~= snowman then
            SetModelAsNoLongerNeeded(model)
            return
        end

        local object = CreateObject(model, coords.x, coords.y, coords.z, false, false, false)
        SetModelAsNoLongerNeeded(model)
        if object == 0 then
            removeSnowman(index)
            return
        end
        snowman.object = object
        SetEntityAsMissionEntity(object, true, true)
        FreezeEntityPosition(object, true)
        SetEntityOnlyDamagedByPlayer(object, true)
        SetEntityRecordsCollisions(object, true)

        local deadline = GetGameTimer() + 2000
        while snowmen[index] == snowman and GetGameTimer() < deadline do
            audioLoaded = audioLoaded or RequestScriptAudioBank(audioBank, false, -1)
            if audioLoaded then
                snowman.soundId = GetSoundId()
                PlaySoundFromCoord(snowman.soundId, 'Attract', coords.x, coords.y, coords.z, soundSet, false, 0, false)
                return
            end
            Wait(0)
        end
    end)
end

local function removePoint(index)
    local point = storedPoints[index]
    if point then
        storedPoints[index] = nil
        point:remove()
    end
    removeSnowman(index)
end

function OnPlayerUnload()
    pendingClaims = {}
    for index in pairs(storedPoints) do
        removePoint(index)
    end
end

RegisterNetEvent('randol_snowmen:client:sendCollectables', function(data)
    if source ~= 65535 or not hasPlyLoaded() then return end

    for index in pairs(storedPoints) do
        if not data[index] then removePoint(index) end
    end
    for index, entry in pairs(data) do
        if not storedPoints[index] then
            storedPoints[index] = lib.points.new({
                coords = entry.coords,
                distance = 50,
                model = entry.model,
                onEnter = function(point)
                    spawnSnowman(index, point)
                end,
                onExit = function(point)
                    if storedPoints[index] == point then removeSnowman(index) end
                end,
            })
        end
    end
end)

AddEventHandler('onResourceStop', function(resourceName)
    if cache.resource == resourceName then OnPlayerUnload() end
end)

AddEventHandler('entityDamaged', function(entity)
    for index, snowman in pairs(snowmen) do
        if snowman.object == entity then
            if pendingClaims[index] then return end

            local claims = pendingClaims
            claims[index] = true
            local ok, success, completed, total = pcall(lib.callback.await, 'randol_snowmen:server:destroySnowman', false, index)
            claims[index] = nil
            if claims ~= pendingClaims then return end

            if not ok or not success then
                if not ok then warn(success) end
                if snowmen[index] == snowman then
                    removeSnowman(index)
                    spawnSnowman(index, storedPoints[index])
                end
                return
            end

            local coords = snowmen[index] == snowman and snowman.coords
            if coords and audioLoaded then
                PlaySoundFromEntity(-1, 'Collect', cache.ped, soundSet, false, 0)
            end
            removePoint(index)
            if coords then
                AddOwnedExplosion(cache.ped, coords.x, coords.y, coords.z, 18, 0.03, false, true, 0.0)
            end
            showMidsizedMessage(Strings.title, Strings.progress:format(completed, total))
            return
        end
    end
end)
