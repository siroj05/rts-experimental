# Radar Fraksi 2

**28 November 2026.** Kandidat Blender tahap blockout untuk penilaian bentuk dan skala. Desain orisinal memakai dua panel sensor mendatar pada satu kepala putar, badan baja tertutup dengan dua penyangga, fondasi beton berchamfer, dan panel servis di depan. Kamuflase prosedural memakai palet piksel Fraksi 2. Warna tim ada di atas kedua panel sensor dan di depan fondasi. Sinyal daya teal ada di pintu servis.

| Bagian | Segitiga |
| --- | ---: |
| `badan` | 396 |
| `parabola` | 218 |
| **Total** | **614** |

Dimensi **7,10 × 6,66 × 6,63 m** (X × Y × Z). Model dan lingkar sapu kepala berdiameter **6,58 m** muat di tapak **8 × 8 m**. Pivot seluruh model di tengah dasar dengan Z=0 dan depan +Y. Rotasi kepala disiapkan pada sumbu Z Blender, lewat Empty `parabola` di **(0, 0, 4,837) m**. Nama bagian mengikuti skrip Radar lama. Geometri rotor berada 12 mm di atas permukaan tertinggi rumah bantalan, sehingga sapuan penuh bebas dari badan pada bentuk blockout.

Barisan 1:1 menampilkan **Radar Fraksi 1 di kiri, Radar Fraksi 2 di tengah, dan Relay Fraksi 2 di kanan**. Radar Fraksi 1 diambil dari GLB aktif dan dikembalikan dari 8 elmo per meter untuk penilaian. Tingginya 9,74 m. Relay diambil dari sumber Blender yang sudah disetujui. Model kandidat dan material prosedural dibuat dengan aset internal. Kisi belakang masih berupa panel bentuk dasar. Putaran kepala, detail, atlas, dan bangkai menjadi tahap setelah bentuk disetujui.

[File Blender](../../blender-assets/fraksi-2/bangunan-f2/radar-f2/radar-f2-blockout.blend) · [Barisan](../../blender-assets/fraksi-2/bangunan-f2/radar-f2/radar-f2-blockout-barisan.png) · [Render RTS](../../blender-assets/fraksi-2/bangunan-f2/radar-f2/radar-f2-blockout-rts.png) · [Tampak dekat](../../blender-assets/fraksi-2/bangunan-f2/radar-f2/radar-f2-blockout-dekat.png) · [Laporan pengukuran](../../blender-assets/fraksi-2/bangunan-f2/radar-f2/laporan-blockout.json)

## Detail dan putaran untuk penilaian

Bentuk dan skala blockout disetujui user. Pintu servis mendapat engsel dan gagang, penyangga mendapat baut jangkar, rumah mesin mendapat kisi belakang, dan kepala sensor mendapat pelat belakang, sirip, dan sekrup. Panel depan tetap terang dan strip tim tetap di tempat semula.

Total **1.530 segitiga**, terdiri dari 868 pada badan dan 662 pada kepala sensor. Ukuran **7,10 × 6,66 × 6,63 m** dan pivot putar **(0, 0, 4,837) m** sama dengan blockout. Celah vertikal minimum di atas bantalan 12 mm. Diameter sapuan penuh tetap 6,58 m.

Demo **145 frame pada 24 fps**. Kepala mulai berputar dari diam, mencapai **90°/detik**, lalu melambat sesudah lampu daya padam pada frame 97. Kepala berhenti di frame 109 setelah satu putaran. Audit buka ulang memeriksa putaran dan emisi pada semua 145 frame, serta matriks badan yang tetap. Klik ▶ di Timeline untuk memutar demo. Material masih prosedural. Tahap berikutnya penggabungan mesh per bagian.

[File demo Blender](../../blender-assets/fraksi-2/bangunan-f2/radar-f2/radar-f2-detail-rig.blend) · [Render RTS](../../blender-assets/fraksi-2/bangunan-f2/radar-f2/radar-f2-detail-rts.png) · [Detail depan](../../blender-assets/fraksi-2/bangunan-f2/radar-f2/radar-f2-detail-dekat.png) · [Detail belakang](../../blender-assets/fraksi-2/bangunan-f2/radar-f2/radar-f2-detail-belakang.png) · [Laporan audit](../../blender-assets/fraksi-2/bangunan-f2/radar-f2/laporan-detail-rig.json)

## Mesh game untuk penilaian

**97 mesh digabung menjadi dua bagian** dengan total tetap 1.530 segitiga. `fx2_radar_badan` berisi 868 segitiga dan `fx2_radar_parabola` berisi 662 segitiga. Transform lokal mesh identitas. Ukuran, pivot, dan tapak sama dengan tahap detail. Warna tim, camo, dan lampu menggunakan material prosedural Blender.

Penggabungan memakai salinan dari sesi aktif `acuan-detail-rig-dari-sesi.blend`. Perbandingan posisi verteks, normal, dan slot material di 10 pose cocok sebelum dan sesudah penggabungan. File dibuka ulang untuk memeriksa hash kedua mesh di 10 pose, serta putaran dan lampu pada semua 145 frame. File berukuran 7.229.824 byte. UV atlas dan bake PBR menjadi tahap berikutnya.

[File Blender](../../blender-assets/fraksi-2/bangunan-f2/radar-f2/radar-f2-mesh-game.blend) · [Render RTS aktif](../../blender-assets/fraksi-2/bangunan-f2/radar-f2/radar-f2-mesh-rts.png) · [Render daya mati](../../blender-assets/fraksi-2/bangunan-f2/radar-f2/radar-f2-mesh-daya-mati.png) · [Laporan audit](../../blender-assets/fraksi-2/bangunan-f2/radar-f2/laporan-mesh-game.json)

## UV dan bake PBR untuk penilaian

Badan dan kepala sensor berbagi satu atlas **2048²**. Sembilan PNG terkemas di file Blender dan tersimpan mentah di `tekstur-radar-f2/`. Petanya mencakup base color, normal, ORM, emisi, mask tim, AO, roughness, metallic, dan height grayscale **16-bit**. Peta normal menyimpan relief mikro permukaan. Pada sudut RTS, reliefnya halus dan lebih mudah dilihat di render dekat.

Audit UV mencatat **0 piksel tumpang tindih**, cakupan 2.900.912 piksel (69,16%), 93,89 texel/m, jarak antarpulau 5 piksel, dan margin bake 4 piksel. Kanal ORM cocok dengan AO, roughness, dan metallic. Mask tim dan emisi terpisah. Tiga warna tim dirender pada panel atas dan strip dasar.

File dibuka ulang untuk mencocokkan sembilan PNG terkemas, geometri di 10 pose, serta putaran dan lampu pada 145 frame. Base color lampu menyimpan warna lensa saat daya mati. Material Blender memakai `parabola["daya_demo"]` untuk mengaktifkan atau memadamkan emisi saat demo. Perilaku daya saat integrasi Recoil harus memakai status daya dari game.

Model tetap **2 mesh, 1.530 segitiga**, dan ukurannya tetap **7,10 × 6,66 × 6,63 m**. File berukuran 19.881.820 byte. Tahap berikut setelah penilaian adalah bangkai.

[File Blender](../../blender-assets/fraksi-2/bangunan-f2/radar-f2/radar-f2-tekstur.blend) · [Tiga warna tim](../../blender-assets/fraksi-2/bangunan-f2/radar-f2/radar-f2-bake-warna-tim.jpg) · [Daya aktif](../../blender-assets/fraksi-2/bangunan-f2/radar-f2/radar-f2-bake-daya-aktif.png) · [Daya mati](../../blender-assets/fraksi-2/bangunan-f2/radar-f2/radar-f2-bake-daya-mati.png) · [Laporan audit](../../blender-assets/fraksi-2/bangunan-f2/radar-f2/laporan-bake.json)

## Bangkai untuk penilaian

Panel kanan terlepas ke depan fondasi. Panel kiri bengkok dan masih menempel pada dudukan putar yang miring. Atap menara terbuka, pintu servis penyok, dan enam pecahan tersebar di fondasi. Jelaga menutupi sebagian camo.

Bangkai memakai **1 mesh statis, 670 segitiga**, dengan ukuran **7,10 × 6,66 × 5,68 m**. Dasar Z=0, pivot di tengah dan depan +Y. Semua geometri muat di tapak **8 × 8 m**. Angka ini **43,79%** dari model hidup. Target umum 25% setara 383 segitiga pada Radar, sedangkan aturan aset game berlaku mulai 600 segitiga.

Atlas khusus bangkai **1024²** dengan tujuh PNG, termasuk height 16-bit. File mentah ada di `tekstur-bangkai-radar-f2/`. Model tanpa animasi, emisi, atau mask tim. Audit buka ulang memeriksa UV, tujuh PNG terkemas, serta 10 pose mesh dan seluruh 145 frame animasi model hidup. File Blender berukuran 24.609.845 byte.

File membuka perbandingan 1:1, model hidup di kiri dan bangkai di kanan. Scene produksi hidup `Radar F2 | Bake PBR` memakai root `fx2_radar`. Scene bangkai `Radar F2 | Bangkai` memakai root `fx2_radar_bangkai`. Keduanya memakai kunci `radar_f2`.

[File Blender](../../blender-assets/fraksi-2/bangunan-f2/radar-f2/radar-f2-bangkai.blend) · [Barisan 1:1](../../blender-assets/fraksi-2/bangunan-f2/radar-f2/radar-f2-bangkai-barisan.png) · [Tampak dekat](../../blender-assets/fraksi-2/bangunan-f2/radar-f2/radar-f2-bangkai-dekat.png) · [Laporan audit](../../blender-assets/fraksi-2/bangunan-f2/radar-f2/laporan-bangkai.json)

## Serah terima ke Claude

**28 November 2026.** Arahan “lanjut” setelah penilaian bangkai dipakai untuk menyelesaikan serah terima. Pekerjaan Blender selesai. Ekspor final dan integrasi Recoil menjadi bagian Claude.

Gunakan `D:\code\GAME DEV\blender-assets\fraksi-2\bangunan-f2\radar-f2\radar-f2-bangkai.blend`. SHA-256 sumber final `08b6c7d76a00d71560b876a42bc57c2627a487ac01d26b78516b9f48014056bd`. [File Blender final](../../blender-assets/fraksi-2/bangunan-f2/radar-f2/radar-f2-bangkai.blend)

| Varian | Scene | Root | Segitiga | Atlas mentah |
| --- | --- | --- | ---: | --- |
| Hidup, frame 1 | `Radar F2 \| Bake PBR` | `fx2_radar` | 1.530 | `tekstur-radar-f2/`, 2048², 9 PNG |
| Bangkai statis | `Radar F2 \| Bangkai` | `fx2_radar_bangkai` | 670 | `tekstur-bangkai-radar-f2/`, 1024², 7 PNG |

- Kunci `radar_f2`, target Recoil `radar-f2.glb` dan `radar-f2-bangkai.glb`. Skala 8 elmo per meter, depan +Y di Blender, pivot utama di tengah dasar. Fondasi 7,10 × 6,66 m dan sapuan kepala 6,58 m masuk tapak 8 × 8 m. Pertahankan tapak statistik Radar yang ada saat menambah padanannya.
- Pertahankan node Recoil `badan` dan `parabola`. Pivot `parabola` di `(0, 0, 4,837) m` dalam koordinat Blender, berputar pada sumbu Z. Skrip `scripts/radar.lua` memakai sumbu Y Recoil, 90°/detik dan percepatan serta perlambatan 180°/detik². Ambil pose netral frame 1. Gunakan putaran runtime dari skrip yang membaca `daya_fraksi1`.
- Atlas hidup memakai mask tim pada panel atas dan strip dasar. Base color sudah menyimpan lensa saat mati dan `emissive.png` menyimpan cahaya saat aktif. Driver `daya_demo` hanya untuk Blender. Emisi `tex2` statis akan tetap terlihat ketika daya putus jika pemuatan hanya mengemas atlas. Agar emisi bisa padam di game, hubungkan pengaktifannya ke status daya, misalnya lewat bagian visual emisi yang dapat disembunyikan. Pertahankan warna lensa mati pada badan.
- Bangkai memakai base, normal, dan ORM tanpa emisi, mask tim, atau bagian bergerak. Semua 16 PNG dari kedua varian tersedia mentah dan juga terkemas dalam sumber.

Untuk integrasi, siapkan `manifest-kandidat.json` dan varian Recoil, tambahkan paket ke `PAKET` di `tools/pasang_fraksi2.py` dan `radar_f2 → radar` di tabel `padanan` di `gamedata/fraksi2.lua`. Gadget daya sudah memakai pemetaan `dasar` saat bangunan selesai. Uji apakah Engineer Tank bisa membangun Radar F2, jangkauan radar bertambah saat tersambung dan kembali nol saat daya terputus, putaran dan lampu mengikuti status yang sama, tiga warna tim terbaca, dan unit hancur berganti ke bangkai. Audit saat serah terima dilakukan di Blender. Uji runtime mengikuti integrasi.
