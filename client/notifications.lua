local function Notify(desc, type, duration, position)
    -- Pre-Define some variables
    local vStatus
    local vDuration
    local vIcon
    local vIconColor
    local vPosition

    -- Handle the preferred input options
    if type then
        if type == "success" then
            vStatus    = "success"
            vIcon      = "check-circle"
            vIconColor = "#22C55E"
        elseif type == "error" then
            vStatus    = "error"
            vIcon      = "far fa-sad-cry"
            vIconColor = "#c53b22"
        elseif type == "info" then
            vStatus    = "inform"
            vIcon      = "info-circle"
            vIconColor = "#d0ff00"
        else
            vStatus    = "inform"
            vIcon      = "info-circle"
            vIconColor = "#d0ff00"
        end
    end

    if duration then
        vDuration = duration
    end

    if not desc then
        return
    end

    if position then
        vPosition = position
    end


    -- Notification
    lib.notify({
        description = desc,
        position = (vPosition and vPosition or 'top'),
        showDuration = true,
        duration = (vDuration and vDuration or 4000),
        type = vStatus,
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
        icon = vIcon,
        iconColor = vIconColor
    })
end

RegisterNetEvent('hzLib:notify', function(desc, type, duration, position)
    Notify(desc, type, duration, position)
end)


RegisterCommand("test", function(source, args, raw)
    if args[1] == "Notify" or args[1] == "notify" then
        Notify("Success Testing", "success", 7000, "top-right")
        Notify("Info Testing", "info", 7000, "top-right")
        Notify("Error Testing", "error", 7000, "top-right")
    end
end, false)



-- Final Exports
exports('Notify', Notify) -- Example  -->  exports['hzLib']:Notify("Something went horribly wrong!", "error", 7000, "top-right")