function gadget:GetInfo()
    -- Jalankan sesudah gadget lintasan supaya efek mengikuti arah peluru yang sudah dikoreksi.
    return {name = "V2 Combat FX", desc = "Muzzle, tracer trails, destruction and wreck smoke", layer = 1, enabled = true}
end

local sp = Spring
local muzzleEvent, deathEvent, wreckEvent, removeEvent = "v2_muzzle", "v2_death", "v2_wreck", "v2_wreck_remove"
local impactEvent = "v2_impact"
local hitEvent = "v2_hit_unit"
local function skala(def)
    local nama = def.customParams.dasar or def.name
    if nama == "tank_ringan" then return .72 end
    if nama == "medium_tank" then return 1 end
    return math.max(.30, math.min(2.6, math.max(def.xsize, def.zsize) * Game.squareSize / 48))
end

if gadgetHandler:IsSyncedCode() then
    local bangkai = {}
    local muzzleWeapons = {}
    local deathWeapon = WeaponDefNames.noweapon and WeaponDefNames.noweapon.id
    local lightCannon = WeaponDefNames.rts_tank_ringan and WeaponDefNames.rts_tank_ringan.id
    function gadget:Initialize()
        if deathWeapon then Script.SetWatchExplosion(deathWeapon, true) end
        for id, def in pairs(WeaponDefs) do
            local style = def.customParams.fx_jejak
            if style then
                local small = style == "kecil" or style == "roket" or style == "roket_kecil"
                muzzleWeapons[id] = (small and .32) or (id == lightCannon and .65) or 1
                Script.SetWatchProjectile(id, true)
            end
        end
        GG.FxBenturanCadanganV2 = function(x, y, z, projectile, kecil, tanah)
            SendToUnsynced(impactEvent, x, y, z, projectile or -1, kecil, tanah, sp.GetGameFrame())
            return true
        end
        -- Peluru artileri kena unit: normal pelat diperkirakan dari posisi benturan terhadap unit. Di atas 70% tinggi
        -- unit = atap (normal ke atas), di bawahnya = pelat samping (mendatar dari pusat unit, sedikit menghadap atas).
        GG.FxHitArtileriV2 = function(x, y, z, projectile, unit)
            local bx, by, bz, mx, _, mz = sp.GetUnitPosition(unit, true)
            if not bx then return false end
            local tinggi = sp.GetUnitHeight(unit) or 16
            local nx, ny, nz = 0, 1, 0
            local dx, dz = x - mx, z - mz
            local datar = math.sqrt(dx * dx + dz * dz)
            if y - by < .7 * tinggi and datar > .5 then
                local l = math.sqrt(datar * datar + (.25 * datar)^2)
                nx, ny, nz = dx / l, .25 * datar / l, dz / l
            end
            local vx, vy, vz = sp.GetProjectileVelocity(projectile or -1)
            SendToUnsynced(hitEvent, x, y, z, nx, ny, nz, vx or 0, vy or -1, vz or 0, projectile or -1,
                sp.GetGameFrame())
            return true
        end
    end
    function gadget:Shutdown()
        GG.FxBenturanCadanganV2 = nil
        GG.FxHitArtileriV2 = nil
    end
    function gadget:ProjectileCreated(projectile, owner, weapon)
        local scale = muzzleWeapons[weapon]
        if not scale or not owner then return end
        local x, y, z = sp.GetProjectilePosition(projectile)
        local vx, vy, vz, speed = sp.GetProjectileVelocity(projectile)
        if not x or not speed or speed <= 0 then return end
        SendToUnsynced(muzzleEvent, x, y, z, vx/speed, vy/speed, vz/speed,
            scale, owner, sp.GetGameFrame(), weapon, projectile)
    end
    function gadget:Explosion(weapon, x, y, z, owner)
        -- NOWEAPON hanya dipakai Recoil untuk kematian unit yang sudah jadi dan tidak direklamasi.
        if weapon ~= deathWeapon or not owner then return false end
        local def = UnitDefs[sp.GetUnitDefID(owner)]
        if not def then return false end
        SendToUnsynced(deathEvent, x, y, z, skala(def), owner, sp.GetGameFrame(), def.speed == 0,
            math.max(def.xsize, def.zsize)) -- lebar tapak dalam meter (xsize x 8 elmo / 8)
        return true
    end
    function gadget:FeatureCreated(id)
        local def = FeatureDefs[sp.GetFeatureDefID(id)]
        if not def or not def.name:match("_bangkai$") then return end
        local x, y, z = sp.GetFeaturePosition(id)
        bangkai[id] = true
        SendToUnsynced(wreckEvent, id, x, y, z, sp.GetGameFrame())
    end
    function gadget:FeatureDestroyed(id)
        if not bangkai[id] then return end
        bangkai[id] = nil
        SendToUnsynced(removeEvent, id)
    end
    return
end

local clouds, fires, sparks, trails, wrecks = {}, {}, {}, {}, {}
local suara = VFS.Include("LuaRules/Configs/suara_tempur.lua").main
local hancur = VFS.Include("LuaRules/Configs/efek_hancur_v2.lua")
local cloudShader, fireShader, fireUniform, sphere
local tau = math.pi * 2
local elmo, fps = 8, Game.gameSpeed
local tracerLength = 1.4 * elmo
local emerging = {}
local function waktu(frame) return frame / fps end
local function visible(x, y, z)
    local _, fullView = sp.GetSpectatingState()
    return fullView or sp.IsPosInLos(x, y, z, sp.GetMyAllyTeamID())
end

local function rng(seed)
    seed = seed % 2147483646 + 1
    return function(a, b)
        seed = seed * 16807 % 2147483647
        return a + (b - a) * seed / 2147483647
    end
end

local function add(list, cap, p)
    if #list >= cap then return end
    list[#list + 1] = p
end

local function cloud(t, life, x, y, z, vx, vy, vz, s, alpha, tone, seed, grow, low, drift, easeGrowth)
    add(clouds, 2200, {born=t, life=life, x=x, y=y, z=z, vx=vx, vy=vy, vz=vz,
        size=s, alpha=alpha, tone=tone, seed=seed, growth=grow, low=low, drift=drift, easeGrowth=easeGrowth})
end

-- Kepulan asap meriam (demo Blender blender-assets/fraksi-1/efek/asap-meriam, profil-integrasi-v1/v2.json): didorong
-- sejauh (bx, by, bz) dengan ease-out selama `dorong` detik, lalu hanyut (vx, vy, vz) per detik. Putih (tone 2).
local function kepulan(t, life, x, y, z, bx, by, bz, dorong, vx, vy, vz, s, alpha, seed, grow)
    add(clouds, 2200, {born=t, life=life, x=x, y=y, z=z, vx=vx, vy=vy, vz=vz, bx=bx, by=by, bz=bz, dorong=dorong,
        size=s, alpha=alpha, tone=2, seed=seed, growth=grow, drift=true, easeGrowth=true})
end

-- Asap tembakan meriam (✅ user 2026-11-28): semburan depan, opsional semburan kiri-kanan (v1), lalu asap tipis dari
-- moncong. Satuan demo meter; m = elmo per meter x skala senjata. Demo memakai 28 kepulan depan; game 16 kepulan yang
-- lebih besar dan lebih pekat (billboard lebih transparan daripada volume Blender; uji Recoil 2026-11-28).
local function asapMeriam(r, t, x, y, z, dx, dy, dz, k, samping)
    local m = k * elmo
    local angin = {.6 * m, .15 * m}
    local hl = math.sqrt(dx*dx + dz*dz)
    local kx, kz = hl > 0 and dz/hl or 1, hl > 0 and -dx/hl or 0 -- kanan, mendatar
    local ax, ay, az = -kz*dy, kz*dx - kx*dz, kx*dy -- atas = kanan x depan
    for i = 0, 15 do
        local u = i / 15
        local jauh = (.4 + 3.4 * u^.8 + r(-.3, .3)) * m
        local a, c = r(0, tau), math.rad(r(0, 18)) * math.sqrt(r(0, 1))
        local sc, ca = math.sin(c), math.cos(c)
        local fx = dx*ca + (kx*math.cos(a) + ax*math.sin(a)*.6)*sc
        local fy = dy*ca + (ay*math.sin(a)*.6)*sc
        local fz = dz*ca + (kz*math.cos(a) + az*math.sin(a)*.6)*sc
        local hidup = r(2.5, 4.5)
        kepulan(t + r(0, .04), hidup, x, y, z, fx*jauh, fy*jauh, fz*jauh, .35,
            angin[1], r(.25, .5)*m, angin[2], r(.4, .6)*m*(.8 + .6*u), .85, r(0, 50), r(4, 5))
    end
    if samping then
        for _, sisi in ipairs({-1, 1}) do
            for _ = 1, 3 do
                local jauh = r(.8, 1.6) * m
                local mundur = r(-.35, .1)
                local fx, fz = kx*sisi + dx*mundur, kz*sisi + dz*mundur
                kepulan(t, r(2, 3.5), x, y, z, fx*jauh, r(-.05, .25)*jauh, fz*jauh, .25,
                    angin[1], r(.2, .4)*m, angin[2], .5*m, .8, r(0, 50), 3.5)
            end
        end
    end
    for i = 0, 5 do
        kepulan(t + .33 + i*.25, r(1.8, 2.6), x + dx*.1*m, y + dy*.1*m, z + dz*.1*m, 0, 0, 0, 1,
            angin[1]*.8, .45*m, angin[2]*.8, .25*m, .55*(1 - i/7), r(0, 50), 5.6)
    end
end

-- ===== Lapisan ledakan gaya BAR (✅ user 2026-11-29: "oke integrasikan ke game"; demo
-- blender-assets/fraksi-1/efek/ledakan, profil-ledakan.json). Teknik dari CEG BAR effects/generic*explosion.lua,
-- ditulis ulang: kilat tanah oranye + putih, cincin gelombang kejut, percikan garis "-" searah gerak. Digambar
-- dengan segitiga berwarna per titik dan blending aditif, tanpa tekstur.
local kilat, garis = {}, {}

-- Kilat tanah: cakram mendatar memudar ke tepi, mengecil 35% sepanjang umur. cincin=true: gelombang kejut melebar.
local function kilatTanah(t, life, x, z, r, putih, cincin)
    add(kilat, 300, {born = t, life = life, x = x, z = z, y = sp.GetGroundHeight(x, z) + 1.5, r = r,
        putih = putih, cincin = cincin})
end

-- Percikan garis "-": balistik, ekor sepanjang 0,09 detik lintasan, warna api yang padam.
local function percikanGaris(t, x, y, z, n, laju, r)
    for _ = 1, n do
        local a, naik = r(0, tau), r(.2, 1.3)
        local h = math.sqrt(1 + naik * naik)
        local v = laju * r(.5, 1.25)
        add(garis, 900, {born = t + r(0, .06), life = r(.35, .9), x = x, y = y, z = z,
            vx = math.cos(a) / h * v, vy = naik / h * v, vz = math.sin(a) / h * v, w = r(.25, .4)})
    end
end

-- Cahaya dinamis per ledakan (✅ user 2026-11-29: "buat sistem cahaya dinamis per ledakan"). Lampu bawaan Recoil
-- (Spring.AddMapLight/AddModelLight) diuji A/B 2026-11-29 dan tidak mengubah gambar sama sekali, jadi cahaya digambar
-- sendiri: piringan mengikuti permukaan tanah dengan blending perkalian (DST_COLOR, ONE) -> warna = tanah x (1 + c).
-- Tanah terang menyala lebih kuat, tanah gelap sedikit, seperti lampu sungguhan; bukan tempelan cat aditif.
-- r: radius elmo; life: detik; kuat: pengali terang. Kedip di 0,08 detik pertama, lalu padam kuadratik.
local cahayaL = {}
local function cahaya(t, x, z, r, life, kuat)
    -- Lampu deferred (pasca_proses.lua) menerangi tanah dan badan unit; piringan tanah hanya cadangan.
    if GG.lampuLedakan and GG.lampuLedakan(t, x, sp.GetGroundHeight(x, z) + r * .3, z, r, life, (kuat or 1) * 1.3) then
        return
    end
    add(cahayaL, 64, {born = t, life = life, x = x, z = z, r = r, kuat = kuat or 1})
end

local function fire(t, life, x, y, z, vx, vy, vz, s, kind, seed, drift, instant)
    add(fires, 256, {born=t, life=life, x=x, y=y, z=z, vx=vx, vy=vy, vz=vz,
        size=s, kind=kind, seed=seed, drift=drift, instant=instant})
end

local function spark(t, life, x, y, z, vx, vy, vz, s, gravity, hot)
    add(sparks, 800, {born=t, life=life, x=x, y=y, z=z, vx=vx, vy=vy, vz=vz, size=s, g=gravity, hot=hot})
end

-- Counts and motion from V2 FxMeriam.AddShot. Ground dust uses the terrain under the muzzle.
-- Debu tanah kena hempasan tembakan (✅ user 2026-12-02: "ketika menembak debu di sekitar tank terkena impact",
-- lalu "efect impact tembakan blum kebawa ke game"). Hanya senjata dengan customparam debu_tembak (Medium Artillery
-- F1). Aturan 2026-11-28 "gaperlu ada asep dibawah meriam" tetap berlaku untuk meriam lain. Resep dari demo Blender
-- blender-assets/fraksi-1/efek/artileri-hit-unit/demo_artileri_kena_tank.py (debu_tembak), meter -> elmo. Ukuran awan
-- x1,6 dari demo seperti debu efek hancur karena tepi billboard lembut.
local function debuTembak(r, t, x, z, dx, dz, unit)
    local m = elmo
    local gy = sp.GetGroundHeight(x, z)
    local hl = math.sqrt(dx*dx + dz*dz)
    local fx, fz = hl > 0 and dx/hl or 0, hl > 0 and dz/hl or 1
    -- Cincin hempasan di bawah moncong: 34 gumpal pipih melesat 2-7 m (lebih jauh ke depan), lalu hanyut kena angin.
    for i = 0, 33 do
        local a = i / 34 * tau + r(-.12, .12)
        local cx, cz = math.cos(a), math.sin(a)
        local jauh = r(2, 4.8) * (1.25 + .35 * (cx*fx + cz*fz)) * m
        local s = r(1.2, 1.7) * 1.6 * m
        add(clouds, 2200, {born = t + r(0, 1) / 24, life = r(2.4, 3.6), x = x + cx*.6*m, y = gy + .35*s,
            z = z + cz*.6*m, vx = .5*m, vy = r(.15, .35)*m, vz = .1*m, bx = cx*jauh, by = 0, bz = cz*jauh,
            dorong = r(.45, .8), drift = true, size = s, growth = 1.5, alpha = .9, tone = 1.4, seed = r(0, 50)})
    end
    -- Debu dari kolong: 14 gumpal rendah di keliling badan (setengah lebar 1,5 m, setengah panjang 2,3 m).
    local ux, _, uz = sp.GetUnitPosition(unit)
    local ax, _, az = sp.GetUnitDirection(unit)
    if ux and ax then
        local al = math.max(.001, math.sqrt(ax*ax + az*az))
        ax, az = ax/al, az/al
        for i = 0, 13 do
            local a = i / 14 * tau + r(-.15, .15)
            local ca, sa = math.cos(a), math.sin(a)
            local ox, oz = -az*ca + ax*sa, ax*ca + az*sa
            local ex, ez = ux - az*ca*1.5*m + ax*sa*2.3*m, uz + ax*ca*1.5*m + az*sa*2.3*m
            local jauh = r(1.5, 3) * m
            local s = r(.8, 1.1) * 1.6 * m
            add(clouds, 2200, {born = t + r(1, 3) / 24, life = r(2, 3), x = ex,
                y = sp.GetGroundHeight(ex, ez) + .35*s, z = ez, vx = .5*m, vy = r(.1, .25)*m, vz = .1*m,
                bx = ox*jauh, by = 0, bz = oz*jauh, dorong = .7, drift = true, size = s, growth = 1.5, alpha = .8,
                tone = 1.4, seed = r(0, 50)})
        end
    end
    -- Kerikil: 18 butir gelap terlempar rendah dari bawah moncong.
    for _ = 1, 18 do
        local a, v = r(0, tau), r(3, 6.5) * m
        spark(t, r(1, 1.6), x + r(-.6, .6)*m, gy + .2*m, z + r(-.6, .6)*m, math.cos(a)*v, r(1.5, 3.5)*m,
            math.sin(a)*v, r(.6, 1.1), 9.8*m, false)
    end
end

local function muzzle(_, x, y, z, dx, dy, dz, k, id, frame, weapon, projectile)
    if not visible(x, y, z) then return end
    local params = WeaponDefs[weapon].customParams
    if params.fx_jejak == "meriam" or params.fx_jejak == "artileri" then
        emerging[projectile] = {x=x, y=y, z=z}
        sp.UnitRendering.SetProjectileLuaDraw(projectile, true)
    end
    if params.suara_tembak then
        suara(params.suara_tembak, tonumber(params.volume_tembak) or 1, x, y, z)
    end
    if not cloudShader then return end
    trails[projectile] = {frame=frame, x=x, y=y, z=z, carry=0, atMuzzle=true}
    local r, t, s = rng(id * 101 + frame * 7919), waktu(frame), k * elmo
    local gaya = params.fx_jejak
    local artileri = gaya == "artileri"
    local lajuKilat = (artileri and .45 or 3) * s
    for j = 0, artileri and 0 or 6 do
        local d = j * .18 * s * 1.25
        fire(t, artileri and .07 or .10, x + dx*d, y + dy*d, z + dz*d,
            dx*lajuKilat, dy*lajuKilat, dz*lajuKilat,
            (.4 + (j > 1 and .3 - j*.045 or 0)) * s * 1.25, 0, r(0, 50), true, true)
    end
    if artileri then
        for _ = 1, 5 do
            local maju, sisi = r(.55, 1.4)*s, r(-.15, .15)*s
            kepulan(t, r(.32, .56), x, y, z, dx*maju - dz*sisi, dy*maju + r(0, .15)*s,
                dz*maju + dx*sisi, .14, .3*s, .2*s, .1*s, r(.19, .31)*s, .32, r(0, 50), 1.8)
        end
    elseif gaya == "meriam" then
        asapMeriam(r, t, x, y, z, dx, dy, dz, k, r(0, 1) < .5)
    elseif gaya == "roket_kecil" then
        -- 8 roket per tembakan: kepulan peluncuran kecil saja supaya batas kepulan tidak cepat penuh.
        for _ = 1, 3 do
            local maju, sisi = r(2, 5), r(-2.5, 2.5) -- elmo
            kepulan(t + r(0, .03), r(.6, 1.0), x, y, z, dx*maju - dz*sisi, r(0, 1.5), dz*maju + dx*sisi, .2,
                0, 2.4, 0, r(2.5, 4), .45, r(0, 50), 2.2)
        end
    else
        for _ = 1, 11 do
            local d, lateral = r(0, .65)*s, r(-.36, .36)*s
            local speed, side = r(.7, 1.8)*s, r(-.9, .9)*s
            cloud(t+r(0,.06), r(.9,1.7), x+dx*d+dz*lateral, y+dy*d, z+dz*d-dx*lateral,
                dx*speed+dz*side, r(.6,1.5)*s, dz*speed-dx*side, r(.45,.85)*s, .48, 0, r(0,50), 2.5)
        end
    end
    if params.debu_tembak == "1" then debuTembak(r, t, x, z, dx, dz, id) end
    for _ = 1, gaya == "roket_kecil" and 3 or 9 do
        local speed, side = r(7,15)*s, r(-2,2)*s
        spark(t, r(.08,.18), x,y,z, dx*speed+dz*side, dy*speed+r(-.4,1.2)*s, dz*speed-dx*side,
            .035*s, 0, true)
    end
end

-- V2 FxHancur layers. We sample the fireballs' path to leave drifting white smoke.
-- ===== Efek hancur v2 (✅ user 2026-12-01: "buatin efek hancur baru untuk unit dan bangunan, ledakannya gede apinya
-- api kejut gitu kaya di game bar, trus terlihat seperti ribuan serpihan terlempar ... ledakannya menutupi unit" dan
-- "integrasikan ke game tanpa menguraangi grafis ledakan, harus sama ama di blender"). Resep, ukuran, dan waktu dari
-- blender-assets/fraksi-1/efek/ledakan-hancur-v2/hancur_demo.py: kilau + lampu, kilat tanah oranye dan putih,
-- cangkang kejut, cincin, api kejut (inti + lobus, mekar 0,12 dtk), 22 debu tanah, 8 asap gelap, serpihan ribuan (GPU).
-- Satuan demo meter; R = radius api dalam elmo.

-- Api kejut: satu inti + n lobus yang menyatu. Tiap bola mekar dalam 0,12 dtk (ease-out), lobus didorong keluar
-- 0,14 dtk, semua naik 0,35R per detik. Warna mengikuti umur di shader (putih -> salmon -> oranye-merah -> asap).
local function apiKejut(r, t, x, y, z, R, hidup, n, lebar, naikMin, naikMaks)
    local function bola(ox, oy, oz, kk, tunda)
        add(fires, 256, {born = t + tunda / 24, life = hidup * r(.85, 1.15), x = x, y = y, z = z,
            vx = 0, vy = .35 * R, vz = 0, bx = ox, by = oy, bz = oz, dorong = .14, drift = true,
            size = 2 * kk * R, kind = 3, seed = r(0, 50), mekar = .12})
    end
    bola(0, 0, 0, 1, 0)
    for i = 0, n - 1 do
        local a = i / n * tau + r(-.3, .3)
        local naik = r(naikMin, naikMaks)
        local l = math.sqrt(1 + naik * naik)
        bola(math.cos(a) / l * lebar * R, naik / l * lebar * R, math.sin(a) / l * lebar * R, r(.55, .7),
            math.floor(r(0, 2.99)))
    end
end

local function death(_, x, y, z, k, id, frame, bangunan, ukuran)
    if not visible(x, y+4, z) then return end
    suara("sounds/unit-hancur-v2.ogg", 4, x, y, z) -- 4/8 = gain .5 seperti sebelumnya
    if not cloudShader then return end
    local r, t = rng(id * 7919 + frame), waktu(frame)
    -- Radius api: unit 3,8 m x skala (demo Medium Tank 7,9 m), bangunan 0,55 x lebar tapak (demo Vehicle Factory
    -- 15,4 m -> 8,5 m).
    local Rm = bangunan and .55 * (ukuran or 16) or 3.8 * k
    local R = Rm * elmo
    local pusatY = y + .45 * R
    fire(t, .2, x, pusatY, z, 0, 0, 0, .72 * R, 3, r(0, 50), nil, true) -- kilau tengah
    cahaya(t, x, z, 4 * R, bangunan and .6 or .45, 3)
    kilatTanah(t, 1.2, x, z, 2.4 * R, false)
    kilatTanah(t, .45, x, z, 1.5 * R, true)
    hancur.Cangkang(t, x, pusatY, z, R)
    kilatTanah(t, .5, x, z, 3.2 * R, false, true)
    if bangunan then
        apiKejut(r, t, x, pusatY, z, R, 1.5, 11, .75, -.1, .5)
    else
        apiKejut(r, t, x, pusatY, z, R, 1.15, 7, .55, .1, .9)
    end
    -- Debu tanah: 22 kepulan rendah terdorong ke 1,5R dalam 0,8 dtk. Ukuran awan x1,6 dari demo: tepi lembut
    -- billboard hanya menampilkan ±60% kotaknya (uji Recoil 2026-12-01).
    local hidupDebu = bangunan and 5 or 3.5
    for i = 0, 21 do
        local a = i / 22 * tau + r(-.2, .2)
        -- Pusat awan 0,35 x ukuran di atas tanah: kalau lebih rendah, billboard tenggelam ke tanah dari kamera atas.
        add(clouds, 2200, {born = t + 1 / 24, life = hidupDebu * r(.7, 1.2), x = x, y = y + .35 * R, z = z, vx = 0, vy = .3 * elmo,
            vz = 0, bx = math.cos(a) * 1.5 * R, by = 0, bz = math.sin(a) * 1.5 * R, dorong = .8, drift = true,
            size = 1.0 * R, growth = 1.67, alpha = 1, tone = 1.5, seed = r(0, 50)})
    end
    -- Asap gelap: 8 kepulan, mulai 7 frame demo, naik 1,3 m/dtk.
    for _ = 1, 8 do
        local a, naik = r(0, tau), r(.2, 1)
        local l = math.sqrt(1 + naik * naik)
        local d = .45 * R
        add(clouds, 2200, {born = t + r(7, 15) / 24, life = (bangunan and 9 or 6.5) * r(.7, 1.3),
            x = x, y = pusatY + .3 * R, z = z, vx = .4 * elmo, vy = 1.3 * elmo, vz = .15 * elmo,
            bx = math.cos(a) / l * d, by = naik / l * d, bz = math.sin(a) / l * d, dorong = .5, drift = true,
            size = 1.2 * R, growth = 2.6, alpha = 1, tone = -.8, seed = r(0, 50)})
    end
    if bangunan then
        for _ = 1, 6 do
            local a, naik = r(0, tau), r(.2, 1)
            local l = math.sqrt(1 + naik * naik)
            local d = .6 * R
            add(clouds, 2200, {born = t + r(10, 18) / 24, life = 12 * r(.7, 1.3), x = x, y = y + elmo, z = z,
                vx = .4 * elmo, vy = .6 * elmo, vz = .15 * elmo,
                bx = math.cos(a) / l * d, by = naik / l * d, bz = math.sin(a) / l * d, dorong = .5, drift = true,
                size = 1.6 * R, growth = 2.6, alpha = .9, tone = 1.35, seed = r(0, 50)})
        end
    end
    -- Ribuan serpihan (GPU): bara garis, pecahan logam pijar, tanah, bongkahan, puing beton (bangunan).
    hancur.Add(t, x, y, z, Rm, bangunan, k, ukuran, math.floor(r(0, 1e6)))
end

local function impact(_, x, y, z, projectile, kecil, tanah, frame)
    if not cloudShader or not visible(x, y+4, z) then return end
    local r, t, s = rng(math.abs(projectile)*7919 + frame), waktu(frame), kecil and 2.7 or 6
    y = y + 1.2
    -- Bola api gaya demo BAR: kilau putih lalu gumpalan putih -> salmon -> asap.
    fire(t, .1, x, y, z, 0, 0, 0, .9 * s, 3, r(0, 50), nil, true)
    fire(t + .02, kecil and .35 or .5, x, y + .3 * s, z, 0, .6 * s, 0, (kecil and 1.8 or 2.4) * s, 3, r(0, 50))
    if not kecil then
        for _ = 1, 3 do
            cloud(t + r(.3, .4), r(2, 2.6), x + r(-.2, .2) * s, y + r(.4, .8) * s, z + r(-.2, .2) * s,
                r(-.2, .2) * s, r(.8, 1.2) * s, r(-.2, .2) * s, r(2.2, 2.6) * s, .65, -.2, r(0, 50), 1)
        end
    end
    -- Lapisan gaya BAR: kilat tanah (hanya kena tanah), cincin untuk peluru besar, percikan garis.
    if not kecil then cahaya(t, x, z, 12 * elmo, .35, .8) end
    if tanah then
        kilatTanah(t, kecil and .5 or .75, x, z, (kecil and 1.1 or 2.2) * elmo, false)
        if not kecil then kilatTanah(t, .35, x, z, 3.5 * elmo, false, true) end
    end
    percikanGaris(t, x, y, z, kecil and 5 or 12, (kecil and 8 or 11) * elmo, r)
    for i = 1, kecil and 14 or 28 do
        local a, v = r(0,tau), r(3.5,9)*s
        spark(t,r(.15,.5),x,y,z,math.cos(a)*v,r(2.5,8.5)*s,math.sin(a)*v,r(.04,.09)*s,15*s,true)
    end
    for i = 1, kecil and 5 or 10 do
        local a, v = r(0,tau), r(.4,1.9)*s
        cloud(t,r(.45,.95),x,y,z,math.cos(a)*v,r(.4,1.45)*s,math.sin(a)*v,
            r(.65,1.2)*s,.44,tanah and 1 or 0,r(0,50),2)
    end
end

-- ===== Peluru artileri kena unit (✅ user 2026-12-01: "buat effect peluru artileri hit ke unit, gua pengen ratusan
-- percikan api menyala menyebar, demoin di blender" lalu "lanjut integrasi dan uji di game"). Resep dari hit() di
-- blender-assets/fraksi-1/efek/artileri-hit-unit/hit_unit_demo.py: kilau 0,35 m + lampu, api kejut kecil (R 1,1 m,
-- 0,45 dtk, 3 lobus) menempel di pelat, 4 asap tipis, dan serpihan GPU (650 percikan, 180 pantulan, 45 lelehan,
-- 60 pecahan) condong ke arah pantulan peluru. Satuan demo meter, m = elmo.
local function hitUnit(_, x, y, z, nx, ny, nz, vx, vy, vz, projectile, frame)
    if not visible(x, y + 4, z) then return end
    if not cloudShader then return end
    local r, t, m = rng(math.abs(projectile) * 7919 + frame), waktu(frame), elmo
    local l = math.sqrt(vx * vx + vy * vy + vz * vz)
    local dx, dy, dz = 0, -1, 0
    if l > 1e-3 then dx, dy, dz = vx / l, vy / l, vz / l end
    local d = dx * nx + dy * ny + dz * nz
    local px, py, pz = dx - 2 * d * nx, dy - 2 * d * ny, dz - 2 * d * nz -- pantulan
    -- Kilau: demo bola 0,35 m (kilau hancur 0,3R -> game 0,72R, jadi 2,4 x radius demo).
    fire(t, .2, x + nx * .15 * m, y + ny * .15 * m, z + nz * .15 * m, 0, 0, 0, .84 * m, 3, r(0, 50), nil, true)
    cahaya(t, x, z, 4.7 * m, .42, 3)
    apiKejut(r, t, x + nx * .35 * m, y + ny * .35 * m, z + nz * .35 * m, 1.1 * m, .45, 3, .5, .1, .9)
    -- Asap tipis: 4 kepulan r 0,7 m (game 1,6 x r), hidup 3,5 dtk, naik 1 m/dtk, gelap 0,5.
    for _ = 1, 4 do
        local a, naik = r(0, tau), r(.2, 1)
        local h = math.sqrt(1 + naik * naik)
        local jauh = .42 * m
        add(clouds, 2200, {born = t + r(5, 11) / 24, life = 3.5 * r(.7, 1.3),
            x = x + nx * .4 * m, y = y + ny * .4 * m, z = z + nz * .4 * m, vx = .4 * m, vy = 1.0 * m, vz = .15 * m,
            bx = math.cos(a) / h * jauh, by = naik / h * jauh, bz = math.sin(a) / h * jauh, dorong = .5, drift = true,
            size = 1.12 * m, growth = 2.6, alpha = 1, tone = -.5, seed = r(0, 50)})
    end
    hancur.Hit(t, x, y, z, nx, ny, nz, px, py, pz, math.floor(r(0, 1e6)))
end

local function wreck(_, id, x, y, z, frame)
    if not cloudShader then return end
    wrecks[id] = {born = waktu(frame), next = waktu(frame) + 1.6, x=x, y=y, z=z, rng=rng(id*7919+frame)}
end

local function removeWreck(_, id) wrecks[id] = nil end

local profil = {
    -- FxMeriam.CannonTrail di V2. Ukuran, jarak, dan simpangan dikali 8 elmo/m.
    -- Jejak peluru (✅ user 2026-11-28: "semua peluru ada jejak asepnya setelah keluar dari meriam", "peluru kecil
    -- jejak asepnya cepat dan samar"). Meriam dari demo Blender: kepulan putih tiap 0,5 m, 0,3 m tumbuh ke ±1,3 m,
    -- bertahan ±1,6 detik. {jarak antar kepulan elmo, hidup detik, ukuran elmo, alpha}
    meriam = {.5*elmo, 1.6, .45*elmo, .62, setback=.62*elmo, delay=.04, tone=2, grow=3},
    kecil = {3, .45, 1.2, .2, tone=2, grow=2},
    artileri = {5.5, .45, 2.2, .27, tone=2, grow=1.65},
    -- Roket: asap V2 (1,8 elmo, 0,64 detik) praktis tak terlihat dari kamera RTS. Diperbesar (🟡 2026-11-28, laporan
    -- user "asepnya ga keliatan"): puff 6 elmo tumbuh 3,5x, bertahan 1,5 detik. Warna putih (tone 2, ✅ user
    -- 2026-11-28: "buat asepnya warna putih biar jejaknya keliatan jelas").
    roket = {3.5, 1.5, 6, .65, tone=2},
    -- Rocket Pods Fraksi 2: roket kecil, asap lebih tipis dan lebih singkat.
    roket_kecil = {3, .9, 3.2, .38, tone=2, grow=2.2},
}

local profilSenjata = {}
for id, def in pairs(WeaponDefs) do
    profilSenjata[id] = def.customParams.fx_jejak
end

-- Tracer cahaya (tahap 7, 🟡 2026-11-24): model tracer 3D lama tampak seperti balok kaku. Untuk meriam, senjata
-- kecil, dan artileri, model disembunyikan dan diganti garis cahaya aditif menghadap kamera: inti tipis terang,
-- pendar lebar, ujung depan paling terang dan ekor memudar. Panjang tumbuh dari moncong (tidak menembus laras).
-- {panjang m, lebar pendar m, lebar inti m, warna}
-- Peluru yang model tracernya sudah diambil alih Lua (disembunyikan).
local luaDraw = {}
local garisTracer = {
    meriam = {3.6, 1.0, .22, {1, .78, .42}},
    kecil = {2.0, .45, .10, {1, .86, .55}},
    artileri = {1.05, .55, .15, {1, .77, .45}},
}


local function jejak(frame)
    local t = waktu(frame)
    local _, fullView = sp.GetSpectatingState()
    local ally = sp.GetMyAllyTeamID()
    for _, id in ipairs(sp.GetVisibleProjectiles(fullView and -1 or ally, true, true, false) or {}) do
        local style = profilSenjata[sp.GetProjectileDefID(id)]
        local p = profil[style]
        if p then
            local x, y, z = sp.GetProjectilePosition(id)
            if x and (fullView or sp.IsPosInLos(x, y, z, ally)) then
                local old = trails[id]
                if old and (old.frame == frame-1 or (old.atMuzzle and old.frame == frame)) then
                    local dx, dy, dz = x-old.x, y-old.y, z-old.z
                    local gap = math.sqrt(dx*dx + dy*dy + dz*dz)
                    if gap > 0 and gap < 160 and #clouds < 1700 then
                        local step = p[1]
                        local artillery = style == "artileri"
                        local cannon = style == "meriam"
                        local randomWind = cannon and rng(id*101 + frame*7919)
                        for d = step - old.carry, gap, step do
                            local u = (d - (p.setback or 0))/gap
                            if old.atMuzzle then u = math.max(0, u) end
                            local tx, ty, tz = old.x+dx*u, old.y+dy*u, old.z+dz*u
                            if fullView or sp.IsPosInLos(tx, ty, tz, ally) then
                                local vx, vz = artillery and 6 or 1, 1.4
                                if cannon then
                                    vx, vz = randomWind(-.075, .075)*elmo, randomWind(-.075, .075)*elmo
                                end
                                cloud(t - (1-d/gap)/fps + (p.delay or 0), p[2], tx, ty, tz,
                                    vx, 2, vz, p[3], p[4], p.tone or 0,
                                    (id*.371+d*2.1)%48, p.grow or 2.5, false, not cannon, cannon)
                            end
                        end
                        old.carry = (old.carry + gap) % step
                        old.atMuzzle = false
                    end
                else
                    old = {carry=0}
                    trails[id] = old
                end
                old.frame, old.x, old.y, old.z = frame, x, y, z
            end
        end
    end
    for id, old in pairs(trails) do if old.frame ~= frame then trails[id] = nil end end
end

function gadget:GameFrame(frame)
    for id, origin in pairs(emerging) do
        local x,y,z = sp.GetProjectilePosition(id)
        if not x then
            emerging[id] = nil
        else
            local _,_,_,speed = sp.GetProjectileVelocity(id)
            local distance = math.sqrt((x-origin.x)^2+(y-origin.y)^2+(z-origin.z)^2)
            if speed and distance >= tracerLength + speed then
                -- Senjata bergaris cahaya tetap digambar Lua (model tracer disembunyikan seumur peluru).
                if not garisTracer[profilSenjata[sp.GetProjectileDefID(id)]] then
                    sp.UnitRendering.SetProjectileLuaDraw(id, false)
                end
                emerging[id] = nil
            end
        end
    end
    -- Bersihkan penanda Lua draw untuk peluru yang sudah hilang.
    if frame % 300 == 0 then
        for id in pairs(luaDraw) do
            if not sp.GetProjectilePosition(id) then luaDraw[id] = nil end
        end
    end
    if not cloudShader then return end
    jejak(frame)
    if frame % 5 ~= 0 then return end
    local t, active = waktu(frame), 0
    for id, w in pairs(wrecks) do
        local age = (t-w.born)/24
        if age >= 1 then
            wrecks[id] = nil
        elseif active < 32 and t >= w.next and sp.IsSphereInView(w.x, w.y+15, w.z, 44)
            and visible(w.x, w.y+4, w.z) then
            local r, strength = w.rng, 1-age^2
            w.next = t + .22 + age*.48 + r(0,.12)
            active = active+1
            cloud(t,r(3.2,4.8), w.x+r(-3,3),w.y+8,w.z+r(-3,3), 8,r(17.6,28.8),4,
                r(5.6,9.6), .55*strength, -.85, r(0,50), 2.5, false, true)
            if strength > .55 and r(0,1) < .6 then
                fire(t,r(.35,.55),w.x+r(-4,4),w.y+6,w.z+r(-4,4),0,9.6,0, r(2.8,6)*strength,2,r(0,50),true)
            end
        end
    end
end

local function gambarTracer()
    local _, fullView = sp.GetSpectatingState()
    local ally = sp.GetMyAllyTeamID()
    local cx, cy, cz = sp.GetCameraPosition()
    local offset = sp.GetFrameTimeOffset()
    for _, id in ipairs(sp.GetVisibleProjectiles(fullView and -1 or ally, true, true, false) or {}) do
        local g = garisTracer[profilSenjata[sp.GetProjectileDefID(id)]]
        if g and not luaDraw[id] then
            -- Peluru yang lahir di luar pandangan (atau senjata kecil) belum diambil alih: sembunyikan modelnya.
            luaDraw[id] = true
            sp.UnitRendering.SetProjectileLuaDraw(id, true)
        end
        if g then
            local x, y, z = sp.GetProjectilePosition(id)
            local vx, vy, vz, speed = sp.GetProjectileVelocity(id)
            if x and speed and speed > 0 and (fullView or sp.IsPosInLos(x, y, z, ally)) then
                x, y, z = x + vx * offset, y + vy * offset, z + vz * offset
                local dx, dy, dz = vx / speed, vy / speed, vz / speed
                local panjang = g[1] * elmo
                local o = emerging[id]
                if o then panjang = math.min(panjang, (x - o.x) * dx + (y - o.y) * dy + (z - o.z) * dz) end
                if panjang > 1 then
                    local tx, ty, tz = x - dx * panjang, y - dy * panjang, z - dz * panjang
                    -- Sisi = dir × arah ke kamera, supaya pita selalu menghadap kamera.
                    local ex, ey, ez = cx - x, cy - y, cz - z
                    local sx, sy, sz = dy * ez - dz * ey, dz * ex - dx * ez, dx * ey - dy * ex
                    local sl = math.sqrt(sx * sx + sy * sy + sz * sz)
                    if sl > 1e-3 then
                        sx, sy, sz = sx / sl, sy / sl, sz / sl
                        local c = g[4]
                        for lapis = 1, 2 do
                            local w = (lapis == 1 and g[2] or g[3]) * elmo * .5
                            local a = lapis == 1 and .55 or 1
                            local r, gg, b = c[1], c[2], c[3]
                            if lapis == 2 then r, gg, b = 1, .95, .82 end
                            -- Wajik: ujung runcing, paling tebal 12% di belakang ujung, meruncing ke ekor. Tepi alpha 0
                            -- supaya pendar lembut.
                            local mx, my, mz = x - dx * panjang * .12, y - dy * panjang * .12, z - dz * panjang * .12
                            local lx, ly, lz = mx + sx * w, my + sy * w, mz + sz * w
                            local rx, ry, rz = mx - sx * w, my - sy * w, mz - sz * w
                            for _, t in ipairs({{x, y, z, a * .85, lx, ly, lz}, {x, y, z, a * .85, rx, ry, rz},
                                    {tx, ty, tz, 0, lx, ly, lz}, {tx, ty, tz, 0, rx, ry, rz}}) do
                                gl.Color(r, gg, b, t[4]); gl.Vertex(t[1], t[2], t[3])
                                gl.Color(r, gg, b, 0); gl.Vertex(t[5], t[6], t[7])
                                gl.Color(r, gg, b, a); gl.Vertex(mx, my, mz)
                            end
                        end
                    end
                end
            end
        end
    end
end

function gadget:DrawProjectile(id)
    if garisTracer[profilSenjata[sp.GetProjectileDefID(id)]] then return true end
    local origin = emerging[id]
    if not origin then return false end
    local x,y,z = sp.GetProjectilePosition(id)
    local vx,vy,vz,speed = sp.GetProjectileVelocity(id)
    if not x or not speed or speed <= 0 then return false end
    -- Recoil interpolates the tip between simulation frames. The model extends
    -- backwards on local Z, so reveal only the length already outside the bore.
    local projected = ((x-origin.x)*vx + (y-origin.y)*vy + (z-origin.z)*vz) / speed
    local length = projected - speed * (1 - sp.GetFrameTimeOffset())
    if length <= 0 then return true end
    gl.Scale(1, 1, math.min(1, length / tracerLength))
    return false
end

local function buatBola()
    local function point(lat, lon)
        local a, b = (lat/10 - .5)*math.pi, lon/16*tau
        local x, y, z = math.cos(a)*math.cos(b), math.sin(a), math.cos(a)*math.sin(b)
        gl.Normal(x,y,z)
        gl.Vertex(x*.5,y*.5,z*.5)
    end
    for i = 0, 9 do
        for j = 0, 15 do
            point(i,j); point(i+1,j); point(i+1,j+1)
            point(i,j); point(i+1,j+1); point(i,j+1)
        end
    end
end

function gadget:Initialize()
    for _, pair in ipairs({{muzzleEvent,muzzle}, {deathEvent,death}, {impactEvent,impact}, {hitEvent,hitUnit},
            {wreckEvent,wreck}, {removeEvent,removeWreck}}) do
        gadgetHandler:AddSyncAction(pair[1], pair[2])
    end
    if not gl.CreateShader then return end
    hancur.Initialize()
    local shader = VFS.Include("LuaRules/Configs/fx_v2_shader.lua")
    cloudShader = gl.CreateShader(shader.cloud)
    fireShader = gl.CreateShader(shader.fire)
    if not cloudShader or not fireShader then
        Spring.Echo("V2 Combat FX shader unavailable", gl.GetShaderLog())
    end
    if fireShader then
        fireUniform = gl.GetUniformLocation(fireShader, "fx")
        sphere = gl.CreateList(function() gl.BeginEnd(GL.TRIANGLES, buatBola) end)
    end
end

function gadget:Shutdown()
    for id in pairs(emerging) do
        if sp.GetProjectilePosition(id) then sp.UnitRendering.SetProjectileLuaDraw(id, false) end
    end
    for _, event in ipairs({muzzleEvent, deathEvent, impactEvent, hitEvent, wreckEvent, removeEvent}) do
        gadgetHandler:RemoveSyncAction(event)
    end
    hancur.Shutdown()
    if sphere then gl.DeleteList(sphere) end
    if fireShader then gl.DeleteShader(fireShader) end
    if cloudShader then gl.DeleteShader(cloudShader) end
end

local function filter(list, now, draw)
    local nextIndex = 0
    local cx, cy, cz = sp.GetCameraPosition()
    for _, p in ipairs(list) do
        local age = now-p.born
        if age < p.life then
            nextIndex = nextIndex+1
            list[nextIndex] = p
            if age >= 0 then
                local u = age/p.life
                local v = age
                if not p.drift then
                    if p.tone then v = 1-(1-u)^2 end
                    if p.kind then v = 1-(1-u)^1.6 end
                end
                local x, z = p.x+p.vx*v, p.z+p.vz*v
                local y = p.y+p.vy*v - (p.g or 0)*v*v*.5
                if p.dorong then
                    local e = 1 - (1 - math.min(1, age/p.dorong))^3
                    x, y, z = x + p.bx*e, y + p.by*e, z + p.bz*e
                end
                if p.low then y = sp.GetGroundHeight(x,z)+p.size*(.1+v*.18) end
                if p.g and p.g > 0 then y = math.max(sp.GetGroundHeight(x,z)+p.size*.2, y) end
                if sp.IsSphereInView(x,y,z,p.size*3) then
                    p.drawX,p.drawY,p.drawZ,p.u = x,y,z,u
                    p.depth = (x-cx)^2+(y-cy)^2+(z-cz)^2
                    draw[#draw+1] = p
                end
            end
        end
    end
    for i = #list, nextIndex+1, -1 do list[i] = nil end
end

local function drawClouds(list, right, up)
    local function corner(p, w, h, u, v)
        gl.TexCoord(u,v)
        gl.Vertex(p.drawX + right[1]*w + up[1]*h, p.drawY + right[2]*w + up[2]*h, p.drawZ + right[3]*w + up[3]*h)
    end
    for _, p in ipairs(list) do
        local u = p.u
        local growth = p.easeGrowth and (1-(1-u)^2) or u
        local w = p.size * .5 * (1 + p.growth*growth)
        local h = p.low and w*.4 or w
        gl.MultiTexCoord(1, p.seed, p.tone, p.alpha*math.min(1,u*11)*(1-u)^1.3)
        corner(p,-w,-h,0,0); corner(p,w,-h,1,0); corner(p,w,h,1,1); corner(p,-w,h,0,1)
    end
end

local function gambarCahaya(now)
    local n = 0
    local CINCIN, SEG = 5, 20
    for _, p in ipairs(cahayaL) do
        local u = (now - p.born) / p.life
        if u < 1 then
            n = n + 1
            cahayaL[n] = p
            if u >= 0 and sp.IsSphereInView(p.x, sp.GetGroundHeight(p.x, p.z), p.z, p.r) then
                local naik = math.min(1, (now - p.born) / .08)
                local k = p.kuat * naik * (1 - u)^2
                -- titik grid kutub mengikuti tanah; terang jatuh (1 - d^2)^2 dari pusat
                local function titik(i, j)
                    local d = i / CINCIN
                    local a = j / SEG * tau
                    local x, z = p.x + math.cos(a) * d * p.r, p.z + math.sin(a) * d * p.r
                    local f = k * (1 - d * d)^2
                    gl.Color(1.0 * f, .55 * f, .2 * f, 1)
                    gl.Vertex(x, sp.GetGroundHeight(x, z) + 1, z)
                end
                for i = 0, CINCIN - 1 do
                    for j = 0, SEG - 1 do
                        if i == 0 then
                            titik(0, 0); titik(1, j); titik(1, j + 1)
                        else
                            titik(i, j); titik(i + 1, j); titik(i + 1, j + 1)
                            titik(i, j); titik(i + 1, j + 1); titik(i, j + 1)
                        end
                    end
                end
            end
        end
    end
    for i = #cahayaL, n + 1, -1 do cahayaL[i] = nil end
end

local function gambarKilat(now)
    local n = 0
    for i, p in ipairs(kilat) do
        local u = (now - p.born) / p.life
        if u < 1 then
            n = n + 1
            kilat[n] = p
            if u >= 0 and sp.IsSphereInView(p.x, p.y, p.z, p.r) then
                local cr, cg, cb = 1, .45, .12
                if p.putih then cr, cg, cb = 1, .95, .85 end
                local segmen = 24
                if p.cincin then
                    -- Pita tipis: tepi luar dan dalam bening, tengah terang.
                    local rad = p.r * (1 - (1 - u)^3) + 2
                    local lebar = math.max(1.5, p.r * .04)
                    local a0 = .6 * (1 - u)^2
                    for k = 0, segmen - 1 do
                        local s1, s2 = k / segmen * tau, (k + 1) / segmen * tau
                        local c1, d1, c2, d2 = math.cos(s1), math.sin(s1), math.cos(s2), math.sin(s2)
                        for _, sisi in ipairs({-1, 1}) do
                            local ro = rad + sisi * lebar
                            gl.Color(cr, cg, cb, a0)
                            gl.Vertex(p.x + c1 * rad, p.y, p.z + d1 * rad)
                            gl.Vertex(p.x + c2 * rad, p.y, p.z + d2 * rad)
                            gl.Color(cr, cg, cb, 0)
                            gl.Vertex(p.x + c2 * ro, p.y, p.z + d2 * ro)
                            gl.Color(cr, cg, cb, a0)
                            gl.Vertex(p.x + c1 * rad, p.y, p.z + d1 * rad)
                            gl.Color(cr, cg, cb, 0)
                            gl.Vertex(p.x + c2 * ro, p.y, p.z + d2 * ro)
                            gl.Vertex(p.x + c1 * ro, p.y, p.z + d1 * ro)
                        end
                    end
                else
                    local rad = p.r * (1 - .35 * u)
                    local a0 = (p.putih and .9 or .7) * (1 - u)^2.5
                    for k = 0, segmen - 1 do
                        local s1, s2 = k / segmen * tau, (k + 1) / segmen * tau
                        gl.Color(cr, cg, cb, a0)
                        gl.Vertex(p.x, p.y, p.z)
                        gl.Color(cr, cg, cb, 0)
                        gl.Vertex(p.x + math.cos(s1) * rad, p.y, p.z + math.sin(s1) * rad)
                        gl.Vertex(p.x + math.cos(s2) * rad, p.y, p.z + math.sin(s2) * rad)
                    end
                end
            end
        end
    end
    for i = #kilat, n + 1, -1 do kilat[i] = nil end
end

local function gambarGaris(now, maju)
    local n = 0
    for _, p in ipairs(garis) do
        local a = now - p.born
        local u = a / p.life
        local g = 9.8 * elmo
        local x, y, z = p.x + p.vx * a, p.y + p.vy * a - .5 * g * a * a, p.z + p.vz * a
        if u < 1 and y > sp.GetGroundHeight(x, z) - 2 then
            n = n + 1
            garis[n] = p
            if a >= 0 then
                local vx, vy, vz = p.vx, p.vy - g * a, p.vz
                local ex, ey, ez = x - vx * .09, y - vy * .09, z - vz * .09 -- ekor (uji Recoil: .06 terlalu pendek)
                -- lebar tegak lurus arah gerak dan arah pandang
                local dx, dy, dz = x - ex, y - ey, z - ez
                local px = dy * maju[3] - dz * maju[2]
                local py = dz * maju[1] - dx * maju[3]
                local pz = dx * maju[2] - dy * maju[1]
                local pl = math.sqrt(px * px + py * py + pz * pz)
                if pl > 1e-4 then
                    local w = p.w * elmo * .5 / pl
                    px, py, pz = px * w, py * w, pz * w
                    local panas = 1 - u
                    local cr, cg, cb = 1, .25 + .3 * panas, .02 + .1 * panas
                    gl.Color(cr, cg, cb, panas)
                    gl.Vertex(x + px, y + py, z + pz)
                    gl.Vertex(x - px, y - py, z - pz)
                    gl.Color(cr, cg * .6, cb, 0)
                    gl.Vertex(ex, ey, ez)
                end
            end
        end
    end
    for i = #garis, n + 1, -1 do garis[i] = nil end
end

local function drawSparks(list, hot)
    for _, p in ipairs(list) do
        if p.hot == hot then
            local x,y,z = p.drawX,p.drawY,p.drawZ
            local s = p.size * math.min(1, (1-p.u)*5)
            local a = p.u*7
            local dx, dz = math.cos(a)*s, math.sin(a)*s
            if hot then gl.Color(1,.48,.10, (1-p.u)*.9) else gl.Color(.10,.085,.07,1) end
            gl.Vertex(x+dx,y,z+dz); gl.Vertex(x-dz,y,z+dx); gl.Vertex(x-dx,y,z-dz)
            gl.Vertex(x-dx,y,z-dz); gl.Vertex(x+dz,y,z-dx); gl.Vertex(x+dx,y+s*2,z+dz)
            gl.Vertex(x+dx,y+s*2,z+dz); gl.Vertex(x-dz,y,z+dx); gl.Vertex(x-dx,y,z-dz)
        end
    end
end

function gadget:DrawWorld()
    gl.DepthTest(true)
    gl.DepthMask(false)
    gl.Blending(GL.SRC_ALPHA, GL.ONE)
    gl.BeginEnd(GL.TRIANGLES, gambarTracer)
    gl.Blending(GL.SRC_ALPHA, GL.ONE_MINUS_SRC_ALPHA)
    gl.DepthMask(true)
    gl.Color(1, 1, 1, 1)
    if #kilat > 0 or #garis > 0 or #cahayaL > 0 then
        local nowL = waktu(sp.GetGameFrame() + sp.GetFrameTimeOffset())
        gl.DepthMask(false)
        if #cahayaL > 0 then
            gl.Blending(GL.DST_COLOR, GL.ONE)
            gl.BeginEnd(GL.TRIANGLES, gambarCahaya, nowL)
        end
        gl.Blending(GL.SRC_ALPHA, GL.ONE)
        gl.BeginEnd(GL.TRIANGLES, gambarKilat, nowL)
        gl.BeginEnd(GL.TRIANGLES, gambarGaris, nowL, sp.GetCameraVectors().forward)
        gl.Blending(GL.SRC_ALPHA, GL.ONE_MINUS_SRC_ALPHA)
        gl.DepthMask(true)
        gl.Color(1, 1, 1, 1)
    end
    hancur.DrawOpaque()
    hancur.DrawShell()
    if not cloudShader or (#clouds == 0 and #fires == 0 and #sparks == 0) then return end
    local now = waktu(sp.GetGameFrame() + sp.GetFrameTimeOffset())
    local drawCloud, drawFire, drawBits = {}, {}, {}
    filter(clouds,now,drawCloud); filter(fires,now,drawFire); filter(sparks,now,drawBits)
    table.sort(drawCloud, function(a,b) return a.depth > b.depth end)
    table.sort(drawFire, function(a,b) return a.depth > b.depth end)
    gl.DepthTest(true)
    gl.Blending(false)
    gl.DepthMask(true)
    gl.BeginEnd(GL.TRIANGLES, drawSparks, drawBits, false)
    gl.DepthMask(false)
    gl.Blending(GL.SRC_ALPHA, GL.ONE_MINUS_SRC_ALPHA)
    local camera = sp.GetCameraVectors()
    gl.UseShader(cloudShader)
    gl.BeginEnd(GL.QUADS, drawClouds, drawCloud, camera.right, camera.up)
    if sphere and fireShader then
        gl.UseShader(fireShader)
        gl.Culling(GL.BACK)
        for _, p in ipairs(drawFire) do
            local u = p.u
            local alpha = (p.instant and 1 or math.min(1, u*12+.05)) * (1-u)^.75
            local s = p.size * (p.instant and 1 or math.min(1,u*4+.13)) * (1-.72*u^2)
            local kind = p.kind
            if kind == 3 then
                -- Bola api BAR: mengembang cepat (ease-out) lalu terus membesar pelan, tidak menyusut.
                alpha = math.min(1, u * 30 + .3)
                s = p.size * ((1 - (1 - math.min(1, u * 3.5))^3) * .85 + .15 + .12 * u)
                if p.mekar then
                    -- Api kejut v2 (demo): radius kR x (0,3 + 0,75 ease(t / 0,12 dtk) + 0,3 u). x1,35: mask shader
                    -- hanya menampilkan ±74% diameter bola (uji Recoil 2026-12-01), supaya ukuran tampak = demo.
                    s = 1.35 * p.size * (.3 + .75 * (1 - (1 - math.min(1, u * p.life / p.mekar))^3) + .3 * u)
                end
                kind = 3 + math.min(u, .99)
            end
            -- Api kejut menulis kedalaman selama fase api: tanpa ini AO layar (pasca_proses) menggelapkan tepi bangkai
            -- di bawahnya sehingga siluet unit tampak menembus bola api (uji Recoil 2026-12-01). Fase asap (u >= 0,55)
            -- kembali transparan supaya tepinya lembut.
            local padat = p.mekar and u < .55
            gl.Uniform(fireUniform, alpha, kind, padat and -(p.seed + 1) or p.seed)
            gl.DepthMask(padat and true or false)
            gl.PushMatrix()
            gl.Translate(p.drawX,p.drawY,p.drawZ)
            gl.Scale(s,s*(p.kind==1 and 1.15 or .94),s)
            gl.CallList(sphere)
            gl.PopMatrix()
        end
        gl.Culling(false)
        gl.DepthMask(false)
    end
    gl.UseShader(0)
    gl.Blending(GL.SRC_ALPHA, GL.ONE)
    gl.BeginEnd(GL.TRIANGLES, drawSparks, drawBits, true)
    gl.Blending(GL.SRC_ALPHA, GL.ONE_MINUS_SRC_ALPHA)
    gl.DepthTest(false)
    gl.Color(1,1,1,1)
end
