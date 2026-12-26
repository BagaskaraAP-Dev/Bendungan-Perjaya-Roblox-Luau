-- Copyright (C) 2026 Bagaskara Amukti Palapa
-- Menata kampung di sepanjang Jalan Martapura - Belitang, kompleks perumahan bendung, masjid, pos ronda, dan tempat usaha.

local Houses = require(script.Parent.Houses)
local Kit = require(script.Parent.Kit)
local Layout = require(script.Parent.Layout)
local Plot = require(script.Parent.Plot)
local Roads = require(script.Parent.Roads)
local Shape = require(script.Parent.Shape)
local Shops = require(script.Parent.Shops)

local V3 = Vector3.new
local CF = CFrame.new
local M = Enum.Material
local C = Kit.Color
local G = Layout.GROUND
local rgb = Color3.fromRGB
local THIN = { CastShadow = false }

local PAINT = {
	panggung = { rgb(150, 176, 160), rgb(196, 176, 140), rgb(126, 150, 164) },
	tembok = { rgb(236, 218, 186), rgb(176, 206, 188), rgb(232, 196, 178), rgb(200, 210, 224) },
	pilar = { rgb(226, 130, 76), rgb(238, 206, 128) },
	papan = { rgb(156, 126, 92), rgb(130, 152, 138) },
}
-- Urutan tipe di sepanjang jalan, dibuat berselang-seling seperti aslinya: lama dan baru berdampingan
local ORDER = { "panggung", "tembok", "papan", "panggung", "pilar", "tembok", "panggung", "papan", "tembok" }

local SIZE = 0.85 -- rumah warga sedikit diperkecil supaya sepadan dengan avatarnya

local function facing(point, target)
	return CFrame.lookAt(V3(point.X, G, point.Y), V3(target.X, G, target.Y))
end

local function mosque(root, at)
	local model = Kit.model(root, "Masjid")
	local pen = Kit.pen(model, at)
	local green = rgb(58, 128, 92)
	pen.box("Pondasi", V3(34, 1.4, 34), V3(0, 0.7, 0), M.CeramicTiles, C.Cream)
	pen.box("Dinding", V3(26, 12, 22), V3(0, 7.4, 3), M.Plaster, C.White)
	pen.box("Teras", V3(30, 1, 11), V3(0, 11, -11), M.Plaster, C.White)
	for i = -2, 2 do
		pen.rod("Pilar", V3(i * 6.6, 1.4, -15.4), V3(i * 6.6, 10.6, -15.4), 1.2, M.Plaster, C.White)
	end
	for _, x in { -8, 0, 8 } do
		pen.box("Pintu", V3(4.2, 7.4, 0.3), V3(x, 5.1, -8.1), M.Wood, green, THIN)
		pen.rod("Lengkung", V3(x, 8.8, -8.3), V3(x, 8.8, -8), 4.2, M.Wood, green, THIN)
	end
	for _, s in { -1, 1 } do
		for _, z in { -2, 5, 11 } do
			pen.window(V3(0.2, 5, 2.4), V3(s * 13.05, 7.4, z))
		end
	end
	pen.box("Atap", V3(28, 1, 24), V3(0, 13.8, 3), M.Concrete, green)
	pen.box("Leher", V3(10, 2.4, 10), V3(0, 15.4, 3), M.Plaster, C.White)
	pen.ball("Kubah", 11, V3(0, 18.4, 3), M.Metal, green)
	pen.rod("Tiang", V3(0, 23.6, 3), V3(0, 26.6, 3), 0.3, M.Metal, C.Gold, THIN)
	pen.rod("Menara", V3(17.5, 0, -8), V3(17.5, 30, -8), 3.4, M.Plaster, C.White)
	pen.rod("Balkon", V3(17.5, 24, -8), V3(17.5, 25, -8), 5.4, M.Plaster, green)
	pen.ball("KubahMenara", 4, V3(17.5, 30.6, -8), M.Metal, green)
	pen.lamp(V3(-6, 10, -11), 0.8, 24, 1)
	pen.lamp(V3(6, 10, -11), 0.8)
	pen.lamp(V3(17.5, 25.6, -5.4), 0.7)
end

-- Pos ronda: bale beratap dengan kentongan
local function guardPost(root, at)
	local model = Kit.model(root, "PosRonda")
	local pen = Kit.pen(model, at)
	pen.box("Bale", V3(10, 0.5, 8), V3(0, 2.2, 0), M.WoodPlanks, C.WoodPale)
	for _, x in { -4.6, 4.6 } do
		for _, z in { -3.6, 3.6 } do
			pen.box("Tiang", V3(0.6, 8.6, 0.6), V3(x, 4.3, z), M.Wood, C.WoodDark, THIN)
		end
	end
	pen.box("Dinding", V3(10, 2.6, 0.3), V3(0, 3.7, 3.7), M.WoodPlanks, C.Wood)
	for _, x in { -4.8, 4.8 } do
		pen.box("Dinding", V3(0.3, 1.8, 7), V3(x, 3.3, 0), M.WoodPlanks, C.Wood, THIN)
	end
	Kit.gable({ box = pen.box }, 13, 12, 8.4, 3, 0.4, M.Slate, C.TileOld)
	local kentongan = pen.rod("Kentongan", V3(3.4, 4.6, -4.2), V3(3.4, 7.8, -4.2), 0.9, M.Wood, C.Wood, THIN)
	Kit.prompt(kentongan, "Kentongan", "Pukul", "Kentongan", 8)
	for _, x in { -3, 0, 3 } do
		pen.seat(CF(x, 2.3, 0.6))
	end
	local board = pen.box("Papan", V3(6, 1.3, 0.2), V3(-1.4, 7.6, -4.1), M.SmoothPlastic, C.Leaf, THIN)
	Kit.write(board, Enum.NormalId.Front, { { "POS RONDA", 1 } })
	pen.lamp(V3(0, 7.8, 0), 0.6, 20, 1)
end

return function(root)
	local folder = Kit.folder(root, "Kampung")
	local count = 0
	local function put(kind, frame)
		count += 1
		local model = Kit.model(folder, "Rumah" .. count)
		local paints = PAINT[kind]
		Houses[kind](Kit.pen(model, frame), paints and paints[count % #paints + 1])
		model.WorldPivot = frame
		model:ScaleTo(SIZE)
		Plot.circle(frame.X, frame.Z, kind == "dinas" and 11 or 17)
		-- Jalan masuk dari tepi jalan ke teras
		local reach = kind == "dinas" and 21 or 30
		local depth = (kind == "dinas" and 8 or 11) * SIZE
		local pave = count % 3 == 0 and M.Concrete or M.Ground
		Kit.box(model, "JalanMasuk", V3(6, 0.3, reach - depth), frame * CF(0, 0.02, -(reach + depth) / 2), pave, pave == M.Concrete and C.Concrete or C.Soil, THIN)
	end

	local road = Layout.Road.JalanRaya
	local step = 0
	for _, side in { 38, -36 } do
		for _, spot in Roads.along(road, 170, side, side > 0 and 96 or 60) do
			local p, unit = spot[1], spot[2]
			step += 1
			-- Sisi timur dekat bendung dipakai masjid, taman, dan warung
			local taken = side < 0 and p.Y > -96 and p.Y < 200
			local inside = p.X > Layout.MIN.X + 24 and p.Y > Layout.MIN.Y + 24 and p.Y < Layout.MAX.Y - 24
			if not taken and inside and Plot.free(p.X, p.Y, 15) and Shape.dry(p.X, p.Y, 17) then
				local target = Vector2.new(p.X + unit.Y * side, p.Y - unit.X * side)
				put(ORDER[step % #ORDER + 1], facing(p, target))
			end
		end
	end

	for i, spot in Roads.along(Layout.Road.JalanKompleks, 44, 0, 300) do
		for _, side in { -26, 26 } do
			local p, unit = spot[1], spot[2]
			local q = Vector2.new(p.X - unit.Y * side, p.Y + unit.X * side)
			if i <= 2 and Shape.dry(q.X, q.Y, 12) and Shape.road(q.X, q.Y) > 20 then
				put("dinas", facing(q, p))
			end
		end
	end

	mosque(folder, CF(-270, G, -56) * CFrame.Angles(0, math.pi / 2, 0))
	for name, spot in { minimarket = { -295, -228, 1 }, fruit = { -362, -16, -1 }, halte = { -321, -122, 1 } } do
		local model = Kit.model(folder, name == "minimarket" and "KomeringMart" or name == "fruit" and "TokoBuah" or "Halte")
		Shops[name](Kit.pen(model, CF(spot[1], G, spot[2]) * CFrame.Angles(0, spot[3] * math.pi / 2, 0)))
	end
	guardPost(folder, CF(-314, G, 164) * CFrame.Angles(0, math.pi / 2, 0))
	for i, item in { { "Warung Sore", -312, 34, math.pi / 2 }, { "Warung Tepi Bendung", -202, 140, -math.pi / 2 }, { "Warung Jajan", -316, 128, math.pi / 2 } } do
		local model = Kit.model(folder, "Warung" .. i)
		Houses.warung(Kit.pen(model, CF(item[2], G, item[3]) * CFrame.Angles(0, item[4], 0)), item[1])
	end
end
