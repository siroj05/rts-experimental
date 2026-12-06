# Riot Tank Fraksi 2

**2026-12-04 · Mode B · Kandidat Recoil lulus uji terisolasi dan disetujui user.**

## Ekspor kandidat dan uji Recoil

Paket Mode B memakai kunci calon **riot_tank_f2** dan skala **8 elmo/m**. GLB standar menyematkan PBR, dengan mask tim dan height sebagai PNG pendamping. Varian Recoil memakai GLB dengan file pendamping tekstur tex1/tex2. Kandidat ada di .cache/kandidat/fraksi-2/riot-tank/.

| Model | Segitiga | GLB standar | GLB Recoil |
| --- | ---: | ---: | ---: |
| Hidup | 5.948 | 5.278.376 byte | 650.116 byte |
| Bangkai | 1.284 | 8.197.236 byte | 139.580 byte |

Ekspor membuang 48 segitiga hidup yang sejak sumber berluas nol. Model hidup terdiri dari sasis (290), turret (230), tabung (892), dan enam roda (756 per roda). Pivot, hierarki bagian, UV, normal dan batas model diverifikasi setelah konversi. Turret menaungi laras, tabung, dan soket moncong. Roda tengah langsung mengikuti badan, sementara roda depan dan belakang punya pivot kemudi sendiri.

Uji grafis di salinan **Central Hill 1v1** selesai tanpa error Lua atau fatal. Panel turret dan tiga strip laras tampil biru, merah, dan kuning. Keenam roda bergulir selama unit menempuh **116,90 elmo**. Roda depan dan belakang membelok berlawanan arah, dengan kemudi roda tengah tetap netral. Uji yaw 90° dan 270° serta elevasi +28° dan −4° menjaga jarak soket **19,350 elmo** dari engsel. Hentakan visual menggeser tabung dan soket **0,704 elmo**. Kilatan di moncong tertangkap layar dan unit yang dihancurkan berubah menjadi feature bangkai.

Skenario uji meminjam gerak Light Tank F2 dan mengatur pose melalui skrip uji. Hasilnya berlaku untuk kandidat model. Lihat [kalibrasi bersama Riot F1 dan F2](kalibrasi-riot.md) untuk statistik yang diuji. Normal dan roughness tersedia di atlas; tangkapan ini memakai jalur tex1/tex2 Recoil, sehingga relief PBR halus sebagaimana terlihat di Blender belum diuji di renderer game.

- [Manifest kandidat](../.cache/kandidat/fraksi-2/riot-tank/manifest-kandidat.json), [geometri dan pivot](../.cache/kandidat/fraksi-2/riot-tank/geometri.json), [kontrak rig](../.cache/kandidat/fraksi-2/riot-tank/rig-kandidat.json), dan [hasil cek](../.cache/kandidat/fraksi-2/riot-tank/hasil-cek.json)
- [Tiga warna tim](../.cache/kandidat/fraksi-2/riot-tank/shot-00-riot-tiga-tim.png), [kilatan moncong](../.cache/kandidat/fraksi-2/riot-tank/shot-04-riot-soket.png), [bangkai](../.cache/kandidat/fraksi-2/riot-tank/shot-06-riot-bangkai-bersih.png), dan [log uji](../.cache/kandidat/fraksi-2/riot-tank/uji-recoil.log)
- [Skrip ekspor](../../blender-assets/fraksi-2/riot-tank-f2-review/ekspor_riot_f2.py), [konverter Recoil](../../blender-assets/fraksi-2/riot-tank-f2-review/siapkan_recoil_riot_f2.py), dan [skrip uji](../../blender-assets/fraksi-2/riot-tank-f2-review/uji_recoil_riot_f2.py)

## Bangkai

Bangkai berasal dari mesh hidup yang sudah dibake. Sudut depan sasis ditekuk, turret dimiringkan dan atapnya dijebol, laras dipatahkan, serta roda depan kiri lepas di dekat hidung sasis. Sisa kamuflase masih terlihat di bawah lapisan gosong. Roda lepas dan puing berada di dalam batas model hidup. Roda lepas diperiksa agar tidak memotong permukaan sasis.

| Ukuran | Hasil |
| --- | --- |
| Panjang × lebar × tinggi | 6,08 × 3,20 × 3,14 m |
| Geometri | 1.284 segitiga, 21,4% dari model hidup |
| Pivot dan arah | (0, 0, 0), +Y. Titik terendah mesh Z = 0,003 m |
| Mesh dan material | 1 mesh statis, 1 material tanpa emisi atau warna tim |
| Atlas bangkai | 1024 × 1024, base color, normal dan ORM |

Pemeriksaan setelah buka ulang mengonfirmasi nol segitiga berluas nol, nol texel UV bertumpuk pada atlas, dan tiga PNG terkemas sama dengan file mentah. File Blender sekitar 17,0 MB dan memuat model hidup, demo rig, bangkai, serta scene perbandingan. Sumber bake hidup lolos pemeriksaan SHA-256. Render Cycles 32 sampel memerlukan sekitar 16–18 detik per gambar.

Varian ini memakai satu pose statis. Roda lepas sebagian tertutup hidung sasis dari kamera tinggi, sementara turret jebol dan laras patah menjadi penanda yang paling terbaca dari atas. Bangkai disetujui untuk ekspor kandidat.

- [File Blender](../../blender-assets/fraksi-2/riot-tank-f2-review/riot-tank-f2-bangkai.blend)
- [Barisan hidup dan bangkai](../../blender-assets/fraksi-2/riot-tank-f2-review/riot-tank-f2-bangkai-barisan.png) dan [render dekat](../../blender-assets/fraksi-2/riot-tank-f2-review/riot-tank-f2-bangkai-detail.png)
- [Atlas mentah](../../blender-assets/fraksi-2/riot-tank-f2-review/tekstur-bangkai-riot-f2-1k/), [audit](../../blender-assets/fraksi-2/riot-tank-f2-review/audit-bangkai-riot-f2.json), dan [skrip](../../blender-assets/fraksi-2/riot-tank-f2-review/buat_bangkai_riot_f2.py)

## UV dan bake PBR 2K

Atlas tunggal **2048 × 2048** berisi base color dan emissive (sRGB), normal tangent-space, ORM linear, mask tim, dan height grayscale **16-bit**. R pada ORM menyimpan AO, G roughness, dan B metallic. Keenam PNG juga dikemas ke dalam file Blender (8,86 MB). Height disimpan sebagai sumber relief dan pratinjau memakai normal map.

Hatch turret dan panel servis mendapat relief baut kecil serta tepi aus ringan, memakai material prosedural Blender. Kamuflase, lampu depan-belakang, tiga strip laras, dan panel warna tim di atap ikut dibake. Render tiga tim menguji biru, merah, dan kuning. Detail baut paling jelas di render dekat. Di kamera RTS, bentuk panel dan ventilasi lebih menonjol daripada relief halus.

Model tetap **5.996 segitiga** pada 12 mesh. UV punya margin bake 7 piksel dan **nol texel bertumpuk** pada raster 2K. Dari 48 segitiga yang luas UV-nya nol, semuanya juga sudah berluas nol pada mesh sumber. Verifikasi setelah buka ulang menemukan posisi vertex, hierarki 21 node, soket, material tim pada 122 muka, dan transform di seluruh 249 frame sama dengan file detail. Waktu bake lokal 9–12 detik per peta. Render Cycles 1440 × 1020 sekitar 21 detik per gambar.

Bake disetujui untuk pembuatan bangkai.

- [File Blender bake](../../blender-assets/fraksi-2/riot-tank-f2-review/riot-tank-f2-bake-2k.blend)
- [Render RTS](../../blender-assets/fraksi-2/riot-tank-f2-review/riot-tank-f2-bake-rts.png), [render dekat](../../blender-assets/fraksi-2/riot-tank-f2-review/riot-tank-f2-bake-depan.png), [tiga warna tim](../../blender-assets/fraksi-2/riot-tank-f2-review/riot-tank-f2-bake-tiga-tim.png), dan [perbandingan panel](../../blender-assets/fraksi-2/riot-tank-f2-review/riot-tank-f2-bake-banding-panel.png)
- [PNG mentah](../../blender-assets/fraksi-2/riot-tank-f2-review/tekstur-riot-f2-2k/), [audit bake](../../blender-assets/fraksi-2/riot-tank-f2-review/audit-bake-riot-f2-2k.json), dan [audit buka ulang](../../blender-assets/fraksi-2/riot-tank-f2-review/audit-buka-ulang-riot-f2-2k.json)
- [Skrip bake](../../blender-assets/fraksi-2/riot-tank-f2-review/bake_riot_f2_2k.py), [material prosedural](../../blender-assets/fraksi-2/riot-tank-f2-review/lapisan_pbr_riot_f2.py), dan [skrip verifikasi](../../blender-assets/fraksi-2/riot-tank-f2-review/uji_bake_riot_f2.py)

## Detail badan dan turret

Kisi mesin ganda ditempatkan di dek belakang agar terlihat dari kamera RTS. Di depan ada panel inspeksi di sisi berlawanan dari visor pengemudi dan dua lampu putih kebiruan. Sasis mendapat tutup servis samping dan lampu belakang merah. Hatch atap turret berada di sisi kiri, berdampingan dengan panel warna tim yang sudah ada. Tiga strip laras masih memakai material warna tim yang sama. Seluruh detail dibuat di Blender tanpa aset luar.

| Tambahan | Segitiga |
| --- | ---: |
| Detail sasis | 150 |
| Detail turret | 30 |
| **Model detail total** | **5.996** |

Uji ulang mencakup 648 kombinasi putaran, elevasi, dan hentakan, serta 249 frame demo. Tidak ditemukan irisan baru antara detail dan sasis, roda, turret, atau laras. Posisi soket diverifikasi di setiap frame demo. Pengukuran lokal evaluasi Blender per frame mempunyai median 0,11 ms. Render Cycles 1440 × 1020 memerlukan sekitar 17 detik per gambar.

Kisi, garis kait, dan lampu tipis masih memakai bidang terpisah pada pratinjau Blender. Ketebalan relief dan pemisahan materialnya perlu diperiksa pada UV dan bake 2K. Model hidup dan demo tetap tersedia sebagai scene terpisah.

- [File Blender](../../blender-assets/fraksi-2/riot-tank-f2-review/riot-tank-f2-detail.blend)
- [Render RTS](../../blender-assets/fraksi-2/riot-tank-f2-review/riot-tank-f2-detail-rts.png), [depan](../../blender-assets/fraksi-2/riot-tank-f2-review/riot-tank-f2-detail-depan.png), dan [belakang](../../blender-assets/fraksi-2/riot-tank-f2-review/riot-tank-f2-detail-belakang.png)
- [Audit](../../blender-assets/fraksi-2/riot-tank-f2-review/audit-riot-f2-detail.json) dan [skrip](../../blender-assets/fraksi-2/riot-tank-f2-review/buat_detail_riot_f2.py)

## Rig kemudi dan turret

Keempat roda depan dan belakang berbelok berlawanan arah. Roda tengah mengikuti putaran jalan dengan sudut kemudi tetap. Kecepatan putaran masing-masing roda mengikuti lintasannya. Pada demo, sudut kemudi roda dalam mencapai 19,49°.

Turret berputar 360°. Elevasi laras −4° sampai +28°, dengan titik putar di pangkal laras. Hentakan visual menggeser laras 8,8 cm bersama soket moncong. Model hidup tetap 5.816 segitiga.

Uji di Blender mencakup 648 kombinasi putaran turret, elevasi dan posisi hentakan, serta 249 frame demo maju, belok, berhenti, mundur dan bidik. Sambungan asli dudukan turret dan atap sasis tetap bersinggungan. Di luar sambungan itu, uji tidak menemukan benturan roda, turret, atau bagian laras yang keluar dari dudukan. Posisi soket moncong diverifikasi sepanjang demo. Rig dipakai kembali pada tahap detail.

- [File Blender dengan demo](../../blender-assets/fraksi-2/riot-tank-f2-review/riot-tank-f2-rig.blend)
- [Render kemudi](../../blender-assets/fraksi-2/riot-tank-f2-review/riot-tank-f2-rig-kemudi.png) dan [render elevasi](../../blender-assets/fraksi-2/riot-tank-f2-review/riot-tank-f2-rig-bidik.png)
- [Audit pose dan pivot](../../blender-assets/fraksi-2/riot-tank-f2-review/audit-rig-riot-f2.json) dan [skrip rig](../../blender-assets/fraksi-2/riot-tank-f2-review/buat_rig_riot_f2.py)

## Revisi ban militer

Riot F2 memakai tiga lajur tapak balok dengan blok tengah berselang, serta velg cakram dengan empat ceruk dan tutup hub baja. Ban F1 memakai tapak chevron dan enam baut yang terlihat dari luar. Render perbandingan memakai roda depan kanan dari kedua model.

Keenam pusat poros dan radius ban **0,6155 m** tetap mengikuti tahap skala. Jumlah model menjadi **5.816 segitiga**, termasuk 756 per roda. Pada 432 sampel putaran lurus, permukaan roda tidak beririsan dengan sasis. Uji belokan tercatat di tahap rig.

- [Blender revisi ban](../../blender-assets/fraksi-2/riot-tank-f2-review/riot-tank-f2-ban-militer.blend)
- [Perbandingan ban F1 dan F2](../../blender-assets/fraksi-2/riot-tank-f2-review/riot-f1-f2-perbandingan-ban.png) dan [render dekat Riot F2](../../blender-assets/fraksi-2/riot-tank-f2-review/riot-tank-f2-ban-militer-detail.png)
- [Audit](../../blender-assets/fraksi-2/riot-tank-f2-review/audit-riot-f2-ban-militer.json)

## Pratinjau skala awal

Model berasal dari blockout enam roda buatan user di `blender-assets/fraksi-2/riot-tank-f2.blend`. Salinan kerja mempertahankan bentuk badan dan turret, dengan depan Blender +Y dan pivot di tengah dasar. Semua detail dan material baru dibuat di Blender memakai sumber proyek.

| Model | Panjang × lebar × tinggi |
| --- | --- |
| Riot F1 kandidat | 5,83 × 3,20 × 3,23 m |
| Riot F2 usulan 0,87× | 6,08 × 3,16 × 3,18 m |

Enam roda mempertahankan pusat poros blockout relatif terhadap sasis. Ban memakai dua baris tapak balok berselang, velg cekung, dan lima kepala baut. Pengujian setiap 5° sepanjang satu putaran menemukan nol irisan permukaan ban terhadap badan. Ini pengujian putaran lurus sebelum kemudi dibuat.

Material pratinjau memakai [kamuflase piksel Fraksi 2](camo-piksel-fraksi-2.md), dengan panel atap dan tiga strip melingkar di tengah laras memakai `FX2_TEAM_COLOR`. Jumlahnya **5.630 segitiga**, termasuk 725 per roda, badan 140, turret 204, laras 892, dan panel atap 44.

Pengerjaan kandidat F2 mencakup bake, bangkai, ekspor, dan uji Recoil terisolasi. Kalibrasi ditahan sampai Riot F2 lolos, lalu kedua fraksi dibandingkan bersama.

- [File Blender](../../blender-assets/fraksi-2/riot-tank-f2-review/riot-tank-f2-skala-ban.blend)
- [Barisan 1:1](../../blender-assets/fraksi-2/riot-tank-f2-review/riot-tank-f2-barisan.png), [render RTS](../../blender-assets/fraksi-2/riot-tank-f2-review/riot-tank-f2-rts.png), dan [detail ban](../../blender-assets/fraksi-2/riot-tank-f2-review/riot-tank-f2-detail-ban.png)
- [Audit](../../blender-assets/fraksi-2/riot-tank-f2-review/audit-riot-f2-blockout.json) dan [skrip](../../blender-assets/fraksi-2/riot-tank-f2-review/buat_riot_f2_skala_ban.py)
