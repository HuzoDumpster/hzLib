HZE_ADAPTERS = HZE_ADAPTERS or {}

local A = { id = 'esx' }
local ESX

local ACCOUNT = { cash = 'money', bank = 'bank', black_money = 'black_money' }

function A.detect()
    return GetResourceState(Config.FrameworkNames.ESX) == 'started'
end

function A.init()
    ESX = exports[Config.FrameworkNames.ESX]:getSharedObject()
    return ESX
end

function A.getPlayer(src) return ESX.GetPlayerFromId(src) end

function A.getPlayers()
    local list = {}
    for _, x in pairs(ESX.GetExtendedPlayers()) do list[#list + 1] = x.source end
    return list
end

function A.identifier(p) return p.identifier end

function A.name(p)
    local ok, name = pcall(p.getName)
    return ok and name or nil
end

function A.group(p)
    return p.getGroup and p.getGroup() or 'user'
end

function A.job(p)
    local j = p.job
    if not j then return nil end
    return {
        name       = j.name,
        label      = j.label,
        grade      = tonumber(j.grade) or 0,
        gradeName  = j.grade_name,
        gradeLabel = j.grade_label,
        salary     = j.grade_salary,
        type       = j.type,
        onDuty     = j.onDuty ~= false,
        isBoss     = j.grade_name == 'boss',
    }
end

function A.setJob(p, name, grade)
    p.setJob(name, tonumber(grade) or 0)
    return true
end

function A.getMoney(p, account)
    local acc = p.getAccount(ACCOUNT[account] or account)
    return acc and acc.money or 0
end

function A.addMoney(p, account, amount, reason)
    p.addAccountMoney(ACCOUNT[account] or account, amount, reason)
    return true
end

function A.removeMoney(p, account, amount, reason)
    p.removeAccountMoney(ACCOUNT[account] or account, amount, reason)
    return true
end

function A.sourceOf(identifier)
    local x = ESX.GetPlayerFromIdentifier(identifier)
    return x and x.source or nil
end

function A.jobs()
    local out = {}
    for name, j in pairs(ESX.GetJobs() or {}) do
        local grades = {}
        for g, d in pairs(j.grades or {}) do
            grades[tonumber(g) or g] = { name = d.name, label = d.label, salary = d.salary, isBoss = d.name == 'boss' }
        end
        out[name] = { name = name, label = j.label, type = j.type, grades = grades }
    end
    return out
end

function A.registerUsable(item, cb)
    ESX.RegisterUsableItem(item, function(src, _, data) cb(src, data) end)
end

function A.nameOf(identifier)
    local row = MySQL.single.await('SELECT firstname, lastname FROM users WHERE identifier = ?', { identifier })
    if not row then return nil end
    return (('%s %s'):format(row.firstname or '', row.lastname or ''):gsub('^%s+', ''):gsub('%s+$', ''))
end

A.vehicleTable = 'owned_vehicles'

function A.vehicleOwner(p)
    return { owner = p.identifier }
end

function A.ownerOfPlate(plate)
    return MySQL.scalar.await('SELECT owner FROM owned_vehicles WHERE TRIM(plate) = ?', { plate })
end

A.events = {
    loaded   = { 'esx:playerLoaded', function(src) return src end },
    unloaded = { 'esx:playerLogout', function(src) return src end },
    job      = { 'esx:setJob', function(src) return src end },
}

HZE_ADAPTERS[#HZE_ADAPTERS + 1] = A
