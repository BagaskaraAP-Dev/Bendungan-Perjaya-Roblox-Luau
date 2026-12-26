-- Copyright (C) 2026 Bagaskara Amukti Palapa
-- Tampilan memancing: keterangan, tombol Tarik, dan kartu ikan yang didapat.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local hud = script.Parent
local Theme = require(hud:WaitForChild("Theme"))
local Toast = require(hud:WaitForChild("Toast"))
local Ui = require(hud:WaitForChild("Ui"))
local Fishes = require(ReplicatedStorage:WaitForChild("Perjaya"):WaitForChild("Fishes"))
local event = ReplicatedStorage:WaitForChild("Mancing")

local card = Ui.card(hud, "Mancing", UDim2.fromOffset(304, 112))
card.AnchorPoint = Vector2.new(0.5, 1)
card.Position = UDim2.new(0.5, 0, 1, -14)
card.Visible = false
card.ZIndex = 4
local title = Ui.text(card, "", 17, UDim2.fromOffset(12, 6), UDim2.new(1, -24, 0, 22), { Font = Theme.Title })
local note = Ui.text(card, "", 13, UDim2.fromOffset(12, 28), UDim2.new(1, -24, 0, 18), { TextColor3 = Theme.Muted })
local pull = Ui.button(card, "Tarik", UDim2.fromOffset(188, 50), UDim2.fromOffset(10, 52))
local stop = Ui.button(card, "Selesai", UDim2.fromOffset(90, 50), UDim2.fromOffset(204, 52))

-- Tombol E di keyboard dan X di gamepad, hanya aktif selama memancing
local context = Instance.new("InputContext")
context.Name = "MancingContext"
context.Enabled = false
local action = Instance.new("InputAction")
action.Name = "Tarik"
action.Type = Enum.InputActionType.Bool
for _, key in { Enum.KeyCode.E, Enum.KeyCode.ButtonX } do
	local binding = Instance.new("InputBinding")
	binding.KeyCode = key
	binding.Parent = action
end
action.Parent = context
context.Parent = ReplicatedStorage

local function write(a, b)
	title.Text, note.Text = a, b
end

local function show(on)
	card.Visible = on
	if not on then
		context.Enabled = false
	else
		-- Tombol E yang barusan dipakai untuk mulai memancing tidak ikut terhitung sebagai tarikan
		task.delay(0.4, function()
			context.Enabled = card.Visible
		end)
	end
	pull.hit.Text = UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse and "Tarik (E)" or "Tarik"
end

local function tug()
	event:FireServer("tarik")
end
pull.hit.Activated:Connect(tug)
action.Pressed:Connect(tug)
stop.hit.Activated:Connect(function()
	event:FireServer("berhenti")
end)

event.OnClientEvent:Connect(function(kind, a, b, c)
	if kind == "tunggu" then
		show(true)
		pull.set(false)
		write("Menunggu umpan disambar", "Tarik saat pelampung tenggelam")
	elseif kind == "sambar" then
		pull.set(true)
		write("Disambar! Tarik sekarang", "")
	elseif kind == "lepas" then
		pull.set(false)
		if card.Visible then
			write(a, "Umpan dilempar lagi")
		else
			Toast.say(a, 3)
		end
	elseif kind == "dapat" then
		pull.set(false)
		write(a .. ", " .. Fishes.weight(b), c and "Ikan terberatmu sejauh ini" or Fishes.List[a].Note)
	elseif kind == "selesai" then
		pull.set(false)
		show(false)
	end
end)
