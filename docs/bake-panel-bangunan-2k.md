# Bake panel bangunan 2K

Detail sambungan atap, tutup servis, dan aus tepi diproyeksikan ke UV 17 model bangunan aktif. Fraksi 1 punya tujuh model khusus, Fraksi 2 punya tujuh, dan Ekstraktor Besi, Pompa Minyak, serta Radar dipakai bersama. Uji memakai Central Hill dengan kamera yang sama untuk tiap pasangan gambar.

Atlas albedo Recoil berukuran 2048 × 2048. Shader bawaan menampilkan kontras celah dan aus dari albedo. Peta normal relief dan height 16-bit tersimpan di folder kandidat. Kanal alfa warna tim dan piksel warna dengan emisi dipertahankan pada resolusi bake. Pemeriksaan checksum mencakup GLB, sidecar, dan peta material Recoil yang memuat emisi dan pantulan. Pada bangunan dengan UV tumpang tindih, texel yang dipakai oleh beberapa permukaan dikeluarkan dari bake.

- [Fraksi 1 dan bangunan bersama](../.cache/bake-panel-bangunan-2k/fraksi-1-sebelum-sesudah.jpg)
- [Fraksi 2](../.cache/bake-panel-bangunan-2k/fraksi-2-sebelum-sesudah.jpg)
- [Cek per model](../.cache/bake-panel-bangunan-2k/kandidat/cek-bake.json)
- [Checksum pemasangan](../.cache/bake-panel-bangunan-2k/pemasangan.json)
- [Log pemuatan game aktif](../.cache/bake-panel-bangunan-2k/aktif/uji.log)
- [Log pengambilan gambar sesudah](../.cache/bake-panel-bangunan-2k/sesudah/uji.log)

Untuk bake ulang, jalankan dari root repo dengan Python, NumPy, dan Pillow. Pakai salinan atlas lama di `.cache/bake-panel-bangunan-2k/cadangan-tex1` sebagai sumber.

```powershell
python tools/bake_panel_bangunan.py --source .cache/bake-panel-bangunan-2k/cadangan-tex1
```
