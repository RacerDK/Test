ESX = exports['es_extended']:getSharedObject()

-- Provide routing bucket for the requesting player
ESX.RegisterServerCallback('GetPlayerRoutingBucket', function(source, cb)
    local player = source
    local bucket = GetPlayerRoutingBucket(player)
    cb(bucket)
end)
