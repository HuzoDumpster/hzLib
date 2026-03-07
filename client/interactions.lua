local function MakeId()
    local res = GetInvokingResource() or "unknown"
    local id = ("%s_%d"):format(res, math.random(100000, 999999))
    return id
end

local ActiveInteractions = {}

local function ensureResourceEntry(res)
    if not ActiveInteractions[res] then
        ActiveInteractions[res] = {
            running = true,
            threads = {},
            targets = {},
            textuis = {},
            gta = {},
            all = {}
        }
    end
    return ActiveInteractions[res]
end


-------------------------------------------------
-- TARGET
-------------------------------------------------
local function CreateTarget(label, coords, radius, debug, icon, cb, deleteOnInteract)
    local res = GetInvokingResource() or "unknown"
    local interactionId = MakeId()
    local uniqueName = MakeId()
    icon = icon or 'fas fa-toolbox'

    local entry = ensureResourceEntry(res)

    -- ox_target
    if GetResourceState('ox_target') == 'started' then
        local zoneId

        local function handleSelect(data)
            if cb then cb(data) end
            if deleteOnInteract then
                exports.ox_target:removeZone(zoneId)
                entry.all[interactionId] = nil
            end
        end

        zoneId = exports.ox_target:addSphereZone({
            coords = coords,
            radius = radius,
            debug = debug,
            options = {
                {
                    name = uniqueName,
                    icon = icon,
                    label = label,
                    onSelect = handleSelect
                }
            }
        })

        entry.all[interactionId] = {
            type = "target",
            internalId = zoneId,
            thread = nil
        }

        return interactionId
    end

    -- qb-target
    if GetResourceState('qb-target') == 'started' then
        exports['qb-target']:AddBoxZone(
            uniqueName,
            coords,
            1.0, 1.0,
            {
                name = uniqueName,
                heading = 0,
                debugPoly = debug,
                minZ = coords.z - 1.0,
                maxZ = coords.z + 1.0
            },
            {
                options = {
                    {
                        name = uniqueName,
                        icon = icon,
                        label = label,
                        action = function(data)
                            if cb then cb(data) end
                            if deleteOnInteract then
                                exports['qb-target']:RemoveZone(uniqueName)
                                entry.all[interactionId] = nil
                            end
                        end
                    }
                },
                distance = radius
            }
        )

        entry.all[interactionId] = {
            type = "target",
            internalId = uniqueName,
            thread = nil
        }

        return interactionId
    end
end




-------------------------------------------------
-- TEXT UI
-------------------------------------------------
function dbg(msg, level)
    local COLORS = {
        warn    = "^3",
        success = "^2",
        error   = "^1",
        info    = "^5",
    }
    level = level and level:lower() or "info"
    local color = COLORS[level] or COLORS.info
    local output = ("^7[ %s | DEBUG | %s%s^7 ]>  %s"):format(GetCurrentResourceName(), color, level:upper(), tostring(msg))
    print(output)
end

local function CreateTextUI(label, pos, dist, position, icon, key, keyLabel, cb, deleteOnInteract)
    local res = GetInvokingResource() or "unknown"
    local interactionId = MakeId()
    ensureResourceEntry(res)

    icon = icon or "hand"
    position = position or "right-center"
    keyLabel = keyLabel or "E"
    key = key or 38
    local visibleText = "[" .. keyLabel .. "] " .. label

    local thread = CreateThread(function()
        while ActiveInteractions[res] and ActiveInteractions[res].running do
            Wait(3)

            local ped = PlayerPedId()
            local pCoords = GetEntityCoords(ped)
            local distance = #(pCoords - pos)
            local isOpen = lib.isTextUIOpen()

            if distance <= dist then
                if not isOpen or CurrentTextUIOwner == interactionId then
                    if CurrentTextUIOwner ~= interactionId then
                        lib.showTextUI(visibleText, { position = position, icon = icon })
                        CurrentTextUIOwner = interactionId
                    end
                end

                if IsControlJustReleased(0, key) then
                    if cb then cb(true) end
                    if deleteOnInteract then
                        lib.hideTextUI()
                        CurrentTextUIOwner = nil
                        ActiveInteractions[res].all[interactionId] = nil
                        return
                    end
                end

            else
                if CurrentTextUIOwner == interactionId then
                    lib.hideTextUI()
                    CurrentTextUIOwner = nil
                end
            end
        end
    end)

    ActiveInteractions[res].all[interactionId] = {
        type = "textui",
        internalId = interactionId,
        thread = thread
    }

    return interactionId
end





-------------------------------------------------
-- GTA INTERACTION
-------------------------------------------------
local function CreateGTAInteraction(label, pos, dist, key, cb, deleteOnInteract)
    local res = GetInvokingResource() or "unknown"
    local interactionId = MakeId()
    ensureResourceEntry(res)
    key = key or 38

    local thread = CreateThread(function()
        local showingHelp = false

        while ActiveInteractions[res] and ActiveInteractions[res].running do
            Wait(0)
            local ped = PlayerPedId()
            local pCoords = GetEntityCoords(ped)
            local distance = #(pCoords - pos)

            if distance <= dist then
                if not showingHelp then
                    showingHelp = true
                    BeginTextCommandDisplayHelp("STRING")
                    AddTextComponentSubstringPlayerName(("Press ~INPUT_CONTEXT~ to %s"):format(label))
                    EndTextCommandDisplayHelp(0, false, true, -1)
                end

                if IsControlJustReleased(0, key) then
                    if cb then cb(true) end
                    if deleteOnInteract then
                        ActiveInteractions[res].all[interactionId] = nil
                        return
                    end
                end
            else
                showingHelp = false
            end
        end
    end)

    ActiveInteractions[res].all[interactionId] = {
        type = "gta",
        internalId = interactionId,
        thread = thread
    }

    return interactionId
end



-------------------------------------------------
-- CLEANUP
-------------------------------------------------
AddEventHandler("onResourceStop", function(res)
    local data = ActiveInteractions[res]
    if not data then return end

    for interactionId, entry in pairs(data.all) do
        if entry.thread then
            TerminateThread(entry.thread)
        end

        if entry.type == "target" then
            if GetResourceState("ox_target") == 'started' then
                exports.ox_target:removeZone(entry.internalId)
            elseif GetResourceState("qb-target") == 'started' then
                exports['qb-target']:RemoveZone(entry.internalId)
            end

        elseif entry.type == "textui" then
            lib.hideTextUI()
        end
    end

    ActiveInteractions[res] = nil
end)


local function RemoveInteraction(interactionId)
    for res, data in pairs(ActiveInteractions) do
        local entry = data.all[interactionId]
        if entry then
            if entry.thread then
                TerminateThread(entry.thread)
            end
            if entry.type == "target" then
                if GetResourceState("ox_target") == 'started' then
                    exports.ox_target:removeZone(entry.internalId)
                elseif GetResourceState("qb-target") == 'started' then
                    exports['qb-target']:RemoveZone(entry.internalId)
                end

            elseif entry.type == "textui" then
                lib.hideTextUI()
            end

            data.all[interactionId] = nil
            return true
        end
    end

    return false
end


-------------------------------------------------
-- EXPORTS
-------------------------------------------------
exports('CreateTarget', CreateTarget)
exports('CreateTextUI', CreateTextUI)
exports('CreateGTAInteraction', CreateGTAInteraction)
exports('RemoveInteraction', RemoveInteraction)
