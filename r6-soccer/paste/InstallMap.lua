-- ============================================================================
-- R6 STREET SOCCER — MAP INSTALLER
-- Paste this whole file into Roblox Studio's Command Bar (View > Command Bar)
-- and press Enter. Re-running it rebuilds the map; it never makes copies.
-- Ctrl+Z undoes it.
-- GENERATED FILE: edit the files in src/ and run tools/bundle.py instead.
-- ============================================================================

local ChangeHistoryService = game:GetService("ChangeHistoryService")
pcall(function()
	ChangeHistoryService:SetWaypoint("Before R6 Soccer map install")
end)

local MapLayout = (function()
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
end)()

local MapAssets = (function()
-- MapAssets: real 3D models from the Roblox Toolbox, loaded safely.
--  * Every script inside a downloaded model is deleted (free models can hide malicious scripts).
--  * Models are anchored and scaled to a target height.
--  * If a model can't be loaded, the builder's own part-built version is used instead,
--    so the map always builds.
-- Swap any id below for a different Toolbox model you like.

local MapAssets = {}

MapAssets.catalog = {
	palm = { id = 10562894034, height = 28, name = "Palm" }, -- "Palm Tree (Realistic)" by Natalie_Clabo
	lamp = { id = 11146095708, height = 17, name = "StreetLamp" }, -- "Street Lamp" by BryanROBLOXgamer10
}

local cache = {}

function MapAssets.resetCache()
	cache = {}
end

local function fetch(id)
	local ok, objects = pcall(function()
		return game:GetObjects("rbxassetid://" .. tostring(id))
	end)
	if not ok or type(objects) ~= "table" or objects[1] == nil then
		return nil
	end
	local root = objects[1]
	if not root:IsA("Model") then
		local wrapper = Instance.new("Model")
		root.Parent = wrapper
		root = wrapper
	end
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("LuaSourceContainer") then
			d:Destroy()
		elseif d:IsA("BasePart") then
			d.Anchored = true
		end
	end
	return root
end

-- Places catalog model `key` with its bottom-center at `cframe`.
-- `fallback(cframe, parent)` builds a stand-in when the Toolbox model is unavailable.
function MapAssets.place(key, cframe, parent, fallback)
	local entry = MapAssets.catalog[key]
	local template = cache[key]
	if template == nil then
		template = fetch(entry.id) or false
		cache[key] = template
	end
	if not template then
		local m = fallback(cframe, parent)
		m.Name = entry.name
		return m
	end
	local model = template:Clone()
	local size = model:GetExtentsSize()
	if size.Y and size.Y > 0 then
		pcall(function()
			model:ScaleTo(entry.height / size.Y)
		end)
	end
	pcall(function()
		local boxCf, boxSize = model:GetBoundingBox()
		model.WorldPivot = boxCf * CFrame.new(0, -boxSize.Y / 2, 0)
	end)
	model:PivotTo(cframe)
	model.Name = entry.name
	model.Parent = parent
	return model
end

return MapAssets
end)()

local MapBuilder = (function()
-- MapBuilder: turns MapLayout into the actual 3D world (Workspace.Map).
-- Street-soccer city at sunset: plaza hub with fountain + legend statue, shop stand,
-- travel board, graffiti, palms, city blocks, 2v2/4v4 fields, 6v6/11v11 queue spots,
-- distant skyline and a suspension bridge.

local MapBuilder = {}

local PI = math.pi
local rad = math.rad

---------------------------------------------------------------------------
-- Palette & helpers
---------------------------------------------------------------------------
local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

local COL = {
	asphalt = rgb(52, 52, 58),
	street = rgb(40, 40, 46),
	sidewalk = rgb(150, 138, 120),
	plaza = rgb(176, 156, 126),
	plazaDark = rgb(140, 122, 98),
	yellow = rgb(245, 196, 40),
	white = rgb(240, 240, 235),
	purple = rgb(112, 56, 170),
	purpleNeon = rgb(170, 90, 255),
	cyan = rgb(60, 220, 255),
	orange = rgb(255, 140, 40),
	red = rgb(230, 60, 60),
	bronze = rgb(196, 150, 70),
	water = rgb(70, 170, 200),
	glass = rgb(40, 60, 80),
	grass = rgb(70, 140, 60),
	grassDark = rgb(60, 124, 52),
	court = rgb(70, 110, 90),
	dark = rgb(30, 30, 34),
	wood = rgb(120, 85, 55),
	steel = rgb(110, 115, 125),
	skyline = rgb(120, 135, 160),
}

local WALL_COLORS = {
	rgb(186, 160, 128), rgb(160, 110, 90), rgb(196, 176, 150), rgb(140, 120, 110),
	rgb(205, 140, 110), rgb(170, 150, 170), rgb(150, 160, 140), rgb(200, 190, 160),
}

local GRAFFITI = { "PLAY YOUR WAY", "REP YOUR CITY", "STREET KINGS", "NO DAYS OFF", "GOAL!", "BALL IS LIFE", "THE BLOCK", "OWN THE STREETS" }
local GRAFFITI_COLORS = { rgb(80, 200, 255), rgb(255, 90, 160), rgb(255, 210, 40), rgb(140, 255, 120), rgb(190, 110, 255), rgb(255, 120, 50) }

-- Deterministic random so the map looks the same every build.
local function makeRng(seed)
	local s = seed
	return function(a, b)
		s = (s * 16807) % 2147483647
		local r = s / 2147483647
		if a then
			return a + (b - a) * r
		end
		return r
	end
end

local function part(parent, name, sx, sy, sz, cf, color, material, extra)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = Vector3.new(sx, sy, sz)
	p.CFrame = cf
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if extra then
		for k, v in pairs(extra) do
			p[k] = v
		end
	end
	p.Parent = parent
	return p
end

-- Vertical cylinder standing on y (bottom) with height h, diameter d.
local function cyl(parent, name, x, y, z, h, d, color, material, extra)
	local p = part(parent, name, h, d, d, CFrame.new(x, y + h / 2, z) * CFrame.Angles(0, 0, PI / 2), color, material, extra)
	p.Shape = Enum.PartType.Cylinder
	return p
end

local function ball(parent, name, d, cf, color, material)
	local p = part(parent, name, d, d, d, cf, color, material)
	p.Shape = Enum.PartType.Ball
	return p
end

local function folder(parent, name)
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = parent
	return f
end

local function model(parent, name)
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = parent
	return m
end

-- Text on one face of a part. lines = { {text, color, font?, heightScale?}, ... }
local function surfaceText(p, face, lines, bg, bgTransparency)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Text"
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 25
	gui.LightInfluence = 0.2
	gui.Parent = p
	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundColor3 = bg or COL.dark
	frame.BackgroundTransparency = bgTransparency or 1
	frame.BorderSizePixel = 0
	frame.Parent = gui
	local layout = Instance.new("UIListLayout")
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.Parent = frame
	local total = 0
	for _, line in ipairs(lines) do
		total = total + (line[4] or 1)
	end
	for i, line in ipairs(lines) do
		local label = Instance.new("TextLabel")
		label.Name = "Line" .. i
		label.LayoutOrder = i
		label.Size = UDim2.fromScale(0.94, 0.92 * (line[4] or 1) / total)
		label.BackgroundTransparency = 1
		label.Text = line[1]
		label.TextColor3 = line[2] or COL.white
		label.Font = line[3] or Enum.Font.GothamBlack
		label.TextScaled = true
		label.Parent = frame
		local stroke = Instance.new("UIStroke")
		stroke.Thickness = 2
		stroke.Color = rgb(10, 10, 12)
		stroke.Parent = label
	end
	return gui
end

local function billboard(adornee, name, text, color, studsOffsetY, width)
	local gui = Instance.new("BillboardGui")
	gui.Name = name
	gui.Size = UDim2.new(0, width or 260, 0, 60)
	gui.StudsOffset = Vector3.new(0, studsOffsetY or 6, 0)
	gui.AlwaysOnTop = false
	gui.MaxDistance = 220
	gui.LightInfluence = 0
	gui.Parent = adornee
	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = color or COL.white
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.Parent = gui
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 3
	stroke.Parent = label
	return gui, label
end

local function light(p, kind, color, brightness, range, face, angle)
	local l = Instance.new(kind)
	l.Color = color
	l.Brightness = brightness
	l.Range = range
	if face then
		l.Face = face
	end
	if angle then
		l.Angle = angle
	end
	l.Shadows = false
	l.Parent = p
	return l
end

local function graffitiWall(parent, cf, width, height, rng)
	local wall = part(parent, "GraffitiWall", width, height, 1.5, cf, WALL_COLORS[math.floor(rng(1, #WALL_COLORS + 0.99))], Enum.Material.Concrete)
	local word = GRAFFITI[math.floor(rng(1, #GRAFFITI + 0.99))]
	local color = GRAFFITI_COLORS[math.floor(rng(1, #GRAFFITI_COLORS + 0.99))]
	local gui = surfaceText(wall, Enum.NormalId.Front, { { word, color, Enum.Font.PermanentMarker } })
	gui.Name = "Graffiti"
	local back = surfaceText(wall, Enum.NormalId.Back, { { GRAFFITI[math.floor(rng(1, #GRAFFITI + 0.99))], GRAFFITI_COLORS[math.floor(rng(1, #GRAFFITI_COLORS + 0.99))], Enum.Font.PermanentMarker } })
	back.Name = "GraffitiBack"
	return wall
end

---------------------------------------------------------------------------
-- Fallback props (used when a Toolbox model can't be loaded)
---------------------------------------------------------------------------
local function buildPalm(cframe, parent)
	local m = model(parent, "Palm")
	local lean = 0
	local y = 0
	local seg = 5
	for i = 1, seg do
		local d = 2.2 - i * 0.22
		local p = part(m, "Trunk", 5.4, d, d, cframe * CFrame.new(lean, y + 2.7, 0) * CFrame.Angles(0, 0, PI / 2 + rad(4)), rgb(130 - i * 4, 100 - i * 3, 70), Enum.Material.Wood)
		p.Shape = Enum.PartType.Cylinder
		y = y + 5.2
		lean = lean + 0.35
	end
	local top = cframe * CFrame.new(lean, y, 0)
	for i = 1, 8 do
		local a = (i / 8) * 2 * PI
		part(m, "Frond", 1.6, 0.3, 11, top * CFrame.Angles(0, a, 0) * CFrame.Angles(rad(-25), 0, 0) * CFrame.new(0, 0, -5.2), (i % 2 == 0) and rgb(70, 140, 50) or rgb(90, 160, 60), Enum.Material.Grass)
	end
	for i = 1, 3 do
		ball(m, "Coconut", 1.1, top * CFrame.new(math.cos(i * 2.1) * 0.9, -0.8, math.sin(i * 2.1) * 0.9), rgb(90, 60, 35), Enum.Material.Wood)
	end
	return m
end

local function buildLamp(cframe, parent)
	local m = model(parent, "StreetLamp")
	local pole = part(m, "Pole", 16, 0.7, 0.7, cframe * CFrame.new(0, 8, 0) * CFrame.Angles(0, 0, PI / 2), COL.dark, Enum.Material.Metal)
	pole.Shape = Enum.PartType.Cylinder
	part(m, "Arm", 0.5, 0.5, 4, cframe * CFrame.new(0, 15.8, -1.8), COL.dark, Enum.Material.Metal)
	local head = part(m, "Lamp", 1.6, 0.6, 2.2, cframe * CFrame.new(0, 15.4, -3.6), rgb(255, 220, 160), Enum.Material.Neon)
	light(head, "SpotLight", rgb(255, 200, 140), 2.5, 30, Enum.NormalId.Bottom, 100)
	return m
end

local function palm(assets, parent, x, z, yaw)
	return assets.place("palm", CFrame.new(x, 0, z) * CFrame.Angles(0, yaw or 0, 0), parent, buildPalm)
end

local function lamp(assets, parent, x, z, yaw)
	return assets.place("lamp", CFrame.new(x, 0, z) * CFrame.Angles(0, yaw or 0, 0), parent, buildLamp)
end

-- Planter with a palm in it.
local function planter(assets, parent, x, z, y0)
	y0 = y0 or 0
	cyl(parent, "Planter", x, y0, z, 2.2, 9, COL.plazaDark, Enum.Material.Concrete)
	cyl(parent, "Soil", x, y0, z, 2.4, 7.6, rgb(70, 110, 50), Enum.Material.Grass)
	return palm(assets, parent, x, z)
end

---------------------------------------------------------------------------
-- Pure layout helpers (tested outside Studio)
---------------------------------------------------------------------------

-- Road rectangles {cx, cz, sx, sz} linking the hub to every destination.
function MapBuilder.streets(layout)
	local hub = layout.getZone("hub")
	local hubN = hub.center.z - hub.size.z / 2
	local hubS = hub.center.z + hub.size.z / 2
	local far = layout.getZone("queue11v11")
	local farS = far.center.z + far.size.z / 2
	local f2 = layout.getZone("field2v2_b")
	local f4 = layout.getZone("field4v4_b")
	local f4Top = f4.center.z - f4.size.z / 2
	local cross2 = (f2.center.x - f2.size.x / 2) * 2
	local cross4 = (f4.center.x + f4.size.x / 2) * 2
	return {
		{ name = "NorthAvenue", cx = 0, cz = (hubN + farS) / 2, sx = 24, sz = hubN - farS },
		{ name = "SouthAvenue", cx = 0, cz = (hubS + f4Top) / 2, sx = 24, sz = f4Top - hubS },
		{ name = "CourtStreet", cx = 0, cz = f2.center.z, sx = cross2, sz = 24 },
		{ name = "ParkStreet", cx = 0, cz = f4Top - 10, sx = cross4, sz = 20 },
	}
end

-- Sidewalk rectangles {street, side, cx, cz, sx, sz, alongZ} along both sides of each street,
-- cut wherever they would run across another street or into a zone.
local SIDEWALK_W = 6
function MapBuilder.sidewalkSegments(layout)
	local streets = MapBuilder.streets(layout)
	local out = {}
	for _, s in ipairs(streets) do
		local alongZ = s.sz > s.sx
		local width = alongZ and s.sx or s.sz
		for _, side in ipairs({ -1, 1 }) do
			local off = side * (width / 2 + SIDEWALK_W / 2)
			-- fixed coordinate (across) and the interval along the street
			local fixed = (alongZ and s.cx or s.cz) + off
			local a = (alongZ and s.cz or s.cx) - (alongZ and s.sz or s.sx) / 2
			local b = (alongZ and s.cz or s.cx) + (alongZ and s.sz or s.sx) / 2
			local cuts = {}
			local function addBlocker(r)
				local rFixedC = alongZ and r.cx or r.cz
				local rFixedS = alongZ and r.sx or r.sz
				if math.abs(fixed - rFixedC) < (rFixedS + SIDEWALK_W) / 2 then
					local c = alongZ and r.cz or r.cx
					local half = (alongZ and r.sz or r.sx) / 2
					table.insert(cuts, { c - half - 1, c + half + 1 })
				end
			end
			for _, other in ipairs(streets) do
				if other ~= s then
					addBlocker(other)
				end
			end
			for _, z in ipairs(layout.zones) do
				addBlocker({ cx = z.center.x, cz = z.center.z, sx = z.size.x, sz = z.size.z })
			end
			table.sort(cuts, function(p, q)
				return p[1] < q[1]
			end)
			local cursor = a
			local function emit(lo, hi)
				if hi - lo >= 8 then
					local mid, len = (lo + hi) / 2, hi - lo
					table.insert(out, {
						street = s.name, side = side, alongZ = alongZ,
						cx = alongZ and fixed or mid, cz = alongZ and mid or fixed,
						sx = alongZ and SIDEWALK_W or len, sz = alongZ and len or SIDEWALK_W,
					})
				end
			end
			for _, c in ipairs(cuts) do
				if c[1] > cursor then
					emit(cursor, math.min(c[1], b))
				end
				if c[2] > cursor then
					cursor = c[2]
				end
			end
			if cursor < b then
				emit(cursor, b)
			end
		end
	end
	return out
end

-- City block rectangles {cx, cz, sx, sz} filling the gaps between zones (mirrored east/west).
function MapBuilder.cityBlocks(layout)
	local half = {
		{ 160, -40, 60, 80 }, { 165, 60, 50, 50 }, { 110, -180, 70, 60 }, { 150, -290, 80, 70 },
		{ 75, 120, 60, 36 }, { 240, 60, 60, 80 }, { 205, 250, 60, 60 }, { 60, -260, 56, 50 },
		{ 245, -60, 60, 70 }, { 230, -200, 80, 70 },
	}
	local out = {}
	for _, b in ipairs(half) do
		table.insert(out, { cx = b[1], cz = b[2], sx = b[3], sz = b[4] })
		table.insert(out, { cx = -b[1], cz = b[2], sx = b[3], sz = b[4] })
	end
	return out
end

---------------------------------------------------------------------------
-- Buildings
---------------------------------------------------------------------------

-- Generic building. Front faces `yaw` (0 = north / -Z, PI = south / +Z).
-- opts: color, sign = {title, subtitle, color}, awning color, graffiti, rooftop
local function building(parent, name, cx, cz, w, d, h, yaw, rng, opts)
	opts = opts or {}
	local m = model(parent, name)
	local base = CFrame.new(cx, 0, cz) * CFrame.Angles(0, yaw, 0)
	local color = opts.color or WALL_COLORS[math.floor(rng(1, #WALL_COLORS + 0.99))]
	part(m, "Body", w, h, d, base * CFrame.new(0, h / 2, 0), color, Enum.Material.Concrete)
	part(m, "Parapet", w + 1, 1.2, d + 1, base * CFrame.new(0, h + 0.6, 0), color, Enum.Material.Concrete)
	-- window bands on all four faces, one per floor
	local floors = math.max(1, math.floor((h - 4) / 10))
	for f = 1, floors do
		local y = 6 + (f - 1) * 10 + 3
		if y + 3 < h then
			part(m, "Windows", w - 4, 4, 0.4, base * CFrame.new(0, y, -d / 2 - 0.15), COL.glass, Enum.Material.Glass, { Reflectance = 0.25 })
			part(m, "Windows", w - 4, 4, 0.4, base * CFrame.new(0, y, d / 2 + 0.15), COL.glass, Enum.Material.Glass, { Reflectance = 0.25 })
			part(m, "Windows", 0.4, 4, d - 4, base * CFrame.new(-w / 2 - 0.15, y, 0), COL.glass, Enum.Material.Glass, { Reflectance = 0.25 })
			part(m, "Windows", 0.4, 4, d - 4, base * CFrame.new(w / 2 + 0.15, y, 0), COL.glass, Enum.Material.Glass, { Reflectance = 0.25 })
			if rng() < 0.35 then
				local lit = part(m, "LitWindow", math.min(6, w / 4), 3.6, 0.5, base * CFrame.new(rng(-w / 3, w / 3), y, -d / 2 - 0.2), rgb(255, 210, 140), Enum.Material.Neon)
				lit.Transparency = 0.2
			end
		end
	end
	-- ground floor storefront
	part(m, "Storefront", w * 0.6, 6, 0.4, base * CFrame.new(0, 3.5, -d / 2 - 0.2), rgb(25, 30, 40), Enum.Material.Glass, { Reflectance = 0.15 })
	if opts.awning then
		part(m, "Awning", w * 0.7, 0.6, 5, base * CFrame.new(0, 8, -d / 2 - 2.5) * CFrame.Angles(rad(12), 0, 0), opts.awning, Enum.Material.Fabric)
	end
	if opts.sign then
		local sign = part(m, "Sign", math.min(w * 0.75, 40), 6, 1, base * CFrame.new(0, 12, -d / 2 - 0.8), COL.dark, Enum.Material.Metal)
		surfaceText(sign, Enum.NormalId.Front, { { opts.sign[1], opts.sign[3] or COL.white, Enum.Font.GothamBlack, 2 }, { opts.sign[2] or "", rgb(220, 220, 220), Enum.Font.GothamBold, 1 } }, COL.dark, 0)
		local trim = part(m, "SignTrim", math.min(w * 0.75, 40) + 0.6, 0.4, 1.2, base * CFrame.new(0, 8.8, -d / 2 - 0.8), opts.sign[3] or COL.yellow, Enum.Material.Neon)
		light(trim, "SurfaceLight", opts.sign[3] or COL.yellow, 1.5, 10, Enum.NormalId.Bottom)
	end
	if opts.banner then
		for _, side in ipairs({ -1, 1 }) do
			local b = part(m, "Banner", 4, 14, 0.3, base * CFrame.new(side * (w / 2 - 4), h - 10, -d / 2 - 0.5), opts.banner, Enum.Material.Fabric)
			surfaceText(b, Enum.NormalId.Front, { { "♛", COL.yellow, Enum.Font.GothamBlack } })
		end
	end
	if opts.graffiti then
		local g = surfaceText(m.Body, Enum.NormalId.Left, { { GRAFFITI[math.floor(rng(1, #GRAFFITI + 0.99))], GRAFFITI_COLORS[math.floor(rng(1, #GRAFFITI_COLORS + 0.99))], Enum.Font.PermanentMarker } })
		g.Name = "Graffiti"
	end
	-- rooftop clutter
	for i = 1, math.floor(rng(1, 3.99)) do
		part(m, "ACUnit", 4, 2.5, 4, base * CFrame.new(rng(-w / 3, w / 3), h + 1.25, rng(-d / 3, d / 3)), COL.steel, Enum.Material.DiamondPlate)
	end
	if opts.waterTower or rng() < 0.2 then
		local tx, tz = rng(-w / 4, w / 4), rng(-d / 4, d / 4)
		local wp = base * CFrame.new(tx, h, tz)
		for _, o in ipairs({ { -1.5, -1.5 }, { 1.5, -1.5 }, { -1.5, 1.5 }, { 1.5, 1.5 } }) do
			part(m, "TowerLeg", 0.5, 6, 0.5, wp * CFrame.new(o[1], 3, o[2]), COL.dark, Enum.Material.Metal)
		end
		local tank = part(m, "WaterTank", 6, 5.5, 5.5, wp * CFrame.new(0, 8.5, 0) * CFrame.Angles(0, 0, PI / 2), COL.wood, Enum.Material.WoodPlanks)
		tank.Shape = Enum.PartType.Cylinder
	end
	return m
end

---------------------------------------------------------------------------
-- Hub pieces
---------------------------------------------------------------------------
local function buildFountainAndStatue(hub, rng)
	local f = model(hub, "Fountain")
	cyl(f, "BasinOuter", 0, 0.5, 0, 3, 36, COL.plazaDark, Enum.Material.Slate)
	cyl(f, "BasinRim", 0, 3.5, 0, 0.6, 37, COL.yellow, Enum.Material.Concrete)
	local water = cyl(f, "Water", 0, 0.5, 0, 2.9, 32, COL.water, Enum.Material.Glass, { Transparency = 0.25, CanCollide = false })
	light(water, "PointLight", rgb(120, 220, 255), 1.2, 20)
	cyl(f, "PedestalBase", 0, 0.5, 0, 4, 12, COL.plazaDark, Enum.Material.Slate)
	cyl(f, "Pedestal", 0, 4.5, 0, 4, 8, rgb(60, 58, 62), Enum.Material.Marble)
	cyl(f, "PedestalTrim", 0, 8.5, 0, 0.5, 9, COL.yellow, Enum.Material.Neon)
	-- water jets around the basin, spraying toward the statue
	for i = 1, 8 do
		local a = (i / 8) * 2 * PI
		local jet = part(f, "Jet", 1, 1, 1, CFrame.new(math.cos(a) * 13, 3.4, math.sin(a) * 13) * CFrame.Angles(0, -a, 0), COL.steel, Enum.Material.Metal)
		local att = Instance.new("Attachment")
		att.Parent = jet
		local pe = Instance.new("ParticleEmitter")
		pe.Name = "Spray"
		pe.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		pe.Color = ColorSequence.new(rgb(200, 240, 255))
		pe.LightEmission = 0.4
		pe.Size = NumberSequence.new(0.6, 0.1)
		pe.Transparency = NumberSequence.new(0.2, 1)
		pe.Lifetime = NumberRange.new(0.9, 1.2)
		pe.Rate = 45
		pe.Speed = NumberRange.new(14, 16)
		pe.SpreadAngle = Vector2.new(4, 4)
		pe.Acceleration = Vector3.new(0, -30, 0)
		pe.EmissionDirection = Enum.NormalId.Top
		pe.Parent = att
	end
	-- uplights on the statue
	for i = 1, 3 do
		local a = (i / 3) * 2 * PI
		local up = part(f, "Uplight", 1.2, 0.4, 1.2, CFrame.new(math.cos(a) * 5, 8.9, math.sin(a) * 5), rgb(255, 230, 180), Enum.Material.Neon)
		light(up, "SpotLight", rgb(255, 210, 150), 3, 22, Enum.NormalId.Top, 50)
	end

	-- Original "Legend" striker: a giant bronze R6 figure mid-kick, facing the spawn (south).
	local s = model(hub, "StrikerStatue")
	local k = 3 -- R6 scale factor (~18 studs tall)
	local root = CFrame.new(0, 9, 0) * CFrame.Angles(0, PI, 0)
	local hipY = 2 * k
	local mat, metal = COL.bronze, Enum.Material.Metal
	local extra = { Reflectance = 0.15 }
	part(s, "LeftLeg", k, 2 * k, k, root * CFrame.new(-0.5 * k, hipY - k, 0), mat, metal, extra)
	part(s, "RightLeg", k, 2 * k, k, root * CFrame.new(0.5 * k, hipY, 0) * CFrame.Angles(rad(-55), 0, 0) * CFrame.new(0, -k, 0), mat, metal, extra)
	local torsoCf = root * CFrame.new(0, hipY + k, 0) * CFrame.Angles(rad(8), 0, 0)
	part(s, "Torso", 2 * k, 2 * k, k, torsoCf, mat, metal, extra)
	part(s, "LeftArm", k, 2 * k, k, torsoCf * CFrame.new(-1.5 * k, 0.5 * k, 0) * CFrame.Angles(rad(40), 0, rad(-35)) * CFrame.new(0, -0.5 * k, 0), mat, metal, extra)
	part(s, "RightArm", k, 2 * k, k, torsoCf * CFrame.new(1.5 * k, 0.5 * k, 0) * CFrame.Angles(rad(-35), 0, rad(30)) * CFrame.new(0, -0.5 * k, 0), mat, metal, extra)
	local head = part(s, "Head", 1.2 * k, 1.2 * k, 1.2 * k, torsoCf * CFrame.new(0, 1.6 * k, 0), mat, metal, extra)
	head.Shape = Enum.PartType.Ball
	ball(s, "Ball", 1.3 * k, root * CFrame.new(0.5 * k, 0.65 * k, -1.6 * k), rgb(235, 220, 170), Enum.Material.Metal)
	local plaque = part(s, "Plaque", 7, 2.2, 0.4, CFrame.new(0, 6.5, 4.2), rgb(40, 34, 28), Enum.Material.Metal)
	surfaceText(plaque, Enum.NormalId.Back, { { "THE LEGEND", COL.yellow, Enum.Font.GothamBlack, 2 }, { "EVERY STREET STARTS HERE", rgb(220, 210, 190), Enum.Font.GothamBold, 1 } })
	return f, s
end

local function buildShopStand(hub, x, z)
	local m = model(hub, "ShopStand")
	local base = CFrame.new(x, 0, z) * CFrame.Angles(0, -PI / 2, 0) -- front faces east (toward fountain)
	part(m, "Platform", 30, 1.5, 18, base * CFrame.new(0, 1.25, 0), rgb(50, 40, 70), Enum.Material.Slate)
	part(m, "Steps", 30, 0.75, 3, base * CFrame.new(0, 0.9, -10), rgb(60, 50, 80), Enum.Material.Slate)
	part(m, "BackWall", 30, 16, 1.5, base * CFrame.new(0, 10, 8), COL.purple, Enum.Material.SmoothPlastic)
	part(m, "Roof", 33, 1.2, 20, base * CFrame.new(0, 18.6, 0), rgb(40, 30, 60), Enum.Material.Metal)
	local trim = part(m, "RoofNeon", 33.4, 0.6, 0.6, base * CFrame.new(0, 18, -10), COL.purpleNeon, Enum.Material.Neon)
	light(trim, "SurfaceLight", COL.purpleNeon, 2, 16, Enum.NormalId.Bottom)
	for _, sx in ipairs({ -14.5, 14.5 }) do
		part(m, "Pillar", 1.4, 16, 1.4, base * CFrame.new(sx, 10, -8.5), rgb(30, 25, 45), Enum.Material.Metal)
	end
	local counter = part(m, "Counter", 22, 4, 3, base * CFrame.new(0, 4, -3), rgb(35, 30, 50), Enum.Material.Marble)
	part(m, "CounterNeon", 22.2, 0.3, 3.2, base * CFrame.new(0, 6.1, -3), COL.yellow, Enum.Material.Neon)
	local sign = part(m, "Sign", 26, 7, 1, base * CFrame.new(0, 13.5, 7), COL.dark, Enum.Material.Metal)
	surfaceText(sign, Enum.NormalId.Front, { { "STORE", COL.yellow, Enum.Font.GothamBlack, 2 }, { "GAME PASSES · ITEMS · BOOSTS", COL.white, Enum.Font.GothamBold, 1 } }, rgb(25, 15, 40), 0)
	-- showcase pedestals with glowing items
	for i, sx in ipairs({ -9, 0, 9 }) do
		local ped = part(m, "Pedestal", 3, 3, 3, base * CFrame.new(sx, 7.5, 3), rgb(30, 25, 45), Enum.Material.Marble)
		local itemColor = ({ COL.yellow, COL.cyan, COL.purpleNeon })[i]
		local item = part(m, "Item", 2, 2, 2, base * CFrame.new(sx, 10.5, 3) * CFrame.Angles(rad(45), rad(45), 0), itemColor, Enum.Material.Neon)
		light(item, "PointLight", itemColor, 1.5, 10)
		ped.Name = "Pedestal" .. i
	end
	local promptPart = part(m, "PromptAnchor", 1, 1, 1, base * CFrame.new(0, 5, -6), COL.dark, nil, { Transparency = 1, CanCollide = false })
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "ShopPrompt"
	prompt.ObjectText = "Store"
	prompt.ActionText = "Browse"
	prompt.MaxActivationDistance = 14
	prompt.RequiresLineOfSight = false
	prompt.Parent = promptPart
	return m
end

local function buildTeleportSign(hub, layout, x, z)
	local m = model(hub, "TeleportSign")
	local base = CFrame.new(x, 0, z) * CFrame.Angles(0, PI / 2, 0) -- front faces west (toward fountain)
	part(m, "Platform", 30, 1.5, 14, base * CFrame.new(0, 1.25, 0), rgb(60, 55, 50), Enum.Material.Slate)
	for _, sx in ipairs({ -13, 13 }) do
		part(m, "Post", 1.5, 22, 1.5, base * CFrame.new(sx, 12, 2), rgb(200, 80, 40), Enum.Material.Metal)
	end
	local board = part(m, "Board", 25, 16, 1, base * CFrame.new(0, 14, 2), rgb(30, 70, 50), Enum.Material.SmoothPlastic)
	local frame = part(m, "Frame", 26.4, 17.4, 0.6, base * CFrame.new(0, 14, 2.6), COL.yellow, Enum.Material.Metal)
	frame.Name = "Frame"
	local lines = { { "TRAVEL BOARD", COL.yellow, Enum.Font.GothamBlack, 2.2 }, { "CHOOSE YOUR DESTINATION", COL.white, Enum.Font.GothamBold, 1 } }
	for _, d in ipairs(layout.destinations()) do
		local lock = (d.level > 1) and "🔒 " or "▶ "
		table.insert(lines, { lock .. d.label .. "   LVL " .. d.level, (d.level > 1) and rgb(255, 190, 120) or rgb(150, 255, 150), Enum.Font.GothamBold, 1 })
	end
	surfaceText(board, Enum.NormalId.Front, lines, rgb(20, 55, 40), 0)
	local glow = part(m, "TopNeon", 26.4, 0.5, 0.8, base * CFrame.new(0, 22.9, 2), COL.yellow, Enum.Material.Neon)
	light(glow, "SpotLight", rgb(255, 230, 170), 3, 20, Enum.NormalId.Front, 70)
	-- arrow totem
	local totem = part(m, "Totem", 2, 6, 2, base * CFrame.new(0, 5, -5), rgb(200, 80, 40), Enum.Material.Metal)
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "TravelPrompt"
	prompt.ObjectText = "Travel Board"
	prompt.ActionText = "Pick a Field"
	prompt.MaxActivationDistance = 14
	prompt.RequiresLineOfSight = false
	prompt.Parent = totem
	billboard(totem, "Hint", "TRAVEL", COL.yellow, 5, 160)
	return m
end

local function buildClubsBillboard(hub, northZ)
	local m = model(hub, "ClubsBillboard")
	-- gantry spanning the north entrance of the hub, facing the plaza
	for _, x in ipairs({ -24, 24 }) do
		part(m, "Tower", 3, 46, 3, CFrame.new(x, 23, northZ + 4), COL.dark, Enum.Material.Metal)
		part(m, "TowerNeon", 0.4, 44, 0.4, CFrame.new(x, 23, northZ + 2.4), COL.purpleNeon, Enum.Material.Neon)
	end
	local board = part(m, "Board", 46, 24, 1.5, CFrame.new(0, 33, northZ + 4), rgb(15, 15, 25), Enum.Material.SmoothPlastic)
	local lines = {
		{ "TOP 10 CLUBS", COL.yellow, Enum.Font.GothamBlack, 2 },
		{ "🏆 WEEKLY WINNER: ---", rgb(255, 215, 90), Enum.Font.GothamBold, 1.3 },
	}
	for i = 1, 10 do
		table.insert(lines, { ("#%d   ---   W 0 / L 0   (0%%)"):format(i), COL.white, Enum.Font.Gotham, 0.8 })
	end
	surfaceText(board, Enum.NormalId.Back, lines, rgb(15, 15, 25), 0)
	local trim = part(m, "Trim", 47, 0.6, 2, CFrame.new(0, 45.3, northZ + 4), COL.yellow, Enum.Material.Neon)
	light(trim, "SpotLight", rgb(255, 240, 200), 3, 28, Enum.NormalId.Back, 80)
	return m
end

local function buildHub(map, layout, assets, rng)
	local hub = folder(map, "Hub")
	local buildings = map.Buildings
	local zone = layout.getZone("hub")
	local hx, hz = zone.size.x, zone.size.z
	-- floor
	part(hub, "PlazaFloor", hx, 1, hz, CFrame.new(0, 0, 0), COL.plaza, Enum.Material.Pavement)
	-- painted circle (yellow ring) and logo
	cyl(hub, "Ring", 0, 0.5, 0, 0.1, 86, COL.yellow, Enum.Material.SmoothPlastic)
	cyl(hub, "RingInner", 0, 0.5, 0, 0.12, 82, COL.plaza, Enum.Material.Pavement)
	cyl(hub, "InnerRing", 0, 0.5, 0, 0.14, 52, rgb(235, 230, 215), Enum.Material.SmoothPlastic)
	cyl(hub, "InnerFill", 0, 0.5, 0, 0.16, 50, COL.plaza, Enum.Material.Pavement)
	buildFountainAndStatue(hub, rng)

	-- spawn (south side of the plaza, facing the statue)
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "SpawnLocation"
	spawn.Anchored = true
	spawn.Size = Vector3.new(14, 1, 14)
	spawn.CFrame = CFrame.new(0, 0.55, 66) * CFrame.Angles(0, 0, 0)
	spawn.Color = COL.plazaDark
	spawn.Material = Enum.Material.Pavement
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.Parent = hub
	surfaceText(spawn, Enum.NormalId.Top, { { "WELCOME TO THE STREETS", COL.yellow, Enum.Font.PermanentMarker } })

	buildShopStand(hub, -72, 0)
	buildTeleportSign(hub, layout, 72, 0)
	buildClubsBillboard(hub, -hz / 2)

	-- named hub buildings
	building(buildings, "GearUp", -70, -70, 56, 30, 34, PI, rng, { color = rgb(170, 140, 110), sign = { "GEAR UP", "APPAREL · BOOTS · ACCESSORIES", COL.yellow }, awning = rgb(200, 60, 50), banner = COL.yellow })
	building(buildings, "SkillsLab", 70, -70, 56, 30, 40, PI, rng, { color = rgb(120, 120, 130), sign = { "SKILLS LAB", "TRAINING & CHALLENGES", COL.cyan }, awning = rgb(40, 90, 160), banner = COL.purple })
	building(buildings, "TheBlock", -78, 68, 44, 30, 30, 0, rng, { color = rgb(190, 150, 120), sign = { "THE BLOCK", "COMMUNITY & EVENTS", COL.orange }, awning = rgb(230, 150, 40), graffiti = true, waterTower = true })
	-- Info Center kiosk (round poster column like the concept art)
	local info = model(buildings, "InfoCenter")
	cyl(info, "Base", 74, 0.5, 62, 1.5, 16, COL.plazaDark, Enum.Material.Concrete)
	local column = cyl(info, "Column", 74, 2, 62, 14, 11, rgb(210, 180, 90), Enum.Material.Concrete)
	cyl(info, "Cap", 74, 16, 62, 1.5, 13, COL.dark, Enum.Material.Metal)
	local screen = part(info, "Screen", 8, 8, 0.6, CFrame.new(74, 9, 62) * CFrame.Angles(0, rad(-30), 0) * CFrame.new(0, 0, -5.8), rgb(15, 20, 30), Enum.Material.Glass)
	surfaceText(screen, Enum.NormalId.Front, { { "INFO CENTER", COL.yellow, Enum.Font.GothamBlack, 1.4 }, { "NEWS · UPDATES", COL.white, Enum.Font.GothamBold, 1 }, { "PROGRESSION", COL.white, Enum.Font.GothamBold, 1 }, { "DAILY CHALLENGES", COL.white, Enum.Font.GothamBold, 1 } }, rgb(15, 20, 30), 0)
	light(screen, "SurfaceLight", rgb(120, 180, 255), 1.5, 10, Enum.NormalId.Front)
	local flagPole = part(info, "FlagPole", 0.5, 12, 0.5, CFrame.new(74, 23, 62), COL.dark, Enum.Material.Metal)
	part(info, "Flag", 0.2, 6, 3.5, CFrame.new(74, 26, 63.9), COL.purple, Enum.Material.Fabric)
	billboard(column, "Hint", "INFO CENTER", COL.yellow, 12, 200)

	-- palms in planters around the ring, lamps on the ring edge
	for i = 1, 8 do
		local a = (i / 8) * 2 * PI + PI / 8
		planter(assets, hub, math.cos(a) * 50, math.sin(a) * 50, 0.5)
	end
	for i = 1, 6 do
		local a = (i / 6) * 2 * PI
		lamp(assets, hub, math.cos(a) * 40, math.sin(a) * 40, -a + PI / 2)
	end
	-- low graffiti walls with stairs along the east/west edges (gaps = side alleys)
	for _, side in ipairs({ -1, 1 }) do
		for _, zz in ipairs({ -40, 40 }) do
			graffitiWall(hub, CFrame.new(side * (hx / 2 - 1), 3.5, zz) * CFrame.Angles(0, side * PI / 2, 0), 40, 6, rng)
		end
		part(hub, "AlleyArch", 1.5, 1.5, 22, CFrame.new(side * (hx / 2 - 1), 12, 0), COL.dark, Enum.Material.Metal)
		local alleySign = part(hub, "AlleySign", 0.5, 3, 12, CFrame.new(side * (hx / 2 - 1), 14.2, 0), COL.yellow, Enum.Material.Metal)
		surfaceText(alleySign, side < 0 and Enum.NormalId.Right or Enum.NormalId.Left, { { "SIDE ALLEY →", COL.dark, Enum.Font.GothamBlack } })
		for _, zz in ipairs({ -11, 11 }) do
			part(hub, "AlleyPost", 1.5, 13, 1.5, CFrame.new(side * (hx / 2 - 1), 6.5, zz), COL.dark, Enum.Material.Metal)
		end
	end
	-- benches around the plaza
	for i = 1, 6 do
		local a = (i / 6) * 2 * PI + PI / 6
		local cf = CFrame.new(math.cos(a) * 30, 1.5, math.sin(a) * 30) * CFrame.Angles(0, -a + PI / 2, 0)
		part(hub, "Bench", 7, 0.6, 2.2, cf, COL.wood, Enum.Material.WoodPlanks)
		part(hub, "BenchLegs", 6, 1.2, 1.6, cf * CFrame.new(0, -0.8, 0), COL.dark, Enum.Material.Metal)
	end
	-- boombox easter egg like the concept art
	local boom = part(hub, "Boombox", 3, 2, 1.2, CFrame.new(18, 1.5, 40) * CFrame.Angles(0, rad(20), 0), COL.dark, Enum.Material.Metal)
	light(boom, "PointLight", COL.purpleNeon, 1, 8)
	return hub
end

---------------------------------------------------------------------------
-- Streets & city
---------------------------------------------------------------------------
local function buildStreets(map, layout, assets, rng)
	local streets = folder(map, "Streets")
	part(streets, "Ground", 1600, 1, 1600, CFrame.new(0, -0.5, 0), rgb(90, 84, 76), Enum.Material.Pavement)
	for _, s in ipairs(MapBuilder.streets(layout)) do
		local m = model(streets, s.name)
		part(m, "Road", s.sx, 0.2, s.sz, CFrame.new(s.cx, 0.1, s.cz), COL.street, Enum.Material.Asphalt)
		local alongZ = s.sz > s.sx
		local length = alongZ and s.sz or s.sx
		local dashes = math.floor(length / 20)
		for i = 0, dashes - 1 do
			local t = -length / 2 + 10 + i * 20
			local cf = alongZ and CFrame.new(s.cx, 0.22, s.cz + t) or CFrame.new(s.cx + t, 0.22, s.cz)
			part(m, "Dash", alongZ and 0.6 or 8, 0.05, alongZ and 8 or 0.6, cf, COL.yellow, Enum.Material.SmoothPlastic)
		end
	end
	-- sidewalks + lamps + palms, cut at crossings and zones
	for i, sg in ipairs(MapBuilder.sidewalkSegments(layout)) do
		local m = streets:FindFirstChild(sg.street)
		part(m, "Sidewalk", sg.sx, 0.8, sg.sz, CFrame.new(sg.cx, 0.4, sg.cz), COL.sidewalk, Enum.Material.Concrete)
		local length = sg.alongZ and sg.sz or sg.sx
		local count = math.floor(length / 45)
		for k = 0, count - 1 do
			local t = -length / 2 + 22 + k * 45
			local x = sg.alongZ and sg.cx or (sg.cx + t)
			local z = sg.alongZ and (sg.cz + t) or sg.cz
			if (k + i) % 2 == 0 then
				local yaw = sg.alongZ and (sg.side > 0 and -PI / 2 or PI / 2) or (sg.side > 0 and 0 or PI)
				lamp(assets, m, x, z, yaw)
			else
				palm(assets, m, x, z, rng(0, 2 * PI))
			end
		end
	end
	return streets
end

local function buildCity(map, layout, rng)
	local city = map.Buildings
	for i, b in ipairs(MapBuilder.cityBlocks(layout)) do
		local h = math.floor(rng(28, 90))
		-- face the closer avenue (x = 0)
		local yaw = (b.cx > 0) and (PI / 2) or (-PI / 2)
		local w, d = b.sz - 6, b.sx - 6
		part(city, "Lot", b.sx, 0.6, b.sz, CFrame.new(b.cx, 0.3, b.cz), COL.sidewalk, Enum.Material.Concrete)
		building(city, "CityBlock" .. i, b.cx, b.cz, w, d, h, yaw, rng, { graffiti = rng() < 0.5, awning = (rng() < 0.4) and GRAFFITI_COLORS[math.floor(rng(1, #GRAFFITI_COLORS + 0.99))] or nil })
	end
end

local function beam(parent, name, p1, p2, thickness, color, material)
	local dx, dy, dz = p2[1] - p1[1], p2[2] - p1[2], p2[3] - p1[3]
	local len = math.sqrt(dx * dx + dy * dy + dz * dz)
	local mid = Vector3.new((p1[1] + p2[1]) / 2, (p1[2] + p2[2]) / 2, (p1[3] + p2[3]) / 2)
	local cf = CFrame.lookAt(mid, Vector3.new(p2[1], p2[2], p2[3]))
	return part(parent, name, thickness, thickness, len, cf, color, material, { CanCollide = false })
end

local function buildSkyline(map, rng)
	local sky = folder(map, "Skyline")
	-- ring of far-away towers (hazy in the atmosphere)
	for i = 1, 56 do
		local a = (i / 56) * 2 * PI + rng(-0.03, 0.03)
		local r = rng(620, 760)
		local h = rng(70, 260)
		local w = rng(30, 60)
		local shade = math.floor(rng(110, 150))
		local t = part(sky, "Tower", w, h, w, CFrame.new(math.cos(a) * r, h / 2, math.sin(a) * r) * CFrame.Angles(0, rng(0, PI), 0), rgb(shade, shade + 10, shade + 30), Enum.Material.SmoothPlastic, { CanCollide = false, CastShadow = false })
		if rng() < 0.3 then
			part(sky, "Spire", 2, h * 0.25, 2, CFrame.new(math.cos(a) * r, h + h * 0.125, math.sin(a) * r), rgb(shade, shade, shade), Enum.Material.Metal, { CanCollide = false })
		end
		t.Name = "Tower"
	end
	-- suspension bridge to the north-east, like the concept art
	local bridge = model(sky, "Bridge")
	local z = -560
	local x0, x1 = 120, 900
	part(bridge, "Deck", x1 - x0, 4, 22, CFrame.new((x0 + x1) / 2, 40, z), rgb(90, 95, 110), Enum.Material.Concrete, { CanCollide = false })
	local towers = { 320, 700 }
	for _, tx in ipairs(towers) do
		for _, side in ipairs({ -9, 9 }) do
			part(bridge, "TowerLeg", 6, 150, 6, CFrame.new(tx, 75, z + side), rgb(80, 85, 100), Enum.Material.Metal, { CanCollide = false })
		end
		part(bridge, "TowerBeam", 6, 6, 24, CFrame.new(tx, 140, z), rgb(80, 85, 100), Enum.Material.Metal, { CanCollide = false })
		part(bridge, "TowerBeam", 6, 6, 24, CFrame.new(tx, 90, z), rgb(80, 85, 100), Enum.Material.Metal, { CanCollide = false })
		local beacon = part(bridge, "Beacon", 3, 3, 3, CFrame.new(tx, 152, z), COL.red, Enum.Material.Neon, { CanCollide = false })
		light(beacon, "PointLight", COL.red, 2, 30)
	end
	for _, side in ipairs({ -9, 9 }) do
		local pts = { { x0, 42, z + side }, { towers[1], 148, z + side }, { (towers[1] + towers[2]) / 2, 60, z + side }, { towers[2], 148, z + side }, { x1, 42, z + side } }
		for i = 1, #pts - 1 do
			beam(bridge, "Cable", pts[i], pts[i + 1], 1.2, rgb(70, 75, 90), Enum.Material.Metal)
		end
		for hx = x0 + 20, x1 - 20, 30 do
			-- vertical hangers (approximate cable height)
			local cableY = 60
			for i = 1, #pts - 1 do
				if hx >= pts[i][1] and hx <= pts[i + 1][1] then
					local t = (hx - pts[i][1]) / (pts[i + 1][1] - pts[i][1])
					cableY = pts[i][2] + (pts[i + 1][2] - pts[i][2]) * t
				end
			end
			if cableY > 44 then
				part(bridge, "Hanger", 0.4, cableY - 42, 0.4, CFrame.new(hx, 42 + (cableY - 42) / 2, z + side), rgb(70, 75, 90), Enum.Material.Metal, { CanCollide = false })
			end
		end
	end
	return sky
end

---------------------------------------------------------------------------
-- Fields
---------------------------------------------------------------------------
local function buildGoal(parent, name, cf, w, h, depth, team)
	local g = model(parent, name)
	local white, metal = COL.white, Enum.Material.Metal
	part(g, "PostLeft", 0.6, h, 0.6, cf * CFrame.new(-w / 2, h / 2, 0), white, metal)
	part(g, "PostRight", 0.6, h, 0.6, cf * CFrame.new(w / 2, h / 2, 0), white, metal)
	part(g, "Crossbar", w + 0.6, 0.6, 0.6, cf * CFrame.new(0, h, 0), white, metal)
	part(g, "BackBar", w + 0.6, 0.4, 0.4, cf * CFrame.new(0, 0.2, depth), white, metal)
	part(g, "NetBack", w, h, 0.15, cf * CFrame.new(0, h / 2, depth), rgb(230, 230, 230), Enum.Material.Fabric, { Transparency = 0.55 })
	part(g, "NetTop", w, 0.15, depth, cf * CFrame.new(0, h, depth / 2), rgb(230, 230, 230), Enum.Material.Fabric, { Transparency = 0.55 })
	part(g, "NetLeft", 0.15, h, depth, cf * CFrame.new(-w / 2, h / 2, depth / 2), rgb(230, 230, 230), Enum.Material.Fabric, { Transparency = 0.55 })
	part(g, "NetRight", 0.15, h, depth, cf * CFrame.new(w / 2, h / 2, depth / 2), rgb(230, 230, 230), Enum.Material.Fabric, { Transparency = 0.55 })
	local zone = part(g, "GoalZone", w - 0.8, h - 0.6, depth - 0.6, cf * CFrame.new(0, (h - 0.6) / 2, depth / 2 + 0.3), COL.white, nil, { Transparency = 1, CanCollide = false, CanQuery = true, CanTouch = true })
	zone:SetAttribute("Team", team)
	return g
end

local function fieldLine(parent, sx, sz, cf)
	return part(parent, "Line", sx, 0.05, sz, cf, COL.white, Enum.Material.SmoothPlastic)
end

local function bleachers(parent, cf, length, rows)
	local m = model(parent, "Bleachers")
	for r = 1, rows do
		part(m, "Row", length, r * 1.6, 2.6, cf * CFrame.new(0, r * 0.8, r * 2.6), rgb(90 + r * 6, 90 + r * 6, 100 + r * 6), Enum.Material.Concrete)
		part(m, "Seat", length, 0.3, 1.2, cf * CFrame.new(0, r * 1.6 + 0.15, r * 2.6 - 0.4), (r % 2 == 0) and COL.purple or COL.yellow, Enum.Material.SmoothPlastic)
	end
	return m
end

local function floodlight(parent, x, z, height, aimYaw)
	local m = model(parent, "Floodlight")
	part(m, "Mast", 1.2, height, 1.2, CFrame.new(x, height / 2, z), COL.steel, Enum.Material.Metal)
	local head = part(m, "Head", 6, 3, 1, CFrame.new(x, height, z) * CFrame.Angles(0, aimYaw, 0) * CFrame.Angles(rad(-30), 0, 0), rgb(255, 250, 230), Enum.Material.Neon)
	light(head, "SpotLight", rgb(255, 245, 220), 4, 60, Enum.NormalId.Front, 70)
	return m
end

-- Fence segments {cx, cz, sx, sz} around a 2v2 street court, with a 10-stud entrance
-- on the side facing the middle of the map (where Court Street arrives).
local COURT_GATE = 10
function MapBuilder.courtFence(zone)
	local cx, cz, sx, sz = zone.center.x, zone.center.z, zone.size.x, zone.size.z
	local t = 0.3
	local segs = {
		{ cx = cx, cz = cz - sz / 2 + 1, sx = sx - 2, sz = t },
		{ cx = cx, cz = cz + sz / 2 - 1, sx = sx - 2, sz = t },
	}
	local gateSide = (cx < 0) and 1 or -1
	for _, side in ipairs({ -1, 1 }) do
		local x = cx + side * (sx / 2 - 1)
		if side == gateSide then
			local len = (sz - 2 - COURT_GATE) / 2
			table.insert(segs, { cx = x, cz = cz - COURT_GATE / 2 - len / 2, sx = t, sz = len })
			table.insert(segs, { cx = x, cz = cz + COURT_GATE / 2 + len / 2, sx = t, sz = len })
		else
			table.insert(segs, { cx = x, cz = cz, sx = t, sz = sz - 2 })
		end
	end
	return segs
end

local function buildField(fields, zone, assets, rng)
	local f = model(fields, zone.id)
	local cx, cz, sx, sz = zone.center.x, zone.center.z, zone.size.x, zone.size.z
	local is4 = zone.kind == "field4v4"
	local fw, fl = sx - 8, sz - 8 -- playing surface (length along x)
	local surface = part(f, "Surface", fw, 0.4, fl, CFrame.new(cx, 0.2, cz), is4 and COL.grass or COL.court, is4 and Enum.Material.Grass or Enum.Material.Concrete)
	surface.Name = "Pitch"
	if is4 then
		for i = 0, 9, 2 do
			part(f, "Stripe", fw / 10, 0.02, fl, CFrame.new(cx - fw / 2 + fw / 20 + i * fw / 10, 0.41, cz), COL.grassDark, Enum.Material.Grass)
		end
	end
	-- lines
	local y = 0.43
	fieldLine(f, fw, 0.4, CFrame.new(cx, y, cz - fl / 2 + 0.3))
	fieldLine(f, fw, 0.4, CFrame.new(cx, y, cz + fl / 2 - 0.3))
	fieldLine(f, 0.4, fl, CFrame.new(cx - fw / 2 + 0.3, y, cz))
	fieldLine(f, 0.4, fl, CFrame.new(cx + fw / 2 - 0.3, y, cz))
	fieldLine(f, 0.4, fl, CFrame.new(cx, y, cz))
	local circle = cyl(f, "CenterCircle", cx, 0.4, cz, 0.04, fl * 0.32, COL.white)
	cyl(f, "CenterFill", cx, 0.4, cz, 0.06, fl * 0.32 - 0.8, is4 and COL.grass or COL.court, is4 and Enum.Material.Grass or Enum.Material.Concrete)
	cyl(f, "CenterSpot", cx, 0.4, cz, 0.08, 1, COL.white)
	circle.Name = "CenterCircle"
	for _, side in ipairs({ -1, 1 }) do
		local boxW, boxD = fl * 0.5, fw * 0.12
		fieldLine(f, 0.4, boxW, CFrame.new(cx + side * (fw / 2 - boxD), y, cz))
		fieldLine(f, boxD, 0.4, CFrame.new(cx + side * (fw / 2 - boxD / 2), y, cz - boxW / 2))
		fieldLine(f, boxD, 0.4, CFrame.new(cx + side * (fw / 2 - boxD / 2), y, cz + boxW / 2))
	end
	-- goals at the short ends, mouths facing the center
	local gw, gh = is4 and 14 or 10, is4 and 7 or 6
	buildGoal(f, "Goal_A", CFrame.new(cx - fw / 2, 0.4, cz) * CFrame.Angles(0, PI / 2, 0), gw, gh, 3.5, "A")
	buildGoal(f, "Goal_B", CFrame.new(cx + fw / 2, 0.4, cz) * CFrame.Angles(0, -PI / 2, 0), gw, gh, 3.5, "B")
	-- surroundings
	if is4 then
		bleachers(f, CFrame.new(cx, 0, cz + fl / 2 + 1) , fw * 0.7, 4)
		floodlight(f, cx - sx / 2 + 1, cz - sz / 2 + 1, 30, rad(-135))
		floodlight(f, cx + sx / 2 - 1, cz - sz / 2 + 1, 30, rad(135))
		floodlight(f, cx - sx / 2 + 1, cz + sz / 2 - 1, 30, rad(-45))
		floodlight(f, cx + sx / 2 - 1, cz + sz / 2 - 1, 30, rad(45))
		for _, side in ipairs({ -1, 1 }) do
			local b = part(f, "AdBoard", fw * 0.3, 2.5, 0.4, CFrame.new(cx + side * fw * 0.25, 1.65, cz - fl / 2 - 1), COL.dark, Enum.Material.SmoothPlastic)
			surfaceText(b, Enum.NormalId.Back, { { side < 0 and "STREET LEAGUE" or "REP YOUR CITY", side < 0 and COL.yellow or COL.cyan, Enum.Font.GothamBlack } }, COL.dark, 0)
			surfaceText(b, Enum.NormalId.Front, { { "PLAY YOUR WAY", COL.purpleNeon, Enum.Font.GothamBlack } }, COL.dark, 0)
		end
	else
		-- chain-link fence around a street court (entrance faces Court Street)
		local fenceH = 8
		for _, seg in ipairs(MapBuilder.courtFence(zone)) do
			part(f, "Fence", seg.sx, fenceH, seg.sz, CFrame.new(seg.cx, fenceH / 2, seg.cz), rgb(150, 155, 160), Enum.Material.DiamondPlate, { Transparency = 0.65 })
			part(f, "FenceRail", math.max(seg.sx, 0.5), 0.4, math.max(seg.sz, 0.5), CFrame.new(seg.cx, fenceH, seg.cz), COL.steel, Enum.Material.Metal)
		end
		local gateX = cx + ((cx < 0) and 1 or -1) * (sx / 2 - 1)
		for _, gz in ipairs({ -COURT_GATE / 2, COURT_GATE / 2 }) do
			part(f, "GatePost", 0.8, fenceH + 2, 0.8, CFrame.new(gateX, (fenceH + 2) / 2, cz + gz), COL.yellow, Enum.Material.Metal)
		end
		for _, side in ipairs({ -1, 1 }) do
			local cf = CFrame.new(cx + side * fw * 0.25, 1.5, cz + fl / 2 + 1.5)
			part(f, "Bench", 10, 0.6, 2, cf, COL.wood, Enum.Material.WoodPlanks)
			part(f, "BenchLegs", 9, 1.2, 1.4, cf * CFrame.new(0, -0.8, 0), COL.dark, Enum.Material.Metal)
		end
		graffitiWall(f, CFrame.new(cx, 5, cz + sz / 2 + 4), sx * 0.7, 10, rng)
		lamp(assets, f, cx - sx / 2 - 3, cz + sz / 2 - 4, PI / 2)
		lamp(assets, f, cx + sx / 2 + 3, cz + sz / 2 - 4, -PI / 2)
	end
	-- spawn point on the hub-facing sideline
	part(f, "SpawnPoint", 6, 0.2, 6, CFrame.new(cx, 0.5, cz - sz / 2 + 3), COL.white, nil, { Transparency = 1, CanCollide = false })
	local signPart = part(f, "SignAnchor", 1, 1, 1, CFrame.new(cx, 14, cz - sz / 2), COL.white, nil, { Transparency = 1, CanCollide = false })
	billboard(signPart, "Name", zone.label .. ((zone.level > 1) and ("  ·  LVL " .. zone.level .. "+") or ""), is4 and COL.cyan or COL.yellow, 0, 320)
	return f
end

---------------------------------------------------------------------------
-- Queue zones (6v6 plaza, 11v11 stadium gate)
---------------------------------------------------------------------------
local function queuePad(parent, id, x, z, capacity, color, title)
	local pad = cyl(parent, "QueuePad", x, 0.6, z, 0.6, 16, color, Enum.Material.Neon, { CanCollide = true })
	pad:SetAttribute("QueueId", id)
	pad:SetAttribute("Capacity", capacity)
	light(pad, "PointLight", color, 3, 24)
	cyl(parent, "PadRing", x, 0.4, z, 0.7, 19, COL.dark, Enum.Material.Metal)
	local _, label = billboard(pad, "QueueLabel", title .. "  0/" .. capacity, color, 8, 360)
	label.Name = "Label"
	return pad
end

local function buildQueue6(queues, zone, assets, rng)
	local q = model(queues, zone.id)
	local cx, cz, sx, sz = zone.center.x, zone.center.z, zone.size.x, zone.size.z
	part(q, "Floor", sx, 0.8, sz, CFrame.new(cx, 0.4, cz), rgb(95, 90, 100), Enum.Material.Slate)
	part(q, "Trim", sx + 1, 0.9, 1, CFrame.new(cx, 0.45, cz + sz / 2), COL.yellow, Enum.Material.Neon)
	-- archway at the north end
	for _, side in ipairs({ -1, 1 }) do
		part(q, "ArchLeg", 4, 26, 4, CFrame.new(cx + side * 22, 13, cz - sz / 2 + 6), COL.dark, Enum.Material.Metal)
	end
	local top = part(q, "ArchTop", 48, 7, 4, CFrame.new(cx, 29, cz - sz / 2 + 6), COL.dark, Enum.Material.Metal)
	surfaceText(top, Enum.NormalId.Back, { { "6v6 CLUB MATCHES", COL.cyan, Enum.Font.GothamBlack, 2 }, { "LEVEL 30+", COL.yellow, Enum.Font.GothamBold, 1 } }, COL.dark, 0)
	local neon = part(q, "ArchNeon", 48.4, 0.6, 4.4, CFrame.new(cx, 25.4, cz - sz / 2 + 6), COL.cyan, Enum.Material.Neon)
	light(neon, "SurfaceLight", COL.cyan, 2, 18, Enum.NormalId.Bottom)
	queuePad(q, zone.id, cx, cz, 12, COL.cyan, "6v6 QUEUE")
	for _, side in ipairs({ -1, 1 }) do
		planter(assets, q, cx + side * (sx / 2 - 8), cz + sz / 2 - 8, 0.8)
		planter(assets, q, cx + side * (sx / 2 - 8), cz - sz / 2 + 8, 0.8)
		graffitiWall(q, CFrame.new(cx + side * (sx / 2 - 1), 4.8, cz) * CFrame.Angles(0, side * PI / 2, 0), sz * 0.6, 8, rng)
	end
	part(q, "SpawnPoint", 6, 0.2, 6, CFrame.new(cx, 1, cz + sz / 2 - 6), COL.white, nil, { Transparency = 1, CanCollide = false })
	return q
end

local function buildQueue11(queues, zone, assets, rng)
	local q = model(queues, zone.id)
	local cx, cz, sx, sz = zone.center.x, zone.center.z, zone.size.x, zone.size.z
	part(q, "Forecourt", sx, 0.8, sz, CFrame.new(cx, 0.4, cz), rgb(120, 110, 100), Enum.Material.Pavement)
	-- stadium facade (stepped tiers) across the north half
	local backZ = cz - sz / 2 + 14
	for tier = 1, 4 do
		local w = sx - (tier - 1) * 14
		local hgt = 14
		part(q, "Tier" .. tier, w, hgt, 24 - tier * 3, CFrame.new(cx, (tier - 1) * hgt + hgt / 2, backZ - tier * 2), (tier % 2 == 0) and rgb(200, 200, 210) or rgb(170, 170, 185), Enum.Material.Concrete)
		part(q, "TierGlow" .. tier, w + 0.4, 0.8, 0.6, CFrame.new(cx, tier * hgt - 0.4, backZ - tier * 2 + (24 - tier * 3) / 2 + 0.2), (tier % 2 == 0) and COL.purpleNeon or COL.yellow, Enum.Material.Neon)
	end
	-- roof canopy
	part(q, "Canopy", sx - 30, 2, 30, CFrame.new(cx, 60, backZ - 6) * CFrame.Angles(rad(-8), 0, 0), rgb(230, 230, 240), Enum.Material.Metal)
	-- grand gate
	local gate = part(q, "Gate", 30, 22, 2, CFrame.new(cx, 11, backZ + 12), rgb(25, 25, 35), Enum.Material.Glass, { Reflectance = 0.2 })
	surfaceText(gate, Enum.NormalId.Back, { { "11v11", COL.yellow, Enum.Font.GothamBlack, 2 }, { "THE STADIUM", COL.white, Enum.Font.GothamBlack, 1.2 }, { "CLUB ONLY · LEVEL 120", rgb(255, 190, 120), Enum.Font.GothamBold, 0.8 } }, rgb(25, 25, 35), 0)
	local frame = part(q, "GateFrame", 33, 1, 2.4, CFrame.new(cx, 22.5, backZ + 12), COL.yellow, Enum.Material.Neon)
	light(frame, "SpotLight", rgb(255, 230, 160), 4, 30, Enum.NormalId.Back, 90)
	for _, side in ipairs({ -1, 1 }) do
		part(q, "GatePillar", 3, 26, 3, CFrame.new(cx + side * 16.5, 13, backZ + 12), COL.yellow, Enum.Material.Metal)
		floodlight(q, cx + side * (sx / 2 - 4), backZ, 70, side < 0 and rad(-150) or rad(150))
		for i = 1, 3 do
			local fx = cx + side * (22 + i * 12)
			part(q, "FlagPole", 0.5, 18, 0.5, CFrame.new(fx, 9.4, cz + 10), COL.steel, Enum.Material.Metal)
			part(q, "Flag", 0.2, 5, 7, CFrame.new(fx, 15.5, cz + 10 + 3.6) * CFrame.Angles(0, PI / 2, 0), (i % 2 == 0) and COL.purple or COL.yellow, Enum.Material.Fabric)
		end
		planter(assets, q, cx + side * 22, cz + sz / 2 - 10, 0.8)
	end
	queuePad(q, zone.id, cx, cz + 14, 22, COL.yellow, "11v11 QUEUE")
	part(q, "SpawnPoint", 6, 0.2, 6, CFrame.new(cx, 1, cz + sz / 2 - 6), COL.white, nil, { Transparency = 1, CanCollide = false })
	return q
end

---------------------------------------------------------------------------
-- Lighting
---------------------------------------------------------------------------
local function setupLighting()
	local lighting = game:GetService("Lighting")
	lighting.ClockTime = 17.3
	lighting.GeographicLatitude = 30
	lighting.Brightness = 3
	lighting.Ambient = rgb(70, 60, 60)
	lighting.OutdoorAmbient = rgb(150, 125, 105)
	lighting.EnvironmentDiffuseScale = 1
	lighting.EnvironmentSpecularScale = 1
	lighting.GlobalShadows = true
	pcall(function()
		lighting.Technology = Enum.Technology.Future
	end)
	for _, c in ipairs(lighting:GetChildren()) do
		if c.Name:sub(1, 4) == "Map_" then
			c:Destroy()
		end
	end
	local atm = Instance.new("Atmosphere")
	atm.Name = "Map_Atmosphere"
	atm.Density = 0.33
	atm.Offset = 0.15
	atm.Color = rgb(255, 205, 160)
	atm.Decay = rgb(170, 110, 100)
	atm.Glare = 0.4
	atm.Haze = 1.6
	atm.Parent = lighting
	local cc = Instance.new("ColorCorrectionEffect")
	cc.Name = "Map_ColorCorrection"
	cc.Brightness = 0.02
	cc.Contrast = 0.12
	cc.Saturation = 0.15
	cc.TintColor = rgb(255, 242, 228)
	cc.Parent = lighting
	local bloom = Instance.new("BloomEffect")
	bloom.Name = "Map_Bloom"
	bloom.Intensity = 0.6
	bloom.Size = 30
	bloom.Threshold = 1.6
	bloom.Parent = lighting
	local rays = Instance.new("SunRaysEffect")
	rays.Name = "Map_SunRays"
	rays.Intensity = 0.08
	rays.Spread = 0.8
	rays.Parent = lighting
end

---------------------------------------------------------------------------
-- Entry point
---------------------------------------------------------------------------
function MapBuilder.build(layout, assets, parent)
	local old = parent:FindFirstChild("Map")
	if old then
		old:Destroy()
	end
	local map = Instance.new("Folder")
	map.Name = "Map"
	local rng = makeRng(20261124)
	folder(map, "Buildings")
	buildStreets(map, layout, assets, rng)
	buildHub(map, layout, assets, rng)
	buildCity(map, layout, rng)
	local fields = folder(map, "Fields")
	local queues = folder(map, "Queues")
	for _, zone in ipairs(layout.zones) do
		if zone.kind == "field2v2" or zone.kind == "field4v4" then
			buildField(fields, zone, assets, rng)
		elseif zone.kind == "queue6v6" then
			buildQueue6(queues, zone, assets, rng)
		elseif zone.kind == "queue11v11" then
			buildQueue11(queues, zone, assets, rng)
		end
	end
	buildSkyline(map, rng)
	setupLighting()
	map.Parent = parent
	return map
end

return MapBuilder
end)()

local SOURCES = {
	MapLayout = [=[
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
]=]
	,
	TravelRules = [=[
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
]=]
	,
	TravelServer = [=[
--!strict
-- TravelServer (Script in ServerScriptService)
-- * Travel Board: prompt opens the menu; the server validates every trip request
--   (real destination, close to the board, alive, 2s cooldown) and moves the player.
-- * Queue pads (6v6 / 11v11): counts players standing on each pad and updates its sign.
-- * Store stand: placeholder notice until the store is built.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local MapLayout = require(ReplicatedStorage:WaitForChild("MapLayout"))
local TravelRules = require(ServerScriptService:WaitForChild("TravelRules"))

local BOARD_RANGE = 25 -- studs: must be standing near the board to travel
local PAD_RADIUS = 8
local QUEUE_TITLES = { queue6v6 = "6v6 QUEUE", queue11v11 = "11v11 QUEUE" }

local map = workspace:WaitForChild("Map")

local remotes = ReplicatedStorage:FindFirstChild("Remotes")
if not remotes then
	remotes = Instance.new("Folder")
	remotes.Name = "Remotes"
	remotes.Parent = ReplicatedStorage
end
local function remote(name: string): RemoteEvent
	local r = remotes:FindFirstChild(name)
	if not r then
		r = Instance.new("RemoteEvent")
		r.Name = name
		r.Parent = remotes
	end
	return r :: RemoteEvent
end
local OpenTravelBoard = remote("OpenTravelBoard")
local TravelRequest = remote("TravelRequest")
local TravelResult = remote("TravelResult")
local Notice = remote("Notice")

local rules = TravelRules.new(MapLayout, os.clock)

local travelPrompt = map:FindFirstChild("TravelPrompt", true) :: ProximityPrompt
local boardAnchor = travelPrompt.Parent :: BasePart

travelPrompt.Triggered:Connect(function(player)
	OpenTravelBoard:FireClient(player)
end)

local shopPrompt = map:FindFirstChild("ShopPrompt", true) :: ProximityPrompt?
if shopPrompt then
	shopPrompt.Triggered:Connect(function(player)
		Notice:FireClient(player, "The store opens soon!")
	end)
end

local function rootOf(player: Player): BasePart?
	local character = player.Character
	if not character then
		return nil
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then
		return nil
	end
	return character:FindFirstChild("HumanoidRootPart") :: BasePart?
end

TravelRequest.OnServerEvent:Connect(function(player, destId)
	local root = rootOf(player)
	if not root then
		return
	end
	if (root.Position - boardAnchor.Position).Magnitude > BOARD_RANGE then
		TravelResult:FireClient(player, false, "far")
		return
	end
	local ok, result = rules:request(player.UserId, destId)
	if not ok then
		TravelResult:FireClient(player, false, result)
		return
	end
	local zoneModel = map:FindFirstChild(result.id, true)
	local spawnPoint = zoneModel and zoneModel:FindFirstChild("SpawnPoint") :: BasePart?
	if not spawnPoint then
		TravelResult:FireClient(player, false, "unknown")
		return
	end
	local character = player.Character :: Model
	local offset = Vector3.new(math.random(-3, 3), 4, math.random(-3, 3))
	character:PivotTo(spawnPoint.CFrame + offset)
	TravelResult:FireClient(player, true, result.label)
end)

Players.PlayerRemoving:Connect(function(player)
	rules:forget(player.UserId)
end)

-- Queue pads ---------------------------------------------------------------
local pads: { BasePart } = {}
for _, d in ipairs(map:GetDescendants()) do
	if d:IsA("BasePart") and d:GetAttribute("QueueId") then
		table.insert(pads, d)
	end
end

task.spawn(function()
	while true do
		for _, pad in ipairs(pads) do
			local count = 0
			local p = pad.Position
			for _, player in ipairs(Players:GetPlayers()) do
				local root = rootOf(player)
				if root and TravelRules.isOnPad(p.X, p.Y, p.Z, PAD_RADIUS, root.Position.X, root.Position.Y, root.Position.Z) then
					count += 1
				end
			end
			local id = pad:GetAttribute("QueueId") :: string
			local capacity = pad:GetAttribute("Capacity") :: number
			local gui = pad:FindFirstChild("QueueLabel")
			local label = gui and gui:FindFirstChild("Label") :: TextLabel?
			if label then
				label.Text = TravelRules.queueLabel(QUEUE_TITLES[id] or id, count, capacity)
			end
		end
		task.wait(0.5)
	end
end)
]=]
	,
	TravelBoardClient = [=[
--!strict
-- TravelBoardClient (LocalScript in StarterPlayerScripts)
-- Shows the Travel Board menu when the player uses the board, and short notices.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local MapLayout = require(ReplicatedStorage:WaitForChild("MapLayout"))
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local OpenTravelBoard = remotes:WaitForChild("OpenTravelBoard") :: RemoteEvent
local TravelRequest = remotes:WaitForChild("TravelRequest") :: RemoteEvent
local TravelResult = remotes:WaitForChild("TravelResult") :: RemoteEvent
local Notice = remotes:WaitForChild("Notice") :: RemoteEvent

local player = Players.LocalPlayer

local YELLOW = Color3.fromRGB(245, 196, 40)
local DARK = Color3.fromRGB(18, 20, 26)
local PANEL = Color3.fromRGB(28, 32, 40)

local gui = Instance.new("ScreenGui")
gui.Name = "TravelBoardGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = player:WaitForChild("PlayerGui")

local function corner(parent: Instance, r: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = parent
end

-- Panel ------------------------------------------------------------------
local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.fromScale(0.5, 0.5)
panel.Size = UDim2.fromOffset(420, 470)
panel.BackgroundColor3 = PANEL
panel.Visible = false
panel.Parent = gui
corner(panel, 14)
local stroke = Instance.new("UIStroke")
stroke.Color = YELLOW
stroke.Thickness = 3
stroke.Parent = panel
local scale = Instance.new("UIScale")
scale.Parent = panel

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -60, 0, 56)
title.Position = UDim2.fromOffset(20, 10)
title.BackgroundTransparency = 1
title.Text = "TRAVEL BOARD"
title.TextColor3 = YELLOW
title.Font = Enum.Font.GothamBlack
title.TextSize = 32
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = panel

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(1, -40, 0, 20)
subtitle.Position = UDim2.fromOffset(20, 58)
subtitle.BackgroundTransparency = 1
subtitle.Text = "Choose your destination. Find a field. Make history."
subtitle.TextColor3 = Color3.fromRGB(200, 200, 205)
subtitle.Font = Enum.Font.GothamMedium
subtitle.TextSize = 14
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.Parent = panel

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(40, 40)
close.Position = UDim2.new(1, -52, 0, 14)
close.BackgroundColor3 = DARK
close.Text = "✕"
close.TextColor3 = Color3.new(1, 1, 1)
close.Font = Enum.Font.GothamBlack
close.TextSize = 20
close.Parent = panel
corner(close, 10)

local list = Instance.new("Frame")
list.Size = UDim2.new(1, -40, 1, -110)
list.Position = UDim2.fromOffset(20, 92)
list.BackgroundTransparency = 1
list.Parent = panel
local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 8)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = list

local KIND_COLORS = {
	field2v2 = Color3.fromRGB(120, 220, 120),
	field4v4 = Color3.fromRGB(60, 220, 255),
	queue6v6 = Color3.fromRGB(60, 220, 255),
	queue11v11 = YELLOW,
}

local isOpen = false
local function setOpen(open: boolean)
	if open == isOpen then
		return
	end
	isOpen = open
	if open then
		panel.Visible = true
		scale.Scale = 0.85
		TweenService:Create(scale, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	else
		local t = TweenService:Create(scale, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0.85 })
		t:Play()
		t.Completed:Once(function()
			if not isOpen then
				panel.Visible = false
			end
		end)
	end
end

for i, zone in ipairs(MapLayout.destinations()) do
	local button = Instance.new("TextButton")
	button.Name = zone.id
	button.LayoutOrder = i
	button.Size = UDim2.new(1, 0, 0, 54)
	button.BackgroundColor3 = DARK
	button.AutoButtonColor = true
	button.Text = ""
	button.Parent = list
	corner(button, 10)
	local accent = Instance.new("Frame")
	accent.Size = UDim2.new(0, 6, 1, 0)
	accent.BackgroundColor3 = KIND_COLORS[zone.kind] or YELLOW
	accent.BorderSizePixel = 0
	accent.Parent = button
	corner(accent, 3)
	local name = Instance.new("TextLabel")
	name.BackgroundTransparency = 1
	name.Position = UDim2.fromOffset(18, 0)
	name.Size = UDim2.new(1, -130, 1, 0)
	name.Text = zone.label
	name.TextColor3 = Color3.new(1, 1, 1)
	name.Font = Enum.Font.GothamBold
	name.TextSize = 18
	name.TextXAlignment = Enum.TextXAlignment.Left
	name.Parent = button
	local level = Instance.new("TextLabel")
	level.BackgroundTransparency = 1
	level.AnchorPoint = Vector2.new(1, 0)
	level.Position = UDim2.new(1, -14, 0, 0)
	level.Size = UDim2.new(0, 110, 1, 0)
	level.Text = (zone.level > 1 and "🔒 " or "") .. "LVL " .. zone.level
	level.TextColor3 = zone.level > 1 and Color3.fromRGB(255, 190, 120) or Color3.fromRGB(150, 255, 150)
	level.Font = Enum.Font.GothamBlack
	level.TextSize = 16
	level.TextXAlignment = Enum.TextXAlignment.Right
	level.Parent = button
	button.Activated:Connect(function()
		TravelRequest:FireServer(zone.id)
	end)
end

close.Activated:Connect(function()
	setOpen(false)
end)
UserInputService.InputBegan:Connect(function(input, processed)
	if not processed and isOpen and input.KeyCode == Enum.KeyCode.Escape then
		setOpen(false)
	end
end)

-- Toast ------------------------------------------------------------------
local toast = Instance.new("TextLabel")
toast.Name = "Toast"
toast.AnchorPoint = Vector2.new(0.5, 1)
toast.Position = UDim2.new(0.5, 0, 1, -120)
toast.Size = UDim2.fromOffset(440, 44)
toast.BackgroundColor3 = DARK
toast.BackgroundTransparency = 0.15
toast.TextColor3 = Color3.new(1, 1, 1)
toast.Font = Enum.Font.GothamBold
toast.TextSize = 18
toast.Visible = false
toast.Parent = gui
corner(toast, 10)
local toastStroke = Instance.new("UIStroke")
toastStroke.Color = YELLOW
toastStroke.Thickness = 2
toastStroke.Parent = toast

local toastToken = 0
local function showToast(text: string)
	toastToken += 1
	local mine = toastToken
	toast.Text = text
	toast.Visible = true
	task.delay(2.5, function()
		if toastToken == mine then
			toast.Visible = false
		end
	end)
end

local REASONS = {
	cooldown = "Slow down! Try again in a second.",
	far = "Walk up to the Travel Board first.",
	unknown = "That destination doesn't exist.",
}

OpenTravelBoard.OnClientEvent:Connect(function()
	setOpen(true)
end)

TravelResult.OnClientEvent:Connect(function(ok: boolean, info: string)
	if ok then
		setOpen(false)
		showToast("Arrived at " .. info)
	else
		showToast(REASONS[info] or "Can't travel right now.")
	end
end)

Notice.OnClientEvent:Connect(function(text: string)
	showToast(text)
end)
]=]
	,
}

local function install(className, name, parent)
	local old = parent:FindFirstChild(name)
	while old do
		old:Destroy()
		old = parent:FindFirstChild(name)
	end
	local s = Instance.new(className)
	s.Name = name
	s.Source = SOURCES[name]
	s.Parent = parent
	return s
end

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local StarterPlayerScripts = game:GetService("StarterPlayer"):FindFirstChild("StarterPlayerScripts")

install("ModuleScript", "MapLayout", ReplicatedStorage)
install("ModuleScript", "TravelRules", ServerScriptService)
install("Script", "TravelServer", ServerScriptService)
install("LocalScript", "TravelBoardClient", StarterPlayerScripts)

local map = MapBuilder.build(MapLayout, MapAssets, workspace)

pcall(function()
	ChangeHistoryService:SetWaypoint("R6 Soccer map installed")
end)
print("✅ R6 Street Soccer map installed: " .. #map:GetDescendants() .. " objects. Press Play to try the Travel Board!")
