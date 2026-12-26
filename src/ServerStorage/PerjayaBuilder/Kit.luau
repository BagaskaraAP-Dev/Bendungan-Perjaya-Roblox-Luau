-- Copyright (C) 2026 Bagaskara Amukti Palapa
-- Alat bangun: balok, baji, tabung, bola, tulisan, lampu, kursi, dan tombol. Tanpa Union, supaya ringan di HP.

local CollectionService = game:GetService("CollectionService")

local Kit = {}

local rgb = Color3.fromRGB
local M = Enum.Material
Kit.Color = {
	Concrete = rgb(172, 168, 160), OldConcrete = rgb(146, 142, 134), White = rgb(228, 228, 224), Cream = rgb(236, 222, 196),
	Blue = rgb(56, 112, 196), RoofBlue = rgb(44, 102, 190), Kerb = rgb(228, 170, 84), Post = rgb(224, 180, 146),
	Steel = rgb(66, 68, 74), Asphalt = rgb(76, 76, 80), Line = rgb(226, 224, 214), Rust = rgb(142, 96, 70),
	Tile = rgb(166, 86, 58), TileOld = rgb(138, 82, 62), Tin = rgb(158, 156, 152), Wood = rgb(126, 88, 58), WoodDark = rgb(92, 64, 44), WoodPale = rgb(176, 138, 98),
	Straw = rgb(212, 178, 102), StrawDark = rgb(176, 140, 74), Leaf = rgb(86, 128, 58), LeafDark = rgb(62, 98, 48), Palm = rgb(94, 134, 62),
	Trunk = rgb(128, 108, 84), Glass = rgb(120, 150, 170), Lamp = rgb(255, 224, 168), Red = rgb(186, 52, 42), Gold = rgb(236, 190, 64),
	Water = rgb(150, 132, 92), Foam = rgb(236, 230, 214), Soil = rgb(120, 92, 64), Rice = rgb(118, 160, 62), RiceGold = rgb(196, 172, 84),
}

local PART_DEFAULTS = { Anchored = true, CanTouch = false, TopSurface = Enum.SurfaceType.Smooth, BottomSurface = Enum.SurfaceType.Smooth }
local SMALL = 3.2 -- sisi terpanjang di bawah ini tidak membuat bayangan

local function finish(part, parent, name, size, at, material, color, props)
	for key, value in PART_DEFAULTS do
		part[key] = value
	end
	part.Name = name
	part.Size = size
	part.CFrame = typeof(at) == "CFrame" and at or CFrame.new(at)
	part.Material = material
	part.Color = color
	part.CastShadow = math.max(size.X, size.Y, size.Z) > SMALL
	for key, value in props or {} do
		part[key] = value
	end
	part.Parent = parent
	return part
end

function Kit.box(parent, name, size, at, material, color, props)
	return finish(Instance.new("Part"), parent, name, size, at, material, color, props)
end

function Kit.wedge(parent, name, size, at, material, color, props)
	return finish(Instance.new("WedgePart"), parent, name, size, at, material, color, props)
end

function Kit.corner(parent, name, size, at, material, color, props)
	return finish(Instance.new("CornerWedgePart"), parent, name, size, at, material, color, props)
end

function Kit.ball(parent, name, diameter, at, material, color, props)
	local part = Instance.new("Part")
	part.Shape = Enum.PartType.Ball
	return finish(part, parent, name, Vector3.one * diameter, at, material, color, props)
end

-- Tabung dari titik a ke titik b
function Kit.rod(parent, name, a, b, diameter, material, color, props)
	local part = Instance.new("Part")
	part.Shape = Enum.PartType.Cylinder
	local length = (b - a).Magnitude
	local up = math.abs((b - a).Unit.Y) > 0.99 and Vector3.xAxis or Vector3.yAxis
	return finish(part, parent, name, Vector3.new(length, diameter, diameter), CFrame.lookAt((a + b) / 2, b, up) * CFrame.Angles(0, math.pi / 2, 0), material, color, props)
end

-- Tabung tegak
function Kit.pole(parent, name, base, height, diameter, material, color, props)
	return Kit.rod(parent, name, base, base + Vector3.new(0, height, 0), diameter, material, color, props)
end

-- Balok miring dari titik a ke titik b
function Kit.beam(parent, name, a, b, width, height, material, color, props)
	local up = math.abs((b - a).Unit.Y) > 0.99 and Vector3.xAxis or Vector3.yAxis
	return Kit.box(parent, name, Vector3.new(width, height, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b, up), material, color, props)
end

function Kit.model(parent, name)
	local model = Instance.new("Model")
	model.Name = name
	model.Parent = parent
	return model
end

function Kit.folder(parent, name)
	local folder = Instance.new("Folder")
	folder.Name = name
	folder.Parent = parent
	return folder
end

function Kit.tag(object, tag, attributes)
	CollectionService:AddTag(object, tag)
	for key, value in attributes or {} do
		object:SetAttribute(key, value)
	end
	return object
end

-- Bagian tak terlihat untuk titik, suara, atau pijakan
function Kit.hidden(parent, name, size, at, props)
	local part = Kit.box(parent, name, size, at, M.SmoothPlastic, rgb(255, 255, 255), { Transparency = 1, CanCollide = false, CanQuery = false, CastShadow = false })
	for key, value in props or {} do
		part[key] = value
	end
	return part
end

-- Tulisan di satu sisi balok. Tidak digambar dari jauh.
function Kit.write(part, face, lines, options)
	options = options or {}
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = options.Pixels or 40
	gui.MaxDistance = options.Reach or 180
	gui.LightInfluence = options.Glow and 0.15 or 0.7
	gui.Parent = part
	local total = 0
	for _, item in lines do
		total += item[2] or 1
	end
	local top = 0
	for _, item in lines do
		local label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.Text = item[1]
		label.TextColor3 = item[3] or rgb(250, 246, 236)
		label.Font = item[4] or Enum.Font.GothamBold
		label.TextScaled = true
		label.Position = UDim2.fromScale(0.04, top / total + 0.02)
		label.Size = UDim2.fromScale(0.92, (item[2] or 1) / total - 0.04)
		label.Parent = gui
		top += item[2] or 1
	end
	return gui
end

-- Lampu yang menyala saat gelap. Bola lampunya bertag Lamp, dinyalakan di layar pemain oleh Sky.
function Kit.lamp(parent, at, diameter, range, brightness, color)
	local bulb = Kit.ball(parent, "Bulb", diameter, at, M.SmoothPlastic, color or Kit.Color.Lamp, { CanCollide = false, CanQuery = false, CastShadow = false })
	if range then
		local light = Instance.new("PointLight")
		light.Range = range
		light.Brightness = brightness or 1
		light.Color = color or Kit.Color.Lamp
		light.Shadows = false
		light.Enabled = false
		light.Parent = bulb
	end
	return Kit.tag(bulb, "Lamp")
end

-- Kaca jendela yang menyala hangat saat malam
function Kit.window(parent, size, at, dim)
	return Kit.tag(Kit.box(parent, "Window", size, at, M.SmoothPlastic, Kit.Color.Glass, { CastShadow = false, Reflectance = 0.12 }), dim and "DimWindow" or "Window")
end

function Kit.seat(parent, at, size)
	local seat = Instance.new("Seat")
	finish(seat, parent, "Seat", size or Vector3.new(1.8, 0.4, 1.8), at, M.WoodPlanks, Kit.Color.WoodPale, { Transparency = 1, CanTouch = true, CastShadow = false })
	return seat
end

function Kit.prompt(parent, tag, action, object, reach, hold)
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = action
	prompt.ObjectText = object or ""
	prompt.MaxActivationDistance = reach or 9
	prompt.HoldDuration = hold or 0
	prompt.RequiresLineOfSight = false
	prompt.Parent = parent
	return Kit.tag(prompt, tag)
end

function Kit.sound(parent, name, id, volume, near, far)
	local sound = Instance.new("Sound")
	sound.Name = name
	sound.SoundId = "rbxassetid://" .. id
	sound.Volume = volume
	sound.Looped = true
	sound.RollOffMode = Enum.RollOffMode.InverseTapered
	sound.RollOffMinDistance = near
	sound.RollOffMaxDistance = far
	sound.Playing = true
	sound.Parent = parent
	return Kit.tag(sound, "Alam")
end

-- Pena di satu titik: semua ukuran ditulis relatif terhadap at, jadi satu rumah bisa diputar ke mana saja.
function Kit.pen(parent, at)
	local pen = { at = at, parent = parent }
	local function place(offset)
		return at * (typeof(offset) == "CFrame" and offset or CFrame.new(offset))
	end
	pen.place = place
	function pen.point(offset)
		return (at * CFrame.new(offset)).Position
	end
	for _, kind in { "box", "wedge", "corner" } do
		pen[kind] = function(name, size, offset, material, color, props)
			return Kit[kind](parent, name, size, place(offset), material, color, props)
		end
	end
	function pen.ball(name, diameter, offset, material, color, props)
		return Kit.ball(parent, name, diameter, place(offset), material, color, props)
	end
	function pen.rod(name, a, b, diameter, material, color, props)
		return Kit.rod(parent, name, pen.point(a), pen.point(b), diameter, material, color, props)
	end
	function pen.beam(name, a, b, width, height, material, color, props)
		return Kit.beam(parent, name, pen.point(a), pen.point(b), width, height, material, color, props)
	end
	function pen.window(size, offset, dim)
		return Kit.window(parent, size, place(offset), dim)
	end
	function pen.lamp(offset, diameter, range, brightness, color)
		return Kit.lamp(parent, place(offset), diameter, range, brightness, color)
	end
	function pen.seat(offset, size)
		return Kit.seat(parent, place(offset), size)
	end
	return pen
end

-- Atap pelana: puncak sejajar sumbu X, dua bidang miring ke depan dan belakang
function Kit.gable(pen, width, depth, base, rise, thick, material, color)
	local slope = math.atan2(rise, depth / 2)
	local length = math.sqrt(rise * rise + depth * depth / 4) + 0.2
	for _, side in { -1, 1 } do
		pen.box("Roof", Vector3.new(width, thick, length), CFrame.new(0, base + rise / 2, side * depth / 4) * CFrame.Angles(side * slope, 0, 0), material, color)
	end
end

-- Atap limas: empat sisi miring, bubungan sepanjang ridge di tengah
function Kit.hip(pen, width, depth, base, rise, ridge, material, color)
	local side = (width - ridge) / 2
	for _, s in { -1, 1 } do
		if ridge > 0.1 then
			pen.wedge("Roof", Vector3.new(ridge, rise, depth / 2), CFrame.new(0, base + rise / 2, s * depth / 4) * CFrame.Angles(0, s == 1 and math.pi or 0, 0), material, color)
		end
	end
	-- CornerWedge meninggi di satu sudut; empat di antaranya menutup ujung kiri dan kanan
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			local turn = sx == -1 and (sz == 1 and 0 or -math.pi / 2) or (sz == 1 and math.pi / 2 or math.pi)
			local swap = math.abs(math.sin(turn)) > 0.5
			local size = swap and Vector3.new(depth / 2, rise, side) or Vector3.new(side, rise, depth / 2)
			pen.corner("Roof", size, CFrame.new(sx * (ridge / 2 + side / 2), base + rise / 2, sz * depth / 4) * CFrame.Angles(0, turn, 0), material, color)
		end
	end
	pen.box("RoofRidge", Vector3.new(ridge + 0.6, 0.4, 0.7), Vector3.new(0, base + rise, 0), material, color, { CastShadow = false })
end

return Kit
