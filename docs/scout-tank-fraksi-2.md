# Scout Tank Fraksi 2

Status: kandidat Mode B. Ekspor aset dan uji grafis selesai pada 25 November 2026. Skin kamuflase digital metalik disetujui user. Integrasi roster menunggu.

## Paket dan sumber

- Paket: [kandidat Fraksi 2 / Scout Tank](../.cache/kandidat/fraksi-2/scout-tank/). Berisi GLB standar, atlas mentah, model hasil konversi Recoil, dan bukti uji.
- Sumber: [scout-tank-f2-bangkai.blend](../../blender-assets/fraksi-2/scout-tank-f2-review/scout-tank-f2-bangkai.blend) berisi model hidup, bangkai, dan scene bake. Versi model hidup tersendiri ada di [scout-tank-f2-tekstur.blend](../../blender-assets/fraksi-2/scout-tank-f2-review/scout-tank-f2-tekstur.blend).
- Geometri berasal dari blockout user. Tekstur dipanggang dari material prosedural proyek. Aset tidak memakai bahan eksternal.

| Model | P x L x T (m) | Segitiga GLB | Segitiga tersimpan Recoil | Ukuran GLB standar |
|---|---:|---:|---:|---:|
| Hidup | 5,260 x 3,690 x 2,966 | 3.686 | 5.094 | 2.302.336 byte |
| Bangkai | 5,260 x 3,646 x 2,890 | 774 | 774 | 845.824 byte |

Pivot tiap model di (0, 0, 0). Dasar Z=0 dan depan +Y di Blender. Hidup memiliki badan 1.410 segitiga (termasuk sabuk statis), turret 60, laras 184, 12 roda x 140, dan dua track x 176. Recoil menyimpan lima fase per sisi dan memilih satu fase per sisi saat tampil. Bangkai satu mesh tanpa rig, mask tim, atau emisi.

## Kontrak impor

- Pivot fisik mengikuti enam garis poros dari Blender dengan satu bagian per roda. Turret dan laras mempertahankan pivot sumber. Node bagian GLB memakai translasi absolut relatif root dan properti induk_bagian untuk hubungan animasinya. Kandidat Recoil merangkai kembali hierarki turret, laras, dan moncong.
- Soket moncong anak laras. Posisi absolut Blender (0,67914 / 0,23273 / 2,78354) m. Yaw demo -31 sampai +31 derajat. Elevasi demo -12 sampai +24 derajat. Kisaran ini adalah hasil penilaian aset.
- Track memakai profil Blender dan 44 tapak per sisi. Keliling 9,84564 m, pitch 0,22376 m (1,79012 elmo pada 8 elmo/m). Nomor mata track juga ada di atribut _TRACK_LINK.
- Atlas hidup 1024 x 1024 dan bangkai 512 x 512. GLB standar membawa base color, normal, ORM, dan emisi untuk aset hidup. Height 16-bit dan mask tim terpisah. Folder recoil/ memuat dua model berskala elmo, sidecar, tex1/tex2, dan scout_tank-rig.lua. Alpha tex1 membawa mask tim. Shader Recoil yang sekarang memakai tex1/tex2, sehingga normal PBR tetap tersedia di paket sumber.
- Kunci usulan scout_tank. Paket siap untuk peninjauan integrasi. Definisi unit aktif, statistik, produksi dan senjata masih menjadi pekerjaan integrasi.

## Reproduksi dan hasil uji

1. Buka versi bangkai di Blender dan jalankan [ekspor_scout_f2.py](../../blender-assets/fraksi-2/scout-tank-f2-review/ekspor_scout_f2.py). Skrip memanggil ekspor_aset.py, lalu menulis GLB dan geometri.json ke paket kandidat.
2. Dari paket jalankan python cek_kandidat.py untuk memeriksa segitiga tiap bagian, UV, material, batas, pivot (toleransi 0,000001 m), soket, 44 mata track dan arah tapak bawah pada empat fase. Hasil: [hasil-cek.json](../.cache/kandidat/fraksi-2/scout-tank/hasil-cek.json).
3. Jalankan python uji_recoil.py untuk smoke test grafis di salinan Central Hill. Biru, merah, dan kuning tampil bersamaan. Kandidat bergerak 110 elmo (13,75 m); Recoil mencatat 97 pergantian fase, perubahan matriks roda, dan perubahan tinggi soket 3,12 elmo. Satu feature bangkai berhasil tampil. Peta 1v1 mencatat peringatan posisi awal tim ketiga untuk fixture. Uji roster produksi dan tembakan belum dilakukan. [Capture Recoil](../.cache/kandidat/fraksi-2/scout-tank/recoil-review.jpg) [Log](../.cache/kandidat/fraksi-2/scout-tank/uji-recoil.log).


## Skin kamuflase digital metalik

Disetujui user. Kamuflase prosedural mengganti base color dan kanal roughness/metallic pada pelat bercorak. Rata-rata metallic 0,90 dan roughness 0,35 pada area tersebut. Audit membandingkan semua buffer geometri GLB, model Recoil, metadata rig, dan bangkai dengan paket sebelumnya. Uji grafis di salinan Recoil memperlihatkan tiga warna tim, pergerakan roda dan track, serta soket yang mengikuti elevasi. Shader Recoil merender warna, pantulan, dan emisi melalui tex1/tex2.

[Manifest kandidat](../.cache/kandidat/fraksi-2/scout-tank/manifest-kandidat.json) | [Screenshot Recoil](../.cache/kandidat/fraksi-2/scout-tank/recoil-review.jpg).
