function ClientRandomInBetween(min, max)
    if type(min) ~= "number" or type(max) ~= "number" then return end
    if min > max then min, max = max, min end

    local seedParts = {
        math.random(1, 999999),
        GetGameTimer() or 0,
        GetClockSeconds() or 0,
        GetClockMinutes() or 0,
        GetClockHours() or 0,
        GetFrameCount() or 0,
        tostring({}):sub(8),
        debug.getinfo(1, "S").linedefined or 0
    }

    local seedString = table.concat(seedParts, "")

    local hash = 0
    for i = 1, #seedString do
        hash = (hash * 31 + seedString:byte(i)) % 2^31
    end

    math.randomseed(hash + math.random(1, 999999))
    return math.random(min, max)
end

exports("ClientRandomInBetween", ClientRandomInBetween)
