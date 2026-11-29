local C = Config.Buckets

local taken   = {}
local byKey   = {}
local inside  = {}
local count   = 0

local RESERVED = '@reserved'

for _, n in ipairs(C.reserved or {}) do taken[n] = { res = RESERVED, key = RESERVED } end

local function debug(msg, ...)
    if Config.Debug then lib.print.info(('[hzeLib:buckets] ' .. msg):format(...)) end
end

local function caller()
    local res = GetInvokingResource()
    return (res and res ~= GetCurrentResourceName()) and res or GetCurrentResourceName()
end

local function poolSize()
    local blocked = 0
    for _, n in ipairs(C.reserved or {}) do
        if n >= C.min and n <= C.max then blocked = blocked + 1 end
    end
    return C.max - C.min + 1 - blocked
end

local function configure(bucket, opts)
    opts = opts or {}
    SetRoutingBucketEntityLockdownMode(bucket, opts.lockdown or C.lockdown or 'relaxed')
    SetRoutingBucketPopulationEnabled(bucket, (opts.population == nil and C.population or opts.population) == true)
end

local function reserve(res, key, opts)
    if key == nil then return nil end
    key = tostring(key)
    local id = res .. '\0' .. key
    if byKey[id] then return byKey[id] end

    if count >= poolSize() then
        lib.print.error(('[hzeLib:buckets] pool exhausted (%d..%d)'):format(C.min, C.max))
        return nil
    end

    local bucket
    for _ = 1, 50 do
        local try = math.random(C.min, C.max)
        if not taken[try] then bucket = try break end
    end
    if not bucket then
        local span = C.max - C.min + 1
        local start = math.random(0, span - 1)
        for i = 0, span - 1 do
            local try = C.min + ((start + i) % span)
            if not taken[try] then bucket = try break end
        end
    end
    if not bucket then return nil end

    taken[bucket] = { res = res, key = key }
    byKey[id] = bucket
    count = count + 1
    configure(bucket, opts)
    debug('%s/%s -> %d (%d/%d in use)', res, key, bucket, count, poolSize())
    return bucket
end

function GetBucketPlayers(bucket)
    local out = {}
    for _, id in ipairs(GetPlayers()) do
        id = tonumber(id)
        if id and GetPlayerRoutingBucket(id) == bucket then out[#out + 1] = id end
    end
    return out
end

local function setPlayer(src, bucket, res, reason)
    src = tonumber(src)
    if not src or not GetPlayerName(src) then return false end
    bucket = math.floor(tonumber(bucket) or 0)
    local old = GetPlayerRoutingBucket(src)

    SetPlayerRoutingBucket(src, bucket)

    if bucket == 0 then
        inside[src] = nil
    else
        inside[src] = { bucket = bucket, resource = res, reason = reason }
    end

    local state = Player(src).state
    state:set('hzeBucket', bucket, true)
    state:set('hzeBucketBy', bucket ~= 0 and res or nil, true)

    if old ~= bucket then
        TriggerEvent('hzeLib:bucketChanged', src, bucket, old, res, reason)
        TriggerClientEvent('hzeLib:bucketChanged', src, bucket, old, res)
        debug('player %d: %d -> %d (%s%s)', src, old, bucket, res, reason and (', ' .. reason) or '')
    end
    return true
end

local function release(res, key, force)
    local id = res .. '\0' .. tostring(key)
    local bucket = byKey[id]
    if not bucket then return false end

    local left = GetBucketPlayers(bucket)
    if #left > 0 then
        if not force then
            lib.print.warn(('[hzeLib:buckets] not releasing %d (%s/%s): %d player(s) inside'):format(bucket, res, key, #left))
            return false
        end
        for _, src in ipairs(left) do setPlayer(src, 0, res, 'bucket released') end
    end

    taken[bucket], byKey[id] = nil, nil
    count = count - 1
    debug('released %d (%s/%s)', bucket, res, key)
    return true
end

function ReserveBucket(key, opts)
    return reserve(caller(), key, opts)
end

function ReleaseBucket(key, force)
    return release(caller(), key, force)
end

function GetReservedBucket(key)
    return byKey[caller() .. '\0' .. tostring(key)]
end

function GetBucketOwner(bucket)
    local t = taken[tonumber(bucket)]
    if not t or t.res == RESERVED then return nil end
    return t.res, t.key
end

function SetPlayerBucket(src, bucket, reason)
    local res = caller()
    if type(bucket) == 'string' and not tonumber(bucket) then
        bucket = byKey[res .. '\0' .. bucket] or reserve(res, bucket)
        if not bucket then return false end
    end
    return setPlayer(src, bucket, res, reason)
end

function ResetPlayerBucket(src)
    return setPlayer(src, 0, caller(), nil)
end

function SetEntityBucket(entity, bucket)
    if not entity or entity == 0 or not DoesEntityExist(entity) then return false end
    if type(bucket) == 'string' and not tonumber(bucket) then bucket = byKey[caller() .. '\0' .. bucket] end
    SetEntityRoutingBucket(entity, math.floor(tonumber(bucket) or 0))
    return true
end

function ConfigureBucket(bucket, opts)
    bucket = tonumber(bucket)
    if not bucket or bucket == 0 then return false end
    configure(bucket, opts)
    return true
end

function GetPlayerBucket(src)
    src = tonumber(src)
    return src and GetPlayerRoutingBucket(src) or 0
end

function IsPlayerInInstance(src)
    return GetPlayerBucket(src) ~= 0
end

function GetPlayerBucketInfo(src)
    src = tonumber(src)
    local b = GetPlayerBucket(src)
    local rec = inside[src]
    if rec and rec.bucket == b then return { bucket = b, resource = rec.resource, reason = rec.reason } end
    local res = GetBucketOwner(b)
    return { bucket = b, resource = res }
end

function GetBuckets()
    local out = {}
    for b, t in pairs(taken) do
        if t.res ~= RESERVED then
            out[#out + 1] = { bucket = b, resource = t.res, key = t.key, players = #GetBucketPlayers(b) }
        end
    end
    table.sort(out, function(a, b) return a.bucket < b.bucket end)
    return out
end

AddEventHandler('playerDropped', function() inside[source] = nil end)

AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() then return end
    SetTimeout(500, function()
        for src, rec in pairs(inside) do
            if rec.resource == res and GetPlayerName(src) and GetPlayerRoutingBucket(src) == rec.bucket then
                setPlayer(src, 0, res, 'resource stopped')
            end
        end
        for id, bucket in pairs(byKey) do
            local t = taken[bucket]
            if t and t.res == res then release(res, t.key, true) end
        end
    end)
end)

math.randomseed(math.floor(os.time() + os.clock() * 1000))

lib.addCommand('hzebuckets', {
    help = 'hzeLib: list reserved routing buckets',
    restricted = 'group.admin',
}, function(source)
    local rows = GetBuckets()
    local lines = {}
    for _, r in ipairs(rows) do
        lines[#lines + 1] = ('%6d  %-16s %-28s %d player(s)'):format(r.bucket, r.resource, r.key, r.players)
    end
    lines[#lines + 1] = ('%d of %d in use'):format(#rows, poolSize())
    if source == 0 then
        for _, l in ipairs(lines) do print('[hzeLib:buckets] ' .. l) end
    else
        TriggerClientEvent('chat:addMessage', source, { args = { 'hzeLib', table.concat(lines, '\n') } })
    end
end)

exports('ReserveBucket', ReserveBucket)
exports('ReleaseBucket', ReleaseBucket)
exports('GetReservedBucket', GetReservedBucket)
exports('GetBucketOwner', GetBucketOwner)
exports('SetPlayerBucket', SetPlayerBucket)
exports('ResetPlayerBucket', ResetPlayerBucket)
exports('SetEntityBucket', SetEntityBucket)
exports('ConfigureBucket', ConfigureBucket)
exports('GetPlayerBucket', GetPlayerBucket)
exports('IsPlayerInInstance', IsPlayerInInstance)
exports('GetPlayerBucketInfo', GetPlayerBucketInfo)
exports('GetBucketPlayers', GetBucketPlayers)
exports('GetBuckets', GetBuckets)
