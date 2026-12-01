-- Kapasitas internal Recoil bukan batas ekonomi. Pakai stok pembuka sebagai acuan energi AI.
local energiAcuan = 2600
local M = {cadanganEnergi = energiAcuan * .75}

function M.bolehBangun(def, proyek, stokEnergi, lajuEnergi, stokBesi, tingkat)
    if proyek >= 2 or stokEnergi <= energiAcuan * .88
        or stokBesi > tingkat.stokPabrik * tingkat.ambangBesiKonverter then
        return false
    end
    -- Sisihkan biaya konstruksi dan 30 detik operasi untuk konverter yang belum beroperasi.
    local tarif = tonumber(def.customParams.konversi_energi)
    local tersedia = stokEnergi - M.cadanganEnergi + lajuEnergi * 30
    return tersedia >= (proyek + 1) * (def.energyCost + tarif * 30)
end

return M
