-- Garis depan AI (🟡 Claude 2026-11-25, disetujui user: "GASSSSSS"). Konsep dari C.R.A.I.G (AI Lua Spring:1944,
-- GPL v2, Tobi Vollebregt & Jose Luis Cercos-Pita) dibaca sebagai referensi lalu ditulis ulang untuk game ini:
-- - Grid sel 256 elmo di atas peta; sel dapat dilalui diuji dengan TestMoveOrder Medium Tank.
-- - Peta panas daya tembak: tiap unit tempur kita dan musuh yang diingat (LOS/radar) menyebar nilainya (biaya × sisa
--   HP) sejauh jangkauan senjatanya.
-- - Wilayah: pengaruh kita (unit, bangunan, titik milik) dikurangi pengaruh musuh. Garis depan = sel milik kita yang
--   bertetangga dengan sel bukan milik kita; arah normal menunjuk ke luar.
-- - Nilai strategis sel: 1 + jumlah bobot titik / jarak² (titik musuh dan netral lebih berbobot).
-- - Regu tempur menuju sel garis depan dengan nilai strategis / jarak² terbesar, maju satu sel searah normal, lalu
--   mundur sampai 3 sel kalau daya tembak musuh di sana melebihi ambang × kekuatan regu ("takut").
-- - Regu perebut (pengintai + sampai `perebut` unit tempur pertama) terpisah: masing-masing menuju titik bukan milik
--   kita yang terdekat dan belum dituju perebut lain; kalau semua titik milik kita, menjaga titik terdekat garis depan.
-- Perbandingan def lintas fraksi (bug 2026-11-28): AI F1 tidak mengenali HQ/pabrik F2 karena membandingkan dengan def
-- fraksinya sendiri. sama(a, b) benar kalau kedua def berpadanan (gamedata/fraksi.lua).
local dasarDef = VFS.Include("gamedata/fraksi.lua").dasar
local GerakBaru = VFS.Include("LuaRules/ai/gerak_regu.lua")
local BalaBot = VFS.Include("LuaRules/ai/bala_bot.lua")
local FormasiTembak = VFS.Include("LuaRules/ai/formasi_tembak.lua")
local Pengepungan = VFS.Include("LuaRules/ai/pengepungan.lua")
local function sama(a, b) return a ~= nil and b ~= nil and dasarDef[a] == dasarDef[b] end
local sp = Spring
local M = {}
local S = 256

function M.baru(c)
    -- c: {tim, tingkat, aturan, otak, pengintai, artileri, lontar, bx, bz (diisi Mulai), sekutu}
    local nx, nz = math.ceil(Game.mapSizeX / S), math.ceil(Game.mapSizeZ / S)
    local lewat
    local panasKita, panasMusuh, panasGerak, wilayah, relevan = {}, {}, {}, {}, {}
    local depan = {} -- daftar {k, i, j, ni, nj}
    local perebut, tujuanRebut = {}, {}
    local tujuanUnit = {}
    local sekutu, bx, bz
    local hancur = c.aturan.mode == "hancur"
    local tugasRegu = hancur and sp.GetModOptions().ai_regu ~= "0"
    local reguUnit, nomorRegu, sejakSiap, gabungTerakhir = {}, 0, nil, -999
    local susulRegu, lemahSejak = {}, {}
    local tambahRegu, kembaliRegu, gabungSelesai, ancamanDepan = 0, 0, 0, 0
    local siapX, siapZ, arahX, arahZ
    local unitIntai, mulaiIntai
    local markasMusuh = {} -- Deathmatch: posisi awal markas musuh {x, z, t, hilang}
    local o = {}
    local rencanaMarkas = {fase = "siap", anggota = {}}
    local posisiTembak, bidikUnit, bidikAktif = {}, {}, {}
    local jumlahFormasi, jumlahSlotTembak, mulaiSerbu, batalKumpul = 0, 0, 0, 0
    local serbuTerbesar = 0
    local jalurSerbu, cekJalur, sasaranArtileri = nil, 0, {}
    local bukaJalur, gantiJalur, gantiMarkas, tugasArtileri, gerakRaid = 0, 0, 0, 0, 0

    local function idx(i, j) return j * nx + i end
    local function pusat(i, j) return (i + .5) * S, (j + .5) * S end
    local function sel(x, z)
        return math.max(0, math.min(nx - 1, math.floor(x / S))), math.max(0, math.min(nz - 1, math.floor(z / S)))
    end
    local function panas(x, z) return panasMusuh[idx(sel(x, z))] or 0 end
    local function terlihat(u)
        local los = sp.GetUnitLosState(u, sekutu, false)
        return los and (los.los or los.radar)
    end
    local gerak = tugasRegu and GerakBaru(panas)
    local balaBot = tugasRegu and BalaBot(c.tim, reguUnit)
    local kepung = tugasRegu and Pengepungan.baru(panas,
        function(x, z) return panasGerak[idx(sel(x, z))] or 0 end, terlihat, c.lontar.jarakMin)

    local function nilaiUnit(u, def)
        local hp, maks = sp.GetUnitHealth(u)
        return UnitDefs[def].metalCost * ((hp and maks and maks > 0) and hp / maks or 1)
    end
    local function jangkau(def)
        return math.max(250, (UnitDefs[def].maxWeaponRange or 0)) + S * .5
    end
    local function sebar(t, x, z, n, r)
        local i0, j0 = sel(x - r, z - r)
        local i1, j1 = sel(x + r, z + r)
        for j = j0, j1 do
            for i = i0, i1 do
                local cx, cz = pusat(i, j)
                local d = math.sqrt((cx - x)^2 + (cz - z)^2)
                if d < r then
                    local k = idx(i, j)
                    t[k] = (t[k] or 0) + n * (1 - .5 * d / r)
                end
            end
        end
    end

    function o.Mulai(s, x, z)
        sekutu, bx, bz = s, x, z
        for _, t in ipairs(sp.GetTeamList()) do
            if t ~= sp.GetGaiaTeamID() and not sp.AreTeamsAllied(t, c.tim) then
                local ex, _, ez = sp.GetTeamStartPosition(t)
                if ex and ex >= 0 then markasMusuh[#markasMusuh + 1] = {x = ex, z = ez, t = t} end
            end
        end
    end

    local function siapkanGrid()
        lewat = {}
        local uji = UnitDefNames.medium_tank.id
        for j = 0, nz - 1 do
            for i = 0, nx - 1 do
                local x, z = pusat(i, j)
                lewat[idx(i, j)] = sp.TestMoveOrder(uji, x, sp.GetGroundHeight(x, z), z, 0, 0, 0, true, false) and true
            end
        end
    end

    local function pemilikTitik(t) return sp.GetGameRulesParam("titik_" .. t.nama .. "_pemilik") or -1 end

    -- Peta panas, wilayah, garis depan, nilai strategis. Dipanggil tiap 2 detik.
    function o.Amati(frame)
        if not lewat then siapkanGrid() end
        panasKita, panasMusuh, panasGerak = {}, {}, {}
        local pengaruhKita, pengaruhMusuh = {}, {}
        for _, t in ipairs(sp.GetTeamList()) do
            if sp.AreTeamsAllied(t, c.tim) then
                for _, u in ipairs(sp.GetTeamUnits(t)) do
                    local def = sp.GetUnitDefID(u)
                    local x, _, z = sp.GetUnitPosition(u)
                    if c.tempurSet[def] then
                        local n = nilaiUnit(u, def)
                        sebar(panasKita, x, z, n, jangkau(def))
                        sebar(pengaruhKita, x, z, n, jangkau(def))
                    elseif UnitDefs[def].speed == 0 then
                        sebar(pengaruhKita, x, z, 300, 520)
                    end
                end
            end
        end
        local ingat, bangunan = c.otak.Ingatan()
        for _, m in pairs(ingat) do
            if frame - m.f < 30 * Game.gameSpeed then
                local r = jangkau(m.def or UnitDefNames.medium_tank.id)
                sebar(panasGerak, m.x, m.z, m.n, r)
                sebar(pengaruhMusuh, m.x, m.z, m.n, r)
            end
        end
        for k, n in pairs(panasGerak) do panasMusuh[k] = n end
        for _, b in pairs(bangunan) do
            sebar(pengaruhMusuh, b.x, b.z, 300, 520)
            -- Bangunan bersenjata (menara pertahanan) ikut peta panas: regu kecil tidak bunuh diri ke pangkalan.
            local ud = UnitDefs[b.def]
            if not b.dibangun and ud.weapons and #ud.weapons > 0 then
                sebar(panasMusuh, b.x, b.z, ud.metalCost * 3, jangkau(b.def))
            end
        end
        -- Markas awal musuh dicoret kalau posisinya terlihat dan tidak ada markas di ingatan dekat situ.
        for _, m in ipairs(markasMusuh) do
            if not m.hilang and sp.IsPosInLos(m.x, sp.GetGroundHeight(m.x, m.z), m.z, sekutu) then
                local ada = false
                for _, b in pairs(bangunan) do
                    if sama(b.def, c.hq) and (b.x - m.x)^2 + (b.z - m.z)^2 < 400^2 then ada = true end
                end
                if not ada then m.hilang = true end
            end
        end
        for _, t in ipairs(c.aturan.titik) do
            local p = pemilikTitik(t)
            if p == sekutu then sebar(pengaruhKita, t.x, t.z, 600, 420)
            elseif p >= 0 then sebar(pengaruhMusuh, t.x, t.z, 600, 420) end
        end
        sebar(pengaruhKita, bx, bz, 2000, 700) -- markas selalu wilayah kita

        for j = 0, nz - 1 do
            for i = 0, nx - 1 do
                local k = idx(i, j)
                wilayah[k] = (pengaruhKita[k] or 0) - (pengaruhMusuh[k] or 0)
                local x, z = pusat(i, j)
                local r = 1
                for _, t in ipairs(c.aturan.titik) do
                    local p = pemilikTitik(t)
                    local w = p == sekutu and .8 or (p == -1 and 1.3 or 1.6)
                    r = r + 4 * w * 300^2 / math.max((t.x - x)^2 + (t.z - z)^2, 300^2)
                end
                relevan[k] = r
            end
        end
        depan = {}
        for j = 0, nz - 1 do
            for i = 0, nx - 1 do
                local k = idx(i, j)
                if lewat[k] and wilayah[k] > 0 then
                    local ni, nj, ada = 0, 0, false
                    for _, d in ipairs({{1, 0}, {-1, 0}, {0, 1}, {0, -1}}) do
                        local ii, jj = i + d[1], j + d[2]
                        if ii >= 0 and jj >= 0 and ii < nx and jj < nz then
                            local kk = idx(ii, jj)
                            if lewat[kk] and wilayah[kk] <= 0 then ni, nj, ada = ni + d[1], nj + d[2], true end
                        end
                    end
                    if ada then depan[#depan + 1] = {k = k, i = i, j = j, ni = ni, nj = nj} end
                end
            end
        end
    end

    local function langkah(i, j, di, dj)
        local ii, jj = i + (di > .35 and 1 or (di < -.35 and -1 or 0)), j + (dj > .35 and 1 or (dj < -.35 and -1 or 0))
        if ii >= 0 and jj >= 0 and ii < nx and jj < nz and lewat[idx(ii, jj)] then return ii, jj end
        return i, j
    end

    -- Sasaran regu dari pusat (x, z) berkekuatan `kuat`.
    local function sasaranRegu(x, z, kuat)
        local terbaik, skor
        for _, d in ipairs(depan) do
            local cx, cz = pusat(d.i, d.j)
            local s = relevan[d.k] / ((cx - x)^2 + (cz - z)^2 + 600^2)
            if not skor or s > skor then terbaik, skor = d, s end
        end
        if not terbaik then return nil end
        local p = math.max(.01, math.sqrt(terbaik.ni^2 + terbaik.nj^2))
        local ni, nj = terbaik.ni / p, terbaik.nj / p
        local i, j = langkah(terbaik.i, terbaik.j, ni, nj)
        local ambang = c.otak.Ambang()
        for _ = 1, 3 do
            local k = idx(i, j)
            if (panasMusuh[k] or 0) <= ambang * (kuat + .5 * (panasKita[k] or 0)) then break end
            i, j = langkah(i, j, -ni, -nj) -- takut: mundur ke arah wilayah sendiri
        end
        local cx, cz = pusat(i, j)
        -- Serbu titik: titik bukan milik kita dalam 2 sel dari sasaran, dan daya tembak musuh di titik itu jauh di bawah
        -- kekuatan regu. Tanpa ini regu berhenti di garis depan (titik musuh sendiri menahan garis depan).
        local ambangSerbu = ambang * 1.2
        for _, t in ipairs(c.aturan.titik) do
            if pemilikTitik(t) ~= sekutu and (t.x - cx)^2 + (t.z - cz)^2 < (2.2 * S)^2 then
                local ti, tj = sel(t.x, t.z)
                if (panasMusuh[idx(ti, tj)] or 0) * ambangSerbu <= kuat then return t.x, t.z, ni, nj end
            end
        end
        return cx, cz, ni, nj
    end

    -- Sasaran titik (dipakai lebih dulu; garis depan jadi cadangan). Garis depan murni terlalu lambat di peta besar
    -- (Verdant Ridge: titik 3.100 elmo dari markas, regu maju sel demi sel, kalah 0/6). Bobot: titik musuh 1,6,
    -- netral 1,3, milik sendiri yang ada musuh di sekitarnya 1,5; regu lain yang sudah menuju titik itu mengurangi
    -- nilainya supaya regu menyebar. Takut: titik terlalu panas -> berhenti 2–5 sel sebelum titik di jalurnya.
    local function sasaranTitik(x, z, kuat, dituju, lamaKunci)
        local ambang = c.otak.Ambang()
        local terbaik, skor
        for i, t in ipairs(c.aturan.titik) do
            local p = pemilikTitik(t)
            local ti, tj = sel(t.x, t.z)
            local panas = panasMusuh[idx(ti, tj)] or 0
            local w = p == sekutu and (panas > 0 and 1.5 or 0) or (p == -1 and 1.3 or 1.6)
            if w > 0 then
                local d = math.sqrt((t.x - x)^2 + (t.z - z)^2)
                -- Komitmen: sasaran yang sedang dituju +0,6 (dulu regu berbalik tiap titik berganti pemilik dan tidak
                -- pernah sampai: regu 29 unit menuju D lalu semenit kemudian ke B, 7 sel jauhnya).
                local kunciTitik = string.format("%d:%d", ti, tj)
                local s = w * 1500 / (d + 1500) - (dituju[i] or 0) * .1 + (kunciTitik == lamaKunci and .6 or 0)
                if not skor or s > skor then terbaik, skor = i, s end
            end
        end
        if not terbaik then return nil end
        dituju[terbaik] = (dituju[terbaik] or 0) + 1
        local t = c.aturan.titik[terbaik]
        local kunciPilih = string.format("%d:%d", sel(t.x, t.z))
        local dx, dz = t.x - x, t.z - z
        local p = math.max(1, math.sqrt(dx * dx + dz * dz))
        local ni, nj = dx / p, dz / p
        -- Aman: daya tembak musuh di sel itu <= ambang x (regu + unit sekutu di sel itu). Satu sel saja: panas tiap unit
        -- tersebar ke banyak sel, jadi menjumlah area 3x3 menghitung satu unit musuh sampai 9 kali (regu menunggu di
        -- luar titik walau unggul, terlihat di screenshot Verdant Ridge menit 10). Mode tekan: tidak takut.
        local function aman(px, pz)
            if c.otak.Mode() == "tekan" then return true end
            local k = idx(sel(px, pz))
            -- ×2: hadir di titik saja sudah membuatnya sengketa (skor musuh berhenti), jadi hanya mundur kalau jauh kalah.
            return (panasMusuh[k] or 0) <= 2 * ambang * (kuat + (panasKita[k] or 0))
        end
        -- Takut di titik dimatikan kecuali profil `takutTitik`: di 4v4 empat tim Brutal menunggu di titik tunggu yang
        -- berbeda-beda sehingga kekuatannya tidak pernah terjumlah, sementara Normal (tanpa takut) menang.
        if c.tingkat.takutTitik and not aman(t.x, t.z) then
            for _, n in ipairs({2, 3, 4}) do
                local sx, sz = t.x - ni * n * S, t.z - nj * n * S
                if lewat[idx(sel(sx, sz))] and aman(sx, sz) then return sx, sz, ni, nj, kunciPilih end
            end
            for n = 5, 9 do
                local sx, sz = t.x - ni * n * S, t.z - nj * n * S
                if lewat[idx(sel(sx, sz))] then return sx, sz, ni, nj, kunciPilih end
            end
            return t.x, t.z, ni, nj, kunciPilih
        end
        return t.x, t.z, ni, nj, kunciPilih
    end

    -- Perebut: titik bukan milik kita terdekat yang belum dituju perebut lain (netral lebih dekat dihitung).
    -- Deathmatch: sasaran regu dari bangunan musuh yang diingat dan posisi awal markas musuh. Bobot markas 1,4
    -- (2,2 saat mode tekan; markas habis = menang), pabrik 1,2, ekstraktor/pompa 1,0, lainnya 0,7, dikali dendam ke
    -- pemiliknya. Komitmen +0,6. Takut aktif: sasaran terlalu panas -> tunggu 2–4 sel sebelum sasaran.
    -- Lebih dekat ke markas sendiri daripada ke markas musuh mana pun.
    local function dekatRumah(x, z)
        local d = (x - bx)^2 + (z - bz)^2
        for _, m in ipairs(markasMusuh) do
            if (x - m.x)^2 + (z - m.z)^2 < d then return false end
        end
        return true
    end

    local function titikSiap()
        if siapX then return siapX, siapZ end
        local arah, dekat
        for _, m in ipairs(markasMusuh) do
            local d = (m.x - bx)^2 + (m.z - bz)^2
            if not dekat or d < dekat then arah, dekat = m, d end
        end
        local panjang = math.max(1, math.sqrt(dekat or 1))
        arahX, arahZ = arah and (arah.x - bx) / panjang or 1, arah and (arah.z - bz) / panjang or 0
        for _, d in ipairs({400, 260, 540, -260}) do
            local x, z = bx + arahX * d, bz + arahZ * d
            if x > 80 and z > 80 and x < Game.mapSizeX - 80 and z < Game.mapSizeZ - 80 and lewat[idx(sel(x, z))] then
                siapX, siapZ = x, z
                return x, z
            end
        end
        siapX, siapZ = pusat(sel(bx, bz))
        return siapX, siapZ
    end

    local function perintahPosisi(u, cmd, x, z, kunci)
        local lama = tujuanUnit[u]
        if lama and lama.k == kunci then
            if sp.GetUnitCommandCount(u) > 0 then return end
            local ux, _, uz = sp.GetUnitPosition(u)
            if (ux - x)^2 + (uz - z)^2 < 48^2 then return end
        end
        sp.GiveOrderToUnit(u, cmd, {x, sp.GetGroundHeight(x, z), z}, 0)
        tujuanUnit[u] = {k = kunci, cmd = cmd}
    end

    local sudahDiintai = {}
    local function urusPengintai(u, frame)
        local x, _, z = sp.GetUnitPosition(u)
        local kuat = nilaiUnit(u, sp.GetUnitDefID(u))
        local sasaran, skor
        for i, l in ipairs(c.aturan.ladang or {}) do
            local lx, lz = l[1], l[2]
            local d = (x - lx)^2 + (z - lz)^2
            if d < 225^2 then sudahDiintai[i] = frame end
            local panas = panasMusuh[idx(sel(lx, lz))] or 0
            if (not sudahDiintai[i] or frame - sudahDiintai[i] >= 75 * Game.gameSpeed)
                and panas < kuat and lewat[idx(sel(lx, lz))]
                and not sp.IsPosInLos(lx, sp.GetGroundHeight(lx, lz), lz, sekutu) then
                local nilai = d + panas * 20000
                if not skor or nilai < skor then sasaran, skor = i, nilai end
            end
        end
        if sasaran then
            local l = c.aturan.ladang[sasaran]
            perintahPosisi(u, CMD.MOVE, l[1], l[2], "intai" .. sasaran)
        else
            local rx, rz = titikSiap()
            perintahPosisi(u, CMD.MOVE, rx, rz, "intaiSiap")
        end
    end

    -- Ladang besi di luar separuh sendiri tanpa ekstraktor sendiri/sekutu dan tanpa bangunan musuh yang diingat.
    local ladangCache, ladangFrame = {}, -999
    local function ladangKosong()
        local f = sp.GetGameFrame()
        if f - ladangFrame < 90 then return ladangCache end
        ladangFrame, ladangCache = f, {}
        local _, bangunan = c.otak.Ingatan()
        for _, l in ipairs(c.aturan.ladang or {}) do
            if not dekatRumah(l[1], l[2]) then
                local isi = false
                for _, u in ipairs(sp.GetUnitsInCylinder(l[1], l[2], 60)) do
                    if sp.GetUnitDefID(u) == c.ekstraktor and sp.AreTeamsAllied(sp.GetUnitTeam(u), c.tim) then isi = true end
                end
                for _, b in pairs(bangunan) do
                    if (b.x - l[1])^2 + (b.z - l[2])^2 < 80^2 then isi = true end
                end
                if not isi then ladangCache[#ladangCache + 1] = l end
            end
        end
        return ladangCache
    end

    -- Batas tunggu (bug user 2026-11-28, Limestone Valley Deathmatch: "mereka berkumpul tanpa tujuan jelas"). Regu yang
    -- takut (menunggu di depan sasaran panas) atau menahan garis di depan musuh tidak punya batas waktu, jadi dua pihak
    -- bisa saling menunggu selamanya (uji 2026-11-28: satu laga buntu 30 menit). 🟡 Kalau sasaran yang sama ditunggu
    -- lebih dari 45 detik, regu menuju sasaran itu nekat menyerang selama 30 detik tanpa takut dan tanpa menahan garis.
    local TUNGGU_MAKS, NEKAT_LAMA = 45 * Game.gameSpeed, 30 * Game.gameSpeed
    local tungguSejak, nekatSampai = {}, {}
    local function nekat(kunci)
        return kunci ~= nil and (nekatSampai[kunci] or -1) > sp.GetGameFrame()
    end
    local function catatTunggu(kunci, menunggu)
        local f = sp.GetGameFrame()
        if not menunggu then
            tungguSejak[kunci] = nil
            return
        end
        tungguSejak[kunci] = tungguSejak[kunci] or f
        if f - tungguSejak[kunci] > TUNGGU_MAKS then
            nekatSampai[kunci], tungguSejak[kunci] = f + NEKAT_LAMA, nil
        end
    end

    local ladangSejak, ladangLarang = {}, {}
    local function sasaranTempur(x, z, kuat, frame)
        local ingat = c.otak.Ingatan()
        local sasaran, id, skor
        for u, m in pairs(ingat) do
            local d = (m.x - x)^2 + (m.z - z)^2
            local k = idx(sel(m.x, m.z))
            if frame - m.f < 5 * Game.gameSpeed and not m.radar and d < 850^2 and lewat[k] then
                local panas = panasMusuh[k] or 0
                local biaya = d + panas * 300
                if panas <= kuat * 1.2 and (not skor or biaya < skor or (biaya == skor and u < id)) then
                    sasaran, id, skor = m, u, biaya
                end
            end
        end
        if not sasaran then return end
        local dx, dz = sasaran.x - x, sasaran.z - z
        local p = math.max(1, math.sqrt(dx * dx + dz * dz))
        local ni, nj = dx / p, dz / p
        local depan = math.min(p, 160)
        local i, j = sel(sasaran.x, sasaran.z)
        return sasaran.x - ni * depan, sasaran.z - nj * depan, ni, nj, string.format("musuh%d:%d:%d", id, i, j), id
    end

    local function sasaranBangunan(x, z, kuat, dituju, lamaKunci)
        local _, bangunan = c.otak.Ingatan()
        local tekan = c.otak.Mode() == "tekan"
        local calon = {}
        for u, b in pairs(bangunan) do
            local w = sama(b.def, c.hq) and (tekan and 2.2 or 1.4)
                or ((sama(b.def, c.pabrik) or sama(b.def, c.pabrikRobot)) and 1.2)
                or (sama(b.def, c.ekstraktor) and 1.6) or (sama(b.def, c.pompa) and 1.0) or .7
            calon[#calon + 1] = {x = b.x, z = b.z, w = w * c.otak.BobotDendam(b.t), unit = u}
        end
        -- Incar sumber mineral (keputusan user 2026-11-26: "buat ai itu mengincar sumber mineral"): ekstraktor musuh
        -- 1,6 (di atas pabrik dan markas kecuali mode tekan), ladang besi kosong 0,9 supaya regu mengamankannya untuk
        -- insinyur (ekspansi Deathmatch di lawan_skenario boleh melewati separuh peta sendiri).
        local f = sp.GetGameFrame()
        for _, l in ipairs(ladangKosong()) do
            local kk = string.format("%d:%d", sel(l[1], l[2]))
            if (ladangLarang[kk] or -1) < f then calon[#calon + 1] = {x = l[1], z = l[2], w = .9, ladang = kk} end
        end
        for _, m in ipairs(markasMusuh) do
            if not m.hilang then
                local sudah = false
                for _, k in ipairs(calon) do if (k.x - m.x)^2 + (k.z - m.z)^2 < 400^2 then sudah = true end end
                if not sudah then
                    calon[#calon + 1] = {x = m.x, z = m.z, w = (tekan and 2.2 or 1.4) * c.otak.BobotDendam(m.t)}
                end
            end
        end
        local terbaik, skor
        for _, k in ipairs(calon) do
            k.kunci = string.format("%d:%d", sel(k.x, k.z))
            local d = math.sqrt((k.x - x)^2 + (k.z - z)^2)
            local ancaman = math.min(2, panas(k.x, k.z) / math.max(180, kuat))
            local s = k.w * 1500 / (d + 1500) - (dituju[k.kunci] or 0) * .1
                - ancaman * .65 + (k.kunci == lamaKunci and .25 or 0)
            if not skor or s > skor then terbaik, skor = k, s end
        end
        if not terbaik then return nil end
        -- Ladang kosong yang sudah dijaga regu > 40 detik (insinyur tidak datang) dicoret 2 menit, supaya regu tidak
        -- parkir di ladang selamanya (uji Limestone 2026-11-28: 29 unit diam di satu ladang dari menit 27 sampai 35).
        if terbaik.ladang then
            local kk = terbaik.ladang
            if (terbaik.x - x)^2 + (terbaik.z - z)^2 < 300^2 then
                ladangSejak[kk] = ladangSejak[kk] or f
                if f - ladangSejak[kk] > 40 * Game.gameSpeed then
                    ladangLarang[kk], ladangSejak[kk] = f + 120 * Game.gameSpeed, nil
                end
            else
                ladangSejak[kk] = nil
            end
        end
        dituju[terbaik.kunci] = (dituju[terbaik.kunci] or 0) + 1
        local dx, dz = terbaik.x - x, terbaik.z - z
        local p = math.max(1, math.sqrt(dx * dx + dz * dz))
        local ni, nj = dx / p, dz / p
        local ambang = c.otak.Ambang()
        local function aman(px, pz)
            if tekan then return true end
            local k = idx(sel(px, pz))
            return (panasMusuh[k] or 0) <= ambang * (kuat + (panasKita[k] or 0))
        end
        if not nekat(terbaik.kunci) and not aman(terbaik.x, terbaik.z) then
            for _, n in ipairs({2, 3, 4}) do
                local sx, sz = terbaik.x - ni * n * S, terbaik.z - nj * n * S
                if lewat[idx(sel(sx, sz))] and aman(sx, sz) then return sx, sz, ni, nj, terbaik.kunci, nil, true end
            end
            for n = 5, 9 do
                local sx, sz = terbaik.x - ni * n * S, terbaik.z - nj * n * S
                if lewat[idx(sel(sx, sz))] then return sx, sz, ni, nj, terbaik.kunci, nil, true end
            end
            -- Tidak ada sel tunggu yang bisa dilalui: maju ke sasaran (diam di tempat dulu membuat 4v4 berakhir seri).
            local depan = math.min(p, 160)
            return terbaik.x - ni * depan, terbaik.z - nj * depan, ni, nj, terbaik.kunci, terbaik.unit
        end
        -- Bangunan yang diketahui ID-nya diserang langsung (CMD.ATTACK) saat regu dekat; titik tujuan di depan bangunan
        -- (bukan di tengah tapaknya yang tidak bisa dicapai: dulu 50 unit nyangkut 500 elmo dari markas musuh).
        local depan = math.min(p, 160)
        return terbaik.x - ni * depan, terbaik.z - nj * depan, ni, nj, terbaik.kunci, terbaik.unit
    end

    local spesialisRaid = {}
    for id, def in pairs(UnitDefs) do
        if def.customParams.peran_tempur == "raider" then spesialisRaid[id] = true end
    end

    -- Deathmatch: perebut menjadi perampok. Sasaran: ekonomi musuh yang diingat dengan panas musuh rendah
    -- Satu regu per sasaran. Jika tidak ada, intai ladang atau markas yang belum terlihat.
    local function urusPerampok(anggota, kunciRegu)
        local x, z, kuat = 0, 0, 0
        for _, u in ipairs(anggota) do
            local ux, _, uz = sp.GetUnitPosition(u)
            x, z = x + ux, z + uz
            kuat = kuat + nilaiUnit(u, sp.GetUnitDefID(u))
        end
        x, z = x / #anggota, z / #anggota
        if tugasRegu and panas(x, z) > kuat * 1.3 then
            local rx, rz = titikSiap()
            for _, u in ipairs(anggota) do perintahPosisi(u, CMD.MOVE, rx, rz, "raidMundur") end
            return
        end
        local _, bangunan, pekerja = c.otak.Ingatan()
        -- Serangan ganggu (keputusan user 2026-11-26: "menghancurkan mineral musuh atau menghambat pembangunan musuh").
        -- Faktor jarak (kecil = didahulukan): bangunan musuh yang masih dibangun .15, insinyur musuh .2, ekstraktor .25,
        -- pompa 1, lainnya tidak. Satu regu per sasaran dengan ancaman di bawah kekuatan regu.
        local terbaik, d0, tb
        local function nilai(u, b, faktor)
            local ancaman = panas(b.x, b.z)
            if tujuanRebut[u] or ancaman >= kuat * .85 then return end
            local d = ((b.x - x)^2 + (b.z - z)^2) * faktor * (1 + ancaman / math.max(kuat, 1))
            if not d0 or d < d0 or (d == d0 and u < terbaik) then terbaik, d0, tb = u, d, b end
        end
        for u, b in pairs(bangunan) do
            if b.dibangun then nilai(u, b, .15)
            elseif sama(b.def, c.ekstraktor) then nilai(u, b, .25)
            elseif sama(b.def, c.pompa) or sama(b.def, c.konverter) then nilai(u, b, 1) end
        end
        for u, b in pairs(pekerja or {}) do nilai(u, b, .2) end
        local tx, tz, kunci
        if terbaik then
            tujuanRebut[terbaik] = (tujuanRebut[terbaik] or 0) + 1
            tx, tz, kunci = tb.x, tb.z, "p" .. terbaik
        end
        if not tx then
            -- Tidak ada tambang musuh yang diketahui: intai ladang besi di luar separuh sendiri yang tidak terlihat.
            for i, l in ipairs(c.aturan.ladang or {}) do
                if not tx and (tujuanRebut["l" .. i] or 0) < 1 and not dekatRumah(l[1], l[2])
                    and not sp.IsPosInLos(l[1], sp.GetGroundHeight(l[1], l[2]), l[2], sekutu) then
                    tujuanRebut["l" .. i] = 1
                    tx, tz, kunci = l[1], l[2], "l" .. i
                end
            end
        end
        if not tx then
            for i, m in ipairs(markasMusuh) do
                if not m.hilang and not tx and panas(m.x, m.z) < kuat * .7 then
                    tx, tz, kunci = m.x, m.z, "i" .. i
                end
            end
        end
        if not tx then
            tx, tz = titikSiap()
            kunci = "raidSiap"
        end
        local gerakAntara
        if gerak then
            local ketua, ax, az = gerak.kompak(kunciRegu, anggota, tx, tz, kuat, true)
            if not ax then ax, az = gerak.belokan(kunciRegu, ketua, x, z, tx, tz, kuat) end
            if ax then
                gerakAntara = true
                tx, tz, kunci = ax, az, kunci .. ":" .. math.floor(ax / 96) .. ":" .. math.floor(az / 96)
            end
        end
        local los = terbaik and sp.GetUnitLosState(terbaik, sekutu, false)
        local dx, dz = tx - x, tz - z
        local p = math.max(1, math.sqrt(dx * dx + dz * dz))
        local kunciSerang = kunci .. ":bidik"
        for i, u in ipairs(anggota) do
            local sisi = (i - (#anggota + 1) * .5) * 48
            local px, pz = tx - dz / p * sisi, tz + dx / p * sisi
            if not lewat[idx(sel(px, pz))] then px, pz = tx, tz end
            local lama = tujuanUnit[u]
            if i == 1 and #anggota > 1 and (not lama or (lama.k ~= kunci and lama.k ~= kunciSerang)) then
                gerakRaid = gerakRaid + 1
            end
            local def = sp.GetUnitDefID(u)
            local tembak = not gerakAntara and los and los.los and spesialisRaid[def]
            if tembak then
                local ux, _, uz = sp.GetUnitPosition(u)
                tembak = (ux - tx)^2 + (uz - tz)^2 <= UnitDefs[def].maxWeaponRange^2
            end
            if tembak then
                if not lama or lama.k ~= kunciSerang or sp.GetUnitCommandCount(u) == 0 then
                    sp.GiveOrderToUnit(u, CMD.ATTACK, {terbaik}, 0)
                    tujuanUnit[u] = {k = kunciSerang, cmd = CMD.ATTACK}
                end
            else
                perintahPosisi(u, CMD.FIGHT, px, pz, kunci)
            end
        end
    end

    local function kirimPerampok(perampok)
        table.sort(perampok)
        local i = 1
        while i <= #perampok do
            local sisa = #perampok - i + 1
            local n = tugasRegu and math.min(sisa, sisa == 4 and 2 or 3) or 1
            local anggota = {}
            for j = i, i + n - 1 do anggota[#anggota + 1] = perampok[j] end
            urusPerampok(anggota, "raid" .. anggota[1])
            i = i + n
        end
    end

    local function urusPerebut(unit)
        local x, _, z = sp.GetUnitPosition(unit)
        local terbaik, jarak0
        for i, t in ipairs(c.aturan.titik) do
            local p = pemilikTitik(t)
            -- Berpasangan: paling banyak 2 perebut per titik (perebut tunggal kalah duel dengan pasangan Normal).
            if p ~= sekutu and (tujuanRebut[i] or 0) < 2 then
                local d = math.sqrt((t.x - x)^2 + (t.z - z)^2) * (p == -1 and 1 or 1.4)
                if not jarak0 or d < jarak0 then terbaik, jarak0 = i, d end
            end
        end
        if not terbaik then
            -- Semua titik milik kita / sudah dituju: jaga titik milik kita yang paling dekat musuh (wilayah terkecil).
            local w0
            for i, t in ipairs(c.aturan.titik) do
                local ii, jj = sel(t.x, t.z)
                local w = wilayah[idx(ii, jj)] or 0
                if pemilikTitik(t) == sekutu and (not w0 or w < w0) then terbaik, w0 = i, w end
            end
        end
        if not terbaik then return end
        tujuanRebut[terbaik] = (tujuanRebut[terbaik] or 0) + 1
        local t = c.aturan.titik[terbaik]
        local lama = tujuanUnit[unit]
        if not lama or lama.k ~= "r" .. terbaik or sp.GetUnitCommandCount(unit) == 0 then
            sp.GiveOrderToUnit(unit, CMD.FIGHT, {t.x, sp.GetGroundHeight(t.x, t.z), t.z}, 0)
            tujuanUnit[unit] = {k = "r" .. terbaik}
        end
    end

    -- Mode serang Deathmatch (keputusan user 2026-11-26: AI memutuskan kapan menyerang dalam grup atau acak/ganggu).
    -- - grup: kekuatan kita >= 1,15x musuh yang diingat, atau mode tekan. Raid kecil sesuai profil.
    -- - ganggu: kita < 0,85x musuh, atau tentara utama musuh (gugus terbesar, terlihat/radar) sedang di separuh peta
    --   kita sehingga ekonominya terbuka. Unit cepat menyerang tambang, insinyur, dan bangunan yang sedang dibangun.
    --   Profil membatasi waktu dan ukuran raid agar regu utama tetap punya cukup pasukan.
    -- Rencana dari radar: gugus musuh (kontak radar maupun terlihat) bernilai >= 250 di separuh kita = peringatan dini,
    -- regu dalam 1500 elmo bergerak mencegat sebelum bangunan diserang.
    local cepat = {}
    for id, def in pairs(UnitDefs) do
        local dasar = def.customParams.dasar or def.name
        cepat[id] = spesialisRaid[id] or dasar == "pengintai" or dasar == "robot_infanteri"
    end
    local modeSerang = "grup"
    local gantiMode = -99999
    local function rencanaSerang(pasukan, frame)
        local ingat = c.otak.Ingatan()
        local gugus = {}
        for _, m in pairs(ingat) do
            if frame - m.f < 6 * Game.gameSpeed then
                local k = string.format("%d:%d", math.floor(m.x / (2 * S)), math.floor(m.z / (2 * S)))
                local g = gugus[k] or {x = 0, z = 0, n = 0, radar = 0}
                g.x, g.z, g.n = g.x + m.x * m.n, g.z + m.z * m.n, g.n + m.n
                if m.radar then g.radar = g.radar + 1 end
                gugus[k] = g
            end
        end
        local besar, peringatan
        local rx, rz = titikSiap()
        ancamanDepan = 0
        for _, g in pairs(gugus) do
            g.x, g.z = g.x / math.max(1, g.n), g.z / math.max(1, g.n)
            if not besar or g.n > besar.n then besar = g end
            local d = math.sqrt((g.x - rx)^2 + (g.z - rz)^2)
            if d < 3200 then
                ancamanDepan = math.max(ancamanDepan, g.n * math.min(1, 1600 / math.max(1, d)))
            end
            if g.n >= 250 and dekatRumah(g.x, g.z) and (not peringatan or g.n > peringatan.n) then peringatan = g end
        end
        local kita, musuh = c.otak.Kekuatan()
        -- Belum ada musuh terlihat (awal ronde): anggap unggul, jangan langsung ganggu.
        local rasio = musuh < 50 and 2 or kita / musuh
        local musuhKeluar = besar and besar.n >= 400 and dekatRumah(besar.x, besar.z)
        local baru = modeSerang
        if c.otak.Mode() == "tekan" then baru = "grup"
        elseif rasio < .85 or musuhKeluar then baru = "ganggu"
        elseif rasio > 1.15 then baru = "grup" end
        -- Jeda 30 detik antar-ganti supaya perampok tidak bolak-balik.
        if baru ~= modeSerang and frame - gantiMode > 30 * Game.gameSpeed then
            modeSerang, gantiMode = baru, frame
            sp.Echo(string.format("AI tim %d: mode serang %s (kita %.0f, musuh %.0f%s)", c.tim, baru, kita, musuh,
                musuhKeluar and ", tentara musuh di wilayah kita" or ""))
        end
        local kuota = 0
        if frame >= c.tingkat.raidMulai * Game.gameSpeed and #pasukan >= c.tingkat.raidMinPasukan then
            local batas = modeSerang == "ganggu" and c.tingkat.raidMaks or c.tingkat.raidRegu
            local porsi = modeSerang == "ganggu" and .5 or .3
            kuota = math.min(batas, math.max(1, math.floor(#pasukan * porsi)))
        end
        return kuota, peringatan and {x = peringatan.x, z = peringatan.z}
    end

    function o.Panas(x, z) return panasMusuh[idx(sel(x, z))] or 0 end

    function o.Hancur(unit)
        if gerak then gerak.lepas(unit) end
        if balaBot then balaBot.lepas(unit) end
        bidikUnit[unit] = nil
        perebut[unit], tujuanUnit[unit] = nil, nil
        reguUnit[unit] = nil
        if kepung then kepung.hapus(unit) end
        sasaranArtileri[unit] = nil
        if jalurSerbu and jalurSerbu.blok == unit then cekJalur = 0 end
    end

    function o.KebutuhanBot() return balaBot and balaBot.kebutuhan() end

    function o.Kontak(unit, frame)
        if balaBot then balaBot.kontak(unit, frame) end
    end

    -- Intel memakai LOS dan radar sekutu. Regu serta kesiapan serbu dihitung per tim.
    local MENIT = 60 * Game.gameSpeed
    local function panasDi(x, z, r)
        local n = 0
        local i0, j0 = sel(x - r, z - r)
        local i1, j1 = sel(x + r, z + r)
        for j = j0, j1 do for i = i0, i1 do n = n + (panasMusuh[idx(i, j)] or 0) end end
        return n
    end
    local function markasHidup(r)
        if r.unit then return sp.ValidUnitID(r.unit) and not sp.GetUnitIsDead(r.unit) end
        for _, m in ipairs(markasMusuh) do
            if m.x == r.x and m.z == r.z then return not m.hilang end
        end
        return false
    end
    -- Markas musuh paling lemah dan dekat: HQ yang diingat, atau posisi awal markas yang belum dicoret.
    local function pilihMarkas(px, pz, lama)
        local _, bangunan = c.otak.Ingatan()
        local calon = {}
        for u, b in pairs(bangunan) do
            if sama(b.def, c.hq) then calon[#calon + 1] = {x = b.x, z = b.z, unit = u} end
        end
        for _, m in ipairs(markasMusuh) do
            if not m.hilang then
                local ada = false
                for _, k in ipairs(calon) do if (k.x - m.x)^2 + (k.z - m.z)^2 < 600^2 then ada = true end end
                if not ada then calon[#calon + 1] = {x = m.x, z = m.z} end
            end
        end
        local terbaik, skor
        for _, k in ipairs(calon) do
            local d = math.sqrt((k.x - px)^2 + (k.z - pz)^2)
            local s = d + .45 * panasDi(k.x, k.z, 2 * S)
            if lama and lama.x and (k.x - lama.x)^2 + (k.z - lama.z)^2 < 180^2 then
                s = s + (lama.fase == "siap" and lama.gagal and 700 or -360)
            end
            if not skor or s < skor or (s == skor and (k.x < terbaik.x or (k.x == terbaik.x and k.z < terbaik.z))) then
                terbaik, skor = k, s
            end
        end
        return terbaik
    end
    local function titikKumpul(anggota)
        local x, z = 0, 0
        for _, u in ipairs(anggota) do
            local ux, _, uz = sp.GetUnitPosition(u)
            x, z = x + ux, z + uz
        end
        x, z = x / #anggota, z / #anggota
        local ax, az, terbaik
        for _, u in ipairs(anggota) do
            local ux, _, uz = sp.GetUnitPosition(u)
            local d = (x - ux)^2 + (z - uz)^2 + 800 * (panasMusuh[idx(sel(ux, uz))] or 0)
            if not terbaik or d < terbaik then ax, az, terbaik = ux, uz, d end
        end
        return ax, az
    end

    local function calonSerbu(tempur, lama, menit)
        local kelompok, urut = {}, {}
        if tugasRegu and c.tingkat.serbuSemua then
            -- Semua regu dinilai sebagai satu pasukan. Titik kumpul tetap di regu terkuat agar regu lain yang menyusul.
            local semua, kuatRegu, terkuat = {}, {}, nil
            for _, u in ipairs(tempur) do
                local id = reguUnit[u]
                if id then
                    semua[#semua + 1] = u
                    kuatRegu[id] = (kuatRegu[id] or 0) + nilaiUnit(u, sp.GetUnitDefID(u))
                    if not terkuat or kuatRegu[id] > kuatRegu[terkuat] or (kuatRegu[id] == kuatRegu[terkuat] and id < terkuat) then
                        terkuat = id
                    end
                end
            end
            if #semua < 8 then return end
            local inti = {}
            for _, u in ipairs(semua) do if reguUnit[u] == terkuat then inti[#inti + 1] = u end end
            local x, z = titikKumpul(inti)
            local t = pilihMarkas(x, z, lama)
            if not t then return end
            local kuat = 0
            for _, u in ipairs(semua) do kuat = kuat + nilaiUnit(u, sp.GetUnitDefID(u)) end
            local ancaman = math.max(300, panas(t.x, t.z), panasDi(t.x, t.z, 2 * S) * .3)
            if kuat >= (c.tingkat.serbuMin or 0) and kuat >= (c.tingkat.serbuRasio or 1.5) * ancaman then
                -- Regu terkuat sering sedang bertempur di garis depan. Unit FIGHT yang menuju ke sana ikut terseret
                -- bentrokan dan tidak pernah tiba, jadi gelombang berkumpul di titik siap jika lokasi itu panas.
                if panasDi(x, z, S) > .25 * kuat then x, z = titikSiap() end
                return {id = terkuat, x = x, z = z, t = t, semua = true}
            end
            return
        elseif tugasRegu then
            for _, u in ipairs(tempur) do
                local id = reguUnit[u]
                if id and not kelompok[id] then
                    kelompok[id] = {}
                    urut[#urut + 1] = id
                end
                if id then kelompok[id][#kelompok[id] + 1] = u end
            end
            table.sort(urut)
        else
            kelompok[0], urut[1] = tempur, 0
        end
        local terbaik, skor
        for _, id in ipairs(urut) do
            local anggota = kelompok[id]
            if #anggota >= (tugasRegu and 4 or 6) then
                local x, z = titikKumpul(anggota)
                local t = pilihMarkas(x, z, lama)
                local kuat = 0
                for _, u in ipairs(anggota) do kuat = kuat + nilaiUnit(u, sp.GetUnitDefID(u)) end
                local syarat = math.max(.7, 1.6 - math.max(0, menit - 8) * .05)
                local ancaman = t and math.max(300, panas(t.x, t.z), panasDi(t.x, t.z, 2 * S) * .3)
                if t and kuat >= syarat * ancaman then
                    local nilai = kuat / ancaman / (1 + math.sqrt((x - t.x)^2 + (z - t.z)^2) / 3200)
                    if not skor or nilai > skor then terbaik, skor = {id = id, x = x, z = z, t = t}, nilai end
                end
            end
        end
        return terbaik
    end

    local function urusRencana(tempur, frame)
        local r = rencanaMarkas
        if r.fase == "siap" then
            local menit = frame / MENIT
            if menit >= 6 and #tempur >= 4 then
                local calon = calonSerbu(tempur, r, menit)
                if calon then
                    local t = calon.t
                    r.x, r.z, r.unit = t.x, t.z, t.unit
                    r.kx, r.kz, r.regu = calon.x, calon.z, tugasRegu and calon.id or nil
                    r.semua = calon.semua
                    r.fase, r.mulai, r.anggota = "kumpul", frame, {}
                    r.ceksasaran, r.blokSejak, r.menungguSejak, r.gagal = frame, nil, nil, nil
                    jalurSerbu, cekJalur = nil, 0
                    sp.Echo(string.format("AI tim %d: rencana serbu markas (%d, %d)", c.tim, r.x, r.z))
                end
            end
        elseif r.fase == "kumpul" or r.fase == "serbu" then
            local hidup = markasHidup(r)
            if not hidup or (tugasRegu and frame >= r.ceksasaran) then
                local anggota = {}
                for _, u in ipairs(tempur) do if r.anggota[u] then anggota[#anggota + 1] = u end end
                local px, pz = titikKumpul(anggota)
                local t = pilihMarkas(px or bx, pz or bz, hidup and r)
                if not t then r.fase = "siap"; return r end
                if (r.x - t.x)^2 + (r.z - t.z)^2 >= 180^2 then
                    gantiMarkas = gantiMarkas + 1
                    jalurSerbu, cekJalur, r.blokSejak, r.menungguSejak = nil, 0, nil, nil
                end
                r.x, r.z, r.unit = t.x, t.z, t.unit
                r.ceksasaran = frame + 8 * Game.gameSpeed
            end
            local n, dekat, kuat = 0, 0, 0
            local sedang = {}
            for _, u in ipairs(tempur) do
                if r.anggota[u] or (r.regu and reguUnit[u] == r.regu) then
                    sedang[u] = true
                    local x, _, z = sp.GetUnitPosition(u)
                    n, kuat = n + 1, kuat + nilaiUnit(u, sp.GetUnitDefID(u))
                    if (x - r.kx)^2 + (z - r.kz)^2 <= 480^2 then dekat = dekat + 1 end
                end
            end
            r.anggota = sedang
            if r.fase == "kumpul" then
                if r.semua then
                    -- Pasukan besar butuh radius kumpul lebih lebar. Hitung ulang yang dekat dengan radius ini.
                    local radius = math.max(480, 110 * math.sqrt(n))
                    dekat = 0
                    for u in pairs(sedang) do
                        local x, _, z = sp.GetUnitPosition(u)
                        if (x - r.kx)^2 + (z - r.kz)^2 <= radius^2 then dekat = dekat + 1 end
                    end
                end
                -- Gelombang yang hampir habis waktu tetap berangkat bila separuh pasukan sudah berkumpul.
                local telat = r.semua and frame - r.mulai > 1.5 * MENIT
                if dekat >= 4 and dekat >= (telat and .5 or .7) * n then
                    r.fase, r.kuatAwal = "serbu", kuat
                    mulaiSerbu = mulaiSerbu + 1
                    serbuTerbesar = math.max(serbuTerbesar, n)
                    sp.Echo(string.format("AI tim %d: serbu markas, %d unit (%d di titik kumpul)%s", c.tim, n, dekat,
                        r.semua and " gelombang" or ""))
                elseif frame - r.mulai > (r.semua and 2 or 1) * MENIT then
                    r.fase, r.sampai, r.anggota = "pulih", frame + MENIT, {}
                    batalKumpul = batalKumpul + 1
                    sp.Echo(string.format("AI tim %d: batal kumpul serbu, %d unit (%d di titik kumpul)", c.tim, n, dekat))
                end
            elseif kuat < .4 * r.kuatAwal then
                r.fase, r.sampai, r.anggota = "pulih", frame + MENIT, {}
            end
        elseif frame >= r.sampai then
            r.fase = "siap"
        end
        return r
    end

    -- Tetapkan sasaran senjata setelah mengatur slot gerak, agar perintah ATTACK tidak menarik unit keluar dari busur.
    local function susunTembak(k, anggota, x, z, target, frame)
        if not target or not sp.ValidUnitID(target) or sp.GetUnitIsDead(target) then return end
        local los = sp.GetUnitLosState(target, sekutu, false)
        if not (los and los.los) then return end
        local tx, _, tz = sp.GetUnitPosition(target)
        if not tx then return end
        local lama = posisiTembak[k]
        if not lama or lama.target ~= target or frame >= lama.frame + 3 * Game.gameSpeed
            or (tx - lama.x)^2 + (tz - lama.z)^2 >= 96^2 then
            local slot, baris = FormasiTembak.posisi(anggota, x, z, tx, tz,
                sp.GetUnitRadius(target) or 0, c.artileriSet, c.lontar.jarakMin)
            lama = {slot = slot, target = target, x = tx, z = tz, frame = frame}
            posisiTembak[k] = lama
            if baris > 0 then
                jumlahFormasi = jumlahFormasi + 1
                for _ in pairs(slot) do jumlahSlotTembak = jumlahSlotTembak + 1 end
            end
        end
        return lama.slot, tx, tz
    end

    local function tembakDariSlot(u, slot, target, tx, tz)
        local lama = bidikUnit[u]
        local ux, _, uz = sp.GetUnitPosition(u)
        local jauh = (ux - slot.x)^2 + (uz - slot.z)^2
        local gerakLagi = not lama or lama.target ~= target or (lama.x - slot.x)^2 + (lama.z - slot.z)^2 > 66^2
        local cmd = sp.GetUnitCurrentCommand(u)
        if jauh > 42^2 and (gerakLagi or not cmd) then
            sp.GiveOrderToUnit(u, CMD.MOVE, {slot.x, slot.y, slot.z}, 0)
        elseif jauh <= 42^2 and cmd and (gerakLagi or cmd ~= CMD.MOVE) then
            sp.GiveOrderToUnit(u, CMD.STOP, {}, 0)
        end
        local def = sp.GetUnitDefID(u)
        local range = UnitDefs[def].maxWeaponRange
        local min = c.artileriSet[def] and c.lontar.jarakMin or 0
        local d = (ux - tx)^2 + (uz - tz)^2
        if d >= min^2 and d <= (range + (sp.GetUnitRadius(target) or 0))^2 then
            sp.SetUnitTarget(u, target, false, true)
        elseif lama and lama.target ~= target then
            sp.SetUnitTarget(u, nil)
        end
        if gerakLagi then bidikUnit[u] = {target = target, x = slot.x, z = slot.z} end
        bidikAktif[u] = true
        tujuanUnit[u] = {k = "tembak" .. target, cmd = CMD.MOVE}
    end

    local function urusArtileri(tempur)
        local sisa, dipakai, tempat = {}, {}, {}
        local blok = rencanaMarkas.fase == "serbu" and jalurSerbu and jalurSerbu.blok
        for _, u in ipairs(tempur) do
            local def = sp.GetUnitDefID(u)
            local slot, sasaran
            if c.artileriSet[def] then
                local x, _, z = sp.GetUnitPosition(u)
                slot, sasaran = kepung.posisiArtileri(u, UnitDefs[def], x, z, blok, math.max(260, nilaiUnit(u, def)), dipakai, tempat)
            end
            if slot then
                if sasaranArtileri[u] ~= sasaran.u then
                    tugasArtileri = tugasArtileri + 1
                    sasaranArtileri[u] = sasaran.u
                end
                dipakai[sasaran.u] = (dipakai[sasaran.u] or 0) + 1
                tempat[#tempat + 1] = slot
                reguUnit[u] = nil
                tembakDariSlot(u, slot, sasaran.u, sasaran.x, sasaran.z)
            else
                if sasaranArtileri[u] then tujuanUnit[u], sasaranArtileri[u] = nil, nil end
                sisa[#sisa + 1] = u
            end
        end
        return sisa
    end

    local function jalurMarkas(r, ketua, x, z, kuat, frame)
        if (x - r.x)^2 + (z - r.z)^2 > 2800^2 then
            jalurSerbu, cekJalur = nil, 0
            return
        end
        if frame >= cekJalur then
            local lama = jalurSerbu
            local baru = kepung.jalur(ketua, x, z, r.x, r.z, kuat)
            if baru and lama then
                if lama.blok and not baru.blok then bukaJalur = bukaJalur + 1 end
                if lama.sisi ~= baru.sisi then gantiJalur = gantiJalur + 1 end
            end
            jalurSerbu, cekJalur = baru, frame + 5 * Game.gameSpeed
        end
        local j = jalurSerbu
        if not j or not j.blok then r.blokSejak, r.menungguSejak = nil, nil; return j end
        r.blokSejak = r.blokSejak or frame
        r.menungguSejak = r.menungguSejak or frame
        for _, target in pairs(sasaranArtileri) do
            if target == j.blok then r.blokSejak = frame; break end
        end
        if frame - r.blokSejak > 60 * Game.gameSpeed or frame - r.menungguSejak > 150 * Game.gameSpeed then
            r.fase, r.sampai, r.anggota, r.gagal = "pulih", frame + 25 * Game.gameSpeed, {}, true
            jalurSerbu, cekJalur = nil, 0
        end
        return j
    end

    -- Serbuan memakai regu yang sudah terbentuk agar regu lain tetap bisa menekan sektor masing-masing.
    local function ikutRencana(tempur, frame, bela)
        local r = urusRencana(tempur, frame)
        if r.fase ~= "kumpul" and r.fase ~= "serbu" then return tempur end
        if bela and r.fase == "kumpul" and (bela.x - bx)^2 + (bela.z - bz)^2 < 900^2 then return tempur end
        local sisa, milik = {}, {}
        for _, u in ipairs(tempur) do
            if r.anggota[u] or (r.regu and reguUnit[u] == r.regu) then
                milik[#milik + 1], r.anggota[u] = u, true
            else
                sisa[#sisa + 1] = u
            end
        end
        if r.semua and r.fase == "kumpul" then
            -- Gelombang: semua regu yang aktif ikut ke titik kumpul. Setelah berangkat, unit baru tidak menyusul satu-satu.
            local tetap = {}
            for _, u in ipairs(sisa) do
                if reguUnit[u] then
                    r.anggota[u] = true
                    milik[#milik + 1] = u
                else
                    tetap[#tetap + 1] = u
                end
            end
            sisa = tetap
        end
        local target = r.regu and #milik or math.floor(#tempur * .8 + .5)
        while #milik < target and #sisa > 0 do
            local u = table.remove(sisa)
            r.anggota[u] = true
            milik[#milik + 1] = u
        end
        local dx, dz = r.x - bx, r.z - bz
        local p = math.max(1, math.sqrt(dx * dx + dz * dz))
        local belokX, belokZ, kumpulX, kumpulZ, slot, sx, sz, tujuanJalur, jalurTerhalang
        if r.semua and r.fase == "kumpul" and gerak then
            -- Gelombang yang masih berkumpul datang dari banyak arah: jangan kunci laju semua anggota ke unit terlambat.
            for _, u in ipairs(milik) do gerak.lepas(u) end
        end
        if gerak and #milik > 0 and not (r.semua and r.fase == "kumpul") then
            local kuat = 0
            for _, u in ipairs(milik) do kuat = kuat + nilaiUnit(u, sp.GetUnitDefID(u)) end
            local kumpulAwal = r.fase == "kumpul"
            local tx, tz = r.x, r.z
            if kumpulAwal then tx, tz = r.kx, r.kz end
            local k = "serbu" .. r.mulai
            local ketua, ax, az = gerak.kompak(k, milik, tx, tz, kuat, not kumpulAwal)
            kumpulX, kumpulZ = ax, az
            if not kumpulX then
                local px, _, pz = sp.GetUnitPosition(ketua)
                local j = not kumpulAwal and jalurMarkas(r, ketua, px, pz, kuat, frame)
                if r.fase == "pulih" then return tempur end
                if j then
                    if j.blok then
                        belokX, belokZ, jalurTerhalang = j.wx, j.wz, true
                    elseif (px - j.x)^2 + (pz - j.z)^2 > 220^2 and ((px - tx)^2 + (pz - tz)^2 > 520^2 or j.sisi ~= 0) then
                        belokX, belokZ, tujuanJalur = j.x, j.z, true
                    end
                else
                    belokX, belokZ = gerak.belokan(k, ketua, px, pz, tx, tz, kuat)
                end
                if not belokX and not kumpulAwal and (px - tx)^2 + (pz - tz)^2 <= 1200^2 then
                    slot, sx, sz = susunTembak(k, milik, px, pz, r.unit, frame)
                end
            end
        end
        for n, u in ipairs(milik) do
            local lama = tujuanUnit[u]
            local geser = ((n - 1) % 7 - 3) * 60
            local baris = math.floor((n - 1) / 7) * 64
            local gx, gz = (-dz * geser - dx * baris) / p, (dx * geser - dz * baris) / p
            local def = sp.GetUnitDefID(u)
            local artileri = tugasRegu and c.artileriSet[def]
            if slot and slot[u] then
                tembakDariSlot(u, slot[u], r.unit, sx, sz)
            elseif kumpulX or belokX then
                local x, z = kumpulX or belokX, kumpulZ or belokZ
                local k = string.format("serbu-%s:%d:%d", kumpulX and "rapat" or jalurTerhalang and "jaga"
                    or tujuanJalur and "jalur" or "belok", math.floor(x / 96), math.floor(z / 96))
                perintahPosisi(u, jalurTerhalang and CMD.MOVE or CMD.FIGHT, x + gx * .4, z + gz * .4, k)
            elseif r.fase == "kumpul" then
                local k = "kumpul" .. r.mulai
                if not lama or lama.k ~= k or sp.GetUnitCommandCount(u) == 0 then
                    local x, z = r.kx + gx, r.kz + gz
                    if artileri then x, z = x - dx / p * 128, z - dz / p * 128 end
                    sp.GiveOrderToUnit(u, CMD.FIGHT, {x, sp.GetGroundHeight(x, z), z}, 0)
                    tujuanUnit[u] = {k = k, cmd = CMD.FIGHT}
                end
            else
                local k = string.format("serbu%d:%d", r.x, r.z)
                if artileri then
                    local radius = math.max(c.lontar.jarakMin + 64, UnitDefs[def].maxWeaponRange * .70)
                    local x, z = r.x + gx - dx / p * radius, r.z + gz - dz / p * radius
                    if not lewat[idx(sel(x, z))] then x, z = r.kx, r.kz end
                    perintahPosisi(u, CMD.FIGHT, x, z, k .. "a")
                elseif not lama or lama.k ~= k or sp.GetUnitCommandCount(u) == 0 then
                    if r.unit and sp.ValidUnitID(r.unit) then
                        sp.GiveOrderToUnit(u, CMD.ATTACK, {r.unit}, 0)
                    else
                        local x, z = r.x + gx, r.z + gz
                        sp.GiveOrderToUnit(u, CMD.FIGHT, {x, sp.GetGroundHeight(x, z), z}, 0)
                    end
                    tujuanUnit[u] = {k = k, cmd = CMD.ATTACK}
                end
            end
        end
        return sisa
    end
    function o.Rencana() return rencanaMarkas.fase end

    local function lemah(g)
        return g.n < 3 or g.kuat < c.tingkat.kekuatanRegu * .8
    end

    local function gabungRegu(regu, urut, frame, rx, rz)
        local tinjau = frame - gabungTerakhir >= 5 * Game.gameSpeed
        if tinjau then gabungTerakhir = frame end
        local menyusul, aktif, menerima = {}, {}, {}
        for id in pairs(susulRegu) do if not regu[id] then susulRegu[id] = nil end end
        for id in pairs(lemahSejak) do if not regu[id] then lemahSejak[id] = nil end end
        for _, id in ipairs(urut) do
            local g = regu[id]
            local fase = rencanaMarkas.fase
            local serbu = (fase == "kumpul" or fase == "serbu")
                and (rencanaMarkas.regu == id or (rencanaMarkas.semua and rencanaMarkas.anggota[g.anggota[1]]))
            local kecil = lemah(g) and not serbu
            -- gabungBesar (Expert): regu yang sudah cukup juga boleh menyusul regu lebih besar, ala merge BARb.
            local rentan = kecil or (c.tingkat.gabungBesar and not serbu)
            local aman = panas(g.cx, g.cz) < math.max(120, g.kuat * .6)
            lemahSejak[id] = kecil and (lemahSejak[id] or frame) or nil
            local susul = susulRegu[id]
            local penerima = susul and regu[susul.id]
            if susul and (not rentan or not aman or not regu[susul.id] or susulRegu[susul.id]
                or frame >= susul.sampai or panas(penerima.cx, penerima.cz) >= (penerima.kuat + g.kuat) * .6) then
                susul, susulRegu[id] = nil, nil
            end
            if not susul and rentan and aman and tinjau and not menerima[id] then
                local kandidat, skor
                for _, lain in ipairs(urut) do
                    local b = regu[lain]
                    local d = (b.cx - g.cx)^2 + (b.cz - g.cz)^2
                    if lain ~= id and not susulRegu[lain] and (b.kuat > g.kuat or (b.kuat == g.kuat and lain < id))
                        and d <= math.min(kecil and 1300 or c.tingkat.gabungJarak or 1300, g.lambat * 26)^2
                        and panas(b.cx, b.cz) < (g.kuat + b.kuat) * .6 then
                        local nilai = d / math.max(1, b.kuat)
                        if not skor or nilai < skor then kandidat, skor = lain, nilai end
                    end
                end
                local b = kandidat and regu[kandidat]
                if b and gerak.jalurPenguat(g.anggota, b.cx, b.cz, g.kuat, g.lambat * 32) then
                    susul = {id = kandidat, sampai = frame + 32 * Game.gameSpeed}
                    susulRegu[id] = susul
                end
            end
            local b = susul and regu[susul.id]
            if b then
                menerima[susul.id] = true
                local rapat = true
                for _, u in ipairs(g.anggota) do
                    local x, _, z = sp.GetUnitPosition(u)
                    if (x - b.cx)^2 + (z - b.cz)^2 > 300^2 then rapat = false break end
                end
                if rapat then
                    for _, u in ipairs(g.anggota) do reguUnit[u], tujuanUnit[u] = susul.id, nil end
                    susulRegu[id], lemahSejak[id] = nil, nil
                    gabungSelesai = gabungSelesai + 1
                else
                    menyusul[id] = true
                    local k = string.format("susul%d:%d:%d", susul.id, math.floor(b.cx / 160), math.floor(b.cz / 160))
                    for _, u in ipairs(g.anggota) do perintahPosisi(u, CMD.FIGHT, b.cx, b.cz, k) end
                end
            elseif kecil and aman and not menerima[id] and frame - lemahSejak[id] >= 22 * Game.gameSpeed then
                for _, u in ipairs(g.anggota) do
                    reguUnit[u] = nil
                    perintahPosisi(u, CMD.FIGHT, rx, rz, "kembaliSiap")
                end
                lemahSejak[id], menyusul[id] = nil, true
                kembaliRegu = kembaliRegu + 1
            end
            if not menyusul[id] then
                for _, u in ipairs(g.anggota) do aktif[#aktif + 1] = u end
            end
        end
        return aktif
    end

    local function catatReguBot(aktif)
        local aktual = {}
        for _, u in ipairs(aktif) do
            local id = reguUnit[u]
            if id then
                aktual[id] = aktual[id] or {}
                aktual[id][#aktual[id] + 1] = u
            end
        end
        balaBot.catatan(aktual)
    end

    -- Regu utama menunggu bala bantuan yang sudah tiba. Setelah berangkat, tugasnya tetap sama saat sasaran berubah.
    local function aturRegu(tempur, frame, bela)
        local rx, rz = titikSiap()
        local cadangan, siap, regu, urut = {}, {}, {}, {}
        local daya = 0
        for _, u in ipairs(tempur) do
            local x, _, z = sp.GetUnitPosition(u)
            local id = reguUnit[u]
            if id then
                local g = regu[id]
                if not g then
                    g = {x = 0, z = 0, n = 0, kuat = 0, lambat = math.huge, anggota = {}}
                    regu[id] = g
                    urut[#urut + 1] = id
                end
                local def = sp.GetUnitDefID(u)
                g.x, g.z, g.n = g.x + x, g.z + z, g.n + 1
                g.kuat, g.lambat = g.kuat + nilaiUnit(u, def), math.min(g.lambat, UnitDefs[def].speed)
                g.anggota[#g.anggota + 1] = u
            else
                cadangan[#cadangan + 1] = u
            end
        end
        if bela and (bela.x - rx)^2 + (bela.z - rz)^2 < 1500^2 then
            balaBot.bertahan()
            catatReguBot(tempur)
            return tempur, #cadangan, "bertahan"
        end

        table.sort(urut)
        for _, id in ipairs(urut) do
            local g = regu[id]
            g.cx, g.cz = g.x / g.n, g.z / g.n
        end
        local berangkat = gabungRegu(regu, urut, frame, rx, rz)
        local ikut = balaBot.atur(regu, urut, cadangan, frame,
            function(id, g)
                return reguUnit[g.anggota[1]] == id and not susulRegu[id] and panas(g.cx, g.cz) < g.kuat * .6
            end,
            gerak.jalurPenguat,
            function(u, x, z, id)
                local kunci = string.format("balaBot%d:%d:%d", id, math.floor(x / 120), math.floor(z / 120))
                perintahPosisi(u, CMD.MOVE, x, z, kunci)
            end,
            function(u, id) reguUnit[u], tujuanUnit[u] = id, nil end,
            berangkat)
        for _, u in ipairs(cadangan) do
            if not ikut[u] then
                local x, _, z = sp.GetUnitPosition(u)
                if (rx - x)^2 + (rz - z)^2 <= 380^2 then
                    siap[#siap + 1] = u
                    daya = daya + nilaiUnit(u, sp.GetUnitDefID(u))
                end
            end
        end
        sejakSiap = #siap >= 3 and (sejakSiap or frame) or nil
        local cukup = c.tingkat.kekuatanRegu
        local tekanan = panas(rx, rz)
        local ambang = math.max(cukup, math.min(cukup * 2.4, math.max(ancamanDepan * .7, tekanan) * .85))
        local cukupLama = sejakSiap and frame - sejakSiap >= 55 * Game.gameSpeed
        local tujuan, dekat
        if #siap > 0 then
            for _, id in ipairs(urut) do
                local g = regu[id]
                local d = (rx - g.cx)^2 + (rz - g.cz)^2
                if reguUnit[g.anggota[1]] == id and not susulRegu[id] and lemah(g) and g.n + #siap >= 3
                    and g.kuat + daya >= cukup * .8 and d <= 340^2 and (not dekat or d < dekat)
                    and panas(g.cx, g.cz) < (g.kuat + daya) * .5 then
                    tujuan, dekat = id, d
                end
            end
            local b = tujuan and regu[tujuan]
            if b and not gerak.jalurPenguat(siap, b.cx, b.cz, daya + b.kuat, 620) then tujuan = nil end
        end
        if tujuan or (sejakSiap and (daya >= ambang
            or (cukupLama and daya >= cukup * .8 and tekanan < daya * .7 and ancamanDepan < daya * 1.5))) then
            if not tujuan then
                nomorRegu = nomorRegu + 1
                tujuan = nomorRegu
            else
                tambahRegu = tambahRegu + #siap
            end
            for _, u in ipairs(siap) do
                reguUnit[u], tujuanUnit[u], ikut[u] = tujuan, nil, true
                berangkat[#berangkat + 1] = u
            end
            sejakSiap = nil
        end

        local sisa = 0
        for i, u in ipairs(cadangan) do
            if not ikut[u] then
                sisa = sisa + 1
                local geser = ((i - 1) % 7 - 3) * 60
                local mundur = math.floor((i - 1) / 7) * 64
                local x, z = rx - arahZ * geser - arahX * mundur, rz + arahX * geser - arahZ * mundur
                if x < 32 or z < 32 or x > Game.mapSizeX - 32 or z > Game.mapSizeZ - 32
                    or not lewat[idx(sel(x, z))] then x, z = rx, rz end
                perintahPosisi(u, CMD.FIGHT, x, z, "siap" .. i)
            end
        end
        catatReguBot(berangkat)
        return berangkat, sisa, sisa > 0 and "kumpul" or (#berangkat > 0 and "serang" or "siap")
    end

    function o.Perintah(pasukan, frame, bela)
        if not lewat then return end
        if gerak then gerak.mulai(frame) end
        if kepung then
            local _, bangunan = c.otak.Ingatan()
            kepung.mulai(frame, bangunan)
        end
        bidikAktif = {}
        tujuanRebut = {}
        local kuotaPerebut = c.tingkat.perebut or 4
        local peringatan
        local jumlahPerebut = 0
        local pengintai
        if tugasRegu then
            for _, u in ipairs(pasukan) do
                if sp.GetUnitDefID(u) == c.pengintai then
                    pengintai = u
                    break
                end
            end
            if pengintai ~= unitIntai then unitIntai, mulaiIntai = pengintai, frame end
        end
        if hancur then
            kuotaPerebut, peringatan = rencanaSerang(pasukan, frame)
            if pengintai then
                -- Expert bisa memakai pengintai untuk raid sesudah membuka pandangan jika belum punya raider lain.
                if c.tingkat.pengintaiAwal and kuotaPerebut > 0 and frame - mulaiIntai >= 30 * Game.gameSpeed then
                    local adaRaider = false
                    for _, u in ipairs(pasukan) do
                        if u ~= pengintai and cepat[sp.GetUnitDefID(u)] then adaRaider = true; break end
                    end
                    if not adaRaider then pengintai = nil end
                end
                if pengintai then kuotaPerebut = math.min(kuotaPerebut, math.floor((#pasukan - 1) / 2)) end
            end
            -- Isi kuota spesialis dulu. Pada peran yang sama, utamakan unit yang sudah sedang raid.
            local dipilih, calon = {}, {}
            for _, u in ipairs(pasukan) do
                local id = sp.GetUnitDefID(u)
                if u ~= pengintai and cepat[id] then
                    calon[#calon + 1] = {unit = u, urut = (spesialisRaid[id] and 0 or 2) + (perebut[u] and 0 or 1)}
                end
            end
            table.sort(calon, function(a, b)
                if a.urut ~= b.urut then return a.urut < b.urut end
                return a.unit < b.unit
            end)
            jumlahPerebut = math.min(kuotaPerebut, #calon)
            for i = 1, jumlahPerebut do dipilih[calon[i].unit] = true end
            for u in pairs(perebut) do if not dipilih[u] then tujuanUnit[u] = nil end end
            perebut = dipilih
        else
            for u in pairs(perebut) do
                if sp.ValidUnitID(u) then jumlahPerebut = jumlahPerebut + 1 else o.Hancur(u) end
            end
        end
        if bela == nil and peringatan then bela = peringatan end
        local tempur, perampok, perampokCepat = {}, {}, {}
        for _, u in ipairs(pasukan) do
            if not hancur and not perebut[u] then
                local def = sp.GetUnitDefID(u)
                if not c.artileriSet[def] and (def == c.pengintai or jumlahPerebut < kuotaPerebut) then
                    perebut[u] = true
                    jumlahPerebut = jumlahPerebut + 1
                end
            end
            if u == pengintai then
                reguUnit[u] = nil
                urusPengintai(u, frame)
            elseif perebut[u] then
                if tugasRegu then reguUnit[u] = nil end
                if hancur then
                    local reguCepat = spesialisRaid[sp.GetUnitDefID(u)] and perampokCepat or perampok
                    reguCepat[#reguCepat + 1] = u
                else
                    urusPerebut(u)
                end
            else tempur[#tempur + 1] = u end
        end

        kirimPerampok(perampokCepat)
        kirimPerampok(perampok)
        if kepung then tempur = urusArtileri(tempur) end

        local cadangan, faseRegu = 0, "-"
        if tugasRegu then tempur, cadangan, faseRegu = aturRegu(tempur, frame, bela) end
        if hancur and faseRegu ~= "bertahan" then tempur = ikutRencana(tempur, frame, bela) end
        -- Deathmatch memakai regu tetap. Jalur lama mengelompokkan unit yang menuju sel yang sama.
        local regu, dituju = {}, {}
        if tugasRegu and (rencanaMarkas.fase == "kumpul" or rencanaMarkas.fase == "serbu") then
            dituju[string.format("%d:%d", sel(rencanaMarkas.x, rencanaMarkas.z))] = 3
        end
        for _, u in ipairs(tempur) do
            local lama = tujuanUnit[u]
            local kunci = tugasRegu and (reguUnit[u] or "cadangan") or (lama and lama.k or "baru")
            regu[kunci] = regu[kunci] or {}
            table.insert(regu[kunci], u)
        end
        for kunciRegu, anggota in pairs(regu) do
            local lama = tujuanUnit[anggota[1]]
            local kunciSasaran = tugasRegu and (lama and lama.k or "") or kunciRegu
            local x, z, kuat = 0, 0, 0
            for _, u in ipairs(anggota) do
                local ux, _, uz = sp.GetUnitPosition(u)
                local n = nilaiUnit(u, sp.GetUnitDefID(u))
                x, z, kuat = x + ux * n, z + uz * n, kuat + n
            end
            x, z = x / kuat, z / kuat
            local tx, tz, ni, nj, kunciT, sasaranUnit, menunggu, sasaranGerak
            if bela and (bela.x - x)^2 + (bela.z - z)^2 < 1500^2 then
                tx, tz, ni, nj = bela.x, bela.z, 0, 0
                if tugasRegu then
                    local dx, dz = tx - x, tz - z
                    local panjang = math.sqrt(dx * dx + dz * dz)
                    if panjang > 1 then ni, nj = dx / panjang, dz / panjang else ni, nj = arahX, arahZ end
                end
            else
                if hancur then
                    if tugasRegu then
                        tx, tz, ni, nj, kunciT, sasaranUnit = sasaranTempur(x, z, kuat, frame)
                        sasaranGerak = sasaranUnit ~= nil
                    end
                    if not tx then
                        tx, tz, ni, nj, kunciT, sasaranUnit, menunggu = sasaranBangunan(x, z, kuat, dituju, kunciSasaran)
                    end
                else
                    tx, tz, ni, nj, kunciT = sasaranTitik(x, z, kuat, dituju, kunciRegu)
                end
                if not tx then tx, tz, ni, nj = sasaranRegu(x, z, kuat) end
            end
            -- Deathmatch: kontak dengan tentara musuh -> tahan di jarak tembak (±85% jangkauan terpendek regu) dan bentuk
            -- barisan menghadap musuh, kecuali regu jauh lebih kuat (> 2x panas musuh di sana). Bangunan baru diserang
            -- langsung setelah tidak ada tentara musuh di dekat regu.
            local tahan
            if hancur and tx and not nekat(kunciT) and (sp.GetModOptions().ai_tahan or "1") ~= "0" then
                local ingat = c.otak.Ingatan()
                local e, de
                for _, m in pairs(ingat) do
                    if frame - m.f < 5 * Game.gameSpeed then
                        local d = (m.x - x)^2 + (m.z - z)^2
                        if not de or d < de then e, de = m, d end
                    end
                end
                local jangkau = math.huge
                for _, u in ipairs(anggota) do
                    local def = sp.GetUnitDefID(u)
                    if not c.artileriSet[def] then jangkau = math.min(jangkau, UnitDefs[def].maxWeaponRange or 300) end
                end
                if jangkau == math.huge then jangkau = 300 end
                if e and de < (jangkau + 350)^2 then
                    local tertahan = kuat < 2 * (panasMusuh[idx(sel(e.x, e.z))] or 0)
                    if tertahan or not sasaranGerak then sasaranUnit = nil end
                    if tertahan then
                        local dx, dz = x - e.x, z - e.z
                        local p = math.max(1, math.sqrt(dx * dx + dz * dz))
                        local r = jangkau * .85
                        tx, tz, ni, nj = e.x + dx / p * r, e.z + dz / p * r, -dx / p, -dz / p
                        tahan = string.format("tahan%d:%d", math.floor(tx / S), math.floor(tz / S))
                    end
                end
            end
            if hancur and kunciT then catatTunggu(kunciT, menunggu or tahan ~= nil) end
            if tx then
                local gerakAntara
                if gerak and type(kunciRegu) == "number" then
                    local key = "regu" .. kunciRegu
                    local ketua, ax, az = gerak.kompak(key, anggota, tx, tz, kuat, not bela and not tahan)
                    if not ax and not tahan then
                        local sx, _, sz = sp.GetUnitPosition(ketua)
                        ax, az = gerak.belokan(key, ketua, sx, sz, tx, tz, kuat)
                    end
                    if ax then
                        tx, tz, sasaranUnit, gerakAntara = ax, az, nil, true
                        kunciT = string.format("jalur:%d:%d", math.floor(ax / 96), math.floor(az / 96))
                        ni, nj = ni or 0, nj or 0
                    end
                end
                -- Kunci regu = sel titik tujuan (juga saat menunggu di titik tunggu), supaya komitmen tidak hilang.
                local kunci = tahan or kunciT or string.format("%d:%d", math.floor(tx / S), math.floor(tz / S))
                -- Barisan melebar tegak lurus normal (±150 elmo), artileri di belakang sejauh jarak minimum.
                local tgx, tgz = -nj, ni
                local slot, sx, sz
                if tugasRegu and sasaranUnit and (x - tx)^2 + (z - tz)^2 <= 1100^2 then
                    slot, sx, sz = susunTembak("regu" .. tostring(kunciRegu), anggota, x, z, sasaranUnit, frame)
                end
                for n, u in ipairs(anggota) do
                    if slot and slot[u] then
                        tembakDariSlot(u, slot[u], sasaranUnit, sx, sz)
                    else
                        local lama = tujuanUnit[u]
                        -- Di titik: rapat ±60 elmo supaya semua unit di dalam radius rebut (88); di garis depan ±150.
                        local diTitik = false
                        for _, t in ipairs(c.aturan.titik) do
                            if (t.x - tx)^2 + (t.z - tz)^2 < 40^2 then diTitik = true end
                        end
                        local geser = ((n - 1) % 5 - 2) * ((diTitik or gerakAntara) and 30 or 75)
                        local baris = tugasRegu and math.floor((n - 1) / 5) * 64 or 0
                        local ux, uz = tx + tgx * geser - ni * baris, tz + tgz * geser - nj * baris
                        local def = sp.GetUnitDefID(u)
                        local artileri = c.artileriSet[def]
                        if not gerakAntara and artileri then
                            local mundur = c.lontar.jarakMin + 104
                            ux, uz = ux - ni * mundur, uz - nj * mundur
                        end
                        -- Masuk titik: dalam 450 elmo dari titik pakai MOVE (tetap menembak sambil jalan). Dengan FIGHT unit
                        -- berhenti menembak dari luar radius dan tidak pernah menduduki titik (log: 0 unit di dalam radius).
                        local px, _, pz = sp.GetUnitPosition(u)
                        local masuk = diTitik and not artileri and (px - tx)^2 + (pz - tz)^2 < 450^2
                        local cmd = masuk and CMD.MOVE or CMD.FIGHT
                        local serang = sasaranUnit and sp.ValidUnitID(sasaranUnit) and (px - tx)^2 + (pz - tz)^2 < 900^2
                        if tugasRegu and serang and artileri then
                            local ax, _, az = sp.GetUnitPosition(sasaranUnit)
                            local d = ax and ((px - ax)^2 + (pz - az)^2) or 0
                            serang = d >= (c.lontar.jarakMin + 16)^2 and d <= UnitDefs[def].maxWeaponRange^2
                        end
                        if serang then cmd = CMD.ATTACK end
                        if not lama or lama.k ~= kunci or lama.cmd ~= cmd or sp.GetUnitCommandCount(u) == 0 then
                            if serang then
                                sp.GiveOrderToUnit(u, CMD.ATTACK, {sasaranUnit}, 0)
                            else
                                sp.GiveOrderToUnit(u, cmd, {ux, sp.GetGroundHeight(ux, uz), uz}, 0)
                            end
                            tujuanUnit[u] = {k = kunci, cmd = cmd}
                        end
                    end
                end
            end
        end
        for u in pairs(bidikUnit) do
            if not bidikAktif[u] then
                if sp.ValidUnitID(u) and not sp.GetUnitIsDead(u) then sp.SetUnitTarget(u, nil) end
                bidikUnit[u] = nil
            end
        end
        for k, p in pairs(posisiTembak) do
            if frame - p.frame > 12 * Game.gameSpeed then posisiTembak[k] = nil end
        end
        if gerak then gerak.akhir() end
        local ringkas = {}
        for kunci, anggota in pairs(regu) do
            local dalam, diam, jauh, cx, cz = 0, 0, 0, 0, 0
            for _, u in ipairs(anggota) do
                local ux, _, uz = sp.GetUnitPosition(u)
                cx, cz = cx + ux / #anggota, cz + uz / #anggota
                local dekat = math.huge -- Deathmatch: tidak ada titik
                for _, t in ipairs(c.aturan.titik) do
                    local d = (ux - t.x)^2 + (uz - t.z)^2
                    if not dekat or d < dekat then dekat = d end
                end
                if dekat < (c.aturan.radius or 88)^2 then dalam = dalam + 1 elseif dekat < 400^2 then jauh = jauh + 1 end
                if sp.GetUnitCommandCount(u) == 0 then diam = diam + 1 end
            end
            ringkas[#ringkas + 1] = string.format("%sx%d(in%d,near%d,idle%d,@%d:%d)", tostring(kunci), #anggota, dalam, jauh, diam,
                cx / S, cz / S)
        end
        table.sort(ringkas)
        o.laporan = string.format("serang=%s depan=%d perebut=%d tempur=%d regu=%s", modeSerang, #depan, jumlahPerebut, #tempur,
            table.concat(ringkas, ","))
        if tugasRegu then
            o.laporan = o.laporan .. string.format(" tugas=%s intai=%d cadangan=%d reguBerangkat=%d", faseRegu,
                pengintai and 1 or 0, cadangan, nomorRegu)
            o.laporan = o.laporan .. string.format(" gabungRegu=%d balaRegu=%d kembaliRegu=%d",
                gabungSelesai, tambahRegu, kembaliRegu)
            o.laporan = o.laporan .. " " .. balaBot.laporan()
        end
        if gerak then
            o.laporan = o.laporan .. " " .. gerak.laporan() .. string.format(
                " formasiTembak=%d slotTembak=%d mulaiSerbu=%d serbuTerbesar=%d batalKumpul=%d tugasArtileri=%d bukaJalur=%d gantiJalur=%d gantiMarkas=%d gerakRaid=%d",
                jumlahFormasi, jumlahSlotTembak, mulaiSerbu, serbuTerbesar, batalKumpul, tugasArtileri, bukaJalur, gantiJalur, gantiMarkas, gerakRaid)
        end
    end

    return o
end

return M
