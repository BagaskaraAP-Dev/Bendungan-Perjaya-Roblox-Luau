-- Copyright (C) 2026 Bagaskara Amukti Palapa
-- Taman Jerami di hamparan rumput antar saluran: gerbang hati, durian, gajah, burung raksasa, jagung, dan tumpukan jerami.

local Kit = require(script.Parent.Kit)
local Layout = require(script.Parent.Layout)

local V3 = Vector3.new
local CF = CFrame.new
local M = Enum.Material
local C = Kit.Color
local G = Layout.GROUND
local rgb = Color3.fromRGB
local THIN = { CastShadow = false }

local function straw(k)
	return C.Straw:Lerp(C.StrawDark, k or 0)
end

local function photoSpot(pen, at, title)
	local plate = pen.box("TitikFoto", V3(5, 0.12, 5), at, M.SmoothPlastic, C.Kerb, THIN)
	Kit.write(plate, Enum.NormalId.Top, { { "TITIK FOTO", 0.8, C.Steel }, { title, 1, C.Steel } }, { Pixels = 30, Reach = 60 })
end

-- Hati setinggi 15 stud: dua lingkaran dan satu ketupat, dengan huruf cabai merah
local function heart(pen)
	local t = 1.6
	for _, s in { -1, 1 } do
		pen.rod("Hati", V3(s * 3.9, 11.4, -t / 2), V3(s * 3.9, 11.4, t / 2), 9, M.Grass, straw(0.1))
	end
	pen.box("Hati", V3(10.4, 10.4, t), CF(0, 8.1, 0) * CFrame.Angles(0, 0, math.pi / 4), M.Grass, straw(0.1))
	for i = 0, 3 do
		pen.rod("Bambu", V3(-6.6 + math.abs(i - 2.4) * 1.1, 6 + i * 2.4, -0.95), V3(6.6 - math.abs(i - 2.4) * 1.1, 6 + i * 2.4, -0.95), 0.22, M.Wood, C.WoodPale, THIN)
	end
	for _, x in { -5.4, 5.4 } do
		pen.beam("Penyangga", V3(x, 9, 0.8), V3(x * 1.25, 0, 5), 0.4, 0.4, M.Wood, C.WoodDark, THIN)
		pen.beam("Kaki", V3(x, 9, 0), V3(x * 1.1, 0, 0), 0.4, 0.4, M.Wood, C.WoodDark, THIN)
	end
	local face = pen.box("Tulisan", V3(12.6, 5.6, 0.1), V3(0, 10.4, -1.05), M.SmoothPlastic, C.White, { Transparency = 1, CastShadow = false, CanCollide = false })
	Kit.write(face, Enum.NormalId.Front, { { "TAMAN", 1, rgb(188, 34, 30), Enum.Font.PermanentMarker }, { "JERAMI", 1, rgb(188, 34, 30), Enum.Font.PermanentMarker } }, { Reach = 220, Glow = true })
	photoSpot(pen, V3(0, 0.08, -11), "Hati Jerami")
end

local function durian(pen)
	pen.rod("Alas", V3(0, 0, 0), V3(0, 1, 0), 10, M.Wood, C.WoodDark)
	pen.ball("Durian", 11, V3(0, 6.6, 0), M.Grass, straw(0.25))
	pen.ball("Durian", 8.6, V3(0, 10.4, 0), M.Grass, straw(0.2))
	local golden = math.pi * (3 - math.sqrt(5))
	for i = 0, 51 do
		local y = 1 - i / 51 * 1.86
		local r = math.sqrt(math.max(0, 1 - y * y))
		local dir = V3(math.cos(i * golden) * r, y, math.sin(i * golden) * r)
		local base = V3(0, 7.9, 0) + dir * V3(5.2, 6.4, 5.2)
		pen.wedge("Duri", V3(1.1, 1.9, 1.1), CFrame.lookAt(base, base + dir) * CFrame.Angles(math.pi / 2, 0, 0), M.Grass, straw(i % 3 * 0.3), { CastShadow = false, CanCollide = false })
	end
	pen.rod("Tangkai", V3(0, 14, 0), V3(0.8, 17, 0), 1, M.Wood, C.WoodDark, THIN)
	photoSpot(pen, V3(0, 0.08, -13), "Durian")
end

local function elephant(pen)
	pen.ball("Badan", 11, V3(0, 8.6, 2), M.Grass, straw(0.35))
	pen.ball("Badan", 9.6, V3(0, 8.2, 6.4), M.Grass, straw(0.35))
	for _, x in { -3, 3 } do
		for _, z in { -0.6, 7.6 } do
			pen.rod("Kaki", V3(x, 0, z), V3(x, 7, z), 3.2, M.Grass, straw(0.45))
		end
	end
	pen.ball("Kepala", 7.4, V3(0, 11.6, -4.4), M.Grass, straw(0.3))
	for _, s in { -1, 1 } do
		pen.rod("Telinga", CF(s * 4.6, 12, -3).Position, V3(s * 5.4, 12, -2.2), 6.6, M.Grass, straw(0.2))
		pen.beam("Gading", V3(s * 1.7, 9.6, -7.2), V3(s * 2, 8.6, -10.6), 0.6, 0.6, M.SmoothPlastic, C.Cream, THIN)
		pen.ball("Mata", 0.6, V3(s * 2.2, 12.8, -7.2), M.SmoothPlastic, C.Steel, THIN)
	end
	local trunk = { V3(0, 11, -7.6), V3(0, 7.6, -9.6), V3(0, 4, -10), V3(0, 2, -11.6), V3(0, 2.8, -13.2) }
	for i = 1, #trunk - 1 do
		pen.rod("Belalai", trunk[i], trunk[i + 1], 2.6 - i * 0.36, M.Grass, straw(0.3))
	end
	pen.rod("Ekor", V3(0, 9.4, 10.8), V3(0, 5, 12.4), 0.5, M.Grass, straw(0.6), THIN)
	photoSpot(pen, V3(0, 0.08, -19), "Gajah")
end

local function bird(pen)
	pen.ball("Badan", 8, V3(0, 9, 0), M.Grass, straw(0.3))
	pen.rod("Leher", V3(0, 11.4, -1.6), V3(0, 16, -3.4), 3.2, M.Grass, straw(0.25))
	pen.ball("Kepala", 4.4, V3(0, 17, -4), M.Grass, straw(0.2))
	pen.wedge("Paruh", V3(1.4, 1.8, 3), CF(0, 16.6, -6.9), M.Wood, C.Kerb, THIN)
	for _, s in { -1, 1 } do
		pen.ball("Mata", 0.6, V3(s * 1.7, 17.8, -5.2), M.SmoothPlastic, C.Steel, THIN)
		pen.rod("Kaki", V3(s * 2, 0, 0), V3(s * 2, 6, 0), 1.2, M.Wood, C.WoodDark)
		-- Sayap terbentang, bulunya makin pendek ke ujung
		for i = 0, 6 do
			local tip = V3(s * (6 + i * 2.6), 14.4 + i * 1 - i * i * 0.1, 0.6)
			pen.box("Bulu", V3(2.5, 9.4 - i * 0.9, 0.5), CF(tip) * CFrame.Angles(0.12, 0, s * -0.12 * i), M.Grass, straw(i % 2 * 0.45), { CanCollide = false })
		end
		pen.beam("Tulang", V3(s * 3, 11.6, 0.9), V3(s * 23, 19, 0.9), 0.5, 0.5, M.Wood, C.WoodDark, THIN)
	end
	for i = -2, 2 do
		pen.beam("Ekor", V3(i * 0.8, 8, 3), V3(i * 2, 5.6, 10), 1.5, 0.4, M.Grass, straw(math.abs(i) * 0.25), { CanCollide = false })
	end
	photoSpot(pen, V3(0, 0.08, -14), "Burung Raksasa")
end

local function corn(pen)
	pen.beam("Jagung", V3(0, 2.6, 6), V3(0, 7.4, -7), 5, 5, M.Cobblestone, rgb(226, 178, 74))
	pen.beam("Ujung", V3(0, 7.2, -6.8), V3(0, 8.4, -10), 3.4, 3.4, M.Cobblestone, rgb(236, 196, 96))
	for _, s in { -1, 1 } do
		pen.beam("Kelobot", V3(s * 3, 2, 8), V3(s * 3.4, 6, -3), 0.5, 4.4, M.Grass, straw(0.4))
		pen.beam("Kelobot", V3(s * 1.4, 0.6, 9), V3(s * 1.4, 4, 0), 2.6, 0.5, M.Grass, straw(0.5), THIN)
	end
	for _, z in { -5, 4 } do
		pen.box("Alas", V3(6, 3, 1), V3(0, 1.5, z), M.Wood, C.WoodDark, THIN)
	end
	photoSpot(pen, V3(-10, 0.08, 0), "Jagung")
end

return function(root)
	local folder = Kit.folder(root, "TamanJerami")
	local function put(name, builder, x, z, turn)
		builder(Kit.pen(Kit.model(folder, name), CF(x, G, z) * CFrame.Angles(0, turn or 0, 0)))
	end
	-- Semua menghadap jalan setapak di selatan
	put("Hati", heart, 435, -330, math.pi)
	put("Durian", durian, 515, -346, math.pi)
	put("Gajah", elephant, 595, -350, math.pi)
	put("Burung", bird, 675, -346, math.pi)
	put("Jagung", corn, 436, -398, math.pi)

	local random = Random.new(21)
	for _, spot in { { 512, -404 }, { 524, -410 }, { 590, -408 }, { 604, -414 }, { 672, -404 }, { 686, -398 }, { 660, -412 } } do
		local size = random:NextNumber(4, 7)
		Kit.ball(folder, "TumpukanJerami", size, CF(spot[1], G + size * 0.18, spot[2]), M.Grass, straw(random:NextNumber()), { CanCollide = true })
	end
	-- Bale jerami untuk duduk
	for i, spot in { { 460, -350 }, { 454, -352 }, { 540, -330 }, { 490, -332 }, { 620, -334 }, { 570, -332 }, { 700, -330 }, { 650, -330 } } do
		local frame = CF(spot[1], G + 0.9, spot[2]) * CFrame.Angles(0, i * 1.3, 0)
		Kit.box(folder, "Bale", V3(4.4, 1.8, 2.4), frame, M.Grass, straw(i % 3 * 0.3), THIN)
		Kit.seat(folder, frame * CF(0, 0.75, 0))
	end
	-- Umbul-umbul di sepanjang jalan
	local flags = { rgb(206, 60, 48), rgb(240, 194, 70), rgb(66, 136, 196), rgb(84, 156, 92) }
	for i = 0, 15 do
		local x = 412 + i * 19
		local bamboo = Kit.pen(Kit.model(folder, "Umbul"), CF(x, G, -316))
		bamboo.rod("Bambu", V3(0, 0, 0), V3(0, 13, 0), 0.26, M.Wood, C.WoodPale, THIN)
		bamboo.box("Kain", V3(1.7, 8, 0.06), V3(1, 8.4, 0), M.Fabric, flags[i % 4 + 1], { CastShadow = false, CanCollide = false })
	end
	for _, x in { 435, 555, 675 } do
		Kit.lamp(folder, V3(x, G + 13.4, -316.4), 0.8, 30, 1)
	end
end
