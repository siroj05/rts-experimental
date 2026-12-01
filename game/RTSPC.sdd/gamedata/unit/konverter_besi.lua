return function(fraksi)
    local f2 = fraksi == 2
    local model = f2 and "konverter-besi-f2" or "konverter-besi"
    return {
        name = "Iron Converter",
        description = "Converts 30 energy into 1 iron per second. Keeps 200 energy in reserve",
        objectName = model .. ".glb",
        buildPic = model .. ".png",
        script = "konverter_besi.lua",
        category = "DARAT",
        health = 750,
        metalCost = 150,
        energyCost = 500,
        buildTime = 600,
        footprintx = 3,
        footprintz = 3,
        sightDistance = 200,
        levelGround = false,
        maxSlope = 8,
        collisionVolumeType = "box",
        collisionVolumeScales = f2 and "29 34 29" or "26 34 26",
        collisionVolumeOffsets = "0 17 0",
        onoffable = true,
        activateWhenBuilt = true,
        customParams = {
            fraksi = f2 and "2" or nil,
            dasar = f2 and "konverter_besi" or nil,
            konversi_energi = 30,
            konversi_besi = 1,
            cadangan_energi = 200,
        },
    }
end
