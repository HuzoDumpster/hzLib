local function Round(num, decimals)
    if not decimals then decimals = 0 end
    local power = 10 ^ (decimals or 1)
    return math.floor(num * power + 0.5) / power
end

local function getVehicleState(ped)
    if not IsPedInAnyVehicle(ped, false) then
        return "walking"
    end

    local veh = GetVehiclePedIsIn(ped, false)
    local class = GetVehicleClass(veh)

    if class == 15 then return "heli"
    elseif class == 16 then return "plane"
    elseif class == 14 then return "boat"
    else return "car" end
end

local function GetClosestPlayerClient(maxDistance)
    maxDistance = maxDistance or 5.0

    local myPed = PlayerPedId()
    local myCoords = GetEntityCoords(myPed)

    local closest, closestDist = nil, maxDistance

    for _, player in ipairs(GetActivePlayers()) do
        local ped = GetPlayerPed(player)
        if ped ~= myPed then
            local dist = #(myCoords - GetEntityCoords(ped))
            if dist <= closestDist then
                closestDist = dist
                closest = {
                    id = GetPlayerServerId(player),
                    distance = Round(dist),
                    state = getVehicleState(ped)
                }
            end
        end
    end

    if not closest then return nil end

    local name = lib.callback.await("hzeLib:getPlayerName", false, closest.id)
    closest.name = name or "Unknown"

    return closest
end

local function GetClosestPlayersClient(maxAmount, maxDistance)
    maxAmount = maxAmount or 10
    maxDistance = maxDistance or 5.0

    local myPed = PlayerPedId()
    local myCoords = GetEntityCoords(myPed)
    local list = {}

    for _, player in ipairs(GetActivePlayers()) do
        local ped = GetPlayerPed(player)
        if ped ~= myPed then
            local dist = #(myCoords - GetEntityCoords(ped))
            if dist <= maxDistance then
                list[#list + 1] = {
                    id = GetPlayerServerId(player),
                    distance = Round(dist),
                    state = getVehicleState(ped)
                }
            end
        end
    end

    table.sort(list, function(a, b)
        return a.distance < b.distance
    end)

    while #list > maxAmount do
        list[#list] = nil
    end

    if #list == 0 then return {} end

    local names = lib.callback.await("hzeLib:getPlayerNames", false, list)

    for _, player in ipairs(list) do
        player.name = names[player.id] or "Unknown"
    end

    return list
end

local function GetClosestPlayersToEntityClient(pos, maxAmount, maxDistance)
    maxAmount = maxAmount or 10
    maxDistance = maxDistance or 5.0
    local entityPos = pos
    local list = {}

    local players = GetActivePlayers()
    for _, player in ipairs(players) do
        local ped = GetPlayerPed(player)
        local dist = #(entityPos - GetEntityCoords(ped))
        if dist <= maxDistance then
            list[#list + 1] = {
                id = GetPlayerServerId(player),
                distance = Round(dist),
                state = getVehicleState(ped)
            }
        end
    end

    table.sort(list, function(a, b)
        return a.distance < b.distance
    end)

    while #list > maxAmount do
        list[#list] = nil
    end

    if #list == 0 then return {} end

    local sendList = {}
    for _, p in ipairs(list) do
        table.insert(sendList, { id = p.id })
    end

    local names = lib.callback.await("hzeLib:getPlayerNames", false, sendList) or {}

    for _, player in ipairs(list) do
        player.name = names[player.id] or "Unknown"
    end

    return list
end

lib.callback.register("hzeLib:getClosestPlayerClient", function(maxDistance)
    return GetClosestPlayerClient(maxDistance)
end)

lib.callback.register("hzeLib:getClosestPlayersClient", function(maxAmount, maxDistance)
    return GetClosestPlayersClient(maxAmount, maxDistance)
end)

lib.callback.register("hzeLib:getClosestPlayersToEntityClient", function(loc, maxAmount, maxDistance)
    return GetClosestPlayersToEntityClient(loc, maxAmount, maxDistance)
end)

exports("GetClosestPlayer", GetClosestPlayerClient)
exports("GetClosestPlayers", GetClosestPlayersClient)
exports("Round", Round)
