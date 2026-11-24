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
