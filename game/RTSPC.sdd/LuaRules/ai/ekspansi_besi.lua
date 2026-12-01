-- Pemilihan spot untuk tugas ekstraktor AI. Satu instans menyimpan pesanan semua tim.
local sp = Spring
local M = {}

local function jarak2(x, z, a, b)
    return (x - a)^2 + (z - b)^2
end

function M.baru(ladang, jenisEkstraktor, unitTempur)
    local kelompok, pesanan, gagalJalur = {}, {}, {}
    for i, l in ipairs(ladang) do
        local dekat
        for _, k in ipairs(kelompok) do
            if jarak2(l[1], l[2], k.x, k.z) <= 440^2 then
                dekat = k
                break
            end
        end
        if not dekat then
            dekat = {x = l[1], z = l[2], spot = {}}
            kelompok[#kelompok + 1] = dekat
        end
        dekat.spot[#dekat.spot + 1] = {id = i, x = l[1], z = l[2]}
    end

    local o = {}
    local function perintahMasihAktif(p, frame)
        if not sp.ValidUnitID(p.unit) or sp.GetUnitTeam(p.unit) ~= p.tim then return false end
        if p.frame == frame then return true end
        local cmd, _, _, x, _, z = sp.GetUnitCurrentCommand(p.unit, -1)
        return cmd == -p.def and x == p.x and z == p.z
    end

    local function statusPesanan(daftar, frame)
        local n = 0
        for id, p in pairs(daftar) do
            if not perintahMasihAktif(p, frame) then
                daftar[id] = nil
            elseif not sp.GetUnitIsBuilding(p.unit) then
                n = n + 1
            end
        end
        return n
    end

    local function amanUntukBangun(c, x, z)
        local panas = c.panas(x, z)
        if panas <= 70 then return true end
        if panas > 150 then return false end
        for _, u in ipairs(sp.GetUnitsInCylinder(x, z, 320)) do
            if sp.AreTeamsAllied(c.tim, sp.GetUnitTeam(u)) and unitTempur[sp.GetUnitDefID(u)]
                and not sp.GetUnitIsBeingBuilt(u) then return true end
        end
        return false
    end

    local function jalurAman(c, moveID, sx, sy, sz, x, y, z)
        if jarak2(sx, sz, x, z) <= 48^2 then return true end
        local path = sp.RequestPath(moveID, sx, sy, sz, x, y, z, 48)
        if not path then return false end
        local titik = path:GetPathWayPoints()
        if not titik or not titik[1] then return false end
        local akhir = titik[#titik]
        if jarak2(akhir[1], akhir[3], x, z) > 80^2 then return false end
        for _, node in ipairs(titik) do
            local dx, dz = node[1] - sx, node[3] - sz
            local bagian = math.max(1, math.ceil(math.sqrt(dx * dx + dz * dz) / 120))
            for i = 1, bagian do
                if c.panas(sx + dx * i / bagian, sz + dz * i / bagian) > 150 then return false end
            end
            sx, sz = node[1], node[3]
        end
        return true
    end

    function o.cari(c, unit, frame, bolehLuar)
        local sekutu = sp.GetTeamAllyTeamID(c.tim)
        local daftar = pesanan[sekutu] or {}
        local n = statusPesanan(daftar, frame)
        if c.porsi then
            local batas = math.max(1, math.floor(#ladang * c.porsi))
            for _, tim in ipairs(sp.GetTeamList(sekutu)) do
                n = n + #sp.GetTeamUnitsByDefs(tim, jenisEkstraktor)
            end
            if n >= batas then return end
        end

        local sx, sy, sz = sp.GetUnitPosition(unit)
        local moveID = UnitDefs[sp.GetUnitDefID(unit)].moveDef.id
        local gagal = gagalJalur[unit] or {}
        gagalJalur[unit] = gagal
        local calon = {}
        for _, k in ipairs(kelompok) do
            local jarakKelompok = jarak2(sx, sz, k.x, k.z)
            for _, l in ipairs(k.spot) do
                if not daftar[l.id] and (not gagal[l.id] or gagal[l.id] <= frame) and (bolehLuar or c.wilayah(l.x, l.z))
                    and amanUntukBangun(c, l.x, l.z) then
                    local nilai = jarak2(sx, sz, l.x, l.z) + .3 * jarakKelompok
                    calon[#calon + 1] = {spot = l, nilai = nilai}
                end
            end
        end
        table.sort(calon, function(a, b)
            return a.nilai < b.nilai or (a.nilai == b.nilai and a.spot.id < b.spot.id)
        end)
        local jumlahJalur = 0
        for _, e in ipairs(calon) do
            local l = e.spot
            local x, y, z = c.tapak(c.def, l.x, l.z)
            if x then
                jumlahJalur = jumlahJalur + 1
                if jalurAman(c, moveID, sx, sy, sz, x, y, z) then return x, y, z, l.id end
                gagal[l.id] = frame + 12 * Game.gameSpeed
                if jumlahJalur >= 8 then return end
            end
        end
    end

    function o.pesan(c, unit, id, x, z, frame)
        local sekutu = sp.GetTeamAllyTeamID(c.tim)
        if not pesanan[sekutu] then pesanan[sekutu] = {} end
        pesanan[sekutu][id] = {unit = unit, tim = c.tim, def = c.def, x = x, z = z, frame = frame}
    end

    function o.tinjau(c, unit, frame)
        local daftar = pesanan[sp.GetTeamAllyTeamID(c.tim)]
        if not daftar then return end
        for id, p in pairs(daftar) do
            if p.unit == unit then
                if not perintahMasihAktif(p, frame) then
                    daftar[id] = nil
                elseif not sp.GetUnitIsBuilding(unit) and not amanUntukBangun(c, p.x, p.z) then
                    sp.GiveOrderToUnit(unit, CMD.STOP, {}, 0)
                    daftar[id] = nil
                end
                return
            end
        end
    end

    function o.hapus(unit)
        gagalJalur[unit] = nil
    end

    return o
end

return M
