local function logitUp()
    return GetResourceState(Config.Logs.resource) == 'started'
end

local function fileLookup(channel)
    channel = tostring(channel)
    if channel:match('^%d+$') or channel:match('^https://') then return true end
    local raw = LoadResourceFile(Config.Logs.resource, 'configs/channels.json')
    if not raw or raw == '' then return false end
    raw = raw:gsub('^\239\187\191', '')
    local ok, channels = pcall(json.decode, raw)
    if not ok or type(channels) ~= 'table' then return raw:find('"' .. channel .. '"%s*:') ~= nil end
    local c = channels[channel]
    return type(c) == 'table' and tostring(c.channelId or '') ~= ''
end

function HasLogChannel(channel)
    if not channel or not logitUp() then return false end
    local ok, has = pcall(function() return exports[Config.Logs.resource]:HasChannel(channel) end)
    if ok then return has == true end
    return fileLookup(channel)
end

local function online(src)
    src = tonumber(src)
    return src and src > 0 and GetPlayerName(src) and src or nil
end

function Log(channel, message, opts)
    if not channel or not message or not HasLogChannel(channel) then return false end
    opts = opts or {}
    local data = {
        EmbedMessage   = tostring(message),
        channel        = channel,
        screenshot     = opts.screenshot == true,
        color          = opts.color,
        icon           = opts.icon,
        title          = opts.title,
        fields         = type(opts.fields) == 'table' and opts.fields or nil,
        player_id      = online(opts.source or opts.src),
        player_2_id    = online(opts.target),
        player_label   = opts.sourceLabel,
        player_2_label = opts.targetLabel,
        _from          = GetInvokingResource() or GetCurrentResourceName(),
    }
    local ok, err = pcall(function() exports[Config.Logs.resource]:createLog(data) end)
    if not ok and Config.Debug then print(('^1[hzeLib] Logs: %s^0'):format(err)) end
    return ok
end

exports('Log', Log)
exports('HasLogChannel', HasLogChannel)
