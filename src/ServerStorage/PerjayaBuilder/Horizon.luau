-- Copyright (C) 2026 Bagaskara Amukti Palapa
-- Tanah, sungai, dan barisan hutan di luar batas medan, supaya ujung map tidak terlihat terpotong.

local Kit = require(script.Parent.Kit)
local Layout = require(script.Parent.Layout)

local V3 = Vector3.new
local CF = CFrame.new
local M = Enum.Material
local C = Kit.Color
local FAR = { CastShadow = false, CanCollide = false, CanQuery = false }
local LAND = Color3.fromRGB(92, 120, 62)
local MUD = Color3.fromRGB(122, 108, 74)
local BANK = 34

return function(root)
	local model = Kit.model(root, "Cakrawala")
	model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent -- selalu dimuat, karena letaknya jauh
	local x0, z0, x1, z1 = Layout.MIN.X, Layout.MIN.Y, Layout.MAX.X, Layout.MAX.Y
	local top = 17
	-- Barat dan timur
	Kit.box(model, "Tanah", V3(1400, 4, 2048), V3(x0 - 700, top - 2, (z0 + z1) / 2), M.Grass, LAND, FAR)
	Kit.box(model, "Tanah", V3(1400, 4, 2048), V3(x1 + 700, top - 2, (z0 + z1) / 2), M.Grass, LAND, FAR)
	-- Utara dan selatan, dengan celah untuk sungai
	for _, s in { -1, 1 } do
		local edge = s == -1 and z0 or z1
		local center, half = Layout.river(edge)
		local level = s == -1 and Layout.HILIR or Layout.HULU
		for _, side in { -1, 1 } do
			local near = center + side * half
			Kit.box(model, "Tanah", V3(1700, 4, 1400), CF(near + side * 850, top - 2, edge + s * 700), M.Grass, LAND, FAR)
			-- Tebing landai berumput dari tanah ke air
			local drop = top - level + 2
			local angle = math.atan2(drop, BANK)
			Kit.box(model, "TebingJauh", V3(math.sqrt(drop * drop + BANK * BANK), 2, 1400), CF(near - side * BANK / 2, top - drop / 2 - 1, edge + s * 700) * CFrame.Angles(0, 0, side * angle), M.Grass, LAND, FAR)
		end
		Kit.box(model, "SungaiJauh", V3(half * 2 + 8, 2, 1400), CF(center, level - 1.1, edge + s * 700), M.SmoothPlastic, MUD, FAR)
	end
	-- Dinding tak terlihat di batas medan
	local wall = { Transparency = 1, CastShadow = false, CanQuery = false }
	for _, x in { x0 + 3, x1 - 3 } do
		Kit.box(model, "Batas", V3(2, 160, z1 - z0), V3(x, 50, (z0 + z1) / 2), M.SmoothPlastic, C.White, wall)
	end
	for _, z in { z0 + 3, z1 - 3 } do
		Kit.box(model, "Batas", V3(x1 - x0, 160, 2), V3((x0 + x1) / 2, 50, z), M.SmoothPlastic, C.White, wall)
	end
	-- Barisan hutan bertumpuk di kejauhan
	local random = Random.new(9)
	local function woods(x, z, turn)
		local size = random:NextNumber(60, 110)
		local tone = C.LeafDark:Lerp(Color3.fromRGB(112, 138, 118), random:NextNumber(0.2, 0.6))
		Kit.ball(model, "Hutan", size, CF(x, top - size * 0.22, z) * CFrame.Angles(0, turn, 0), M.Grass, tone, FAR)
	end
	for i = 0, 30 do
		local z = z0 - 160 + i * 56
		woods(x0 - random:NextNumber(60, 150), z, i)
		woods(x1 + random:NextNumber(60, 150), z, i)
	end
	for i = 0, 34 do
		local x = x0 - 60 + i * 50
		for _, s in { -1, 1 } do
			local edge = s == -1 and z0 or z1
			local center, half = Layout.river(edge)
			if math.abs(x - center) > half + 60 then
				woods(x, edge + s * random:NextNumber(60, 150), i)
			else
				-- Kelokan sungai di kejauhan ditutup hutan juga
				woods(x, edge + s * 520, i)
			end
		end
	end
end
