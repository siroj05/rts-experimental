# Marksman Robot Fraksi 1 (skirmisher)

✅ User 2026-12-05: "yaudah coba buatin 1 skirmisher untuk fraksi 1, bebas mau robot atau tank jenis senjatanya bebas juga, buat di blender".

🟡 Konsep (usulan Claude): robot Robot Factory dengan senapan presisi bertenaga koil (gaya teknologi rahasia F1). Peran skirmisher: jangkauan menengah ±44–55 m, HP tipis, kalah dari raider yang berhasil mendekat. Statistik belum dibuat dan menunggu persetujuan user.

## Bangkai dan paket kandidat Recoil (2026-12-06)

**Bangkai:**
- **Pose:** robot ambruk duduk bersandar, badan terpuntir, kaki terjulur, senapan jatuh rebah di kanan.
- **Geometri:** satu mesh statis, **1.002 segitiga** (decimate 30% dari 3.340). Ukuran 2,75 × 2,60 × 1,15 m.
- **Tekstur:** atlas 1K (base color, normal, ORM) diturunkan dari atlas 2K. Warna tim diganti cat gosong, koil dan sel padam, jelaga halus, roughness naik.
- Kekurangan: decimate membuat koil dan laras bangkai bergerigi kalau dilihat dekat.

**Paket kandidat Recoil** di `.cache/kandidat/fraksi-1/robot-skirmisher/`:
- **GLB Recoil:** 8 elmo/m, tex1 = albedo + mask tim di alpha, tex2 = emisi + pantulan.
  - Hidup: 3.340 segitiga, 9 piece, 368.024 byte, galat pivot 0,05 µm.
  - Bangkai: 1.002 segitiga, 109.124 byte, nol piksel tim dan emisi.
- **Piece untuk skrip unit:**
  - `badan`: putar pinggang ±90°.
  - `laras`: senapan, angguk di trunnion.
  - `moncong`: soket tembak.
- **Tabel langkah:** 27 sampel. Panjang langkah 5,614 elmo, siklusnya tertutup.
- **File:** [skrip bangkai](../../blender-assets/fraksi-1/robot-skirmisher-f1-review/buat_bangkai_skirmisher_f1.py), [skrip ekspor](../../blender-assets/fraksi-1/robot-skirmisher-f1-review/ekspor_skirmisher_f1.py), [skrip kemas Recoil](../../blender-assets/fraksi-1/robot-skirmisher-f1-review/siapkan_recoil_skirmisher_f1.py), [hasil cek](../.cache/kandidat/fraksi-1/robot-skirmisher/hasil-cek.json), [render bangkai](../../blender-assets/fraksi-1/robot-skirmisher-f1-review/robot-skirmisher-f1-bangkai-rts.png).
- **Belum:** statistik, definisi unit, potret, ikon, dan uji di game.

## Mesh game dan bake PBR 2K (2026-12-06)

- **Mesh game:** 9 mesh, satu per bagian bergerak. Total **3.340 segitiga**, sama dengan model detail. Pembersihan menemukan nol segitiga berluas nol.
- **UV dan atlas:** satu atlas 2048² (smart project, skala pulau dirata-ratakan). Isinya base color, normal, ORM (R = AO, G = roughness, B = metallic), emissive, mask tim, dan height 16-bit.
  - Hasil cek: nol texel bertumpuk, nol segitiga UV kolaps.
  - Pemakaian atlas 32% (1,33 juta texel).
- **Material:** resep lapisan sama dengan Anti-Swarm F1 (cat biru abu, alur panel, aus tepi, debu bawah, butir logam). Mask tim ada di bahu kiri, pelat atas senapan, dan tiga strip laras. Tim biru, merah, dan kuning sudah dirender.
- **Kekurangan yang masih terlihat:**
  - Koil teal tampak pucat, kehijauan mendekati putih.
  - Alur panel tipis di badan baru terlihat dari dekat.
- **File:** [Blender](../../blender-assets/fraksi-1/robot-skirmisher-f1-review/robot-skirmisher-f1-bake-2k.blend), [atlas](../../blender-assets/fraksi-1/robot-skirmisher-f1-review/tekstur-skirmisher-f1-2k/), render `robot-skirmisher-f1-bake-*.png`, [skrip bake](../../blender-assets/fraksi-1/robot-skirmisher-f1-review/bake_skirmisher_f1.py), [lapisan](../../blender-assets/fraksi-1/robot-skirmisher-f1-review/lapisan_pbr_skirmisher_f1.py), [audit](../../blender-assets/fraksi-1/robot-skirmisher-f1-review/audit-bake-skirmisher-f1.json).

## Detail dan rig jalan (2026-12-05)

- **Detail atap** (bagian yang paling terlihat dari kamera RTS): palka dengan empat baut kuningan, kisi ventilasi, pelat penutup ransel, dan saluran daya kuningan dari ransel ke dudukan senapan.
- **Detail kepala:** visor ganda dan lensa samping.
- **Senapan:** sekarang duduk di garpu penyangga (pipi luar, palang bawah, trunnion), jadi tidak lagi melayang. Ada tambahan kaki teropong dan tudung lensa, cincin kuningan di antara koil, rumah koil, dan lubang samping rem moncong.
- **Badan dan kaki:** rok pinggul depan dan belakang, tutup sendi pinggul, pelat paha, tutup lutut, sendi pergelangan, pelat jari, dan taji tumit.
- **Ukuran:** 2,58 × 1,15 × 1,99 m.
- **Geometri:** 9 mesh, 3.340 segitiga (badan 1.164, senapan 856). Ini masih model detail. Jumlah segitiga mesh game dihitung ulang di tahap berikutnya.
- **Demo jalan:** scene 02, 81 frame pada 24 fps. Satu siklus 26 frame, kecepatan 0,65 m/dtk.
  - Kaki memakai IK dua tulang dan telapak tetap rata saat menapak.
  - Badan mengayun ±3,4°.
  - Hasil cek: telapak tidak pernah tembus lantai, dan pergeseran telapak saat menapak di bawah 0,001 mm.
  - Batasan: baru diuji di lantai datar dengan langkah lurus. Putar badan ±90° dan angguk senapan belum diuji.
- **File:** [Blender](../../blender-assets/fraksi-1/robot-skirmisher-f1-review/robot-skirmisher-f1-detail-rig.blend), [RTS](../../blender-assets/fraksi-1/robot-skirmisher-f1-review/robot-skirmisher-f1-detail-rts.png), [dekat](../../blender-assets/fraksi-1/robot-skirmisher-f1-review/robot-skirmisher-f1-detail-dekat.png), [belakang](../../blender-assets/fraksi-1/robot-skirmisher-f1-review/robot-skirmisher-f1-detail-belakang.png), [langkah](../../blender-assets/fraksi-1/robot-skirmisher-f1-review/robot-skirmisher-f1-detail-langkah.png), [skrip](../../blender-assets/fraksi-1/robot-skirmisher-f1-review/buat_detail_rig_skirmisher_f1.py), [audit](../../blender-assets/fraksi-1/robot-skirmisher-f1-review/audit-detail-rig-skirmisher-f1.json).

## Blockout (2026-12-05)

- **Desain:** badan ramping dengan kepala sensor di kiri. Senapan panjang dipasang di bahu kanan, dengan tiga koil energi teal dan tiga strip warna tim di laras. Di punggung ada ransel kapasitor dengan dua sel teal. Bahu kiri dan pelat atas senapan memakai warna tim.
- **Ukuran:** 2,58 × 1,10 × 1,93 m (panjang × lebar × tinggi). Panjang laras ikut dihitung, ujungnya sampai y = 1,96 m. Pivot di dasar, depan menghadap +Y.
- **Geometri:** 9 bagian, 1.676 segitiga.
- **Hierarki rig:** pinggul → badan (putar di pinggang) → senapan (angguk di bahu, soket `moncong`). Tiap kaki terdiri dari paha → betis → telapak.
- **Pembanding:** Infantry 1,25 × 1,13 × 1,76 m.
- **Render:** Cycles ±9–14 detik per gambar.
- **File:** [Blender](../../blender-assets/fraksi-1/robot-skirmisher-f1-review/robot-skirmisher-f1-blockout.blend), [barisan 1:1](../../blender-assets/fraksi-1/robot-skirmisher-f1-review/robot-skirmisher-f1-barisan.png), [dekat](../../blender-assets/fraksi-1/robot-skirmisher-f1-review/robot-skirmisher-f1-dekat.png), [belakang](../../blender-assets/fraksi-1/robot-skirmisher-f1-review/robot-skirmisher-f1-belakang.png), [RTS](../../blender-assets/fraksi-1/robot-skirmisher-f1-review/robot-skirmisher-f1-rts.png), [skrip](../../blender-assets/fraksi-1/robot-skirmisher-f1-review/buat_blockout_skirmisher_f1.py), [audit](../../blender-assets/fraksi-1/robot-skirmisher-f1-review/audit-blockout-skirmisher-f1.json).

Tahap berikutnya setelah blockout disetujui: detail dan rig jalan, mesh game, UV dan bake 2K, bangkai, lalu ekspor Recoil.
