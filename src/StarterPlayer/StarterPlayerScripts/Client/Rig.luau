-- StarterPlayer.StarterPlayerScripts.Client.Rig (ModuleScript)
-- Handles for the sculpted figures in ReplicatedStorage.Assets (and for single imported meshes):
-- move, scale, fade, tint and pose them. Alive lays breath, swing and follow-through over every pose. A figure is one anchored Root with everything welded to it,
-- so moving it costs one CFrame however many parts it has.
local Rig = {}
Rig.__index = Rig
local folder = workspace:WaitForChild("ClientFx")
local rad = math.rad
local Alive = require(script.Parent.Alive)
local Cloth = require(script.Parent.Cloth)

local function wrap(mesh)
	-- an imported MeshPart becomes a model with the same Root convention (base at y = 0, front -Z)
	local m = Instance.new("Model")
	m.Name = mesh.Name
	local root = Instance.new("Part")
	root.Name, root.Size, root.Transparency, root.Anchored = "Root", Vector3.new(0.4, 0.4, 0.4), 1, true
	root.CanCollide, root.CanQuery, root.CanTouch = false, false, false
	root.CFrame = CFrame.new()
	root.Parent = m
	mesh.Anchored, mesh.CanCollide, mesh.CanQuery, mesh.CanTouch, mesh.Massless = false, false, false, false, true
	mesh.CFrame = CFrame.new(0, mesh.Size.Y / 2, 0) * mesh.PivotOffset.Rotation:Inverse()
	local w = Instance.new("Weld")
	w.Part0, w.Part1, w.C0 = root, mesh, mesh.CFrame
	w.Parent = mesh
	mesh.Parent = m
	m.PrimaryPart = root
	m:SetAttribute("Height", mesh.Size.Y)
	return m
end

-- height: how tall it should stand. Returns a handle.
function Rig.new(src, height, parent)
	local m = src:Clone()
	if m:IsA("BasePart") then
		m = wrap(m)
	end
	local natural = m:GetAttribute("Height") or m:GetExtentsSize().Y
	local self = setmetatable({ model = m, root = m.PrimaryPart, joints = {}, parts = {}, height = height, natural = natural, k = 1, fade = 0 }, Rig)
	m:ScaleTo(height / natural)
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") then
			-- at giant size a pale glowing part is a white hole in the picture: give it back its colour
			if height >= 12 and d.Material == Enum.Material.Neon then
				local hue, sat, val = d.Color:ToHSV()
				d.Color = Color3.fromHSV(hue, sat < 0.04 and sat or math.min(1, sat * 1.6 + 0.15), val * 0.78)
			end
			if d ~= self.root and d.Transparency < 1 then
				table.insert(self.parts, { p = d, t = d.Transparency, c = d.Color, m = d.Material, spirit = d.Name == "Spirit" })
			end
			local w = d:FindFirstChild("Joint")
			if w then
				self.joints[d.Name] = { w = w, c0 = w.C0, x = 0, y = 0, z = 0 }
			end
		end
	end
	-- which parts hang from an arm: they may show themselves while the body stays a ghost
	local up = {}
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("Weld") and d.Part1 then
			up[d.Part1] = d.Part0
		end
	end
	for _, it in ipairs(self.parts) do
		local p, n = it.p, 0
		while p and n < 12 do
			if string.sub(p.Name, 1, 3) == "Arm" and self.joints[p.Name] then
				it.limb = true
				break
			end
			p, n = up[p], n + 1
		end
	end
	Alive.Attach(self)
	self.soft.view = parent ~= nil and parent:IsA("WorldModel")
	Cloth.Attach(self)
	self.root.CFrame = CFrame.new(0, -4000, 0)
	m.Parent = parent or folder
	return self
end

-- A figure that already stands in the map, posed where it is.
function Rig.adopt(m)
	local self = setmetatable({ model = m, root = m.PrimaryPart, joints = {}, parts = {}, height = (m:GetAttribute("Height") or 8) * m:GetScale(), natural = m:GetAttribute("Height") or 8, k = 1, fade = 0 }, Rig)
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("Weld") and d.Name == "Joint" then
			self.joints[d.Part1.Name] = { w = d, c0 = d.C0, x = 0, y = 0, z = 0 }
		end
	end
	Alive.Attach(self)
	return self
end

function Rig:put(cf)
	self.cf = cf
	if self.bend then
		cf *= self.bend -- a somersault, a sinking knee: the place stays, the body goes
	end
	self.root.CFrame = cf
	Alive.Step(self, self.cf)
	if self.cloth then
		Cloth.Step(self.cloth, os.clock())
	end
end

local function set(self, name, x, y, z)
	local j = self.joints[name]
	if j then
		j.x, j.y, j.z = x or 0, y or 0, z or 0
		j.ux, j.uy, j.uz, j.at = j.ox, j.oy, j.oz, os.clock()
		j.w.C0 = j.c0 * CFrame.fromEulerAnglesYXZ(rad(j.x + j.ox), rad(j.y + j.oy), rad(j.z + j.oz))
	end
end

-- Rotates a joint (degrees, on top of how it was built). While rig.blend is set the joint swings there on its spring
-- instead of jumping: the way into and out of an attack.
function Rig:turn(name, x, y, z)
	if self.blend then
		return self:ease(name, x or 0, y or 0, z or 0, self.blend)
	end
	set(self, name, x, y, z)
end

-- Pulls a joint towards an angle on a spring: it swings a little past and settles.
-- a: how much of the way it would go in one frame (1 = at once), dt: the frame, z: how soon it settles (1 = no swing).
function Rig:ease(name, x, y, z, a, dt, zeta)
	local j = self.joints[name]
	if not j then
		return
	end
	if a >= 0.98 then
		j.vx, j.vy, j.vz = 0, 0, 0
		return set(self, name, x, y, z)
	end
	dt = dt or 1 / 60
	local key = a * 4096 + dt + (zeta or 0)
	local m = self.springs
	if not m or m.key ~= key then
		-- the same pace as the plain ease, but with weight behind it
		m = { Alive.Spring(math.max(1, -math.log(1 - a) / dt * 1.3), zeta or 0.6, dt) }
		m.key = key
		self.springs = m
	end
	local p1, p2, p3, p4 = m[1], m[2], m[3], m[4]
	local vx, vy, vz = j.vx or 0, j.vy or 0, j.vz or 0
	local dx, dy, dz = j.x - x, j.y - y, j.z - z
	j.vx, j.vy, j.vz = dx * p3 + vx * p4, dy * p3 + vy * p4, dz * p3 + vz * p4
	set(self, name, x + dx * p1 + vx * p2, y + dy * p1 + vy * p2, z + dz * p1 + vz * p2)
end

function Rig:scale(k)
	k = math.max(0.02, k)
	if math.abs(k - self.k) < 0.015 * self.k then
		return
	end
	self.k = k
	for _, j in pairs(self.joints) do
		j.w.C0 = j.c0
	end
	self.model:ScaleTo(self.height / self.natural * k)
	for _, j in pairs(self.joints) do
		j.c0 = j.w.C0
		j.w.C0 = j.c0 * CFrame.fromEulerAnglesYXZ(rad(j.x + j.ox), rad(j.y + j.oy), rad(j.z + j.oz))
	end
end

-- 0 = as built, 1 = gone. limbs: another value for the arms and what they hold
local function same(a, b)
	return a == b or math.abs(a - b) < 0.012 and not (a == 0 or a == 1)
end
-- What is nearly there is there. A part that lets even one hundredth through is drawn like glass: nothing in it hides what is
-- behind it (the hair at the back of a head is painted over its face), and it costs several times as much.
local function whole(t)
	return t < 0.025 and 0 or t > 0.985 and 1 or t
end
Rig.Whole = whole
function Rig:alpha(t, limbs)
	t = whole(t)
	limbs = limbs and whole(limbs) or t
	local body, arms = not same(t, self.fade), not same(limbs, self.limbs or self.fade)
	if not body and not arms then
		return
	end
	self.fade, self.limbs = body and t or self.fade, arms and limbs or self.limbs or self.fade
	for _, it in ipairs(self.parts) do
		local k = it.limb and self.limbs or self.fade
		it.p.Transparency = it.t + (1 - it.t) * k
	end
end

-- Pulls every colour towards one colour; mat also swaps the material (spectral look).
-- limbs: another amount for the arms and what they hold.
function Rig:tint(color, amount, mat, limbs)
	for _, it in ipairs(self.parts) do
		it.p.Color = it.c:Lerp(color, it.limb and limbs or amount)
		if mat then
			it.p.Material = mat
		end
	end
end

function Rig:glow(outline, fill, outlineT, fillT)
	local h = self.hl
	if not h then
		h = Instance.new("Highlight")
		h.DepthMode = Enum.HighlightDepthMode.Occluded
		h.Adornee = self.model
		h.Parent = self.model
		self.hl = h
	end
	h.OutlineColor, h.FillColor = outline, fill or outline
	h.OutlineTransparency, h.FillTransparency = outlineT or 0.1, fillT or 0.8
	h.Enabled = true
	return h
end

-- World CFrame of a joint (where the hand or the mouth is).
function Rig:at(name)
	local j = self.joints[name]
	if not j then
		return self.root.CFrame * CFrame.new(0, self.height * self.k * 0.6, 0)
	end
	-- walked down from the root, so it is right in the same frame the pose changed
	local cf, n = CFrame.new(), 0
	while j and n < 12 do
		cf = j.w.C0 * j.w.C1:Inverse() * cf
		if j.w.Part0 == self.root then
			return self.root.CFrame * cf
		end
		j, n = self.joints[j.w.Part0.Name], n + 1
	end
	return self.joints[name].w.Part1.CFrame
end

-- For viewports, where welds are not worked out on every engine: takes the welds of a model apart and returns a
-- function that puts every part where its weld had it. joints: a rig's own, which keep turning as before.
function Rig.Loose(model, joints)
	local by, list = {}, {}
	for _, w in ipairs(model:GetDescendants()) do
		if w:IsA("Weld") and w.Part0 and w.Part1 then
			local e = { C0 = w.C0, C1 = w.C1, Part0 = w.Part0, Part1 = w.Part1, back = w.C1:Inverse() }
			by[w.Part1] = e
			for _, j in pairs(joints or {}) do
				if j.w == w then
					j.w = e
				end
			end
		end
	end
	-- parents before children
	local function add(e)
		if not e.listed then
			e.listed = true
			if by[e.Part0] then
				add(by[e.Part0])
			end
			table.insert(list, e)
		end
	end
	for _, e in pairs(by) do
		add(e)
	end
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("Weld") then
			d:Destroy()
		elseif d:IsA("BasePart") then
			d.Anchored = true
		end
	end
	return function()
		for _, e in ipairs(list) do
			local up = by[e.Part0]
			e.cf = (up and up.cf or e.Part0.CFrame) * e.C0 * e.back
			e.Part1.CFrame = e.cf
		end
	end
end

-- A blow shakes it.
function Rig:jolt(power)
	Alive.Jolt(self, power)
end

function Rig:kill()
	self.dead = true
	self.model:Destroy()
end

-- Finds a figure by folder and name; a plain glowing block stands in for a missing one.
function Rig.find(group, name, height, parent)
	local A = game:GetService("ReplicatedStorage").Assets
	local f = A:FindFirstChild(group)
	local src = f and f:FindFirstChild(name)
	if not src then
		src = Instance.new("Part")
		src.Material = Enum.Material.Neon
		src.Size = Vector3.new(4, 8, 4)
	end
	return Rig.new(src, height, parent)
end

return Rig
