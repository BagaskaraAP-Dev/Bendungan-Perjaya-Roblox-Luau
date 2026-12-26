-- Copyright (C) 2026 Bagaskara Amukti Palapa
-- Memancing: server memegang joran, menunggu gigitan, lalu menilai tarikan pemain.

local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fishes = require(ReplicatedStorage:WaitForChild("Perjaya"):WaitForChild("Fishes"))

local LAG = 0.6 -- kelonggaran jaringan saat menilai tarikan
local STRAY = 7 -- menjauh lebih dari ini berarti selesai

local event = Instance.new("RemoteEvent")
event.Name = "Mancing"
event.Parent = ReplicatedStorage

local random = Random.new()
local sessions, busy = {}, {}

local function piece(name, size, color, material, parent)
	local part = Instance.new("Part")
	part.Name, part.Size, part.Color, part.Material = name, size, color, material
	part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow, part.Massless = false, false, false, false, true
	part.Parent = parent
	return part
end

-- Joran dipegang di tangan kanan, kail mengapung di air, dan senarnya terlihat oleh semua pemain
local function gear(character, target)
	local hand = character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm")
	if not hand then
		return nil
	end
	local model = Instance.new("Model")
	model.Name = "Joran"
	local rod = piece("Batang", Vector3.new(0.14, 0.14, 7), Color3.fromRGB(96, 66, 42), Enum.Material.Wood, model)
	local weld = Instance.new("Weld")
	weld.Part0, weld.Part1 = hand, rod
	weld.C0 = CFrame.new(0, -0.2, 0) * CFrame.Angles(math.rad(-46), 0, 0) * CFrame.new(0, 0, -2.6)
	weld.Parent = rod
	local float = piece("Pelampung", Vector3.new(0.5, 0.5, 0.5), Color3.fromRGB(226, 66, 48), Enum.Material.SmoothPlastic, model)
	float.Shape = Enum.PartType.Ball
	float.Anchored = true
	float.CFrame = CFrame.new(target)
	local tip, ring = Instance.new("Attachment"), Instance.new("Attachment")
	tip.Position = Vector3.new(0, 0, -3.5)
	tip.Parent, ring.Parent = rod, float
	local line = Instance.new("Beam")
	line.Attachment0, line.Attachment1 = tip, ring
	line.Width0, line.Width1 = 0.05, 0.05
	line.CurveSize0, line.CurveSize1 = 0, 1.5
	line.Color = ColorSequence.new(Color3.fromRGB(240, 240, 240))
	line.Transparency = NumberSequence.new(0.25)
	line.FaceCamera = true
	line.Parent = rod
	model.Parent = character
	return model, float
end

-- Mencari permukaan air di depan titik mancing
local function water(spot)
	local reach = spot:GetAttribute("Reach") or 13
	for _ = 1, 8 do
		local point = (spot.CFrame * CFrame.new(random:NextNumber(-2.5, 2.5), 0, -reach - random:NextNumber(-1.5, 2.5))).Position
		local hit = workspace:Raycast(point + Vector3.new(0, 4, 0), Vector3.new(0, -36, 0))
		if hit and hit.Material == Enum.Material.Water then
			return hit.Position
		end
	end
	return nil
end

local function finish(player)
	local session = sessions[player]
	if session then
		sessions[player] = nil
		busy[session.prompt] = nil
		session.prompt.Enabled = true
		session.gear:Destroy()
		if player.Parent then
			event:FireClient(player, "selesai")
		end
	end
end

-- Menunggu beberapa saat; false kalau sesinya sudah berganti tahap
local function hold(player, session, seconds)
	local serial = session.serial
	task.wait(seconds)
	return sessions[player] == session and session.serial == serial
end

local function wait(player, session)
	session.serial += 1
	session.stage = "tunggu"
	session.float.CFrame = CFrame.new(session.target)
	event:FireClient(player, "tunggu")
	task.spawn(function()
		if not hold(player, session, random:NextNumber(3.5, 8)) then
			return
		end
		session.stage, session.since = "sambar", os.clock()
		session.float.CFrame = CFrame.new(session.target - Vector3.new(0, 0.7, 0))
		event:FireClient(player, "sambar")
		if hold(player, session, Fishes.Window + LAG) then
			event:FireClient(player, "lepas", "Terlambat, ikannya lepas")
			if hold(player, session, 1.6) then
				wait(player, session)
			end
		end
	end)
end

local function pull(player, session)
	session.serial += 1
	if session.stage ~= "sambar" then
		session.stage = "jeda"
		event:FireClient(player, "lepas", "Terlalu cepat, umpannya belum disambar")
	else
		session.stage = "jeda"
		local name, kg = Fishes.pick(random, session.habitat)
		local stats = player:FindFirstChild("leaderstats")
		local total = stats and stats:FindFirstChild("Ikan")
		if total then
			total.Value += 1
		end
		local best = player:GetAttribute("Best" .. name) or 0
		if kg > best then
			player:SetAttribute("Best" .. name, kg)
		end
		session.float.CFrame = CFrame.new(session.target)
		event:FireClient(player, "dapat", name, kg, kg > best)
	end
	task.spawn(function()
		if hold(player, session, 2.6) then
			wait(player, session)
		end
	end)
end

ProximityPromptService.PromptTriggered:Connect(function(prompt, player)
	if not prompt:HasTag("FishPrompt") or sessions[player] or busy[prompt] then
		return
	end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not humanoid or not root or humanoid.Health <= 0 or humanoid.SeatPart then
		return
	end
	local spot = prompt.Parent
	local target = water(spot)
	if not target then
		event:FireClient(player, "lepas", "Airnya tertutup perahu, coba sebentar lagi")
		return
	end
	humanoid:UnequipTools()
	-- Berdiri menghadap air
	character:PivotTo(CFrame.new(spot.Position + Vector3.new(0, root.Position.Y - spot.Position.Y, 0)) * spot.CFrame.Rotation)
	local model, float = gear(character, target)
	if not model then
		return
	end
	busy[prompt] = player
	prompt.Enabled = false
	sessions[player] = { prompt = prompt, spot = spot, target = target, gear = model, float = float, character = character, habitat = spot:GetAttribute("Habitat") or "Hulu", stage = "tunggu", serial = 0 }
	wait(player, sessions[player])
end)

local last = {}
event.OnServerEvent:Connect(function(player, action)
	local session = sessions[player]
	if not session or os.clock() - (last[player] or 0) < 0.15 then
		return
	end
	last[player] = os.clock()
	if action == "berhenti" then
		finish(player)
	elseif action == "tarik" and session.stage ~= "jeda" then
		pull(player, session)
	end
end)

local function join(player)
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	local total = Instance.new("IntValue")
	total.Name = "Ikan"
	total.Parent = stats
	stats.Parent = player
end
Players.PlayerAdded:Connect(join)
for _, player in Players:GetPlayers() do
	join(player)
end
Players.PlayerRemoving:Connect(function(player)
	finish(player)
	last[player] = nil
end)

while true do
	task.wait(0.4)
	for player, session in table.clone(sessions) do
		local root = session.character:FindFirstChild("HumanoidRootPart")
		local humanoid = session.character:FindFirstChildOfClass("Humanoid")
		if player.Character ~= session.character or not root or not humanoid or humanoid.Health <= 0 or humanoid.SeatPart
			or (root.Position - session.spot.Position).Magnitude > STRAY then
			finish(player)
		end
	end
end
