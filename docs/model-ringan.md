# Model ringan Fraksi 1

**Status per 24 November 2026** • Delapan kandidat siap dinilai. Geometri berasal dari GLB aktif Recoil, yang sudah memakai skala 8 elmo/m, hierarki, soket, dan fase track versi game. GLB V1 dipakai untuk memverifikasi jumlah segitiga dan asal bagian, serta memasok normal map sumber bila tersedia. Semua aset berasal dari proyek ini.

## Segitiga, ukuran, dan pivot

Kolom **pose** menghitung jumlah maksimum yang tampil bersamaan. Tiap sisi track menampilkan satu dari lima mesh fase. Kolom **file** memasukkan semua fase tersimpan. GLB di kolom ukuran adalah model khusus Recoil, dalam MiB, dengan atlas game sebagai berkas eksternal.

| Unit | Pose asli → kandidat | File asli → kandidat | GLB asli → kandidat | Node | Δ pivot maksimum |
|---|---:|---:|---:|---:|---:|
| Medium Tank | 76.566 → **15.757** | 146.454 → 24.957 | 8,94 → 2,12 | 49 | 0 cm |
| Tank Destroyer | 74.654 → **14.624** | 279.614 → 33.024 | 20,55 → 2,82 | 39 | 0 cm |
| Light Tank | 72.948 → **15.020** | 212.724 → 29.280 | 14,95 → 2,61 | 28 | 0 cm |
| Light Artillery | 49.728 → **16.398** | 132.672 → 33.006 | 9,39 → 2,89 | 17 | 0 cm |
| Scout Halftrack | 30.210 → **16.404** | 52.738 → 27.604 | 3,42 → 2,19 | 30 | 0 cm |
| Engineer Bot | 12.328 → **4.820** | 35.368 → 8.532 | 2,50 → 0,83 | 25 | 0 cm |
| Infantry Robot | 4.408 → **4.408** | 4.408 → 4.408 | 0,31 → 0,35 | 6 | 0 cm |
| Rocket Robot | 9.924 → **4.968** | 9.924 → 4.968 | 0,48 → 0,33 | 14 | 0 cm |

Hierarki, nama, urutan, node tanpa mesh, dan seluruh transform sama persis dengan GLB aktif. Selisih posisi pivot **0 cm** dihitung dari kesamaan transform lokal dan relasi induk. `rig_fraksi1.lua`, `medium_tank_rig.lua` dan referensi kaki Infantry Robot dicocokkan dengan node kandidat. Bodi Medium Tank tetap bernama `model` dan `model_tim` sesuai impor Recoil. Roda V1 pada tiap poros telah dibagi kiri/kanan di Recoil, jadi kandidat memakai nama Recoil itu.

| Unit | Bagian |
|---|---|
| Medium Tank | `model`, `model_tim`, `turret`, `laras`, roda 0–16 per sisi, kedua track beserta fase, `moncong` |
| Tank Destroyer | `badan`, `laras`, roda 0–25, kedua track beserta fase, `moncong` |
| Light Tank | `badan`, `turret`, `laras`, roda 0–13, kedua track beserta fase, `moncong` |
| Light Artillery | `badan`, `laras`, roda 0–3, kedua track beserta fase, `moncong` |
| Scout Halftrack | `badan`, `turret`, `laras`, roda 0–15, kedua track beserta fase, `moncong` |
| Engineer Bot | `badan`, `atas`, roda 0–11, kedua track beserta fase, `nano` |
| Infantry Robot | `badan`, paha dan betis kiri/kanan, `moncong` |
| Rocket Robot | `badan`, `turret`, paha/betis/telapak kiri-kanan, housing dan batang piston kedua sisi, `moncong`, `moncong_2` |

Masing-masing `audit.json` menyimpan nama lengkap, jumlah segitiga sebelum dan sesudah per bagian, referensi rig yang diperiksa, dan selisih batas mesh. Selisih batas terbesar 2,35 cm pada `track_kanan_1` Light Tank dan 2 cm pada `track_kanan` Medium Tank. Keduanya selisih geometri, dengan pivot tetap identik.

## Kandidat dan bake

Hasil ada di `.cache/kandidat-model-ringan/<kunci>/`. GLB integrasi memakai nama yang sama dengan file di `objects3d/` dan satu primitive per mesh. Bila diintegrasikan oleh Claude, GLB itu bekerja dengan sidecar `.glb.lua` serta atlas `tex1` dan `tex2` yang sudah ada. Salinan atlas dan sidecar tersedia di setiap folder. Kedua atlas Recoil dipertahankan byte per byte, termasuk warna tim, emisi, dan pantulan.

Penyederhanaan mesh memakai Meshoptimizer per bagian dengan bobot UV dan normal. Blender 5.2.3 memproyeksikan mesh penuh ke mesh kandidat sebagai **normal tangent-space 2048 × 2048**. Setiap bagian, termasuk fase track, dipisahkan saat bake supaya proyeksi mengambil detail dari bagian yang tepat. Atlas baru memiliki UV sendiri di `TEXCOORD_2`. Normal map tersedia sebagai `normal-bake.png` dan terpasang di `*-preview-pbr.glb` untuk diperiksa di Blender atau penampil glTF. `TEXCOORD_0` dan `TEXCOORD_1` di GLB Recoil tetap menunjuk ke UV atlas game. Robot Infanteri sudah memenuhi target sejak awal, jadi topologinya tetap.

Shader model Recoil yang sekarang belum memakai peta normal ini. Screenshot Recoil memperlihatkan hasil dari geometri kandidat, normal vertex, dan material game. Relief kecil seperti baut, garis sambungan, dan pola track yang dipindah ke bake membutuhkan shader yang membaca peta normal untuk tampil penuh. Siluet dan warna tim tetap terbaca pada pemeriksaan RTS. FPS pertempuran besar belum diukur.

## Screenshot

Kamera Recoil 55,6°, jarak yang disetel 40 m dan 150 m, resolusi 1600 × 900, bayangan aktif. Perbandingan memakai model penuh di kedua jarak dengan penggantian LOD dinonaktifkan pada salinan uji agar yang dibandingkan memang dua mesh ini. Panel berikut adalah potongan screenshot pada skala piksel yang sama. PNG penuh ada di folder unit.

| Unit | Perbandingan |
|---|---|
| Medium Tank | [40 m dan 150 m](../.cache/kandidat-model-ringan/medium_tank/perbandingan-rts.jpg) |
| Tank Destroyer | [40 m dan 150 m](../.cache/kandidat-model-ringan/medium_tank_destroyer/perbandingan-rts.jpg) |
| Light Tank | [40 m dan 150 m](../.cache/kandidat-model-ringan/tank_ringan/perbandingan-rts.jpg) |
| Light Artillery | [40 m dan 150 m](../.cache/kandidat-model-ringan/artileri_ringan/perbandingan-rts.jpg) |
| Scout Halftrack | [40 m dan 150 m](../.cache/kandidat-model-ringan/pengintai/perbandingan-rts.jpg) |
| Engineer Bot | [40 m dan 150 m](../.cache/kandidat-model-ringan/robot_insinyur/perbandingan-rts.jpg) |
| Infantry Robot | [40 m dan 150 m](../.cache/kandidat-model-ringan/robot_infanteri/perbandingan-rts.jpg) |
| Rocket Robot | [40 m dan 150 m](../.cache/kandidat-model-ringan/robot_roket/perbandingan-rts.jpg) |

Uji Recoil grafis memuat delapan GLB kandidat di salinan terisolasi dan menghasilkan 16 screenshot kandidat serta 16 screenshot versi aktif. Kedua log berakhir tanpa error Lua. SHA-256 delapan GLB asal dan konten atlas game diverifikasi. [Ringkasan 40 m](../.cache/kandidat-model-ringan/ringkasan-rts.jpg)
