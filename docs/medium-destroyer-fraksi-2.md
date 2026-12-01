# Medium Tank Destroyer Fraksi 2

**28 November 2026.** Kandidat Mode B, tahap blockout dan pemasangan track. Bentuk sasis, ruang depan laras, pelat samping, dan laras berasal dari `medium-destroyer-f2.blend` buatan user. Cat piksel prosedural memakai palet barisan Fraksi 2. Permukaan laras dan track memakai baja gelap.

| Bagian | Segitiga |
| --- | ---: |
| Sasis, rumah laras, dan pelat samping | 224 |
| Laras | 508 |
| Sebelas poros, masing-masing dua roda | 2.024 |
| Track kiri | 848 |
| Track kanan | 848 |
| **Total** | **4.452** |

Usulan skala **1,27×** dari sumber secara seragam. Dimensi **10,078 × 3,602 × 3,027 m** (panjang dengan laras × lebar × tinggi). Panjang badan 7,055 m. Medium Tank pembanding berukuran 9,647 × 3,885 × 3,809 m. Pivot utama berada di tengah dasar sasis, Z minimum 0 m, dan depan +Y. Laras memakai poros dari posisi asalnya sebagai penanda sementara.

Setiap sisi memakai sembilan roda jalan, dua roda ujung, sabuk tertutup, dan 56 patin. Posisi dan diameter roda mengikuti sumber setelah skala, dan profil track menanjak ke dua roda ujung yang memang lebih tinggi. Roda disederhanakan menjadi 12 sisi. Jarak radial dari sabuk dalam ke lingkaran roda 17,3–19,1 mm. Cek setelah file dibuka ulang mengonfirmasi hitungan, batas model, sabuk tertutup, semua kelompok patin, segitiga berluas positif, dan sumber cocok dengan SHA-256. Sabuk dan patin tidak berpotongan dengan sasis atau pelat samping pada pose simpan.

Kandidat masih berupa blockout. Pelat samping menutup bagian tengah roda dan pola warna tim belum ditempatkan. Setelah penilaian bentuk dan skala, lanjut ke rig roda dan track serta detail per bagian.

[Sumber user](../../blender-assets/fraksi-2/medium-destroyer-f2.blend) · [File penilaian Blender](../../blender-assets/fraksi-2/medium-destroyer-f2-review/medium-destroyer-f2-blockout.blend) · [Render RTS](../../blender-assets/fraksi-2/medium-destroyer-f2-review/medium-destroyer-f2-rts.png) · [Tampak samping](../../blender-assets/fraksi-2/medium-destroyer-f2-review/medium-destroyer-f2-samping.png) · [Barisan 1:1](../../blender-assets/fraksi-2/medium-destroyer-f2-review/medium-destroyer-f2-barisan.png)

Jalankan `buat_blockout_medium_destroyer_f2.py` dari file sumber untuk mengulang pembuatan. `laporan-blockout.json` memuat ukuran, hitungan per bagian, hash sumber, dan waktu render.

## Detail dan rig untuk penilaian

Atap mendapat palka, kisi mesin, dan dua strip tim. Visor, lampu, serta pelat servis ditambahkan di depan. Bracket kecil dipasang di pelat samping. Rumah laras menyatu dengan sasis dan laras bergerak hanya pada sumbu elevasi. Camo prosedural tetap memakai resep Fraksi 2.

Total **4.920 segitiga**. Badan 692, laras 508, 11 poros roda 2.024, track kiri 848, dan track kanan 848. Dimensi pose netral **10,078 × 3,652 × 3,175 m** (panjang × lebar × tinggi). Bracket menambah 5 cm pada lebar total dan detail atap menambah 15 cm pada tinggi. File Blender tersimpan 10.206.466 byte.

Demo 180 frame pada 24 fps memuat gerak maju 2,3 m, berhenti, elevasi **−4° hingga +14°**, lalu mundur ke titik awal. Putaran 22 roda dan fase 56 patin per sisi mengikuti satu jarak tempuh. Soket berada di ujung laras pada posisi netral sekitar **(0, 6,550, 2,264) m**. Tinggi soket di elevasi atas dan bawah masing-masing 3,257 m dan 1,978 m.

Pembukaan ulang lulus untuk 15 pose. Patin bawah bergeser ke belakang saat unit maju, berhenti bersama roda pada jeda, dan pulih ke fase awal. Bagian laras di depan dudukan dan patin lulus cek perpotongan terhadap sasis pada pose uji. Soket tetap di ujung saat sasis dimiringkan ±12° ke depan, belakang, dan kedua sisi pada empat pose. Bagian pangkal laras berada di dalam dudukan. Permukaan masih memakai material prosedural tahap review.

Jalankan `buat_detail_rig_medium_destroyer_f2.py` dari file blockout untuk membuat ulang tahap ini. `laporan-detail-rig.json` memuat pose, ukuran, hitungan, dan waktu render. [File demo Blender](../../blender-assets/fraksi-2/medium-destroyer-f2-review/medium-destroyer-f2-detail-rig.blend) · [Detail kamera RTS](../../blender-assets/fraksi-2/medium-destroyer-f2-review/medium-destroyer-f2-detail-rts.png) · [Pose elevasi](../../blender-assets/fraksi-2/medium-destroyer-f2-review/medium-destroyer-f2-elevasi.png)

## Mesh game untuk penilaian

Sebanyak 65 mesh digabung menjadi **15 mesh dengan 4.920 segitiga**. Badan mencakup detail statis dan dua sabuk tertutup, total 1.268 segitiga. Laras 508, sebelas poros roda 2.024, dan kedua mesh patin bergerak 1.120. Transform lokal mesh sudah identitas. Dimensi pose netral tetap **10,078 × 3,652 × 3,175 m** (panjang × lebar × tinggi).

Pemeriksaan sebelum dan sesudah menguji 15 frame animasi dan empat kemiringan sasis ±12°. Pivot, posisi soket, dan bentuk patin cocok pada 19 pose. Selisih posisi vertex terbesar 0,000000169 m. Normal, slot material, dan atribut camo per vertex cocok dalam toleransi. Tiap track tetap memakai 17 shape key dan 56 kelompok patin. Buka ulang file mengulang audit 19 pose.

UV sementara dari empat mesh sumber dilepas pada kandidat karena material prosedural memakai atribut posisi. Atlas PBR dikerjakan pada tahap berikutnya. File mesh game berukuran 10.103.289 byte. Jalankan `gabung_mesh_medium_destroyer_f2.py` dari file detail untuk mengulang kerja. `laporan-mesh-game.json` memuat hitungan, ukuran, dan hasil audit pose. [File Blender](../../blender-assets/fraksi-2/medium-destroyer-f2-review/medium-destroyer-f2-mesh-game.blend) · [Render RTS](../../blender-assets/fraksi-2/medium-destroyer-f2-review/medium-destroyer-f2-mesh-rts.png) · [Pose elevasi](../../blender-assets/fraksi-2/medium-destroyer-f2-review/medium-destroyer-f2-mesh-elevasi.png)

## Revisi poros elevasi

Poros sumbu X lokal dipindah 0,627 m ke belakang, dari posisi **(0, 2,446, 2,264) m** ke **(0, 1,819, 2,264) m** di tengah blok yang ditandai user. Sebanyak 28 segitiga blok dipindah dari mesh badan ke mesh laras. Blok, laras, dan soket kini berputar bersama pada batas **−4° hingga +14°**. Pada pose netral, posisi moncong dan ukuran model cocok dengan versi sebelum revisi dalam toleransi 1 mikrometer.

Model berisi **15 mesh dan 4.920 segitiga**. Badan 1.240 segitiga dan gabungan blok serta laras 536. Camo tetap melekat pada blok saat bergerak. Gerak roda, patin, dan sasis dicocokkan pada 19 pose, termasuk empat kemiringan ±12°. Bagian blok dan laras yang terlihat di depan dudukan lolos cek perpotongan pada 37 sudut dengan langkah 0,5°. Celah bawah blok tampak saat laras terangkat.

Versi revisi menjadi acuan bake setelah disetujui. Jalankan `revisi_poros_laras_medium_destroyer_f2.py` dari file mesh game untuk mengulang revisi. Ukuran file 10.101.050 byte. [File Blender](../../blender-assets/fraksi-2/medium-destroyer-f2-review/medium-destroyer-f2-mesh-game-revisi-poros.blend) · [Perbandingan tiga sudut](../../blender-assets/fraksi-2/medium-destroyer-f2-review/medium-destroyer-f2-poros-perbandingan.jpg) · [Laporan pengukuran](../../blender-assets/fraksi-2/medium-destroyer-f2-review/laporan-revisi-poros.json)

## UV dan bake PBR untuk penilaian

Mesh dengan poros revisi memakai satu atlas **2048²**. Kesembilan peta terkemas dan tersimpan sebagai PNG mentah. Atlas mencakup base color, normal, ORM, emisi, mask tim, AO, roughness, metallic, dan height grayscale 16-bit. Normal mikro diturunkan dari gradien height. Mask tim mencakup dua strip atap. Emisi mencakup lampu dan visor, dengan kanal terpisah dari mask tim.

Audit raster pada file yang dibuka ulang mencatat **0 piksel UV tumpang tindih**, cakupan 2.035.263 piksel atau 48,5%, dan kepadatan rata-rata 94,33 texel/m. Pack memakai jarak 5 piksel dan margin bake 4 piksel. Komponen ORM cocok dengan peta AO, roughness, dan metallic. Seluruh PNG terkemas cocok dengan file mentah.

Geometri tetap **15 mesh dan 4.920 segitiga**. Posisi vertex hasil evaluasi dan matriks bagian cocok sebelum dan sesudah bake di 19 pose. Audit juga mengulang uji jalur gerak bagian depan blok dan laras pada 37 sudut. Tanpa pembesaran, relief mikro tampak samar dari kamera RTS.

Jalankan `bake_medium_destroyer_f2.py` dari file mesh game revisi poros untuk mengulang tahap ini. Berkas Blender berukuran 21.934.747 byte. [File Blender](../../blender-assets/fraksi-2/medium-destroyer-f2-review/medium-destroyer-f2-tekstur.blend) · [Tiga warna tim](../../blender-assets/fraksi-2/medium-destroyer-f2-review/medium-destroyer-f2-bake-warna-tim.jpg) · [Pose elevasi](../../blender-assets/fraksi-2/medium-destroyer-f2-review/medium-destroyer-f2-bake-elevasi.png) · [Laporan audit](../../blender-assets/fraksi-2/medium-destroyer-f2-review/laporan-bake.json)

## Bangkai untuk penilaian

Bangkai diturunkan dari mesh dan atlas yang disetujui. Atap robek di sekitar kisi mesin, bagian kiri sasis penyok, blok laras miring, dan laras patah dengan ujung berongga. Pelat kiri tertekuk sehingga putusnya track terlihat dari samping. Lima patin tercecer dekat roda depan. Bekas gosong lebih pekat di rongga atap dan sekitar pangkal laras. Sisa pola camo masih terlihat.

Model memakai satu mesh statis dan satu material, **1.192 segitiga** (24,23% dari model hidup). Dimensi **7,119 × 3,626 × 3,152 m** (panjang × lebar × tinggi), dengan radius visual 3,931 m. Seluruh geometri berada dalam batas tapak sasis model hidup. Pivot tetap di titik asal sasis, lantai Z=0, skala 1, dan depan +Y.

Atlas PBR 1024² mencakup base color, normal, ORM, AO, roughness, metallic, dan height 16-bit. Emisi, warna tim, dan soket dilepas dari bangkai. Pembukaan ulang meloloskan audit mesh statis, UV tanpa tumpang tindih, ketujuh PNG terkemas, serta 19 pose model hidup. Pada tampak dekat, roda dan rusuk patin yang tersisa terlihat lebih sederhana.

Jalankan `buat_bangkai_medium_destroyer_f2.py` dari versi bertekstur untuk mengulang tahap ini. Hitungan per bagian, ukuran file, waktu render, serta batas geometri ada di laporan. [File Blender](../../blender-assets/fraksi-2/medium-destroyer-f2-review/medium-destroyer-f2-bangkai.blend) · [Render RTS](../../blender-assets/fraksi-2/medium-destroyer-f2-review/medium-destroyer-f2-bangkai-rts.png) · [Tampak dekat](../../blender-assets/fraksi-2/medium-destroyer-f2-review/medium-destroyer-f2-bangkai-dekat.png) · [Barisan 1:1](../../blender-assets/fraksi-2/medium-destroyer-f2-review/medium-destroyer-f2-bangkai-barisan.png) · [Laporan](../../blender-assets/fraksi-2/medium-destroyer-f2-review/laporan-bangkai.json)

## Ekspor kandidat dan uji Recoil

Paket Mode B berada di `.cache/kandidat/fraksi-2/medium-destroyer/` dengan kunci `medium_tank_destroyer_f2`. Skala model Recoil 8 elmo/m. GLB standar mengemas albedo, normal, ORM, dan emisi pada model hidup. Paket tekstur mentah mencakup mask tim dan height 16-bit. Shader standar Recoil mengambil albedo dan mask tim dari tex1, serta emisi dan reflektivitas dari tex2. Normal dan roughness tersedia di atlas sumber.

| Model | Segitiga GLB standar | Segitiga tersimpan Recoil | Segitiga tampil Recoil | Ukuran standar / Recoil (byte) |
| --- | ---: | ---: | ---: | ---: |
| Hidup | 4.920 | 5.592 | 4.024 | 5.164.216 / 436.508 |
| Bangkai | 1.192 | 1.192 | 1.192 | 2.601.316 / 80.960 |

Ekspor mempertahankan poros blok pangkal, posisi netral moncong, batas model, dan 15 bagian pada GLB standar. Recoil memisahkan roda kiri dan kanan untuk putaran saat berbelok. Sabuk tetap mengikuti sasis dan satu dari delapan fase patin per sisi tampil. Fase diturunkan langsung dari shape key Blender. Patin Recoil memakai permukaan atas dua segitiga per patin sehingga tepinya lebih pipih dari dekat.

Uji grafis memakai salinan Central Hill. Model biru, merah, kuning, dan bangkai tampil. Perintah jalan menggeser unit **93,99 elmo** dan mencatat **182 pergantian fase track** serta perubahan matriks roda. Selama elevasi, jarak dari poros ke soket tetap **37,852 elmo**. Moncong naik **9,157 elmo** pada +14° dan turun **2,640 elmo** pada −4°. Elevasi dipicu oleh skrip uji visual. Statistik, perilaku membidik, dan tembakan masuk tahap integrasi. [Pratinjau Recoil](../.cache/kandidat/fraksi-2/medium-destroyer/recoil-review.jpg) · [Log uji](../.cache/kandidat/fraksi-2/medium-destroyer/uji-recoil.log)

Untuk mengulang, jalankan `ekspor_medium_destroyer_f2.py` dari `medium-destroyer-f2-bangkai.blend`, lalu jalankan `siapkan_recoil_medium_destroyer_f2.py` dan `uji_recoil_medium_destroyer_f2.py` dengan Python. Rig siap dimasukkan sebagai entri aset baru pada tabel yang dibaca skrip kendaraan saat integrasi. Paket sudah tercatat di batch Fraksi 2. Seluruh 37 berkas salinan cocok dengan SHA-256 paket yang diuji. [Manifest dalam batch](../.cache/kandidat/fraksi-2/batch-recoil/medium-destroyer/manifest-kandidat.json) · [Hitungan ekspor](../.cache/kandidat/fraksi-2/medium-destroyer/hasil-cek.json)
