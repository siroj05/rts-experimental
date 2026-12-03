# Riot Tank Fraksi 1

**2026-12-03 · Mode B · Blockout diarsipkan.** User menilai bentuk ini kurang cocok dan memilih membuat modelnya sendiri. Desain percobaan memakai badan rendah, turret lebar bersegi, laras pendek, dua penanda tim di atap, dan satu lensa teal. Statistik Riot masih berupa usulan dari pembahasan sebelumnya.

- Panjang **5,26 m** termasuk laras, lebar **3,75 m**, tinggi **2,405 m**. Badan utama sepanjang 4,91 m. Skala 1 unit = 1 m, depan +Y, pivot di tengah dasar pada lantai Z=0.
- Model kandidat berisi **4.424 segitiga** hasil evaluasi Blender 5.2.3 LTS. Badan 732, turret 448, laras 372, track 680 per sisi, dan roda 108 per roda (7 roda per sisi).
- Track kiri dan kanan masing-masing punya sabuk tertutup dan 38 patin. Sasis, turret, laras, roda, dan track disusun terpisah dengan Empty. Soket moncong pratinjau pada `(0, 2.84, 1.87)` dalam koordinat aset.
- Barisan 1:1 memakai GLB aktif Medium Tank, Light Tank, dan Infantry Robot sebagai pembanding proyek. Geometri pembanding memakai material abu-abu studio dan satu fase track. Dua render Blender selesai dalam 8,4 dan 8,7 detik di mesin ini.
- Material warna tim masih berupa dua panel biru dengan material `FX1_TEAM_COLOR`. Permukaan masih berupa bidang warna blockout. Pengerjaan dihentikan pada tahap ini.

## File

- [Sumber Blender](../../blender-assets/fraksi-1/riot-tank/riot-tank-f1-blockout.blend)
- [Render RTS](../../blender-assets/fraksi-1/riot-tank/riot-tank-f1-rts.png) dan [barisan 1:1](../../blender-assets/fraksi-1/riot-tank/riot-tank-f1-barisan.png)
- [Audit ukuran dan segitiga](../../blender-assets/fraksi-1/riot-tank/audit-blockout.json) dan [skrip blockout](../../blender-assets/fraksi-1/riot-tank/buat_blockout_riot_tank.py)
