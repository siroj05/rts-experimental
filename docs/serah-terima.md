# Serah terima untuk agen berikutnya

Untuk model AI (Claude, GPT) atau orang yang melanjutkan proyek tanpa riwayat percakapan. Baca seluruhnya sebelum mengubah apa pun.

## 1. Urutan baca
1. `CLAUDE.md` (aturan proyek) atau `AGENTS.md` (aturan GPT/Codex, mode A dan B).
2. Dokumen ini.
3. `docs/tahapan.md`: rencana 0–10, status, keputusan user.
4. `README.md`: fitur, peta, cara bangun ulang aset, hasil uji lama.
5. Arsip `../rts-pc-v2` (Unity) dan `../rts-pc` (Rust/Three.js): sumber angka unit, aset asli, dan efek.

## 2. Peta kode
Game adalah paket Lua `game/RTSPC.sdd` (Recoil memuatnya sebagai game `RTSPC.sdd`). Skala **8 elmo = 1 m**.

- `gamedata/`
  - `defs.lua` menggabungkan `unit/markas.lua`, `unit/medium_tank.lua`, dan `fraksi1.lua` (statistik 8 unit + bangunan, dikonversi dari angka V2).
  - `senjata/`, `explosions.lua`, `lontar.lua` (balistik, jarak minimum artileri).
  - `profil_ai.lua` memuat Easy, Normal, Hard, dan Expert beserta interval keputusan dan batas pasukan. `brutal` adalah alias bagi start script lama.
  - `skenario.lua` memilih skenario dari modoption `skenario` + nama peta dan menetapkan Deathmatch. `skenario/<nama>.lua` berisi ladang besi (`ladang`), posisi awal (`awal`), dan rencana bangun AI (`lawan`). Koordinat titik lama dipakai untuk denah dan waypoint fixture.
  - `rig_*`, `pintu_pabrik*.lua`, `mesin_kendaraan.lua`: data animasi dan suara.
- `LuaRules/Gadgets/` (synced kecuali efek):
  - `mulai_skenario.lua` memunculkan unit awal. `deathmatch.lua` menghitung Command Core tersisa dan menetapkan pemenang. `lawan_skenario.lua` menjalankan AI skenario melalui `buatPengendali()`.
  - `ladang_besi.lua` membatasi satu ekstraktor per ladang. `markas_rawat.lua` mengatur zona perawatan HQ.
  - `lintasan_meriam.lua` koreksi gravitasi meriam dan busur artileri; `tujuan_tank_ringan.lua` perbaikan tujuan Move.
  - Efek: `efek_tempur_v2.lua` (moncong, jejak, ledakan, asap bangkai), `efek_benturan_tanah.lua` (flipbook benturan); `lod_unit.lua` model ringan berdasar jarak; `suara_mesin_kendaraan.lua`.
- `LuaUI/`: `main.lua` (kamera awal, kontrol pertandingan), `hud.lua` (Deathmatch, hasil, seleksi, perintah, produksi, sumber daya, minimap), `menu_jeda.lua` (Esc).
- `scripts/`: skrip animasi unit (turret, laras, roda, pintu pabrik).
- `menu/RTSPCMenu.sdd/LuaMenu/main.lua`: menu skirmish (pilih peta dan tingkat AI).
- `tools/`: impor model/LOD/suara dari V2, pembuat peta (PyMapConv, Blender), `build_windows.py`, uji headless (`uji_balance.py`, `uji_kontrol.py`), dan uji visual grafis (`uji_visual.py`).
- `maps/`: `.sdz` peta + `mapinfo-*.lua`. Peta: Central Hill 1v1, River Valley 1v1, Pine Crossing 4v4, Verdant Ridge 4v4.

## 3. Perintah
- Pasang engine: `powershell -NoProfile -ExecutionPolicy Bypass -File .\setup.ps1` (ke `.deps/`).
- Main lewat menu: `Uji Bukit 1v1.cmd`. Langsung: `uji-bukit.ps1 -Langsung | -Tempur | -Sungai`.
- **Uji visual** (grafis, screenshot + fps): `python tools/uji_visual.py <start-script> <nama> [--hook tools/uji_visual/<hook>.lua] [--spectator] [--opsi k=v]`. Hasil di `.cache/uji-visual/<nama>/shot-NN-*.png`. Hook bawaan `umum.lua` (10 menit, kamera ke pertempuran terpanas); `bentrok.lua` (pasukan campuran dipaksa bentrok di Central Hill, pakai `uji/bukit-1v1.txt --opsi lawanuji=0`).
- **Uji ronde AI vs AI** (headless, statistik tiap menit): `python tools/uji_ronde.py <start-script> --nama x --semua-ai --seed 1 2 3 [--menit 25] [--opsi uji_lacak=1]`. `uji_lacak=1` mencatat posisi dan perintah insinyur tiap 30 dtk.
- Uji balance lama (Biru skrip): `python tools/uji_balance.py --seed 1 2 3`. Uji kontrol: `python tools/uji_kontrol.py [--case ...]`.
- Paket Windows: `python tools/build_windows.py` mengambil isi dari commit `HEAD`. Tambahkan `--workspace` untuk membundel runtime yang sedang aktif di workspace, termasuk berkas baru yang tidak diabaikan Git.
- Graph kode: `/graphify . --update` (lihat `graphify-out/GRAPH_REPORT.md`).

## 4. Jebakan yang sudah ditemui
- `/cheat` harus aktif satu frame sebelum `/give`; dikirim bersamaan, give ditolak ("cheats required").
- Di `LuaUI/main.lua` hanya ada satu fungsi global `Update`; hook yang mendefinisikan ulang `Update` menimpa yang sebelumnya. Bungkus fungsi lama, jangan timpa.
- Recoil 2026.09.03 mengabaikan `--window` kalau `Fullscreen=1` di `springsettings.cfg`; atur lewat cfg.
- Uji visual dengan `Spectator=1` di 4v4 membuat tim 0 tidak dikendalikan siapa pun (AI skenario melewati tim 0).
- PyMapConv 0.6.3: `--help` rusak dan selalu keluar dengan kode 1 setelah kompilasi; periksa hasil `.smf/.smt`.
- Graphify tidak membaca simbol di file data Lua (`return {...}`) maupun fungsi di dalam closure (`lawan_skenario.lua`), dan bisa salah menyambung fungsi lokal bernama sama di file berbeda (mis. `mulai()`).
- AI: tapak berpohon lolos `TestBuildOrder` (=2) tetapi insinyur harus reclaim pohonnya dulu dan bisa macet lama; selalu periksa `GetFeaturesInRectangle`.
- Perintah 90 di log = `CMD.RECLAIM`.
- Mask gambar engine unit: bit 1 = pass utama, bit 16 = bayangan. `lod_unit.lua` hanya mematikan bit 1.
- `UnitIconDist` dikali radius unit; nilai bawaan 200 berarti tank baru jadi ikon ±5.000 elmo.
- Hook `tools/uji_visual` tanpa SHOTS langsung keluar; untuk hook berbasis waktu, isi SHOTS dengan entri penahan `f = 1e9`.
- Kompilasi peta (PyMapConv) gagal "'nvdxt.exe' is not recognized" kalau environment punya `NoDefaultCurrentDirectoryInExePath=1` (diset di shell agen). Jalankan generator dengan variabel itu di-unset.
- Kunci rumput mapinfo yang benar: `grass = {bladeHeight, bladeWidth, bladeWaveScale, bladeColor}`. Kunci `grassBladeHeight` dkk. diabaikan diam-diam. Verdant Ridge sudah memakai kunci tahap 5 melalui `tools/poles_peta.py`.
- `tools/buat_pine_crossing.py compile` menulis ulang `gamedata/skenario/pinus.lua`; ubah konstanta di generator, bukan hanya file hasilnya.
- PowerShell `Get-Content`/`Set-Content` merusak UTF-8 tanpa BOM; pakai `[IO.File]` atau Python.

## 5. Status
Lihat `docs/tahapan.md`.

## 6. Protokol kerja bergantian
**Saat mulai:** baca bagian 7, lalu `git status` dan `git log --oneline -10`. File berubah yang belum di-commit bisa milik agen sebelumnya: jangan dibuang.
**Selama kerja:** satu langkah kecil sekali jalan: ubah, uji (headless dan/atau visual), catat di `docs/tahapan.md`.
**Sebelum berhenti (termasuk saat limit hampir habis):** tulis catatan di bagian 7 (paling atas): tanggal, agen, selesai, setengah jalan (file mana, langkah berikut persisnya), hasil uji, yang menunggu keputusan user. Commit hanya kalau user minta, dan hanya file milikmu.

## 7. Catatan sesi (terbaru di atas)
### 2026-12-06, Claude — Pemulihan folder rts-pc-v3 + Marksman Robot masuk Robot Factory F1

- Folder `rts-pc-v3` sempat terhapus tidak sengaja (user mau menghapus v2). Dipulihkan: clone `rts-experimental` di commit `0abb07c` → isi `game/RTSPC.sdd` dari ekstrak exe 2026-12-04 17:41 (`%LOCALAPPDATA%/RTS PC v3/a0019437e68e`) → docs dari sisa folder (`../rts-pc-v3-sisa-terhapus/docs`) → replay perubahan Codex 2026-12-04 17:58–20:01 WIB dari log sesi Codex (Riot Tank F1/F2 + aset diekspor ulang dari `blender-assets`, produksi counter `lawan_skenario.lua`, `bala_bot.lua`, `garis_depan.lua`, `gerak_regu.lua`, `potret(warna_asli)` di `tools/buat_potret_hud.py`) → replay edit Claude (gelombang serbu, glass cannon, pilihan C). Isi file hasil replay dicocokkan dengan semua pembacaan file di transkrip: 0 baris beda. `.deps` dipasang ulang lewat `setup.ps1`.
- Yang tidak kembali: isi `.cache` lama (log uji, screenshot, harness duel, kandidat GPT lain) dan `dist/`. Link di docs yang menunjuk ke `.cache/...` banyak yang mati. Harness `.cache/ai-anti-swarm/` dibangun ulang dari log.
- ✅ User 2026-12-06 ("lanjut" setelah usulan statistik): **Marksman Robot** (`robot_skirmisher`) aktif di Robot Factory F1 saja. 170 HP, 90 besi / 300 energi, 9 dtk, Coil Rifle 110 dmg / 3,2 dtk / 48 m, lawan berat ×0,8, bangunan ×0,6, kelas armor infanteri. Field baru `kerucut` di `fraksi1.lua` (sudut bidik senjata, Marksman 180). Rig `gamedata/robot_skirmisher-rig.lua`, suara sementara salinan suara tembak Tank Destroyer.
- Uji: Recoil grafis Central Hill, Marksman + Riot F1/F2 + Anti-Swarm muncul tanpa galat Lua. Uji counter Codex `infanteri` dan `berat` memberi hasil sama dengan catatan 2026-12-04. Expert 4v4 Limestone Valley seed 1 (`jalankan.py kapur 1`) mencapai 30 menit tanpa galat Lua, kontak pertama 3:59 (sama dengan ronde Codex), bala bot 17 dikirim / 11 tiba / 6 batal, Riot 3 + 3, Anti-Swarm 16 F1 + 29 F2 (naik karena bobot dasar pilihan C). AI belum memproduksi Marksman karena unit ini belum masuk `bobotRobot`. Duel Marksman belum dijalankan.
- Jebakan: `tools/uji_ronde.py` tidak menulis `TextureMemPoolSize`, jadi Limestone Valley gagal dimuat (pool 512 MB). Pakai `.cache/ai-anti-swarm/jalankan.py kapur 1` atau tambahkan setelan pool seperti `tools/uji_visual.py`.

### 2026-12-05, Claude — Blockout Marksman Robot F1 (skirmisher)
- ✅ User meminta satu skirmisher F1 dibuat di Blender, dengan bentuk dan senjata bebas. Hasilnya blockout robot dengan senapan koil panjang, 1.676 segitiga, ukuran 2,58 × 1,10 × 1,93 m.
- Dibuat di Blender background lewat skrip, bukan MCP, karena Blender user sedang dipakai.
- Rincian ada di [robot-skirmisher-fraksi-1.md](robot-skirmisher-fraksi-1.md). Tahap detail dan rig jalan juga sudah selesai: 3.340 segitiga, dengan demo jalan 81 frame. Mesh game dan bake 2K juga sudah selesai: 3.340 segitiga, nol UV bertumpuk. Bangkai (1.002 segitiga) dan paket kandidat Recoil di `.cache/kandidat/fraksi-1/robot-skirmisher/` juga sudah selesai. Statistik menunggu persetujuan user, dan integrasi ke game belum dikerjakan.

### 2026-12-04, Claude — Robot glass cannon ala BAR

- ✅ User 2026-12-04 ("gua pilih versi bar penuh"), keluhan: robot hampir tanpa kontribusi. Acuan BAR (repo BAR commit 3ad740d9): Pawn/Grunt ±1,7 DPS/besi dan 6,5–6,9 HP/besi, jarak 180–215. Stout/Brute 0,35 DPS/besi dan 8–8,5 HP/besi, jarak 350. `armordefs.lua` BAR tanpa pengali damage bot vs tank.
- `gamedata/fraksi1.lua` (F2 ikut lewat padanan): Infantry damage 8 → 15 per peluru (DPS 16 → 30, 0,75/besi), HP 120 → 130. Rocket damage 45 → 80 (DPS lawan berat 22,5 → 40), HP 110 → 220. Jarak keduanya 38 → 26 m (208 elmo). Pengurang lawan tank berat dan bangunan dihapus (field baru `lawanBangunan`). Keputusan jarak 2026-11-27 diganti.
- Duel headless terkontrol, besi setara ±1.200, arena datar Limestone Valley (1400, 10960), tiap kasus dua sisi, AI mati, FIGHT ulang ke pusat lawan tiap 3 dtk. Lama: robot kalah 9/12 (menang hanya lawan Light Tank dan satu TD). Baru: robot menang 11/12 dengan sisa 20–45% besi. Counter tetap berlaku: Riot menang 4/4 (lama 4/4), Anti-Swarm menang 3/4 (lama 4/4). Harness: scratch `duel/duel.lua` + `jalankan.py`, log di `.cache/duel-robot/`.
- Pilihan C (✅ user 2026-12-04, "iya gua setuju pilihan C kerjakan"), `LuaRules/Gadgets/lawan_skenario.lua`: pabrik robot ikut `tingkat.pabrik` (Hard/Expert 2 + 2, Easy/Normal 1 + 1), pagu porsi robot 35% saat besi macet dihapus, bobot dasar Riot 1 dan Anti-Swarm 0,7 (acuan Leveler BARb 0,30, skala kita ±3,4x) yang ikut meluruh per unit diproduksi.
- Ronde headless Limestone 4v4 Expert seed 1, 30 menit, statistik robot baru + pilihan C, tanpa error Lua, 4–4 HQ. Produksi gabungan kedua fraksi: robot 486 dari 768 unit tempur (63%) dan ±27% besi (acuan Codex 44% unit dan ±12% besi). Riot 6 (acuan 3), Anti-Swarm 45 (acuan 5). Robot masih sedikit sampai menit 10 karena pabrik robot dibangun sesudah ekstraktor ketiga. Skrip `duel/ronde.py` + `produksi.lua`, log `.cache/duel-robot/ronde-c/`.
### 2026-12-04, Claude — Serbuan gelombang Expert ala BARb

- ✅ User 2026-12-04 ("boleh A+C"; keluhan "AI gapernah menyerbu dalam bentuk kelompok besar"). Hanya Expert (flag `gabungBesar`, `gabungJarak`, `serbuSemua`, `serbuRasio`, `serbuMin` di `gamedata/profil_ai.lua`).
- A: `gabungRegu` di `LuaRules/ai/garis_depan.lua` sekarang juga membuat regu yang sudah "cukup" menyusul regu lebih besar yang aman dalam ±26 dtk perjalanan (maks 2.600 elmo), tanpa batas ukuran. Regu lemah tetap memakai aturan lama, termasuk kembali ke titik siap.
- C: `calonSerbu` menilai semua regu sebagai satu pasukan (min 8 unit, ≥ 2.400 besi, ≥ 1,5× ancaman di HQ sasaran). Semua regu dipanggil ke satu titik kumpul. Titik kumpul pindah ke titik siap jika posisi regu terkuat panas, karena unit FIGHT yang menuju garis depan tersangkut bentrokan. Laju tidak dikunci ke unit terlambat selama kumpul. Batas kumpul 2 menit dan gelombang tetap berangkat dengan 50% anggota setelah 1,5 menit. Log `serbu markas ... gelombang`, laporan `serbuTerbesar`.
- Uji jendela Recoil Limestone Valley 4v4, seed 1, delapan Expert F1 vs F2, penonton, 12×, sampai 30:00, tanpa error Lua, 4–4 HQ. Acuan Codex (`spectator-bala-bot-4v4-20261204-195320`): 27 serbu, maks 8 unit, rata 4,8. Versi awal (`tonton-gelombang-4v4`): 8 serbu, maks 32, rata 16,6, 15 batal kumpul. Revisi (`tonton-gelombang-4v4-r2`): 12 serbu, maks 34, rata 17,7, 3 batal. Runner: skrip scratch `tonton_ronde.py` (salinan `start.txt` acuan, `spring.exe --window`).
- Belum: koordinasi gelombang antar-AI sekutu (tiap AI masih menyerbu sendiri), dan uji seed lain.
### 2026-12-04, Codex — Uji spectator bala bantuan 4v4

- Ronde ulang melalui jendela Recoil di Limestone Valley, seed 1, Fraksi 1 vs Fraksi 2, delapan AI Expert. Pemain terverifikasi sebagai spectator. Kecepatan awal disetel 12×. Pencatatan berhenti pada frame 54.000, lalu jendela dijeda dan tetap terbuka.
- Pada 30 menit kedua kubu masih memiliki empat HQ. F1 membuat 230 unit tempur dan menyisakan 102, F2 membuat 328 dan menyisakan 204. Catatan terakhir seluruh tim menunjukkan 22 dari 38 penugasan bala bantuan tiba, 14 batal dan dua masih berjalan. Tidak ada galat Lua. [Log](../.cache/uji-ronde/spectator-bala-bot-4v4-20261204-195320/uji.log) · [Produksi per tim](../.cache/uji-ronde/spectator-bala-bot-4v4-20261204-195320/produksi-per-tim.csv) · [Tangkapan akhir](../.cache/uji-ronde/spectator-bala-bot-4v4-20261204-195320/screenshots/screen_2026-12-04_12-59-38-395.png).

### 2026-12-04, Codex — Bala bantuan untuk regu bot

- Robot Factory AI mengisi slot Infantry dan Rocket Robot pada regu yang sedang aktif. Produksi memperhitungkan bot yang sudah ada di cadangan, antrean, dan perjalanan. Bot menyusul dengan pemeriksaan jalur Recoil dan baru dihitung sebagai anggota sesudah tiba.
- Uji grafis Central Hill menunjukkan penolakan rute panas dan kedatangan bot setelah jalur aman. Dua ronde Expert 4v4 pada Limestone Valley mencapai 30 menit tanpa galat Lua. Revisi mengirim 36 bot dan mencatat 22 kedatangan. Porsi Infantry naik dari 39% ke 54% dan median bot saat kontak pertama tetap dua. [Cara kerja, render, dan rincian uji](ai-bala-bot.md).

### 2026-12-04, Codex — Produksi AI Riot Tank dan Anti-Swarm ala BARbarian

- User meminta meniru keputusan produksi BAR. Riot Tank F1/F2 masuk Vehicle Factory dengan statistik yang sudah disetujui, potret camo, bangkai, serta rig kemudi dari kandidat. AI menggunakan biaya musuh terlihat, nilai counter yang sudah dimiliki dan dipesan, serta pagu 30% dengan lantai 200 besi. Riot punya tambahan respons terhadap raider.
- Sepuluh kasus terkontrol lulus. Expert 4v4 di Limestone Valley mencapai 30 menit tanpa error Lua dengan kedua kubu masih memiliki empat HQ. Revisi menghasilkan 3 Riot dan 2 Anti-Swarm F1, serta 5 Riot dan 1 Anti-Swarm F2. Kedua jenis unit absen pada produksi acuan. Anti-Swarm pertama muncul di akhir ronde sehingga frekuensi masih perlu dinilai dengan seed lain.
- [Acuan BAR, aturan produksi, CSV per tim dan hasil grafis](produksi-ai-anti-gerombolan.md).

### 2026-12-04, Codex — Anti-Swarm Robot masuk Robot Factory

- User meminta F1 menembak lebih cepat dalam 10 detik, lalu meminta lanjut. Pabrik kedua fraksi menampilkan Anti-Swarm Robot. F1 memakai 470 HP dan rentetan dua laras bergantian, F2 420 HP dan satu laras dengan area lebih lebar. Model hidup dan bangkai disalin dari kandidat teruji.
- Definisi ada di `gamedata/unit/robot_anti_swarm.lua`. Kelas sasaran Infantry dan Rocket Robot mewarisi damage senjata lain sebelumnya. Dua rig merekam putar badan atas ±90° dan hentakan masing-masing laras. Kartu HUD menampilkan damage ke Infantry, dengan potret memakai camo aset.
- Uji grafis Central Hill lulus klik produksi kedua pabrik, jalan, bidik dan tembak samping, 140 vs 100 peluru per 10 detik, pergantian laras F1, serta kemunculan bangkai. Bobot produksi AI tetap. Belum commit. [Rincian, skrip uji, dan tangkapan](kalibrasi-anti-swarm.md#integrasi-recoil).

### 2026-12-03, Codex — Jarak antar-Medium Tank saat konvoi

- User meminta perbaikan setelah dua tank terlihat menembus badan satu sama lain. `gamedata/defs.lua` memakai `separationdistance` 18 elmo untuk Medium Tank F1 dan 32 elmo untuk Medium Tank F2. Recoil memakai nilai terbesar dari dua unit yang berdekatan. Nilai ini dipasang pada Medium untuk membatasi dampak pada rombongan.
- Uji grafis dan headless Central Hill. Dua Medium Tank serta Light Tank yang menyusul Medium Tank diuji pada kedua fraksi di koridor 6 m, tikungan 90°, dan saat tank depan berhenti mendadak. Seluruh 12 pengujian mencatat nol irisan pada kotak batas bodi. Semua pasangan keluar dari koridor. Pengukuran memakai kotak badan tanpa laras. Kriteria keluar dari koridor dihitung terpisah dari ketepatan titik tujuan.
- Semua rombongan campuran F2 melewati celah 8 m. Waktu simulasi sampai unit terakhir berubah dari 34,93 ke 49,33 detik untuk 50 unit, dan dari 66,67 ke 113,33 detik untuk 200 unit. Dua Light Tank tanpa Medium dan model lain berada di luar kalibrasi ini.
- [Sebelum](../.cache/uji-konvoi-kondisi-visual/screenshots/rem-f2.png) · [Sesudah](../.cache/uji-konvoi-final-visual/screenshots/rem-f2.png) · [Log Light dan Medium](../.cache/uji-konvoi-aktif/hasil.log) · [Log dua Medium](../.cache/uji-konvoi-aktif_sedang/hasil.log) · [Log 50 unit](../.cache/uji-konvoi-aktif_50/hasil.log) · [Log 200 unit](../.cache/uji-konvoi-aktif_200/hasil.log).

### 2026-12-03, Claude — HUD gelap kolom kiri, acuan Sanctuary: Shattered Sun
- ✅ User: "warna hud dan jarak tepi, dan ukuran hud referensi game sanctuary shattered sun bisa? coba lu riset sampai ke warna juga", lalu "terapkan semuanya". Acuan: satu-satunya screenshot resmi Steam yang memuat HUD (pre-alpha v0.0.54, 1920 × 1080); ukuran dan warna diukur dari piksel. Panel menempel tepi, semua panel unit di kolom kiri bawah (±14% lebar), tanpa panel tengah, grid perintah tombol bulat berkode warna, latar hampir hitam `#020202`–`#121212`, teks `#E6E6EC`, energi biru `#4080B3`, massa tembaga `#A87640`. Belum ada sumber HUD versi terbaru mereka.
- `LuaUI/hud.lua`: palet gelap (panel `0.05,0.06,0.07` α 0,88, aksen biru `0.24,0.56,0.84`, Iron tembaga, Energy biru). Kolom kiri `KOLOM = 176` (selebar minimap): info unit 176 × 100 (potret, HP, jangkauan, "Building N%") atau grid bangun 176 × 150 (3 kolom potret 47 px, 2 baris, gulir), di atas grid perintah 5 kolom tombol bulat r 15 berikon. Kategori warna: gerak hijau, serang merah, sikap biru, antrean/kerja tembaga. Fire/Move Stance memakai titik status, sakelar On memakai cincin biru, perintah aktif cincin putih. Pabrik tetap tanpa grid perintah; Repeat/Wait jadi tombol bulat kecil di kepala panel. Panel tengah (`layout.tengah`) dihapus; pesan pindah ke tengah bawah, petunjuk dan kartu info muncul di kanan kolom.
- `tools/buat_ikon_perintah.py` (baru) → `LuaUI/ikon_perintah/*.png`: 14 glyph putih 64 × 64 buatan sendiri.
- `LuaUI/menu_jeda.lua`: palet gelap yang sama.
- ✅ User: "punya dia bagus indicator mineralnya" (potongan indikator sumber daya Sanctuary), lalu "terapin tapi pakai warna kita saat ini". Panel sumber daya kanan atas (204 × 50, menempel tepi) kini dua baris blok rata tanpa bingkai: ikon | pemasukan `+x` (biru gelap) | pemakaian `-x` (abu) | stok + segitiga saldo (hijau ▲ naik, merah ▼ turun). Tooltip per baris berisi pemasukan, pemakaian, laju bersih, dan stok. `bacasumber` kini menyimpan `masuk` dan `keluar`. [Zoom uji](../.cache/uji-visual/hud-sumber-1/zoom.png).
- ✅ User: "warna tim acak, tapi kalau gua default biru". Warna slot pemain bawaan Blue dan pilihannya disimpan. Warna AI diacak tiap menu Skirmish dibuka: saling beda dan beda dari warna pemain (8 warna untuk 8 slot). Tingkat dan fraksi tetap disimpan per peta. Jebakan: di LuaMenu Recoil `math.random` tidak mengikuti `math.randomseed`, dan angka Lua adalah float sehingga `os.time()` terbulatkan ±128 detik. Pengacak memakai LCG modulus 30269 yang di-seed jam/menit/detik `os.date` dan `os.clock`. [Dua kali buka menu](../.cache/uji-menu/warna-acak-8/banding.png).
- ✅ User: "terapin di menu skirmish". `menu/RTSPCMenu.sdd/LuaMenu/main.lua` memakai palet gelap yang sama (latar `0.04,0.05,0.06`, tile `0.11,0.13,0.15`, pilihan biru `0.12,0.31,0.48`). Teks "HQ" di penanda memakai hitam/putih tetap sesuai terang warna tim; titik Iron di peta diberi tepi gelap supaya terbaca di peta terang. [1v1](../.cache/uji-menu/menu-gelap-2/shot-00.png), [4v4 + palet](../.cache/uji-menu/menu-gelap-1/shot-01.png).
- Uji Central Hill 1280 × 720 tanpa error Lua: [pabrik](../.cache/uji-visual/hud-gelap-1/shot-00-pabrik.png), [kolom kiri 4 kasus](../.cache/uji-visual/hud-gelap-1/lembar-kiri.png), [hover perintah dan kartu](../.cache/uji-visual/hud-gelap-hover/lembar.png). Menu jeda belum difoto. Belum di-commit.
### 2026-12-03, Claude — Grid produksi ala BAR dan kontras panel
- ✅ User: "untuk list unit saat milih pabrik gaperlu pake nama sama harga, gaperlu pake card juga, langsung foto2 bergrid list unit, kalau banyak bisa scroll kebawah, setiap mouse hover dikasih tau harganya, referensi game bar". Tab Production/Build di `LuaUI/hud.lua` (`gambarGrid`) kini grid potret 74 × 74 tanpa teks. Hover langsung memunculkan "Nama · iron · energy", info lengkap tetap muncul setelah 1 detik. Badge antrean di pojok potret. Roda mouse di atas grid menggulir per baris (`hud.MouseWheel`, diteruskan dari `LuaUI/main.lua`), dengan scrollbar bila baris melebihi tinggi panel. Tab Orders tidak berubah.
- Revisi ✅ user: "dibuat 3 baris kekanan maksimal, trus bisa scroll kebawah, hud selection vehicle factorynya hapus aja, langsung aja diisi list unit trus atasnya label vehicle factory". Bila unit terpilih punya daftar bangun (pabrik atau Engineer Bot), panel Selection kiri diganti `gambarDaftarBangun`: panel 244 × 186 dengan nama unit dan label Production/Build, grid 3 kolom potret 70 × 70, dua baris terlihat, gulir roda mouse per baris dan scrollbar. Panel tengah hanya Orders. Petunjuk harga dan kartu info muncul di atas panel kiri. Uji gulir lulus (`hud.MouseWheel` → baris 2–3 tampil): [pabrik setelah gulir](../.cache/uji-visual/hud-grid-2/shot-00-pabrik-hover.png), [Engineer Bot](../.cache/uji-visual/hud-grid-2/shot-01-pabrik-gulir.png).
- ✅ User: "maksud gua jangan dikasih jarak dengan tepi nya, dibuat menempel semua". Semua panel HUD menempel ke tepi jendela (`M = 0` di `panelPos`), panel kiri dan tengah bersebelahan tanpa celah. Pesan dan petunjuk diposisikan relatif ke panel bawah. [Uji 1600 × 900](../.cache/uji-visual/hud-tepi-2/shot-01-pabrik-gulir.png).
- ✅ User: "iya sembunyiin aja" (panel Orders untuk pabrik). Pabrik tidak lagi menampilkan panel tengah. Kepala panel kiri berisi tombol Repeat (sorot saat On) dan Wait, baris status (unit diproduksi + persen, kekurangan sumber daya merah, "Queue N"), dan bar progres di potret unit yang sedang dibuat. Rally tetap klik kanan tanah, stance memakai bawaan. Panel kiri 244 × 196. [Pabrik dengan antrean dan Repeat](../.cache/uji-visual/hud-pabrik-1/shot-00-pabrik-produksi.png).
- ✅ User: "warna putihnya tuh pucat bgt" (panel UI). HUD, menu jeda, dan menu Skirmish: latar panel sedikit abu, bingkai/tile lebih gelap, sorotan biru lebih jenuh, garis aksen biru di atas panel HUD.
- Uji Central Hill 1280 × 720 tanpa error Lua: [grid + harga](../.cache/uji-visual/hud-grid-1/shot-00-grid.png), [info 1 detik](../.cache/uji-visual/hud-grid-1/shot-01-hover-harga.png), [Engineer Bot](../.cache/uji-visual/hud-grid-1/shot-03-insinyur.png), [menu](../.cache/uji-menu/kontras-1/shot-00.png). Gulir belum teruji karena daftar terpanjang (7) muat satu baris (12 kolom). Belum di-commit.
### 2026-12-03, Claude — Slot tim per pemain, HUD skor dan sumber daya ringkas
- ✅ User: "hud yang tengah gua kurang suka, terlalu gede, mineral dibuat kolom atas bawah dengan iconnya, dibuat kecil kecilan aja, menu gua kurang suka layoutnya, harusnya team itu dipilihnya per team mulai dari team siapa, tingkat kesulitan, dan warna".
- Menu Skirmish (`menu/RTSPCMenu.sdd/LuaMenu/main.lua`): pilihan tingkat global dan fraksi per kubu diganti daftar slot. TEAM 1 (kubu pemain) di atas, TEAM 2 di bawah. Tiap baris punya fraksi (klik untuk ganti), tingkat AI (panah kiri/kanan), dan warna (palet 8 warna). ↑↓ mengubah tingkat semua AI. Pengaturan disimpan per peta di `RTSPCSkirmishSlots_<peta>`. Start script menerima `RgbColor` per tim, `tingkat_ai_<tim>`, dan `fraksi_<tim>`; `tingkat_ai` diisi tingkat AI pertama. Penanda HQ di peta memakai warna slot.
- ✅ Palet warna tim usulan Claude disetujui user 2026-12-03 ("gua setuju palet warna usulan lu"): Blue, Red, Teal, Orange, Gold, Violet, Pink, White (tanpa hijau supaya tidak tenggelam di rumput). Bawaan tetap biru untuk kubu pemain dan merah untuk lawan.
- HUD (`LuaUI/hud.lua`): panel Deathmatch 300 × 42 satu baris (TEAM 1 / TEAM 2 dengan strip dan bar warna tim, tujuan pindah ke tooltip). Sumber daya 160 × 54 di kanan atas, Iron di atas dan Energy di bawah dengan ikon batang besi dan petir. Layar hasil memakai "Team 1/2 wins" dengan strip warna pemenang.
- `LuaUI/main.lua`: warna kubu HUD dibaca dari `Spring.GetTeamColor` tim pertama tiap kubu. Play Again membawa `tingkat_ai_<tim>` dan warna tim.
- Uji: `tools/uji_menu.py` 1v1, 4v4, dan palet terbuka tanpa error ([1v1](../.cache/uji-menu/tim-slot-1/shot-01.png), [4v4 + palet](../.cache/uji-menu/tim-slot-1/shot-02.png)). Start script hasil menu diperiksa di `.cache/uji-menu/tim-slot-skrip/uji.log`. HUD Central Hill dengan warna teal/oranye 1280 × 720 tanpa error Lua: [HUD](../.cache/uji-visual/hud-ringkas-2/shot-00-hud-pabrik.png). Layar hasil dan menu jeda belum difoto ulang. Belum di-commit.

### 2026-12-03, Codex — Data Limestone Valley untuk peluncur Skirmish

- Peluncur `uji-bukit.ps1` menyalin arsip peta, skenario, start script, dan mapinfo Limestone Valley ke instalasi lokal saat membuka Skirmish. Berkas dicek terhadap entri peta di menu.
- User membatalkan eksperimen HUD putih beserta potret camo percobaan. Menu dan HUD final mengikuti commit `ef2ae43`.

### 2026-12-03, Codex — Ekonomi produksi dan Medium Artillery AI

- ✅ User meminta adaptasi pilihan tingkat ekonomi ala BARbarian di Vehicle Factory dan uji F1 vs F2 sebagai penonton. AI mempunyai tiga campuran produksi mulai dari pemasukan efektif 0, 7, dan 12 besi/detik. Pemasukan efektif dibatasi kemampuan energi selama 30 detik memakai rasio biaya energi/besi 3,5. Medium Artillery tersedia setelah ambang 7, dengan batas 2 lalu 4 per tim dan tambahan bobot sesuai jumlah menara musuh yang diketahui. Cadangan besi dibelanjakan bertahap seperti produksi sebelumnya.
- Light dan Medium Artillery berbagi jalur pengepungan dan formasi tembak. AI memakai jangkauan masing-masing unit untuk slot tembak dan menjaga jarak tembak minimum artileri. Light Artillery tetap diprioritaskan untuk tugas jaga radar atau ladang sendiri.
- Uji grafis Limestone Valley seed 1, AI Expert F1 melawan F2, 4v4, penonton, setelan 12×. Snapshot di frame 54.000, jendela dipause di frame 54.001. Empat HQ per fraksi masih berdiri. F1/F2 menyelesaikan 261/336 unit tempur, 30/23 insinyur, dan 187/234 bangunan. Ada 89/196 unit tempur tersisa. Medium Artillery naik dari 0/0 pada uji acuan menjadi 5/12. Medium Artillery menembakkan 427/402 peluru (F1 menembak rentetan), dengan 5/119 peluru dibidik ke pertahanan dari luar jangkauan senjatanya dan 4/58 kejadian damage pada bangunan bersenjata.
- [Produksi per tim](../.cache/uji-ronde/produksi-artileri-expert-window-1/produksi-per-tim.csv) · [Snapshot tiap lima menit](../.cache/uji-ronde/produksi-artileri-expert-window-1/produksi-per-5-menit.csv) · [Log jendela Recoil](../.cache/uji-ronde/produksi-artileri-expert-window-1/uji.log).

### 2026-12-03, Codex — Sensus produksi Expert 4v4

- Uji Limestone Valley Deathmatch seed 1 memisahkan F1 di tim 0–3 dan F2 di tim 4–7. Kedelapan tim aktif sebagai AI Expert. Jendela Recoil berjalan dengan target 12× dan mencapai frame 54.000. Kontak tempur pertama pada 3:59,1. Kedua fraksi masih memiliki empat HQ saat pengambilan data. Rekap jendela cocok dengan salinan headless pada snapshot 5, 10, 15, dan 20 menit.
- Produksi selesai F1/F2 berjumlah 267/306 unit tempur, 35/28 insinyur, dan 197/201 bangunan. Light Tank 15/14, Medium Tank 29/40, Heavy Tank 41/48, Tank Destroyer 48/45, dan Rocket Robot 84/86. Kedua fraksi menghasilkan nol Medium Artillery. Unit selesai yang kemudian hancur tetap dihitung. Pada menit 30, masih ada 88/177 unit tempur aktif dan masing-masing empat Command Core.
- [Produksi per tim](../.cache/uji-ronde/produksi-expert-f1-vs-f2-30m-window-1/produksi-per-tim.csv) · [Snapshot tiap lima menit](../.cache/uji-ronde/produksi-expert-f1-vs-f2-30m-window-1/produksi-per-5-menit.csv) · [Log jendela Recoil](../.cache/uji-ronde/produksi-expert-f1-vs-f2-30m-window-1/uji.log).

### 2026-12-03, Codex — Kalibrasi Light Tank sebagai raider

- ✅ User meminta kalibrasi Light Tank supaya perannya jelas dan dipakai AI. Kedua fraksi memakai 440 HP, 120 besi, 420 energi, waktu buat 12 detik, 7,4 m/s, akselerasi 5,2 m/s², putar badan 145°/detik dan pandangan 42 m. Jangkauan meriam 28 m dan reload 1,65 detik. Damage nominal 44 ke unit ringan, 22 ke armor berat dan struktur, serta 39,6 ke Iron Extractor, Oil Pump dan Iron Converter.
- AI memberi bobot produksi tambahan saat menyiapkan raid, mendahulukan Light Tank untuk kuota raid, mengelompokkannya dalam regu tersendiri, dan memberi perintah serang saat target ekonomi terlihat dan masuk jangkauan. Pembobotan gaya Expert mengambil kelas armor dari UnitDef.
- Uji damage Recoil lulus untuk seluruh target ekonomi, serta HQ, menara, dan pabrik sebagai kontrol. Limestone Valley Expert 4v4 seed 1 hingga menit 15 menghasilkan 16 Light Tank, empat perintah serang langsung ke bangunan ekonomi, 36 benturan, dan dua bangunan ekonomi dihancurkan. Kedua fraksi mencatat benturan. Headless melaporkan atlas groundFX saat pemuatan, sementara simulasi selesai. Uji grafis Central Hill menampilkan stat dan bonus ekonomi di kartu produksi. [Log Expert](../.cache/uji-ronde/light-tank-expert-final-1/uji.log) · [Kartu Light Tank](../.cache/uji-visual/light-tank-hud/shot-00-light-tank.png).
- Satu duel frontal Central Hill dengan 600 besi per pihak. Kelima Light Tank F2 hancur, sementara dua Medium Tank F1 bertahan dengan total 1.369,8 HP. [Log duel](../.cache/uji-visual/light-tank-duel/infolog.txt).

### 2026-12-03, Codex — Kelas Light dan Medium Tank

- Light Tank F1 dan F2 masuk armor `ringan` dan tampil sebagai “Fast flanking tank”. Medium Tank tetap masuk armor `berat` dan tampil sebagai “Frontline tank”. AI menghitung armor lawan dari UnitDef untuk pembobotan produksi. Biaya, HP, mobilitas, meriam, dan roster pabrik menggunakan angka yang sama.
- Uji Recoil Central Hill lulus untuk roster, kelas dan damage nominal di kedua fraksi. Contoh meriam Light Tank memberi 50 damage nominal ke armor ringan dan 30 ke armor berat. Dua kartu produksi F2 lulus cek visual. [Light Tank](../.cache/uji-visual/kelas-tank/shot-00-light-tank.png) · [Medium Tank](../.cache/uji-visual/kelas-tank/shot-01-medium-tank.png) · [Log](../.cache/uji-visual/kelas-tank/infolog.txt).

### 2026-12-03, Codex — Hentakan dan jejak artileri

- ✅ Permintaan user. Model Recoil Medium F2 memisahkan tabung dari dudukan elevasi dan soket. Hanya tabung yang mundur 15 cm. Kecepatan awal semua peluru artileri dinaikkan 1,6×. Jejak asap memakai kepulan tipis berdurasi 0,45 detik, dan kilatan moncong 0,07 detik.
- Uji grafis Central Hill lulus. Medium F2 mencapai sasaran uji 120 m dalam 3,23 detik dengan dudukan dan soket stabil saat recoil. Medium F1 tetap menembakkan rentetan tiga peluru pada 120 dan 150 m. [Catatan dan screenshot](medium-artileri-fraksi-2.md#revisi-hentakan-dan-jejak-peluru).

### 2026-12-03, Codex — Integrasi Medium Artillery F2

- ✅ User “gua setujui statistiknya, integrasikan ke game”. Model dan bangkai `medium_artileri_f2`, rig dan atlas kandidat dipasang di game. Vehicle Factory F2 punya kartu produksi. Gerak 3,8 m/s, turret 360°, satu peluru standar 115 tiap 3 detik, jangkauan 30–150 m, diameter splash 11 m dan sebaran hingga radius 9 m. Senjata berbagi suara dan efek keluarga artileri.
- Uji Recoil Central Hill lulus produksi dan bangkai, sembilan tembakan ke belakang tanpa putar sasis, asal peluru di soket, serta pembatas tembak saat berjalan dan di bawah 30 m. [Rincian, screenshot dan hasil uji](medium-artileri-fraksi-2.md#integrasi-ke-game).

### 2026-12-03, Codex — Paket kandidat Medium Artileri F2

- Paket `medium_artileri_f2` siap di `.cache/kandidat/fraksi-2/medium-artileri/`. Hidup 5.912 segitiga tersimpan dan 4.568 per pose Recoil. Bangkai 1.171 setelah pembersihan satu segitiga duplikat. Uji visual lulus untuk tiga warna, 168 pergantian fase track, empat arah turret, elevasi 55°, soket dan bangkai. Pendaftaran roster dan perilaku bidik F2 menyusul. [Paket dan uji](medium-artileri-fraksi-2.md#paket-kandidat-recoil).

### 2026-12-03, Codex — Bangkai Medium Artileri F2

- Bangkai satu mesh, 1.172 segitiga, atlas PBR 1K, tanpa emisi dan mask tim. Audit buka ulang lulus untuk UV, tekstur terkemas, dan 205 frame model hidup. Barisan 1:1 dibuka di Blender. Menunggu penilaian untuk ekspor kandidat. [File dan render](medium-artileri-fraksi-2.md#bangkai-untuk-penilaian).

### 2026-12-02, Codex — UV dan bake 2K Medium Artileri F2

- Atlas 2048² dan sembilan PNG terkemas telah diuji ulang. Mask tiga gelang laras dan pelat turret bekerja pada tiga warna. 5.240 segitiga dan 205 frame rig cocok. Salinan tekstur dibuka di Blender, menunggu penilaian sebelum tahap bangkai. [File, render dan audit](medium-artileri-fraksi-2.md#uv-dan-bake-pbr-2k).

### 2026-12-02, Codex — Strip warna tim pada laras Medium Artileri F2

- Tiga strip melingkar ditambahkan di tengah laras sebagai material prosedural. Versi 5.240 segitiga telah dibuka di Blender. Tiga warna dan 205 frame rig cocok pada audit. Mask laras tersedia untuk bake berikutnya. [File dan render](medium-artileri-fraksi-2.md#tiga-strip-warna-tim-pada-laras).

### 2026-12-02, Codex — Mesh game Medium Artileri F2

- Penggabungan 56 menjadi 14 mesh dengan 5.240 segitiga. Audit geometri 21 pose, 205 frame rig, dan buka ulang lulus. Salinan mesh game dibuka di Blender. Menunggu penilaian sebelum UV dan bake PBR. [Blender dan audit](medium-artileri-fraksi-2.md#mesh-game).

### 2026-12-02, Codex — Turret 360° Medium Artileri F2

- Kandidat Blender memakai dudukan turret mundur 32 cm dari posisi detail sebelumnya. Uji 4.320 kombinasi putaran dan elevasi lulus, termasuk gerak soket dan roda sepanjang demo. Salinan 5.240 segitiga dibuka di jendela Blender yang ada. Menunggu penilaian sebelum gabung mesh. [Revisi dan audit](medium-artileri-fraksi-2.md#revisi-turret-360).

### 2026-12-02, Codex — Detail dan rig Medium Artileri F2

- Salinan Blender detail dan rig berisi 5.240 segitiga. Poros roda mengikuti blockout yang dikoreksi. Uji seluruh 205 frame, 616 kombinasi bidik 0°–55° dan ±25°, serta 20 pose miring lulus. Menunggu penilaian sebelum gabung mesh. [Blender, render, dan angka](medium-artileri-fraksi-2.md#detail-dan-rig-untuk-penilaian).

### 2026-12-02, Codex — Posisi roda Medium Artileri F2

- Roda dikembalikan ke posisi sumber. Sabuk selebar 49 cm dan relief patin disesuaikan dengan celah buatan user. Audit pose netral mendapat selisih poros 0 m setelah penempatan model ke lantai dan nol irisan dengan sasis. Blockout kini 4.804 segitiga. [Render dan audit](medium-artileri-fraksi-2.md#blockout-untuk-penilaian).

### 2026-12-02, Codex — Build Windows dan blockout Medium Artileri F2

- Paket `dist/windows/RTS-PC-v3-win-x64.exe` dibangun dari workspace dengan ID `52e7a1cd4bbc` (276.661.480 byte). CRC, 612 berkas game, 10 berkas menu, 5 peta, ekstraksi launcher, dan pembukaan menu dari runtime ekstraksi lulus. [Audit paket](../.cache/uji-build/52e7a1cd4bbc/laporan.json). Kandidat Medium Artileri F1 dan F2 belum terdaftar di game utama saat paket dibangun.
- Model pengguna `medium-artillery-tank-f2.blend` dilanjutkan ke blockout Mode B. Kedua track, 18 roda, dan rangka suspensi tampak di Blender. Jumlah 4.824 segitiga. Sumber lulus SHA-256 dan salinan kerja dibuka ulang di jendela Blender yang sama. Menunggu penilaian skala dan track sebelum detail dan rig. [Model dan render](medium-artileri-fraksi-2.md).

### 2026-12-02, Claude — demo Blender artileri F1 menembak medium tank, aus versi RTS
- Semua di `../blender-assets/fraksi-1/efek/artileri-hit-unit/`: `demo_artileri_kena_tank.py` → `artileri-kena-tank-demo.blend` + `.mp4` + `laporan-artileri-kena-tank.json`. Sumber build: `medium-artilery-tank-f1-demo-tembak-cat-aus.blend` milik GPT (tidak diubah, dibuka lalu save-as).
- Isi (permintaan user berurutan): peluru kena atap turret Medium Tank F1 di frame 78 dengan resep hit unit game; debu tanah kena hempasan tembakan (48 gumpal volume + 18 kerikil, "ketika menembak debu di sekitar tank terkena impact"); recoil hanya tabung dari bibir selongsong (y 1,72 m), selongsong/sungsang/recuperator diam ("terdorong kebelakang dari sini, bukan semuanya").
- Aus RTS ("poles lagi biar keliatan dari kamera rts"): `../blender-assets/fraksi-1/medium-artilery-tank-f1-review/bake_aus_rts_artileri_f1.py` memakai data tepi dan fungsi bake GPT. Kelupasan 2,5–10,5 cm, karat lipatan, dan lelehan karat 0,2–0,75 m di pelat tegak masuk ke folder baru `tekstur-artileri-f1-cat-aus-rts/`. Hasilnya 682k texel tersentuh, GPT 295k. Atlas GPT `tekstur-artileri-f1-cat-aus/` tetap.
- User setuju dan minta simpan ke kandidat. Hasilnya `../blender-assets/fraksi-1/medium-artilery-tank-f1-review/medium-artilery-tank-f1-kandidat.blend` (`simpan_kandidat_artileri_f1.py`, `laporan-kandidat-final.json`), dicatat di `docs/medium-artileri-fraksi-1.md` bagian "Kandidat final". Laras dipisah jadi `laras` + piece `tabung` (empty `tabung`, soket `moncong` pindah ke sana), total tetap 5.992 segitiga.
- Paket kandidat Recoil selesai di `.cache/kandidat/fraksi-1/medium-artileri/` (kunci `medium_artileri`). Hasil: 5.992 segitiga tersimpan, 4.732 tampil, 8 fase track dari muka luar patin, rig dengan `recoil = {piece = "tabung", jarak = 1.84}`. Uji salinan game lulus untuk tiga tim, gerak, elevasi 30°/60°, recoil tabung 1,839 elmo, dan bangkai. Detail di `docs/medium-artileri-fraksi-1.md` bagian "Paket kandidat Recoil".
- Revisi setelah uji (user: "turunin", "ujung moncong ... biar ga kotak", "tracknya gapunya pola track"):
  - rem moncong diganti drum bulat; total model 6.000 segitiga;
  - track jadi 4 fase dengan muka luar + ujung luar patin, ditambah pola grouser/celah yang dilukis ke tex1;
  - pantulan tex2 di track, sabuk, roda, dan sekitar cakar dikali 0,35.
  Saran statistik `medium_artileri` sudah disampaikan ke user tapi belum disetujui dan belum dipasang.
- Senjata: user minta burst 5, lalu revisi jadi 3 ("kurangin 3x aja, tiap tembakan jeda 1 detik, jeda untuk burstnya 3 detik"), plus debu hempasan masuk game. Uji lewat `../blender-assets/fraksi-1/medium-artilery-tank-f1-review/uji_tembak_artileri_f1.py` (`--asli` untuk game terpasang). Hasil: 3 × 75 dmg, selang 1 s, `jeda` 5 (reload Recoil dihitung dari peluru pertama), sebaran 8 m di 160 m, dan debu `debuTembak`. Statistik ✅ disetujui user ("gua setuju statistiknya darinusulan lu").
- **Terintegrasi** (user: "yes tolong sekalian integrasikan"). Aset dipasang lewat `tools/pasang_medium_artileri_f1.py`. Kode berubah di file berikut:
  - `fraksi1.lua`, `unit_fraksi1.lua`, `lintasan_meriam.lua`, `efek_tempur_v2.lua`;
  - `markas.lua` (opsi Vehicle Factory), `fraksi2.lua` (dikecualikan dari pabrik F2), `defs.lua` (track/kawah), `ikon_unit.lua`, `mesin_kendaraan.lua`, `hud.lua`.
  Regresi `tools/uji_kontrol.py`:
  - Lulus: koridor, koridor-stop, rally, rally-barat, artileri.
  - Gagal: `lereng_curam` ("tembakan semestinya tertahan") dan `radar` (sensor/kunci). Hasil sama persis di salinan game tanpa perubahan ini (A/B), jadi bukan regresi integrasi. Ini masalah lama dan belum diselidiki.
  - Jebakan: `uji_kontrol.py` tidak menyetel `TextureMemPoolSize`, sehingga headless macet di pool tekstur bawaan 512 MB. Tulis `springsettings.cfg` berisi `TextureMemPoolSize=1536` ke `.cache/uji-kontrol/<case>/` sebelum menjalankannya.
  Rincian di `docs/medium-artileri-fraksi-1.md` bagian "Integrasi ke game". Belum: AI belum membangunnya (user: "untuk ai nanti dulu"), suara tembak sendiri (sementara salinan Light Artillery), LOD, dan padanan F2. Belum di-commit.
- Jebakan: Blender `-b` tidak punya `bpy.context.window`, jadi pakai `temp_override(scene=..., view_layer=...)`. `matrix_world` di scene yang tidak aktif bisa basi; untuk reparent dengan induk identitas, pakai transform lokal.
- Langkah berikut dari user: riset medium artileri F2.

### 2026-12-01, Claude — efek artileri kena unit
- User: "buat effect peluru artileri hit ke unit, gua pengen ratusan percikan api menyala menyebar, demoin di blender" lalu "lanjut integrasi dan uji di game". Demo: `../blender-assets/fraksi-1/efek/artileri-hit-unit/` (`hit_unit_demo.py`, `profil-hit-unit.json`, `lembar-*.jpg`).
- Alur: `efek_benturan_tanah.lua` (synced) mengirim artileri yang kena unit ke `GG.FxHitArtileriV2` di `efek_tempur_v2.lua`, menggantikan sprite baja lama untuk artileri saja. Normal pelat: atap (di atas 70% tinggi unit) atau samping (mendatar dari pusat unit). Unsynced `hitUnit()`: kilau, lampu, api kejut kecil (R 1,1 m, 3 lobus), 4 asap tipis, lalu `hancur.Hit()`.
- `efek_hancur_v2.lua`: per jenis serpihan kini ada bias arah (`condong`, pantulan peluru + normal), jeda lahir, warna dasar/pijar (`cat`), dan warna 5 (ramp percikan demo). Per hit ada 650 percikan, 180 pantulan, 45 lelehan, dan 60 pecahan. Batas kejadian aktif dinaikkan dari 48 ke 96.
- Percikan memakai lebar minimal 1,2 piksel (`garis = 2`). Terangnya dikali cakupan, karena garis 1–2 cm tidak terlihat dari kamera RTS tanpa AA (uji tanpa ini: semprotan menghilang di frame 8+).
- Uji: hook `hit_artileri.lua` di scratchpad memilih titik peta yang jauh dari semua unit skenario. Artileri tim 1 dibantu radar tim 1 (saran user) menembak medium tank yang diam, lalu pause di frame demo. Run `.cache/uji-visual/hit-art-4` (dekat) dan `hit-art-rts`. Kena langsung di frame 195, 600–720 fps di 960x540. Regresi efek hancur (`hancur-regresi`) identik dengan v6.
- Jebakan: run pertama memotret peluru `rts_meriam_medium` milik unit skenario, bukan artileri. Cek nama senjata di `Explosion` sebelum menilai efek. Recoil meledakkan peluru di kulit volume tabrak (3,9 m di atas tanah untuk medium tank), jadi api sedikit di atas atap.

### 2026-12-01, Claude — efek hancur v2 (unit dan bangunan)
- User: "buatin efek hancur baru ... api kejut ... ribuan serpihan terlempar, buat demonya di blender" lalu "integrasikan ke game tanpa menguraangi grafis ledakan, harus sama ama di blender". Demo: `../blender-assets/fraksi-1/efek/ledakan-hancur-v2/` (`hancur_demo.py`, `profil-hancur.json`, `lembar-*.jpg`).
- Game: `death()` di `LuaRules/Gadgets/efek_tempur_v2.lua` memakai resep demo (kilau, lampu, kilat tanah, cincin, api kejut inti + 7/11 lobus mekar 0,12 dtk, 22 debu krem, 8 asap gelap, +6 debu bangunan). Radius api: unit 3,8 m x skala, bangunan 0,55 x lebar tapak (synced kini mengirim lebar tapak).
- Serpihan dan cangkang kejut di modul baru `LuaRules/Configs/efek_hancur_v2.lua`: 4.328 keping per unit, 9.556 per pabrik, instancing GPU tanpa state (hash `gl_InstanceID`, rumus gerak = geometry nodes demo, menempel ke `$heightmap`). Keping pudar 8 dtk (unit) / 12 dtk (bangunan); di demo tetap tergeletak.
- Kompensasi billboard (diuji): bola api x1,35, awan debu/asap x1,6, debu dinaikkan 0,35x ukuran. Shader awan dapat nada `tone` 1..1,5 = debu krem. Api kejut padat di tengah (`fx.z` negatif) dan menulis depth selama fase api, supaya AO layar tidak menampakkan siluet bangkai.
- Uji: hook pause-per-frame-demo di scratchpad (`.cache/uji-visual/hancur-*-v6`). Stres 40 vs 40 tank, 17 unit hancur: fps rata 156 (lama 164), min 111 (lama 119), 1600x900.
- Sisa beda dengan demo: fase asap (+1 dtk) siluet bangkai masih samar terlihat lewat AO; debris kecil dari kamera RTS jauh terbaca sebagai bintik.

### 2026-12-01, Codex — penguatan regu serang dan menara 50 m

- Regu siap berangkat dari tiga unit dengan kekuatan sesuai profil dan ancaman gugus yang terpantau di sektor depan. Regu yang menyusut ke bawah tiga unit atau kehilangan daya tempur mencari regu lebih kuat. Penggabungan di area aman memeriksa rute QTPFS per jenis gerak, panas sepanjang jalur, dan waktu tempuh. Anggota menyusul dengan perintah sendiri dan berpindah regu setelah tiba. Regu lemah yang aman dan belum menemukan pasangan setelah 22 detik kembali ke cadangan.
- Bala bantuan di titik siap dapat mengisi regu lemah yang sedang berada di dekat titik itu. Serbuan HQ memilih satu regu yang sudah terbentuk berdasarkan kekuatan relatif terhadap ancaman sasaran. Regu lain memakai penugasan biasanya, dengan bobot lebih kecil untuk sasaran yang sedang ditangani serbuan HQ. Posisi jalan regu yang lebih lebar dibagi ke beberapa baris. [Acuan pelepasan regu BARbarian](https://github.com/rlcevg/CircuitAI/blob/e3bebd34e312cebb91cb9fccceba7f9d6aaa9c41/src/circuit/module/MilitaryManager.cpp#L1589-L1615) · [Acuan penggabungan regu](https://github.com/rlcevg/CircuitAI/blob/e3bebd34e312cebb91cb9fccceba7f9d6aaa9c41/src/circuit/task/fighter/SquadTask.cpp#L162-L210)
- Recoil membaca 400 elmo (50 m) sebagai jangkauan tembak menara pada kedua fraksi. Kedua ronde pembanding memakai jangkauan tersebut.
- Empat cek terkontrol di Recoil Central Hill lulus. QTPFS menerima rute aman dan menolak rute panas, unit menyusul secara terpisah lalu bergabung setelah tiba, penyintas tanpa pasangan kembali ke cadangan, dan serbuan HQ menyisakan regu lainnya. Log `.cache/ai-regu-bar-20261201/penguatan-bukit-5/uji.log`.
- Uji grafis revisi Limestone Valley 4v4, delapan Expert, seed 4, setelan 20×, mencapai frame 54.000 (30:00) dalam 6:15 nyata. Pada menit 29, regu reguler isi satu unit turun dari 22/35 menjadi 3/48. Regu isi minimal tiga naik dari 5 menjadi 44. Kedelapan AI punya minimal dua regu reguler isi tiga atau lebih. Hitungan ini mengecualikan raid, cadangan, dan regu serbu HQ.
- Revisi mencatat 91 penggabungan, 23 unit bala bantuan dari cadangan, dan 80 regu kembali ke cadangan. Serbuan HQ berangkat 38 kali dengan 4–7 unit dan satu percobaan batal berkumpul. Kontak pertama 3:41 dan semua HQ masih berdiri pada 30:00. Di akhir ada 304 unit tempur aktif dan 281 unit tempur gugur. Bukti di `.cache/ai-regu-bar-20261201/`.
- Ronde pembanding mencapai 30:00 juga, dengan 8 serbuan HQ, 13 percobaan batal berkumpul, dan kontak pertama 3:25. Di akhir ada 390 unit tempur aktif, 187 gugur, dan HQ 4–4. Kedua ronde bebas error Lua dan mencatat peringatan audio stereo menara. Kecepatan waktu nyata ronde pembanding terpengaruh saat berjalan di latar. Bandingkan telemetri simulasi di `.cache/ai-regu-bar-20261201/perbandingan.json`.

### 2026-12-01, Codex — AI membangun Iron Converter

- Insinyur kedua fraksi mendapat tugas membangun Iron Converter setelah pilihan pembangkit, ekspansi ekstraktor, dan kebutuhan pabrik. Pemilih tapak memakai pencarian lahan markas yang sudah ada, termasuk pemeriksaan rute dan ruang keluar pabrik. Satu tim bisa punya maksimum dua pesanan atau konstruksi konverter yang belum selesai.
- Recoil memakai kapasitas teknis 1 miliar, sehingga keputusan konverter memakai acuan 2.600 energi. Ambang 88% berarti stok harus di atas 2.288. Ambang besi 80% dari `stokPabrik` untuk Easy/Normal dan 99% untuk Hard/Expert (990 pada Expert). AI juga memeriksa stok dan laju bersih selama 30 detik untuk menutup biaya proyek konverter dan operasinya.
- Konverter AI memakai energi di atas 1.950 dan bisa menghasilkan besi secara parsial. Konverter pemain memakai cadangan 200 yang tercantum di unit. Rasio 30 energi per besi. [Acuan keputusan BARbarian](https://github.com/rlcevg/CircuitAI/blob/e3bebd34e312cebb91cb9fccceba7f9d6aaa9c41/src/circuit/module/EconomyManager.cpp#L970-L1120) · [Acuan operasi konverter BAR](https://github.com/beyond-all-reason/Beyond-All-Reason/blob/master/luarules/gadgets/game_energy_conversion.lua#L219-L298)
- Uji terkontrol Central Hill lulus untuk prioritas, ambang bangun, batas dua proyek, cadangan AI/pemain, konversi parsial, dan aktif kembali. Log di `.cache/ai-konverter-20261201/cadangan-bukit-5/uji.log`.
- Uji grafis Limestone Valley 4v4 dengan delapan Expert (seed 4, setelan 20×) mencapai frame 54.000 atau 30:00 simulasi dalam 6:22 waktu nyata. Semua AI memesan konverter. Tujuh AI menyelesaikan total 37 konverter (14 F1, 23 F2) dan menghasilkan sekitar 25.483 besi kotor. Pesanan pertama 5:04 dan selesai 6:39. Batas dua proyek per tim terjaga pada 45 perintah. Tim 2 memesan satu konverter menjelang batas uji dan belum menyelesaikannya. Delapan HQ masih berdiri, 389 unit tempur aktif, dan 188 unit tempur tercatat gugur. Sampel akhir menunjukkan stok besi 0–4 per tim. Log tidak mencatat error Lua dan masih memuat peringatan audio stereo menara 3D. Log, JSON, dan tangkapan menjelang 30:00 ada di `.cache/ai-konverter-20261201/expert-kapur-4/`.

### 2026-12-01, Codex — Iron Converter Fraksi 1

- Model hidup dan bangkai masuk game. Engineer Bot F1 punya opsi Iron Converter di menu Build. F1 memakai setelan biaya, cadangan, dan rasio konversi yang sama dengan F2. Kedua varian berbagi definisi, gadget ekonomi, dan skrip indikator.
- Uji Central Hill menjalankan konstruksi dan transaksi kedua fraksi, mengecek empat fase indikator, berhenti karena cadangan energi, mulai ulang, Power Off/On, serta bangkai yang dapat direklamasi. Tiga warna tim pada F1 diperiksa melalui render Recoil. Aturan prioritas bangun AI belum ditambahkan. [Bukti dan angka pemasangan](konverter-besi-fraksi-1.md#integrasi-recoil).

### 2026-11-30, Codex — Iron Converter Fraksi 2

- Model hidup dan bangkai masuk game. Engineer Tank F2 bisa membangun Iron Converter pada tapak 6 × 6 m. Setelan awal 30 energi menjadi 1 besi per detik dengan cadangan 200 energi. Tombol Power mengendalikan operasi. AI belum punya aturan khusus untuk membangunnya.
- Uji Central Hill lulus untuk perintah bangun, arus sumber daya, cadangan dan mulai ulang, Power Off/On, empat tahap indikator, tiga warna tim, serta bangkai. [Setelan, sumber, dan bukti uji](konverter-besi-fraksi-2.md#integrasi-recoil).

### 2026-11-30, Codex — artileri pengepungan, jalur serbu, dan regu raid

- AI Deathmatch bawaan (`garis_depan.lua`, `pengepungan.lua`) menilai hingga lima pendekatan ke HQ lewat QTPFS. Skor memakai panjang jalan, panas ancaman, dan paparan terhadap jangkauan menara yang diketahui. Jika pendekatan terpilih tertutup, regu menahan posisi di titik aman dan menilai ulang tiap 5 detik atau segera setelah menara penghalang hancur. Pemilihan HQ ditinjau tiap 8 detik dengan bonus kecil untuk menjaga komitmen. Sesudah 60 detik tanpa dukungan yang sesuai atau 150 detik total menunggu, regu pulih dan dapat memilih sasaran lain.
- Artileri bebas mendapat tugas menembaki menara yang diketahui dan terdeteksi kontak sekutu. Menara penghalang jalur mendapat bobot tertinggi. Posisi tembak berada di luar jangkauan balasan, tetap dalam jangkauan artileri, dan diberi sela minimal 80 elmo. Dari dalam zona tembak, artileri boleh mundur sepanjang jalur yang menjauh dari pertahanan. Penjagaan radar dan tambang tetap ada. Batas tugas penjaga menyisakan satu artileri untuk garis depan jika tersedia minimal dua dan markas tidak sedang diserang. [Acuan peran artileri BARbarian](https://github.com/rlcevg/CircuitAI/blob/barbarian/src/circuit/task/fighter/ArtilleryTask.cpp#L143)
- Raid membentuk kelompok 2–3 unit saat kuota dan unit cepat mencukupi, memakai kekuatan gabungan saat menilai sasaran dan batas laju untuk bergerak bersama. Bangunan dalam konstruksi, insinyur dan ekstraktor tetap jadi sasaran utama di area lemah. [Acuan RaidTask BARbarian](https://github.com/rlcevg/CircuitAI/blob/barbarian/src/circuit/task/fighter/RaidTask.cpp#L227)
- Uji terkontrol Recoil Central Hill memakai satu menara dengan HP penuh dan pengamatan sekutu dari posisi aman. Artileri menembak dari 912 elmo (jangkauan menara 800 elmo) dan menjatuhkan menara dengan 27 hit pada 0:58,2. Tank masuk area menara pada 1:41 dan mencatat hit HQ pada 1:41,3. Uji skor terpisah dalam fixture mengonfirmasi satu HQ yang awalnya kalah prioritas dipilih lagi setelah menaranya jatuh. Bukti `.cache/ai-bar-20261130/kepung-fixture-bukit-24/uji.log`.
- Uji grafis Limestone Valley 4v4 (12.288 × 12.288 elmo, seed 4, delapan Expert) mencapai 30:00 dengan setelan 20× dalam 6:28 waktu nyata tanpa error Lua. Kontak pertama 3:25. Di akhir uji ada 326 unit tempur aktif, 192 unit tercatat hancur, dan semua HQ tetap berdiri (4–4). Telemetri mencatat 9 serbuan yang memenuhi syarat kumpul, 11 percobaan kumpul batal, 11 pergantian sasaran HQ, 2.401 pembaruan perintah raid berkelompok, dan satu penugasan artileri. Perintah raid mencakup penghitungan ulang regu yang sama. Pembukaan jalur tertutup terverifikasi di fixture Central Hill. Ronde 4v4 ini belum mencatat pembukaan jalur tertutup. Peringatan audio menara stereo masih muncul. Bukti dan screenshot `.cache/ai-bar-20261130/kepung-expert-final-kapur-4/`.

### 2026-11-30, Codex — formasi tembak dan kesiapan serbu per AI

- `formasi_tembak.lua` menyusun busur berdasarkan jangkauan senjata, ukuran unit, dan medan. Artileri mendapat slot di luar jarak minimumnya. `garis_depan.lua` mengarahkan MOVE ke slot dan menetapkan sasaran senjata secara terpisah. Penyusunan dipakai untuk sasaran yang terlihat dan memiliki slot layak. Gerakan regu memakai rute berbobot ancaman, batas laju anggota paling lambat, dan kumpul ulang saat melebar ke samping atau putus sepanjang arah serang. [Acuan posisi tembak BARbarian](https://github.com/rlcevg/CircuitAI/blob/barbarian/src/circuit/task/fighter/SquadTask.cpp#L390)
- Masing-masing AI menyusun regu dan jadwal serbu sendiri menggunakan kontak LOS/radar sekutu. Serbuan HQ memakai titik kumpul dekat gugus pasukan tim. Minimal empat unit dan 70% anggota harus tiba sebelum serbu. Setelah 60 detik tanpa memenuhi syarat, rencana dibatalkan dan AI kembali ke tugas regu biasa. [Acuan informasi sekutu BARbarian](https://github.com/rlcevg/CircuitAI/blob/barbarian/src/circuit/unit/ally/AllyTeam.cpp#L80)
- Uji Recoil Central Hill mengonfirmasi dua Tank Ringan mendapat slot terpisah dan Artileri mendapat slot di luar jarak minimum. Sasaran menerima 19 hit Tank Ringan, 15 hit Medium Tank, serta 5 hit Artileri. Satu Tank Ringan tetap di lereng dekat slot dan tidak mencatat hit pada sampel. Bukti `.cache/ai-bar-20261130/bar-formasi-fixture-bukit-9/uji.log`.
- Uji grafis Limestone Valley 4v4 (12.288 × 12.288 elmo, seed 4, Easy sampai Expert di tiap kubu) mencapai frame 54.000 atau 30:00 tanpa error Lua. Setelan percepatan 20×, waktu nyata 7:17, dan kontak pertama 3:31. Pada batas uji, 271 unit tempur masih aktif, 360 unit tercatat hancur, dan kedelapan Command Core masih berdiri. Kedelapan AI meluncurkan masing-masing satu serbuan dengan minimal empat unit dan 70% anggota hadir. Sebanyak 30 percobaan dibatalkan karena regu belum siap. Sampel kumulatif mencatat 1.368 pilihan jalur memutar, 320 perintah kumpul ulang, serta 486 penyusunan formasi tembak dengan 1.115 alokasi slot. Angka mencakup penghitungan ulang regu yang sama. Log masih mencatat peringatan audio stereo `menara_tembak.ogg` di keluaran 3D. Bukti, ringkasan, dan tangkapan layar ada di `.cache/ai-bar-20261130/bar-formasi-rilis-kapur-4/`.

### 2026-11-30, Codex — rute, kumpul ulang, dan laju regu AI

- `LuaRules/ai/gerak_regu.lua` membandingkan rute yang bisa dilewati di QTPFS berdasarkan panjang perjalanan dan ancaman dari ingatan AI. Berlaku untuk regu utama, serbuan markas, dan gerakan raid. AI membandingkan jalur langsung dengan hingga empat belokan. Jalur memutar dipilih jika skornya setidaknya 10% lebih baik atau jalur langsung gagal. Anggaran 12 permintaan per keputusan per tim dan rute bisa dipakai ulang hingga sembilan detik.
- Regu serang yang terpisah lebih dari 420 elmo di arah sasaran berkumpul di posisi anggota belakang yang aman, dengan batas 12 detik sebelum melanjutkan. Unit cepat dibatasi mengikuti anggota paling lambat selama berada dalam regu. Batas dilepas saat keluar dari regu. [Acuan rute serang BARbarian](https://github.com/rlcevg/CircuitAI/blob/barbarian/src/circuit/task/fighter/AttackTask.cpp#L198) · [Acuan kumpul ulang](https://github.com/rlcevg/CircuitAI/blob/barbarian/src/circuit/task/fighter/SquadTask.cpp#L234)
- Uji terkontrol di Recoil Central Hill mengonfirmasi pemilihan jalur samping ketika jalur langsung melewati area ancaman, tank terdepan kembali ke titik kumpul, regu lanjut setelah rapat, dan batas tank ringan berubah dari 48 ke 32 elmo/detik selama satu regu dengan Heavy Tank. Kecepatan awal pulih setelah keluar dari regu. Bukti `.cache/ai-bar-20261130/gerak-fixture-bukit-5/uji.log`.
- Uji grafis Limestone Valley 4v4 (12.288 × 12.288 elmo, seed 4, dua fraksi dengan Easy, Normal, Hard, Expert di setiap kubu) mencapai frame 54.000 atau 30:00 tanpa error Lua. Setelan kecepatan 20×, waktu nyata 6:32, kontak pertama 3:31, 330 unit tempur aktif, 325 hancur, dan kedelapan Command Core masih berdiri pada batas uji. Sampel terakhir mencatat 6.673 evaluasi rute, 1.328 pilihan belokan, dan 321 kejadian kumpul ulang. Angka mencakup penghitungan ulang regu yang sama. Bukti `.cache/ai-bar-20261130/regu-rilis-kapur-4/`. Log juga mencatat peringatan audio menara stereo di keluaran 3D.

### 2026-11-30, Codex — regenerasi HQ khusus unit bergerak

- `markas_rawat.lua` memulihkan HP unit bergerak sekutu yang sudah jadi. Bangunan, termasuk Command Core, dipulihkan lewat perintah Repair insinyur.
- Uji Recoil Central Hill lintas fraksi lulus. Tank naik dari 960 ke 1.056 HP dalam empat detik. Menara dan HQ bertahan di 1.600 dan 9.600 HP tanpa perintah perbaikan. Setelah Engineer Bot dan Engineer Tank menjalankan Repair, keduanya kembali penuh pada 2.000 dan 12.000 HP. Bukti `.cache/ai-bar-20261130/hq-rawat-bukit-10/uji.log`.

### 2026-11-30, Codex — hapus Depot dan tata konstruksi AI

- Depot dan bangkainya keluar dari roster, menu Build, AI, dan daftar impor aktif kedua fraksi. Aset Blender dan model arsip tetap ada. Recoil memakai kapasitas internal 1 miliar per sumber daya per tim. Stok pembukaan tetap 800 besi dan 2.600 energi. HUD menampilkan stok dan laju bersih. Ambang AI untuk pabrik tambahan dan kemacetan besi memakai angka stok langsung.
- `LuaRules/ai/rencana_bangun.lua` memilih prioritas pekerjaan dari pemasukan, stok, proyek yang sedang jalan, tahapan pembukaan, ancaman, dan kebutuhan ekspansi. Setelah pompa pembukaan, kebutuhan energi menentukan penambahan pompa. `LuaRules/ai/tapak_bangun.lua` memeriksa tapak, rute insinyur, pesanan bangun sekutu, dan ruang keluar pabrik.
- Pompa mengisi petak berbaris di sisi markas. Jarak pusat ke pusat 16 m dalam satu baris dan 18 m antarbaris. Kalau satu area terhalang, AI mencoba sisi lain dan lahan umum. Pabrik menguji hingga empat orientasi dan melindungi area hingga 20 m di depan tapaknya. [Acuan ekonomi BARbarian](https://github.com/rlcevg/CircuitAI/blob/barbarian/src/circuit/module/EconomyManager.cpp#L1283) · [Acuan tapak pabrik](https://github.com/rlcevg/CircuitAI/blob/barbarian/src/circuit/task/builder/FactoryTask.cpp#L72)
- Audit gameplay dan metadata lima peta bawaan menemukan nol referensi aktif ke Depot. Central Hill 1v1 lintas fraksi Hard–Expert dan Verdant Ridge 4v4 dengan empat tingkat AI per kubu mencapai 25:00 tanpa error pada uji Recoil grafis. Bukti `.cache/ai-bar-20261130/depot-normal-bukit-9/hasil.json` dan `.cache/ai-bar-20261130/depot-grafis-hijau-4/hasil.json`.
- Uji terkontrol di Central Hill mengonfirmasi Depot dan bangkainya absen, kedua insinyur punya enam opsi bangun, dan stok bisa naik melewati batas lama. Kedua AI membuat satu baris penuh berisi empat pompa. Pada 5:00, masing-masing 24 dan 26 unit produksi tercatat bergerak lebih dari 180 elmo dari pabrik asal. Bukti `.cache/ai-bar-20261130/depot-fixture-bukit-12/uji.log` dan `barisan-pompa.png` di folder yang sama.
- Fixture koridor memakai Radar sebagai penghalang. Seluruh 50 unit sampai di zona tujuan pada kedua setelan QTPFS. Bukti `.cache/uji-visual/pathfinding-20261130-165019-koridor-{bar,bawaan}-50/uji.log`.

### 2026-11-30, Codex — ringkasan instruksi user untuk AI dan jaringan daya

1. Bandingkan AI Beyond All Reason (BAR) dengan AI v3. Ganti nama tingkat Brutal menjadi Expert dan setel perilaku tiap tingkat dengan BAR sebagai acuan.
2. Terapkan pola serangan ala BAR dalam Deathmatch dengan unit yang sudah ada. Pisahkan pengintaian, raid, cadangan, dan regu serang.
3. Terapkan pola ekspansi mineral ala BAR. Uji pertandingan dalam mode dipercepat sampai menit 25.
4. Selidiki apakah kewajiban Gardu di luar lingkaran HQ menghambat AI. Setelah pembahasan, hapus sistem Gardu dan Relay untuk kedua fraksi, lalu cek ulang di Recoil bahwa jaringan lama benar-benar hilang.

Hasil implementasi dan bukti pengujian ada di catatan sesi di bawah. Penghapusan jaringan daya telah diuji di Recoil. Paket `.exe` belum dibangun ulang.

### 2026-11-30, Codex — jaringan daya Gardu dan Relay dihapus

- Gardu dan Relay keluar dari UnitDefs, bangkai, dan opsi bangun kedua fraksi. Gadget jaringan serta status daya dicabut dari game. Radar aktif dan berputar saat selesai dibangun dengan jangkauan 800 m. Menara bisa menembak di luar HQ. Lingkaran HQ menunjukkan area perawatan sekutu.
- AI membangun menara penjaga langsung di dekat tambang jauh. Pengecekan kebutuhan Gardu, perintah perbaikan daya, dan batas lokasi radar berdasarkan posisi Gardu dihapus. Uji radar dan fixture koridor memakai roster aktif. Model lama masih tersedia sebagai arsip aset.
- Audit Lua gameplay dan metadata lima peta bawaan tidak menemukan referensi aktif ke jaringan lama. Uji Recoil mengonfirmasi Gardu dan Relay serta bangkainya absen dari kedua roster. Kedua insinyur berhasil membangun Radar dan Menara di luar HQ. Radar aktif di 800 m dan berputar, kedua Menara menembak sasaran, dan perawatan di zona HQ masih memulihkan HP. Bukti `.cache/ai-bar-20261130/bebas-fixture-hijau-55/uji.log`.
- Deathmatch Central Hill 1v1 lintas fraksi dan Verdant Ridge 4v4 mencapai 25:00 dalam uji Recoil dipercepat tanpa error. Bukti `.cache/ai-bar-20261130/bebas-final-lintas-bukit-9/hasil.json` dan `.cache/ai-bar-20261130/bebas-final-hijau-4/hasil.json`.
- Uji koridor dengan Radar sebagai penghalang baru mencapai zona tujuan untuk 50 dari 50 unit pada kedua konfigurasi. Bukti `.cache/uji-visual/pathfinding-20261130-144854-koridor-{bar,bawaan}-50/uji.log`.

### 2026-11-30, Codex — ekspansi besi ala BAR

- `LuaRules/ai/ekspansi_besi.lua` memberi bobot pada spot dan kelompok spot terdekat dari insinyur. Tapak harus bisa dibangun, dan jalur QTPFS diperiksa sampai mendekati spot. Area berancaman sedang butuh unit tempur sekutu di dekatnya. Area serta jalur dengan ancaman tinggi dilewati. Pesanan yang belum masuk konstruksi dibatalkan saat ancaman di spot naik. Pembangunan yang sedang berlangsung tetap berjalan.
- Pesanan dibagi antar-AI sekubu. Pagu `porsiLadang` menghitung ekstraktor sekutu, proyek yang sudah mulai, dan pesanan menuju lokasi. Hard dan Expert tidak memakai pagu. Ekspansi menunggu saat stok energi tipis dan arusnya negatif. Bangunan ekstraktor berjenjang seperti di BAR belum tersedia pada roster v3. [Referensi pemilihan spot BARbarIAn](https://github.com/rlcevg/CircuitAI/blob/barbarian/src/circuit/module/EconomyManager.cpp#L1049) · [Pencarian kelompok spot](https://github.com/rlcevg/CircuitAI/blob/barbarian/src/circuit/resource/MetalManager.cpp#L374)
- Uji terkontrol di Recoil memeriksa pemilihan spot dari posisi insinyur, pesanan sekutu, batas Easy dan Normal, serta pembatalan sebelum konstruksi saat ancaman naik. Bukti `.cache/ai-bar-20261130/fixture-mineral-hijau-31/uji.log`.
- Verdant Ridge 4v4 seed 4 mencapai frame 45.000 (25:00) tanpa error. Setelan percepatan Recoil 20×, waktu nyata sekitar 4:11. Kedua kubu memakai susunan Easy, Normal, Hard, Expert. Tercatat 77 pesanan ekstraktor dan 11 pembatalan karena ancaman. Ekstraktor aktif pada 25:00 per tim adalah `{1, 8, 4, 3}` melawan `{2, 3, 5, 7}` dengan 143 unit tempur total. Pertandingan belum menghasilkan pemenang dalam durasi uji. Bukti `.cache/ai-bar-20261130/mineral-final-hijau-4/hasil.json`.
- Central Hill 1v1 juga mencapai 25:00 tanpa error atau pemenang. Easy–Normal seed 22 berakhir dengan 3–4 ekstraktor aktif (puncak 3–5) dalam 4:59 nyata. Hard Fraksi 1–Expert Fraksi 2 seed 9 berakhir 5–2 (puncak 5–3) dalam 5:28 nyata. Normal tidak mencapai pagu 80% di pertandingan ini, sehingga batasnya diverifikasi lewat uji terkontrol. Bukti di `.cache/ai-bar-20261130/{mineral-kuota-bukit-22,mineral-final-lintas-bukit-9}/hasil.json`.

### 2026-11-30, Codex — tugas regu Deathmatch ala BAR

- Jalur Deathmatch bawaan membagi pengintai dari raid dan regu utama. Pengintai bergerak ke ladang yang belum terlihat dan menghindari ancaman. Expert bisa memberikan tugas raid kepada pengintai setelah 30 detik mengintai jika belum ada unit cepat pengganti. Raider mundur saat ancaman setempat terlalu besar.
- Regu utama berkumpul dekat markas dengan sedikitnya dua unit yang sudah tiba dan dipromosikan berdasarkan biaya unit × sisa HP. Cadangan merespons ancaman dekat markas. Regu aktif menyimpan keanggotaan, menerima bala bantuan, dan bergabung dengan regu terdekat di area aman. Sasaran tempur yang terlihat didahulukan jika ancamannya bisa dihadapi. Artileri beroperasi dari belakang dan hanya mendapat serangan langsung jika target berada di antara jarak minimum dan maksimum.
- `ai_regu=0` memakai alur garis depan lama untuk pembanding. `ai_militer=1` tetap memilih percobaan militer terpisah. Referensi konsep di [CircuitAI](https://github.com/rlcevg/CircuitAI/tree/barbarian/src/circuit/task/fighter).
- Uji Recoil Verdant Ridge 4v4 (seed 4, 8 menit) mencatat regu utama berangkat untuk kedelapan tim dan satu penggabungan sebelum batas waktu. Expert mengintai pada 1:03–1:05 lalu melepas raid pada 1:33–1:35. Easy pertama kali raid pada 6:03–6:12. Kontak pertama 2:19, dibanding 2:22 sebelum perubahan. Central Hill 1v1 lintas fraksi (seed 9, 12 menit) mencatat regu berangkat dari kedua tim, satu penggabungan, dan kontak pertama 5:48, dibanding 8:24 sebelum perubahan. Keduanya selesai tanpa error dan tanpa pemenang pada batas waktu.
- Uji posisi terkontrol mengonfirmasi dua regu yang semula terpisah bergabung. Pada sampel artileri, `ATTACK` dipakai di jarak efektif, `FIGHT` dipakai untuk mengambil jarak ketika terlalu dekat, dan titik bertahan artileri tetap berjarak minimal 30 m dari posisi ancaman. Log di `.cache/ai-bar-20261130/{formasi-rilis-hijau-4,formasi-rilis-lintas-bukit-9,fixture-bukit-43}/uji.log`.

### 2026-11-30, Codex — perilaku AI Deathmatch ala BAR

- Menyetel jeda ekstraktor, waktu mulai ekspansi keluar wilayah, penambahan insinyur dan pabrik, bobot respons produksi, serta batas raid per tingkat. Raid memakai pengintai, tank ringan, dan infanteri. Expert membuka dengan satu pengintai bila produksi mulai sebelum 2:30, lalu kembali ke pemilihan biasa. Deteksi menara untuk produksi mencakup kedua fraksi. Batas unit tim tetap 1.000, dan tidak ada bonus sumber daya.
- Implementasi di `gamedata/profil_ai.lua`, `LuaRules/Gadgets/lawan_skenario.lua`, dan `LuaRules/ai/garis_depan.lua`. Jalur uji militer alternatif `ai_militer=1` berada di luar penyetelan raid ini.
- Uji A/B Recoil Verdant Ridge 4v4, seed 4, 8 menit simulasi, dua tim per tingkat. Waktu perintah raid pertama dicatat per tim. Pemeriksaan 129 sampel lolos untuk waktu buka, batas jumlah, dan minimal separuh pasukan tetap di regu utama. Menara Fraksi 2 terdeteksi oleh produksi AI Fraksi 1 dalam uji lintas fraksi Central Hill 1v1.

| Tingkat | Raid pertama sebelumnya | Raid pertama sesudah |
|---|---|---|
| Easy | 1:19–1:20 | 6:03–6:12 |
| Normal | 1:13–6:22 | 6:15–6:22 |
| Hard | 1:24–1:31 | 5:45–6:18 |
| Expert | 1:47–3:24 | 2:14–5:30 |

- Tiga uji Central Hill 1v1 selama 12 menit simulasi (Easy–Normal dan dua Expert–Hard, salah satunya lintas fraksi) selesai tanpa error. Semua uji berhenti pada batas waktu tanpa pemenang. Waktu raid adalah waktu perintah pertama, termasuk bergerak untuk mengintai target. Data uji belum menentukan urutan kekuatan antar tingkat. Bukti di `.cache/ai-bar-20261130/`. Menu diperiksa pada 1280 × 720 di `.cache/uji-menu/ai-bar-20261130/shot-00.png`.

### 2026-11-30, Codex — nama tingkat AI Expert

- Tingkat keempat di menu Skirmish bernama Expert. Menu menyimpan dan mengirim `tingkat_ai=expert`. Pilihan lama `brutal` dipulihkan sebagai Expert, dan start script lama tetap memilih profil yang sama. `tools/latih_ai.py` memakai kunci baru. Parameter dan logika AI tetap sama.
- Uji grafis Recoil mengonfirmasi pilihan lama tampil sebagai Expert dan Start Match membentuk start script baru. Kedua kunci juga memilih Expert pada dua tim di uji Central Hill selama 60 detik simulasi. Tangkapan `.cache/uji-menu/expert-20261130-132049/shot-01.png`, log `.cache/uji-ronde/expert-rename-20261130-1/uji-grafis.log`.

### 2026-11-30, Codex — paket Windows dari workspace aktif

- Paket dari commit `9d72264` memuat formasi, tetapi masih memakai atlas lama dan belum memuat berkas baru Deathmatch serta efek tanah artileri. Build ulang dengan `python tools/build_windows.py --workspace` memuat game, menu, peta, dan konfigurasi runtime terbaru tanpa perubahan pada indeks Git. Peluncur memakai ID berdasarkan isi snapshot untuk memilih folder ekstraksi.
- `dist/windows/RTS-PC-v3-win-x64.exe` berukuran 273.180.350 byte, ID `06b418c219d5`. Audit SHA-256 mencocokkan 599 berkas yang dibundel dengan workspace. CRC, ekstraksi launcher, tampilan menu Deathmatch, QTPFS, dan 11 uji input grafis lulus. Uji efek benturan dari kedua fraksi dan meriam kontrol juga lulus. Bukti di `.cache/uji-build/06b418c219d5-130617/`.

### 2026-11-30, Codex — paket Windows formasi otomatis

- Commit `9d72264` memuat kontrol gerak, QTPFS dan setelan benturan. `python tools/build_windows.py` menghasilkan `dist/windows/RTS-PC-v3-win-x64.exe` (251.733.300 byte). Perubahan lokal dari pekerjaan lain masih di ruang kerja.
- CRC paket dan ekstraksi launcher lulus. Menu termuat dan Recoil dari paket mengonfirmasi QTPFS serta meloloskan 11 input kontrol. Bukti di `.cache/uji-build/9d722644f91b-120710/`.

### 2026-11-30, Codex — formasi otomatis pada klik kanan

- Atas permintaan user, klik kanan ke tanah pada tampilan medan memberi slot terpisah bagi grup. Kisi diorientasikan menurut arah ke tujuan, dengan jarak berdasarkan tapak unit terbesar. Kisi mengisi area tersambung di sekitar klik dan memeriksa medan serta hambatan di bagian yang terlihat tim. Jika ruang yang dapat dipakai tidak cukup, sisa unit memakai tujuan klik asli dan QTPFS mencari jalurnya. Shift mengantrekan formasi. Klik satu unit, rally, Ctrl, Alt, serta drag tetap memakai alur masing-masing.
- Uji mouse fisik pada salinan Central Hill. Kelima jenis unit menerima slot unik dengan jarak minimum 64 elmo (8 m) dan nol slot terhalang saat perintah dikirim. Semua unit melewati rintangan. Ketepatan target 90% dalam 3 m belum tercapai.

| Rombongan | Rute | Lolos | Dalam 3 m dari slot sendiri | Dalam 6 m dari slot sendiri |
|---:|---|---:|---:|---:|
| 50 | Mengitari bukit | 50/50 | 36 | 45 |
| 200 | Melalui satu celah 8 m | 200/200 | 148 | 164 |

- Ulangi dengan `python tools/uji_formasi_bar.py --jumlah 50` dan `python tools/uji_formasi_bar.py --jumlah 200 --koridor`. Log dan tangkapan ada di `.cache/uji-visual/formasi-klik-50-20261130-115914/` dan `.cache/uji-visual/formasi-klik-200-koridor-20261130-115956/`.
- Regresi `python tools/uji_formasi_bar.py` lulus 11 input fisik, termasuk antrean dan pemulihan batas kecepatan sesudah Ctrl. Bukti di `.cache/uji-visual/formasi-bar-20261130-120109/`.

### 2026-11-30, Codex — benturan antarunit ala BAR

- Atas arahan user, `gamedata/modrules.lua` memakai `allowUnitCollisionOverlap = false` dan `maxCollisionPushMultiplier = 1` mengikuti [setelan gerak BAR](https://github.com/beyond-all-reason/Beyond-All-Reason/blob/6302708f9f338e5b6fe463ed3109a54be4a01b00/gamedata/modrules.lua#L69-L83). QTPFS dan logika menghindar, waypoint, serta tiba milik Recoil tetap dipakai. Klik kanan biasa tetap mengirim satu tujuan.
- `python tools/uji_pathfinding.py --koridor` membandingkan QTPFS dengan dua setelan benturan. Salinan Central Hill memiliki dinding gudang dan relay. Alat uji memeriksa jejak tabrakan dari ujung ke ujung dan menemukan tepat satu bukaan 64 elmo (8 m). Lima jenis unit mendapat satu Move grup, dari barat menuju titik di timur. Posisi akhir dibaca setelah 140 detik simulasi. Zona akhir radius 35 m dari titik Move.
- Uji rally grafis lulus. Keenam unit produksi keluar dari Pabrik Robot dan Pabrik Kendaraan, lalu memenuhi toleransi rally. Log `.cache/uji-visual/rally-benturan-bar-20261130-113424/uji.log`.

| Rombongan | Benturan | Lolos celah | Waktu 90% lolos | Di zona akhir | Diam sebelum celah di akhir |
|---:|---|---:|---:|---:|---:|
| 50 | Bawaan | 50 | 29,4 dtk | 50 | 0 |
| 50 | Setelan BAR | 50 | 30,3 dtk | 50 | 0 |
| 200 | Bawaan | 200 | 35,8 dtk | 181 | 0 |
| 200 | Setelan BAR | 200 | 44,1 dtk | 173 | 0 |

- Satu kali pengukuran per kombinasi. Setelan BAR tetap aktif sesuai permintaan user. Pada 200 unit, antrean melewati celah 8,3 detik lebih lambat untuk persentil ke-90 dan unit tetap bergerombol di sekitar satu titik tujuan. Log dan tangkapan ada di `.cache/uji-visual/pathfinding-20261130-113226-koridor-*/`.

### 2026-11-30, Codex — QTPFS untuk gerak rombongan

- Atas arahan user, `gamedata/modrules.lua` mengaktifkan QTPFS (`pathFinderSystem = 1`) seperti [pilihan pathfinder BAR](https://github.com/beyond-all-reason/Beyond-All-Reason/blob/master/gamedata/modrules.lua#L88-L101). Seluruh parameter Recoil lainnya tetap bawaan.
- `python tools/uji_pathfinding.py` menjalankan Recoil grafis di salinan Central Hill. Satu Move ke (1552, 1024) untuk tiap grup, lima jenis unit, tanpa pertempuran. HAPFS diuji dengan melepaskan `modrules.lua` dari salinan uji. Log mesin mengonfirmasi backend tiap skenario.
- Hasil setelah 100 detik simulasi. Menyeberang dihitung saat unit melewati X=1350 minimal sekali. Zona tujuan berarti posisi akhir dalam radius 280 elmo (35 m) dari titik Move dan di sisi timur. Unit diam tercatat bila berada di luar zona dan berpindah kurang dari 8 elmo selama sedikitnya lima detik.

| Jumlah | Mesin | Menyeberang | Waktu 90% menyeberang | Di zona akhir | Diam di luar zona |
|---:|---|---:|---:|---:|---:|
| 50 | HAPFS | 50 | 39,0 dtk | 50 | 0 |
| 50 | QTPFS | 50 | 36,2 dtk | 50 | 0 |
| 200 | HAPFS | 200 | 44,0 dtk | 170 | 30 |
| 200 | QTPFS | 200 | 39,1 dtk | 177 | 23 |

- Satu kali pengukuran tiap kombinasi. Unit 200 berkumpul rapat di tujuan. Semua tetap hidup. Log dan dua tangkapan per skenario ada di `.cache/uji-visual/pathfinding-20261130-111605-*-50/` dan `.cache/uji-visual/pathfinding-20261130-111825-*-200/`.
- Regresi `python tools/uji_formasi_bar.py` dengan QTPFS aktif lulus sembilan input fisik. Enam tank tiba dalam toleransi slot kurva setelah 2,87 detik. Bukti di `.cache/uji-visual/formasi-bar-20261130-111956/`.

### 2026-11-30, Codex — perintah gerak mengikuti BAR

- Atas arahan user, `LuaUI/formasi.lua` mengirim klik titik melalui perintah grup Recoil, termasuk Ctrl untuk susunan lama dan Alt untuk susunan baru. Drag Move, Attack Move dan Patrol membagi satu tujuan per unit sepanjang garis atau kurva yang digambar. Penanda slot tampil selama drag; Shift menambah antrean. Acuan perilaku [panduan BAR](https://www.beyondallreason.info/commands-20) dan [kode Recoil](https://github.com/beyond-all-reason/RecoilEngine/blob/master/rts/Game/SelectedUnitsAI.cpp).
- `python tools/uji_formasi_bar.py` mengirim input Windows ke salinan Central Hill. Sembilan input lulus, dengan batas kecepatan 40 elmo/detik pada Ctrl dan 40–48 pada Alt. Keenam tank berada dalam 30 elmo dari slot kurva setelah 3,30 detik. Dua tangkapan Recoil dan log ada di `.cache/uji-visual/formasi-bar-20261130-110036/`.
- Uji pabrik dan rally lulus di Recoil grafis. Uji koridor lama berhenti pada frame 474 karena fungsi pengukur jaraknya menerima nilai `nil`; kesalahan yang sama muncul pada frame yang sama saat modul formasi dimatikan. Log pembanding ada di `.cache/uji-visual/regresi-formasi-20261130-110447/`.

### 2026-11-30, Codex — benturan tanah artileri 2× masuk Recoil

- Versi yang disetujui user dipasang untuk benturan tanah artileri. Atlas debu dibuat dari Blender, 1.860 butir pasir dan 320 gumpalan memakai mesh instans, kilat kontak 0,125 detik.
- Uji visual Central Hill dengan tembakan asli dari kedua fraksi dan satu meriam kontrol selesai, 12 tangkapan dan tanpa galat Lua/shader. Cara mengulang dan lokasi hasil ada di [Demo benturan tanah](demo-hit-tanah.md#pemasangan-ke-recoil).

### 2026-11-29, Codex — bake panel 2K untuk 17 bangunan

- Detail panel dan aus tepi telah dipasang pada 17 atlas bangunan aktif, mencakup kedua fraksi dan tiga model yang dipakai bersama. UV sumber, rig dan berkas material emisi/pantulan cocok dengan checksum sebelum pemasangan. Normal relief serta height 16-bit disimpan sebagai kandidat.
- Dua lembar perbandingan dari Recoil Central Hill, resep bake, manifest checksum, dan cadangan tersedia di [Bake panel bangunan 2K](bake-panel-bangunan-2k.md).

### 2026-11-29, Codex — demo patroli untuk bake panel 2K

- Uji Recoil menggerakkan 18 dari 18 unit, memverifikasi LOD Robot Insinyur F1 pada zoom jauh, dan menyimpan empat tangkapan. Demo interaktif berjalan di salinan game dengan kamera bebas setelah tur. [Demo dan log](bake-panel-unit-2k.md#demo-patroli).

### 2026-11-29, Codex — bake panel 2K dipasang ke 18 unit

- Keputusan user memakai 2K dan fokus pada detail panel. Dipasang sembilan model hidup per fraksi. Albedo 2K memuat celah dan aus, dan normal/height detail 2K diarsipkan.
- Robot Insinyur F1 mendapat pulau UV terpisah untuk dua muka atap. Bentuk, pivot, dan jumlah segitiga cocok. Pool tekstur rilis dinaikkan ke 1536 MiB setelah 1024 MiB gagal pada pemuatan roster lengkap.
- [Perbandingan 36 screenshot, skrip, dan cadangan](bake-panel-unit-2k.md). Kontrol visual saja sesuai arahan user.

### 2026-11-29, Codex — kandidat Tank Ringan F2 4K

- User menyetujui bake celah panel 2K dan meminta versi 4K. Material prosedural dibake ulang di Blender pada 4096 × 4096. Detail celah dan aus diproyeksikan ulang di resolusi itu. UV, bentuk, rig, dan 5.300 segitiga dipertahankan. Kepadatan rata-rata UV 196 texel/m.
- File Blender kandidat dibuka ulang dan lulus verifikasi 10 peta 4K terkemas, termasuk dua peta height 16-bit. Recoil mengonfirmasi dimensi GPU ketiga atlas per varian. Tangkap pasangan 2K dan 4K pada kamera yang sama di 15,5 – 149,1 m. Perbedaan halus di zoom dekat dan sangat kecil dari 39 m.
- Sumber, tekstur, skrip, dan banding-2k-4k.png di .cache/uji-tekstur-4k-tank-ringan-f2/. Model aktif dan tekstur aktif sama dengan salinan pembanding. Uji visual saja sesuai arahan user.

### 2026-11-29, Codex — uji bake celah panel Tank Ringan F2 V2

- Bake kandidat dari UV Blender yang sudah disetujui. Celah dek depan, panel servis atap turret, sambungan samping, dan aus terputus di tepi pelat diproyeksikan ke atlas 2K. Mesh sumber tetap 5.300 segitiga. Mask warna tim dan texel emisi cocok pada verifikasi piksel. Height detail 16-bit memuat kedalaman relatif sampai 4,8 mm.
- Sepuluh tangkapan Recoil dari 28,1 / 31,2 / 39,1 / 89,1 / 149,1 m dengan shader seimbang yang sama. Panel dek dan turret terbaca pada 39,1 m. Pada 89,1 m garis mulai menyatu dengan camo, dan sekitar 149 m perubahan sulit dilihat. Uji kandidat sesuai arahan user, tanpa pengukuran performa.
- Bukti, skrip, dan peta tekstur di .cache/uji-bake-panel-tank-ringan-f2/. Status menunggu penilaian user. Kandidat masih di salinan Recoil.

### 2026-11-29, Codex — uji material Tank Ringan F2 V2

- Perbandingan grafis di salinan Recoil 2026.09.03 pada Central Hill, RTX 4060, tangkapan 1912 × 1072 dan sudut 55°. Lima mode mencakup bawaan, shader kontrol tanpa peta tambahan, normal, normal + roughness, dan setelan seimbang. Jarak terukur 28,1 / 39,1 / 89,1 / 149,1 m. Model, atlas warna 2K, mask tim, dan pencahayaan sama. LOD dimatikan pada semua mode untuk menjaga geometri.
- Setelan seimbang memberi detail cat lebih terbaca pada pelat yang sebelumnya tertutup sorotan putih. Normal dari bake lama perbedaannya halus. Setelan kandidat memakai normal 1,6×, roughness, AO dari atlas sumber, dan pembatasan puncak sorotan. Pada area pelat kiri di gambar 28,1 m, piksel hampir putih (kanal maksimum >= 248 dan minimum >= 230) turun dari 1.637 ke 0. Perbandingan dan log ada di .cache/material-tank-ringan-f2/ (banding-material.png, ukur-final/uji.log, dan ukur-final/perbandingan.log). Untuk mengulang, jalankan python .cache/material-tank-ringan-f2/uji.py <nama-run-baru>.
- Uji mencakup tiga warna tim dengan tank diam. Performa pertempuran ramai, pose bergerak, pergantian LOD, dan integrasi renderer aktif masih perlu diuji bila kandidat diteruskan.

### 2026-11-29, Codex — Deathmatch jadi satu-satunya mode

- Pilihan Rebut Point dihapus dari menu. Seluruh start script, termasuk yang membawa `mode=titik`, masuk Deathmatch. HUD dan medan memakai tampilan Deathmatch. Gadget skor diganti oleh `deathmatch.lua` yang menentukan hasil berdasarkan Command Core per kubu. Skenario uji cepat berbasis tank memakai eliminasi unit.
- Menu, HUD, serta hitungan kemenangan 1v1, 4v4, eliminasi unit, dan seri sempat diperiksa sebelum user meminta cukup penghapusan. Pekerjaan ditutup pada perubahan mode.

### 2026-11-29, Codex — Tank Ringan V2 Fraksi 2 masuk game aktif

- Sesuai arahan user, `tank_ringan_f2` diganti dengan model V2 dan bangkai, tekstur, gambar, rig, serta ukuran. Skrip pemasangan menunjuk paket V2. Cadangan `.cache/cadangan/tank-ringan-f2-sebelum-v2-20261129-204839/` terverifikasi SHA-256.
- Uji copy game aktif lulus untuk daftar produksi, volume tabrakan 25 × 22 × 45 elmo, ketiga warna, roda, track, elevasi, bangkai, dan posisi lahir proyektil di moncong. [Hasil uji dan jalur cadangan](tank-ringan-fraksi-2.md#pemasangan-ke-game-aktif).

### 2026-11-29, Codex — kandidat ekspor Tank Ringan V2 Fraksi 2

- Ekspor GLB standar 5.300/1.266 segitiga. Recoil 5.924/1.266 tersimpan termasuk delapan fase tiap sisi dan 4.468 segitiga hidup tampil. Paket baru di `.cache/kandidat/fraksi-2/tank-ringan-v2/`.
- Uji salinan Central Hill lulus untuk tiga tim, bangkai, dua track, roda, elevasi dan soket. Pratinjau zoom dekat/jauh tersedia dan kandidat dilanjutkan ke pemasangan atas arahan user. [Paket, hasil uji, dan ukuran pemasangan](tank-ringan-fraksi-2.md#ekspor-kandidat-dan-uji-recoil-v2).

### 2026-11-29, Codex — bangkai Tank Ringan V2 Fraksi 2

- Bangkai 1.266 segitiga (23,89% dari model hidup). Turret miring dan jebol, laras patah, rok tertekuk, track kiri putus. Model statis memakai atlas PBR 1K dan muat di tapak model hidup.
- Buka ulang lulus untuk UV, tekstur PNG terkemas, batas tapak, dan 160 pose model hidup. File bangkai dibuka di Blender. Menunggu persetujuan sebelum ekspor kandidat. [Model, render, dan audit](tank-ringan-fraksi-2.md#bangkai-v2).

### 2026-11-29, Codex — UV dan bake Tank Ringan V2 Fraksi 2

- Atlas PBR 2K selesai dengan sembilan PNG, termasuk height 16-bit. Tiga bidang belakang turret diberi UV per segitiga tanpa menggeser vertex. Buka ulang lulus untuk tekstur, 5.300 segitiga dan 160 pose. Render tim biru, merah, dan kuning tersedia.
- File tekstur dibuka di Blender untuk penilaian. Tahap berikutnya bangkai. [Model, render, peta dan audit](tank-ringan-fraksi-2.md#uv-dan-bake-pbr-v2).

### 2026-11-29, Codex — mesh game Tank Ringan V2 Fraksi 2

- 102 mesh digabung menjadi 21 dengan 5.300 segitiga. Kedua sabuk masuk mesh badan, patin kiri dan kanan tetap bergerak. Demo Blender mesh game sudah terbuka.
- Buka ulang lulus di 156 frame dan empat pose kemiringan. Pivot, soket, koordinat track, bentuk, serta warna tim cocok. Menunggu persetujuan sebelum UV dan bake PBR. [Model, render dan audit](tank-ringan-fraksi-2.md#mesh-game-v2).

### 2026-11-29, Codex — detail dan rig Tank Ringan V2 Fraksi 2

- Model V2 kini 5.300 segitiga. Ditambah palka, periskop, strip tim, lampu, kisi mesin dan baut hub. Turret ±5°, laras −4° sampai +12°, dan soket ikut elevasi pada pivot di dalam bukaan depan.
- Demo Blender 156 frame dibuka di jendela yang sama. Audit setelah buka ulang lulus untuk gerak roda dan track, ruang laras, soket, serta kemiringan ±12°. Menunggu penilaian user sebelum gabung mesh dan bake. [Demo, render dan audit](tank-ringan-fraksi-2.md#detail-dan-rig-v2).

### 2026-11-29, Codex — blockout Tank Ringan V2 Fraksi 2

- Mulai kandidat Mode B dari `tank-ringan-f2-v2.blend` buatan user. Track tertutup dengan delapan roda dan 52 mata per sisi. Sumber lolos cek SHA-256. Kandidat 4.216 segitiga, berukuran 7,78 × 3,48 × 3,33 m. Audit pose netral bersih dari irisan track dengan rok dan sasis.
- Barisan 1:1 dibuka di Blender. Menunggu keputusan user tentang skala dan track sebelum detail serta rig. Game masih memakai model lama. [Sumber kandidat, angka dan render](tank-ringan-fraksi-2.md#model-pengganti-v2-29-november-2026).

### 2026-11-29, Claude — ledakan gaya BAR + cahaya ledakan (belum di-commit)
- Sejak commit `345dc6c`: bangunan tidak memakai energi (sudah di-commit). Belum di-commit: `LuaRules/Gadgets/efek_tempur_v2.lua` berisi lapisan ledakan gaya BAR (kilat tanah, cincin, percikan garis "-"; demo `blender-assets/fraksi-1/efek/ledakan/`) dan cahaya per ledakan.
- Cahaya: `Spring.AddMapLight`/`AddModelLight` diuji A/B dan tidak berpengaruh sama sekali. Penggantinya piringan Lua yang mengikuti tanah dengan blending `DST_COLOR, ONE`. Area ledakan terukur lebih terang +6 (unit) sampai +28 (bangunan) pada kanal R. Model unit belum ikut diterangi.
- Belum diuji: lapisan ledakan saat peluru kena tanah, serta gerak track Artileri F2/Heavy F1.

### 2026-11-28, Codex — loreng gelap Fraksi 1 dipasang

- Arahan lanjut dari user dipakai untuk memasang 14 file ke game aktif. SHA-256 cocok dan file lama dicadangkan. Uji Recoil dari salinan game aktif memuat LOD dan memunculkan semua sembilan unit.
- [Lokasi cadangan dan hasil uji](kamuflase-loreng-fraksi-1.md#pemasangan-ke-game-aktif).

### 2026-11-28, Codex — loreng gelap untuk sembilan unit Fraksi 1

- User memilih loreng gelap dan meminta semua unit. Atlas kandidat dan barisan Blender selesai. Kandidat Tank Destroyer membaca UV atlas yang ditunjuk material sumber. Robot Insinyur mendapat UV cat bertekstur. Kedua perubahan mencakup model utama dan LOD dengan posisi, pivot, dan indeks tetap cocok.
- [Serah terima, paket, dan render](kamuflase-loreng-fraksi-1.md). Recoil terisolasi memunculkan sembilan unit dan menghasilkan tiga screenshot. Paket aktif menunggu pemasangan Claude.

### 2026-11-28, Codex — pratinjau loreng gelap Fraksi 1

- Heavy Tank membuka varian hijau gelap dan cokelat tanah dengan pemisah khaki, bersebelahan dengan totol khaki. Audit mencocokkan 5.806 segitiga dan 188 pose.
- [File dan render](heavy-tank-fraksi-1.md#varian-loreng-gelap). Menunggu penilaian sebelum bake.

### 2026-11-28, Codex — pratinjau kamuflase totol khaki Fraksi 1

- Referensi kedua diuji pada Heavy Tank sebagai varian khaki dengan totol hijau zaitun dan cokelat kemerahan. Kedua skin dibarisin di Blender. Audit buka ulang cocok dengan 188 pose dan 5.806 segitiga.
- [File dan perbandingan pasir–totol](heavy-tank-fraksi-1.md#varian-totol-khaki). Menunggu penilaian sebelum bake atau penerapan ke unit lain.

### 2026-11-28, Codex — pratinjau kamuflase pasir Fraksi 1

- Heavy Tank dijadikan sampel untuk cat pasir dan bercak cokelat kemerahan ala semprot dari referensi user. Layer prosedural mengikuti bagian bergerak. Cek buka ulang cocok dengan 188 pose dan 5.806 segitiga sumber.
- [Barisan warna lama dan baru](heavy-tank-fraksi-1.md#pratinjau-kamuflase-pasir). Menunggu penilaian palet sebelum bake atau penerapan pada kendaraan Fraksi 1 lain. Aset serah terima lama tetap berlaku.

### 2026-11-28, Codex — Heavy Tank Fraksi 1 diserahkan ke Claude

- Bangkai diterima lewat arahan lanjut. Sumber Blender final memuat 5.806 segitiga hidup dan 1.446 bangkai. Cek ulang cocok untuk 16 PNG, dua moncong, dan 188 pose hidup.
- [Sumber final, checksum, dan kontrak impor](heavy-tank-fraksi-1.md#serah-terima-ke-claude). Pisahkan sisi roda dari 16 poros, turunkan patin untuk fase Recoil agar total tersimpan tetap di bawah 6.000, dan gunakan dua soket di bawah `laras`. Ekspor, data unit dan uji Recoil dilanjutkan Claude.

### 2026-11-28, Codex — bangkai Heavy Tank Fraksi 1

- Satu mesh statis 1.446 segitiga, 24,91% model hidup. Turret jebol dan miring, dua laras patah, kiri kehilangan rangkaian patin depan. Atlas 1K dengan tujuh PNG dan height 16-bit.
- [File dan barisan 1:1](heavy-tank-fraksi-1.md#bangkai). Audit buka ulang mencakup tapak, UV, tekstur, dan 188 pose hidup. Menunggu penilaian bangkai sebelum serah terima.

### 2026-11-28, Codex — UV dan bake Heavy Tank Fraksi 1

- Atlas PBR 2048² dengan height 16-bit, normal tangent, dan sembilan PNG terkemas. Audit mencatat nol piksel UV tumpang tindih. Gerak track dan soket cocok di 188 pose, total tetap 5.806 segitiga.
- [Sumber bertekstur, tiga warna tim, dan audit](heavy-tank-fraksi-1.md#uv-dan-bake-pbr). Menunggu penilaian tekstur sebelum bangkai.

### 2026-11-28, Codex — mesh game Heavy Tank Fraksi 1

- 86 mesh digabung menjadi 21 dengan 5.806 segitiga. Sabuk statis masuk badan, pose patin dan kaitan dua soket ke laras terjaga.
- Audit buka ulang cocok untuk 180 frame demo dan delapan pose miring. [File Blender, render, dan audit](heavy-tank-fraksi-1.md#mesh-game). Menunggu penilaian sebelum UV dan bake.

### 2026-11-28, Codex — detail dan rig Heavy Tank Fraksi 1

- Arahan lanjut dari user dipakai untuk detail dan rig. Total 5.806 segitiga, dua soket moncong, elevasi −4° hingga +18°, dan turret dinaikkan 6,5 cm untuk ruang putar.
- Demo Blender memverifikasi sinkronisasi pada 180 frame. Cek ulang mencakup 288 pose yaw/elevasi dan delapan cek kemiringan ±12°. [Demo, render, dan audit](heavy-tank-fraksi-1.md#detail-dan-rig). Menunggu penilaian sebelum penggabungan mesh game.

### 2026-11-28, Codex — blockout dan track Heavy Tank Fraksi 1

- Sumber Heavy Tank dua laras dilanjutkan pada salinan Blender. Skala sementara 1,85×, ukuran 10,15 × 4,58 × 3,06 m termasuk laras, dan 5.154 segitiga. Dua sabuk tertutup punya 51 patin per sisi. Cek pose diam mencatat nol irisan patin dengan rok baja.
- [Model, audit, dan barisan 1:1](heavy-tank-fraksi-1.md). Menunggu penilaian skala dan track sebelum detail, soket, serta rig. SHA-256 sumber cocok.

### 2026-11-28, Codex — Radar Fraksi 2 diserahkan ke Claude

- Model hidup 1.530 segitiga dan bangkai 670 segitiga siap sebagai sumber Blender. Aset memakai kunci `radar_f2`. Ekspor dan integrasi dilanjutkan Claude.
- [Sumber final, checksum, dan cek integrasi](radar-fraksi-2.md#serah-terima-ke-claude). Pertahankan node `parabola` dan sambungkan emisi runtime ke status daya agar lampu bisa padam.

### 2026-11-28, Codex — bangkai Radar Fraksi 2

- Bangkai satu mesh statis, 670 segitiga, atlas 1K. Panel jatuh, dudukan miring, dan enam puing tetap dalam tapak 8 × 8 m. Audit buka ulang mencakup UV, tujuh PNG, dan demo hidup 145 frame.
- [File Blender dan render barisan](radar-fraksi-2.md#bangkai-untuk-penilaian). Kunci kandidat `radar_f2`. Menunggu penilaian sebelum serah terima ke Claude.

### 2026-11-28, Codex — UV dan bake Radar Fraksi 2

- Radar bertekstur memakai atlas PBR 2048² dan height 16-bit dengan 0 piksel UV tumpang tindih. Sembilan PNG terkemas, 10 pose mesh, dan 145 frame putaran serta lampu lulus cek buka ulang. Total tetap 1.530 segitiga.
- [Render tiga warna tim dan demo daya](radar-fraksi-2.md#uv-dan-bake-pbr-untuk-penilaian). Menunggu penilaian sebelum bangkai. Ekspor final dan integrasi untuk Claude.

### 2026-11-28, Codex — mesh game Radar Fraksi 2

- 97 mesh digabung menjadi badan dan kepala putar. Total tetap 1.530 segitiga. Buka ulang memverifikasi geometri pada 10 pose dan putaran serta lampu pada 145 frame.
- [Demo Blender, render, dan audit](radar-fraksi-2.md#mesh-game-untuk-penilaian). Menunggu penilaian sebelum UV dan bake. Ekspor final dan integrasi mengikuti serah terima ke Claude.

### 2026-11-28, Codex — detail dan rig Radar Fraksi 2

- Blockout disetujui. Detail pintu, baut, kisi dan pengikat sensor ditambahkan. Dimensi tetap 7,10 × 6,66 × 6,63 m dengan 1.530 segitiga. Kepala mencapai 90°/detik kemudian melambat setelah daya mati.
- [Demo Blender dan audit 145 frame](radar-fraksi-2.md#detail-dan-putaran-untuk-penilaian). Menunggu penilaian untuk penggabungan mesh.

### 2026-11-28, Codex — blockout Radar Fraksi 2

- Radar dua panel pada menara tertutup. Ukuran 7,10 × 6,66 × 6,63 m dan 614 segitiga. Tapak 8 × 8 m. Kepala `parabola` dipisah dengan pivot Z=4,837 m dan sapuan 6,58 m.
- [File Blender, barisan 1:1, dan pengukuran](radar-fraksi-2.md). Menunggu penilaian bentuk dan skala sebelum detail serta animasi.

### 2026-11-28, Claude — Artileri F2 masuk game (belum di-commit)

- Ekspor dan konversi di `blender-assets/fraksi-2/tank-artilery-f2-review/` (`ekspor_artileri_f2.py`, `siapkan_recoil_artileri_f2.py`, turunan skrip Destroyer F2). Paket di `.cache/kandidat/fraksi-2/artileri/`, terdaftar di `tools/pasang_fraksi2.py` dan `padanan` di `gamedata/fraksi2.lua`. Model hidup 4.840 segitiga tersimpan (8 fase track), 3.272 tampil. Bangkai 996.
- `rig.netral` = 35,79°. `scripts/unit_fraksi1.lua` memutar laras relatif terhadap sudut itu dan memakai pose diam `max(15°, rig.min)`. Pengecekan nama `artileri_ringan` di skrip unit dan HUD kini memakai `customParams.dasar`.
- Uji Recoil: tembak dekat (35 m) dan jauh (110 m) jalan, laras naik sesuai jarak, dan opsi produksi Vehicle Factory F2 sudah ada. Gerak track belum terlihat karena perintah Move dari hook uji juga diabaikan untuk Artileri F1 (masalah hook, bukan unit).
### 2026-11-28, Codex — Artileri Fraksi 2 disetujui dan diserahkan

- User menyetujui bangkai dan meminta serah terima ke Claude. File Blender final berisi model hidup 4.168 segitiga, bangkai 996 segitiga, dan atlas terkemas. Kedua root memakai kunci `artileri_ringan_f2`.
- [Petunjuk ekspor dan integrasi Artileri](artileri-fraksi-2.md#serah-terima-ke-claude) mencatat scene produksi, rig dan soket, anggaran fase track, offset elevasi netral 35,79°, serta cek Recoil yang masih terbuka.

### 2026-11-28, Claude — ekspor final dan integrasi Fraksi 2 (belum di-commit)

- Ekspor ulang 9 aset (soket menara ikut) dan uji batch lulus 15/15. `--publish` memasukkannya ke inventaris di `batch-recoil/ekspor-recoil/` (628 berkas).
- Integrasi:
  - `tools/pasang_fraksi2.py`: model, rig, dan potret.
  - `gamedata/fraksi2.lua`: def cermin Fraksi 1, Engineer Tank, dan Heavy Tank.
  - `gamedata/fraksi.lua`: identitas lintas fraksi.
  - Pilihan fraksi di menu (`fraksi_<tim>=2`).
  - Gadget daya, rawat, rebut titik, mesin, efek, dan AI (`lawan_skenario` menimpa id per tim) disesuaikan.
  - `TextureMemPoolSize = 1024` di config rilis.
- Jebakan: rig Fraksi 2 membatasi laras −3° sampai −5° sehingga tank tidak menembak ke bawah lereng. `unit_fraksi1.lua` kini memakai batas tembak padanan Fraksi 1. Laras model tetap dibatasi rig.
- Artileri Fraksi 2 (Codex) belum masuk. Kalau sudah lulus, tambahkan ke `PAKET` di `pasang_fraksi2.py` dan `padanan` di `fraksi2.lua` (`artileri_ringan_f2`). `F.kunci` otomatis memakainya.
- Angka uji ada di README bagian Fraksi 2.

### 2026-11-28, Codex — bangkai Artileri Fraksi 2

- Bangkai 996 segitiga dalam satu mesh statis, atlas 1K, atap jebol, laras patah, dan track kiri putus. Buka ulang memverifikasi 7 PNG, UV dan 23 pose model hidup. Barisan 1:1 siap untuk penilaian.
- [Sumber Blender dan catatan serah terima](artileri-fraksi-2.md#bangkai-untuk-penilaian). Kunci kandidat `artileri_ringan_f2`. Ekspor final dan integrasi untuk Claude setelah penilaian.

### 2026-11-28, Codex — UV dan bake Artileri Fraksi 2

- Atlas PBR 2048² dan height 16-bit selesai. Audit 0 piksel UV tumpang tindih, sembilan PNG terkemas, tiga warna tim, serta 23 pose rig lulus. Model tetap 10 mesh dan 4.168 segitiga.
- [File Blender, render tiga warna tim, dan laporan](artileri-fraksi-2.md#uv-dan-bake-pbr-untuk-penilaian). Menunggu penilaian sebelum membuat bangkai. Ekspor final dan integrasi untuk Claude.

### 2026-11-28, Codex — mesh game Artileri Fraksi 2

- Penggabungan dari salinan sesi Blender aktif menghasilkan 10 mesh dari 59, tetap 4.168 segitiga. Buka ulang mencocokkan pivot, soket dan patin di 23 pose. Camo dan strip tim terjaga.
- [Demo, render, dan audit](artileri-fraksi-2.md#mesh-game-untuk-penilaian). Menunggu penilaian sebelum UV dan bake. Ekspor final serta integrasi tetap untuk Claude.

### 2026-11-28, Codex — detail dan rig Artileri Fraksi 2

- Model 4.168 segitiga dengan palka, kisi, visor, lampu, strip tim, dan tutup hub. Demo 184 frame di Blender menyinkronkan roda dan track. Rumah laras tetap dengan usulan elevasi 18°–60°.
- Buka ulang lulus untuk 15 pose dan 85 sudut cek laras. [Laporan dan demo](artileri-fraksi-2.md#detail-dan-rig-untuk-penilaian). Menunggu penilaian sebelum penggabungan mesh game. Ekspor final serta integrasi tetap untuk Claude.

### 2026-11-28, Codex — blockout Artileri Fraksi 2

- File aktif user `tank-artilery-f2.blend` dikonfirmasi lewat MCP Blender. Salinan blockout dengan dua sabuk, 56 patin per sisi dan camo piksel dibuka di jendela yang sama. Ukuran usulan 6,35 × 4,05 × 5,04 m, 3.436 segitiga.
- [Laporan dan barisan Blender](artileri-fraksi-2.md). Menunggu penilaian bentuk dan skala sebelum detail dan rig. Ekspor final serta integrasi tetap untuk Claude.

### 2026-11-28, Codex — serah terima ekspor dan integrasi Fraksi 2

- User menyerahkan ekspor final dan integrasi ke Claude. Paket sumber berisi 15 aset dan 423 berkas. SHA-256 seluruh paket cocok.
- Enam tank punya paket Recoil yang sudah diuji per aset. Sembilan aset lain punya ekspor percobaan terpisah. Uji gabungan masih perlu diulang setelah koreksi soket Menara dan pemasangan data rig Tank Insinyur. Roster aktif belum dipasang.
- [Inventaris, temuan uji, dan jalur lanjut untuk Claude](batch-aset-fraksi-2.md#serah-terima-ekspor-dan-integrasi-ke-claude).

### 2026-11-28, Codex — Medium Tank Destroyer masuk batch Fraksi 2

- Penambahan disetujui lewat arahan lanjut. Paket Medium Tank Destroyer mencakup model hidup dan bangkai, atlas, varian Recoil, rig, dan bukti uji.
- Audit SHA-256 cocok untuk 37 berkas Destroyer dan seluruh 423 berkas batch. Batch berisi 15 aset. Enam paket tank sudah memiliki varian Recoil dan sembilan aset masih berupa sumber Blender. [Inventaris dan langkah berikutnya](batch-aset-fraksi-2.md)

### 2026-11-28, Codex — ekspor kandidat Medium Tank Destroyer Fraksi 2

- GLB standar hidup 4.920 segitiga dan bangkai 1.192. Varian hidup Recoil 5.592 segitiga tersimpan dengan delapan fase per sisi, 4.024 tampil. Cek nama, pivot, UV, dan soket lulus.
- Uji grafis Central Hill selesai untuk tiga warna tim, bangkai, putaran roda, 182 pergantian fase track, dan elevasi blok laras −4° sampai +14°. Jarak engsel ke soket tetap 37,852 elmo. Menunggu penilaian sebelum masuk batch. [Laporan, pratinjau, dan manifest](medium-destroyer-fraksi-2.md#ekspor-kandidat-dan-uji-recoil)

### 2026-11-28, Codex — bangkai Medium Tank Destroyer Fraksi 2

- Bangkai dari model baked memuat atap robek, laras patah, dan track kiri putus. Satu mesh, 1.192 segitiga atau 24,23% dari model hidup. Jejak visual berada dalam batas sasis hidup.
- Buka ulang lulus untuk mesh statis, UV, PBR 1K, tujuh PNG terkemas, dan 19 pose model hidup. Menunggu penilaian sebelum ekspor dan uji Recoil. [Laporan dan render](medium-destroyer-fraksi-2.md#bangkai-untuk-penilaian)

### 2026-11-28, Codex — UV dan bake Medium Tank Destroyer Fraksi 2

- Atlas PBR 2048² sudah dibake dari versi poros revisi. Sembilan tekstur terkemas termasuk mask tim, emisi, serta height 16-bit. Buka ulang lulus cek PNG, kanal ORM, dan nol piksel UV tumpang tindih.
- Model tetap 15 mesh dan 4.920 segitiga. Audit ulang 19 pose dan sapuan elevasi 37 sudut lulus. Menunggu penilaian material sebelum membuat bangkai. [Laporan dan pratinjau](medium-destroyer-fraksi-2.md#uv-dan-bake-pbr-untuk-penilaian)

### 2026-11-28, Codex — revisi poros elevasi Medium Tank Destroyer Fraksi 2

- Poros X lokal dipindah ke tengah blok pangkal yang ditandai user. Blok dan laras kini naik-turun bersama pada −4° hingga +14°. Geometri netral cocok dan mesh tetap 4.920 segitiga.
- Buka ulang lulus untuk 19 pose rig dan 37 sudut pengecekan dudukan depan. Versi revisi sudah terbuka di Blender untuk penilaian sebelum UV dan bake. [Laporan dan perbandingan](medium-destroyer-fraksi-2.md#revisi-poros-elevasi)

### 2026-11-28, Codex — mesh game Medium Tank Destroyer Fraksi 2

- Sebanyak 65 mesh menjadi 15 mesh dengan 4.920 segitiga. Dua sabuk statis ikut badan. Patin, roda, laras, dan soket mempertahankan geraknya.
- Buka ulang dan cek 19 pose lulus, termasuk empat kemiringan ±12°. Camo dan strip tim masih prosedural. Menunggu penilaian sebelum UV dan bake PBR. [Laporan dan render](medium-destroyer-fraksi-2.md#mesh-game-untuk-penilaian)

### 2026-11-28, Codex — detail dan rig Medium Tank Destroyer Fraksi 2

- Palka, kisi mesin, visor, lampu, bracket, dan strip tim ditambahkan. Kandidat 4.920 segitiga. Rumah laras tetap dengan elevasi laras −4° hingga +14°.
- Demo Blender menggerakkan roda dan patin dari satu jarak. Cek pembukaan ulang mencakup 15 pose dan soket pada empat kemiringan ±12°. Menunggu penilaian sebelum penggabungan mesh game. [Laporan dan render](medium-destroyer-fraksi-2.md#detail-dan-rig-untuk-penilaian)

### 2026-11-28, Codex — blockout Medium Tank Destroyer Fraksi 2

- Blockout user dilanjutkan pada salinan di Blender. Roda diringankan dan dipasangi dua sabuk tertutup, masing-masing 56 patin dan mencakup 11 roda. Kandidat 4.452 segitiga dengan camo piksel Fraksi 2.
- Usulan skala 1,27× menghasilkan 10,078 × 3,602 × 3,027 m. File dibuka ulang dan lolos cek jumlah segitiga, sabuk, celah roda, dan SHA-256 sumber. Menunggu penilaian atas barisan 1:1 sebelum rig dan detail. [Laporan dan pratinjau](medium-destroyer-fraksi-2.md)

### 2026-11-27, Codex — Tank Insinyur masuk batch Fraksi 2

- Arahan lanjut menyetujui penambahan Tank Insinyur ke batch. Paket berisi model hidup 5.684 segitiga, bangkai 1.324, varian Recoil, rig, skrip konstruksi, atlas, dan bukti uji.
- SHA-256 cocok untuk 38 berkas Tank Insinyur dan seluruh 386 berkas dari 14 aset pada batch. Sembilan aset masih berupa sumber Blender. Langkah berikutnya ekspor kesembilannya dan uji satu batch di salinan Recoil. [Inventaris dan status batch](batch-aset-fraksi-2.md)

### 2026-11-27, Codex — ekspor kandidat Tank Insinyur Fraksi 2

- GLB hidup 5.684 segitiga dan bangkai 1.324. Varian Recoil hidup menyimpan 5.684 segitiga termasuk delapan fase per sisi. Satu fase per sisi memakai 3.992 segitiga saat jalan dan 4.004 saat kerja.
- Uji grafis Central Hill memeriksa tiga warna tim, roda, 113 pergantian fase track, bangkai, dan pembangunan Gardu dari soket alat. Lengan kembali dan lampu padam saat berhenti. Paket Mode B siap dinilai sebelum dikumpulkan ke batch. [Laporan, pratinjau, dan petunjuk integrasi](tank-insinyur-fraksi-2.md#ekspor-kandidat-dan-uji-recoil)

### 2026-11-27, Codex — bangkai Tank Insinyur Fraksi 2

- Bangkai dengan atap jebol, lengan tertekuk, dan track kiri putus selesai di Blender. Satu mesh statis, 1.324 segitiga (23,29% dari model hidup), dengan atlas PBR 1024² dan tanpa emisi.
- Buka ulang lulus untuk skala, radius, UV, dan 7 PNG terkemas. Rig hidup cocok pada 15 pose. Menunggu penilaian visual sebelum ekspor dan uji kandidat Recoil. [Laporan dan pratinjau](tank-insinyur-fraksi-2.md#bangkai-untuk-penilaian)

### 2026-11-27, Codex — UV dan bake Tank Insinyur Fraksi 2

- Atlas 2048² memuat PBR, mask tim, emisi, dan height 16-bit. Sembilan peta terkemas cocok saat dibuka ulang. Atlas punya 0 piksel UV tumpang tindih dan 112,55 texel/m.
- Model tetap 14 mesh dan 5.684 segitiga. Verifikasi 15 pose, lampu depan, indikator kerja, dan tiga warna tim selesai. Setelah penilaian, lanjut bangkai. [Laporan dan pratinjau bake](tank-insinyur-fraksi-2.md#uv-dan-bake-pbr-untuk-penilaian)

### 2026-11-27, Codex — mesh game Tank Insinyur Fraksi 2

- Menggabungkan 48 mesh menjadi 14 bagian berporos dengan 5.684 segitiga. Sabuk tetap di badan, kedua kelompok patin mempertahankan shape key, dan soket ikut boom.
- Posisi, normal, camo, serta rig cocok pada 15 pose dan empat kemiringan ±12°. Pembukaan ulang lulus. Setelah penilaian, lanjut unwrap dan bake PBR. [Laporan dan demo](tank-insinyur-fraksi-2.md#mesh-game-untuk-penilaian)

### 2026-11-27, Codex — detail dan rig Tank Insinyur Fraksi 2

- Visor, lampu, kisi servis, dudukan putar, engsel, dan kepala alat dipasang pada model yang disetujui. Model detail 5.684 segitiga. Camo mengikuti bagian bergerak.
- Demo 216 frame memperlihatkan maju, berhenti, kerja, lipat, dan mundur. Cek ulang 15 pose dari file Blender lulus untuk roda, track, lengan, serta soket. Setelah penilaian, lanjut mesh game per bagian. [Laporan, render, dan demo](tank-insinyur-fraksi-2.md#detail-dan-rig-untuk-penilaian)

### 2026-11-27, Codex — blockout Tank Insinyur Fraksi 2 untuk penilaian

- Sumber aktif user disalin lewat Blender lokal. Kandidat mempertahankan badan, lengan, dan posisi roda. Track tertutup ditambahkan dengan 60 patin per sisi, material camo dari resep Fraksi 2, dan strip tim di atap. Total 5.920 segitiga.
- Ukuran barisan 1:1 adalah 4,678 × 5,128 × 4,181 m. Render RTS, samping, dan barisan dengan Scout serta Medium siap dinilai. Langkah berikutnya detail kabin dan lengan kerja serta rig setelah penilaian bentuk dan skala. [Laporan dan file Blender](tank-insinyur-fraksi-2.md).

### 2026-11-27, Codex — Tank Ringan masuk batch Fraksi 2

- Bake roda ke atlas PBR 2048² selesai. GLB standar hidup 5.676 segitiga dan bangkai 5.028. Varian Recoil menyimpan 5.876 segitiga hidup termasuk empat fase per sisi, dengan 5.240 segitiga saat satu fase per sisi tampil.
- Uji grafis di salinan Recoil lulus untuk tiga warna tim, perpindahan 116,2 elmo, putaran roda, 112 pergantian fase track, elevasi moncong, dan bangkai. Metadata yaw ±5° disiapkan untuk integrasi. [Laporan dan pratinjau](tank-ringan-fraksi-2.md).
- Batch 13 aset dan 348 file lolos audit SHA-256. Langkah berikutnya mengekspor sembilan aset Blender tersisa lalu menguji semuanya dalam satu salinan Recoil. [Status batch](batch-aset-fraksi-2.md).

### 2026-11-27, Codex — Tank Ringan Fraksi 2 dipertahankan dan diringankan

- User membatalkan penghapusan dan meminta batas 6.000 segitiga. Kandidat Blender memakai sumber asli, 5.728 segitiga model hidup dan 5.098 bangkai, dengan camo dari PNG barisan, roda 12 sisi, serta 53 mata per track.
- Perbandingan skala, pembukaan ulang file, 12 pose, dan soket laras lulus. [Laporan dan render](tank-ringan-fraksi-2.md). Setelah penilaian, bake roda lalu ekspor dan uji varian Recoil sebelum menambahkannya ke batch.

### 2026-11-27, Codex — Heavy Tank masuk batch Fraksi 2

- Ekspor GLB standar menghasilkan 5.192 segitiga hidup dan 5.510 bangkai. Varian Recoil hidup menyimpan 5.760 segitiga termasuk lima fase track per sisi, dengan 4.624 segitiga saat satu fase per sisi tampil.
- Uji grafis di salinan Recoil lulus untuk tiga warna tim, roda, track, elevasi tiga soket, dan bangkai. [Laporan Heavy Tank](heavy-tank-fraksi-2.md). Tiga moncong tersedia di rig kandidat untuk integrasi tembak.
- Batch berisi 12 aset dan 312 file yang cocok dengan audit SHA-256. Tank Ringan masih perlu diringankan. [Inventaris dan status batch](batch-aset-fraksi-2.md).

### 2026-11-27, Codex — Heavy Tank Fraksi 2 diringankan dan dimetalikkan
- Model hidup turun dari 26.203 ke 5.217 segitiga. Bangkai turun dari 6.489 ke 5.519. Camo dikemas dari PNG barisan dan metallic rata-rata pelat bercamo naik dari 0,55 ke 0,94, roughness 0,36.
- Pivot, tiga soket, tujuh pose, dan gerak track relatif ke sasis lulus di Blender. Tiga warna tim dan bangkai dirender. Kandidat terbuka di Blender. [Laporan dan render](heavy-tank-fraksi-2.md). Menunggu penilaian sebelum dimasukkan ke batch.

### 2026-11-27, Codex — Substation masuk batch, audit dua tank Fraksi 2
- Bangkai Substation disetujui lewat arahan lanjut. [Batch Fraksi 2](batch-aset-fraksi-2.md) berisi sebelas aset dan 277 file yang lolos audit SHA-256. Salinan Blender Substation dibuka ulang. Model hidup 3.652 segitiga, bangkai 908, dan 16 PNG terkemas cocok.
- GLB lama Tank Ringan 30.536 / 5.098 segitiga, Heavy Tank 26.203 / 6.489 segitiga (hidup / bangkai). Audit barisan mengonfirmasi albedo terkemas keduanya berbeda dari PNG camo hasil bake. Gunakan PNG barisan saat menyiapkan mesh ringan. [Audit camo](camo-piksel-fraksi-2.md).

### 2026-11-27, Codex — bangkai Substation Fraksi 2
- Bake disetujui lewat arahan lanjut. Atap trafo jebol, palang tembaga putus, dan satu isolator jatuh. Bangkai satu mesh statis, 908 segitiga, muat tapak usulan 8 × 8 m. Atlas PBR 1K, lampu padam dan panel tim dilepas.
- Sumber dibuka ulang dalam barisan 1:1 hidup dan bangkai. Enam belas PNG terkemas cocok dengan file mentah. [Laporan dan render Substation](substation-fraksi-2.md#bangkai). Menunggu penilaian sebelum dikumpulkan ke batch Fraksi 2.

### 2026-11-26, Codex — UV dan bake Substation Fraksi 2
- Mesh game disetujui lewat arahan lanjut. Atlas PBR 2048² dan height 16-bit selesai. Pulau UV pegangan pintu servis dipisah agar tidak bertumpuk. Geometri dan pivot cocok dengan sumber, total 3.652 segitiga.
- Tiga warna tim, lampu teal, dan render dekat diperiksa. Sembilan PNG terkemas cocok dengan sumber setelah dibuka ulang di Blender. [Laporan Substation](substation-fraksi-2.md#uv-dan-bake). Menunggu penilaian tekstur sebelum membuat bangkai.

### 2026-11-26, Codex — mesh game Substation Fraksi 2
- Detail disetujui. Sebanyak 70 mesh digabung jadi satu mesh statis, total 3.652 segitiga. Pivot, triangulasi, posisi vertex, normal, dan material cocok dengan sumber.
- Model dibuka ulang dan tiga warna tim diperiksa dari kamera RTS. [Laporan Substation](substation-fraksi-2.md#mesh-game). Menunggu penilaian sebelum UV dan bake PBR.

### 2026-11-26, Codex — detail Substation Fraksi 2
- Arahan lanjut dipakai untuk menambah panel servis, ventilasi, sambungan terminal, rel pendingin, dan konduit belakang. Total 3.652 segitiga, dimensi 7,55 × 7,43 × 5,21 m.
- Model dibuka ulang di Blender dan render RTS, dekat, serta belakang sudah diperiksa. [Laporan Substation](substation-fraksi-2.md#detail). Menunggu penilaian detail sebelum mesh game statis.

### 2026-11-26, Codex — Relay masuk batch, penilaian Substation
- Bangkai Relay disetujui. [Batch Fraksi 2](batch-aset-fraksi-2.md) berisi sepuluh aset dan 250 file yang lolos audit SHA-256. Salinan `.blend` Relay dibuka ulang. Model hidup 2.156 segitiga, bangkai 684, dan 16 PNG terkemas cocok. Ekspor bersama masih menunggu.
- [Substation](substation-fraksi-2.md) terbuka di Blender pada skala 1:1 bersama HQ, Relay final, dan Robot Infanteri. Dimensi 7,55 × 7,43 × 5,21 m, total 1.984 segitiga. Render RTS dan dekat sudah diperiksa. Menunggu persetujuan bentuk dan skala sebelum detail Substation.

### 2026-11-26, Codex — bangkai Relay Fraksi 2
- Bake disetujui lewat arahan lanjut. Kepala pemancar roboh, antena dan tiang puncak patah, lampu padam. Bangkai satu mesh statis, 684 segitiga, muat tapak usulan 8 × 8 m, atlas PBR 1K.
- Sumber dibuka ulang dalam perbandingan hidup dan bangkai 1:1. Tujuh PNG bangkai terkemas cocok dengan file mentah. [Laporan dan render Relay](relay-fraksi-2.md#bangkai). Menunggu penilaian sebelum dikumpulkan ke batch Fraksi 2.

### 2026-11-26, Codex — UV dan bake Relay Fraksi 2
- Mesh game disetujui. Bake PBR 2048² dengan height 16-bit selesai. UV tanpa tumpang tindih. Pembukaan ulang Blender memverifikasi 2.156 segitiga, pivot, dan sembilan PNG terkemas.
- Camo, lampu teal, dan tiga warna tim dicek lewat render. [Laporan Relay](relay-fraksi-2.md#uv-dan-bake). Menunggu penilaian tekstur sebelum membuat bangkai. Ekspor menunggu batch Fraksi 2.

### 2026-11-26, Codex — mesh game Relay Fraksi 2
- Sesudah detail disetujui, 42 mesh digabung menjadi satu mesh statis dengan 2.156 segitiga. Pivot, triangulasi, posisi vertex, normal sudut, dan penempatan material cocok dengan sumber.
- Tiga warna tim dan lampu teal dicek lewat render RTS. Model dibuka ulang di Blender. [Laporan Relay](relay-fraksi-2.md#mesh-game). Menunggu penilaian sebelum UV dan bake PBR.

### 2026-11-26, Codex — detail Relay Fraksi 2
- User menyetujui bentuk tripod dan skala. Baut umpak, kotak servis, konduit, braket antena, serta flens puncak ditambahkan. Relay berukuran 6,578 × 6,578 × 8,61 m dengan 2.156 segitiga dan satu lampu status teal.
- Verifikasi pembukaan ulang serta render RTS, tampak dekat, dan belakang lulus. [Laporan Relay](relay-fraksi-2.md#detail). Menunggu persetujuan detail sebelum mesh game statis.

### 2026-11-26, Codex — Depot masuk batch, penilaian Relay
- Bangkai Depot disetujui lewat arahan lanjut. [Batch Fraksi 2](batch-aset-fraksi-2.md) berisi sembilan aset dan 223 file yang lolos audit SHA-256. Salinan `.blend` Depot dibuka ulang, 2.888 segitiga hidup, 716 segitiga bangkai, dan 16 PNG terkemas cocok. Ekspor bersama masih menunggu.
- [Relay](relay-fraksi-2.md) terbuka di Blender pada barisan 1:1 dengan HQ, Robot Infanteri, dan Substation. Relay berukuran 6,578 × 6,578 × 8,61 m dengan 1.016 segitiga. Render RTS dan tampak dekat sudah diperiksa. Menunggu persetujuan bentuk dan skala sebelum detail Relay.

### 2026-11-26, Codex — bangkai Depot Fraksi 2
- Atap tengah jebol, tudung samping amblas, dan puing berserakan di pelataran. Bangkai satu mesh statis, 716 segitiga, muat di tapak usulan 16 × 16 m. Atlas PBR 1K, lampu padam dan panel tim dilepas.
- Sumber dibuka ulang di Blender dalam barisan 1:1 hidup dan bangkai. Tujuh PNG bangkai cocok dengan berkas mentah. [Laporan dan render Depot](depot-fraksi-2.md#bangkai). Menunggu penilaian sebelum Depot dikumpulkan ke batch Fraksi 2.

### 2026-11-26, Codex — UV dan bake Depot Fraksi 2
- Atlas PBR 2048² selesai, termasuk height 16-bit. Sumber tahap baru dibuka ulang di Blender dan sembilan PNG di dalam .blend cocok dengan file terpisah. Total 2.888 segitiga.
- UV tanpa tumpang tindih. Semua 15 sinar jalur dan 15 sampel ramp lulus. Render RTS tiga warna tim dan tampak halaman tersedia di [laporan Depot](depot-fraksi-2.md). Menunggu penilaian tekstur sebelum membuat bangkai. Ekspor dijadwalkan bersama batch Fraksi 2.

### 2026-11-26, Codex — mesh game Depot Fraksi 2
- Setelah detail disetujui, Depot digabung dari 64 mesh menjadi satu mesh statis. Total 2.888 segitiga. Pivot, triangulasi, posisi, normal, dan material diperiksa terhadap sumber.
- Uji ulang 15 sinar akses dan 15 sampel ramp lulus. Tiga warna tim dirender dari kamera RTS. [Laporan Depot](depot-fraksi-2.md). Tahap berikut setelah penilaian adalah UV dan bake PBR.

### 2026-11-26, Codex — detail Depot Fraksi 2
- Arahan lanjut dipakai untuk mendetailkan tiga bay, peti, atap, dan akses tengah. Ramp naik 26 cm dengan kemiringan 7,26°. Total 2.888 segitiga. Detail dan ramp muat di usulan tapak 16 × 16 m.
- 15 sinar akses dan 15 sampel tinggi ramp lulus di Blender. [Laporan Depot](depot-fraksi-2.md). Tahap berikut setelah penilaian adalah mesh game statis.

### 2026-11-26, Codex — penilaian blockout Depot Fraksi 2
- Sesudah persetujuan menara, [Depot](depot-fraksi-2.md) dibarisin bersama HQ, Pabrik Kendaraan, dan kedua robot. Bangunan berukuran 14,69 × 14,90 × 4,77 m dengan 2.284 segitiga. Jalur di atas pelataran lolos 15 uji sinar.
- Sumber Blender dan tiga render tersedia. Langkah berikut setelah bentuk dan skala disetujui adalah detail Depot. Batch Fraksi 2 berisi delapan aset.

### 2026-11-26, Codex — acuan camo Menara Pertahanan Fraksi 2
- User menandai ada versi camo berbeda. Atlas yang tampil di render barisan tersimpan sebagai `menara-camo-base.png`. Gambar terkemas di `.blend` barisan masih berisi atlas cokelat berdasarkan SHA-256.
- User mengonfirmasi versi camo piksel. `tower-defense-f2-bangkai-camo-piksel.blend` mengemas atlas itu dan bangkai 602 segitiga. Model masuk batch Fraksi 2 sebagai aset kedelapan. Verifikasi SHA-256 196 file dan pembukaan salinan Blender lulus. Ekspor Recoil dijadwalkan bersama batch. [Laporan](../../blender-assets/fraksi-2/tower-defense-f2-review/catatan-tower-f2.md#bangkai).

### 2026-11-26, Codex — bangkai Menara Pertahanan Fraksi 2
- User meminta Menara didahulukan. Bangkai dari geometri dan atlas menara hidup sudah tersedia di Blender. Satu mesh statis 602 segitiga, alas 4 × 4 m, tinggi 5,775 m, dengan atlas PBR gosong 1024².
- Geometri dan kontrol model hidup cocok pada 13 pose. PBR bangkai memakai tujuh PNG. [Laporan dan render](../../blender-assets/fraksi-2/tower-defense-f2-review/catatan-tower-f2.md#bangkai). Tahap berikut setelah penilaian adalah menambahkan model hidup dan bangkai ke batch Fraksi 2.

### 2026-11-26, Codex — Pabrik Kendaraan masuk batch Fraksi 2
- User menyetujui bangkai. Model hidup 2.900 segitiga, bangkai 682 segitiga, atlas PNG, render dan laporan rig dikumpulkan di `.cache/kandidat/fraksi-2/batch-recoil/pabrik-kendaraan-f2/`.
- [Batch Fraksi 2](batch-aset-fraksi-2.md) sekarang berisi 7 aset dan 173 file. SHA-256 semua salinan cocok. Sumber pabrik dibuka ulang di Blender dan gerak pintu diperiksa. Ekspor menunggu batch. Pekerjaan bangunan berikutnya adalah penilaian blockout Depot.

### 2026-11-26, Codex — bangkai Pabrik Kendaraan Fraksi 2
- Arahan lanjut dipakai untuk membuat bangkai dari atlas dan geometri model hidup. Satu mesh statis 682 segitiga, 23,52% dari model hidup. Atap jebol, ventilasi miring, dan dua bilah pintu roboh. Atlas gosong 1024².
- File Blender membuka model hidup dan bangkai pada skala 1:1. [Laporan Pabrik Kendaraan](pabrik-kendaraan-fraksi-2.md). Tahap berikut setelah penilaian adalah mengumpulkan pabrik ke batch Fraksi 2.

### 2026-11-26, Codex — atlas PBR Pabrik Kendaraan Fraksi 2
- Mesh game disetujui lewat arahan lanjut. Atlas PBR 2048² selesai dengan sembilan PNG termasuk mask tim dan height 16-bit. Audit UV mencatat nol piksel bertumpuk.
- Verifikasi 79 pose, sembilan sampel lampu, dan 21 frame jalur Heavy Tank lulus. Tiga warna tim dan demo produksi sudah dirender. [Laporan Pabrik Kendaraan](pabrik-kendaraan-fraksi-2.md). Langkah berikut setelah penilaian adalah membuat bangkai.

### 2026-11-26, Codex — mesh game Pabrik Kendaraan Fraksi 2
- Arahan lanjut dipakai untuk menggabungkan 81 mesh menjadi 17 bagian dengan total 2.900 segitiga. Badan, 15 bilah, dan lampu dicek pada 79 pose. Bukaan dan jalur Heavy Tank diuji ulang.
- Demo dan render tiga warna tim tersedia di Blender. [Laporan Pabrik Kendaraan](pabrik-kendaraan-fraksi-2.md). Tahap berikut setelah penilaian adalah UV dan bake. Ekspor Recoil tetap menunggu batch.

### 2026-11-26, Codex — detail dan rig Pabrik Kendaraan Fraksi 2
- Blockout disetujui user. Detail hanggar dan rig pintu 15 bilah selesai dengan 2.900 segitiga. Lampu produksi menyala ketika garasi beroperasi di demo.
- 74 pose pintu bebas benturan. Bukaan lolos 35 sinar dan jalur Heavy Tank di 21 frame. Demo Blender siap untuk penilaian. [Laporan Pabrik Kendaraan](pabrik-kendaraan-fraksi-2.md). Langkah berikut setelah disetujui: mesh game per bagian.

### 2026-11-26, Codex — Pabrik Robot masuk batch, penilaian Pabrik Kendaraan
- Arahan lanjut dipakai untuk mengumpulkan Pabrik Robot hidup dan bangkai. [Batch Fraksi 2](batch-aset-fraksi-2.md) berisi 6 aset dan 149 file yang dicocokkan SHA-256. Salinan `.blend` pabrik dibuka ulang dan dicek, 3.064 segitiga hidup dan 724 bangkai dengan atlas terkemas.
- [Pabrik Kendaraan](pabrik-kendaraan-fraksi-2.md) tampil 1:1 bersama HQ, Pabrik Robot, dan Heavy Tank. Ukuran 15,630 × 15,685 × 7,370 m, 1.936 segitiga. Bukaan 6,48 × 4,61 m lolos 18 uji sinar sampai sebelum pintu statis. Langkah berikut setelah persetujuan bentuk dan skala adalah detail dan rig pintu.

### 2026-11-26, Codex — bangkai Pabrik Robot Fraksi 2
- Bangkai dibuat dari geometri dan atlas pabrik hidup yang sudah dibake. Satu mesh statis 724 segitiga, 23,63% dari model hidup. Bentang tengah atap runtuh, bilah pintu jatuh, dan lampu padam. Atlas 1024² gosong memakai UV yang sudah diaudit.
- Sumber Blender membuka perbandingan hidup dan rusak 1:1. [Laporan Pabrik Robot](pabrik-robot-fraksi-2.md). Langkah berikut setelah disetujui: kumpulkan pabrik ke batch Fraksi 2. Ekspor Recoil menunggu batch.

### 2026-11-26, Codex — atlas PBR Pabrik Robot Fraksi 2
- Mesh game disetujui. Satu atlas PBR 2048² dibake dengan sembilan PNG, termasuk mask tim dan height 16-bit. Audit UV mencatat nol piksel tumpang tindih.
- 63 pose dan uji sinar pintu tetap cocok. Kedua indikator diuji di 8 frame. Tekstur yang dipack cocok dengan PNG mentah dan tiga warna tim sudah dirender. [Laporan Pabrik Robot](pabrik-robot-fraksi-2.md).
- Langkah berikut setelah penilaian: buat bangkai Pabrik Robot. Ekspor tetap menunggu batch Fraksi 2.

### 2026-11-26, Codex — mesh game Pabrik Robot Fraksi 2
- Atas arahan lanjut, 78 mesh digabung menjadi 12 bagian dengan total tetap 3.064 segitiga. Mesh badan, sembilan bilah pintu, serta indikator siaga dan produksi telah dicek pada 63 pose.
- Pintu dan jalur produksi dicek dengan sinar pada kedua ujung pose buka dan tutup. Tiga warna tim serta pose robot keluar dirender dari Blender. [Laporan Pabrik Robot](pabrik-robot-fraksi-2.md).
- Langkah berikut setelah penilaian: UV dan bake PBR. Ekspor masih dijadwalkan bersama batch aset Fraksi 2.

### 2026-11-26, Codex — bangkai robot disetujui, detail dan rig Pabrik Robot
- Sumber hidup, bangkai, atlas, dan bukti penilaian Infanteri dan Roket ditambahkan ke [batch Fraksi 2](batch-aset-fraksi-2.md). Total lima aset, 126 file. Ekspor bersama masih ditunda.
- [Pabrik Robot](pabrik-robot-fraksi-2.md) dibarisin 1:1 dengan HQ, Infanteri, dan Roket. Ukuran 14,70 × 14,86 × 6,66 m dan 2.116 segitiga. Bukaan 4,50 × 3,65 m lolos 27 uji sinar sampai sebelum daun pintu statis.
- User menyetujui blockout. Detail dan rig sembilan bilah selesai di Blender dengan 3.064 segitiga. Pose pintu diuji di 59 frame dan bukaan lolos 45 sinar. Demo menampilkan kedua robot keluar berdampingan. Langkah berikut setelah penilaian: mesh game per bagian. Data game belum disunting.

### 2026-11-26, Codex — persiapan batch aset Fraksi 2
- User menyetujui bangkai HQ dan meminta pengumpulan aset sebelum ekspor bersama. Scout Tank, Medium Tank, dan HQ dikumpulkan ke `.cache/kandidat/fraksi-2/batch-recoil/`.
- Audit menghitung ulang segitiga GLB kedua tank dan mencocokkan SHA-256 86 file. HQ memuat model hidup 4.716 segitiga dan bangkai 1.152 segitiga dalam satu sumber Blender.
- Langkah berikut saat batch dibuka untuk ekspor: konversi HQ, pakai ulang paket Scout dan Medium, lalu uji grafis di salinan Recoil. Status aset lain tercatat di [daftar batch](batch-aset-fraksi-2.md).

### 2026-11-25 (lanjutan), Claude: mode Deathmatch
- Mode titik ditutup (keputusan user). Deathmatch: `gamedata/skenario.lua` (mode=hancur -> titik kosong, `titikAsli`), `perebutan_titik.lua` (GameRulesParam `mode_hancur`, `markas_hidup_<ally>`, `markas_awal_<ally>`), `LuaUI/hud.lua` (panel DEATHMATCH, hasil), `LuaUI/main.lua` (Play Again membawa mode), menu (tab mode, pratinjau tanpa titik).
- AI: di Deathmatch semua tingkat memakai otak + `garis_depan.lua` (`sasaranBangunan`, `urusPerampok`). Bangunan bersenjata masuk peta panas. Regu dekat bangunan yang dikenal -> CMD.ATTACK; tujuan di depan bangunan; titik tunggu hanya di sel `lewat`.
- Alat baru `tools/uji_menu.py` (screenshot menu lewat gl.SaveImage; LuaMenu tidak punya SendCommands).
- Hasil Brutal vs Normal Deathmatch (bukit+sungai, dua sisi, seed 4–6): 7–3–2.
- Langkah berikut: uji Easy/Hard dan 4v4 Verdant Ridge di Deathmatch.

### 2026-11-25, Codex - skin kamuflase digital Fraksi 2

- User menyetujui warna lebih tajam dan metalik pada Scout Tank serta Medium Tank. Atlas dan GLB kandidat di .cache/kandidat/fraksi-2/ sudah diperbarui.
- Cek biner geometri, rig, dan bangkai lulus. Dua uji grafis Recoil selesai dengan tiga tim, gerak roda dan track, elevasi, serta bangkai. [Scout](scout-tank-fraksi-2.md) dan [Medium](medium-tank-fraksi-2.md).
- Integrasi roster Fraksi 2 menunggu tahap berikutnya.

### 2026-11-25, Codex — kandidat Medium Tank Fraksi 2

- Ekspor Mode B dan uji grafis salinan Recoil selesai. GLB standar hidup 5.246 segitiga dan bangkai 1.118. GLB Recoil hidup 5.614 segitiga termasuk lima fase track per sisi.
- Tiga warna tim, animasi roda dan track, soket moncong saat elevasi, serta feature bangkai terverifikasi. Paket di .cache/kandidat/fraksi-2/medium-tank/. [Laporan aset](medium-tank-fraksi-2.md).
- Menunggu penilaian kandidat. Roster aktif, statistik, dan uji tembak menjadi tahap integrasi.

### 2026-11-25, Claude: AI Brutal garis depan (gaya C.R.A.I.G)
- Riset: C.R.A.I.G (AI Lua Spring:1944, GPL v2) dibaca sebagai referensi lalu ditulis ulang di `LuaRules/ai/garis_depan.lua`: grid 256 elmo, peta panas daya tembak, wilayah/garis depan, perebut terpisah (berpasangan, maks 2 per titik), regu menuju titik (komitmen +0,6), MOVE saat < 450 elmo dari titik, barisan ±60 di titik. Takut di titik mati (profil `takutTitik` untuk menghidupkan).
- Perbaikan semua tingkat: unit yang tertahan dekat pabrik dulu tidak pernah dilepas (sampai 29/48); sekarang dianggap keluar 20 detik setelah selesai (`lahir`).
- Hasil Verdant Ridge 4v4 Brutal vs Normal (gaya ekonomi, seed 1–3, dua sisi): 4 menang, 2 terpotong batas 30 menit dengan Brutal unggul/menguasai 4 titik. Sebelumnya 0/6.
- `tools/uji_ronde.py --batas-nyata` (4v4 dengan Brutal butuh 10–16 menit nyata per ronde).
- Log debug per regu di `AI KEADAAN`: `regu=<sel>x<n>(in,near,idle,@pusat)` dan `semua/lepas/dalam`.
- Langkah berikut: uji ulang peta kecil 24 ronde dan Brutal vs Hard, ukur fps 4v4, latih gaya (`tools/latih_ai.py`), lalu mode Saling Menghancurkan.

### 2026-11-25, Codex - kandidat Scout Tank Fraksi 2

- Bangkai disetujui user. Ekspor Mode B selesai di .cache/kandidat/fraksi-2/scout-tank/. Model hidup 3.686 segitiga, bangkai 774. Varian Recoil hidup menyimpan 5.094 segitiga dengan lima fase track per sisi.
- Cek GLB dan uji grafis terisolasi Recoil lulus. Tiga warna tim, gerak roda dan fase track, soket mengikuti elevasi, serta feature bangkai diperiksa. [Laporan aset](scout-tank-fraksi-2.md).
- Menunggu penilaian paket. Integrasi roster Fraksi 2 dan statistik masih menunggu keputusan user.

### 2026-11-24 (lanjutan 3), Claude: material markas + AI Brutal (setengah jalan, belum di-commit)
- Selesai: markas 70% (`tools/impor_markas.py` SKALA, footprint 9×9), pelapukan tex1 bangunan (`tools/poles_material.py lapuk()`, asli di `.cache/tex1-asli/`), clamp fase track di `scripts/unit_fraksi1.lua` dan `scripts/medium_tank.lua` (error `sp_SetPieceVisibility` nil).
- ✅ User: mode rebut titik tetap jadi mode utama (mode "saling serang" ditunda). User minta AI "brutal, hasrat ingin menang bukan cuma puas point, mampu berfikir balas dendam" dan "bisa belajar".
- Hard (profil `hatiHati` + 2 pabrik, 8 ekstraktor) vs Normal: 6/12 (awal 3/12). Ditahan di situ.
- Setengah jalan: otak Brutal `LuaRules/ai/otak_brutal.lua` (ingatan LOS, dendam, mode dari skor, sasaran titik/ekonomi/markas/pasukan, kumpul lalu serbu, deteksi macet, mundur + insinyur perawat, belajar efektivitas unit, gaya main per peta). Disambung di `lawan_skenario.lua` (cabang `if otak then` di urusPasukan). Profil `brutal` di `profil_ai.lua`, baris ke-4 di menu (`menu/RTSPCMenu.sdd/LuaMenu/main.lua`). Statistik antarronde `gamedata/belajar_ai.lua`, dilatih `tools/latih_ai.py` (belum pernah dijalankan).
- Log otak: `AI GAYA tim= gaya=` dan tiap menit `AI KEADAAN tim= t= mode= sasaran= fase= kita= musuh= pusat= tuju= n= tunggu= jaga= mundur=`.
- Uji Brutal vs Normal: versi awal 5/12. Bug yang sudah dibetulkan: pasukan macet di depan sungai, unit "mundur" tidak pernah lepas (18 unit), memilih titik kandang musuh daripada titik dekat rumah, memburu kelompok musuh tak terjangkau. Sesudahnya: Central Hill 3/3, River Valley 1/3 (sisi Brutal tim 0 saja).
- Kendali pasukan penuh oleh otak (`pasukanOtak`) tetap kalah (1/6–4/6), jadi dimatikan. Brutal sekarang = logika titik Hard (`hatiHati`, ambang dari `otak.Ambang()` per mode) + `otak.Rawat` (mundur/perawat) + `kilat` (4 pengintai di 3 menit pertama) + `bersihkan` (Hard juga: insinyur reclaim bangkai di ladang sendiri) + belajar produksi + gaya.
- Analisis 127 ronde (skrip di scratchpad, ulangi dengan regex atas `RONDE, SKOR/TIM`): titik dipegang di menit 4 menebak pemenang 79%, pemasukan besi menit 8 80%, jumlah pasukan 52%. Gaya `serbu` 0/4.
- Hasil terakhir Brutal vs Normal (gaya ekonomi dipaksa, seed 4–9, 24 ronde): **9/24**. River Valley sisi tim 0: 0/6. Pemasukan rata-rata sama (13,7 vs 13,9). Brutal lebih lemah dari Hard (6/12).
- Langkah berikut: ablation 24 ronde per fitur (tanpa `kilat`, tanpa `mundur`, insinyur 2) untuk menemukan fitur yang merugikan; baru setelah itu langkah ekonomi (rebut/jaga ladang, serbu ekstraktor musuh dengan kelompok kecil). User menolak bonus sumber daya ("tanpa bonus"). Target: Brutal ≥10/12 vs Normal, ≥8/12 vs Hard.
### 2026-11-24, Codex ? Verdant Ridge masuk Skirmish
- Permintaan user mengaktifkan peta kandidat. Peluncur repo, peluncur langsung dan staging Windows memuat peta, pratinjau, skenario serta pinus dari game utama. Skor mengikuti tahap 1. Rumput dan cahaya mengikuti tahap 5.
- Build Windows lokal dari working tree `7f256062c80b`. Uji dropdown ? Start Match dari paket memeriksa 8 HQ, 4 titik, 40 ladang dan 4.100 pinus. Uji navigasi 64/64 lulus. [Laporan dan dua screenshot integrasi](peta-punggung-hijau.md).
- Pekerjaan integrasi selesai. Balance ronde penuh Verdant Ridge belum diukur. Perubahan siap ditinjau bersama pekerjaan Claude sebelum commit.

### 2026-11-24 (lanjutan 2), Claude
- Selesai (belum di-commit): tahap 5 albedo + rumput, 6 sebagian (pantulan), 7 tracer, 8 health bar + ikon, 9 Settings, 10 diukur. Rincian di `docs/tahapan.md`.
- Selesai juga: bayangan LOD (`DrawShadowUnitsLua`) + LOD 560 elmo. Menunggu: model game ringan dari GPT, normal map/skala markas, notifikasi.
- Alat baru: `tools/grading_medan.py`, `tools/poles_material.py`, `tools/buat_ikon.py`, `tools/uji_visual.py --cfg/--tanpa` (A/B), hook `pengaturan.lua`, `ikon.lua`, `ui.lua`, `performa.lua.tpl`.
- Regresi: uji_kontrol 7/7, uji_balance seed 1 7/7.
### 2026-11-24 (lanjutan), Claude
- Selesai: tahap 1–4 (tempo, AI, ekonomi diukur, `tools/uji_ronde.py`), tahap 5 sebagian (cahaya/kabut via `tools/poles_peta.py`). Rincian dan angka di `docs/tahapan.md`.
- Berikutnya: tahap 5 albedo, lalu 6 (material model), 7 (efek), 8 (UI), 9 (pengaturan), 10 (performa).
- Belum di-commit. Peta GPT `punggung-hijau-4v4` sedang dikerjakan (ada `maps/mapinfo-punggung-hijau-4v4.lua`); jangan disentuh.
### 2026-11-24, Claude
- Mengambil alih v3 penuh (user: "gua mau lu ambil alih penuh v3 ini"). Rencana 0–10 di `docs/tahapan.md`, disetujui user ("kerjakan 1 sampai 10").
- Perubahan yang belum di-commit sebelum sesi ini (22 file + Pine Crossing 4v4, dari user/GPT) dipakai sebagai titik awal, belum di-commit.
- Dibuat: `CLAUDE.md`, `AGENTS.md`, dokumen ini, `docs/tahapan.md`, `tools/uji_visual.py` + `tools/uji_visual/*.lua`, `graphify-out/`.
- GPT diberi tugas mode B: peta 4v4 baru "Verdant Ridge 4v4" (stem `punggung-hijau-4v4`, skenario `hijau`). Pendaftaran ke menu dikerjakan Claude setelah GPT selesai.
