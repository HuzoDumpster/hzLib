local function ox()
    return GetResourceState(Config.InventoryNames.OX_Inventory) == 'started' and exports[Config.InventoryNames.OX_Inventory] or nil
end
local function qs()
    return GetResourceState(Config.InventoryNames.QS_Inventory) == 'started' and exports[Config.InventoryNames.QS_Inventory] or nil
end

function GetInventoryProvider()
    if ox() then return 'ox' end
    if qs() then return 'qs' end
    return GetFramework() and 'framework' or nil
end

local function fwCount(src, name)
    local p = GetPlayerObject(src)
    if not p then return 0 end
    if FW == 'esx' then
        if name:sub(1, 7):lower() == 'weapon_' then
            return (p.hasWeapon(name:upper()) or p.hasWeapon(name)) and 1 or 0
        end
        local item = p.getInventoryItem(name)
        return item and (item.count or 0) or 0
    end
    local item = p.Functions.GetItemByName(name)
    return item and (item.amount or item.count or 0) or 0
end

local function countOne(src, name)
    local inv = ox()
    if inv then return inv:Search(src, 'count', name) or 0 end
    inv = qs()
    if inv then
        local ok, n = pcall(function() return inv:GetItemTotalAmount(src, name) end)
        return ok and (n or 0) or 0
    end
    return fwCount(src, name)
end

function CountItem(src, names)
    if type(names) ~= 'table' then return countOne(src, names) end
    local out = {}
    if #names == 0 then return out end
    local inv = ox()
    if inv then
        local res = inv:Search(src, 'count', names)
        if type(res) == 'table' then
            for _, n in ipairs(names) do out[n] = res[n] or 0 end
            return out
        end
        out[names[1]] = tonumber(res) or 0
        return out
    end
    for _, n in ipairs(names) do out[n] = countOne(src, n) end
    return out
end

function HasItem(src, name, amount)
    return CountItem(src, name) >= (amount or 1)
end

function CanCarryItem(src, name, count, metadata)
    local inv = ox()
    if inv then return inv:CanCarryItem(src, name, count or 1, metadata) and true or false end
    inv = qs()
    if inv then
        local ok, can = pcall(function() return inv:CanCarryItem(src, name, count or 1) end)
        return not ok or can ~= false
    end
    local p = FW == 'esx' and GetPlayerObject(src)
    if p and p.canCarryItem then return p.canCarryItem(name, count or 1) end
    return true
end

function AddItem(src, name, count, metadata, checkCarry)
    count = math.floor(tonumber(count) or 1)
    if count <= 0 then return false, 'invalid_count' end
    if checkCarry and not CanCarryItem(src, name, count, metadata) then return false, 'inventory_full' end

    local inv = ox()
    if inv then
        local ok, resp = inv:AddItem(src, name, count, metadata)
        if ok then return true end
        return false, resp
    end
    inv = qs()
    if inv then
        return inv:AddItem(src, name, count, nil, metadata) ~= false
    end

    local p = GetPlayerObject(src)
    if not p then return false, 'no_player' end
    if FW == 'esx' then
        if name:sub(1, 7):lower() == 'weapon_' then
            p.addWeapon(name:upper(), metadata and metadata.ammo or 0)
        else
            p.addInventoryItem(name, count)
        end
        return true
    end
    local ok = p.Functions.AddItem(name, count, nil, metadata)
    if ok and FrameworkHandle and FrameworkHandle.Shared then
        TriggerClientEvent('inventory:client:ItemBox', src, FrameworkHandle.Shared.Items[name], 'add', count)
    end
    return ok and true or false
end

function RemoveItem(src, name, count, metadata, slot)
    count = math.floor(tonumber(count) or 1)
    if count <= 0 then return true end
    local inv = ox()
    if inv then return inv:RemoveItem(src, name, count, metadata, slot) and true or false end
    inv = qs()
    if inv then return inv:RemoveItem(src, name, count, slot, metadata) ~= false end

    if CountItem(src, name) < count then return false end
    local p = GetPlayerObject(src)
    if not p then return false end
    if FW == 'esx' then
        if name:sub(1, 7):lower() == 'weapon_' then p.removeWeapon(name:upper()) else p.removeInventoryItem(name, count) end
        return true
    end
    return p.Functions.RemoveItem(name, count, slot) and true or false
end

function GetItemSlots(src, name)
    local inv = ox(); return inv and (inv:Search(src, 'slots', name) or {}) or nil
end
function GetItemSlot(src, slot)
    local inv = ox(); return inv and inv:GetSlot(src, slot) or nil
end
function GetInventoryItems(src)
    local inv = ox(); return inv and (inv:GetInventoryItems(src) or {}) or nil
end
function SetItemMetadata(src, slot, metadata)
    local inv = ox(); if not inv then return nil end
    return inv:SetMetadata(src, slot, metadata)
end
function SetItemDurability(src, slot, value)
    local inv = ox(); if not inv then return nil end
    return inv:SetDurability(src, slot, value)
end

local labels = {}

function GetItemDef(name)
    local inv = ox()
    if inv then return inv:Items(name) end
    if FW == 'esx' and FrameworkHandle and FrameworkHandle.Items then
        local i = FrameworkHandle.Items[name]
        return i and { name = name, label = i.label, weight = i.weight } or nil
    end
    if FrameworkHandle and FrameworkHandle.Shared and FrameworkHandle.Shared.Items then
        local i = FrameworkHandle.Shared.Items[name] or FrameworkHandle.Shared.Items[name:lower()]
        return i and { name = name, label = i.label, weight = i.weight } or nil
    end
    return nil
end

function ItemExists(name)
    return GetItemDef(name) ~= nil
end

function GetItemLabel(name, metadata)
    if metadata and metadata.label then return tostring(metadata.label) end
    if labels[name] then return labels[name] end
    local def = GetItemDef(name)
    local label = def and def.label
    if not label and FW == 'esx' and FrameworkHandle.GetItemLabel then
        label = FrameworkHandle.GetItemLabel(name)
    end
    if not label then
        local ok, result = pcall(MySQL.scalar.await, 'SELECT label FROM items WHERE name = ?', { name })
        if ok and result then label = result end
    end
    labels[name] = label or name
    return labels[name]
end

function GetItemImage(name, metadata)
    local img = metadata and metadata.image or name
    if ox() then return ('nui://ox_inventory/web/images/%s.png'):format(img) end
    if qs() then return ('nui://qs-inventory/html/images/%s.png'):format(img) end
    return ('nui://qb-inventory/html/images/%s.png'):format(img)
end

function GiveItem(src, name, count, metadata)
    return AddItem(src, name, count, metadata)
end
function GiveWeapon(src, weapon, ammo)
    return AddItem(src, weapon, 1, { ammo = ammo })
end

exports('GetInventoryProvider', GetInventoryProvider)
exports('CountItem', CountItem)
exports('HasItem', HasItem)
exports('CanCarryItem', CanCarryItem)
exports('AddItem', AddItem)
exports('RemoveItem', RemoveItem)
exports('GetItemSlots', GetItemSlots)
exports('GetItemSlot', GetItemSlot)
exports('GetInventoryItems', GetInventoryItems)
exports('SetItemMetadata', SetItemMetadata)
exports('SetItemDurability', SetItemDurability)
exports('GetItemDef', GetItemDef)
exports('ItemExists', ItemExists)
exports('GetItemLabel', GetItemLabel)
exports('GetItemImage', GetItemImage)
exports('GiveItem', GiveItem)
exports('GiveWeapon', GiveWeapon)
