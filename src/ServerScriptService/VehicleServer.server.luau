-- Copyright (C) 2026 Bagaskara Amukti Palapa
-- Memunculkan motor, sepeda, dan sampan di titik parkir, memberi kendali ke pengemudi, dan memulangkan yang ditinggal.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ServerStorage = game:GetService("ServerStorage")

local LEFT_ALONE = 60 -- detik sebelum kendaraan kosong kembali ke parkirannya
local PRIVACY = 16 -- tidak ditarik selama masih ada pemain sedekat ini
local SUNK = 4 -- motor dan sepeda di bawah ketinggian ini tercebur
local JOIN = { Motor = "Bonceng", Sepeda = "Bonceng", Sampan = "Ikut naik" }

local templates = ServerStorage:WaitForChild("Kendaraan")
local garage = Instance.new("Folder")
garage.Name = "Kendaraan"
garage.Parent = workspace

local fleet = {}

local function park(vehicle)
	vehicle.body.Anchored = true
	vehicle.body.AssemblyLinearVelocity = Vector3.zero
	vehicle.body.AssemblyAngularVelocity = Vector3.zero
end

local function whole(vehicle)
	return vehicle.model.Parent ~= nil and vehicle.body.Parent ~= nil and vehicle.driver.Parent ~= nil
end

local function freeSeat(vehicle)
	for _, seat in vehicle.passengers do
		if not seat.Occupant then
			return seat
		end
	end
	return nil
end

local function empty(vehicle)
	if vehicle.driver.Occupant then
		return false
	end
	for _, seat in vehicle.passengers do
		if seat.Occupant then
			return false
		end
	end
	return true
end

local function spawnAt(spot)
	local model = templates[spot:GetAttribute("Template")]:Clone()
	local kind = model:GetAttribute("Kind")
	local vehicle = {
		spot = spot, model = model, body = model.PrimaryPart, driver = model.Driver, passengers = {},
		floats = kind == "Sampan", home = spot.CFrame, emptySince = os.clock(),
		prompt = model.PrimaryPart:FindFirstChildOfClass("ProximityPrompt"),
	}
	for _, item in model:GetChildren() do
		if item.Name == "Passenger" then
			table.insert(vehicle.passengers, item)
		end
	end
	-- Titik nol model ada di permukaan jalan, sedangkan pusat badannya lebih tinggi
	vehicle.home = spot.CFrame * CFrame.new(vehicle.body.Position)
	model:PivotTo(vehicle.home)
	park(vehicle)

	local function refresh()
		vehicle.prompt.Enabled = not vehicle.driver.Occupant or freeSeat(vehicle) ~= nil
		vehicle.prompt.ActionText = vehicle.driver.Occupant and JOIN[kind] or "Naik"
		if empty(vehicle) then
			vehicle.emptySince = os.clock()
		end
	end
	-- Badan dilepas setelah pemain benar-benar ada di kursi, supaya kendaraan tidak tertarik ke tempat ia berdiri tadi
	local function release(humanoid, player)
		while vehicle.driver.Occupant == humanoid do
			task.wait(0.1)
			local root = humanoid.RootPart
			if not root or not root.Parent or not player.Parent or not whole(vehicle) then
				return
			end
			local offset = vehicle.driver.CFrame:PointToObjectSpace(root.Position)
			if offset.X ^ 2 + offset.Z ^ 2 < 0.8 then
				break
			end
		end
		if vehicle.driver.Occupant == humanoid and whole(vehicle) then
			model:SetAttribute("Parked", vehicle.body.CFrame)
			vehicle.body.Anchored = false
			vehicle.body:SetNetworkOwner(player)
		end
	end
	vehicle.driver:GetPropertyChangedSignal("Occupant"):Connect(function()
		if not whole(vehicle) then
			return
		end
		local humanoid = vehicle.driver.Occupant
		local player = humanoid and Players:GetPlayerFromCharacter(humanoid.Parent)
		if player then
			task.spawn(release, humanoid, player)
		else
			park(vehicle)
			local pitch, yaw = vehicle.body.CFrame:ToOrientation()
			vehicle.body.CFrame = CFrame.new(vehicle.body.Position) * CFrame.fromOrientation(pitch, yaw, 0)
		end
		refresh()
	end)
	for _, seat in vehicle.passengers do
		seat:GetPropertyChangedSignal("Occupant"):Connect(refresh)
	end
	model.Parent = garage
	fleet[model] = vehicle
end

for _, spot in CollectionService:GetTagged("VehicleSpot") do
	spawnAt(spot)
end

ProximityPromptService.PromptTriggered:Connect(function(prompt, player)
	if not prompt:HasTag("VehiclePrompt") then
		return
	end
	local model = prompt:FindFirstAncestorOfClass("Model")
	local vehicle = model and fleet[model]
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if not vehicle or not whole(vehicle) or not humanoid or humanoid.Health <= 0 or humanoid.SeatPart then
		return
	end
	local seat = not vehicle.driver.Occupant and vehicle.driver or freeSeat(vehicle)
	if seat then
		seat:Sit(humanoid)
	end
end)

local function someoneNear(position)
	for _, player in Players:GetPlayers() do
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if root and (root.Position - position).Magnitude < PRIVACY then
			return true
		end
	end
	return false
end

local function sendHome(vehicle)
	park(vehicle)
	vehicle.model:PivotTo(vehicle.home)
end

local function check(vehicle)
	if not whole(vehicle) then
		fleet[vehicle.model] = nil
		vehicle.model:Destroy()
		spawnAt(vehicle.spot)
	elseif empty(vehicle) then
		local at = vehicle.body.Position
		local away = (at - vehicle.home.Position).Magnitude > 3
		if away and not vehicle.floats and at.Y < SUNK then
			sendHome(vehicle)
		elseif away and os.clock() - vehicle.emptySince > LEFT_ALONE and not someoneNear(at) then
			sendHome(vehicle)
		end
	end
end

while true do
	task.wait(2)
	for _, vehicle in table.clone(fleet) do
		local ok, problem = pcall(check, vehicle)
		if not ok then
			warn("Kendaraan " .. vehicle.model.Name .. ": " .. tostring(problem))
		end
	end
end
