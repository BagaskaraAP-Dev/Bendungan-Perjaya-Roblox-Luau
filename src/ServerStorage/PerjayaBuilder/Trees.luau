-- Copyright (C) 2026 Bagaskara Amukti Palapa
-- Kelapa, pisang, sawit, bambu, pohon rindang, dan semak. Daunnya tidak membuat bayangan supaya ringan.

local Kit = require(script.Parent.Kit)
local Layout = require(script.Parent.Layout)
local Plot = require(script.Parent.Plot)
local Shape = require(script.Parent.Shape)

local V3 = Vector3.new
local M = Enum.Material
local C = Kit.Color
local LEAF = { CastShadow = false, CanCollide = false, CanQuery = false }

local random = Random.new(77)
local Trees = {}

local function ground(x, z)
	return (Shape.column(x, z))
end

-- Pelepah dua ruas: naik sedikit, lalu menjuntai
local function frond(parent, top, turn, reach, droop, width, color)
	local out = CFrame.Angles(0, turn, 0)
	local a = top + out * V3(0, 0.2, -0.4)
	local b = top + out * V3(0, reach * 0.16, -reach * 0.52)
	local c = top + out * V3(0, reach * 0.16 - droop, -reach)
	Kit.beam(parent, "Pelepah", a, b, width, 0.14, M.Grass, color, LEAF)
	Kit.beam(parent, "Pelepah", b, c, width * 0.72, 0.12, M.Grass, color, LEAF)
end

function Trees.kelapa(parent, x, z, height)
	local model = Kit.model(parent, "Kelapa")
	local y = ground(x, z)
	local lean = V3(random:NextNumber(-2.6, 2.6), 0, random:NextNumber(-2.6, 2.6))
	local before = V3(x, y - 1, z)
	for i = 1, 3 do
		local t = i / 3
		local spot = V3(x, y + height * t, z) + lean * t * t
		Kit.rod(model, "Batang", before, spot, 1.5 - i * 0.22, M.Wood, C.Trunk, { CanCollide = i == 1 })
		before = spot
	end
	local turn = random:NextNumber(0, 6)
	for i = 0, 6 do
		frond(model, before, turn + i * math.pi * 2 / 7, random:NextNumber(8.6, 10.4), 4 + i % 3 * 1.6, 2.3, i % 2 == 0 and C.Palm or C.Leaf)
	end
	for i = 0, 1 do
		Kit.ball(model, "Buah", 1, before + CFrame.Angles(0, turn + i * 2.1, 0) * V3(0, -0.7, 0.9), M.SmoothPlastic, i == 0 and C.StrawDark or C.LeafDark, LEAF)
	end
end

function Trees.pisang(parent, x, z)
	local model = Kit.model(parent, "Pisang")
	local y = ground(x, z)
	for i = 0, 1 do
		local a = i * 2.8 + x
		local base = V3(x + math.cos(a) * 1.7, y - 0.4, z + math.sin(a) * 1.7)
		local height = 6.4 - i * 1.2
		Kit.pole(model, "Batang", base, height, 0.9, M.Wood, C.Palm:Lerp(C.Straw, 0.3), { CanCollide = i == 0, CastShadow = false })
		for k = 0, 3 do
			frond(model, base + V3(0, height, 0), a + k * math.pi / 2, 5.4 - i * 0.6, 2.4, 2.2, k % 2 == 0 and C.Leaf:Lerp(C.Rice, 0.5) or C.Leaf)
		end
	end
end

function Trees.sawit(parent, x, z)
	local model = Kit.model(parent, "Sawit")
	local y = ground(x, z)
	local height = random:NextNumber(5, 7.4)
	Kit.pole(model, "Batang", V3(x, y - 0.6, z), height, 2.6, M.Wood, C.WoodDark)
	local top = V3(x, y + height - 0.8, z)
	local turn = random:NextNumber(0, 6)
	for i = 0, 7 do
		frond(model, top, turn + i * math.pi / 4, random:NextNumber(9, 11), 4.6 + i % 2 * 2.4, 2.5, i % 2 == 0 and C.LeafDark or C.Leaf)
	end
end

function Trees.rindang(parent, x, z, size)
	local model = Kit.model(parent, "Pohon")
	local y = ground(x, z)
	size = size or random:NextNumber(0.85, 1.35)
	local height = 9 * size
	Kit.pole(model, "Batang", V3(x, y - 0.6, z), height, 1.5 * size, M.Wood, C.Trunk)
	local tint = random:NextNumber()
	for i, item in { { 0, 1.5, 0, 9.8 }, { 3.4, 0, 1.4, 7.8 }, { -3, 0.2, -1.2, 7.8 } } do
		Kit.ball(model, "Tajuk", item[4] * size, V3(x, y + height, z) + V3(item[1], item[2], item[3]) * size, M.Grass, C.LeafDark:Lerp(C.Leaf, (tint + i * 0.23) % 1), { CanCollide = false, CanQuery = false, CastShadow = i == 1 })
	end
end

function Trees.bambu(parent, x, z)
	local model = Kit.model(parent, "Bambu")
	local y = ground(x, z)
	for i = 0, 5 do
		local a = i * 1.05
		local base = V3(x + math.cos(a) * (0.6 + i % 3 * 0.7), y - 0.4, z + math.sin(a) * (0.6 + i % 3 * 0.7))
		local tip = base + V3(math.cos(a) * 3.6, 16 + i % 4 * 2, math.sin(a) * 3.6)
		Kit.rod(model, "Ruas", base, tip, 0.45, M.Wood, C.Palm:Lerp(C.Straw, i % 3 * 0.3), { CastShadow = false, CanCollide = i < 2 })
		Kit.ball(model, "Daun", 4.2, tip - V3(0, 1.4, 0), M.Grass, i % 2 == 0 and C.Leaf or C.Palm, LEAF)
	end
end

function Trees.semak(parent, x, z)
	local size = random:NextNumber(2, 3.8)
	Kit.ball(parent, "Semak", size, V3(x, ground(x, z) + size * 0.16, z), M.Grass, C.LeafDark:Lerp(C.Leaf, random:NextNumber()), LEAF)
end

local function scatter(count, box, gap, plant, road)
	local placed, tries = 0, 0
	while placed < count and tries < count * 14 do
		tries += 1
		local x, z = random:NextNumber(box[1], box[3]), random:NextNumber(box[2], box[4])
		local _, half = Layout.river(z)
		local center = Layout.river(z)
		if math.abs(x - center) > half + 4 and Plot.free(x, z, gap) and Shape.road(x, z) > (road or 13) and Shape.dry(x, z, 5) then
			plant(x, z)
			Plot.circle(x, z, gap * 0.8)
			placed += 1
		end
	end
	return placed
end

function Trees.build(root)
	local folder = Kit.folder(root, "Pohon")
	local x0, z0, x1, z1 = Layout.MIN.X + 14, Layout.MIN.Y + 14, Layout.MAX.X - 14, Layout.MAX.Y - 14

	-- Kebun sawit di selatan bak pengendap, barisannya berselang
	local estate = Kit.folder(folder, "KebunSawit")
	for row = 0, 3 do
		for column = 0, 5 do
			local x, z = 300 + column * 26 + row % 2 * 13, 154 + row * 26
			if Plot.free(x, z, 3) and Shape.road(x, z) > 9 and Shape.dry(x, z, 4) then
				Trees.sawit(estate, x, z)
				Plot.circle(x, z, 7)
			end
		end
	end

	local village = Kit.folder(folder, "Kampung")
	local function kelapa(x, z)
		Trees.kelapa(village, x, z, random:NextNumber(17, 27))
	end
	-- Kelapa tepi sungai dan di belakang rumah
	scatter(14, { -290, -420, -178, 200 }, 6, kelapa, 12)
	scatter(14, { -470, z0, -200, z1 }, 6, kelapa, 24)
	scatter(6, { 186, -330, 330, 560 }, 6, kelapa, 14)
	scatter(11, { -470, -560, -230, 500 }, 5, function(x, z)
		Trees.pisang(village, x, z)
	end, 24)
	scatter(3, { 190, 130, 560, 560 }, 5, function(x, z)
		Trees.pisang(village, x, z)
	end, 14)
	scatter(4, { -460, -600, -190, 560 }, 5, function(x, z)
		Trees.bambu(village, x, z)
	end, 26)

	local woods = Kit.folder(folder, "Rindang")
	scatter(64, { x0, z0, -190, z1 }, 7, function(x, z)
		Trees.rindang(woods, x, z)
	end, 20)
	scatter(38, { 190, z0, x1, z1 }, 7, function(x, z)
		Trees.rindang(woods, x, z)
	end, 16)
	scatter(30, { 640, -140, x1, z1 }, 7, function(x, z)
		Trees.rindang(woods, x, z)
	end, 16)
	local low = Kit.folder(folder, "Semak")
	scatter(80, { x0, z0, x1, z1 }, 3, function(x, z)
		Trees.semak(low, x, z)
	end, 11)
end

return Trees
