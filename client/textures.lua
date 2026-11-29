local icons = {
    'door_locked',
    'door_unlocked',
}

local txd = CreateRuntimeTxd('hze_icons')

for _, name in ipairs(icons) do
    CreateRuntimeTextureFromImage(txd, name, ('web/icons/%s.png'):format(name))
end
