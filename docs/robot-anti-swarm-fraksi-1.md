# Robot Anti-Swarm Fraksi 1

**Aktif di Robot Factory.** Lihat [integrasi Recoil dan hasil pengujian](kalibrasi-anti-swarm.md#integrasi-recoil).

**2026-12-04 · Mode B · Kandidat Recoil lulus uji terisolasi.**

## Paket kandidat Recoil

Kunci calon **`robot_anti_swarm`**. Paket Mode B di `.cache/kandidat/fraksi-1/robot-anti-swarm/` berasal dari model hidup dan bangkai bercamo yang sama dengan demo. GLB standar menyematkan PBR. Mask tim dan height 16-bit ikut sebagai PNG. GLB Recoil dan sidecar memakai skala 8 elmo per meter, tex1 dengan mask tim di alpha, dan tex2 untuk emisi serta pantulan. Model sepenuhnya dari blockout user dan material prosedural buatan sendiri.

| Model | Segitiga | Mesh | GLB standar | GLB Recoil |
| --- | ---: | ---: | ---: | ---: |
| Hidup | 3.022 | 12 | 6.216.284 byte | 336.772 byte |
| Bangkai | 750 | 1 | 9.001.628 byte | 81.888 byte |

Hidup berukuran **1,518 × 1,766 × 2,861 m**, bangkai **1,497 × 1,749 × 1,608 m** (panjang × lebar × tinggi). Pivot dasar (0, 0, 0), depan Blender +Y. Uji otomatis memeriksa 22 bagian hidup, induk, normal, UV, jumlah segitiga per bagian, batas model, arah ekspor, dan ketiadaan objek demo. Selisih maksimum pivot 0,00061 mm. Bangkai memakai satu atlas 1K dengan tiga peta PBR dan memiliki nol piksel tim atau emisi pada paket Recoil.

Uji grafis Central Hill pada salinan game memunculkan tiga warna tim, menggerakkan satu robot sejauh 116,27 elmo dengan siklus kaki, lalu menguji badan −90° dan +90° dengan kaki tetap. Uji 40 giliran moncong memeriksa urutan kiri–kanan dan 40 hentakan terpisah sebesar 0,36 elmo, lalu memastikan bangkai muncul sebagai feature. Enam screenshot diambil. Kilatan memakai efek Recoil yang sudah tersedia dan dipicu skrip uji. Tampilan partikel, peluru, dan percikan pada demo Blender adalah referensi visual terpisah. Gameplay senjata, produksi, dan AI belum diuji pada tahap kandidat ini. Relief normal dan roughness tersimpan di GLB standar. Tampilan Recoil yang diuji memakai tex1/tex2.

Kontrak serah terima mencatat **`gerak_badan`** sebagai poros putar, **`moncong` → `moncong_2`** sebagai giliran per tembakan, serta angka jalur dalam `rig-kandidat.json`. Siklus gerak menyimpan satu pose netral dan 27 sampel, dengan panjang langkah 6,119298 elmo. Rig uji membaca nama sesuai ekspor. Skrip unit aktif saat ini memakai nama `turret` untuk bidik, sehingga integrasi memerlukan sambungan ke `gerak_badan` beserta batas ±90°. Tempo demo 12 tembakan/dtk adalah setelan penilaian. Statistik unit dan keputusan produksi/AI masih terbuka.

- [Manifest kandidat](../.cache/kandidat/fraksi-1/robot-anti-swarm/manifest-kandidat.json), [rig](../.cache/kandidat/fraksi-1/robot-anti-swarm/rig-kandidat.json), [geometri](../.cache/kandidat/fraksi-1/robot-anti-swarm/geometri.json), dan [hasil validasi](../.cache/kandidat/fraksi-1/robot-anti-swarm/hasil-cek.json)
- [Tiga warna tim](../.cache/kandidat/fraksi-1/robot-anti-swarm/shot-00-anti-swarm-tiga-tim.png), [jalan](../.cache/kandidat/fraksi-1/robot-anti-swarm/shot-01-anti-swarm-jalan.png), [bidik kiri](../.cache/kandidat/fraksi-1/robot-anti-swarm/shot-02-anti-swarm-bidik-kiri.png), [bidik kanan](../.cache/kandidat/fraksi-1/robot-anti-swarm/shot-03-anti-swarm-bidik-kanan.png), [kilatan](../.cache/kandidat/fraksi-1/robot-anti-swarm/shot-04-anti-swarm-rentetan.png), [bangkai](../.cache/kandidat/fraksi-1/robot-anti-swarm/shot-05-anti-swarm-bangkai.png), dan [log](../.cache/kandidat/fraksi-1/robot-anti-swarm/uji-recoil.log)
- [Skrip ekspor](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/ekspor_anti_swarm_f1.py), [pengemasan Recoil](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/siapkan_recoil_anti_swarm_f1.py), dan [uji terisolasi](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/uji_recoil_anti_swarm_f1.py)

## Demo tembak kiri dan kanan

Scene **07 | Demo tembak Anti-Swarm F1** memakai model bercamo. Tembakan bergantian kiri–kanan tiap dua frame pada 24 fps, dengan interval yang sama saat timeline berulang. Satu loop berisi **32 tembakan** dalam 64 frame, **12 tembakan/dtk** total. Hanya laras yang menghentak 4,5 cm di animasi demo. Kilatan mengikuti soket, tracer berangkat dari soket yang sama, lalu percikan muncul di titik bentur masing-masing pada pelat sasaran. Angka ini untuk demo Blender.

Audit memeriksa semua titik luncur di sepanjang loop. Posisi kilatan dan tracer saat luncur cocok dengan kedua soket. Ini demo stasioner dengan satu jenis target baja. Penilaian tempo dan efek dilakukan di Blender.

- [File Blender demo](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/camo-fraksi-1/robot-anti-swarm-f1-demo-tembak.blend), [tembakan kiri](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/camo-fraksi-1/robot-anti-swarm-f1-tembak-kiri.png), dan [tembakan kanan](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/camo-fraksi-1/robot-anti-swarm-f1-tembak-kanan.png)
- [Skrip Blender](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/demo_tembak_anti_swarm_f1.py) dan [audit](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/camo-fraksi-1/audit-demo-tembak-anti-swarm-f1.json)

## Kamuflase pada pelat atas

Loreng hijau gelap, cokelat tanah, dan khaki mengikuti [palet aktif Fraksi 1](kamuflase-loreng-fraksi-1.md). Cakupan dipilih pada 23 muka, yaitu pelat atap badan dengan bevel di tepinya dan selubung atas kedua bahu. Luasnya 6,39% dari seluruh permukaan mesh. Dada di sekitar visor, panel samping, kaki, dan laras memakai cat dasar. Loreng dipetakan dari pose netral ke UV atlas 2K sehingga ikut bergerak bersama bagiannya.

Bake ini mengubah albedo dan padding UV di sekeliling pelat yang diloreng. Audit mencatat nol perubahan texel pada muka di luar pilihan dan pada mask tim. Normal, ORM, emissive, mask tim, dan height identik per SHA-256. Sisa loreng pada bangkai ikut dibake ulang dari albedo baru dan tampak lebih gelap karena gosong. Buka ulang mencocokkan UV, geometri model hidup dan bangkai, 23 node, dan 189 frame dari dua demo. Penilaian dilakukan pada render Blender. Versi ini dipakai untuk kandidat Recoil.

- [Blender model hidup dan bangkai](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/camo-fraksi-1/robot-anti-swarm-f1-bangkai.blend), [render RTS](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/camo-fraksi-1/robot-anti-swarm-f1-camo-rts.png), [render dekat](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/camo-fraksi-1/robot-anti-swarm-f1-camo-dekat.png), dan [barisan 1:1](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/camo-fraksi-1/robot-anti-swarm-f1-bangkai-barisan.png)
- [Tim biru](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/camo-fraksi-1/robot-anti-swarm-f1-camo-biru.png), [merah](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/camo-fraksi-1/robot-anti-swarm-f1-camo-merah.png), dan [kuning](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/camo-fraksi-1/robot-anti-swarm-f1-camo-kuning.png)
- [Skrip bake loreng](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/buat_camo_spot_anti_swarm_f1.py), [audit cakupan](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/camo-fraksi-1/audit-camo-anti-swarm-f1.json), dan [audit buka ulang](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/camo-fraksi-1/audit-buka-ulang-anti-swarm-f1-bangkai.json)

## Bangkai sebelum revisi kamuflase

Badan atas rebah ke depan dengan kaki terlipat. Laras kanan patah, laras kiri bengkok, antena tertekuk, dan visor padam. Tiga serpihan pelat berada di dekat kaki. Siluet dua bahu masih terbaca pada barisan 1:1 di scene **06 | Anti-Swarm hidup dan bangkai 1-1**. Bangkai memakai satu pose statis. Goresan kecil paling terlihat pada render dekat.

Satu mesh statis, **750 segitiga** (24,82% dari 3.022 segitiga model hidup). Panjang × lebar × tinggi **1,497 × 1,749 × 1,608 m**, di dalam batas tapak visual model hidup. Pivot **(0, 0, 0)**, depan **+Y**, skala objek **1**. Atlas PBR **1024²** terpisah memuat base color, normal, dan ORM dalam PNG RGB 16-bit yang terkemas di file Blender. Bangkai tanpa emisi, mask tim, soket, atau animasi. Sumbernya geometri dan atlas buatan sendiri dari model hidup yang sudah disetujui.

Audit buka ulang memeriksa **189 frame** dari dua demo, 23 node model hidup, geometri, UV, dan tekstur terkemas. Seluruhnya cocok dengan file bake yang disetujui. Audit bangkai mencatat nol texel UV bertumpuk. Ukuran file Blender gabungan **20.012.780 byte**. Ekspor dan uji Recoil menunggu penilaian bangkai.

- [File Blender](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/robot-anti-swarm-f1-bangkai.blend)
- [Barisan 1:1](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/robot-anti-swarm-f1-bangkai-barisan.png) dan [render dekat](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/robot-anti-swarm-f1-bangkai-detail.png)
- [Atlas PNG](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/tekstur-bangkai-anti-swarm-f1-1k/), [audit bake](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/audit-bangkai-anti-swarm-f1.json), dan [audit buka ulang](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/audit-buka-ulang-anti-swarm-f1-bangkai.json)
- [Skrip pembuatan](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/buat_bangkai_anti_swarm_f1.py) dan [skrip verifikasi](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/uji_bangkai_anti_swarm_f1.py)

## UV dan bake PBR 2K

Atlas tunggal **2048 × 2048** memuat base color, normal tangent-space, ORM, emissive, mask tim dan height grayscale **16-bit**. Kanal RGB pada ORM menyimpan AO, roughness, dan metallic. Base color dan emissive memakai sRGB. Atlas disimpan sebagai PNG mentah dan dikemas ke file Blender (11,07 MB). Emissive atlas dipratinjau dengan pengali 1,4 untuk mempertahankan pancaran visor.

Cat biru abu Fraksi 1 mendapat relief celah panel, aus tipis pada tepi, dan debu samar di telapak. Material baja gelap mendapat variasi butir yang halus. Emisi fokus pada visor. Uji warna tim biru, merah, dan kuning mencakup dua panel bahu dan tiga strip per laras. Cek dari kamera tinggi memperlihatkan penanda tim dan garis panel utama. Butir logam paling terlihat di render dekat.

Dua muka visor yang menyilang diurutkan ulang. Satu muka pada pinggang dipecah menjadi enam segitiga planar dengan vertex yang sama. Setelah koreksi, audit raster 2K menunjukkan **nol texel bertumpuk**, nol segitiga dengan UV kolaps, dan total **12 mesh, 3.022 segitiga**. Verifikasi buka ulang membandingkan 23 node, 194 muka warna tim, serta matriks setiap bagian pada **189 frame** dari demo biasa dan cepat. Seluruh transform cocok. Hasil bake diperiksa di Blender dan disetujui user sebelum pembuatan bangkai.

- [File Blender](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/robot-anti-swarm-f1-bake-2k.blend)
- [Render RTS](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/robot-anti-swarm-f1-bake-rts.png), [dekat](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/robot-anti-swarm-f1-bake-depan.png), [belakang](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/robot-anti-swarm-f1-bake-belakang.png), dan [tiga warna tim](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/robot-anti-swarm-f1-bake-tiga-tim.png)
- [Atlas PNG](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/tekstur-anti-swarm-f1-2k/), [audit bake](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/audit-bake-anti-swarm-f1.json), dan [audit buka ulang](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/audit-buka-ulang-anti-swarm-f1-bake.json)
- [Skrip bake](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/bake_anti_swarm_f1.py), [lapisan material](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/lapisan_pbr_anti_swarm_f1.py), dan [skrip verifikasi](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/uji_bake_anti_swarm_f1.py)

## Demo jalan cepat

Scene **04 | Demo jalan cepat Anti-Swarm F1** mempercepat siklus jalan dan gerak maju secara serempak. Mulai dengan **0,71 m/dtk**, beralih tempo pada frame 25–45 dan mencapai **1,77 m/dtk** (2,5×). Robot tetap menoleh kiri dan kanan saat masuk tempo cepat. Scene 03 memuat demo tempo biasa sebagai pembanding.

Demo 108 frame pada 24 fps menempuh 6,37 m. Uji pada tiap frame tidak menemukan benturan badan atas dengan kaki. Selisih saat telapak menapak kurang dari 0,5 mm karena interpolasi saat tempo berubah. Kecepatan ini dipakai untuk pratinjau Blender.

- [File Blender](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/robot-anti-swarm-f1-jalan-cepat.blend), [pose tempo biasa](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/robot-anti-swarm-f1-tempo-normal.png), dan [pose tempo cepat](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/robot-anti-swarm-f1-tempo-cepat.png)
- [Audit](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/audit-jalan-cepat-anti-swarm-f1.json) dan [skrip Blender](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/demo_jalan_cepat_anti_swarm_f1.py)

## Putar badan 180°

User meminta badan dapat menoleh ke kiri dan kanan. Kontrol putar memakai sumbu Z lokal pada pivot pinggang **(0, 0, 0,958 m)** di pose netral. Batasnya **90° kiri dan 90° kanan**. Visor, bahu, laras, dan soket mengikuti badan atas. Arah kaki tetap mengikuti lintasan jalan.

Sisi bawah bahu bersinggungan dengan pinggul pada uji awal. Posisi badan atas dinaikkan **2,5 cm**, dengan cincin putar di pinggang untuk menutup celah. Tinggi puncak antena netral menjadi sekitar **2,86 m**. Cincin masuk mesh pinggul, sehingga total menjadi **12 mesh dan 3.022 segitiga**.

Uji Blender memeriksa **4.941 kombinasi** dari 81 frame jalan dan sampel putar setiap 3°, ditambah 81 pose aktual dari demo menoleh. Tidak ada irisan antara geometri badan atas dan kaki atau selubung pinggul asli. Cincin berada di sambungan pinggang. Matriks kaki identik dengan demo lama, dan kedua soket mengikuti putaran dengan selisih di bawah 0,001 mm. Batas putar dan langkah ini sudah diuji di Blender di lantai datar. Rig ini dipakai pada tahap bake.

- [File Blender](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/robot-anti-swarm-f1-putar-badan.blend)
- [Pose kiri](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/robot-anti-swarm-f1-putar-kiri.png) dan [pose kanan](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/robot-anti-swarm-f1-putar-kanan.png)
- [Audit](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/audit-putar-badan-anti-swarm-f1.json) dan [skrip Blender](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/putar_badan_anti_swarm_f1.py)

## Mesh game

Detail yang mengikuti gerak yang sama digabung. Panel mengikuti badan dan bahu, selubung lutut digabung ke betis, dan alur kaki mengikuti telapak. Hierarki pivot dan kedua soket mengikuti rig yang disetujui. Hasil **12 mesh dan 2.916 segitiga**, dari 23 mesh dan 3.048 segitiga. Selisih 132 berasal dari pembersihan segitiga berluas nol. Pemeriksaan akhir menemukan nol segitiga berluas nol.

Seluruh 81 frame dibandingkan dengan stage detail. Selisih posisi maksimum vertex di bawah 0,001 mm, matriks kedua soket identik, dan batas model netral sama. Material warna tim tetap berada pada 194 muka, termasuk tiga strip per laras. Demo, model netral dan barisan 1:1 memakai mesh yang sama di tiga scene. Render Cycles tiga sudut memerlukan sekitar 11–14 detik per gambar. UV atlas dan bake menjadi tahap berikutnya.

- [File Blender](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/robot-anti-swarm-f1-mesh-game.blend)
- [Render RTS](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/robot-anti-swarm-f1-mesh-rts.png), [pose jalan](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/robot-anti-swarm-f1-mesh-jalan.png), dan [barisan](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/robot-anti-swarm-f1-mesh-barisan.png)
- [Audit](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/audit-mesh-game-anti-swarm-f1.json) dan [skrip penggabungan](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/mesh_game_anti_swarm_f1.py)

## Detail dan rig jalan

Bentuk versi skala +8% menjadi acuan. Detail baru meliputi visor ganda putih kebiruan, panel servis dada dan bahu, kisi pendingin belakang, baut kuningan, tutup engsel lutut, pelat betis, dan alur telapak. Kedua bahu serta tiga strip per laras memakai material FX1_TEAM_COLOR. Setiap strip terdiri dari 32 muka. Soket moncong masing-masing berada di ujung laras dan mengikuti bagian terkait.

Paha, lutut, dan telapak punya pivot mereka sendiri. Geometri telapak dipisah mengikuti sambungan asli di bawah betis agar telapak bisa rata saat menapak. Durasi satu siklus 26 frame pada 24 fps. Demo 81 frame berjalan sekitar 0,71 m/dtk dengan kamera yang mengikuti badan dan marka lantai untuk referensi. Kecepatan ini hanya setelan review Blender.

Model detail **3.048 segitiga** pada 23 mesh. Pembanding dan studio di luar hitungan. Setelah buka ulang, 81 frame diperiksa untuk kontak lantai, posisi telapak saat menapak, dan kedua soket. Pergeseran maksimum telapak atau soket kurang dari 0,001 mm. Pemeriksaan ini memakai lantai studio datar dan langkah lurus. Pose di lereng dan perintah bergerak di Recoil belum diuji.

- [File Blender](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/robot-anti-swarm-f1-detail-rig.blend)
- [Render RTS](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/robot-anti-swarm-f1-detail-rts.png), [depan](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/robot-anti-swarm-f1-detail-depan.png), [belakang](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/robot-anti-swarm-f1-detail-belakang.png), dan [pose langkah](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/robot-anti-swarm-f1-detail-langkah.png)
- [Audit](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/audit-detail-rig-anti-swarm-f1.json) dan [skrip Blender](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/buat_detail_rig_anti_swarm_f1.py)

## Revisi skala

User meminta pembesaran sedikit. Skala diperbesar seragam **8%** di sekitar pivot dasar. Ukuran baru **1,46 × 1,71 × 2,84 m** (panjang, lebar, tinggi termasuk antena). Badan tanpa antena **1,87 m**, sekitar 6% lebih tinggi dari Infantry aktif. Telapak tetap di Z=0 dan skala tiap bagian terpasang pada mesh, dengan 1.440 segitiga pada 12 bagian. Barisan memakai dua pembanding aktif pada skala aslinya.

- [File Blender revisi](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/robot-anti-swarm-f1-skala-plus8.blend)
- [Barisan 1:1](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/robot-anti-swarm-f1-plus8-barisan.png), [render dekat](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/robot-anti-swarm-f1-plus8-dekat.png), dan [audit](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/audit-skala-anti-swarm-f1-plus8.json)

## Blockout awal

Sumber adalah blockout buatan user di Blender. Versi kerja diputar 90° dari +X ke +Y dan diturunkan 0,79151 m sehingga kedua telapak berada di Z=0. Pivot akar di (0, 0, 0). Pengujian setelah pemisahan komponen memberi pergeseran maksimum di bawah 0,001 mm terhadap geometri sumber yang sudah dinormalisasi. Bentuk dan skala blockout dipertahankan. Biru abu terang serta baja grafit adalah material pratinjau.

| Model | Panjang × lebar × tinggi |
| --- | --- |
| Anti-Swarm, termasuk antena | 1,36 × 1,58 × 2,63 m |
| Infantry Robot aktif | 1,25 × 1,13 × 1,76 m |
| Rocket Robot aktif | 0,95 × 1,29 × 1,76 m |

Tinggi Anti-Swarm tanpa antena sekitar 1,73 m. Pembanding memakai GLB aktif Recoil yang dikembalikan dari 8 elmo/m ke meter dan diberi material abu-abu agar bentuk lebih mudah dibandingkan. Barisan 1:1 berada di scene 02 dan tampil dari kamera RTS. Total Anti-Swarm **1.440 segitiga** pada 12 mesh. Badan dan pinggul masing-masing terpisah. Setiap sisi punya lengan, laras, paha, lutut, dan betis dengan telapak menyatu.

File sumber dibuat oleh Blender dengan versi format 503.31. Salinan kerja dibuat dengan Blender 5.2.3 LTS dan sumber lolos cek SHA-256. Render Cycles memerlukan sekitar 13–14 detik per gambar. Pada tahap ini sendi masih berupa mesh terpisah pada pose netral.

- [File Blender salinan kerja](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/robot-anti-swarm-f1-skala.blend)
- [Barisan 1:1](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/robot-anti-swarm-f1-barisan.png), [render RTS](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/robot-anti-swarm-f1-rts.png), dan [render dekat](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/robot-anti-swarm-f1-dekat.png)
- [Sumber user](../../blender-assets/fraksi-1/robot-anti-swarm-f1.blend), [skrip](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/siapkan_anti_swarm_f1.py), dan [audit skala](../../blender-assets/fraksi-1/robot-anti-swarm-f1-review/audit-skala-anti-swarm-f1.json)
