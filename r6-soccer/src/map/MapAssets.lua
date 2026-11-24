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
