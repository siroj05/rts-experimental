# Depot Fraksi 2

**26 November 2026 — bangkai disetujui lewat arahan lanjut. Depot masuk batch Fraksi 2.** Depot memakai tiga bay beratap di belakang dan pelataran terbuka di depan. Peti ditempatkan di kiri dan kanan jalur tengah. Warna tim ada pada panel atap dan pagar. Konsep berangkat dari [blockout bangunan Fraksi 2](bangunan-fraksi-2.md).

## Bangkai

Atap tengah jebol, atap samping amblas, penyangga bengkok, dan tutup peti terlepas. Lima bongkah puing dan satu potong rangka jatuh di pelataran. Cat kamuflase masih terlihat samar pada bagian atap yang tersisa. Lampu padam dan panel warna tim dilepas.

`fx2_gudang_bangkai` berisi satu mesh statis dengan **716 segitiga** (24,79% model hidup), berukuran **14,69 × 15,37 × 4,65 m** (X × Y × Z). Pivot di tengah dasar, depan +Y, skala 1. Model muat di usulan tapak 16 × 16 m. Material memakai atlas PBR 1024² dengan tujuh PNG di `tekstur-bangkai-depot-f2/` dan di dalam `.blend`. Height grayscale 16-bit disimpan sebagai sumber relief. UV lulus pemeriksaan tumpang tindih.

`depot-f2-bangkai.blend` (65.459.290 byte) membuka perbandingan model hidup dan bangkai 1:1 di Blender. Render [RTS](../../blender-assets/fraksi-2/bangunan-f2/depot-f2/depot-f2-bangkai-rts.png) dan [tampak dekat](../../blender-assets/fraksi-2/bangunan-f2/depot-f2/depot-f2-bangkai-dekat.png) tersedia. Pembukaan ulang memverifikasi pivot, geometri, material bangkai tanpa emisi atau mask tim, dan tujuh PNG terkemas. Geometri model hidup diperiksa terhadap sumber. Saat dilihat dekat, puing masih terlihat sebagai bongkah sederhana dan butiran gosong tampak kasar. Pengujian tahap ini dilakukan di Blender.

Jalankan `buat_bangkai_depot_f2.py` di Blender dengan `depot-f2-tekstur.blend` sebagai sumber dan `depot-f2-detail.blend` di folder Depot. `depot-f2-bangkai-report.json` menyimpan hasil audit. Sebanyak 27 file Depot disalin ke `.cache/kandidat/fraksi-2/batch-recoil/depot-f2/` dan dicocokkan lewat SHA-256. Salinan `.blend` dibuka ulang dan kedua model serta 16 PNG terkemas lulus cek. Ekspor menunggu [batch Fraksi 2](batch-aset-fraksi-2.md).

## UV dan bake

Depot memakai satu atlas PBR 2048 × 2048 untuk satu mesh dengan 2.888 segitiga. Sembilan PNG tersimpan di dalam .blend dan sebagai berkas terpisah di folder `tekstur-depot-f2`. Isinya base color, normal, ORM, emissive, mask tim, height grayscale 16-bit, serta salinan AO, roughness, dan metallic. Slot ORM memakai R untuk AO, G untuk roughness, dan B untuk metallic. Normal dibuat dari height. Height disimpan sebagai sumber relief.

Audit UV mencatat 2.502.358 piksel terpakai, tanpa tumpang tindih, dengan padding 8 piksel dan margin bake 6 piksel. Setelah file dibuka ulang di Blender, kesembilan PNG di dalam .blend cocok dengan file terpisah. Posisi, pivot, normal geometri, dan triangulasi cocok dengan sumber. Uji 15 sinar akses dan 15 sampel ramp lulus.

`depot-f2-tekstur.blend` (59.622.946 byte) membuka tampak halaman. Empat render memakai awalan depot-f2-tekstur- untuk tampak RTS biru, merah, kuning, dan halaman. Camo dan panel tim terbaca di kamera RTS. Lampu teal lebih mudah terlihat dari tampak halaman. Jalankan `bake_depot_f2.py` di Blender dengan `depot-f2-mesh-game.blend` sebagai sumber. `depot-f2-tekstur-report.json` menyimpan angka audit dan waktu bake. Penilaian tahap ini dilakukan di Blender.

## Mesh game

64 mesh digabung menjadi satu mesh statis di bawah root `fx2_gudang`. Posisi vertex, normal, triangulasi, dan penempatan material diperiksa terhadap sumber. Jumlahnya **2.888 segitiga** dan ukurannya **14,69 × 15,37 × 4,77 m**. Semua 15 sinar jalur dan 15 sampel tinggi ramp lolos sesudah penggabungan.

`depot-f2-mesh-game.blend` membuka tampak halaman. Render RTS biru, merah, kuning dan render halaman memakai awalan `depot-f2-mesh-game-`. `depot-f2-mesh-game-report.json` memuat hasil audit. Jalankan `mesh_game_depot_f2.py` pada `depot-f2-detail.blend` untuk menghasilkan ulang. Material prosedural dipakai untuk penilaian. Tahap berikutnya UV dan bake PBR.

## Detail

Jalur tengah memakai ramp selebar 3,78 m dan sepanjang 2,04 m. Ramp naik 26 cm dengan kemiringan 7,26°. Marka putus-putus mengikuti bidang miring dan bertemu dengan marka yang sudah ada di pelataran. Ketiga bay mendapat bingkai baja dan pegangan. Empat peti mendapat gesper dan label kecil. Pengikat atap, ventilasi belakang, serta pelindung pagar mempertahankan siluet depot.

Depot kini berukuran **14,69 × 15,37 × 4,77 m** dan memiliki **2.888 segitiga**. Ramp termasuk dalam usulan tapak 16 × 16 m. Sebanyak 15 sinar horizontal bebas di jalur tengah. Sebanyak 15 pengukuran vertikal cocok dengan profil ramp dalam toleransi 1 mm. Ketiga pintu tetap statis. Material masih prosedural dan geometri jalur baru diuji di Blender.

`depot-f2-detail.blend` membuka tampak halaman. Empat render memakai awalan `depot-f2-detail-` untuk sudut halaman, barisan RTS, atas, dan belakang. Berkas berukuran 45.713.900 byte. Jalankan `detail_depot_f2.py` pada `depot-f2-blockout-review.blend` untuk menghasilkan ulang. `depot-f2-detail-report.json` memuat hasil pengukuran.

## Blockout

| Parameter | Hasil |
| --- | --- |
| Lebar × panjang × tinggi | 14,69 × 14,90 × 4,77 m |
| Tapak usulan | 16 × 16 m |
| Tinggi pelataran | 0,26 m |
| Pivot dan arah | (0, 0, 0) m, depan Blender +Y |
| Geometri | 2.284 segitiga |

Barisan 1:1 memakai Inti Komando dan Pabrik Kendaraan final. Robot Infanteri dan Robot Roket memperlihatkan skala pelataran. Di jalur tengah, 15 sinar bebas pada area uji 3,70 m × 7,30 m di atas lantai. Tinggi lantai dikonfirmasi dengan tiga sinar vertikal. Tepi pelataran pada tahap blockout setinggi 26 cm. Uji ini mengukur geometri Blender.

Sumber dan render ada di `../blender-assets/fraksi-2/bangunan-f2/depot-f2/` dari akar repo. `depot-f2-blockout-review.blend` membuka barisan 1:1 dan memuat scene halaman serta tampak atas. Render memakai awalan `depot-f2-blockout-`. Jalankan `buat_review_depot_f2.py` pada `bangunan-fraksi-2-lengkap.blend` untuk membuat ulang. Laporan ukuran dan uji ada di `depot-f2-blockout-report.json`.
