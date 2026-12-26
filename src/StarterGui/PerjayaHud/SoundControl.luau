-- Copyright (C) 2026 Bagaskara Amukti Palapa
-- Suara alam dan musik latar, masing-masing dengan sakelarnya sendiri.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Songs = require(ReplicatedStorage:WaitForChild("Perjaya"):WaitForChild("Songs"))

local SoundControl = { nature = true, music = true, level = 0.3, index = 1, changed = nil }

local function group(name)
	local item = Instance.new("SoundGroup")
	item.Name = name
	item.Parent = SoundService
	return item
end
local natureGroup, musicGroup = group("Alam"), group("Musik")
musicGroup.Volume = SoundControl.level

-- Suara 3D di dunia (air terjun, saluran) dan angin yang mengikuti pemain
local function join(sound)
	sound.SoundGroup = natureGroup
	if not sound.IsPlaying then
		sound:Play()
	end
end
CollectionService:GetInstanceAddedSignal("Alam"):Connect(join)
for _, sound in CollectionService:GetTagged("Alam") do
	join(sound)
end
local wind = Instance.new("Sound")
wind.Name = "Angin"
wind.SoundId = "rbxassetid://9125742262"
wind.Volume, wind.Looped = 0.16, true
wind.SoundGroup = natureGroup
wind.Parent = SoundService
wind:Play()

local player = Instance.new("Sound")
player.Name = "Lagu"
player.Volume = 1
player.SoundGroup = musicGroup
player.Parent = SoundService

local function notify()
	if SoundControl.changed then
		SoundControl.changed()
	end
end

local LOAD_LIMIT = 15 -- detik
local turn = 0

local function play(index)
	turn += 1
	local mine = turn
	SoundControl.index = (index - 1) % #Songs + 1
	player.SoundId = "rbxassetid://" .. Songs[SoundControl.index].Id
	player.TimePosition = 0
	if SoundControl.music then
		player:Play()
	end
	notify()
	-- Lagu yang gagal dimuat dilewati supaya musik tidak berhenti
	task.delay(LOAD_LIMIT, function()
		if mine == turn and not player.IsLoaded then
			play(index + 1)
		end
	end)
end
-- Play() yang dipanggil langsung di dalam Ended tidak jalan, jadi ditunda sesaat
player.Ended:Connect(function()
	task.defer(play, SoundControl.index + 1)
end)

function SoundControl.title()
	return Songs[SoundControl.index].Title
end

function SoundControl.next()
	play(SoundControl.index + 1)
end

function SoundControl.setNature(on)
	SoundControl.nature = on
	TweenService:Create(natureGroup, TweenInfo.new(0.4), { Volume = on and 1 or 0 }):Play()
	notify()
end

function SoundControl.setMusic(on)
	SoundControl.music = on
	if on then
		player:Play()
	else
		player:Pause()
	end
	notify()
end

function SoundControl.setLevel(level)
	SoundControl.level = math.clamp(level, 0, 1)
	musicGroup.Volume = SoundControl.level
	notify()
end

function SoundControl.start()
	play(1)
end

return SoundControl
