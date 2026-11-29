if GetCurrentResourceName() == 'hzeLib' then return end

local cache = {}
local lib_ = exports.hzeLib

hze = setmetatable({}, {
    __index = function(self, name)
        local fn = cache[name]
        if fn then return fn end
        fn = function(...) return lib_[name](nil, ...) end
        cache[name] = fn
        return fn
    end,
})

function hze.ready(timeout)
    local deadline = GetGameTimer() + (timeout or 10000)
    while GetResourceState('hzeLib') ~= 'started' do
        if GetGameTimer() > deadline then return false end
        Wait(100)
    end
    return true
end

if not IsDuplicityVersion() then
    local jgHidden, asked = false, false

    AddEventHandler('jg-hud:hze:hidden', function(hidden)
        jgHidden = hidden == true
        asked = true
    end)

    AddEventHandler('onClientResourceStart', function(res)
        if res == 'jg-hud' then jgHidden, asked = false, false end
    end)

    AddEventHandler('onClientResourceStop', function(res)
        if res == 'jg-hud' then jgHidden, asked = false, true end
    end)

    function hze.HudHidden()
        if IsHudHidden() then return true end
        if not asked then
            asked = true
            if GetResourceState('jg-hud') == 'started' then
                local ok, hidden = pcall(function() return exports['jg-hud']:hzeIsHidden() end)
                jgHidden = ok and hidden == true
            end
        end
        return jgHidden
    end
end
