-- ServerStorage.Tools.Models (ModuleScript)
-- Puts the sculpted meshes (made in Blender, listed in ModelData, ModelData2 and so on) together into figures and map pieces.
-- Model space: feet at y = 0, front is -Z. A joint is a tiny hidden part; the C0 of its weld (named "Joint") is what the
-- client animates. A finished figure has an anchored Root as PrimaryPart.
-- Map pieces (folder "Kit") and the smithy (folder "Smithy") are anchored; a mesh that can move carries the name of its movement and pivots at its joint.
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local MAT = Enum.Material
local LOOK = { solid = MAT.SmoothPlastic, glow = MAT.Neon, spirit = MAT.Neon, bone = MAT.Neon }

local Models = {}

local function v3(t)
	return Vector3.new(t[1], t[2], t[3])
end

local function plain(p)
	p.CanCollide, p.CanTouch, p.CanQuery, p.Massless, p.CastShadow = false, false, false, true, false
	return p
end

local function mesh(m)
	local p = plain(Instance.new("MeshPart"))
	p.MeshId = "rbxassetid://" .. m.id
	-- the size the mesh was drawn at: only plugins and place files may state it
	pcall(function()
		p.InitialSize = v3(m.s)
	end)
	p.Size = v3(m.s)
	p.CollisionFidelity, p.RenderFidelity = Enum.CollisionFidelity.Box, Enum.RenderFidelity.Automatic
	p.Material = LOOK[m.m]
	p.Color = m.c and Color3.new(m.c[1], m.c[2], m.c[3]) or Color3.new(1, 1, 1)
	p.Transparency = m.t
	p.Name = m.n
	return p
end

function Models.Make(def)
	local model = Instance.new("Model")
	model.Name = def.name
	local root = plain(Instance.new("Part"))
	root.Name, root.Size, root.Transparency, root.Anchored = "Root", Vector3.new(0.4, 0.4, 0.4), 1, true
	root.Parent = model
	model.PrimaryPart = root
	model:SetAttribute("Height", def.height)
	local at, part = { Root = Vector3.zero }, { Root = root }
	local kit = def.folder == "Kit" or def.folder == "Fx" or def.folder == "Smithy"
	for _, j in ipairs(def.joints) do
		at[j.n] = v3(j.p)
		if not kit then
			local p = plain(Instance.new("Part"))
			p.Name, p.Size, p.Transparency = j.n, Vector3.new(0.2, 0.2, 0.2), 1
			p.CFrame = CFrame.new(at[j.n])
			local w = Instance.new("Weld")
			w.Name = "Joint"
			w.Part0, w.Part1 = part[j.u], p
			w.C0 = CFrame.new(at[j.n] - at[j.u])
			w.Parent = p
			p.Parent = model
			part[j.n] = p
		end
	end
	for _, m in ipairs(def.meshes) do
		local p = mesh(m)
		p.CFrame = CFrame.new(v3(m.p))
		if kit then
			p.Anchored = true
			p.CastShadow = m.m == "solid"
			if m.j ~= "Body" then
				p.Name = m.j
				p.PivotOffset = CFrame.new(at[m.j] - v3(m.p))
			end
		else
			local w = Instance.new("Weld")
			w.Part0, w.Part1 = part[m.j], p
			w.C0 = CFrame.new(v3(m.p) - at[m.j])
			w.Parent = p
		end
		p.Parent = model
	end
	return model
end

function Models.Build()
	local n = 0
	local list = {}
	local k = 1
	local data = script.Parent:FindFirstChild("ModelData")
	while data do
		for _, def in ipairs(HttpService:JSONDecode(require(data))) do
			table.insert(list, def)
		end
		k += 1
		data = script.Parent:FindFirstChild("ModelData" .. k)
	end
	for _, def in ipairs(list) do
		local home
		if def.folder == "Kit" then
			home = ServerStorage:FindFirstChild("Kit") or Instance.new("Folder")
			home.Name, home.Parent = "Kit", ServerStorage
		else
			home = ReplicatedStorage.Assets:FindFirstChild(def.folder) or Instance.new("Folder")
			home.Name, home.Parent = def.folder, ReplicatedStorage.Assets
		end
		local old = home:FindFirstChild(def.name)
		if old then
			old:Destroy()
		end
		Models.Make(def).Parent = home
		n += 1
	end
	return n
end

return Models
