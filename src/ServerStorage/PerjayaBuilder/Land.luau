-- Copyright (C) 2026 Bagaskara Amukti Palapa
-- Menulis medan dari Shape: tanah, lapisan beton saluran, dan air dengan tiga ketinggian berbeda.

local Layout = require(script.Parent.Layout)
local Shape = require(script.Parent.Shape)

local CELL = 4
local LOW, HIGH = -32, 48 -- batas bawah dan atas medan
local LIFT = 2 -- permukaan medan Roblox muncul setengah sel di atas isi selnya
local CHUNK = 24 -- sel per potongan, supaya Studio tidak membeku

return function()
	local terrain = workspace.Terrain
	terrain:Clear()
	terrain.Decoration = false
	terrain.WaterColor = Color3.fromRGB(122, 108, 74) -- cokelat lumpur Sungai Komering
	terrain.WaterTransparency = 0.12
	terrain.WaterReflectance = 0.28
	terrain.WaterWaveSize = 0.08
	terrain.WaterWaveSpeed = 9
	local M = Enum.Material
	terrain:SetMaterialColor(M.Grass, Color3.fromRGB(96, 126, 62))
	terrain:SetMaterialColor(M.LeafyGrass, Color3.fromRGB(84, 116, 56))
	terrain:SetMaterialColor(M.Ground, Color3.fromRGB(148, 122, 90))
	terrain:SetMaterialColor(M.Mud, Color3.fromRGB(104, 84, 60))
	terrain:SetMaterialColor(M.Concrete, Color3.fromRGB(150, 146, 136))
	terrain:SetMaterialColor(M.Rock, Color3.fromRGB(92, 90, 92))

	local levels = (HIGH - LOW) / CELL
	for x0 = Layout.MIN.X, Layout.MAX.X - 1, CHUNK * CELL do
		for z0 = Layout.MIN.Y, Layout.MAX.Y - 1, CHUNK * CELL do
			local nx = math.min(CHUNK, (Layout.MAX.X - x0) / CELL)
			local nz = math.min(CHUNK, (Layout.MAX.Y - z0) / CELL)
			local materials, solids, liquids = {}, {}, {}
			for i = 1, nx do
				materials[i], solids[i], liquids[i] = {}, {}, {}
				for j = 1, levels do
					materials[i][j], solids[i][j], liquids[i][j] = table.create(nz), table.create(nz), table.create(nz)
				end
				for k = 1, nz do
					local height, material, water = Shape.column(x0 + (i - 0.5) * CELL, z0 + (k - 0.5) * CELL)
					local solid = M[material]
					for j = 1, levels do
						local floor = LOW + (j - 1) * CELL
						local filled = math.clamp((height - LIFT - floor) / CELL, 0, 1)
						materials[i][j][k] = filled > 0 and solid or M.Air
						solids[i][j][k] = filled
						liquids[i][j][k] = water and filled < 1 and math.clamp((water - floor) / CELL, 0, 1) or 0
					end
				end
			end
			local corner = Vector3.new(x0, LOW, z0)
			terrain:WriteVoxelChannels(Region3.new(corner, corner + Vector3.new(nx, levels, nz) * CELL), CELL, {
				SolidMaterial = materials, SolidOccupancy = solids, LiquidOccupancy = liquids,
			})
		end
		task.wait()
	end
end
