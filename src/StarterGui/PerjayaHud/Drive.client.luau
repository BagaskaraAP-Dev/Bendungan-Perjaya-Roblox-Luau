-- Copyright (C) 2026 Bagaskara Amukti Palapa
-- Mengemudikan motor, sepeda, dan sampan di layar pengemudi. Gas dan setir dibaca dari VehicleSeat,
-- jadi keyboard, stik di HP, dan gamepad langsung bekerja.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Toast = require(script.Parent:WaitForChild("Toast"))

local player = Players.LocalPlayer

-- Lift = tinggi pusat badan di atas jalan atau air, Nose = jarak ke ujung depan
local TUNE = {
	Motor = { Top = 54, Reverse = 11, Gain = 20, Brake = 46, Turn = 1.75, Lean = 0.24, Lift = 1.1, Nose = 3.4 },
	Sepeda = { Top = 30, Reverse = 7, Gain = 14, Brake = 36, Turn = 2, Lean = 0.2, Lift = 1.1, Nose = 3.6 },
	Sampan = { Top = 22, Reverse = 8, Gain = 9, Brake = 8, Turn = 1.1, Lean = 0.05, Lift = 0.3, Nose = 9.4, Water = true },
}
local STEP_UP, STEP_DOWN = 2.6, 5 -- undakan tertinggi dan turunan terdalam yang boleh dilewati roda

local water = RaycastParams.new()
water.FilterType = Enum.RaycastFilterType.Include
water.FilterDescendantsInstances = { workspace.Terrain }

local solid = RaycastParams.new()
solid.FilterType = Enum.RaycastFilterType.Exclude
solid.RespectCanCollide = true
solid.IgnoreWater = true
local driven
local function refreshSolid()
	local ignored = { driven }
	for _, other in Players:GetPlayers() do
		table.insert(ignored, other.Character)
	end
	solid.FilterDescendantsInstances = ignored
end
local function watchBody(other)
	other.CharacterAdded:Connect(refreshSolid)
	other.CharacterRemoving:Connect(function()
		task.defer(refreshSolid)
	end)
end
Players.PlayerAdded:Connect(watchBody)
for _, other in Players:GetPlayers() do
	watchBody(other)
end

-- Muka air di titik ini, nil kalau daratan
local function surface(point)
	local hit = workspace:Raycast(point + Vector3.new(0, 4, 0), Vector3.new(0, -16, 0), water)
	return hit and hit.Material == Enum.Material.Water and hit.Position.Y or nil
end

local function drive(seat)
	local model = seat.Parent
	local body = model.PrimaryPart
	local tune = TUNE[model:GetAttribute("Kind")]
	local boat = tune.Water == true
	driven = model
	refreshSolid()

	local grip = Instance.new("Attachment")
	grip.Parent = body
	local align = Instance.new("AlignOrientation")
	align.Mode = Enum.OrientationAlignmentMode.OneAttachment
	align.Attachment0 = grip
	align.MaxTorque = math.huge
	align.Responsiveness = 38
	align.CFrame = body.CFrame.Rotation
	align.Parent = body

	local look = body.CFrame.LookVector * Vector3.new(1, 0, 1)
	local yaw = math.atan2(-look.X, -look.Z)
	local speed, lean, blocked, settled, buoyed = 0, 0, 0, 0, 0
	local normal = Vector3.yAxis
	local level = body.Position.Y - tune.Lift

	local function canGo(flat, side)
		local probe = body.Position + flat * side * tune.Nose
		local wet = surface(probe)
		if boat then
			return wet ~= nil and math.abs(wet - level) < 1.5
		end
		local hit = workspace:Raycast(probe + Vector3.new(0, 4, 0), Vector3.new(0, -14, 0), solid)
		if not hit then
			return false
		end
		local floor, now = hit.Position.Y, body.Position.Y - tune.Lift
		return floor < now + STEP_UP and floor > now - STEP_DOWN and not (wet and wet > floor + 0.5)
	end

	local stepping = RunService.PreSimulation:Connect(function(dt)
		if body.Anchored or not body.Parent then
			return -- server belum menyerahkan kendali
		end
		-- Sesaat setelah kendali diterima, letaknya disamakan dengan catatan server
		if settled < 0.4 then
			settled += dt
			local parked = model:GetAttribute("Parked")
			if parked and (body.Position - parked.Position).Magnitude > 0.7 + math.abs(speed) * 0.4 then
				body.CFrame = parked
				body.AssemblyLinearVelocity, body.AssemblyAngularVelocity = Vector3.zero, Vector3.zero
				speed = 0
			end
		end
		local throttle, steer = seat.ThrottleFloat, seat.SteerFloat
		local target = throttle >= 0 and throttle * tune.Top or throttle * tune.Reverse
		local slowing = target == 0 or target * speed < 0
		local rate = (slowing and tune.Brake * (target == 0 and 0.4 or 1) or tune.Gain) * dt
		speed += math.clamp(target - speed, -rate, rate)

		local pace = math.clamp(math.abs(speed) / 10, 0, 1)
		yaw -= steer * tune.Turn * dt * pace * (speed < 0 and -1 or 1)
		local flat = Vector3.new(-math.sin(yaw), 0, -math.cos(yaw))
		if math.abs(speed) > 0.2 and not canGo(flat, math.sign(speed)) then
			speed = 0
		end

		local position, velocity = body.Position, body.AssemblyLinearVelocity
		local rise
		if boat then
			level = surface(position) or level
			local under = level + tune.Lift + math.sin(os.clock() * 1.7) * 0.05 - position.Y
			buoyed = math.clamp(buoyed + under * dt * 8, -6, 6)
			rise = under * 6 + buoyed
			normal = Vector3.yAxis
		else
			local hit = workspace:Raycast(position + Vector3.new(0, 2, 0), Vector3.new(0, -9, 0), solid)
			local gap = hit and hit.Position.Y + tune.Lift - position.Y
			if gap and gap > -1.2 then
				normal = normal:Lerp(hit.Normal, math.min(1, dt * 9)).Unit
				-- Melawan gravitasi selama satu langkah supaya roda tidak tenggelam
				rise = math.clamp(gap * 10, -18, 18) + workspace.Gravity * dt * 0.6
			else
				normal = normal:Lerp(Vector3.yAxis, math.min(1, dt * 3)).Unit
			end
		end
		local forward = (flat - normal * flat:Dot(normal)).Unit

		-- Menabrak sesuatu: kecepatan sebenarnya jauh di bawah yang diminta
		local real = velocity:Dot(forward)
		blocked = math.abs(speed) > 5 and math.abs(real) < math.abs(speed) * 0.35 and blocked + dt or 0
		if blocked > 0.18 then
			speed, blocked = real, 0
		end

		body.AssemblyLinearVelocity = rise and forward * speed + Vector3.new(0, rise, 0) or Vector3.new(forward.X * speed, velocity.Y, forward.Z * speed)
		lean += (steer * pace * math.min(1, math.abs(speed) / tune.Top) * tune.Lean - lean) * math.min(1, dt * 7)
		align.CFrame = CFrame.lookAt(Vector3.zero, forward, normal) * CFrame.Angles(0, 0, -lean)
	end)

	return function()
		driven = nil
		stepping:Disconnect()
		align:Destroy()
		grip:Destroy()
	end
end

local stop, ride
local function leave()
	if stop then
		stop()
		stop = nil
	end
	local prompt = ride and ride.PrimaryPart and ride.PrimaryPart:FindFirstChildOfClass("ProximityPrompt")
	if prompt then
		prompt.MaxActivationDistance = ride:GetAttribute("PromptReach") or 7
	end
	ride = nil
end

local function follow(character)
	leave()
	local humanoid = character:WaitForChild("Humanoid")
	humanoid:GetPropertyChangedSignal("SeatPart"):Connect(function()
		leave()
		local seat = humanoid.SeatPart
		local model = seat and seat.Parent
		if not model or not model:HasTag("Vehicle") then
			return
		end
		ride = model
		-- Tombol "Bonceng" tidak perlu tampil di layar orang yang sudah duduk di atasnya
		local prompt = model.PrimaryPart:FindFirstChildOfClass("ProximityPrompt")
		if prompt then
			model:SetAttribute("PromptReach", model:GetAttribute("PromptReach") or prompt.MaxActivationDistance)
			prompt.MaxActivationDistance = 0
		end
		local keyboard = UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
		local down = keyboard and "Spasi untuk turun" or "Tombol lompat untuk turun"
		if seat:IsA("VehicleSeat") then
			stop = drive(seat)
			Toast.say((keyboard and "W A S D untuk jalan. " or "Geser stik untuk jalan. ") .. down, 5)
		else
			Toast.say(down, 4)
		end
	end)
	humanoid.Died:Connect(leave)
end
player.CharacterAdded:Connect(follow)
player.CharacterRemoving:Connect(leave)
if player.Character then
	follow(player.Character)
end

-- Suara mesin motor, untuk semua motor yang sedang dikendarai di sekitar pemain
local engines = {}
local function addEngine(model)
	if model:GetAttribute("Kind") ~= "Motor" or not model:IsDescendantOf(workspace) then
		return
	end
	local body = model.PrimaryPart or model:WaitForChild("Chassis", 5)
	if not body then
		return
	end
	local sound = Instance.new("Sound")
	sound.Name = "Mesin"
	sound.SoundId = "rbxassetid://9116982462"
	sound.Looped = true
	sound.Volume = 0.16
	sound.RollOffMaxDistance = 90
	sound.Parent = body
	engines[model] = sound
end
CollectionService:GetInstanceAddedSignal("Vehicle"):Connect(addEngine)
CollectionService:GetInstanceRemovedSignal("Vehicle"):Connect(function(model)
	engines[model] = nil
end)
for _, model in CollectionService:GetTagged("Vehicle") do
	task.spawn(addEngine, model)
end
while true do
	task.wait(0.1)
	for model, sound in engines do
		local seat = model:FindFirstChild("Driver")
		local on = seat ~= nil and seat.Occupant ~= nil
		if on ~= sound.Playing then
			sound.Playing = on
		end
		if on then
			sound.PlaybackSpeed = 0.7 + math.clamp(sound.Parent.AssemblyLinearVelocity.Magnitude / 54, 0, 1) * 0.8
		end
	end
end
