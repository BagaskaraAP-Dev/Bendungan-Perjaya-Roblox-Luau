-- Copyright (C) 2026 Bagaskara Amukti Palapa
-- Warna HUD diambil dari papan nama bendung: granit hitam, bingkai putih, dan kuning kerb.

local rgb = Color3.fromRGB

return {
	Card = rgb(30, 28, 33),
	CardTransparency = 0.12,
	Row = rgb(48, 45, 53),
	RowHover = rgb(64, 60, 70),
	Text = rgb(246, 242, 232),
	Muted = rgb(204, 198, 188),
	Accent = rgb(240, 184, 92),
	OnAccent = rgb(30, 28, 33),
	Line = rgb(236, 232, 222),

	Title = Enum.Font.Oswald,
	Body = Enum.Font.GothamMedium,

	Corner = 6,
	Tap = 44, -- ukuran sentuh terkecil
	Quick = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
}
