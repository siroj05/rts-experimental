-- Recoil mencari jalan yang bisa dilewati. AI membandingkan jalur langsung dengan jalur lewat sisi lain.
local sp = Spring
local function jarak2(x, z, a, b) return (x - a)^2 + (z - b)^2 end

local function GerakBaru(panas)
    local o, rute, kumpul, laju = {}, {}, {}, {}
    local frame, jatah
    local statistik = {cek = 0, belok = 0, kumpul = 0, lanjut = 0, batas = 0}

    function o.mulai(f)
        frame, jatah = f, 12
    end

    function o.lepas(u)
        local l = laju[u]
        if not l then return end
        if sp.ValidUnitID(u) and not sp.GetUnitIsDead(u) then
            sp.MoveCtrl.SetGroundMoveTypeData(u, {maxSpeed = l.normal, maxWantedSpeed = l.normal})
        end
        laju[u] = nil
    end

    function o.akhir()
        for u, l in pairs(laju) do
            if l.frame ~= frame then o.lepas(u) end
        end
        -- Simpan jalur hanya selama regu atau target yang memakainya masih aktif.
        if frame % 300 < 30 then
            for _, simpan in ipairs({rute, kumpul}) do
                for k, v in pairs(simpan) do
                    if frame - v.lihat > 40 * Game.gameSpeed then simpan[k] = nil end
                end
            end
        end
    end

    local function ukurJalur(moveID, sx, sz, tx, tz, kuat)
        if jatah <= 0 then return end
        jatah = jatah - 1
        local path = sp.RequestPath(moveID, sx, sp.GetGroundHeight(sx, sz), sz,
            tx, sp.GetGroundHeight(tx, tz), tz, 96)
        local titik = path and path:GetPathWayPoints()
        local akhir = titik and titik[#titik]
        if not akhir or jarak2(akhir[1], akhir[3], tx, tz) > 144^2 then return end
        local biaya, beban, puncak = 0, 0, 0
        for _, p in ipairs(titik) do
            local dx, dz = p[1] - sx, p[3] - sz
            local panjang = math.sqrt(dx * dx + dz * dz)
            local n = math.max(1, math.ceil(panjang / 128))
            for i = 1, n do
                local t = (i - .5) / n
                local ancaman = math.min(3, panas(sx + dx * t, sz + dz * t) / kuat)
                beban = beban + ancaman * panjang / n
                puncak = math.max(puncak, ancaman)
            end
            biaya = biaya + panjang
            sx, sz = p[1], p[3]
        end
        return biaya + 3 * beban, beban, biaya, puncak
    end

    function o.jalurPenguat(anggota, x, z, kuat, jarakMaks)
        local diperiksa = {}
        for _, u in ipairs(anggota) do
            local move = UnitDefs[sp.GetUnitDefID(u)].moveDef
            if not move then return false end
            if not diperiksa[move.id] then
                -- Sisakan anggaran pencarian jalur untuk regu yang sedang bertempur.
                if jatah <= 8 then return false end
                local sx, _, sz = sp.GetUnitPosition(u)
                local _, _, panjang, puncak = ukurJalur(move.id, sx, sz, x, z, math.max(120, kuat))
                if not panjang or panjang > jarakMaks or puncak > .7 then return false end
                diperiksa[move.id] = true
            end
        end
        return true
    end

    function o.belokan(k, unit, sx, sz, tx, tz, kuat)
        local cache = rute[k]
        if cache then
            cache.lihat = frame
            if jarak2(cache.tx, cache.tz, tx, tz) < 256^2 then
                if cache.x and jarak2(cache.x, cache.z, sx, sz) <= 180^2 then
                    cache.x, cache.z, cache.ulang = nil, nil, frame + 3 * Game.gameSpeed
                end
                if frame < cache.ulang then return cache.x, cache.z end
            end
        end
        local def = UnitDefs[sp.GetUnitDefID(unit)]
        local jauh = jarak2(sx, sz, tx, tz)
        if jauh < 600^2 or not def.moveDef then
            rute[k] = nil
            return
        end
        if jatah < 3 then return cache and cache.x, cache and cache.z end
        kuat = math.max(120, kuat)
        local moveID = def.moveDef.id
        local biaya, beban = ukurJalur(moveID, sx, sz, tx, tz, kuat)
        statistik.cek = statistik.cek + 1
        local x, z
        if not biaya or beban > 35 then
            local panjang = math.sqrt(jauh)
            local dx, dz = (tx - sx) / panjang, (tz - sz) / panjang
            local biayaTerbaik = biaya and biaya * .9 or math.huge
            for _, lebar in ipairs({384, -384, 768, -768}) do
                if jatah < 2 then break end
                local ax, az = (sx + tx) * .5 - dz * lebar, (sz + tz) * .5 + dx * lebar
                if ax > 32 and az > 32 and ax < Game.mapSizeX - 32 and az < Game.mapSizeZ - 32
                    and sp.TestMoveOrder(def.id, ax, sp.GetGroundHeight(ax, az), az, 0, 0, 0, true, false) then
                    local pergi = ukurJalur(moveID, sx, sz, ax, az, kuat)
                    local sambung = pergi and ukurJalur(moveID, ax, az, tx, tz, kuat)
                    if sambung and pergi + sambung < biayaTerbaik then
                        biayaTerbaik, x, z = pergi + sambung, ax, az
                    end
                end
            end
        end
        if x then statistik.belok = statistik.belok + 1 end
        rute[k] = {tx = tx, tz = tz, x = x, z = z,
            ulang = frame + 9 * Game.gameSpeed, lihat = frame}
        return x, z
    end

    -- Simpan batas asli. Speed cap lama dibersihkan saat unit mundur, menjadi raider, atau pindah tugas.
    function o.kompak(k, anggota, tx, tz, kuat, bolehKumpul)
        local lambat, ketua = math.huge, anggota[1]
        local titik = {}
        local cx, cz = 0, 0
        for i, u in ipairs(anggota) do
            local tipe = not laju[u] and sp.GetUnitMoveTypeData(u)
            local normal = laju[u] and laju[u].normal or (tipe and tipe.maxSpeed) or UnitDefs[sp.GetUnitDefID(u)].speed
            if normal < lambat then lambat, ketua = normal, u end
            local x, _, z = sp.GetUnitPosition(u)
            titik[i] = {u = u, x = x, z = z, normal = normal}
            cx, cz = cx + x, cz + z
        end
        cx, cz = cx / #titik, cz / #titik
        for _, p in ipairs(titik) do
            local lama = laju[p.u]
            if p.normal > lambat + .1 then
                if not lama or lama.batas ~= lambat then
                    sp.MoveCtrl.SetGroundMoveTypeData(p.u, {maxSpeed = lambat, maxWantedSpeed = lambat})
                    statistik.batas = statistik.batas + 1
                end
                laju[p.u] = {normal = p.normal, batas = lambat, frame = frame}
            elseif lama then
                o.lepas(p.u)
            end
        end
        if not bolehKumpul or #titik < 2 then
            kumpul[k] = nil
            return ketua
        end
        local catatan = kumpul[k] or {ulang = 0}
        catatan.lihat = frame
        kumpul[k] = catatan
        if catatan.sampai then
            local rapat = true
            for _, p in ipairs(titik) do
                if jarak2(p.x, p.z, catatan.x, catatan.z) > 250^2 then rapat = false break end
            end
            if not rapat and frame < catatan.sampai and panas(catatan.x, catatan.z) < kuat * .6 then
                return ketua, catatan.x, catatan.z
            end
            catatan.sampai, catatan.ulang = nil, frame + 22 * Game.gameSpeed
            statistik.lanjut = statistik.lanjut + 1
            return ketua
        end
        if frame < catatan.ulang or panas(cx, cz) >= kuat * .5 or jarak2(cx, cz, tx, tz) < 480^2 then
            return ketua
        end
        local belakang, depan
        for _, p in ipairs(titik) do
            p.jarak = jarak2(p.x, p.z, tx, tz)
            if not belakang or p.jarak > belakang.jarak then belakang = p end
            if not depan or p.jarak < depan.jarak then depan = p end
        end
        local renggang = math.sqrt(belakang.jarak) - math.sqrt(depan.jarak) > 420
        for _, p in ipairs(titik) do
            if jarak2(p.x, p.z, cx, cz) > 280^2 then renggang = true break end
        end
        if renggang and panas(belakang.x, belakang.z) < kuat * .5 then
            catatan.x, catatan.z = belakang.x, belakang.z
            catatan.sampai = frame + 12 * Game.gameSpeed
            statistik.kumpul = statistik.kumpul + 1
            return ketua, catatan.x, catatan.z
        end
        return ketua
    end

    function o.laporan()
        return string.format("ruteCek=%d belok=%d kumpulUlang=%d lanjutRegu=%d batasLaju=%d",
            statistik.cek, statistik.belok, statistik.kumpul, statistik.lanjut, statistik.batas)
    end
    return o
end

return GerakBaru
