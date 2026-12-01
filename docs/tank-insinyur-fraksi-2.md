# Tank Insinyur Fraksi 2

**27 November 2026.** Blockout buatan user disalin dari sesi Blender lokal. Kandidat mempertahankan ukuran, bentuk badan, dan lengan kerja. Bagian depan diasumsikan berada di sisi pelat miring dan diarahkan ke +Y pada kandidat.

| Bagian | Segitiga hasil evaluasi |
| --- | ---: |
| Badan dan strip tim | 156 |
| Lengan kerja | 236 |
| Sembilan poros, masing-masing dua roda | 2.088 |
| Track kiri | 1.720 |
| Track kanan | 1.720 |
| **Total** | **5.920** |

Dimensi kandidat **4,678 × 5,128 × 4,181 m** (lebar × panjang × tinggi sampai lengan). Skala 1:1, pivot di tengah dasar, Z minimum 0. Masing-masing sisi punya dua roda ujung, empat roda jalan, tiga rol atas, sabuk tertutup, dan 60 patin. Jalur atas turun mengikuti tiga rol pada posisi asli. Pengecekan lintasan dalam mengukur celah radial 10,1–11,0 mm dari roda.

Camo prosedural memakai resep barisan Fraksi 2 dengan dasar abu kecokelatan `#878377`, arang `#414545`, dan zaitun `#81964D`. Ukuran sel 0,151 m. Koordinat disimpan di vertex pada pose netral agar pola melekat ketika bagian bergerak. Dua strip tim terpisah ada di atap belakang. Track dan hub memakai baja gelap.

Scene `Tank Insinyur F2 | Review` menampilkan model sendiri. Scene `Tank Insinyur F2 | Barisan 1-1` menampilkan Scout, Tank Insinyur, dan Medium dari kiri ke kanan. Material pembanding memakai atlas camo barisan yang telah disetujui. [Sumber user](../../blender-assets/fraksi-2/tank-insinyur-f2/tank-insinyur-f2-blockout-user.blend) · [File penilaian](../../blender-assets/fraksi-2/tank-insinyur-f2/tank-insinyur-f2-blockout-review.blend) · [Render RTS](../../blender-assets/fraksi-2/tank-insinyur-f2/tank-insinyur-f2-rts.png) · [Render samping](../../blender-assets/fraksi-2/tank-insinyur-f2/tank-insinyur-f2-samping.png) · [Barisan 1:1](../../blender-assets/fraksi-2/tank-insinyur-f2/tank-insinyur-f2-barisan.png)

Ukuran file, batas, hitungan per bagian, serta waktu render blockout tersimpan dalam `laporan-blockout.json`.

## Detail dan rig untuk penilaian

Kabin mendapat visor biru asap, dua lampu depan, dan sepasang kisi servis. Lengan asli dipisahkan pada engsel. Dudukan, tiang, boom, dan soket kepala alat memakai pivot sesuai letaknya. Ujung alat punya indikator teal saat pose kerja. Pola camo dikunci pada koordinat vertex pose netral.

Model hasil evaluasi berisi **5.684 segitiga**. Badan 224, roda 2.088, track 2.960, dudukan lengan 284, dan boom 128. Bibir di ujung rusuk patin disederhanakan untuk memberi ruang bagi detail baru. Dimensi pose simpan **4,678 × 5,133 × 4,181 m**. Lampu menambah panjang sekitar 6 mm dan Z dasar tetap 0. Lengan masih mempertahankan bentuk batang tipis dari blockout.

Demo Blender memuat 216 frame pada 24 fps. Kendaraan maju 1,90 m, berhenti, mengayunkan lengan ke kanan 22°, menurunkan boom 32°, melipat lengan, lalu mundur ke titik awal. Putaran semua roda dan fase semua patin memakai satu nilai jarak. Lima belas pose diperiksa ulang setelah file dibuka. Gerak maju, jeda, mundur, indikator, posisi soket, dan ruang gerak di atas badan diverifikasi.

Jalankan `buat_detail_rig_tank_insinyur_f2.py` dari file blockout untuk membuat ulang kandidat. File `laporan-detail-rig.json` menyimpan hitungan dan posisi per frame. [Demo Blender](../../blender-assets/fraksi-2/tank-insinyur-f2/tank-insinyur-f2-detail-rig.blend) · [Render detail](../../blender-assets/fraksi-2/tank-insinyur-f2/tank-insinyur-f2-detail-rts.png) · [Pose kerja](../../blender-assets/fraksi-2/tank-insinyur-f2/tank-insinyur-f2-lengan-aktif.png)

## Mesh game untuk penilaian

Empat puluh delapan mesh digabung menjadi 14 bagian berporos. Badan dan sabuk tetap berjumlah 1.264 segitiga, sembilan poros roda 2.088, kedua track bergerak 1.920, dudukan lengan 284, dan boom 128. Total 5.684 segitiga. Transform mesh lokal sudah identitas. Soket kepala alat mengikuti boom.

Audit membandingkan posisi, normal, slot material, indikator kerja, dan koordinat camo di 15 pose, ditambah kemiringan ±12° ke depan, belakang, dan kedua sisi. Selisih posisi terbesar 0,00000024 m. Masing-masing track mempertahankan 17 shape key dan 60 grup patin. File dibuka ulang dan hitungan, gerak track, dan soket lulus pemeriksaan.

`tank-insinyur-f2-mesh-game.blend` berisi kandidat dan demo 216 frame. Skrip pembuatnya `gabung_mesh_tank_insinyur_f2.py` dan auditnya `laporan-mesh-game.json`. Material pada tahap mesh masih prosedural. [File Blender](../../blender-assets/fraksi-2/tank-insinyur-f2/tank-insinyur-f2-mesh-game.blend) · [Render RTS](../../blender-assets/fraksi-2/tank-insinyur-f2/tank-insinyur-f2-mesh-rts.png) · [Pose kerja](../../blender-assets/fraksi-2/tank-insinyur-f2/tank-insinyur-f2-mesh-kerja.png)

## UV dan bake PBR untuk penilaian

Atlas 2048² berisi base color, normal, ORM, emisi, mask tim, AO, roughness, metallic, dan height grayscale 16-bit. Film cat dan pola camo berasal dari material yang disetujui. Normal mikro diturunkan dari gradien height. Dua material berbagi atlas agar lampu depan dan indikator kerja dapat menyala secara independen. Pinggiran piksel camo sedikit lebih halus pada tampak dekat setelah masuk atlas.

UV mencakup 2.029.452 piksel, mendekati 48,4% atlas. Kepadatan rata-rata 112,55 texel/m. Pulau UV mendapat jarak 5 piksel dan margin bake 4 piksel. Bidang depan kabin dipetakan sendiri. Audit raster dari file yang dibuka ulang menghasilkan 0 piksel tumpang tindih. Sembilan PNG terkemas cocok dengan berkas mentah dan kanal ORM cocok dengan peta sumbernya.

Model tetap 14 mesh dan 5.684 segitiga. Geometri, matriks, dan rig cocok pada 15 pose sebelum dan sesudah bake. Sembilan sampel indikator menunjukkan nyala hanya di jendela kerja. Mask tim ditinjau dengan biru, merah, dan kuning. File `tank-insinyur-f2-tekstur.blend` berukuran 26.562.647 byte. Detail pengujian dan ukuran PNG ada di `laporan-bake.json`. Jalankan `bake_tank_insinyur_f2.py` dari sumber mesh game untuk mengulang proses.

Pratinjau bake model hidup. [File Blender](../../blender-assets/fraksi-2/tank-insinyur-f2/tank-insinyur-f2-tekstur.blend) · [Tiga warna tim](../../blender-assets/fraksi-2/tank-insinyur-f2/tank-insinyur-f2-warna-tim.jpg) · [Pose kerja](../../blender-assets/fraksi-2/tank-insinyur-f2/tank-insinyur-f2-bake-kerja.png)

## Bangkai untuk penilaian

Atap jebol di sekitar pangkal lengan. Lengan tertekuk, kepala alat terlepas, dan track kiri putus dengan tujuh patin tercecer. Rona gosong dan karat menimpa sisa camo Fraksi 2. Material bangkai memakai atlas PBR 1024² tanpa emisi dan mask tim. Bentuk roda dan sisa rusuk track terlihat lebih sederhana dari dekat.

Bangkai memakai satu mesh statis dan satu material dengan **1.324 segitiga** atau **23,29%** dari model hidup. Dimensinya **4,627 × 5,125 × 3,946 m** (lebar × panjang × tinggi). Radius visual **3,452 m** berada dalam jejak visual model hidup **3,470 m**. Pivot tetap di tengah dasar dengan lantai Z=0, skala 1, dan depan +Y.

Pembukaan ulang di Blender memverifikasi jumlah segitiga, transform identitas, radius, dan UV dengan 0 piksel tumpang tindih. Ketujuh PNG 1024² yang terkemas cocok dengan sumber mentah, termasuk height 16-bit. Penambahan scene bangkai mempertahankan rig model hidup pada 15 pose. Berkas Blender berukuran 31.583.268 byte. Rincian per bagian dan ukuran tekstur ada di `laporan-bangkai.json`.

Jalankan `buat_bangkai_tank_insinyur_f2.py` dari `tank-insinyur-f2-tekstur.blend` untuk membuat ulang kandidat. [File Blender](../../blender-assets/fraksi-2/tank-insinyur-f2/tank-insinyur-f2-bangkai.blend) · [Render RTS](../../blender-assets/fraksi-2/tank-insinyur-f2/tank-insinyur-f2-bangkai-rts.png) · [Render dekat](../../blender-assets/fraksi-2/tank-insinyur-f2/tank-insinyur-f2-bangkai-dekat.png) · [Mode hidup dan bangkai 1:1](../../blender-assets/fraksi-2/tank-insinyur-f2/tank-insinyur-f2-bangkai-barisan.png)

## Ekspor kandidat dan uji Recoil

Paket Mode B berada di `.cache/kandidat/fraksi-2/tank-insinyur/`. Skala Recoil 8 elmo/m. Dua GLB standar menyimpan albedo, normal, ORM, dan emisi untuk model hidup. Peta mentah mencakup mask tim dan height 16-bit. Varian Recoil memakai atlas warna, mask tim, emisi, dan reflektivitas. Normal, roughness, dan height tetap tersedia di paket sumber tekstur.

| Model | Segitiga GLB standar | Segitiga tersimpan Recoil | Segitiga tampil Recoil | Byte GLB standar / Recoil |
| --- | ---: | ---: | ---: | ---: |
| Hidup | 5.684 | 5.684 | 3.992 saat diam atau berjalan, 4.004 saat kerja | 6.520.292 / 431.836 |
| Bangkai | 1.324 | 1.324 | 1.324 | 2.780.156 / 91.984 |

Ekspor menjaga 14 bagian, posisi pivot, batas fisik, dan hierarki `lengan_kerja → boom → nano`. Delapan fase track per sisi diambil dari shape key Blender. Tiap fase memakai muka luar dari 60 rusuk patin, sehingga sisi patin lebih pipih dari dekat. Sembilan poros menjadi 18 bagian roda agar kecepatan kiri dan kanan dapat mengikuti belokan. Lampu kerja menjadi bagian terpisah yang tampil selama pembangunan.

Ulangi dari `tank-insinyur-f2-bangkai.blend` dengan `ekspor_tank_insinyur_f2.py` di Blender. Jalankan `siapkan_recoil_tank_insinyur_f2.py` dan `uji_recoil_tank_insinyur_f2.py` dengan Python. Uji memakai salinan Central Hill dan definisi unit sementara untuk menjalankan perintah jalan dan bangun Gardu. Skala, posisi, serta hitungan per bagian tercatat dalam `geometri.json` dan `hasil-cek.json`.

Uji grafis menampilkan biru, merah, dan kuning. Sampel berjalan menempuh 54,05 elmo dan mencatat 113 pergantian fase track serta perubahan matriks roda. Gardu mencapai progres 66,7% sebelum perintah berhenti. Saat bekerja, soket turun 7,08 elmo dan efek konstruksi keluar dari kepala alat. Sesudah berhenti, lengan kembali dan lampu padam. [Pratinjau Recoil](../.cache/kandidat/fraksi-2/tank-insinyur/recoil-review.jpg) · [Log uji](../.cache/kandidat/fraksi-2/tank-insinyur/uji-recoil.log)

Untuk integrasi batch nanti, model dan sidecar berada di `recoil/objects3d/`, tekstur di `recoil/unittextures/`, skrip unit `tank_insinyur_f2.lua` menuju `scripts/`, dan `tank_insinyur_f2-rig.lua` menuju `gamedata/`. Rig tersebut perlu satu entri untuk `tank_insinyur_f2` di tabel yang dipakai skrip gerak kendaraan. Statistik dan opsi konstruksi pada salinan uji hanya untuk pengujian aset. [Manifest kandidat](../.cache/kandidat/fraksi-2/tank-insinyur/manifest-kandidat.json) · [Hitungan ekspor](../.cache/kandidat/fraksi-2/tank-insinyur/hasil-cek.json)

Paket yang disetujui sudah disalin ke batch Fraksi 2. Semua 38 berkas cocok dengan sumber melalui SHA-256. [Manifest dalam batch](../.cache/kandidat/fraksi-2/batch-recoil/tank-insinyur/manifest-kandidat.json)
