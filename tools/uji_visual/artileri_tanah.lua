-- Jalankan lewat tools/uji_visual.py uji/bukit-1v1.txt <run> --opsi lawanuji=0.
-- Tembakan asli dari tiga unit, lalu tangkapan saat proyektil benar-benar hilang.
SHOTS = {{f = 1e9}}
local cases = {
    {name = "artileri_ringan", label = "artileri-f1", x = 800, z = 1640, distance = 420},
    {name = "artileri_ringan_f2", label = "artileri-f2", x = 800, z = 430, distance = 420},
    {name = "medium_tank", label = "meriam-kontrol", x = 590, z = 1100, distance = 200},
}
local phases = {{1, "kontak"}, {17, "pasir"}, {38, "turun"}, {88, "akhir"}}
local cheat, spawned, paced
local caseIndex, shotIndex, active = 1, 0, nil
local nextCaseFrame = 110
local pendingCapture
local drawOriginal = DrawScreen

local function setCamera(x, z)
    local s = Spring.GetCameraState()
    s.px, s.py, s.pz = x, Spring.GetGroundHeight(x, z), z
    if s.dist then s.dist = 440 end
    if s.height then s.height = 440 end
    Spring.SetCameraState(s, 0)
end

local function capture(frame, label)
    shotIndex = shotIndex + 1
    Spring.SendCommands("screenshot png")
    Spring.Echo(string.format("VISUAL, SHOT, %d, %s, frame=%d, fps=%d, unit=%d",
        shotIndex, label, frame, Spring.GetFPS(), #Spring.GetAllUnits()))
end

function DrawScreen(...)
    if drawOriginal then drawOriginal(...) end
    if pendingCapture then
        capture(Spring.GetGameFrame(), pendingCapture)
        pendingCapture = nil
    end
end

local function result(ok, message)
    Spring.Echo(ok and "ARTILERI_UJI LULUS " .. message or "ARTILERI_UJI GAGAL " .. message)
    Spring.Echo("VISUAL, SELESAI")
    Spring.SendCommands("quitforce")
    preUpdate = nil
end

preUpdate = function()
    local frame = Spring.GetGameFrame()
    if frame >= 8 and not paced then paced = true; Spring.SendCommands("setspeed 0.55") end
    if frame >= 20 and not cheat then cheat = true; Spring.SendCommands("cheat 1") end
    if frame >= 45 and not spawned then
        spawned = true
        for _, c in ipairs(cases) do
            Spring.SendCommands(string.format("give 1 %s 0 @%d,0,%d", c.name, c.x-c.distance, c.z))
            Spring.SendCommands(string.format("give 1 pengintai 0 @%d,0,%d", c.x+75, c.z-100))
        end
    end
    if not spawned or frame < nextCaseFrame then return end
    local case = cases[caseIndex]
    if not case then return result(true, "2 fraksi dan 1 kontrol") end
    if not active then
        for _, id in ipairs(Spring.GetTeamUnits(0)) do
            local def = UnitDefs[Spring.GetUnitDefID(id)]
            if def.name == case.name then
                active = {id = id, start = frame, phase = 1}
                setCamera(case.x, case.z)
                Spring.GiveOrderToUnit(id, CMD.ATTACK, {case.x, Spring.GetGroundHeight(case.x, case.z), case.z}, 0)
                break
            end
        end
        if not active then return result(false, "Unit tidak ditemukan: " .. case.name) end
    end

    if not active.projectile then
        for _, p in ipairs(Spring.GetVisibleProjectiles(Spring.GetMyAllyTeamID(), true, true, false)) do
            if Spring.GetProjectileOwnerID(p) == active.id then
                active.projectile = p
                Spring.GiveOrderToUnit(active.id, CMD.STOP, {}, 0)
                local def = WeaponDefs[Spring.GetProjectileDefID(p)]
                Spring.Echo(string.format("ARTILERI_UJI TEMBAK %s frame=%d profil=%s", case.label, frame,
                    def.customParams.fx_jejak or "?"))
                break
            end
        end
    end
    if active.projectile and not active.contact then
        local x, y, z = Spring.GetProjectilePosition(active.projectile)
        if x then
            active.x, active.y, active.z = x, y, z
        elseif active.x then
            active.contact = frame
            local deviation = math.sqrt((active.x-case.x)^2 + (active.z-case.z)^2)
            if deviation > 120 then return result(false, string.format("Benturan meleset %.1f elmo: %s", deviation, case.label)) end
            Spring.Echo(string.format("ARTILERI_UJI BENTUR %s frame=%d x=%.1f z=%.1f selisih=%.1f",
                case.label, frame, active.x, active.z, deviation))
        end
    end
    if active.contact then
        local phase = phases[active.phase]
        if phase and frame >= active.contact + phase[1] and not pendingCapture then
            pendingCapture = case.label .. "-" .. phase[2]
            active.phase = active.phase + 1
        elseif not phase and frame >= active.contact + 95 then
            caseIndex, active, nextCaseFrame = caseIndex + 1, nil, frame + 8
        end
    elseif frame > active.start + 440 then
        result(false, "Tidak ada benturan: " .. case.label)
    end
end
