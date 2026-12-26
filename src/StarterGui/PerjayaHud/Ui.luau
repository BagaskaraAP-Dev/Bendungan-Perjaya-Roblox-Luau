-- Copyright (C) 2026 Bagaskara Amukti Palapa
-- Komponen HUD: papan, teks, tombol, dan baris daftar.

local TweenService = game:GetService("TweenService")

local Theme = require(script.Parent:WaitForChild("Theme"))

local Ui = {}

function Ui.make(class, props, parent)
	local object = Instance.new(class)
	if object:IsA("GuiObject") then
		object.BorderSizePixel = 0
	end
	for key, value in props do
		object[key] = value
	end
	object.Parent = parent
	return object
end
local make = Ui.make

function Ui.corner(parent, radius)
	return make("UICorner", { CornerRadius = UDim.new(0, radius or Theme.Corner) }, parent)
end

function Ui.card(parent, name, size)
	local card = make("Frame", { Name = name, Size = size, BackgroundColor3 = Theme.Card, BackgroundTransparency = Theme.CardTransparency, Active = true }, parent)
	Ui.corner(card)
	make("UIStroke", { Color = Theme.Line, Transparency = 0.55, Thickness = 1 }, card)
	return card
end

function Ui.text(parent, text, size, position, box, options)
	local label = make("TextLabel", {
		BackgroundTransparency = 1, Text = text, TextSize = size, Font = Theme.Body, TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Position = position, Size = box,
	}, parent)
	for key, value in options or {} do
		label[key] = value
	end
	return label
end

-- Tombol teks. on = sedang aktif, warnanya kuning kerb.
function Ui.button(parent, text, size, position)
	local button = make("TextButton", {
		Name = text, Text = text, Size = size, Position = position or UDim2.new(), AutoButtonColor = false,
		BackgroundColor3 = Theme.Row, BackgroundTransparency = 0.05, TextColor3 = Theme.Text, TextSize = 16, Font = Theme.Title,
	}, parent)
	Ui.corner(button)
	local on, over = false, false
	local function paint()
		local color = on and Theme.Accent or over and Theme.RowHover or Theme.Row
		TweenService:Create(button, Theme.Quick, { BackgroundColor3 = color }):Play()
		button.TextColor3 = on and Theme.OnAccent or Theme.Text
	end
	button.MouseEnter:Connect(function()
		over = true
		paint()
	end)
	button.MouseLeave:Connect(function()
		over = false
		paint()
	end)
	local self = { hit = button }
	function self.set(value)
		on = value
		paint()
	end
	return self
end

-- Baris daftar dua tingkat: judul dan keterangan, dengan tanda di kanan
function Ui.row(parent, title, note, order)
	local row = Ui.button(parent, "", UDim2.new(1, 0, 0, 54))
	row.hit.Name = title
	row.hit.LayoutOrder = order or 0
	row.title = Ui.text(row.hit, title, 16, UDim2.fromOffset(12, 7), UDim2.new(1, -76, 0, 20))
	row.note = Ui.text(row.hit, note or "", 13, UDim2.fromOffset(12, 28), UDim2.new(1, -24, 0, 18), { TextColor3 = Theme.Muted })
	row.mark = Ui.text(row.hit, "", 14, UDim2.new(1, -72, 0, 7), UDim2.fromOffset(60, 20), { TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = Theme.Accent })
	local paint = row.set
	function row.set(value)
		paint(value)
		row.title.TextColor3 = value and Theme.OnAccent or Theme.Text
		row.note.TextColor3 = value and Theme.OnAccent or Theme.Muted
		row.mark.TextColor3 = value and Theme.OnAccent or Theme.Accent
	end
	return row
end

-- Papan berjudul dengan isi yang bisa digulir
function Ui.panel(parent, title)
	local card = Ui.card(parent, title, UDim2.fromOffset(320, 300))
	card.Visible = false
	card.ZIndex = 5
	Ui.text(card, title, 20, UDim2.fromOffset(14, 8), UDim2.new(1, -70, 0, 32), { Font = Theme.Title })
	local close = Ui.button(card, "Tutup", UDim2.fromOffset(60, 44), UDim2.new(1, -64, 0, 2))
	close.hit.BackgroundTransparency = 1
	close.hit.TextColor3 = Theme.Muted
	local list = make("ScrollingFrame", {
		Name = "Isi", BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 48), Size = UDim2.new(1, -20, 1, -58),
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 4, ScrollBarImageColor3 = Theme.Accent,
	}, card)
	local layout = make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, list)
	make("UIPadding", { PaddingRight = UDim.new(0, 8) }, list)
	return { card = card, list = list, close = close.hit, layout = layout }
end

return Ui
