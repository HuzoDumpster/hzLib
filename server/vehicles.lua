local PROVIDERS = {
    {
        id = 'mVehicle',
        give = function(src, plate) exports.mVehicle:ItemCarKeys(src, 'add', plate) end,
        take = function(src, plate) exports.mVehicle:ItemCarKeys(src, 'delete', plate) end,
    },
    {
        id = 'qbx_vehiclekeys',
        give = function(src, plate, veh) exports.qbx_vehiclekeys:GiveKeys(src, veh or plate) end,
        take = function(src, plate, veh) exports.qbx_vehiclekeys:RemoveKeys(src, veh or plate) end,
    },
    {
        id = 'qb-vehiclekeys',
        give = function(src, plate) TriggerClientEvent('qb-vehiclekeys:client:AddKeys', src, plate) end,
        take = function(src, plate) TriggerEvent('qb-vehiclekeys:server:RemoveKey', src, plate) end,
    },
    {
        id = 'wasabi_carlock',
        give = function(src, plate) exports.wasabi_carlock:GiveKey(src, plate) end,
        take = function(src, plate) exports.wasabi_carlock:RemoveKey(src, plate) end,
    },
}

local function provider()
    local want = Config.VehicleKeys or 'auto'
    for _, p in ipairs(PROVIDERS) do
        if (want == 'auto' or want == p.id) and GetResourceState(p.id) == 'started' then return p end
    end
    return nil
end

local function trim(plate) return plate and (tostring(plate):gsub('^%s+', ''):gsub('%s+$', '')) or nil end

function GiveVehicleKeys(src, plate, vehicle)
    local p = provider()
    if not p or not plate then return false end
    return pcall(p.give, src, trim(plate), vehicle)
end

function RemoveVehicleKeys(src, plate, vehicle)
    local p = provider()
    if not p or not plate then return false end
    return pcall(p.take, src, trim(plate), vehicle)
end

function GetVehicleKeysProvider()
    local p = provider()
    return p and p.id or nil
end

function GetVehicleTable()
    return GetFramework() and Adapter.vehicleTable or 'owned_vehicles'
end

function GetVehicleOwnerColumns(src)
    local p = GetPlayerObject(src)
    if not p then return nil end
    return Adapter.vehicleOwner(p, src)
end

function GetVehicleOwner(plate)
    if not plate or not GetFramework() then return nil end
    local ok, owner = pcall(Adapter.ownerOfPlate, trim(plate))
    return ok and owner or nil
end

exports('GiveVehicleKeys', GiveVehicleKeys)
exports('RemoveVehicleKeys', RemoveVehicleKeys)
exports('GetVehicleKeysProvider', GetVehicleKeysProvider)
exports('GetVehicleTable', GetVehicleTable)
exports('GetVehicleOwnerColumns', GetVehicleOwnerColumns)
exports('GetVehicleOwner', GetVehicleOwner)
