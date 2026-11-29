HZE_ADAPTERS = HZE_ADAPTERS or {}

local A = { id = 'esx' }
local ESX

function A.detect() return GetResourceState(Config.FrameworkNames.ESX) == 'started' end
function A.init() ESX = exports[Config.FrameworkNames.ESX]:getSharedObject() return ESX end
function A.data() return ESX.GetPlayerData() end
function A.loaded(data)
    if ESX.IsPlayerLoaded then return ESX.IsPlayerLoaded() end
    return data and data.identifier ~= nil
end
function A.identifier(data) return data.identifier end

function A.job(j)
    if not j then return nil end
    return {
        name = j.name, label = j.label, grade = tonumber(j.grade) or 0,
        gradeName = j.grade_name, gradeLabel = j.grade_label, salary = j.grade_salary,
        type = j.type, onDuty = j.onDuty ~= false, isBoss = j.grade_name == 'boss',
    }
end

function A.money(data, account)
    local want = account == 'cash' and 'money' or account
    for _, acc in ipairs(data.accounts or {}) do
        if acc.name == want then return acc.money or 0 end
    end
    return 0
end

function A.name(data)
    if data.firstName then return ('%s %s'):format(data.firstName, data.lastName or '') end
    return data.name
end

A.events = {
    loaded   = 'esx:playerLoaded',
    unloaded = 'esx:onPlayerLogout',
    job      = 'esx:setJob',
}

HZE_ADAPTERS[#HZE_ADAPTERS + 1] = A
