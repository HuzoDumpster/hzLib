local TITLES = { info = 'Notification', success = 'Succeed', error = 'Error', warning = 'Warning' }

local OX = {
    success = { 'success', 'check-circle', '#22C55E' },
    error   = { 'error', 'far fa-sad-cry', '#c53b22' },
    warning = { 'warning', 'triangle-exclamation', '#ffc454' },
    info    = { 'inform', 'info-circle', '#d0ff00' },
}

local function Notify(desc, kind, duration, position, opts)
    if not desc then return end
    if type(opts) ~= 'table' then opts = nil end

    if kind == 'inform' then kind = 'info' end
    if not TITLES[kind] then kind = 'info' end

    if GetResourceState('lation_ui') == 'started' then
        if pcall(function()
            exports.lation_ui:notify({
                title    = opts and opts.title or TITLES[kind],
                message  = desc,
                type     = kind,
                icon     = opts and opts.icon or nil,
                duration = duration or 4000,
                position = 'top-right',
            })
        end) then return end
    end

    local ox = OX[kind]
    lib.notify({
        title        = opts and opts.title or nil,
        description  = desc,
        position     = position or 'top',
        showDuration = true,
        duration     = duration or 4000,
        type         = ox[1],
        style = {
            backgroundColor = '#1E293B',
            color = '#E2E8F0',
            borderRadius = '12px',
            padding = '12px 16px',
            boxShadow = '0 4px 12px rgba(0, 0, 0, 0.3)',
            ['.description'] = {
                color = '#94A3B8',
                fontSize = '14px'
            },
            ['.title'] = {
                fontWeight = '600',
                fontSize = '16px',
                color = '#38BDF8'
            }
        },
        icon      = opts and opts.icon or ox[2],
        iconColor = ox[3],
    })
end

RegisterNetEvent('hzLib:notify', function(desc, kind, duration, position, opts)
    Notify(desc, kind, duration, position, opts)
end)

RegisterNetEvent('hzeLib:notify', function(desc, kind, duration, position, opts)
    Notify(desc, kind, duration, position, opts)
end)

exports('Notify', Notify)
