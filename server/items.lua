-- Get the label of an item.
function GetItemLabel(itemName)
    if not FW or not FrameworkHandle then
        local fwType = GetFramework()
        if not fwType then
            return itemName
        end
    end

    local label

    if FW == 'esx' then
        label = FrameworkHandle.GetItemLabel(itemName)
    elseif FW == 'qb' or FW == 'qbox' then
        local item = FrameworkHandle.Shared.Items[itemName]
        if item then
            label = item.label
        end
    elseif FW == 'vrp' then
        label = itemName
    end

    if not label or label == itemName then
        local result = MySQL.scalar.await('SELECT label FROM items WHERE name = ?', { itemName })
        if result then
            label = result
        end
    end

    return label or itemName
end


-- Add items to the player's inventory
function GiveItem(playerId, itemName, itemCount, itemMetadata)
    if GetResourceState(Config.InventoryNames.OX_Inventory) == 'started' then
        exports[Config.InventoryNames.OX_Inventory]:AddItem(playerId, itemName, itemCount, itemMetadata)
        return
    elseif GetResourceState(Config.InventoryNames.QS_Inventory) == 'started' then
        exports[Config.InventoryNames.QS_Inventory]:AddItem(playerId, itemName, itemCount, nil, itemMetadata)
        return
    else
        if not FW or not FrameworkHandle then
            local fwType = GetFramework()
            if not fwType then
                return nil
            end
        end

        if FW == "esx" then
            local xPlayer = FrameworkHandle.GetPlayerFromId(playerId)
            if xPlayer then
                xPlayer.addInventoryItem(itemName, itemCount)
            end
        elseif FW == "qb" or FW == "qbox" then
            local Player = FrameworkHandle.Functions.GetPlayer(playerId)
            if Player then
                Player.Functions.AddItem(itemName, itemCount)
            end
        elseif FW == "vrp" then
            -- not implemented yet
        end
    end
end

-- Add weapons to the player's inventory
function GiveWeapon(playerId, weaponName, ammo)
    if GetResourceState(Config.InventoryNames.OX_Inventory) == 'started' then
        exports[Config.InventoryNames.OX_Inventory]:AddItem(playerId, weaponName, 1, { ammo = ammo })
        return
    end

    if GetResourceState(Config.InventoryNames.QS_Inventory) == 'started' then
        exports[Config.InventoryNames.QS_Inventory]:AddItem(playerId, weaponName, 1, nil, { ammo = ammo })
        return
    end

    if not FW or not FrameworkHandle then
        local fwType = GetFramework()
        if not fwType then
            return
        end
    end

    if FW == "esx" then
        local xPlayer = FrameworkHandle.GetPlayerFromId(playerId)
        if xPlayer then
            xPlayer.addWeapon(weaponName, ammo)
        end

    elseif FW == "qb" or FW == "qbox" then
        local Player = FrameworkHandle.Functions.GetPlayer(playerId)
        if Player then
            Player.Functions.AddItem(weaponName, 1, false, { ammo = ammo })
        end

    elseif FW == "vrp" then
        return
    end
end




exports("GiveItem", GiveItem);
exports("GiveWeapon", GiveWeapon);
exports("GetItemLabel", GetItemLabel);