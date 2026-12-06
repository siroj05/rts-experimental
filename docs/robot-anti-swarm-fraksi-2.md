# Robot Anti-Swarm Fraksi 2

**Aktif di Robot Factory.** Lihat [integrasi Recoil dan hasil pengujian](kalibrasi-anti-swarm.md#integrasi-recoil).

**2026-12-04 · Mode B · Usulan statistik diuji di salinan Recoil, menunggu penilaian.**

Model berasal dari blockout buatan user `robot-anti-swarm-f2.blend`. Di salinan kerja, bentuk kepala bundar, antena, ransel, kaki lebar, dan satu rakitan laras kanan dipertahankan. Cermin lengan dievaluasi menjadi dua mesh terpisah. Pinggul, badan, lengan, laras, paha, dan lutut dipisahkan menurut komponen sumber. Betis dan telapak masih satu mesh per sisi pada tahap ini.

## Putar badan 180°

**2026-12-04 · Revisi kandidat.** Badan atas, sensor, lengan, laras dan soket `moncong` ikut putar di poros `gerak_badan` hingga 90° ke kiri atau ke kanan. Pinggul dan kaki tetap mengikuti siklus langkah. Pivot asli berada di X = 0, Y = −0,143 m dan Z = 0,9867 m. Batas kontrol Blender memakai Z lokal. Metadata Recoil memakai sumbu Y dan batas yang sama dengan F1. Model hidup tetap 2.810 segitiga, dengan GLB dan tekstur identik berdasarkan SHA-256.

Demo jalan menampilkan kedua arah dalam 79 frame pada 24 fps. Uji 4.819 kombinasi langkah dan sudut menemukan kontak yang sudah ada di sambungan badan dan pinggul. Bahu, laras, dan kaki bebas irisan. Kedua telapak mengikuti pose jalan awal, dan soket selalu ikut putar bersama laras. Adegan demo tembak tetap tersedia di file Blender yang sama.

Uji grafis di salinan Central Hill meminta putaran ±135° dan memeriksa batas ±90°, kedua telapak, posisi soket, serta kembalinya pose netral. Uji kandidat juga memeriksa tiga warna tim, langkah, 21 kilatan dan hentakan laras kanan, serta bangkai. Pemasangan bidik ke roster aktif dan uji keseimbangan dengan poros ini masih menunggu integrasi.

- [Demo Blender](../../blender-assets/fraksi-2/robot-anti-swarm-f2-review/robot-anti-swarm-f2-putar-badan.blend), [render kiri](../../blender-assets/fraksi-2/robot-anti-swarm-f2-review/robot-anti-swarm-f2-putar-kiri.png), [render kanan](../../blender-assets/fraksi-2/robot-anti-swarm-f2-review/robot-anti-swarm-f2-putar-kanan.png), [audit pose](../../blender-assets/fraksi-2/robot-anti-swarm-f2-review/audit-putar-badan-anti-swarm-f2.json).
- [Manifest revisi](../.cache/kandidat/fraksi-2/robot-anti-swarm-putar-badan/manifest-kandidat.json), [metadata rig](../.cache/kandidat/fraksi-2/robot-anti-swarm-putar-badan/rig-kandidat.json), [log Recoil](../.cache/kandidat/fraksi-2/robot-anti-swarm-putar-badan/uji-recoil.log).

## Usulan statistik Anti-Swarm F2

Peran **dukungan jarak dekat melawan robot tempur** untuk Robot Factory F2. Rentetan dari satu laras kanan memberi tekanan terus pada formasi rapat. Riot F2 punya area per tembakan yang lebih lebar, jangkauan lebih jauh, dan lebih tahan. Angka Riot di bawah berasal dari kandidat yang telah dikalibrasi.

| Parameter | Anti-Swarm F2 usulan | Infantry F2 | Rocket F2 | Riot F2 kandidat |
| --- | ---: | ---: | ---: | ---: |
| HP | 420 | 120 | 110 | 700 |
| Besi / energi | 160 / 520 | 40 / 112 | 70 / 225 | 200 / 680 |
| Build time dasar | 14 dtk | 5 dtk | 7 dtk | 18 dtk |
| Kecepatan | 5,2 m/dtk | 4,0 m/dtk | 3,6 m/dtk | 6,2 m/dtk |
| Jangkauan | 24 m | 38 m | 38 m | 28 m |
| Diameter area | 5,2 m | 0,7 m | 1,2 m | 9 m |
| Pola tembak | 1 tiap 0,10 dtk | 4 per 2 dtk | 8 per 2,5 dtk | 1 per 2,10 dtk |

Anti-Swarm memakai armor ringan, tapak 1 × 1, penglihatan 34 m, dan putar badan 240°/dtk pada salinan uji. Satu peluru di pusat tumbukan memberi **5,6** ke Infantry/Rocket Robot, **1,65** ke kendaraan ringan, **0,85** ke armor berat, dan **0,60** ke bangunan. Damage turun ke 55% di tepi area. DPS nominal di pusat masing-masing 56 / 16,5 / 8,5 / 6. Subkelas sasaran khusus di salinan mewarisi damage lama dari senjata lain. Tembakan tanpa burst memakai 10 tembakan/dtk dalam usulan Recoil. Demo Blender berjalan 12 tembakan/dtk.

### Uji tempur, nilai besi setara

Central Hill, **24 duel**, delapan kondisi pada seed 1, 19 (sisi arena dibalik) dan 42. Kedua pihak menerima perintah menyerang sasaran terdekat. Jarak awal 18 m kecuali baris bertanda 35 m. Spasi menunjukkan jarak awal antarunit dalam baris. HP sisa adalah jumlah HP pihak pemenang.

| Lawan | Jumlah Anti-Swarm vs lawan | Biaya besi per sisi | Hasil pada ketiga uji |
| --- | ---: | ---: | --- |
| Infantry rapat, spasi 2,5 m | 1 vs 4 | 160 | Anti-Swarm menang, 26 HP |
| Infantry, spasi 3,75 m | 1 vs 4 | 160 | Infantry menang, 2 unit, 197 HP |
| Infantry menyebar, spasi 5,75 m | 1 vs 4 | 160 | Infantry menang, 2 unit, 202 HP |
| Infantry menyebar, mulai 35 m | 1 vs 4 | 160 | Infantry menang, 3 unit, 286 HP |
| Rocket rapat, spasi 2,5 m | 7 vs 16 | 1.120 | Anti-Swarm menang, 7 unit, 2.209–2.316 HP |
| Rocket menyebar, spasi 5,38 m | 7 vs 16 | 1.120 | Anti-Swarm menang, 5 unit, 1.774–1.983 HP |
| Light Tank | 3 vs 4 | 480 | Light Tank menang, 4 unit, 1.018–1.025 HP |
| Medium Tank | 15 vs 8 | 2.400 | Medium Tank menang, 8 unit, 8.851–8.920 HP |

7.619 dari 7.841 selang peluru tercatat tepat tiga tick; hitungan mencakup pergantian sasaran dan perubahan kondisi bidik. Hasil Infantry rapat menang tipis, sedangkan melawan Rocket unggul kuat pada rasio dan jarak uji ini. Duel belum mencakup 4v4, produksi, kiting aktif, atau keputusan AI. F1 masih ditahan sesuai arahan user.

- [Angka untuk salinan uji](../.cache/kalibrasi-anti-swarm-f2/data-anti-swarm.lua), [skenario](../.cache/kalibrasi-anti-swarm-f2/arena-anti-swarm.lua), dan [launcher](../.cache/kalibrasi-anti-swarm-f2/uji_anti_swarm_f2.py)
- [Seed 1](../.cache/kalibrasi-anti-swarm-f2/hasil-1-1.json), [seed 19](../.cache/kalibrasi-anti-swarm-f2/hasil-19--1.json), dan [seed 42](../.cache/kalibrasi-anti-swarm-f2/hasil-42-1.json)

## Serah terima

Paket sudah diperiksa ulang terhadap sumber Blender. Audit mencatat SHA-256 untuk **28 file**, mencocokkan sembilan peta tekstur dengan hasil bake, dan memeriksa pasangan GLB, sidecar, rig, serta empat tangkapan Recoil. Demo Blender dibuka ulang dan 36 tembakan dicek. Manifest menunjuk file demo dan mencatat tempo 12 tembakan/dtk sebagai setelan pratinjau.

File yang dipakai saat integrasi adalah GLB hidup dan bangkai di `recoil/objects3d/`, sidecar pasangannya, tekstur di `recoil/unittextures/`, dan data langkah dalam `rig-kandidat.json`. Kontrak visual memakai satu soket `moncong`; hentakan menggerakkan `hentak_laras_kanan`. Usulan statistik diuji di salinan terisolasi. Pemasangan ke roster menunggu keputusan.

- [Audit serah terima](../.cache/kandidat/fraksi-2/robot-anti-swarm/audit-serah-terima.json) dan [manifest kandidat](../.cache/kandidat/fraksi-2/robot-anti-swarm/manifest-kandidat.json)

## Demo tembak laras kanan

Scene **07 | Demo tembak Anti-Swarm F2** menampilkan rentetan dari satu laras kanan pada pelat baja. Siklus berjalan **72 frame pada 24 fps**, dengan satu tembakan tiap dua frame (**12 tembakan/dtk**). Ada 36 tembakan per putaran dan intervalnya tetap saat timeline kembali ke awal. Kilatan dan tracer bermula di soket `moncong`, lalu tumbukan menghasilkan percikan. Hentakan 2,8 cm mengikuti kontrol laras sementara lengan dan badan diam. Ini setelan demo Blender, terpisah dari statistik tempur.

Audit memeriksa semua 36 tembakan, jarak hentakan dan kecocokan transform efek di batas loop. File dibuka pada frame 9 untuk memperlihatkan kilatan, peluru di udara, dan percikan tumbukan dalam satu gambar.

- [Blender demo](../../blender-assets/fraksi-2/robot-anti-swarm-f2-review/robot-anti-swarm-f2-demo-tembak.blend), [render rentetan](../../blender-assets/fraksi-2/robot-anti-swarm-f2-review/robot-anti-swarm-f2-tembak-rentetan.png), dan [frame lanjutan](../../blender-assets/fraksi-2/robot-anti-swarm-f2-review/robot-anti-swarm-f2-tembak-lanjutan.png)
- [Skrip demo](../../blender-assets/fraksi-2/robot-anti-swarm-f2-review/demo_tembak_anti_swarm_f2.py) dan [audit](../../blender-assets/fraksi-2/robot-anti-swarm-f2-review/audit-demo-tembak-anti-swarm-f2.json)

## Paket kandidat Recoil

Kunci calon **`robot_anti_swarm_f2`**. Paket Mode B ada di `.cache/kandidat/fraksi-2/robot-anti-swarm/`. GLB standar menyematkan PBR. Mask tim dan height 16-bit ikut sebagai PNG. Varian Recoil memakai GLB dengan sidecar tex1/tex2, 8 elmo per meter, mask tim di alpha tex1, dan emisi serta pantulan di tex2.

| Model | Segitiga | Mesh | GLB standar | GLB Recoil |
| --- | ---: | ---: | ---: | ---: |
| Hidup | 2.810 | 11 | 6.137.832 byte | 313.136 byte |
| Bangkai | 699 | 1 | 9.275.624 byte | 76.380 byte |

Audit ekspor mencocokkan 21 bagian hidup, hierarki, pivot, UV, normal, dan batas. Selisih pivot maksimum di bawah 0,00004 mm. Soket tunggal `moncong` dan mesh `laras_kanan` mengikuti kontrol `hentak_laras_kanan`. Penyangga ikut lengan kanan. Siklus jalan menyimpan pose netral dan 27 sampel untuk tujuh kontrol, dengan panjang siklus **7,337931 elmo**. Siklus mengikuti jarak tempuh. Hentakan **0,20 elmo** dipakai untuk uji aset.

Uji grafis pada salinan Central Hill 1v1 memunculkan tiga warna tim, menggerakkan robot **116,27 elmo**, menguji **21 kilatan moncong dan 21 hentakan**, serta memverifikasi bangkai muncul sebagai feature. Posisi moncong kembali ke pose awal dan lengan serta badan tetap saat hentakan. Empat screenshot diambil. Camo pada dada tampak lebih gelap di bawah pencahayaan Central Hill dibanding studio Blender. Uji memakai tekstur tex1/tex2 dan kilatan Recoil yang dipicu skrip. Peluru dan statistik tempur, produksi, serta AI belum diuji pada tahap ini.

- [Manifest kandidat](../.cache/kandidat/fraksi-2/robot-anti-swarm/manifest-kandidat.json), [rig](../.cache/kandidat/fraksi-2/robot-anti-swarm/rig-kandidat.json), [geometri](../.cache/kandidat/fraksi-2/robot-anti-swarm/geometri.json), dan [validasi ekspor](../.cache/kandidat/fraksi-2/robot-anti-swarm/hasil-cek.json)
- [Tiga warna tim](../.cache/kandidat/fraksi-2/robot-anti-swarm/shot-00-anti-swarm-f2-tiga-tim.png), [jalan](../.cache/kandidat/fraksi-2/robot-anti-swarm/shot-01-anti-swarm-f2-jalan.png), [moncong](../.cache/kandidat/fraksi-2/robot-anti-swarm/shot-02-anti-swarm-f2-moncong.png), [bangkai](../.cache/kandidat/fraksi-2/robot-anti-swarm/shot-03-anti-swarm-f2-bangkai.png), dan [log uji](../.cache/kandidat/fraksi-2/robot-anti-swarm/uji-recoil.log)
- [Skrip ekspor](../../blender-assets/fraksi-2/robot-anti-swarm-f2-review/ekspor_anti_swarm_f2.py), [pengemasan Recoil](../../blender-assets/fraksi-2/robot-anti-swarm-f2-review/siapkan_recoil_anti_swarm_f2.py), dan [uji terisolasi](../../blender-assets/fraksi-2/robot-anti-swarm-f2-review/uji_recoil_anti_swarm_f2.py)

## Bangkai

Badan miring ke depan dan ke kanan, kaki terlipat, laras kanan patah, antena tertekuk, dan lensa padam. Dua serpihan pelat berada dekat kaki. Sisa camo piksel terlihat pada pelat yang jauh dari area gosong. Kepala bundar tetap terlihat dari kamera atas. Bangkai memakai satu pose statis.

Ukuran **1,303 × 1,566 × 1,678 m** (panjang × lebar × tinggi), seluruhnya di dalam batas visual model hidup. Pivot **(0, 0, 0)**, skala 1, arah depan +Y. **699 segitiga, satu mesh**, yaitu 24,88% dari 2.810 segitiga model hidup. Atlas PBR terpisah **1024²** berisi base color, normal, dan ORM sebagai PNG RGB 16-bit. Panggang atlas memakai sisa cat dari model hidup dan lapisan gosong prosedural. Bangkai tanpa mask tim, emisi, soket, dan animasi.

Audit UV mencatat nol texel bertumpuk. Buka ulang mencocokkan geometri dan UV model hidup, keenam tekstur 2K, 22 node, dan semua 79 frame demo jalan. File gabungan **20.033.776 byte**. Perbandingan 1:1 terbuka pada scene 06 di Blender. Bangkai disetujui untuk ekspor kandidat.

- [Blender bangkai dan hidup](../../blender-assets/fraksi-2/robot-anti-swarm-f2-review/robot-anti-swarm-f2-bangkai.blend), [barisan 1:1](../../blender-assets/fraksi-2/robot-anti-swarm-f2-review/robot-anti-swarm-f2-bangkai-barisan.png), dan [render dekat](../../blender-assets/fraksi-2/robot-anti-swarm-f2-review/robot-anti-swarm-f2-bangkai-detail.png)
- [Atlas bangkai](../../blender-assets/fraksi-2/robot-anti-swarm-f2-review/tekstur-bangkai-anti-swarm-f2-1k/), [audit bake](../../blender-assets/fraksi-2/robot-anti-swarm-f2-review/audit-bangkai-anti-swarm-f2.json), dan [audit buka ulang](../../blender-assets/fraksi-2/robot-anti-swarm-f2-review/audit-buka-ulang-anti-swarm-f2-bangkai.json)
- [Skrip bangkai](../../blender-assets/fraksi-2/robot-anti-swarm-f2-review/buat_bangkai_anti_swarm_f2.py) dan [skrip verifikasi](../../blender-assets/fraksi-2/robot-anti-swarm-f2-review/uji_bangkai_anti_swarm_f2.py)

## UV dan bake PBR 2K

Atlas **2048 × 2048** berisi base color, normal tangent-space, ORM (AO, roughness, metallic), emissive, mask tim, dan height grayscale 16-bit. Celah serta aus tipis di tepi pelat ditambahkan pada dada dan betis. Camo piksel, sensor teal, dua pelat bahu dan tiga strip tim di laras tetap terbaca pada render. Detail butir logam paling terlihat dari dekat.

Satu muka datar pinggul dibagi menjadi enam segitiga dengan vertex yang sama agar proyeksi UV tidak kolaps. Audit mencatat **nol UV tumpang tindih, nol segitiga UV kolaps, dan 2.810 segitiga** pada 11 mesh. Buka ulang mencocokkan **22 node**, posisi vertex, 98 muka warna tim, file PNG terkemas, dan matriks pada semua **79 frame** demo jalan. Ukuran file Blender 10.805.627 byte. Verifikasi visual dilakukan di Blender.

- [Blender hasil bake](../../blender-assets/fraksi-2/robot-anti-swarm-f2-review/robot-anti-swarm-f2-bake-2k.blend), [render RTS](../../blender-assets/fraksi-2/robot-anti-swarm-f2-review/robot-anti-swarm-f2-bake-rts.png), [depan](../../blender-assets/fraksi-2/robot-anti-swarm-f2-review/robot-anti-swarm-f2-bake-depan.png), [belakang](../../blender-assets/fraksi-2/robot-anti-swarm-f2-review/robot-anti-swarm-f2-bake-belakang.png), dan [tiga warna tim](../../blender-assets/fraksi-2/robot-anti-swarm-f2-review/robot-anti-swarm-f2-bake-tiga-tim.png)
- [Atlas](../../blender-assets/fraksi-2/robot-anti-swarm-f2-review/tekstur-anti-swarm-f2-2k/), [audit bake](../../blender-assets/fraksi-2/robot-anti-swarm-f2-review/audit-bake-anti-swarm-f2.json), dan [audit buka ulang](../../blender-assets/fraksi-2/robot-anti-swarm-f2-review/audit-buka-ulang-anti-swarm-f2-bake.json)
- [Skrip bake](../../blender-assets/fraksi-2/robot-anti-swarm-f2-review/bake_anti_swarm_f2.py), [lapisan PBR](../../blender-assets/fraksi-2/robot-anti-swarm-f2-review/lapisan_pbr_anti_swarm_f2.py), dan [skrip verifikasi](../../blender-assets/fraksi-2/robot-anti-swarm-f2-review/uji_bake_anti_swarm_f2.py)

## Mesh game

Detail yang bergerak bersama digabung dari **31 menjadi 11 mesh**. Kepala, optik, panel dada, serta ransel masuk mesh badan. Penyangga tetap mengikuti lengan kanan, sedangkan tabung dan ujung laras mengikuti kontrol hentak. Kisi dan tutup engsel digabung dengan bagian kaki yang menggerakkannya. Hasil akhir **2.810 segitiga** setelah menghapus 16 segitiga berluas nol. Audit akhir mencatat nol segitiga berluas nol.

Perbandingan 79 frame dengan versi detail mencatat selisih posisi vertex maksimum **0,00024 mm**. Matriks soket dan batas model netral identik. Koordinat camo pada 252 vertex cocok persis. Dua pelat bahu dan tiga strip laras masih mencakup 98 muka warna tim. Uji kemiringan memutar rig dan bidang tumpu bersama pada ±12° di sumbu X dan Y, total 20 pose. Posisi telapak dan transform soket lolos. Penyesuaian langkah pada medan tidak rata belum diuji. Tekstur masih prosedural pada tahap ini. Versi ini dipakai sebagai sumber untuk UV dan bake PBR 2K.

- [Blender mesh game](../../blender-assets/fraksi-2/robot-anti-swarm-f2-review/robot-anti-swarm-f2-mesh-game.blend), [render RTS](../../blender-assets/fraksi-2/robot-anti-swarm-f2-review/robot-anti-swarm-f2-mesh-rts.png), [pose jalan](../../blender-assets/fraksi-2/robot-anti-swarm-f2-review/robot-anti-swarm-f2-mesh-jalan.png), dan [barisan 1:1](../../blender-assets/fraksi-2/robot-anti-swarm-f2-review/robot-anti-swarm-f2-mesh-barisan.png)
- [Skrip Blender](../../blender-assets/fraksi-2/robot-anti-swarm-f2-review/mesh_game_anti_swarm_f2.py) dan [audit mesh](../../blender-assets/fraksi-2/robot-anti-swarm-f2-review/audit-mesh-game-anti-swarm-f2.json)

## Detail dan rig jalan

Skala blockout disetujui user. Detail mencakup kisi dada, ventilasi dan pelat servis ransel, pelindung betis, engsel pergelangan, serta sensor bundar teal. Camo piksel abu-kecokelatan, arang dan zaitun memakai material Infanteri F2 yang sudah disetujui. Pola pada tujuh mesh memakai koordinat pose netral yang tersimpan per vertex, sehingga ikut bergerak dengan bagian. Dua pelat bahu dan tiga gelang di tengah laras kanan memakai `FX2_TEAM_COLOR`.

Satu soket `moncong` berada di ujung laras kanan, di **(0,6373, 0,9516, 1,3027 m)** pada pose netral. Selubung laras dan moncong mengikuti `hentak_laras_kanan`, sementara penyangga terpasang pada lengan. Pose netral berukuran **1,603 × 1,576 × 2,784 m**. Detail menambah sekitar 2,3 cm panjang dan 2,5 cm lebar. Total **31 mesh, 2.826 segitiga** termasuk 16 segitiga berluas nol bawaan panel lengan. Pembersihan geometri masuk tahap mesh game.

Scene **03 | Demo jalan Anti-Swarm F2** menyimpan 79 frame pada 24 fps dengan satu siklus 26 frame dan laju pratinjau 0,85 m/dtk. Paha, betis dan telapak memakai poros terpisah; engsel pergelangan menutup celah pada saat betis menekuk. Uji tiap frame mendapati tidak ada telapak menembus lantai pada toleransi 0,05 mm atau bagian utama kaki beririsan dengan badan atas. Pergeseran maksimum saat telapak menapak sekitar 0,0005 mm. Cek buka ulang mengonfirmasi jumlah segitiga, soket, engsel, dan kontak lantai. Demo ini masih untuk jalan lurus di lantai studio.

- [Blender detail dan demo](../../blender-assets/fraksi-2/robot-anti-swarm-f2-review/robot-anti-swarm-f2-detail-rig.blend), [render RTS](../../blender-assets/fraksi-2/robot-anti-swarm-f2-review/robot-anti-swarm-f2-detail-rts.png), [render dekat](../../blender-assets/fraksi-2/robot-anti-swarm-f2-review/robot-anti-swarm-f2-detail-dekat.png), [pose jalan](../../blender-assets/fraksi-2/robot-anti-swarm-f2-review/robot-anti-swarm-f2-detail-jalan.png), dan [barisan 1:1](../../blender-assets/fraksi-2/robot-anti-swarm-f2-review/robot-anti-swarm-f2-detail-barisan.png)
- [Skrip Blender](../../blender-assets/fraksi-2/robot-anti-swarm-f2-review/buat_detail_rig_anti_swarm_f2.py) dan [audit](../../blender-assets/fraksi-2/robot-anti-swarm-f2-review/audit-detail-rig-anti-swarm-f2.json)

## Blockout dan skala

Usulan skala **70%** dari sumber pada seluruh sumbu. Model diputar 90° agar depan menghadap **+Y**. Pangkal di tengah bidang telapak, **Z=0**. Skala objek 1. Hasil **1.720 segitiga pada 16 mesh** mengikuti jumlah poligon sumber yang telah dievaluasi, termasuk kedua lengan. Selisih posisi maksimum terhadap geometri sumber yang sudah dinormalisasi 0,00004 mm. SHA-256 sumber tetap cocok.

| Model pada barisan 1:1 | Panjang × lebar × tinggi |
| --- | --- |
| Infantry F2 aktif | 1,005 × 1,238 × 1,812 m |
| Anti-Swarm F2 usulan, termasuk antena | 1,580 × 1,551 × 2,784 m |
| Anti-Swarm F1 kandidat, termasuk antena | 1,518 × 1,766 × 2,861 m |
| Rocket F2 aktif | 0,812 × 1,527 × 1,973 m |

Puncak kepala Anti-Swarm F2 tanpa antena sekitar **2,01 m**. Pembanding Infantry dan Rocket memakai GLB Recoil aktif dengan skala dikembalikan dari 8 elmo/m ke meter. F1 memakai GLB standar kandidat yang ada. Cat abu-kecokelatan adalah material pratinjau. Detail, camo, strip tim, rig, dan animasi masuk tahap berikut setelah penilaian. Blender 5.2.3 membaca sumber format 503.31. Yang disimpan adalah salinan kerja.

- [File Blender](../../blender-assets/fraksi-2/robot-anti-swarm-f2-review/robot-anti-swarm-f2-skala.blend)
- [Barisan 1:1](../../blender-assets/fraksi-2/robot-anti-swarm-f2-review/robot-anti-swarm-f2-barisan.png), [render RTS](../../blender-assets/fraksi-2/robot-anti-swarm-f2-review/robot-anti-swarm-f2-rts.png), dan [render dekat](../../blender-assets/fraksi-2/robot-anti-swarm-f2-review/robot-anti-swarm-f2-dekat.png)
- [Sumber user](../../blender-assets/fraksi-2/robot-anti-swarm-f2.blend), [audit](../../blender-assets/fraksi-2/robot-anti-swarm-f2-review/audit-skala-anti-swarm-f2.json), dan [skrip penyiapan](../../blender-assets/fraksi-2/robot-anti-swarm-f2-review/siapkan_anti_swarm_f2.py)
