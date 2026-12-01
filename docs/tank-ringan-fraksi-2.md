# Tank Ringan Fraksi 2

## Model pengganti V2, 29 November 2026

Kandidat Mode B. Blockout dilanjutkan ke detail dan rig sesuai arahan user. Sumber buatan user `tank-ringan-f2-v2.blend` diperiksa di Blender 5.2.3. SHA-256 sumber cocok sebelum dan setelah pembuatan kandidat. Bentuk luar badan, turret, dan laras mengikuti sumber. Permukaan dalam sasis dan rok diberi ruang gerak track. Model memakai satu skala seragam 1,04× agar panjang dengan laras mendekati model lama. Pivot di tengah dasar sasis `(0, 0, 0)`, dasar di `Z=0`, dan depan di `+Y`.

| Pembanding | Panjang × lebar × tinggi (m) |
| --- | ---: |
| Tank Ringan V2 | 7,78 × 3,48 × 3,33 |
| Tank Ringan lama, model Recoil | 7,83 × 3,67 × 4,95 |
| Scout Tank, kandidat yang disetujui | 5,26 × 3,69 × 2,97 |

Blockout berjumlah **4.216 segitiga**. Badan 328, turret 100, laras 700, 16 roda × 92, dan dua track × 808. Tiap sisi punya enam roda jalan, dua roda ujung kecil terangkat, sabuk tertutup, dan 52 mata track. Celah minimum sabuk ke roda sekitar 13,5 mm, dengan sisa lebar minimum sekitar 22,9 mm per tepi. Cek irisan sabuk dan mata track terhadap sasis dan rok lulus pada pose netral. Kamuflase piksel Fraksi 2 masih berupa material prosedural pratinjau.

File blockout Blender 4.373.887 byte, disimpan pada barisan 1:1.

[File Blender](../../blender-assets/fraksi-2/tank-ringan-f2-v2-review/tank-ringan-f2-v2-blockout.blend) · [Render barisan](../../blender-assets/fraksi-2/tank-ringan-f2-v2-review/tank-ringan-f2-v2-barisan.png) · [Render samping](../../blender-assets/fraksi-2/tank-ringan-f2-v2-review/tank-ringan-f2-v2-samping.png) · [Render RTS](../../blender-assets/fraksi-2/tank-ringan-f2-v2-review/tank-ringan-f2-v2-rts.png) · [Data audit](../../blender-assets/fraksi-2/tank-ringan-f2-v2-review/laporan-blockout.json) · [Skrip Blender](../../blender-assets/fraksi-2/tank-ringan-f2-v2-review/buat_blockout_tank_ringan_f2_v2.py)

### Detail dan rig V2

Dilanjutkan ke mesh game sesuai arahan user. Ditambah palka, periskop, dua strip tim, lampu depan, pelat dek, kisi mesin, dan baut hub roda. Tinggi di pose netral 3,44 m dengan aksesori. Lebar 3,48 m dan panjang 7,78 m. Jumlah **5.300 segitiga**, terdiri dari badan 640, turret 296, laras 700, 16 roda × 128, dan 2 track × 808. File Blender 4.467.198 byte.

Demo frame 1–156 pada 24 fps mencakup maju 2,4 m, jeda sambil membidik, dan mundur ke posisi awal. Turret berputar ±5° pada Z dan laras bergerak dari −4° sampai +12° pada X lokal. Poros elevasi ditempatkan di dalam bukaan depan pada posisi netral `(0; 1,510; 2,719)` m. Posisi moncong netral `(0; 4,644; 2,719)` m. Seluruh frame dicek ulang setelah file dibuka kembali. Arah putar 16 roda dan arah patin mengikuti perpindahan, gerak patin berhenti selama jeda, dan bagian laras di bukaan lolos cek tabrakan. Soket dan pivot juga lolos cek kemiringan ±12° pada X dan Y.

Palet kamuflase, permukaan logam, dan warna tim masih pratinjau. Antarmuka dengan rig aktif Recoil akan diuji pada tahap ekspor.

[Demo Blender](../../blender-assets/fraksi-2/tank-ringan-f2-v2-review/tank-ringan-f2-v2-detail-rig.blend) · [Render RTS](../../blender-assets/fraksi-2/tank-ringan-f2-v2-review/tank-ringan-f2-v2-detail-rts.png) · [Render elevasi](../../blender-assets/fraksi-2/tank-ringan-f2-v2-review/tank-ringan-f2-v2-elevasi.png) · [Data audit](../../blender-assets/fraksi-2/tank-ringan-f2-v2-review/laporan-detail-rig.json) · [Skrip detail dan rig](../../blender-assets/fraksi-2/tank-ringan-f2-v2-review/buat_detail_rig_tank_ringan_f2_v2.py)

### Mesh game V2

Dilanjutkan ke tekstur sesuai arahan user. Penggabungan memakai salinan sesi Blender yang sedang terbuka. Sebanyak **102 mesh menjadi 21 mesh** dengan **5.300 segitiga**. Badan 1.216 mencakup kedua sabuk tetap. Patin bergerak tetap satu mesh per sisi, masing-masing 520. Turret 296, laras 700, dan tiap roda 128. Dimensi **7,78 × 3,48 × 3,44 m**, transform lokal mesh identitas, file 4.443.754 byte.

Audit membandingkan matriks pivot dan soket, posisi vertex kedua track, dan shape key sebelum penggabungan, sesudah penggabungan, dan setelah membuka ulang. Seluruh 156 frame demo dan empat pose kemiringan ±12° cocok. Pada 23 pose pembanding, selisih maksimum posisi vertex geometri gabungan 0,00000024 m. Kamuflase prosedural dan material strip tim ikut terjaga.

Untuk satu instance, evaluasi frame di Blender rata-rata 0,20 ms pada 155 langkah melalui satu scene, tanpa menghitung penggambaran viewport. Render 1.400 × 910 memerlukan 5,05 detik dari kamera RTS dan 4,91 detik dari samping. Fase track yang dimuat Recoil akan dihitung pada tahap ekspor karena semuanya masuk batas 6.000 segitiga.

[File Blender](../../blender-assets/fraksi-2/tank-ringan-f2-v2-review/tank-ringan-f2-v2-mesh-game.blend) · [Render RTS](../../blender-assets/fraksi-2/tank-ringan-f2-v2-review/tank-ringan-f2-v2-mesh-game-rts.png) · [Render elevasi](../../blender-assets/fraksi-2/tank-ringan-f2-v2-review/tank-ringan-f2-v2-mesh-game-elevasi.png) · [Data audit](../../blender-assets/fraksi-2/tank-ringan-f2-v2-review/laporan-mesh-game.json) · [Skrip penggabungan](../../blender-assets/fraksi-2/tank-ringan-f2-v2-review/gabung_mesh_tank_ringan_f2_v2.py)

### UV dan bake PBR V2

Disetujui user untuk lanjut ke bangkai. Satu atlas **2.048 × 2.048** membungkus 21 mesh dan 5.300 segitiga. Stempel kamuflase digital dan logam memakai material proyek. Peta PNG mentah dan salinan yang dikemas di `.blend` mencakup base color, normal tangent, ORM, emissive, mask tim, AO, roughness, metallic dan height linear 16-bit. Ukuran total PNG 12.359.687 byte. File Blender 16.720.958 byte. ORM memakai AO di R, roughness di G, dan metallic di B.

Tiga bidang belakang turret dengan tepi bersilangan dipisah menurut triangulasi yang sudah dievaluasi dari mesh sumber. Audit mengecek 2.198.032 piksel tertutup UV tanpa tumpang tindih. Posisi vertex dan segitiga cocok dengan mesh game. Mask aktif pada dua strip tim di atap turret, terpisah dari emisi yang dipakai lampu depan. Buka ulang lulus untuk seluruh sembilan tekstur, 156 frame demo dan empat pose miring ±12°. Tiga warna tim dirender dari kamera RTS, dengan satu render tambahan saat laras diangkat. Relief logam masih samar dari jarak kamera RTS.

[File Blender](../../blender-assets/fraksi-2/tank-ringan-f2-v2-review/tank-ringan-f2-v2-tekstur.blend) · [Pratinjau tiga warna](../../blender-assets/fraksi-2/tank-ringan-f2-v2-review/tank-ringan-f2-v2-bake-warna-tim.jpg) · [Render elevasi](../../blender-assets/fraksi-2/tank-ringan-f2-v2-review/tank-ringan-f2-v2-bake-elevasi.png) · [Peta PNG](../../blender-assets/fraksi-2/tank-ringan-f2-v2-review/tekstur-tank-ringan-f2-v2/) · [Audit](../../blender-assets/fraksi-2/tank-ringan-f2-v2-review/laporan-bake.json) · [Skrip bake](../../blender-assets/fraksi-2/tank-ringan-f2-v2-review/bake_tank_ringan_f2_v2.py)

### Bangkai V2

Dilanjutkan ke ekspor dan uji kandidat sesuai arahan user. Bangkai diturunkan dari model hidup bertekstur. Turret miring dengan rongga di atap, laras patah, sasis penyok, rok kiri tertekuk, satu roda ujung lepas, dan empat patin tercecer. Camo lama masih terlihat di bawah noda gosong. Lampu padam dan strip tim dilepas. Cek dari dekat masih memperlihatkan faset roda dan tepi puing yang sengaja disederhanakan untuk kamera RTS.

**1.266 segitiga**, atau **23,89%** dari model hidup. Satu mesh dan satu material statis. Ukuran **6,28 × 3,45 × 3,29 m** pada pivot `(0, 0, 0)` dan dasar `Z=0`. Radius visual 3,537 m, di dalam radius tapak model hidup 3,541 m. File Blender 21.539.795 byte. Tujuh PNG atlas PBR 1K, termasuk height 16-bit, disimpan mentah dan dikemas di `.blend`. Audit buka ulang lulus untuk cakupan UV, tekstur, batas tapak, status statis, dan 160 pose model hidup yang ikut disimpan untuk perbandingan.

[File Blender](../../blender-assets/fraksi-2/tank-ringan-f2-v2-review/tank-ringan-f2-v2-bangkai.blend) · [Barisan hidup dan bangkai](../../blender-assets/fraksi-2/tank-ringan-f2-v2-review/tank-ringan-f2-v2-bangkai-barisan.png) · [Render dekat](../../blender-assets/fraksi-2/tank-ringan-f2-v2-review/tank-ringan-f2-v2-bangkai-dekat.png) · [Render RTS](../../blender-assets/fraksi-2/tank-ringan-f2-v2-review/tank-ringan-f2-v2-bangkai-rts.png) · [Audit](../../blender-assets/fraksi-2/tank-ringan-f2-v2-review/laporan-bangkai.json) · [Skrip pembuat bangkai](../../blender-assets/fraksi-2/tank-ringan-f2-v2-review/buat_bangkai_tank_ringan_f2_v2.py)

### Ekspor kandidat dan uji Recoil V2

Kandidat Mode B lulus uji. Folder `.cache/kandidat/fraksi-2/tank-ringan-v2/` menyimpan paket terpisah dari Tank Ringan lama. GLB standar diekspor dengan `ekspor_aset.py`. Tekstur PBR dan mask mentah disertakan. Recoil memakai atlas tex1/tex2 untuk base, warna tim, emisi, dan refleksi. Peta normal, ORM, dan height ada pada paket sumber sesuai jalur masing-masing. Sumber dan tekstur berasal dari proyek.

| Bentuk | Segitiga GLB standar | Segitiga Recoil tersimpan | Segitiga Recoil tampil | Ukuran GLB standar / Recoil |
| --- | ---: | ---: | ---: | ---: |
| Hidup | 5.300 | 5.924 | 4.468 | 5.260.984 / 466.512 byte |
| Bangkai | 1.266 | 1.266 | 1.266 | 2.583.816 / 86.292 byte |

Kedua track memakai 52 patin dan delapan fase per sisi. Recoil menampilkan satu fase per sisi. Patin memakai muka atas agar jumlah seluruh fase muat dalam batas segitiga. Audit cocok untuk pivot, posisi moncong, UV, hierarki turret → laras → moncong dan arah gerak patin bawah. Uji grafis memakai UnitDef `tank_ringan_f2` di salinan Central Hill. Tim biru, merah, kuning, dan bangkai tampil. Unit bergerak **89,758 elmo** dengan kedua roda berputar dan **77/76** pergantian fase kiri/kanan. Ketika pose uji menaikkan laras +12°, soket naik **5,213 elmo** dan jaraknya dari pangkal tetap **25,073 elmo**. Log lulus tanpa error Lua. Peta 1v1 mengeluarkan peringatan posisi awal untuk tim tambahan yang hanya dipakai fixture.

Pratinjau tinggi kamera 165 dan 1.150 elmo diambil dengan ikon jarak diatur untuk menampilkan mesh. Siluet, camo, dan warna tim terbaca dari atas. Pada jarak dekat, pantulan sisi turret tampak terang karena jalur tekstur dan cahaya Recoil. Uji ini mencakup sembilan unit di peta, termasuk tiga kandidat. Uji tembakan terhadap sasaran dan uji beban pasukan besar masih diperlukan untuk menilai keduanya.

**Angka pemasangan.** Model `{27.80, 62.28, 27.55}` elmo, lambung tanpa laras `{27.80, 50.24, 27.55}` elmo, tengah lambung `{0.00, -0.004, 13.78}` elmo dalam urutan lebar, panjang, tinggi. Kunci aktif `tank_ringan_f2`. Script bersama memakai batas elevasi dan membaca arah mendatar target. Batas yaw ±5° tersedia sebagai metadata serta sudah diuji melalui pose fixture.

[Manifest kandidat](../.cache/kandidat/fraksi-2/tank-ringan-v2/manifest-kandidat.json) · [Audit GLB](../.cache/kandidat/fraksi-2/tank-ringan-v2/hasil-cek.json) · [Log Recoil](../.cache/kandidat/fraksi-2/tank-ringan-v2/uji-recoil.log) · [Tiga tim](../.cache/kandidat/fraksi-2/tank-ringan-v2/shot-00-tiga-tim.png) · [Zoom jauh](../.cache/kandidat/fraksi-2/tank-ringan-v2/shot-01-zoom-jauh.png) · [Zoom dekat](../.cache/kandidat/fraksi-2/tank-ringan-v2/shot-02-zoom-dekat.png) · [Bangkai](../.cache/kandidat/fraksi-2/tank-ringan-v2/shot-04-bangkai.png)

Reproduksi memakai [skrip ekspor Blender](../../blender-assets/fraksi-2/tank-ringan-f2-v2-review/ekspor_tank_ringan_f2_v2.py), [skrip konversi Recoil](../../blender-assets/fraksi-2/tank-ringan-f2-v2-review/siapkan_recoil_tank_ringan_f2_v2.py) dan [skrip uji visual](../../blender-assets/fraksi-2/tank-ringan-f2-v2-review/uji_recoil_tank_ringan_f2_v2.py).

### Pemasangan ke game aktif

**29 November 2026.** User meminta mengganti Tank Ringan Fraksi 2. Model hidup dan bangkai, dua pasang tekstur, potret HUD, gambar produksi, dan entri `tank_ringan_f2` di `rig_fraksi2.lua` serta `ukuran_fraksi2.lua` sudah dipasang. Sidecar memakai nama tekstur yang sama. `tools/pasang_fraksi2.py` menunjuk paket V2 agar pemasangan ulang mengambil model ini. Volume tabrakan hasil data baru **25 × 22 × 45 elmo** dalam urutan lebar, tinggi, panjang, dengan offset vertikal 11 elmo. Unit memakai tapak gerak 3×3 dan statistik Light Tank yang sudah berlaku.

Uji `uji_recoil_tank_ringan_f2_v2.py --aktif` di salinan game terpasang memeriksa daftar produksi Pabrik Kendaraan Fraksi 2, tiga warna tim, volume tabrakan, gerak roda dan kedua track, socket elevasi, dan bangkai. Perintah Attack menghasilkan proyektil dengan posisi lahir cocok dengan soket moncong hingga presisi yang dicetak **0,0000 elmo**. Uji ini memakai perintah tembak biasa, dengan pose elevasi tambahan pada fixture untuk pengukuran. Keenam screenshot selesai tanpa error Lua.

Cadangan menyimpan 12 file sebelum/sesudah beserta hash SHA-256. Untuk mengembalikan versi lama, salin file dari folder `sebelum/` pada jalur yang sama di `game/RTSPC.sdd` dan kembalikan pemetaan `tank_ringan_f2` di skrip pemasangan ke `tank-ringan`. [Cadangan dan hash](../.cache/cadangan/tank-ringan-f2-sebelum-v2-20261129-204839/) · [Uji integrasi](../.cache/kandidat/fraksi-2/tank-ringan-v2/uji-integrasi/uji-recoil.log) · [Screenshot tiga tim](../.cache/kandidat/fraksi-2/tank-ringan-v2/uji-integrasi/shot-00-tiga-tim.png)

## Model sebelumnya

**27 November 2026.** Model lama dipakai kembali sesuai arahan user. Kandidat ringan sudah dibake, diuji di salinan Recoil, dan masuk batch Fraksi 2.

| Bagian | Segitiga sumber | Segitiga kandidat |
| --- | ---: | ---: |
| Badan | 8.960 | 2.272 |
| Turret | 524 | 456 |
| Laras | 572 | 218 |
| Sepuluh poros roda | 14.720 | 1.360 |
| Track kiri | 2.872 | 708 |
| Track kanan | 2.888 | 714 |
| **Hidup** | **30.536** | **5.728** |
| Bangkai | 5.102 | 5.098 |

Kandidat hidup turun 81,2%. Siluet tetap berukuran 3,673 × 7,832 × 4,975 m (lebar × panjang × tinggi termasuk antena) pada skala barisan 3,954×. Setiap roda kini 12 sisi dengan bibir baja dan hub dari material PBR prosedural. Sabuk track tetap tertutup dengan 53 mata per sisi. Detail kecil pada penutup panel dan sisi mata track lebih sederhana dari dekat. Kamuflase memakai PNG barisan yang sudah disetujui dan dicocokkan byte per byte dengan gambar terkemas.

Sumber `bangkai/tank-ringan-fraksi2-bangkai.blend` lolos cek SHA-256. Dua belas pose dari file sumber dibandingkan dengan kandidat. Matriks kontrol roda, turret, dan laras serta posisi vertex track yang dipertahankan cocok. File juga dibuka ulang untuk menguji track maju, jeda, dan mundur, atap penyangga tetap saat turret diputar, serta soket ikut elevasi. Yaw turret ±5° dan elevasi laras −4° sampai +12°.

File `tank-ringan-f2-game-ringan.blend` terbuka pada perbandingan sumber dan kandidat. Scene `Scene` memuat model kandidat beranimasi. Bangkai ada di `Bangkai | Tank Ringan F2`. Hitungan per mesh, ukuran file, posisi soket, dan hasil audit ada di `laporan-mesh.json`. Jalankan `ringankan_tank_ringan_f2.py` di Blender pada file sumber untuk membuat ulang kandidat. [File Blender](../../blender-assets/fraksi-2/tank-ringan-track/game-ringan/tank-ringan-f2-game-ringan.blend) · [Render RTS](../../blender-assets/fraksi-2/tank-ringan-track/game-ringan/tank-ringan-f2-perbandingan-rts.png) · [Render dekat](../../blender-assets/fraksi-2/tank-ringan-track/game-ringan/tank-ringan-f2-perbandingan-dekat.png)

## Bake dan ekspor kandidat

`tank-ringan-f2-bake-kandidat.blend` berukuran 66.685.617 byte. Bake roda memakai ubin 240² di atlas PBR 2048². Sumber camo dipertahankan pada UV skala 1792². Paket tekstur memuat base, normal, ORM, emisi, mask tim, AO, metallic, roughness, dan height grayscale 16-bit. Bangkai tetap memakai atlas 1024². [File bake Blender](../../blender-assets/fraksi-2/tank-ringan-track/game-ringan/tank-ringan-f2-bake-kandidat.blend) · [Render bake](../../blender-assets/fraksi-2/tank-ringan-track/game-ringan/tank-ringan-f2-bake-rts.png)

| Model | GLB standar | Recoil tersimpan | Recoil tampil | Ukuran GLB standar / Recoil |
| --- | ---: | ---: | ---: | ---: |
| Hidup | 5.676 | 5.876 | 5.240 | 6.713.612 / 446.336 byte |
| Bangkai | 5.028 | 5.028 | 5.028 | 3.787.632 / 457.752 byte |

Ekspor standar membuang 52 muka berulang dari salinan hidup dan 70 segitiga nol luas dari salinan bangkai. Lima belas bagian, pivot, batas fisik, dan posisi moncong cocok dengan data ekspor Blender. Varian Recoil memakai 8 elmo/m. Sabuk tertutup tetap di badan dan 53 patin tiap sisi bergerak melalui empat fase dari shape key Blender. Keempat fase masuk hitungan anggaran. Varian Recoil memakai mata track pipih dan tekstur warna, tim, emisi, serta reflektivitas. Peta normal dan roughness lengkap ada di GLB standar.

Uji di salinan Recoil menampilkan biru, merah, kuning, dan satu bangkai. Unit bergerak 116,2 elmo, track berganti fase 112 kali pada kedua sisi, dan putaran roda terukur. Soket bergerak 5,79 elmo saat laras dinaikkan pada fixture. Metadata yaw ±5° tersedia untuk skrip integrasi. Uji visual ini menggunakan pose terukur dan perintah gerak. [Pratinjau Recoil](../.cache/kandidat/fraksi-2/tank-ringan/recoil-review.jpg) · [Log uji](../.cache/kandidat/fraksi-2/tank-ringan/uji-recoil.log)

Jalankan `buat_atlas_tank_ringan_f2.py` dengan NumPy, Pillow, dan PyPNG. Jalankan `ekspor_kandidat_tank_ringan_f2.py` di Blender dari file tahap mesh. Setelah itu jalankan `cek_kandidat.py` dan `uji_recoil.py` dari paket kandidat. [Manifest](../.cache/kandidat/fraksi-2/tank-ringan/manifest-kandidat.json) · [Batch](batch-aset-fraksi-2.md)
