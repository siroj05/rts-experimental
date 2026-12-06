local sp = Spring
local fraksi = VFS.Include("gamedata/fraksi.lua")
local INFANTERI, ROKET = "robot_infanteri", "robot_roket"
local jenis = {}
for _, nama in ipairs({INFANTERI, ROKET}) do
    for _, def in ipairs(fraksi.semua(nama)) do jenis[def] = nama end
end

local function jarak2(x, z, a, b) return (x - a)^2 + (z - b)^2 end

return function(tim, bagian)
    local o, kiriman, tunda, puncak, kontak, anggotaKontak = {}, {}, {}, {}, {}, {}
    local kebutuhan = {}
    local terkirim, tiba, batal = 0, 0, 0

    function o.lepas(u)
        if kiriman[u] then batal, kiriman[u] = batal + 1, nil end
        tunda[u] = nil
    end

    function o.kebutuhan() return kebutuhan end

    function o.atur(regu, urut, cadangan, frame, boleh, jalur, pesan, terima, berangkat)
        kebutuhan = {}
        local tersedia = {}
        for _, u in ipairs(cadangan) do tersedia[u] = jenis[sp.GetUnitDefID(u)] end
        for u in pairs(kiriman) do
            if not tersedia[u] then o.lepas(u) end
        end
        for u, f in pairs(tunda) do if frame >= f or not tersedia[u] then tunda[u] = nil end end
        for id in pairs(puncak) do if not regu[id] then puncak[id] = nil end end

        local slot = {}
        for _, id in ipairs(urut) do
            local g = regu[id]
            if boleh(id, g) then
                local nInf, nRoket = 0, 0
                for _, u in ipairs(g.anggota) do
                    local nama = jenis[sp.GetUnitDefID(u)]
                    if nama == INFANTERI then nInf = nInf + 1 end
                    if nama == ROKET then nRoket = nRoket + 1 end
                end
                local jumlah = nInf + nRoket
                if jumlah >= 2 and jumlah * 2 >= g.n then
                    local sasaran = math.min(8, math.max(4, puncak[id] or 0, jumlah))
                    puncak[id] = sasaran
                    if jumlah < sasaran then
                        local roket = math.floor(sasaran / 3 + .5)
                        slot[id] = {sisa = sasaran - jumlah,
                            [INFANTERI] = math.max(0, sasaran - roket - nInf),
                            [ROKET] = math.max(0, roket - nRoket)}
                    end
                end

            end
        end

        local ikut, cadanganSiap = {}, {[INFANTERI] = 0, [ROKET] = 0}
        local function pakaiSlot(s, nama)
            s.sisa, s[nama] = s.sisa - 1, s[nama] - 1
        end
        for _, u in ipairs(cadangan) do
            local r, nama = kiriman[u], tersedia[u]
            if r then
                local g, s = regu[r.id], slot[r.id]
                if not s or s.sisa <= 0 or s[nama] <= 0 or frame >= r.batas then
                    o.lepas(u)
                else
                    local x, _, z = sp.GetUnitPosition(u)
                    if jarak2(x, z, g.cx, g.cz) <= 220^2 then
                        terima(u, r.id)
                        berangkat[#berangkat + 1] = u
                        kiriman[u], tiba = nil, tiba + 1
                        ikut[u] = true
                    elseif frame >= r.cek then
                        local aman = jalur({u}, g.cx, g.cz, g.kuat, r.jarak)
                        if aman == false then
                            o.lepas(u)
                        elseif aman then
                            pesan(u, g.cx, g.cz, r.id)
                            r.cek = frame + 5 * Game.gameSpeed
                        end
                    end
                    if kiriman[u] then ikut[u] = true end
                    if ikut[u] then pakaiSlot(s, nama) end
                end
                if not ikut[u] then tunda[u] = frame + 8 * Game.gameSpeed end
            end
        end

        for _, u in ipairs(cadangan) do
            local nama = tersedia[u]
            if nama and not ikut[u] and not tunda[u] then
                local x, _, z = sp.GetUnitPosition(u)
                local jarak = math.min(1550, UnitDefs[sp.GetUnitDefID(u)].speed * 30)
                local tujuan, dekat
                for _, id in ipairs(urut) do
                    local g, s = regu[id], slot[id]
                    if s and s.sisa > 0 and s[nama] > 0 then
                        local d = jarak2(x, z, g.cx, g.cz)
                        if d <= jarak^2 and (not dekat or d < dekat) then tujuan, dekat = id, d end
                    end
                end
                local g = tujuan and regu[tujuan]
                if g and jalur({u}, g.cx, g.cz, g.kuat, jarak) then
                    if dekat <= 220^2 then
                        terima(u, tujuan)
                        berangkat[#berangkat + 1] = u
                        tiba = tiba + 1
                    else
                        kiriman[u] = {id = tujuan, batas = frame + 38 * Game.gameSpeed,
                            cek = frame + 5 * Game.gameSpeed, jarak = jarak}
                        pesan(u, g.cx, g.cz, tujuan)
                    end
                    pakaiSlot(slot[tujuan], nama)
                    terkirim, ikut[u] = terkirim + 1, true
                end
            end
            if nama and not ikut[u] then cadanganSiap[nama] = cadanganSiap[nama] + 1 end
        end

        kebutuhan[INFANTERI], kebutuhan[ROKET] = -cadanganSiap[INFANTERI], -cadanganSiap[ROKET]
        for _, id in ipairs(urut) do
            local s = slot[id]
            if s and s.sisa > 0 then
                kebutuhan[INFANTERI] = kebutuhan[INFANTERI] + math.min(s.sisa, s[INFANTERI])
                kebutuhan[ROKET] = kebutuhan[ROKET] + math.min(s.sisa, s[ROKET])
            end
        end
        return ikut
    end

    function o.bertahan()
        kebutuhan = {}
        for u in pairs(kiriman) do o.lepas(u) end
    end

    function o.catatan(aktual)
        anggotaKontak = aktual
    end

    function o.kontak(u, frame)
        local id = bagian[u]
        local anggota = id and anggotaKontak[id]
        if not anggota or kontak[id] then return end
        local bot, jumlah = 0, 0
        for _, unit in ipairs(anggota) do
            if sp.ValidUnitID(unit) and not sp.GetUnitIsDead(unit) and bagian[unit] == id then
                jumlah = jumlah + 1
                if jenis[sp.GetUnitDefID(unit)] then bot = bot + 1 end
            end
        end
        kontak[id] = true
        if bot >= 2 and bot * 2 >= jumlah then
            sp.Echo(string.format("BOT_REGU kontak tim=%d frame=%d regu=%d bot=%d anggota=%d", tim, frame, id, bot, jumlah))
        end
    end

    function o.laporan()
        return string.format("balaBotDikirim=%d balaBotTiba=%d balaBotBatal=%d", terkirim, tiba, batal)
    end

    return o
end
