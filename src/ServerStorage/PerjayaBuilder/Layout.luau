-- Copyright (C) 2026 Bagaskara Amukti Palapa
-- Tata letak Bendung Perjaya. Semua titik di tabel Metres diukur dari peta asli, dalam meter:
-- X ke timur, Y ke selatan, dihitung dari 4.3047 LS 104.3825 BT.
-- Sumber: OpenStreetMap (ODbL, (c) kontributor OpenStreetMap), dicocokkan dengan citra satelit Desember 2026.
-- Jarak antar tempat memakai skala SCALE, sedangkan bangunannya memakai ukuran manusia supaya nyaman dimasuki.

local Layout = {}

Layout.SCALE = 1.6 -- stud per meter
Layout.ORIGIN = Vector2.new(-165, 36) -- tengah bendung, dalam meter

-- Tinggi dalam stud
Layout.GROUND = 12
Layout.DECK = 14 -- jalan di atas bendung
Layout.HULU = 6 -- muka air tenang di selatan bendung
Layout.HILIR = -8 -- muka air berbatu di utara bendung
Layout.CANAL = 5 -- muka air bak pengendap dan saluran irigasi

-- Batas medan
Layout.MIN = Vector2.new(-568, -760)
Layout.MAX = Vector2.new(1032, 600)

function Layout.at(east, south)
	return Vector2.new((east - Layout.ORIGIN.X) * Layout.SCALE, (south - Layout.ORIGIN.Y) * Layout.SCALE)
end

local function line(points)
	local out = {}
	for i, point in points do
		out[i] = Layout.at(point[1], point[2])
	end
	return out
end

Layout.Metres = {
	-- Jalan Martapura - Belitang di sisi barat, lewat kampung
	JalanRaya = { { -515, -300 }, { -460, -262 }, { -415, -228 }, { -388, -190 }, { -376, -140 }, { -372, -90 }, { -374, -30 }, { -379, 40 }, { -384, 95 }, { -388, 140 }, { -404, 178 }, { -432, 206 }, { -480, 230 }, { -515, 246 } },
	-- Jalan Inspeksi Irigasi Upper Komering: melewati bendung, memutari kantor, lalu mengikuti saluran
	JalanBarat = { { -376, 28.8 }, { -340, 27.6 }, { -300, 26.3 }, { -272, 26.3 } },
	JalanTimur = { { -57, 26.3 }, { -20, 26.3 }, { 6, 25 }, { 26, 14 }, { 37, -6 }, { 40, -40 }, { 43, -95 }, { 52, -125 }, { 62, -150 }, { 65, -200 }, { 66, -250 }, { 76, -285 }, { 100, -314 }, { 140, -326 }, { 220, -334 }, { 330, -345 }, { 480, -360 } },
	-- Jalan ke kompleks perumahan bendung
	JalanKompleks = { { -44, 30 }, { -43, 70 }, { -41, 118 }, { -22, 136 }, { 4, 152 }, { 20, 176 }, { 23, 220 }, { 27, 300 }, { 60, 318 }, { 105, 332 }, { 160, 372 } },
	-- Jalan kecil di antara bak pengendap, dilewati pejalan kaki dan motor
	JalanBakSelatan = { { 26, 14 }, { 60, 8 }, { 120, 10 }, { 200, 14 }, { 300, 20 } },
	JalanBakUtara = { { 62, -156 }, { 120, -156 }, { 200, -156 }, { 318, -156 }, { 334, -120 }, { 400, -84 }, { 470, -40 } },
	Kebun = { { 300, 20 }, { 336, 80 }, { 326, 120 }, { 300, 134 }, { 180, 140 }, { 100, 134 }, { -10, 128 } },
}

Layout.Road = {}
for name, points in Layout.Metres do
	Layout.Road[name] = line(points)
end

-- Sungai Komering dari hulu (selatan) ke hilir (utara): Z, tengah X, setengah lebar
Layout.River = {
	{ 640, -236, 132 }, { 540, -150, 134 }, { 440, -86, 140 }, { 330, -40, 150 }, { 220, -8, 162 }, { 130, 2, 172 },
	{ 40, 0, 174 }, { 0, 0, 174 }, { -120, 0, 174 }, { -240, 0, 172 }, { -360, -4, 168 }, { -500, -22, 164 }, { -640, -46, 160 }, { -800, -84, 158 },
}

-- Bendung: tujuh bukaan utama di barat, tiga pintu pembilas di timur, dipisah tembok pembagi
Layout.Weir = {
	West = -174, East = 174, Split = 82, Main = 7, Flush = 3,
	Gate = 4, -- Z garis pintu
	Road = { -31, -5 }, -- Z jembatan di atas bendung, di sisi hilir
	Walk = -25.5, -- batas trotoar di utara dan aspal di selatan
	Rocks = -96, -- Z deretan batu peredam di hilir
}

-- Pengambilan: lima pintu di tepi timur hulu, masing-masing ke satu saluran
Layout.Intake = { X = 184, Back = 204, First = 46, Pitch = 17, Count = 5, Width = 11 }

-- Lima bak pengendap (desilting basin)
Layout.Basin = { First = 395, Pitch = 80, Count = 5, Half = 34, Neck = 6, South = -34, WideSouth = -78, Gate = -171, WideNorth = -214, North = -254, Bridge = -307, Turn = -470 }

-- Saluran induk ke persawahan
Layout.Canal = { Half = 17, Points = { Vector2.new(452, -548), Vector2.new(560, -552), Vector2.new(720, -566), Vector2.new(880, -582), Vector2.new(1040, -598) } }

-- Titik kecil saluran bilas yang membuang endapan kembali ke sungai
Layout.Flush = { Vector2.new(352, -176), Vector2.new(300, -262), Vector2.new(220, -262), Vector2.new(150, -262) }

function Layout.basinX(index)
	return Layout.Basin.First + (index - 1) * Layout.Basin.Pitch
end

function Layout.intakeZ(index)
	return Layout.Intake.First + (index - 1) * Layout.Intake.Pitch
end

-- Garis tengah saluran ke bak nomor index: lurus dari pintu, membelok seperempat lingkaran, lalu lurus ke utara
function Layout.feed(index)
	local x, z = Layout.basinX(index), Layout.intakeZ(index)
	local radius = z - Layout.Basin.South
	local points = { Vector2.new(Layout.Intake.X - 14, z), Vector2.new(x - radius, z) }
	for step = 1, 8 do
		local a = step / 8 * math.pi / 2
		table.insert(points, Vector2.new(x - radius + math.sin(a) * radius, z - radius + math.cos(a) * radius))
	end
	return points
end

-- Setelah bak, saluran menyempit lalu bergabung ke saluran induk
function Layout.outlet(index)
	local x = Layout.basinX(index)
	local turn = Layout.Basin.Turn
	local points = { Vector2.new(x, Layout.Basin.North), Vector2.new(x, turn) }
	for step = 1, 6 do
		local a = step / 6 * math.pi / 2
		table.insert(points, Vector2.new(x + 62 - math.cos(a) * 62, turn - math.sin(a) * 84))
	end
	return points
end

-- Setengah lebar bak di ketinggian Z tertentu
function Layout.basinHalf(z)
	local b = Layout.Basin
	if z > b.South or z < b.North then
		return b.Neck
	elseif z > b.WideSouth then
		return b.Neck + (b.Half - b.Neck) * (b.South - z) / (b.South - b.WideSouth)
	elseif z < b.WideNorth then
		return b.Neck + (b.Half - b.Neck) * (z - b.North) / (b.WideNorth - b.North)
	end
	return b.Half
end

function Layout.river(z)
	local list = Layout.River
	for i = 1, #list - 1 do
		local a, b = list[i], list[i + 1]
		if z <= a[1] and z >= b[1] then
			local t = (a[1] - z) / (a[1] - b[1])
			t = t * t * (3 - 2 * t)
			return a[2] + (b[2] - a[2]) * t, a[3] + (b[3] - a[3]) * t
		end
	end
	local edge = z > list[1][1] and list[1] or list[#list]
	return edge[2], edge[3]
end

-- Petak sawah: pojok barat laut, jumlah kolom dan baris, ukuran petak
Layout.Fields = {
	{ Name = "Utara", X = 196, Z = -704, Columns = 4, Rows = 6, Width = 52, Depth = 44 },
	{ Name = "Timur", X = 800, Z = -500, Columns = 4, Rows = 7, Width = 52, Depth = 46 },
}

return Layout
