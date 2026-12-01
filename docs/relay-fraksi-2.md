# Relay Fraksi 2

**26 November 2026 — bangkai disetujui. Relay masuk batch Fraksi 2.** Relay memakai tiang tripod, dua panel antena, dan fondasi segi delapan. Lampu status teal ada di kepala pemancar. Warna tim ada di atas kedua antena dan di pangkal. Sumbernya adalah blockout orisinal dari [barisan bangunan Fraksi 2](bangunan-fraksi-2.md).

## Bangkai

Kepala pemancar roboh ke depan, kaki tripod tertekuk, dan satu panel antena jatuh di samping. Tiang puncak patah, dengan potongannya dan empat bongkah puing di sekitar pangkal. Lampu padam dan panel warna tim dilepas.

`fx2_tiang_relay_bangkai` berisi satu mesh statis dengan **684 segitiga** (31,73% dari 2.156 segitiga model hidup). Ukuran **7,133 × 6,838 × 5,022 m** (X × Y × Z) muat di usulan tapak 8 × 8 m. Pivot di tengah dasar, depan +Y, skala 1. Atlas PBR 1024² memakai tujuh PNG, termasuk height 16-bit, di `tekstur-bangkai-relay-f2/` dan di dalam `.blend`. UV lulus pemeriksaan tumpang tindih.

`relay-f2-bangkai.blend` (57.732.022 byte) membuka perbandingan model hidup dan bangkai 1:1. Pembukaan ulang di Blender memverifikasi pivot, jumlah segitiga, dan tujuh PNG terkemas. Geometri model hidup diperiksa terhadap sumber. Tekstur gosong tampak berbutir dari dekat. Render [RTS](../../blender-assets/fraksi-2/bangunan-f2/relay-f2/relay-f2-bangkai-rts.png) dan [tampak dekat](../../blender-assets/fraksi-2/bangunan-f2/relay-f2/relay-f2-bangkai-dekat.png) tersedia.

Jalankan `buat_bangkai_relay_f2.py` dalam Blender dengan `relay-f2-tekstur.blend` sebagai sumber dan `relay-f2-detail.blend` di folder Relay. `relay-f2-bangkai-report.json` mencatat audit dan waktu render. Sebanyak 27 file disalin ke `.cache/kandidat/fraksi-2/batch-recoil/relay-f2/` dan cocok dengan sumber lewat SHA-256. Salinan `.blend` dibuka ulang, lalu kedua model dan keenam belas PNG terkemas diperiksa. Ekspor menunggu [batch Fraksi 2](batch-aset-fraksi-2.md).

## UV dan bake

Relay memakai satu atlas PBR **2048 × 2048** dengan base color, normal, ORM, emissive, mask tim, dan height grayscale 16-bit. AO, roughness, dan metallic disimpan juga sebagai PNG terpisah. Kanal ORM diperiksa terhadap ketiganya sesuai urutan R, G, dan B. Lampu mempertahankan kekuatan emisi 2,1.

Audit UV mencatat 2.416.053 piksel terpakai tanpa tumpang tindih, dengan padding 8 piksel dan margin bake 6 piksel. Pengecekan geometri cocok dengan sumber, termasuk pivot dan **2.156 segitiga**. Setelah file dibuka ulang, sembilan PNG terkemas cocok dengan file mentah di `tekstur-relay-f2/`.

`relay-f2-tekstur.blend` (52.464.322 byte) membuka tampak dekat. Camo dan lampu teal terlihat di render RTS [biru](../../blender-assets/fraksi-2/bangunan-f2/relay-f2/relay-f2-tekstur-rts-biru.png), [merah](../../blender-assets/fraksi-2/bangunan-f2/relay-f2/relay-f2-tekstur-rts-merah.png), dan [kuning](../../blender-assets/fraksi-2/bangunan-f2/relay-f2/relay-f2-tekstur-rts-kuning.png). Butiran permukaan lebih mudah terlihat pada [render dekat](../../blender-assets/fraksi-2/bangunan-f2/relay-f2/relay-f2-tekstur-dekat.png). Pengujian tahap ini dilakukan di Blender.

Jalankan `bake_relay_f2.py` dalam Blender dengan `relay-f2-mesh-game.blend` sebagai sumber. `relay-f2-tekstur-report.json` memuat angka audit dan waktu bake. Tahap berikut setelah penilaian adalah membuat bangkai.

## Mesh game

Sebanyak 42 mesh digabung menjadi satu mesh statis di bawah `fx2_tiang_relay`. Blender menghitung **2.156 segitiga** dan dimensi **6,578 × 6,578 × 8,61 m**. Pengecekan mencocokkan posisi vertex, normal sudut, triangulasi, dan penempatan material dengan sumber. Galat posisi dan normal bernilai nol. Pivot mesh serta root berada di dasar. Camo memakai koordinat relatif terhadap root. Delapan slot material, tiga panel warna tim, dan satu lampu status terverifikasi setelah pembukaan ulang.

`relay-f2-mesh-game.blend` (39.357.160 byte) membuka tampak dekat. Render [biru](../../blender-assets/fraksi-2/bangunan-f2/relay-f2/relay-f2-mesh-game-rts-biru.png), [merah](../../blender-assets/fraksi-2/bangunan-f2/relay-f2/relay-f2-mesh-game-rts-merah.png), dan [kuning](../../blender-assets/fraksi-2/bangunan-f2/relay-f2/relay-f2-mesh-game-rts-kuning.png) memperlihatkan warna tim dari kamera RTS. Render [dekat](../../blender-assets/fraksi-2/bangunan-f2/relay-f2/relay-f2-mesh-game-dekat.png) juga dibandingkan dengan tahap detail, dengan rata-rata selisih kurang dari 0,001 pada setiap kanal RGB (skala 0–255). Kisi servis dan klip kabel lebih jelas saat zoom dekat.

Jalankan `mesh_game_relay_f2.py` dalam Blender dengan `relay-f2-detail.blend` sebagai sumber. `relay-f2-mesh-game-report.json` menyimpan angka audit. Material saat ini masih prosedural. Tahap berikut setelah penilaian adalah UV dan bake PBR.

## Detail

Umpak mendapat empat pengikat per kaki. Konduit berklip menghubungkan rumah servis dan kepala pemancar. Rumah servis punya kisi, engsel, serta penanda kuning. Dudukan antena mendapat braket, kotak konektor dan flens puncak. Lampu status dan tiga panel tim masih berada di posisi blockout.

Detail menambah 1.140 segitiga sehingga totalnya **2.156 segitiga dalam 42 mesh**. Ukuran **6,578 × 6,578 × 8,61 m** dan pivot di dasar diverifikasi di Blender. `relay-f2-detail.blend` (39.339.172 byte) membuka kamera dekat. Render [barisan RTS](../../blender-assets/fraksi-2/bangunan-f2/relay-f2/relay-f2-detail-rts.png), [tampak dekat](../../blender-assets/fraksi-2/bangunan-f2/relay-f2/relay-f2-detail-dekat.png), dan [belakang](../../blender-assets/fraksi-2/bangunan-f2/relay-f2/relay-f2-detail-belakang.png) sudah diperiksa. Jam render dan angka audit tersedia di `relay-f2-detail-report.json`. Jalankan `detail_relay_f2.py` pada sumber blockout untuk membuat ulang.

Baut, kisi, dan klip lebih terlihat dari dekat. Material masih prosedural. Setelah detail disetujui, lanjut ke mesh game statis.

## Blockout

| Ukuran (X × Y × Z) | Tapak usulan | Pivot | Segitiga |
| --- | --- | --- | ---: |
| 6,578 × 6,578 × 8,61 m | 8 × 8 m | (0, 0, 0) m | 1.016 |

Root `fx2_tiang_relay` berada di dasar, depan Blender +Y, 1 unit = 1 m. Jumlah segitiga dihitung dari 30 mesh evaluasi. Barisan pada skala 1:1 menempatkan Relay bersama HQ final, Robot Infanteri, dan blockout Substation. Sudut kamera RTS 54,53°. Saat file dibuka ulang, keempat model terverifikasi berskala 1 dengan posisi dasar setinggi 0 m.

Sumber penilaian `relay-f2-blockout-review.blend` berukuran 39.343.497 byte. Render [barisan RTS](../../blender-assets/fraksi-2/bangunan-f2/relay-f2/relay-f2-blockout-rts.png) dan [tampak dekat](../../blender-assets/fraksi-2/bangunan-f2/relay-f2/relay-f2-blockout-dekat.png) tersedia. Skrip `buat_review_relay_f2.py` dijalankan pada `bangunan-fraksi-2-lengkap.blend`. `relay-f2-blockout-report.json` mencatat hasil verifikasi.

Panel warna tim terlihat dari atas. Tahap ini dipakai untuk mengunci skala dan siluet sebelum menambah rincian sambungan.
