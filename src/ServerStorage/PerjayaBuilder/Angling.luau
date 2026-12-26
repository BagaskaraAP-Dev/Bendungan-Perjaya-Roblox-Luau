-- Copyright (C) 2026 Bagaskara Amukti Palapa
-- Titik mancing: bangku kecil, ember, dan tombol. Arah -Z titiknya menghadap ke air.

local Kit = require(script.Parent.Kit)
local Layout = require(script.Parent.Layout)

local V3 = Vector3.new
local CF = CFrame.new
local M = Enum.Material
local C = Kit.Color
local G = Layout.GROUND
local THIN = { CastShadow = false }

-- { X, Y, Z, arah hadap dalam derajat, jarak lempar, tempat hidup }. 0 = utara, 90 = barat, 180 = selatan, 270 = timur
local SPOTS = {
	{ -138, 8.3, 179, 270, 13, "Hulu" }, { -148, 8.3, 172.6, 0, 12, "Hulu" }, { -156, 8.3, 179.4, 180, 12, "Hulu" },
	{ -178, G, 52, 270, 13, "Hulu" }, { -178, G, 86, 270, 13, "Hulu" }, { -178, G, 110, 270, 13, "Hulu" },
	{ -144.2, -2.7, -150, 270, 13, "Hilir" }, { -144.2, -2.7, -168, 270, 13, "Hilir" }, { 180, G, -110, 90, 15, "Hilir" },
	{ 700, G, -532, 0, 17, "Irigasi" }, { 585, G, -520, 0, 14, "Irigasi" },
}

return function(root)
	local folder = Kit.folder(root, "Mancing")
	for i, item in SPOTS do
		local at = CF(item[1], item[2], item[3]) * CFrame.Angles(0, math.rad(item[4]), 0)
		local pen = Kit.pen(Kit.model(folder, "TitikMancing"), at)
		pen.rod("Ember", V3(2, 0, 0.6), V3(2, 1.2, 0.6), 1.2, M.SmoothPlastic, i % 2 == 0 and C.Blue or C.Red, THIN)
		pen.box("KotakUmpan", V3(1.3, 0.7, 0.9), V3(-2, 0.35, 0.8), M.WoodPlanks, C.WoodPale, THIN)
		local spot = Kit.hidden(folder, "TitikLempar", V3(1, 1, 1), at * CF(0, 1, 0))
		Kit.tag(spot, "FishSpot", { Reach = item[5], Habitat = item[6] })
		Kit.prompt(spot, "FishPrompt", "Mancing", "Sungai Komering", 8)
	end
end
