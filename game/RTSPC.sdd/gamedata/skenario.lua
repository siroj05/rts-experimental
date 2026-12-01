-- Pasangkan skenario dengan peta yang sesuai supaya koordinatnya tidak terbawa.
local opsi = Spring.GetModOptions()
local berkas = {
    bukit = {"Central Hill 1v1 1.0", "gamedata/skenario/bukit.lua"},
    sungai = {"River Valley 1v1 1.0", "gamedata/skenario/sungai.lua"},
    pinus = {"Pine Crossing 4v4 1.0", "gamedata/skenario/pinus.lua"},
    hijau = {"Verdant Ridge 4v4 1.0", "gamedata/skenario/hijau.lua"},
    kapur = {"Limestone Valley 4v4 1.0", "gamedata/skenario/kapur.lua"},
}
local pilihan = berkas[opsi.skenario]
if not pilihan or Game.mapName ~= pilihan[1] then return nil end
local aturan = VFS.Include(pilihan[2])
-- Deathmatch berlaku pada semua skenario, termasuk start script dari versi lama.
if aturan then
    aturan.mode = "hancur"
    aturan.titik = {}
end
return aturan
