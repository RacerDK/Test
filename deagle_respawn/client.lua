local isRespawningDeagle, autoSpawnDisabled = false, false

local function debugPrint(...)
    -- Uncomment to enable
    -- print('[deagle_respawn]', ...)
end

local function setAutoSpawnDisabled()
    if not autoSpawnDisabled then
        pcall(function()
            exports.spawnmanager:setAutoSpawn(false)
        end)
        autoSpawnDisabled = true
    end
end

local function isPointInBoxZone(point, zone)
    if not zone or not zone.center then return false end
    if point.z < (zone.minZ or -math.huge) or point.z > (zone.maxZ or math.huge) then return false end
    local dx, dy = math.abs(point.x - zone.center.x), math.abs(point.y - zone.center.y)
    return dx <= (zone.length or 0.0) * 0.5 and dy <= (zone.width or 0.0) * 0.5
end

-- Replace this with your own poly logic if you have it available globally
local function IsPlayerInZone(zoneName)
    local zone = Config.polyZones and Config.polyZones[zoneName]
    if not zone then return false end
    local coords = GetEntityCoords(PlayerPedId())
    return isPointInBoxZone(coords, zone)
end

local function getRandomPointInZone(zone)
    if zone.center and zone.length and zone.width then
        local rx = (math.random() - 0.5) * zone.length
        local ry = (math.random() - 0.5) * zone.width
        return vector3(zone.center.x + rx, zone.center.y + ry, (zone.maxZ or zone.center.z))
    end
    -- Fallback to center
    return zone.center or vector3(0.0, 0.0, 30.0)
end

local function getDeagleSpawn()
    local zone = Config.polyZones['deagle']
    if not zone then return nil end

    for i = 1, 12 do
        local p = getRandomPointInZone(zone)
        RequestCollisionAtCoord(p.x, p.y, p.z)
        local ok, gz = GetGroundZFor_3dCoord(p.x, p.y, p.z, false)
        if ok then return vector3(p.x, p.y, gz + 0.6) end
        Wait(30)
    end

    local p = getRandomPointInZone(zone)
    return vector3(p.x, p.y, (zone.minZ or p.z) + 1.0)
end

local function respawnInDeagleWithSpawnmanager()
    local ped = PlayerPedId()
    local coords = getDeagleSpawn()
    if not coords then
        print('[deagle_respawn] Deagle zone not found in Config')
        return
    end

    setAutoSpawnDisabled()

    DoScreenFadeOut(150)
    while not IsScreenFadedOut() do Wait(0) end

    -- Optional: inform default respawn position if available
    pcall(function() SetRespawnPosition(coords.x, coords.y, coords.z, GetEntityHeading(ped)) end)

    exports.spawnmanager:spawnPlayer({
        x = coords.x, y = coords.y, z = coords.z,
        heading = GetEntityHeading(ped),
        model = GetEntityModel(ped),
        skipFade = true
    }, function()
        local p = PlayerPedId()
        RequestCollisionAtCoord(coords.x, coords.y, coords.z)
        while not HasCollisionLoadedAroundEntity(p) do Wait(0) end

        SetEntityCoordsNoOffset(p, coords.x, coords.y, coords.z, false, false, false)
        ClearPedBloodDamage(p)
        SetEntityHealth(p, GetEntityMaxHealth(p))
        SetPlayerInvincible(PlayerId(), false)

        -- ESX death state off (use whichever is correct for your ambulance script)
        TriggerEvent('esx_ambulancejob:setDeathStatus', false)
        TriggerEvent('esx:onPlayerSpawn')
        if LocalPlayer and LocalPlayer.state then LocalPlayer.state:set('isDead', false, true) end

        DoScreenFadeIn(150)
        debugPrint('Spawned in deagle zone at', coords)
    end)
end

-- Instant respawn for deagle zone loop
CreateThread(function()
    while true do
        Wait(80)
        if isRespawningDeagle then goto continue end

        local ped = PlayerPedId()
        if IsEntityDead(ped) then
            ESX.TriggerServerCallback('GetPlayerRoutingBucket', function(bucket)
                if bucket == Config.DeagleBucket and IsPlayerInZone('deagle') then
                    isRespawningDeagle = true
                    respawnInDeagleWithSpawnmanager()
                    isRespawningDeagle = false
                end
            end)
        end

        ::continue::
    end
end)
