# Demo hit unit Recoil V3

Kandidat visual Blender untuk hit nonfatal. Lima marker memakai Medium Tank dan Medium Destroyer Fraksi 1 dari `../rts-pc/konten/fraksi-1/unit/`. Efek, material dan medan panggung dibuat secara prosedural. Titik kontak dihitung pada segitiga mesh melalui ray cast, kemudian percikan, serpihan dan asap dilontarkan ke luar sesuai arah permukaan. Kilat menerangi sasaran sebentar dan noda kecil tertinggal di pelat.

| Frame awal | Profil | Kontak | Percikan + serpihan per kontak |
| ---: | --- | ---: | ---: |
| 1 | Meriam infanteri | 4 | 28 + 6 |
| 65 | Meriam tank | 1 | 96 + 28 |
| 129 | Roket mini | 2 | 42 + 14 |
| 193 | Roket berat | 1 | 116 + 48 |
| 257 | Artileri ke dek | 1 | 128 + 77 |

Sumber `../blender-assets/efek/hit-unit-recoil-v3/demo-hit-unit.blend` memuat tekstur model dalam file, timeline 320 frame pada 24 fps, dan Empty kontak dengan nama profil, frame, serta normal permukaan. Video `demo-hit-unit.mp4` menampilkan lima adegan. Folder `pratinjau/` berisi PNG 1080 × 608 dari sudut samping dan RTS.

Bangun ulang dari akar repo dengan Blender 5.2 dan `blender -b --python-exit-code 1 -P tools/buat_demo_hit_unit_blender.py -- --video`. Opsi `--video` menghasilkan gambar tiap dua frame untuk dirakit pada 12 fps. `--only 2` membatasi render uji ke adegan kedua.

Kesembilan titik kontak lolos ray cast dan lima pergantian kamera tersedia di sumber Blender. Demo visual tidak mencakup audio, kerusakan model, atau uji di Recoil.
