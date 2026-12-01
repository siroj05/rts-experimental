# Medium Tank Fraksi 2

Kandidat Mode B. Model hidup memakai kamuflase digital metalik yang disetujui user. Bangkai memakai turret miring, laras patah, track kiri putus dan sasis gosong. Geometri berasal dari blockout user. Material dan tekstur prosedural dibuat di Blender tanpa sumber luar.

## Paket

- [Folder kandidat](../.cache/kandidat/fraksi-2/medium-tank/) memuat dua GLB standar, dua set atlas mentah, manifest kandidat, hasil uji, dan folder recoil/ berisi dua GLB skala engine, sidecar, tex1/tex2, serta rig.
- [File Blender](../../blender-assets/fraksi-2/medium-tank-f2-review/medium-tank-f2-bangkai.blend) memuat model hidup, bangkai, dan scene bake. [Catatan penilaian per tahap](../../blender-assets/fraksi-2/medium-tank-f2-review/catatan-tahap-roda-track.md).
- Kunci kandidat medium_tank_f2. Pemasangan roster, statistik, produksi, dan konfigurasi senjata menunggu integrasi.

| Aset | P × L × T | Segitiga Blender | Segitiga GLB | Segitiga tersimpan Recoil | Ukuran GLB |
|---|---:|---:|---:|---:|---:|
| Hidup | 9,647 × 3,885 × 3,809 m | 5.278 | 5.246 | 5.614 | 9.859.248 byte |
| Bangkai | 7,843 × 3,885 × 3,564 m | 1.150 | 1.118 | 1.118 | 3.400.036 byte |

Masing-masing ekspor membuang 32 segitiga tanpa luas warisan sasis. Pivot dan batas model diperiksa kembali dari GLB. Model hidup GLB berisi badan (1.802), turret (588), laras (496), 14 roda jalan (96 per roda), 4 roda ujung (116 per roda), dan 2 track bergerak (276 per sisi). Sasis mencakup sabuk statis. Bangkai satu mesh statis. Pivot kedua model berada di (0, 0, 0), dasar Z=0, depan Blender +Y.

## Rig dan tekstur

- Turret berputar penuh. Sampel Blender lolos pada elevasi -5° hingga +25°. Pivot turret (0 / -0,00015 / 2,37171) m. Pivot laras (0 / 1,10685 / 2,76951) m. Moncong (0 / 5,60018 / 2,76951) m mengikuti laras.
- Masing-masing track mempunyai 46 tapak. Pitch 0,32708 m atau 2,61661 elmo. Kandidat Recoil menyimpan lima fase per sisi. Tapak Recoil memakai dua segitiga per tapak dengan bevel tepi dihilangkan, sehingga lima fase muat dalam batas 6.000 segitiga. Ada satu fase aktif per sisi saat digambar.
- Atlas hidup 2048² dan bangkai 1024². GLB standar memuat albedo, normal, dan ORM. Model hidup juga memuat emisi. PNG mask tim dan height 16-bit ada di folder atlas. Recoil memakai tex1 dengan alpha sebagai mask tim, dan tex2 untuk emisi serta pantulan. Pantulan memakai pemetaan material Fraksi 1 yang sudah dipoles. Shader model Recoil saat ini belum membaca normal dan roughness dari atlas PBR.

## Uji dan reproduksi

1. Buka sumber bangkai di Blender lalu jalankan [ekspor_medium_f2.py](../../blender-assets/fraksi-2/medium-tank-f2-review/ekspor_medium_f2.py).
2. Dari folder kandidat jalankan python cek_kandidat.py. Lulus untuk nama, pivot, UV, ukuran, struktur atlas, arah tapak, 18 roda, dan lima fase di setiap sisi. Pivot diperiksa pada toleransi 0,000001 m. [Hasil](../.cache/kandidat/fraksi-2/medium-tank/hasil-cek.json).
3. Jalankan python uji_recoil.py untuk membuka salinan uji Central Hill. Tiga warna tim dan bangkai tampil. Perintah jalan menghasilkan perpindahan 116,2 elmo (14,5 m), putaran roda terukur, dan 66 pergantian fase track. Soket moncong berubah tinggi 10,02 elmo saat laras naik. Uji selesai tanpa error Lua. Statistik, tembakan, dan produksi menunggu integrasi. [Screenshot](../.cache/kandidat/fraksi-2/medium-tank/recoil-review.jpg) · [Log](../.cache/kandidat/fraksi-2/medium-tank/uji-recoil.log).


## Skin kamuflase digital metalik

Disetujui user. Kamuflase prosedural mengganti base color dan kanal roughness/metallic pada pelat bercorak. Rata-rata metallic 0,96 dan roughness 0,31 pada area tersebut. Audit membandingkan semua buffer geometri GLB, model Recoil, metadata rig, dan bangkai dengan paket sebelumnya. Uji grafis di salinan Recoil memperlihatkan tiga warna tim, pergerakan roda dan track, serta soket yang mengikuti elevasi. Shader Recoil merender warna, pantulan, dan emisi melalui tex1/tex2.

[Manifest kandidat](../.cache/kandidat/fraksi-2/medium-tank/manifest-kandidat.json) | [Screenshot Recoil](../.cache/kandidat/fraksi-2/medium-tank/recoil-review.jpg).
