# Konverter Besi Fraksi 1

## Integrasi Recoil

**1 Desember 2026.** Iron Converter tersedia di menu **Build** milik **Engineer Bot** Fraksi 1. Kedua fraksi memakai aturan yang sama dari `gamedata/unit/konverter_besi.lua` dan gadget `LuaRules/Gadgets/konverter_besi.lua`. Biaya 150 besi dan 500 energi, 750 HP, dan tapak 3 × 3 petak Recoil (6 × 6 m). Model F1 memakai volume tumbukan 26 × 34 × 26 elmo.

Konverter aktif saat konstruksi selesai. Pemasukan **1 besi/detik** membutuhkan **30 energi/detik** dan menyisakan minimal **200 energi** milik tim. Saat energi rendah, indikator padam dan konversi berhenti sementara. Tombol **Power** memberi kendali manual. AI masih memakai urutan bangun yang ada.

`tools/impor_konverter_besi_f2.py --fraksi 1` memasang paket Recoil dari ekspor Blender. GLB hidup berukuran 343.492 byte dan menyimpan 4.936 segitiga, termasuk empat segmen nyala pengganti. Per pose terlihat 4.664 segitiga. GLB bangkai berukuran 108.368 byte dan berisi 1.116 segitiga. Sumber Blender menyimpan atlas PBR lengkap. Render Recoil memakai tex1/tex2, dengan roughness dipetakan ke intensitas pantulan.

Uji pada salinan grafis Central Hill memeriksa perintah bangun kedua fraksi, pemisahan opsi bangun, transaksi sumber daya, empat fase cincin, berhenti pada stok energi 180, pemulihan otomatis, Power Off/On, dan kedua bangkai yang dapat direklamasi. Uji selesai tanpa error Lua atau pemuatan model. [Menu dan tiga warna tim](../.cache/uji-visual/uji-dua-konverter-082444/shot-00-f1-menu-tiga-warna.png) · [Cincin padam saat energi rendah](../.cache/uji-visual/uji-dua-konverter-082444/shot-01-f1-cadangan.png) · [Bangkai kedua fraksi](../.cache/uji-visual/uji-dua-konverter-082444/shot-02-bangkai-dua-fraksi.png) · [Log](../.cache/uji-visual/uji-dua-konverter-082444/uji.log)

## Serah terima

**1 Desember 2026.** User meminta lanjut setelah penilaian bangkai. Sumber kedua varian ada di `.cache/kandidat/fraksi-1/konverter-besi/`. Gunakan `konverter-besi-f1-bangkai.blend`. File membuka barisan pratinjau 1:1 dan berisi dua scene aset. SHA-256 file Blender `2d31919d829719bb69d70c5c2db074e5470cfe54d088cfdf907cc87bd12b75d3`.

| Varian | Scene dan root | Segitiga | Atlas |
| --- | --- | ---: | --- |
| Hidup, pose padam di frame 1 | `Konverter Besi F1 \| PBR` · `fx1_konverter_besi` | 4.664 | `tekstur-konverter-besi-f1/`, 2.048², 9 PNG |
| Bangkai statis | `Konverter Besi F1 \| Bangkai` · `fx1_konverter_besi_bangkai` | 1.116 | `tekstur-bangkai-konverter-besi-f1/`, 1.024², 7 PNG |

- Kunci usulan `konverter_besi`, target Recoil `konverter-besi.glb` dan `konverter-besi-bangkai.glb`. Pivot keduanya di tengah dasar `(0, 0, 0)`, depan +Y Blender, skala 8 elmo/m. Usulan tapak 6 × 6 m setara 3 × 3 petak Recoil. Selubung hidup sekitar 41,20 × 41,20 × 36,28 elmo.
- Bagian hidup `badan` dan `indikator_01` sampai `indikator_04`. Setiap segmen 68 segitiga. `base.png` memuat lensa padam dan `emissive.png` menandai area nyala. Driver Blender memakai properti `segmen_1`–`segmen_4` pada `indikator_konversi`. Pose penuh berulang tiap 24 frame pada 24 fps, antarsegmen berselisih 6 frame. Puncak berurutan ada di frame 34, 40, 46, dan 52.
- Saat integrasi, mekanisme konversi dan pergantian lensa nyala/padam dapat memakai jalur yang sudah ada pada Konverter F2. Jika memakai salinan empat segmen untuk lensa nyala, GLB hidup menyimpan 4.936 segitiga, dengan 4.664 tampil per pose. Nilai parity awal dari Fraksi 2 untuk dinilai saat integrasi adalah 30 energi menjadi 1 besi per detik, dengan cadangan 200 energi. Menu bangun F1 mengarah ke Robot Insinyur.
- `team.png` hanya untuk pelat kubah. Bangkai statis memakai base, normal, dan ORM. Ekspor dan uji Recoil mencakup tiga warna tim, indikator hanya menyala saat konversi berjalan, perintah Power, serta pergantian ke bangkai.

Inventaris `paket-blender.json` memuat 27 file dengan SHA-256. Audit buka ulang salinan di Blender memverifikasi pivot, lima mesh hidup, satu mesh bangkai, 16 PNG terkemas, dan sebelas sampel emisi. Status siap untuk ekspor dan integrasi.

## Bangkai

Kubah asli dipotong dan ditekuk sehingga ruang mesin terlihat dari kamera RTS 55°. Tabung miring di atas dudukan, salah satu terminal penyok, dan delapan serpihan tersebar di atas fondasi. Material mengambil atlas model hidup dengan lapisan hangus yang dipanggang ke atlas sendiri. Siluet tabung masih terbaca dari atas. Serpihan kecil paling jelas saat zoom dekat.

| Parameter | Hasil |
| --- | --- |
| Dimensi X × Y × Z | 5,15 × 5,15 × 3,6333 m |
| Tapak usulan | 6 × 6 m |
| Pivot dan orientasi | Tengah dasar (0, 0, 0), depan +Y Blender |
| Geometri | Satu mesh statis, 1.116 segitiga (23,93% model hidup) |
| Tekstur | Atlas 1.024 × 1.024, satu material, emisi nol |
| Root | `fx1_konverter_besi_bangkai`, `bangkai=true`, kunci usulan `konverter_besi` |

Audit memeriksa batas tapak, permukaan tertutup per komponen, segitiga berluas positif, dan UV pada resolusi atlas dengan 0 piksel bertumpuk. Geometri dan 11 sampel indikator hidup cocok sebelum dan sesudah pembuatan bangkai. Buka ulang memverifikasi 16 PNG terkemas terhadap peta mentah, serta mesh bangkai tanpa animasi dan mask tim. Tujuh peta PNG bangkai termasuk height grayscale 16-bit ada di `tekstur-bangkai-konverter-besi-f1/`.

[File Blender](../../blender-assets/fraksi-1/konverter-besi/konverter-besi-f1-bangkai.blend) (18.448.971 byte) membuka barisan hidup dan bangkai 1:1. [Render RTS](../../blender-assets/fraksi-1/konverter-besi/konverter-f1-bangkai-rts-1-1.png) · [Tampak dekat](../../blender-assets/fraksi-1/konverter-besi/konverter-f1-bangkai-dekat.png) · [Skrip](../../blender-assets/fraksi-1/konverter-besi/buat_bangkai_konverter_besi_f1.py) · [Audit](../../blender-assets/fraksi-1/konverter-besi/laporan-bangkai.json)

User meminta lanjut ke serah terima sesudah penilaian bangkai.

## UV dan bake PBR

Lima mesh berbagi atlas **2.048 × 2.048**. Audit mendapati 0 piksel UV bertumpuk, padding 8 px, dan margin bake 6 px. Tekstur menyimpan pori beton, relief halus baja, dan bayangan kontak di celah panel. Ukuran, pivot, normal geometri, dan 4.664 segitiga cocok dengan tahap mesh game.

Folder `tekstur-konverter-besi-f1/` berisi sembilan PNG yang juga terkemas dalam file Blender. Petanya meliputi `base`, `normal`, `roughness`, `metallic`, `ao`, `orm` (R/G/B = AO/roughness/metallic), `emissive`, `team`, dan `height` grayscale 16-bit. Normal tangent-space diturunkan dari height map.

Sebelas sampel emisi pascabake cocok dengan referensi. Empat segmen tetap dikendalikan oleh `indikator_konversi`. Render RTS biru, merah, dan kuning serta render aktif dan padam ada di folder kandidat. Relief permukaan paling mudah terlihat dari dekat. User meminta lanjut ke bangkai.

[File Blender](../../blender-assets/fraksi-1/konverter-besi/konverter-besi-f1-tekstur.blend) (12.659.655 byte), [render dekat](../../blender-assets/fraksi-1/konverter-besi/konverter-f1-pbr-dekat.png), [render padam](../../blender-assets/fraksi-1/konverter-besi/konverter-f1-pbr-padam.png), [skrip](../../blender-assets/fraksi-1/konverter-besi/bake_konverter_besi_f1.py), dan [laporan bake](../../blender-assets/fraksi-1/konverter-besi/laporan-tekstur.json).

## Mesh game

Sebanyak 32 mesh digabung menjadi lima bagian. Badan statis berisi **4.392 segitiga**. Empat bagian `indikator_01` hingga `indikator_04` masing-masing berisi 68 segitiga, dengan total aset **4.664 segitiga**. Ukuran tetap 5,15 × 5,15 × 4,5353 m dan pivot di tengah dasar. Koordinat material prosedural, material warna tim, dan normal tiap bidang dibawa dari sumber detail.

Sebelas sampel emisi cocok dengan tahap detail, termasuk satu putaran lengkap dan kondisi padam. Render dekat dan tiga warna tim dicek di Blender. Tahap ini memakai material prosedural sebagai sumber bake.

[File Blender](../../blender-assets/fraksi-1/konverter-besi/konverter-besi-f1-mesh-game.blend) (928.796 byte), [render dekat](../../blender-assets/fraksi-1/konverter-besi/konverter-f1-mesh-dekat.png), [skrip](../../blender-assets/fraksi-1/konverter-besi/buat_mesh_game_konverter_besi_f1.py), dan [audit mesh](../../blender-assets/fraksi-1/konverter-besi/laporan-mesh-game.json).

## Detail dan animasi indikator

Panel servis depan dan belakang mengikuti rusuk tabung. Kisi pendingin terpasang di kedua sisi. Dua pipa kuningan menghubungkan terminal depan ke dudukan mesin dan dikunci dengan klem. Dimensi tetap **5,15 × 5,15 × 4,5353 m**. Geometri hasil evaluasi berjumlah **4.664 segitiga**, terdiri dari 4.392 segitiga badan dan 272 segitiga indikator.

Cincin teal memakai empat mesh bernama `lensa_kubah_01` sampai `lensa_kubah_04`, di bawah Empty `indikator_konversi`. Saat aktif, satu putaran cahaya berlangsung satu detik pada 24 fps. Emisi naik pada frame 20–34 dan turun pada 104–118. Sebelas sampel memeriksa urutan, pengulangan, dan kondisi padam. Model dibuka pada frame 34. Gunakan ▶ pada Timeline untuk melihat siklus penuh.

[File Blender](../../blender-assets/fraksi-1/konverter-besi/konverter-besi-f1-detail-indikator.blend) (887.519 byte), [render aktif](../../blender-assets/fraksi-1/konverter-besi/konverter-f1-detail-aktif.png), [render padam](../../blender-assets/fraksi-1/konverter-besi/konverter-f1-detail-padam.png), dan [hasil audit](../../blender-assets/fraksi-1/konverter-besi/laporan-detail.json) tersedia di folder sumber. Render lain mencakup tampak belakang dan kamera RTS dengan tiga warna tim. User meminta lanjut ke mesh game.

## Blockout

Kandidat berasal dari [blockout buatan user](../../blender-assets/fraksi-1/energy-convert-to-iron.blend). Tabung berkubah dan fondasi bersudut memakai geometri asli. Tabung diperbesar 1,35× secara seragam. Fondasi dilebarkan agar terminal dapat ditempatkan di depan. Bagian baru terdiri dari dua terminal kuningan, ambang bermarka bahaya, pelat warna tim, dan satu cincin energi teal di kubah.

| Parameter | Usulan |
| --- | --- |
| Dimensi X × Y × Z | 5,15 × 5,15 × 4,5353 m |
| Tapak | 6 × 6 m, setara Konverter Fraksi 2 |
| Pivot | (0, 0, 0), tengah dasar |
| Orientasi | Depan +Y, ditandai muka terminal |
| Warna tim | Pelat kubah dengan material `FX1_TEAM_COLOR` |
| Segitiga hasil evaluasi | 2.640 |
| Ukuran file Blender | 829.029 byte |

Barisan 1:1 membandingkan [Konverter F1 dengan Pompa Minyak F1 dan Konverter F2](../../blender-assets/fraksi-1/konverter-besi/konverter-f1-barisan-1-1.png). Kedua pembanding memakai model Recoil dengan skala dikembalikan ke meter dan material netral. Render RTS 55° tersedia dalam [biru](../../blender-assets/fraksi-1/konverter-besi/konverter-f1-rts-biru.png), [merah](../../blender-assets/fraksi-1/konverter-besi/konverter-f1-rts-merah.png), dan [kuning](../../blender-assets/fraksi-1/konverter-besi/konverter-f1-rts-kuning.png).

[File Blender kandidat](../../blender-assets/fraksi-1/konverter-besi/konverter-besi-f1-blockout.blend), [tampak dekat](../../blender-assets/fraksi-1/konverter-besi/konverter-f1-dekat.png), [skrip](../../blender-assets/fraksi-1/konverter-besi/buat_blockout_konverter_besi_f1.py), dan [pengukuran](../../blender-assets/fraksi-1/konverter-besi/laporan-blockout.json) disimpan di folder sumber F1. SHA-256 memastikan file sumber tetap identik.

Cincin teal pada blockout memakai pose nyala tetap. User meminta lanjut ke detail dan animasi indikator.
