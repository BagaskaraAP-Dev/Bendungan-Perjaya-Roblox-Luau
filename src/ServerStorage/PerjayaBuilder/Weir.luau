-- Copyright (C) 2026 Bagaskara Amukti Palapa
-- Bendung Perjaya: tujuh bukaan utama, tiga pintu pembilas, rumah katrol, jalan di atasnya, kolam olakan, dan air terjunnya.

local Kit = require(script.Parent.Kit)
local Layout = require(script.Parent.Layout)
local Rail = require(script.Parent.Rail)

local V3 = Vector3.new
local CF = CFrame.new
local M = Enum.Material
local C = Kit.Color
local W = Layout.Weir
local DECK, HULU, HILIR = Layout.DECK, Layout.HULU, Layout.HILIR
local THIN = { CastShadow = false }
local MIST = "rbxasset://textures/particles/smoke_main.dds"

local GATE = Color3.fromRGB(172, 74, 58)
local OPEN = { [2] = 0.45, [3] = 1, [4] = 1, [5] = 0.7, [6] = 0.3 } -- bukaan utama yang mengalir, 1 = paling deras
local VIEW = 8 -- pilar yang rumah katrolnya bisa dinaiki

local function pierX()
	local list = {}
	for i = 0, W.Main do
		table.insert(list, W.West + (W.Split - W.West) * i / W.Main)
	end
	for i = 1, W.Flush do
		table.insert(list, W.Split + (W.East - W.Split) * i / W.Flush)
	end
	return list
end

local function pier(parent, x)
	Kit.box(parent, "Pier", V3(5, 29, 47), V3(x, -1.5, -9.5), M.Concrete, C.OldConcrete)
	Kit.pole(parent, "PierNose", V3(x, -16, 14), 29, 5, M.Concrete, C.OldConcrete)
	Kit.box(parent, "PierCap", V3(6, 1, 12), V3(x, DECK - 0.6, 5), M.Concrete, C.Concrete)
end

-- Kotak beton putih yang menjorok di atas batang pilar, berjendela panjang
local function hoist(parent, x, open)
	local model = Kit.model(parent, "RumahKatrol")
	local pen = Kit.pen(model, CF(x, DECK, 3))
	pen.box("Stem", V3(7, 9, 8), V3(0, 4.5, 0), M.Concrete, C.White)
	for _, s in { -1, 1 } do
		pen.wedge("Haunch", V3(12, 1.6, 2.4), CF(0, 9.4, s * 4.9) * CFrame.Angles(0, s == 1 and 0 or math.pi, math.pi), M.Concrete, C.White, THIN)
	end
	pen.box("Floor", V3(13, 0.8, 12), V3(0, 10.2, 0), M.Concrete, C.White)
	local roof = pen.box("RoofSlab", V3(14, 0.6, 13), CF(0, 18.4, 0) * CFrame.Angles(0.04, 0, 0), M.Concrete, C.OldConcrete)
	roof.Name = "RoofSlab"
	pen.box("RoofEdge", V3(14.3, 0.5, 13.3), CF(0, 18.05, 0) * CFrame.Angles(0.04, 0, 0), M.Metal, C.Blue, THIN)
	if open then
		-- Bisa dimasuki: dinding setengah tinggi, tiang sudut, dan pintu di timur
		for _, s in { -1, 1 } do
			pen.box("Wall", V3(13, 3, 0.6), V3(0, 12.1, s * 5.7), M.Concrete, C.White)
			pen.box("Lintel", V3(13, 1.4, 0.6), V3(0, 17.2, s * 5.7), M.Concrete, C.White, THIN)
			for _, x2 in { -6.2, 0, 6.2 } do
				pen.box("Mullion", V3(0.6, 3, 0.6), V3(x2, 15, s * 5.7), M.Concrete, C.White, THIN)
			end
		end
		pen.box("Wall", V3(0.6, 7.4, 10.8), V3(-6.2, 14.3, 0), M.Concrete, C.White)
		pen.box("Wall", V3(0.6, 7.4, 3.4), V3(6.2, 14.3, -3.7), M.Concrete, C.White)
		pen.box("Wall", V3(0.6, 7.4, 2.4), V3(6.2, 14.3, 4.2), M.Concrete, C.White)
		pen.box("Winch", V3(3.4, 2.2, 2), V3(-3.4, 11.7, 0), M.Metal, C.Steel)
		pen.rod("Drum", V3(-5.2, 12.6, 0), V3(-1.6, 12.6, 0), 1.9, M.Metal, C.Rust)
		pen.lamp(V3(1.5, 17, 0), 0.8, 18, 1)
		-- Tangga luar dari geladak
		for i = 1, 13 do
			pen.box("Step", V3(1.3, 0.4, 3.6), V3(20.4 - i * 1.05, i * 0.81 - 0.2, 0.5), M.Metal, C.Tin, THIN)
		end
		for _, z in { -1.4, 2.4 } do
			pen.beam("StairRail", V3(20.4, 3, z), V3(7, 13.4, z), 0.2, 0.2, M.Metal, C.White, THIN)
		end
		pen.box("Landing", V3(8, 0.8, 15), V3(23, -0.4, -1.2), M.Concrete, C.Concrete)
		for _, z in { 6.2 } do
			pen.beam("LandingRail", V3(19, 3, z), V3(27, 3, z), 0.25, 0.25, M.Metal, C.White, THIN)
			pen.box("LandingGuard", V3(8, 3.2, 0.4), V3(23, 1.6, z), M.SmoothPlastic, C.White, { Transparency = 1, CastShadow = false })
		end
		pen.beam("LandingRail", V3(27, 3, -8), V3(27, 3, 6.2), 0.25, 0.25, M.Metal, C.White, THIN)
		pen.box("LandingGuard", V3(0.4, 3.2, 14.4), V3(27, 1.6, -0.9), M.SmoothPlastic, C.White, { Transparency = 1, CastShadow = false })
	else
		pen.box("House", V3(13, 7.4, 12), V3(0, 14.2, 0), M.Concrete, C.White)
		for _, s in { -1, 1 } do
			pen.window(V3(8, 2, 0.2), V3(0.6, 15.2, s * 6.02), true)
			for _, x2 in { -1.4, 0.6, 2.6 } do
				pen.box("Frame", V3(0.2, 2, 0.3), V3(x2, 15.2, s * 6.04), M.Metal, C.Steel, THIN)
			end
			pen.window(V3(0.2, 2, 2.4), V3(s * 6.52, 15.2, -2), true)
		end
	end
	pen.lamp(V3(-3, 9.9, -6.2), 0.5)
	pen.lamp(V3(3, 9.9, -6.2), 0.5)
	return model
end

-- Air yang melimpas: lembar air melengkung ditutup beberapa jalur buih yang bergerak
local function spill(parent, x, width, power)
	local model = Kit.model(parent, "Limpasan")
	local top = HULU - 0.15
	local glass = { CanCollide = false, CanQuery = false, CastShadow = false, Transparency = 0.12, Reflectance = 0.06 }
	local path = { V3(x, top, W.Gate + 0.4), V3(x, top - 1.6 - power, W.Gate - 3), V3(x, -3.4, W.Gate - 8), V3(x, -5.4, W.Gate - 14), V3(x, HILIR + 0.35, W.Gate - 25) }
	for i = 1, #path - 1 do
		local a, b = path[i], path[i + 1]
		Kit.beam(model, "Sheet", a, b + (b - a).Unit * 0.6, width, 0.7, M.SmoothPlastic, i < 3 and C.Water or C.Foam:Lerp(C.Water, 0.35), glass)
	end
	local holder = Kit.hidden(model, "FoamHolder", V3(1, 1, 1), V3(x, top, W.Gate))
	local lanes = math.max(2, math.round(width / 8))
	for lane = 1, lanes do
		local lx = x + ((lane - 0.5) / lanes - 0.5) * width
		local a, b, c = Instance.new("Attachment"), Instance.new("Attachment"), Instance.new("Attachment")
		a.Parent, b.Parent, c.Parent = holder, holder, holder
		-- Sumbu X attachment jadi arah lengkung beam, sumbu Y arah lebarnya
		a.WorldCFrame = CFrame.fromMatrix(V3(lx, top + 0.3, W.Gate - 0.6), V3(0, 0, -1), V3(1, 0, 0))
		b.WorldCFrame = CFrame.fromMatrix(V3(lx, -4.9, W.Gate - 13), V3(0, -0.5, -1).Unit, V3(1, 0, 0))
		c.WorldCFrame = CFrame.fromMatrix(V3(lx, HILIR + 0.5, W.Gate - 25 - 34 * power), V3(0, 0, -1), V3(1, 0, 0))
		for i, pair in { { a, b, 7, 1.5 }, { b, c, 2, 1.1 } } do
			local beam = Instance.new("Beam")
			beam.Attachment0, beam.Attachment1 = pair[1], pair[2]
			beam.CurveSize0, beam.CurveSize1 = pair[3], pair[3]
			beam.Width0, beam.Width1 = width / lanes + 1.5, width / lanes + 2.5
			beam.Texture = MIST
			beam.TextureLength = 9
			beam.TextureMode = Enum.TextureMode.Static
			beam.TextureSpeed = pair[4] * (0.7 + power * 0.5)
			beam.Color = ColorSequence.new(Color3.fromRGB(250, 246, 234))
			beam.Transparency = i == 1 and NumberSequence.new(0.35 - power * 0.2, 0.1) or NumberSequence.new(0.1, 1)
			beam.LightInfluence = 1
			beam.Segments = 8
			beam.Parent = holder
			Kit.tag(beam, "WaterFx")
		end
	end
	local mist = Kit.hidden(model, "Mist", V3(width, 1, 8), V3(x, HILIR + 1, W.Road[1] - 3))
	local spray = Instance.new("ParticleEmitter")
	spray.Texture = MIST
	spray.Rate = 5 + 9 * power
	spray.Lifetime = NumberRange.new(1, 1.9)
	spray.Speed = NumberRange.new(2, 5)
	spray.SpreadAngle = Vector2.new(40, 40)
	spray.Acceleration = V3(0, -3, -2)
	spray.Size = NumberSequence.new(2.5, 7)
	spray.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.75), NumberSequenceKeypoint.new(0.3, 0.6), NumberSequenceKeypoint.new(1, 1) })
	spray.Color = ColorSequence.new(Color3.fromRGB(246, 242, 232))
	spray.LightInfluence = 1
	spray.Parent = mist
	Kit.tag(spray, "WaterFx")
end

local function deck(parent)
	local mid, size = (W.Road[1] + W.Road[2]) / 2, W.Road[2] - W.Road[1]
	local lane = W.Road[2] - 1 - W.Walk
	local center = W.Walk + lane / 2
	-- Empat ruas supaya bagian yang jauh tidak ikut dimuat
	for i = 0, 3 do
		local x = W.West + (W.East - W.West) * (i + 0.5) / 4
		local long = (W.East - W.West) / 4
		Kit.box(parent, "Deck", V3(long, 1.8, size), V3(x, DECK - 0.9, mid), M.Concrete, C.Concrete)
		Kit.box(parent, "Trotoar", V3(long, 0.5, W.Walk - W.Road[1]), V3(x, DECK + 0.25, (W.Walk + W.Road[1]) / 2), M.Pavement, C.Concrete, THIN)
		Kit.box(parent, "Aspal", V3(long, 0.12, lane), V3(x, DECK + 0.04, center), M.Asphalt, C.Asphalt, THIN)
	end
	for i = 0, 21 do
		Kit.box(parent, "Dash", V3(5, 0.06, 0.35), V3(W.West + 6 + i * 16, DECK + 0.12, center), M.SmoothPlastic, C.Line, { CastShadow = false, CanCollide = false, CanQuery = false })
	end
	for _, s in { -1, 1 } do
		-- Tanjakan ke jalan di darat
		local edge = s == -1 and W.West or W.East
		local a, b = V3(edge, DECK - 0.5, mid), V3(edge + s * 30, Layout.GROUND - 0.28, mid)
		Kit.beam(parent, "Ramp", a, b, size, 1, M.Concrete, C.Concrete)
		local rise = V3(0, 0.12, center - mid)
		Kit.beam(parent, "Aspal", a + rise, b + rise, lane, 1, M.Asphalt, C.Asphalt, THIN)
		Rail.endWall(parent, CF(edge + s * 34, Layout.GROUND, W.Road[1] - 1) * CFrame.Angles(0, math.pi / 2, 0), 9)
		Rail.endWall(parent, CF(edge + s * 34, Layout.GROUND, W.Road[2] + 1) * CFrame.Angles(0, math.pi / 2, 0), 9)
	end
	local north, south = W.Road[1] + 0.5, W.Road[2] - 0.4
	Rail.pipe(parent, V3(W.West - 28, DECK - 1.2, north), V3(W.West, DECK, north))
	Rail.pipe(parent, V3(W.West, DECK, north), V3(-46, DECK, north))
	Rail.pipe(parent, V3(-46, DECK, north), V3(W.Split, DECK, north))
	Rail.fence(parent, V3(W.Split, DECK, north), V3(W.East + 4, DECK, north))
	Rail.pipe(parent, V3(W.East + 4, DECK, north), V3(W.East + 28, DECK - 1.4, north))
	-- Sisi hulu berjeruji, dengan bukaan ke tangga rumah katrol
	local gap = pierX()[VIEW]
	Rail.fence(parent, V3(W.West, DECK, south), V3(-46, DECK, south))
	Rail.fence(parent, V3(-46, DECK, south), V3(gap + 19, DECK, south))
	Rail.fence(parent, V3(gap + 27, DECK, south), V3(W.East, DECK, south))
	for i = 0, 6 do
		local x = W.West + 14 + (W.East - W.West - 28) * i / 6
		local model = Kit.model(parent, "LampuBendung")
		local pen = Kit.pen(model, CF(x, DECK, north - 0.8))
		pen.rod("Pole", V3(0, 0, 0), V3(0, 13, 0), 0.4, M.Metal, C.Tin)
		pen.rod("Arm", V3(0, 12.8, 0), V3(0, 14.4, 6.4), 0.28, M.Metal, C.Tin)
		pen.box("Head", V3(0.7, 0.35, 1.7), V3(0, 14.4, 6.9), M.Metal, C.Tin, THIN)
		pen.lamp(V3(0, 14.1, 6.9), 0.7, 34, 1.2)
	end
end

local function banks(parent)
	for _, s in { -1, 1 } do
		local x = s == -1 and W.West + 1 or W.East - 1
		Kit.box(parent, "BankWall", V3(5, 26, 112), V3(x, -0.6, -76), M.Concrete, C.OldConcrete)
		if s == -1 then
			Kit.box(parent, "BankWall", V3(5, 22, 122), V3(x, 1.4, 67), M.Concrete, C.OldConcrete)
			Rail.pipe(parent, V3(x, 12.4, 8), V3(x, 12.4, 128), { Post = C.Post })
		else
			Kit.box(parent, "BankWall", V3(5, 22, 30), V3(x, 1.4, 21), M.Concrete, C.OldConcrete)
		end
	end
	Rail.pipe(parent, V3(W.East + 1, 12.4, W.Road[1] - 3), V3(W.East + 1, 12.4, -130), { Post = C.Post })
	-- Tebing beton bergaris di hilir timur
	for i = 0, 13 do
		local z = -136 - i * 7
		local center, half = Layout.river(z)
		local top = V3(center + half + 6, 12.4, z)
		Kit.beam(parent, "Rib", top, V3(center + half - 22, -9, z), 1.2, 1.2, M.Concrete, C.OldConcrete)
	end
	-- Undakan beton di hilir barat, tempat turun ke air
	for i = 0, 14 do
		Kit.box(parent, "Undakan", V3(3, 3.2, 46), V3(W.West + 1 + i * 2.4, 11 - i * 1.28, -160), M.Concrete, i % 2 == 0 and C.Concrete or C.OldConcrete)
	end
end

-- Tali pelampung jingga di hulu, batas aman untuk sampan
local function buoys(parent)
	local model = Kit.model(parent, "Pelampung")
	local before
	for i = 0, 28 do
		local x = W.West + 6 + i * (W.Split - W.West - 12) / 28
		local p = V3(x, HULU + 0.15 , 30 + math.sin(i / 28 * math.pi) * 14)
		if i % 2 == 0 then
			Kit.ball(model, "Bola", 1.7, p, M.SmoothPlastic, Color3.fromRGB(232, 112, 40), { CanCollide = false, CastShadow = false })
		end
		if before then
			Kit.beam(model, "Tali", before, p, 0.2, 0.2, M.Fabric, C.White, { CanCollide = false, CanQuery = false, CastShadow = false })
		end
		before = p
	end
end

local function pool(parent)
	-- Tembok pembagi di hilir dan hulu
	Kit.box(parent, "Divider", V3(3, 18, 132), V3(W.Split, -11, -86), M.Concrete, C.OldConcrete)
	Kit.box(parent, "DividerCap", V3(3.6, 0.6, 132), V3(W.Split, -1.9, -86), M.Concrete, C.Concrete, THIN)
	Kit.box(parent, "Divider", V3(1.8, 14, 84), V3(W.Split, 0.6, 58), M.Concrete, C.OldConcrete)
	local random = Random.new(11)
	local function rocks(count, x0, x1, spread, big)
		for _ = 1, count do
			local size = V3(random:NextNumber(2.6, big), random:NextNumber(2, big * 0.7), random:NextNumber(2.4, big))
			local p = V3(random:NextNumber(x0, x1), HILIR + random:NextNumber(-1.8, 1.4), W.Rocks + random:NextNumber(-spread, spread))
			Kit.box(parent, "Batu", size, CF(p) * CFrame.Angles(random:NextNumber(0, 6), random:NextNumber(0, 6), random:NextNumber(0, 6)), M.Slate, Color3.fromRGB(88, 88, 92):Lerp(Color3.fromRGB(118, 112, 106), random:NextNumber()), { CastShadow = size.X > 5 })
		end
	end
	rocks(34, 46, 118, 14, 7.5)
	rocks(16, -172, -132, 9, 6.5)
	rocks(18, -120, 40, 6, 5)
	-- Buih yang memanjang di sela batu
	local holder = Kit.hidden(parent, "RiffleHolder", V3(1, 1, 1), V3(0, HILIR, W.Rocks))
	for i = 0, 11 do
		local x = -160 + i * 17.5 + random:NextNumber(-4, 4)
		local a, b = Instance.new("Attachment"), Instance.new("Attachment")
		a.Parent, b.Parent = holder, holder
		a.WorldCFrame = CFrame.fromMatrix(V3(x, HILIR + 0.4, W.Rocks + 12), V3(0, 0, -1), V3(1, 0, 0))
		b.WorldCFrame = CFrame.fromMatrix(V3(x + random:NextNumber(-8, 8), HILIR + 0.35, W.Rocks - 34), V3(0, 0, -1), V3(1, 0, 0))
		local beam = Instance.new("Beam")
		beam.Attachment0, beam.Attachment1 = a, b
		beam.Width0, beam.Width1 = 15, 21
		beam.Texture = MIST
		beam.TextureLength, beam.TextureMode, beam.TextureSpeed = 14, Enum.TextureMode.Static, 0.6
		beam.Color = ColorSequence.new(Color3.fromRGB(244, 238, 222))
		beam.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.8), NumberSequenceKeypoint.new(0.35, 0.3), NumberSequenceKeypoint.new(1, 1) })
		beam.LightInfluence = 1
		beam.Parent = holder
		Kit.tag(beam, "WaterFx")
	end
	for _, x in { -90, -20, 50 } do
		local spot = Kit.hidden(parent, "SuaraAir", V3(2, 2, 2), V3(x, HILIR + 3, -24))
		Kit.sound(spot, "Gemuruh", "9126195224", 0.42, 26, 190)
	end
end

return function(root)
	local folder = Kit.folder(root, "Bendung")
	local piers = pierX()
	local body = Kit.model(folder, "Badan")
	for i, x in piers do
		pier(body, x)
		hoist(folder, x, i == VIEW)
		local after = piers[i + 1]
		if after then
			local mid, width = (x + after) / 2, after - x - 5
			local flush = i > W.Main
			local power = not flush and OPEN[i]
			local top = power and HULU - 1.4 - power * 2.4 or HULU + 0.9
			Kit.box(body, "Gate", V3(width, top + 7, 1), V3(mid, (top - 7) / 2, W.Gate - 0.2), M.Metal, GATE)
			for k = 1, 3 do
				Kit.box(body, "GateRib", V3(width, 0.6, 0.8), V3(mid, -6 + k * (top + 5) / 3.2, W.Gate - 1), M.Metal, GATE:Lerp(Color3.new(), 0.25), THIN)
			end
			if power then
				spill(folder, mid, width, power)
			end
			-- Balok baja penghubung antar rumah katrol
			local free = after - x - 13
			if i ~= VIEW then
				Kit.box(body, "Girder", V3(free + 0.6, 1.5, 1.8), V3(mid, DECK + 10.4, 4), M.Metal, C.Steel)
				for _, y in { 13, 14.4 } do
					Kit.box(body, "GirderRail", V3(free + 0.6, 0.18, 0.18), V3(mid, DECK + y, 4.8), M.Metal, C.White, THIN)
				end
			end
		end
	end
	deck(folder)
	buoys(folder)
	banks(folder)
	pool(folder)

	-- Rangka baja penahan balok sekat di depan pintu pembilas
	local gantry = Kit.model(folder, "RangkaSekat")
	for i = W.Main + 1, #piers do
		Kit.box(gantry, "Column", V3(1.8, 24, 1.8), V3(piers[i], 6, W.Road[1] - 3), M.Concrete, C.Concrete)
		Kit.box(gantry, "Bracket", V3(1.2, 1, 6), V3(piers[i], 17.6, W.Road[1] - 4.4), M.Metal, C.Steel, THIN)
	end
	for _, y in { 0, 1.5 } do
		Kit.box(gantry, "Stoplog", V3(W.East - W.Split, 0.9, 0.9), V3((W.East + W.Split) / 2, 18.8 + y, W.Road[1] - 5 - y), M.Metal, C.Blue)
	end
end
