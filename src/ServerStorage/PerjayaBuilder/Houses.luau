-- Copyright (C) 2026 Bagaskara Amukti Palapa
-- Enam tipe rumah khas pinggir jalan OKU Timur. Muka rumah menghadap -Z, titik nol di tanah di tengah rumah.
-- Bentuknya tipe umum, bukan tiruan rumah warga tertentu.

local Kit = require(script.Parent.Kit)

local V3 = Vector3.new
local CF = CFrame.new
local M = Enum.Material
local C = Kit.Color
local rgb = Color3.fromRGB
local THIN = { CastShadow = false }

local Houses = {}

local function door(pen, at, color)
	pen.box("Door", V3(3.2, 6.4, 0.3), at, M.Wood, color or C.WoodDark, THIN)
	pen.box("DoorFrame", V3(3.8, 0.3, 0.4), at * CF(0, 3.35, 0), M.Wood, C.Wood, THIN)
end

-- Jendela kaca berteralis
local function window(pen, at, width, height, frame)
	pen.window(V3(width, height, 0.2), at)
	pen.box("Sill", V3(width + 0.6, 0.3, 0.6), at * CF(0, -height / 2 - 0.1, -0.1), M.Wood, frame, THIN)
	pen.box("Sill", V3(width + 0.6, 0.3, 0.4), at * CF(0, height / 2 + 0.1, 0), M.Wood, frame, THIN)
	for i = 1, 3 do
		pen.box("Teralis", V3(0.12, height, 0.12), at * CF((i / 4 - 0.5) * width, 0, -0.2), M.Metal, C.White, THIN)
	end
end

local function chair(pen, at)
	pen.box("ChairSeat", V3(1.7, 0.25, 1.6), at * CF(0, 1.5, 0), M.WoodPlanks, C.Wood, THIN)
	pen.box("ChairBack", V3(1.7, 1.6, 0.2), at * CF(0, 2.4, 0.75), M.WoodPlanks, C.Wood, THIN)
	for _, x in { -0.7, 0.7 } do
		pen.box("ChairLeg", V3(0.2, 1.5, 1.5), at * CF(x, 0.75, 0), M.Wood, C.WoodDark, THIN)
	end
	pen.seat(at * CF(0, 1.55, 0), V3(1.6, 0.3, 1.5))
end

local function pot(pen, x, z, height)
	pen.rod("Pot", V3(x, 0, z), V3(x, 1.2, z), 1.3, M.Slate, C.Tile, THIN)
	for i = 0, 2 do
		pen.wedge("PotLeaf", V3(0.3, height, 1.3), CF(x, 1.2 + height / 2, z) * CFrame.Angles(0, i * 2.1, 0) * CF(0, 0, 0.4), M.Grass, i == 1 and C.LeafDark or C.Leaf, { CastShadow = false, CanCollide = false })
	end
end

-- Jemuran: dua tiang, tali, dan beberapa kain
local function laundry(pen, x, z)
	for _, s in { -1, 1 } do
		pen.rod("Pole", V3(x + s * 4.5, 0, z), V3(x + s * 4.5, 5.4, z), 0.25, M.Wood, C.WoodPale, THIN)
	end
	pen.rod("Rope", V3(x - 4.5, 5.2, z), V3(x + 4.5, 5.2, z), 0.08, M.Fabric, C.White, THIN)
	for i, color in { rgb(196, 92, 84), rgb(236, 232, 222), rgb(84, 132, 168), rgb(224, 186, 96) } do
		pen.box("Kain", V3(1.5, 2 + (i % 2) * 0.6, 0.08), V3(x - 5 + i * 2, 4.1 - (i % 2) * 0.3, z), M.Fabric, color, { CastShadow = false, CanCollide = false })
	end
end

-- Garasi kecil beratap seng di samping rumah, dengan motor bebek yang diparkir
local function garage(pen, x, z)
	pen.box("LantaiGarasi", V3(9, 0.5, 15), V3(x, 0.25, z), M.Concrete, C.OldConcrete, THIN)
	for _, s in { -1, 1 } do
		for _, e in { -6.6, 0, 6.6 } do
			pen.box("TiangGarasi", V3(0.45, 7.4, 0.45), V3(x + s * 4.1, 3.7, z + e), M.Metal, C.White, THIN)
		end
	end
	pen.box("AtapGarasi", V3(10, 0.3, 16.4), CF(x, 7.8, z) * CFrame.Angles(0.07, 0, 0), M.CorrodedMetal, C.Tin)
	pen.box("DindingGarasi", V3(8.4, 6.4, 0.3), V3(x, 3.4, z + 6.9), M.Brick, C.Cream)
	for _, e in { -1.8, 2 } do
		pen.rod("Ban", V3(x - 0.2, 1.4, z + e), V3(x + 0.2, 1.4, z + e), 1.8, M.SmoothPlastic, rgb(38, 36, 38), THIN)
	end
	pen.box("BodiMotor", V3(0.8, 0.9, 3), V3(x, 2.3, z + 0.7), M.SmoothPlastic, C.Red, THIN)
	pen.beam("LeherMotor", V3(x, 2, z - 0.4), V3(x, 4, z - 1.3), 0.7, 0.6, M.SmoothPlastic, C.Red, THIN)
	pen.box("SetangMotor", V3(2.2, 0.2, 0.2), V3(x, 4, z - 1.1), M.Metal, C.Steel, THIN)
	pen.box("JokMotor", V3(0.8, 0.3, 2.4), V3(x, 2.9, z + 1.1), M.SmoothPlastic, rgb(38, 36, 38), THIN)
end

-- 1. Rumah panggung lama: kolong bertiang, deretan jendela, atap limas genteng, dan tangga putih di depan
function Houses.panggung(pen, paint)
	local w, d, floor = 24, 18, 7.4
	for _, x in { -11, -3.7, 3.7, 11 } do
		for _, z in { -10.6, -3, 7.6 } do
			pen.box("Tiang", V3(1, floor, 1), V3(x, floor / 2, z), M.Wood, C.WoodDark)
		end
	end
	pen.box("Lantai", V3(w + 1, 0.7, d + 5), V3(0, floor, -1.6), M.WoodPlanks, C.Wood)
	pen.box("Dinding", V3(w, 7.6, d - 3.4), V3(0, floor + 4.1, 1.5), M.WoodPlanks, paint)
	-- Separuh kolong ditembok untuk gudang
	pen.box("Gudang", V3(10, floor - 0.6, 9), V3(6.4, floor / 2 - 0.2, 3), M.Brick, C.Cream)
	pen.box("PintuGudang", V3(3, 5.4, 0.2), V3(6.4, 2.7, -1.6), M.Wood, C.WoodDark, THIN)
	for i = -3, 3 do
		if i ~= 0 then
			window(pen, CF(i * 3.3, floor + 4.6, -5.5), 2.3, 3.8, C.White)
		end
	end
	door(pen, CF(0, floor + 3.6, -5.5), rgb(122, 60, 46))
	for _, s in { -1, 1 } do
		window(pen, CF(s * 12.1, floor + 4.6, 2) * CFrame.Angles(0, -s * math.pi / 2, 0), 3, 3.6, C.White)
	end
	-- Serambi depan
	for _, x in { -11.6, -5.8, 5.8, 11.6 } do
		pen.box("TiangSerambi", V3(0.5, 7.4, 0.5), V3(x, floor + 4, -12.4), M.Wood, C.White, THIN)
	end
	for _, side in { { -11.6, -2.6 }, { 2.6, 11.6 } } do
		pen.box("Pagar", V3(side[2] - side[1], 0.3, 0.3), V3((side[1] + side[2]) / 2, floor + 3, -12.6), M.Wood, C.White, THIN)
		pen.box("PagarIsi", V3(side[2] - side[1], 1.7, 0.14), V3((side[1] + side[2]) / 2, floor + 1.9, -12.6), M.WoodPlanks, paint:Lerp(C.White, 0.5), THIN)
	end
	-- Tangga
	for i = 1, 9 do
		pen.box("AnakTangga", V3(4.6, 0.4, 1.3), V3(0, floor + 0.1 - i * 0.78, -13.1 - i * 0.95), M.Concrete, C.White, THIN)
	end
	for _, x in { -2.5, 2.5 } do
		pen.beam("PagarTangga", V3(x, floor + 3, -12.8), V3(x, 2.6, -22), 0.3, 0.3, M.Concrete, C.White, THIN)
		pen.beam("PipiTangga", V3(x, floor - 0.2, -13), V3(x, 0.3, -22), 0.35, 0.9, M.Concrete, C.White, THIN)
	end
	Kit.hip({ wedge = pen.wedge, corner = pen.corner, box = pen.box }, w + 5, d + 8, floor + 7.8, 6.4, 9, M.Slate, C.Tile)
	pen.lamp(V3(0, floor + 7, -10), 0.6, 20, 0.9)
	chair(pen, CF(-8, floor + 0.35, -9))
	-- Bale di kolong
	pen.box("Bale", V3(7, 0.4, 4), V3(-6, 1.9, -4), M.WoodPlanks, C.WoodPale)
	for _, x in { -9, -3 } do
		pen.box("KakiBale", V3(0.4, 1.8, 3.6), V3(x, 0.9, -4), M.Wood, C.WoodDark, THIN)
	end
	pen.seat(V3(-7.4, 1.95, -4.6))
	pen.seat(V3(-4.4, 1.95, -4.6))
end

-- 2. Rumah tembok berteras dengan atap genteng pelana
function Houses.tembok(pen, paint)
	pen.box("Pondasi", V3(22, 1, 21), V3(0, 0.5, -1), M.Concrete, C.Concrete)
	pen.box("Dinding", V3(20, 8.4, 14), V3(0, 5.2, 2), M.Plaster, paint)
	pen.box("Lis", V3(20.2, 1.8, 14.2), V3(0, 1.9, 2), M.Slate, paint:Lerp(rgb(80, 60, 50), 0.45), THIN)
	door(pen, CF(0, 4.3, -5.1))
	for _, x in { -6.4, 6.4 } do
		window(pen, CF(x, 5.4, -5.1), 4.4, 3.8, C.White)
	end
	for _, s in { -1, 1 } do
		window(pen, CF(s * 10.1, 5.4, 3) * CFrame.Angles(0, -s * math.pi / 2, 0), 3.4, 3.4, C.White)
	end
	for _, x in { -9.6, -3.4, 3.4, 9.6 } do
		pen.box("Pilar", V3(0.9, 7.6, 0.9), V3(x, 4.8, -10.6), M.Plaster, C.White)
	end
	Kit.gable({ box = pen.box }, 24.4, 25.4, 9.1, 5.6, 0.6, M.Slate, C.Tile)
	for _, s in { -1, 1 } do
		-- Segitiga penutup di kiri dan kanan
		for _, z in { -1, 1 } do
			pen.wedge("Gunungan", V3(0.5, 4.6, 10), CF(s * 9.7, 11.4, z * 5) * CFrame.Angles(0, z == 1 and math.pi or 0, 0), M.Plaster, paint, THIN)
		end
	end
	chair(pen, CF(-6.6, 1, -8))
	chair(pen, CF(-3.8, 1, -8))
	pen.box("Meja", V3(1.6, 1.6, 1.4), V3(-9, 1.8, -8), M.WoodPlanks, C.Wood, THIN)
	pen.lamp(V3(0, 8.4, -8), 0.7, 22, 1)
	pot(pen, 8.6, -12.6, 2.2)
	pot(pen, 5.6, -12.6, 1.8)
end

-- 3. Rumah berpilar warna cerah dengan pagar besi
function Houses.pilar(pen, paint)
	local accent = rgb(104, 134, 176)
	pen.box("Pondasi", V3(25, 1.2, 23), V3(0, 0.6, -1), M.CeramicTiles, C.Cream)
	pen.box("Dinding", V3(23, 9.4, 15), V3(0, 5.9, 2.4), M.Plaster, paint)
	pen.box("Teras", V3(24, 2.4, 9), V3(0, 11.2, -7.6), M.Plaster, paint)
	pen.box("ListTeras", V3(24.6, 0.4, 9.4), V3(0, 10, -7.6), M.Plaster, C.White, THIN)
	pen.box("ListTeras", V3(24.6, 0.4, 9.4), V3(0, 12.5, -7.6), M.Plaster, C.White, THIN)
	for _, x in { -11, -4, 4, 11 } do
		pen.rod("Pilar", V3(x, 1.2, -11), V3(x, 10, -11), 1.5, M.Plaster, accent)
		pen.box("KepalaPilar", V3(2, 0.6, 2), V3(x, 9.6, -11), M.Plaster, C.White, THIN)
	end
	door(pen, CF(0, 4.4, -5.2), rgb(96, 48, 36))
	for _, x in { -7.4, 7.4 } do
		window(pen, CF(x, 5.6, -5.2), 4, 5, C.White)
		for i = -1, 1 do
			pen.box("Roster", V3(1.2, 0.9, 0.2), V3(x + i * 1.6, 11.2, -12.15), M.Concrete, C.Cream, THIN)
		end
	end
	Kit.hip({ wedge = pen.wedge, corner = pen.corner, box = pen.box }, 27, 19, 10.7, 5.8, 9, M.Slate, C.Tile)
	pen.lamp(V3(0, 9.4, -8), 0.8, 24, 1)
	chair(pen, CF(6, 1.2, -8.4))
	-- Pagar depan
	for _, x in { -13, -4.6, 4.6, 13 } do
		pen.box("TiangPagar", V3(1.3, 4.4, 1.3), V3(x, 2.2, -19), M.Cobblestone, rgb(176, 164, 148))
	end
	for _, side in { -1, 1 } do
		pen.box("PagarBawah", V3(7.2, 1.2, 0.6), V3(side * 8.8, 0.6, -19), M.Concrete, C.Cream, THIN)
		for i = 0, 6 do
			pen.box("PagarBesi", V3(0.18, 2.6, 0.18), V3(side * 8.8 - 3.3 + i * 1.1, 2.4, -19), M.Metal, C.Steel, THIN)
		end
		pen.box("PagarAtas", V3(7.2, 0.2, 0.25), V3(side * 8.8, 3.7, -19), M.Metal, C.Steel, THIN)
	end
	pot(pen, -9, -14.4, 2.4)
	pot(pen, 9, -14.4, 2.4)
	garage(pen, 18.4, 1)
end

-- 4. Rumah papan kecil beratap seng dengan pagar bambu dan jemuran
function Houses.papan(pen, paint)
	pen.box("Pondasi", V3(17, 0.8, 16), V3(0, 0.4, -0.6), M.Concrete, C.OldConcrete)
	pen.box("Dinding", V3(15.6, 7, 11.6), V3(0, 4.3, 1.4), M.WoodPlanks, paint)
	door(pen, CF(-3, 4, -4.5), C.Wood)
	window(pen, CF(3.6, 4.8, -4.5), 4, 2.8, C.WoodDark)
	window(pen, CF(7.9, 4.8, 2) * CFrame.Angles(0, -math.pi / 2, 0), 3, 2.6, C.WoodDark)
	Kit.gable({ box = pen.box }, 19, 18.8, 7.6, 3.8, 0.35, M.CorrodedMetal, C.Tin)
	for _, s in { -1, 1 } do
		for _, z in { -1, 1 } do
			pen.wedge("Gunungan", V3(0.4, 3.2, 7.4), CF(s * 7.6, 9.3, z * 3.7) * CFrame.Angles(0, z == 1 and math.pi or 0, 0), M.WoodPlanks, paint, THIN)
		end
	end
	for _, x in { -7.6, 7.6 } do
		pen.box("TiangTeras", V3(0.5, 7, 0.5), V3(x, 4, -7.8), M.Wood, C.WoodDark, THIN)
	end
	pen.box("Bangku", V3(5, 0.3, 1.5), V3(4, 2.2, -6.4), M.WoodPlanks, C.WoodPale, THIN)
	pen.box("KakiBangku", V3(4.4, 1.3, 0.3), V3(4, 1.4, -6.4), M.Wood, C.WoodDark, THIN)
	pen.seat(V3(3, 2.2, -6.4), V3(1.6, 0.3, 1.5))
	pen.seat(V3(5, 2.2, -6.4), V3(1.6, 0.3, 1.5))
	pen.lamp(V3(0, 7.2, -6.6), 0.5, 18, 0.9, rgb(255, 210, 140))
	laundry(pen, 14, 2)
	for i = 0, 13 do
		if i ~= 6 and i ~= 7 then
			pen.rod("Bambu", V3(-9.75 + i * 1.5, 0, -14), V3(-9.75 + i * 1.5, 3 + (i % 3) * 0.2, -14), 0.32, M.Wood, C.WoodPale, THIN)
		end
	end
	for _, s in { -1, 1 } do
		pen.rod("BambuDatar", V3(s * 1.6, 2, -14), V3(s * 10, 2, -14), 0.26, M.Wood, C.WoodPale, THIN)
	end
end

-- 5. Warung kopi: atap seng, terpal biru, bangku panjang, etalase, dan stoples
function Houses.warung(pen, title)
	pen.box("Lantai", V3(16, 0.5, 13), V3(0, 0.25, -1), M.Concrete, C.OldConcrete)
	pen.box("DindingBelakang", V3(15, 8, 0.4), V3(0, 4.4, 4.8), M.WoodPlanks, C.WoodPale)
	for _, s in { -1, 1 } do
		pen.box("DindingSamping", V3(0.4, 8, 6), V3(s * 7.4, 4.4, 2), M.WoodPlanks, C.WoodPale)
	end
	pen.box("AtapSeng", V3(17.4, 0.3, 9), CF(0, 9.2, 1.2) * CFrame.Angles(0.14, 0, 0), M.CorrodedMetal, C.Rust)
	pen.box("Terpal", V3(17, 0.12, 7.4), CF(0, 8, -6.2) * CFrame.Angles(0.16, 0, 0), M.Fabric, rgb(48, 116, 184), { CastShadow = true })
	for _, x in { -8, 8 } do
		pen.rod("TiangTerpal", V3(x, 0, -9.4), V3(x, 7.4, -9.4), 0.3, M.Wood, C.WoodPale, THIN)
	end
	pen.box("Meja", V3(12, 3.2, 1.8), V3(0, 2.1, -1.4), M.WoodPlanks, C.Wood)
	pen.box("Etalase", V3(4, 2, 1.6), V3(-3.6, 4.7, -1.4), M.Glass, rgb(206, 226, 230), { Transparency = 0.55, CastShadow = false })
	for i, color in { rgb(226, 180, 88), rgb(196, 98, 60), rgb(244, 236, 214), rgb(128, 84, 52), rgb(96, 150, 84) } do
		pen.rod("Stoples", V3(0.4 + i, 3.7, -1.4), V3(0.4 + i, 4.7, -1.4), 0.75, M.Glass, color, { Transparency = 0.2, CastShadow = false })
	end
	pen.rod("Termos", V3(-6.4, 3.7, -1.2), V3(-6.4, 5.4, -1.2), 0.9, M.Metal, C.Red, THIN)
	-- Renteng minuman saset
	for i = 0, 7 do
		pen.box("Renteng", V3(0.7, 2.4, 0.08), V3(-5.6 + i * 1.6, 6.9, -2.3), M.SmoothPlastic, ({ C.Red, C.Gold, C.Leaf, C.Blue })[i % 4 + 1], { CastShadow = false, CanCollide = false })
	end
	for _, z in { -5, -8.2 } do
		pen.box("Bangku", V3(12, 0.35, 1.3), V3(0, 1.9, z), M.WoodPlanks, C.WoodPale, THIN)
		for _, x in { -5.4, 5.4 } do
			pen.box("KakiBangku", V3(0.3, 1.8, 1.1), V3(x, 0.9, z), M.Wood, C.WoodDark, THIN)
		end
		for _, x in { -4, 0, 4 } do
			pen.seat(CF(x, 1.92, z) * CFrame.Angles(0, z == -5 and math.pi or math.pi, 0), V3(1.8, 0.3, 1.2))
		end
	end
	local board = pen.box("Papan", V3(11, 1.8, 0.2), V3(0, 7.8, -9.9), M.SmoothPlastic, rgb(180, 44, 40), THIN)
	Kit.write(board, Enum.NormalId.Front, { { title, 1.3 }, { "Kopi, Es Teh, Gorengan", 0.8, rgb(255, 224, 150) } })
	pen.lamp(V3(-3.4, 7.2, -4), 0.6, 20, 1.1, rgb(255, 214, 150))
	pen.lamp(V3(3.4, 7.2, -4), 0.6)
	local counter = pen.box("Pesan", V3(3, 1, 1), V3(2.8, 4.2, -1.4), M.SmoothPlastic, C.White, { Transparency = 1, CanCollide = false, CastShadow = false })
	Kit.prompt(counter, "Pesanan", "Pesan", title, 9)
end

-- 6. Rumah dinas di kompleks bendung: kecil, seragam, beratap biru
function Houses.dinas(pen)
	pen.box("Pondasi", V3(17, 0.8, 16), V3(0, 0.4, -0.6), M.Concrete, C.Concrete)
	pen.box("Dinding", V3(15, 7.4, 11), V3(0, 4.5, 1.6), M.Plaster, C.Cream)
	pen.box("Lis", V3(15.2, 1.2, 11.2), V3(0, 1.4, 1.6), M.Plaster, C.Blue, THIN)
	door(pen, CF(-3.4, 4.1, -4), C.WoodDark)
	window(pen, CF(3, 4.9, -4), 4.4, 3, C.White)
	Kit.gable({ box = pen.box }, 18, 18, 8, 4, 0.4, M.Metal, C.RoofBlue)
	for _, s in { -1, 1 } do
		for _, z in { -1, 1 } do
			pen.wedge("Gunungan", V3(0.4, 3.4, 7), CF(s * 7.3, 9.7, z * 3.5) * CFrame.Angles(0, z == 1 and math.pi or 0, 0), M.Plaster, C.Cream, THIN)
		end
		pen.box("TiangTeras", V3(0.5, 7.2, 0.5), V3(s * 7.2, 4.4, -7.6), M.Metal, C.White, THIN)
	end
	chair(pen, CF(3, 0.8, -6))
	pen.lamp(V3(0, 7.8, -6), 0.6, 18, 0.9)
	pot(pen, 7, -10, 2)
end

Houses.chair, Houses.pot, Houses.laundry, Houses.window, Houses.door = chair, pot, laundry, window, door
return Houses
