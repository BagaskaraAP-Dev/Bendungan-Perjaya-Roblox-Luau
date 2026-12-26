-- Copyright (C) 2026 Bagaskara Amukti Palapa
-- Catatan lahan yang sudah terpakai, supaya pohon tidak tumbuh menembus rumah atau menutupi jalan setapak.

local Plot = {}

local circles = {}
local boxes = {}

function Plot.reset()
	table.clear(circles)
	table.clear(boxes)
end

function Plot.circle(x, z, radius)
	table.insert(circles, { x, z, radius })
end

function Plot.box(x0, z0, x1, z1)
	table.insert(boxes, { x0, z0, x1, z1 })
end

function Plot.free(x, z, radius)
	for _, c in circles do
		if (c[1] - x) ^ 2 + (c[2] - z) ^ 2 < (c[3] + radius) ^ 2 then
			return false
		end
	end
	for _, b in boxes do
		if x > b[1] - radius and x < b[3] + radius and z > b[2] - radius and z < b[4] + radius then
			return false
		end
	end
	return true
end

return Plot
