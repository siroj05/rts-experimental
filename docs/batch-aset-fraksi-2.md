# Batch aset Fraksi 2 untuk Recoil

**28 November 2026.** Aset yang sudah disetujui dikumpulkan sebelum diekspor bersama. Paket berada di `.cache/kandidat/fraksi-2/batch-recoil/`. `inventaris.json` mencatat sumber, jumlah segitiga, ukuran, dan SHA-256 setiap salinan.

| Aset | Hidup / bangkai (segitiga) | Isi paket | Hasil uji yang tersedia |
| --- | ---: | --- | --- |
| Scout Tank | 3.686 / 774 | GLB, varian Recoil, rig, sidecar, dan tekstur | Uji grafis kandidat Recoil lulus. Varian hidup dengan fase track 5.094 segitiga. [Laporan](scout-tank-fraksi-2.md) |
| Medium Tank | 5.246 / 1.118 | GLB, varian Recoil, rig, sidecar, dan tekstur | Uji grafis kandidat Recoil lulus. Varian hidup dengan fase track 5.614 segitiga. [Laporan](medium-tank-fraksi-2.md) |
| Heavy Tank | 5.192 / 5.510 | GLB, varian Recoil, rig, sidecar, dan tekstur | Uji grafis kandidat Recoil lulus untuk tiga warna tim, roda, fase track, elevasi tiga soket, dan bangkai. Varian hidup dengan fase track 5.760 segitiga. [Laporan](heavy-tank-fraksi-2.md) |
| Tank Ringan | 5.676 / 5.028 | GLB, varian Recoil, atlas PBR, rig, sidecar, dan tekstur | Uji grafis kandidat lulus untuk tiga warna tim, roda, empat fase track per sisi, elevasi, dan bangkai. Varian hidup dengan seluruh fase 5.876 segitiga. [Laporan](tank-ringan-fraksi-2.md) |
| Tank Insinyur | 5.684 / 1.324 | GLB, varian Recoil, atlas PBR, rig, skrip unit, sidecar, dan tekstur | Uji grafis kandidat lulus untuk tiga warna tim, roda, delapan fase track per sisi, lengan konstruksi, dan bangkai. Varian hidup dengan seluruh fase 5.684 segitiga. [Laporan](tank-insinyur-fraksi-2.md#ekspor-kandidat-dan-uji-recoil) |
| Medium Tank Destroyer | 4.920 / 1.192 | GLB, varian Recoil, atlas PBR, rig, sidecar, dan tekstur | Uji grafis kandidat lulus untuk tiga warna tim, roda, delapan fase track per sisi, elevasi blok laras, dan bangkai. Varian hidup dengan seluruh fase 5.592 segitiga. [Laporan](medium-destroyer-fraksi-2.md#ekspor-kandidat-dan-uji-recoil) |
| HQ (Inti Komando) | 4.716 / 1.152 | Satu `.blend` berisi model hidup dan bangkai, atlas mentah, dan tiga render | Hidup dan bangkai diverifikasi di Blender. GLB percobaan tersedia untuk uji batch. [Laporan](hq-fraksi-2.md) |
| Robot Infanteri | 2.400 / 600 | `.blend` bersama Roket, atlas mentah, render bangkai, dan video demo | Mesh, UV, rig jalan, dan demo rentetan dicek di Blender. [Laporan](robot-fraksi-2.md) |
| Robot Roket | 2.924 / 728 | `.blend` bersama Infanteri, atlas mentah, render bangkai, dan video demo | Mesh, UV, rig jalan, dan demo empat peluncuran kiri serta empat kanan dicek di Blender. [Laporan](robot-fraksi-2.md) |
| Pabrik Robot | 3.064 / 724 | Satu `.blend` berisi model hidup dan bangkai, atlas mentah dan render | Pintu gulung diuji di 63 pose. Indikator, warna tim, dan bangkai dicek di Blender. [Laporan](pabrik-robot-fraksi-2.md) |
| Pabrik Kendaraan | 2.900 / 682 | Satu `.blend` berisi model hidup dan bangkai, atlas mentah, render, serta laporan rig | Pintu gulung diuji di 79 pose dan jalur Heavy Tank di 21 frame. Model hidup dan bangkai dicek di Blender. [Laporan](pabrik-kendaraan-fraksi-2.md) |
| Menara Pertahanan | 2.116 / 602 | Model hidup camo piksel barisan dan bangkai dalam satu `.blend`, atlas mentah, serta render | Camo dipastikan cocok saat file dibuka ulang. Geometri dan kontrol model hidup diperiksa pada 13 pose. [Laporan menara](../../blender-assets/fraksi-2/tower-defense-f2-review/catatan-tower-f2.md#bangkai) |
| Depot | 2.888 / 716 | Satu `.blend` berisi model hidup dan bangkai, 16 PNG atlas mentah, enam render, serta laporan | Model hidup, bangkai, pivot, dan PNG terkemas diverifikasi dari salinan batch di Blender. [Laporan](depot-fraksi-2.md) |
| Relay | 2.156 / 684 | Satu `.blend` berisi model hidup dan bangkai, 16 PNG atlas mentah, enam render, serta laporan | Model hidup, bangkai, pivot, dan PNG terkemas diverifikasi dari salinan batch di Blender. [Laporan](relay-fraksi-2.md) |
| Substation | 3.652 / 908 | Satu `.blend` berisi model hidup dan bangkai, 16 PNG atlas mentah, enam render, serta laporan | Model hidup, bangkai, pivot, dan PNG terkemas diverifikasi dari salinan batch di Blender. [Laporan](substation-fraksi-2.md) |

Batch berisi 15 aset dan 423 berkas yang cocok dengan inventaris SHA-256. Semua 37 berkas Medium Tank Destroyer cocok dengan paket kandidat yang lulus uji. Enam paket tank memiliki varian Recoil dan lulus uji grafis masing-masing. Nama model, sidecar, dan tekstur Destroyer diperiksa terhadap paket lain dan isi game aktif.

## Serah terima ekspor dan integrasi ke Claude

User menyerahkan ekspor final dan integrasi kepada Claude pada 28 November 2026. Paket sumber `.cache/kandidat/fraksi-2/batch-recoil/` tetap menjadi acuan. Inventarisnya sudah dicocokkan ulang dengan SHA-256 seluruh 423 berkas (826.269.577 byte). Enam kandidat tank siap dipakai ulang dari manifest masing-masing. Sembilan aset lainnya memiliki ekspor percobaan terpisah di `.cache/kandidat/fraksi-2/ekspor-batch/`. Paket percobaan masih memerlukan uji ulang dan belum dipublikasikan ke inventaris batch atau game aktif.

| Kunci dasar | Sumber relatif terhadap `batch-recoil/` | Segitiga ekspor percobaan hidup / bangkai |
| --- | --- | ---: |
| `inti_komando` | `hq-f2/hq-f2-bangkai.blend` | 4.708 / 1.152 |
| `robot_infanteri` | `robot-f2/robot-f2-bangkai.blend` | 2.400 / 600 |
| `robot_roket` | `robot-f2/robot-f2-bangkai.blend` | 2.924 / 728 |
| `pabrik_robot` | `pabrik-robot-f2/pabrik-robot-f2-bangkai.blend` | 3.064 / 724 |
| `pabrik_kendaraan` | `pabrik-kendaraan-f2/pabrik-kendaraan-f2-bangkai.blend` | 2.900 / 682 |
| `menara_pertahanan` | `tower-defense-f2/tower-defense-f2-bangkai-camo-piksel.blend` | 2.052 / 602 |
| `gudang` | `depot-f2/depot-f2-bangkai.blend` | 2.888 / 716 |
| `tiang_relay` | `relay-f2/relay-f2-bangkai.blend` | 2.156 / 684 |
| `gardu` | `substation-f2/substation-f2-bangkai.blend` | 3.652 / 908 |

Root Blender mengikuti `fx2_<kunci>` dan `fx2_<kunci>_bangkai`. Skala konversi 8 elmo per meter. Ekspor percobaan per aset punya `manifest-kandidat.json`, `geometri.json` (pivot, hierarki, soket, batas, pose), dan `hasil-cek.json` (segitiga per bagian serta ukuran). Ekspor membuang 8 segitiga berluas nol dari HQ dan 64 dari laras menara. Semua model hidup dan bangkai ada dalam rentang 600–6.000 segitiga. GLB umum membawa tekstur PBR, sedangkan pasangan tekstur Recoil memakai kanal warna tim, emisi, dan refleksi. Normal, ORM, dan height sumber tetap tersedia di paket Blender dan atlas mentah.

### Temuan uji Recoil

- Log di `.cache/uji-visual/fraksi-2-batch/uji.log` menunjukkan 15 model hidup berhasil dibuat dan fixture membuat 15 feature bangkai. Kedua robot berpindah dan telapak bergerak. Uji batch belum lulus karena dua kegagalan berikut.
- `SOKET_moncong` menara memakai `weapon_socket = 0`. Uji awal melewatkannya karena ekspor memeriksa nilainya sebagai boolean. Skrip ekspor kini memeriksa keberadaan properti. File percobaan menara masih dari ekspor sebelum koreksi.
- Skrip Tank Insinyur membutuhkan data lengan `gamedata/tank_insinyur_f2-rig.lua` sekaligus entri `tank_insinyur_f2` di tabel rig yang dipakai `unit_fraksi1.lua`. Fixture kini memasang keduanya. Koreksi ini masih menunggu uji ulang.
- Salinan F1 + F2 mencapai batas pool tekstur bawaan 512 MiB saat memuat. Dengan `TextureMemPoolSize=1024` khusus salinan uji, engine melewati pemuatan dan memunculkan roster. Nilai rilis dan anggaran tekstur perlu diuji saat integrasi.

### Jalur lanjut untuk Claude

1. Jalankan `tools/ekspor_batch_fraksi2.py` di Blender background, lalu `python tools/siapkan_batch_fraksi2.py` dari root repo jika memakai jalur konversi percobaan. Gunakan sumber batch yang sudah diperiksa hash-nya. Berkas pendukung ada di `tools/pabrik_fraksi2_kandidat.lua` dan `tools/uji_batch_fraksi2.*`.
2. Jalankan `python tools/uji_batch_fraksi2.py` di salinan terisolasi. Selesaikan cek soket, animasi jalan dan track, kedua pintu buka/tutup, 15 bangkai dan tiga warna tim. Pintu Robot punya 9 bilah dan pintu Kendaraan 15 bilah. Fixture memicu pintu lewat skrip dan memakai UnitDef sementara. Soket `produksi` dan `nano` untuk HQ dan kedua pabrik adalah usulan yang perlu divalidasi terhadap yard map dan rute keluar unit. Uji produksi, senjata, dan statistik dilakukan saat integrasi.
3. Setelah ada `hasil-uji-batch.json` yang lulus, `python tools/siapkan_batch_fraksi2.py --publish` dapat menambahkan ekspor yang sudah diuji dan checksum-nya ke inventaris kandidat. Integrasi game mencakup roster, statistik, opsi produksi, rig, dan pengujian pertandingan.
