# Meta unit: kekurangan dibanding BAR

✅ User 2026-12-01: "nah itu yang gua maksud meta, jadiin list kerjaan kekurangan itu apa aja meta unit yang kurang dari kita kalau di compare sama game bar".

Isi daftar di bawah adalah usulan (🟡). Statistik, nama, dan urutan kerja harus disetujui user sebelum dipasang, karena semuanya mengubah gameplay.

## Patokan

Data BAR diambil dari folder `units/` repo `beyond-all-reason/Beyond-All-Reason` (branch master, 2026-12-01). Pembagian peran dilakukan secara manual dari nama unit.

| | BAR (per faksi) | Kita (per faksi) |
|---|---|---|
| Unit bergerak darat + udara | ±80–90 (T1, T2, T3) | 9 (satu tingkat) |
| Bangunan darat | ±64 (pertahanan ±20, ekonomi ±16, pabrik ±12, utilitas ±16) | 8 (HQ, 2 pabrik, extractor, pump, converter, radar, menara) |
| Beda peran antar-faksi | Ada (Armada, Cortex, dan Legion punya gaya sendiri) | Hampir tidak ada: F2 menyalin peran F1 |

Roster kita sekarang: Engineer (Bot/Tank), Scout Halftrack, Light Tank, Medium Tank, Heavy Tank, Tank Destroyer, Light Artillery, Infantry Robot, Rocket Robot. Semua senjata hanya menyasar `DARAT`.

## Daftar kerja

Urutan disusun menurut dampaknya terhadap masalah "pertandingan tidak ada pemenang".

### Prioritas 1: alat pemecah kebuntuan

- [ ] **Artileri berat / roket pengepungan.** Jarak 150 m atau lebih, lambat, mahal, dan punya bonus damage ke bangunan. Saat ini unit terjauh hanya Light Artillery (120 m, 300 HP), sehingga base yang dipertahankan sulit dibongkar. Padanan BAR: armmart, armmerl, dan LRPC statis.
- [ ] **Tingkat teknologi (T2).** Pabrik lanjutan atau upgrade pabrik yang membuka unit lebih kuat. Dengan ini, keunggulan ekonomi bisa berubah jadi keunggulan kualitas, bukan hanya jumlah unit yang sama. Padanan BAR: lab T2 untuk bot dan kendaraan.
- [x] **Raider ekonomi.** Light Tank kedua fraksi punya 440 HP, gerak 7,4 m/s dan bonus damage ke Iron Extractor, Oil Pump, dan Iron Converter. AI menyiapkan Light Tank untuk raid, mendahulukannya saat membuat regu, dan mengarahkan tembakan ke ekonomi lawan yang terbuka. [Statistik dan hasil uji](serah-terima.md#2026-12-03-codex--kalibrasi-light-tank-sebagai-raider).

### Prioritas 2: counter yang jelas

- [x] **Riot.** Riot Tank dan Anti-Swarm Robot tersedia di kedua fraksi. AI memesan sesuai nilai besi infanteri yang terlihat dan pagu counter bersama. [Logika dan uji](produksi-ai-anti-gerombolan.md).
- [ ] **Skirmisher jarak menengah murah.** Jarak 44–55 m, HP rendah, untuk menghukum unit lambat. Tank Destroyer sekarang mahal dan berperan anti-tank. Padanan BAR: armrock, armjanus.
- [ ] **Tabel counter tertulis.** Satu tabel "X kalah dari Y". Setiap peran wajib punya minimal satu counter dan satu mangsa, lalu diuji lewat duel 1v1 dengan nilai besi yang sama.

### Prioritas 3: pertahanan dan utilitas

- [ ] **Variasi menara.** Menara ringan murah (anti-raider), menara anti-armor jarak menengah, dan artileri statis. Saat ini hanya ada satu Defense Tower (50 m).
- [ ] **Dinding / rintangan (dragon's teeth).** Membentuk jalur serbu dan memberi pemain bertahan pilihan selain menara.
- [ ] **Unit dukungan.** Pilih 1–2 saja: unit reparasi atau nano turret, jammer bergerak, atau radar bergerak.
- [ ] **Konstruktor T2.** Hanya kalau T2 disetujui. Membangun bangunan lanjutan (ekonomi lanjutan, pertahanan berat).

### Prioritas 4: identitas faksi

- [ ] **Bedakan versi peran F1 dan F2.** Contoh: riot F1 memakai api sedangkan F2 memakai flak; raider F1 bot cepat sedangkan F2 halftrack; artileri berat F1 meriam sedangkan F2 roket. Target: matchup F1 vs F2 tidak lagi cermin.

### Di luar cakupan sekarang

AA, pesawat, kapal, hovercraft, T3, nuke. BAR punya semua ini, tapi game kita khusus darat. Baru dipertimbangkan setelah meta darat stabil.

## Cara uji setiap tambahan

1. Duel 1v1 dengan nilai besi sama melawan counter dan mangsanya. Catat siapa menang dan sisa HP.
2. 4v4 Expert dengan seed tetap, 30 menit. Catat jumlah pertandingan yang punya pemenang, menit HQ pertama jatuh, dan komposisi unit AI.
3. Bandingkan dengan angka sebelum tambahan. Jangan klaim "seimbang" sebelum ada angka.
