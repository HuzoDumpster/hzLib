local function NotifyPlayer(source, desc, kind, duration, position, opts)
    if not source then return end
    TriggerClientEvent('hzeLib:notify', source, desc, kind, duration, position, opts)
end

exports('NotifyPlayer', NotifyPlayer)
