-- Handle
FrameworkHandle = nil
FW              = nil


-- Get the Framework being used
function GetFramework()
    -- Method one; Most reliable; Main
    if GetResourceState(Config.FrameworkNames.ESX)  == 'started' then
        FrameworkHandle = exports[Config.FrameworkNames.ESX]:getSharedObject()
        FW = 'esx'
        return 'esx'
    elseif GetResourceState(Config.FrameworkNames.QB)   == 'started' then
        FrameworkHandle = exports[Config.FrameworkNames.QB]:GetCoreObject()
        FW = 'qb'
        return 'qb'
    elseif GetResourceState(Config.FrameworkNames.QBOX) == 'started' then
        FrameworkHandle = exports[Config.FrameworkNames.QBOX]:GetCoreObject()
        FW = 'qbox'
        return 'qbox'
    elseif GetResourceState(Config.FrameworkNames.VRP)  == 'started' then
        FW = 'vrp'
        return 'vrp'
    end

    -- Method two; Shared Object; Fallback
    for _, res in ipairs(GetResources()) do
        local okESX, TempESX = pcall(function()
            return exports[res].getSharedObject and exports[res]:getSharedObject()
        end)
        if okESX and TempESX and TempESX.getPlayerFromId then
            return 'esx'
        end

        local okQB, TempQBCore = pcall(function()
            return exports[res].GetCoreObject and exports[res]:GetCoreObject()
        end)
        if okQB and TempQBCore and TempQBCore.Functions and TempQBCore.Functions.GetPlayer then
            return 'qb'
        end
    end

    return nil
end

-- Get the framwork handle
function GetFrameworkHandle()
    if not FW or not FrameworkHandle then GetFramework() end
    return FrameworkHandle
end

-- Get the user's group based on the framework
function GetGroup(PlayerID)
    local Framework = GetFramework()

    if Framework == 'esx' then
        local xPlayer = ESX.GetPlayerFromId(PlayerID)
        return xPlayer and xPlayer.getGroup() or "user"
    elseif Framework == 'qb' then
        local ok, permissions = pcall(function()
            return QBCore.Functions.GetPermission(PlayerID)
        end)
        if ok and permissions then
            return permissions['admin'] and 'admin' or 'user'
        end
        return 'user'
    elseif Framework == 'qbox' then
        local ok, hasPerm = pcall(function()
            return exports['qbx_core']:HasPermission(PlayerID, 'admin')
        end)
        return (ok and hasPerm) and 'admin' or 'user'
    elseif Framework == 'vrp' then
        local ok, vRP = pcall(function()
            return exports['vrp']:getVrpObject()
        end)
        if ok and vRP then
            local uID = vRP.getUserId({PlayerID})
            local group = (uID and vRP.getUserGroupByType({uID, "group"})) or "user"
            return group
        end
        return "user"
    end

    return nil
end

-- Get amount of online players for a certain job
function GetJobOnlineCount(JobName)
    if not FW then GetFramework() end

    local onlineCount = 0

    -- ESX
    if FW == "esx" then
        local players = FrameworkHandle.GetExtendedPlayers('job', JobName)
        onlineCount = #players

    -- QB-Core
    elseif FW == "qb" then
        local players = FrameworkHandle.Functions.GetQBPlayers()
        for _, player in pairs(players) do
            if player.PlayerData.job and player.PlayerData.job.name == JobName then
                onlineCount = onlineCount + 1
            end
        end

    -- Qbox
    elseif FW == "qbox" then
        local players = FrameworkHandle:GetPlayers()
        for _, playerId in ipairs(players) do
            local player = FrameworkHandle:GetPlayer(playerId)
            if player and player.PlayerData.job and player.PlayerData.job.name == JobName then
                onlineCount = onlineCount + 1
            end
        end

    -- vRP
    elseif FW == "vrp" then
        local users = vRP.getUsers()
        for userId, _ in pairs(users) do
            if vRP.hasGroup(userId, JobName) then
                onlineCount = onlineCount + 1
            end
        end
    end

    return onlineCount
end

-- Get a player's job name
function GetJobName(source)
    if not FW then GetFramework() end
    if not FW then return nil end

    if FW == 'esx' then
        local xPlayer = FrameworkHandle.GetPlayerFromId(source)
        return xPlayer and xPlayer.job and xPlayer.job.name or nil

    elseif FW == 'qb' or FW == 'qbox' then
        local Player = FrameworkHandle.Functions.GetPlayer(source)
        return Player and Player.PlayerData and Player.PlayerData.job and Player.PlayerData.job.name or nil

    elseif FW == 'vrp' then
        local user_id = vRP.getUserId(source)
        if user_id then
            local job = vRP.getUserGroupByType(user_id, "job")
            return job
        end
    end

    return nil
end

-- Get a player's identifier
function GetIdentifier(source)
    if not FW then GetFramework() end
    if not FW then return nil end

    -- ESX
    if FW == 'esx' then
        local xPlayer = FrameworkHandle.GetPlayerFromId(source)
        if xPlayer and xPlayer.identifier then
            return xPlayer.identifier
        end
    end

    -- QB / QBOX
    if FW == 'qb' or FW == 'qbox' then
        local Player = FrameworkHandle.Functions.GetPlayer(source)
        if Player and Player.PlayerData and Player.PlayerData.citizenid then
            return Player.PlayerData.citizenid
        end
    end

    -- vRP
    if FW == 'vrp' then
        local user_id = vRP.getUserId(source)
        if user_id then
            return tostring(user_id)
        end
    end

    -- Fallback
    for _, id in ipairs(GetPlayerIdentifiers(source)) do
        if id:sub(1, 7) == "license" then
            return id
        end
    end

    return nil
end

-- Check if the player has a specified item or a weapon
function HasItem(source, itemName)
    if not FW then GetFramework() end
    if not FW then return false end
    local isWeapon = itemName:sub(1, 7) == "weapon_"

    if FW == 'esx' then
        local xPlayer = FrameworkHandle.GetPlayerFromId(source)
        if not xPlayer then return false end

        if isWeapon then
            for _, weapon in pairs(xPlayer.loadout or {}) do
                if weapon.name == itemName then
                    return true
                end
            end
            return false
        else
            local item = xPlayer.getInventoryItem(itemName)
            return item and item.count and item.count > 0
        end
    end

    if FW == 'qb' or FW == 'qbox' then
        local Player = FrameworkHandle.Functions.GetPlayer(source)
        if not Player then return false end

        if isWeapon then
            for _, item in pairs(Player.PlayerData.items or {}) do
                if item.name == itemName then
                    return true
                end
            end
            return false
        else
            local item = Player.Functions.GetItemByName(itemName)
            return item ~= nil
        end
    end

    if FW == 'vrp' then
        local user_id = vRP.getUserId(source)
        if not user_id then return false end

        if isWeapon then
            local weaponId = "wbody|" .. itemName:upper()
            local count = vRP.getInventoryItemAmount(user_id, weaponId)
            return count and count > 0
        else
            local count = vRP.getInventoryItemAmount(user_id, itemName)
            return count and count > 0
        end
    end

    return false
end

-- Give item to a player
function GiveItem(source, itemName, amount)
    if not FW then GetFramework() end
    if not FW then return false end

    if FW == 'esx' then
        local xPlayer = FrameworkHandle.GetPlayerFromId(source)
        if xPlayer then
            xPlayer.addInventoryItem(itemName, amount)
        end
    elseif FW == 'qb' or FW == 'qbox' then
        local Player = FrameworkHandle.Functions.GetPlayer(source)
        if Player then
            Player.Functions.AddItem(itemName, amount)
        end
    elseif FW == 'vrp' then
        local user_id = vRP.getUserId(source)
        if user_id then
            vRP.giveInventoryItem(user_id, itemName, amount, true)
        end
    end
end

-- Get a player's coordinates
function GetPlayerCoords(source, asVector)
    if not source then return nil end
    if not FW then GetFramework() end

    asVector = asVector ~= false

    local coords = nil

    if FW == 'esx' then
        local xPlayer = FrameworkHandle.GetPlayerFromId(source)
        if xPlayer and xPlayer.getCoords then
            coords = xPlayer.getCoords(true)
        end
    end

    if not coords and (FW == 'qb' or FW == 'qbox') then
        local Player = FrameworkHandle.Functions.GetPlayer(source)
        if Player and Player.PlayerData and Player.PlayerData.position then
            local pos = Player.PlayerData.position
            coords = vector3(pos.x, pos.y, pos.z)
        end
    end

    if not coords and FW == 'vrp' then
        local user_id = vRP.getUserId(source)
        if user_id then
            local pos = vRP.getPosition(source)
            if pos then
                coords = vector3(pos.x, pos.y, pos.z)
            end
        end
    end

    if not coords then
        local ped = GetPlayerPed(source)
        if ped and ped ~= 0 then
            coords = GetEntityCoords(ped)
        end
    end

    if not coords then return nil end

    if asVector then
        return coords
    else
        return { x = coords.x, y = coords.y, z = coords.z }
    end
end

-- Get a player's name
function GetCharacterName(source)
    if not FW then GetFramework() end
    if not FW then return nil end

    -- ESX
    if FW == 'esx' then
        local xPlayer = FrameworkHandle.GetPlayerFromId(source)
        local pName   = xPlayer.getName()
        if pName then
            return pName
        end
    end

    -- QB / QBOX
    if FW == 'qb' or FW == 'qbox' then
        local Player = FrameworkHandle.Functions.GetPlayer(source)
        if Player and Player.PlayerData and Player.PlayerData.charinfo then
            return Player.PlayerData.charinfo.firstname .. " " .. Player.PlayerData.charinfo.lastname
        end
    end

    -- vRP
    if FW == 'vrp' then
        local user_id = vRP.getUserId(source)
        if user_id then
            local iden = vRP.getUserIdentity(user_id)
            if iden then
                local f = iden.firstname
                local l = iden.name
                return f .. " " .. l
            end
        end
    end

    -- Fallback
    return "Unknown"
end

-- Register usable item
function RegisterUsableItem(itemName, cb)
    if not FW then GetFramework() end
    if not FW then return end

    if FW == 'esx' then
        FrameworkHandle.RegisterUsableItem(itemName, cb)
    elseif FW == 'qb' then
        FrameworkHandle.Functions.CreateUseableItem(itemName, function(source, item)
            cb(source, item)
        end)
    elseif FW == 'qbox' then
        FrameworkHandle:RegisterUsableItem(itemName, function(source, item)
            cb(source, item)
        end)
    end
end



CreateThread(function ()
    GetFramework()
end)


exports("GetFrameworkHandle", GetFrameworkHandle)
exports("GetGroup", GetGroup)
exports("HasItem", HasItem)
exports("GiveItem", GiveItem)
exports("GetPlayerCoords", GetPlayerCoords)
exports("GetFramework", GetFramework)
exports("RegisterUsableItem", RegisterUsableItem)
exports("GetJobOnlineCount", GetJobOnlineCount)
exports("GetJobName", GetJobName)
exports("GetIdentifier", GetIdentifier)
exports("GetCharacterName", GetCharacterName)