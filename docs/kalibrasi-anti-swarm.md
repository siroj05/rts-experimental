# Kalibrasi Robot Anti-Swarm F1 dan F2

**2026-12-04 · Aktif di Robot Factory kedua fraksi.**

## Integrasi Recoil

Robot Factory F1 dan F2 masing-masing memproduksi Anti-Swarm Robot dari antrean HUD. Biaya 160 besi dan 520 energi, waktu produksi dasar 14 detik. Potret memakai warna kamuflase model dan kartu unit menampilkan `Vs. infantry`. F1 menembak bergantian dari dua laras. F2 menembak dari laras kanan. Keduanya berbagi skrip jalan dan bidik Recoil dengan poros pinggang ±90°. Pelat bahu tetap di badan saat laras menghentak. Produksi awal diintegrasikan untuk pemain. AI kemudian ikut memproduksi unit ini setelah [logika counter ala BARbarian](produksi-ai-anti-gerombolan.md) dipasang.

Uji grafis Central Hill memakai kedua pabrik aktif di satu tim pemain. Klik nyata lewat fungsi HUD membuka antrean dan menghasilkan satu unit di tiap pabrik. Keduanya keluar, merespons perintah Move, lalu menembak ke samping. Dalam 10 detik F1 mengeluarkan 140 peluru dari kedua moncong bergantian dan F2 mengeluarkan 100 peluru dari moncong kanan. Kedua bangkai muncul sebagai feature. Pengujian selesai tanpa error Lua. Uji A/B jalur pabrik F2 berhasil pada kedua pola di tapak valid, sehingga pola jalur lama dipertahankan.

- Definisi unit ada di [gamedata/unit/robot_anti_swarm.lua](../game/RTSPC.sdd/gamedata/unit/robot_anti_swarm.lua). Rig per fraksi memakai [skrip unit bersama](../game/RTSPC.sdd/scripts/unit_fraksi1.lua). GLB, tekstur, dan potret ada di paket game `RTSPC.sdd`. Hash GLB dan atlas sama dengan kandidat.
- Pengujian grafis bisa diulang dengan `python .cache/uji-anti-swarm-aktif/uji.py`. [Log Recoil](../.cache/uji-visual/anti-swarm-aktif-174140-002480/infolog.txt) · [Pabrik F1](../.cache/uji-visual/anti-swarm-aktif-174140-002480/shot-00-robot-factory-f1.png) · [Pabrik F2](../.cache/uji-visual/anti-swarm-aktif-174140-002480/shot-01-robot-factory-f2.png) · [Animasi jalan](../.cache/uji-visual/anti-swarm-aktif-174140-002480/shot-02-anti-swarm-f1-jalan.png) · [Tembak F1](../.cache/uji-visual/anti-swarm-aktif-174140-002480/shot-03-anti-swarm-f1-menembak.png) · [Tembak F2](../.cache/uji-visual/anti-swarm-aktif-174140-002480/shot-04-anti-swarm-f2-menembak.png) · [Bangkai F1](../.cache/uji-visual/anti-swarm-aktif-174140-002480/shot-05-anti-swarm-f1-bangkai.png)

Keduanya diusulkan sebagai unit dukungan jarak dekat di Robot Factory. F1 diberi HP dan damage pusat lebih tinggi untuk menjaga jalur sempit. F2 memakai statistik usulan awal, dengan kecepatan dan area tembak lebih besar untuk bergerak menyusuri sisi lawan dan menekan kelompok rapat.

## Tempo F1 lebih cepat

**2026-12-04 · Revisi kandidat setelah permintaan user.** F1 menembakkan **140 peluru dalam 10 detik**, bergantian 70 peluru per laras dalam rentetan penuh. F2 menembakkan **100 peluru dalam 10 detik** dari satu laras. Pengukuran dimulai dari proyektil pertama, mencakup 300 tick, dengan satu sasaran stasioner yang HP-nya dipulihkan pada setiap tick. Angka berulang sama di 12 pengukuran per fraksi, pada sasaran di kiri dan kanan.

| Parameter | F1 pembanding | F1 revisi | F2 |
| --- | ---: | ---: | ---: |
| Interval nominal | 3 tick | 2 tick | 3 tick |
| Interval terukur dalam rentetan | 3 tick | 2–3 tick | 3 tick |
| Peluru terukur per 10 detik pada revisi | — | 140 | 100 |
| Damage per peluru ke Infantry/Rocket | 6,40 | 4,57 | 5,60 |
| Damage per peluru ke kendaraan ringan | 1,50 | 1,07 | 1,65 |
| Damage per peluru ke kendaraan berat | 0,80 | 0,57 | 0,85 |
| Damage per peluru ke bangunan | 0,60 | 0,43 | 0,60 |
| DPS ke Infantry/Rocket bila semua peluru hasil pengukuran mengenai pusat | 64 | 63,98 | 56 |

Damage F1 per peluru dihitung ulang dari tempo terukur supaya DPS pusat mendekati usulan sebelumnya. Biaya tetap 160 besi dan 520 energi. Di salinan Recoil, `reloadtime` dan `burstrate` F1 memakai 2/30 detik, dengan satu peluru tiap siklus. Pengukuran proyektil mendapati interval efektif sesekali 3 tick selama bidikan aktif.

108 duel setara besi diulang dengan poros pinggang aktif, tiga seed, dan kedua arah arena. F1 tetap menang 6/6 melawan Infantry menyebar dari 18 m. F2 tetap lebih cepat melawan Rocket rapat pada pasangan uji yang sama. Adu langsung satu lawan satu tetap 3–3 menurut posisi awal. F1 menang 6/6 dalam adu regu empat unit dengan sisa 12–15 HP total. Seluruh 42.514 pasangan proyektil F1 yang terbaca bergantian kiri–kanan. Hasil ini masih untuk kandidat.

Skrip `.cache/kalibrasi-anti-swarm/uji_anti_swarm_tempo.py` memakai `data-anti-swarm-tempo.lua` dan `arena-anti-swarm-tempo.lua`. Enam hasil JSON dan log ada di `.cache/kalibrasi-anti-swarm/tempo-final/`. Tabel berikutnya menyimpan hasil pembanding sebelum perubahan tempo.

## Uji ulang dengan poros pinggang aktif

**2026-12-04 · 108 duel dan 24 uji sasaran samping di salinan Recoil.** Angka statistik di bawah dipakai kembali. Tiga seed (1, 19, 42) diuji pada dua orientasi arena yang saling terbalik. Skrip bidik di salinan membaca `putar_badan` untuk F1 dan F2. Lebar sektor 180° diberikan pada senjata, dengan batas ±90° di rig. Recoil memakai lebar penuh untuk `maxAngleDif`. [Sumber Recoil](https://github.com/beyond-all-reason/RecoilEngine/blob/master/rts/Sim/Units/UnitDef.cpp)

Pada target ±60°, kedua robot melepas delapan peluru per arah dalam tiap pengulangan. Dari 192 peluru, arah mendatar peluru menyimpang paling jauh 3,3° dari arah soket saat peluncuran. Arah kaki tetap 0° pada uji sasaran langsung ke senjata. Perintah Attack biasa dapat membelokkan kaki untuk menghadap sasaran. Pola kiri–kanan F1 tetap bergantian di seluruh 30.195 pasangan peluncuran yang tercatat.

| Kondisi dari uji ulang | F1 | F2 |
| --- | --- | --- |
| 1 vs 4 Infantry rapat, 18 m | Menang 6/6, 199 HP | Menang 6/6, 71–137 HP |
| 1 vs 4 Infantry menyebar, 18 m | Menang 6/6, 64–65 HP | Kalah 6/6, tersisa 1 Infantry |
| 1 vs 4 Infantry menyebar, 35 m | Kalah 6/6 | Kalah 6/6 |
| 7 vs 16 Rocket rapat | Menang 6/6, 5–5,5 dtk | Menang 6/6, 4,5–5 dtk |
| 7 vs 16 Rocket menyebar | Menang 6/6, 6–7 unit tersisa | Menang 6/6, 6 unit tersisa |
| Melawan Light Tank atau Medium Tank, nilai besi setara | Kalah di semua pengujian | Kalah di semua pengujian |
| Adu Anti-Swarm 1 vs 1 | Menang 3/6, sisa 6 HP | Menang 3/6, sisa 86 HP |
| Adu Anti-Swarm 4 vs 4 unit | Menang 6/6, 12–14 HP total | Kalah 6/6 |

Hasil 1 vs 1 konsisten menurut sisi awal. F1 menang pada orientasi awal, F2 menang pada orientasi terbalik untuk ketiga seed. Di regu 4 vs 4, keempat unit F1 tersisa dengan total 12–14 HP. Pertahankan usulan awal untuk uji pabrik. Peran F1 sebagai penahan Infantry jarak dekat dan kelebihan mobilitas serta area F2 dapat dilihat dari statistik dan uji ini. Hasil regu di peta besar dan dampak pada AI belum diukur.

Pengulangan ada di `.cache/kalibrasi-anti-swarm/uji_anti_swarm_poros.py` dan `arena-anti-swarm-poros.lua`. Jalankan skrip dengan argumen seed dan tambahkan `mirror` untuk membalik orientasi. Enam hasil JSON serta log mesin ada di subfolder `poros/`. Hasil tanpa rig di bagian berikut disimpan sebagai pembanding.

## Statistik yang diuji

| Parameter | Anti-Swarm F1 | Anti-Swarm F2 |
| --- | ---: | ---: |
| HP | 470 | 420 |
| Biaya besi / energi | 160 / 520 | 160 / 520 |
| Waktu produksi dasar | 14 dtk | 14 dtk |
| Kecepatan | 4,65 m/dtk | 5,20 m/dtk |
| Akselerasi | 5,5 m/dtk² | 6,0 m/dtk² |
| Laju putar badan | 220°/dtk | 240°/dtk |
| Jangkauan | 23 m | 24 m |
| Diameter area | 4,6 m | 5,2 m |
| Tembakan total per detik | 10, kiri–kanan bergantian | 10, laras kanan |
| Damage pusat ke Infantry/Rocket | 6,4 | 5,6 |
| DPS nominal pusat ke Infantry/Rocket | 64 | 56 |
| Damage pusat ke kendaraan ringan | 1,50 | 1,65 |
| Damage pusat ke kendaraan berat | 0,80 | 0,85 |
| Damage pusat ke bangunan | 0,60 | 0,60 |

Tapak 1 × 1, armor ringan, penglihatan 34 m, dan damage di tepi area 55% dari damage pusat pada kedua unit. DPS nominal memakai 10 tembakan yang semuanya mengenai pusat sasaran per detik. Tembakan berjalan terus tiap 3 tick pada 30 tick/detik selama bidikan valid. Demo Blender memakai 12 tembakan/detik.

## Uji pembanding dengan putaran seluruh badan

54 duel di salinan Recoil pada Central Hill. Setiap kondisi dijalankan pada seed 1, 19, dan 42. Sisi arena dibalik pada seed 19. Kedua kandidat memakai lawan F1 yang sama. Perintah serang diarahkan ke sasaran terdekat. Jarak awal antarpihak 18 m kecuali baris bertanda 35 m. Angka HP menunjukkan jumlah HP unit pemenang yang masih hidup. Hasil menang/kalah konsisten pada ketiga pengulangan.

| Lawan dan susunan | Jumlah kandidat vs lawan | Besi per sisi | Hasil Anti-Swarm F1 | Hasil Anti-Swarm F2 |
| --- | ---: | ---: | --- | --- |
| Infantry, spasi 2,5 m | 1 vs 4 | 160 | Menang, 86–93 HP | Menang, 18–27 HP |
| Infantry, spasi 3,75 m | 1 vs 4 | 160 | Menang, 17–18 HP | Kalah, 2 Infantry tersisa |
| Infantry, spasi 5,75 m | 1 vs 4 | 160 | Menang, 9 HP | Kalah, 2 Infantry tersisa |
| Infantry, spasi 5,75 m, mulai dari 35 m | 1 vs 4 | 160 | Kalah, 1–2 Infantry tersisa | Kalah, 3 Infantry tersisa |
| Rocket, spasi 2,5 m | 7 vs 16 | 1.120 | Menang dalam 6,5–7,5 dtk, 7 unit tersisa | Menang dalam 5,5–6,5 dtk, 7 unit tersisa |
| Rocket, spasi 5,375 m | 7 vs 16 | 1.120 | Menang, 6 unit tersisa | Menang, 5 unit tersisa |
| Light Tank | 3 vs 4 | 480 | Kalah, 4 tank tersisa | Kalah, 4 tank tersisa |
| Medium Tank | 15 vs 8 | 2.400 | Kalah, 8 tank tersisa | Kalah, 8 tank tersisa |
| Adu Anti-Swarm F1 vs F2 | 1 vs 1 | 160 | F1 menang dalam 33 dtk, 6 HP | F2 kalah |
| Adu regu Anti-Swarm F1 vs F2 | 4 vs 4 | 640 | F1 menang dalam 33 dtk, 12–15 HP total dari 4 unit | F2 kalah |

F1 tetap unggul ketika Infantry menyebar di jarak awal 18 m. Area F2 menunjukkan manfaat paling jelas saat Rocket rapat, dengan waktu bersih 0,5–1 detik lebih cepat pada seed yang sama. Posisi awal di luar jangkauan menguntungkan Infantry yang bisa menembak dari 38 m. Kedua jenis tank menjadi lawan efektif pada biaya besi setara.

Laras kiri dan kanan F1 bergantian pada seluruh 14.740 pasangan tembakan berurutan yang tercatat. Interval tepat 3 tick tercatat 14.506 dari 14.740 pasangan F1, dan 12.448 dari 12.670 pasangan F2. Pengukuran mencakup perpindahan target dan waktu memperoleh bidikan lagi.

## Artefak dan batas uji pembanding

- Salinan uji dan skrip pengulangan ada di `.cache/kalibrasi-anti-swarm/`. `uji_anti_swarm.py` mengambil definisi dari `data-anti-swarm.lua` dan skenario dari `arena-anti-swarm.lua`. Argumen menjalankan seed dan arah arena, misalnya `python .cache/kalibrasi-anti-swarm/uji_anti_swarm.py 19 mirror`.
- Hasil dan rujukan log mesin disimpan di `hasil-1-1.json`, `hasil-19--1.json`, dan `hasil-42-1.json` dalam folder yang sama.
- Rincian aset dan demo ada di [Anti-Swarm F1](robot-anti-swarm-fraksi-1.md) dan [Anti-Swarm F2](robot-anti-swarm-fraksi-2.md). Tabel komparasi memakai hasil uji gabungan dengan lawan yang sama.
- Uji headless mengukur duel terisolasi. Bidik uji memakai putaran badan unit melalui skrip umum. Putar badan atas F1 ±90°, visual recoil, produksi pabrik, dan penggunaan regu oleh AI masih perlu verifikasi saat integrasi.
