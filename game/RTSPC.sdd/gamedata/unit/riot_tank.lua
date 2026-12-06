local profil = {
    {kunci = "riot_tank", pabrik = "pabrik_kendaraan", fraksi = "1", hp = 820, laju = 5.35,
        putar = 116, jangkauan = 25, jeda = 1.55, area = 7, robot = 74, ringan = 31, berat = 22, volume = "25 21 39"},
    {kunci = "riot_tank_f2", pabrik = "pabrik_kendaraan_f2", fraksi = "2", hp = 700, laju = 6.20,
        putar = 128, jangkauan = 28, jeda = 2.10, area = 9, robot = 91, ringan = 35, berat = 25, volume = "25 21 41"},
}

return function(units, weapons, armor, padananF2)
    local elmo, fps = 8, 30
    for _, p in ipairs(profil) do
        local f2 = p.fraksi == "2"
        local stem = p.kunci:gsub("_", "-")
        local dasar = units[f2 and "tank_ringan_f2" or "tank_ringan"]
        local namaSenjata = "rts_" .. p.kunci
        units[p.kunci] = {
            name = "Riot Tank",
            description = f2 and "Mobile wide-splash anti-infantry tank" or "Close-range anti-infantry tank",
            objectname = stem .. ".glb", buildpic = stem .. ".png", script = "unit_fraksi1.lua", category = "DARAT",
            health = p.hp, metalcost = 200, energycost = 680, buildtime = 18 * fps,
            canmove = true, canattack = true, movementstate = 1, sightdistance = 272,
            movementclass = f2 and "tank_f2" or "tank_ringan",
            footprintx = dasar.footprintx, footprintz = dasar.footprintz,
            collisionvolumetype = "box", collisionvolumescales = p.volume, collisionvolumeoffsets = "0 10.5 0",
            speed = p.laju * elmo, turnrate = p.putar * 65536 / (360 * fps),
            maxacc = 4.2 * elmo / (fps * fps), maxdec = .13,
            weapons = {{name = namaSenjata, onlytargetcategory = "DARAT"}},
            customparams = {duduki = "1", fraksi = p.fraksi, dasar = f2 and "riot_tank" or nil},
        }
        local senjata = {}
        for kunci, nilai in pairs(weapons.rts_meriam_medium) do senjata[kunci] = nilai end
        senjata.name = f2 and "Wide Splash Cannon" or "Riot Repeater"
        senjata.range, senjata.reloadtime, senjata.areaofeffect = p.jangkauan * elmo, p.jeda, p.area * elmo
        senjata.edgeeffectiveness = .52
        senjata.damage = {default = p.ringan, ringan = p.ringan, berat = p.berat, bangunan = 12,
            anti_swarm_infanteri = p.robot}
        weapons[namaSenjata] = senjata
        armor.ringan[#armor.ringan + 1] = p.kunci
        table.insert(units[p.pabrik].buildOptions, p.kunci)
    end
    padananF2.riot_tank_f2 = "riot_tank"
end
