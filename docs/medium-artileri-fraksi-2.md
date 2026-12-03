# Medium Artileri Fraksi 2

## Blockout untuk penilaian

Model dilanjutkan dari `../blender-assets/fraksi-2/medium-artillery-tank-f2.blend` buatan user. Salinan kerja memakai skala sumber 1:1, pivot utama di tengah dasar, dan depan Blender +Y. Bentuk sasis, rumah meriam belakang, dan laras panjang mengikuti sumber. Camo piksel Fraksi 2 dipakai untuk pratinjau.

- Ukuran dengan laras netral **8,99 × 2,87 × 3,16 m** (panjang × lebar × tinggi). Panjang sasis **5,82 m**.
- **4.804 segitiga.** Badan 80, rumah meriam 260, laras 1.112, sembilan pasangan roda masing-masing 184, dan track masing-masing 848.
- Tujuh roda jalan dan dua roda ujung terangkat per sisi, masing-masing dikelilingi satu sabuk tertutup dengan 56 patin. Semua poros cocok dengan posisi sumber setelah penempatan model ke lantai. Sabuk selebar 49 cm dan tapak yang lebih tipis masuk pada celah asli sasis. Celah radial sabuk ke roda 4,3–5,7 mm. Audit BVH pose netral mencatat nol irisan sasis dengan roda atau track.
- Detail permukaan, pivot elevasi final dan animasi belum dinilai. Barisan skala memakai Medium Tank F2, aset ini, dan Medium Artileri F1 dari kiri ke kanan. Laras netral aset ini paling panjang dalam barisan.

[Blender](../../blender-assets/fraksi-2/medium-artillery-tank-f2-review/medium-artillery-tank-f2-blockout.blend) · [Render RTS](../../blender-assets/fraksi-2/medium-artillery-tank-f2-review/medium-artileri-f2-rts.png) · [Samping](../../blender-assets/fraksi-2/medium-artillery-tank-f2-review/medium-artileri-f2-samping.png) · [Barisan skala](../../blender-assets/fraksi-2/medium-artillery-tank-f2-review/medium-artileri-f2-barisan.png) · [Audit](../../blender-assets/fraksi-2/medium-artillery-tank-f2-review/laporan-blockout.json) · [Skrip](../../blender-assets/fraksi-2/medium-artillery-tank-f2-review/buat_blockout_medium_artileri_f2.py)

## Detail dan rig untuk penilaian

Palka, ventilasi atap dan belakang, panel servis, visor, lampu, serta dua strip warna tim ditambahkan di atas bentuk yang disetujui. Selongsong bergerak bersama laras. Bagian belakang selongsong dipangkas dan diserong di dalam ruang dudukan agar punya ruang sepanjang elevasi. Posisi engsel simulasi Blender digeser 28 cm ke belakang dari usulan blockout. Soket `moncong` mengikuti laras.

- Usulan gerak **elevasi 0°–55°** dan **putaran turret −25°–+25°**. Uji irisan mencakup 616 kombinasi sudut dengan sasis serta cek laras terhadap rumah meriam di bidang elevasi.
- Siklus demo 205 frame di 24 fps. Roda dan patin berbagi satu parameter jarak. Semua frame lulus pemeriksaan arah gerak dan bebas irisan patin dengan sasis. Soket dan pusat poros tetap mengikuti root pada 20 pose miring ±12°.
- **5.240 segitiga**, termasuk badan 176, turret 592, laras 1.120, 9 pasangan roda masing-masing 184, dan track masing-masing 848. Ukuran netral **9,07 × 2,94 × 3,29 m**. Panel luar menambah sedikit bentang model.
- Menunggu penilaian detail dan rentang gerak. Tahap berikutnya mesh game. Pola camo dan strip tim masih memakai material pratinjau Blender.

[Blender](../../blender-assets/fraksi-2/medium-artillery-tank-f2-review/medium-artillery-tank-f2-detail-rig.blend) · [Render RTS](../../blender-assets/fraksi-2/medium-artillery-tank-f2-review/medium-artileri-f2-detail-rts.png) · [Elevasi](../../blender-assets/fraksi-2/medium-artillery-tank-f2-review/medium-artileri-f2-detail-elevasi.png) · [Belakang](../../blender-assets/fraksi-2/medium-artillery-tank-f2-review/medium-artileri-f2-detail-belakang.png) · [Audit](../../blender-assets/fraksi-2/medium-artillery-tank-f2-review/laporan-detail-rig.json) · [Skrip](../../blender-assets/fraksi-2/medium-artillery-tank-f2-review/buat_detail_rig_medium_artileri_f2.py)

## Revisi turret 360°

Dudukan turret digeser 32 cm ke belakang mengikuti opsi yang disetujui user. Demo berputar penuh pada frame 65–137 (3 detik pada 24 fps) dengan laras di elevasi 55°. Uji Blender mencakup 4.320 kombinasi sudut, dengan putaran disampel setiap 1° dan elevasi setiap 5° pada rentang 0°–55°. Audit demo saat dibuka ulang lulus untuk soket, putaran roda, dan kelanjutan gerak hingga frame 205. Model berisi **5.240 segitiga**. Salinan Blender ini menjadi acuan untuk tahap mesh game setelah penilaian user.

[Blender](../../blender-assets/fraksi-2/medium-artillery-tank-f2-review/medium-artillery-tank-f2-detail-rig-360.blend) · [Empat sudut turret](../../blender-assets/fraksi-2/medium-artillery-tank-f2-review/medium-artileri-f2-turret-360.png) · [Audit](../../blender-assets/fraksi-2/medium-artillery-tank-f2-review/laporan-turret-360.json)

## Mesh game

Geometri dirapikan dari 56 menjadi 14 mesh. Bagian akhir terdiri dari badan termasuk dua sabuk statis, turret, laras, sembilan poros roda, serta patin kiri dan kanan. Setiap mesh memakai transform lokal identitas pada kontrol bagiannya. Total **5.240 segitiga**, dengan ukuran netral **9,07 × 2,94 × 3,29 m**. Koordinat camo dan slot material strip tim dipertahankan. Lima UV sementara dilepas sebelum pembuatan atlas.

Selisih posisi terbesar setelah penggabungan 0,00000017 m pada 21 pose, termasuk kemiringan ±12°. Matriks kontrol, soket, dan posisi patin cocok sepanjang 205 frame. Bentuk 17 shape key per track cocok setelah dibuka ulang. Tahap berikutnya UV dan bake PBR setelah penilaian.

[Blender](../../blender-assets/fraksi-2/medium-artillery-tank-f2-review/medium-artillery-tank-f2-mesh-game.blend) · [Render RTS](../../blender-assets/fraksi-2/medium-artillery-tank-f2-review/medium-artileri-f2-mesh-rts.png) · [Turret 90°](../../blender-assets/fraksi-2/medium-artillery-tank-f2-review/medium-artileri-f2-mesh-turret-90.png) · [Audit](../../blender-assets/fraksi-2/medium-artillery-tank-f2-review/laporan-mesh-game.json) · [Skrip](../../blender-assets/fraksi-2/medium-artillery-tank-f2-review/gabung_mesh_medium_artileri_f2.py)

### Tiga strip warna tim pada laras

Tiga strip cat selebar 16 cm mengelilingi tabung pada Y netral 2,42 m, 2,70 m, dan 2,98 m. Strip mengikuti koordinat tetap di permukaan tabung dan memakai palet yang sama dengan pelat tim di atap turret. Geometri tetap 5.240 segitiga dan audit buka ulang mencocokkan 205 frame rig. Strip terbaca pada tiga warna dan ketika turret serta laras berputar.

Gunakan revisi ini sebagai sumber UV dan bake setelah penilaian. Saat bake, salin output `Mask strip tim laras` dari material tabung ke mask tim dan pakai warna netral pada area strip di albedo. Material pelat turret `FX2_TEAM_COLOR` memakai mask penuh.

[Blender](../../blender-assets/fraksi-2/medium-artillery-tank-f2-review/medium-artillery-tank-f2-mesh-strip-tim.blend) · [Biru](../../blender-assets/fraksi-2/medium-artillery-tank-f2-review/medium-artileri-f2-mesh-strip-tim-biru.png) · [Merah](../../blender-assets/fraksi-2/medium-artillery-tank-f2-review/medium-artileri-f2-mesh-strip-tim-merah.png) · [Kuning](../../blender-assets/fraksi-2/medium-artillery-tank-f2-review/medium-artileri-f2-mesh-strip-tim-kuning.png) · [Audit](../../blender-assets/fraksi-2/medium-artillery-tank-f2-review/laporan-strip-tim-laras.json)

## UV dan bake PBR 2K

Atlas 2048² memakai albedo, normal, ORM, emissive, mask tim, AO, roughness, metallic, dan height 16-bit. Sembilan PNG tersimpan terpisah dan terkemas di `.blend`. Atlas memakai 2.127.071 piksel UV (50,71%) dengan kepadatan 113,59 texel/m, padding 5 px dan margin bake 4 px. Audit mendapati nol piksel tumpang tindih.

Mask mencakup strip dan pelat atap. Seluruh 96 sampel pada pusat tiga strip bernilai 1,0 dan seluruh 128 sampel pada celah bernilai 0,0. Render biru, merah dan kuning menampilkan keduanya mengikuti warna tim. Geometri **5.240 segitiga** dan seluruh **205 frame rig** cocok setelah buka ulang. Tahap berikutnya bangkai setelah penilaian.

[Blender](../../blender-assets/fraksi-2/medium-artillery-tank-f2-review/medium-artillery-tank-f2-tekstur.blend) · [PNG atlas](../../blender-assets/fraksi-2/medium-artillery-tank-f2-review/tekstur-medium-artileri-f2/) · [Biru](../../blender-assets/fraksi-2/medium-artillery-tank-f2-review/medium-artileri-f2-mesh-bake-biru.png) · [Merah](../../blender-assets/fraksi-2/medium-artillery-tank-f2-review/medium-artileri-f2-mesh-bake-merah.png) · [Kuning](../../blender-assets/fraksi-2/medium-artillery-tank-f2-review/medium-artileri-f2-mesh-bake-kuning.png) · [Turret 90°](../../blender-assets/fraksi-2/medium-artillery-tank-f2-review/medium-artileri-f2-mesh-bake-putar.png) · [Audit](../../blender-assets/fraksi-2/medium-artillery-tank-f2-review/laporan-bake.json)

## Bangkai untuk penilaian

Turret miring dan atapnya robek sampai rongga dalam terbuka. Laras patah, track kiri putus, satu roda depan lepas, dan tiga patin tergeletak dekat haluan. Camo piksel dari albedo hidup masih samar terlihat di bawah jelaga. Material bangkai memakai atlas 1K dengan base color, normal, ORM, AO, roughness, metallic, dan height 16-bit. Lampu padam dan bangkai tidak memakai mask tim.

Satu mesh statis berisi **1.172 segitiga (22,37%)**. Ukuran **6,23 × 2,87 × 3,21 m**, radius visual **3,47 m**, dan batas bangkai muat di dalam bentang badan model hidup. Pivot tetap di tengah dasar. Audit buka ulang memeriksa PNG terkemas, UV, bangkai statis, dan 205 frame rig model hidup. Dari dekat, roda dan sabuk tampak lebih sederhana. Tahap berikutnya ekspor kandidat setelah penilaian user.

[Blender](../../blender-assets/fraksi-2/medium-artillery-tank-f2-review/medium-artillery-tank-f2-bangkai.blend) · [Render RTS](../../blender-assets/fraksi-2/medium-artillery-tank-f2-review/medium-artileri-f2-bangkai-rts.png) · [Barisan 1:1](../../blender-assets/fraksi-2/medium-artillery-tank-f2-review/medium-artileri-f2-bangkai-barisan.png) · [Render dekat](../../blender-assets/fraksi-2/medium-artillery-tank-f2-review/medium-artileri-f2-bangkai-dekat.png) · [Audit](../../blender-assets/fraksi-2/medium-artillery-tank-f2-review/laporan-bangkai.json)

## Paket kandidat Recoil

Paket `medium_artileri_f2` menyimpan GLB PBR model hidup dan bangkai, atlas PNG mentah, manifest, serta keluaran Recoil di subfolder `recoil`. Model hidup terdiri dari **5.240 segitiga** di GLB PBR, **5.912 tersimpan di Recoil**, dan **4.568 tampil per pose**. Bangkai ekspor memakai **1.171 segitiga** setelah satu segitiga duplikat dibuang dari salinan ekspor. Ukuran GLB Recoil 430.184 byte untuk model hidup dan 86.304 byte untuk bangkai.

Track memiliki empat fase per sisi. Tapak dan sisi luar patin membawa pola rusuk di `tex1`. Sisi patin Recoil dibuat lebih tegak dengan bibir tambahan 1,8 cm ke arah bagian dalam track. Empat fase di kedua sisi lulus cek irisan sasis. Bagian bawah track terlihat dari samping, sedangkan sebagian besar tapak atas tertutup oleh spakbor sumber. Refleksi pelat badan/turret dan patin diredam di `tex2` untuk menjaga corak camo saat disorot.

Uji Recoil terisolasi di Central Hill 1280×720 memeriksa warna tim biru, merah, kuning, bangkai, dan perjalanan 55,62 elmo dengan 168 pergantian fase. Rantai kontrol `badan → turret → laras → moncong` lulus pada putaran 90°, 180°, 270°, dan 360° serta elevasi 55°. Jarak engsel ke soket 56,123 elmo. Perintah bidik di uji ini berasal dari skrip fixture. Integrasi UnitDef dan perilaku tempur F2 menyusul. Skrip bersama saat ini masih memprioritaskan hadap badan untuk unit yang diklasifikasikan sebagai artileri.

[Manifest kandidat](../.cache/kandidat/fraksi-2/medium-artileri/manifest-kandidat.json) · [Hasil audit](../.cache/kandidat/fraksi-2/medium-artileri/hasil-cek.json) · [Audit celah track](../.cache/kandidat/fraksi-2/medium-artileri/audit-track-clearance.json) · [Log Recoil](../.cache/kandidat/fraksi-2/medium-artileri/uji-recoil.log) · [Tiga warna tim](../.cache/kandidat/fraksi-2/medium-artileri/shot-00-f2-tiga-tim.png) · [Track samping](../.cache/kandidat/fraksi-2/medium-artileri/shot-06-f2-track-samping.png)

## Integrasi ke game

✅ Disetujui user 2026-12-03, “gua setujui statistiknya, integrasikan ke game”. Vehicle Factory Fraksi 2 memproduksi `medium_artileri_f2` dengan nama **Medium Artillery**. Model hidup, bangkai, atlas Recoil, rig dan potret dipasang di `game/RTSPC.sdd/`.

| Statistik | Fraksi 2 |
| --- | ---: |
| HP | 550 |
| Biaya | 360 besi, 1.260 energi |
| Waktu produksi tanpa bantuan | 30 detik |
| Kecepatan, percepatan | 3,8 m/s, 3,2 m/s² |
| Putaran badan | 100°/detik |
| Putaran turret | 360°, 90°/detik |
| Jangkauan bidik | 30–150 m |
| Damage standar dan jeda | 115 per peluru, 3 detik |
| Diameter area damage | 11 m (radius 5,5 m di Recoil, dibanding 4 m pada F1) |
| Radius sebaran pada jarak maksimum | 9 m |

Laras menggunakan kurva lontar artileri dan mengarah hingga 55°. Unit menunggu berhenti sebelum menembak. Damage standar setara 38,3 DPS nominal pada satu sasaran. Pengali armor mengikuti rasio artileri F1. Peluru, suara tembak, jejak asap dan efek benturan memakai keluarga artileri yang sudah ada. Area damage F2 diatur pada WeaponDef dan tidak bergantung pada batas partikel efek.

Uji Recoil di Central Hill menghasilkan sembilan tembakan ke sasaran 120 m di belakang tanpa sasis berputar. Jeda antartembakan 90 frame, posisi peluru saat muncul tepat di soket, dan seluruh sembilan peluru membentur area sasaran. Unit pembanding mencapai 3,80 m/s dan tidak menembak selama 799 frame bergerak dengan target. Perintah tembak di bawah 30 m tidak mengeluarkan peluru, baik terhadap tank maupun posisi tanah. Vehicle Factory menyelesaikan satu unit. Unit yang dihancurkan memunculkan bangkai. Kartu **Medium Artillery** tampil di tab Production.

Uji regresi Fraksi 1 juga lulus. Dua artileri Fraksi 1 masing-masing menembak enam rentetan berisi tiga peluru, dengan sela satu detik di dalam rentetan.

[Kartu produksi](../.cache/uji-visual/medium-artileri-f2-integrasi/shot-04-produksi.png) · [Tembakan](../.cache/uji-visual/medium-artileri-f2-integrasi/shot-01-saat-menembak.png) · [Benturan](../.cache/uji-visual/medium-artileri-f2-integrasi/shot-02-benturan.png) · [Log Recoil](../.cache/uji-visual/medium-artileri-f2-integrasi/infolog.txt) · [Skrip uji terisolasi](../.cache/uji-medium-artileri-f2.py)

### Revisi hentakan dan jejak peluru

✅ User 2026-12-03 meminta hentakan hanya di laras, serta peluru artileri yang lebih cepat dengan asap tipis dan cepat pudar. Model Recoil F2 mempertahankan dudukan dan soket `moncong` pada pivot elevasi `laras`. Mesh `tabung` menjadi anak terpisah yang mundur **15 cm** mengikuti sumbu elevasi sebelum kembali ke posisi semula. Jumlah segitiga tetap 5.912. Jalankan `python tools/pasang_recoil_medium_artileri_f2.py` dari repo untuk memasang ulang model dari kandidat.

Peluru artileri kedua fraksi memakai laju awal 1,6×. Medium naik dari 40 ke 64 m/s dan Light dari 35 ke 56 m/s. Durasi kepulan jejak turun dari 2,45 ke 0,45 detik, ukuran awal turun dari 0,70 ke 0,275 m, dan alpha turun dari 0,64 ke 0,27. Kilat moncong berupa satu kilatan 0,07 detik. Asap moncong bertahan 0,32–0,56 detik.

Uji ulang Medium F2 pada sasaran 120 m mengukur waktu terbang 97 frame (3,23 detik), dari 155 frame (5,17 detik). Selama hentakan, soket dan dudukan masing-masing bergeser 0,000 elmo, dan tabung kembali ke posisi awal. Perilaku bidik ke belakang, jeda 3 detik, produksi dan bangkai lulus. Uji Medium F1 lulus terhadap tank pada 120 m dan pabrik pada 150 m dengan rentetan tiga peluru.

[Tembakan revisi](../.cache/uji-visual/medium-artileri-f2-recoil/shot-01-saat-menembak.png) · [Benturan revisi](../.cache/uji-visual/medium-artileri-f2-recoil/shot-02-benturan.png) · [Log Recoil](../.cache/uji-visual/medium-artileri-f2-recoil/infolog.txt)
