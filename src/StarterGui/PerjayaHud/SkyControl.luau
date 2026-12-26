-- Copyright (C) 2026 Bagaskara Amukti Palapa
-- Langit, cahaya, dan lampu di layar pemain. Lampu yang menyala dibatasi ke yang terdekat supaya ringan di HP.

local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local shared = ReplicatedStorage:WaitForChild("Perjaya")
local Skies = require(shared:WaitForChild("Skies"))
local WibClock = require(shared:WaitForChild("WibClock"))

local SkyControl = { choice = 1, hour = WibClock.hour() }

local WARM = Color3.fromRGB(255, 206, 140)
local BULB = Color3.fromRGB(255, 198, 122)
local FX_REACH = 420 -- buih dan percik air lebih jauh dari ini dimatikan

local function ensure(class, parent)
	local item = parent:FindFirstChildOfClass(class) or Instance.new(class)
	item.Parent = parent
	return item
end
local air = ensure("Atmosphere", Lighting)
local tint = ensure("ColorCorrectionEffect", Lighting)
local bloom = ensure("BloomEffect", Lighting)
local rays = ensure("SunRaysEffect", Lighting)
local clouds = ensure("Clouds", workspace.Terrain)
bloom.Intensity, bloom.Size, bloom.Threshold = 0.3, 20, 1.9
rays.Intensity, rays.Spread = 0.06, 0.6
clouds.Cover, clouds.Density = 0.52, 0.42

-- Kumpulan benda bertag yang mengikuti streaming
local function watch(tag, added)
	local set = {}
	local function add(item)
		set[item] = added(item)
	end
	CollectionService:GetInstanceAddedSignal(tag):Connect(add)
	CollectionService:GetInstanceRemovedSignal(tag):Connect(function(item)
		set[item] = nil
	end)
	for _, item in CollectionService:GetTagged(tag) do
		add(item)
	end
	return set
end

local dark = Skies.dark(SkyControl.hour)

local function paintLamp(item, info)
	item.Material = dark and Enum.Material.Neon or Enum.Material.SmoothPlastic
	item.Color = dark and BULB or info.color
end
local function paintWindow(item, info)
	local lit = dark and info.lit
	item.Material = lit and Enum.Material.Neon or Enum.Material.SmoothPlastic
	item.Color = lit and WARM:Lerp(Color3.new(), info.shade) or info.color
	item.Reflectance = lit and 0 or 0.12
end

local lamps = watch("Lamp", function(item)
	local info = { color = item.Color }
	paintLamp(item, info)
	return info
end)

-- Tiap jendela punya nasibnya sendiri: sebagian rumah sudah tidur
local function windowInfo(share)
	return function(item)
		local at = item.Position
		local luck = (math.noise(at.X * 0.37, at.Y * 0.21, at.Z * 0.41) + 0.5) % 1
		local info = { color = item.Color, lit = luck < share, shade = 0.12 + luck * 0.3 }
		paintWindow(item, info)
		return info
	end
end
local windows = watch("Window", windowInfo(0.72))
local dims = watch("DimWindow", windowInfo(0.45))
local water = watch("WaterFx", function(item)
	return { at = item.Parent }
end)

local function repaint()
	for item, info in lamps do
		paintLamp(item, info)
	end
	for _, set in { windows, dims } do
		for item, info in set do
			paintWindow(item, info)
		end
	end
end

-- Hanya lampu terdekat yang benar-benar menerangi sekitarnya
local function budget()
	local touch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
	local limit = touch and 14 or 36
	local eye = workspace.CurrentCamera.CFrame.Position
	local near = {}
	for item, info in lamps do
		-- Isi lampu bisa datang belakangan karena streaming, jadi dicari di sini, bukan saat lampunya muncul
		local light = info.light or item:FindFirstChildWhichIsA("Light")
		info.light = light
		if light then
			if dark then
				table.insert(near, { light, (item.Position - eye).Magnitude })
			elseif light.Enabled then
				light.Enabled = false
			end
		end
	end
	table.sort(near, function(a, b)
		return a[2] < b[2]
	end)
	for i, pair in near do
		local on = i <= limit and pair[2] < 320
		if pair[1].Enabled ~= on then
			pair[1].Enabled = on
		end
	end
	for item, info in water do
		local on = info.at ~= nil and info.at:IsA("BasePart") and (info.at.Position - eye).Magnitude < (touch and FX_REACH * 0.7 or FX_REACH)
		if item.Enabled ~= on then
			item.Enabled = on
		end
	end
end

local function apply(hour)
	local sky = Skies.at(hour)
	Lighting.ClockTime = hour
	Lighting.Brightness = sky.Brightness
	Lighting.ExposureCompensation = sky.Exposure
	Lighting.Ambient = sky.Ambient
	Lighting.OutdoorAmbient = sky.Outdoor
	Lighting.ColorShift_Top = sky.Shift
	air.Density, air.Haze, air.Glare, air.Offset = sky.Density, sky.Haze, sky.Glare, 0.1
	air.Color, air.Decay = sky.Air, sky.Decay
	tint.TintColor, tint.Saturation, tint.Contrast = sky.Tint, sky.Saturation, 0.08
	clouds.Color = sky.Air:Lerp(Color3.new(1, 1, 1), 0.5)
	local now = Skies.dark(hour)
	if now ~= dark then
		dark = now
		repaint()
	end
end

local function goal()
	return Skies.Choices[SkyControl.choice].Hour or WibClock.hour()
end

function SkyControl.choose(index)
	SkyControl.choice = index
end

function SkyControl.start()
	apply(SkyControl.hour)
	repaint()
	-- Bergeser halus ke jam tujuan lewat jalur terpendek
	task.spawn(function()
		while true do
			local away = (goal() - SkyControl.hour + 12) % 24 - 12
			local moving = math.abs(away) > 0.02
			SkyControl.hour = (SkyControl.hour + (moving and away * 0.1 or away)) % 24
			apply(SkyControl.hour)
			task.wait(moving and 0.05 or 1)
		end
	end)
	task.spawn(function()
		while true do
			budget()
			task.wait(0.6)
		end
	end)
end

return SkyControl
