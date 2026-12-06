# Kalibrasi kandidat Riot Tank F1 dan F2

**2026-12-04 · Statistik disetujui dan aktif di kedua Vehicle Factory.** [Produksi AI dan hasil uji](produksi-ai-anti-gerombolan.md). Kandidat aset [Riot F1](riot-tank-f1-ban-militer.md) dan [Riot F2](riot-tank-fraksi-2.md) lulus uji model masing-masing. Angka berikut diuji pada salinan Recoil dengan proyek aktif sebagai acuan.

## Statistik yang diuji

| Parameter | Riot F1 | Riot F2 |
| --- | ---: | ---: |
| HP | 820 | 700 |
| Biaya besi / energi | 200 / 680 | 200 / 680 |
| Build time dasar | 18 dtk | 18 dtk |
| Kecepatan | 5,35 m/dtk | 6,20 m/dtk |
| Putar badan | 116°/dtk | 128°/dtk |
| Jangkauan | 25 m | 28 m |
| Reload | 1,55 dtk | 2,10 dtk |
| Diameter area | 7 m | 9 m |
| Damage pusat ke Infantry dan Rocket Robot | 74 | 91 |
| Damage pusat ke kendaraan ringan | 31 | 35 |
| Damage pusat ke armor berat | 22 | 25 |
| Damage pusat ke bangunan | 12 | 12 |
| DPS nominal ke bot pada pusat benturan | 47,7 | 43,3 |

Kedua Riot masuk armor ringan pada skenario uji. Subkelas Infantry dan Rocket Robot memberi kedua Riot bonus terhadap bot tempur. Senjata lain mewarisi damage efektif lama terhadap kelas tersebut. Peluru dengan damage area turun ke 52% di tepinya. Riot F1 lebih tahan dan siklus tembaknya lebih cepat. Riot F2 punya mobilitas serta cakupan yang lebih besar per peluru.

Sebagai pembanding, Light Tank aktif punya 440 HP, 7,4 m/dtk, jangkauan 28 m, dan harga 120 besi. Medium Tank punya 1.200 HP, 5,5 m/dtk, jangkauan 38 m, dan harga 300 besi. Infantry dan Rocket Robot mencapai 38 m. Posisi dan peluang menembak terus memengaruhi hasil, terutama saat formasi menyebar.

## Pertarungan besi setara di Recoil

Total **30 pertarungan** headless di Central Hill. Ada 15 kondisi untuk seed 1 dan 15 kondisi yang sama untuk seed 19 dengan sisi arena dibalik. Setiap unit diberi sasaran hidup terdekat dari kelompok lawan. Jarak awal baris depan sekitar 18 m. Spasi yang ditulis di bawah adalah jarak awal antar unit dalam baris. Angka HP adalah jumlah HP seluruh unit yang bertahan.

| Lawan | Jumlah Riot vs lawan (biaya per sisi) | Hasil Riot F1 | Hasil Riot F2 |
| --- | --- | --- | --- |
| Infantry rapat · 2,5 m | 1 vs 5 (200 besi) | Riot menang, 1 unit, 390–391 HP | Riot menang, 1 unit, 376–377 HP |
| Infantry · 4 m | 1 vs 5 (200 besi) | Riot menang, 1 unit, 217–244 HP | Riot menang, 1 unit, 129–130 HP |
| Infantry menyebar · 5,75 m | 1 vs 5 (200 besi) | Riot menang, 1 unit, 202–205 HP | Lawan menang, 2 unit, 178–261 HP |
| Rocket Robot rapat · 2,25 m | 7 vs 20 (1400 besi) | Riot menang, 7 unit, 4866–5210 HP | Riot menang, 7 unit, 4115–4155 HP |
| Rocket Robot menyebar · 5,38 m | 7 vs 20 (1400 besi) | Riot menang, 7 unit, 4455–4498 HP | Riot menang, 7 unit, 3801–4154 HP |
| Medium Tank | 3 vs 2 (600 besi) | Lawan menang, 2 unit, 1524 HP | Lawan menang, 2 unit, 1800 HP |
| Light Tank | 3 vs 5 (600 besi) | Lawan menang, 4 unit, 1169–1173 HP | Lawan menang, 5 unit, 837–838 HP |

Pada 3 Riot F1 vs 3 Riot F2, F1 menang dua kali dalam 43 detik, dengan satu unit tersisa dan 112–115 HP. F2 membersihkan 20 Rocket Robot yang menyebar dalam 7–9 detik ketika F1 memerlukan 9,5–10,5 detik. Varian Rocket Robot lawannya berbeda antarfraksi, jadi selisih waktu itu juga mencakup pola tembak lawan.

Duel mempertahankan jangkauan dan tabrakan Recoil, tetapi belum mencakup mundur sambil menembak, pemilihan komposisi AI, produksi dari pabrik, atau pertandingan 4v4 Expert. Launcher headless melaporkan satu pesan atlas groundFX saat muat; seluruh duel selesai dan tidak ada error Lua atau fatal. Uji grafis aset F2 sebelumnya selesai di salinan terpisah.

Saat duel di atas dikerjakan, Riot masih berstatus kandidat. Integrasi kemudian menambahkan kartu Vehicle Factory, kemudi runtime, dan pilihan produksi AI setelah user meminta logika BARbarian.

- [Hasil seed 1](../.cache/kalibrasi-riot/hasil-1-1.json) dan [seed 19, sisi dibalik](../.cache/kalibrasi-riot/hasil-19--1.json)
- [Definisi angka](../.cache/kalibrasi-riot/data-riot.lua), [skenario duel](../.cache/kalibrasi-riot/arena-riot.lua), dan [launcher](../.cache/kalibrasi-riot/uji_riot.py)
