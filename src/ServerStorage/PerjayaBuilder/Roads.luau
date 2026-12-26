-- Copyright (C) 2026 Bagaskara Amukti Palapa
-- Jalan aspal dan beton dari potongan balok, garis tengah putus-putus, tiang listrik berikut kabelnya, dan lampu jalan.

local Kit = require(script.Parent.Kit)
local Layout = require(script.Parent.Layout)

local V3 = Vector3.new
local M = Enum.Material
local C = Kit.Color
local G = Layout.GROUND
local FLAT = { CastShadow = false }

local function at(point, y)
	return V3(point.X, y, point.Y)
end

-- Potongan jalan sedikit lebih panjang dari jaraknya supaya sambungan belokannya rapat
local function pave(parent, name, points, width, material, color, top)
	for i = 1, #points - 1 do
		local a, b = at(points[i], 0), at(points[i + 1], 0)
		local length = (b - a).Magnitude
		local lift = (i % 2) * 0.03 -- potongan yang bertumpuk tidak saling berkedip
		Kit.box(parent, name, V3(width, 1, length + width * 0.32), CFrame.lookAt((a + b) / 2, b) + V3(0, top - 0.5 + lift, 0), material, color, FLAT)
	end
end

local function dashes(parent, points, top)
	local rest = 0
	for i = 1, #points - 1 do
		local a, b = at(points[i], top), at(points[i + 1], top)
		local length, direction = (b - a).Magnitude, (b - a).Unit
		local t = rest
		while t < length - 2 do
			local mid = a + direction * (t + 2.5)
			Kit.box(parent, "Dash", V3(0.35, 0.06, 5), CFrame.lookAt(mid, mid + direction), M.SmoothPlastic, C.Line, { CastShadow = false, CanCollide = false, CanQuery = false })
			t += 14
		end
		rest = t - length
	end
end

-- Titik-titik berjarak sama di sepanjang jalan, digeser ke samping
local function along(points, gap, side, start)
	local out, rest = {}, start or gap / 2
	for i = 1, #points - 1 do
		local a, b = points[i], points[i + 1]
		local delta = b - a
		local length = delta.Magnitude
		local unit = delta / length
		while rest <= length do
			local p = a + unit * rest
			table.insert(out, { Vector2.new(p.X - unit.Y * side, p.Y + unit.X * side), unit })
			rest += gap
		end
		rest -= length
	end
	return out
end

local function powerLine(root, points)
	local folder = Kit.folder(root, "TiangListrik")
	local before
	for _, spot in points do
		local p, unit = spot[1], spot[2]
		local model = Kit.model(folder, "Tiang")
		local pen = Kit.pen(model, CFrame.lookAt(at(p, G), at(p + unit, G)))
		pen.rod("Pole", V3(0, 0, 0), V3(0, 25, 0), 0.8, M.Concrete, C.OldConcrete)
		pen.box("Arm", V3(6, 0.4, 0.4), V3(0, 23.6, 0), M.Metal, C.Steel, FLAT)
		local tips = {}
		for i, x in { -2.7, 0, 2.7 } do
			pen.box("Insulator", V3(0.35, 0.7, 0.35), V3(x, 24.1, 0), M.SmoothPlastic, C.White, FLAT)
			local anchor = Instance.new("Attachment")
			anchor.Name = "Wire" .. i
			anchor.Position = V3(x, 24.4, 0)
			anchor.Parent = model:FindFirstChild("Arm")
			anchor.WorldPosition = pen.point(V3(x, 24.4, 0))
			tips[i] = anchor
		end
		if before then
			for i, tip in tips do
				local wire = Instance.new("RopeConstraint")
				wire.Visible = true
				wire.Color = BrickColor.new("Black")
				wire.Thickness = 0.09
				wire.Length = (tip.WorldPosition - before[i].WorldPosition).Magnitude * 1.012
				wire.Attachment0, wire.Attachment1 = before[i], tip
				wire.Parent = tip.Parent
			end
		end
		before = tips
	end
end

local function streetLamp(parent, p, unit, light)
	local model = Kit.model(parent, "LampuJalan")
	local pen = Kit.pen(model, CFrame.lookAt(at(p, G), at(p + unit, G)))
	pen.rod("Pole", V3(0, 0, 0), V3(0, 14.5, 0), 0.45, M.Metal, C.Tin)
	pen.rod("Arm", V3(0, 14.3, 0), V3(-3.4, 15.4, 0), 0.3, M.Metal, C.Tin)
	pen.box("Head", V3(1.7, 0.35, 0.7), V3(-3.9, 15.4, 0), M.Metal, C.Tin, FLAT)
	pen.lamp(V3(-3.9, 15.1, 0), 0.7, light and 34 or nil, 1.1)
end

local Roads = {}

function Roads.build(root)
	local folder = Kit.folder(root, "Jalan")
	local road = Layout.Road
	pave(folder, "Aspal", road.JalanRaya, 15, M.Asphalt, C.Asphalt, G + 0.16)
	dashes(folder, road.JalanRaya, G + 0.22)
	pave(folder, "Aspal", road.JalanBarat, 19, M.Asphalt, C.Asphalt, G + 0.2)
	pave(folder, "Aspal", road.JalanTimur, 12, M.Asphalt, C.Asphalt, G + 0.16)
	-- Mulut jembatan selebar geladaknya, lalu menyempit
	pave(folder, "Aspal", { road.JalanTimur[1], road.JalanTimur[2] }, 19, M.Asphalt, C.Asphalt, G + 0.2)
	pave(folder, "Aspal", { road.JalanTimur[2], road.JalanTimur[3] }, 15.5, M.Asphalt, C.Asphalt, G + 0.18)
	pave(folder, "Beton", road.JalanKompleks, 10, M.Concrete, C.Concrete, G + 0.12)
	pave(folder, "Beton", road.JalanBakUtara, 8, M.Concrete, C.Concrete, G + 0.1)
	pave(folder, "Beton", road.JalanBakSelatan, 7, M.Concrete, C.Concrete, G + 0.1)

	powerLine(root, along(road.JalanRaya, 78, 12, 30))
	local lamps = Kit.folder(root, "LampuJalan")
	for i, spot in along(road.JalanRaya, 110, -11, 50) do
		streetLamp(lamps, spot[1], -spot[2], i % 2 == 0)
	end
	for i, spot in along(road.JalanTimur, 110, 9, 112) do
		streetLamp(lamps, spot[1], spot[2], i % 2 == 1)
	end
	for i, spot in along(road.JalanKompleks, 90, -8, 60) do
		streetLamp(lamps, spot[1], -spot[2], i % 2 == 1)
	end
end

Roads.along = along
return Roads
