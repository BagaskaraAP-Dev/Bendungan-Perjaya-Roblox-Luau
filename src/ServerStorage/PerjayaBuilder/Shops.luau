-- Copyright (C) 2026 Bagaskara Amukti Palapa
-- Tempat usaha di Jalan Martapura - Belitang: minimarket, toko buah, dan halte. Letaknya mengikuti peta,
-- nama dan warnanya dibuat sendiri. Mukanya menghadap -Z, titik nol di tanah.

local Kit = require(script.Parent.Kit)

local V3 = Vector3.new
local CF = CFrame.new
local M = Enum.Material
local C = Kit.Color
local rgb = Color3.fromRGB
local THIN = { CastShadow = false }

local Shops = {}

function Shops.minimarket(pen)
	pen.box("Parkiran", V3(34, 0.4, 20.5), V3(0, 0.02, -20.2), M.Concrete, C.Concrete, THIN)
	for i = -2, 2 do
		pen.box("GarisParkir", V3(0.35, 0.06, 7), V3(i * 5.6, 0.24, -15.4), M.SmoothPlastic, C.Line, { CastShadow = false, CanCollide = false, CanQuery = false })
	end
	pen.box("Lantai", V3(28, 0.6, 20), V3(0, 0.3, 0), M.CeramicTiles, C.White)
	pen.box("Dinding", V3(28, 9.4, 0.6), V3(0, 5.3, 9.7), M.Plaster, C.White)
	for _, s in { -1, 1 } do
		pen.box("Dinding", V3(0.6, 9.4, 19.4), V3(s * 13.7, 5.3, 0), M.Plaster, C.White)
		-- Muka kaca, pintunya di tengah dan selalu terbuka
		pen.box("Kaca", V3(10.6, 6.6, 0.2), V3(s * 8.1, 3.9, -9.6), M.Glass, rgb(196, 220, 230), { Transparency = 0.6, CastShadow = false })
		pen.box("Kusen", V3(0.4, 7, 0.5), V3(s * 2.7, 4.1, -9.6), M.Metal, C.Steel, THIN)
	end
	pen.box("Atap", V3(29, 0.7, 21.4), V3(0, 10.3, -0.3), M.Concrete, C.OldConcrete)
	local sign = pen.box("PapanNama", V3(29, 2.6, 0.6), V3(0, 8.9, -10.6), M.SmoothPlastic, C.White)
	Kit.write(sign, Enum.NormalId.Front, { { "KOMERING MART", 1, rgb(28, 74, 144) } }, { Glow = true, Reach = 220 })
	pen.box("Pita", V3(29.1, 0.6, 0.7), V3(0, 7.4, -10.6), M.SmoothPlastic, C.Kerb, THIN)
	pen.box("Pita", V3(29.1, 0.5, 0.7), V3(0, 10.4, -10.6), M.SmoothPlastic, C.Blue, THIN)
	-- Isi toko: tiga rak, meja kasir, dan lemari pendingin
	for i, x in { -9, -4, 1 } do
		pen.box("Rak", V3(1.6, 4.4, 9), V3(x, 2.8, 2.6), M.SmoothPlastic, C.White, THIN)
		for k = 0, 2 do
			pen.box("Barang", V3(2, 0.9, 8.6), V3(x, 1.7 + k * 1.4, 2.6), M.SmoothPlastic, ({ C.Red, C.Gold, C.Leaf, C.Blue, C.Kerb })[(i + k * 2) % 5 + 1], { CastShadow = false, CanCollide = false })
		end
	end
	local desk = pen.box("Kasir", V3(2.2, 3, 6), V3(9.4, 2.1, -4), M.WoodPlanks, C.WoodPale)
	Kit.prompt(desk, "Pesanan", "Beli", "Komering Mart", 9)
	pen.box("Pendingin", V3(8, 6.4, 1.8), V3(8.4, 3.8, 8.4), M.SmoothPlastic, C.Blue, THIN)
	pen.box("KacaPendingin", V3(7.2, 5.2, 0.2), V3(8.4, 4, 7.4), M.Glass, rgb(206, 230, 238), { CastShadow = false, Transparency = 0.35 })
	for _, z in { -5, 4 } do
		Kit.tag(pen.box("LampuPanjang", V3(18, 0.2, 0.7), V3(0, 9.8, z), M.SmoothPlastic, C.White, { CastShadow = false, CanCollide = false }), "Lamp")
	end
	pen.lamp(V3(0, 9.6, 0), 0.6, 28, 0.4, rgb(244, 246, 255))
	pen.lamp(V3(0, 7, -12.4), 0.6, 18, 0.35, rgb(244, 246, 255))
	-- Papan tinggi di tepi jalan
	pen.rod("Tiang", V3(15, 0, -28), V3(15, 11, -28), 0.6, M.Metal, C.Steel)
	local tall = pen.box("PapanTinggi", V3(0.6, 4.4, 6), V3(15, 12.6, -28), M.SmoothPlastic, C.Blue)
	for _, face in { Enum.NormalId.Left, Enum.NormalId.Right } do
		Kit.write(tall, face, { { "KOMERING", 1 }, { "MART", 1, rgb(255, 214, 120) }, { "Buka 24 Jam", 0.7 } }, { Glow = true, Reach = 220 })
	end
end

local FRUIT = {
	{ rgb(214, 184, 128), 0.8 }, -- duku
	{ rgb(236, 142, 44), 0.95 }, -- jeruk
	{ rgb(196, 48, 44), 0.95 }, -- apel
	{ rgb(122, 164, 62), 1 }, -- mangga
	{ rgb(62, 112, 56), 1.7 }, -- semangka
	{ rgb(178, 160, 74), 1.5 }, -- durian
}

function Shops.fruit(pen)
	pen.box("Lantai", V3(18, 0.5, 13), V3(0, 0.25, 0), M.Concrete, C.OldConcrete)
	pen.box("Dinding", V3(17, 8, 0.4), V3(0, 4.4, 5.6), M.WoodPlanks, C.WoodPale)
	for _, s in { -1, 1 } do
		pen.box("Dinding", V3(0.4, 8, 7), V3(s * 8.3, 4.4, 2.2), M.WoodPlanks, C.WoodPale)
		pen.rod("Tiang", V3(s * 8.4, 0, -8.4), V3(s * 8.4, 7.4, -8.4), 0.3, M.Metal, C.Tin, THIN)
	end
	pen.box("Atap", V3(19, 0.3, 9.4), CF(0, 9, 1.8) * CFrame.Angles(0.12, 0, 0), M.CorrodedMetal, C.Rust)
	pen.box("Terpal", V3(18.6, 0.12, 6.6), CF(0, 7.9, -5.6) * CFrame.Angles(0.14, 0, 0), M.Fabric, C.Kerb)
	-- Dua undak peti buah yang miring ke pembeli
	for i, fruit in FRUIT do
		local x, row = ((i - 1) % 3 - 1) * 5.2, i > 3 and 1 or 0
		local at = CF(x, 2 + row * 1.5, -3.4 + row * 2.6) * CFrame.Angles(-0.3, 0, 0)
		pen.box("Peti", V3(4.8, 1, 2.4), at, M.WoodPlanks, C.WoodPale, THIN)
		local count = fruit[2] > 1.2 and 3 or 4
		for k = 1, count do
			pen.ball("Buah", fruit[2], at * CF((k - (count + 1) / 2) * 4.4 / count, 0.5 + fruit[2] * 0.3, (k % 2 - 0.5) * 0.7), M.SmoothPlastic, fruit[1], { CastShadow = false, CanCollide = false })
		end
	end
	pen.box("KakiPeti", V3(15.4, 1.6, 4.6), V3(0, 1.1, -1.8), M.WoodPlanks, C.WoodDark, THIN)
	local sign = pen.box("PapanNama", V3(15, 2, 0.2), V3(0, 7.9, -9), M.SmoothPlastic, rgb(46, 104, 62), THIN)
	Kit.write(sign, Enum.NormalId.Front, { { "TOKO BUAH PERJAYA", 1.2 }, { "Duku Komering, Jeruk, Semangka", 0.8, rgb(255, 228, 150) } }, { Glow = true })
	pen.lamp(V3(0, 7, -3), 0.7, 24, 1.1)
end

function Shops.halte(pen)
	pen.box("Lantai", V3(14, 0.6, 6), V3(0, 0.3, 0), M.Concrete, C.Concrete)
	for _, x in { -6.4, 6.4 } do
		for _, z in { -2.2, 2.4 } do
			pen.rod("Tiang", V3(x, 0.6, z), V3(x, 8, z), 0.35, M.Metal, C.Blue, THIN)
		end
	end
	pen.box("Dinding", V3(12.6, 4.4, 0.2), V3(0, 4, 2.4), M.Glass, rgb(176, 204, 214), { Transparency = 0.45, CastShadow = false })
	pen.box("Atap", V3(15, 0.35, 7.4), CF(0, 8.2, 0) * CFrame.Angles(0.06, 0, 0), M.Metal, C.RoofBlue)
	pen.box("Bangku", V3(11, 0.35, 1.5), V3(0, 2, 1.2), M.WoodPlanks, C.WoodPale, THIN)
	for _, x in { -4.6, 4.6 } do
		pen.box("KakiBangku", V3(0.4, 1.5, 1.2), V3(x, 1.2, 1.2), M.Metal, C.Steel, THIN)
	end
	for _, x in { -3.6, 0, 3.6 } do
		pen.seat(CF(x, 2.05, 1.2), V3(1.8, 0.3, 1.4))
	end
	local sign = pen.box("PapanNama", V3(8, 1.3, 0.2), V3(0, 7.5, -3.5), M.SmoothPlastic, C.Blue, THIN)
	Kit.write(sign, Enum.NormalId.Front, { { "HALTE PERJAYA", 1 } }, { Glow = true })
	pen.lamp(V3(0, 7.7, 0), 0.6, 20, 1.1)
end

return Shops
