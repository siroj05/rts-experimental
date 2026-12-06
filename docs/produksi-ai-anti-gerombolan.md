# Produksi AI Riot Tank dan Anti-Swarm Robot

**2026-12-04 · Aktif untuk kedua fraksi di rts-pc-v3.**

## Acuan BARbarian

BARbarian mengelompokkan Leveler dan Warrior sebagai Riot. Konfigurasi Hard juga memberi bobot produksi menurut jenis pabrik dan tingkat pemasukan. Untuk respons terhadap musuh, CircuitAI membandingkan nilai besi musuh dalam peran sasaran dengan nilai counter sendiri, lalu memeriksa batas porsi peran di pasukan. [Peran unit BAR](https://github.com/beyond-all-reason/Beyond-All-Reason/blob/3ad740d9e82ae19c9607225b3d6d7f2f98171964/luarules/configs/BARb/stable/config/hard/behaviour.json) · [Pilihan pabrik dan tingkat pemasukan](https://github.com/beyond-all-reason/Beyond-All-Reason/blob/3ad740d9e82ae19c9607225b3d6d7f2f98171964/luarules/configs/BARb/stable/config/hard/factory.json) · [Respons Riot Hard](https://github.com/beyond-all-reason/Beyond-All-Reason/blob/3ad740d9e82ae19c9607225b3d6d7f2f98171964/luarules/configs/BARb/stable/config/hard/response.json#L58-L64) · [Perhitungan respons CircuitAI](https://github.com/rlcevg/CircuitAI/blob/e3bebd34e312cebb91cb9fccceba7f9d6aaa9c41/src/circuit/module/MilitaryManager.cpp#L1257-L1274).

## Penerapan di v3

- **Anti-Swarm Robot** dipesan dari Robot Factory ketika Infantry atau Rocket Robot yang terlihat bernilai cukup tinggi. **Riot Tank** dipesan dari Vehicle Factory untuk ancaman yang sama, dengan respons tambahan yang lebih kecil terhadap Light Tank raider. Pemilihan memakai penglihatan tim dan sekutu.
- Anggaran respons kedua pabrik sama. Target investasi memakai 85% dari biaya Infantry dan Rocket Robot musuh yang terlihat. Riot menambahkan 25% dari nilai raider. Counter hidup, unit yang sedang dibuat, dan pesanan pertama pabrik yang belum mulai dihitung terhadap anggaran. Bobot didorong oleh relasi ancaman terhadap besi counter yang sudah diinvestasikan.
- Untuk pasukan yang sudah terbentuk, batas respons adalah sekitar 30% nilai besi pasukan setelah pesanan baru. Pagu memiliki lantai 200 besi agar satu counter bisa diproduksi lebih awal. Nilai 30%, lantai, dan rasio di atas adalah setelan proyek.
- Jika urgensi atau kuota turun, pabrik kembali memilih dari komposisi reguler. Pesanan yang sudah berjalan diteruskan. Pembangunan ekonomi dan pengaturan aliran besi masuk lewat pemeriksaan yang sudah ada.
- Riot Tank hidup dan bangkai masing-masing tersedia di Vehicle Factory dengan statistik yang sudah disetujui. Roda depan dan belakang bisa membelok berlawanan arah. Lihat [statistik dan rig Riot](kalibrasi-riot.md), [tempo Anti-Swarm](kalibrasi-anti-swarm.md#tempo-f1-lebih-cepat), dan [logika produksi](../game/RTSPC.sdd/LuaRules/Gadgets/lawan_skenario.lua).

## Uji keputusan produksi

Sepuluh kasus Expert di Central Hill, masing-masing skenario diulang untuk F1 dan F2. Angka menunjukkan pesanan yang diterima pabrik selama pengujian. Kedua pabrik masih bisa menerima pesanan reguler.

| Kondisi | F1 Riot / Anti-Swarm | F2 Riot / Anti-Swarm |
| --- | ---: | ---: |
| 12 Rocket Robot terlihat | 1 / 1 | 1 / 2 |
| 12 Medium Tank terlihat | 0 / 0 | 0 / 0 |
| 12 Rocket Robot di luar LOS yang disediakan fixture | 0 / 0 | 0 / 0 |
| 12 Rocket Robot terlihat, investasi counter sudah di atas pagu | 0 / 0 | 0 / 0 |
| 12 Light Tank raider terlihat | 1 / 0 | 1 / 0 |

[Skenario dan log terkontrol](../.cache/ai-anti-swarm/) · [Keempat model di Recoil](../.cache/uji-visual/riot-anti-swarm-aktif/shot-00-riot-dan-anti-swarm.png) · [Riot setelah perintah Move](../.cache/uji-visual/riot-anti-swarm-aktif/shot-01-riot-belok.png).

## Expert 4v4 di Limestone Valley

Dua ronde headless dipercepat sampai menit 30 menggunakan seed 1, tim 0–3 Fraksi 1 dan tim 4–7 Fraksi 2. Ronde acuan memakai aset dan statistik yang sama dengan logika produksi lama. Angka di bawah hanya menghitung unit tempur yang selesai diproduksi.

| Produksi | F1 acuan | F1 revisi | F2 acuan | F2 revisi |
| --- | ---: | ---: | ---: | ---: |
| Riot Tank | 0 | 3 | 0 | 5 |
| Anti-Swarm Robot | 0 | 2 | 0 | 1 |
| Seluruh unit tempur | 265 | 255 | 318 | 319 |

Riot pertama selesai sekitar 17:10 untuk F1 dan 17:51 untuk F2. Anti-Swarm pertama baru selesai sekitar 26:06 dan 29:34. Keduanya muncul secara situasional, dan Anti-Swarm jarang diproduksi pada ronde ini. Seluruh Command Core bertahan pada kedua ronde sampai batas pengujian. Satu seed belum cukup untuk menilai pengaruhnya terhadap peluang menang.

- [Log revisi](../.cache/ai-anti-swarm/kapur-1-1796383063871227800/uji.log) · [log acuan](../.cache/ai-anti-swarm/acuan-1-1796383063871227800/uji.log).
- [Produksi revisi per tim](../.cache/ai-anti-swarm/produksi-kapur-per-tim.csv) · [produksi acuan per tim](../.cache/ai-anti-swarm/produksi-acuan-per-tim.csv) · [rekap ronde](../.cache/ai-anti-swarm/rekap-4v4.json).
- Ulangi dari akar repo dengan `python .cache/ai-anti-swarm/jalankan.py kapur 1` atau `python .cache/ai-anti-swarm/jalankan.py acuan 1`. `rekap.py` mengolah log kedua ronde.
