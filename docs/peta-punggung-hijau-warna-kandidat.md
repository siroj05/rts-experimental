# Kandidat palet Verdant Ridge

Uji warna pada 29 November 2026 memakai albedo Verdant Ridge yang ada. Padang terbuka bergeser ke zaitun, tepi hutan mengambil rona hijau yang lebih dalam, dan pasir lebih hangat. Mask dibuat dari data medan dan persebaran pohon proyek. Atlas dipertahankan pada 8192 × 6144. Mapinfo kandidat mengubah warna bilah rumput, cahaya ambient medan, dan cahaya langsung medan.

Paket kandidat ada di `.cache/warna-verdant-ridge/punggung-hijau-4v4.sdz`. Berkas SMF asli dan kandidat cocok byte per byte. Perubahan paket mencakup SMT warna dan tiga nilai mapinfo. Peta menu tetap memakai versi aktif.

- [Empat pasang gambar Recoil](../.cache/warna-verdant-ridge/banding-verdant-ridge.jpg)
- [Log sebelum](../.cache/warna-verdant-ridge/sebelum/uji.log)
- [Log kandidat](../.cache/warna-verdant-ridge/sesudah/uji.log)
- [Checksum dan ukuran](../.cache/warna-verdant-ridge/cek.json)

Koordinat kamera tercatat sama untuk keempat pasangan padang, sungai, markas, dan tampak jauh. Cahaya lebih netral. Perubahan warna paling terasa dekat markas dan padang terbuka, sedangkan detail permukaan tebing masih halus pada zoom dekat. Status kandidat menunggu penilaian.

Skrip pembuat memakai sumber lama di `.cache/punggung-hijau-4v4/`. Jalankan `python tools/buat_warna_punggung_hijau.py`. Pengambilan gambar memakai `tools/uji_warna_punggung_hijau.py` dengan mode sebelum, sesudah, dan sheet. Kedua mode tangkap menulis ke folder uji baru.
