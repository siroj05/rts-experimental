# Heavy Tank Fraksi 2

**27 November 2026 — kandidat Recoil masuk batch Fraksi 2.** Bentuk dasar, motif mata track, dan rig berasal dari sumber asli Heavy Tank. Kandidat menggunakan palet dan PNG kamuflase piksel dari [barisan Fraksi 2](camo-piksel-fraksi-2.md).

| Bagian | Segitiga sumber | Segitiga kandidat |
| --- | ---: | ---: |
| Hidup | 26.203 | 5.217 |
| Bangkai | 6.489 | 5.519 |

Model hidup terdiri dari badan 1.052, turret 1.017, laras 680, tujuh poros masing-masing 184, track kanan 594, dan track kiri 586 segitiga. Pada tabel ini sabuk statis dihitung bersama track. Pengurangan model hidup 80,1%. Kedua model berada dalam anggaran 600–6.000 segitiga.

Roda memakai 12 sisi. Baut, alur hub, dan motif panah mata track dipertahankan lewat base color dan normal map. Kedua track masing-masing mempertahankan 71 mata, dengan bentuk segitiga dan lintasan semula. Audit Blender mencocokkan pivot, tiga soket moncong, dan pose rig pada tujuh frame. Kedua mata yang disampel bergerak relatif ke sasis sejauh 0,805 m pada frame 1–24, tetap diam saat jeda, dan kembali pada frame 109. Batas model hidup pada pose netral cocok hingga kurang dari satu milimeter. Dimensi referensi dalam Blender 5,839 × 7,925 × 3,521 m (X × Y × Z), dasar Z=0 dan depan +Y.

Atlas PBR 2048² berisi base color, normal, ORM, mask tim, emissive, dan height 16-bit. AO, roughness, serta metallic tersedia terpisah. Atlas memakai area 1792² untuk UV sumber dan ruang di sisinya untuk permukaan roda dan track. Metallic rata-rata pada area pelat bercamo naik dari 0,55 ke 0,94, dengan roughness rata-rata 0,36. Mask tim dan area lampu dikecualikan dari peningkatan itu. Bangkai memakai atlas gosong sumber. Pembukaan ulang Blender mencocokkan sembilan PNG terkemas dengan file mentah.

`heavy-f2-game-ringan.blend` (95.884.063 byte) membuka tampak RTS model hidup. Scene `FX2_Heavy_Tank_Bangkai` memuat bangkai. Render [perbandingan RTS](../../blender-assets/fraksi-2/heavy-tank-track/game-ringan/heavy-f2-perbandingan-rts.jpg), [close-up](../../blender-assets/fraksi-2/heavy-tank-track/game-ringan/heavy-f2-ringan-dekat.png), [merah](../../blender-assets/fraksi-2/heavy-tank-track/game-ringan/heavy-f2-ringan-tim-merah.png), [kuning](../../blender-assets/fraksi-2/heavy-tank-track/game-ringan/heavy-f2-ringan-tim-kuning.png), dan [bangkai](../../blender-assets/fraksi-2/heavy-tank-track/game-ringan/heavy-f2-ringan-bangkai.png) telah diperiksa. Pantulan studio membuat petak camo di atap terlihat lebih terang. Relief baut roda dan rusuk track kini lebih datar dari dekat.

Jalankan `buat_atlas_heavy_f2.py` dengan Python, NumPy, Pillow, dan PyPNG. Jalankan `ringankan_heavy_f2.py` di Blender pada `tahap-9-bangkai/fx2-heavy-tank-bangkai.blend`. Ukuran dan audit tersimpan di `heavy-f2-game-ringan-report.json`.

## Ekspor dan uji Recoil

| Model | GLB standar | Recoil tersimpan | Recoil tampil | Ukuran GLB standar / Recoil |
| --- | ---: | ---: | ---: | ---: |
| Hidup | 5.192 | 5.760 | 4.624 | 7.651.820 / 419.308 byte |
| Bangkai | 5.510 | 5.510 | 5.510 | 3.700.912 / 480.648 byte |

Validasi mesh Blender membuang muka berulang pada salinan ekspor, setara dengan 25 segitiga hidup dan 9 segitiga bangkai. GLB standar mempertahankan 12 bagian, pivot, elevasi −3° hingga +18°, tiga soket moncong, ukuran, dan atlas PBR. Jumlah segitiga, UV, normal, indeks muka, dan batas model dicek otomatis.

Recoil memakai skala 8 elmo/m. Sabuk track statis digabung dengan badan. Lima fase per sisi memakai dua segitiga permukaan per mata agar tetap di bawah 6.000 segitiga. Hanya satu fase per sisi ditampilkan pada satu waktu. Motif panah ada di tekstur dan relief tepi mata track lebih tipis dari dekat. Tujuh poros dipisah kiri dan kanan pada pivot yang sama agar kedua sisi dapat bergerak dengan laju berbeda saat belok. Atlas normal dan roughness tersedia untuk GLB standar. Varian Recoil memakai tekstur warna tim, emisi, dan reflektivitas dari atlas yang sama. Pantulan matahari mencerahkan sebagian petak camo di atap.

Uji grafis di salinan Recoil menampilkan tiga warna tim dan satu bangkai. Tank uji bergerak 116,2 elmo, dengan 100 pergantian fase track tercatat pada kedua sisi dan perubahan matriks roda terukur. Ketiga soket ikut elevasi laras, dengan perubahan tinggi minimum 9,88 elmo. Uji ini mencakup gerak dan pose visual. Perilaku tembak tiga laras masuk tahap integrasi. [Pratinjau Recoil](../.cache/kandidat/fraksi-2/heavy-tank/recoil-review.jpg) · [Log uji](../.cache/kandidat/fraksi-2/heavy-tank/uji-recoil.log)

Jalankan `ekspor_heavy_f2.py` di Blender saat `heavy-f2-game-ringan.blend` terbuka. Jalankan `cek_kandidat.py` lalu `uji_recoil.py` dari paket kandidat. Paket memuat GLB standar hidup dan bangkai, tekstur mentah, GLB Recoil beserta sidecar dan teksturnya, `heavy_tank_f2-rig.lua`, serta `manifest-kandidat.json`. [Manifest kandidat](../.cache/kandidat/fraksi-2/heavy-tank/manifest-kandidat.json) · [Inventaris batch](../.cache/kandidat/fraksi-2/batch-recoil/inventaris.json)
