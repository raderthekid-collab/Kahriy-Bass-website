-- TravelRules: pure server-side rules for the travel board and queue pads.
-- No Roblox APIs, so it's unit-tested outside Studio.

local TravelRules = {}
TravelRules.__index = TravelRules

TravelRules.COOLDOWN = 2 -- seconds between trips per player
TravelRules.PAD_HEIGHT = 6 -- how far above the pad a player can be and still count

function TravelRules.new(layout, now)
	return setmetatable({ layout = layout, now = now, lastTrip = {} }, TravelRules)
end

-- Returns true, zone  or  false, "unknown" | "cooldown"
function TravelRules:request(userId, destId)
	local zone = self.layout.getZone(destId)
	if zone == nil or zone.kind == "hub" then
		return false, "unknown"
	end
	local t = self.now()
	local last = self.lastTrip[userId]
	if last and t - last < TravelRules.COOLDOWN then
		return false, "cooldown"
	end
	self.lastTrip[userId] = t
	return true, zone
end

function TravelRules:forget(userId)
	self.lastTrip[userId] = nil
end

function TravelRules.isOnPad(padX, padY, padZ, radius, x, y, z)
	local dx, dz = x - padX, z - padZ
	if dx * dx + dz * dz > radius * radius then
		return false
	end
	local dy = y - padY
	return dy >= -2 and dy <= TravelRules.PAD_HEIGHT
end

function TravelRules.queueLabel(title, count, capacity)
	if count >= capacity then
		return "TELEPORTING…  " .. capacity .. "/" .. capacity
	end
	return title .. "  " .. count .. "/" .. capacity
end

return TravelRules
