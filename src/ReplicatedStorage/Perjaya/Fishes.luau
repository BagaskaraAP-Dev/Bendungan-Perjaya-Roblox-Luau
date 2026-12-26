-- Copyright (C) 2026 Bagaskara Amukti Palapa
-- Ikan Sungai Komering: tempat hidup, peluang, dan rentang berat dalam kilogram.

local Fishes = {}

Fishes.List = {
	Seluang = { Order = 1, Note = "Kecil dan gesit, enak digoreng kering", Kg = { 0.02, 0.09 }, Chance = { Hulu = 5, Hilir = 4, Irigasi = 8 }, Color = Color3.fromRGB(196, 202, 196), Length = 1.1 },
	Baung = { Order = 2, Note = "Berkumis, bahan utama pindang", Kg = { 0.4, 3.2 }, Chance = { Hulu = 3, Hilir = 5, Irigasi = 2 }, Color = Color3.fromRGB(112, 104, 92), Length = 2.2 },
	Jelawat = { Order = 3, Note = "Sisiknya berkilau keperakan", Kg = { 0.6, 4.5 }, Chance = { Hulu = 3, Hilir = 2, Irigasi = 1 }, Color = Color3.fromRGB(204, 188, 150), Length = 2.4 },
	Patin = { Order = 4, Note = "Penghuni dasar sungai yang dalam", Kg = { 1.2, 9.5 }, Chance = { Hulu = 2, Hilir = 2, Irigasi = 0 }, Color = Color3.fromRGB(96, 112, 128), Length = 3 },
}

Fishes.Window = 1.7 -- detik untuk menarik setelah umpan disambar

function Fishes.pick(random, habitat)
	local total = 0
	for _, fish in Fishes.List do
		total += fish.Chance[habitat] or 0
	end
	local roll = random:NextNumber() * total
	for name, fish in Fishes.List do
		roll -= fish.Chance[habitat] or 0
		if roll <= 0 and (fish.Chance[habitat] or 0) > 0 then
			-- Ikan sedang lebih sering daripada yang sangat besar
			local size = (random:NextNumber() + random:NextNumber()) / 2
			return name, fish.Kg[1] + (fish.Kg[2] - fish.Kg[1]) * size
		end
	end
	return "Seluang", 0.05
end

function Fishes.weight(kg)
	return kg < 1 and string.format("%d gram", math.round(kg * 1000)) or string.format("%.1f kg", kg)
end

return Fishes
