local ALIAS = { money = 'cash', cash = 'cash', bank = 'bank', black_money = 'black_money', dirty = 'black_money' }

local function account(a) return ALIAS[a or 'cash'] or a end

function GetMoney(source, acc)
    local p = GetPlayerObject(source)
    if not p then return 0 end
    local ok, n = pcall(Adapter.getMoney, p, account(acc))
    return ok and (tonumber(n) or 0) or 0
end

function AddMoney(source, acc, amount, reason)
    amount = math.floor(tonumber(amount) or 0)
    if amount <= 0 then return false end
    local p = GetPlayerObject(source)
    if not p then return false end
    local ok, res = pcall(Adapter.addMoney, p, account(acc), amount, reason)
    return ok and res ~= false
end

function RemoveMoney(source, acc, amount, reason)
    amount = math.floor(tonumber(amount) or 0)
    if amount <= 0 then return amount == 0 end
    if GetMoney(source, acc) < amount then return false end
    local p = GetPlayerObject(source)
    if not p then return false end
    local ok, res = pcall(Adapter.removeMoney, p, account(acc), amount, reason)
    return ok and res ~= false
end

function PayFrom(source, accounts, amount, reason)
    for _, a in ipairs(type(accounts) == 'table' and accounts or { accounts }) do
        if RemoveMoney(source, a, amount, reason) then return true, account(a) end
    end
    return false, nil
end

function HasPermission(source, ace, groups)
    source = tonumber(source)
    if source == 0 then return true end
    if not source then return false end
    if ace and IsPlayerAceAllowed(source, ace) then return true end
    if type(groups) == 'table' then
        local group = GetGroup(source)
        for _, g in ipairs(groups) do
            if g == group then return true end
        end
    end
    return false
end

function IsAdmin(source)
    return HasPermission(source, Config.Admin.ace, Config.Admin.groups)
end

function GetNearbyPlayers(source, radius)
    source = tonumber(source)
    local ped = source and GetPlayerPed(source)
    if not ped or ped == 0 then return {} end
    radius = tonumber(radius) or 5.0

    local origin = GetEntityCoords(ped)
    local bucket = GetPlayerRoutingBucket(source)
    local list = {}

    for _, id in ipairs(GetPlayers()) do
        id = tonumber(id)
        if id and id ~= source and GetPlayerRoutingBucket(id) == bucket then
            local other = GetPlayerPed(id)
            if other and other ~= 0 then
                local d = #(GetEntityCoords(other) - origin)
                if d <= radius then
                    list[#list + 1] = { id = id, name = GetCharacterName(id), distance = math.floor(d * 10 + 0.5) / 10 }
                end
            end
        end
    end

    table.sort(list, function(a, b) return a.distance < b.distance end)
    return list
end

local unloaded = {}

local function relay(kind, src)
    src = tonumber(src)
    if not src then return end
    if kind == 'loaded' then
        unloaded[src] = nil
        TriggerEvent('hzeLib:playerLoaded', src)
    elseif kind == 'unloaded' then
        if unloaded[src] then return end
        unloaded[src] = true
        TriggerEvent('hzeLib:playerUnloaded', src)
    elseif kind == 'job' then
        SetTimeout(0, function() TriggerEvent('hzeLib:jobUpdate', src, GetJob(src)) end)
    end
end

for _, a in ipairs(HZE_ADAPTERS or {}) do
    for kind, ev in pairs(a.events or {}) do
        AddEventHandler(ev[1], function(...)
            if FW ~= a.id then return end
            local ok, src = pcall(ev[2], ...)
            if ok then relay(kind, src) end
        end)
    end
end

AddEventHandler('playerDropped', function()
    relay('unloaded', source)
    unloaded[source] = nil
end)

exports('GetMoney', GetMoney)
exports('AddMoney', AddMoney)
exports('RemoveMoney', RemoveMoney)
exports('PayFrom', PayFrom)
exports('HasPermission', HasPermission)
exports('IsAdmin', IsAdmin)
exports('GetNearbyPlayers', GetNearbyPlayers)
