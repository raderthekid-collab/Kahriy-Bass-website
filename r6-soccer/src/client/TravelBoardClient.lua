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
