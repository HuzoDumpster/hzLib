lib.callback.register("hzeLib:getPlayerName", function(_, target)
    return GetCharacterName(target)
end)

lib.callback.register("hzeLib:getPlayerNames", function(_, players)
    local result = {}
    for _, data in ipairs(players or {}) do
        result[data.id] = GetCharacterName(data.id)
    end
    return result
end)

local function GetClosestPlayerServer(source, maxDistance)
    return lib.callback.await("hzeLib:getClosestPlayerClient", source, maxDistance)
end

local function GetClosestPlayersServer(source, maxAmount, maxDistance)
    return lib.callback.await("hzeLib:getClosestPlayersClient", source, maxAmount, maxDistance)
end

local function GetClosestPlayersServerToEntity(source, coords, maxAmount, maxDistance)
    return lib.callback.await("hzeLib:getClosestPlayersToEntityClient", source, coords, maxAmount, maxDistance)
end

exports("GetClosestPlayer", GetClosestPlayerServer)
exports("GetClosestPlayers", GetClosestPlayersServer)
exports("GetClosestPlayersToEntity", GetClosestPlayersServerToEntity)
