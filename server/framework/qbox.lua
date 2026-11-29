HZE_ADAPTERS = HZE_ADAPTERS or {}

local A = { id = 'qbox' }
local QBX

local ACCOUNT = { cash = 'cash', bank = 'bank', crypto = 'crypto' }

function A.detect()
    return GetResourceState(Config.FrameworkNames.QBOX) == 'started'
end

function A.init()
    QBX = exports[Config.FrameworkNames.QBOX]
    return QBX
end

function A.getPlayer(src) return QBX:GetPlayer(src) end

function A.getPlayers()
    local list = {}
    for src in pairs(QBX:GetQBPlayers() or {}) do list[#list + 1] = tonumber(src) end
    return list
end

function A.identifier(p) return p.PlayerData and p.PlayerData.citizenid end

function A.name(p)
    local c = p.PlayerData and p.PlayerData.charinfo
    return c and c.firstname and ('%s %s'):format(c.firstname, c.lastname or '') or nil
end

function A.group(p, src)
    local ok, admin = pcall(function() return QBX:HasPermission(src, 'admin') end)
    if ok and admin then return 'admin' end
    return IsPlayerAceAllowed(src, 'command') and 'admin' or 'user'
end

function A.job(p)
    local j = p.PlayerData and p.PlayerData.job
    if not j then return nil end
    local g = type(j.grade) == 'table' and j.grade or { level = j.grade }
    return {
        name       = j.name,
        label      = j.label,
        grade      = tonumber(g.level) or 0,
        gradeName  = g.name,
        gradeLabel = g.name,
        salary     = j.payment,
        type       = j.type,
        onDuty     = j.onduty == true,
        isBoss     = j.isboss == true,
    }
end

function A.setJob(p, name, grade)
    return pcall(function() QBX:SetPlayerPrimaryJob(p.PlayerData.citizenid, name, tonumber(grade) or 0) end)
end

local function blackItem() return GetResourceState(Config.InventoryNames.OX_Inventory) == 'started' end

function A.getMoney(p, account)
    if account == 'black_money' then
        return blackItem() and (exports[Config.InventoryNames.OX_Inventory]:Search(p.PlayerData.source, 'count', 'black_money') or 0) or 0
    end
    return p.PlayerData.money[ACCOUNT[account] or account] or 0
end

function A.addMoney(p, account, amount, reason)
    if account == 'black_money' then
        return blackItem() and exports[Config.InventoryNames.OX_Inventory]:AddItem(p.PlayerData.source, 'black_money', amount) and true or false
    end
    return p.Functions.AddMoney(ACCOUNT[account] or account, amount, reason) ~= false
end

function A.removeMoney(p, account, amount, reason)
    if account == 'black_money' then
        return blackItem() and exports[Config.InventoryNames.OX_Inventory]:RemoveItem(p.PlayerData.source, 'black_money', amount) and true or false
    end
    return p.Functions.RemoveMoney(ACCOUNT[account] or account, amount, reason) ~= false
end

function A.sourceOf(identifier)
    local p = QBX:GetPlayerByCitizenId(identifier)
    return p and p.PlayerData.source or nil
end

function A.jobs()
    local out = {}
    local function add(list, kind)
        for name, j in pairs(list or {}) do
            local grades = {}
            for g, d in pairs(j.grades or {}) do
                grades[tonumber(g) or g] = { name = d.name, label = d.name, salary = d.payment, isBoss = d.isboss == true }
            end
            out[name] = { name = name, label = j.label, type = kind == 'gang' and 'gang' or j.type, grades = grades }
        end
    end
    add(QBX:GetJobs(), 'job')
    add(QBX:GetGangs(), 'gang')
    return out
end

function A.registerUsable(item, cb)
    QBX:CreateUseableItem(item, function(src, data) cb(src, data) end)
end

function A.nameOf(citizenid)
    local raw = MySQL.scalar.await('SELECT charinfo FROM players WHERE citizenid = ?', { citizenid })
    local ok, c = pcall(json.decode, raw or '')
    if not ok or type(c) ~= 'table' then return nil end
    return (('%s %s'):format(c.firstname or '', c.lastname or ''):gsub('^%s+', ''):gsub('%s+$', ''))
end

A.vehicleTable = 'player_vehicles'

function A.vehicleOwner(p, src)
    return { license = p.PlayerData.license or GetPlayerIdentifierByType(src, 'license'), citizenid = p.PlayerData.citizenid }
end

function A.ownerOfPlate(plate)
    return MySQL.scalar.await('SELECT citizenid FROM player_vehicles WHERE TRIM(plate) = ?', { plate })
end

A.events = {
    loaded   = { 'QBCore:Server:PlayerLoaded', function(p) return p and p.PlayerData and p.PlayerData.source end },
    unloaded = { 'QBCore:Server:OnPlayerUnload', function(src) return src end },
    job      = { 'QBCore:Server:OnJobUpdate', function(src) return src end },
}

HZE_ADAPTERS[#HZE_ADAPTERS + 1] = A
