-- Copyright (C) 2026 Bagaskara Amukti Palapa
-- Cetakan motor bebek, sepeda onthel, dan sampan kayu, serta titik parkirnya. Dimunculkan oleh VehicleServer.

local ServerStorage = game:GetService("ServerStorage")

local Kit = require(script.Parent.Kit)
local Layout = require(script.Parent.Layout)

local V3 = Vector3.new
local CF = CFrame.new
local M = Enum.Material
local C = Kit.Color
local G = Layout.GROUND
local rgb = Color3.fromRGB
local TYRE = rgb(38, 36, 38)

-- Merangkai semua bagian ke satu badan. Bagian hiasnya tanpa berat dan tanpa tabrakan.
local function finish(model, chassis, seats)
	for _, item in seats do
		local seat = Instance.new(item[1])
		seat.Name = item[2]
		seat.Size = V3(1.3, 0.3, 1.3)
		seat.CFrame = typeof(item[3]) == "CFrame" and item[3] or CF(item[3])
		seat.Transparency = 1
		seat.CanTouch = false
		seat.Parent = model
		if item[1] == "VehicleSeat" then
			seat.HeadsUpDisplay = false
			seat.MaxSpeed, seat.Torque, seat.TurnSpeed = 0, 0, 0
		end
	end
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") and part ~= chassis then
			part.Anchored = false
			part.Massless = true
			part.CanCollide = false
			part.CanQuery = false
			part.CastShadow = false
			local weld = Instance.new("WeldConstraint")
			weld.Part0, weld.Part1 = chassis, part
			weld.Parent = part
		end
	end
	chassis.Anchored = true
	model.PrimaryPart = chassis
	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	Kit.tag(model, "Vehicle")
end

local function new(folder, name, kind)
	local model = Kit.model(folder, name)
	model:SetAttribute("Kind", kind)
	return model
end

local function headlight(model, at)
	local lamp = Kit.ball(model, "HeadLamp", 0.55, at, M.SmoothPlastic, C.Lamp)
	local light = Instance.new("SpotLight")
	light.Face = Enum.NormalId.Front
	light.Angle, light.Range, light.Brightness = 70, 34, 1.4
	light.Color = C.Lamp
	light.Enabled = false
	light.Parent = lamp
	Kit.tag(lamp, "Lamp")
end

-- Titik nol di permukaan jalan, depan menghadap -Z
local function motor(folder, name, paint)
	local model = new(folder, name, "Motor")
	local body = Kit.hidden(model, "Chassis", V3(1.4, 1, 4.4), V3(0, 1.1, 0), { CanCollide = true, CanQuery = true })
	body.CustomPhysicalProperties = PhysicalProperties.new(1.4, 0.05, 0, 100, 1)
	for _, z in { -2.3, 2 } do
		Kit.rod(model, "Ban", V3(-0.2, 0.95, z), V3(0.2, 0.95, z), 1.9, M.SmoothPlastic, TYRE)
		Kit.rod(model, "Velg", V3(-0.23, 0.95, z), V3(0.23, 0.95, z), 1.25, M.Metal, C.Tin)
	end
	Kit.box(model, "Mesin", V3(0.8, 0.9, 1.3), V3(0, 1.1, 0), M.Metal, C.Steel)
	Kit.rod(model, "Knalpot", V3(0.55, 0.9, 0.4), V3(0.55, 1.1, 2.7), 0.36, M.Metal, C.Tin)
	Kit.beam(model, "Rangka", V3(0, 3, -1.5), V3(0, 1.6, 0.4), 0.5, 0.8, M.SmoothPlastic, paint)
	Kit.box(model, "BodiBelakang", V3(0.85, 0.8, 2.5), CF(0, 2.1, 1.3) * CFrame.Angles(0.1, 0, 0), M.SmoothPlastic, paint)
	for _, s in { -1, 1 } do
		Kit.wedge(model, "Sayap", V3(0.16, 2, 1.4), CF(s * 0.62, 2, -1.05) * CFrame.Angles(0.12, 0, 0), M.SmoothPlastic, paint)
		Kit.box(model, "GarisSayap", V3(0.04, 0.3, 1.1), CF(s * 0.72, 1.7, -0.9) * CFrame.Angles(0.12, 0, 0), M.SmoothPlastic, C.White)
		Kit.rod(model, "Pijakan", V3(s * 0.3, 0.9, 0.1), V3(s * 1, 0.9, 0.1), 0.18, M.Metal, C.Steel)
		Kit.rod(model, "Pegangan", V3(s * 0.5, 3.6, -1.35), V3(s * 1.2, 3.6, -1.2), 0.24, M.SmoothPlastic, TYRE)
		Kit.rod(model, "TangkaiSpion", V3(s * 0.7, 3.7, -1.35), V3(s * 1, 4.4, -1.45), 0.08, M.Metal, C.Steel)
		Kit.box(model, "Spion", V3(0.5, 0.36, 0.1), V3(s * 1, 4.5, -1.45), M.Metal, C.Glass)
		Kit.rod(model, "Garpu", V3(s * 0.26, 0.95, -2.3), V3(s * 0.26, 3.2, -1.6), 0.18, M.Metal, C.Tin)
	end
	Kit.box(model, "Spakbor", V3(0.5, 0.14, 1.7), CF(0, 2.02, -2.4) * CFrame.Angles(0.1, 0, 0), M.SmoothPlastic, paint)
	Kit.box(model, "KepalaMotor", V3(1, 0.8, 0.8), V3(0, 3.5, -1.55), M.SmoothPlastic, paint)
	Kit.box(model, "Jok", V3(0.95, 0.35, 2.9), CF(0, 2.66, 1) * CFrame.Angles(0.05, 0, 0), M.Leather, TYRE)
	Kit.box(model, "LampuBelakang", V3(0.6, 0.24, 0.1), V3(0, 2.1, 2.62), M.SmoothPlastic, C.Red)
	Kit.box(model, "Pelat", V3(0.8, 0.36, 0.06), V3(0, 1.7, 2.7), M.SmoothPlastic, TYRE)
	headlight(model, V3(0, 3.5, -1.95))
	finish(model, body, { { "VehicleSeat", "Driver", V3(0, 2.84, 0.3) }, { "Seat", "Passenger", V3(0, 2.92, 1.7) } })
	Kit.prompt(body, "VehiclePrompt", "Naik", "Motor bebek", 7)
end

local function bicycle(folder, name, paint)
	local model = new(folder, name, "Sepeda")
	local body = Kit.hidden(model, "Chassis", V3(1.1, 1, 4.6), V3(0, 1.1, 0), { CanCollide = true, CanQuery = true })
	body.CustomPhysicalProperties = PhysicalProperties.new(1.2, 0.05, 0, 100, 1)
	-- Roda dari delapan ruas tipis, jadi tengahnya tetap berlubang
	for _, z in { -2.4, 2.3 } do
		for i = 0, 7 do
			local a = i * math.pi / 4
			Kit.box(model, "Ban", V3(0.2, 0.2, 1), CF(0, 1.3, z) * CFrame.Angles(a, 0, 0) * CF(0, 1.17, 0), M.SmoothPlastic, TYRE)
			if i < 3 then
				Kit.box(model, "Jari", V3(0.05, 2.2, 0.05), CF(0, 1.3, z) * CFrame.Angles(i * math.pi / 3, 0, 0), M.Metal, C.Tin)
			end
		end
	end
	for _, line in {
		{ V3(0, 1.3, -2.4), V3(0, 3.6, -1.7) }, { V3(0, 3, -1.8), V3(0, 1.1, 0) }, { V3(0, 1.1, 0), V3(0, 1.3, 2.3) },
		{ V3(0, 1.1, 0), V3(0, 3, 0.8) }, { V3(0, 3.1, -1.75), V3(0, 2.7, 0.7) }, { V3(0, 2.7, 0.7), V3(0, 1.3, 2.3) },
	} do
		Kit.rod(model, "Rangka", line[1], line[2], 0.19, M.Metal, paint)
	end
	Kit.rod(model, "Setang", V3(-1, 3.7, -1.5), V3(1, 3.7, -1.5), 0.15, M.Metal, C.Tin)
	Kit.box(model, "Sadel", V3(0.8, 0.3, 1.1), V3(0, 3.1, 0.8), M.Leather, C.WoodDark)
	Kit.box(model, "Boncengan", V3(0.9, 0.16, 1.7), V3(0, 2.8, 2.3), M.Metal, C.Steel)
	Kit.rod(model, "Gir", V3(-0.1, 1.1, 0), V3(0.1, 1.1, 0), 0.7, M.Metal, C.Tin)
	Kit.box(model, "Keranjang", V3(1.2, 0.8, 0.9), V3(0, 3, -2.7), M.WoodPlanks, C.WoodPale)
	finish(model, body, { { "VehicleSeat", "Driver", V3(0, 3.24, 0.7) }, { "Seat", "Passenger", V3(0, 3, 2.3) } })
	Kit.prompt(body, "VehiclePrompt", "Naik", "Sepeda", 7)
end

-- Sampan kayu panjang; titik nol di muka air
local function sampan(folder, name, paint)
	local model = new(folder, name, "Sampan")
	local body = Kit.hidden(model, "Chassis", V3(3.4, 1.3, 14), V3(0, 0.3, 0), { CanCollide = true, CanQuery = true })
	body.CustomPhysicalProperties = PhysicalProperties.new(0.35, 0.1, 0, 100, 1)
	Kit.box(model, "Lantai", V3(2.8, 0.25, 12), V3(0, 0.05, 0), M.WoodPlanks, C.Wood)
	for _, s in { -1, 1 } do
		Kit.box(model, "Lambung", V3(0.25, 1.4, 11), CF(s * 1.6, 0.55, 0) * CFrame.Angles(0, 0, -s * 0.16), M.WoodPlanks, paint)
		Kit.box(model, "Bibir", V3(0.4, 0.2, 11), V3(s * 1.72, 1.28, 0), M.Wood, C.WoodPale)
		for _, e in { -1, 1 } do
			Kit.beam(model, "Haluan", V3(s * 1.6, 0.6, e * 5.4), V3(0, 1.1, e * 9), 0.25, 1.4, M.WoodPlanks, paint)
		end
	end
	for _, z in { -3.4, 0, 3.4 } do
		Kit.box(model, "Papan", V3(3.1, 0.2, 1.4), V3(0, 0.8, z), M.WoodPlanks, C.WoodPale)
	end
	Kit.rod(model, "Dayung", V3(1.9, 1.5, -1), V3(2.8, 0.1, 6.4), 0.18, M.Wood, C.WoodPale)
	Kit.box(model, "DaunDayung", V3(0.8, 0.12, 1.8), CFrame.lookAt(V3(2.9, 0, 7), V3(3, -0.2, 9)), M.Wood, C.WoodPale)
	finish(model, body, { { "VehicleSeat", "Driver", V3(0, 0.98, 3.4) }, { "Seat", "Passenger", V3(0, 0.98, 0) }, { "Seat", "Passenger", V3(0, 0.98, -3.4) } })
	Kit.prompt(body, "VehiclePrompt", "Naik", "Sampan", 11)
end

-- { cetakan, X, Z, arah hadap dalam derajat, Y }
local SPOTS = {
	-- Taman Bendung
	{ "MotorMerah", -286, 40, 0 }, { "MotorBiru", -291, 40, 0 },
	{ "SepedaHijau", -286, 94, 0 },
	-- Kantor bendung
	{ "MotorBiru", 210, -160, 270 }, { "SepedaMerah", 210, -140, 270 },
	-- Kampung, pos ronda, dan minimarket
	{ "MotorHitam", -318, 146, 90 }, { "MotorMerah", -308, -225.2, 90 }, { "SepedaMerah", -308, -230.8, 90 },
	-- Taman Jerami dan sawah
	{ "MotorHitam", 419, -326, 0 }, { "SepedaMerah", 786, -286, 180 }, { "MotorBiru", 786, -292, 180 },
	-- Dermaga
	{ "SampanHijau", -132, 164, 180, Layout.HULU }, { "SampanBiru", -144, 164, 180, Layout.HULU }, { "SampanMerah", -132, 190, 0, Layout.HULU },
}

return function(root)
	local old = ServerStorage:FindFirstChild("Kendaraan")
	if old then
		old:Destroy()
	end
	local folder = Kit.folder(ServerStorage, "Kendaraan")
	motor(folder, "MotorMerah", rgb(176, 42, 40))
	motor(folder, "MotorBiru", rgb(40, 88, 164))
	motor(folder, "MotorHitam", rgb(54, 54, 60))
	bicycle(folder, "SepedaHijau", rgb(56, 104, 76))
	bicycle(folder, "SepedaMerah", rgb(150, 54, 46))
	sampan(folder, "SampanHijau", rgb(66, 118, 92))
	sampan(folder, "SampanBiru", rgb(64, 110, 158))
	sampan(folder, "SampanMerah", rgb(168, 74, 52))

	local spots = Kit.folder(root, "Parkir")
	for _, item in SPOTS do
		local spot = Kit.hidden(spots, "Titik", V3(1, 0.2, 1), CF(item[2], item[5] or G + 0.1, item[3]) * CFrame.Angles(0, math.rad(item[4]), 0))
		Kit.tag(spot, "VehicleSpot", { Template = item[1] })
	end
end
