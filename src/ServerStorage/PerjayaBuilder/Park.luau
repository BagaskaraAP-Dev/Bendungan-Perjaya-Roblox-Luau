-- Copyright (C) 2026 Bagaskara Amukti Palapa
-- Taman Bendung di tepi barat: tembok nama, lingkaran paving, gazebo, bangku menghadap sungai, dan dermaga sampan.

local Kit = require(script.Parent.Kit)
local Layout = require(script.Parent.Layout)
local Rail = require(script.Parent.Rail)

local V3 = Vector3.new
local CF = CFrame.new
local M = Enum.Material
local C = Kit.Color
local G = Layout.GROUND
local rgb = Color3.fromRGB
local THIN = { CastShadow = false }

local function bench(parent, at)
	local pen = Kit.pen(Kit.model(parent, "Bangku"), at)
	pen.box("Dudukan", V3(6, 0.35, 1.7), V3(0, 1.8, 0), M.WoodPlanks, C.WoodPale, THIN)
	pen.box("Sandaran", V3(6, 1.5, 0.25), CF(0, 2.9, 0.9) * CFrame.Angles(0.14, 0, 0), M.WoodPlanks, C.WoodPale, THIN)
	for _, x in { -2.4, 2.4 } do
		pen.box("Kaki", V3(0.5, 1.8, 1.7), V3(x, 0.9, 0), M.Concrete, C.Concrete, THIN)
		pen.seat(CF(x * 0.62, 1.84, -0.1))
	end
end

local function gazebo(parent, at, wide)
	local pen = Kit.pen(Kit.model(parent, "Gazebo"), at)
	local w = wide or 13
	pen.box("Alas", V3(w + 1.4, 0.7, w + 1.4), V3(0, 0.35, 0), M.Concrete, C.Concrete)
	pen.box("Lantai", V3(w, 0.3, w), V3(0, 0.8, 0), M.WoodPlanks, C.WoodPale)
	for _, x in { -1, 1 } do
		for _, z in { -1, 1 } do
			pen.box("Tiang", V3(0.8, 8.6, 0.8), V3(x * (w / 2 - 0.7), 5, z * (w / 2 - 0.7)), M.Wood, C.WoodDark)
		end
	end
	Kit.hip({ wedge = pen.wedge, corner = pen.corner, box = pen.box }, w + 4, w + 4, 9.2, 4.4, 1.6, M.Slate, C.Tile)
	-- Bangku keliling di tiga sisi
	for i = 0, 2 do
		local turn = CFrame.Angles(0, i * math.pi / 2, 0)
		pen.box("Bangku", V3(w - 3, 0.35, 1.7), turn * CF(0, 2.4, w / 2 - 1.5), M.WoodPlanks, C.Wood, THIN)
		pen.box("Sandaran", V3(w - 3, 1.7, 0.2), turn * CF(0, 3.6, w / 2 - 0.7), M.WoodPlanks, C.Wood, THIN)
		for _, x in { -2.6, 2.6 } do
			pen.seat(turn * CF(x, 2.45, w / 2 - 1.6))
		end
	end
	pen.lamp(V3(0, 8.6, 0), 0.8, 24, 1.1)
end

local function gardenLamp(parent, x, z)
	local pen = Kit.pen(Kit.model(parent, "LampuTaman"), CF(x, G, z))
	pen.rod("Tiang", V3(0, 0, 0), V3(0, 6.4, 0), 0.34, M.Metal, C.Steel, THIN)
	pen.box("Topi", V3(1.3, 0.25, 1.3), V3(0, 7.4, 0), M.Metal, C.Steel, THIN)
	pen.lamp(V3(0, 6.9, 0), 0.9, 22, 0.9)
end

return function(root)
	local folder = Kit.folder(root, "TamanBendung")

	-- Tembok nama, menghadap ke barat seperti aslinya, dengan bendung sebagai latar
	local sign = Kit.model(folder, "TembokNama")
	local pen = Kit.pen(sign, CF(-226, G, 66) * CFrame.Angles(0, math.pi / 2, 0))
	for i = 0, 2 do
		pen.box("Undak", V3(34 - i * 2, 0.7, 7 - i * 1.6), V3(0, 0.35 + i * 0.7, 0), M.CeramicTiles, i % 2 == 0 and rgb(52, 48, 50) or rgb(70, 64, 64))
	end
	local wall = pen.box("Tembok", V3(29, 6.4, 1.6), V3(0, 5.2, 0), M.Granite, rgb(40, 38, 42))
	pen.box("Bingkai", V3(30, 0.6, 2), V3(0, 8.6, 0), M.Marble, C.White, THIN)
	for _, x in { -14.8, 14.8 } do
		pen.box("Bingkai", V3(0.8, 6.8, 2), V3(x, 5.4, 0), M.Marble, C.White, THIN)
	end
	for _, face in { Enum.NormalId.Front, Enum.NormalId.Back } do
		Kit.write(wall, face, { { "SUNGAI KOMERING", 0.8, rgb(246, 206, 74) }, { "BENDUNG PERJAYA", 1.5, rgb(236, 74, 56) }, { "Martapura, OKU Timur", 0.6 } }, { Pixels = 30, Reach = 260, Glow = true })
	end

	-- Paving setengah lingkaran di depan tembok nama, dan jalan setapak
	local paving = rgb(178, 160, 146)
	local disc = Kit.box(folder, "Paving", V3(0.5, 46, 46), CF(-250, G - 0.05, 66) * CFrame.Angles(0, 0, math.pi / 2), M.Pavement, paving, THIN)
	disc.Shape = Enum.PartType.Cylinder
	for _, item in { { -250, 20, 6, 60, 0.02 }, { -250, 112, 6, 60, 0.02 }, { -288, 66, 46, 6, 0.04 }, { -206, 96, 40, 6, 0.04 }, { -188, 74, 6, 122, 0.06 }, { -206, 36, 40, 6, 0.04 } } do
		Kit.box(folder, "Setapak", V3(item[3], 0.4, item[4]), V3(item[1], G + item[5], item[2]), M.Pavement, paving, THIN)
	end

	-- Tembok rendah kuning dan pagar biru melengkung di dekat bendung
	local before
	for i = 0, 6 do
		local a = math.rad(-90 + i * 15)
		local p = V3(-214 + math.cos(a) * 32, G, 46 + math.sin(a) * 32)
		if before then
			Rail.pipe(folder, before, p, { Gap = 9 })
		end
		before = p
	end

	for _, z in { 20, 44, 100, 118 } do
		bench(folder, CF(-183, G, z) * CFrame.Angles(0, -math.pi / 2, 0))
	end
	bench(folder, CF(-262, G, 88) * CFrame.Angles(0, -math.pi / 2, 0))
	bench(folder, CF(-262, G, 44) * CFrame.Angles(0, -math.pi / 2, 0))
	gazebo(folder, CF(-262, G, 124) * CFrame.Angles(0, -math.pi / 2, 0))
	gazebo(folder, CF(-278, G, 20) * CFrame.Angles(0, -math.pi / 2, 0), 11)
	for _, spot in { { -240, 42 }, { -240, 90 }, { -194, 30 }, { -194, 62 }, { -194, 110 }, { -270, 66 }, { -246, 140 } } do
		gardenLamp(folder, spot[1], spot[2])
	end

	-- Papan informasi
	local info = Kit.pen(Kit.model(folder, "PapanInfo"), CF(-232, G, 100) * CFrame.Angles(0, math.pi / 2 + 0.4, 0))
	for _, x in { -3.4, 3.4 } do
		info.box("Tiang", V3(0.4, 6.4, 0.4), V3(x, 3.2, 0), M.Metal, C.Steel, THIN)
	end
	local board = info.box("Papan", V3(8, 4.4, 0.3), V3(0, 4.6, 0), M.SmoothPlastic, C.RoofBlue)
	Kit.write(board, Enum.NormalId.Front, {
		{ "Bendung Perjaya", 1.2, rgb(255, 226, 130) },
		{ "Dibangun mulai tahun 1991", 0.7 },
		{ "7 pintu utama, 3 pintu pembilas", 0.7 },
		{ "5 pintu ke Irigasi Komering", 0.7 },
	}, { Pixels = 50, Reach = 90 })

	-- Dermaga sampan di hulu
	local dock = Kit.model(folder, "DermagaSampan")
	local dz = 176
	local center, half = Layout.river(dz)
	local x0 = center - half
	Kit.box(dock, "Papan", V3(46, 0.6, 9), V3(x0 + 17, 8, dz), M.WoodPlanks, C.WoodPale)
	Kit.box(dock, "Turunan", V3(20, 0.6, 9), CF(x0 - 14, 10.1, dz) * CFrame.Angles(0, 0, -0.21), M.WoodPlanks, C.WoodPale)
	for i = 0, 4 do
		for _, s in { -1, 1 } do
			Kit.pole(dock, "Tiang", V3(x0 - 2 + i * 10, -10, dz + s * 4.7), 20, 0.9, M.Wood, C.WoodDark)
		end
	end
	Kit.lamp(dock, V3(x0 + 38, 11.4, dz - 4.7), 0.8, 24, 1)
	Kit.pole(dock, "TiangLampu", V3(x0 + 38, 8, dz - 4.7), 3.2, 0.3, M.Wood, C.WoodDark, THIN)

	-- Eceng gondok yang hanyut di tepi hulu
	local random = Random.new(5)
	local float = { CanCollide = false, CanQuery = false, CastShadow = false }
	for i = 1, 26 do
		local z = random:NextNumber(60, 420)
		local c, h = Layout.river(z)
		local side = i % 3 == 0 and 1 or -1
		local x = c + side * (h - random:NextNumber(22, 60))
		if math.abs(z - dz) > 26 then
			local size = random:NextNumber(6, 15)
			local pad = Kit.box(folder, "EcengGondok", V3(0.5, size, size * random:NextNumber(0.7, 1)), CF(x, Layout.HULU + 0.1, z) * CFrame.Angles(0, random:NextNumber(0, 6), math.pi / 2), M.Grass, i % 2 == 0 and C.Leaf or C.LeafDark, float)
			pad.Shape = Enum.PartType.Cylinder
		end
	end
end
