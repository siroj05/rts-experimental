# Pabrik Robot Fraksi 2

**26 November 2026 — Bangkai disetujui lewat arahan lanjut. Model hidup dan bangkai masuk [batch Fraksi 2](batch-aset-fraksi-2.md).** Pabrik berbadan rendah dengan tiga atap gigi gergaji, dua ventilasi sayap, dan pintu produksi di depan. Panel warna tim ada di atap kedua sayap. Beton dan camo piksel prosedural berasal dari [blockout bangunan Fraksi 2](bangunan-fraksi-2.md).

## Bangkai

Bentang atap tengah ambles dan terbuka. Dua bentang lainnya masih membentuk siluet gigi gergaji. Dua bilah jatuh di lorong, bingkai turun miring, dan puing tersebar di ramp serta sayap. Atap dan pelat yang dipertahankan memakai warna dasar model hidup sebagai input material gosong. Indikator dan panel warna tim dilepas.

| Parameter | Bangkai |
| --- | --- |
| Lebar × panjang × tinggi | 14,70 × 14,86 × 6,51 m |
| Segitiga | 724, atau 23,63% dari model hidup |
| Bagian | Satu mesh statis, root `fx2_pabrik_robot_bangkai` |
| Pivot dan arah | (0, 0, 0) m, depan Blender +Y |
| Atlas | PBR 1024², nol piksel UV tumpang tindih, height 16-bit |

`pabrik-robot-f2-bangkai.blend` membuka perbandingan skala 1:1. Render RTS, dekat, dan belakang memakai awalan `pabrik-robot-f2-bangkai-`. Tujuh PNG mentah tersimpan di `tekstur-bangkai-pabrik-robot-f2/`. Skrip `buat_bangkai_pabrik_robot_f2.py` memakai geometri detail bernama dari tahap rig dan peta warna dari `pabrik-robot-f2-tekstur.blend`. `pabrik-robot-f2-bangkai-report.json` menyimpan hitungan dan ukuran file. Serpihan kecil dan sisa camo paling terbaca dari kamera dekat.

## UV dan bake PBR

Satu atlas 2048² dipakai bersama oleh badan, sembilan bilah pintu, dan dua indikator. Atlas menyimpan base color camo, normal tangent +Y, ORM, emisi, dan mask tim. Relief permukaan diturunkan dari height map grayscale linear 16-bit. Peta AO, roughness, dan metallic mentah juga disimpan. Ketiganya cocok per piksel dengan kanal ORM. Lapisan berasal dari material prosedural orisinal di Blender.

Audit UV mencatat 2.191.221 piksel tercakup, densitas rata-rata 38,72 texel per meter, nol piksel bertumpuk, margin kemasan 8 piksel, dan perluasan bake 6 piksel. Sidik jari posisi, normal, triangulasi, dan transform cocok di 63 pose. Indikator cocok dengan animasi sumber di 8 frame, termasuk transisi. Bukaan dan penutupan diperiksa ulang. Total tetap 12 mesh dan 3.064 segitiga.

`pabrik-robot-f2-tekstur.blend` membuka demo produksi. Sembilan PNG yang dipack telah dicocokkan dengan salinan mentah di `tekstur-pabrik-robot-f2/`. Render kamera RTS memakai biru, merah, dan kuning. Render dekat memperlihatkan pintu tertutup, setengah terbuka, dan kedua robot keluar. Berkas sumber 52.838.081 byte. `pabrik-robot-f2-tekstur-report.json` mencatat ukuran, audit, dan waktu render. Jalankan `bake_pabrik_robot_f2.py` pada `pabrik-robot-f2-mesh-game.blend` untuk menghasilkan ulang. Kurva lampu dan gerak pintu saat ini sudah diuji di Blender. Konversi material dan indikator Recoil menunggu ekspor batch.

## Mesh game

78 mesh digabung menjadi 12 mesh berdasarkan induknya. Badan memiliki **2.812 segitiga**, bilah `pintu_00` 36 segitiga, bilah `pintu_01` hingga `pintu_08` masing-masing 24, dan dua indikator masing-masing 12. Total **3.064 segitiga**. `pintu_gulung` tetap sebagai induk animasi sembilan bilah. Ukuran luar tetap 14,70 × 14,86 × 6,66 m.

Pada 63 pose, termasuk dua subframe, matriks setiap kontrol dan batas model cocok dengan sumber. Galat maksimum posisi vertex 0,000000477 m dan galat normal 0. Sebanyak 45 sinar lewat pada setiap ujung pose terbuka dan 30 sinar mengenai pintu pada setiap ujung pose tertutup. Render dicek dalam tiga warna tim dan saat kedua robot keluar.

`pabrik-robot-f2-mesh-game.blend` membuka demo produksi. Tiga render RTS dan render demo memakai awalan `pabrik-robot-f2-mesh-game-`. `pabrik-robot-f2-mesh-game-report.json` memuat data cek dan jumlah segitiga per bagian. Jalankan `mesh_game_pabrik_robot_f2.py` pada sumber `pabrik-robot-f2-detail-rig.blend` untuk menghasilkan ulang.

## Detail dan rig

Bingkai pintu, marka keselamatan, panel servis, kisi samping dan belakang, serta klem atap ditambahkan pada blockout. Lantai lorong menyambung ke ramp. Ceruk padat diganti ruang produksi agar robot bisa berjalan dari dalam. Total **3.064 segitiga** dengan ukuran luar yang sama.

Pintu terdiri dari sembilan bilah kaku masing-masing di bawah kontrol `pintu_00` hingga `pintu_08`, dengan induk `pintu_gulung`. Rel dibelokkan ke dalam, dari bidang Y = 3,92 m menuju bagian bawah atap dengan radius 0,64 m. Saat terbuka penuh, bilah terendah berada di Z = 3,844 m. Lampu warna teal saat siaga dan jingga saat produksi ada di bagian `indikator_idle` dan `indikator_produksi`.

Pada 24 fps, pintu mulai terbuka di frame 1, terbuka penuh di frame 45, dan menutup kembali antara frame 125 dan 169. Robot bergerak di frame 49–115. Uji BVH memeriksa 59 frame terhadap perpotongan dinding dengan bilah. Bukaan penuh lolos 45 sinar sepanjang jalur depan ke ruang produksi. Di posisi tertutup, sinar berhenti pada daun pintu.

`pabrik-robot-f2-detail-rig.blend` membuka scene `Pabrik Robot | Demo produksi`. Putar Timeline untuk melihat pintu dan kedua robot keluar. Render tutup, setengah terbuka, buka, dan RTS memakai awalan `pabrik-robot-f2-rig-`. Jalankan `detail_rig_pabrik_robot_f2.py` pada `pabrik-robot-f2-blockout-review.blend` untuk membuat ulang. Permukaan masih material prosedural. Tempo demo dan daftar pose sembilan bilah perlu dipetakan saat ekspor Recoil.

## Ukuran dan akses

| Parameter | Hasil |
| --- | --- |
| Lebar × panjang × tinggi | 14,70 × 14,86 × 6,66 m |
| Tapak usulan | 16 × 16 m |
| Pivot dan arah | (0, 0, 0) m, depan Blender +Y |
| Bukaan pintu | 4,50 × 3,65 m |
| Ambang XYZ | (0, 6,13, 0,02) m |
| Geometri blockout | 2.116 segitiga |

Barisan 1:1 memakai Inti Komando final dan kedua robot hasil bake. Infanteri setinggi 1,812 m dan Roket setinggi 1,973 m. Pada pose awal di dua posisi uji berdampingan, jarak antara batas kedua robot 0,678 m. Jarak ke pilar terdekat masing-masing 0,601 m dan 0,457 m. Pada versi blockout, 27 sinar bebas di lorong dari depan sampai sebelum daun pintu statis.

## File penilaian

Sumber dan render ada di `../blender-assets/fraksi-2/bangunan-f2/pabrik-robot-f2/` dari akar repo. `pabrik-robot-f2-blockout-review.blend` membuka scene `Pabrik Robot | Barisan RTS 1-1`. Scene `Pabrik Robot | Bukaan` dan `Pabrik Robot | Atas` memakai aset dengan skala yang sama. Render tersedia sebagai `pabrik-robot-f2-blockout-rts.png`, `pabrik-robot-f2-blockout-bukaan.png`, dan `pabrik-robot-f2-blockout-atas.png`.

Untuk menghasilkan ulang penilaian, jalankan `buat_review_pabrik_robot_f2.py` pada `bangunan-fraksi-2-lengkap.blend` di Blender. Skrip mengambil model pembanding dari `robot-f2-bangkai.blend` dan `hq-f2-bangkai.blend`. `pabrik-robot-f2-blockout-report.json` memuat ukuran file, hasil uji bukaan, dan waktu render.
