# Kamuflase loreng gelap Fraksi 1

Pada 28 November 2026 user memilih loreng hijau gelap dan cokelat tanah dengan pemisah khaki serta meminta penerapan ke semua unit. Pola prosedural disesuaikan dengan proporsi kendaraan dan robot. Cat mengambil variasi permukaan dari atlas sumber. Penanda tim dari alpha dan piksel emisi dipertahankan.

## Roster dan file

Kesembilan unit hidup memakai atlas kandidat pada barisan Blender. Setiap baris di bawah sesuai urutan kiri ke kanan dalam render.

| Baris | Kiri | Tengah | Kanan |
| --- | --- | --- | --- |
| Atas | Heavy Tank | Medium Tank | Tank Destroyer |
| Tengah | Tank Ringan | Pengintai Halftrack | Artileri Ringan |
| Bawah | Robot Insinyur | Robot Infanteri | Robot Roket |

- [File Blender barisan](../../blender-assets/fraksi-1/kamuflase-loreng-gelap/fraksi-1-loreng-gelap.blend), [render RTS](../../blender-assets/fraksi-1/kamuflase-loreng-gelap/fraksi-1-loreng-gelap-rts.png), dan [tiga robot dari dekat](../../blender-assets/fraksi-1/kamuflase-loreng-gelap/fraksi-1-loreng-gelap-robot.png).
- [Paket kandidat](../.cache/kandidat/fraksi-1/kamuflase-loreng-gelap/) dan [audit SHA-256 per unit](../.cache/kandidat/fraksi-1/kamuflase-loreng-gelap/audit.json).
- [Pembuat atlas kandidat](../tools/siapkan_kamuflase_fraksi1.py) dan [pembuat barisan Blender](../../blender-assets/fraksi-1/preview-roster-kamuflase.py).

## Serah terima Recoil

Gunakan 14 file di subfolder `unittextures/` dan `objects3d/` kandidat dengan path relatif yang sama di paket game.

- Tujuh unit cukup memakai `tex1.png` baru pada UV yang ada. Untuk Tank Destroyer, gunakan `tex1.png`, model utama, dan LOD kandidat sekaligus. Model aktif mengambil UV pertama untuk semua material, sementara atlas utama arsip dibaca lewat UV kedua. Kandidat membaca UV sesuai material dan mengoreksi pelat serta laras pada model utama dan LOD. Roda LOD memakai UV tunggal yang tersedia di sumber.
- Robot Insinyur memakai `tex1.png` dan `tex2.png` 1536², model utama serta LOD kandidat sekaligus. Atlas 48² lama berisi petak warna datar. Kandidat memberi koordinat cat pada dua petak pelat sambil menjaga koordinat penanda tim, optik, dan track. Isi `tex2` diperbesar nearest-neighbor agar nilai emisi dan pantulan tetap sama pada petaknya.
- Penggantian model utama dan bin LOD pada kedua unit hanya menyunting UV. Nama bagian, posisi, pivot, indeks segitiga, dan kolom indeks bagian LOD dibandingkan dengan sumber. Sidecar dan indeks LOD yang ada tetap dipakai. Cakupan ini untuk skin model hidup Fraksi 1.

Uji grafis memakai paket Recoil terisolasi di Central Hill. Log mencatat kesembilan unit muncul dan tiga screenshot selesai tanpa `LUA_ERRRUN` atau `Fatal:`. Pratinjau menguji tint tim biru dan merah pada jarak dekat dan satu pengambilan kamera pada tinggi 670 elmo. [Screenshot Recoil](../.cache/uji-visual/kamuflase-fraksi1-20261128/shot-00-roster.png) · [Screenshot jauh](../.cache/uji-visual/kamuflase-fraksi1-20261128/shot-02-lod.png) · [Log](../.cache/uji-visual/kamuflase-fraksi1-20261128/uji.log).

## Pemasangan ke game aktif

Arahan “lanjut” pada 28 November 2026 dipakai untuk memasang 14 file kandidat ke `game/RTSPC.sdd`. SHA-256 semua file terpasang cocok dengan paket kandidat. Cat lama dan versi mesh sebelum perubahan UV disimpan bersama checksum. Jika mengimpor ulang model Fraksi 1, terapkan paket loreng setelah proses impor. [Inventaris cadangan](../.cache/cadangan-kamuflase-fraksi-1/20261128-214424-725380/inventaris.json).

Uji grafis memakai salinan langsung dari game aktif setelah pemasangan. Engine memuat gadget LOD dan memunculkan sembilan unit. Screenshot dekat dan jauh menunjukkan loreng dan penanda tim. [Roster aktif](../.cache/uji-visual/kamuflase-fraksi1-aktif-20261128/shot-00-roster.png) · [Kamera jauh](../.cache/uji-visual/kamuflase-fraksi1-aktif-20261128/shot-02-lod.png) · [Log](../.cache/uji-visual/kamuflase-fraksi1-aktif-20261128/uji.log).
