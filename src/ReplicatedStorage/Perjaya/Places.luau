-- Copyright (C) 2026 Bagaskara Amukti Palapa
-- Tempat di menu Jelajah. At = titik berdiri (Y permukaan lantai), Look = arah hadap dalam derajat:
-- 0 utara, 90 barat, 180 selatan, 270 timur. Radius dipakai untuk nama tempat di pojok layar.

local V3 = Vector3.new

return {
	{ Name = "Taman Bendung", Note = "Papan nama, gazebo, dan bangku", At = V3(-258, 12.3, 66), Look = 270, Radius = 78 },
	{ Name = "Jembatan Bendung", Note = "Berdiri tepat di atas air terjunnya", At = V3(-46, 14.6, -28), Look = 0, Radius = 60 },
	{ Name = "Rumah Katrol", Note = "Lihat mesin pengangkat pintu air", At = V3(106, 14, 3), Look = 90, Radius = 46 },
	{ Name = "Pintu Pengambilan", Note = "Lima pintu air ke irigasi", At = V3(196, 12.1, 80), Look = 90, Radius = 56 },
	{ Name = "Bak Pengendap", Note = "Titian panjang di atas lima bak pasir", At = V3(395, 12.7, -171.6), Look = 270, Radius = 120 },
	{ Name = "Taman Jerami", Note = "Durian, gajah, dan burung raksasa", At = V3(435, 12.2, -300), Look = 0, Radius = 130 },
	{ Name = "Menara Kontrol", Note = "Seluruh bendung dari puncak", At = V3(296, 49.2, -72), Look = 90, Radius = 40 },
	{ Name = "Kantor Bendung", Note = "Halaman, kolam, dan parkiran", At = V3(262, 12.3, -112), Look = 0, Radius = 70 },
	{ Name = "Dermaga Sampan", Note = "Ambil sampan dan mancing di hulu", At = V3(-164, 8.4, 176), Look = 270, Radius = 40 },
	{ Name = "Tepi Batu Hilir", Note = "Undakan turun ke air berbatu", At = V3(-172, 12.7, -160), Look = 270, Radius = 50 },
	{ Name = "Kampung Perjaya", Note = "Rumah panggung di pinggir jalan", At = V3(-346, 12.2, -330), Look = 0, Radius = 210 },
	{ Name = "Warung Sore", Note = "Kopi hitam, es teh, dan pempek", At = V3(-328, 12.2, 34), Look = 270, Radius = 26 },
	{ Name = "Masjid Kampung", Note = "Menara putih di simpang jalan bendung", At = V3(-304, 12.2, -56), Look = 270, Radius = 34 },
	{ Name = "Komering Mart", Note = "Minimarket di utara masjid", At = V3(-314, 12.3, -238), Look = 270, Radius = 30 },
	{ Name = "Toko Buah", Note = "Duku Komering di dekat simpang", At = V3(-348, 12.2, -16), Look = 90, Radius = 22 },
	{ Name = "Halte Perjaya", Note = "Bangku teduh di Jalan Martapura", At = V3(-326, 12.2, -122), Look = 270, Radius = 20 },
	{ Name = "Pos Ronda", Note = "Pukul kentongannya", At = V3(-328, 12.2, 164), Look = 270, Radius = 26 },
	{ Name = "Sawah dan Saluran", Note = "Bersepeda di pematang sawah", At = V3(790, 12.2, -318), Look = 270, Radius = 190 },
	{ Name = "Kebun Sawit", Note = "Jalan tanah ke perumahan bendung", At = V3(286, 12.2, 168), Look = 270, Radius = 110 },
}
