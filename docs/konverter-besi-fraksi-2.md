# Konverter Besi Fraksi 2

## Integrasi Recoil

**30 November 2026.** Iron Converter tersedia di menu **Build** milik **Engineer Tank** Fraksi 2. Setelan awal memakai 750 HP, biaya 150 besi dan 500 energi, build time 600 kerja (20 detik oleh satu Engineer Tank), serta tapak 3 × 3 petak Recoil (6 × 6 m).

Saat selesai dibangun, konverter menyala otomatis. Setiap 15 frame, konverter memakai 15 energi dan menambah 0,5 besi bila transaksi dapat menyisakan minimal 200 energi untuk tim. Ini setara 30 energi untuk 1 besi per detik. Konversi berhenti saat cadangan terlalu rendah, unit dimatikan, atau unit terkena stun. Setelah energi mencukupi, konversi berjalan lagi selama tombol **Power** aktif. Sejak integrasi Fraksi 1, setelan ekonomi bersama berada di `gamedata/unit/konverter_besi.lua`. Prioritas pembangunan AI dan balans pertandingan panjang masih terbuka.

Pemasangan memakai `tools/impor_konverter_besi_f2.py`. File hidup Recoil berukuran 237.724 byte dan menyimpan 4.400 segitiga termasuk empat pasang lensa nyala pengganti. Hanya 4.048 segitiga tampil bersamaan. Bangkai 74.456 byte, 840 segitiga. Kedua varian memakai atlas tex1/tex2 Recoil. Warna tim masuk alpha tex1. Roughness bake dipakai untuk mengatur intensitas pantulan tex2. Indikator runtime berpindah antarsegmen setiap seperempat detik dan padam saat konversi berhenti. Peta normal dan height tetap tersedia pada sumber Blender.

Uji grafis Recoil pada salinan Central Hill mencatat perintah pembangunan Engineer Tank, pemisahan roster F1/F2, pemasukan 1 besi dan pengeluaran 30 energi per detik pada statistik unit, empat fase indikator, kondisi padam pada stok 180 energi, jalan kembali setelah stok ditambah, tombol Power Off/On, serta FeatureDef bangkai yang dapat direklamasi. [Log](../.cache/uji-visual/konverter-besi-f2-integrasi/uji.log) · [Tiga warna tim dan menu Build](../.cache/uji-visual/konverter-besi-f2-integrasi/shot-00-tiga-warna.png) · [Cadangan energi](../.cache/uji-visual/konverter-besi-f2-integrasi/shot-01-cadangan.png) · [Bangkai](../.cache/uji-visual/konverter-besi-f2-integrasi/shot-02-bangkai.png)

## Serah terima ke Claude

**30 November 2026.** User meminta lanjut setelah penilaian bangkai. Paket sumber kandidat ada di `.cache/kandidat/fraksi-2/konverter-besi/`. Rencana ekspor memakai kunci `konverter_besi_f2` dan nama keluaran Recoil `konverter-besi-f2.glb` serta `konverter-besi-f2-bangkai.glb`. User kemudian meminta pemasangan ke game.

Gunakan `konverter-besi-f2-bangkai.blend` dari paket. File membuka barisan pratinjau 1:1. Ukuran 17.966.293 byte, SHA-256 `8bcc477376496b149b30d8f363bf8cda44fb3f33bef9534516b25d9bbbef827e`. Paket berisi 27 file yang dicocokkan dengan sumber, ditambah `paket-blender.json` untuk inventaris dan SHA-256. [Sumber Blender final](../../blender-assets/fraksi-2/bangunan-f2/konverter-besi-f2/konverter-besi-f2-bangkai.blend)

| Varian | Scene ekspor dan root | Segitiga | Atlas mentah |
| --- | --- | ---: | --- |
| Hidup, frame 1 | `Konverter Besi F2 \| PBR` · `fx2_konverter_besi` | 4.048 | `tekstur-konverter-besi-f2/`, 2048², 9 PNG |
| Bangkai statis | `Konverter Besi F2 \| Bangkai` · `fx2_konverter_besi_bangkai` | 840 | `tekstur-bangkai-konverter-besi-f2/`, 1024², 7 PNG |

- Pivot kedua varian di tengah dasar (0, 0, 0), skala Blender 1 m per unit dan depan +Y. Dengan skala project 8 elmo per meter, selubung model hidup sekitar 43,22 × 43,22 × 36,41 elmo (lebar × panjang × tinggi). Tapak 6 × 6 m adalah usulan. Tentukan footprint Recoil dan volume tabrakan saat integrasi.
- Simpan bagian `badan` dan `indikator_01` sampai `indikator_04`. Setiap mesh indikator memuat satu lensa depan dan pasangannya di atap, 88 segitiga per bagian. Empty `indikator_konversi` memegang `konversi_aktif` dan `segmen_1` sampai `segmen_4`. Pose mati ada di frame 1. Saat aktif, sapuan berulang setiap 24 frame pada 24 fps dengan selisih fase 6 frame antarpasangan. Contoh puncak pada frame 34, 40, 46, dan 52. Emisi preview 0,24–2,09 saat aktif dan nol saat padam.
- `base.png` memuat warna lensa mati. `emissive.png` memuat area yang bisa menyala. Saat menyiapkan material Recoil, sambungkan sapuan empat segmen ke status konversi aktual. Driver Blender hanya berjalan di Blender. Peta emisi yang dikemas sebagai kanal selalu aktif akan membuat lensa tetap menyala saat konverter berhenti.
- Atlas hidup memakai `team.png` untuk strip bahu dan pelat atap. Bangkai statis memakai base, normal, dan ORM, dengan tujuh peta mentah untuk pengemasan ulang. Alur Recoil perlu memeriksa tiga warna tim, lensa padam saat konversi berhenti, pergantian ke bangkai, serta penggunaan besi dan energi sesuai data integrasi.

Rasio konversi, kondisi pengaktifan, biaya, jalur pembangunan, aturan AI, dan footprint final menjadi keputusan integrasi. Audit tahap ini dilakukan pada sumber Blender. Render aktif, padam, tiga warna tim, dan bangkai tersedia dalam paket.

## Bangkai

Bangkai diturunkan dari cangkang, panel, kisi pendingin, dan atlas model hidup. Atap jebol sampai ruang mesin terlihat, panel depan tertekuk, dan puing tersebar di atas fondasi. Lapisan arang dan abu menyisakan sebagian pola camo. Dari kamera RTS 55°, lubang atap paling mudah terlihat. Detail terminal belakang dan serpihan kecil lebih jelas di zoom dekat.

| Parameter | Hasil |
| --- | --- |
| Dimensi X × Y × Z | 5,4024 × 5,4024 × 4,4075 m |
| Tapak usulan | 6 × 6 m |
| Pivot dan orientasi | (0, 0, 0) m, depan +Y Blender |
| Geometri | Satu mesh statis, 840 segitiga (20,75% model hidup) |
| Atlas bangkai | 1.024 × 1.024, satu material, tanpa emisi dan mask tim |
| Root bangkai | `fx2_konverter_besi_bangkai`, `bangkai=true`, kunci usulan `konverter_besi_f2` |

`konverter-besi-f2-bangkai.blend` (17.966.293 byte) membuka barisan hidup dan bangkai 1:1. Scene masing-masing tersedia untuk ekspor terpisah. Skrip `buat_bangkai_konverter_besi_f2.py` membuat ulang bangkai dari tahap tekstur dan detail. Sumber geometri dan warna berasal dari aset sendiri. Tujuh peta PNG bangkai ada di `tekstur-bangkai-konverter-besi-f2/`, termasuk height grayscale 16-bit.

Audit UV menghasilkan 0 piksel bertumpuk. Audit geometri memeriksa wajah berluas positif, sisi tertutup per komponen, batas tapak, dan dasar Z=0. Sembilan sampel indikator dan geometri model hidup cocok sebelum dan sesudah tahap bangkai. Buka ulang file memverifikasi jumlah segitiga, 16 PNG terkemas yang identik dengan peta mentah, dan material bangkai tanpa emisi. Rincian ada di `laporan-bangkai.json`.

Render `konverter-bangkai-rts-1-1.png` menampilkan model hidup di kiri dan bangkai di kanan. `konverter-bangkai-dekat.png` menampilkan kerusakan dari dekat. User meminta lanjut ke serah terima sesudah tahap ini.

## UV dan bake PBR

Atlas bersama **2.048 × 2.048** untuk lima mesh. Audit UV mendapati 0 piksel bertumpuk, dengan padding 8 px dan margin bake 6 px. Normal tangent-space mengambil relief dari height map. Camo, posisi panel, dan strip tim mengikuti model yang disetujui.

Folder `tekstur-konverter-besi-f2/` memuat `base.png`, `normal.png`, `roughness.png`, `metallic.png`, `ao.png`, `emissive.png`, `team.png`, `height.png` (grayscale 16-bit), dan `orm.png` (R untuk AO, G untuk roughness, B untuk metallic). Semua PNG disimpan terpisah dan dipaketkan di `konverter-besi-f2-tekstur.blend` (12.787.407 byte). Height disimpan sebagai sumber relief untuk tekstur.

Ukuran, pivot, geometri, dan normal mesh cocok dengan tahap sebelumnya. Empat pasang indikator berbagi atlas dan memakai driver emisi masing-masing pada Empty `indikator_konversi`. Sampel emisi sebelum dan sesudah bake cocok pada sembilan frame, termasuk kondisi padam. Total tetap **4.048 segitiga**.

`bake_konverter_besi_f2.py` membuat ulang tahap dari file mesh game. `laporan-tekstur.json` mencatat hasil audit dan ukuran file. Render `konverter-pbr-dekat.png`, `konverter-pbr-padam.png`, dan `konverter-pbr-rts-{biru,merah,kuning}.png` tersedia di folder kandidat. User meminta lanjut ke bangkai.

## Mesh game

Mesh detail digabung dari 84 objek menjadi lima mesh. Ukuran tetap **5,4024 × 5,4024 × 4,5513 m** dengan pivot di tengah dasar dan depan +Y. Pembersihan membuang 60 segitiga tanpa luas. Posisi permukaan yang tersisa sama dengan sumber detail.

| Bagian | Segitiga |
| --- | ---: |
| Badan statis | 3.696 |
| Empat pasangan lensa independen | 352 (88 per pasangan) |
| Total | **4.048** |

Audit membandingkan normal permukaan dan emisi sebelum serta sesudah penggabungan. Sembilan frame uji mencakup giliran nyala keempat pasangan, pengulangan, dan kondisi padam.

File kandidat `konverter-besi-f2-mesh-game.blend` berukuran 590.733 byte. Skrip `buat_mesh_game_konverter_besi_f2.py` menghasilkan kandidat dari file tahap detail dan menulis `laporan-mesh-game.json`. Render `konverter-mesh-dekat.png` serta `konverter-mesh-rts-{biru,merah,kuning}.png` berada di folder kandidat. Tahap ini memakai material prosedural.

## Detail dan animasi indikator

User menyetujui bentuk, skala, dan usulan tapak blockout. Tahap detail menambahkan panel terminal masuk dan keluar, kabel berisolasi, klem, baut, engsel, dan pelat indikator pada atap. Palet camo, strip tim, serta siluet sumber dipertahankan. Ukuran tetap **5,4024 × 5,4024 × 4,5513 m**. Geometri dievaluasi menjadi **4.108 segitiga** dengan 3.756 segitiga untuk badan dan 352 untuk indikator.

Empty `indikator_konversi` menaungi empat segmen lensa di muka dan empat pasangannya di atap. Setiap pasangan berbagi satu kanal emisi. Demo 145 frame pada 24 fps menampilkan kondisi mati, mulai, aktif, berhenti, dan padam. Sapuan aktif berulang setiap 24 frame. Audit Blender memeriksa urutan puncak pada frame 34, 40, 46, dan 52 serta emisi nol pada frame 1, 118, dan 145.

File `konverter-besi-f2-detail-indikator.blend` membuka frame 46 di Blender. Tekan ▶ di Timeline untuk memutar demo. `buat_detail_konverter_besi_f2.py` membuat ulang tahap dari file blockout dan `laporan-detail.json` mencatat geometri serta sampel emisi. Render mencakup tampak aktif, padam, RTS, dan terminal belakang. Material masih prosedural. Langkah berikutnya setelah penilaian ialah penggabungan mesh game per bagian.

## Blockout

Kandidat Blender dari `../blender-assets/fraksi-2/energy-convert-to-iron.blend`, blockout buatan user. Fungsi yang dimaksud ialah mengubah energi menjadi besi. Model mempertahankan cangkang meruncing, atap membulat, dan alas persegi dari sumber. Panel servis, kisi depan, sirip pendingin samping, dan indikator teal menandai ruang konversi. Kamuflase piksel prosedural memakai palet Fraksi 2 dengan aksen warna tim di bahu dan atap.

| Parameter | Hasil blockout |
| --- | --- |
| Dimensi X × Y × Z | 5,4024 × 5,4024 × 4,5513 m |
| Tapak usulan | 6 × 6 m |
| Pivot dan orientasi | (0, 0, 0) m, depan +Y Blender |
| Segitiga setelah modifier | 1.620 |

Barisan 1:1 memakai Ekstraktor Besi dan Tank Ringan F2 dari GLB aktif. Geometri pembanding dikembalikan dari 8 elmo per meter dan diberi material netral untuk menilai proporsi. Semua model menyentuh Z=0.

File kerja `../blender-assets/fraksi-2/bangunan-f2/konverter-besi-f2/konverter-besi-f2-blockout.blend` berisi scene kandidat dan scene sumber. Dalam folder yang sama, `buat_blockout_konverter_besi_f2.py` membuat ulang tahap dari sumber dan `laporan-blockout.json` menyimpan pengukuran. `konverter-dekat.png`, `konverter-rts.png`, dan `konverter-barisan-1-1.png` dipakai untuk penilaian.

Bentuk dan usulan tapak disetujui. Rasio konversi, kontrak daya, dan tapak simulasi perlu ditetapkan saat integrasi.
