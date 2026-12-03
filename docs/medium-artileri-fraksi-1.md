# Artileri Fraksi 1

## Blockout untuk penilaian

Sumber model adalah `medium-artilery-tank-f1.blend` buatan user. Foto kiriman user menjadi acuan susunan track dan pelindung baja. Geometri tambahan dimodelkan di Blender dan memakai material dasar buatan proyek.

Track melingkar mengikuti 13 poros dengan profil menanjak di kedua ujung dan 45 patin per sisi. Satu roller atas pada sumber punya pasangan yang ditambahkan lewat pencerminan. Roda dibuat ulang dengan 12 sisi mengikuti pusat poros dan diameter sumber. Empat pelat baja per sisi menutupi sebagian roda. Bibir track dan beberapa hub masih tampak dari samping.

| Bagian | Segitiga |
| --- | ---: |
| Sasis, rumah laras, dan laras sumber | 2.256 |
| Roda | 1.144 |
| Sabuk dan patin, dua sisi | 1.840 |
| Cover, lis, dan pengunci, dua sisi | 728 |
| Total | **5.968** |

| Model pada barisan 1:1 | Panjang × lebar × tinggi (m) |
| --- | --- |
| Artileri Ringan F1 | 4,49 × 2,70 × 2,52 |
| Artileri F1 baru | 7,18 × 2,94 × 2,66 |
| Medium Tank F1 | 7,90 × 4,28 × 4,27 |

Pada salinan blockout depan sudah menghadap +Y, transform rotasi dan skala mesh sudah di-apply, dan pivot `(0, 0, 0)` berada di tengah tapak track. Bentang track 4,53 × 2,58 m. Skala usulan saat ini 1,00× dari sumber. Ukuran panjang pada tabel mencakup laras dalam pose simpan.

Pemeriksaan mesh menemukan sabuk tertutup di kedua sisi, tanpa perpotongan roda dengan track atau patin dengan pelindung pada pose simpan. Keempat dudukan cover menyentuh sasis. Ketinggian minimum tepat di Z=0. Warna cover masih bahan pratinjau. Elevasi, animasi jalan, UV, dan bake menunggu penilaian skala.

- [Sumber Blender](../../blender-assets/fraksi-1/medium-artilery-tank-f1.blend)
- [Salinan blockout](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/medium-artilery-tank-f1-blockout.blend)
- [Tampak samping](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/pratinjau-track-samping.png)
- [Barisan RTS](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/barisan-artileri-f1-rts.png) dan [barisan dari atas](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/barisan-artileri-f1-atas.png)
- [Audit blockout](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/laporan-blockout.json)

## Detail dan rig untuk penilaian

Bagian atas mendapat dua strip warna tim, kisi pendingin, pelat dan pegangan servis, serta satu sel teal. Warna feldgrau dan permukaan baja di salinan ini masih untuk pratinjau. Roda memakai 10 sisi. Bibir bawah dek yang tertutup sasis dinaikkan sekitar 8,8 cm agar bebas dari jalur patin atas. Permukaan atas dek dan posisi poros dipertahankan.

| Bagian | Segitiga |
| --- | ---: |
| Sasis, rumah laras, cupola dan detail baru | 868 |
| Laras, blok moncong, batang dan klem | 1.580 |
| Roda | 936 |
| Sabuk dan patin | 1.840 |
| Cover, lis, dan pengunci | 728 |
| Total | **5.952** |

Ukuran pada frame 1 **7,18 × 2,94 × 2,71 m** (P × L × T). Pivot utama di tengah dasar, Z minimum 0 m, depan +Y. Pivot lokal laras `(0,0041, −0,1500, 2,0500) m`. Titik moncong pada pose netral `(0,0041, 4,4643, 1,9064) m` dalam koordinat Blender. Root `fx1_medium_artileri`. Bagian rig `badan`, `laras`, `roda_0` sampai `roda_12`, `track_kiri`, dan `track_kanan`. Soket `moncong` mengikuti laras.

Demo **194 frame pada 24 fps** maju 2,7 m, berhenti untuk memperlihatkan elevasi 60° dan 15°, lalu mundur ke posisi awal. Rumah laras statis. Elevasi dalam demo adalah usulan **0°–60°** di sumbu X lokal. Roda dan patin memakai kontrol jarak yang sama. Sabuk dasar statis dan tiap set patin punya 32 fase deformasi untuk Blender. Format animasi ekspor masih perlu diproses pada tahap kandidat Recoil.

Uji mesh mencakup 194 frame, termasuk sinkronisasi roda dan patin serta celah track terhadap sasis dan cover. Pemeriksaan elevasi memeriksa 121 sudut dengan selang 0,5° terhadap sasis, cupola dan permukaan luar rumah laras. Sekat dudukan internal dikecualikan dari uji elevasi. Uji saat .blend dibuka ulang lulus untuk kedua track dan pose elevasi. Evaluasi adegan satu unit rata-rata 1,29 ms per frame. Render Workbench 1.400 × 920 sekitar 0,15 detik per gambar. File Blender 13.809.314 byte. Bake PBR dan penggabungan mesh ekspor menyusul setelah penilaian.

- [Demo Blender](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/medium-artilery-tank-f1-detail-rig.blend)
- [Render RTS](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/artileri-f1-detail-rts.png), [tampak samping](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/artileri-f1-detail-samping.png), dan [elevasi 60°](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/artileri-f1-elevasi-60.png)
- [Audit detail dan rig](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/laporan-detail-rig.json)

## Mesh game untuk penilaian

Geometri digabung dari **46 menjadi 17 mesh**. Cover dan sabuk dasar masuk ke `badan`. Laras, 13 poros roda, dan patin kiri serta kanan masing-masing tetap punya kontrol sendiri. Semua mesh memakai transform lokal identitas terhadap kontrol bagiannya. Atlas UV belum dibuat. UV sementara dari primitif dilepas karena material pratinjau tidak membacanya.

| Bagian | Segitiga |
| --- | ---: |
| Badan, cover dan sabuk dasar | 1.956 |
| Laras | 1.580 |
| 13 poros roda | 936 |
| Patin kiri dan kanan | 1.440 |
| Total | **5.912** |

Pembersihan membuang 40 segitiga berluas nol dari rumah laras. Uji mencocokkan koordinat dan material setiap segitiga berluas positif sebelum dan setelah pembersihan. Ukuran netral tetap **7,18 × 2,94 × 2,71 m**, dengan dasar Z=0, depan +Y, dan elevasi Blender 0°–60°. Selisih posisi penggabungan kurang dari 0,000001 m pada 23 pose pemeriksaan geometri.

Audit setelah membuka ulang file lulus untuk **210 pose**. Audit mencakup 194 frame demo dan 16 pose sampel dengan kemiringan sasis ±12° pada sumbu X atau Y. Matriks pivot, elevasi, dan soket cocok dengan snapshot sumber. Kedua track mempertahankan 32 fase dan 45 grup patin per sisi. Deviasi posisi patin kurang dari 0,000001 m. Strip `FX1_TEAM_COLOR` dirender dalam warna biru, merah, dan kuning.

Salinan mesh game berukuran 14.071.596 byte. Evaluasi satu unit rata-rata 1,44 ms per pose di Blender. Render Workbench 1.400 × 920 sekitar 0,21–0,30 detik per gambar pada sesi ini. Tahap berikut setelah penilaian adalah UV dan bake PBR. Bentuk animasi track untuk ekspor Recoil masih perlu dikemas pada tahap kandidat.

- [Model dan demo Blender](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/medium-artilery-tank-f1-mesh-game.blend)
- [Tiga warna tim](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/artileri-f1-mesh-tiga-warna.jpg) dan [elevasi 60°](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/artileri-f1-mesh-elevasi.png)
- [Audit mesh game](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/laporan-mesh-game.json) dan [skrip penggabungan](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/gabung_mesh_artileri_f1.py)

## Cakar belakang

Dua cakar baja terlipat dengan dudukan digabung ke mesh `badan` sebagai aksesori statis. Cakar menambah 80 segitiga. Model tetap 17 mesh dengan total **5.992 segitiga**. Panjang netral naik dari 7,18 m ke **7,46 m** karena bibir cakar menonjol sekitar 28 cm dari ujung belakang sebelumnya. Lebar 2,94 m dan tinggi 2,71 m.

Dudukan menempel ke badan dan cakar. Aksesori menyisakan celah mendatar minimal 18,4 cm ke roda dan patin pada 194 frame demo. Audit buka ulang lulus untuk 210 pose rig. Material masih tahap pratinjau. Versi sebelumnya disimpan terpisah.

- [Blender dengan cakar](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/medium-artilery-tank-f1-mesh-game-cakar.blend)
- [Render belakang](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/artileri-f1-cakar-belakang.png) dan [tampak RTS](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/artileri-f1-cakar-rts.png)
- [Audit aksesori](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/laporan-cakar-belakang.json) dan [skrip](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/tambah_cakar_artileri_f1.py)

## UV dan bake PBR

Atlas tunggal **2048 × 2048** memakai loreng Fraksi 1 yang sudah disetujui. Cat hijau gelap dan cokelat tanah dipisahkan khaki. Pola berlanjut pada dek, rumah laras, pelat samping, dan cakar belakang. Celah panel servis di atap dan samping dipanggang ke base color, roughness, height, dan normal. Ada aus halus di tepi pelat serta debu ringan di bagian bawah. Pola dibake dari pose netral, lalu atlas mengikuti UV setiap bagian yang bergerak.

Sembilan PNG tersedia mentah dan terkemas di `.blend`. Peta `base` dan `emissive` tersimpan sebagai sRGB. Kanal `normal`, `orm`, `team`, `ao`, `roughness`, `metallic`, dan `height` dibaca sebagai data linear. `height.png` adalah grayscale **16-bit**. Kanal RGB ORM berturut-turut cocok dengan AO, roughness, dan metallic. Strip tim dan sel teal memiliki peta terpisah.

Audit atlas di Blender memeriksa **1.941.784 piksel UV** dengan nol tumpang tindih pada resolusi target. Kepadatan setara **109,65 texel/m**, jarak antar-pulau 5 piksel, dan margin bake 4 piksel. Mask tim menempati 6.729 piksel UV. Emisi menempati 1.008 piksel UV. Kedua peta tidak bertumpang tindih. File terkemas cocok byte demi byte dengan PNG mentah.

Audit pembukaan ulang mencocokkan 210 pose, termasuk gerak patin, poros roda, elevasi, dan soket. Total tetap **17 mesh dan 5.992 segitiga**. File `.blend` berukuran 33.890.359 byte. Render Eevee 1.440 × 1.000, 0,36–0,47 detik per gambar pada sesi ini. Cakupan cek tahap ini di Blender. Material dan kemasan fase track Recoil diuji saat kandidat ekspor dibuat.

- [File Blender dengan tekstur](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/medium-artilery-tank-f1-tekstur.blend)
- [Tiga warna tim](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/artileri-f1-bake-warna-tim.jpg), [tampak belakang](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/artileri-f1-bake-belakang.png), dan [elevasi 60°](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/artileri-f1-bake-elevasi.png)
- [PNG atlas mentah](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/tekstur-artileri-f1/), [audit](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/laporan-bake.json), dan [skrip bake](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/bake_artileri_f1.py)

### Revisi warna ujung laras

Blok moncong dibake ulang dengan bahan `F1 | Baja laras` dari tabung meriam. Patch memakai UV enam poligon blok yang sudah ada. Piksel atlas di luar area patch dan margin tetap sama, termasuk normal, emisi, dan mask tim. Revisi tetap 5.992 segitiga dan lolos 210 pose setelah dibuka ulang. Gunakan versi ini sebagai acuan tampilan untuk tahap berikutnya.

- [Revisi Blender](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/medium-artilery-tank-f1-tekstur-laras.blend), [render dekat](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/artileri-f1-laras-dekat.png), dan [render RTS](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/artileri-f1-laras-rts.png)
- [Atlas revisi](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/tekstur-artileri-f1-laras/) dan [audit](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/laporan-revisi-laras.json)

### Tiga strip tim pada laras

Mask tim dipindah dari pelat atap ke tiga strip melingkar di tengah laras. Lebar visual masing-masing 14 cm pada skala aset. Atap diloreng ulang mengikuti cat badan. Ujung laras memakai baja abu kebiruan dari revisi sebelumnya. Perubahan dibake ke atlas 2K dan model tetap **5.992 segitiga**. Audit setelah buka ulang lulus untuk 210 pose dan 4.762 piksel UV mask tim pada bagian laras. Model ini menjadi acuan tekstur terbaru.

- [File Blender](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/medium-artilery-tank-f1-tekstur-strip-laras.blend), [tiga warna tim](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/artileri-f1-strip-laras-warna-tim.jpg), dan [tampak dekat](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/artileri-f1-strip-laras-dekat.png)
- [Atlas revisi](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/tekstur-artileri-f1-strip-laras/) dan [audit](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/laporan-strip-laras.json)

## Bangkai statis

Bangkai diturunkan dari versi hidup dengan tiga strip tim di laras. Atap belakang jebol dengan bibir pelat terlipat dan rongga. Cupola miring, laras patah, rok kiri ambruk ke sisa track, dan tiga patin terlepas. Cakar kiri bengkok, cakar kanan masih terpasang, dan sel atap padam.

Satu mesh statis dan satu material. Geometri **1.486 segitiga** atau **24,8%** dari model hidup. Ukuran **5,22 × 2,84 × 2,69 m** (P × L × T), di dalam bentang model hidup tanpa laras. Pivot tengah dasar, Z minimum 0 m, depan +Y. Radius visual maksimum 3,06 m. Root `fx1_medium_artileri_bangkai` memakai `calon_kunci=medium_artileri` untuk tahap Blender.

Atlas bangkai **1024 × 1024** memadukan sisa cat dengan arang, korosi, dan garis patin yang dibake. Tujuh PNG tersedia mentah dan terkemas, termasuk height 16-bit. Material hanya membaca base, normal, dan ORM. Mask tim, emisi, soket, dan animasi hanya dipakai model hidup. UV bangkai lolos cek tumpang tindih pada 361.651 piksel yang terisi. Setelah dibuka ulang, tujuh tekstur terkemas cocok dengan PNG dan audit 210 pose model hidup tetap lulus. Preview saat ini pose rusak statis di Blender. Ekspor kandidat menjadi tahap berikutnya.

File Blender 38.423.483 byte. Bake 1K sekitar 3,13 detik. Render Eevee sekitar 0,35–0,53 detik per gambar di sesi ini.

- [Model hidup dan bangkai di Blender](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/medium-artilery-tank-f1-bangkai.blend), [barisan 1:1](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/artileri-f1-bangkai-barisan.png), dan [render dekat](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/artileri-f1-bangkai-dekat.png)
- [Atlas bangkai](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/tekstur-bangkai-artileri-f1/), [audit](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/laporan-bangkai.json), dan [skrip Blender](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/buat_bangkai_artileri_f1.py)

## Demo tembak Blender

File demo terpisah memakai model hidup dengan tiga strip tim di laras. Adegan `Artileri F1 | Demo tembak` memperlihatkan elevasi, recoil, kilatan moncong, jejak asap volume 3D yang hanyut, dan benturan tanah. Tiga kamera pindah otomatis mengikuti Timeline. Posisi awal proyektil cocok dengan soket setelah file dibuka ulang. Frame 32 menembak, frame 78 benturan, dan demo berjalan sampai frame 146 pada 24 fps. Lintasan dan timing diatur untuk pratinjau visual. Video sekitar 6,1 detik tanpa audio.

- [Adegan demo Blender](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/medium-artilery-tank-f1-demo-tembak.blend), [video](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/artileri-f1-demo-tembak.mp4), dan [audit](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/laporan-demo-tembak.json)

### Cat terkelupas dan karat tipis

Atlas 2K direvisi pada siku, tepi pelat, dan lipatan rumah laras, cover, serta cakar. Pada sisi tajam, cat terkelupas memperlihatkan baja. Oksida cokelat terkumpul di sebagian lipatan. Perubahan dibake ke base color, roughness, metallic, normal, dan height 16-bit. Kanal ORM mengikuti peta roughness dan metallic baru. Tiga strip tim, emisi, dan AO cocok byte demi byte dengan versi sebelumnya.

Salinan `.blend` memuat model dengan 5.992 segitiga. Audit buka ulang mencocokkan mesh dan UV, sembilan PNG terkemas, seluruh keyframe efek, serta keadaan efek dan kamera pada 12 frame demo. Pekerjaan memakai proses Blender latar belakang karena sesi Blender yang aktif sedang memuat file lain dengan perubahan belum disimpan.

- [Demo dengan cat aus](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/medium-artilery-tank-f1-demo-tembak-cat-aus.blend), [sebelum](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/artileri-f1-cat-aus-sebelum.png), [sesudah](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/artileri-f1-cat-aus-sesudah.png), dan [frame tembak](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/artileri-f1-cat-aus-tembak.png)
- [Atlas 2K](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/tekstur-artileri-f1-cat-aus/) dan [audit](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/laporan-cat-aus.json)

## Kandidat final (Claude, 2026-12-02)

✅ User 2026-12-02: "oke good, simpan final ini ke kandidat medium tank artillery f1". Kandidat ini menggabungkan tiga revisi yang disetujui user dari demo Blender.

**Aus versi RTS.** Atlas cat aus di atas hanya selebar 0,7–3,6 cm (1–4 texel pada 109,65 texel/m), jadi hilang dari kamera RTS (user: "tolong poles lagi biar keliatan dari kamera rts"). Pass baru memakai data tepi dan fungsi bake yang sama dengan pass sebelumnya:
- kelupasan tepi 2,5–10,5 cm, paling lebar di sudut;
- karat lipatan dan bintik karat diperlebar;
- lelehan karat 0,2–0,75 m di bawah tepi pelat tegak;
- inti karat cokelat gelap.

Area yang tersentuh 682.549 texel, sebelumnya 295.055. Tepi tetap terbaca pada zoom 20 m. Pada 34 m yang tersisa hanya garis tepi terang. Strip tim, emisi, dan AO tidak berubah. 🟡 Unit tampak lebih kotor daripada "aus tipis" di panduan gaya. Kalau terlalu berat, lelehan karat yang dikurangi lebih dulu.

**Recoil hanya tabung.** User menunjuk sambungan selongsong ke tabung: "harusnya ketika nembak meriamnya terdorong kebelakang dari sini, bukan semuanya". Laras dipotong pada y 1,72 m (ruang empty `laras`):
- `fx1_medium_artileri_laras` (1.282 segitiga) tetap di `laras`: sungsang, selongsong dengan bibirnya, dua recuperator, dan pita kuningan.
- Piece baru `fx1_medium_artileri_tabung` (298 segitiga) duduk di empty baru `tabung`, anak `laras`, dan mundur sepanjang Y lokal sejauh 0,23 m di demo. Soket `moncong` ikut pindah ke `tabung`.
- Saat mundur penuh ada celah ±2,6 cm di bibir selongsong yang tidak terlihat di render. Ekor sisipan pada demo tidak dipakai karena menambah 64 segitiga.

**Anggaran.** 18 mesh, **5.992 segitiga**, sama dengan sebelumnya dan masih di bawah batas 6.000.

- [Kandidat Blender](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/medium-artilery-tank-f1-kandidat.blend), [skrip simpan](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/simpan_kandidat_artileri_f1.py), [laporan](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/laporan-kandidat-final.json), dan [cek recoil](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/artileri-f1-kandidat-recoil.jpg)
- [Atlas aus RTS](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/tekstur-artileri-f1-cat-aus-rts/), [skrip bake](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/bake_aus_rts_artileri_f1.py), [banding RTS](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/artileri-f1-aus-rts-banding.jpg), dan [render dekat](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/artileri-f1-aus-rts-dekat.jpg)
- Demo final (tembak → debu hempasan → kena atap Medium Tank F1): [blend](../../blender-assets/fraksi-1/efek/artileri-hit-unit/artileri-kena-tank-demo.blend) dan [video](../../blender-assets/fraksi-1/efek/artileri-hit-unit/artileri-kena-tank-demo.mp4)

Belum dikerjakan: atlas bangkai versi aus RTS.

### Paket kandidat Recoil

✅ User 2026-12-02: "yaudah tolong kerjain paket kandidat ke recoil ya". Paket ada di [`.cache/kandidat/fraksi-1/medium-artileri/`](../.cache/kandidat/fraksi-1/medium-artileri/) dengan format yang sama seperti Heavy Tank F1. Isinya:
- dua GLB standar;
- atlas `tekstur-game` (aus RTS) dan `tekstur-bangkai`;
- `geometri.json` dan `fase-track-blender.json`;
- `recoil/`: GLB skala engine, sidecar, tex1/tex2, dan `medium_artileri-rig.lua`;
- `manifest-kandidat.json` dan `hasil-cek.json`.

Kunci unit `medium_artileri`. Ekspor memakai Blender latar belakang, sehingga sesi Blender user tidak disentuh.

| | Segitiga GLB | Tersimpan Recoil | Tampil per frame | GLB Recoil |
|---|---:|---:|---:|---:|
| Hidup | 6.000 | 6.000 | 4.920 | ±462 KB |
| Bangkai | 1.486 | 1.486 | 1.486 | 116.280 byte |

- **Track (revisi 2026-12-02).** User: "di game tracknya gapunya pola track". Versi awal memakai 8 fase dengan muka luar patin saja, sehingga track tidak punya profil dari samping. Versi sekarang:
  - 45 patin per sisi dengan **4 fase** dari shape key Basis, Fase 08, 16, dan 24 (langkah 5,5 cm, sama seperti Heavy Tank F1).
  - Tiap fase memuat muka luar patin ditambah ujung luar segilima yang disederhanakan jadi quad, 4 segitiga per patin, total 1.440 segitiga. Profil bergigi kini terlihat dari samping.
  - 🟡 Pola dilukis ke tex1 Recoil:
    - celah gelap di tepi depan/belakang patin;
    - batang grouser terang dengan bayangan;
    - ujung kiri/kanan sedikit gelap;
    - sabuk dasar di badan (≤ 10 cm dari patin) digelapkan.
- **Pantulan diredam.** Ujung track dan cakar belakang tampak putih seperti cermin di Recoil (user: "turunin"). Reflektivitas tex2 dikali 0,35 pada area berikut, sehingga nilai patin turun dari 113 ke 40 dan uji ulang tidak lagi menampakkan putih:
  - muka patin;
  - 909 segitiga badan di sekitar track (|x| > 0,6 m, tinggi < 1,4 m, ≤ 35 cm dari lintasan patin);
  - semua roda.
- **Rem moncong bulat (2026-12-02).** User: "yang diujung moncong itu tolong perbaiki biar ga kotak". Kotak 12 segitiga diganti drum 10 sisi tanpa tutup (20 segitiga) dengan r 0,170 m di belakang dan 0,165 m di depan, normal halus, dan UV sisi kotak lama. Ujung tabung bulat kini tampak di dalam drum. Model menjadi **6.000 segitiga**, tepat di batas inklusif. Skrip: [`ganti_rem_moncong_artileri_f1.py`](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/ganti_rem_moncong_artileri_f1.py).
- **Hierarki.** `badan → laras → tabung → moncong`. Rig berisi elevasi 0°..60° dan `recoil = {piece = "tabung", jarak = 1.84}` dalam elmo.
- **Pivot track.** Pivot track berada di titik asal model. Sisi kiri/kanan diambil dari nama, dan `jarak` (setengah lebar antar-track) dari rata-rata |x| patin.
- **Integrasi.** `scripts/unit_fraksi1.lua` masih memakai `Move(laras)` untuk recoil. Saat integrasi, skrip ini perlu memakai `rig.recoil.piece` jika ada. Uji fixture sudah membuktikan versi tersebut.

**Uji di salinan game (Central Hill, 1280×720).** Hasil: [pratinjau](../.cache/kandidat/fraksi-1/medium-artileri/recoil-review.jpg) dan [log](../.cache/kandidat/fraksi-1/medium-artileri/uji-recoil.log), dari skrip [`uji_recoil_artileri_f1.py`](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/uji_recoil_artileri_f1.py). Semua assert lulus tanpa error Lua, pada 430–490 fps:
- Tiga warna tim dan bangkai tampil.
- Jarak engsel ke moncong 36,932 elmo, cocok dengan Blender.
- Unit bergerak 62 elmo dengan roda berputar dan 172 pergantian fase track (versi 4 fase).
- Ada shot dekat dari samping untuk profil track.
- Elevasi 30° dan 60° tepat, dan engsel tidak bergeser.
- Recoil `tabung` 1,839 elmo, sementara selongsong diam.

**Kekurangan yang terlihat.**
- Screenshot elevasi diambil setelah `tabung` sudah dalam posisi mundur.
- Drum rem moncong bersisi 10, sehingga dari dekat garis sisinya masih terlihat.

Skrip: [ekspor (Blender)](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/ekspor_artileri_f1.py) dan [konversi Recoil](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/siapkan_recoil_artileri_f1.py). Soket `moncong` di file kandidat sempat jatuh ke pivot laras akibat bug skrip simpan. Soket sudah diperbaiki ke lokal (0; 4,6143; −0,1436) m di bawah `tabung`.

### Revisi keterbacaan track di Recoil

Pemilihan muka patin berdasarkan luas sempat mengambil bidang yang menghadap roda. Ekspor sekarang membentuk satu quad dari sudut luar setiap patin dengan normal menghadap keluar. `tex1` memberi satu rusuk baja melintang yang lebar dan celah gelap pada tapak serta ujung luar. Pola mengikuti semua empat fase pada kedua track.

Paket di folder kandidat berisi `recoil/objects3d/medium-artileri.glb` dan `recoil/unittextures/medium-artileri-tex1.png` hasil revisi. Uji di Central Hill 1280×720 memperlihatkan garis dari atas dan samping. Pada zoom RTS, garis paling jelas di bagian track yang keluar dari bawah lambung. Uji gerak mencatat 172 pergantian fase sejauh 62 elmo. Model tetap 6.000 segitiga tersimpan dan 4.920 per frame. Perbandingan biner mengonfirmasi bahwa perubahan geometri hanya menyentuh delapan bagian track. [Perbandingan sebelum dan sesudah](../.cache/kandidat/fraksi-1/medium-artileri/banding-track-recoil.png) · [Log uji](../.cache/kandidat/fraksi-1/medium-artileri/uji-recoil.log)

### Senjata burst 3 dan debu hempasan (uji salinan game, 2026-12-02)

✅ User 2026-12-02:
- "gua pengen tank ini sekali nembak beruntun 5x tapi ga selalu akurat tetap sasaran lagipulla damagenya area, setelah nembak beruntun 5x jeda 3 detik";
- revisi: "kurangin 3x aja, tiap tembakan jeda 1 detik, jeda untuk burstnya 3 detik, trus efect impact tembakan blum kebawa ke game".

✅ Statistik usulan Claude disetujui user 2026-12-02: "gua setuju statistiknya darinusulan lu, untuk ai nanti dulu".

| | Light Artillery | **Medium Artillery** |
|---|---:|---:|
| HP | 300 | 550 |
| Besi / energi | 200 / 675 | 360 / 1.260 |
| Waktu bangun | 20 s | 30 s |
| Laju / putar | 3 m/s, 90°/s | 2,8 m/s, 70°/s |
| Jangkauan | 120 m | 160 m (min 30 m, bersama Light) |
| Tembakan | 70, tiap 4 s | **3 × 75**, selang 1 s, jeda 3 s (siklus 5 s) |
| Area ledak | 6 m | 8 m |
| Sebaran titik jatuh | 0 | jari-jari 8 m pada 160 m, menyusut sebanding jarak |

Kunci record `medium_artileri`, senjata "Barrage Howitzer". Reload Recoil dihitung dari peluru pertama, jadi `jeda = 2 × 1 + 3 = 5`.

**Debu hempasan tembakan.** Resep `debu_tembak` dari demo Blender dipasang di `efek_tempur_v2.lua`:
- 34 gumpal cincin di bawah moncong, terdorong 2–7 m (lebih jauh ke depan);
- 14 gumpal dari kolong di keliling badan;
- 18 kerikil gelap.

Warna memakai tone debu krem (1,4). Ukuran awan ×1,6 dari demo, seperti debu efek hancur. Efek hanya aktif untuk senjata dengan customparam `debu_tembak`. Aturan 2026-11-28 "gaperlu ada asep dibawah meriam" tetap berlaku untuk meriam lain.

**Diff integrasi** (sumber: `PATCHES` dan `DEBU` di [`uji_tembak_artileri_f1.py`](../../blender-assets/fraksi-1/medium-artilery-tank-f1-review/uji_tembak_artileri_f1.py), sekarang sudah terpasang di game, lihat bagian Integrasi):
- `gamedata/fraksi1.lua`: record baru, field `selang` (burstrate), `sebaran`, dan `debu` (customparam senjata), serta customparam unit `lontar = "1"`.
- `scripts/unit_fraksi1.lua`: unit `lontar` memakai bidik artileri. Recoil memakai `rig.recoil` (piece dan jarak). Unit lama tetap 1,6 elmo dengan laju 28/12.
- `LuaRules/Gadgets/lintasan_meriam.lua`: titik jatuh tiap peluru digeser acak merata dalam lingkaran (RNG synced).
- `LuaRules/Gadgets/efek_tempur_v2.lua`: fungsi `debuTembak` dipanggil dari `muzzle()`.

**Hasil uji** (Central Hill, 1280×720, tanpa error Lua, 340–440 fps). Light Tank diam di 120 m dan Vehicle Factory di 150 m, keduanya diberi HP 1 juta:
- Tiap burst tepat 3 peluru dengan selang 30 frame (1 s). Jeda antar-burst 89–90 frame (3,0 s). Tabung recoil di 18 dari 18 tembakan.
- Debu hempasan terlihat di tiap tembakan, baik dari kamera dekat maupun kamera RTS.
- **Light Tank 120 m:** jatuh rata-rata 4,4 m dari tank (maks 5,9 m). 10 dari 15 peluru memberi damage. Damage per burst 36–110, rata-rata 65, dari maksimum 225. Efektif ±13 DPS. Light Artillery nominal 17,5 DPS.
- **Factory 150 m:** jatuh rata-rata 5,1 m (maks 8,6 m dari pusat bangunan). Semua peluru kena. Damage 243 per burst (±49 DPS), sehingga pabrik 3.000–3.500 HP hancur oleh satu unit dalam ±60–70 s.
- Riwayat: versi burst 5 × 50 (selang 0,6 s) memberi rata-rata 77 per burst ke tank dan 270 ke pabrik. Damage per peluru 36 terlalu lemah.

[Pratinjau](../.cache/kandidat/fraksi-1/medium-artileri/tembak-review.jpg) · [Log](../.cache/kandidat/fraksi-1/medium-artileri/uji-tembak.log)

Belum diuji: sasaran bergerak, kelompok unit rapat (tempat area damage paling berguna), dan duel nilai besi sama sesuai `meta-unit.md`.

### Integrasi ke game (2026-12-02)

✅ User 2026-12-02: "yes tolong sekalian integrasikan".

**Aset.** [`tools/pasang_medium_artileri_f1.py`](../tools/pasang_medium_artileri_f1.py) menyalin aset dari paket kandidat ke game:
- `objects3d/medium-artileri(.glb, -bangkai.glb)` dan sidecar;
- 4 atlas `unittextures`;
- `gamedata/medium_artileri-rig.lua`, dimuat lewat fallback `<nama>-rig.lua` seperti Heavy Tank;
- potret `LuaUI/potret` dan `unitpics`.

🟡 Suara tembak sementara memakai salinan suara Light Artillery.

**Kode.**

| File | Perubahan |
|---|---|
| `gamedata/fraksi1.lua` | Record `medium_artileri`. Field senjata `selang`, `sebaran`, dan `debu`. Customparam unit `lontar`. |
| `scripts/unit_fraksi1.lua` | `distant` juga untuk `lontar`. Recoil memakai `rig.recoil` (unit lain tidak berubah: 1,6 elmo, 28/12). |
| `LuaRules/Gadgets/lintasan_meriam.lua` | Sebaran titik jatuh. |
| `LuaRules/Gadgets/efek_tempur_v2.lua` | `debuTembak`. |
| `gamedata/unit/markas.lua` | Opsi bangun Vehicle Factory F1. |
| `gamedata/fraksi2.lua` | Dikecualikan dari pabrik F2 karena belum ada model F2. |
| `gamedata/defs.lua` | Jejak track 22, decal kawah 106, kawah {48, 9}. |
| `gamedata/ikon_unit.lua` | Ikon `artileri`. |
| `gamedata/mesin_kendaraan.lua` | Suara mesin kelas medium. |
| `LuaUI/hud.lua` | Peran "Siege barrage". Sandi "Gewitter" (ikut disetujui bersama statistik) / Mittlere Feldhaubitze "Gewitter". Peringatan jarak minimum juga untuk `lontar`. |

**Uji di game terpasang.** Perintah `python uji_tembak_artileri_f1.py --asli` hanya menambah gadget pengukur. Hasilnya tanpa error Lua dan identik dengan uji kandidat:
- def: Medium Artillery, 550 HP, 360 besi, burst 3 tiap 1,00 s, reload 5,00 s, jarak 1.280 elmo, debu aktif;
- ada di Vehicle Factory F1 dan tidak ada di F2;
- bangkai `medium_artileri_bangkai`;
- kawah permanen tampak di sekitar sasaran.

[Pratinjau](../.cache/kandidat/fraksi-1/medium-artileri/tembak-asli-review.jpg) · [Log](../.cache/kandidat/fraksi-1/medium-artileri/uji-tembak-asli.log)

Belum: AI (`lawan_skenario.lua`, `LuaRules/ai/militer.lua`) belum membangun unit ini (✅ user: "untuk ai nanti dulu"), suara tembak sendiri, LOD jarak jauh, dan padanan Fraksi 2.
