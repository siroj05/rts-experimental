# Tahapan RTS PC v3

✅ (2026-11-24) User memindah proyek ke Recoil: "gua putuskan pakai recoil karna biar gaperlu bangun dari 0 semuanya jadi kita tinggal tune up aja".
✅ (2026-11-24) User menyerahkan v3 ke Claude: "gua mau lu ambil alih penuh v3 ini, soalnya gak optimal banget dari gameplay visual, efek dan lainnya", lalu menyetujui rencana: "kerjakan 1 sampai 10".

## Temuan awal (2026-11-24)
Diambil dari uji visual (Pine Crossing 4v4 10 menit sebagai penonton, Central Hill 1v1, bentrokan pasukan campuran) dan pembacaan kode.
- **Tempo:** target skor 100.000 poin. 4v4: setelah 10 menit skor 70.000 vs 70.020, titik tidak pernah berpindah. 1v1 (5 poin/detik per titik, memegang 2 titik) butuh sekitar 2,8 jam.
- **AI:** hampir tidak membangun pasukan. 4v4: 38 entity (termasuk bangunan) untuk 8 tim setelah 10 menit dan tidak ada bentrokan. Batas pasukan AI 6/9/12; pemasukan markas 1 besi/detik, gudang 2.000 cepat penuh.
- **Peta:** Pine Crossing 512 × 384 m untuk 8 pemain, markas berjarak sekitar 85 m. Markas sekitar 4× panjang tank.
- **Visual:** medan hijau terlalu jenuh dan blur dari dekat, cahaya datar. Model terlihat plastik (atlas tanpa normal map), markas abu-abu polos. Tracer meriam berupa balok putih kaku. Api ledakan, asap bangkai, kilatan moncong, dan bayangan unit sudah cukup baik.
- **UI:** belum ada health bar di atas unit, ikon zoom jauh, indikator tim; belum ada menu pengaturan.
- **Performa:** pertempuran kecil 120–600 fps; skala besar belum diuji.

## Rencana (🟡 urutan dan target usulan Claude, disetujui user sebagai daftar)
| # | Pekerjaan | Target | Status |
|---|---|---|---|
| 0 | Fondasi: CLAUDE.md, AGENTS.md, serah terima, uji visual otomatis, graph kode | Tiap perubahan bisa diverifikasi dengan screenshot dan angka | ✅ 2026-11-24 |
| 1 | Tempo pertandingan: target skor dan poin per detik | Satu pertandingan ±20 menit 🟡 | ✅ 2026-11-24 |
| 2 | Ekonomi: pemasukan, harga, kapasitas gudang | Pasukan pertama menit 1–2, gelombang serangan ±2 menit sekali | ✅ diukur, angka tetap |
| 3 | AI: batas pasukan, serangan bergelombang, perebutan titik aktif, counter | Pertempuran nyata di semua peta | ✅ 2026-11-24 |
| 4 | Uji balance otomatis 1v1 dan 4v4 headless, banyak seed | Angka win-rate, lama pertandingan, jumlah unit | ✅ 2026-11-24 |
| 5 | Visual medan: warna natural, detail tanah, cahaya, kabut, grading | Natural dan dramatis | ✅ 2026-11-24 |
| 6 | Material model: normal map, roughness, kotoran; skala markas | Unit tidak terlihat plastik | 🔄 pantulan dinaikkan; normal map/kotoran/skala markas belum |
| 7 | Efek: tracer bercahaya, benturan, ledakan, bekas hangus | Pertempuran dramatis | ✅ tracer; sisanya sudah ada dari sebelumnya |
| 8 | UI: health bar, ikon zoom jauh, indikator seleksi/tim, panel, notifikasi | Terbaca jelas saat tempur | ✅ health bar + ikon; notifikasi belum |
| 9 | Menu pengaturan (volume, grafis, kamera) | Poin 4 README lama | ✅ 2026-11-24 |
| 10 | Uji performa 50/100/200+ unit, zoom dekat dan jauh | Angka fps tercatat | ✅ diukur; perbaikan menunggu keputusan user |

? 2026-11-24, Verdant Ridge 4v4 terintegrasi di dropdown Skirmish, peluncur langsung, dan paket Windows. User meminta ?integrasiin map ke game, sesuai aturan yang udah dibuat claude?. Target skor 2.400. Uji paket grafis dan 64 rute lulus. [Bukti dan ukuran peta](peta-punggung-hijau.md)

## Hasil tahap 1–4 (2026-11-24)
**Tempo (1).** Skor diseragamkan di semua peta: 1 poin/detik per titik, target 2.400 (2 titik 20 menit, 3 titik ±13 menit, 4 titik 10 menit). Sebelumnya 100.000 poin (1v1 ±2,8 jam). Bila kedua tim mencapai target dengan skor sama, pertandingan berlanjut sampai ada yang unggul. Bar skor HUD dibatasi 100%.

**AI (3)** `LuaRules/Gadgets/lawan_skenario.lua`, angka di `gamedata/profil_ai.lua` 🟡:
- tapak skenario tulisan tangan dicoba dulu; kalau terhalang, tapak dicari otomatis (cincin 48 elmo di depan markas, wilayah sendiri, menjauhi ladang, **tanpa pohon**); ekstraktor ke ladang kosong terdekat di separuh peta sendiri yang tidak dijaga musuh;
- rencana bawaan berlanjut sesudah rencana skenario (ekstraktor sampai 4/6/8, pompa sampai 4, pabrik kendaraan kedua di Hard); pompa didahulukan saat energi menipis;
- insinyur 1/2/3 (Easy/Normal/Hard) membagi tugas, membantu bangunan yang belum jadi, dan dihentikan kalau macet (reclaim pohon >20 dtk, perintah sama >75 dtk);
- produksi berbobot dengan counter (unit musuh berat yang terlihat menaikkan Tank Destroyer dan Rocket Robot; ringan menaikkan Light Tank dan Infantry Robot), robot maksimal 45% kuota;
- batas pasukan 20/36/50; menit pembuka unit dilepas berpasangan, sesudahnya bergelombang 4/6/8; titik sendiri yang diserang langsung dibantu; bangunan yang diserang dibela unit terdekat;
- serbuan terpusat: satu titik musuh terbaik menampung semua unit yang tidak menjaga titik sendiri;
- semua tim yang dikendalikan AI mendapat pengendali, termasuk tim 0 (untuk uji AI vs AI).

**Penyebab AI lama hampir tidak membangun:** koordinat tapak tetap terhalang pohon/lereng sehingga pabrik dan pompa dilewati selamanya; insinyur yang mendapat tapak berpohon macet reclaim pohon.

**Ekonomi (2).** Tidak diubah: setelah AI membangun dengan benar, unit tempur pertama keluar ±60–90 dtk, kontak pertama ±90–120 dtk, dan pasukan 10–15 unit di menit ke-4. Energi adalah pembatas yang disengaja (Medium Tank 1.050 energi), AI menanganinya dengan pompa.

**Uji (4)** `tools/uji_ronde.py` (headless, AI vs AI, `--semua-ai`), Normal:
| Peta | Seed | Pemenang | Lama | Catatan |
|---|---|---|---|---|
| Central Hill 1v1 | 1/2/3 | Barat/Timur/Barat | 21:53 / 21:49 / 18:50 | titik berpindah tangan |
| River Valley 1v1 | 1/2/3 | Timur/Timur/Barat | 21:23 / 19:32 / 19:36 | sebelumnya Timur 3/3 (energi Barat habis) |
| Pine Crossing 4v4 | 1/2 | Barat/Timur | 21:18 / 21:27 | 8 tim 8–17 unit di menit 4; macet 2-2 (peta sempit, diganti peta GPT) |
Sebelum perubahan (Pine Crossing): 1 unit tempur per tim, tidak ada pertempuran, 83.760/100.000 poin di menit 12.
Regresi: `uji_kontrol.py` 7/7 lulus, `uji_balance.py --seed 1` 7/7 lulus.

## Tahap 5 sejauh ini (2026-11-24)
`tools/poles_peta.py` menulis ulang `lighting` dan `atmosphere` di `maps/mapinfo-*.lua` dan mengemas ulang `mapinfo.lua` di `.sdz` (Central Hill, River Valley, Pine Crossing; peta GPT tidak disentuh). Cadangan peta lama di `.cache/cadangan-peta/`.
- 🟡 matahari ±35° (arah sama untuk ketiga peta), ambient medan 0,36–0,42 kebiruan (sebelumnya 0,57–0,60, penyebab cahaya datar), cahaya matahari hangat, shadow density 0,86, specular halus, kabut mulai 30% (sebelumnya 55–63%).
- Hasil (screenshot `.cache/uji-visual/cahaya-*`): dari jauh hijau lebih kalem, bukit bervolume, ada kedalaman udara; dari dekat bayangan unit panjang dan searah.
- Albedo: `tools/grading_medan.py` (hijau jenuh -35% saturasi, geser ke zaitun, -12% terang, kontras tengah +10%) dipasang di ketiga generator; Central Hill, River Valley, Pine Crossing dikompilasi ulang.
- Rumput 3D: mapinfo memakai kunci `grassBlade*` yang tidak dikenali Recoil, jadi warna bawaan hijau terang {0.59, 0.81, 0.57} yang tampil. Sekarang `grass = {bladeHeight, bladeWidth, bladeWaveScale, bladeColor = {0.34, 0.42, 0.25}}`.
- `buat_pine_crossing.py compile` menulis ulang `pinus.lua` dengan skor lama; konstanta generator ikut diperbarui.

## Tahap 6–10 (2026-11-24)

- ✅ **Bala bantuan regu bot (2026-12-04).** Robot Factory AI mengisi kekurangan Infantry/Rocket pada regu aktif. Bot cadangan memakai rute yang lolos pemeriksaan ancaman dan masuk regu setelah tiba. [Cara kerja dan uji](ai-bala-bot.md).

- ✅ **Produksi Riot dan Anti-Swarm oleh AI (2026-12-04).** Kedua fraksi merespons nilai besi Infantry/Rocket yang terlihat. Riot juga mendapat bobot melawan raider. Sepuluh uji keputusan lulus. Ronde Expert 4v4 selama 30 menit menghasilkan 8 Riot dan 3 Anti-Swarm. [Logika dan statistik](produksi-ai-anti-gerombolan.md).

- ✅ **Anti-Swarm Robot F1 dan F2 (2026-12-04).** Aktif di Robot Factory untuk pemain. Uji grafis memeriksa antrean HUD, keluarnya unit, animasi jalan, bidik dari pinggang, moncong saat menembak, dan bangkai. F1 140 peluru dan F2 100 peluru dalam 10 detik. Prioritas produksi robot AI tetap Infantry dan Rocket Robot. [Integrasi dan tangkapan](kalibrasi-anti-swarm.md#integrasi-recoil).

- ✅ **AI membangun Iron Converter (2026-12-01, user meminta logika ala BAR):** kedua fraksi memprioritaskan energi dan ekspansi ekstraktor. AI menambah konverter saat stok energi dan proyeksi surplus mencukupi, dengan batas dua proyek sekaligus. Konverter AI menggunakan cadangan 1.950 energi dan mendukung hasil parsial. [Angka dan uji Expert 4v4](serah-terima.md#2026-12-01-codex--ai-membangun-iron-converter).

- ✅ **Iron Converter Fraksi 1 (2026-12-01, user meminta pemasangan):** tersedia di menu Build Engineer Bot dan memakai aturan konversi F2. Uji grafis pada kedua fraksi lulus. [Integrasi dan bukti](konverter-besi-fraksi-1.md#integrasi-recoil).

- ✅ **Iron Converter Fraksi 2 (2026-11-30, user meminta integrasi):** tersedia untuk Engineer Tank, memakai 30 energi untuk 1 besi per detik dengan cadangan 200 energi. Uji Recoil mencakup konstruksi, empat fase lampu, toggle Power, dan bangkai. [Setelan awal dan uji](konverter-besi-fraksi-2.md#integrasi-recoil).

- ✅ Paket Windows workspace diperbarui (2026-11-30). ID `06b418c219d5` memuat skin terbaru, Deathmatch, efek artileri, dan kontrol QTPFS/formasi. Ekstraksi, audit isi, menu, dan 11 input kontrol lulus.

**Bake bangunan 2K (2026-11-29).** Detail panel dan aus tepi terpasang pada 17 model bangunan aktif Fraksi 1, Fraksi 2, dan model bersama. [Hasil uji visual](bake-panel-bangunan-2k.md).

**Bake panel 2K (2026-11-29).** User memilih 2K untuk seluruh unit hidup. Celah panel dan aus pelat sudah masuk 18 atlas game. [Hasil dan batas uji](bake-panel-unit-2k.md).

**Uji material Tank Ringan F2 V2 (2026-11-29).** Dalam perbandingan Recoil dengan mesh dan atlas warna 2K yang sama, normal bake saat ini memberi perubahan halus. Roughness dan pembatasan sorotan memberi perubahan paling terlihat. Setelan kandidat masih menampilkan logam pada laras dan memulihkan corak cat di tepi pelat. Uji terisolasi pada jarak 28,1–149,1 m dengan kamera 55°. [Catatan dan batas uji](serah-terima.md#2026-11-29-codex--uji-material-tank-ringan-f2-v2).
**6. Material.** Importer mengisi kanal pantulan `tex2.G` = metallic × 0,28 sehingga pantulan hampir nol. `tools/poles_material.py` menaikkannya (G × 2,2 + 0,03, rata-rata 0,04–0,16 → 0,11–0,35) untuk unit dan bangunan hidup; sumber asli di `.cache/tex2-asli/`. Belum: normal map (shader bawaan Recoil untuk model glTF di proyek ini tidak memakainya), kotoran/aus, skala markas.

✅ (2026-11-28, user memilih loreng gelap dan meminta semua unit) Sembilan unit hidup Fraksi 1 memakai loreng gelap di game aktif. Cek Recoil memunculkan kesembilan unit dan memuat LOD. [Hasil uji dan cadangan](kamuflase-loreng-fraksi-1.md#pemasangan-ke-game-aktif).

**7. Tracer.** Model tracer 3D (balok kaku) untuk meriam, senjata kecil, dan artileri diganti garis cahaya aditif menghadap kamera di `efek_tempur_v2.lua` (wajik runcing, inti terang, ekor memudar; panjang meriam 3,6 m, kecil 2 m, artileri 1,6 m, tumbuh dari moncong). Roket tetap model. Ledakan, asap, kilatan, benturan sudah ada sebelumnya.

- ✅ Benturan tanah artileri 2× dari demo Blender sudah masuk Recoil. Kilat 0,125 detik, atlas debu, 1.860 pasir dan 320 gumpalan. Uji visual Fraksi 1, Fraksi 2, dan meriam kontrol di Central Hill selesai. [Catatan dan hasil uji](demo-hit-tanah.md#pemasangan-ke-recoil).

**8. UI.**
- ✅ **Jarak konvoi Medium Tank (2026-12-03).** Kedua fraksi memakai jarak pemisah Recoil yang dikalibrasi dari badan tank. Seluruh 12 uji pasangan mencatat nol irisan kotak badan. Sebanyak 50/50 dan 200/200 unit melewati celah 8 m dengan waktu antre lebih panjang. [Uji dan tangkapan](serah-terima.md#2026-12-03-codex--jarak-antar-medium-tank-saat-konvoi).
- ✅ Klik kanan biasa membagi tujuan grup ke dalam barisan atas permintaan user (2026-11-30). Ctrl menjaga susunan dan batas kecepatan, Alt membentuk formasi bawaan di tujuan, dan drag menggambar garis atau kurva dengan penanda slot. [Uji slot dan kontrol](serah-terima.md#2026-11-30-codex--formasi-otomatis-pada-klik-kanan).
- ✅ QTPFS aktif atas permintaan user (2026-11-30). Uji A/B Central Hill dengan satu Move per grup meloloskan 50/50 dan 200/200 unit melewati bukit pada kedua mesin. Untuk grup 200, 90% unit menyeberang pada 39,1 detik simulasi dengan QTPFS dan 44,0 detik dengan HAPFS. [Metode, kepadatan di tujuan, dan bukti](serah-terima.md#2026-11-30-codex--qtpfs-untuk-gerak-rombongan).
- ✅ Setelan benturan BAR aktif atas permintaan user (2026-11-30). Uji satu celah 8 m meloloskan 50/50 dan 200/200 unit. Pada 200 unit, setelan BAR membutuhkan 44,1 detik untuk melewatkan 90% rombongan, dibanding 35,8 detik dengan benturan bawaan. Uji rally lulus. [Hasil uji koridor](serah-terima.md#2026-11-30-codex--benturan-antarunit-ala-bar).
- Health bar di atas unit (`LuaUI/batang_hp.lua`): tampil untuk unit rusak, terpilih, atau sedang dibangun (bar biru = progres); hijau/kuning/merah; disembunyikan saat unit menjadi ikon.
- Ikon strategis (`tools/buat_ikon.py` → `gamedata/icontypes.lua`, `icons/*.png`, `gamedata/ikon_unit.lua`): 12 bentuk orisinal (tank, tank ringan, destroyer, pengintai, artileri, robot, roket, insinyur, markas, pabrik, menara, bangunan), diwarnai warna tim. `UnitIconDist = 120` (Very Far, ✅ user 2026-11-26; sebelumnya 50) di `config/windows-defaults.cfg` (bawaan Recoil 200 tidak pernah menampilkan ikon di peta kecil; jarak dikali radius unit).
- Belum: notifikasi (diserang, unit selesai), penanda tim selain warna.

**9. Pengaturan.** Menu jeda (Esc) punya **Settings**: Master Volume, Battle Volume, Unit Icons (Near/Normal/Far/Very Far/Off), Shadows, Zoom Speed (tanda `ScrollWheelSpeed` dipertahankan supaya arah zoom tidak terbalik), Health Bars. Disimpan ke `springsettings.cfg`. Diuji lewat `tools/uji_visual/pengaturan.lua` (nilai berubah dan tersimpan).

**10. Performa** (`tools/uji_visual/performa.lua.tpl`, Central Hill, campuran 7 jenis per tim bertempur, 1600 × 900, VSync mati, RTX 4060; fps sesaat dari 4 sampel):
| Unit per tim | Total | Zoom dekat (400) | Zoom jauh (1800) |
|---|---|---|---|
| 50 | ±100 | 64–71 | 81–114 |
| 100 | ±200 | 33–39 | 57–67 |
| 200 | ±400 | 13–21 | 25–28 |
| 400 | ±800 | 8–13 | 8–14 |

A/B pada 200 per tim: tanpa gadget efek, LOD, suara mesin, benturan, lintasan: tidak berubah berarti. Kamera ke area kosong saat pertempuran yang sama: 280–400 fps (simulasi dan Lua ringan). Bayangan mati: jauh 25 → 60, dekat 15 → 27. Penyebab utama: **model penuh berat (Medium Tank ±76.000 segitiga) digambar di pass utama dan pass bayangan**; gadget LOD hanya mengganti pass utama, bayangan tetap model penuh.
✅ (2026-11-24, user: "langsung aja kerjain") Perbaikan dipasang di `lod_unit.lua`: model LOD juga dicetak ke shadow map lewat callin `DrawShadowUnitsLua` (`shaders/lod_unit_bayangan.*.glsl`), bit bayangan engine (16) dimatikan untuk unit LOD, dan LOD masuk di 560 elmo (70 m, sebelumnya 150 m). Unit jauh tetap berbayangan (diperiksa di capture 750 elmo).
| Unit per tim | Dekat sebelum → sesudah | Jauh sebelum → sesudah |
|---|---|---|
| 50 | 64–71 → 67–85 | 81–114 → 78–108 |
| 100 | 33–39 → 35–50 | 57–67 → 68–115 |
| 200 | 13–21 → 16–28 | 25–28 → 60–64 |
| 400 | 8–13 → 8–18 | 8–14 → 19–45 |
Sisa: zoom dekat dengan ratusan unit tetap berat karena model penuh (±76.000 segitiga Medium Tank). Model game lebih ringan diberikan ke GPT (mode B, `docs/model-ringan.md`); Claude memasukkannya dan mengukur ulang.

## Verdant Ridge 4v4 masuk game (2026-11-24)
Dibuat GPT (mode B, `docs/peta-punggung-hijau.md`); pendaftaran menu, skrip uji, dan daftar paket juga sudah disiapkan GPT. Claude memverifikasi:
- AI vs AI headless (`uji_ronde.py`, 8 tim Normal): kontak pertama 2:09–2:11; di menit 8 tiap tim punya 22–30 unit tempur; titik berpindah tangan. Seed 2 Barat menang 21:40; seed 1 belum selesai di menit 25 (1.708 vs 1.435).
- Visual: tampilan seluruh peta (ikon markas/unit di zoom jauh) dan pertempuran menit 8 di titik C, 161 fps dengan 297 unit (960 × 540).
- Catatan: pohon tidak tampil di zoom paling jauh (jarak gambar fitur bawaan engine).

## Material markas dan tingkat AI (2026-11-24/25)
✅ (user: "kerjain yang nomor 3 dan no 4 dulu")
- **Markas 70%:** `tools/impor_markas.py` (`SKALA`), footprint 12 → 9. Model 12.871 segitiga, bangkai 2.968.
- **Pelapukan bangunan:** `tools/poles_material.py` `lapuk()` pada tex1 10 bangunan (noda, bintik, debu, desaturasi 10%); asli di `.cache/tex1-asli/`.
- **Perbaikan skrip track:** fase track di-clamp (error `sp_SetPieceVisibility` nil di River Valley).
- **Hard vs Normal** (12 ronde, Central Hill + River Valley, dua sisi): awal 3/12 → serbu hanya bila unggul ×1,3 (`hatiHati`) 5/12 → + 2 pabrik, 8 ekstraktor 6/12.
- ✅ (user) Mode rebut titik tetap mode utama; mode "saling serang" ditunda. Tanpa bonus sumber daya.
- 🟡 **Brutal (belum selesai):** `LuaRules/ai/otak_brutal.lua` + profil `brutal` + baris menu. Hasil terakhir vs Normal 9/24, lebih lemah dari Hard. Analisis 127 ronde: titik menit 4 (79%) dan pemasukan menit 8 (80%) menentukan pemenang, jumlah pasukan tidak (52%). Rincian dan langkah berikut di `docs/serah-terima.md` bagian 7.
- 🟡 **Brutal garis depan (2026-11-25):** `LuaRules/ai/garis_depan.lua` (konsep C.R.A.I.G Spring:1944). Verdant Ridge 4v4 vs Normal: 4 menang + 2 terpotong waktu dengan Brutal unggul (sebelumnya 0/6). Perbaikan semua tingkat: unit tertahan dekat pabrik.
- ✅ (2026-11-25, user: "gua pengen ada dua mode nanti, rebut point sama saling menghancurkan") Dua mode: **Rebut Titik** (sekarang) dan **Saling Menghancurkan** (menyusul setelah AI Brutal mode titik selesai: gadget menang/kalah, pilihan mode di menu, AI sasaran markas/bangunan dari `otak_brutal.lua`).
- ✅ (2026-11-25, user: "close case buat mode rebut poin ... pindah ke mode deathmatch") Mode titik ditutup apa adanya: Brutal vs Hard 19/24, vs Normal 13/24 (River Valley sisi barat 1/6 belum terpecahkan), 4v4 vs Normal 4 menang + 2 unggul.
- 🟡 **Deathmatch (2026-11-25):** `mode=hancur` (`gamedata/skenario.lua` mengosongkan titik), HUD jumlah Command Core, tab mode di menu, AI semua tingkat lewat `garis_depan.lua` (sasaran bangunan/markas, ATTACK langsung, perampok ekstraktor, menara masuk peta panas, titik tunggu hanya di sel yang bisa dilalui). Brutal vs Normal 7 menang, 3 kalah, 2 seri (12 ronde).
- 🟡 **Ambient occlusion + bloom (dicatat 2026-11-29, user: "ambient occlusion dan bloom catat di v3 dan juga next-gen v4"):** belum dikerjakan. v3 belum punya keduanya (dicek di LuaUI dan LuaRules). AO layar (SSAO) supaya unit dan bangunan menapak di tanah; bloom untuk api, ledakan, tracer, dan lampu emissive. Ukur fps pertempuran 4v4 ramai sebelum/sesudah, bandingkan screenshot dari kamera RTS yang sama, dan sediakan saklar di menu grafis. Visi lengkap di `../rts-pc-v4/docs/next-gen-aset.md` bagian 5.
- ✅ **Arah proyek (2026-11-29, user: "yaudah sekarang gua mau maksimalin di v3, begitu udah dari gua udah ngomong oke di v3, migrasi ke v4 dengan struktur yang lebih rapih, catat dulu aja"):** v3 dimaksimalkan dulu (termasuk AO, bloom, cahaya ledakan yang menerangi unit). Migrasi ke `../rts-pc-v4` (tetap Recoil) **hanya setelah user bilang oke untuk v3**. Jangan memulai migrasi sendiri. Catatan next-gen di `../rts-pc-v4/docs/`.
- ✅ **Tank Ringan V2 Fraksi 2 (2026-11-29, user: "gantikan tank ringan fraksi 2 yang ada saat ini"):** model V2, bangkai, tekstur, potret, rig, dan volume tabrakan sudah terpasang pada slot lama. Uji salinan game lulus untuk gerak, daftar produksi, tiga warna, bangkai, dan tembakan dari moncong. [Catatan pemasangan](tank-ringan-fraksi-2.md#pemasangan-ke-game-aktif).
- ✅ **Deathmatch saja (2026-11-29, user: "hapus mode rebut point, kita cuma ada mode deathmatch"):** pilihan mode, UI titik A–D, dan aturan skor dihapus dari pertandingan. Semua skirmish menang dengan menghabiskan Command Core kubu lawan.
- ✅ **Nama tingkat AI Expert (2026-11-30, user: "ganti brutal punya kita jadi expert").** Menu dan start script baru memakai `expert`. Pilihan tersimpan dan start script lama dengan `brutal` tetap memuat profil yang sama. Perubahan ini khusus nama tingkat AI.
- ✅ **Perilaku tingkat AI (2026-11-30, user: "setel prilaku ala BAR AI nya bisa? lalu uji").** Di Deathmatch, Easy membuka raid paling cepat menit 6, Normal 2:30, Hard 1:30, dan Expert 1:00 jika cukup unit cepat. Tempo ekspansi dan bobot counter dibedakan per tingkat. Expert memprioritaskan satu pengintai di pembukaan dan tetap memperbaiki unit rusak. Angka v3 dicatat di `gamedata/profil_ai.lua`.
- ✅ **Tugas regu ala BAR (2026-11-30, user: "ikuti cara bar").** Deathmatch membagi tugas intai, raid, cadangan, dan regu serang. Cadangan menahan serangan dekat markas, berkumpul secara fisik, lalu maju saat cukup kuat. Regu yang berdekatan dapat bergabung di area aman. Rincian ada di `docs/serah-terima.md`.
- ✅ **Ekspansi mineral ala BAR (2026-11-30, user: "ikuti, lalu uji penuh sampai menit 25 dengan mode dipercepat bisa?").** AI memilih spot dari posisi insinyur, memeriksa jalur QTPFS dan ancaman, serta memesan spot untuk sekutu. Easy memakai pagu 30% dan Normal 80% per kubu. Hard dan Expert dapat terus membuka ladang yang aman.
- ✅ **Hapus jaringan daya (2026-11-30, user: "hapus sistem tersebut").** Gardu dan Relay keluar dari roster kedua fraksi. Radar dan menara selesai bangun langsung berfungsi di tapak yang sah. Zona HQ dipakai untuk perawatan.
- ✅ **Depot dan layout konstruksi AI (2026-11-30, user: "tidak perlu ada pembatasan energy dan metal" dan "mau bangun apa dan mau ditaruh di mana punya aturan masing-masing").** Kedua fraksi menyimpan besi dan energi tanpa Depot. AI memilih tugas dari kebutuhan ekonomi dan pertahanan. Pemilih tapak memakai petak pompa di sisi HQ, pesanan sekutu, akses insinyur, dan ruang keluar pabrik.
- ✅ **Perawatan HQ (2026-11-30, user: "hq cuma meregenerasi hp unit, bukan bangunan").** Lingkaran Command Core memulihkan HP unit bergerak sekutu. Perbaikan bangunan, termasuk Command Core, dilakukan dengan perintah Repair insinyur.
- ✅ **Gerak regu ala BARbarian (2026-11-30, user: "yang masih beda bisa di samakan ga?").** Regu serang menilai ancaman sepanjang rute QTPFS, bisa mengambil jalur memutar dan kumpul ulang, serta memakai batas laju anggota terlambat. Rincian parameter dan uji 30 menit Limestone Valley 4v4 ada di bagian 7 catatan serah terima.
- ✅ **Formasi tembak dan kesiapan serbu per AI (2026-11-30, user: "samakan 3 aspek itu dengan BAR").** Regu menempatkan unit pada busur sesuai jangkauan senjata. Tiap AI berangkat saat regunya siap dan memakai kontak bersama sekutu. Uji Limestone Valley 4v4 dicatat di serah terima.
- ✅ **Pengepungan dan sasaran dinamis (2026-11-30, user: "1 sampai 4 gua setuju").** Artileri menghancurkan pertahanan dari luar jangkauan balasan, regu menilai ulang jalur dan sasaran sesuai ancaman, dan unit cepat melakukan raid dalam regu kecil. [Rincian dan uji Expert 4v4](serah-terima.md#2026-11-30-codex--artileri-pengepungan-jalur-serbu-dan-regu-raid).
- ✅ **Penguatan regu (2026-12-01, user meminta logika BARbarian dan uji Expert 30 menit).** AI mengisi atau menggabungkan regu yang melemah lewat jalur aman, membentuk regu berdasarkan ancaman sektor, dan mengerahkan satu regu utuh untuk serbuan HQ. Jangkauan menara kedua fraksi 50 m. [Rincian dan uji pembanding](serah-terima.md#2026-12-01-codex--penguatan-regu-serang-dan-menara-50-m).
- 🟡 **Meta unit vs BAR (dicatat 2026-12-01, user: "jadiin list kerjaan kekurangan itu apa aja meta unit yang kurang dari kita kalau di compare sama game bar"):** belum dikerjakan. Daftar kerja berprioritas (artileri berat, T2, raider, riot, skirmisher, variasi menara, identitas faksi) ada di [meta-unit.md](meta-unit.md). Statistik tiap unit baru perlu disetujui user dulu.
- ✅ **Kelas Light dan Medium Tank (2026-12-03).** Light Tank kedua fraksi berarmor ringan dengan peran pengapit cepat. Medium Tank berarmor berat dengan peran garis depan. Kartu pabrik dan pembobotan produksi AI memakai kelas armor dari UnitDef. [Hasil uji](serah-terima.md#2026-12-03-codex--kelas-light-dan-medium-tank).
- ✅ **Light Tank sebagai raider (2026-12-03).** Mobilitas, biaya, senjata, dan HP dikalibrasi untuk mengganggu ekonomi. AI memprioritaskan spesialis untuk regu raid. [Hasil uji Expert 4v4](serah-terima.md#2026-12-03-codex--kalibrasi-light-tank-sebagai-raider).
- ✅ **Sensus AI Expert 4v4 (2026-12-03).** F1 melawan F2 di Limestone Valley sampai menit 30 di jendela Recoil. AI menyelesaikan 267 dan 306 unit tempur. Keempat HQ masing-masing fraksi masih berdiri. [Metode dan rekap produksi](serah-terima.md#2026-12-03-codex--sensus-produksi-expert-4v4).
- ✅ **Produksi AI menurut ekonomi (2026-12-03).** Vehicle Factory memakai tiga tahap bobot menurut pemasukan besi dan energi. AI kedua fraksi bisa memproduksi Medium Artillery dan mengatur posisinya untuk pengepungan. [Aturan dan uji](serah-terima.md#2026-12-03-codex--ekonomi-produksi-dan-medium-artillery-ai).
- ✅ **Medium Artillery Fraksi 2 (2026-12-03, user: "gua setujui statistiknya, integrasikan ke game").** Tersedia di Vehicle Factory. Turret 360°, kecepatan 3,8 m/s, jangkauan 30–150 m, dan satu peluru per 3 detik dengan area damage 11 m (diameter). [Statistik dan uji](medium-artileri-fraksi-2.md#integrasi-ke-game).
- ✅ **Hentakan dan jejak artileri (2026-12-03).** Tabung Medium F2 menghentak 15 cm dengan dudukan dan soket tetap. Laju awal peluru artileri kedua fraksi naik 1,6× dengan jejak asap 0,45 detik. [Hasil uji Medium F1 dan F2](medium-artileri-fraksi-2.md#revisi-hentakan-dan-jejak-peluru).
- ✅ **Efek hancur v2 (2026-12-01, user: "integrasikan ke game tanpa menguraangi grafis ledakan, harus sama ama di blender"):** api kejut yang menutup unit/bangunan, cangkang kejut, debu krem, asap gelap, dan ribuan serpihan GPU (4.328 per unit, 9.556 per pabrik) mengikuti demo `../blender-assets/fraksi-1/efek/ledakan-hancur-v2`. Rincian di catatan serah terima 2026-12-01.
- ✅ **Efek artileri kena unit (2026-12-01, user: "buat effect peluru artileri hit ke unit, gua pengen ratusan percikan api menyala menyebar" lalu "lanjut integrasi dan uji di game"):** kilau, api kejut kecil, asap tipis, dan 935 serpihan GPU per hit (650 percikan, 180 pantulan, 45 lelehan, 60 pecahan) condong ke arah pantulan peluru, mengikuti demo `../blender-assets/fraksi-1/efek/artileri-hit-unit`. 🟡 Percikan diberi lebar minimal 1,2 piksel supaya tetap terlihat dari kamera RTS.
