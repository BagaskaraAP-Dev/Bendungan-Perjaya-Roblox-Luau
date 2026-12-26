-- Copyright (C) 2026 Bagaskara Amukti Palapa
-- Mode Foto: HUD hilang, sudut pandang bisa dilebarkan atau dirapatkan, warna foto bisa dipilih, lalu simpan ke galeri.

local CaptureService = game:GetService("CaptureService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")

local Theme = require(script.Parent:WaitForChild("Theme"))
local Toast = require(script.Parent:WaitForChild("Toast"))
local Ui = require(script.Parent:WaitForChild("Ui"))

local FILTERS = {
	{ "Asli", Color3.new(1, 1, 1), 0, 0 },
	{ "Hangat", Color3.fromRGB(255, 232, 204), 0.1, 0.06 },
	{ "Sejuk", Color3.fromRGB(218, 234, 255), 0, 0.06 },
	{ "Kontras", Color3.fromRGB(255, 252, 246), 0.22, 0.24 },
	{ "Hitam putih", Color3.new(1, 1, 1), -1, 0.16 },
}
local FOV = { 70, 90, 50, 30 }
local FOV_NAME = { "Normal", "Lebar", "Dekat", "Tele" }

local PhotoMode = {}

function PhotoMode.new(hud, onClose)
	local bar = Ui.card(hud, "ModeFoto", UDim2.fromOffset(344, 60))
	bar.AnchorPoint = Vector2.new(0.5, 0)
	bar.Position = UDim2.new(0.5, 0, 0, 8)
	bar.Visible = false
	bar.ZIndex = 6
	local take = Ui.button(bar, "Ambil", UDim2.fromOffset(68, Theme.Tap), UDim2.fromOffset(8, 8))
	take.set(true)
	local lens = Ui.button(bar, "Normal", UDim2.fromOffset(76, Theme.Tap), UDim2.fromOffset(82, 8))
	local color = Ui.button(bar, "Asli", UDim2.fromOffset(96, Theme.Tap), UDim2.fromOffset(164, 8))
	local out = Ui.button(bar, "Selesai", UDim2.fromOffset(70, Theme.Tap), UDim2.fromOffset(266, 8))
	local scale = Ui.make("UIScale", {}, bar)

	local effect
	local shown, busy = false, false
	local lensIndex, colorIndex, oldFov = 1, 1, 70

	local function paint()
		local camera = workspace.CurrentCamera
		camera.FieldOfView = FOV[lensIndex]
		lens.hit.Text = FOV_NAME[lensIndex]
		local filter = FILTERS[colorIndex]
		color.hit.Text = filter[1]
		effect.TintColor, effect.Saturation, effect.Contrast = filter[2], filter[3], filter[4]
	end

	local self = {}
	function self.show()
		shown = true
		scale.Scale = math.min(1, (hud.AbsoluteSize.X - 12) / 344)
		oldFov = workspace.CurrentCamera.FieldOfView
		effect = Instance.new("ColorCorrectionEffect")
		effect.Name = "WarnaFoto"
		effect.Parent = workspace.CurrentCamera
		lensIndex, colorIndex = 1, 1
		paint()
		Toast.mute(true)
		ProximityPromptService.Enabled = false
		pcall(function()
			StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false)
		end)
		bar.Visible = true
	end
	function self.hide()
		if not shown then
			return
		end
		shown = false
		bar.Visible = false
		workspace.CurrentCamera.FieldOfView = oldFov
		effect:Destroy()
		Toast.mute(false)
		ProximityPromptService.Enabled = true
		pcall(function()
			StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, true)
		end)
		onClose()
	end

	lens.hit.Activated:Connect(function()
		lensIndex = lensIndex % #FOV + 1
		paint()
	end)
	color.hit.Activated:Connect(function()
		colorIndex = colorIndex % #FILTERS + 1
		paint()
	end)
	out.hit.Activated:Connect(self.hide)
	take.hit.Activated:Connect(function()
		if busy then
			return
		end
		busy = true
		bar.Visible = false
		RunService.PreRender:Wait()
		RunService.PreRender:Wait()
		local id
		local ok = pcall(function()
			CaptureService:CaptureScreenshot(function(content)
				id = content
			end)
		end)
		local began = os.clock()
		while ok and not id and os.clock() - began < 5 do
			task.wait()
		end
		busy = false
		bar.Visible = shown
		if not shown then
			return
		end
		Toast.mute(false)
		if not id then
			Toast.say("Foto belum bisa diambil di perangkat ini", 3)
			return
		end
		local asked = pcall(function()
			CaptureService:PromptSaveCapturesToGallery({ id }, function(results)
				if results and results[id] then
					Toast.say("Foto tersimpan di galeri", 2.5)
				end
			end)
		end)
		if not asked then
			Toast.say("Galeri belum bisa dibuka di perangkat ini", 3)
		end
	end)
	return self
end

return PhotoMode
