# Pabrik Kendaraan Fraksi 2

**26 November 2026 — Bangkai disetujui. Model hidup dan bangkai masuk [batch Fraksi 2](batch-aset-fraksi-2.md).** Hanggar rendah dengan satu bentang atap, ventilasi besar, dan garasi yang menghadap ke depan. Strip warna tim ada di kedua sisi atap dan satu panel di tengah. Geometri dan kamuflase prosedural berasal dari [blockout bangunan Fraksi 2](bangunan-fraksi-2.md).

## Bangkai

Atap bentang tunggal jebol di tengah, rumah ventilasi miring, tudung depan turun, dan dua bilah pintu roboh ke ramp. Pelat dan dinding yang dipertahankan memakai warna dasar pabrik hidup sebagai sumber untuk tekstur gosong. Lampu dan panel identitas tim dilepas.

| Parameter | Bangkai |
| --- | --- |
| Lebar × panjang × tinggi | 15,630 × 15,640 × 6,515 m |
| Segitiga | 682, atau 23,52% dari model hidup |
| Bagian | Satu mesh statis, root `fx2_pabrik_kendaraan_bangkai` |
| Pivot dan arah | (0, 0, 0) m, depan Blender +Y |
| Atlas | PBR 1024², nol piksel UV tumpang tindih, height 16-bit |

`pabrik-kendaraan-f2-bangkai.blend` membuka perbandingan 1:1. Render RTS, dekat, dan belakang memakai awalan `pabrik-kendaraan-f2-bangkai-`. Detail puing dan sisa camo paling jelas dari dekat. Tujuh PNG mentah tersimpan di `tekstur-bangkai-pabrik-kendaraan-f2/`. Jalankan `buat_bangkai_pabrik_kendaraan_f2.py` pada model hidup `pabrik-kendaraan-f2-tekstur.blend`. Skrip memakai sumber bernama dari tahap detail dan UV model hidup. `pabrik-kendaraan-f2-bangkai-report.json` mencatat ukuran, cakupan UV, dan hitungan segitiga. Salinan batch menyertakan atlas hidup, atlas bangkai, render, serta laporan rig. Ekspor dan uji Recoil dijadwalkan bersama batch.

## UV dan bake PBR

Badan, 15 bilah pintu, dan lampu produksi memakai satu atlas 2048². Atlas memuat base color camo, normal tangent +Y, ORM, emisi, dan mask tim. Detail permukaan beton dan baja dibentuk dari height map grayscale linear 16-bit. PNG AO, roughness, dan metallic mentah cocok per piksel dengan kanal ORM. Semua tekstur berasal dari material prosedural buatan sendiri di Blender.

Audit UV mencatat 2.066.656 piksel tercakup tanpa piksel tumpang tindih. Densitas rata-rata 32,99 texel per meter, margin kemasan 8 piksel, dan perluasan bake 6 piksel. Posisi, normal, triangulasi, dan transform tetap cocok di 79 pose. Intensitas lampu cocok di sembilan sampel termasuk subframe. Uji sinar garasi dan 21 cek benturan Heavy Tank diulang setelah bake. Jumlahnya tetap 17 mesh dan 2.900 segitiga.

`pabrik-kendaraan-f2-tekstur.blend` berukuran 55.296.860 byte dan membuka demo produksi. Kesembilan PNG terkemas cocok dengan berkas di `tekstur-pabrik-kendaraan-f2/`. Enam render memakai awalan `pabrik-kendaraan-f2-tekstur-`. `pabrik-kendaraan-f2-tekstur-report.json` menyimpan data audit dan waktu bake. Jalankan `bake_pabrik_kendaraan_f2.py` pada `pabrik-kendaraan-f2-mesh-game.blend` untuk mengulang. Pengujian material dan lampu di Recoil dijadwalkan saat ekspor batch.

## Mesh game

81 mesh digabung menjadi 17 mesh. Badan memiliki **2.516 segitiga**, bilah `pintu_00` 36, bilah `pintu_01` hingga `pintu_14` masing-masing 24, dan `nyala_produksi` 12. Total **2.900 segitiga**. Kontrol `pintu_poros` tetap menjadi induk 15 bilah.

Matriks kontrol, intensitas lampu, dan batas model cocok di 79 pose termasuk dua subframe. Galat maksimum posisi vertex 0,000000674 m dan galat normal 0. Bilah bebas benturan di pose yang diuji. Uji ulang garasi mencatat 35 sinar bebas pada setiap pose buka penuh dan 25 sinar terhalang pada setiap pose tertutup. Heavy Tank lolos uji benturan di 21 frame dari dalam sampai luar garasi.

`pabrik-kendaraan-f2-mesh-game.blend` membuka demo produksi. Render tiga warna tim dan Heavy Tank keluar memakai awalan `pabrik-kendaraan-f2-mesh-game-`. `pabrik-kendaraan-f2-mesh-game-report.json` memuat hitungan per bagian dan daftar frame uji. Jalankan `mesh_game_pabrik_kendaraan_f2.py` pada `pabrik-kendaraan-f2-detail-rig.blend` untuk membuat ulang.

## Detail dan rig

Bingkai portal baja, marka, panel servis, kisi depan dan belakang, serta pengikat atap ditambahkan. Ruang di bawah atap menampung pintu saat terbuka. Lampu produksi teal memiliki kontrol `nyala_produksi`. Geometri menjadi **2.900 segitiga** dengan ukuran luar tetap.

Pintu mempunyai 15 bilah dengan kontrol `pintu_00` sampai `pintu_14` di bawah `pintu_poros`. Rel berbelok ke dalam pada Z = 4,16 m dengan radius 0,55 m. Bilah terendah berada di Z = 4,652 m saat terbuka penuh. Uji BVH di 74 frame bebas perpotongan antara bilah dan bangunan. Saat terbuka, 35 uji sinar dari mulut garasi berhasil mencapai ruang produksi. Mesh Heavy Tank pada pose netral diuji sepanjang jalur di 21 frame dan bebas benturan dengan hanggar.

`pabrik-kendaraan-f2-detail-rig.blend` membuka scene `Pabrik Kendaraan | Demo produksi`. Pada 24 fps, pintu terbuka penuh di frame 50, tank bergerak di frame 53–153, lalu pintu menutup di frame 164–213. Heavy Tank memakai pose netral sebagai pembanding jarak bebas. Render tutup, setengah, buka, dan RTS memakai awalan `pabrik-kendaraan-f2-rig-`. Jalankan `detail_rig_pabrik_kendaraan_f2.py` pada `pabrik-kendaraan-f2-blockout-review.blend` untuk menghasilkan ulang. Model memakai material prosedural pada tahap ini.

## Blockout dan skala

| Parameter | Hasil |
| --- | --- |
| Lebar × panjang × tinggi | 15,630 × 15,685 × 7,370 m |
| Tapak usulan | 16 × 16 m |
| Pivot dan arah | (0, 0, 0) m, depan Blender +Y |
| Bukaan garasi | 6,48 × 4,61 m |
| Ambang XYZ | (0, 6,90, 0,02) m |
| Geometri | 1.936 segitiga |

Barisan 1:1 memakai HQ dan Pabrik Robot final, serta Heavy Tank untuk cek garasi. Dengan Heavy Tank dipusatkan pada pose netral, sisa ruang geometris sekitar 32 cm per sisi dan 1,07 m di atas. Pada tahap blockout 18 sinar melewati mulut garasi sampai sebelum daun pintu statis.

File penilaian tersedia di `../blender-assets/fraksi-2/bangunan-f2/pabrik-kendaraan-f2/` dari akar repo. `pabrik-kendaraan-f2-blockout-review.blend` membuka scene `Pabrik Kendaraan | Barisan RTS 1-1`, dengan scene bukaan dan tampak atas untuk cek geometri. Render memakai awalan `pabrik-kendaraan-f2-blockout-`. Jalankan `buat_review_pabrik_kendaraan_f2.py` pada `bangunan-fraksi-2-lengkap.blend` untuk membuat ulang. `pabrik-kendaraan-f2-blockout-report.json` menyimpan ukuran dan hasil uji.
