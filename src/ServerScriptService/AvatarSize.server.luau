-- Copyright (C) 2026 Bagaskara Amukti Palapa
-- Mengecilkan avatar supaya pas dengan pintu, bangku, dan motornya. Yang tinggi tetap paling tinggi, yang mungil dibiarkan.

local Players = game:GetService("Players")

local NORMAL = 5 -- tinggi avatar biasa dalam stud, dari telapak kaki ke puncak kepala
local SHRINK = 0.84
local EASE = 0.25 -- sisa tinggi di atas NORMAL yang masih terlihat, supaya yang tinggi tetap paling tinggi
local TALLEST = 4.8
local SMALLEST = 3.5
local SCALES = { "BodyHeightScale", "BodyWidthScale", "BodyDepthScale", "HeadScale" }

local function goalFor(height)
	if height <= SMALLEST then
		return height
	end
	return math.clamp(NORMAL * SHRINK * math.min(height / NORMAL, 1) + math.max(height - NORMAL, 0) * EASE, SMALLEST, TALLEST)
end

-- Badan saja. Topi, sayap, dan rambut tidak ikut dihitung.
local function heightOf(character, root)
	local low, high = math.huge, -math.huge
	for _, part in character:GetChildren() do
		if part:IsA("BasePart") and part ~= root then
			local spot, half = root.CFrame:ToObjectSpace(part.CFrame), part.Size / 2
			local reach = math.abs(spot.RightVector.Y) * half.X + math.abs(spot.UpVector.Y) * half.Y + math.abs(spot.LookVector.Y) * half.Z
			low, high = math.min(low, spot.Y - reach), math.max(high, spot.Y + reach)
		end
	end
	return high - low
end

-- Roblox masih mengubah ukuran badan sesaat setelah penampilannya dimuat, jadi tingginya baru dipakai kalau sudah tetap.
local function settledHeight(character, root)
	local last, calm = 0, 0
	for _ = 1, 50 do
		task.wait(0.1)
		if not root:IsDescendantOf(workspace) then
			return nil
		end
		local height = heightOf(character, root)
		calm = math.abs(height - last) < 0.05 and calm + 1 or 0
		last = height
		if calm >= 6 then
			break
		end
	end
	return last > 1 and last < 40 and last or nil
end

local function resize(character, humanoid, factor)
	if humanoid.RigType == Enum.HumanoidRigType.R6 then
		character:ScaleTo(character:GetScale() * factor)
		return
	end
	for _, name in SCALES do
		local value = humanoid:FindFirstChild(name)
		if value then
			value.Value *= factor
		end
	end
end

local function fit(character)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart")
	if not humanoid or not root or character:GetAttribute("FullHeight") then
		return
	end
	local height = settledHeight(character, root)
	if not height or character:GetAttribute("FullHeight") then
		return
	end
	character:SetAttribute("FullHeight", height)
	local goal = goalFor(height)
	if goal / height < 0.99 then
		resize(character, humanoid, goal / height)
	end
end

local function watch(player)
	player.CharacterAppearanceLoaded:Connect(fit)
	if player.Character and player:HasAppearanceLoaded() then
		fit(player.Character)
	end
end

Players.PlayerAdded:Connect(watch)
for _, player in Players:GetPlayers() do
	task.spawn(watch, player)
end
