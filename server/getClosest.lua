local FW = nil
local hFW = nil

lib.callback.register("hzLib:getPlayerName", function(_, target)
    if not FW or not hFW then
        FW = exports['hzLib']:GetFramework()
        hFW = exports['hzLib']:GetFrameworkHandle()
    end

    if FW == 'esx' then
        local xPlayer = hFW.GetPlayerFromId(target)
        return xPlayer and xPlayer.getName() or "Unknown"
    elseif FW == 'qb' or FW == 'qbox' then
        local Player = hFW.Functions.GetPlayer(target)
        return Player and Player.PlayerData.name or "Unknown"
    else
        return "Unknown"
    end
end)

lib.callback.register("hzLib:getPlayerNames", function(_, players)
    if not FW or not hFW then
        FW = exports['hzLib']:GetFramework()
        hFW = exports['hzLib']:GetFrameworkHandle()
    end

    local result = {}

    for _, data in ipairs(players) do
        if FW == 'esx' then
            local xPlayer = hFW.GetPlayerFromId(data.id)
            result[data.id] = xPlayer and xPlayer.getName() or "Unknown"
        elseif FW == 'qb' or FW == 'qbox' then
            local Player = hFW.Functions.GetPlayer(data.id)
            result[data.id] = Player and Player.PlayerData.name or "Unknown"
        else
            result[data.id] = "Unknown"
        end
    end

    return result
end)

local function GetClosestPlayerServer(source, maxDistance)
    return lib.callback.await(
        "hzLib:getClosestPlayerClient",
        source,
        maxDistance
    )
end

local function GetClosestPlayersServer(source, maxAmount, maxDistance)
    return lib.callback.await(
        "hzLib:getClosestPlayersClient",
        source,
        maxAmount,
        maxDistance
    )
end

local function GetClosestPlayersServerToEntity(source, coords, maxAmount, maxDistance)
    return lib.callback.await(
        "hzLib:getClosestPlayersToEntityClient",
        source,
        coords,
        maxAmount,
        maxDistance
    )
end

exports("GetClosestPlayer", GetClosestPlayerServer)
exports("GetClosestPlayers", GetClosestPlayersServer)
exports("GetClosestPlayersToEntity", GetClosestPlayersServerToEntity)
