function gadget:GetInfo()
    return {name = "Scenario Opponent", desc = "Builds and attacks in Deathmatch", layer = 3, enabled = true}
end

if not gadgetHandler:IsSyncedCode() then return end

-- AI skenario. Tiap tim yang dikendalikan AI (TeamInfo isAI) mendapat satu pengendali:
-- - ekonomi: rencana_bangun memilih tugas berdasarkan keadaan ekonomi dan pembukaan skenario.
--   tapak_bangun menguji lokasi, akses insinyur, pesanan sekutu, dan ruang keluar pabrik.
-- - produksi: campuran berbobot yang condong ke counter dari komposisi musuh yang terlihat.
-- - pasukan: dikumpulkan di titik kumpul dan dilepas bergelombang ke titik perebutan (logika bobot titik lama),
--   dan membela bangunan sendiri yang diserang.
local sp = Spring
local opsi = sp.GetModOptions()
local profil = VFS.Include("gamedata/profil_ai.lua")
local tingkat = profil[opsi.tingkat_ai] or profil.normal
local aturan = VFS.Include("gamedata/skenario.lua")
if not aturan or not aturan.titik then return false end
local hq = UnitDefNames.inti_komando.id
local insinyur = UnitDefNames.robot_insinyur.id
local pabrik = UnitDefNames.pabrik_kendaraan.id
local pabrikRobot = UnitDefNames.pabrik_robot.id
local ekstraktor = UnitDefNames.ekstraktor_besi.id
local pompa = UnitDefNames.pompa_minyak.id
local artileri = UnitDefNames.artileri_ringan.id
local pengintai = UnitDefNames.pengintai.id
local menara = UnitDefNames.menara_pertahanan.id
local radar = UnitDefNames.radar.id
local lontar = VFS.Include("gamedata/lontar.lua")
local fraksi = VFS.Include("gamedata/fraksi.lua")
local Otak = VFS.Include("LuaRules/ai/otak_brutal.lua")
local GarisDepan = VFS.Include("LuaRules/ai/garis_depan.lua")
local Militer = VFS.Include("LuaRules/ai/militer.lua")
local Belajar = VFS.Include("LuaRules/ai/belajar_unit.lua")
local tempur = {}
for id, def in pairs(UnitDefs) do
    if def.customParams.duduki == "1" then tempur[#tempur + 1] = id end
end
local tempurSet = {}
for _, id in ipairs(tempur) do tempurSet[id] = true end
local RencanaBangun = VFS.Include("LuaRules/ai/rencana_bangun.lua")
local EkonomiKonverter = VFS.Include("LuaRules/ai/ekonomi_konverter.lua")
local TapakBangun = VFS.Include("LuaRules/ai/tapak_bangun.lua")
local pabrikProduk = {}
for _, jenis in ipairs({"inti_komando", "pabrik_kendaraan", "pabrik_robot"}) do
    for _, def in ipairs(fraksi.semua(jenis)) do
        local ukuran = 0
        for _, produk in ipairs(UnitDefs[def].buildOptions) do
            local data = UnitDefs[produk]
            local sisi = math.max(data.xsize, data.zsize)
            if data.moveDef and sisi > ukuran then pabrikProduk[def], ukuran = produk, sisi end
        end
    end
end
local tapakBangun = TapakBangun.baru(pabrikProduk, aturan.ladang or {})
local Ekspansi = VFS.Include("LuaRules/ai/ekspansi_besi.lua")
local ekspansi = Ekspansi.baru(aturan.ladang or {}, fraksi.semua("ekstraktor_besi"), tempurSet)
local menaraSemua = fraksi.semua("menara_pertahanan")
local armorBerat = Game.armorTypes.berat
local armorInfanteri = Game.armorTypes.anti_swarm_infanteri
local antiGerombolan = fraksi.set("riot_tank")
for _, id in ipairs(fraksi.semua("robot_anti_swarm")) do antiGerombolan[id] = true end
local artileriSet = {}
for id, def in pairs(UnitDefs) do
    if def.customParams.lontar == "1" then artileriSet[id] = true end
end

-- Bobot dasar produksi dan tambahan per unit musuh berat/ringan yang terlihat (counter).
local bobotKendaraan = {
    -- Bobot dasar counter (✅ user 2026-12-04, pilihan C): acuan BARb Leveler 0,30 di tier awal (sama dengan Brute).
    -- Skala kita ±3,4x BAR (raider BAR 0,70 vs Light Tank 2,4), jadi 🟡 dasar 1 untuk Riot dan 0,7 untuk Anti-Swarm.
    {nama = "riot_tank", dasar = 1, lawanBerat = 0, lawanRingan = 0, antiGerombolan = true,
        lawanRaider = .25, ekonomi = {.75, 1, 1.05}},
    {nama = "medium_tank", dasar = 3, ekonomi = {.85, 1.1, 1}, lawanBerat = .15, lawanRingan = .1},
    {nama = "tank_ringan", dasar = 2.4, ekonomi = {1.35, 1, .8}, lawanBerat = 0, lawanRingan = .25},
    -- Destroyer: counter tank berat (2026-11-26: dasar 1 -> 1,5, per tank berat .45 -> .7; dulu ±4% produksi).
    {nama = "medium_tank_destroyer", dasar = 1.5, ekonomi = {.65, 1, 1.15}, lawanBerat = .7, lawanRingan = 0},
    -- Heavy Tank: kedua fraksi (🟡 2026-11-28).
    {nama = "heavy_tank", dasar = 1.5, ekonomi = {.4, .8, 1.25}, lawanBerat = .3, lawanRingan = .1},
    {nama = "pengintai", dasar = 1, lawanBerat = 0, lawanRingan = .1, maks = 2},
    -- Artileri: + per bangunan pertahanan musuh terlihat dan per radar jauh sendiri (dijaga artileri), maks naik juga.
    {nama = "artileri_ringan", dasar = 1.5, lawanBerat = .05, lawanRingan = .05, lawanMenara = .6, perRadar = .8, maks = 4},
    {nama = "medium_artileri", dasar = .85, ekonomi = {0, .8, 1.45}, lawanBerat = 0, lawanRingan = 0,
        lawanMenara = 1.45, maksEkonomi = {0, 2, 4}},
}
local bobotRobot = {
    {nama = "robot_anti_swarm", dasar = .7, lawanBerat = 0, lawanRingan = 0, antiGerombolan = true},
    {nama = "robot_infanteri", dasar = 2, lawanBerat = 0, lawanRingan = .3},
    {nama = "robot_roket", dasar = 1.5, lawanBerat = .4, lawanRingan = 0},
}
for _, daftar in ipairs({bobotKendaraan, bobotRobot}) do
    for _, b in ipairs(daftar) do b.def = UnitDefNames[b.nama].id end
end

-- Rencana bawaan (jumlah kumulatif). Dipakai sesudah rencana skenario, jadi ekspansi tetap berlanjut.
local rencanaBawaan = {
    {unit = "pabrik_kendaraan", jumlah = 1},
    {unit = "ekstraktor_besi", jumlah = 1},
    {unit = "pompa_minyak", jumlah = 1},
    {unit = "ekstraktor_besi", jumlah = 3},
    {unit = "pabrik_robot", jumlah = 1},
    {unit = "menara_pertahanan", jumlah = 1}, -- jumlah menara dibatasi tingkat.menara
    {unit = "ekstraktor_besi", jumlah = 5},
    {unit = "pabrik_kendaraan", jumlah = 2},
    -- ✅ User 2026-12-04 ("iya gua setuju pilihan C kerjakan"): pabrik robot sebanyak pabrik kendaraan (tingkat.pabrik),
    -- Hard/Expert 2 + 2, Easy/Normal 1 + 1. Acuan BARb: satu bot lab dan satu vehicle plant setara, tanpa pagu porsi bot.
    {unit = "pabrik_robot", jumlah = 2},
    {unit = "menara_pertahanan", jumlah = 2},
    {unit = "ekstraktor_besi", jumlah = 8},
    {unit = "menara_pertahanan", jumlah = 3},
    -- Pendukung dan pertahanan tambahan (bug user 2026-11-28: "tidak membuat pertahanan dan support"). Jumlah menara
    -- tetap dibatasi tingkat.menara.
    {unit = "menara_pertahanan", jumlah = 4},
}

local function jarak2(ax, az, bx, bz) return (ax - bx)^2 + (az - bz)^2 end

-- Salinan daftar bobot dengan def versi fraksi tim; unit yang tidak tersedia untuk fraksi itu dilewati.
local function versiBobot(tim, daftar)
    local hasil = {}
    for _, b in ipairs(daftar) do
        local def = fraksi.versi(tim, b.nama)
        if def then
            local salinan = {}
            for k, v in pairs(b) do salinan[k] = v end
            salinan.def = def
            salinan.raider = UnitDefs[def].customParams.peran_tempur == "raider"
            hasil[#hasil + 1] = salinan
        end
    end
    return hasil
end

local function buatPengendali(tim, rencana)
    -- Fraksi tim (modoption fraksi_<tim>): id unit/bangunan di bawah menimpa id Fraksi 1 tingkat modul, jadi seluruh
    -- logika di pengendali ini memakai versi fraksi tim.
    local hq = fraksi.versi(tim, "inti_komando")
    local insinyur = fraksi.versi(tim, "robot_insinyur")
    local pabrik = fraksi.versi(tim, "pabrik_kendaraan")
    local pabrikRobot = fraksi.versi(tim, "pabrik_robot")
    local ekstraktor = fraksi.versi(tim, "ekstraktor_besi")
    local pompa = fraksi.versi(tim, "pompa_minyak")
    local konverter = fraksi.versi(tim, "konverter_besi")
    local bisaMembangunKonverter = false
    for _, def in ipairs(UnitDefs[insinyur].buildOptions) do
        if def == konverter then bisaMembangunKonverter = true break end
    end
    local artileri = fraksi.versi(tim, "artileri_ringan")
    local pengintai = fraksi.versi(tim, "pengintai")
    local menara = fraksi.versi(tim, "menara_pertahanan")
    local radar = fraksi.versi(tim, "radar")
    local bobotKendaraan = versiBobot(tim, bobotKendaraan)
    local bobotRobot = versiBobot(tim, bobotRobot)
    -- Tingkat per tim (modoption tingkat_ai_<tim>, untuk uji adu tingkat); bawaan tingkat_ai pertandingan.
    local tingkat = profil[opsi["tingkat_ai_" .. tim]] or tingkat
    -- Khusus uji A/B: modoption uji_ai_<tim>="kunci:nilai,kunci:nilai" menimpa salinan profil (angka/true/false).
    if opsi["uji_ai_" .. tim] then
        local salinan = {}
        for k, v in pairs(tingkat) do salinan[k] = v end
        for k, v in string.gmatch(opsi["uji_ai_" .. tim], "([%w_]+):([%w_.%-]+)") do
            if v == "true" then salinan[k] = true elseif v == "false" then salinan[k] = false
            else salinan[k] = tonumber(v) or v end
        end
        tingkat = salinan
    end
    -- Otak brutal: gaya main per peta (belajar antarronde) mengubah salinan profil sebelum rencana bangun disusun.
    local gayaNama
    local hancur = aturan.mode == "hancur"
    if not tingkat.otak and hancur then gayaNama = "seimbang" end -- Deathmatch: semua tingkat memakai otak + garis
    if tingkat.otak == "brutal" then
        gayaNama = Otak.pilihGaya(tim, opsi)
        local salinan = {}
        for k, v in pairs(tingkat) do salinan[k] = v end
        for _, k in ipairs({"gelombang", "ekstraktor", "pabrik"}) do
            if Otak.gaya[gayaNama][k] then salinan[k] = Otak.gaya[gayaNama][k] end
        end
        tingkat = salinan
    end
    local hadap = rencana and rencana.hadap
    local interval = math.max(1, math.floor(Game.gameSpeed * tingkat.interval))
    local offset = (tim * 7) % interval
    local posisi = {{0, 0}, {0, 48}, {0, -48}, {48, 0}, {-48, 0}}
    local rencanaBangun = {}
    for _, b in ipairs(rencana and rencana.bangunan or {}) do
        local def = fraksi.versi(tim, b.unit)
        if def then rencanaBangun[#rencanaBangun + 1] = {def = def, jumlah = b.jumlah, tapak = b.tapak} end
    end
    for _, b in ipairs(rencanaBawaan) do
        local def = fraksi.versi(tim, b.unit)
        local jumlah = b.jumlah
        if def == pabrik or def == pabrikRobot then jumlah = math.min(jumlah, tingkat.pabrik) end
        -- Sasaran ekstraktor dari rencana tetap bersifat kumulatif. Batas Easy/Normal dicek saat memilih spot.
        if def == menara and tingkat.menara ~= false then jumlah = math.min(jumlah, tingkat.menara or 0) end
        rencanaBangun[#rencanaBangun + 1] = {def = def, jumlah = jumlah}
    end
    -- Jumlah bangunan untuk kuota. Menara gratis awal (rules param menara_gratis, mulai_skenario) tidak dihitung
    -- (✅ user 2026-11-29: "gratis ga di hitung jatah").
    -- Batas menara base: angka per tingkat; false = tanpa jatah (Hard, Brutal).
    local batasMenara = tingkat.menara == false and math.huge or (tingkat.menara or 0)
    local function punya(def)
        local n = 0
        for _, u in ipairs(sp.GetTeamUnitsByDefs(tim, def)) do
            if sp.GetUnitRulesParam(u, "menara_gratis") ~= 1 then n = n + 1 end
        end
        return n
    end

    local aktif, sekutu
    local bx, bz, maju = 0, 0, {1, 0}
    local musuhAwal = {}
    local penugasan, pernahDikuasai, dilepas = {}, {}, {}
    local pernahPunyaPabrik = {}
    local serangan -- {x, z, frame} bangunan sendiri terakhir diserang
    local ladangDiserang = {} -- ekstraktor sendiri yang pernah diserang/dihancurkan: {x, z, frame}
    local posTerakhir = -99999 -- frame perintah pos jaga terakhir (jeda 40 detik supaya insinyur lain tidak dobel)
    local radarTerakhir = -99999
    local kabur = {} -- insinyur -> frame perintah kabur terakhir
    local ekspansiTerakhir = -99999
    local bantu = {} -- insinyur -> frame mulai membantu pabrik
    local jagaRadar = {} -- radar jauh -> artileri penjaganya
    local jagaLadang = {} -- menara pos tambang -> artileri penjaganya
    local diproduksi = {}
    -- Belajar efektivitas unit dalam ronde: semua tingkat, kekuatan per tingkat (profil_ai.lua `belajar`).
    local belajar = Belajar.baru({tim = tim, kekuatan = tingkat.belajar, tempurSet = tempurSet, artileriSet = artileriSet})
    local laporanBelajar = 0
    local otak = gayaNama and Otak.baru({tim = tim, tingkat = tingkat, gaya = gayaNama, aturan = aturan, tempur = tempur,
        tempurSet = tempurSet, armorBerat = armorBerat, artileriSet = artileriSet, lontar = lontar, hq = hq, insinyur = insinyur,
        ekstraktor = ekstraktor, pompa = pompa, pabrik = pabrik, pabrikRobot = pabrikRobot})
    local garis = otak and (tingkat.garisDepan or hancur) and GarisDepan.baru({tim = tim, tingkat = tingkat,
        aturan = aturan, otak = otak, tempurSet = tempurSet, pengintai = pengintai, artileriSet = artileriSet, lontar = lontar,
        hq = hq, pabrik = pabrik, pabrikRobot = pabrikRobot, ekstraktor = ekstraktor, pompa = pompa, konverter = konverter})
    -- Deathmatch: tugas militer gaya CircuitAI (LuaRules/ai/militer.lua) memakai peta panas garis depan.
    -- Eksperimen, mati bawaan (2026-11-25: belum lebih baik dari AI lama); nyalakan dengan modoption ai_militer=1.
    local militer = hancur and garis and opsi.ai_militer == "1" and Militer.baru({tim = tim, tingkat = tingkat, otak = otak, garis = garis, hq = hq,
        ekstraktor = ekstraktor, pompa = pompa, pabrik = pabrik, pabrikRobot = pabrikRobot, artileriSet = artileriSet,
        lontar = lontar})

    local function GameStart()
        local _, _, _, timAI = sp.GetTeamInfo(tim, false)
        aktif = timAI and opsi.lawanuji == "1"
        sekutu = sp.GetTeamAllyTeamID(tim)
        local x, _, z = sp.GetTeamStartPosition(tim)
        bx, bz = x, z
        local cx, cz = Game.mapSizeX / 2, Game.mapSizeZ / 2
        local dx, dz = cx - x, cz - z
        -- Arah maju: sumbu dominan ke tengah peta (markas di tepi barat/timur maju ke X, utara/selatan ke Z).
        if math.abs(dx) >= math.abs(dz) then maju = {dx >= 0 and 1 or -1, 0} else maju = {0, dz >= 0 and 1 or -1} end
        if not hadap then
            hadap = maju[1] > 0 and 1 or (maju[1] < 0 and 3 or (maju[2] > 0 and 0 or 2))
        end
        for _, t in ipairs(sp.GetTeamList()) do
            if t ~= sp.GetGaiaTeamID() and not sp.AreTeamsAllied(t, tim) then
                local ex, _, ez = sp.GetTeamStartPosition(t)
                if ex and ex >= 0 then musuhAwal[#musuhAwal + 1] = {ex, ez} end
            end
        end
        if otak and aktif then otak.Mulai(sekutu, bx, bz, maju) end
        if garis and aktif then garis.Mulai(sekutu, bx, bz) end
        if militer and aktif then militer.Mulai(sekutu, bx, bz, maju) end
    end

    local function unitJadi(def)
        local hasil = {}
        for _, unit in ipairs(sp.GetTeamUnitsByDefs(tim, def)) do
            if not sp.GetUnitIsBeingBuilt(unit) then hasil[#hasil + 1] = unit end
        end
        table.sort(hasil)
        return hasil
    end

    -- Cukup sumber daya untuk memulai. Recoil membelanjakan bertahap selama pembangunan, jadi (cara BAR, ✅ user
    -- 2026-11-28) stok tidak harus penuh: cukup kalau stok + pemasukan 30 detik menutup biaya. Dulu stok >= biaya x
    -- bagian; saat pabrik terus menyedot besi, stok tidak pernah sampai dan pabrik robot/ekonomi tidak dibangun.
    local function mampu(def, bagian)
        local m, _, _, mIn = sp.GetTeamResources(tim, "metal")
        local e, _, _, eIn = sp.GetTeamResources(tim, "energy")
        local data = UnitDefs[def]
        bagian = bagian or 1
        return m + (mIn or 0) * 30 >= data.metalCost * bagian and e + (eIn or 0) * 30 >= data.energyCost * bagian
    end

    local function bisaProduksi(bangunan)
        return not sp.GetUnitIsBuilding(bangunan) and sp.GetFactoryCommandCount(bangunan) == 0
    end

    -- Separuh peta sendiri: lebih dekat ke markas sendiri daripada ke markas musuh mana pun.
    local function wilayahSendiri(x, z)
        local d = jarak2(x, z, bx, bz)
        for _, m in ipairs(musuhAwal) do
            if jarak2(x, z, m[1], m[2]) < d then return false end
        end
        return true
    end

    local function cobaTapak(def, x, z, jarakTepi, kerja, arahBangun)
        arahBangun = arahBangun or hadap
        local px, py, pz = sp.Pos2BuildPos(def, x, 0, z, arahBangun)
        if px < 64 or pz < 64 or px > Game.mapSizeX - 64 or pz > Game.mapSizeZ - 64 then return end
        if sp.TestBuildOrder(def, px, py, pz, arahBangun) ~= 2 then return end
        if not tapakBangun.lahan(tim, def, px, pz, arahBangun, jarakTepi, jarakTepi ~= nil) then return end
        if kerja and not tapakBangun.jangkauan(kerja, px, py, pz) then return end
        return px, py, pz, arahBangun
    end

    local aturanEkspansi = {
        tim = tim, def = ekstraktor, porsi = tingkat.porsiLadang,
        wilayah = wilayahSendiri, tapak = cobaTapak,
        panas = garis and garis.Panas or function() return 0 end,
    }

    local function pesanEkstraktor(kerja, frame)
        local bolehLuar = hancur and frame >= tingkat.ekspansiLuarMulai * Game.gameSpeed
        local x, y, z, id = ekspansi.cari(aturanEkspansi, kerja, frame, bolehLuar)
        if not x then return false end
        if not tapakBangun.perintah(kerja, ekstraktor, x, y, z, hadap) then return false end
        ekspansi.pesan(aturanEkspansi, kerja, id, x, z, frame)
        ekspansiTerakhir = frame
        return true
    end

    -- Ladang sendiri yang tertutup bangkai (ekstraktor hancur, tank mati di atasnya): cobaTapak menolak tapak berfitur,
    -- jadi tanpa dibersihkan ladang itu hilang selamanya. Mengembalikan id fitur pertama di ladang aman tanpa ekstraktor.
    local function bangkaiLadang()
        local data = UnitDefs[ekstraktor]
        local hx, hz = data.xsize * 4 + 8, data.zsize * 4 + 8
        for _, l in ipairs(aturan.ladang or {}) do
            if wilayahSendiri(l[1], l[2]) then
                local aman, terisi = true, false
                for _, u in ipairs(sp.GetUnitsInCylinder(l[1], l[2], 160)) do
                    if not sp.AreTeamsAllied(sp.GetUnitTeam(u), tim) then aman = false break end
                    if sp.GetUnitDefID(u) == ekstraktor then terisi = true end
                end
                if aman and not terisi then
                    local f = sp.GetFeaturesInRectangle(l[1] - hx, l[2] - hz, l[1] + hx, l[2] + hz)[1]
                    if f then return f end
                end
            end
        end
    end

    -- Satu acuan per sisi markas. Isi empat petak sebaris sebelum bergeser ke baris berikutnya.
    local function cariEnergi(kerja)
        local ax, az = maju[1], maju[2]
        local tanda = tim % 2 == 0 and 1 or -1
        for _, sisi in ipairs({tanda, -tanda}) do
            for baris = 0, 3 do
                local lat = (240 + 144 * baris) * sisi
                for _, dep in ipairs({-192, -64, 64, 192}) do
                    local x, z = bx + ax * dep - az * lat, bz + az * dep + ax * lat
                    if wilayahSendiri(x, z) then
                        local px, py, pz, f = cobaTapak(pompa, x, z, 56, kerja)
                        if px then return px, py, pz, f end
                    end
                end
            end
        end
    end

    local function cobaPabrik(def, x, z, kerja)
        for _, beda in ipairs({0, 2, 1, 3}) do
            local px, py, pz, f = cobaTapak(def, x, z, 72, kerja, (hadap + beda) % 4)
            if px then return px, py, pz, f end
        end
    end

    -- Cincin persegi di sekitar sisi depan markas. Arah keluar pabrik diuji per kandidat.
    local function cariLahan(def, kerja)
        local dep, lat = 230, tim % 2 == 0 and 96 or -96
        local ax, az = bx + maju[1] * dep - maju[2] * lat, bz + maju[2] * dep + maju[1] * lat
        for r = 0, 14 do
            for i = -r, r do
                for _, o in ipairs(r == 0 and {{0, 0}} or {{i, -r}, {i, r}, {-r, i}, {r, i}}) do
                    local x, z = ax + o[1] * 48, az + o[2] * 48
                    if wilayahSendiri(x, z) then
                        local px, py, pz, f
                        if pabrikProduk[def] then px, py, pz, f = cobaPabrik(def, x, z, kerja)
                        else px, py, pz, f = cobaTapak(def, x, z, 56, kerja) end
                        if px then return px, py, pz, f end
                    end
                end
            end
        end
    end

    -- Menara pangkalan di depan markas, berjarak minimal 100 elmo dari menara lain.
    local function cariMenara(kerja)
        local sx, sz = -maju[2], maju[1]
        local ada = sp.GetTeamUnitsByDefs(tim, menara)
        -- Posisi lebih banyak karena celah antarbangunan kini lebih lebar (2026-11-28).
        for _, lat in ipairs({0, 150, -150, 75, -75, 225, -225, 300, -300}) do
            for _, dep in ipairs({250, 200, 300, 150, 120}) do
                local x, z = bx + maju[1] * dep + sx * lat, bz + maju[2] * dep + sz * lat
                if jarak2(x, z, bx, bz) < 320^2 then
                    local px, py, pz = cobaTapak(menara, x, z, 20, kerja)
                    local renggang = px and jarak2(px, pz, bx, bz) < 340^2
                    for _, m in ipairs(ada) do
                        local mx, _, mz = sp.GetUnitPosition(m)
                        if renggang and mx and jarak2(px, pz, mx, mz) < 100^2 then renggang = false end
                    end
                    if renggang then return px, py, pz end
                end
            end
        end
    end

    -- Pos jaga untuk tambang terpencil. Dahulukan kelompok spot yang pernah diserang.
    local function cariPosLadang(frame, kerja)
        local menaraKita = sp.GetTeamUnitsByDefs(tim, menara)
        local ekstraktorKita = sp.GetTeamUnitsByDefs(tim, ekstraktor)
        local musuh = {}
        for _, t in ipairs(sp.GetTeamList()) do
            if t ~= sp.GetGaiaTeamID() and not sp.AreTeamsAllied(t, tim) then
                local ex, _, ez = sp.GetTeamStartPosition(t)
                if ex and ex >= 0 then musuh[#musuh + 1] = {ex, ez} end
            end
        end
        local terbaik, skor0, arahX, arahZ
        for _, e in ipairs(ekstraktorKita) do
            local x, _, z = sp.GetUnitPosition(e)
            if x and not sp.GetUnitIsBeingBuilt(e) and jarak2(x, z, bx, bz) > 450^2 then
                local dijaga = false
                for _, m in ipairs(menaraKita) do
                    local mx, _, mz = sp.GetUnitPosition(m)
                    if mx and jarak2(mx, mz, x, z) < 260^2 then dijaga = true end
                end
                local ancam = false
                for _, u in ipairs(sp.GetUnitsInCylinder(x, z, 400)) do
                    if not sp.AreTeamsAllied(sp.GetUnitTeam(u), tim) then ancam = true break end
                end
                if not dijaga and not ancam then
                    local dm, mx2, mz2 = math.huge, x + maju[1], z + maju[2]
                    for _, m in ipairs(musuh) do
                        local d = jarak2(x, z, m[1], m[2])
                        if d < dm then dm, mx2, mz2 = d, m[1], m[2] end
                    end
                    local skor = -math.sqrt(dm)
                    for _, e2 in ipairs(ekstraktorKita) do
                        local x2, _, z2 = sp.GetUnitPosition(e2)
                        if x2 and jarak2(x2, z2, x, z) < 300^2 then skor = skor + 800 end
                    end
                    for _, l in pairs(ladangDiserang) do
                        if frame - l.frame < 180 * Game.gameSpeed and jarak2(l.x, l.z, x, z) < 300^2 then skor = skor + 5000 end
                    end
                    if not skor0 or skor > skor0 then
                        local p = math.max(1, math.sqrt((mx2 - x)^2 + (mz2 - z)^2))
                        terbaik, skor0, arahX, arahZ = {x = x, z = z}, skor, (mx2 - x) / p, (mz2 - z) / p
                    end
                end
            end
        end
        if not terbaik then return end
        local x, z = terbaik.x, terbaik.z
        local cx, cz = x + arahX * 30, z + arahZ * 30
        for r = 0, 6 do
            for i = -r, r do
                for _, o in ipairs(r == 0 and {{0, 0}} or {{i, -r}, {i, r}, {-r, i}, {r, i}}) do
                    local px, py, pz = cobaTapak(menara, cx + o[1] * 24, cz + o[2] * 24, 16, kerja)
                    if px and jarak2(px, pz, x, z) < 145^2 then return px, py, pz end
                end
            end
        end
    end

    -- Radar sendiri yang sudah jadi di luar base utama (> 450 elmo dari markas): dijaga artileri.
    local function radarJauh()
        local hasil = {}
        for _, u in ipairs(unitJadi(radar)) do
            local x, _, z = sp.GetUnitPosition(u)
            if x and jarak2(x, z, bx, bz) > 450^2 then hasil[#hasil + 1] = u end
        end
        return hasil
    end

    local function arahMusuh(x, z)
        local dm, ax, az
        for _, m in ipairs(musuhAwal) do
            local d = jarak2(x, z, m[1], m[2])
            if not dm or d < dm then dm, ax, az = d, m[1] - x, m[2] - z end
        end
        if not dm then return maju[1], maju[2] end
        local p = math.max(1, math.sqrt(ax * ax + az * az))
        return ax / p, az / p
    end

    -- Prioritaskan radar markas, lalu tambang jauh dengan area yang belum terlihat radar sekutu.
    local function cariRadar(kerja)
        local semua = sp.GetTeamUnitsByDefs(tim, radar)
        if #semua >= (tingkat.radar or 0) then return end
        local adaBase = false
        for _, u in ipairs(semua) do
            local x, _, z = sp.GetUnitPosition(u)
            if x and jarak2(x, z, bx, bz) < 450^2 then adaBase = true end
        end
        if not adaBase then
            local sx, sz = -maju[2], maju[1]
            for _, lat in ipairs({0, 90, -90, 160, -160}) do
                for _, dep in ipairs({-140, -200, -80, 0}) do
                    local px, py, pz = cobaTapak(radar, bx + maju[1] * dep + sx * lat, bz + maju[2] * dep + sz * lat, 16, kerja)
                    if px and jarak2(px, pz, bx, bz) < 330^2 then return px, py, pz end
                end
            end
            return
        end
        local calon = {}
        for _, e in ipairs(unitJadi(ekstraktor)) do
            local x, _, z = sp.GetUnitPosition(e)
            if x and jarak2(x, z, bx, bz) > 450^2 then
                local ax, az = arahMusuh(x, z)
                local buta = false
                for _, d in ipairs({0, 400, 700}) do
                    local tx, tz = x + ax * d, z + az * d
                    if not sp.IsPosInRadar(tx, sp.GetGroundHeight(tx, tz) + 10, tz, sekutu) then buta = true end
                end
                local dekat = false
                for _, u in ipairs(semua) do
                    local rx, _, rz = sp.GetUnitPosition(u)
                    if rx and jarak2(rx, rz, x, z) < 600^2 then dekat = true end
                end
                local ancam = sp.GetUnitNearestEnemy(e, 400, false)
                if buta and not dekat and not ancam then
                    local dm = math.huge
                    for _, m in ipairs(musuhAwal) do dm = math.min(dm, jarak2(x, z, m[1], m[2])) end
                    calon[#calon + 1] = {x = x, z = z, ax = ax, az = az, d = dm}
                end
            end
        end
        table.sort(calon, function(a, b) return a.d < b.d end)
        for _, c in ipairs(calon) do
            for r = 0, 4 do
                for i = -r, r do
                    for _, o in ipairs(r == 0 and {{0, 0}} or {{i, -r}, {i, r}, {-r, i}, {r, i}}) do
                        local px, py, pz = cobaTapak(radar, c.x - c.ax * 90 + o[1] * 24, c.z - c.az * 90 + o[2] * 24, 16, kerja)
                        if px then return px, py, pz end
                    end
                end
            end
        end
    end

    local gagalDilapor = {}
    local function tempatBangun(b, kerja, frame)
        local def = b.def
        if def == pompa then
            local x, y, z, f = cariEnergi(kerja)
            if x then return x, y, z, f end
        end
        for _, t in ipairs(b.tapak or {}) do
            local x, y, z, f
            if pabrikProduk[def] then x, y, z, f = cobaPabrik(def, t[1], t[2], kerja)
            else x, y, z, f = cobaTapak(def, t[1], t[2], 40, kerja) end
            if x then return x, y, z, f end
        end
        local x, y, z, f
        if b.tujuan == "pos" then
            x, y, z = cariPosLadang(frame, kerja)
            if x and frame - posTerakhir < 90 * Game.gameSpeed then
                local kx, _, kz = sp.GetUnitPosition(kerja)
                if jarak2(kx, kz, x, z) > 1500^2 then return end
            end
            return x, y, z, hadap
        elseif def == menara then x, y, z = cariMenara(kerja)
        elseif def == radar then return cariRadar(kerja)
        else x, y, z, f = cariLahan(def, kerja) end
        if not x and not gagalDilapor[def] then
            gagalDilapor[def] = true
            sp.Echo(string.format("AI tim %d: tidak ada tapak untuk %s di sekitar (%d, %d)", tim, UnitDefs[def].name, bx, bz))
        end
        return x, y, z, f or hadap
    end

    -- Anggaran satu peran untuk kedua jenis unit dan kedua pabrik. Hitung unit yang sedang dibuat sekali.
    local function anggaranCounter(pasukan, kendaraan, robot)
        local anggaran = {pasukan = 0, counter = 0}
        for _, u in ipairs(pasukan) do
            local def = sp.GetUnitDefID(u)
            local biaya = UnitDefs[def].metalCost
            anggaran.pasukan = anggaran.pasukan + biaya
            if antiGerombolan[def] then anggaran.counter = anggaran.counter + biaya end
        end
        for _, pabrikKelas in ipairs({kendaraan, robot}) do
            for _, f in ipairs(pabrikKelas) do
                if not sp.GetUnitIsBuilding(f) then
                    local antrean = sp.GetFactoryCommands(f, 1)
                    local pesan = antrean and antrean[1]
                    if pesan and antiGerombolan[-pesan.id] then
                        local biaya = UnitDefs[-pesan.id].metalCost
                        anggaran.pasukan = anggaran.pasukan + biaya
                        anggaran.counter = anggaran.counter + biaya
                    end
                end
            end
        end
        return anggaran
    end

    local function bobotCounter(b, terlihat, anggaran)
        if not b.antiGerombolan then return 0 end
        local biaya = UnitDefs[b.def].metalCost
        local besiCounter = anggaran.counter + biaya
        local ancaman = .85 * terlihat.besiInfanteri + (b.lawanRaider or 0) * terlihat.besiRaider
        -- Satu counter pertama dapat dipesan sebelum pasukan besar terbentuk.
        local pagu = math.max(200, (anggaran.pasukan + biaya) * .30)
        if besiCounter > math.min(ancaman, pagu) then return 0 end
        return math.min(10, 4 + 4 * ancaman / besiCounter)
    end

    local function produksiBerbobot(produsen, daftar, terlihat, anggaran, tahapEkonomi, kebutuhanBot)
        if not produsen or not bisaProduksi(produsen) then return end
        local frame = sp.GetGameFrame()
        local detik = frame / Game.gameSpeed
        local siapkanRaid = detik >= tingkat.raidMulai - 45 and detik < tingkat.raidMulai + 120
        local terbaik, nilaiTerbaik
        for _, b in ipairs(daftar) do
            local hidup = sp.GetTeamUnitDefCount(tim, b.def)
            -- Otak brutal, pembukaan kilat (3 menit): sampai 4 pengintai dulu untuk balapan titik (titik yang
            -- dipegang di menit 4 menebak pemenang 79% dari 127 ronde uji).
            local kilat = otak and tingkat.kilat and b.def == pengintai and frame < 180 * Game.gameSpeed
            -- Expert menyiapkan satu pengintai untuk raid awal, lalu kembali ke bobot produksi biasa.
            local pengintaiAwal = tingkat.pengintaiAwal and b.def == pengintai and not diproduksi[b.def]
                and frame < 150 * Game.gameSpeed
            local maks = kilat and 4 or (b.maksEkonomi and b.maksEkonomi[tahapEkonomi]) or b.maks
            if maks and b.perRadar then maks = maks + terlihat.radarJauh end
            -- Pilih berdasarkan bobot dulu, baru cek biaya (bawah). Dulu hanya unit yang biayanya sudah penuh di stok
            -- yang ikut dipilih: Destroyer (280 besi) dan artileri (200) hampir tidak pernah lolos (uji 2026-11-26).
            if not maks or hidup < maks then
                -- Jumlah musuh terlihat dibatasi 15 supaya gerombolan robot tidak membuat bobot pengintai membengkak.
                local respons = b.lawanBerat * math.min(15, terlihat.berat) + b.lawanRingan * math.min(15, terlihat.ringan)
                    + (b.lawanMenara or 0) * terlihat.menara
                local butuhRaider = b.raider and siapkanRaid and hidup < math.min(2, tingkat.raidRegu)
                local counter = bobotCounter(b, terlihat, anggaran)
                -- Counter tidak memakai peluruhan per unit diproduksi (nilai di bawah), jadi bobot dasarnya diluruhkan di sini.
                local dasar = b.antiGerombolan and b.dasar / (1 + (diproduksi[b.def] or 0) * .35) or b.dasar
                local bobot = (dasar + (butuhRaider and 1.8 or 0) + tingkat.counter * (respons + counter)
                    + (b.perRadar or 0) * terlihat.radarJauh) * (b.ekonomi and b.ekonomi[tahapEkonomi] or 1)
                    * (otak and otak.KaliProduksi(b.def) or 1) * belajar.Kali(b.def) * ((kilat or pengintaiAwal) and 20 or 1)
                -- Untuk counter, investasi hidup dan antrean sudah menekan bobotnya. Unit yang gugur bisa diganti.
                local nilai = b.antiGerombolan and bobot or bobot / (1 + (diproduksi[b.def] or 0) * .35)
                local kurang = kebutuhanBot and kebutuhanBot[b.def]
                if kurang and kurang > 0 then
                    local prioritas = b.nama == "robot_infanteri" and .8 or (terlihat.berat > 0 and .75 or .35)
                    nilai = nilai + prioritas + math.min(3, kurang) * .15
                end
                if nilai > 0 and (not nilaiTerbaik or nilai > nilaiTerbaik) then terbaik, nilaiTerbaik = b.def, nilai end
            end
        end
        -- Cara BAR/Recoil (✅ user 2026-11-28: "ganti ke cara BAR"): tidak ada syarat stok dan tidak menabung. Recoil
        -- mengambil besi bertahap selama pembangunan, jadi unit pilihan langsung dimulai; kekurangan besi hanya
        -- memperlambat. Prioritas antarpabrik diatur lewat tarikan vs pemasukan (besiMacet, di pemanggil fungsi ini).
        if terbaik then
            sp.GiveOrderToUnit(produsen, -terbaik, {}, 0)
            diproduksi[terbaik] = (diproduksi[terbaik] or 0) + 1
            local biaya = UnitDefs[terbaik].metalCost
            anggaran.pasukan = anggaran.pasukan + biaya
            if antiGerombolan[terbaik] then anggaran.counter = anggaran.counter + biaya end
            if kebutuhanBot and kebutuhanBot[terbaik] then kebutuhanBot[terbaik] = kebutuhanBot[terbaik] - 1 end
        end
    end

    local function kebutuhanPabrikRobot(pabrikSiap)
        local regu = garis and garis.KebutuhanBot()
        if not regu or not next(regu) then return end
        local jumlah = {}
        for _, b in ipairs(bobotRobot) do jumlah[b.def] = regu[b.nama] end
        for _, f in ipairs(pabrikSiap) do
            local unit = sp.GetUnitIsBuilding(f)
            local def = unit and sp.GetUnitDefID(unit)
            if not def then
                local antrean = sp.GetFactoryCommands(f, 1)
                if antrean and antrean[1] then def = -antrean[1].id end
            end
            if def and jumlah[def] then jumlah[def] = jumlah[def] - 1 end
        end
        return jumlah
    end

    local function musuhTerlihat()
        local hasil = {berat = 0, ringan = 0, menara = 0, radarJauh = #radarJauh(), besiInfanteri = 0, besiRaider = 0}
        for _, t in ipairs(sp.GetTeamList()) do
            if not sp.AreTeamsAllied(t, tim) then
                for _, u in ipairs(sp.GetTeamUnitsByDefs(t, menaraSemua)) do
                    local p = sp.GetUnitLosState(u, sekutu, false)
                    if p and (p.los or p.prevLos) then hasil.menara = math.min(5, hasil.menara + 1) end
                end
                for _, u in ipairs(sp.GetTeamUnitsByDefs(t, tempur)) do
                    local p = sp.GetUnitLosState(u, sekutu, false)
                    if p and p.los then
                        local def = UnitDefs[sp.GetUnitDefID(u)]
                        local kelas = def.armorType == armorBerat and "berat" or "ringan"
                        hasil[kelas] = hasil[kelas] + 1
                        if def.armorType == armorInfanteri then
                            hasil.besiInfanteri = hasil.besiInfanteri + def.metalCost
                        elseif def.customParams.peran_tempur == "raider" then
                            hasil.besiRaider = hasil.besiRaider + def.metalCost
                        end
                    end
                end
            end
        end
        return hasil
    end

    local macet = {}
    -- Insinyur yang terlalu lama di perintah yang sama (reclaim pohon, jalur buntu) dihentikan agar memilih ulang.
    local function periksaMacet(kerja, frame)
        local cmds = sp.GetUnitCommands(kerja, 1)
        local c = cmds and cmds[1]
        if not c then macet[kerja] = nil return end
        local kunci = c.id .. ":" .. table.concat(c.params, ",")
        local m = macet[kerja]
        if not m or m.kunci ~= kunci then
            local x, _, z = sp.GetUnitPosition(kerja)
            macet[kerja] = {kunci = kunci, frame = frame, x = x, z = z}
            return
        end
        if c.id < 0 then
            if sp.GetUnitIsBuilding(kerja) then m.frame = frame; return end
            local x, _, z = sp.GetUnitPosition(kerja)
            if jarak2(x, z, m.x, m.z) > 48^2 then m.frame, m.x, m.z = frame, x, z end
        end
        local batas = (c.id == CMD.RECLAIM and 20 or 75) * Game.gameSpeed
        if frame - m.frame > batas then
            sp.GiveOrderToUnit(kerja, CMD.STOP, {}, 0)
            macet[kerja] = nil
        end
    end

    local function urusEkonomi(pabrikJadi, robotJadi)
        local markas = unitJadi(hq)[1]
        local pekerja = unitJadi(insinyur)
        -- Insinyur tambahan baru dibuat setelah pabrik pertama jadi, supaya unit tempur pertama tidak tertunda.
        -- Jumlah insinyur mengikuti pemasukan, paling banyak +6.
        local _, _, _, besiMasuk = sp.GetTeamResources(tim, "metal")
        local targetInsinyur = (pabrikJadi[1] or robotJadi[1])
            and tingkat.insinyur + math.min(6, math.floor((besiMasuk or 0) / tingkat.besiPerInsinyur)) or 1
        if markas and sp.GetTeamUnitDefCount(tim, insinyur) < targetInsinyur
            and bisaProduksi(markas) and mampu(insinyur) then
            sp.GiveOrderToUnit(markas, -insinyur, {}, 0)
        end
        local pulih = pernahPunyaPabrik[pabrik] and not pabrikJadi[1] and pabrik
            or pernahPunyaPabrik[pabrikRobot] and not robotJadi[1] and pabrikRobot
        local bongkar = {}
        local frame = sp.GetGameFrame()
        tapakBangun.perbarui(frame)
        for _, kerja in ipairs(pekerja) do
          if kabur[kerja] and frame - kabur[kerja] < 8 * Game.gameSpeed then
            -- Sedang kabur: biarkan perintah MOVE-nya.
          else
            kabur[kerja] = nil
            if bantu[kerja] and frame - bantu[kerja] > 30 * Game.gameSpeed then
                bantu[kerja] = nil
                -- Hanya hentikan kalau masih membantu pabrik (GUARD). Dulu STOP juga membatalkan bangunan yang sedang
                -- dikerjakan sesudah tugas bantu (uji 2026-11-28: menara pos tambang dipesan tapi jarang jadi).
                if sp.GetUnitCurrentCommand(kerja) == CMD.GUARD then sp.GiveOrderToUnit(kerja, CMD.STOP, {}, 0) end
            end
            periksaMacet(kerja, frame)
            ekspansi.tinjau(aturanEkspansi, kerja, frame)
            -- Otak brutal: insinyur terakhir (kalau ada 2 atau lebih) merawat unit yang mundur, mendahului kerja lain.
            local rawat = otak and #pekerja >= 2 and kerja == pekerja[#pekerja] and otak.TugasPerbaikan(kerja)
            if not rawat and sp.GetUnitCommandCount(kerja) == 0 then
                local selesai = false
                -- Bantu bangunan sendiri yang belum jadi.
                for _, u in ipairs(sp.GetTeamUnits(tim)) do
                    local ud = UnitDefs[sp.GetUnitDefID(u)]
                    if ud.speed == 0 and sp.GetUnitIsBeingBuilt(u) then
                        sp.GiveOrderToUnit(kerja, CMD.REPAIR, {u}, 0)
                        selesai = true
                        break
                    end
                end
                if not selesai then
                    local e, _, eTarik, eMasuk, eKeluar = sp.GetTeamResources(tim, "energy")
                    local stokBesi = sp.GetTeamResources(tim, "metal")
                    local bersih = eMasuk - eKeluar
                    local listrikMacet = e < 300 and eTarik > eMasuk
                    local function jumlah(def)
                        return punya(def) + tapakBangun.jumlah(tim, def)
                    end
                    local pompaJalan = jumlah(pompa) - #unitJadi(pompa)
                    local pabrikJalan = jumlah(pabrik) - #pabrikJadi
                    local perluEnergi = pompaJalan < 2 and (listrikMacet or (e < 600 and bersih < 12) or bersih < 4)
                    local bisaKonverter = bisaMembangunKonverter and (pabrikJadi[1] or robotJadi[1])
                        and not listrikMacet and not perluEnergi
                        and (#pekerja > 1 or jumlah(ekstraktor) == #unitJadi(ekstraktor))
                        and EkonomiKonverter.bolehBangun(UnitDefs[konverter],
                            jumlah(konverter) - #unitJadi(konverter), e, bersih, stokBesi, tingkat)
                        and mampu(konverter, .5)
                    local waktu = frame / Game.gameSpeed
                    local tugas = RencanaBangun.pilih({
                        rencana = rencanaBangun, gagal = gagalDilapor, mampu = mampu, jumlah = jumlah,
                        pompa = pompa, pabrik = pabrik, menara = menara, radar = radar, ekstraktor = ekstraktor,
                        konverter = konverter, bisaKonverter = bisaKonverter,
                        pulih = pulih, waktu = waktu, batasMenara = batasMenara, batasRadar = tingkat.radar or 0,
                        jedaRadar = (frame - radarTerakhir) / Game.gameSpeed, bersihkan = tingkat.bersihkan,
                        perluEnergi = perluEnergi,
                        bisaEkspansi = not listrikMacet and frame - ekspansiTerakhir >= tingkat.ekspansiJeda * Game.gameSpeed,
                        perluPabrik = #pabrikJadi > 0 and pabrikJalan == 0 and jumlah(pabrik) < 8 and stokBesi > tingkat.stokPabrik,
                        perluPos = (waktu > 300 or next(ladangDiserang)) and frame - posTerakhir > 25 * Game.gameSpeed,
                        markasDiserang = serangan and frame - serangan.frame < 20 * Game.gameSpeed
                            and jarak2(serangan.x, serangan.z, bx, bz) < 900^2,
                    })
                    local dicoba = {}
                    for _, b in ipairs(tugas) do
                        if b.tujuan == "bersihkan" then
                            local f = bangkaiLadang()
                            if f and not bongkar[f] then
                                selesai = sp.GiveOrderToUnit(kerja, CMD.RECLAIM, {f + Game.maxUnits}, 0)
                                bongkar[f] = selesai
                            end
                        elseif b.def == ekstraktor then
                            if not dicoba[ekstraktor] then selesai = pesanEkstraktor(kerja, frame) end
                        else
                            local x, y, z, f = tempatBangun(b, kerja, frame)
                            if x then
                                selesai = tapakBangun.perintah(kerja, b.def, x, y, z, f or hadap)
                                if selesai and b.tujuan == "pos" then posTerakhir = frame end
                                if selesai and b.def == radar then radarTerakhir = frame end
                            end
                        end
                        if b.def then dicoba[b.def] = true end
                        if selesai then break end
                    end
                end
                -- Nganggur: bantu pabrik kendaraan (gaya BAR; GUARD pada pabrik = assist produksi), dicek ulang 30 detik.
                if not selesai and pabrikJadi[1] then
                    local kx, _, kz = sp.GetUnitPosition(kerja)
                    local dekat, d0
                    for _, f in ipairs(pabrikJadi) do
                        local fx, _, fz = sp.GetUnitPosition(f)
                        local d = (fx - kx)^2 + (fz - kz)^2
                        if not d0 or d < d0 then dekat, d0 = f, d end
                    end
                    sp.GiveOrderToUnit(kerja, CMD.GUARD, {dekat}, 0)
                    bantu[kerja] = frame
                end
            end
          end
        end

        if frame - laporanBelajar >= 120 * Game.gameSpeed then
            laporanBelajar = frame
            sp.Echo(belajar.Laporan())
        end
        if pulih then return end
        local pasukan = sp.GetTeamUnitsByDefs(tim, tempur)
        if #pasukan >= tingkat.batasPasukan then return end
        local terlihat = musuhTerlihat()
        local anggaran = anggaranCounter(pasukan, pabrikJadi, robotJadi)
        -- Besi macet (pola tarikan vs pemasukan seperti CircuitAI): stok < 160 dan tarikan > pemasukan. Saat
        -- macet, pabrik robot tidak memulai unit baru selama pabrik kendaraan sedang membangun, supaya aliran besi
        -- tidak terbagi ke robot murah dan kendaraan mahal (Heavy, Destroyer) tetap selesai.
        local stok, _, tarikan, pemasukan = sp.GetTeamResources(tim, "metal")
        local besiMacet = stok and stok < 160 and tarikan > pemasukan
        local kendaraanJalan = false
        for _, f in ipairs(pabrikJadi) do
            if sp.GetUnitIsBuilding(f) or sp.GetFactoryCommandCount(f) > 0 then kendaraanJalan = true end
        end
        -- Ekonomi didahulukan (gaya CircuitAI): saat macet dan ada ekstraktor/pompa/pabrik sedang dibangun, pabrik
        -- tidak memulai unit baru sampai bangunan itu selesai.
        local bangunEko = false
        if besiMacet then
            for _, d in ipairs({ekstraktor, pompa, pabrik, pabrikRobot}) do
                for _, u in ipairs(sp.GetTeamUnitsByDefs(tim, d)) do
                    if sp.GetUnitIsBeingBuilt(u) then bangunEko = true end
                end
            end
        end
        if not bangunEko then
            -- Tahap campuran produksi dalam pabrik. Energi diubah ke ekuivalen besi dari rasio biaya kendaraan.
            local energi, _, _, energiMasuk = sp.GetTeamResources(tim, "energy")
            local efektif = math.min(pemasukan, (energiMasuk + energi / 30) / 3.5)
            local tahap = efektif >= 12 and 3 or (efektif >= 7 and 2 or 1)
            for _, f in ipairs(pabrikJadi) do produksiBerbobot(f, bobotKendaraan, terlihat, anggaran, tahap) end
        end
        -- Robot cepat diproduksi; batasi bagiannya supaya kuota pasukan tidak habis untuk infanteri.
        local robotHidup = 0
        for _, b in ipairs(bobotRobot) do robotHidup = robotHidup + sp.GetTeamUnitDefCount(tim, b.def) end
        -- Pagu porsi robot 35% saat besi macet dihapus (✅ user 2026-12-04, pilihan C, acuan BARb tanpa pagu porsi bot).
        -- Robot dan kendaraan berbagi besi lewat penarikan bertahap Recoil; komposisi ditentukan bobot dan tahap ekonomi.
        if not bangunEko and robotHidup < tingkat.batasPasukan * .45 then
            local kebutuhanBot = kebutuhanPabrikRobot(robotJadi)
            for _, f in ipairs(robotJadi) do produksiBerbobot(f, bobotRobot, terlihat, anggaran, nil, kebutuhanBot) end
        end
    end

    local function nilaiTitik(titik, index)
        local key = "titik_" .. titik.nama
        local pemilik = sp.GetGameRulesParam(key .. "_pemilik")
        local penantang = sp.GetGameRulesParam(key .. "_penantang")
        local sengketa = sp.GetGameRulesParam(key .. "_rebutan") == 1
        local jumlahMusuh = 0
        for _, unit in ipairs(sp.GetUnitsInCylinder(titik.x, titik.z, aturan.radius + 55)) do
            if tempurSet[sp.GetUnitDefID(unit)] and not sp.AreTeamsAllied(tim, sp.GetUnitTeam(unit))
                and not sp.GetUnitIsBeingBuilt(unit) then
                local pandangan = sp.GetUnitLosState(unit, sekutu, false)
                if pandangan and pandangan.los then jumlahMusuh = jumlahMusuh + 1 end
            end
        end
        local terancam = sengketa or jumlahMusuh > 0 or (penantang >= 0 and penantang ~= sekutu)
        if pemilik == sekutu then pernahDikuasai[index] = true end
        local bobot
        if terancam and pemilik == sekutu then bobot = 122
        elseif sengketa then bobot = 112
        elseif pemilik == sekutu then bobot = 22
        elseif pemilik == -1 then bobot = 96
        else bobot = pernahDikuasai[index] and 110 or 83 end
        local bantuan = sengketa or jumlahMusuh > 0 or (pemilik == sekutu and (penantang >= 0 and penantang ~= sekutu))
        local kapasitas = bantuan and math.max(2, math.min(4, jumlahMusuh + 1)) + tingkat.bantuan
            or (pemilik == sekutu and 1 or 3)
        return {bobot = bobot, kapasitas = kapasitas, ditugaskan = 0, slot = {}, musuh = pemilik >= 0 and pemilik ~= sekutu,
            jumlahMusuh = jumlahMusuh}
    end

    -- Unit dianggap sudah keluar pabrik kalau jauh dari pabrik, atau sudah 20 detik sejak selesai dibangun (perbaikan
    -- 2026-11-25, semua tingkat: unit yang tertahan di dekat pabrik dengan perintah aktif dulu tidak pernah dilepas;
    -- di River Valley sampai 29 dari 48 unit).
    local lahir = {}
    local function sudahKeluar(x, z, pabrikJadi, unit)
        if unit and lahir[unit] and sp.GetGameFrame() - lahir[unit] > 20 * Game.gameSpeed then return true end
        for _, bangunan in ipairs(pabrikJadi) do
            local px, _, pz = sp.GetUnitPosition(bangunan)
            if (x - px)^2 + (z - pz)^2 < 90^2 then return false end
        end
        return true
    end

    local offsetArtileri = {0, -104, 104, -192, 192}
    local function urusDukungan(unit, tujuan)
        local x, _, z = sp.GetUnitPosition(unit)
        local lama = penugasan[unit]
        local target, terbaik, tx, tz
        for i, titik in ipairs(aturan.titik) do
            -- Mundur dari titik ke arah markas sendiri sejauh jarak minimum artileri + cadangan.
            local ux, uz = bx - titik.x, bz - titik.z
            local panjang = math.max(1, math.sqrt(ux * ux + uz * uz))
            local mx, mz = titik.x + ux / panjang * (lontar.jarakMin + 104), titik.z + uz / panjang * (lontar.jarakMin + 104)
            if tujuan[i].ditugaskan > 0 and mx > 80 and mx < Game.mapSizeX - 80 then
                for _, d in ipairs(offsetArtileri) do
                    local ax, az = mx - uz / panjang * d, mz + ux / panjang * d
                    local jarak = math.sqrt((ax - x)^2 + (az - z)^2)
                    local nilai = tujuan[i].bobot - jarak / 23 + (lama and lama.titik == i and 20 or 0)
                    if az > 80 and az < Game.mapSizeZ - 80 and (not terbaik or nilai > terbaik)
                        and sp.TestMoveOrder(artileri, ax, sp.GetGroundHeight(ax, az), az, 0, 0, 0, true, false) then
                        target, terbaik, tx, tz = i, nilai, ax, az
                    end
                end
            end
        end
        if not target then return end
        local berubah = not lama or lama.x ~= tx or lama.z ~= tz
        local jauh = (x - tx)^2 + (z - tz)^2 > 28^2
        if berubah or (jauh and sp.GetUnitCommandCount(unit) == 0) then
            sp.GiveOrderToUnit(unit, CMD.FIGHT, {tx, sp.GetGroundHeight(tx, tz), tz}, 0)
        end
        penugasan[unit] = {titik = target, x = tx, z = tz}
    end

    local function urusPasukan(pabrikJadi, frame)
        local tujuan = {}
        for index, titik in ipairs(aturan.titik) do
            tujuan[index] = nilaiTitik(titik, index)
        end
        local kx, kz = bx + maju[1] * 300, bz + maju[2] * 300
        local pasukan = unitJadi(tempur)
        -- Otak brutal: unit yang mundur untuk diperbaiki tidak ikut dibagi tugas.
        if otak then pasukan = otak.Rawat(pasukan, frame) end

        -- Artileri pendukung radar (keputusan user 2026-11-26): satu artileri per radar jauh, berdiri ±70 elmo di
        -- belakang radar (Hold Position) dan menembak kontak radar. Dikeluarkan dari pembagian tugas pasukan.
        local adaDiPasukan, penjaga = {}, {}
        local jumlahArtileri, jumlahPenjaga = 0, 0
        for _, u in ipairs(pasukan) do
            adaDiPasukan[u] = true
            if sp.GetUnitDefID(u) == artileri then jumlahArtileri = jumlahArtileri + 1 end
        end
        local batasJaga = jumlahArtileri
        if garis and hancur and not militer and opsi.ai_regu ~= "0" and jumlahArtileri >= 2
            and not (serangan and frame - serangan.frame < 12 * Game.gameSpeed) then
            -- Sisakan satu meriam untuk garis depan saat markas tidak sedang diserang.
            batasJaga = jumlahArtileri - 1
        end
        for _, r in ipairs(radarJauh()) do
            if jumlahPenjaga >= batasJaga then break end
            local a = jagaRadar[r]
            local baru = false
            if not (a and adaDiPasukan[a]) or penjaga[a] then
                baru = true
                a = nil
                local rx, _, rz = sp.GetUnitPosition(r)
                local d0
                for _, u in ipairs(pasukan) do
                    if sp.GetUnitDefID(u) == artileri and not penjaga[u] then
                        local ux, _, uz = sp.GetUnitPosition(u)
                        local d = jarak2(ux, uz, rx, rz)
                        if not d0 or d < d0 then a, d0 = u, d end
                    end
                end
                jagaRadar[r] = a
            end
            if a then
                penjaga[a] = true
                jumlahPenjaga = jumlahPenjaga + 1
                local rx, _, rz = sp.GetUnitPosition(r)
                local ax, az = arahMusuh(rx, rz)
                local tx, tz = rx - ax * 70, rz - az * 70
                local ux, _, uz = sp.GetUnitPosition(a)
                if baru or (jarak2(ux, uz, tx, tz) > 50^2 and sp.GetUnitCommandCount(a) == 0) then
                    sp.GiveOrderToUnit(a, CMD.FIGHT, {tx, sp.GetGroundHeight(tx, tz), tz}, 0)
                end
            end
        end
        -- Artileri penjaga pos tambang (✅ user 2026-11-28): menara di luar 450 elmo dari markas yang tambangnya diserang
        -- 3 menit terakhir, ditambah pos yang paling dekat musuh, masing-masing dijaga satu artileri ±70 elmo di
        -- belakang menara. Sama seperti penjaga radar, artileri ini tidak ikut pembagian pasukan.
        local posJaga, dekatMusuh, dMusuh = {}, nil, nil
        for _, m in ipairs(sp.GetTeamUnitsByDefs(tim, menara)) do
            local mx, _, mz = sp.GetUnitPosition(m)
            if mx and not sp.GetUnitIsBeingBuilt(m) and jarak2(mx, mz, bx, bz) > 450^2 then
                for _, l in pairs(ladangDiserang) do
                    if frame - l.frame < 180 * Game.gameSpeed and jarak2(l.x, l.z, mx, mz) < 400^2 then posJaga[m] = true end
                end
                for _, e in ipairs(musuhAwal) do
                    local d = jarak2(mx, mz, e[1], e[2])
                    if not dMusuh or d < dMusuh then dekatMusuh, dMusuh = m, d end
                end
            end
        end
        if dekatMusuh then posJaga[dekatMusuh] = true end
        for m in pairs(posJaga) do
            if jumlahPenjaga >= batasJaga then break end
            local a = jagaLadang[m]
            local baru = false
            if not (a and adaDiPasukan[a]) or penjaga[a] then
                baru, a = true, nil
                local mx, _, mz = sp.GetUnitPosition(m)
                local d0
                for _, u in ipairs(pasukan) do
                    if sp.GetUnitDefID(u) == artileri and not penjaga[u] then
                        local ux, _, uz = sp.GetUnitPosition(u)
                        local d = jarak2(ux, uz, mx, mz)
                        if not d0 or d < d0 then a, d0 = u, d end
                    end
                end
                jagaLadang[m] = a
            end
            if a then
                penjaga[a] = true
                jumlahPenjaga = jumlahPenjaga + 1
                local mx, _, mz = sp.GetUnitPosition(m)
                local ax, az = arahMusuh(mx, mz)
                local tx, tz = mx - ax * 70, mz - az * 70
                local ux, _, uz = sp.GetUnitPosition(a)
                if baru or (jarak2(ux, uz, tx, tz) > 50^2 and sp.GetUnitCommandCount(a) == 0) then
                    sp.GiveOrderToUnit(a, CMD.FIGHT, {tx, sp.GetGroundHeight(tx, tz), tz}, 0)
                end
            end
        end
        for m in pairs(jagaLadang) do
            if not posJaga[m] then jagaLadang[m] = nil end
        end
        if next(penjaga) then
            local sisa = {}
            for _, u in ipairs(pasukan) do if not penjaga[u] then sisa[#sisa + 1] = u end end
            pasukan = sisa
        end

        -- Deathmatch membagi unit siap pakai berdasarkan tugas. Unit yang masih keluar pabrik tetap diberi jalan.
        if garis and hancur and opsi.ai_regu ~= "0" and not militer then
            local siap = {}
            for _, unit in ipairs(pasukan) do
                local x, _, z = sp.GetUnitPosition(unit)
                if dilepas[unit] or sudahKeluar(x, z, pabrikJadi, unit) then
                    dilepas[unit] = true
                    siap[#siap + 1] = unit
                elseif sp.GetUnitCommandCount(unit) == 0 then
                    sp.GiveOrderToUnit(unit, CMD.MOVE, {kx, sp.GetGroundHeight(kx, kz), kz}, 0)
                end
            end
            local bela = serangan and frame - serangan.frame < 12 * Game.gameSpeed and serangan
            garis.Perintah(siap, frame, otak.BelaBerbobot(bela, frame))
            otak.hitungan = garis.laporan
            return
        end

        -- Serbuan: satu titik milik musuh yang paling menguntungkan (terdekat dari markas sendiri, sedikit penjaga)
        -- menampung semua unit yang tidak menjaga titik sendiri. Titik musuh lain tidak didatangi.
        local serbu, nilaiSerbu
        for index, titik in ipairs(aturan.titik) do
            local t = tujuan[index]
            if t.musuh then
                local nilai = -math.sqrt((titik.x - bx)^2 + (titik.z - bz)^2) / 23 - t.jumlahMusuh * 6
                if not nilaiSerbu or nilai > nilaiSerbu then serbu, nilaiSerbu = index, nilai end
            end
        end
        -- Tingkat berhati-hati (Hard): serbu hanya kalau unit kita yang dilepas lebih banyak dari musuh yang terlihat
        -- di sekitar titik itu (×1,3); kalau tidak, bertahan di titik sendiri dan menunggu pasukan terkumpul.
        if serbu and tingkat.hatiHati then
            local t = aturan.titik[serbu]
            local musuh, kita = 0, 0
            for _, u in ipairs(sp.GetUnitsInCylinder(t.x, t.z, 650)) do
                if tempurSet[sp.GetUnitDefID(u)] and not sp.AreTeamsAllied(tim, sp.GetUnitTeam(u)) then
                    local los = sp.GetUnitLosState(u, sekutu, false)
                    if los and (los.los or los.radar) then musuh = musuh + 1 end
                end
            end
            for _, u in ipairs(pasukan) do if dilepas[u] then kita = kita + 1 end end
            if kita < math.max(4, musuh * (otak and otak.Ambang() or 1.3)) then serbu = nil end
        end
        for index, t in ipairs(tujuan) do
            if t.musuh then
                if index == serbu then t.kapasitas, t.bobot = 99, 118 else t.kapasitas, t.bobot = 0, 0 end
            end
        end

        -- Bela markas: bangunan sendiri diserang dalam 12 detik terakhir.
        local bela = serangan and frame - serangan.frame < 12 * Game.gameSpeed and serangan

        -- Gelombang: unit baru menunggu di titik kumpul sampai jumlahnya cukup. Menit pembuka dilepas langsung
        -- supaya titik kosong cepat direbut. Pengintai selalu dilepas.
        local menunggu = {}
        for _, unit in ipairs(pasukan) do
            local x, _, z = sp.GetUnitPosition(unit)
            if not dilepas[unit] and sudahKeluar(x, z, pabrikJadi, unit) then
                if sp.GetUnitDefID(unit) == pengintai then dilepas[unit] = true
                else menunggu[#menunggu + 1] = unit end
            elseif not dilepas[unit] and sp.GetUnitCommandCount(unit) == 0 then
                -- Perbaikan 2026-11-25 (semua tingkat): unit baru yang diam di depan pintu pabrik (< 90 elmo) dulu tidak
                -- pernah mendapat perintah; di River Valley sampai 29 dari 48 unit menumpuk di sana.
                sp.GiveOrderToUnit(unit, CMD.MOVE, {kx, sp.GetGroundHeight(kx, kz), kz}, 0)
            end
        end
        -- Menit pembuka: dilepas berpasangan supaya titik kosong cepat direbut tanpa unit tunggal yang mudah habis.
        local ambang = frame < 150 * Game.gameSpeed and 2
            or (tingkat.gelombangAwal and frame < 360 * Game.gameSpeed and tingkat.gelombangAwal) or tingkat.gelombang
        -- Titik sendiri sedang diserang (bobot 122): unit yang menunggu langsung dilepas untuk memperkuatnya.
        local titikTerancam = false
        for _, t in ipairs(tujuan) do if t.bobot == 122 then titikTerancam = true end end
        if #menunggu >= ambang or (titikTerancam and #menunggu > 0) then
            for _, unit in ipairs(menunggu) do dilepas[unit] = true end
            menunggu = {}
        end
        for _, unit in ipairs(menunggu) do
            local x, _, z = sp.GetUnitPosition(unit)
            if bela then
                sp.GiveOrderToUnit(unit, CMD.FIGHT, {bela.x, sp.GetGroundHeight(bela.x, bela.z), bela.z}, 0)
            elseif (x - kx)^2 + (z - kz)^2 > 120^2 and sp.GetUnitCommandCount(unit) == 0 then
                sp.GiveOrderToUnit(unit, CMD.FIGHT, {kx, sp.GetGroundHeight(kx, kz), kz}, 0)
            end
        end

        -- Garis depan (gaya C.R.A.I.G): perebut titik terpisah + regu tempur ke garis depan dengan rasa takut.
        if militer then
            -- Tanpa gelombang: tugas DEFEND militer sudah mengumpulkan pasukan sampai cukup kuat.
            local keluar = {}
            for _, unit in ipairs(pasukan) do
                local ux, _, uz = sp.GetUnitPosition(unit)
                if dilepas[unit] or sudahKeluar(ux, uz, pabrikJadi, unit) then
                    dilepas[unit] = true
                    keluar[#keluar + 1] = unit
                end
            end
            militer.Perintah(keluar, frame, otak.BelaBerbobot(bela, frame))
            otak.hitungan = militer.laporan
            return
        end
        if garis then
            local bebas = {}
            for _, unit in ipairs(pasukan) do if dilepas[unit] then bebas[#bebas + 1] = unit end end
            garis.Perintah(bebas, frame, otak.BelaBerbobot(bela, frame))
            local nMundur, nSemua, nLepas, nDalam = 0, 0, 0, 0
            for _, u in ipairs(unitJadi(tempur)) do
                nSemua = nSemua + 1
                if otak.Mundur(u) then nMundur = nMundur + 1 end
                if dilepas[u] then nLepas = nLepas + 1 end
                local ux, _, uz = sp.GetUnitPosition(u)
                if not sudahKeluar(ux, uz, pabrikJadi, u) then nDalam = nDalam + 1 end
            end
            nMundur = string.format("%d semua=%d lepas=%d dalam=%d pasukan=%d", nMundur, nSemua, nLepas, nDalam, #pasukan)
            otak.hitungan = string.format("%s tunggu=%d mundur=%s", garis.laporan or "-", #menunggu, nMundur)
            return
        end

        -- Kendali pasukan penuh oleh otak (eksperimen 2026-11-24, kalah dari logika titik lama; mati kecuali profil
        -- `pasukanOtak = true`).
        if otak and tingkat.pasukanOtak then
            local bebas = {}
            for _, unit in ipairs(pasukan) do
                if dilepas[unit] and not otak.Mundur(unit) then bebas[#bebas + 1] = unit end
            end
            -- Penjaga titik: milik sendiri 1 (terancam: musuh + 1, maks 4), netral 2, sengketa 3. Titik musuh dan
            -- semua sisa pasukan diurus otak (pasukan utama).
            local urut = {}
            for index, t in ipairs(tujuan) do
                local key = "titik_" .. aturan.titik[index].nama
                local pemilik = sp.GetGameRulesParam(key .. "_pemilik")
                local perlu = 0
                if pemilik == sekutu then perlu = t.bobot == 122 and math.min(4, t.jumlahMusuh + 1) or 1
                elseif pemilik == -1 then
                    -- Pembukaan (2,5 menit): satu unit per titik netral supaya semua titik direbut serentak.
                    perlu = sp.GetGameRulesParam(key .. "_rebutan") == 1 and 3 or (frame < 150 * Game.gameSpeed and 1 or 2)
                end
                -- Urutan: bobot dikurangi jarak dari markas, jadi titik dekat rumah diisi dulu saat unit masih sedikit.
                local ti = aturan.titik[index]
                urut[#urut + 1] = {index = index, perlu = perlu,
                    bobot = t.bobot - math.sqrt((ti.x - bx)^2 + (ti.z - bz)^2) / 23}
            end
            table.sort(urut, function(a, b) return a.bobot > b.bobot end)
            local dipakai = {}
            for _, r in ipairs(urut) do
                local titik = aturan.titik[r.index]
                for n = 1, r.perlu do
                    local pilih, d0
                    for _, u in ipairs(bebas) do
                        if not dipakai[u] and sp.GetUnitDefID(u) ~= artileri then
                            local x, _, z = sp.GetUnitPosition(u)
                            local d = (x - titik.x)^2 + (z - titik.z)^2
                            if penugasan[u] and penugasan[u].titik == r.index then d = d * .25 end -- penjaga lama
                            if not d0 or d < d0 then pilih, d0 = u, d end
                        end
                    end
                    if not pilih then break end
                    dipakai[pilih] = true
                    local s = posisi[(n - 1) % #posisi + 1]
                    local x, z = titik.x + s[1], titik.z + s[2]
                    local ux, _, uz = sp.GetUnitPosition(pilih)
                    local lama = penugasan[pilih]
                    if not lama or lama.titik ~= r.index
                        or ((ux - x)^2 + (uz - z)^2 > 28^2 and sp.GetUnitCommandCount(pilih) == 0) then
                        sp.GiveOrderToUnit(pilih, CMD.FIGHT, {x, sp.GetGroundHeight(x, z), z}, 0)
                    end
                    penugasan[pilih] = {titik = r.index, slot = n}
                end
            end
            local tentara = {}
            for _, u in ipairs(bebas) do
                if not dipakai[u] then
                    penugasan[u] = nil
                    tentara[#tentara + 1] = u
                end
            end
            otak.Pasukan(tentara, frame, bela)
            local nJaga, nMundur = 0, 0
            for _ in pairs(dipakai) do nJaga = nJaga + 1 end
            for _, u in ipairs(pasukan) do if otak.Mundur(u) then nMundur = nMundur + 1 end end
            otak.hitungan = string.format("tunggu=%d jaga=%d mundur=%d", #menunggu, nJaga, nMundur)
            return
        end

        local adaPerebut = false
        for _, unit in ipairs(pasukan) do
            if dilepas[unit] and sp.GetUnitDefID(unit) ~= artileri then adaPerebut = true break end
        end
        local tugas, pendukung = {}, {}
        for _, unit in ipairs(pasukan) do
            if dilepas[unit] then
                local x, _, z = sp.GetUnitPosition(unit)
                local lama = penugasan[unit]
                if adaPerebut and sp.GetUnitDefID(unit) == artileri then
                    pendukung[#pendukung + 1] = unit
                else
                    local terbaik, nilaiTerbaik
                    for index, titik in ipairs(aturan.titik) do
                        local calon = tujuan[index]
                        local jarak = math.sqrt((x - titik.x)^2 + (z - titik.z)^2)
                        local kelebihan = math.max(0, calon.ditugaskan - calon.kapasitas + 1)
                        local bonus = lama and lama.titik == index and 20 or 0
                        local nilai = calon.bobot - jarak / 23 - calon.ditugaskan * 12 - kelebihan * 85 + bonus
                        if not nilaiTerbaik or nilai > nilaiTerbaik then terbaik, nilaiTerbaik = index, nilai end
                    end
                    local calon = tujuan[terbaik]
                    calon.ditugaskan = calon.ditugaskan + 1
                    local slot = lama and lama.titik == terbaik and lama.slot
                    if slot then calon.slot[slot] = true end
                    tugas[#tugas + 1] = {unit = unit, titik = terbaik, slot = slot, x = x, z = z}
                end
            end
        end

        for _, t in ipairs(tugas) do
            local titik = aturan.titik[t.titik]
            local slot = t.slot
            if not slot then
                local dipakai = tujuan[t.titik].slot
                for i = 1, #posisi do
                    if not dipakai[i] then slot = i; break end
                end
                slot = slot or 1
                dipakai[slot] = true
            end
            local x, z = titik.x + posisi[slot][1], titik.z + posisi[slot][2]
            local perluBergerak = (x - t.x)^2 + (z - t.z)^2 > 28^2
            local dekatBela = bela and (t.x - bela.x)^2 + (t.z - bela.z)^2 < 700^2
            if dekatBela then
                sp.GiveOrderToUnit(t.unit, CMD.FIGHT, {bela.x, sp.GetGroundHeight(bela.x, bela.z), bela.z}, 0)
            elseif not t.slot or (perluBergerak and sp.GetUnitCommandCount(t.unit) == 0) then
                -- Biarkan perintah aktif supaya unit menuntaskan jalur atau pertempurannya.
                sp.GiveOrderToUnit(t.unit, CMD.FIGHT, {x, sp.GetGroundHeight(x, z), z}, 0)
            end
            penugasan[t.unit] = {titik = t.titik, slot = slot}
        end
        for _, unit in ipairs(pendukung) do urusDukungan(unit, tujuan) end
    end

    local function UnitFinished(unit, def, pemilik)
        if pemilik == tim then
            lahir[unit] = sp.GetGameFrame()
            -- Unit tempur AI memakai Hold Position: Fight berhenti dan menembak di jangkauan, tidak mengejar sampai
            -- hadap-hadapan. Uji 2026-11-25 (Bukit, Brutal vs Normal): median jarak ke musuh menit 8-9 dari 54-70 jadi
            -- 207-216 elmo. Modoption ai_gerak=1 mengembalikan bawaan Recoil (Maneuver) untuk A/B.
            local mg = tonumber(opsi.ai_gerak or "0")
            if mg and tempurSet[def] then sp.GiveOrderToUnit(unit, CMD.MOVE_STATE, {mg}, 0) end
        end
        if pemilik == tim and (def == pabrik or def == pabrikRobot) then
            pernahPunyaPabrik[def] = true
        end
    end

    local function UnitDestroyed(unit, def, team, _, _, attackerTeam)
        if otak then otak.Hancur(unit, def, team, attackerTeam) end
        if aktif then belajar.Hancur(def, team) end
        if garis then garis.Hancur(unit) end
        if militer then militer.Hancur(unit) end
        penugasan[unit], lahir[unit], kabur[unit] = nil, nil, nil
        dilepas[unit] = nil
    end

    local function UnitDamaged(unit, def, pemilik, attackerTeam, damage, attackerDef, attackerID)
        if otak and aktif then otak.Rusak(unit, def, pemilik, damage, attackerDef, attackerTeam) end
        if aktif then belajar.Rusak(def, pemilik, damage, attackerDef, attackerTeam) end
        if garis and aktif and attackerTeam and damage > 0 then
            if pemilik == tim and not sp.AreTeamsAllied(attackerTeam, tim) then
                garis.Kontak(unit, sp.GetGameFrame())
            elseif attackerTeam == tim and attackerID and not sp.AreTeamsAllied(pemilik, tim) then
                garis.Kontak(attackerID, sp.GetGameFrame())
            end
        end
        if pemilik ~= tim or not attackerTeam or sp.AreTeamsAllied(attackerTeam, tim) then return end
        -- Insinyur ditembak (keputusan user 2026-11-26): yang sedang membangun tetap membangun; yang diam atau berjalan
        -- kabur ±300 elmo menjauhi penembak, condong ke markas, lalu tidak diberi tugas baru selama 8 detik.
        if def == insinyur and aktif and not sp.GetUnitIsBuilding(unit) then
            local f = sp.GetGameFrame()
            if not kabur[unit] or f - kabur[unit] > 2 * Game.gameSpeed then
                local x, _, z = sp.GetUnitPosition(unit)
                local ax, az = bx - x, bz - z
                local pa = math.max(1, math.sqrt(ax * ax + az * az))
                ax, az = ax / pa, az / pa
                local jx, jz = ax, az
                local px, _, pz
                if attackerID and sp.ValidUnitID(attackerID) then px, _, pz = sp.GetUnitPosition(attackerID) end
                if px then
                    local dx, dz = x - px, z - pz
                    local p = math.max(1, math.sqrt(dx * dx + dz * dz))
                    jx, jz = dx / p * .6 + ax * .4, dz / p * .6 + az * .4
                    local pj = math.max(.01, math.sqrt(jx * jx + jz * jz))
                    jx, jz = jx / pj, jz / pj
                end
                local tx = math.max(64, math.min(Game.mapSizeX - 64, x + jx * 300))
                local tz = math.max(64, math.min(Game.mapSizeZ - 64, z + jz * 300))
                sp.GiveOrderToUnit(unit, CMD.MOVE, {tx, sp.GetGroundHeight(tx, tz), tz}, 0)
                kabur[unit] = f
            end
        end
        if UnitDefs[def].speed == 0 then
            local x, _, z = sp.GetUnitPosition(unit)
            serangan = {x = x, z = z, frame = sp.GetGameFrame()}
            if def == ekstraktor then ladangDiserang[unit] = serangan end
        end
    end

    local function GameFrame(frame)
        if not aktif or frame == 0 or (frame + offset) % interval ~= 0 or sp.IsGameOver()
            or sp.GetGameRulesParam("deathmatch_pemenang") ~= -1 then return end
        local pabrikJadi = unitJadi(pabrik)
        if opsi.ekonomi == "1" then
            local robotJadi = unitJadi(pabrikRobot)
            urusEkonomi(pabrikJadi, robotJadi)
            for _, bangunan in ipairs(robotJadi) do pabrikJadi[#pabrikJadi + 1] = bangunan end
        end
        if otak then
            otak.Amati(frame)
            if garis and frame % (2 * Game.gameSpeed) < interval then garis.Amati(frame) end
            if frame % (60 * Game.gameSpeed) < interval then
                sp.Echo(string.format("AI KEADAAN tim=%d t=%d %s", tim, frame / Game.gameSpeed, otak.Laporan()))
            end
        end
        urusPasukan(pabrikJadi, frame)
    end
    return {GameStart = GameStart, UnitFinished = UnitFinished, UnitDestroyed = UnitDestroyed,
        UnitDamaged = UnitDamaged, GameFrame = GameFrame}
end

-- Satu pengendali per tim di skenario. Rencana tulisan tangan dipakai bila ada untuk tim itu; tim lain memakai
-- rencana bawaan. Pengendali hanya aktif untuk tim yang dikendalikan AI.
local rencanaTim = {}
if aturan.lawan then
    for _, data in ipairs(aturan.lawan.tim and {aturan.lawan} or aturan.lawan) do rencanaTim[data.tim] = data end
end
local pengendali = {}
for i in ipairs(aturan.awal) do
    pengendali[#pengendali + 1] = buatPengendali(i - 1, rencanaTim[i - 1])
end

for _, nama in ipairs({"GameStart", "UnitFinished", "UnitDestroyed", "GameFrame"}) do
    gadget[nama] = function(_, ...)
        if nama == "UnitDestroyed" then ekspansi.hapus(...) end
        for _, ai in ipairs(pengendali) do ai[nama](...) end
    end
end
function gadget:UnitDamaged(unit, def, pemilik, damage, _, _, _, attackerID, attackerDef, attackerTeam)
    for _, ai in ipairs(pengendali) do ai.UnitDamaged(unit, def, pemilik, attackerTeam, damage, attackerDef, attackerID) end
end
