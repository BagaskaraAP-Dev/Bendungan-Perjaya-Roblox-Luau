-- Copyright (C) 2026 Bagaskara Amukti Palapa
-- Warna langit dan cahaya di jam-jam kunci. Jam di antaranya dihitung dari dua titik terdekat.

local rgb = Color3.fromRGB

local Skies = {}

local KEYS = {
	{ Hour = 0, Brightness = 1.7, Exposure = 0.3, Ambient = rgb(78, 86, 114), Outdoor = rgb(104, 116, 152), Shift = rgb(140, 160, 210), Density = 0.3, Haze = 1.2, Glare = 0, Air = rgb(92, 106, 140), Decay = rgb(40, 48, 74), Tint = rgb(232, 238, 255), Saturation = -0.04 },
	{ Hour = 4.8, Brightness = 1.7, Exposure = 0.28, Ambient = rgb(80, 86, 110), Outdoor = rgb(108, 116, 148), Shift = rgb(150, 164, 206), Density = 0.34, Haze = 1.6, Glare = 0, Air = rgb(112, 120, 150), Decay = rgb(56, 58, 84), Tint = rgb(236, 238, 252), Saturation = -0.04 },
	{ Hour = 6, Brightness = 1.8, Exposure = 0.06, Ambient = rgb(84, 76, 80), Outdoor = rgb(134, 118, 118), Shift = rgb(255, 206, 164), Density = 0.4, Haze = 2.2, Glare = 0.3, Air = rgb(238, 204, 178), Decay = rgb(176, 138, 132), Tint = rgb(255, 242, 230), Saturation = 0 },
	{ Hour = 8, Brightness = 2.6, Exposure = 0, Ambient = rgb(92, 92, 92), Outdoor = rgb(142, 144, 142), Shift = rgb(255, 236, 208), Density = 0.32, Haze = 1.5, Glare = 0.1, Air = rgb(206, 216, 222), Decay = rgb(136, 152, 164), Tint = rgb(255, 251, 244), Saturation = 0.06 },
	{ Hour = 12, Brightness = 3, Exposure = 0, Ambient = rgb(100, 102, 104), Outdoor = rgb(152, 156, 156), Shift = rgb(255, 246, 228), Density = 0.29, Haze = 1.2, Glare = 0, Air = rgb(200, 216, 230), Decay = rgb(128, 150, 172), Tint = rgb(255, 253, 248), Saturation = 0.08 },
	{ Hour = 15.6, Brightness = 2.8, Exposure = 0, Ambient = rgb(96, 92, 88), Outdoor = rgb(148, 142, 132), Shift = rgb(255, 232, 192), Density = 0.31, Haze = 1.4, Glare = 0.1, Air = rgb(214, 214, 206), Decay = rgb(142, 146, 148), Tint = rgb(255, 249, 236), Saturation = 0.06 },
	{ Hour = 17.4, Brightness = 2.3, Exposure = 0, Ambient = rgb(86, 70, 62), Outdoor = rgb(142, 112, 92), Shift = rgb(255, 194, 128), Density = 0.35, Haze = 1.9, Glare = 0.4, Air = rgb(250, 200, 150), Decay = rgb(206, 140, 112), Tint = rgb(255, 240, 220), Saturation = 0.04 },
	{ Hour = 18.3, Brightness = 1.8, Exposure = 0.16, Ambient = rgb(84, 74, 88), Outdoor = rgb(130, 112, 136), Shift = rgb(232, 170, 156), Density = 0.36, Haze = 1.8, Glare = 0.1, Air = rgb(196, 150, 154), Decay = rgb(98, 78, 110), Tint = rgb(252, 236, 234), Saturation = 0 },
	{ Hour = 19.3, Brightness = 1.7, Exposure = 0.28, Ambient = rgb(78, 84, 110), Outdoor = rgb(106, 114, 148), Shift = rgb(146, 162, 208), Density = 0.31, Haze = 1.3, Glare = 0, Air = rgb(100, 110, 142), Decay = rgb(44, 50, 78), Tint = rgb(234, 238, 254), Saturation = -0.04 },
	{ Hour = 24, Brightness = 1.7, Exposure = 0.3, Ambient = rgb(78, 86, 114), Outdoor = rgb(104, 116, 152), Shift = rgb(140, 160, 210), Density = 0.3, Haze = 1.2, Glare = 0, Air = rgb(92, 106, 140), Decay = rgb(40, 48, 74), Tint = rgb(232, 238, 255), Saturation = -0.04 },
}

function Skies.at(hour)
	for i = 1, #KEYS - 1 do
		local a, b = KEYS[i], KEYS[i + 1]
		if hour >= a.Hour and hour <= b.Hour then
			local t = (hour - a.Hour) / (b.Hour - a.Hour)
			local out = {}
			for key, value in a do
				out[key] = type(value) == "number" and value + (b[key] - value) * t or value:Lerp(b[key], t)
			end
			return out
		end
	end
	return KEYS[1]
end

-- Lampu mulai menyala menjelang magrib dan padam setelah matahari terbit
function Skies.dark(hour)
	return hour >= 17.7 or hour < 5.9
end

-- Pilihan di menu Suasana. Tanpa Hour berarti mengikuti jam WIB.
Skies.Choices = {
	{ Name = "Ikuti jam WIB", Note = "Sama dengan jam di Martapura" },
	{ Name = "Pagi", Note = "06.30, kabut tipis di sungai", Hour = 6.5 },
	{ Name = "Siang", Note = "12.00, langit terang", Hour = 12 },
	{ Name = "Senja", Note = "17.36, matahari hampir turun", Hour = 17.6 },
	{ Name = "Malam", Note = "20.00, lampu bendung menyala", Hour = 20 },
}

return Skies
