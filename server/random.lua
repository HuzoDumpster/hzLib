function ServerRandomInBetween(min, max)
    if type(min) ~= "number" or type(max) ~= "number" then return end
    if min > max then min, max = max, min end

    local seedParts = {
        math.random(1, 999999),
        os.time(),
        os.clock(),
        GetGameTimer() or 0,
        tostring({}):sub(8),
        debug.getinfo(1, "S").linedefined or 0,
        GetCurrentResourceName() or ""
    }

    local seedString = table.concat(seedParts, "")

    local hash = 0
    for i = 1, #seedString do
        hash = (hash * 31 + seedString:byte(i)) % 2^31
    end

    math.randomseed(hash + math.random(1, 999999))
    return math.random(min, max)
end

function RandomString(length)
    local chars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
    local result = ""
    for i = 1, length do
        local randomIndex = math.random(1, #chars)
        result = result .. chars:sub(randomIndex, randomIndex)
    end
    return result
end

exports("ServerRandomInBetween", ServerRandomInBetween)
exports("RandomString", RandomString)
