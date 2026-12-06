-- Kedua Anti-Swarm memakai statistik hasil kalibrasi. AI memilih jenis unit lewat bobotnya sendiri.
local function salin(tabel)
    local hasil = {}
    for kunci, nilai in pairs(tabel) do
        hasil[kunci] = type(nilai) == "table" and salin(nilai) or nilai
    end
    return hasil
end

local infanteri = {robot_infanteri = true, robot_roket = true, robot_infanteri_f2 = true, robot_roket_f2 = true,
    robot_skirmisher = true}
local profil = {
    {kunci = "robot_anti_swarm", pabrik = "pabrik_robot", fraksi = "1", hp = 470,
        laju = 4.65, aksel = 5.5, putar = 220, jangkauan = 23, diameter = 4.6,
        tick = 2, robot = 4.57, ringan = 1.07, berat = .57, bangunan = .43, volume = "14 16 12"},
    {kunci = "robot_anti_swarm_f2", pabrik = "pabrik_robot_f2", fraksi = "2", hp = 420,
        laju = 5.2, aksel = 6, putar = 240, jangkauan = 24, diameter = 5.2,
        tick = 3, robot = 5.6, ringan = 1.65, berat = .85, bangunan = .60, volume = "13 16 12"},
}

return function(units, weapons, movement, armor)
    local ringan, robot = {}, {}
    for _, kunci in ipairs(armor.ringan) do
        local kelas = infanteri[kunci] and robot or ringan
        kelas[#kelas + 1] = kunci
    end
    armor.ringan, armor.anti_swarm_infanteri = ringan, robot
    -- Pertahankan damage lama semua senjata lain terhadap Infantry dan Rocket Robot.
    for _, senjata in pairs(weapons) do
        if senjata.damage then
            senjata.damage.anti_swarm_infanteri = senjata.damage.ringan or senjata.damage.default
        end
    end

    local elmo, fps = 8, 30
    for _, p in ipairs(profil) do
        local stem = p.kunci:gsub("_", "-")
        local senjata = "rts_" .. p.kunci
        units[p.kunci] = {
            name = "Anti-Swarm Robot", description = "Close-range anti-infantry support",
            objectname = stem .. ".glb", buildpic = stem .. ".png",
            script = "unit_fraksi1.lua", category = "DARAT",
            health = p.hp, metalcost = 160, energycost = 520, buildtime = 14 * fps,
            canmove = true, canattack = true, movementstate = 1, movementclass = p.kunci,
            footprintx = 1, footprintz = 1, sightdistance = 34 * elmo,
            collisionvolumetype = "box", collisionvolumescales = p.volume, collisionvolumeoffsets = "0 8 0",
            speed = p.laju * elmo, maxacc = p.aksel * elmo / (fps * fps), maxdec = .13,
            turnrate = p.putar * 65536 / (360 * fps),
            weapons = {{name = senjata, onlytargetcategory = "DARAT", mainDir = "0 0 1", maxAngleDif = 180}},
            customparams = {duduki = "1", fraksi = p.fraksi,
                dasar = p.fraksi == "2" and "robot_anti_swarm" or nil,
                ganti_moncong = p.fraksi == "1" and "tembak" or nil},
        }
        local repeater = salin(weapons.rts_robot_infanteri)
        repeater.name = p.fraksi == "1" and "Twin Repeater" or "Anti-Swarm Repeater"
        repeater.range, repeater.areaofeffect = p.jangkauan * elmo, p.diameter * elmo
        repeater.reloadtime, repeater.burstrate, repeater.burst = p.tick / fps, p.tick / fps, 1
        repeater.edgeeffectiveness = .55
        repeater.damage = {default = p.ringan, ringan = p.ringan, berat = p.berat,
            bangunan = p.bangunan, anti_swarm_infanteri = p.robot}
        weapons[senjata] = repeater
        movement[#movement + 1] = {name = p.kunci, footprintx = 1, footprintz = 1, speedmodclass = 1,
            maxslope = 28, maxwaterdepth = 0}
        ringan[#ringan + 1] = p.kunci

        local pabrik = units[p.pabrik]
        pabrik.description = p.fraksi == "1" and "Produces Engineer and combat robots" or "Produces combat robots"
        table.insert(pabrik.buildOptions, p.kunci)
    end
end
