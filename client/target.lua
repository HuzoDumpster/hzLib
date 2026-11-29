local zones    = {}
local entities = {}
local counter  = 0

local function provider()
    if GetResourceState('ox_target') == 'started' then return 'ox' end
    if GetResourceState('qb-target') == 'started' then return 'qb' end
    return nil
end

local function toQb(options)
    local out, distance = {}, 0.0
    for i, o in ipairs(options) do
        distance = math.max(distance, o.distance or 2.0)
        out[i] = {
            label = o.label,
            icon  = o.icon,
            canInteract = o.canInteract and function(entity, dist)
                return o.canInteract(entity, dist, GetEntityCoords(PlayerPedId()), o.name)
            end or nil,
            action = function(entity)
                if o.onSelect then o.onSelect({ entity = entity, name = o.name }) end
            end,
        }
    end
    return out, distance > 0 and distance or 2.0
end

local function AddTargetZone(data)
    local p = provider()
    if not p or type(data) ~= 'table' or not data.coords or type(data.options) ~= 'table' then return nil end

    local res = GetInvokingResource() or GetCurrentResourceName()
    counter = counter + 1
    local id = ('%s_zone_%d'):format(res, counter)
    local c = vec3(data.coords.x, data.coords.y, data.coords.z)
    local handle

    if p == 'ox' then
        if data.size then
            handle = exports.ox_target:addBoxZone({
                coords = c, size = data.size, rotation = data.rotation or 0.0,
                debug = data.debug, options = data.options,
            })
        else
            handle = exports.ox_target:addSphereZone({
                coords = c, radius = data.radius or 1.0,
                debug = data.debug, options = data.options,
            })
        end
    else
        local options, distance = toQb(data.options)
        if data.size then
            exports['qb-target']:AddBoxZone(id, c, data.size.x, data.size.y, {
                name = id, heading = data.rotation or 0.0, debugPoly = data.debug,
                minZ = c.z - data.size.z / 2, maxZ = c.z + data.size.z / 2,
            }, { options = options, distance = distance })
        else
            exports['qb-target']:AddCircleZone(id, c, data.radius or 1.0, {
                name = id, debugPoly = data.debug, useZ = true,
            }, { options = options, distance = distance })
        end
        handle = id
    end

    zones[id] = { res = res, provider = p, handle = handle }
    return id
end

local function RemoveTargetZone(id)
    local z = id and zones[id]
    if not z then return false end
    zones[id] = nil
    if z.provider == 'ox' then
        if GetResourceState('ox_target') == 'started' then pcall(function() exports.ox_target:removeZone(z.handle) end) end
    elseif GetResourceState('qb-target') == 'started' then
        pcall(function() exports['qb-target']:RemoveZone(z.handle) end)
    end
    return true
end

local function AddTargetLocalEntity(entity, options)
    local p = provider()
    if not p or not entity or entity == 0 or type(options) ~= 'table' then return false end

    local res = GetInvokingResource() or GetCurrentResourceName()
    local names, labels = {}, {}
    for i, o in ipairs(options) do
        names[i] = o.name
        labels[i] = o.label
    end

    if p == 'ox' then
        exports.ox_target:addLocalEntity(entity, options)
    else
        local qbOptions, distance = toQb(options)
        exports['qb-target']:AddTargetEntity(entity, { options = qbOptions, distance = distance })
    end

    entities[entity] = { res = res, provider = p, names = names, labels = labels }
    return true
end

local function RemoveTargetLocalEntity(entity)
    local e = entity and entities[entity]
    if not e then return false end
    entities[entity] = nil
    if e.provider == 'ox' then
        if GetResourceState('ox_target') == 'started' then
            pcall(function() exports.ox_target:removeLocalEntity(entity, e.names) end)
        end
    elseif GetResourceState('qb-target') == 'started' then
        pcall(function() exports['qb-target']:RemoveTargetEntity(entity, e.labels) end)
    end
    return true
end

AddEventHandler('onResourceStop', function(res)
    for id, z in pairs(zones) do
        if z.res == res then RemoveTargetZone(id) end
    end
    for entity, e in pairs(entities) do
        if e.res == res then RemoveTargetLocalEntity(entity) end
    end
end)

exports('AddTargetZone', AddTargetZone)
exports('RemoveTargetZone', RemoveTargetZone)
exports('AddTargetLocalEntity', AddTargetLocalEntity)
exports('RemoveTargetLocalEntity', RemoveTargetLocalEntity)
