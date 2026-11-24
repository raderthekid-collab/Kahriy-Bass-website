-- Minimal fake of the Roblox API: enough to run the map builder/installer
-- outside Studio and inspect the instance tree it produces.

local opaqueMt = {}
local function opaque() return setmetatable({}, opaqueMt) end
opaqueMt.__index = function() return opaque() end
opaqueMt.__call = function() return opaque() end
for _, m in ipairs({"__add","__sub","__mul","__div","__unm"}) do opaqueMt[m] = function() return opaque() end end
opaqueMt.__tostring = function() return "<opaque>" end

local function valueType()
	return setmetatable({}, { __index = function() return function() return opaque() end end })
end

Vector3 = valueType(); CFrame = valueType(); Color3 = valueType(); UDim2 = valueType(); UDim = valueType()
NumberSequence = valueType(); ColorSequence = valueType(); NumberRange = valueType(); Vector2 = valueType()
ColorSequenceKeypoint = valueType(); NumberSequenceKeypoint = valueType(); Font = valueType()

local function enumNode(path)
	return setmetatable({}, {
		__index = function(_, k) return enumNode(path .. "." .. k) end,
		__tostring = function() return path end,
	})
end
Enum = enumNode("Enum")

local Instance_ = {}
local instMt = {}
instMt.__index = function(self, k)
	local method = Instance_[k]
	if method then return method end
	local props = rawget(self, "_props")
	if props[k] ~= nil then return props[k] end
	local child = self:FindFirstChild(k)
	if child then return child end
	return nil
end
instMt.__newindex = function(self, k, v)
	if k == "Parent" then
		local old = rawget(self, "_parent")
		if old then
			local kids = rawget(old, "_children")
			for i = #kids, 1, -1 do if kids[i] == self then table.remove(kids, i) end end
		end
		rawset(self, "_parent", v)
		if v then table.insert(rawget(v, "_children"), self) end
	else
		rawget(self, "_props")[k] = v
	end
end

local created = 0
Instance = {
	new = function(className, parent)
		created = created + 1
		local inst = setmetatable({ _props = { ClassName = className, Name = className }, _children = {}, _attrs = {} }, instMt)
		if parent then inst.Parent = parent end
		return inst
	end,
}
function fake_created_count() return created end

function Instance_:FindFirstChild(name, recursive)
	for _, c in ipairs(rawget(self, "_children")) do
		if c.Name == name then return c end
	end
	if recursive then
		for _, c in ipairs(rawget(self, "_children")) do
			local f = c:FindFirstChild(name, true)
			if f then return f end
		end
	end
	return nil
end
function Instance_:WaitForChild(name) return self:FindFirstChild(name) end
function Instance_:GetChildren()
	local out = {}
	for i, c in ipairs(rawget(self, "_children")) do out[i] = c end
	return out
end
function Instance_:GetDescendants()
	local out = {}
	local function walk(n) for _, c in ipairs(rawget(n, "_children")) do table.insert(out, c); walk(c) end end
	walk(self)
	return out
end
function Instance_:IsA(cls)
	local c = self.ClassName
	if c == cls then return true end
	local baseParts = { Part = true, WedgePart = true, TrussPart = true, SpawnLocation = true, MeshPart = true, CornerWedgePart = true }
	if cls == "BasePart" and baseParts[c] then return true end
	if cls == "LuaSourceContainer" and (c == "Script" or c == "LocalScript" or c == "ModuleScript") then return true end
	if cls == "Light" and (c == "PointLight" or c == "SpotLight" or c == "SurfaceLight") then return true end
	return false
end
function Instance_:Destroy() self.Parent = nil end
function Instance_:ClearAllChildren() for _, c in ipairs(self:GetChildren()) do c:Destroy() end end
function Instance_:SetAttribute(k, v) rawget(self, "_attrs")[k] = v end
function Instance_:GetAttribute(k) return rawget(self, "_attrs")[k] end
function Instance_:Clone()
	local copy = Instance.new(self.ClassName)
	for k, v in pairs(rawget(self, "_props")) do rawget(copy, "_props")[k] = v end
	for k, v in pairs(rawget(self, "_attrs")) do rawget(copy, "_attrs")[k] = v end
	for _, c in ipairs(self:GetChildren()) do c:Clone().Parent = copy end
	return copy
end
function Instance_:GetExtentsSize() return { Y = 10, X = 4, Z = 4 } end
function Instance_:ScaleTo() end
function Instance_:PivotTo() end
function Instance_:GetPivot() return opaque() end
function Instance_:GetFullName() return self.Name end

local services = {}
game = Instance.new("DataModel")
game.Name = "Game"
function game:GetService(name)
	if not services[name] then
		local s = Instance.new(name)
		s.Name = name
		s.Parent = game
		services[name] = s
	end
	return services[name]
end
workspace = game:GetService("Workspace")
local starterPlayer = game:GetService("StarterPlayer")
local sps = Instance.new("StarterPlayerScripts"); sps.Name = "StarterPlayerScripts"; sps.Parent = starterPlayer

-- Toolbox loads: tests set fake_toolbox_ok = true to simulate success.
fake_toolbox_ok = false
function game:GetObjects(url)
	if not fake_toolbox_ok then error("HTTP 403 (fake)") end
	local m = Instance.new("Model")
	local p = Instance.new("Part"); p.Parent = m
	local s = Instance.new("Script"); s.Name = "Virus"; s.Parent = m
	return { m }
end
function Instance_:GetBoundingBox() return opaque(), { X = 4, Y = 10, Z = 4 } end
