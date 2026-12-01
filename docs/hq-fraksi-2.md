# HQ Fraksi 2

**26 November 2026 — Tahap 5 disetujui. HQ masuk antrean ekspor batch Fraksi 2.** Bunker komando rendah dan lebar dengan dua bahu miring, pintu tengah yang menjorok, modul komunikasi di atap, dan strip warna tim yang terbaca dari atas. Camo piksel memakai palet Fraksi 2. Semua geometri dan material HQ dibuat di Blender tanpa bahan eksternal.

## Tahap bangkai

Bangkai diturunkan dari model hidup hasil bake. Fondasi dan ramp dipertahankan. Dua cekungan terbuka menggantikan bagian atap yang ambles, pintu terlipat ke arah ramp, dan modul radio miring di samping antena patah. Serpihan besar dibuat sebagai geometri supaya masih terbaca dari kamera RTS.

| Parameter | Bangkai |
| --- | --- |
| Ukuran, lebar ? panjang ? tinggi | 20,900 ? 20,595 ? 5,356 m |
| Segitiga | 1.152, yaitu 24,43% dari model hidup |
| Bagian | Satu mesh statis di bawah `fx2_inti_komando_bangkai` |
| Arah depan dan pivot | Blender +Y, (0; 0; 0) m |
| Atlas | PBR 1024?, 580.971 piksel tercakup UV, 0 piksel tumpang tindih |
| Ukuran sumber Blender | 49.513.172 byte |

`hq-f2-bangkai.blend` membuka barisan skala 1:1 dengan HQ hidup. Render tersedia di `hq-f2-bangkai-rts.png`, `hq-f2-bangkai-dekat.png`, dan `hq-f2-bangkai-belakang.png`. Folder `tekstur-bangkai-hq-f2/` memuat tujuh PNG, termasuk warna dasar, normal, ORM, dan height 16-bit. Emisi dan mask tim ditiadakan dari bangkai. Jalankan `buat_bangkai_hq_f2.py` pada `hq-f2-tekstur.blend` untuk mengulang pembuatan. `hq-f2-bangkai-report.json` menyimpan hitungan dan ukuran. Puing kecil dan bekas gosong paling jelas dari kamera dekat. Sumber hidup dan bangkai sudah dikumpulkan untuk [ekspor bersama](batch-aset-fraksi-2.md).

## Tahap UV dan bake

Satu atlas PBR **2048²** memuat warna dasar, normal tangent +Y, ORM, emisi visor, dan mask warna tim. Height map grayscale linear **16-bit** menjadi sumber normal relief beton dan baja. AO, roughness, dan metallic tersedia sebagai PNG terpisah. Kanal ORM dicocokkan per piksel dengan peta mentahnya.

Audit mencatat **0 piksel tumpang tindih**, 2.301.073 piksel tercakup UV, kepadatan rata-rata 27,7 texel per meter, margin kemasan 8 piksel, dan perluasan bake 6 piksel. Sidik jari vertex, normal, triangulasi, dan pivot cocok sebelum dan sesudah bake. Bukaan lolos 9 dari 9 uji sinar. Render diperiksa dalam biru, merah, kuning, dan tampak depan.

`hq-f2-tekstur.blend` memuat peta yang dipack, dengan PNG mentah di `tekstur-hq-f2/`. Verifikasi buka ulang mencocokkan lima peta utama dengan PNG di disk. Laporan `hq-f2-tekstur-report.json` memuat ukuran serta waktu bake dan render. Jalankan `bake_hq_f2.py` pada `hq-f2-mesh-game.blend` untuk menghasilkan ulang. Pintu model hidup masih statis.

## Tahap mesh game

106 mesh digabung menjadi satu mesh statis di bawah root `fx2_inti_komando`. Seluruh **4.716 segitiga**, 12 slot material, posisi vertex, dan normal cocok dengan sumber detail. Batas model **20,900 × 20,595 × 10,010 m**, pivot, dan bukaan tetap sama. Kesembilan sinar pada bukaan lolos.

`hq-f2-mesh-game.blend` memuat proyek bangunan Fraksi 2 dan membuka HQ dari kamera RTS. Render biru, merah, kuning, dan tampak depan memakai awalan `hq-f2-mesh-game-`. Laporan numerik ada di `hq-f2-mesh-game-report.json`. Jalankan fungsi `build()` dari `mesh_game_hq_f2.py` di sumber `hq-f2-detail.blend` untuk mengulang penggabungan. Material masih dalam tahap sebelum UV dan bake.

## Tahap detail

Pintu mendapat bingkai baja, penguat daun pintu, marka kuning, dan kisi di tudung. Atap mendapat kanal kabel, baut panel akses, dan kolar antena. Panel servis dan ventilasi ditambahkan ke sisi serta belakang. Geometri blockout, batas keseluruhan, dan pivot cocok dengan sumber. Bukaan lolos **9 dari 9** uji sinar sebelum dan sesudah detail.

Jumlah geometri naik dari **3.412** menjadi **4.716 segitiga**. Sumber `hq-f2-detail.blend` memuat ketujuh bangunan dan membuka scene HQ. Render dekat, depan, belakang, RTS, dan barisan 1:1 tersedia dengan awalan `hq-f2-detail-`. Skrip `detail_hq_f2.py` memakai `bangunan-fraksi-2-lengkap.blend` sebagai sumber. Ukuran file dan waktu render ada di `hq-f2-detail-report.json`. Pintu masih statis dan camo masih prosedural untuk pratinjau.

## Tahap blockout

| Parameter | Blockout |
| --- | --- |
| Ukuran seluruh model, lebar × panjang × tinggi | 20,90 × 20,60 × 10,01 m |
| Tinggi pelat atap utama | 6,69 m |
| Tapak usulan | 24 × 24 m |
| Bukaan masuk, lebar × tinggi | 4,75 × 3,31 m |
| Arah depan dan pivot | Blender +Y, (0; 0; 0) m |
| Geometri aset | 3.412 segitiga setelah evaluasi |

Warna tim memakai material `FX2_TEAM_COLOR` pada panel atap dan penanda di dekat pintu. Bukaan diukur sampai daun pintu statis. Lantai pintu berada 0,35 m di atas titik dasar dan akses internal masih berupa blockout.

Folder `../blender-assets/fraksi-2/hq-f2/` berisi `hq-f2-blockout.blend`, render dekat, render kamera RTS, render barisan 1:1, dan `hq-f2-blockout-report.json`. Barisan menggunakan Scout Tank, Tank Ringan pada skala hasil revisi, Medium Tank, Heavy Tank, dan Menara Pertahanan. Untuk menjalankan ulang skrip `buat_hq_f2_blockout.py`, mulai dari `fraksi-2-camo-piksel-barisan.blend` dan kirim lokasi skrip sebagai `SCRIPT_PATH` lewat MCP Blender.
