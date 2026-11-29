HZE_ADAPTERS = HZE_ADAPTERS or {}

local A = { id = 'qb' }
local QB

function A.detect() return GetResourceState(Config.FrameworkNames.QB) == 'started' end
function A.init() QB = exports[Config.FrameworkNames.QB]:GetCoreObject() return QB end
function A.data() return QB.Functions.GetPlayerData() end
function A.loaded(data) return data and data.citizenid ~= nil end
function A.identifier(data) return data.citizenid end

function A.job(j)
    if not j then return nil end
    local g = type(j.grade) == 'table' and j.grade or { level = j.grade }
    return {
        name = j.name, label = j.label, grade = tonumber(g.level) or 0,
        gradeName = g.name, gradeLabel = g.name, salary = j.payment,
        type = j.type, onDuty = j.onduty == true, isBoss = j.isboss == true,
    }
end

function A.money(data, account)
    if account == 'black_money' then return 0 end
    return data.money and data.money[account] or 0
end

function A.name(data)
    local c = data.charinfo
    return c and ('%s %s'):format(c.firstname or '', c.lastname or '') or nil
end

A.events = {
    loaded   = 'QBCore:Client:OnPlayerLoaded',
    unloaded = 'QBCore:Client:OnPlayerUnload',
    job      = 'QBCore:Client:OnJobUpdate',
    duty     = 'QBCore:Client:SetDuty',
}

HZE_ADAPTERS[#HZE_ADAPTERS + 1] = A
