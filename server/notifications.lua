local function NotifyPlayer(source, desc, type, duration, position)
    if not source then return end
    TriggerClientEvent('hzLib:notify', source, desc, type, duration, position)
end

exports('NotifyPlayer', NotifyPlayer)