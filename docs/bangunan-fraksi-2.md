# Blockout bangunan Fraksi 2

**25 November 2026 — menunggu penilaian bentuk dan skala.** Lima kandidat dibuat di Blender 5.2.3 lewat MCP. Kelimanya memakai palet HQ Fraksi 2, camo piksel prosedural, dan panel `FX2_TEAM_COLOR`. Depot diartikan sebagai gudang dengan halaman bongkar muat. Relay adalah menara komunikasi. Substation adalah gardu listrik.

| Aset | Kunci usulan | Lebar × panjang × tinggi (m) | Tapak usulan (m) | Segitiga evaluasi |
| --- | --- | --- | --- | ---: |
| Pabrik Robot | `pabrik_robot` | 14,70 × 14,86 × 6,66 | 16 × 16 | 2.116 |
| Pabrik Kendaraan | `pabrik_kendaraan` | 15,63 × 15,685 × 7,37 | 16 × 16 | 1.936 |
| Depot | `gudang` | 14,69 × 14,90 × 4,77 | 16 × 16 | 2.284 |
| Relay | `tiang_relay` | 6,578 × 6,578 × 8,61 | 8 × 8 | 1.016 |
| Substation | `gardu` | 7,55 × 7,43 × 5,21 | 8 × 8 | 1.984 |

Semua root ada di pusat dasar, depan Blender +Y, dan 1 unit = 1 m. Pabrik Robot punya bukaan 4,50 × 3,65 m dengan ambang di (0; 6,13; 0,02) m. Pabrik Kendaraan punya bukaan 6,48 × 4,61 m dengan ambang di (0; 6,90; 0,02) m. Masing-masing lolos sembilan uji sinar sampai sebelum pintu statis. Ukuran bukaan kendaraan memberi jarak 0,64 m dibanding lebar Heavy Tank di barisan. Jalur dan mekanisme produksi game belum diuji.

[Pabrik Robot kini punya penilaian skala tersendiri](pabrik-robot-fraksi-2.md) bersama HQ final, Robot Infanteri, dan Robot Roket.

[Pabrik Kendaraan punya barisan 1:1](pabrik-kendaraan-fraksi-2.md) bersama HQ, Pabrik Robot, dan Heavy Tank.

[Depot punya penilaian blockout](depot-fraksi-2.md) bersama HQ, Pabrik Kendaraan, dan kedua robot.

[Relay punya penilaian blockout](relay-fraksi-2.md) bersama HQ, Robot Infanteri, dan Substation.

[Substation punya penilaian blockout](substation-fraksi-2.md) bersama HQ, Relay final, dan Robot Infanteri.

Semua sumber dan render ada di `../blender-assets/fraksi-2/bangunan-f2/`. File `bangunan-f2-blockout.blend` memuat lima scene individu dan barisan 1:1 bersama HQ, Tank Ringan, Heavy Tank, dan Menara Pertahanan. `f2-barisan.png` memuat sudut RTS, dan lima PNG lain memuat tampak dekat. Jumlah segitiga, ukuran, waktu render, serta ukuran file aktual ada di `bangunan-f2-blockout-report.json`.

Untuk membangun ulang, buka `hq-f2/hq-f2-blockout.blend`, lalu jalankan `buat_blockout_bangunan_f2.py` lewat MCP dengan `SCRIPT_PATH` menunjuk ke skrip. Camo masih berupa material pratinjau. Pintu, lampu, dan antena masih statis.
