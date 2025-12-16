if GetResourceState('es_extended') ~= 'started' then return end

RegisterNetEvent('esx:playerLoaded', function(xPlayer)
    LocalPlayer.state.isLoggedIn = true
end)

RegisterNetEvent('esx:onPlayerLogout', function()
    LocalPlayer.state.isLoggedIn = false
    OnPlayerUnload()
end)

function hasPlyLoaded()
    return LocalPlayer.state.isLoggedIn
end