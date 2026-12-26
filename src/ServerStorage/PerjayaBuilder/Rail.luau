-- Copyright (C) 2026 Bagaskara Amukti Palapa
-- Dua jenis pagar khas Bendung Perjaya: pipa biru di antara tiang jingga, dan jeruji biru tegak di atas kerb jingga.

local Kit = require(script.Parent.Kit)

local V3 = Vector3.new
local M = Enum.Material
local C = Kit.Color
local THIN = { CastShadow = false }

local Rail = {}

-- Dinding tak terlihat supaya pemain dan motor tidak menembus celah pagar
local function guard(parent, a, b, height)
	local mid = (a + b) / 2 + V3(0, height / 2, 0)
	Kit.box(parent, "Guard", V3(0.6, height, (b - a).Magnitude), CFrame.lookAt(mid, mid + (b - a)), M.SmoothPlastic, C.White, { Transparency = 1, CastShadow = false, CanQuery = false })
end

-- Pipa biru: kerb rendah, tiang jingga tiap gap stud, dua pipa mendatar
function Rail.pipe(parent, a, b, options)
	options = options or {}
	local gap = options.Gap or 12
	local length, unit = (b - a).Magnitude, (b - a).Unit
	local face = CFrame.lookAt(Vector3.zero, unit)
	if not options.NoKerb then
		Kit.beam(parent, "Kerb", a + V3(0, 0.45, 0), b + V3(0, 0.45, 0), 1, 0.9, M.Concrete, C.Kerb)
	end
	local count = math.max(1, math.round(length / gap))
	for i = 0, count do
		local p = a + unit * (length * i / count)
		Kit.box(parent, "Post", V3(0.8, 3.1, 1), face + p + V3(0, 1.55, 0), M.Concrete, options.Post or C.Kerb, THIN)
	end
	for _, y in { 1.7, 2.7 } do
		Kit.rod(parent, "Pipe", a + V3(0, y, 0), b + V3(0, y, 0), 0.34, M.Metal, C.Blue, THIN)
	end
	guard(parent, a, b, 3.1)
end

-- Jeruji biru
function Rail.fence(parent, a, b, options)
	options = options or {}
	local height = options.Height or 5
	local length, unit = (b - a).Magnitude, (b - a).Unit
	Kit.beam(parent, "Kerb", a + V3(0, 0.4, 0), b + V3(0, 0.4, 0), 1.1, 0.8, M.Concrete, C.Kerb)
	local count = math.max(1, math.round(length / (options.Gap or 2.4)))
	for i = 0, count do
		Kit.pole(parent, "Picket", a + unit * (length * i / count) + V3(0, 0.8, 0), height - 0.8, i % 8 == 0 and 0.5 or 0.3, M.Metal, C.Blue, THIN)
	end
	for _, y in { 1.7, height - 0.7 } do
		Kit.beam(parent, "Bar", a + V3(0, y, 0), b + V3(0, y, 0), 0.16, 0.3, M.Metal, C.Blue, THIN)
	end
	guard(parent, a, b, height)
end

-- Tembok ujung berlapis batu tempel jingga dengan bingkai biru
function Rail.endWall(parent, at, length)
	local pen = Kit.pen(parent, at)
	pen.box("EndWall", V3(1.4, 3, length), V3(0, 1.5, 0), M.Cobblestone, C.Kerb)
	pen.box("EndCap", V3(1.8, 0.4, length + 0.5), V3(0, 3.1, 0), M.Concrete, C.Blue, THIN)
	for _, z in { -1, 1 } do
		pen.box("EndFrame", V3(1.7, 3, 0.4), V3(0, 1.5, z * length / 2), M.Concrete, C.Blue, THIN)
	end
end

return Rail
