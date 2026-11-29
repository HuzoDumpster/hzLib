local shownBy, shownRes = nil, nil

local function lationUp()
    return GetResourceState('lation_ui') == 'started'
end

local function ShowTextUI(text, opts)
    if not text or text == '' then return end
    if type(opts) ~= 'table' then opts = {} end
    local position = opts.position or 'right-center'
    shownRes = GetInvokingResource() or GetCurrentResourceName()

    if lationUp() then
        local ok = pcall(function()
            exports.lation_ui:showText({
                title       = opts.title,
                description = text,
                keybind     = opts.key,
                position    = position,
                icon        = opts.icon,
            })
        end)
        if ok then shownBy = 'lation' return end
    end

    lib.showTextUI(opts.key and ('[%s] %s'):format(opts.key, text) or text, { position = position, icon = opts.icon })
    shownBy = 'ox'
end

local function HideTextUI()
    if shownBy == 'lation' or lationUp() then
        pcall(function() exports.lation_ui:hideText() end)
    end
    if shownBy == 'ox' or lib.isTextUIOpen() then lib.hideTextUI() end
    shownBy, shownRes = nil, nil
end

AddEventHandler('onResourceStop', function(res)
    if shownBy and res == shownRes then HideTextUI() end
end)

exports('ShowTextUI', ShowTextUI)
exports('HideTextUI', HideTextUI)
