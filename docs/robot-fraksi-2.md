# Robot Infanteri dan Robot Roket Fraksi 2

**26 November 2026 — Kedua bangkai disetujui. Model hidup dan bangkai masuk [batch Fraksi 2](batch-aset-fraksi-2.md).**

## Demo tembak Blender

**26 November 2026 — User menyetujui demo rentetan Infanteri dan demo delapan tembakan Roket, bergantian empat kiri dan empat kanan.**

`robot-f2-demo-tembak-8x.blend` membuka scene `09 | Demo tembak Roket` sebelum peluncuran pertama. Scene `08 | Demo tembak Infanteri` memuat satu rentetan dan percikan pada pelat baja. Efek berasal dari pustaka `efek_roket.py` dan `efek_meriam_infanteri.py` di proyek sumber.

Delapan roket keluar bergantian dari kaset kiri dan kanan di frame 14, 23, 32, 41, 50, 59, 68, dan 77 pada 24 fps. Keempat mulut di tiap kaset dipakai sekali. Demo memakai skala 0,42 untuk peluncuran, api motor, dan jejak asap, serta 0,38 untuk benturan. Posisi awal dicocokkan dengan mulut kaset dan kontak ujung proyektil dicocokkan dengan permukaan pelat. Sumber model hidup dan bangkai tidak ditulis ulang.

Video `robot-f2-demo-tembak-8x.mp4` berdurasi 8,5 detik dan dimulai dari Infanteri. Tiga foto `robot-f2-tembak-8x-*.png` dan `robot-f2-demo-tembak-8x-report.json` tersedia di folder aset. Jalankan `demo_tembak_robot_f2.py` pada `robot-f2-bangkai.blend` untuk menghasilkan ulang demo. Tempo dan ukuran efek ini untuk presentasi Blender.

## Bangkai

Keduanya diturunkan dari geometri dan atlas model hidup. Infanteri rebah dengan kaki terlipat dan selubung lengan patah. Roket rebah dengan satu kaset terlepas dan diturunkan ke lantai terpisah dari badan. Komponen dan serpihan digabung menjadi satu mesh statis per bangkai. Visor padam dan panel warna tim dilepas.

| Aset | Ukuran L × P × T (m) | Radius visual (m) | Segitiga | Dari model hidup |
| --- | --- | ---: | ---: | ---: |
| Robot Infanteri | 1,193 × 0,990 × 0,607 | 0,704 | 600 | 25,0% |
| Robot Roket | 1,133 × 0,800 × 0,562 | 0,576 | 728 | 24,9% |

Pose rusak dipadatkan dan diskalakan seragam agar masuk dalam batas lebar, panjang, dan radius visual model hidup. Faktor pose 0,7957 untuk Infanteri dan 0,5366 untuk Roket, dengan model hidup tetap skala semula. Pivot bangkai di tengah dasar Z=0. Angka ini ukuran visual Blender.

Sumber `robot-f2-bangkai.blend` membuka perbandingan hidup dan bangkai 1:1. Tujuh PNG per bangkai ada di `tekstur-bangkai/`, termasuk atlas gosong 1024² dan height linear 16-bit. Base, ORM, dan normal yang dipack dicocokkan dengan PNG masing-masing saat file dibuka kembali. Render RTS dan close-up memakai awalan `robot-f2-bangkai-`. Detail hasil ada di `robot-f2-bangkai-report.json`. Jalankan `buat_bangkai_robot_f2.py` pada `robot-f2-tekstur.blend` untuk menghasilkan ulang. Bangkai berupa satu pose tetap per robot; ekspor kandidat dan uji game belum dilakukan.

## UV dan bake

Masing-masing robot memakai satu atlas PBR 1024². Atlas memuat base color camo, normal tangent +Y, ORM (AO, roughness, metallic), emisi visor, dan mask tim. Height map linear 16-bit memakai tengah 0,5 dan membentuk normal dari gradien relief permukaan. AO, roughness, metallic, dan height juga disimpan sebagai PNG terpisah. Render material memakai height sebagai sumber normal, dan geometri tetap sama.

| Aset | Mesh | Segitiga | Cakupan UV (piksel) | Tumpang tindih |
| --- | ---: | ---: | ---: | ---: |
| Robot Infanteri | 7 | 2.400 | 549.396 | 0 |
| Robot Roket | 8 | 2.924 | 573.328 | 0 |

UV memakai margin kemasan 4 piksel dan perluasan bake 3 piksel. Delapan pose menunjukkan sidik jari transform, vertex, dan triangulasi yang sama dengan tahap mesh game. Kanal ORM dibandingkan dengan PNG mentahnya per piksel, normal menunjukkan variasi, dan header PNG height mengonfirmasi grayscale 16-bit. Warna tim diuji dalam biru, merah, dan kuning. Pose jalan juga diperiksa dengan material atlas.

Sumber `robot-f2-tekstur.blend` memuat atlas yang dipack dan membuka scene demo jalan. PNG mentah ada di `tekstur/infanteri/` dan `tekstur/roket/`. Render pratinjau memakai awalan `robot-f2-tekstur-`. Ukuran berkas dan durasi bake dicatat di `robot-f2-tekstur-report.json`. Untuk menghasilkan ulang, jalankan `bake_robot_f2.py` pada `robot-f2-mesh-game.blend` di Blender.

## Mesh game

Versi `robot-f2-mesh-game.blend` menggabungkan geometri menurut pivot. Badan, paha, betis, telapak dan turret tetap mengikuti kontrol yang sama.

| Aset | Mesh awal | Mesh akhir | Segitiga | Galat posisi vertex maksimum |
| --- | ---: | ---: | ---: | ---: |
| Robot Infanteri | 68 | 7 | 2.400 | 0,000067 mm |
| Robot Roket | 80 | 8 | 2.924 | 0,000061 mm |

Skrip `gabung_mesh_robot_f2.py` memeriksa triangulasi, slot material dan koordinat camo, serta posisi vertex dan normal pada delapan pose termasuk antarframe. Laporan `robot-f2-mesh-game-report.json` memuat angka per bagian. File membuka scene demo jalan. Tersedia render pose dan warna tim biru, merah, dan kuning. UV, bake atlas, dan ekspor belum dikerjakan.

## Rig jalan

Setiap robot mempunyai pivot paha, betis, dan telapak. Rig memakai IK dua ruas dan menjaga telapak rata selama langkah. Scene `04 | Demo jalan Robot Fraksi 2` memperlihatkan perpindahan di atas grid 1 m; scene masing-masing robot menyimpan gerak di tempat. Pose diam di frame 1 dan siklus mulai di frame 13 pada 24 fps.

| Aset | Durasi siklus | Jarak per siklus pada demo | Tinggi angkat telapak | Galat posisi kaki tumpu maksimum |
| --- | ---: | ---: | ---: | ---: |
| Robot Infanteri | 24 frame / 1,00 dtk | 0,92 m | 0,130 m | 1,11 mm |
| Robot Roket | 32 frame / 1,33 dtk | 0,87 m | 0,095 m | 0,44 mm |

Pose awal dan akhir cocok pada setiap siklus. Uji 193 sampel termasuk posisi antarframe per robot menunjukkan penyimpangan tinggi telapak saat menapak maksimum 1,09 mm pada Infanteri dan 0,44 mm pada Roket. Geometri di pose netral dan jumlah segitiga tetap sama dengan tahap detail. Tempo ini untuk demo Blender; ekspor pose dan kecepatan runtime belum diuji.

Sumber `robot-f2-rig-jalan.blend`, video `robot-f2-demo-jalan.mp4`, foto pose `robot-f2-rig-jalan-pose.png`, serta `robot-f2-rig-jalan-report.json` ada di folder `robot-f2`. Jalankan `rig_jalan_robot_f2.py` pada `robot-f2-detail.blend` untuk menghasilkan ulang rig dan demo.

### Koreksi kamuflase saat berjalan

Versi `robot-f2-rig-jalan-camo.blend` memakai koordinat pose netral yang disimpan per vertex pada 9 mesh Infanteri dan 8 mesh Roket. Shader membaca koordinat itu agar piksel ikut permukaan meski bagian berputar. Cek di tujuh frame memastikan koordinat warna tetap identik pada paha yang berayun. Pratinjau ada di `robot-f2-demo-jalan-camo.mp4`. Koreksi juga dipakai generator blockout dan rig.

## Tahap detail

Robot Infanteri mendapat ventilasi dada horizontal, rel pelindung lengan, dan tutup servis punggung. Robot Roket mendapat kisi badan vertikal, ventilasi belakang kaset, dan baut muka kaset. Keduanya mendapat trim visor, detail lutut, aktuator belakang paha, dan grip sol. Detail ditempel pada bagian induk yang sesuai dengan pivot kaki atau turret.

| Aset | Segitiga blockout | Segitiga detail | Selisih batas geometri |
| --- | ---: | ---: | ---: |
| Robot Infanteri | 1.712 | 2.400 | 0 m |
| Robot Roket | 2.060 | 2.924 | 0 m |

Pivot dan soket identik dengan blockout. Sumber baru `robot-f2-detail.blend` dibuat dari blockout yang disetujui. Skrip `poles_robot_f2.py` menghasilkan render `robot-f2-detail-dekat.png`, `robot-f2-detail-rts.png`, dan `robot-f2-detail-belakang.png`. Ringkasan evaluasi per bagian ada di `robot-f2-detail-report.json`. Pose masih statis.

## Tahap blockout

| Aset | Lebar × panjang × tinggi (m) | Segitiga evaluasi | Penanda dari kamera RTS |
| --- | --- | ---: | --- |
| Robot Infanteri | 1,238 × 1,005 × 1,812 | 1.712 | Bahu kompak, alat tempur lengan kanan |
| Robot Roket | 1,527 × 0,812 × 1,973 | 2.060 | Dua kaset lebar di atas bahu |

Keduanya memakai palet kamuflase piksel Fraksi 2, satu visor teal, dan material `FX2_TEAM_COLOR` di atas bahu. Biru, merah, dan kuning diperiksa dari kamera RTS. Semua geometri dan material baru dibuat di Blender tanpa aset luar.

Skala Blender 1 m per unit, depan +Y, pivot root di (0; 0; 0), dengan kedua telapak menyentuh Z=0. Tiap kaki mempunyai pivot paha dan betis terpisah. Robot Roket juga punya pivot `turret` di (0; −0,026; 1,425) m. Soket visual tersimpan sebagai Empty. Detail koordinat dan hitungan per bagian ada di `robot-f2-blockout-report.json`. Animasi, UV/bake dan ekspor game masih tahap berikutnya.

Folder `../blender-assets/fraksi-2/robot-f2/` berisi `robot-f2-blockout.blend`, render dekat, tiga render RTS warna tim, dan render barisan 1:1 bersama Tank Ringan dan Pabrik Robot. Skrip `buat_robot_f2_blockout.py` dijalankan di Blender dengan `bangunan-f2-blockout.blend` sebagai sumber palet dan pembanding skala. Proses Blender latar menggunakan sumber yang sudah tersimpan agar sesi artist yang masih berisi perubahan tetap terbuka.
