-- Copyright (C) 2026 Bagaskara Amukti Palapa
-- Jam WIB asli dari waktu server.

local WibClock = {}

-- Jam pecahan, 0 sampai 24
function WibClock.hour()
	return (workspace:GetServerTimeNow() + 7 * 3600) % 86400 / 3600
end

function WibClock.text(hour)
	return string.format("%02d.%02d", math.floor(hour), math.floor(hour * 60) % 60)
end

return WibClock
