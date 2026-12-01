# Paket ledakan Recoil V3

Kandidat visual untuk penilaian di Blender. Kamera ortografis menghadap sekitar 53° ke bawah. Satu timeline berisi sepuluh adegan pada 24 fps. Gunakan marker untuk melompat ke jenis efek yang ingin dinilai.

## Revisi 03 · Ledakan dari badan

Pusat ledakan unit turun dari 3,10 m ke 1,28 m. Pusat ledakan bangunan turun dari 4,90 m ke 2,35 m. Delapan semburan rendah muncul di sekeliling badan pada awal ledakan. Selubung api utama menyusul dan naik setelah semburan bawah terlihat. Jumlah percikan dan serpihan mengikuti revisi 02.

Folder `revisi-03/` memuat file Blender, video dari kamera RTS, dan PNG dari samping yang menunjukkan awal semburan, puncak, dan bangkai. Kamera samping dipakai untuk render pemeriksaan. Pakai `--still --video --mulai-shot 8` untuk merender tiga adegan kehancuran dari file sumber.

## Revisi 02 · Ledakan kehancuran

Tiga adegan terakhir memakai lapisan api dan asap yang lebih lebar. Lidah api rendah menutup sisi depan, lalu asap menyamarkan pergantian model hidup ke bangkai. Partikel menyebar dari pinggir awan dengan waktu lahir yang berbeda.

| Adegan | Percikan | Serpihan | Total partikel kecil |
| --- | ---: | ---: | ---: |
| Unit hancur | 320 | 280 | 600 |
| Unit hancur dengan shockwave | 392 | 328 | 720 |
| Bangunan runtuh | 576 | 544 | 1.120 |

Berkas revisi ada di subfolder `revisi-02/`. File Blender tetap memuat sepuluh adegan. Video `demo-ledakan-kehancuran.mp4` berdurasi 8,25 detik dan mulai dari adegan 08. Jalankan ulang pembuatan pratinjau revisi dengan `--still --video --mulai-shot 8`.

| Frame awal | Waktu video | Uji | Ciri visual |
| ---: | ---: | --- | --- |
| 1 | 0,00 dtk | Rentetan ringan ke baja | Tiga hit kecil dengan percikan terarah |
| 67 | 2,75 dtk | Rentetan ringan ke tanah | Tiga semburan pendek, debu rendah, serpihan tanah |
| 133 | 5,50 dtk | Meriam tank ke baja | Kilat rapat di pelat, percikan menyamping |
| 199 | 8,25 dtk | Meriam tank ke tanah | Semburan tanah dan cekungan setelah asap menipis |
| 265 | 11,00 dtk | Roket mini | Kilat ringkas dengan debu rendah |
| 331 | 13,75 dtk | Roket berat | Api menyebar dan debu menyapu permukaan |
| 397 | 16,50 dtk | Artileri | 145 serpihan dan 64 percikan, dengan semburan tanah terarah |
| 463 | 19,25 dtk | Unit hancur | Bola api sekunder berekor asap dan transisi ke bangkai |
| 529 | 22,00 dtk | Unit hancur dengan shockwave | Sapuan debu radial cepat, bangkai terlihat setelah kilat |
| 595 | 24,75 dtk | Bangunan runtuh | Beberapa semburan di atap, puing, asap dan shockwave |

## Berkas demo awal

- Sumber, video, dan render ada di `../blender-assets/efek/ledakan-recoil-v3/`. File utama `demo-ledakan-recoil-v3.blend` memuat kesepuluh adegan dan tekstur properti demo. Video `demo-ledakan-recoil-v3.mp4` berdurasi 27,5 detik pada 12 fps. `perbandingan-10-ledakan.jpg` merangkum dua fase tiap adegan dan folder `pratinjau/` berisi 20 render PNG 960 × 540.
- `tools/buat_demo_ledakan_blender.py` membangun ulang demo. Jalankan dari repo dengan Blender 5.2, `blender -b --python-exit-code 1 -P tools/buat_demo_ledakan_blender.py -- --still --video`. Opsi `--video` menulis satu PNG tiap dua frame untuk dirakit pada 12 fps.
- Geometri efek, medan, dan shader volume dibuat secara prosedural. Properti panggung memakai Tank Ringan Fraksi 2 dari `.cache/kandidat/fraksi-2/tank-ringan-v2/` dan Inti Komando Fraksi 1 dari `../rts-pc/konten/fraksi-1/bangunan/inti_komando/`, termasuk bangkai keduanya. Ukuran HQ diturunkan menjadi 62% khusus untuk komposisi demo. Tidak ada aset eksternal.

## Hasil uji dan batas penilaian

- Blender 5.2.3 membuka sumber dan merender frame untuk semua marker. Api, asap, debu dan shockwave memakai volume 3D. Percikan dan puing memakai mesh 3D. Profil menggunakan seed tetap dan fungsi yang sama sehingga ukuran, arah, jumlah, dan durasinya bisa disetel dari skrip.
- Demo ini menilai dampak visual untuk lima profil senjata aktif, dua jenis permukaan utama dan kehancuran. Kamera bergantian setiap 2,75 detik, sehingga ujung asap yang paling tipis dapat terpotong oleh perpindahan kamera. Audio dan uji tumpukan ledakan dalam pertandingan belum tercakup. Pemakaian shader volume ini di Blender belum menjadi implementasi untuk Recoil.
