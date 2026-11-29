local A, Core
local loaded = false

local function detect()
    if A then return A end
    local want = Config.Framework or 'auto'
    for _, a in ipairs(HZE_ADAPTERS or {}) do
        if (want == 'auto' or want == a.id) and a.detect() then
            local ok, core = pcall(a.init)
            if ok then A, Core = a, core end
            break
        end
    end
    return A
end

local function data()
    if not detect() then return nil end
    local ok, d = pcall(A.data)
    return ok and d or nil
end

function GetFramework()
    return detect() and A.id or nil
end

function GetPlayerData()
    return data()
end

function GetJob()
    local d = data()
    return d and A.job(d.job) or nil
end

function HasJob(jobs, onDutyOnly, minGrade)
    local job = GetJob()
    if not job then return false end
    local ok = false
    if type(jobs) == 'string' then ok = jobs == job.name
    else for _, j in ipairs(jobs or {}) do if j == job.name then ok = true break end end end
    if not ok or (onDutyOnly and not job.onDuty) then return false end
    return (job.grade or 0) >= (tonumber(minGrade) or 0)
end

function GetIdentifier()
    local d = data()
    return d and A.identifier(d) or nil
end

function GetCharacterName()
    local d = data()
    local name = d and A.name(d)
    if name and name:gsub('%s', '') ~= '' then return name end
    return GetPlayerName(PlayerId())
end

function GetMoney(account)
    local d = data()
    if not d then return 0 end
    local alias = { money = 'cash', cash = 'cash', bank = 'bank', black_money = 'black_money' }
    return A.money(d, alias[account or 'cash'] or account) or 0
end

function IsPlayerLoaded()
    if loaded then return true end
    local d = data()
    return d ~= nil and A.loaded(d) == true
end

function WaitForPlayer(timeout)
    local deadline = timeout and (GetGameTimer() + timeout) or nil
    while not IsPlayerLoaded() do
        if deadline and GetGameTimer() > deadline then return false end
        Wait(250)
    end
    return true
end

for _, a in ipairs(HZE_ADAPTERS or {}) do
    local ev = a.events or {}
    local function active() return detect() and A.id == a.id end

    if ev.loaded then RegisterNetEvent(ev.loaded, function()
        if not active() then return end
        CreateThread(function()
            local deadline = GetGameTimer() + 5000
            while GetGameTimer() < deadline do
                local d = data()
                if d and A.loaded(d) and d.job then break end
                Wait(100)
            end
            loaded = true
            TriggerEvent('hzeLib:playerLoaded')
        end)
    end) end

    if ev.unloaded then RegisterNetEvent(ev.unloaded, function()
        if not active() then return end
        loaded = false
        TriggerEvent('hzeLib:playerUnloaded')
    end) end

    if ev.job then RegisterNetEvent(ev.job, function(job)
        if not active() then return end
        TriggerEvent('hzeLib:jobUpdate', a.job(job))
    end) end

    if ev.duty then RegisterNetEvent(ev.duty, function()
        if not active() then return end
        SetTimeout(0, function() TriggerEvent('hzeLib:jobUpdate', GetJob()) end)
    end) end
end

CreateThread(detect)

exports('GetFramework', GetFramework)
exports('GetPlayerData', GetPlayerData)
exports('GetJob', GetJob)
exports('HasJob', HasJob)
exports('GetIdentifier', GetIdentifier)
exports('GetCharacterName', GetCharacterName)
exports('GetMoney', GetMoney)
exports('IsPlayerLoaded', IsPlayerLoaded)
exports('WaitForPlayer', WaitForPlayer)
