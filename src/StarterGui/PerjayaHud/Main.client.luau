-- Copyright (C) 2026 Bagaskara Amukti Palapa
-- HUD: jam WIB dan nama tempat di kiri atas, empat tombol di kanan atas, dan satu papan yang terbuka bergantian.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local hud = script.Parent
local PhotoMode = require(hud:WaitForChild("PhotoMode"))
local SkyControl = require(hud:WaitForChild("SkyControl"))
local SoundControl = require(hud:WaitForChild("SoundControl"))
local Theme = require(hud:WaitForChild("Theme"))
local Toast = require(hud:WaitForChild("Toast"))
local Ui = require(hud:WaitForChild("Ui"))
local shared = ReplicatedStorage:WaitForChild("Perjaya")
local Menu = require(shared:WaitForChild("Menu"))
local Places = require(shared:WaitForChild("Places"))
local Skies = require(shared:WaitForChild("Skies"))
local WibClock = require(shared:WaitForChild("WibClock"))

local player = Players.LocalPlayer
local travel = ReplicatedStorage:WaitForChild("Jelajah")
local order = ReplicatedStorage:WaitForChild("Pesan")

SkyControl.start()
SoundControl.start()

-- Jam dan nama tempat ----------------------------------------------------------------------------
local plaque = Ui.card(hud, "Jam", UDim2.fromOffset(176, 52))
plaque.Position = UDim2.fromOffset(8, 8)
local clock = Ui.text(plaque, "", 22, UDim2.fromOffset(12, 4), UDim2.new(1, -20, 0, 26), { Font = Theme.Title, TextColor3 = Theme.Accent })
local where = Ui.text(plaque, "", 13, UDim2.fromOffset(12, 29), UDim2.new(1, -20, 0, 18))

local function nearest()
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local best, ratio = nil, 1
	if root then
		for _, place in Places do
			local away = (root.Position - place.At) * Vector3.new(1, 0.6, 1)
			local r = away.Magnitude / place.Radius
			if r < ratio then
				best, ratio = place, r
			end
		end
	end
	return best and best.Name or "Tepi Sungai Komering"
end

-- Tombol dan papan -------------------------------------------------------------------------------
local bar = Ui.make("Frame", { Name = "Tombol", BackgroundTransparency = 1, Size = UDim2.fromOffset(326, Theme.Tap), AnchorPoint = Vector2.new(1, 0) }, hud)
local buttons, panels, opened = {}, {}, nil

local function open(name)
	opened = opened ~= name and name or nil
	for key, panel in panels do
		panel.card.Visible = key == opened
	end
	for key, button in buttons do
		button.set(key == opened)
	end
end

local photo = PhotoMode.new(hud, function()
	plaque.Visible, bar.Visible = true, true
	buttons.Foto.set(false)
end)

for i, name in { "Jelajah", "Suasana", "Suara", "Foto" } do
	local button = Ui.button(bar, name, UDim2.fromOffset(77, Theme.Tap), UDim2.fromOffset((i - 1) * 83, 0))
	button.hit.BackgroundTransparency = 0.12
	Ui.make("UIStroke", { Color = Theme.Line, Transparency = 0.6, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, button.hit)
	buttons[name] = button
	if name ~= "Foto" then
		local panel = Ui.panel(hud, name)
		panels[name] = panel
		panel.close.Activated:Connect(function()
			open(nil)
		end)
	end
	button.hit.Activated:Connect(function()
		if name == "Foto" then
			open(nil)
			plaque.Visible, bar.Visible = false, false
			photo.show()
		else
			open(name)
		end
	end)
end
panels.Warung = Ui.panel(hud, "Menu")
panels.Warung.close.Activated:Connect(function()
	open(nil)
end)

-- Menyesuaikan letak dengan layar: HP tegak, HP mendatar, dan PC
local function fit()
	local size = hud.AbsoluteSize
	local narrow = size.X < 540
	bar.Position = narrow and UDim2.new(0, 334, 0, 66) or UDim2.new(1, -8, 0, 8)
	local top = narrow and 118 or 60
	local width = math.min(340, size.X - 16)
	for _, panel in panels do
		panel.card.AnchorPoint = Vector2.new(1, 0)
		panel.card.Position = UDim2.new(1, -8, 0, top)
		local need = 64 + panel.layout.AbsoluteContentSize.Y
		panel.card.Size = UDim2.fromOffset(width, math.clamp(need, 120, math.max(140, math.min(size.Y - top - 10, 470))))
	end
end
hud:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)

-- Jelajah ----------------------------------------------------------------------------------------
local veil = Ui.make("Frame", { Name = "Tirai", BackgroundColor3 = Theme.Card, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1.3), Position = UDim2.fromScale(0, -0.2), ZIndex = 9, Visible = false }, hud)
local moving = false
local function curtain(goal, seconds)
	veil.Visible = true
	local tween = TweenService:Create(veil, TweenInfo.new(seconds), { BackgroundTransparency = goal })
	tween:Play()
	tween.Completed:Wait()
	veil.Visible = goal < 1
end
for i, place in Places do
	local row = Ui.row(panels.Jelajah.list, place.Name, place.Note, i)
	row.mark.Text = "Pergi"
	row.hit.Activated:Connect(function()
		if moving then
			return
		end
		moving = true
		open(nil)
		task.spawn(curtain, 0, 0.18)
		travel:FireServer(i)
		-- Kalau server tidak menjawab, tirainya tetap dibuka lagi
		task.delay(6, function()
			if moving then
				moving = false
				curtain(1, 0.3)
			end
		end)
	end)
end
travel.OnClientEvent:Connect(function(index)
	local place = Places[index]
	local camera = workspace.CurrentCamera
	local look = CFrame.Angles(0, math.rad(place.Look), 0)
	camera.CFrame = CFrame.lookAt(place.At + Vector3.new(0, 9, 0) - look.LookVector * 14, place.At + Vector3.new(0, 5, 0))
	task.wait(0.2)
	if moving then
		moving = false
		curtain(1, 0.35)
	end
	Toast.say(place.Name, 2)
end)

-- Suasana ----------------------------------------------------------------------------------------
local moods = {}
for i, choice in Skies.Choices do
	local row = Ui.row(panels.Suasana.list, choice.Name, choice.Note, i)
	moods[i] = row
	row.hit.Activated:Connect(function()
		SkyControl.choose(i)
		for k, other in moods do
			other.set(k == i)
		end
	end)
end
moods[1].set(true)

-- Suara ------------------------------------------------------------------------------------------
local nature = Ui.row(panels.Suara.list, "Suara alam", "Air terjun, saluran, dan angin", 1)
local music = Ui.row(panels.Suara.list, "Musik", "", 2)
local quieter = Ui.row(panels.Suara.list, "Pelankan musik", "", 3)
local louder = Ui.row(panels.Suara.list, "Keraskan musik", "", 4)
local skip = Ui.row(panels.Suara.list, "Lagu berikutnya", "Lagu Komering dan APM Music", 5)
local function paintSound()
	nature.set(SoundControl.nature)
	nature.mark.Text = SoundControl.nature and "Nyala" or "Mati"
	music.set(SoundControl.music)
	music.mark.Text = SoundControl.music and "Nyala" or "Mati"
	music.note.Text = SoundControl.title()
	local level = string.format("%d%%", math.round(SoundControl.level * 100))
	quieter.note.Text, louder.note.Text = "Sekarang " .. level, "Sekarang " .. level
end
SoundControl.changed = paintSound
paintSound()
nature.hit.Activated:Connect(function()
	SoundControl.setNature(not SoundControl.nature)
end)
music.hit.Activated:Connect(function()
	SoundControl.setMusic(not SoundControl.music)
end)
quieter.hit.Activated:Connect(function()
	SoundControl.setLevel(SoundControl.level - 0.1)
end)
louder.hit.Activated:Connect(function()
	SoundControl.setLevel(SoundControl.level + 0.1)
end)
skip.hit.Activated:Connect(SoundControl.next)

-- Warung -----------------------------------------------------------------------------------------
for i, item in Menu do
	local row = Ui.row(panels.Warung.list, item.Name, item.Note, i)
	row.mark.Text = "Pesan"
	row.hit.Activated:Connect(function()
		order:FireServer(i)
		open(nil)
		Toast.say(item.Name .. " siap, silakan duduk di bangku", 2.5)
	end)
end
order.OnClientEvent:Connect(function()
	if opened ~= "Warung" then
		open("Warung")
		fit()
	end
end)

for _, panel in panels do
	panel.layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(fit)
end
fit()
task.delay(2, function()
	Toast.say("Selamat datang di Bendungan Perjaya. Buka Jelajah untuk pindah tempat.", 6)
end)

while true do
	local hour = SkyControl.choice == 1 and WibClock.hour() or SkyControl.hour
	clock.Text = WibClock.text(hour) .. (SkyControl.choice == 1 and " WIB" or "")
	where.Text = nearest()
	task.wait(0.5)
end
