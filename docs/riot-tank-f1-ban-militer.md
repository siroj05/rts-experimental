# Riot Tank Fraksi 1 — Ban militer

**2026-12-03 · Mode B · Kandidat Recoil lulus uji terisolasi. Kalibrasi dilanjutkan bersama Fraksi 2 setelah kedua kandidat disetujui.**

Pengerjaan dari blockout beroda buatan user di `blender-assets/fraksi-1/riot-tank-f1.blend`. Ban dan detail tambahan dibuat dari geometri Blender tanpa aset luar. Sumber tetap tersimpan terpisah dari versi pratinjau.

- Panjang termasuk laras **8,52 m**, lebar **4,34 m**, tinggi **4,45 m**. Depan +Y dan origin di dasar. Skala mengikuti blockout. Panel indikator menambah tinggi 2,4 cm.
- Empat roda punya tapak chevron, velg cekung, dan enam baut. Radius ban **0,7725 m** dan posisi poros mengikuti blockout. Bahu dalam ditiruskan untuk memberi ruang di sisi sasis belakang.
- Jumlah aktual **5.980 segitiga** di Blender 5.2.3 LTS. Empat roda masing-masing 1.088 segitiga, rumah poros 88, bagian blockout selain roda 976, detail atap 180, dan 384 untuk pembagian permukaan laras.
- Keempat roda diuji terhadap sasis dan spakbor setiap 3° sepanjang satu putaran. Tidak ditemukan perpotongan. Render kamera RTS 55° dan close-up ban sudah dicek.
- Tiga strip tim mengelilingi tengah laras. Lebar tiap strip 14,4 cm, jarak antar pusat 23 cm, dan semua strip memakai `FX1_TEAM_COLOR` yang sama dengan panel atap.
- Warna feldgrau dan biru tim dipakai untuk pratinjau tahap ban.

## Kandidat Recoil

Paket Mode B berisi GLB standar, GLB Recoil dengan sidecar, atlas, kontrak bagian, skrip, dan bukti uji. Ekspor membuang 32 segitiga hidup dan 8 segitiga bangkai yang berluas nol. Hasil validasi **5.948 segitiga** hidup dan **1.472 segitiga** bangkai. Pivot tiap bagian cocok dengan Blender. Hierarki Recoil mempertahankan turret → laras → tabung → moncong dan dua tingkat kemudi/roda per sudut. Paket memakai skala **8 elmo/m**.

Uji di salinan Central Hill 1v1 memuat tiga warna tim dan memeriksa arah kemudi depan/belakang, putaran roda saat bergerak **116,90 elmo**, yaw turret 90° dan 270°, serta elevasi +24° dan −7°. Fixture juga memunculkan kilatan di soket moncong dan mengukur tabung bergeser **0,84 elmo** tanpa menggeser dudukan. Unit yang dihapus melalui alur kematian Recoil berubah menjadi feature bangkai. Uji berakhir tanpa error Lua atau fatal.

Fixture meminjam aturan gerak Light Tank dan memberi perintah ke bagian animasi langsung. Tembakan dan gerak ini memeriksa dasarnya saja. Normal map tersedia di GLB standar dan atlas sumber. Jalur render Recoil yang dipakai saat uji membaca tekstur tex1/tex2 proyek. Lihat [kalibrasi bersama Riot F1 dan F2](kalibrasi-riot.md) untuk statistik yang diuji.

- [Manifest kandidat](../.cache/kandidat/fraksi-1/riot-tank/manifest-kandidat.json) dan [cek GLB](../.cache/kandidat/fraksi-1/riot-tank/hasil-cek.json)
- [Tiga warna tim](../.cache/kandidat/fraksi-1/riot-tank/shot-00-riot-tiga-tim.png), [elevasi](../.cache/kandidat/fraksi-1/riot-tank/shot-02-riot-bidik-atas.png), dan [bangkai](../.cache/kandidat/fraksi-1/riot-tank/shot-04-riot-bangkai.png)
- [Log Recoil](../.cache/kandidat/fraksi-1/riot-tank/uji-recoil.log), [skrip ekspor](../../blender-assets/fraksi-1/riot-tank-user-review/ekspor_riot_f1.py), [konverter](../../blender-assets/fraksi-1/riot-tank-user-review/siapkan_recoil_riot_f1.py), dan [uji](../../blender-assets/fraksi-1/riot-tank-user-review/uji_recoil_riot_f1.py)

## Rig turret, laras, dan moncong

Turret berputar **360°** pada sumbu Z. Laras mengayun dari **−7° sampai +24°** pada sumbu X. Hierarki bagian ialah turret → laras → hentakan_laras → moncong. Dudukan ikut yaw turret. Saat demo menembak, hanya tabung laras yang mundur **10,5 cm** sepanjang sumbu lokal Y. Soket moncong mengikuti ujung tabung pada setiap pose.

Posisi pada pose netral dalam meter, dengan depan +Y.

| Bagian | X | Y | Z |
| --- | ---: | ---: | ---: |
| Pivot turret | 0 | 0,037 | 2,525 |
| Pivot elevasi | 0 | 0,912 | 2,756 |
| Moncong | 0 | 3,126 | 2,755 |

Cek perpotongan mencakup **648 kombinasi** yaw, elevasi, dan posisi hentakan, ditambah **153 frame demo**. Area sambungan mekanis di dudukan laras dikecualikan dari tes perpotongan. Posisi soket dibandingkan dengan ujung laras di setiap frame. Mesh hidup tetap **5.980 segitiga**. Bangkai **1.480 segitiga** tersedia dalam scene terpisah.

Scene **05 | Demo turret dan laras** membuka urutan bidik kiri dan atas, tembak, bidik kanan dan bawah, tembak, lalu kembali netral. Kilatan sederhana dipakai untuk melihat letak soket di Blender. Efek demo berada di koleksi tersendiri untuk pratinjau. Kandidat Recoil menyusul.

- [File Blender rig dan demo](../../blender-assets/fraksi-1/riot-tank-user-review/riot-tank-f1-rig-turret.blend)
- [Pose bidik](../../blender-assets/fraksi-1/riot-tank-user-review/riot-tank-f1-demo-bidik.png) dan [pose tembak](../../blender-assets/fraksi-1/riot-tank-user-review/riot-tank-f1-demo-tembak.png)
- [Audit pose](../../blender-assets/fraksi-1/riot-tank-user-review/audit-rig-turret-riot-f1.json) dan [skrip rig](../../blender-assets/fraksi-1/riot-tank-user-review/buat_rig_turret_riot_f1.py)

## Bangkai

Model mengikuti sasis dan turret aset hidup. Turret miring dengan atap robek, laras patah, spakbor depan kanan terlipat, dan satu ban terlepas ke bawah bodi. Loreng tersisa di bagian pelat yang tidak hangus.

Bangkai memakai satu mesh statis **1.480 segitiga** atau **24,75%** dari 5.980 segitiga model hidup. Ukuran **5,53 × 3,19 × 3,20 m** dengan pivot dasar di titik asal dan orientasi +Y. Semua puing dan ban berada dalam batas model hidup.

Atlas bangkai **1024 × 1024** memuat base color, ORM, dan normal. Tiga PNG mentah sama dengan gambar yang dikemas di file Blender. Pemeriksaan raster 1K menghasilkan nol texel UV bertumpuk. Satu material tanpa emisi atau warna tim. Tahap ini masih review di Blender.

- [File Blender](../../blender-assets/fraksi-1/riot-tank-user-review/riot-tank-f1-bangkai.blend)
- [Render hidup dan bangkai](../../blender-assets/fraksi-1/riot-tank-user-review/riot-tank-f1-bangkai-barisan.png) dan [render dekat](../../blender-assets/fraksi-1/riot-tank-user-review/riot-tank-f1-bangkai-detail.png)
- [Atlas mentah](../../blender-assets/fraksi-1/riot-tank-user-review/tekstur-bangkai-riot-f1-1k/), [audit](../../blender-assets/fraksi-1/riot-tank-user-review/audit-bangkai-riot-f1.json), dan [skrip](../../blender-assets/fraksi-1/riot-tank-user-review/buat_bangkai_riot_f1.py)

## UV dan bake PBR 2K

Atlas tunggal **2048 × 2048** terdiri dari base color sRGB, normal tangent-space, ORM linear, emisi sRGB, mask tim, dan height grayscale **16-bit**. ORM memakai R untuk AO, G untuk roughness, dan B untuk metallic. Height disimpan terpisah. Relief saat pratinjau berasal dari normal map.

Semua mesh memakai UV atlas pertama dengan padding bake 7 piksel. Cek raster pada resolusi atlas menemukan nol texel bertumpuk. Sekitar 28% texel terisi bagian mesh sebelum padding. Ada 32 segitiga sumber tanpa luas geometri yang juga tidak memakai luas UV. Hitungan model tetap **5.980 segitiga**.

Normal sisi pelat dibake ulang untuk menyingkirkan bintik kasar sambil mempertahankan relief celah dan baut. Atlas dibaca kembali dari PNG dan dikemas ke dalam file Blender. Panel atap dan 96 muka pada tiga strip laras bereaksi terhadap warna tim biru, merah, dan kuning.

- [Blender bake 2K](../../blender-assets/fraksi-1/riot-tank-user-review/riot-tank-f1-bake-2k.blend)
- [Render RTS](../../blender-assets/fraksi-1/riot-tank-user-review/riot-tank-f1-bake-rts.png), [sudut dekat](../../blender-assets/fraksi-1/riot-tank-user-review/riot-tank-f1-bake-detail.png), dan [tiga warna tim](../../blender-assets/fraksi-1/riot-tank-user-review/riot-tank-f1-bake-tiga-tim.png)
- [Peta PNG mentah](../../blender-assets/fraksi-1/riot-tank-user-review/tekstur-riot-f1-2k/), [audit](../../blender-assets/fraksi-1/riot-tank-user-review/audit-bake-riot-2k.json), dan [skrip bake](../../blender-assets/fraksi-1/riot-tank-user-review/bake_riot_2k.py)

## Pratinjau kamuflase dan detail panel

Ukuran disetujui **5,83 × 3,20 × 3,23 m**. Palet loreng hijau gelap, cokelat tanah, dan khaki mengikuti [kamuflase Fraksi 1](kamuflase-loreng-fraksi-1.md). Pola dibuat prosedural pada model Riot. Detail samping memakai celah dan kepala baut dengan relief material. Aus di tepi pelat dan debu ringan di bawah turut dimodelkan lewat material.

Material menyimpan posisi cat pada mesh sehingga loreng mengikuti model saat animasi jalan. Pemeriksaan pada pose lurus dan belok mengonfirmasi koordinat cat tetap melekat pada sasis, laras, dan roda. Material warna tim tetap digunakan pada panel atap dan tiga strip laras. Geometri, posisi vertex, dan jumlah **5.980 segitiga** cocok dengan sumber yang disetujui.

Tahap ini ditinjau lewat render dekat dan kamera RTS. Material sumber tahap ini masih prosedural di Blender.

- [Blender](../../blender-assets/fraksi-1/riot-tank-user-review/riot-tank-f1-loreng-pelat.blend)
- [Render RTS](../../blender-assets/fraksi-1/riot-tank-user-review/riot-tank-f1-loreng-rts.png) dan [render dekat](../../blender-assets/fraksi-1/riot-tank-user-review/riot-tank-f1-loreng-detail.png)
- [Audit](../../blender-assets/fraksi-1/riot-tank-user-review/audit-loreng-pelat.json) dan [skrip material](../../blender-assets/fraksi-1/riot-tank-user-review/buat_loreng_pelat.py)

## Revisi lebar 3,20 m

Ukuran **5,83 × 3,20 × 3,23 m**. Lebar berkurang **36 cm** dari versi profil rendah dan **25 cm** lebih sempit daripada Light Tank. Panjang, tinggi, diameter roda, dan diameter laras mengikuti versi profil rendah.

Kemudi depan mencapai **22,19°** dan kemudi belakang **11,52°** ke arah berlawanan. Semua 235 pose lolos cek perpotongan roda dengan sasis dan spakbor. Model terdiri dari **5.980 segitiga**.

- [Blender](../../blender-assets/fraksi-1/riot-tank-user-review/riot-tank-f1-skala-ramping-lanjut-4ws.blend)
- [Barisan 1:1](../../blender-assets/fraksi-1/riot-tank-user-review/riot-tank-f1-barisan-ramping-lanjut.png) dan [pose belok](../../blender-assets/fraksi-1/riot-tank-user-review/riot-tank-f1-belok-ramping-lanjut-4ws.png)
- [Audit skala dan kemudi](../../blender-assets/fraksi-1/riot-tank-user-review/audit-skala-ramping-lanjut-4ws.json)

## Revisi profil lebih rendah

Riot sekarang **5,83 × 3,56 × 3,23 m**. Lebar berkurang lagi **32 cm**, tinggi **56 cm**, dan panjang tetap. Dibanding Light Tank aktif, Riot sekitar **11 cm lebih lebar** dan **41 cm lebih rendah**.

Ban dan laras tetap berpenampang bulat. Kemudi depan mencapai **22,78°** dan kemudi belakang **11,86°** ke arah berlawanan. Uji 235 pose lulus tanpa perpotongan ban dengan sasis dan spakbor. Model tetap **5.980 segitiga**.

- [Blender](../../blender-assets/fraksi-1/riot-tank-user-review/riot-tank-f1-skala-rendah-4ws.blend)
- [Barisan 1:1](../../blender-assets/fraksi-1/riot-tank-user-review/riot-tank-f1-barisan-rendah.png) dan [pose belok](../../blender-assets/fraksi-1/riot-tank-user-review/riot-tank-f1-belok-rendah-4ws.png)
- [Audit skala dan kemudi](../../blender-assets/fraksi-1/riot-tank-user-review/audit-skala-rendah-4ws.json)

## Revisi rendah dan ramping

Riot sekarang **5,83 × 3,88 × 3,79 m**, termasuk laras. Panjang mengikuti revisi sebelumnya. Lebar berkurang **51 cm** dan tinggi **72 cm**. Ban dan laras tetap berpenampang bulat. Sasis bagian atas dan turret diturunkan lebih banyak daripada bagian di sekitar roda.

Kemudi depan mencapai **23,32°** dan kemudi belakang **12,17°** ke arah berlawanan. Semua 235 pose demo lolos cek perpotongan dengan sasis dan spakbor. Model tetap **5.980 segitiga**.

- [File Blender](../../blender-assets/fraksi-1/riot-tank-user-review/riot-tank-f1-skala-ramping-4ws.blend)
- [Barisan 1:1](../../blender-assets/fraksi-1/riot-tank-user-review/riot-tank-f1-barisan-ramping.png) dan [pose belok](../../blender-assets/fraksi-1/riot-tank-user-review/riot-tank-f1-belok-ramping-4ws.png)
- [Audit skala dan kemudi](../../blender-assets/fraksi-1/riot-tank-user-review/audit-skala-ramping-4ws.json)

## Revisi proporsi mendekati Medium Tank

Mengikuti perbandingan mesh Pounder terhadap Brute di BAR, Riot dibuat sekitar 74% dari panjang Medium Tank dan 103% dari lebarnya. Tinggi mengikuti skala silang model Riot supaya proporsi ban tetap konsisten. Aset BAR dipakai hanya untuk mengukur rasio. [Pounder S3O](https://github.com/beyond-all-reason/Beyond-All-Reason/blob/master/objects3d/Units/corlevlr.s3o) · [Brute S3O](https://github.com/beyond-all-reason/Beyond-All-Reason/blob/master/objects3d/Units/corraid.s3o)

| Model | Panjang × lebar × tinggi |
| --- | --- |
| Light Tank | 4,51 × 3,45 × 3,64 m |
| Riot Tank F1 | 5,83 × 4,39 × 4,51 m |
| Medium Tank | 7,90 × 4,28 × 4,27 m |

Jumlah segitiga **5.980**. Ban tetap bulat dan tiga strip tim ada di tengah laras. Jarak antarporos **3,17 m**. Kemudi roda depan mencapai **24,25°** dan roda belakang **12,69°** ke arah berlawanan. Seluruh 235 pose demo diuji terhadap sasis dan spakbor tanpa perpotongan.

- [Blender skala baru](../../blender-assets/fraksi-1/riot-tank-user-review/riot-tank-f1-skala-medium-4ws.blend)
- [Barisan 1:1](../../blender-assets/fraksi-1/riot-tank-user-review/riot-tank-f1-barisan-medium.png) dan [pose belok](../../blender-assets/fraksi-1/riot-tank-user-review/riot-tank-f1-belok-medium-4ws.png)
- [Audit](../../blender-assets/fraksi-1/riot-tank-user-review/audit-skala-medium-4ws.json) dan [skrip pembuat](../../blender-assets/fraksi-1/riot-tank-user-review/buat_riot_4ws.py)

## Revisi skala Light Tank dan kemudi empat roda

Riot dipendekkan agar panjang dan lebarnya sama dengan Light Tank aktif. Tinggi Riot **3,54 m**, sekitar 10 cm lebih rendah dari Light Tank **3,64 m**. Ukuran Riot **4,51 × 3,45 × 3,54 m**, termasuk laras. Sasis dan laras dipendekkan searah kendaraan. Ban diskalakan seragam supaya tetap bulat. Jarak antarporos **2,45 m** dan jumlah segitiga tetap **5.980**.

Saat berbelok, roda belakang membantu dengan sudut yang lebih kecil dan arah berlawanan terhadap roda depan. Sudut maksimum yang terlihat di demo **24,38° depan** dan **12,77° belakang**. Keempat roda mengikuti panjang lintasan masing-masing. Semua 235 pose lolos pemeriksaan perpotongan ban terhadap sasis dan spakbor di lintasan datar. Putaran saat maju, berhenti, dan mundur serta tiga strip tim di laras dicek di file yang dibuka ulang.

- [Blender skala Light Tank](../../blender-assets/fraksi-1/riot-tank-user-review/riot-tank-f1-skala-light-4ws.blend)
- [Barisan 1:1](../../blender-assets/fraksi-1/riot-tank-user-review/riot-tank-f1-barisan-light.png) dan [pose belok](../../blender-assets/fraksi-1/riot-tank-user-review/riot-tank-f1-belok-4ws.png)
- [Audit skala dan kemudi](../../blender-assets/fraksi-1/riot-tank-user-review/audit-skala-light-4ws.json)

## Skala dan rig roda sebelum revisi

Barisan kamera RTS 55° memakai model Light Tank dan Medium Tank aktif dari Recoil sebagai referensi 1:1. Angka dalam meter, panjang termasuk laras.

| Model | Panjang × lebar × tinggi |
| --- | --- |
| Light Tank | 4,51 × 3,45 × 3,64 |
| Riot Tank, skala asli | 8,52 × 4,34 × 4,45 |
| Riot Tank, usulan 80% | 6,82 × 3,47 × 3,56 |
| Medium Tank | 7,90 × 4,28 × 4,27 |

Demo memakai skala asli. Kedua roda depan berbelok dengan sudut roda dalam maksimum **20,39°**. Keempat roda berputar menurut radius dan panjang lintasan masing-masing. Demo 235 frame pada 24 fps berisi maju lurus, belok kiri, belok kanan, berhenti, dan mundur.

Semua 235 pose diperiksa terhadap sasis dan spakbor tanpa perpotongan. Pemeriksaan pada file yang dibuka ulang mengonfirmasi arah putaran ketika maju dan mundur, perbedaan sudut kemudi kiri-kanan, dan posisi tetap saat berhenti. Jumlah segitiga Riot tetap 5.980. Uji ini dilakukan di Blender pada lintasan datar. Suspensi dan kemudi runtime belum dibuat.

- [Blender rig dan barisan](../../blender-assets/fraksi-1/riot-tank-user-review/riot-tank-f1-rig-roda.blend)
- [Render barisan 1:1](../../blender-assets/fraksi-1/riot-tank-user-review/riot-tank-f1-barisan-skala.png) dan [pose belok](../../blender-assets/fraksi-1/riot-tank-user-review/riot-tank-f1-belok.png)
- [Audit rig](../../blender-assets/fraksi-1/riot-tank-user-review/audit-rig-roda.json) dan [skrip pembuat](../../blender-assets/fraksi-1/riot-tank-user-review/buat_rig_roda.py)

## File tahap ban dan strip

- [Blender](../../blender-assets/fraksi-1/riot-tank-user-review/riot-tank-f1-ban-militer-strip-tim.blend)
- [Render RTS](../../blender-assets/fraksi-1/riot-tank-user-review/riot-tank-f1-rts-strip-tim.png), [render dekat strip laras](../../blender-assets/fraksi-1/riot-tank-user-review/riot-tank-f1-detail-strip-tim.png), dan [render dekat ban](../../blender-assets/fraksi-1/riot-tank-user-review/riot-tank-f1-detail-ban.png)
- [Audit ukuran, pivot, dan segitiga](../../blender-assets/fraksi-1/riot-tank-user-review/ukuran.json)
