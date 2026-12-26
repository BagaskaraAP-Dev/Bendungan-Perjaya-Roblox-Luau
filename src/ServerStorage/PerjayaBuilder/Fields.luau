-- Copyright (C) 2026 Bagaskara Amukti Palapa
-- Petak sawah: air dangkal, pematang, barisan padi, pondok jaga, dan orang-orangan sawah.

local Kit = require(script.Parent.Kit)
local Layout = require(script.Parent.Layout)

local V3 = Vector3.new
local CF = CFrame.new
local M = Enum.Material
local C = Kit.Color
local G = Layout.GROUND
local DECOR = { CastShadow = false, CanCollide = false, CanQuery = false }

local function hut(root, at)
	local pen = Kit.pen(Kit.model(root, "PondokSawah"), at)
	pen.box("Bale", V3(9, 0.4, 8), V3(0, 2.6, 0), M.WoodPlanks, C.WoodPale)
	for _, x in { -4, 4 } do
		for _, z in { -3.5, 3.5 } do
			pen.rod("Tiang", V3(x, 0, z), V3(x, 8.4, z), 0.5, M.Wood, C.WoodDark, { CastShadow = false })
		end
	end
	Kit.gable({ box = pen.box }, 12, 12, 8.2, 3.2, 0.6, M.Grass, C.StrawDark)
	for _, x in { -2.6, 0, 2.6 } do
		pen.seat(CF(x, 2.65, -1.4))
	end
	pen.lamp(V3(0, 7.6, 0), 0.5, 18, 0.8)
end

local function scarecrow(root, x, z)
	local pen = Kit.pen(Kit.model(root, "OrangSawah"), CF(x, G - 0.6, z) * CFrame.Angles(0, x, 0))
	pen.rod("Tiang", V3(0, 0, 0), V3(0, 6, 0), 0.3, M.Wood, C.WoodDark, DECOR)
	pen.rod("Lengan", V3(-2.6, 4.4, 0), V3(2.6, 4.4, 0), 0.3, M.Wood, C.WoodDark, DECOR)
	pen.box("Baju", V3(2.6, 2.4, 0.7), V3(0, 3.8, 0), M.Fabric, C.Red, DECOR)
	pen.ball("Kepala", 1.4, V3(0, 5.9, 0), M.Fabric, C.Straw, DECOR)
	pen.rod("Caping", V3(0, 6.4, 0), V3(0, 6.7, 0), 2.8, M.Grass, C.StrawDark, DECOR)
end

return function(root)
	local folder = Kit.folder(root, "Sawah")
	for f, field in Layout.Fields do
		local group = Kit.folder(folder, field.Name)
		for column = 0, field.Columns - 1 do
			for row = 0, field.Rows - 1 do
				local x, z = field.X + column * field.Width + field.Width / 2, field.Z + row * field.Depth + field.Depth / 2
				local plot = Kit.model(group, "Petak")
				local w, d = field.Width - 3, field.Depth - 3
				local age = (column * 3 + row * 5 + f) % 5 -- umur padi: 0 baru dibajak, 4 menguning
				Kit.box(plot, "Air", V3(w, 0.3, d), V3(x, G + 0.02, z), M.SmoothPlastic, age == 0 and C.Soil:Lerp(C.Water, 0.4) or C.Water:Lerp(C.Leaf, 0.35), { CastShadow = false, Reflectance = age < 2 and 0.16 or 0.05 })
				if age > 0 then
					local tall = 0.7 + age * 0.5
					local color = age == 4 and C.RiceGold or C.Rice:Lerp(C.Leaf, (row % 3) * 0.2)
					local lines = math.floor(d / 4.4)
					for i = 0, lines - 1 do
						local pz = z - d / 2 + (i + 0.5) * d / lines
						Kit.box(plot, "Padi", V3(w - 2, tall, 0.9), CF(x, G + 0.1 + tall / 2, pz) * CFrame.Angles((i % 2 - 0.5) * 0.24, 0, 0), M.Grass, color:Lerp(C.LeafDark, i % 2 * 0.14), DECOR)
					end
				end
				-- Pematang di sisi selatan dan timur, petak sebelahnya menutup sisi lain
				Kit.box(plot, "Pematang", V3(field.Width, 1, 2.6), V3(x, G + 0.2, z + field.Depth / 2), M.Grass, C.Leaf, { CastShadow = false })
				Kit.box(plot, "Pematang", V3(2.6, 0.96, field.Depth), V3(x + field.Width / 2, G + 0.2, z), M.Grass, C.Leaf, { CastShadow = false })
				if (column + row * 2) % 7 == 3 and age > 1 then
					scarecrow(plot, x + 6, z)
				end
			end
		end
		local h, d = field.Rows * field.Depth, field.Columns * field.Width
		Kit.box(group, "Pematang", V3(d, 1, 2.6), V3(field.X + d / 2, G + 0.2, field.Z), M.Grass, C.Leaf, { CastShadow = false })
		Kit.box(group, "Pematang", V3(2.6, 0.96, h), V3(field.X, G + 0.2, field.Z + h / 2), M.Grass, C.Leaf, { CastShadow = false })
		hut(group, CF(field.X - 9, G, field.Z + h * 0.6) * CFrame.Angles(0, -math.pi / 2, 0))
	end
end
