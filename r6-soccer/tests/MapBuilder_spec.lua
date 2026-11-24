load_module("tests/fake_roblox.lua")
local Layout = load_module("src/shared/MapLayout.lua")
local Assets = load_module("src/map/MapAssets.lua")
local Builder = load_module("src/map/MapBuilder.lua")

local function overlaps(a, b)
	return math.abs(a.cx - b.cx) < (a.sx + b.sx) / 2 and math.abs(a.cz - b.cz) < (a.sz + b.sz) / 2
end
local function zoneRect(z) return { cx = z.center.x, cz = z.center.z, sx = z.size.x, sz = z.size.z } end

describe("MapBuilder layout helpers", function()
	it("streets connect hub to every destination", function()
		local streets = Builder.streets(Layout)
		for _, d in ipairs(Layout.destinations()) do
			local touches = false
			for _, s in ipairs(streets) do
				local grown = { cx = s.cx, cz = s.cz, sx = s.sx + 2, sz = s.sz + 2 }
				if overlaps(grown, zoneRect(d)) then touches = true end
			end
			if not touches then error("no street reaches " .. d.id) end
		end
	end)
	it("city filler blocks never sit on zones or streets", function()
		local blocks = Builder.cityBlocks(Layout)
		expect(#blocks > 6).toBeTruthy()
		for _, b in ipairs(blocks) do
			for _, z in ipairs(Layout.zones) do
				if overlaps(b, zoneRect(z)) then error("block overlaps " .. z.id) end
			end
			for i, s in ipairs(Builder.streets(Layout)) do
				if overlaps(b, s) then error("block overlaps street " .. i) end
			end
		end
	end)
end)

describe("MapBuilder.build", function()
	local function buildOnce(toolboxOk)
		fake_toolbox_ok = toolboxOk
		Assets.resetCache()
		return Builder.build(Layout, Assets, workspace)
	end

	it("creates the folder structure", function()
		local map = buildOnce(false)
		expect(map.Name).toBe("Map")
		for _, f in ipairs({"Hub","Buildings","Fields","Queues","Streets","Skyline"}) do
			expect(map:FindFirstChild(f)).toBeTruthy()
		end
	end)
	it("builds every hub landmark", function()
		local hub = buildOnce(false).Hub
		for _, n in ipairs({"Fountain","StrikerStatue","ShopStand","TeleportSign","ClubsBillboard","SpawnLocation"}) do
			expect(hub:FindFirstChild(n)).toBeTruthy()
		end
		expect(hub.TeleportSign:FindFirstChild("TravelPrompt", true)).toBeTruthy()
	end)
	it("builds the four named hub buildings", function()
		local b = buildOnce(false).Buildings
		for _, n in ipairs({"GearUp","TheBlock","SkillsLab","InfoCenter"}) do expect(b:FindFirstChild(n)).toBeTruthy() end
	end)
	it("every field has two goals with goal zones and a spawn point", function()
		local fields = buildOnce(false).Fields
		for _, id in ipairs({"field2v2_a","field2v2_b","field4v4_a","field4v4_b"}) do
			local f = fields:FindFirstChild(id)
			expect(f).toBeTruthy()
			expect(f:FindFirstChild("Goal_A")).toBeTruthy()
			expect(f:FindFirstChild("Goal_B")).toBeTruthy()
			expect(f:FindFirstChild("GoalZone", true)).toBeTruthy()
			expect(f:FindFirstChild("SpawnPoint")).toBeTruthy()
		end
	end)
	it("queue zones have a tagged pad, counter label and spawn point", function()
		local q = buildOnce(false).Queues
		for _, id in ipairs({"queue6v6","queue11v11"}) do
			local z = q:FindFirstChild(id)
			expect(z).toBeTruthy()
			expect(z.QueuePad:GetAttribute("QueueId")).toBe(id)
			expect(z.QueuePad:FindFirstChild("QueueLabel", true)).toBeTruthy()
			expect(z:FindFirstChild("SpawnPoint")).toBeTruthy()
		end
	end)
	it("falls back to part-built props when the Toolbox fails", function()
		local map = buildOnce(false)
		local palms = 0
		for _, d in ipairs(map:GetDescendants()) do if d.Name == "Palm" then palms = palms + 1 end end
		expect(palms > 8).toBeTruthy()
	end)
	it("strips scripts from Toolbox models", function()
		local map = buildOnce(true)
		for _, d in ipairs(map:GetDescendants()) do
			if d:IsA("LuaSourceContainer") then error("script left in map: " .. d.Name) end
		end
	end)
	it("never mentions a real player", function()
		for _, d in ipairs(buildOnce(false):GetDescendants()) do
			local t = tostring(d.Text or "") .. d.Name
			if t:lower():find("ronaldo") then error("real player name found") end
		end
	end)
end)

describe("MapBuilder sidewalks", function()
	it("sidewalk segments never cross another street or a zone", function()
		local segs = Builder.sidewalkSegments(Layout)
		expect(#segs > 8).toBeTruthy()
		local streets = Builder.streets(Layout)
		for _, sg in ipairs(segs) do
			for _, z in ipairs(Layout.zones) do
				if overlaps(sg, zoneRect(z)) then error("sidewalk on " .. z.id) end
			end
			for _, s in ipairs(streets) do
				if s.name ~= sg.street and overlaps(sg, s) then error("sidewalk of " .. sg.street .. " crosses " .. s.name) end
			end
		end
	end)
end)

describe("MapBuilder city vs sidewalks", function()
	it("no city block sits on a sidewalk", function()
		for _, b in ipairs(Builder.cityBlocks(Layout)) do
			for _, sg in ipairs(Builder.sidewalkSegments(Layout)) do
				if overlaps(b, sg) then error(("block at %d,%d on sidewalk of %s"):format(b.cx, b.cz, sg.street)) end
			end
		end
	end)
end)

describe("2v2 court fence", function()
	local function segBlocksPoint(r, x, z)
		return math.abs(x - r.cx) <= r.sx / 2 and math.abs(z - r.cz) <= r.sz / 2
	end
	it("leaves an entrance where the street meets the court", function()
		for _, id in ipairs({ "field2v2_a", "field2v2_b" }) do
			local zone = Layout.getZone(id)
			local fence = Builder.courtFence(zone)
			expect(#fence >= 5).toBeTruthy()
			-- walk in a straight line from the street end to the court center
			local dir = (zone.center.x < 0) and 1 or -1
			local edgeX = zone.center.x + dir * zone.size.x / 2
			for step = 0, 40 do
				local x = edgeX + dir * 4 - dir * step * (zone.size.x / 2 + 4) / 40
				for _, seg in ipairs(fence) do
					if segBlocksPoint(seg, x, zone.center.z) then error(id .. " entrance blocked at x=" .. x) end
				end
			end
		end
	end)
	it("is closed everywhere else (gap no wider than 12 studs)", function()
		local zone = Layout.getZone("field2v2_a")
		local total = 0
		for _, seg in ipairs(Builder.courtFence(zone)) do total = total + math.max(seg.sx, seg.sz) end
		local perimeter = 2 * (zone.size.x - 2) + 2 * (zone.size.z - 2)
		expect(perimeter - total <= 12).toBeTruthy()
	end)
end)
