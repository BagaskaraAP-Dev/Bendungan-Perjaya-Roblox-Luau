-- Copyright (C) 2026 Bagaskara Amukti Palapa
-- Pesan singkat di atas tengah layar. Hanya satu yang tampil pada satu waktu.

local TextService = game:GetService("TextService")

local Theme = require(script.Parent:WaitForChild("Theme"))
local Ui = require(script.Parent:WaitForChild("Ui"))

local hud = script.Parent
local card = Ui.card(hud, "Pesan", UDim2.fromOffset(200, 40))
card.AnchorPoint = Vector2.new(0.5, 0)
card.Visible = false
card.Active = false
card.ZIndex = 8
local label = Ui.text(card, "", 15, UDim2.fromOffset(14, 0), UDim2.new(1, -28, 1, 0), { TextXAlignment = Enum.TextXAlignment.Center, TextWrapped = true, TextTruncate = Enum.TextTruncate.None })

local Toast = { muted = false }
local serial = 0

function Toast.say(text, seconds)
	serial += 1
	local mine = serial
	local width = math.min(420, hud.AbsoluteSize.X - 24)
	local bounds = TextService:GetTextSize(text, 15, Theme.Body, Vector2.new(width - 32, 200))
	label.Text = text
	card.Size = UDim2.fromOffset(math.min(width, bounds.X + 40), bounds.Y + 22)
	card.Position = UDim2.new(0.5, 0, 0, hud.AbsoluteSize.X < 620 and 118 or 62)
	card.Visible = not Toast.muted
	task.delay(seconds or 3, function()
		if mine == serial then
			card.Visible = false
		end
	end)
end

function Toast.mute(value)
	Toast.muted = value
	card.Visible = false
end

return Toast
