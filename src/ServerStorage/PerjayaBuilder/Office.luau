-- Copyright (C) 2026 Bagaskara Amukti Palapa
-- Kompleks kantor bendung di tepi timur: menara kontrol empat lantai beratap biru, gedung panjang, halaman, kolam, dan parkiran.

local Kit = require(script.Parent.Kit)
local Layout = require(script.Parent.Layout)
local Rail = require(script.Parent.Rail)

local V3 = Vector3.new
local CF = CFrame.new
local M = Enum.Material
local C = Kit.Color
local G = Layout.GROUND
local THIN = { CastShadow = false }

return function(root)
	local folder = Kit.folder(root, "KantorBendung")

	-- Menara kontrol: tiap lantai mundur sedikit, dengan lis biru dan jendela panjang. Puncaknya bisa dinaiki.
	local tower = Kit.model(folder, "MenaraKontrol")
	local pen = Kit.pen(tower, CF(296, G, -78) * CFrame.Angles(0, math.pi / 2, 0))
	local sizes = { { 30, 22 }, { 26, 19 }, { 21, 16 }, { 16, 13 } }
	pen.box("Pondasi", V3(34, 1, 27), V3(0, 0.5, 0), M.Concrete, C.Concrete)
	for i, size in sizes do
		local y = 1 + (i - 1) * 9
		pen.box("Lantai", V3(size[1], 8.4, size[2]), V3(0, y + 4.2, 0), M.Plaster, C.White)
		pen.box("Lis", V3(size[1] + 3, 0.7, size[2] + 3), V3(0, y + 8.7, 0), M.Metal, C.RoofBlue)
		for _, s in { -1, 1 } do
			pen.window(V3(size[1] - 4, 3.2, 0.2), V3(0, y + 5, s * (size[2] / 2 + 0.05)))
			pen.window(V3(0.2, 3.2, size[2] - 5), V3(s * (size[1] / 2 + 0.05), y + 5, 0), true)
			for k = -2, 2 do
				pen.box("Kusen", V3(0.3, 3.2, 0.3), V3(k * (size[1] - 4) / 5, y + 5, s * (size[2] / 2 + 0.1)), M.Metal, C.White, THIN)
			end
		end
	end
	pen.box("Pintu", V3(5, 6.6, 0.3), V3(0, 4.4, -11.2), M.Glass, C.Glass, { Transparency = 0.3, CastShadow = false })
	local name = pen.box("PapanNama", V3(18, 2, 0.4), V3(0, 9.6, -12.8), M.SmoothPlastic, C.RoofBlue, THIN)
	Kit.write(name, Enum.NormalId.Front, { { "KANTOR BENDUNG PERJAYA", 1 } }, { Reach = 200 })
	local top = 1 + 4 * 9
	for _, s in { -1, 1 } do
		pen.box("PagarAtap", V3(19, 0.25, 0.25), V3(0, top + 3.4, s * 7.8), M.Metal, C.Blue, THIN)
		pen.box("PagarAtap", V3(0.25, 0.25, 15.6), V3(s * 9.4, top + 3.4, 0), M.Metal, C.Blue, THIN)
		pen.box("PagarKaca", V3(19, 3.2, 0.2), V3(0, top + 1.7, s * 7.8), M.Glass, C.Glass, { Transparency = 0.7, CastShadow = false })
		if s == 1 then
			pen.box("PagarKaca", V3(0.2, 3.2, 15.6), V3(s * 9.4, top + 1.7, 0), M.Glass, C.Glass, { Transparency = 0.7, CastShadow = false })
		else
			for _, z in { -1, 1 } do
				pen.box("PagarKaca", V3(0.2, 3.2, 6.2), V3(s * 9.4, top + 1.7, z * 4.7), M.Glass, C.Glass, { Transparency = 0.7, CastShadow = false })
			end
		end
	end
	-- Tangga besi melingkari sisi menara
	local flights = { { 0, 1 }, { 1, -1 }, { 2, 1 }, { 3, -1 } }
	for _, flight in flights do
		local level, way = flight[1], flight[2]
		local y0 = 0.6 + level * 9 + (level > 0 and 0.4 or 0)
		local x = -19.6
		for i = 1, 11 do
			pen.box("Anak", V3(4.4, 0.35, 1.2), V3(x, y0 + i * 9 / 11 - 0.2, way * (-6 + i * 1.05)), M.Metal, C.Tin, THIN)
		end
		pen.box("Bordes", V3(5, 0.4, 4), V3(x, y0 + 9 - 0.2, way * 7.6), M.Metal, C.Tin, THIN)
		pen.beam("PeganganTangga", V3(x - 2.4, y0 + 3.4, way * -5.6), V3(x - 2.4, y0 + 12, way * 6), 0.2, 0.2, M.Metal, C.Blue, THIN)
		pen.box("PeganganBordes", V3(5, 0.2, 0.2), V3(x, y0 + 12, way * 9.4), M.Metal, C.Blue, THIN)
		pen.box("DindingBordes", V3(5, 3.2, 0.3), V3(x, y0 + 10.6, way * 9.6), M.SmoothPlastic, C.White, { Transparency = 1, CastShadow = false })
		pen.box("DindingTangga", V3(0.3, 12, 19), V3(x - 2.6, y0 + 6, 0), M.SmoothPlastic, C.White, { Transparency = 1, CastShadow = false })
	end
	-- Titian dari bordes terakhir ke puncak
	pen.box("Titian", V3(12, 0.4, 3.4), V3(-14.4, top + 0.1, 0), M.Metal, C.Tin, THIN)
	pen.box("TitianBordes", V3(5, 0.4, 9), V3(-19.6, top + 0.1, -4.4), M.Metal, C.Tin, THIN)
	for _, z in { -7.4, 7.4 } do
		pen.rod("TiangTangga", V3(-21.6, 0, z), V3(-21.6, top + 3, z), 0.5, M.Metal, C.Steel)
	end
	pen.lamp(V3(0, top + 5, 0), 1, 30, 1.2)
	pen.rod("Antena", V3(0, top, 0), V3(0, top + 12, 0), 0.3, M.Metal, C.Red, THIN)
	pen.lamp(V3(0, 8.6, -12.4), 0.7, 24, 1)

	-- Halaman beton dan gedung panjang
	Kit.box(folder, "Halaman", V3(118, 0.4, 116), V3(258, G + 0.02, -152), M.Concrete, C.Concrete, THIN)
	local hall = Kit.pen(Kit.model(folder, "GedungPeralatan"), CF(250, G, -196))
	hall.box("Dinding", V3(52, 9, 16), V3(0, 4.7, 0), M.Plaster, C.Cream)
	hall.box("Lis", V3(52.2, 1.4, 16.2), V3(0, 1, 0), M.Plaster, C.Blue, THIN)
	for i = -2, 2 do
		hall.window(V3(6, 3, 0.2), V3(i * 10, 5.4, 8.05), i % 2 ~= 0)
	end
	hall.box("Pintu", V3(7, 7, 0.3), V3(-20, 3.7, 8.1), M.Metal, C.Tin, THIN)
	Kit.gable({ box = hall.box }, 56, 22, 9.2, 4, 0.5, M.Metal, C.RoofBlue)

	-- Kolam hias di tengah halaman
	local pond = Kit.pen(Kit.model(folder, "Kolam"), CF(246, G, -140))
	pond.box("Bibir", V3(26, 1.4, 18), V3(0, 0.7, 0), M.Marble, C.White)
	pond.box("Air", V3(24, 0.3, 16), V3(0, 1.36, 0), M.Glass, Color3.fromRGB(86, 132, 126), { Transparency = 0.2, Reflectance = 0.15, CastShadow = false })
	pond.rod("Tugu", V3(0, 1.4, 0), V3(0, 5.4, 0), 1.4, M.Marble, C.White)
	pond.ball("Bola", 2.6, V3(0, 6.4, 0), M.Marble, C.RoofBlue)

	-- Tiang bendera
	local flag = Kit.pen(Kit.model(folder, "TiangBendera"), CF(280, G, -132))
	flag.box("Alas", V3(6, 1, 6), V3(0, 0.5, 0), M.Marble, C.White, THIN)
	flag.rod("Tiang", V3(0, 1, 0), V3(0, 30, 0), 0.35, M.Metal, C.White)
	flag.box("Merah", V3(0.1, 1.9, 5.6), V3(0, 28.6, 3), M.Fabric, Color3.fromRGB(206, 34, 38), THIN)
	flag.box("Putih", V3(0.1, 1.9, 5.6), V3(0, 26.7, 3), M.Fabric, C.White, THIN)

	-- Parkiran beratap
	local port = Kit.pen(Kit.model(folder, "Parkiran"), CF(212, G, -150) * CFrame.Angles(0, math.pi / 2, 0))
	for _, x in { -17, -6, 6, 17 } do
		port.box("Tiang", V3(0.6, 7.6, 0.6), V3(x, 3.8, 4), M.Metal, C.White, THIN)
		port.beam("Lengan", V3(x, 7.4, 4), V3(x, 8.4, -5), 0.4, 0.4, M.Metal, C.White, THIN)
	end
	port.box("Atap", V3(38, 0.3, 12), CF(0, 8.2, -0.6) * CFrame.Angles(0.1, 0, 0), M.Metal, C.Blue)
	port.lamp(V3(0, 7.4, 0), 0.7, 26, 1)

	-- Pagar depan di sepanjang jalan
	Rail.fence(folder, V3(200, G, -34), V3(258, G, -36), { Height = 4 })
	Rail.pipe(folder, V3(200, G, -34), V3(200, G, -208), { Post = C.Post })
	local gate = Kit.pen(Kit.model(folder, "Gapura"), CF(282, G, -34) * CFrame.Angles(0, 0.35, 0))
	for _, x in { -9, 9 } do
		gate.box("Tiang", V3(2, 11, 2), V3(x, 5.5, 0), M.Plaster, C.Kerb)
		gate.box("Topi", V3(2.6, 0.7, 2.6), V3(x, 11.2, 0), M.Concrete, C.Blue, THIN)
	end
	local arch = gate.box("Palang", V3(20, 2.4, 1), V3(0, 12.4, 0), M.SmoothPlastic, C.RoofBlue)
	for _, face in { Enum.NormalId.Front, Enum.NormalId.Back } do
		Kit.write(arch, face, { { "SELAMAT DATANG", 0.8, C.Gold }, { "Bendungan Perjaya - OKU Timur", 0.8 } }, { Reach = 240 })
	end
end
