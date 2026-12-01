# Substation Fraksi 2

**27 November 2026 — bangkai disetujui lewat arahan lanjut. Substation masuk batch Fraksi 2.** Gardu memakai tiga isolator keramik di atas trafo, palang tembaga, sirip pendingin di kedua sisi, dan satu lampu status teal. Panel warna tim ada di atap dan kedua pagar samping. Model berasal dari [blockout bangunan Fraksi 2](bangunan-fraksi-2.md).

## Bangkai

Atap dan badan trafo jebol di bagian tengah. Palang tembaga terbelah, satu isolator miring, satu tersisa sebagai pangkal, dan satu jatuh ke fondasi. Pintu servis penyok dan puing tersebar di sekitar trafo. Lampu padam dan panel warna tim dilepas.

`fx2_gardu_bangkai` berisi satu mesh statis dengan **908 segitiga** (24,86% dari 3.652 segitiga model hidup). Ukuran **7,55 × 7,43 × 5,012 m** (X × Y × Z) muat di usulan tapak 8 × 8 m. Pivot ada di tengah dasar, depan +Y, skala 1. Atlas PBR 1024² memiliki tujuh PNG, termasuk height grayscale 16-bit, tersimpan di `tekstur-bangkai-substation-f2/` dan di dalam `.blend`. UV lulus audit tumpang tindih.

`substation-f2-bangkai.blend` (64.473.811 byte) membuka perbandingan 1:1. Render [RTS](../../blender-assets/fraksi-2/bangunan-f2/substation-f2/substation-f2-bangkai-rts.png) dan [tampak dekat](../../blender-assets/fraksi-2/bangunan-f2/substation-f2/substation-f2-bangkai-dekat.png) sudah diperiksa. Setelah file dibuka ulang, pivot, geometri, dan 16 PNG terkemas dari kedua model cocok. Gosongnya tampak berbutir saat dilihat dekat.

Jalankan `buat_bangkai_substation_f2.py` dalam Blender dengan `substation-f2-tekstur.blend` sebagai sumber dan `substation-f2-detail.blend` di folder yang sama. `substation-f2-bangkai-report.json` memuat hasil audit dan waktu render. Sebanyak 27 file disalin ke `.cache/kandidat/fraksi-2/batch-recoil/substation-f2/` dan cocok dengan sumber lewat SHA-256. Salinan `.blend` dibuka ulang dan kedua model serta 16 PNG terkemas cocok. Ekspor dijadwalkan bersama [batch Fraksi 2](batch-aset-fraksi-2.md).

## UV dan bake

Substation memakai satu atlas PBR **2048 × 2048** berisi base color, normal, ORM, emissive, mask tim, dan height grayscale 16-bit. AO, roughness, serta metallic juga tersedia sebagai PNG terpisah. Ketiga kanal ORM dicocokkan dengan peta sumber. Lampu status memakai kekuatan emisi 2,1.

Proyeksi awal membuat UV pegangan pintu servis bertumpuk. Dua puluh bidang pegangan dipetakan ke pulau UV tersendiri lalu atlas dikemas ulang. Audit akhir mencatat 2.407.648 piksel terpakai tanpa tumpang tindih, padding 8 piksel, dan margin bake 6 piksel. Posisi, normal, pivot, dan **3.652 segitiga** cocok dengan mesh game. Kesembilan PNG yang terkemas dicocokkan dengan berkas mentah di `tekstur-substation-f2/` setelah file dibuka ulang di Blender.

`substation-f2-tekstur.blend` (58.718.428 byte) membuka tampak dekat. Render RTS [biru](../../blender-assets/fraksi-2/bangunan-f2/substation-f2/substation-f2-tekstur-rts-biru.png), [merah](../../blender-assets/fraksi-2/bangunan-f2/substation-f2/substation-f2-tekstur-rts-merah.png), dan [kuning](../../blender-assets/fraksi-2/bangunan-f2/substation-f2/substation-f2-tekstur-rts-kuning.png) sudah diperiksa. Camo, panel tim, dan lampu terbaca dari atas. Marka servis dan butiran permukaan paling terlihat pada [render dekat](../../blender-assets/fraksi-2/bangunan-f2/substation-f2/substation-f2-tekstur-dekat.png). Penilaian tahap ini dilakukan di Blender.

Jalankan `bake_substation_f2.py` dalam Blender dengan `substation-f2-mesh-game.blend` sebagai sumber dan `substation-f2-detail.blend` di folder yang sama. `substation-f2-tekstur-report.json` mencatat audit dan waktu bake. Tahap berikut setelah penilaian adalah membuat bangkai.

## Mesh game

70 mesh digabung menjadi satu mesh statis di bawah root `fx2_gardu`. Geometri berjumlah **3.652 segitiga** dengan dimensi **7,55 × 7,43 × 5,21 m**. Posisi vertex, normal sudut, triangulasi, dan penempatan material cocok dengan model detail. Galat posisi dan normal bernilai nol. Pivot mesh dan root berada di dasar. Sepuluh slot material menjaga camo, warna tim, dan lampu teal pada tahap ini.

`substation-f2-mesh-game.blend` (45.442.067 byte) membuka tampak dekat. Render RTS [biru](../../blender-assets/fraksi-2/bangunan-f2/substation-f2/substation-f2-mesh-game-rts-biru.png), [merah](../../blender-assets/fraksi-2/bangunan-f2/substation-f2/substation-f2-mesh-game-rts-merah.png), dan [kuning](../../blender-assets/fraksi-2/bangunan-f2/substation-f2/substation-f2-mesh-game-rts-kuning.png) memperlihatkan warna tim di atap dan pagar. Perbandingan [render dekat](../../blender-assets/fraksi-2/bangunan-f2/substation-f2/substation-f2-mesh-game-dekat.png) dengan model detail menghasilkan rata-rata selisih kurang dari 0,001 pada setiap kanal RGB (skala 0–255).

Jalankan `mesh_game_substation_f2.py` dalam Blender dengan `substation-f2-detail.blend` sebagai sumber. `substation-f2-mesh-game-report.json` memuat data verifikasi. Material masih prosedural. Tahap berikut setelah penilaian adalah UV dan bake PBR.

## Detail

Bagian depan mendapat panel servis berengsel, marka kuning-hitam, dan kisi ventilasi. Sambungan isolator mendapat baut, selongsong terminal, dan klem pada palang tembaga. Rel pengikat menghubungkan sirip pendingin di kedua sisi. Sepasang konduit turun dari belakang trafo ke fondasi.

Dimensi **7,55 × 7,43 × 5,21 m** dan pivot dasar diverifikasi di Blender. Detail menambah 1.668 segitiga sehingga jumlahnya **3.652 segitiga dalam 70 mesh**. Tiga panel warna tim dan satu lampu status sudah dicek ulang. Render [barisan RTS](../../blender-assets/fraksi-2/bangunan-f2/substation-f2/substation-f2-detail-rts.png), [dekat](../../blender-assets/fraksi-2/bangunan-f2/substation-f2/substation-f2-detail-dekat.png), dan [belakang](../../blender-assets/fraksi-2/bangunan-f2/substation-f2/substation-f2-detail-belakang.png) tersedia. Baut isolator dan klem paling terbaca dari dekat. Material masih prosedural.

`substation-f2-detail.blend` (45.407.015 byte) membuka tampak dekat. Jalankan `detail_substation_f2.py` pada `substation-f2-blockout-review.blend` untuk membuat ulang. Data audit dan waktu render tersimpan di `substation-f2-detail-report.json`. Tahap berikut setelah penilaian adalah mesh game statis.

## Blockout

| Ukuran (X × Y × Z) | Tapak usulan | Pivot | Segitiga |
| --- | --- | --- | ---: |
| 7,55 × 7,43 × 5,21 m | 8 × 8 m | (0, 0, 0) m | 1.984 |

Root `fx2_gardu` berada di tengah dasar. Depan Blender +Y, 1 unit = 1 m. Jumlah segitiga dihitung dari 52 mesh evaluasi. Barisan skala 1:1 memakai HQ dan Relay final serta Robot Infanteri. Kamera RTS menunduk 54,53°. Pembukaan ulang memverifikasi keempat model berskala 1 dan beralas di Z=0.

`substation-f2-blockout-review.blend` (45.391.914 byte) membuka barisan di Blender. Render [barisan RTS](../../blender-assets/fraksi-2/bangunan-f2/substation-f2/substation-f2-blockout-rts.png) dan [tampak dekat](../../blender-assets/fraksi-2/bangunan-f2/substation-f2/substation-f2-blockout-dekat.png) tersedia. Jalankan `buat_review_substation_f2.py` pada `bangunan-fraksi-2-lengkap.blend` untuk membuat ulang. `substation-f2-blockout-report.json` mencatat ukuran dan waktu render.

Tahap ini dipakai untuk mengunci bentuk trafo, susunan isolator, dan skala.
