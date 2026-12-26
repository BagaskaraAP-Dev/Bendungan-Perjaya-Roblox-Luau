-- Copyright (C) 2026 Bagaskara Amukti Palapa
-- Membangun seluruh dunia Bendung Perjaya. Dijalankan sekali dari Studio, hasilnya disimpan di place:
--   require(game.ServerStorage.PerjayaBuilder)()

local Lighting = game:GetService("Lighting")

local Kit = require(script.Kit)
local Layout = require(script.Layout)
local Plot = require(script.Plot)

local NAME = "BendunganPerjaya"

-- Lahan yang tidak boleh ditumbuhi pohon
local function reserve()
	Plot.reset()
	Plot.box(-294, -26, -170, 200) -- Taman Bendung
	Plot.box(-298, -84, -240, -30) -- masjid
	Plot.box(-326, -248, -280, -208) -- minimarket
	Plot.box(-376, -30, -350, -2) -- toko buah
	Plot.box(-328, -132, -314, -112) -- halte
	Plot.box(-328, 148, -300, 180) -- pos ronda
	Plot.box(184, -214, 330, -28) -- kantor bendung
	Plot.box(176, 28, 214, 132) -- pintu pengambilan
	Plot.box(350, -430, 740, -30) -- bak pengendap dan Taman Jerami
	for _, field in Layout.Fields do
		Plot.box(field.X - 18, field.Z - 4, field.X + field.Columns * field.Width + 4, field.Z + field.Rows * field.Depth + 4)
	end
end

local function light()
	-- Hanya bisa diatur dari Studio, jadi dicoba lewat pcall
	pcall(function()
		Lighting.LightingStyle = Enum.LightingStyle.Soft
		Lighting.PrioritizeLightingQuality = false
	end)
	Lighting.GlobalShadows = true
	Lighting.GeographicLatitude = -4.3
	Lighting.ClockTime = 17.2
	Lighting.EnvironmentDiffuseScale = 0.6
	Lighting.EnvironmentSpecularScale = 0.6
	pcall(function()
		workspace.StreamingEnabled = true
		workspace.StreamingMinRadius = 220
		workspace.StreamingTargetRadius = 900
	end)
end

local function spawnPoint(root)
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "TitikMulai"
	spawn.Size = Vector3.new(12, 0.4, 12)
	spawn.CFrame = CFrame.new(-258, Layout.GROUND + 0.05, 66) * CFrame.Angles(0, -math.pi / 2, 0)
	spawn.Anchored = true
	spawn.Material = Enum.Material.Pavement
	spawn.Color = Kit.Color.Kerb
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.TopSurface = Enum.SurfaceType.Smooth
	spawn.CastShadow = false
	spawn.Parent = root
end

local STEPS = { "Land", "Horizon", "Roads", "Weir", "Canal", "Park", "Office", "Village", "StrawPark", "Fields", "Trees", "Rides", "Angling" }

return function(only)
	local started = os.clock()
	local old = workspace:FindFirstChild(NAME)
	if old and not only then
		old:Destroy()
		old = nil
	end
	local plate = workspace:FindFirstChild("Baseplate")
	if plate then
		plate:Destroy()
	end
	local root = old or Kit.folder(workspace, NAME)
	reserve()
	light()
	if not root:FindFirstChild("TitikMulai") then
		spawnPoint(root)
	end
	for _, step in STEPS do
		if not only or table.find(only, step) then
			local module = require(script[step])
			local run = type(module) == "table" and module.build or module
			run(root)
			task.wait()
		end
	end
	local parts = 0
	for _, item in root:GetDescendants() do
		parts += item:IsA("BasePart") and 1 or 0
	end
	print(string.format("Bendungan Perjaya selesai: %d part, %.1f detik", parts, os.clock() - started))
	return root
end
