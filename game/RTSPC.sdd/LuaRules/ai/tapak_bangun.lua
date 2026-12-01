local sp = Spring
local arah = {[0] = {0, 1}, {1, 0}, {0, -1}, {-1, 0}}
local function jarak2(x, z, u, v) return (x - u)^2 + (z - v)^2 end

local function tapak(def, x, z, hadap, sela)
    local ud = UnitDefs[def]
    local hx, hz = ud.xsize * 4, ud.zsize * 4
    if hadap % 2 == 1 then hx, hz = hz, hx end
    sela = sela or 0
    return {x - hx - sela, z - hz - sela, x + hx + sela, z + hz + sela}
end

local function tumpang(a, b)
    return a[1] < b[3] and a[3] > b[1] and a[2] < b[4] and a[4] > b[2]
end

local function ruangPabrik(def, x, z, hadap, produk)
    local unit = UnitDefs[produk]
    local r = math.max(unit.xsize, unit.zsize) * 4
    local ax, az = unpack(arah[hadap])
    local a = tapak(def, x, z, hadap)
    local d = ax ~= 0 and (a[3] - a[1]) / 2 or (a[4] - a[2]) / 2
    -- Lebar mengikuti pintu dan ukuran produk. Sisakan ruang di luar pintu sampai unit bisa belok.
    local lebar = math.min(ax ~= 0 and (a[4] - a[2]) / 2 or (a[3] - a[1]) / 2, r + 24)
    local ox, oz = x + ax * (d + 80), z + az * (d + 80)
    local hx, hz = ax ~= 0 and 80 or lebar, az ~= 0 and 80 or lebar
    return {ox - hx, oz - hz, ox + hx, oz + hz}, d, r
end

local M = {}
function M.baru(pabrik, ladang)
    local o, pesanan = {}, {}
    local cekFrame

    function o.perbarui(frame)
        if cekFrame == frame then return end
        cekFrame = frame
        for id, p in pairs(pesanan) do
            local cmd, _, _, x, _, z = sp.GetUnitCurrentCommand(id)
            if cmd ~= -p.def or sp.GetUnitTeam(id) ~= p.tim or sp.GetUnitIsBuilding(id)
                or x ~= p.x or z ~= p.z then
                pesanan[id] = nil
            end
        end
    end

    function o.jumlah(tim, def)
        local n = 0
        for _, p in pairs(pesanan) do
            if p.tim == tim and p.def == def then n = n + 1 end
        end
        return n
    end

    function o.perintah(kerja, def, x, y, z, hadap)
        if not sp.GiveOrderToUnit(kerja, -def, {x, y, z, hadap}, 0) then return false end
        pesanan[kerja] = {tim = sp.GetUnitTeam(kerja), def = def, x = x, z = z, hadap = hadap}
        return true
    end

    function o.lahan(tim, def, x, z, hadap, sela, lindungiLadang)
        local dasar = tapak(def, x, z, hadap)
        local area = tapak(def, x, z, hadap, sela)
        local produk = pabrik[def]
        local keluar, tepi, radius
        if produk then keluar, tepi, radius = ruangPabrik(def, x, z, hadap, produk) end
        local luas = keluar and {math.min(area[1], keluar[1]), math.min(area[2], keluar[2]),
            math.max(area[3], keluar[3]), math.max(area[4], keluar[4])} or area
        if luas[1] < 0 or luas[2] < 0 or luas[3] > Game.mapSizeX or luas[4] > Game.mapSizeZ then return false end
        if #sp.GetFeaturesInRectangle(unpack(area)) > 0 or (keluar and #sp.GetFeaturesInRectangle(unpack(keluar)) > 0) then
            return false
        end

        local function menghalangi(d, ux, uz, f, sekutu)
            local a = tapak(d, ux, uz, f)
            return tumpang(area, a) or (keluar and tumpang(keluar, a))
                or (sekutu and pabrik[d] and tumpang(dasar, ruangPabrik(d, ux, uz, f, pabrik[d])))
        end
        for _, u in ipairs(sp.GetUnitsInRectangle(luas[1] - 280, luas[2] - 280, luas[3] + 280, luas[4] + 280)) do
            local d = sp.GetUnitDefID(u)
            local ud = UnitDefs[d]
            if ud and (ud.isBuilding or ud.speed == 0) then
                local ux, _, uz = sp.GetUnitPosition(u)
                if menghalangi(d, ux, uz, sp.GetUnitBuildFacing(u) or 0, sp.AreTeamsAllied(tim, sp.GetUnitTeam(u))) then
                    return false
                end
            end
        end
        for _, p in pairs(pesanan) do
            if sp.AreTeamsAllied(tim, p.tim) and menghalangi(p.def, p.x, p.z, p.hadap, true) then return false end
        end
        if lindungiLadang then
            for _, l in ipairs(ladang) do
                if jarak2(x, z, l[1], l[2]) < (math.max(area[3] - x, area[4] - z) + 40)^2 then return false end
            end
        end
        if keluar then
            local ax, az = unpack(arah[hadap])
            for d = tepi + radius, tepi + 160, 24 do
                local tx, tz = x + ax * d, z + az * d
                if not sp.TestMoveOrder(produk, tx, sp.GetGroundHeight(tx, tz), tz, ax, 0, az, true, false) then return false end
            end
        end
        return true
    end

    function o.jangkauan(kerja, x, y, z)
        local sx, sy, sz = sp.GetUnitPosition(kerja)
        local ud = UnitDefs[sp.GetUnitDefID(kerja)]
        local jarak = math.max(16, ud.buildDistance - 16)
        if jarak2(sx, sz, x, z) <= jarak^2 then return true end
        local path = ud.moveDef and sp.RequestPath(ud.moveDef.id, sx, sy, sz, x, y, z, jarak)
        local titik = path and path:GetPathWayPoints()
        local ujung = titik and titik[#titik]
        return ujung and jarak2(ujung[1], ujung[3], x, z) <= (jarak + 16)^2
    end

    return o
end

return M
