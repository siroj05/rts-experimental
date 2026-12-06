local hud = {}
local sp = Spring
local minArtileri = VFS.Include("gamedata/lontar.lua").jarakMin
local elmoPerMeter = 8
-- Tema gelap mengikuti HUD Sanctuary: Shattered Sun (✅ user 2026-12-03: "terapkan semuanya", setelah riset warna dari
-- screenshot resmi Steam v0.0.54): panel hampir hitam semi-transparan, teks putih kebiruan, aksen biru, Energy
-- biru-putih, Iron tembaga. Riwayat: tema putih–biru langit (Codex, pagi 2026-12-03) lalu kontras dinaikkan.
local warna = {
    bingkai = {0.20, 0.23, 0.26, 1},
    garis = {0.24, 0.28, 0.32, 1},
    panel = {0.05, 0.06, 0.07, 0.88},
    lapis = {0.10, 0.12, 0.14, 1},
    sorot = {0.12, 0.31, 0.48, 1},
    cekung = {0.16, 0.19, 0.22, 1},
    tinta = {0.90, 0.90, 0.93, 1},
    redup = {0.55, 0.61, 0.66, 1},
    aksen = {0.24, 0.56, 0.84, 1},
    sehat = {0.30, 0.78, 0.48, 1},
    besi = {0.80, 0.56, 0.32, 1},
    energi = {0.50, 0.74, 0.95, 1},
    merah = {0.92, 0.30, 0.26, 1},
    ikonBesi = {0.78, 0.50, 0.26, 1},
    ikonBesiAtas = {0.95, 0.72, 0.45, 1},
    ikonEnergi = {0.50, 0.76, 0.98, 1},
}
-- Warna tombol perintah per kategori (kode warna seperti grid perintah Sanctuary).
local warnaKategori = {
    gerak = {0.03, 0.44, 0.31, 1},
    serang = {0.56, 0.07, 0.08, 1},
    sikap = {0.13, 0.40, 0.66, 1},
    antre = {0.55, 0.39, 0.20, 1},
}
local peran = {
    medium_tank = "Frontline tank", robot_insinyur = "Construction unit",
    tank_ringan = "Fast raider", medium_tank_destroyer = "Anti-tank",
    pengintai = "Reconnaissance", artileri_ringan = "Indirect fire", medium_artileri = "Siege barrage",
    medium_artileri_f2 = "Mobile area artillery",
    robot_infanteri = "Burst-fire infantry", robot_roket = "Anti-armor infantry",
    inti_komando = "Headquarters", pabrik_kendaraan = "Vehicle production",
    pabrik_robot = "Robot production",
    ekstraktor_besi = "Iron production", pompa_minyak = "Energy generation",
    konverter_besi = "Energy to iron",
    radar = "Early warning", menara_pertahanan = "Ground defense",
}
-- Nama tipe kendaraan bernuansa militer Jerman (🟡 usulan Claude 2026-11-26, fiktif: bukan nama kendaraan sejarah
-- yang terkenal dan tanpa istilah yang lekat dengan Nazi). Judul kartu produksi = julukan; info hover = nama lengkap.
local sandi = {
    pengintai = {"Elster", "Spähwagen \"Elster\""},
    tank_ringan = {"Dachs", "Leichter Kampfwagen \"Dachs\""},
    medium_tank = {"Keiler", "Kampfwagen \"Keiler\""},
    medium_tank_destroyer = {"Habicht", "Jagdwagen \"Habicht\""},
    artileri_ringan = {"Donner", "Feldhaubitze \"Donner\""},
    medium_artileri = {"Gewitter", "Mittlere Feldhaubitze \"Gewitter\""},
}
local idArmor, namaArmor = Game.armorTypes or {}, {}
for nama, id in pairs(idArmor) do namaArmor[id] = nama end

local order = {
    {CMD.MOVE, "Move", "Click a destination."},
    {CMD.ATTACK, "Attack", "Choose a target. Shortcut A."},
    {CMD.FIGHT, "Attack Move", "Move while engaging enemies."},
    {CMD.PATROL, "Patrol", "Choose a patrol point."},
    {CMD.GUARD, "Guard", "Choose a unit to guard."},
    {CMD.REPAIR, "Repair", "Choose a damaged unit."},
    {CMD.RECLAIM, "Reclaim", "Choose an object to reclaim."},
    {CMD.STOP, "Stop", "Clear current orders."},
    {CMD.WAIT, "Wait", "Pause or resume orders."},
    {CMD.ONOFF, "Power", "Turn the building on or off.", {"Off", "On"}},
    {CMD.FIRE_STATE, "Fire Stance", "Set when the unit fires.", {"Hold Fire", "Return Fire", "Fire at Will"}},
    {CMD.MOVE_STATE, "Move Stance", "Set how freely the unit moves.", {"Hold", "Maneuver", "Roam"}},
    {CMD.REPEAT, "Repeat", "Repeat queued orders.", {"Off", "On"}},
}

local layout, data, pilihan, aktivitas, kekurangan, rally
local unitTerpilih, deskripsiPerintah = {}, {}
local tab = "perintah"
local gulir, gulirMaks = 0, 0 -- baris grid bangun yang digulir
local targetPabrik, progresTerakhir, frameGerak
local pesan, waktuPesan
local aksi = {}
local waktuCek = 0
local lebarLama, tinggiLama
local aktif = false
local mulaiUlang, kembaliMenu

local S = 1 -- skala layar / 1280x720, diisi hud.Draw
local function px(v) return math.floor(v * S + .5) end

local fontIsi = gl.LoadFont("LuaUI/fonts/Barlow-Medium.ttf", 64, 0, 0)
local fontJudul = gl.LoadFont("LuaUI/fonts/BarlowCondensed-Bold.ttf", 64, 0, 0)

local function isi(c)
    gl.Color(c[1], c[2], c[3], c[4] or 1)
end

local function kotak(x, y, w, h, c)
    isi(c)
    local x0, y0 = px(x), px(y)
    gl.Rect(x0, y0, math.max(x0 + 1, px(x + w)), math.max(y0 + 1, px(y + h)))
end

local function panel(r)
    kotak(r.x, r.y - 2, r.w, r.h, {0, 0, 0, .20})
    kotak(r.x, r.y, r.w, r.h, warna.bingkai)
    kotak(r.x + 1, r.y + 1, r.w - 2, r.h - 2, warna.panel)
    kotak(r.x + 1, r.y + r.h - 3, r.w - 2, 2, warna.aksen)
end

local function lebarTeks(s, size, judul)
    local f = judul and fontJudul or fontIsi
    return (f and f:GetTextWidth(s) or gl.GetTextWidth(s)) * size
end

-- Teks tidak lagi dikecilkan otomatis (ukuran judul kartu dulu berbeda-beda); kepanjangan dipotong dengan "…".
local function teks(s, x, y, size, c, align, max, judul)
    s = tostring(s)
    if max and lebarTeks(s, size, judul) > max then
        size = math.max(size * .85, max / math.max(.1, lebarTeks(s, 1, judul)))
    end
    if max and lebarTeks(s, size, judul) > max then
        while #s > 1 and lebarTeks(s .. "…", size, judul) > max do s = s:sub(1, -2) end
        s = s:gsub("%s+$", "") .. "…"
    end
    local f = judul and fontJudul or fontIsi
    local c2 = c or warna.tinta
    if f then
        f:SetTextColor(c2[1], c2[2], c2[3], c2[4] or 1)
        f:Print(s, px(x), px(y), size * S, align or "")
    else
        isi(c2)
        gl.Text(s, px(x), px(y), size * S, align or "")
    end
end

local function judul(s, x, y, size, c, align, max)
    teks(s, x, y, size, c, align, max, true)
end

local function bar(x, y, w, h, nilai, c)
    kotak(x, y, w, h, warna.cekung)
    local n = math.min(1, math.max(0, nilai))
    if n > 0 then kotak(x, y, w * n, h, c) end
end

local function angka(value)
    local s = tostring(math.floor(value + 0.5))
    return (s:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", ""))
end

local function ringkas(value)
    if value >= 1000 then return (string.format("%.1fk", value / 1000):gsub("%.0k", "k")) end
    return tostring(math.floor(value + .5))
end

local function laju(value)
    return string.format("%+.1f/s", value)
end

local function dalam(r, x, y)
    return x >= r.x and x <= r.x + r.w and y >= r.y and y <= r.y + r.h
end

local function tambahAksi(x, y, w, h, fungsi, petunjuk, def)
    aksi[#aksi + 1] = {x = x, y = y, w = w, h = h, fungsi = fungsi, petunjuk = petunjuk, def = def}
end

local KOLOM = 176 -- lebar kolom kiri (panel unit, sama dengan minimap)
local M = 0 -- jarak tepi jendela (satuan layar 1280 × 720); 0 = panel menempel ke tepi
local function panelPos(lebar, tinggi)
    if lebar == lebarLama and tinggi == tinggiLama then return end
    lebarLama, tinggiLama = lebar, tinggi
    local skala = math.min(lebar / 1280, tinggi / 720, 2.5)
    local w, h = lebar / skala, tinggi / skala
    local ukuranPeta = 156
    local petaW = ukuranPeta * math.min(1, Game.mapSizeX / Game.mapSizeZ)
    local petaH = ukuranPeta * math.min(1, Game.mapSizeZ / Game.mapSizeX)
    layout = {
        skala = skala,
        -- Panel menempel ke tepi jendela dan satu sama lain (✅ user 2026-12-03: "maksud gua jangan dikasih jarak
        -- dengan tepi nya, dibuat menempel semua").
        -- Semua panel unit ada di kolom kiri bawah selebar minimap; tidak ada panel tengah (acuan Sanctuary).
        w = w, h = h,
        -- Sumber daya dan skor ringkas (✅ user 2026-12-03: "hud yang tengah ... terlalu gede, mineral dibuat kolom
        -- atas bawah dengan iconnya, dibuat kecil kecilan aja").
        sumber = {x = w - M - 204, y = h - M - 50, w = 204, h = 50},
        panelPeta = {x = M, y = h - M - 188, w = 176, h = 188},
        pertandingan = {x = (w - 300) / 2, y = h - M - 42, w = 300, h = 42},
        peta = {x = M + 10 + (ukuranPeta - petaW) / 2, y = h - M - 178 + (ukuranPeta - petaH) / 2,
            w = petaW, h = petaH},
    }
    local m = layout.peta
    gl.ConfigMiniMap(math.floor(m.x * skala), math.floor(m.y * skala),
        math.floor(m.w * skala), math.floor(m.h * skala))
end

function hud.Initialize(restart, back)
    aktif = true
    mulaiUlang = restart
    kembaliMenu = back
    sp.SendCommands({"resbar 0", "tooltip 0", "clock 0", "console 0", "info 0", "minimap min 0", "minimap max 0",
        "endgraph 0"})
    sp.SetDrawSelectionInfo(false)
    gl.SlaveMiniMap(true)
    hud.Update()
end

function hud.Shutdown()
    gl.SlaveMiniMap(false)
    sp.SetDrawSelectionInfo(true)
end

function hud.Pesan(teksPesan)
    pesan, waktuPesan = teksPesan, sp.GetTimer()
end

function hud.AttackFeedback(params, options)
    if options and options.shift then return end
    local tx, tz
    if #params >= 3 then
        tx, tz = params[1], params[3]
    elseif #params == 1 and sp.ValidUnitID(params[1]) then
        local x, _, z = sp.GetUnitPosition(params[1])
        tx, tz = x, z
    end
    if not tx then return end
    local dipilih = sp.GetSelectedUnits()
    for _, id in ipairs(dipilih) do
        local def = UnitDefs[sp.GetUnitDefID(id)]
        if def and ((def.customParams.dasar or def.name) == "artileri_ringan" or def.customParams.lontar == "1") then
            local x, _, z = sp.GetUnitPosition(id)
            if x and (tx - x)^2 + (tz - z)^2 < minArtileri^2 then
                local teks = #dipilih == 1 and "Target is inside artillery minimum range (%d m)."
                    or "Artillery in this group needs at least %d m to fire."
                hud.Pesan(teks:format(minArtileri / elmoPerMeter))
                return
            end
        end
    end
end

local function batasSenjata(def)
    local lontar = (def.customParams.dasar or def.name) == "artileri_ringan" or def.customParams.lontar == "1"
    local jarak, jarakMin = 0, lontar and minArtileri or 0
    for _, slot in ipairs(def.weapons) do
        local weapon = WeaponDefs[slot.weaponDef]
        jarak = math.max(jarak, weapon.range)
        jarakMin = math.max(jarakMin, tonumber(weapon.customParams.jarak_min) or 0)
    end
    return jarak, jarakMin
end

-- Cakram di tanah (cincin konsentris mengikuti tinggi tanah) untuk masker stencil dan isi tipis.
local CINCIN, RUAS = 5, 48
local sinR, cosR = {}, {}
for i = 0, RUAS do sinR[i], cosR[i] = math.sin(i / RUAS * 2 * math.pi), math.cos(i / RUAS * 2 * math.pi) end
local function cakram(x, z, r)
    local dalam = {}
    for i = 0, RUAS do dalam[i] = {x, sp.GetGroundHeight(x, z) + 4, z} end
    for k = 1, CINCIN do
        local rr = r * k / CINCIN
        local luar = {}
        for i = 0, RUAS do
            local px, pz = x + cosR[i] * rr, z + sinR[i] * rr
            luar[i] = {px, sp.GetGroundHeight(px, pz) + 4, pz}
        end
        gl.BeginEnd(GL.TRIANGLE_STRIP, function()
            for i = 0, RUAS do
                gl.Vertex(dalam[i][1], dalam[i][2], dalam[i][3])
                gl.Vertex(luar[i][1], luar[i][2], luar[i][3])
            end
        end)
        dalam = luar
    end
end

-- Jangkauan unit terpilih digabung seperti genre RTS sejenis: satu garis luar gabungan + isi tipis, busur di dalam
-- jangkauan unit lain disembunyikan (2026-11-26, ditulis sendiri dengan stencil):
-- 1. Cakram tiap unit (radius dikurangi sedikit) ditulis ke stencil, warna mati.
-- 2. Garis lingkaran penuh hanya digambar di luar stencil -> busur dalam hilang, garis luar tetap.
-- 3. Isi tipis sekali per piksel (stencil EQUAL lalu ZERO) supaya tumpukan tidak makin pekat.
-- Jarak minimum artileri tetap lingkaran merah terpisah.
function hud.DrawWeaponRanges()
    local daftar = {}
    for _, id in ipairs(unitTerpilih) do
        local defID = sp.GetUnitDefID(id)
        if defID then
            local maksimum, minimum = batasSenjata(UnitDefs[defID])
            if maksimum > 0 then
                local x, y, z = sp.GetUnitViewPosition(id)
                if x then daftar[#daftar + 1] = {x, y, z, maksimum, minimum} end
            end
        end
    end
    if #daftar == 0 then return end
    local susut = 6
    gl.Clear(GL.STENCIL_BUFFER_BIT, 0)
    gl.StencilTest(true)
    gl.StencilMask(1)
    -- 1. Masker
    gl.DepthTest(false)
    gl.ColorMask(false, false, false, false)
    gl.StencilFunc(GL.ALWAYS, 1, 1)
    gl.StencilOp(GL.KEEP, GL.KEEP, GL.REPLACE)
    for _, d in ipairs(daftar) do cakram(d[1], d[3], d[4] - susut) end
    gl.ColorMask(true, true, true, true)
    -- 2. Garis luar gabungan
    gl.StencilFunc(GL.NOTEQUAL, 1, 1)
    gl.StencilOp(GL.KEEP, GL.KEEP, GL.KEEP)
    gl.LineWidth(2.2)
    gl.Color(.48, .86, 1, .85)
    for _, d in ipairs(daftar) do gl.DrawGroundCircle(d[1], d[2], d[3], d[4], 128) end
    -- 3. Isi tipis
    gl.StencilFunc(GL.EQUAL, 1, 1)
    gl.StencilOp(GL.KEEP, GL.KEEP, GL.ZERO)
    gl.Color(.48, .86, 1, .07)
    for _, d in ipairs(daftar) do cakram(d[1], d[3], d[4] - susut) end
    gl.StencilTest(false)
    gl.LineWidth(1.6)
    gl.Color(1, .19, .14, .95)
    for _, d in ipairs(daftar) do
        if d[5] > 0 then gl.DrawGroundCircle(d[1], d[2], d[3], d[5], 96) end
    end
    gl.LineWidth(1)
end

local function rentangSenjata(def)
    local jarak, jarakMin = batasSenjata(def)
    if jarak == 0 then return end
    if jarakMin > 0 then
        return string.format("Range %d–%d m", jarakMin / elmoPerMeter, jarak / elmoPerMeter)
    end
    return string.format("Range %d m", jarak / elmoPerMeter)
end

local function bacasumber(tim, resource)
    local stok, _, pull, masuk, keluar = sp.GetTeamResources(tim, resource)
    return {stok = stok or 0, net = (masuk or 0) - (keluar or 0), masuk = masuk or 0, keluar = keluar or 0,
        perlu = math.max(0, (pull or 0) - (masuk or 0))}
end

local function bacaAktivitas(unit, inBuild, frame)
    local target = unit and (inBuild and unit or sp.GetUnitIsBuilding(unit))
    if not target then
        targetPabrik, aktivitas, kekurangan = nil, nil, nil
        return
    end
    local def = UnitDefs[sp.GetUnitDefID(target)]
    local _, _, _, _, progres = sp.GetUnitHealth(target)
    if not def or not progres or progres >= 1 then
        targetPabrik, aktivitas, kekurangan = nil, nil, nil
        return
    end
    if target ~= targetPabrik or progresTerakhir ~= progres then
        frameGerak = frame
    end
    targetPabrik, progresTerakhir = target, progres
    aktivitas = {nama = def.humanName, progres = progres, sendiri = inBuild, defId = def.id}
    kekurangan = nil
    if not inBuild then
        local m, e = data.besi, data.energi
        local kurangBesi = def.metalCost > 0 and m.perlu > .05 and m.stok < math.max(1, m.perlu * .5)
        local kurangEnergi = def.energyCost > 0 and e.perlu > .05 and e.stok < math.max(1, e.perlu * .5)
        if kurangBesi or kurangEnergi then
            local bahan = kurangBesi and (kurangEnergi and "iron and energy" or "iron") or "energy"
            local status = frame - frameGerak >= .7 * Game.gameSpeed and "Waiting for " or "Low "
            kekurangan = status .. bahan
        end
    end
end

function hud.LayoutCommands(perintah)
    -- Recoil menyediakan daftar perintah baru bersamaan dengan pilihan yang melahirkannya.
    unitTerpilih = sp.GetSelectedUnits()
    deskripsiPerintah = perintah
    waktuCek = 0
    if aktif then hud.Update() end
end

function hud.Update()
    local t = sp.GetTimer()
    if waktuCek ~= 0 and sp.DiffTimers(t, waktuCek) < .10 then return end
    waktuCek = t
    local unit = unitTerpilih
    local pertama = unit[1]
    local tim = sp.GetMyTeamID()
    data = {unit = pertama, jumlah = #unit, hp = 0, maks = 0, jenis = {}, perintah = {},
        bangun = {}, antrean = {}, besi = bacasumber(tim, "metal"), energi = bacasumber(tim, "energy")}
    for _, id in ipairs(unit) do
        local defID = sp.GetUnitDefID(id)
        local hp, maks = sp.GetUnitHealth(id)
        if defID and hp then
            data.jenis[defID] = (data.jenis[defID] or 0) + 1
            data.hp, data.maks = data.hp + hp, data.maks + maks
        end
    end
    rally = nil
    if pertama and #unit == 1 then
        data.def = UnitDefs[sp.GetUnitDefID(pertama)]
        if data.def and data.def.isFactory and sp.GetUnitTeam(pertama) == tim then
            local cmd, _, _, x, y, z = sp.GetUnitCurrentCommand(pertama, -1)
            if x and y and z and (cmd == CMD.MOVE or cmd == CMD.PATROL or cmd == CMD.FIGHT) then
                rally = {x, y, z}
            end
        end
        for _, kelompok in pairs(sp.GetFactoryCounts(pertama) or {}) do
            if type(kelompok) == "table" then
                for id, jumlah in pairs(kelompok) do
                    data.antrean[id] = (data.antrean[id] or 0) + jumlah
                end
            end
        end
    end
    local descs = {}
    for _, desc in ipairs(deskripsiPerintah) do
        descs[desc.id] = desc
        if desc.id < 0 and UnitDefs[-desc.id] then
            local def = UnitDefs[-desc.id]
            data.bangun[#data.bangun + 1] = {id = desc.id, def = def, desc = desc}
            data.pabrik = data.pabrik or desc.type == CMDTYPE.ICON
        end
    end
    for _, item in ipairs(order) do
        local desc = descs[item[1]]
        if desc then
            local state = item[4] and item[4][(tonumber(desc.params[1]) or 0) + 1]
            local aturRally = data.def and data.def.isFactory and item[1] == CMD.MOVE
            local nama = aturRally and "Rally Point" or item[2]
            local info = aturRally and "Choose where new units will move." or item[3]
            data.perintah[#data.perintah + 1] = {id = item[1], nama = nama, info = info, state = state, desc = desc,
                indeks = item[4] and (tonumber(desc.params[1]) or 0) + 1, jumlahState = item[4] and #item[4]}
        end
    end
    if pilihan ~= pertama or (#data.bangun == 0 and tab == "bangun") then
        pilihan = pertama
        tab = "perintah"
        gulir = 0
    end
    bacaAktivitas(#unit == 1 and pertama, data.def and sp.GetUnitIsBeingBuilt(pertama), sp.GetGameFrame())
end

function hud.DrawRally()
    if not rally or sp.IsGUIHidden() then return end
    local x, y, z = rally[1], rally[2], rally[3]
    isi(warna.aksen)
    gl.DrawGroundCircle(x, y + 3, z, 15, 4)
    gl.BeginEnd(GL.LINES, function()
        gl.Vertex(x, y + 3, z)
        gl.Vertex(x, y + 34, z)
        gl.Vertex(x, y + 34, z)
        gl.Vertex(x + 15, y + 28, z)
        gl.Vertex(x + 15, y + 28, z)
        gl.Vertex(x, y + 21, z)
    end)
end

local jalurPotret = {}
local function potret(def, x, y, side)
    if not def then return end
    local path = jalurPotret[def.id]
    if path == nil then
        local file = "LuaUI/potret/" .. def.name:gsub("_", "-") .. ".png"
        path = VFS.FileExists(file) and file or false
        jalurPotret[def.id] = path
    end
    if not path then return end
    gl.Color(1, 1, 1, 1)
    gl.Texture(path)
    gl.TexRect(px(x), px(y), px(x + side), px(y + side))
    gl.Texture(false)
end

-- Simbol tipe = ikon strategis zoom jauh (icons/, tools/buat_ikon.py), jadi kartu dan peta memakai bahasa yang sama:
-- Medium Tank persegi + laras, Light Tank berongga, Destroyer segitiga, pengintai chevron, artileri bulat + busur.
local ikonUnit = VFS.Include("gamedata/ikon_unit.lua")
-- Fraksi 2 (gamedata/fraksi2.lua): peran dan simbol mengikuti padanan Fraksi 1. Julukan Jerman (sandi) khusus
-- Fraksi 1, jadi kartu Fraksi 2 memakai nama Inggris.
for _, ud in pairs(UnitDefs) do
    local dasar = ud.customParams.dasar
    if dasar then
        peran[ud.name] = peran[ud.name] or peran[dasar]
        ikonUnit[ud.name] = ikonUnit[ud.name] or ikonUnit[dasar]
    end
end
peran.heavy_tank, ikonUnit.heavy_tank = "Assault tank", "tank"
peran.heavy_tank_f2, ikonUnit.heavy_tank_f2 = "Assault tank", "tank"
local function simbol(def, x, y, side, c)
    local nama = def and ikonUnit[def.name]
    if not nama then return end
    isi(c or warna.tinta)
    gl.Texture("icons/" .. nama .. ".png")
    gl.TexRect(px(x), px(y), px(x + side), px(y + side))
    gl.Texture(false)
end

local function pilihTipe(id)
    local daftar = {}
    for _, u in ipairs(sp.GetSelectedUnits()) do
        if sp.GetUnitDefID(u) == id then daftar[#daftar + 1] = u end
    end
    sp.SelectUnitArray(daftar)
    waktuCek = 0
end

local function gambarPilihan(r, mx, my)
    panel(r)
    local x, y = r.x + 10, r.y
    local def, jumlah = data.def, data.jumlah
    if def then
        kotak(x, y + 10, 58, 58, warna.bingkai)
        kotak(x + 1, y + 11, 56, 56, warna.lapis)
        potret(def, x + 2, y + 12, 54)
        local tx, lebar = x + 66, r.w - 86
        judul(def.humanName, tx, y + r.h - 24, 15, nil, nil, lebar)
        teks(peran[def.name] or peran[def.customParams.dasar] or "", tx, y + r.h - 38, 10.5, warna.redup, nil, lebar)
        if aktivitas and aktivitas.sendiri then
            teks(string.format("Building %d%%", aktivitas.progres * 100), tx, y + 30, 10.5, warna.tinta, nil, lebar)
            bar(tx, y + 22, lebar, 4, aktivitas.progres, warna.aksen)
        else
            teks(angka(data.hp) .. " / " .. angka(data.maks) .. " HP", tx, y + 30, 10.5, warna.tinta, nil, lebar)
            bar(tx, y + 22, lebar, 4, data.hp / math.max(1, data.maks),
                data.hp < data.maks * 0.35 and warna.merah or warna.sehat)
        end
        local rentang = rentangSenjata(def)
        if rentang then teks(rentang, tx, y + 8, 10, warna.aksen, nil, lebar) end
        return
    end

    judul(jumlah .. " units", x, y + r.h - 24, 15)
    teks(angka(data.hp) .. " / " .. angka(data.maks) .. " HP", x, y + r.h - 38, 10.5, warna.redup)
    bar(x, y + r.h - 46, r.w - 20, 3, data.hp / math.max(1, data.maks), warna.sehat)
    local jenis = {}
    for id in pairs(data.jenis) do jenis[#jenis + 1] = id end
    table.sort(jenis)
    local jarak = math.min(31, (r.w - 20) / #jenis)
    for i, id in ipairs(jenis) do
        local bx = x + (i - 1) * jarak
        local item = {x = bx, y = y + 8, w = jarak - 3, h = 36}
        kotak(bx, item.y, item.w, item.h, dalam(item, mx, my) and warna.sorot or warna.lapis)
        potret(UnitDefs[id], bx + 1, item.y + 8, item.w - 2)
        teks(tostring(data.jenis[id]), bx + item.w - 3, item.y + 2, 9.5, nil, "r")
        local def = UnitDefs[id]
        local rentang = rentangSenjata(def)
        local detail = def.humanName .. (rentang and (" · " .. rentang) or "")
        tambahAksi(bx, item.y, item.w, item.h, function() pilihTipe(id) end, detail)
    end
end

local function klikPerintah(item, button)
    local index = sp.GetCmdDescIndex(item.id)
    if not index or item.desc.disabled then return end
    if button == 3 and not (item.def and data.pabrik) then return end
    local alt, ctrl, meta, shift = sp.GetModKeyState()
    sp.SetActiveCommand(index, button, button == 1, button == 3, alt, ctrl, meta, shift)
    waktuCek = 0
end

local function lingkaran(cx, cy, r, c)
    isi(c)
    gl.BeginEnd(GL.TRIANGLE_FAN, function()
        gl.Vertex(px(cx), px(cy))
        for i = 0, 32 do
            local a = i / 32 * 2 * math.pi
            gl.Vertex(px(cx + math.cos(a) * r), px(cy + math.sin(a) * r))
        end
    end)
end

local function terang(c, k)
    return {c[1] + (1 - c[1]) * k, c[2] + (1 - c[2]) * k, c[3] + (1 - c[3]) * k, 1}
end

-- Tombol bulat berikon (ikon dari tools/buat_ikon_perintah.py), seperti grid perintah Sanctuary.
local function tombolBulat(cx, cy, r, ikon, dasar, sorot, cincin, mati)
    if cincin then lingkaran(cx, cy, r + 2, cincin) end
    lingkaran(cx, cy, r, mati and warna.cekung or (sorot and terang(dasar, .25) or dasar))
    isi(mati and warna.redup or {1, 1, 1, 1})
    gl.Texture("LuaUI/ikon_perintah/" .. ikon .. ".png")
    local s = r * 1.15
    gl.TexRect(px(cx - s / 2), px(cy - s / 2), px(cx + s / 2), px(cy + s / 2))
    gl.Texture(false)
end

local ikonPerintah = {
    [CMD.MOVE] = "move", [CMD.ATTACK] = "attack", [CMD.FIGHT] = "fight", [CMD.PATROL] = "patrol",
    [CMD.GUARD] = "guard", [CMD.REPAIR] = "repair", [CMD.RECLAIM] = "reclaim", [CMD.STOP] = "stop",
    [CMD.WAIT] = "wait", [CMD.ONOFF] = "onoff", [CMD.FIRE_STATE] = "fire_state", [CMD.MOVE_STATE] = "move_state",
    [CMD.REPEAT] = "repeat",
}
local kategoriPerintah = {
    [CMD.MOVE] = "gerak", [CMD.FIGHT] = "gerak", [CMD.PATROL] = "gerak", [CMD.GUARD] = "gerak",
    [CMD.ATTACK] = "serang", [CMD.FIRE_STATE] = "sikap", [CMD.MOVE_STATE] = "sikap", [CMD.ONOFF] = "sikap",
}

-- Grid bangun ala BAR (✅ user 2026-12-03: "gaperlu pake nama sama harga, gaperlu pake card juga, langsung foto2
-- bergrid list unit, kalau banyak bisa scroll kebawah, setiap mouse hover dikasih tau harganya", lalu "dibuat 3 baris
-- kekanan maksimal, trus bisa scroll kebawah, hud selection vehicle factorynya hapus aja, langsung aja diisi list unit
-- trus atasnya label vehicle factory"). Nama unit terpilih + potret 3 kolom, 2 baris terlihat. Nama dan harga
-- muncul sebagai petunjuk saat hover, info lengkap tetap muncul setelah 1 detik.
local function gambarDaftarBangun(r, mx, my)
    panel(r)
    local list = data.bangun
    local _, cmdAktif = sp.GetActiveCommand()
    local kolom, celah, lebarGulir = 3, 4, 6
    local x = r.x + 10
    local w = r.w - 20
    local sisi = math.floor((w - lebarGulir - (kolom - 1) * celah) / kolom)
    local nama = data.def and data.def.humanName or (data.jumlah .. " units")
    local atas = r.y + r.h
    -- Pabrik tanpa panel perintah (✅ user 2026-12-03: "iya sembunyiin aja"): Repeat dan Wait jadi tombol bulat kecil
    -- di kepala panel; rally tetap lewat klik kanan tanah, stance memakai bawaan.
    local kananTombol = x + w
    if data.pabrik then
        for _, id in ipairs({CMD.REPEAT, CMD.WAIT}) do
            for _, item in ipairs(data.perintah) do
                if item.id == id then
                    local rad = 9
                    local cx, cy = kananTombol - rad, atas - 17
                    local area = {x = cx - rad, y = cy - rad, w = 2 * rad, h = 2 * rad}
                    kananTombol = area.x - 5
                    local nyala = item.state == "On"
                    tombolBulat(cx, cy, rad, ikonPerintah[id], warnaKategori.antre, dalam(area, mx, my),
                        nyala and warna.aksen or nil)
                    local bantuan = id == CMD.REPEAT and ("Repeat " .. (nyala and "on" or "off") .. ": loop the production queue")
                        or "Wait: pause or resume production"
                    tambahAksi(area.x, area.y, area.w, area.h, function(button) klikPerintah(item, button) end, bantuan)
                end
            end
        end
    end
    judul(nama, x, atas - 22, 15, warna.tinta, nil, kananTombol - x - 4)
    local total = 0
    for _, jumlah in pairs(data.antrean) do total = total + jumlah end
    local status = kekurangan
        or (aktivitas and not aktivitas.sendiri and (aktivitas.nama .. string.format(" %d%%", aktivitas.progres * 100)))
        or (data.pabrik and "Idle" or "Build")
    if total > 0 then status = status .. " · Queue " .. total end
    teks(status, x, atas - 36, 10, kekurangan and warna.merah or warna.redup, nil, w)
    local area = {x = x, y = r.y + 8, w = w, h = r.h - 50}
    local tampil = math.max(1, math.floor((area.h + celah) / (sisi + celah)))
    gulirMaks = math.max(0, math.ceil(#list / kolom) - tampil)
    gulir = math.max(0, math.min(gulir, gulirMaks))
    layout.grid = area
    for i, item in ipairs(list) do
        local baris = math.floor((i - 1) / kolom) - gulir
        if baris >= 0 and baris < tampil then
            local def = item.def
            local bx = x + ((i - 1) % kolom) * (sisi + celah)
            local by = area.y + area.h - sisi - baris * (sisi + celah)
            local rBtn = {x = bx, y = by, w = sisi, h = sisi}
            local sorot = dalam(rBtn, mx, my)
            local dipilih = cmdAktif == item.id
            kotak(bx, by, sisi, sisi, (sorot or dipilih) and warna.aksen or warna.bingkai)
            kotak(bx + 1, by + 1, sisi - 2, sisi - 2, item.desc.disabled and warna.cekung or warna.lapis)
            potret(def, bx + 2, by + 2, sisi - 4)
            if item.desc.disabled then kotak(bx + 1, by + 1, sisi - 2, sisi - 2, {0, 0, 0, .55}) end
            if sorot or dipilih then kotak(bx + 1, by + 1, sisi - 2, 2, warna.aksen) end
            if aktivitas and not aktivitas.sendiri and def and aktivitas.defId == def.id then
                bar(bx + 3, by + 3, sisi - 6, 3, aktivitas.progres, kekurangan and warna.merah or warna.aksen)
            end
            local count = data.antrean[-item.id]
            if count and count > 0 then
                local label = tostring(count)
                local countW = math.max(15, lebarTeks(label, 10) + 6)
                kotak(bx + sisi - countW - 2, by + sisi - 16, countW, 14, warna.aksen)
                judul(label, bx + sisi - countW * .5 - 2, by + sisi - 13, 10.5, {1, 1, 1, 1}, "c")
            end
            local namaUnit = def and (sandi[def.name] and sandi[def.name][1] or def.humanName) or item.nama
            local harga = def and (" · " .. angka(def.metalCost) .. " iron · " .. angka(def.energyCost) .. " energy") or ""
            tambahAksi(bx, by, sisi, sisi, function(button) klikPerintah(item, button) end, namaUnit .. harga, def)
        end
    end
    if gulirMaks > 0 then
        local tinggi = area.h * tampil / (tampil + gulirMaks)
        kotak(x + w - 3, area.y, 3, area.h, warna.cekung)
        kotak(x + w - 3, area.y + area.h - tinggi - (area.h - tinggi) * gulir / gulirMaks, 3, tinggi, warna.aksen)
    end
end

function hud.MouseWheel(up)
    if not layout or not layout.grid or not (data and data.unit) then return false end
    local mx, my = sp.GetMouseState()
    if not dalam(layout.grid, mx / layout.skala, my / layout.skala) then return false end
    gulir = math.max(0, math.min(gulirMaks, gulir + (up and -1 or 1)))
    return true
end

-- Grid perintah: tombol bulat berikon 5 kolom tanpa teks; nama, status, dan penjelasan ada di petunjuk hover.
-- Sikap berlapis (Fire/Move Stance) memakai titik status di bawah ikon, sakelar On/Off memakai cincin biru.
local KOLOM_PERINTAH, RAD_PERINTAH, LANGKAH_PERINTAH = 5, 15, 32
local function tinggiPerintah(n)
    return math.ceil(n / KOLOM_PERINTAH) * LANGKAH_PERINTAH + 14
end

local function gambarPerintah(r, mx, my)
    panel(r)
    local _, cmdAktif = sp.GetActiveCommand()
    local rad = RAD_PERINTAH
    for i, item in ipairs(data.perintah) do
        local c, b = (i - 1) % KOLOM_PERINTAH, math.floor((i - 1) / KOLOM_PERINTAH)
        local cx = r.x + 9 + rad + c * LANGKAH_PERINTAH
        local cy = r.y + r.h - 9 - rad - b * LANGKAH_PERINTAH
        local area = {x = cx - rad, y = cy - rad, w = 2 * rad, h = 2 * rad}
        local nyala = item.state == "On"
        local cincin = (cmdAktif == item.id and warna.tinta) or (nyala and warna.aksen) or nil
        tombolBulat(cx, cy, rad, ikonPerintah[item.id] or "stop", warnaKategori[kategoriPerintah[item.id] or "antre"],
            dalam(area, mx, my), cincin, item.desc.disabled)
        if item.indeks and item.jumlahState and item.jumlahState > 2 then
            for k = 1, item.jumlahState do
                lingkaran(cx - (item.jumlahState - 1) * 3 + (k - 1) * 6, cy - rad + 4, 1.7,
                    k <= item.indeks and {1, 1, 1, 1} or {1, 1, 1, .3})
            end
        end
        local petunjuk = item.nama .. (item.state and (": " .. item.state) or "") .. "  ·  " .. item.info
        tambahAksi(area.x, area.y, area.w, area.h, function(button) klikPerintah(item, button) end, petunjuk)
    end
end

local function gambarPesan()
    if not pesan then return end
    if sp.DiffTimers(sp.GetTimer(), waktuPesan) >= 4 then
        pesan = nil
        return
    end
    local w = math.min(layout.w - 2 * KOLOM, lebarTeks(pesan, 13) + 24)
    local x = (layout.w - w) / 2
    panel({x = x, y = 10, w = w, h = 28})
    teks(pesan, x + 12, 19, 13, warna.tinta, nil, w - 24)
end

local function segitiga(titik, c)
    isi(c)
    gl.BeginEnd(GL.TRIANGLES, function()
        for i = 1, #titik, 2 do gl.Vertex(px(titik[i]), px(titik[i + 1])) end
    end)
end

-- Ikon 14 × 14: batang besi (trapesium) dan petir energi.
local function ikonBesi(x, y)
    segitiga({x, y + 2, x + 14, y + 2, x + 11, y + 10, x, y + 2, x + 11, y + 10, x + 3, y + 10}, warna.ikonBesi)
    kotak(x + 3, y + 10, 8, 2, warna.ikonBesiAtas)
end

local function ikonEnergi(x, y)
    segitiga({x + 9, y + 14, x + 2, y + 6, x + 7, y + 6, x + 7, y + 8, x + 12, y + 8, x + 4, y}, warna.ikonEnergi)
end

-- Indikator sumber daya bergaya blok (✅ user 2026-12-03: "punya dia bagus indicator mineralnya", lalu "terapin tapi
-- pakai warna kita saat ini"; acuan indikator Sanctuary: Shattered Sun). Per baris blok rata tanpa bingkai:
-- ikon | pemasukan | pemakaian | stok + segitiga arah saldo (hijau naik, merah turun).
local blokSumber = {
    ikon = {0.05, 0.06, 0.07, 0.92},
    masuk = {0.12, 0.31, 0.48, 0.92},
    keluar = {0.16, 0.19, 0.22, 0.92},
    stok = {0.09, 0.11, 0.13, 0.92},
}
local function gambarStok(d, nama, ikon, x, y)
    local t = 24
    kotak(x, y, 24, t, blokSumber.ikon)
    ikon(x + 5, y + 5)
    kotak(x + 24, y, 46, t, blokSumber.masuk)
    teks(string.format("+%.1f", d.masuk), x + 47, y + 7, 11, warna.tinta, "c", 42)
    kotak(x + 70, y, 46, t, blokSumber.keluar)
    teks(string.format("-%.1f", d.keluar), x + 93, y + 7, 11, warna.redup, "c", 42)
    kotak(x + 116, y, 88, t, blokSumber.stok)
    judul(angka(d.stok), x + 124, y + 5, 15, warna.tinta, nil, 58)
    local cx, cy = x + 193, y + t / 2
    if d.net >= 0 then
        segitiga({cx - 5, cy - 3, cx + 5, cy - 3, cx, cy + 4}, warna.sehat)
    else
        segitiga({cx - 5, cy + 3, cx, cy - 4, cx + 5, cy + 3}, warna.merah)
    end
    tambahAksi(x, y, 204, t, function() end, string.format("%s: +%.1f income · -%.1f usage · net %s · %s in stock",
        nama, d.masuk, d.keluar, laju(d.net), angka(d.stok)))
end

local function gambarSumber(r)
    gambarStok(data.besi, "Iron", ikonBesi, r.x, r.y + 26)
    gambarStok(data.energi, "Energy", ikonEnergi, r.x, r.y)
    kotak(r.x, r.y + 24, r.w, 2, {0.03, 0.04, 0.05, 0.92})
end

local function gambarPeta(r)
    panel(r)
    judul("MAP", r.x + 10, r.y + r.h - 17, 11, warna.redup)
    local m = layout.peta
    kotak(m.x - 1, m.y - 1, m.w + 2, m.h + 2, warna.bingkai)
    kotak(m.x, m.y, m.w, m.h, warna.cekung)
end

local function gambarDeathmatch(r, ekonomi, warnaTim)
    panel(r)
    local x, y, w = r.x, r.y, r.w
    local tengah = x + w * .5
    local detik = math.floor(sp.GetGameFrame() / Game.gameSpeed)
    judul("DEATHMATCH", tengah, y + 23, 12, warna.tinta, "c")
    teks(string.format("%02d:%02d", math.floor(detik / 60), detik % 60), tengah, y + 9, 11, warna.redup, "c")
    for tim = 0, 1 do
        local c = warnaTim[tim]
        local hidup = sp.GetGameRulesParam("deathmatch_sisa_" .. tim) or 0
        local awal = math.max(1, sp.GetGameRulesParam("deathmatch_awal_" .. tim) or 1)
        local kiri = tim == 0 and x + 10 or x + w - 100
        kotak(tim == 0 and x + 1 or x + w - 5, y + 1, 4, r.h - 2, c)
        teks(tim == 0 and "TEAM 1" or "TEAM 2", kiri + 45, y + 26, 10, warna.redup, "c")
        judul(ekonomi and string.format("%d / %d", hidup, awal) or tostring(hidup), kiri + 45, y + 9, 16, warna.tinta, "c")
        bar(kiri, y + 5, 90, 2, math.min(1, hidup / awal), c)
    end
    tambahAksi(x, y, w, r.h, function() end,
        ekonomi and "Destroy every enemy Command Core" or "Eliminate every enemy unit")
end

local function gambarHasil(hasil, ekonomi, w, h, warnaTimHasil)
    layout.hasil = nil
    if not hasil or hasil == -1 then return end
    local x, y = w * .5 - 180, h * .54 - 71
    local r = {x = x, y = y, w = 360, h = 146}
    layout.hasil = r
    panel(r)
    local caption = hasil == -2 and "Match drawn" or (hasil == 0 and "Team 1 wins" or "Team 2 wins")
    local a = sp.GetGameRulesParam("deathmatch_sisa_0") or 0
    local b = sp.GetGameRulesParam("deathmatch_sisa_1") or 0
    if hasil == 0 or hasil == 1 then kotak(x + 1, y + r.h - 5, r.w - 2, 4, warnaTimHasil[hasil]) end
    judul(caption, x + 180, y + 103, 30, warna.tinta, "c")
    local label = ekonomi and "Command Cores left" or "Units left"
    teks(string.format("%s  Team 1 %d  /  %d Team 2", label, a, b), x + 180, y + 77, 15, warna.redup, "c")
    if mulaiUlang then
        local bx = kembaliMenu and x + 23 or x + 111
        kotak(bx, y + 22, 138, 34, warna.sorot)
        teks("Play Again", bx + 69, y + 33, 15, warna.tinta, "c")
        tambahAksi(bx, y + 22, 138, 34, function(button)
            if button == 1 then mulaiUlang() end
        end)
    end
    if kembaliMenu then
        kotak(x + 173, y + 22, 164, 34, warna.lapis)
        teks("Back to Skirmish", x + 255, y + 33, 15, warna.tinta, "c")
        tambahAksi(x + 173, y + 22, 164, 34, function(button)
            if button == 1 then kembaliMenu() end
        end)
    end
end

-- Info kartu produksi (hover 1 detik, keputusan user 2026-11-26): nama, tipe, statistik singkat.
local hoverDef, hoverMulai
local function satu(v) return (string.format("%.1f", v):gsub("%.0$", "")) end
local function dalamKolom(hit)
    local x, y = hit.x + 1, hit.y + 1
    return (layout.kiriAktif and dalam(layout.kiriAktif, x, y)) or (layout.perintahP and dalam(layout.perintahP, x, y))
end

local function infoKartu(def, hit, lebarLayar, tinggiLayar)
    local baris = {}
    local function tambah(kiri, kanan, c) baris[#baris + 1] = {kiri, kanan, c} end
    local armor = namaArmor[def.armorType]
    tambah("HP", angka(def.health))
    tambah("Armor", armor == "berat" and "Heavy" or (armor == "bangunan" and "Structure" or "Light"))
    if def.speed and def.speed > 0 then tambah("Speed", satu(def.speed / elmoPerMeter) .. " m/s") end
    local w = def.weapons[1] and WeaponDefs[def.weapons[1].weaponDef]
    if w then
        local burst = (w.salvoSize or 1) > 1 and (" ×" .. w.salvoSize) or ""
        local ringan = w.damages[idArmor.ringan or 0] or w.damages[0] or 0
        local berat = w.damages[idArmor.berat or 0] or ringan
        local infanteri = idArmor.anti_swarm_infanteri and w.damages[idArmor.anti_swarm_infanteri]
        if infanteri and infanteri > ringan then
            tambah("Damage", string.format("%.2f%s light · %.2f%s heavy", ringan, burst, berat, burst))
            tambah("Vs. infantry", string.format("%.2f", infanteri) .. burst)
        else
            tambah("Damage", angka(ringan) .. burst .. " light · " .. angka(berat) .. burst .. " heavy")
        end
        local bonusEkonomi = tonumber(w.customParams.bonus_ekonomi)
        if bonusEkonomi then
            local struktur = w.damages[idArmor.bangunan or 0] or ringan
            tambah("Vs. economy", satu(struktur * bonusEkonomi) .. burst)
        end
        local reload = string.format("%.2f", w.reload):gsub("0+$", ""):gsub("%.$", "")
        tambah("Reload", reload .. " s")
        local maks, mini = batasSenjata(def)
        tambah("Range", (mini > 0 and (angka(mini / elmoPerMeter) .. "–") or "") .. angka(maks / elmoPerMeter) .. " m")
    end
    tambah("Cost", angka(def.metalCost) .. " iron · " .. angka(def.energyCost) .. " energy")
    tambah("Build time", satu(def.buildTime / 30) .. " s")
    local nama = sandi[def.name] and sandi[def.name][2] or def.humanName
    local w0, h = 236, 52 + #baris * 15
    local x = dalamKolom(hit) and KOLOM + 6 or math.max(8, math.min(hit.x + hit.w / 2 - w0 / 2, lebarLayar - w0 - 8))
    local y = math.max(4, math.min(hit.y + hit.h - h, tinggiLayar - h - 4))
    panel({x = x, y = y, w = w0, h = h})
    kotak(x + 1, y + h - 3, w0 - 2, 2, warna.aksen)
    local geser = ikonUnit[def.name] and 22 or 0
    simbol(def, x + 10, y + h - 25, 18, warna.aksen)
    judul(nama, x + 12 + geser, y + h - 22, 15, warna.tinta, nil, w0 - 24 - geser)
    local tipe = (def.tooltip and def.tooltip ~= "" and def.tooltip ~= def.humanName) and def.tooltip or peran[def.name] or ""
    teks((sandi[def.name] and (def.humanName .. " · ") or "") .. tipe, x + 12, y + h - 38, 10.5,
        warna.redup, nil, w0 - 24)
    kotak(x + 12, y + h - 45, w0 - 24, 1, warna.garis)
    for i, b in ipairs(baris) do
        local by = y + h - 47 - i * 15
        teks(b[1], x + 12, by, 10.5, warna.redup)
        teks(b[2], x + w0 - 12, by, 10.5, b[3] or warna.tinta, "r", w0 - 90)
    end
end

function hud.Draw(lebar, tinggi, ekonomi, warnaTim)
    if not aktif or not data or sp.IsGUIHidden() then return end
    panelPos(lebar, tinggi)
    local s = layout.skala
    S = s
    local mx, my = sp.GetMouseState()
    mx, my = mx / s, my / s
    aksi = {}
    layout.grid, layout.kiriAktif, layout.perintahP = nil, nil, nil
    if data.unit then
        local bawah = 0
        if not data.pabrik and #data.perintah > 0 then
            layout.perintahP = {x = 0, y = 0, w = KOLOM, h = tinggiPerintah(#data.perintah)}
            bawah = layout.perintahP.h
        end
        layout.kiriAktif = {x = 0, y = bawah, w = KOLOM, h = #data.bangun > 0 and 150 or 100}
        if #data.bangun > 0 then
            gambarDaftarBangun(layout.kiriAktif, mx, my)
        else
            gambarPilihan(layout.kiriAktif, mx, my)
        end
        if layout.perintahP then gambarPerintah(layout.perintahP, mx, my) end
    end
    gambarPeta(layout.panelPeta)
    gambarSumber(layout.sumber)
    gambarDeathmatch(layout.pertandingan, ekonomi, warnaTim)
    gl.Color(1, 1, 1, 1)
    gl.DrawMiniMap()

    gambarHasil(sp.GetGameRulesParam("deathmatch_pemenang"), ekonomi, lebar / s, tinggi / s, warnaTim)
    gambarPesan()
    gl.Color(1, 1, 1, 1)

    local adaHover
    for _, hit in ipairs(aksi) do
        if hit.def and dalam(hit, mx, my) then
            adaHover = true
            if hoverDef ~= hit.def.id then hoverDef, hoverMulai = hit.def.id, sp.GetTimer() end
            if sp.DiffTimers(sp.GetTimer(), hoverMulai) >= 1 then
                infoKartu(hit.def, hit, lebar / s, tinggi / s)
                break
            end
        end
    end
    if not adaHover then hoverDef = nil end
    for _, hit in ipairs(aksi) do
        if not pesan and not (hoverDef and sp.DiffTimers(sp.GetTimer(), hoverMulai) >= 1)
            and hit.petunjuk and dalam(hit, mx, my) then
            local lebarTip = math.min(375, lebarTeks(hit.petunjuk, 12) + 22)
            local x, ty
            if dalamKolom(hit) then
                x, ty = KOLOM + 6, math.max(4, math.min(hit.y + hit.h / 2 - 13, tinggi / s - 30))
            else
                x = math.max(4, math.min(hit.x, lebar / s - lebarTip - 4))
                ty = hit.y - 32 >= 4 and hit.y - 32 or hit.y + hit.h + 6
            end
            panel({x = x, y = ty, w = lebarTip, h = 26})
            teks(hit.petunjuk, x + 10, ty + 9, 12, warna.tinta, nil, lebarTip - 20)
            break
        end
    end
end

function hud.IsAbove(x, y)
    if not layout or sp.IsGUIHidden() then return false end
    x, y = x / layout.skala, y / layout.skala
    if layout.hasil and dalam(layout.hasil, x, y) then return true end
    return not dalam(layout.peta, x, y) and ((layout.kiriAktif and dalam(layout.kiriAktif, x, y))
        or (layout.perintahP and dalam(layout.perintahP, x, y)) or dalam(layout.sumber, x, y)
        or dalam(layout.panelPeta, x, y) or dalam(layout.pertandingan, x, y))
end

function hud.MousePress(x, y, button)
    if not hud.IsAbove(x, y) then return false end
    x, y = x / layout.skala, y / layout.skala
    if button == 1 or button == 3 then
        for _, hit in ipairs(aksi) do
            if dalam(hit, x, y) then
                hit.fungsi(button)
                break
            end
        end
    end
    return true
end

return hud
