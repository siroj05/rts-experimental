local sp = Spring
local pi = math.pi
local M = {}

-- Busur menghadap sasaran. Kelompok jangkauan yang berdekatan memakai baris yang sama.
function M.posisi(anggota, x, z, tx, tz, radiusSasaran, artileriSet, minimum)
    local kelompok, urutan, hasil = {}, {}, {}
    local terisi = {}
    local function renggang(px, pz, lebar)
        for _, p in ipairs(terisi) do
            if (px - p.x)^2 + (pz - p.z)^2 < ((lebar + p.lebar) * .5 + 12)^2 then return false end
        end
        return true
    end
    for _, u in ipairs(anggota) do
        local def = UnitDefs[sp.GetUnitDefID(u)]
        local range = def.maxWeaponRange or 0
        if range > 0 then
            local k = math.floor(range / 80)
            local baris = kelompok[k]
            if not baris then
                baris = {unit = {}, range = range, lebar = 0, minimum = 0}
                kelompok[k], urutan[#urutan + 1] = baris, k
            end
            local lebar = math.max(def.xsize, def.zsize) * 8
            baris.unit[#baris.unit + 1] = {id = u, def = def.id, lebar = lebar}
            baris.range = math.min(baris.range, range)
            baris.lebar = math.max(baris.lebar, lebar)
            if artileriSet[def.id] then baris.minimum = math.max(baris.minimum, minimum) end
        end
    end
    table.sort(urutan)
    local hadap = math.atan2(z - tz, x - tx)
    local barisAda = 0
    for _, k in ipairs(urutan) do
        local b = kelompok[k]
        local r = math.max(b.minimum + 32, b.range * .84 + math.min(radiusSasaran * .5, 48))
        local sela = math.max(60, b.lebar + 24)
        -- Posisikan unit kiri/kanan sesuai posisi awalnya supaya perpindahan silang berkurang.
        for _, p in ipairs(b.unit) do
            local ux, _, uz = sp.GetUnitPosition(p.id)
            p.sudut = (math.atan2(uz - tz, ux - tx) - hadap + pi) % (2 * pi) - pi
        end
        table.sort(b.unit, function(a, p) return a.sudut < p.sudut or (a.sudut == p.sudut and a.id < p.id) end)
        local awal, isiBaris = 1, math.max(1, math.floor(r * pi * .72 / sela) + 1)
        while awal <= #b.unit do
            local jumlah = math.min(isiBaris, #b.unit - awal + 1)
            local geser = math.min(sela / r, pi * .72 / math.max(1, jumlah - 1))
            for i = 1, jumlah do
                local p = b.unit[awal + i - 1]
                local sudut = hadap + (i - (jumlah + 1) * .5) * geser
                for _, ubah in ipairs({0, -.14, .14, -.27, .27, -.46, .46, -.65, .65}) do
                    local a = sudut + ubah
                    local jarak = math.max(b.minimum + 24, r - math.abs(ubah) * 80)
                    local px, pz = tx + math.cos(a) * jarak, tz + math.sin(a) * jarak
                    if px > 16 and pz > 16 and px < Game.mapSizeX - 16 and pz < Game.mapSizeZ - 16
                        and renggang(px, pz, p.lebar) then
                        local py = sp.GetGroundHeight(px, pz)
                        if sp.TestMoveOrder(p.def, px, py, pz, 0, 0, 0, true, false) then
                            hasil[p.id] = {x = px, y = py, z = pz}
                            terisi[#terisi + 1] = {x = px, z = pz, lebar = p.lebar}
                            break
                        end
                    end
                end
            end
            barisAda = barisAda + 1
            awal, r = awal + jumlah, math.max(b.minimum + 32, r - 48)
        end
    end
    return hasil, barisAda
end

return M
