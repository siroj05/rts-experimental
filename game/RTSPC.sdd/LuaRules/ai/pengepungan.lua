-- Penilaian jalur serbu dan posisi artileri berdasarkan intel sekutu.
local sp = Spring
local M = {}
local function jarak(x, z, tx, tz) return math.sqrt((x - tx)^2 + (z - tz)^2) end

local function bisaLewat(def, x, z)
    return x > 32 and z > 32 and x < Game.mapSizeX - 32 and z < Game.mapSizeZ - 32
        and sp.TestMoveOrder(def.id, x, sp.GetGroundHeight(x, z), z, 0, 0, 0, true, false)
end

function M.baru(panas, panasGerak, lihat, minimum)
    local o = {}
    local pertahanan, tembak = {}, {}
    local frame, jatah

    function o.mulai(f, bangunan)
        frame, jatah = f, {serbu = 5, artileri = 8}
        pertahanan = {}
        for u, b in pairs(bangunan) do
            local def = UnitDefs[b.def]
            if not b.dibangun and (def.maxWeaponRange or 0) > 0 then
                pertahanan[#pertahanan + 1] = {u = u, x = b.x, z = b.z, range = def.maxWeaponRange, nilai = def.metalCost * 3}
            end
        end
        table.sort(pertahanan, function(a, b) return a.u < b.u end)
    end

    local function jalur(tugas, def, x, z, tx, tz, toleransi)
        if jatah[tugas] <= 0 or not def.moveDef or not bisaLewat(def, tx, tz) then return end
        jatah[tugas] = jatah[tugas] - 1
        local path = sp.RequestPath(def.moveDef.id, x, sp.GetGroundHeight(x, z), z,
            tx, sp.GetGroundHeight(tx, tz), tz, toleransi)
        local titik = path and path:GetPathWayPoints()
        local akhir = titik and titik[#titik]
        if akhir and jarak(akhir[1], akhir[3], tx, tz) < toleransi + 64 then return titik end
    end

    -- Nilai jalan nyata dari QTPFS. Simpan lokasi aman terakhir dan senjata pertama yang menutup jalan.
    local function nilaiJalur(titik, x, z, kuat, calon)
        local panjang, paparan, beban, blok = 0, 0, 0, nil
        local tungguX, tungguZ = x, z
        for _, p in ipairs(titik) do
            local tx, tz = p[1], p[3]
            local len = jarak(x, z, tx, tz)
            local n = math.max(1, math.ceil(len / 96))
            for i = 1, n do
                local sx, sz = x + (tx - x) * i / n, z + (tz - z) * i / n
                local panasLokal = panas(sx, sz)
                beban = beban + math.min(3, panasLokal / kuat) * len / n
                local kena
                for _, d in ipairs(calon) do
                    if jarak(sx, sz, d.x, d.z) < d.range + 70 then
                        paparan = paparan + len / n
                        if not kena or d.nilai > kena.nilai then kena = d end
                    end
                end
                if not blok then
                    if kena then blok = kena
                    elseif panasLokal < kuat * .75 then tungguX, tungguZ = sx, sz end
                end
            end
            panjang, x, z = panjang + len, tx, tz
        end
        return panjang + beban * 2 + paparan * 4, blok, tungguX, tungguZ
    end

    function o.jalur(unit, x, z, tx, tz, kuat)
        local def = UnitDefs[sp.GetUnitDefID(unit)]
        local arah = math.atan2(z - tz, x - tx)
        local calon = {}
        for _, d in ipairs(pertahanan) do
            if jarak(d.x, d.z, tx, tz) <= d.range + 1160 then calon[#calon + 1] = d end
        end
        local terbaik
        for _, geser in ipairs({0, .70, -.70, 1.22, -1.22}) do
            local a = arah + geser
            local ax, az = tx + math.cos(a) * 300, tz + math.sin(a) * 300
            local titik = jalur("serbu", def, x, z, ax, az, 64)
            if titik then
                -- Nilai juga titik tujuan, walau pathfinder boleh berhenti sedikit sebelum titik itu.
                titik[#titik + 1] = {ax, 0, az}
                local biaya, blok, wx, wz = nilaiJalur(titik, x, z, math.max(180, kuat), calon)
                local skor = biaya + (blok and 1400 or 0)
                if not terbaik or skor < terbaik.skor then
                    terbaik = {x = ax, z = az, wx = wx, wz = wz, blok = blok and blok.u, skor = skor, sisi = geser}
                end
            end
        end
        return terbaik
    end

    local function aman(x, z, kuat)
        if panasGerak(x, z) > kuat then return false end
        for _, d in ipairs(pertahanan) do
            if jarak(x, z, d.x, d.z) < d.range + 56 then return false end
        end
        return true
    end

    local function amanDicapai(titik, x, z)
        for _, p in ipairs(titik) do
            for _, d in ipairs(pertahanan) do
                local dx, dz = p[1] - x, p[3] - z
                local t = math.max(0, math.min(1, ((d.x - x) * dx + (d.z - z) * dz) / math.max(1, dx * dx + dz * dz)))
                local awal = jarak(x, z, d.x, d.z)
                local terdekat = jarak(x + dx * t, z + dz * t, d.x, d.z)
                -- Dari dalam zona tembak, izinkan mundur selama tidak makin mendekati senjata.
                if terdekat + 4 < math.min(awal, d.range + 45) then return false end
            end
            x, z = p[1], p[3]
        end
        return true
    end

    function o.posisiArtileri(u, def, x, z, utamakan, kuat, terpakai, tempat)
        local lama = tembak[u]
        local range = def.maxWeaponRange
        local calon = {}
        for _, d in ipairs(pertahanan) do
            local dekat = jarak(x, z, d.x, d.z)
            if lihat(d.u) and (d.u == utamakan or dekat <= range + 560) and range > d.range + 88 then
                local skor = dekat - math.min(240, d.nilai * .25) + (terpakai[d.u] or 0) * 55
                if d.u == utamakan then skor = skor - 1800 end
                if lama and d.u == lama.target then skor = skor - 115 end
                calon[#calon + 1] = {d = d, skor = skor}
            end
        end
        table.sort(calon, function(a, b) return a.skor < b.skor or (a.skor == b.skor and a.d.u < b.d.u) end)
        local function luang(px, pz)
            for _, s in ipairs(tempat) do
                if jarak(px, pz, s.x, s.z) < 80 then return false end
            end
            return true
        end
        for _, pilihan in ipairs(calon) do
            local d = pilihan.d
            if lama and lama.target == d.u and luang(lama.x, lama.z) and aman(lama.x, lama.z, kuat) then
                if jarak(x, z, lama.x, lama.z) <= 62 or frame < lama.ulang then return lama, d end
            end
            if jatah.artileri <= 0 then return end
            local jarakAman = math.max(minimum + 54, d.range + 84, range * .95)
            if jarakAman <= range - 24 then
                local a = math.atan2(z - d.z, x - d.x)
                for _, sudut in ipairs({0, -.22, .22, -.45, .45, -.75, .75}) do
                    local px, pz = d.x + math.cos(a + sudut) * jarakAman, d.z + math.sin(a + sudut) * jarakAman
                    if luang(px, pz) and aman(px, pz, kuat) then
                        local titik = jalur("artileri", def, x, z, px, pz, 48)
                        if titik and amanDicapai(titik, x, z) then
                            local slot = {x = px, z = pz, y = sp.GetGroundHeight(px, pz), target = d.u,
                                ulang = frame + 8 * Game.gameSpeed}
                            tembak[u] = slot
                            return slot, d
                        end
                    end
                end
            end
        end
        tembak[u] = nil
    end

    function o.hapus(u) tembak[u] = nil end
    return o
end

return M
