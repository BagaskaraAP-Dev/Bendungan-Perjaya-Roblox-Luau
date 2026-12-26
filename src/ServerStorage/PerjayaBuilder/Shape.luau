-- Copyright (C) 2026 Bagaskara Amukti Palapa
-- Bentuk medan sebagai hitungan murni: tinggi tanah, bahan, dan muka air di setiap titik.
-- Dipisah dari Land supaya bisa diperiksa di luar Studio.

local Layout = require(script.Parent.Layout)

local Shape = {}

local G = Layout.GROUND
local noise, clamp, abs, sqrt, max, min = math.noise, math.clamp, math.abs, math.sqrt, math.max, math.min

local function smooth(t)
	t = clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

-- Jarak titik ke garis patah. Kotak pembatasnya dicek dulu supaya cepat.
local function track(points, reach)
	local segments = {}
	local x0, x1, z0, z1 = math.huge, -math.huge, math.huge, -math.huge
	for i, point in points do
		x0, x1 = min(x0, point.X - reach), max(x1, point.X + reach)
		z0, z1 = min(z0, point.Y - reach), max(z1, point.Y + reach)
		local nextPoint = points[i + 1]
		if nextPoint then
			local dx, dz = nextPoint.X - point.X, nextPoint.Y - point.Y
			table.insert(segments, { point.X, point.Y, dx, dz, 1 / max(dx * dx + dz * dz, 1e-6) })
		end
	end
	return function(x, z)
		if x < x0 or x > x1 or z < z0 or z > z1 then
			return math.huge
		end
		local best = math.huge
		for _, s in segments do
			local px, pz = x - s[1], z - s[2]
			local t = clamp((px * s[3] + pz * s[4]) * s[5], 0, 1)
			local ox, oz = px - s[3] * t, pz - s[4] * t
			best = min(best, ox * ox + oz * oz)
		end
		return sqrt(best)
	end
end

local roads = {}
for _, name in { "JalanRaya", "JalanBarat", "JalanTimur", "JalanKompleks", "JalanBakSelatan", "JalanBakUtara", "Kebun" } do
	table.insert(roads, track(Layout.Road[name], 90))
end
local mainRoad = track(Layout.Road.JalanRaya, 90)
local trail = track(Layout.Road.Kebun, 20)

local feeds, outlets = {}, {}
for i = 1, Layout.Basin.Count do
	feeds[i] = track(Layout.feed(i), 20)
	outlets[i] = track(Layout.outlet(i), 24)
end
local canal = track(Layout.Canal.Points, 60)
local flush = track(Layout.Flush, 24)

local BED = -2 -- dasar saluran

-- Kawasan berbangunan dibuat rata: taman dan masjid, kantor, bak pengendap dan Taman Jerami
local FLAT = { { -300, -90, -170, 204 }, { 184, -214, 330, -28 }, { 350, -430, 740, -30 } }
local function level(x, z)
	local best = math.huge
	for _, r in FLAT do
		best = min(best, max(r[1] - x, x - r[3], 0) + max(r[2] - z, z - r[4], 0))
	end
	return best
end

-- Lekukan bersisi miring: di dalam half setinggi bed, lalu naik ke tanah dalam jarak bank
local function trench(height, distance, half, bank, bed)
	if distance >= half + bank then
		return height
	end
	return min(height, bed + (height - bed) * smooth((distance - half) / bank))
end

-- Mengembalikan tinggi tanah, nama bahan, dan muka air (nil kalau kering)
function Shape.column(x, z)
	local height, material, water = G, "Grass", nil

	local road = math.huge
	for _, distance in roads do
		road = min(road, distance(x, z))
	end

	local center, half = Layout.river(z)
	local shore = abs(x - center) - half -- negatif di dalam sungai

	-- Bukit rendah di tepi map, menutup ujung dunia. Tidak naik di dekat jalan dan sungai.
	local edge = min(x - Layout.MIN.X, Layout.MAX.X - x, z - Layout.MIN.Y, Layout.MAX.Y - z)
	local clear = smooth((road - 14) / 60) * smooth((shore - 20) / 70) * smooth((canal(x, z) - 40) / 50)
	height += smooth((150 - edge) / 150) * (13 + 9 * noise(x / 90, z / 90, 3.7)) * clear
	height -= (0.5 + 0.5 * noise(x / 34, z / 34, 8.1)) * 1.1 * smooth((road - 56) / 30) * smooth(level(x, z) / 24)

	-- Bahan tanah: rumput dengan bercak tanah, bahu jalan berpasir, halaman kampung lebih gundul
	local patch = noise(x / 26, z / 26, 1.3)
	local bare = mainRoad(x, z)
	if bare < 13 then
		material = bare < 9 and "Ground" or (patch > -0.1 and "Ground" or "Grass")
	elseif bare < 80 and patch > 0.22 then
		material = "Ground"
	elseif trail(x, z) < 4 then
		material = "Ground"
	elseif patch > 0.42 then
		material = "LeafyGrass"
	end

	-- Bak pengendap, saluran masuk, saluran keluar, dan saluran induk
	local lined = math.huge -- jarak ke tepi saluran berlapis beton
	for i = 1, Layout.Basin.Count do
		local a = feeds[i](x, z)
		if a < 20 then
			height, lined = trench(height, a, 4.6, 3, BED), min(lined, a - 4.6)
			water = a < 7 and Layout.CANAL or water
		end
		local b = outlets[i](x, z)
		if b < 24 then
			height, lined = trench(height, b, 6, 5, BED), min(lined, b - 6)
			water = b < 10 and Layout.CANAL or water
		end
		if z <= Layout.Basin.South and z >= Layout.Basin.North then
			local wide = Layout.basinHalf(z)
			local c = abs(x - Layout.basinX(i))
			if c < wide + 8 then
				height, lined = trench(height, c, wide - 1, 5, BED), min(lined, c - wide)
				water = c < wide + 3 and Layout.CANAL or water
			end
		end
	end
	local d = canal(x, z)
	if d < 60 then
		height, lined = trench(height, d, Layout.Canal.Half, 9, BED - 2), min(lined, d - Layout.Canal.Half)
		water = d < Layout.Canal.Half + 7 and Layout.CANAL or water
	end
	if lined < 10 and height < G - 0.3 then
		material = "Concrete"
	end
	local f = flush(x, z)
	if f < 14 and shore > 0 then
		height = trench(height, f, 4, 5, 3)
		if f < 9 then
			material = "Concrete"
		end
	end

	-- Sungai: dasar berbeda di hulu, di bawah bendung, di kolam olakan, dan di hilir
	if shore < 0 then
		local bed
		if z >= 6 then
			bed = -4 - 5 * smooth((z - 6) / 50) + noise(x / 40, z / 40, 5.5)
		elseif z >= -20 then
			bed = -6
		elseif z >= -64 then
			bed = -14
		else
			bed = -18 + 2.5 * noise(x / 30, z / 30, 6.6)
			-- Tumpukan batu peredam memotong sungai, sebagian menyembul dari air
			local ridge = smooth(1 - abs(z - Layout.Weir.Rocks) / 20)
			local bump = 0.55 + 0.45 * noise(x / 24, z / 17, 9.3)
			if x > 40 and x < 120 then
				bump += 0.35 -- timbunan besar di ujung tembok pembagi
			end
			bed += ridge * (8.4 + 5.2 * bump)
		end
		local calm = smooth((abs(z) - 130) / 90)
		local bank = 3 + 33 * calm
		height = G + (bed - G) * smooth(-shore / bank)
		if z >= 6 or z < -20 then
			water = z >= 6 and Layout.HULU or Layout.HILIR
		else
			water = nil
		end
		material = height > (water or -30) + 0.5 and "Ground" or "Mud"
		if abs(z) < 130 and (z >= -64 and z < 40 or -shore < bank) then
			material = "Concrete"
		elseif z < -70 and z > -124 then
			material = "Rock"
		elseif height > G - 2 then
			material = "Grass"
		end
	end

	if water and height >= water then
		water = nil
	end
	return height, material, water
end

-- Jarak ke jalan terdekat, untuk menempatkan pohon dan rumah
function Shape.road(x, z)
	local best = math.huge
	for _, distance in roads do
		best = min(best, distance(x, z))
	end
	return best
end

-- Tanah datar dan kering di sekitar titik ini
function Shape.dry(x, z, radius)
	for _, offset in { { 0, 0 }, { radius, 0 }, { -radius, 0 }, { 0, radius }, { 0, -radius } } do
		local height, _, water = Shape.column(x + offset[1], z + offset[2])
		if water or height < G - 1.6 then
			return false
		end
	end
	return true
end

return Shape
