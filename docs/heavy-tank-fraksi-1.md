# Heavy Tank Fraksi 1

Status per 28 November 2026 — bangkai diterima lewat arahan “lanjut”. Sumber Blender dan serah terima siap untuk Claude.

## Bentuk dan skala

Sumber pengguna `../blender-assets/fraksi-1/heavy-tank.blend` menjadi acuan siluet dua laras, turret rendah, dan rok baja. Dalam versi penilaian, faktor skala sementara 1,85× menghasilkan badan sepanjang 7,44 m dengan lebar 4,58 m. Panjang termasuk moncong 10,15 m dan tinggi keseluruhan 3,06 m. Pivot akar di tengah badan pada permukaan tanah. Depan Blender menghadap +Y, dengan 1 unit = 1 m.

Render barisan menampilkan Medium Tank di kiri, Heavy Tank di tengah, dan Tank Ringan di kanan. Aset pembanding berasal dari model aktif Recoil pada skala 8 elmo = 1 m.

| Unit | Panjang termasuk laras | Lebar | Tinggi |
| --- | ---: | ---: | ---: |
| Tank Ringan | 4,52 m | 3,45 m | 3,64 m |
| Medium Tank | 7,90 m | 4,28 m | 4,28 m |
| Heavy Tank | 10,15 m | 4,58 m | 3,06 m |

## Geometri

| Bagian | Segitiga |
| --- | ---: |
| `badan` | 466 |
| `turret` | 144 |
| `laras`, dua moncong | 664 |
| `roda_0`–`roda_15`, dua roda per poros | 2.048 |
| `track_kiri` | 916 |
| `track_kanan` | 916 |
| **Total** | **5.154** |

Dua sabuk tertutup mengikuti profil pusat dan radius 16 roda per sisi. Tiap sabuk memiliki 51 patin, dengan jarak antarpusat 0,290 m. Bagian dalam rok baja diberi ruang untuk lintasan track. Audit Blender mengukur kelonggaran minimal 17,24 mm antara profil dalam sabuk dan radius roda, serta nol irisan patin dengan rok pada pose diam. Audit saat membuka ulang mengonfirmasi jumlah segitiga, susunan pivot, tapak dasar, dan dua sabuk dengan sisi tertutup. SHA-256 file sumber cocok sebelum dan sesudah pembuatan.

## File penilaian

Folder `../blender-assets/fraksi-1/heavy-tank-f1-review/`.

- [File Blender](../../blender-assets/fraksi-1/heavy-tank-f1-review/heavy-tank-f1-blockout.blend), 12.738.651 byte.
- [Barisan 1:1](../../blender-assets/fraksi-1/heavy-tank-f1-review/heavy-tank-f1-barisan.png), [kamera RTS](../../blender-assets/fraksi-1/heavy-tank-f1-review/heavy-tank-f1-rts.png), dan [tampak track](../../blender-assets/fraksi-1/heavy-tank-f1-review/heavy-tank-f1-track.png).
- [Audit Blender dengan pivot per bagian](../../blender-assets/fraksi-1/heavy-tank-f1-review/laporan-blockout.json) dan [skrip pembuat](../../blender-assets/fraksi-1/heavy-tank-f1-review/buat_blockout_heavy_tank_f1.py).

## Detail dan rig

Palka dan engsel, kisi mesin belakang, visor, lampu, pelat glacis, sambungan rok baja, dan satu optik energi teal ditambahkan. Strip atap dan sisi menggunakan `FX1_TEAM_COLOR`. Material panzer abu kebiruan di tahap ini memakai parameter Principled BSDF. Peta tekstur akan dibake setelah mesh game.

Ukuran netral **10,150 × 4,659 × 3,290 m** (panjang × lebar × tinggi). Bingkai strip samping menambah lebar keseluruhan sekitar 7,5 cm. Turret dan bantalan dinaikkan **6,5 cm** supaya sapuan turret melewati patin. Tinggi juga mencakup detail baru di atap. Asal sasis tetap di tengah dasar.

| Bagian | Segitiga |
| --- | ---: |
| Badan | 954 |
| Turret | 308 |
| Laras | 664 |
| Roda | 2.048 |
| Sabuk dan patin kiri | 916 |
| Sabuk dan patin kanan | 916 |
| **Total** | **5.806** |

Demo Blender 180 frame pada 24 fps memperlihatkan maju, berhenti untuk membidik, mundur dan kembali ke diam. Roda dan patin membaca jarak tempuh yang sama. Turret berputar pada Z lokal dan dua laras naik-turun bersama pada X lokal, dengan usulan elevasi **−4° hingga +18°**. Dua Empty soket moncong berada di bawah `laras` dan menghadap +Y lokal. Posisi netral dalam meter terhadap akar unit:

| Soket | Indeks | X | Y | Z |
| --- | ---: | ---: | ---: | ---: |
| `SOKET_moncong_1` | 1, kiri | −0,25308 | 6,43115 | 2,52515 |
| `SOKET_moncong_2` | 2, kanan | 0,25308 | 6,43115 | 2,52515 |

Audit buka ulang memeriksa 180 frame untuk gerak poros, arah kedua soket, ruang patin terhadap sasis serta putaran turret di demo. Sapuan mekanis mencakup 288 kombinasi yaw dan elevasi pada posisi track netral, ditambah delapan pose pitch/roll ±12° pada bidang Blender. Integrasi tanjakan dan soket di Recoil masih menunggu aset game. Demo tahap ini memperlihatkan gerak mekanis.

- [File Blender demo](../../blender-assets/fraksi-1/heavy-tank-f1-review/heavy-tank-f1-detail-rig.blend), 12.807.756 byte. Tekan ▶ di Timeline pada adegan **Heavy Tank F1 | Demo detail dan rig**.
- [Render RTS](../../blender-assets/fraksi-1/heavy-tank-f1-review/heavy-tank-f1-detail-rts.png), [tampak samping](../../blender-assets/fraksi-1/heavy-tank-f1-review/heavy-tank-f1-detail-samping.png), dan [pose elevasi](../../blender-assets/fraksi-1/heavy-tank-f1-review/heavy-tank-f1-detail-elevasi.png).
- [Audit detail dan rig](../../blender-assets/fraksi-1/heavy-tank-f1-review/laporan-detail-rig.json) dan [skrip pembuat](../../blender-assets/fraksi-1/heavy-tank-f1-review/buat_detail_rig_heavy_tank_f1.py).

## Mesh game

Sebanyak 86 mesh digabung menjadi 21 mesh mengikuti kontrol `badan`, `turret`, `laras`, 16 poros roda, dan dua track. Sabuk tertutup yang diam digabung ke badan. Mata track tetap memiliki 17 pose bentuk per sisi dan memakai driver jarak tempuh yang sama dengan roda.

Total **5.806 segitiga** dan dimensi netral 10,150 × 4,659 × 3,290 m. Badan berisi 1.562 segitiga, termasuk 304 dari tiap sabuk. Dua mesh patin masing-masing 612 segitiga. Turret 308, laras 664, dan 16 poros roda 2.048. Semua mesh memakai transform lokal identitas. Slot material, strip warna tim, dan normal sudut dibandingkan terhadap sumber. Selisih posisi vertex maksimum 0,00000025 m pada 18 pose perbandingan.

Audit buka ulang mencocokkan kedua soket moncong, semua matriks kontrol, dan posisi vertex patin pada 180 frame animasi serta delapan pose miring ±12°. SHA-256 sumber cocok. UV sementara bawaan blockout dilepas dari lima bagian. Atlas, UV final, dan bake PBR dikerjakan setelah penilaian mesh.

- [File Blender mesh game](../../blender-assets/fraksi-1/heavy-tank-f1-review/heavy-tank-f1-mesh-game.blend), 12.735.577 byte. Demo dapat diputar di Timeline.
- [Render RTS](../../blender-assets/fraksi-1/heavy-tank-f1-review/heavy-tank-f1-mesh-rts.png) dan [pose elevasi](../../blender-assets/fraksi-1/heavy-tank-f1-review/heavy-tank-f1-mesh-elevasi.png).
- [Audit mesh game](../../blender-assets/fraksi-1/heavy-tank-f1-review/laporan-mesh-game.json) dan [skrip penggabungan](../../blender-assets/fraksi-1/heavy-tank-f1-review/gabung_mesh_heavy_tank_f1.py).

## UV dan bake PBR

Material cat panzer abu kebiruan memakai variasi rona tipis, butir cat, dan gores halus. Baja laras mempertahankan kilap logam. Debu lebih terlihat di bagian bawah sasis, patin, dan roda. Optik teal memakai emisi, sementara strip atap dan rok dibaca dari mask tim terpisah. Semua pola dibuat prosedural di Blender dan dibake pada pose netral, sehingga pola patin bergerak bersama geometri.

Satu atlas **2048 × 2048** dengan padding 6 px dan dilasi bake 4 px, rata-rata 75,86 texel/m. Audit raster mencatat 1.931.892 piksel terisi dan **0 piksel tumpang tindih**. Mask mencakup 6.787 piksel tim dan 760 piksel emisi pada area UV. Debu dan goresan sengaja tipis pada jarak RTS.

| PNG | Isi |
| --- | --- |
| `base.png` | Albedo sRGB dengan variasi cat dan debu |
| `normal.png` | Normal tangent +Y dari gradien height |
| `orm.png` | AO pada R, roughness pada G, metallic pada B |
| `emissive.png` | Optik teal, sRGB |
| `team.png` | Mask strip atap dan rok |
| `ao.png`, `roughness.png`, `metallic.png` | Kanal ORM mentah |
| `height.png` | Peta tinggi grayscale linear 16-bit untuk relief mikro |

Kesembilan PNG dikemas di sumber Blender dan cocok dengan file mentah. Cek buka ulang mencocokkan rig, kedua soket, dan gerak track pada 188 pose. Geometri tetap 5.806 segitiga dan 21 mesh. Ekspor dan pengujian shader Recoil masih menunggu tahap integrasi. Berikutnya bangkai setelah tekstur dinilai.

- [File Blender bertekstur](../../blender-assets/fraksi-1/heavy-tank-f1-review/heavy-tank-f1-tekstur.blend), 27.746.339 byte. Tekan ▶ di Timeline untuk memutar rig.
- Render RTS [tim biru](../../blender-assets/fraksi-1/heavy-tank-f1-review/heavy-tank-f1-bake-biru.png), [tim merah](../../blender-assets/fraksi-1/heavy-tank-f1-review/heavy-tank-f1-bake-merah.png), dan [tim kuning](../../blender-assets/fraksi-1/heavy-tank-f1-review/heavy-tank-f1-bake-kuning.png). [Tampak dekat saat elevasi](../../blender-assets/fraksi-1/heavy-tank-f1-review/heavy-tank-f1-bake-elevasi.png).
- [Folder sembilan PNG](../../blender-assets/fraksi-1/heavy-tank-f1-review/tekstur-heavy-tank-f1/), [audit bake](../../blender-assets/fraksi-1/heavy-tank-f1-review/laporan-bake.json), [skrip bake](../../blender-assets/fraksi-1/heavy-tank-f1-review/bake_heavy_tank_f1.py), dan [salinan sesi yang jadi acuan](../../blender-assets/fraksi-1/heavy-tank-f1-review/heavy-tank-f1-acuan-sesi-bake.blend).

## Bangkai

Bangkai diturunkan dari mesh dan atlas versi hidup. Turret miring dengan atap robek dan palka bengkok. Dua laras patah menyisakan panjang yang berbeda. Rok kiri tertekuk ke dalam, track kiri terputus dan empat patin terlepas di depan. Optik padam. Lapisan arang dan karat berasal dari pola prosedural yang dibake bersama sisa warna atlas asli.

| Ukuran dan anggaran | Hasil |
| --- | ---: |
| Panjang × lebar × tinggi | 7,467 × 4,584 × 3,171 m |
| Radius visual maksimum dari pivot | 4,366 m |
| Segitiga bangkai | 1.446 |
| Porsi dari 5.806 segitiga model hidup | 24,91% |
| Atlas PBR sendiri | 1024 × 1024 |

Satu mesh statis dan satu material PBR dengan base, normal tangent, dan ORM. Peta AO, roughness, metallic, dan height 16-bit ikut dikemas. Ketujuh PNG cocok antara isi sumber Blender dan file mentah. Audit UV mencatat 451.843 piksel terisi dan nol piksel tumpang tindih. Bangkai berada dalam batas tapak model hidup tanpa menghitung laras hidup. Pivot akar identitas pada Z=0, dengan arah depan +Y. Root `fx1_heavy_tank_bangkai` memakai penanda `bangkai=true` dan usulan kunci `heavy_tank`. Emisi, mask tim, dan soket hanya terdapat pada versi hidup.

Barisan 1:1 menampilkan model hidup di kiri dan bangkai di kanan. File yang sama memuat adegan model hidup bertekstur dengan rig yang cocok pada 188 pose dan adegan bangkai tunggal. Pemeriksaan saat membuka ulang mencakup mesh, atlas, pivot, tapak, dan SHA-256 sumber. Kesesuaian kunci unit, tabrakan, dan tampilan bangkai di Recoil menunggu integrasi.

- [File Blender dengan model hidup dan bangkai](../../blender-assets/fraksi-1/heavy-tank-f1-review/heavy-tank-f1-bangkai.blend), 32.266.672 byte.
- [Barisan 1:1](../../blender-assets/fraksi-1/heavy-tank-f1-review/heavy-tank-f1-bangkai-barisan.png), [render RTS](../../blender-assets/fraksi-1/heavy-tank-f1-review/heavy-tank-f1-bangkai-rts.png), dan [render dekat](../../blender-assets/fraksi-1/heavy-tank-f1-review/heavy-tank-f1-bangkai-dekat.png).
- [Folder tujuh peta](../../blender-assets/fraksi-1/heavy-tank-f1-review/tekstur-bangkai-heavy-tank-f1/), [laporan audit](../../blender-assets/fraksi-1/heavy-tank-f1-review/laporan-bangkai.json), dan [skrip pembuat](../../blender-assets/fraksi-1/heavy-tank-f1-review/buat_bangkai_heavy_tank_f1.py).

## Serah terima ke Claude

Ambil kedua varian dari [file Blender final](../../blender-assets/fraksi-1/heavy-tank-f1-review/heavy-tank-f1-bangkai.blend). SHA-256 `d42f57da958795516753dbb1489b4cb51d4110f22bf904976942e8a322bcfd2e`. File membuka adegan barisan 1:1 untuk penilaian visual. Saat ekspor, pilih adegan dan root produksi sesuai tabel.

| Varian | Adegan produksi | Root Blender | Mesh | Segitiga | Atlas |
| --- | --- | --- | ---: | ---: | --- |
| Hidup, frame 1 | `Heavy Tank F1 \| Tekstur PBR` | `fx1_heavy_tank` | 21 | 5.806 | `tekstur-heavy-tank-f1/`, 2048², 9 PNG |
| Bangkai | `Heavy Tank F1 \| Bangkai` | `fx1_heavy_tank_bangkai` | 1 | 1.446 | `tekstur-bangkai-heavy-tank-f1/`, 1024², 7 PNG |

Usulan kunci unit F1 `heavy_tank`. Nama Recoil yang diusulkan `heavy-tank-f1.glb` dan `heavy-tank-f1-bangkai.glb`, dengan pasangan tekstur dan sidecar sendiri. Fraksi 2 memakai `heavy_tank_f2` dan `heavy-tank-f2.glb`. Pilihan kunci final, daftar produksi Pabrik Kendaraan, tapak navigasi, volume tabrakan, senjata dan statistik masuk integrasi Claude.

### Ruang dan rig

- Koordinat berikut dalam meter Blender, depan +Y. Ambil pose netral frame 1, pivot akar di `(0, 0, 0)`. Gunakan konversi sumbu importer dan **8 elmo/m**. Luas visual tanpa laras sekitar **7,476 × 4,659 m** (panjang × lebar). Dengan laras, ukuran netral **10,150 × 4,659 × 3,290 m**. Bangkai **7,467 × 4,584 × 3,171 m** dengan radius visual **4,366 m** dari pivot. Angka visual ini menjadi referensi untuk menguji tapak serta bukaan pabrik.
- `badan` dan `turret` terhubung ke akar. Pivot turret `(0, −0,920606, 2,086700)` dengan putaran Z lokal. Pivot `laras` relatif ke turret `(0, 1,903280, 0,438450)`, atau `(0, 0,982674, 2,525150)` terhadap akar netral. Dua laras memakai satu kontrol X lokal dengan elevasi **−4° hingga +18°** dan pose netral **0°**.
- `SOKET_moncong_1` di kiri dan `SOKET_moncong_2` di kanan. Ekspor indeks `weapon_socket` 1 dan 2 di bawah `laras`, dengan arah +Y lokal dan posisi lokal `(−0,253080, 5,448472, 0)` serta `(+0,253080, 5,448472, 0)`. Importer F1 membaca daftar `weapon_sockets` untuk membuat bagian `moncong` dan `moncong_2`. Skrip unit mendukung pergantian tiap tembakan lewat `ganti_moncong = "tembak"` bila pola itu dipilih saat integrasi.
- `roda_0`–`roda_15` memakai sumbu X. Tiap mesh poros memuat roda kiri dan kanan pada pivot Y/Z yang sama. Radius poros 0, 2, 12 dan 15 **0,344279 m**. Dua belas poros lain **0,191930 m**. Untuk Recoil, pisahkan mesh poros menjadi sisi kiri dan kanan dengan pivot X di pusat roda masing-masing. Importer sekarang memilih sisi dari tanda X pivot, sehingga sebuah poros dengan pivot X=0 akan terbaca sebagai sisi kanan. [Importer Fraksi 1](../tools/impor_unit_fraksi1.py#L187).
- `track_kiri` dan `track_kanan` memuat 51 patin tiap sisi, loop 38 titik `profil_yz`, pitch **0,290068 m** (2,320543 elmo), keliling **14,79346 m** dan `travel_sign = -1`. Jarak pusat track **1,834384 m** dari garis tengah. Sabuk tertutup sudah menjadi bagian `badan`. Driver dan shape key 17 pose untuk pratinjau Blender. Recoil memakai fase per sisi dari profil ini, dengan roda dan fase track membaca jarak tempuh sisi masing-masing.
- Anggaran Recoil mencakup semua fase yang tersimpan. Badan, turret, laras, dan roda berjumlah **4.582 segitiga**. Lima fase per sisi dengan dua segitiga permukaan per patin memberi estimasi **5.602 segitiga tersimpan** sebelum validasi ekspor. Lima fase per sisi dengan patin Blender penuh akan memberi **10.702 segitiga**. Gunakan permukaan patin ringkas dengan detail atlas, mengikuti pendekatan Heavy Tank F2. [Acuan ekspor Heavy Tank F2](heavy-tank-fraksi-2.md).

### Tekstur dan verifikasi

- Atlas hidup menyimpan `team.png` terpisah dari `emissive.png`. Gunakan mask tim untuk strip di atap dan rok saat membuat tekstur Recoil. Warna dasar strip pada atlas bersifat netral. Bangkai memakai atlas 1K statis tanpa emisi, mask tim, animasi, atau soket. Simpan normal, roughness, dan height mentah untuk alur PBR. Shader standar Recoil proyek saat ini belum memakai normal map glTF.
- Pembukaan ulang file final mencocokkan semua **16 PNG** terkemas dengan sumber mentah, hierarki dua soket, loop track, pivot bangkai, dan **188 pose** rig hidup. Aset game dan konfigurasi unit Recoil menunggu ekspor dan integrasi.
- Cek kandidat Recoil pada tiga warna tim, roda dan track ketika maju, mundur dan belok, elevasi di tanjakan, keluarnya tembakan dari kedua soket sesuai pola yang dipilih, keluarnya unit dari pabrik, dan pergantian ke bangkai. Hitung segitiga dari GLB yang tersimpan.

## Pratinjau kamuflase pasir

Uji warna baru pada Heavy Tank sebagai sampel gaya Fraksi 1. Palet dari referensi pengguna diterjemahkan ke cat dasar kuning pasir dan bercak cokelat kemerahan dengan transisi semprot yang lembut. Pola 3D dibuat prosedural di Blender. Koordinat permukaan direkam pada pose netral agar pola ikut bergerak bersama turret, laras, dan roda.

Versi penilaian memakai atlas PBR yang sudah dikemas pada model hidup. Warna pasir diterapkan pada pelat, sebagian laras, dan pelek. Normal, metalik, emisi optik teal, dan mask strip tim memakai data asli. Roughness bertambah tipis pada bidang yang diberi kamuflase. Hasil cek buka ulang mencocokkan 5.806 segitiga dan 188 pose rig dengan sumbernya.

File pratinjau membuka barisan dengan abu kebiruan di kiri dan pasir di kanan. Pilih adegan `Heavy Tank F1 | Kamuflase pasir` untuk melihat gerak di Timeline. Pola pasir masih berupa material prosedural. Bake warna baru dan penerapan pada kendaraan lain menunggu penilaian.

- [File Blender pratinjau](../../blender-assets/fraksi-1/heavy-tank-f1-review/heavy-tank-f1-kamuflase-pasir-preview.blend) dan [barisan perbandingan](../../blender-assets/fraksi-1/heavy-tank-f1-review/heavy-tank-f1-kamuflase-pasir-banding.png).
- [Kamera RTS](../../blender-assets/fraksi-1/heavy-tank-f1-review/heavy-tank-f1-kamuflase-pasir-rts.png), [tampak dekat saat elevasi](../../blender-assets/fraksi-1/heavy-tank-f1-review/heavy-tank-f1-kamuflase-pasir-dekat.png), dan [strip tim merah](../../blender-assets/fraksi-1/heavy-tank-f1-review/heavy-tank-f1-kamuflase-pasir-tim-merah.png).
- [Skrip pratinjau](../../blender-assets/fraksi-1/heavy-tank-f1-review/preview_kamuflase_pasir_f1.py) dan [audit](../../blender-assets/fraksi-1/heavy-tank-f1-review/laporan-preview-kamuflase-pasir.json).

### Varian totol khaki

Referensi kedua dicoba pada Heavy Tank dengan dasar khaki, totol hijau zaitun dan cokelat kemerahan, serta tepi yang sedikit berbintik. Pola prosedural ini lebih rapat dan lebih matte daripada varian pasir. Strip tim dan optik teal tetap memakai atlas yang sama. Buka ulang cocok dengan 188 pose dan 5.806 segitiga. Varian masih pada tahap penilaian sebelum bake.

File membuka versi pasir di kiri dan totol khaki di kanan. Adegan `Heavy Tank F1 | Kamuflase totol` memuat rig yang dapat diputar lewat Timeline. Untuk membuat ulang, jalankan skrip preview dari file pratinjau pasir dengan argumen `-- --totol`. Tambahkan `--audit-review` saat membuka hasil untuk membuat render.

- [File Blender](../../blender-assets/fraksi-1/heavy-tank-f1-review/heavy-tank-f1-kamuflase-totol-preview.blend) · [perbandingan dua skin](../../blender-assets/fraksi-1/heavy-tank-f1-review/heavy-tank-f1-kamuflase-totol-banding.png) · [tampak dekat](../../blender-assets/fraksi-1/heavy-tank-f1-review/heavy-tank-f1-kamuflase-totol-dekat.png).
- [Render tim merah](../../blender-assets/fraksi-1/heavy-tank-f1-review/heavy-tank-f1-kamuflase-totol-tim-merah.png) dan [audit](../../blender-assets/fraksi-1/heavy-tank-f1-review/laporan-preview-kamuflase-totol.json).

### Varian loreng gelap

Referensi ketiga diterjemahkan menjadi bidang hijau gelap dan cokelat tanah dengan pemisah khaki. Loreng bergelombang turun di rok samping dan menyambung ke bidang atas. Debu halus dan bintik cat aus mengurangi kesan warna rata. Strip tim, optik teal, dan atlas pendukung dipertahankan. Audit membuka ulang versi dengan 5.806 segitiga dan mencocokkan 188 pose rig dengan varian sebelumnya.

File membuka perbandingan totol khaki di kiri dan loreng gelap di kanan. Adegan `Heavy Tank F1 | Kamuflase loreng-gelap` memuat demo. Jalankan skrip preview dari file varian totol dengan `-- --loreng-gelap` untuk membuat ulang. Varian belum dibake.

- [File Blender](../../blender-assets/fraksi-1/heavy-tank-f1-review/heavy-tank-f1-kamuflase-loreng-gelap-preview.blend) · [perbandingan dari kamera RTS](../../blender-assets/fraksi-1/heavy-tank-f1-review/heavy-tank-f1-kamuflase-loreng-gelap-banding.png) · [tampak dekat](../../blender-assets/fraksi-1/heavy-tank-f1-review/heavy-tank-f1-kamuflase-loreng-gelap-dekat.png).
- [Render tim merah](../../blender-assets/fraksi-1/heavy-tank-f1-review/heavy-tank-f1-kamuflase-loreng-gelap-tim-merah.png) dan [audit](../../blender-assets/fraksi-1/heavy-tank-f1-review/laporan-preview-kamuflase-loreng-gelap.json).
