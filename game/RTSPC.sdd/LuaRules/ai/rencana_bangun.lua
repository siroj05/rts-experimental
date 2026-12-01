-- Menentukan jenis dan urutan tugas. Pemeriksaan koordinat dilakukan oleh pemilih tapak.
local M = {}

function M.pilih(c)
    local tugas = {}
    local function tambah(def, tujuan, tapak)
        tugas[#tugas + 1] = {def = def, tujuan = tujuan, tapak = tapak}
    end

    if c.perluEnergi and c.mampu(c.pompa) then tambah(c.pompa) end
    if c.bersihkan then tambah(nil, "bersihkan") end
    if c.markasDiserang and c.jumlah(c.menara) < c.batasMenara and c.mampu(c.menara, .5) then
        tambah(c.menara)
    end

    local kurang = false
    for _, b in ipairs(c.rencana) do
        if c.jumlah(b.def) < b.jumlah then
            kurang = kurang or not c.gagal[b.def]
        end
    end
    for _, b in ipairs(c.rencana) do
        local boleh = (not c.pulih or b.def == c.pulih or b.def == c.ekstraktor or b.def == c.pompa)
            and (b.def ~= c.ekstraktor or c.bisaEkspansi)
        if boleh and c.jumlah(b.def) < b.jumlah then
            if not c.mampu(b.def, .5) then break end
            tambah(b.def, nil, b.tapak)
        end
    end

    if not c.pulih then
        if c.perluPos and c.mampu(c.menara, .5) then tambah(c.menara, "pos") end
        if c.bisaEkspansi and c.mampu(c.ekstraktor, .5) then tambah(c.ekstraktor) end
        if c.perluPabrik and c.mampu(c.pabrik) then tambah(c.pabrik) end
        if c.bisaKonverter then tambah(c.konverter) end
        local jumlahRadar = c.jumlah(c.radar)
        local mulaiRadar = jumlahRadar == 0 and 360 or 540
        if jumlahRadar < c.batasRadar and c.waktu > 180 and c.jedaRadar > 40
            and (not kurang or c.waktu > mulaiRadar) and c.mampu(c.radar, .5) then
            tambah(c.radar)
        end
    end
    return tugas
end

return M
