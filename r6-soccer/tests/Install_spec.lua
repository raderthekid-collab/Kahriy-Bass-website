load_module("tests/fake_roblox.lua")

local function runInstaller()
	local f = assert(io.open("paste/InstallMap.lua", "r")); local src = f:read("a"); f:close()
	assert(load(src, "@InstallMap.lua"))()
end

local function countNamed(parent, name)
	local n = 0
	for _, c in ipairs(parent:GetChildren()) do if c.Name == name then n = n + 1 end end
	return n
end

describe("InstallMap", function()
	it("installs map + scripts, and re-running never duplicates", function()
		runInstaller()
		runInstaller()
		local RS = game:GetService("ReplicatedStorage")
		local SSS = game:GetService("ServerScriptService")
		local SPS = game:GetService("StarterPlayer").StarterPlayerScripts
		expect(countNamed(workspace, "Map")).toBe(1)
		expect(countNamed(RS, "MapLayout")).toBe(1)
		expect(countNamed(SSS, "TravelRules")).toBe(1)
		expect(countNamed(SSS, "TravelServer")).toBe(1)
		expect(countNamed(SPS, "TravelBoardClient")).toBe(1)
		expect(SSS.TravelServer.ClassName).toBe("Script")
		expect(SPS.TravelBoardClient.ClassName).toBe("LocalScript")
		expect(RS.MapLayout.ClassName).toBe("ModuleScript")
	end)
	it("installed sources match the files on disk", function()
		local f = assert(io.open("src/server/TravelServer.lua", "r")); local src = f:read("a"); f:close()
		expect(game:GetService("ServerScriptService").TravelServer.Source).toBe(src)
	end)
end)
