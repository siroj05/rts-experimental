-- Heavy Tank Fraksi 1 (✅ user 2026-11-28: "ada serah terima dari gpt heavy tank fraksi 1, tolong integrasikan"). Model
-- dua laras dari Codex (blender-assets/fraksi-1/heavy-tank-f1-review), dipasang tools/pasang_heavy_tank_f1.py.
-- Heavy Tank Fraksi 2 (heavy_tank_f2) menjadi padanannya di gamedata/fraksi2.lua.
-- 🟡 Statistik sama dengan Heavy Tank F2 yang sudah ada: 1,5x biaya Medium, 1,67x HP, lebih lambat. Senjata F1 dua
-- laras 2 x 105 per 3,5 detik, F2 tiga laras 3 x 70 per 3,5 detik (DPS sama, 60/detik).
return function(units, weapons, movement)
    local m = units.medium_tank
    local berat = {}
    for k, v in pairs(m) do berat[k] = v end
    berat.name, berat.description = "Heavy Tank", "Slow twin-barrel assault tank"
    berat.objectname, berat.buildPic, berat.script = "heavy-tank.glb", "heavy-tank.png", "unit_fraksi1.lua"
    berat.movementclass = "heavy_tank"
    berat.maxdamage, berat.metalcost, berat.energycost, berat.buildtime = 2000, 450, 1575, 1050
    berat.footprintx, berat.footprintz = 3, 3
    berat.speed = 32                    -- 4 m/detik
    berat.turnrate = 65536 / 5 / 30     -- 72°/detik
    -- Lambung model 4,7 x 7,5 x 3,3 m (37 x 60 x 26 elmo); kotak 90% lebar/panjang, 80% tinggi.
    berat.collisionvolumetype = "box"
    berat.collisionvolumescales = "34 21 54"
    berat.collisionvolumeoffsets = "0 10 0"
    berat.customparams = {duduki = "1", turret_speed = "100", ganti_moncong = "tembak"}
    berat.weapons = {{name = "rts_meriam_berat", onlytargetcategory = "DARAT"}}
    units.heavy_tank = berat
    movement[#movement + 1] = {name = "heavy_tank", footprintx = 3, footprintz = 3, speedmodclass = 0,
        maxslope = 28, maxwaterdepth = 0}

    local meriam = {}
    for k, v in pairs(weapons.rts_meriam_medium) do meriam[k] = v end
    -- customparams disalin terpisah: defs.lua menulis kawah_ukuran per senjata.
    meriam.customparams = {}
    for k, v in pairs(weapons.rts_meriam_medium.customparams or {}) do meriam.customparams[k] = v end
    meriam.name = "Heavy Twin Cannon"
    meriam.damage = {default = 105}
    meriam.burst, meriam.burstrate, meriam.reloadtime = 2, .25, 3.5
    meriam.areaofeffect = 24
    weapons.rts_meriam_berat = meriam
end
