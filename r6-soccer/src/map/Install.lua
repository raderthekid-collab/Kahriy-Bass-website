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
--@@MODULE:src/shared/MapLayout.lua
end)()

local MapAssets = (function()
--@@MODULE:src/map/MapAssets.lua
end)()

local MapBuilder = (function()
--@@MODULE:src/map/MapBuilder.lua
end)()

local SOURCES = {
	MapLayout = --@@STRING:src/shared/MapLayout.lua
	,
	TravelRules = --@@STRING:src/server/TravelRules.lua
	,
	TravelServer = --@@STRING:src/server/TravelServer.lua
	,
	TravelBoardClient = --@@STRING:src/client/TravelBoardClient.lua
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
