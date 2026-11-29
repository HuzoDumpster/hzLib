function GetBucket()
    return LocalPlayer.state.hzeBucket or 0
end

function IsInInstance()
    return GetBucket() ~= 0
end

exports('GetBucket', GetBucket)
exports('IsInInstance', IsInInstance)
