# Kamuflase piksel Fraksi 2

Status 25 November 2026: menunggu penilaian barisan di Blender. Aset kandidat terpisah dari game.

Kamuflase prosedural orisinal memakai abu-abu kecokelatan `#878377` sebagai dasar, arang `#414545`, dan aksen zaitun `#81964D`. Foto model KF51 kiriman user dipakai sebagai acuan palet dan bentuk piksel. Tekstur dan tanda pengenal dari foto tidak dipakai.

| Aset | Lebar × panjang × tinggi barisan (m) | Segitiga | Atlas | Lebar piksel (m) |
| --- | --- | ---: | ---: | ---: |
| Scout Tank | 3,690 × 5,260 × 2,966 | 3.686 | 1024² | 0,125 |
| Tank Ringan | 3,673 × 7,832 × 4,975 | 30.536 | 2048² | 0,206 |
| Medium Tank | 3,885 × 9,647 × 3,809 | 5.278 | 2048² | 0,155 |
| Heavy Tank | 5,839 × 7,925 × 3,521 | 26.203 | 2048² | 0,175 |
| Menara Pertahanan | 4,032 × 7,493 × 6,791 | 2.116 | 1024² | 0,145 |

Tank Ringan di barisan diperbesar seragam dari 2,5× menjadi 3,954× skala sumber. Panjang sasisnya 5,26 m, sama dengan Scout. Sasis sejajar dan menghadap arah yang sama. Panjang total dalam tabel mencakup laras. Tinggi mencakup antena. Tank Ringan dan Heavy Tank memakai mesh sumber yang masih melampaui batas 6.000 segitiga, sehingga keduanya masih untuk pratinjau Blender.

Cat dibake ke albedo pada UV yang sudah ada. Normal, ORM, emisi, dan mask tim memakai peta sebelumnya. Sidik jari koordinat mesh, triangulasi, dan UV sebelum dan sesudah cocok di frame 1, 24, dan 52 untuk semua model.

**Audit 27 November 2026.** Setelah `fraksi-2-camo-piksel-barisan.blend` dibuka ulang, albedo terkemas pada Tank Ringan dan Heavy Tank berbeda dari PNG hasil bake. Selisih mencakup 1.215.249 piksel Tank Ringan dan 732.871 piksel Heavy Tank, sesuai area cat yang dilaporkan saat bake. Gunakan `ringan-camo-base.png` dan `heavy-camo-base.png` untuk pengemasan ulang pada kandidat model ringan. Barisan menyediakan acuan visual dan skala. Rig tetap diambil dari sumber tiap unit.

Folder hasil `../blender-assets/fraksi-2/camo-piksel-barisan/` berisi `fraksi-2-camo-piksel-barisan.blend`, lima atlas `*-camo-base.png`, render `barisan-rts.png` dan `barisan-dekat.png`, serta `laporan.json`. Untuk membuat ulang, buka sumber menara `tower-defense-f2-review/tower-defense-f2-tekstur-camo.blend` lalu jalankan `skin-kamuflase-digital/buat_barisan_camo_f2.py` lewat MCP Blender dengan `SCRIPT_PATH` menunjuk ke lokasi skrip.
