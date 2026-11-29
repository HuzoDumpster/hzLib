FrameworkHandle = nil
FW              = nil
Adapter         = nil

local function pick()
    local want = Config.Framework or 'auto'
    for _, a in ipairs(HZE_ADAPTERS or {}) do
        if (want == 'auto' or want == a.id) and a.detect() then return a end
    end
    return nil
end

function GetFramework()
    if FW then return FW end
    local a = pick()
    if not a then return nil end
    local ok, handle = pcall(a.init)
    if not ok then
        lib.print.error(('[hzeLib] %s adapter failed to start: %s'):format(a.id, handle))
        return nil
    end
    Adapter, FrameworkHandle, FW = a, handle, a.id
    lib.print.info(('[hzeLib] framework: %s'):format(FW))
    return FW
end

function GetFrameworkHandle()
    GetFramework()
    return FrameworkHandle
end

function GetPlayerObject(source)
    source = tonumber(source)
    if not source or not GetFramework() then return nil end
    local ok, p = pcall(Adapter.getPlayer, source)
    return ok and p or nil
end

function GetPlayersLoaded()
    if not GetFramework() then return {} end
    local ok, list = pcall(Adapter.getPlayers)
    return ok and list or {}
end

function GetGroup(source)
    local p = GetPlayerObject(source)
    if not p then return nil end
    local ok, g = pcall(Adapter.group, p, tonumber(source))
    return ok and g or 'user'
end

function GetLicense(source)
    local lic = GetPlayerIdentifierByType(source, 'license')
    if lic then return lic end
    for _, id in ipairs(GetPlayerIdentifiers(source)) do
        if id:sub(1, 8) == 'license:' then return id end
    end
    return nil
end

function GetIdentifier(source)
    local p = GetPlayerObject(source)
    if p then
        local id = Adapter.identifier(p)
        if id then return id end
    end
    return GetLicense(source)
end

function GetCharacterId(source)
    local p = GetPlayerObject(source)
    return p and Adapter.identifier(p) or nil
end

function GetCharacterName(source)
    local p = GetPlayerObject(source)
    local name = p and Adapter.name(p)
    if name and name:gsub('%s', '') ~= '' then return name end
    return GetPlayerName(source) or 'Unknown'
end

function GetNameByIdentifier(identifier)
    if not identifier then return nil end
    local src = GetSourceFromIdentifier(identifier)
    if src then return GetCharacterName(src) end
    if not GetFramework() or not Adapter.nameOf then return nil end
    local ok, name = pcall(Adapter.nameOf, identifier)
    return ok and name or nil
end

function GetJob(source)
    local p = GetPlayerObject(source)
    return p and Adapter.job(p) or nil
end

function GetJobName(source)
    local job = GetJob(source)
    return job and job.name or nil
end

local function jobSet(jobs)
    if type(jobs) == 'string' then return { [jobs] = true } end
    local set = {}
    for k, v in pairs(jobs or {}) do
        if type(k) == 'number' then set[v] = true else set[k] = v and true or nil end
    end
    return set
end

function HasJob(source, jobs, onDutyOnly, minGrade)
    local job = GetJob(source)
    if not job or not jobSet(jobs)[job.name] then return false end
    if onDutyOnly and not job.onDuty then return false end
    return (job.grade or 0) >= (tonumber(minGrade) or 0)
end

function GetPlayersWithJob(jobs, onDutyOnly)
    local set, out = jobSet(jobs), {}
    for _, id in ipairs(GetPlayersLoaded()) do
        local job = GetJob(id)
        if job and set[job.name] and (not onDutyOnly or job.onDuty) then out[#out + 1] = id end
    end
    return out
end

function GetJobOnlineCount(jobs, onDutyOnly)
    return #GetPlayersWithJob(jobs, onDutyOnly)
end

function GetJobs(kind)
    if not GetFramework() or not Adapter.jobs then return {} end
    local ok, jobs = pcall(Adapter.jobs)
    if not ok then return {} end
    if not kind then return jobs end
    local out = {}
    for name, j in pairs(jobs) do
        if (j.type or 'job') == kind then out[name] = j end
    end
    return out
end

function SetJob(source, name, grade)
    local p = GetPlayerObject(source)
    if not p then return false end
    local ok, res = pcall(Adapter.setJob, p, name, grade)
    return ok and res ~= false
end

function GetSourceFromIdentifier(identifier)
    if not identifier or not GetFramework() then return nil end
    local ok, src = pcall(Adapter.sourceOf, identifier)
    if ok and src then return src end
    if tostring(identifier):sub(1, 8) == 'license:' then
        for _, id in ipairs(GetPlayers()) do
            if GetLicense(id) == identifier then return tonumber(id) end
        end
    end
    return nil
end

function IsIdentifierOnline(identifier)
    return GetSourceFromIdentifier(identifier) ~= nil
end

function IsPlayerLoaded(source)
    return GetPlayerObject(source) ~= nil
end

function GetPlayerCoords(source, asVector)
    local ped = source and GetPlayerPed(source)
    if not ped or ped == 0 then return nil end
    local c = GetEntityCoords(ped)
    if asVector == false then return { x = c.x, y = c.y, z = c.z } end
    return c
end

function RegisterUsableItem(itemName, cb)
    if not GetFramework() or not Adapter.registerUsable then return false end
    return pcall(Adapter.registerUsable, itemName, cb)
end

CreateThread(GetFramework)

exports('GetFramework', GetFramework)
exports('GetFrameworkHandle', GetFrameworkHandle)
exports('GetPlayerObject', GetPlayerObject)
exports('GetPlayersLoaded', GetPlayersLoaded)
exports('GetGroup', GetGroup)
exports('GetLicense', GetLicense)
exports('GetIdentifier', GetIdentifier)
exports('GetCharacterId', GetCharacterId)
exports('GetCharacterName', GetCharacterName)
exports('GetNameByIdentifier', GetNameByIdentifier)
exports('GetJob', GetJob)
exports('GetJobName', GetJobName)
exports('HasJob', HasJob)
exports('GetPlayersWithJob', GetPlayersWithJob)
exports('GetJobOnlineCount', GetJobOnlineCount)
exports('GetJobs', GetJobs)
exports('SetJob', SetJob)
exports('GetSourceFromIdentifier', GetSourceFromIdentifier)
exports('IsIdentifierOnline', IsIdentifierOnline)
exports('IsPlayerLoaded', IsPlayerLoaded)
exports('GetPlayerCoords', GetPlayerCoords)
exports('RegisterUsableItem', RegisterUsableItem)
