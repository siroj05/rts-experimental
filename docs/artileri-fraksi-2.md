# Artileri Fraksi 2

**28 November 2026.** Kandidat Mode B untuk penilaian blockout, track, dan skala. Sasis, rumah laras, serta laras berasal dari `tank-artilery-f2.blend` buatan user. Camo piksel prosedural menggunakan [palet Fraksi 2](camo-piksel-fraksi-2.md). Model dan camo memakai sumber internal proyek.

| Bagian | Segitiga |
| --- | ---: |
| Sasis dan rumah laras | 128 |
| Laras | 508 |
| Enam poros dengan dua roda per poros | 1.104 |
| Track kiri | 848 |
| Track kanan | 848 |
| **Total** | **3.436** |

Usulan skala seragam **1,27×**. Ukuran **6,35 × 4,05 × 5,04 m** (panjang × lebar × tinggi sampai pucuk laras). Panjang sasis 6,30 m. Barisan menyediakan Medium Tank Fraksi 2 sebagai pembanding 1:1. Pivot model di tengah dasar, Z minimum 0 m, dan depan +Y.

Setiap sisi memiliki **empat roda jalan, dua roda ujung yang lebih kecil dan terangkat, satu sabuk tertutup, dan 56 patin**. Roda dibuat ulang dengan 12 sisi mengikuti diameter dan urutan sumber. Roda dan track diturunkan bersama **10 cm pada skala kandidat** untuk memberi ruang di bawah sasis. Pemeriksaan BVH pada pose simpan tidak menemukan perpotongan roda atau track dengan sasis. Celah radial antara roda dan sisi dalam sabuk 16,2–19,1 mm.

Laras berada pada sudut netral sumber **35,8°**. Titik pivot sementara `(0, −0,352, 3,253) m` dan soket moncong `(0, 1,793, 4,798) m` dalam koordinat Blender. Rumah laras masih menyatu dengan sasis. Rentang elevasi, rig, detail roda, strip tim, dan atlas PBR menyusul setelah bentuk dan skala dinilai. Ekspor final dan integrasi menjadi bagian Claude sesuai arahan user.

[Sumber user](../../blender-assets/fraksi-2/tank-artilery-f2.blend) · [Salinan Blender](../../blender-assets/fraksi-2/tank-artilery-f2-review/tank-artilery-f2-blockout.blend) · [Render RTS](../../blender-assets/fraksi-2/tank-artilery-f2-review/artileri-f2-rts.png) · [Tampak samping](../../blender-assets/fraksi-2/tank-artilery-f2-review/artileri-f2-samping.png) · [Barisan 1:1](../../blender-assets/fraksi-2/tank-artilery-f2-review/artileri-f2-barisan.png)

Salinan tahap ini berukuran 10.092.909 byte. Berkas `laporan-blockout.json` mencatat SHA-256 sumber, batas model, dan waktu render. Jalankan `buat_blockout_artileri_f2.py` dari sumber Blender untuk membuat ulang versi penilaian.

## Detail dan rig untuk penilaian

Atap mendapat palka, kisi mesin, dan dua strip warna tim. Dua visor dipasang di muka rumah laras, dua lampu putih kebiruan di dek depan, panel inspeksi di samping, dan tutup hub pada 12 roda. Camo tetap menggunakan material prosedural. Bentuk utama sasis dan laras dipertahankan.

Total **4.168 segitiga**. Badan 524, laras 508, enam poros roda 1.440, track kiri 848, dan track kanan 848. Dimensi netral **6,42 × 4,14 × 5,04 m** (panjang × lebar × tinggi). Lampu dan panel menambah sekitar 7 cm pada panjang dan 9 cm pada lebar. File Blender 10.182.165 byte.

Demo **184 frame pada 24 fps**. Model maju 2,6 m, berhenti untuk memperlihatkan elevasi, lalu mundur ke posisi awal. Roda dan patin memakai satu nilai jarak tempuh. Rumah laras tetap. Usulan elevasi absolut **18°–60°** dari netral 35,79°, setara rotasi lokal X **−17,79° hingga +24,21°**. Tinggi moncong 4,07 m dan 5,54 m pada kedua ujung gerak. Soket berada pada ujung laras dan mengikuti elevasi.

Pemeriksaan ulang setelah file dibuka menguji 15 pose demo, perpotongan track dengan sasis selama gerak, bagian laras di luar rumah pada 85 sudut dengan interval 0,5°, serta soket pada 12 kombinasi pose dan kemiringan sasis ±12°. Pangkal laras duduk di dalam rumah; pengujian perpotongan dimulai 10 cm dari pivot. Atlas PBR dan penggabungan mesh game menyusul setelah penilaian.

[File demo Blender](../../blender-assets/fraksi-2/tank-artilery-f2-review/tank-artilery-f2-detail-rig.blend) · [Render RTS](../../blender-assets/fraksi-2/tank-artilery-f2-review/artileri-f2-detail-rts.png) · [Elevasi 18°](../../blender-assets/fraksi-2/tank-artilery-f2-review/artileri-f2-elevasi-18.png) · [Elevasi 60°](../../blender-assets/fraksi-2/tank-artilery-f2-review/artileri-f2-elevasi-60.png)

Jalankan `buat_detail_rig_artileri_f2.py` dari salinan blockout untuk membuat ulang tahap ini. `laporan-detail-rig.json` mencatat pose, koordinat, ukuran, hitungan, dan waktu render.

## Mesh game untuk penilaian

Mesh digabung dari **59 menjadi 10 bagian** dan tetap **4.168 segitiga**. Badan dan sabuk statis 1.100, laras 508, enam poros roda masing-masing 240, dan patin bergerak 560 per sisi. Transform lokal semua mesh identitas. Dimensi netral **6,42 × 4,14 × 5,04 m**. File Blender berukuran 10.118.017 byte.

Penggabungan menggunakan `acuan-detail-rig-dari-sesi.blend`, salinan sesi Blender aktif saat user menyetujui tahap sebelumnya. Audit pembukaan ulang mencocokkan matriks pivot, animasi patin, dan soket pada **23 pose**, termasuk elevasi 18° dan 60° dengan kemiringan sasis ±12°. Selisih posisi verteks maksimum 0,000000246 m dan selisih normal maksimum 0,00000317. Tiap track mempertahankan 17 shape key dan 56 kelompok patin.

UV sementara sasis dan laras dilepas karena material tahap ini memakai camo prosedural berbasis atribut posisi. Strip tim serta tampilan panel terjaga di render. UV atlas, bake PBR dan height menyusul setelah penilaian.

[Demo Blender](../../blender-assets/fraksi-2/tank-artilery-f2-review/tank-artilery-f2-mesh-game.blend) · [Render RTS](../../blender-assets/fraksi-2/tank-artilery-f2-review/artileri-f2-mesh-rts.png) · [Render elevasi](../../blender-assets/fraksi-2/tank-artilery-f2-review/artileri-f2-mesh-elevasi.png) · [Laporan audit](../../blender-assets/fraksi-2/tank-artilery-f2-review/laporan-mesh-game.json)

## UV dan bake PBR untuk penilaian

Sepuluh bagian memakai satu atlas **2048²**. Sembilan PNG terkemas di `.blend` dan tersedia terpisah di `tekstur-artileri-f2/`. Petanya mencakup base color, normal, ORM, emisi, mask tim, AO, roughness, metallic, dan height grayscale **16-bit**. Normal mikro dibuat dari gradien height. Pengujian ORM mencocokkan masing-masing kanal dengan peta AO, roughness, dan metallic. Strip tetap memakai mask tim di atap. Emisi terpisah untuk visor dan lampu.

Audit UV mencatat **0 piksel tumpang tindih**, cakupan **2.237.678 piksel (53,35%)**, kepadatan rata-rata 98,63 texel/m, jarak antarpulau 5 piksel, dan margin bake 4 piksel. Pembukaan ulang mencocokkan 9 PNG terkemas dengan file mentah. Geometri tetap **4.168 segitiga**. Pivot, soket, patin dan triangulasi cocok di 23 pose, termasuk kemiringan sasis ±12°. File Blender berukuran 22.718.268 byte.

Tiga warna strip terlihat pada render biru, merah, dan kuning. Relief mikro tampak samar dari kamera RTS. Tahap ini siap dinilai sebelum membuat bangkai.

[File Blender](../../blender-assets/fraksi-2/tank-artilery-f2-review/tank-artilery-f2-tekstur.blend) · [Tiga warna tim](../../blender-assets/fraksi-2/tank-artilery-f2-review/artileri-f2-bake-warna-tim.jpg) · [Pose elevasi](../../blender-assets/fraksi-2/tank-artilery-f2-review/artileri-f2-bake-elevasi.png) · [Laporan bake](../../blender-assets/fraksi-2/tank-artilery-f2-review/laporan-bake.json)

Jalankan `bake_artileri_f2.py` dari tahap mesh game untuk membuat ulang atlas.

## Bangkai untuk penilaian

Bangkai diturunkan dari salinan sesi tekstur yang disetujui. Atap jebol di sekitar ruang mesin, palka bergeser, laras patah berongga, dan track kiri putus dengan tiga patin tercecer di depan. Camo masih tampak samar di bawah jelaga. Rongga atap dan area pangkal laras lebih gelap.

Satu mesh statis dengan **996 segitiga (23,9% model hidup)**. Ukuran **6,41 × 4,05 × 3,72 m** (panjang × lebar × tinggi). Radius visual **3,744 m**, sama dengan batas model hidup pada pose netral. Pivot tetap di tengah dasar, Z=0 dan depan +Y. Jumlah segitiga masih di bawah target 25%. Detail roda dan sabuk disederhanakan, sehingga sisi track terlihat lebih rata dari dekat.

Atlas bangkai **1024²**, tujuh PNG terkemas dan tersedia di `tekstur-bangkai-artileri-f2/` (base, normal, ORM, AO, roughness, metallic, height 16-bit). UV lolos cek tumpang tindih dengan cakupan 454.286 piksel. Material statis hanya membaca base, normal, dan ORM. Lampu padam dan bangkai tidak memiliki mask warna tim, rig, atau soket.

File `tank-artilery-f2-bangkai.blend` (27.327.715 byte) menyimpan model hidup dan bangkai serta membuka barisan 1:1. Audit buka ulang memeriksa bangkai, UV, tujuh PNG, dan 23 pose model hidup. Root hidup `fx2_artileri`, root bangkai `fx2_artileri_bangkai`, keduanya memakai kunci kandidat `artileri_ringan_f2`. Untuk Claude saat ekspor, laras sudah dimodelkan pada elevasi netral 35,79°. Konversi sudut absolut ke rotasi lokal perlu memakai offset tersebut. Ekspor final dan integrasi dilakukan Claude setelah penilaian.

[File Blender](../../blender-assets/fraksi-2/tank-artilery-f2-review/tank-artilery-f2-bangkai.blend) · [Hidup dan bangkai 1:1](../../blender-assets/fraksi-2/tank-artilery-f2-review/artileri-f2-bangkai-barisan.png) · [Tampak dekat](../../blender-assets/fraksi-2/tank-artilery-f2-review/artileri-f2-bangkai-dekat.png) · [Laporan audit](../../blender-assets/fraksi-2/tank-artilery-f2-review/laporan-bangkai.json)

Jalankan `buat_bangkai_artileri_f2.py` dari `acuan-tekstur-dari-sesi.blend` untuk membuat ulang tahap ini.

## Serah terima ke Claude

**Disetujui user 28 November 2026** melalui pesan “setuju, bikin serah terimanya”. Pekerjaan Blender selesai. Ekspor final, pengujian di Recoil, dan integrasi roster diteruskan oleh Claude.

### Sumber ekspor

Gunakan `D:\code\GAME DEV\blender-assets\fraksi-2\tank-artilery-f2-review\tank-artilery-f2-bangkai.blend` untuk kedua varian. File membuka barisan pratinjau. Pilih scene produksi dan root di tabel saat ekspor. SHA-256 sumber final `03b647842c022e0ab1ae70b2895c9efcd167fbfc4f3bc1db422a4321ba2c0235`. [File Blender final](../../blender-assets/fraksi-2/tank-artilery-f2-review/tank-artilery-f2-bangkai.blend)

| Varian | Scene dan root | Segitiga | Atlas mentah |
| --- | --- | ---: | --- |
| Hidup, frame 1 | `Artileri F2 \| Bake PBR` · `fx2_artileri` | 4.168 | `tekstur-artileri-f2/`, 2048², 9 PNG |
| Bangkai statis | `Artileri F2 \| Bangkai` · `fx2_artileri_bangkai` | 996 | `tekstur-bangkai-artileri-f2/`, 1024², 7 PNG |

- Kunci kedua root `artileri_ringan_f2`. Nama target Recoil dari pemasang Fraksi 2 adalah `artileri-ringan-f2.glb` dan `artileri-ringan-f2-bangkai.glb`. Skala 8 elmo per meter, depan Blender +Y, pivot utama di tengah dasar.
- Bagian hidup terdiri dari `badan`, `laras`, enam poros `roda_0` sampai `roda_5`, serta `track_kiri` dan `track_kanan`. Sabuk tertutup menyatu dengan badan. Kedua roda pada satu poros memakai sumbu X yang sama. Radius poros ujung `roda_0` dan `roda_5` 0,384896 m, empat poros tengah 0,567500 m.
- Tiap sisi track punya 56 patin, 17 shape key termasuk pose awal, dan pitch 0,240697 m. `profil_yz` menyimpan lintasan dalam meter pada kontrol. `travel_sign=-1` membuat patin bawah mundur ketika sasis maju. Jika menggunakan salinan fase Recoil berisi 560 segitiga per sisi, dua fase menghasilkan 5.288 segitiga total. Tiga fase pada kepadatan yang sama menghasilkan 6.408 dan melampaui batas 6.000.
- Rumah laras menyatu dengan badan. Pivot laras `(0, −0,351624, 3,252623) m` dan anak `moncong` ber-offset lokal `(0, 2,144303, 1,545804) m` pada frame 1. Properti soket `weapon_socket=0` berarti indeks pertama. Periksa keberadaan properti saat mengekstrak.
- Laras pada frame 1 sudah mengarah **35,79°** dari horizontal. Rentang absolut **18°–60°** berarti rotasi lokal Blender X **−17,79° hingga +24,21°**. Jika memakai geometri frame 1, hitung delta terhadap 35,79° lalu terapkan konvensi tanda sumbu Recoil. Uji juga transisi kembali ke pose diam agar sudut idle padanan Fraksi 1 tidak menambah elevasi bawaan.

### Integrasi dan cek yang masih terbuka

1. Siapkan `manifest-kandidat.json` dengan aset hidup, bangkai, sidecar tekstur, serta rig hasil konversi. Audit dimensi, pivot, jumlah segitiga seluruh fase track, dan mask tim. Model, atlas, dan audit Blender sudah tersedia untuk pembanding.
2. Daftarkan paket di `PAKET` pada `tools/pasang_fraksi2.py` dan padanan `artileri_ringan_f2` → `artileri_ringan` di `gamedata/fraksi2.lua`. Ikuti jalur konversi ukuran, rig, potret, dan bangkai otomatis yang dipakai unit Fraksi 2 lain.
3. Audit kode yang masih memeriksa nama persis `artileri_ringan`, khususnya cabang `distant` dan pose idle di `scripts/unit_fraksi1.lua`, serta HUD jarak minimum. Saat dokumen ini dibuat, `gamedata/lontar.lua` menghasilkan sudut tembak 25°–55°, masuk rentang model. Cocokkan arah badan, elevasi, dan titik peluncuran melalui uji tembakan dari jarak dekat dan jauh dalam jangkauan.
4. Uji produksi dari Vehicle Factory Fraksi 2, gerak track dan roda, warna tim, penggantian bangkai, serta perilaku bidik di tanah datar dan miring. Model Blender telah lulus audit UV dan PNG terkemas, 23 pose pascabake, serta pengecekan 85 sudut laras pada tahap rig. Verifikasi Recoil menjadi bagian integrasi.
