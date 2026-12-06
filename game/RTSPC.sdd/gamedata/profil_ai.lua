-- Tingkat AI skenario. 🟡 Angka usulan Claude 2026-11-24, disetel lewat tools/uji_ronde.py.
-- batasPasukan 1000 di semua tingkat (✅ user 2026-11-28: "AI juga batasnya 1000, selama AI belum sampe seribu biarin
-- aja"); batas unit tim 1000 dijaga LuaRules/Gadgets/batas_unit.lua.
-- Menara +1 di semua tingkat (bug user 2026-11-28: "tidak membuat pertahanan dan support"): Easy 1, Normal 2, Hard 3,
-- Expert 4. Hard dan Expert tanpa jatah menara (menara = false; ✅ user 2026-11-29: "untuk hard dan brutal tidak
-- ada sitem penjatahan"): AI memutuskan sendiri, dibatasi sumber daya saja.
-- interval: detik antar-keputusan. insinyur: jumlah Engineer Bot yang dijaga. batasPasukan: unit tempur maksimum
-- per tim. gelombang: unit yang dikumpulkan dulu sebelum dilepas ke titik (setelah menit pembuka). bantuan: unit
-- tambahan per titik yang diperebutkan. pabrik: jumlah Pabrik Kendaraan maksimum.
local profil = {
    easy = {
        nama = "Easy", ringkas = "Cautious expansion, late raids",
        interval = 4, insinyur = 1, batasPasukan = 1000, gelombang = 4, bantuan = 0, pabrik = 1, ekstraktor = 4, menara = 1, menaraLadang = 0, radar = 1,
        ekspansiJeda = 32, ekspansiLuarMulai = 300, besiPerInsinyur = 16, stokPabrik = 1500,
        porsiLadang = .30,
        ambangBesiKonverter = .80,
        raidMulai = 360, raidMinPasukan = 4, raidRegu = 1, raidMaks = 1, counter = .35,
        kekuatanRegu = 240,
        -- Jalur militer opsional (ai_militer=1).
        ambangSerang = .9, minSerang = 1500, raidMin = 99999,
        belajar = .35, -- belajar efektivitas unit dalam ronde (LuaRules/ai/belajar_unit.lua), lambat
    },
    normal = {
        nama = "Normal", ringkas = "Balanced expansion and attacks",
        interval = 2, insinyur = 2, batasPasukan = 1000, gelombang = 6, bantuan = 0, pabrik = 1, ekstraktor = 6, menara = 2, menaraLadang = 1, radar = 2,
        ekspansiJeda = 16, ekspansiLuarMulai = 150, besiPerInsinyur = 12, stokPabrik = 1200,
        porsiLadang = .80,
        ambangBesiKonverter = .80,
        raidMulai = 150, raidMinPasukan = 4, raidRegu = 2, raidMaks = 2, counter = .70,
        kekuatanRegu = 330,
        belajar = .6,
    },
    hard = {
        nama = "Hard", ringkas = "Fast expansion, strong counters",
        interval = 1, insinyur = 2, batasPasukan = 1000, gelombang = 6, bantuan = 1, pabrik = 2, ekstraktor = 8, menara = false, menaraLadang = 2, radar = 3,
        ekspansiJeda = 8, ekspansiLuarMulai = 75, besiPerInsinyur = 8, stokPabrik = 1000,
        raidMulai = 90, raidMinPasukan = 3, raidRegu = 3, raidMaks = 4, counter = 1,
        kekuatanRegu = 450,
        hatiHati = true, bersihkan = true,
        ambangBesiKonverter = .99,
        belajar = .85,
    },
    -- Otak Expert (LuaRules/ai/otak_brutal.lua): ingatan, dendam, mode dari skor, berburu ekonomi/markas musuh,
    -- serbuan berkumpul, mundur untuk diperbaiki, belajar efektivitas unit dan gaya main per peta.
    expert = {
        nama = "Expert", ringkas = "Early raids and field repairs",
        interval = 1, insinyur = 3, batasPasukan = 1000, gelombang = 6, bantuan = 1, pabrik = 2, ekstraktor = 8, menara = false, menaraLadang = 3, radar = 3,
        ekspansiJeda = 6, ekspansiLuarMulai = 45, besiPerInsinyur = 8, stokPabrik = 1000,
        raidMulai = 60, raidMinPasukan = 2, raidRegu = 4, raidMaks = 8, counter = 1.15,
        kekuatanRegu = 450,
        -- ✅ User 2026-12-04 ("boleh A+C", keluhan: "AI gapernah menyerbu dalam bentuk kelompok besar"), acuan BARb:
        -- gabungBesar = regu kecil yang aman menyusul regu lebih besar di dekatnya tanpa batas ukuran (bukan hanya regu lemah).
        -- serbuSemua = rencana serbu markas memanggil semua regu ke satu titik kumpul dan berangkat saat kekuatan gabungan
        -- >= serbuRasio x ancaman di markas sasaran dan >= serbuMin besi.
        gabungBesar = true, gabungJarak = 2600,
        serbuSemua = true, serbuRasio = 1.5, serbuMin = 2400,
        pengintaiAwal = true,
        ambangBesiKonverter = .99,
        otak = "brutal", belajar = 1, mundur = true, hatiHati = true, bersihkan = true,
        garisDepan = true, perebut = 4, gelombangAwal = 3,
        -- Deathmatch (militer.lua): serang hanya grup yang tidak lebih kuat; kabur kalau panas musuh > 1,3x regu.
        ambangSerang = .8, kaburSerang = 1.3,
    },
}

-- Start script lama tetap memilih tingkat yang sama.
profil.brutal = profil.expert
return profil
