Oleh [Bagaskara Amukti Palapa](https://mooncrust.my.id/bagaskara) ([mooncrust.my.id](https://mooncrust.my.id))

Bendung Perjaya ada di kabupaten saya, OKU Timur. Bendung aslinya melintang 215,5 meter di Sungai Komering dan mengairi sawah di Sumatera Selatan dan Lampung. Saya membangunnya lagi di Roblox dengan 40 skrip Luau, lalu mengubah file map yang sama menjadi tampilan 3D yang jalan di browser.

![Bendung Perjaya di map Roblox, dengan jembatan dan rumah pintu air](https://raw.githubusercontent.com/BagaskaraAP-Dev/Bendungan-Perjaya-Roblox-Luau/main/terbit/gambar-utama-1920x1080.jpg)

Map-nya bisa dimainkan gratis di [Roblox: Bendungan Perjaya | OKU Timur](https://www.roblox.com/games/123932692328115), untuk umur 16 tahun ke atas. Versi browsernya ada di [mooncrust.my.id/bendungan-perjaya](https://mooncrust.my.id/bendungan-perjaya).

## Mulai dari peta asli

Letak sungai, jalan, saluran, dan bak pengendap saya ambil dari OpenStreetMap, lalu saya cocokkan dengan citra satelit. Semua titiknya disimpan dalam meter di satu file, `Layout.luau`, dengan skala 1,6 stud per meter. Kalau letak jalan salah, cukup satu angka yang diganti dan seluruh dunia dibangun ulang.

Bangunannya tidak ikut skala itu. Pintu, bangku, dan tangga memakai ukuran avatar supaya nyaman dimasuki. Jembatannya juga saya lebarkan supaya dua motor bisa berpapasan.

![Foto udara Kementerian PUPR dan bak pengendap Bendung Perjaya](https://raw.githubusercontent.com/BagaskaraAP-Dev/Bendungan-Perjaya-Roblox-Luau/main/riset/foto_wiki.jpg)

*Foto udara Kementerian PUPR, domain publik, lewat [Wikimedia Commons](https://commons.wikimedia.org/wiki/File:Bendungan_Perjaya.jpg).*

![Map Bendungan Perjaya dari sudut yang hampir sama](https://raw.githubusercontent.com/BagaskaraAP-Dev/Bendungan-Perjaya-Roblox-Luau/main/dokumentasi/gambar/13-udara-3d.jpg)

## Tanahnya dari rumus

Tinggi tanah, bahan, dan muka air dihitung dari koordinat, tanpa dipahat dengan tangan. Rumus itu saya pisah ke file sendiri, `Shape.luau`. Muka air di hulu ada di 6 stud dan di hilir di minus 8 stud, jadi air terjunnya setinggi 14 stud.

Seluruh map memakai 5.938 part tanpa Union. Rumah warganya hanya 12, dan jumlah part-nya saya tahan supaya tetap ringan di ponsel.

## Isinya 19 tempat

![Simpang kampung dengan masjid dan warung di map Bendungan Perjaya](https://raw.githubusercontent.com/BagaskaraAP-Dev/Bendungan-Perjaya-Roblox-Luau/main/dokumentasi/gambar/07-simpang-kampung.jpg)

- Bendungnya: jembatan, rumah katrol, lima pintu pengambilan, bak pengendap, kantor, dan menara kontrol yang bisa dinaiki
- Kampungnya: rumah panggung, masjid, warung, pos ronda, halte, Toko Buah, dan Komering Mart
- Alamnya: sawah, kebun sawit, dermaga sampan, dan tepi batu di hilir
- Taman Jerami, dengan durian, gajah, dan burung raksasa dari jerami

Ikannya empat jenis: Seluang, Baung, Jelawat, dan Patin. Peluangnya berbeda di hulu, hilir, dan saluran irigasi. Patin tidak ada di irigasi, jadi untuk mendapatkannya kamu harus memancing di sungai. Lagu pertamanya Dang Lupa ko Komering, lagu daerah Komering. Komering Mart dan toko lainnya karangan.

## Memindahkan map ke browser

File map Roblox berformat `.rbxlx`, isinya teks XML. File saya 26 MB. Sebuah skrip Python membaca posisi, ukuran, dan warna tiap part dari sana, lalu menyimpannya 36 byte per part. Bentuk tanahnya dihitung ulang di JavaScript dengan rumus yang sama seperti `Shape.luau`, termasuk fungsi noise bawaan Luau.

![Halaman cerita 3D Bendung Perjaya di mooncrust.my.id](https://raw.githubusercontent.com/BagaskaraAP-Dev/Bendungan-Perjaya-Roblox-Luau/main/dokumentasi/gambar/14-cerita-3d.jpg)

Hasilnya satu file 169 KB. three.js menggambarnya di halaman web, dan part yang bentuknya sama digambar sekali jalan. Di laptop saya halamannya berjalan di atas 100 FPS.

Halaman itu bercerita dari 1937 sampai sekarang sambil kameranya berjalan. Ada juga tombol untuk memutar 3D-nya sendiri, dengan pilihan 13 tempat dan 4 waktu. Kalau peramban tidak mendukung 3D, yang muncul gambar diam dan ceritanya tetap bisa dibaca.

## Yang belum beres

- Map dan halamannya belum saya coba di ponsel sungguhan. Yang sudah baru simulator Roblox Studio dan Chrome dengan ukuran layar ponsel.
- Belum pernah dimainkan satu server penuh.
- Jarak antar tempat saya padatkan, jadi map ini tidak bisa dipakai sebagai peta ukur.

## Kodenya terbuka

Semua kode Luau, file map, data peta, dan kode tampilan 3D ada di [GitHub: Bendungan-Perjaya-Roblox-Luau](https://github.com/BagaskaraAP-Dev/Bendungan-Perjaya-Roblox-Luau). Boleh dibaca dan dipelajari. Kalau mau menyalin atau menerbitkan ulang, minta izin dulu.

Sejarah bendungnya, lengkap dengan sumber, saya tulis terpisah di [mooncrust.my.id/bendungan-perjaya](https://mooncrust.my.id/bendungan-perjaya).

Saya Bagaskara Amukti Palapa, mahasiswa semester 1 Teknik Informatika Universitas Bina Darma asal OKU Timur. Map Roblox saya yang lain, [Pelabuhan Teduh](https://mooncrust.my.id/pelabuhan-teduh), punya 55 tempat di tepi pantai. Karya lainnya ada di [mooncrust.my.id](https://mooncrust.my.id/bagaskara).

Data peta (c) kontributor OpenStreetMap, lisensi ODbL.
