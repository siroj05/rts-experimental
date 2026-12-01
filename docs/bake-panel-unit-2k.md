# Bake celah panel unit 2K

**2026-11-29.** User menyetujui detail celah dan tepi pada Tank Ringan F2, lalu meminta 2K untuk semua unit. Dipasang pada 18 model unit hidup, masing-masing sembilan per fraksi. Sumbernya atlas dan GLB Recoil yang sedang dipakai proyek, dengan desain panel baru orisinal.

## Hasil dalam game

- Atlas albedo dengan mask tim pada kanal alfa berukuran 2048 × 2048. Celah pelat, tutup servis, sambungan samping, dan aus tipis dibake per unit. Detail tersebut terbaca di shader bawaan Recoil melalui albedo. Normal relief dan height detail 16-bit 2K tersedia sebagai tekstur sumber di folder kandidat.
- Semua bentuk, tulang/pivot, dan jumlah segitiga cocok dengan sumber. Robot Insinyur F1 memakai UV terpisah untuk dua segitiga atap kepala karena UV lamanya bertumpuk. Empat vertex diduplikasi pada batas UV. Ruang untuk pulau UV itu diuji terhadap UV model penuh dan LOD, lalu warna dan kanal material aslinya diproyeksikan ke pulau baru.
- Pool bitmap bawaan proyek dinaikkan dari 1024 ke 1536 MiB setelah salinan dengan atlas baru mencatat kegagalan alokasi pada 1024 MiB. Peluncur lokal menaikkan nilai lama di bawah minimum saat mulai. Nilai yang sudah lebih tinggi dan opsi grafis lain dipertahankan.

## Bukti

- [Fraksi 1 sebelum dan sesudah](../.cache/bake-panel-2k-todos/fraksi-1-sebelum-sesudah.jpg)
- [Fraksi 2 sebelum dan sesudah](../.cache/bake-panel-2k-todos/fraksi-2-sebelum-sesudah.jpg)
- [Log uji visual Recoil](../.cache/bake-panel-2k-todos/sesudah-akhir/uji.log)
- [Log game aktif](../.cache/bake-panel-2k-todos/aktif-lod-final/uji.log) memverifikasi 18 atlas 2K di GPU dan pass utama LOD Robot Insinyur F1.
- [Checksum sebelum dan terpasang](../.cache/bake-panel-2k-todos/pemasangan.json)
- [Kandidat dan data per unit](../.cache/bake-panel-2k-todos/kandidat/cek-bake.json)

Perbandingan mengambil 18 gambar sebelum dan 18 gambar sesudah dari Central Hill dengan posisi kamera yang cocok. Kamera disetel 42,5 m untuk kendaraan dan 27,75 m untuk robot, dengan kemiringan 52 derajat. Celah lebih jelas pada pelat lebar. Pada robot kecil dan pelat ber-camo gelap, kontras detailnya halus.

## Demo patroli

Kamera mengikuti Tank Ringan F2, Medium Tank F2, dan Robot Insinyur F1 di Central Hill, lalu menjauh sampai LOD Robot Insinyur aktif. Setelah tur, kamera bisa digerakkan bebas. Jalankan `python tools/demo_bake_panel_unit.py` untuk melihat demo atau tambahkan `--verify` untuk mengambil empat tangkapan dan memverifikasi gerakan. Semua 18 unit bergerak saat uji. [Tangkapan demo](../.cache/bake-panel-2k-todos/demo-c21e75c1/demo-patroli.jpg) dan [log Recoil](../.cache/bake-panel-2k-todos/demo-c21e75c1/uji.log).

## Ulang bake

Jalankan dari root dengan Python, NumPy, dan Pillow. Gunakan atlas sumber yang belum dipoles. Folder cadangan juga memuat GLB serta tex2 Robot Insinyur F1 untuk mengulang pemetaan UV.

```powershell
python tools/bake_panel_unit.py --source .cache/bake-panel-2k-todos/cadangan-tex1 --jobs 3
```
