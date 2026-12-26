# Bendungan Perjaya, map Roblox OKU Timur

![Bendung Perjaya di map Roblox, dengan jembatan, rumah pintu air, dan Sungai Komering](terbit/gambar-utama-1920x1080.jpg)

Map Roblox yang meniru kawasan Bendung Perjaya di Martapura, OKU Timur, Sumatera Selatan. Pembuatnya [Bagaskara Amukti Palapa](https://mooncrust.my.id/bagaskara) ([mooncrust.my.id](https://mooncrust.my.id)). Repo ini berisi seluruh kode Luau, file map lengkap, dokumen, gambar, dan kode tampilan 3D untuk web.

- Main di Roblox: [Bendungan Perjaya | OKU Timur](https://www.roblox.com/games/123932692328115), gratis, umur 16 tahun ke atas
- Cerita 3D di browser: [mooncrust.my.id/bendungan-perjaya](https://mooncrust.my.id/bendungan-perjaya)

## Tentang bendungnya

Bendung Perjaya melintang 215,5 meter di Sungai Komering. Tugasnya menaikkan muka air supaya air bisa mengalir sendiri ke saluran irigasi, lalu ke sawah di Sumatera Selatan dan Lampung.

| Tahun | Yang terjadi |
|---|---|
| 1937 | 250 keluarga asal Yogyakarta ditempatkan di Belitang [1] |
| 1941 | Saluran induk lama sepanjang 55 km selesai, pintu airnya dekat Kurungan Nyawa [1] |
| 1982 | Rencana induk irigasi Komering disusun dengan bantuan teknis JICA [2] |
| 1991 | Pembangunan Bendung Perjaya dimulai pada Oktober [3] |
| 1996 | Bendung dan pintunya selesai pada Februari [3] |
| 1999 | Produksi padi di daerah tahap pertama 284.963 ton, naik dari 179.885 ton pada 1990 [3] |
| 2025 | Waskita Karya mendapat kontrak irigasi yang mencakup rehabilitasi bendung [4] |

| Foto udara Kementerian PUPR | Map-nya dari sudut yang hampir sama |
|---|---|
| ![Foto udara Bendung Perjaya](riset/foto_wiki.jpg) | ![Tampilan 3D map Bendungan Perjaya](dokumentasi/gambar/13-udara-3d.jpg) |

Letak sungai, jalan, saluran, dan bak pengendap mengikuti OpenStreetMap. Jarak antar tempat dipadatkan, jadi map ini tidak bisa dipakai sebagai peta ukur.

## Isi map

| | |
|---|---|
| ![Jembatan bendung](dokumentasi/gambar/02-jembatan.jpg) | ![Lima pintu pengambilan](dokumentasi/gambar/04-pintu-pengambilan.jpg) |
| ![Simpang kampung dan masjid](dokumentasi/gambar/07-simpang-kampung.jpg) | ![Taman Jerami](dokumentasi/gambar/11-taman-jerami.jpg) |

- Bendung dengan pintu air dan jembatan dua lajur, lima pintu pengambilan, saluran irigasi, dan bak pengendap.
- Taman bendung, kantor, menara kontrol, taman jerami, sawah, dan kebun sawit.
- Kampung kecil: 12 rumah, masjid, warung, pos ronda, Komering Mart, toko buah, dan halte.
- Motor, sepeda, sampan, dan memancing Seluang, Baung, Jelawat, atau Patin.
- Menu Jelajah dengan 19 tempat, Suasana, Suara, dan Foto. Waktunya mengikuti WIB.

## Membuka map

Unduh repo ini, buka `BendunganPerjaya.rbxlx` di Roblox Studio, lalu tekan Play. Dunianya sudah dibangun dan tersimpan di file itu: 5.938 part, tanpa Union.

## Isi folder

| Folder atau file | Isinya |
|---|---|
| `BendunganPerjaya.rbxlx` | Map lengkap, siap dibuka |
| `BendunganPerjaya-kode.rbxlx` | Skripnya saja, hasil `tools/pack.py` |
| `src/ServerStorage/PerjayaBuilder` | 21 skrip pembangun dunia: medan, bendung, saluran, kampung, toko, pohon |
| `src/ServerScriptService` | Kendaraan, memancing, kampung, dan ukuran avatar di server |
| `src/StarterGui/PerjayaHud` | Menu, Mode Foto, suasana, dan suara |
| `src/ReplicatedStorage/Perjaya` | Data bersama: tempat, ikan, menu, lagu, dan jam WIB |
| `tools/pack.py` | Mengemas `src` menjadi file `.rbxlx` |
| `web3d` | Mengubah map menjadi tampilan 3D untuk browser |
| `dokumentasi` | Dokumen Word dan gambar map |
| `riset` | Data OpenStreetMap, foto rujukan, dan gambar pratinjau |
| `terbit` | Ikon, gambar utama, dan teks halaman game |
| `lagu` | Berkas lagu Dang Lupa ko Komering |

Semuanya 40 skrip Luau, 4.900 baris.

## Membangun ulang setelah mengubah kode

Butuh Python 3 dan Roblox Studio.

1. Jalankan `python tools/pack.py`.
2. Buka `BendunganPerjaya-kode.rbxlx` di Roblox Studio.
3. Di Command Bar, jalankan:

   ```lua
   require(game.ServerStorage.PerjayaBuilder)()
   ```

4. Simpan sebagai `BendunganPerjaya.rbxlx`.

## Membangun tampilan 3D

Butuh Python 3 dengan NumPy, dan Node.js 22 atau lebih baru.

```sh
cd web3d
npm install
mkdir -p hasil
sh bangun.sh hasil
```

`ekspor_part.py` membaca posisi, ukuran, dan warna setiap part dari `BendunganPerjaya.rbxlx`. `ekspor_medan.mjs` menghitung ulang bentuk tanah dan air dari rumus yang sama dengan `Shape.luau`. Hasilnya `dunia.gz` sekitar 170 KB dan `cerita.js`, yang digambar dengan three.js.

## Status

- Sudah: dibangun dan diuji Play di Roblox Studio tanpa error. Kendaraan, memancing, pesan makanan, dan 19 titik Jelajah berjalan. Tampilan HP dicek lewat simulator Studio.
- Belum: dicoba di HP sungguhan dan dimainkan banyak orang sekaligus.

## Tulisan tentang map ini

- Sejarah Bendung Perjaya: [Blogspot](https://bagaskaraamuktipalapa.blogspot.com/2026/12/sejarah-bendung-perjaya-map-roblox.html), [Medium](https://medium.com/@karabagas580/bendung-perjaya-cerita-di-balik-irigasi-komering-dan-map-roblox-nya-4bca56c66636), [Telegraph](https://telegra.ph/Bendung-Perjaya-OKU-Timur-sejarah-cara-kerja-dan-map-Roblox-nya-12-26)
- Cara membuat map: [WordPress](https://bagaskaraamuktipalapa.wordpress.com/2026/12/26/cara-membuat-map-roblox-bendungan-perjaya/), [Substack](https://bagaskaraamuktipalapa.substack.com/p/membangun-bendung-perjaya-di-roblox), [Rentry](https://rentry.co/bagaskara-bendungan-perjaya)
- Tangkapan layar semua halaman ada di `terbit/Daftar-Publikasi-Bendungan-Perjaya.docx`.

## Sumber

1. Disnakertrans Sumatera Selatan, [Database Ketransmigrasian 2023](https://static2.sumselgo.id/disnaker/document/2025/8ec478e209d80a2c7108bdf5841b3479603875.pdf)
2. JICA, [Komering Irrigation Project (2)](https://www.jica.go.jp/english/our_work/evaluation/oda_loan/post/2004/pdf/2-15_full.pdf)
3. JICA, [laporan evaluasi Oktober 2002](https://www.jica.go.jp/english/activities/evaluation/oda_loan/post/2002/n_files/051_full.pdf)
4. Metro TV News, [kontrak irigasi Waskita Karya di Sumsel](https://www.metrotvnews.com/read/b3JCpwVP-waskita-karya-kantongi-kontrak-baru-proyek-irigasi-rp31854-miliar-di-sumsel)

Data peta (c) kontributor [OpenStreetMap](https://www.openstreetmap.org/copyright), lisensi ODbL. File `riset/osm.json` ikut lisensi itu. Foto udara `riset/foto_wiki.jpg` dari Kementerian PUPR, [domain publik](https://commons.wikimedia.org/wiki/File:Bendungan_Perjaya.jpg). Letak toko dilihat dari Google Maps, dan nama Komering Mart karangan. Musik lain di dalam map berasal dari APM Music di pustaka Roblox, jadi di sini hanya ada nomor ID-nya. Dang Lupa ko Komering adalah lagu daerah Komering yang penciptanya tidak diketahui, dan berkas audionya dari repo [danglupakokomering](https://github.com/BagaskaraAP-Dev/danglupakokomering).

## Hak cipta

Copyright (C) 2026 Bagaskara Amukti Palapa.

Kodenya boleh dibaca dan dipelajari. Repo ini belum memakai lisensi terbuka, jadi minta izin dulu sebelum menyalin atau menerbitkan ulang map ini. Pertanyaan dan laporan bug bisa ditulis di [Issues](https://github.com/BagaskaraAP-Dev/Bendungan-Perjaya-Roblox-Luau/issues).

Map ini karya pribadi dan tidak ada hubungannya dengan pengelola bendung.

## In English

Bendungan Perjaya is a Roblox map of the Perjaya weir on the Komering River in South Sumatra, Indonesia, made by Bagaskara Amukti Palapa, an informatics student. This repo has all 40 Luau scripts, the complete place file, the documentation, and a three.js viewer that shows the same map in a browser at [mooncrust.my.id/bendungan-perjaya](https://mooncrust.my.id/bendungan-perjaya). All rights reserved.
