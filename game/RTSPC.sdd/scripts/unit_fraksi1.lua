local sp = Spring
local def = UnitDefs[sp.GetUnitDefID(unitID)]
local rigF1 = VFS.Include("gamedata/rig_fraksi1.lua")
local rig = rigF1[def.name] or VFS.Include("gamedata/rig_fraksi2.lua")[def.name]
    or VFS.Include("gamedata/" .. def.name .. "-rig.lua") -- unit di luar dua tabel di atas (Heavy Tank F1)
local distant = (def.customParams.dasar or def.name) == "artileri_ringan" or def.customParams.lontar == "1"
local tembakSaatDiam = def.customParams.tembak_saat_diam == "1"
-- Batas elevasi untuk boleh menembak. Laras model tetap dibatasi rig sendiri (rig.min/max), tetapi Fraksi 2 memakai
-- batas tembak padanannya di Fraksi 1 supaya statistik cermin (uji 2026-11-28: rig Heavy -3° dan Medium F2 -5°
-- menolak sasaran di bawah lereng, -8,5°). Medium Tank Fraksi 1 memakai ±10° di scripts/medium_tank.lua.
local batasTembak = rig
local dasarNama = def.customParams.dasar or (def.name == "heavy_tank" and "medium_tank")
if dasarNama and not tembakSaatDiam then batasTembak = rigF1[dasarNama] or {min = -10, max = 10} end
if dasarNama == "medium_tank" then batasTembak = {min = -10, max = 10} end
local tembakMin = math.rad(batasTembak.min or -20)
local tembakMax = math.rad(batasTembak.max or 30)
-- Senjata langsung boleh menembak -25°..+35° walau laras model mentok lebih awal (bug user 2026-11-28: tank diam dengan
-- laras terangkat; pitch dari engine relatif ke badan sehingga di lereng melewati batas model). Artileri tetap.
if not distant then
    tembakMin, tembakMax = math.min(tembakMin, math.rad(-25)), math.max(tembakMax, math.rad(35))
end
local map = sp.GetUnitPieceMap(unitID)
local torso = rig.putar_badan
local turret = torso and piece(torso.bagian) or map.turret and piece("turret")
local yawMin, yawMax
if torso then
    yawMin, yawMax = math.rad(torso.min_deg), math.rad(torso.max_deg)
end
-- Meriam tetap (Tank Destroyer): skrip memutar badan yang diam ke sasaran dan baru menembak setelah lurus ±3°.
-- Tanpa ini peluru keluar 10-12° menyimpang dari arah laras (uji 2026-11-25).
local tetap = not distant and not turret and #def.weapons > 0
local putarBadan = (distant and not turret) or tetap
local lontar = (distant or tetap) and VFS.Include("gamedata/lontar.lua")
local barrel = map.laras and piece("laras")
local nano = map.nano and piece("nano")
local muzzle = map.moncong and piece("moncong")
-- Laras tambahan (moncong_2, moncong_3, ...) dipakai bergantian: tiap akhir burst (Rocket Robot) atau tiap
-- tembakan kalau customParams.ganti_moncong = "tembak" (Heavy Tank Fraksi 2).
local muzzles = {muzzle}
while map["moncong_" .. (#muzzles + 1)] do muzzles[#muzzles + 1] = piece("moncong_" .. (#muzzles + 1)) end
local gantiTiapTembak = def.customParams.ganti_moncong == "tembak"
local muzzleIndex = 1
local nextMuzzle = muzzle
local function gantiMoncong()
    if #muzzles < 2 then return end
    muzzleIndex = muzzleIndex % #muzzles + 1
    nextMuzzle = muzzles[muzzleIndex]
end
local turretSpeed = math.rad(tonumber(def.customParams.turret_speed) or 143)
local barrelSpeed = math.rad(60)
-- Laras yang dimodelkan sudah terangkat (Artileri F2: rig.netral 35,79°). Turn memakai selisih terhadap sudut ini.
local netral = math.rad(rig.netral or 0)
local function elevasiLaras(sudut) return -(sudut - netral) end
local idleLaras = distant and math.rad(math.max(15, rig.min or 15)) or netral
local axes = {x_axis, y_axis, z_axis}
local satuPutaran = 65536
local lurus = satuPutaran * 3 / 360
local putarPerFrame = putarBadan and math.max(1, math.floor(def.turnRate + .5))
local jangkauanLontar = putarBadan and WeaponDefs[def.weapons[1].weaponDef].range
local aimWatch
local sides = {}
for _, k in ipairs({"kiri", "kanan"}) do
    local roda = {}
    for i, entry in ipairs(rig.roda[k]) do roda[i] = {piece(entry[1]), entry[2]} end
    local trace = rig.track[k]
    if trace then
        local lanes = {}
        for i, name in ipairs(trace.fase) do lanes[i] = piece(name) end
        sides[k] = {roda = roda, lane = lanes, phase = 1, dist = 0, omega = 0,
                    pitch = trace.pitch, gauge = trace.jarak}
    end
end

local function track(side, travel)
    if not (math.abs(travel) >= .002) then travel = 0 end -- juga menyaring NaN
    side.dist = (side.dist + travel) % side.pitch
    -- Pembulatan float bisa membuat dist == pitch; batasi indeks fase ke 1..#lane.
    local nextPhase = math.min(#side.lane, math.max(1, math.floor(side.dist * #side.lane / side.pitch) + 1))
    if nextPhase ~= side.phase then
        Hide(side.lane[side.phase])
        Show(side.lane[nextPhase])
        side.phase = nextPhase
    end
    local omega = travel * Game.gameSpeed
    if omega == side.omega then return end
    for _, roda in ipairs(side.roda) do
        if omega == 0 then StopSpin(roda[1], x_axis, 0)
        else Spin(roda[1], x_axis, omega / roda[2], 0) end
    end
    side.omega = omega
end

local ban = {}
for i, data in ipairs(rig.ban or {}) do
    ban[i] = {putar = piece(data.roda), kemudi = data.kemudi and piece(data.kemudi),
        radius = data.radius, x = data.x, z = data.z, batas = math.rad(data.batas or 0), omega = 0}
end

local function gulirBan(laju, sudut)
    for _, roda in ipairs(ban) do
        local jarak = laju - sudut * roda.x
        local omega = math.abs(jarak) > .002 and jarak * Game.gameSpeed / roda.radius or 0
        if omega ~= roda.omega then
            if omega == 0 then StopSpin(roda.putar, x_axis, 0)
            else Spin(roda.putar, x_axis, omega, 0) end
            roda.omega = omega
        end
        if roda.kemudi then
            local yaw = math.abs(jarak) > .002 and math.atan(sudut * roda.z / jarak) or 0
            Turn(roda.kemudi, y_axis, math.max(-roda.batas, math.min(roda.batas, yaw)), math.rad(150))
        end
    end
end

local walk = rig.langkah
local legPieces, poses = {}, {}
if walk then
    for name, frames in pairs(walk.pose) do
        poses[#poses + 1] = {name = name, id = piece(name), frames = frames}
    end
    table.sort(poses, function(a, b) return a.name < b.name end)
elseif map.kaki_kiri_paha then
    local a,b,c,d = piece("kaki_kiri_paha", "kaki_kiri_betis", "kaki_kanan_paha", "kaki_kanan_betis")
    legPieces = {a,b,c,d}
end

local function stride(distance, weight)
    if walk then
        for _, p in ipairs(poses) do
            local frames = p.frames
            local at = (distance / walk.langkah) % 1 * (#frames - 2)
            local index = math.floor(at)
            local a, b, alpha = frames[index + 2], frames[index + 3], at - index
            for i, axis in ipairs(axes) do
                local neutral = frames[1]
                local offset = neutral[i] + weight * (a[i] + (b[i]-a[i])*alpha - neutral[i])
                Move(p.id, axis, offset)
                local j = i + 3
                if p.id ~= turret or axis ~= y_axis then
                    Turn(p.id, axis, neutral[j] + weight * (a[j] + (b[j]-a[j])*alpha - neutral[j]))
                end
            end
        end
    elseif #legPieces > 0 then
        local swing = math.sin(distance / 7.2 * (2 * math.pi))
        Turn(legPieces[1], x_axis, swing * .45 * weight)
        Turn(legPieces[2], x_axis, math.max(0, -swing) * .55 * weight)
        Turn(legPieces[3], x_axis, -swing * .45 * weight)
        Turn(legPieces[4], x_axis, math.max(0, swing) * .55 * weight)
    end
end

local function arahLontar(weapon, x, z, heading)
    local tx, _, tz = lontar.target(unitID, weapon)
    if not tx then return end
    local dx, dz = tx - x, tz - z
    local jarak = math.sqrt(dx * dx + dz * dz)
    if distant and jarak < lontar.jarakMin then return end
    local target = sp.GetHeadingFromVector(dx, dz)
    local selisih = (target - heading + satuPutaran / 2) % satuPutaran - satuPutaran / 2
    return jarak, selisih
end

local function putarKeSasaran(x, z, heading)
    local cmd = sp.GetUnitCurrentCommand(unitID)
    if (cmd and cmd ~= CMD.ATTACK and not (tetap and cmd == CMD.FIGHT)) or sp.GetUnitIsStunned(unitID) then return heading end
    local jarak, selisih = arahLontar(1, x, z, heading)
    if not jarak or jarak > jangkauanLontar or math.abs(selisih) <= lurus then return heading end
    -- Recoil dapat berhenti berputar saat sasaran masuk kerucut bidik 3D.
    -- Lanjutkan putaran sasis yang diam sampai azimut laras tetap selaras.
    local langkah = math.max(-putarPerFrame, math.min(putarPerFrame, selisih))
    local baru = (heading + langkah + satuPutaran / 2) % satuPutaran - satuPutaran / 2
    local _, atas = sp.GetUnitVectors(unitID)
    sp.SetUnitHeadingAndUpDir(unitID, baru, atas[1], atas[2], atas[3])
    return baru
end

local function gerak()
    local px, _, pz = sp.GetUnitPosition(unitID)
    local lastHeading = sp.GetUnitHeading(unitID)
    local distance, weight = 0, 0
    while true do
        Sleep(33)
        local x, _, z = sp.GetUnitPosition(unitID)
        local fx, _, fz = sp.GetUnitDirection(unitID)
        local heading = sp.GetUnitHeading(unitID)
        if not x or not fx or not heading then return end
        local dx, dz = x - px, z - pz
        if putarBadan and heading == lastHeading and math.abs(dx) + math.abs(dz) < .05 then
            heading = putarKeSasaran(x, z, heading)
        end
        if sides.kiri and sides.kanan then
            local roll = dx * fx + dz * fz
            local turn = ((heading - lastHeading + 32768) % 65536 - 32768) * (2 * math.pi / 65536)
            track(sides.kiri, roll - turn * sides.kiri.gauge)
            track(sides.kanan, roll + turn * sides.kanan.gauge)
        elseif #ban > 0 then
            local turn = ((heading - lastHeading + 32768) % 65536 - 32768) * (2 * math.pi / 65536)
            gulirBan(dx * fx + dz * fz, turn)
        else
            local step = math.sqrt(dx * dx + dz * dz)
            local before = weight
            weight = step > .015 and math.min(1, weight + .17) or math.max(0, weight - .13)
            distance = distance + step
            if before > 0 or weight > 0 then stride(distance, weight) end
        end
        px, pz, lastHeading = x, z, heading
    end
end

function script.Create()
    for _, side in pairs(sides) do
        for i = 2, #side.lane do Hide(side.lane[i]) end
    end
    if nano then sp.SetUnitNanoPieces(unitID, {nano}) end
    if barrel and rig.netral then Turn(barrel, x_axis, elevasiLaras(idleLaras)) end
    StartThread(gerak)
end

function script.StartBuilding() SetUnitValue(COB.INBUILDSTANCE, 1) end
function script.StopBuilding() SetUnitValue(COB.INBUILDSTANCE, 0) end
function script.AimFromWeapon() return barrel or turret or muzzle end
function script.QueryWeapon() return nextMuzzle end

local function kembali(weapon)
    SetSignalMask(0)
    local idle = 0
    while idle < 7 do
        Sleep(150)
        local target = sp.GetUnitWeaponTarget(unitID, weapon)
        idle = target and target ~= 0 and 0 or idle + 1
    end
    if turret then Turn(turret, y_axis, 0, turretSpeed) end
    if barrel then Turn(barrel, x_axis, elevasiLaras(idleLaras), barrelSpeed) end
    aimWatch = nil
end

local function masihBergerak()
    local vx, _, vz = sp.GetUnitVelocity(unitID)
    return vx and vx * vx + vz * vz > .02 ^ 2
end

function script.AimWeapon(weapon, heading, pitch)
    Signal(1)
    SetSignalMask(1)
    if tembakSaatDiam and masihBergerak() then return false end
    if distant then
        local x, _, z = sp.GetUnitPosition(unitID)
        local range, selisih = arahLontar(weapon, x, z, sp.GetUnitHeading(unitID))
        if not range or (not turret and math.abs(selisih) > lurus) then return false end
        pitch = lontar.sudut(range)
    elseif tetap then
        local x, _, z = sp.GetUnitPosition(unitID)
        local range, selisih = arahLontar(weapon, x, z, sp.GetUnitHeading(unitID))
        if not range or math.abs(selisih) > lurus then return false end
    elseif not turret and math.abs(heading) > math.rad(14) then
        return false
    end
    local min = math.rad(rig.min or -20)
    local max = math.rad(rig.max or 30)
    if torso and (heading < yawMin or heading > yawMax) then return false end
    if turret then Turn(turret, y_axis, heading, turretSpeed) end
    if barrel then Turn(barrel, x_axis, elevasiLaras(math.max(min, math.min(max, pitch))), barrelSpeed) end
    if not aimWatch and (turret or barrel) then
        aimWatch = true
        StartThread(kembali, weapon)
    end
    if turret then WaitForTurn(turret, y_axis) end
    if barrel then WaitForTurn(barrel, x_axis) end
    if tembakSaatDiam and masihBergerak() then return false end
    return pitch >= tembakMin and pitch <= tembakMax
end

if tembakSaatDiam then
    function script.BlockShot(weapon)
        if masihBergerak() then return true end
        local x, _, z = sp.GetUnitPosition(unitID)
        local jarak = arahLontar(weapon, x, z, sp.GetUnitHeading(unitID))
        return not jarak
    end
end

-- Dua laras bergantian punya thread hentakan sendiri agar laras lain tetap bisa pulih.
local hentakan = rig.recoil or {}
local recoilPieces = {}
if hentakan.pieces then
    for i, nama in ipairs(hentakan.pieces) do recoilPieces[i] = piece(nama) end
else
    recoilPieces[1] = hentakan.piece and piece(hentakan.piece) or barrel
end
local recoilJarak = hentakan.jarak or 1.6
local recoilPulih = hentakan.pulih or 7.5
local function recoil(recoilPiece, signal)
    Signal(signal)
    SetSignalMask(signal)
    Move(recoilPiece, z_axis, -recoilJarak, recoilJarak * 17.5)
    WaitForMove(recoilPiece, z_axis)
    Move(recoilPiece, z_axis, 0, recoilJarak * recoilPulih)
end

function script.Shot()
    local recoilIndex = #recoilPieces > 1 and muzzleIndex or 1
    local recoilPiece = recoilPieces[recoilIndex]
    if recoilPiece then StartThread(recoil, recoilPiece, 2 ^ recoilIndex) end
    if gantiTiapTembak then gantiMoncong() end
end

function script.EndBurst()
    if not gantiTiapTembak then gantiMoncong() end
end

function script.Killed() return 1 end
