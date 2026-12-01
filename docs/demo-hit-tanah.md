# Demo benturan tanah Recoil V3

Dua kandidat visual untuk meriam dan artileri yang mengenai tanah. Proyektil berhenti di titik kontak. Kilat lokal berakhir dalam tiga frame pada 24 fps, sekitar 0,125 detik. Pasir dan tanah terangkat sebagai mesh 3D, dengan debu volume yang menyebar lebih rendah. Gumpalan yang jatuh dan cekungan terlihat saat debu menipis.

## Revisi 02 · Semburan artileri 2×

Skala dasar ketinggian dan sebaran artileri naik dari 1,52 ke 3,04. Dua belas semburan membawa 1.320 butir pasir awal, disusul 540 butir yang lebih halus dan rendah. Sebanyak 320 gumpalan tanah ikut terlontar dan menetap di tanah. Titik datang proyektil dan kilat tetap mengikuti ukuran serta tempo versi awal. Kamera artileri ditarik agar semburan dan taburan lebih mudah dinilai.

Sumber yang dibangun dengan perintah di bawah disimpan di subfolder `revisi-02/`. Video berisi dua adegan dan gambar perbandingan memakai skala kamera yang sama untuk artileri versi awal dan revisi.

## Pemasangan ke Recoil

Versi 2× dipakai oleh `Impact FX` ketika senjata berprofil `artileri` mengenai tanah. `tools/bake_artileri_tanah.py` membaca file Blender revisi 02 dan mengekspor 32 frame debu RGBA (atlas 2048 × 1024) serta titik berangkat, titik mendarat, tinggi busur, warna, dan waktu untuk 2.180 partikel. Recoil menggambar pasir sebagai mesh instans dengan lintasan yang disusun ulang dari data ini. Debu memakai atlas yang diinterpolasi pada bidang menghadap kamera. Kilat lokal dan lampu tanah berumur 0,125 detik.

Uji Recoil 2026.09.03 pada Central Hill di 1600 × 900 menangkap empat fase hit Artileri Ringan Fraksi 1, Artileri Ringan Fraksi 2, dan Medium Tank sebagai kontrol. Tembakan artileri terekam di tick 223 dan 429. Kilat terlihat pada tangkapan satu tick setelah kontak, lalu fase pasir, debu dan bekas di tanah terlihat tanpa galat Lua atau shader. Uji ini mencakup tembakan tunggal.

Jalankan `python tools/uji_visual.py uji/bukit-1v1.txt <nama-run> --hook tools/uji_visual/artileri_tanah.lua --opsi lawanuji=0 --batas 150` dan periksa `ARTILERI_UJI LULUS` di `uji.log`. Hasil sesi ini ada di `.cache/uji-visual/artileri-tanah-2x-final/`, termasuk `perbandingan-artileri-2x-ingame.jpg` dan 12 tangkapan asli.

## Ukuran demo awal

| Adegan | Frame awal | Frame kontak | Pasir | Gumpalan tanah | Total partikel |
| --- | ---: | ---: | ---: | ---: | ---: |
| Meriam | 1 | 13 | 450 | 120 | 570 |
| Artileri | 89 | 101 | 780 | 200 | 980 |

Blender menyimpan kamera sekitar 53° ke bawah, dengan render tambahan dari samping untuk melihat ketinggian pasir. Semua geometri dan material efek serta medan dibuat prosedural. Ukuran, arah, dan tempo di atas hanya dipakai untuk visual demo. Demo belum mencakup audio, integrasi Recoil, atau pengujian ledakan bertumpuk.

File `demo-hit-tanah.blend`, video 24 fps `demo-hit-tanah.mp4` (7,33 detik), dan PNG 1120 × 630 berada di `../blender-assets/efek/hit-tanah-recoil-v3/`. Untuk membangun ulang dari root repo, jalankan `blender -b --python-exit-code 1 -P tools/buat_demo_hit_tanah_blender.py -- --video` dengan Blender 5.2. Opsi `--video` merender 176 PNG pada 24 fps.
