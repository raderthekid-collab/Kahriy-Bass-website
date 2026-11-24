-- MapLayout: single source of truth for where everything in the open world sits.
-- Pure data (no Roblox APIs) so it can be tested outside Studio.
-- Coordinates are studs on the ground plane: x = east, z = south (north is -z).

local MapLayout = {}

MapLayout.WALK_SPEED = 16 -- default Roblox walk speed, studs/second
MapLayout.GROUND_Y = 0

MapLayout.zones = {
	{ id = "hub",        kind = "hub",        label = "SPAWN / MAIN HUB", center = { x = 0,    z = 0 },    size = { x = 220, z = 180 }, level = 1 },
	{ id = "queue6v6",   kind = "queue6v6",   label = "6v6 QUEUE PLAZA",  center = { x = 0,    z = -185 }, size = { x = 110, z = 70 },  level = 30 },
	{ id = "queue11v11", kind = "queue11v11", label = "11v11 STADIUM",    center = { x = 0,    z = -345 }, size = { x = 170, z = 100 }, level = 120 },
	{ id = "field2v2_a", kind = "field2v2",   label = "2v2 FIELD A",      center = { x = -200, z = 165 },  size = { x = 76,  z = 54 },  level = 1 },
	{ id = "field2v2_b", kind = "field2v2",   label = "2v2 FIELD B",      center = { x = 200,  z = 165 },  size = { x = 76,  z = 54 },  level = 1 },
	{ id = "field4v4_a", kind = "field4v4",   label = "4v4 FIELD A",      center = { x = -75,  z = 255 },  size = { x = 100, z = 66 },  level = 15 },
	{ id = "field4v4_b", kind = "field4v4",   label = "4v4 FIELD B",      center = { x = 75,   z = 255 },  size = { x = 100, z = 66 },  level = 15 },
}

local byId = {}
for _, zone in ipairs(MapLayout.zones) do
	byId[zone.id] = zone
end

function MapLayout.getZone(id)
	if type(id) ~= "string" then
		return nil
	end
	return byId[id]
end

function MapLayout.destinations()
	local list = {}
	for _, zone in ipairs(MapLayout.zones) do
		if zone.kind ~= "hub" then
			table.insert(list, zone)
		end
	end
	table.sort(list, function(a, b)
		if a.level ~= b.level then
			return a.level < b.level
		end
		return a.id < b.id
	end)
	return list
end

function MapLayout.walkSeconds(a, b)
	local dx, dz = a.center.x - b.center.x, a.center.z - b.center.z
	return math.sqrt(dx * dx + dz * dz) / MapLayout.WALK_SPEED
end

return MapLayout
