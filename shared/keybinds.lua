Keybinds = {}

-- Keybinds list
Keybinds["A"] = 34
Keybinds["B"] = 29
Keybinds["C"] = 26
Keybinds["D"] = 30
Keybinds["E"] = 46
Keybinds["F"] = 49
Keybinds["G"] = 47
Keybinds["H"] = 74
Keybinds["K"] = 311
Keybinds["L"] = 7
Keybinds["M"] = 244
Keybinds["N"] = 249
Keybinds["P"] = 199
Keybinds["Q"] = 44
Keybinds["R"] = 45
Keybinds["S"] = 33
Keybinds["T"] = 245
Keybinds["U"] = 303
Keybinds["V"] = 0
Keybinds["W"] = 32
Keybinds["X"] = 73
Keybinds["Y"] = 246
Keybinds["Z"] = 20
Keybinds["UpArr"] = 27
Keybinds["DownArr"] = 173
Keybinds["LeftArr"] = 174
Keybinds["RightArr"] = 175
Keybinds["LAlt"] = 19
Keybinds["F11"] = 344
Keybinds["NUM1"] = 157
Keybinds["NUM2"] = 158
Keybinds["NUM3"] = 160
Keybinds["NUM4"] = 164
Keybinds["NUM5"] = 165
Keybinds["NUM6"] = 159
Keybinds["NUM7"] = 161
Keybinds["NUM8"] = 162
Keybinds["NUM9"] = 163
Keybinds["LShift"] = 21
Keybinds["ESC"] = 322
Keybinds["F1"] = 288
Keybinds["F2"] = 289
Keybinds["F3"] = 170
Keybinds["F5"] = 166
Keybinds["F6"] = 167
Keybinds["F7"] = 168
Keybinds["F8"] = 169
Keybinds["F9"] = 56
Keybinds["F10"] = 57
Keybinds["~"] = 243
Keybinds["1"] = 157
Keybinds["2"] = 158
Keybinds["3"] = 160
Keybinds["4"] = 164
Keybinds["5"] = 165
Keybinds["6"] = 159
Keybinds["7"] = 161
Keybinds["8"] = 162
Keybinds["9"] = 163
Keybinds["-"] = 84
Keybinds["="] = 83
Keybinds["BACKSPACE"] = 177
Keybinds["TAB"] = 37
Keybinds["["] = 39
Keybinds["]"] = 40
Keybinds["ENTER"] = 18
Keybinds["CAPS"] = 137
Keybinds["LEFTSHIFT"] = 21
Keybinds[""] = 82
Keybinds["."] = 81
Keybinds["LEFTCTRL"] = 36
Keybinds["LEFTALT"] = 19
Keybinds["SPACE"] = 22
Keybinds["RIGHTCTRL"] = 70
Keybinds["HOME"] = 213
Keybinds["PAGEUP"] = 10
Keybinds["PAGEDOWN"] = 11
Keybinds["DELETE"] = 178
Keybinds["LEFT"] = 174
Keybinds["RIGHT"] = 175
Keybinds["TOP"] = 27
Keybinds["DOWN"] = 173
Keybinds["NENTER"] = 201
Keybinds["N4"] = 108
Keybinds["N5"] = 60
Keybinds["N6"] = 107
Keybinds["N+"] = 96
Keybinds["N-"] = 97
Keybinds["N7"] = 117
Keybinds["N8"] = 61
Keybinds["N9"] = 118

function IsValid(bindString)
    return Keybinds[bindString] ~= nil
end

function GetKeybindIndex(bindString)
    if Keybinds[bindString] ~= nil then
        return Keybinds[bindString]
    else
        return nil
    end
end

exports("IsValidKeybind", IsValid)
exports("GetKeybindIndex", GetKeybindIndex)