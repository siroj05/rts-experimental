# Bala bantuan regu bot

Robot Factory AI membaca kekurangan Infantry dan Rocket Robot dari regu aktif milik timnya. Regu penerima harus masih punya sedikitnya dua bot dasar dan bot dasar harus mengisi minimal separuh anggotanya. Isian awal yang dituju empat bot, dengan kuota pengisian kembali sampai delapan jika regu sebelumnya lebih besar. Sekitar sepertiganya Rocket Robot. Pabrik memberi tambahan bobot lebih besar pada Rocket ketika kendaraan berat terlihat. Antrean pabrik, unit yang sedang dibuat, cadangan, dan bot yang sudah ditugaskan mengurangi kekurangan. Riot dan Anti-Swarm tetap memakai anggaran counter yang sama. Ambang peluncuran regu tetap memakai nilai sebelumnya.

Bot cadangan memilih regu yang sesuai dengan slot jenisnya dan paling dekat dalam jangkauan pengiriman. Recoil memeriksa jalur dan peta ancaman sebelum bot mulai bergerak. Tujuan ditinjau setiap lima detik. Bot tercatat tiba ketika sudah berada dalam 220 elmo dari regu. Tujuan yang hilang, jalur yang jadi berbahaya, waktu tempuh melewati 38 detik, dan pertahanan markas dapat membatalkan penugasan.

## Uji

- **Central Hill, Recoil grafis.** Regu uji berisi dua Infantry dan satu Rocket. Permintaan pabrik menunjukkan satu slot Infantry. Rute yang diberi ancaman ditolak. Setelah ancaman dihapus, bot menerima perintah gerak dan masuk regu pada frame 405, saat jaraknya sekitar 211 elmo. [Sebelum](../.cache/uji-visual/bala-bot-4des/shot-00-menuju-regu.png) · [Sesudah](../.cache/uji-visual/bala-bot-4des/shot-01-sudah-tiba.png)
- **Limestone Valley, Expert 4v4.** Seed 1, F1 vs F2, percepatan diminta 40×. Sepasang ronde memakai isi game yang sama. Ronde pembanding mematikan pemilihan bala bantuan dan permintaan pabrik yang bergantung padanya. Pencatatan kedua ronde sama. `BOT_REGU kontak` menghitung anggota hidup pada insiden damage pertama dalam tiap regu dengan minimum dua bot dasar dan proporsi bot dasar minimal separuh. `AI KEADAAN` mencatat penugasan, kedatangan, dan pembatalan tiap menit.

Ronde revisi mencatat 36 penugasan, 22 kedatangan, 13 pembatalan, dan satu bot masih dalam perjalanan pada pembacaan terakhir tiap tim (menit 29–30). F1 mencatat 3 kedatangan, F2 mencatat 19. Pertempuran pertama terjadi pada 3:59. Empat HQ per kubu masih hidup pada menit 30. [Log ronde revisi](../.cache/ai-bala-bot/kapur-1-1796387618199020700/uji.log)

| Ukuran | Acuan | Revisi |
| --- | ---: | ---: |
| Infantry/Rocket diproduksi F1 | 34 / 68 | 44 / 47 |
| Infantry/Rocket diproduksi F2 | 60 / 77 | 86 / 62 |
| Porsi Infantry dari dua jenis bot, gabungan | 39% | 54% |
| Anti-Swarm diproduksi F1/F2 | 2 / 1 | 3 / 2 |
| Riot diproduksi F1/F2 | 3 / 5 | 2 / 1 |
| Regu dengan 2 bot saat kontak pertama | 13 | 15 |
| Regu dengan 3 bot saat kontak pertama | 10 | 5 |
| Regu dengan 4 bot saat kontak pertama | 2 | 4 |
| Median bot saat kontak pertama | 2 | 2 |
| Galat Lua | 0 | 0 |

Kedua ronde selesai 30 menit dengan empat HQ per kubu. Uji satu seed menunjukkan pergeseran komposisi ke Infantry dan kedatangan bala bantuan. Median bot pada kontak pertama tetap dua. Data ini belum cukup untuk menyimpulkan ukuran regu awal bertambah. [Log pembanding](../.cache/ai-bala-bot/acuan-1-1796387639386720200/uji.log)
