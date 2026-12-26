-- Copyright (C) 2026 Bagaskara Amukti Palapa
-- Jelajah (pindah tempat), pesanan warung, kentongan, dan jam langit di server.

local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local shared = ReplicatedStorage:WaitForChild("Perjaya")
local Menu = require(shared:WaitForChild("Menu"))
local Places = require(shared:WaitForChild("Places"))
local WibClock = require(shared:WaitForChild("WibClock"))

local function remote(name)
	local event = Instance.new("RemoteEvent")
	event.Name = name
	event.Parent = ReplicatedStorage
	return event
end
local travel, order = remote("Jelajah"), remote("Pesan")

local lastCall = {}
local function ready(player, key, gap)
	local mine = lastCall[player] or {}
	lastCall[player] = mine
	if os.clock() - (mine[key] or 0) < gap then
		return false
	end
	mine[key] = os.clock()
	return true
end
Players.PlayerRemoving:Connect(function(player)
	lastCall[player] = nil
end)

local function body(player)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if humanoid and root and humanoid.Health > 0 then
		return character, humanoid, root
	end
	return nil
end

-- Jelajah ----------------------------------------------------------------------------------------
travel.OnServerEvent:Connect(function(player, index)
	local place = type(index) == "number" and Places[index]
	local character, humanoid, root = body(player)
	if not place or not character or not ready(player, "travel", 1.5) then
		return
	end
	-- Daerah tujuan dimuat dulu supaya pemain tidak jatuh menembus tanah yang belum ada
	pcall(function()
		player:RequestStreamAroundAsync(place.At, 4)
	end)
	character, humanoid, root = body(player)
	if not character then
		return
	end
	if humanoid.SeatPart then
		humanoid.Sit = false
		task.wait(0.15)
	end
	-- Berpencar sedikit kalau tujuannya sama
	local spread = Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * 3
	character:PivotTo(CFrame.new(place.At + spread + Vector3.new(0, humanoid.HipHeight + root.Size.Y / 2 + 0.6, 0)) * CFrame.Angles(0, math.rad(place.Look), 0))
	root.AssemblyLinearVelocity = Vector3.zero
	travel:FireClient(player, index)
end)

-- Warung -----------------------------------------------------------------------------------------
local rgb = Color3.fromRGB
local M = Enum.Material
local RECIPE = {
	["Kopi Hitam"] = { { "Cylinder", 1.1, 0.8, 0, M.Glass, rgb(74, 44, 28), 0.05 }, { "Cylinder", 0.12, 1.2, -0.56, M.SmoothPlastic, rgb(238, 236, 230), 0 } },
	["Es Teh"] = { { "Cylinder", 1.5, 0.8, 0, M.Glass, rgb(190, 108, 48), 0.15 }, { "Cylinder", 1, 0.12, 0.9, M.SmoothPlastic, rgb(214, 60, 52), 0 } },
	["Es Kelapa"] = { { "Ball", 1.5, 1.5, 0, M.Grass, rgb(104, 148, 72), 0 }, { "Cylinder", 1, 0.12, 1, M.SmoothPlastic, rgb(250, 246, 238), 0 } },
	["Pempek"] = { { "Cylinder", 0.16, 1.7, -0.1, M.SmoothPlastic, rgb(240, 238, 232), 0 }, { "Block", 0.45, 1.1, 0.2, M.SmoothPlastic, rgb(214, 168, 104), 0 } },
	["Pisang Goreng"] = { { "Cylinder", 0.16, 1.6, -0.1, M.SmoothPlastic, rgb(72, 118, 190), 0 }, { "Block", 0.4, 1.2, 0.2, M.Grass, rgb(206, 144, 62), 0 } },
}

local function serve(name)
	local tool = Instance.new("Tool")
	tool.Name = name
	tool.CanBeDropped = false
	tool.ToolTip = name
	local handle
	for i, item in RECIPE[name] do
		local part = Instance.new("Part")
		part.Name = i == 1 and "Handle" or "Bagian"
		part.Shape = Enum.PartType[item[1]]
		part.Size = item[1] == "Cylinder" and Vector3.new(item[2], item[3], item[3]) or item[1] == "Ball" and Vector3.one * item[2] or Vector3.new(item[3], item[2], item[3] * 0.7)
		part.Material, part.Color, part.Transparency = item[5], item[6], item[7]
		part.CanCollide, part.CanQuery, part.Massless, part.CastShadow = false, false, true, false
		local upright = item[1] == "Cylinder" and CFrame.Angles(0, 0, math.pi / 2) or CFrame.identity
		part.CFrame = CFrame.new(0, item[4], 0) * upright
		if handle then
			local weld = Instance.new("WeldConstraint")
			weld.Part0, weld.Part1 = handle, part
			weld.Parent = part
		else
			handle = part
			-- Gelas dipegang tegak walau tabungnya direbahkan
			tool.Grip = upright:Inverse() * CFrame.new(0, 0.1, 0.1)
		end
		part.Parent = tool
	end
	return tool
end

order.OnServerEvent:Connect(function(player, index)
	local item = type(index) == "number" and Menu[index]
	local character, humanoid, root = body(player)
	if not item or not character or not ready(player, "order", 1) then
		return
	end
	local near = false
	for _, prompt in CollectionService:GetTagged("Pesanan") do
		local counter = prompt.Parent
		near = near or counter:IsA("BasePart") and (counter.Position - root.Position).Magnitude < 22
	end
	if not near then
		return
	end
	-- Satu pesanan di tangan, yang lama diganti
	for _, holder in { character, player:FindFirstChildOfClass("Backpack") } do
		for _, old in holder:GetChildren() do
			if old:IsA("Tool") and RECIPE[old.Name] then
				old:Destroy()
			end
		end
	end
	local tool = serve(item.Name)
	tool.Parent = player:FindFirstChildOfClass("Backpack")
	humanoid:EquipTool(tool)
end)

ProximityPromptService.PromptTriggered:Connect(function(prompt, player)
	if prompt:HasTag("Pesanan") then
		order:FireClient(player, prompt.ObjectText)
	elseif prompt:HasTag("Kentongan") and ready(player, "kentongan", 0.35) then
		local sound = prompt.Parent:FindFirstChild("Bunyi")
		if not sound then
			sound = Instance.new("Sound")
			sound.Name = "Bunyi"
			sound.SoundId = "rbxassetid://9120917438"
			sound.Volume = 1.6
			sound.PlaybackSpeed = 0.62
			sound.RollOffMaxDistance = 140
			sound.Parent = prompt.Parent
		end
		sound:Play()
	end
end)

-- Langit server mengikuti WIB, jadi layar pertama pemain sudah benar sebelum skripnya berjalan
while true do
	Lighting.ClockTime = WibClock.hour()
	task.wait(20)
end
