function gadget:GetInfo()
    return {name = "Scenario Start", desc = "Spawns scenario starting units", layer = 1, enabled = true}
end

if not gadgetHandler:IsSyncedCode() then
    return
end

local skenario = VFS.Include("gamedata/skenario.lua")
if not skenario then return false end

local ekonomi = Spring.GetModOptions().ekonomi == "1"
local fraksi = VFS.Include("gamedata/fraksi.lua")

local function buat(nama, x, z, hadap, tim)
    return assert(Spring.CreateUnit(nama, x, Spring.GetGroundHeight(x, z), z, hadap, tim),
        "Failed to spawn " .. nama)
end

-- Menara pertahanan awal (✅ user 2026-11-29: "setiap tim dapet menara pertahanan 1 di base nya masing masing").
-- Dipasang di dalam zona perawatan markas (radius 368), menghadap ke tengah peta, menjauhi insinyur dan tank awal. Kalau
-- titik pertama terhalang, sudut digeser bergantian kiri/kanan sampai ketemu lahan yang sah.
local function menaraAwal(nama, x, z, team, awal)
    local def = UnitDefNames[nama]
    if not def then return end
    local cx, cz = Game.mapSizeX / 2 - x, Game.mapSizeZ / 2 - z
    local dasar = math.atan2(cz, cx)
    -- hadap ke tengah peta: 0 = +z, 1 = +x, 2 = -z, 3 = -x
    local hadap = math.abs(cx) > math.abs(cz) and (cx > 0 and 1 or 3) or (cz > 0 and 0 or 2)
    local hindari = {awal.insinyur, awal.tank}
    local ladang = skenario.ladang or {}
    for _, jarak in ipairs({150, 190, 120}) do
        for i = 0, 12 do
            local a = dasar + (i % 2 == 0 and 1 or -1) * math.ceil(i / 2) * .35
            local bx, by, bz = Spring.Pos2BuildPos(def.id, x + math.cos(a) * jarak, 0, z + math.sin(a) * jarak)
            local bebas = true
            for _, o in ipairs(hindari) do
                if o and (x + o[1] - bx)^2 + (z + o[2] - bz)^2 < 70^2 then bebas = false end
            end
            -- Jangan menutup deposit besi (ekstraktor harus tetap bisa dipasang).
            for _, t in ipairs(ladang) do
                if (t[1] - bx)^2 + (t[2] - bz)^2 < 64^2 then bebas = false end
            end
            if bebas and Spring.TestBuildOrder(def.id, bx, by, bz, hadap) == 2 then
                local id = buat(nama, bx, bz, hadap, team)
                -- Tanda menara gratis: tidak dihitung kuota menara AI (lawan_skenario punya()).
                Spring.SetUnitRulesParam(id, "menara_gratis", 1)
                return id
            end
        end
    end
    Spring.Echo("RTS_V3 starting tower: no free spot for team " .. team)
end

function gadget:GameStart()
    -- Recoil memerlukan kapasitas numerik. Tim menyimpan hasil produksi sepanjang ronde.
    local kapasitasTeknis = 1e9
    local gaia = Spring.GetGaiaTeamID()
    for _, tim in ipairs(Spring.GetTeamList()) do
        if tim ~= gaia then
            Spring.SetTeamResource(tim, "ms", kapasitasTeknis)
            Spring.SetTeamResource(tim, "es", kapasitasTeknis)
        end
    end
    for i, awal in ipairs(skenario.awal) do
        local team = i - 1
        local x, _, z = Spring.GetTeamStartPosition(team)
        local facing = awal.hadap
        if ekonomi then
            -- Unit awal mengikuti fraksi tim (modoption fraksi_<tim>).
            local function k(nama) return fraksi.kunci(team, nama) end
            buat(k("inti_komando"), x, z, facing, team)
            buat(k("robot_insinyur"), x + awal.insinyur[1], z + awal.insinyur[2], facing, team)
            if awal.tank then
                buat(k("medium_tank"), x + awal.tank[1], z + awal.tank[2], facing, team)
            elseif skenario.tankAwal then
                local tanda = i == 1 and 1 or -1
                buat(k("medium_tank"), x + tanda * skenario.tankAwal[1], z + tanda * skenario.tankAwal[2], facing, team)
            end
            menaraAwal(k("menara_pertahanan"), x, z, team, awal)
            Spring.SetTeamResource(team, "metal", 800)
            Spring.SetTeamResource(team, "energy", 2600)
        else
            for i = -1, 1 do
                buat(fraksi.kunci(team, "medium_tank"), x, z + i * 65, facing, team)
            end
        end
    end
    Spring.Echo(ekonomi and "RTS_V3_TEST_READY Headquarters and one engineer per team" or "RTS_V3_TEST_READY Three Medium Tanks per team")
end
