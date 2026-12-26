-- Copyright (C) 2026 Bagaskara Amukti Palapa
-- Bangunan pengambilan dengan lima pintu, lima bak pengendap berikut jembatan pintunya, dan Saluran Irigasi Komering.

local Kit = require(script.Parent.Kit)
local Layout = require(script.Parent.Layout)
local Rail = require(script.Parent.Rail)

local V3 = Vector3.new
local CF = CFrame.new
local M = Enum.Material
local C = Kit.Color
local G = Layout.GROUND
local I, B = Layout.Intake, Layout.Basin
local THIN = { CastShadow = false }

local function intake(root)
	local folder = Kit.folder(root, "Pengambilan")
	local body = Kit.model(folder, "Badan")
	local z0, z1 = I.First - I.Pitch / 2, I.First + (I.Count - 0.5) * I.Pitch
	for i = 0, I.Count do
		local z = z0 + i * I.Pitch
		Kit.box(body, "Pier", V3(24, 18, 5.4), V3(I.X + 2, 3.4, z), M.Concrete, C.OldConcrete)
		Kit.pole(body, "PierNose", V3(I.X - 10, -5.6, z), 18, 5.4, M.Concrete, C.OldConcrete)
	end
	Kit.box(body, "Bridge", V3(17, 1.2, z1 - z0 + 6), V3(196, G - 0.55, (z0 + z1) / 2), M.Concrete, C.Concrete)
	for i = 1, I.Count do
		local z = Layout.intakeZ(i)
		Kit.box(body, "Gate", V3(0.8, 10, I.Pitch - 5.4), V3(I.X - 5, 4.6, z), M.Metal, Color3.fromRGB(172, 74, 58))
		local model = Kit.model(folder, "RumahPintu")
		local pen = Kit.pen(model, CF(I.X - 3, G, z))
		for _, s in { -1, 1 } do
			pen.box("Leg", V3(2, 8, 1.4), V3(0, 4, s * 4), M.Concrete, C.White)
		end
		pen.box("Room", V3(7.4, 5.4, 9.6), V3(0, 10.4, 0), M.Concrete, C.White)
		pen.window(V3(0.2, 1.6, 6), V3(3.72, 11, 0), true)
		pen.window(V3(0.2, 1.6, 6), V3(-3.72, 11, 0), true)
		pen.box("RoofSlab", V3(8.6, 0.6, 10.8), V3(0, 13.4, 0), M.Concrete, C.OldConcrete)
		pen.box("RoofEdge", V3(8.9, 0.4, 11.1), V3(0, 13, 0), M.Metal, C.Blue, THIN)
		pen.rod("Screw", V3(0, 0, 0), V3(0, 7.8, 0), 0.6, M.Metal, C.Steel, THIN)
		pen.lamp(V3(4, 7.6, 0), 0.5, i % 2 == 1 and 22 or nil, 0.9)
	end
	Rail.pipe(folder, V3(188.6, G + 0.1, z0 - 3), V3(188.6, G + 0.1, z1 + 3))
	Rail.pipe(folder, V3(204, G + 0.1, z0 - 3), V3(204, G + 0.1, z1 + 3))
	local spot = Kit.hidden(folder, "SuaraAir", V3(2, 2, 2), V3(214, 8, (z0 + z1) / 2))
	Kit.sound(spot, "Aliran", "9116203162", 0.5, 18, 100)
end

local function basins(root)
	local folder = Kit.folder(root, "BakPengendap")
	for i = 1, B.Count do
		local x = Layout.basinX(i)
		local model = Kit.model(folder, "Bak" .. i)
		-- Sekat pengarah di separuh selatan bak
		for k = -2, 2 do
			Kit.box(model, "Sekat", V3(0.9, 9, B.WideSouth - B.Gate - 6), V3(x + k * 12, 1.8, (B.WideSouth + B.Gate) / 2), M.Concrete, C.OldConcrete, { CastShadow = false })
		end
		-- Bibir beton di sekeliling bak
		for _, s in { -1, 1 } do
			local lip = { V3(x + s * (B.Neck + 5), G + 0.1, B.South), V3(x + s * (B.Half + 4.4), G + 0.1, B.WideSouth), V3(x + s * (B.Half + 4.4), G + 0.1, B.WideNorth), V3(x + s * (B.Neck + 5), G + 0.1, B.North) }
			for k = 1, 3 do
				Kit.beam(model, "Bibir", lip[k], lip[k + 1], 1.2, 0.7, M.Concrete, C.Concrete, THIN)
			end
		end
		-- Deretan pintu bak: tiang, daun pintu, dan roda putar biru
		for k = 0, 6 do
			local gx = x - B.Half + 2 + k * (B.Half * 2 - 4) / 6
			Kit.box(model, "TiangPintu", V3(1.4, 14, 3), V3(gx, 5, B.Gate), M.Concrete, C.OldConcrete)
			if k < 6 then
				local mid = gx + (B.Half - 2) / 6
				Kit.box(model, "DaunPintu", V3((B.Half * 2 - 4) / 6 - 1.4, 7, 0.5), V3(mid, 4.6, B.Gate), M.Metal, C.Blue, THIN)
				Kit.box(model, "RangkaPintu", V3(0.5, 4.4, 0.5), V3(mid, G + 2.4, B.Gate + 1.6), M.Metal, C.Blue, THIN)
				Kit.rod(model, "RodaPutar", V3(mid, G + 3.6, B.Gate + 1), V3(mid, G + 3.6, B.Gate + 1.24), 1.5, M.Metal, C.RoofBlue, THIN)
			end
		end
	end
	-- Jembatan jalan kaki yang melintasi kelima bak
	local x0, x1 = Layout.basinX(1) - B.Half - 9, Layout.basinX(B.Count) + B.Half + 9
	Kit.box(folder, "Titian", V3(x1 - x0, 0.8, 5), V3((x0 + x1) / 2, G + 0.2, B.Gate - 1), M.Concrete, C.Concrete)
	Rail.pipe(folder, V3(x0, G + 0.6, B.Gate - 3.4), V3(x1, G + 0.6, B.Gate - 3.4), { NoKerb = true, Gap = 16, Post = C.Post })
	Rail.pipe(folder, V3(x0, G + 0.6, B.Gate + 2.4), V3(x1, G + 0.6, B.Gate + 2.4), { NoKerb = true, Gap = 16, Post = C.Post })

	-- Jembatan kecil di mulut dan di ujung bak
	for i = 1, B.Count do
		local x = Layout.basinX(i)
		local southZ = Layout.at(0, 8 + (x - 360) / 384 * 12).Y
		for _, row in { { southZ, 5 }, { B.Bridge, 5.6 } } do
			Kit.box(folder, "Jembatan", V3(26, 1, row[2] * 2), V3(x, G - 0.42, row[1]), M.Concrete, C.Concrete, THIN)
			for _, s in { -1, 1 } do
				Rail.pipe(folder, V3(x - 12, G + 0.1, row[1] + s * row[2]), V3(x + 12, G + 0.1, row[1] + s * row[2]), { Gap = 8, NoKerb = true })
			end
		end
	end
	for _, i in { 1, 3, 5 } do
		local spot = Kit.hidden(folder, "SuaraAir", V3(2, 2, 2), V3(Layout.basinX(i), 7, B.Gate))
		Kit.sound(spot, "Aliran", "9116203162", 0.4, 16, 80)
	end
end

local function channel(root)
	local folder = Kit.folder(root, "SaluranIrigasi")
	local points = Layout.Canal.Points
	for i = 1, #points - 1 do
		local a, b = points[i], points[i + 1]
		local unit = (b - a).Unit
		for _, s in { -1, 1 } do
			local shift = V3(-unit.Y, 0, unit.X) * s * (Layout.Canal.Half + 9.6)
			Kit.beam(folder, "Bibir", V3(a.X, G + 0.05, a.Y) + shift, V3(b.X, G + 0.05, b.Y) + shift, 1.4, 0.8, M.Concrete, C.Concrete, THIN)
		end
	end
	-- Jembatan kampung menyeberangi saluran induk ke sawah utara
	for _, x in { 610, 930 } do
		local model = Kit.model(folder, "JembatanSaluran")
		local z = x == 610 and -556 or -587
		local pen = Kit.pen(model, CF(x, G, z))
		pen.box("Deck", V3(12, 1.2, 62), V3(0, 0.3, 0), M.Concrete, C.Concrete)
		for _, s in { -1, 1 } do
			pen.box("Pile", V3(10, 18, 2), V3(0, -8, s * 9), M.Concrete, C.OldConcrete)
		end
		Rail.pipe(model, pen.point(V3(-5.6, 0.9, -30)), pen.point(V3(-5.6, 0.9, 30)), { Post = C.Post })
		Rail.pipe(model, pen.point(V3(5.6, 0.9, -30)), pen.point(V3(5.6, 0.9, 30)), { Post = C.Post })
	end
	local spot = Kit.hidden(folder, "SuaraAir", V3(2, 2, 2), V3(610, 7, -556))
	Kit.sound(spot, "Aliran", "9116203162", 0.4, 18, 110)
end

return function(root)
	intake(root)
	basins(root)
	channel(root)
end
