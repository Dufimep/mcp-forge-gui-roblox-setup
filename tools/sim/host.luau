-- Offline host (Lune): provides the parts of the Roblox API the game uses, then boots the simulator and runs one test file.
-- usage: lune run host <test file> [args]
local roblox = require("@lune/roblox")
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local serde = require("@lune/serde")
local process = require("@lune/process")
local ROOT = "/home/user/guardian-rising/"
local I = roblox.Instance
local V3, CF, V2, UD2 = roblox.Vector3, roblox.CFrame, roblox.Vector2, roblox.UDim2
local M = roblox.implementMethod
local entries = {} M("LocalizationTable", "SetEntries", function(o, list) for n, e in list do assert(type(e.Source) == "string" and type(e.Values) == "table", "entry " .. n) end entries[o] = list end) M("LocalizationTable", "GetEntries", function(o) return entries[o] or {} end) -- (tables of translations)
local function prop(c, n, get, set)
	roblox.implementProperty(c, n, get, set or function() end)
end
local realTypeof = typeof

local dm = I.new("DataModel")
local WS = dm:GetService("Workspace")
local function service(n)
	return dm:GetService(n)
end

-- side storage for things the reflection database cannot hold
local extra = {}
local function side(i)
	local id = i
	extra[id] = extra[id] or {}
	return extra[id]
end

-- scriptable properties the file format does not store
local function soft(class, name, default)
	local ty = realTypeof(default)
	prop(class, name, function(i)
		local v = side(i)[name]
		return v == nil and default or v
	end, function(i, v)
		if realTypeof(v) ~= ty then
			error(class .. "." .. name .. " expects " .. ty .. ", got " .. realTypeof(v), 2)
		end
		side(i)[name] = v
	end)
end
soft("BasePart", "LocalTransparencyModifier", 0)
soft("Lighting", "ClockTime", 14)
soft("TextLabel", "Font", roblox.Enum.Font.FredokaOne)
soft("TextButton", "Font", roblox.Enum.Font.FredokaOne)
soft("TextBox", "Font", roblox.Enum.Font.FredokaOne)

-- Destroy: parent nil for the whole branch, and re-parenting it afterwards is an error like in the engine
local gone = {}
M("Instance", "Destroy", function(i)
	local l = i:GetDescendants()
	i.Parent = nil
	gone[i] = true
	for _, d in l do
		d.Parent = nil
		gone[d] = true
	end
end)
M("Instance", "ClearAllChildren", function(i)
	for _, c in i:GetChildren() do
		c:Destroy()
	end
end)
prop("Instance", "ParentGuard", function() end, function(i, v)
	if gone[i] and v ~= nil then
		error("The Parent property of " .. i.Name .. " is locked (it was destroyed)", 2)
	end
end)

-- geometry -----------------------------------------------------------------------------------------------
local function pivotOf(m)
	if m:IsA("BasePart") then
		return m.CFrame * (m.PivotOffset or CF.new())
	end
	if m.PrimaryPart then
		return m.PrimaryPart.CFrame * (m.PrimaryPart.PivotOffset or CF.new())
	end
	local p = m:FindFirstChildWhichIsA("BasePart", true)
	return p and p.CFrame or CF.new()
end
M("PVInstance", "GetPivot", pivotOf)
M("PVInstance", "PivotTo", function(m, cf)
	local d = cf * pivotOf(m):Inverse()
	if m:IsA("BasePart") then
		m.CFrame = d * m.CFrame
	end
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then
			p.CFrame = d * p.CFrame
		end
	end
end)
local function bounds(m)
	local lo, hi = V3.new(1, 1, 1) * 1e9, V3.new(1, 1, 1) * -1e9
	local base = pivotOf(m)
	base = base - base.Position
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then
			local rel = base:Inverse() * p.CFrame
			local s = p.Size / 2
			local r, u, b = rel.RightVector * s.X, rel.UpVector * s.Y, rel.LookVector * s.Z
			local e = V3.new(math.abs(r.X) + math.abs(u.X) + math.abs(b.X), math.abs(r.Y) + math.abs(u.Y) + math.abs(b.Y), math.abs(r.Z) + math.abs(u.Z) + math.abs(b.Z))
			local c = rel.Position
			lo = V3.new(math.min(lo.X, c.X - e.X), math.min(lo.Y, c.Y - e.Y), math.min(lo.Z, c.Z - e.Z))
			hi = V3.new(math.max(hi.X, c.X + e.X), math.max(hi.Y, c.Y + e.Y), math.max(hi.Z, c.Z + e.Z))
		end
	end
	return base * CF.new((lo + hi) / 2), hi - lo
end
M("Model", "GetBoundingBox", bounds)
M("Model", "GetExtentsSize", function(m)
	local _, s = bounds(m)
	return s
end)
M("Model", "GetScale", function(m)
	return side(m).scale or 1
end)
M("Model", "ScaleTo", function(m, k)
	local f = k / (side(m).scale or 1)
	side(m).scale = k
	local o = pivotOf(m)
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then
			local rel = o:Inverse() * p.CFrame
			p.Size *= f
			p.CFrame = o * (CF.new(rel.Position * f) * (rel - rel.Position))
		elseif p:IsA("Attachment") then
			p.CFrame = CF.new(p.CFrame.Position * f) * (p.CFrame - p.CFrame.Position)
		elseif p:IsA("JointInstance") then
			p.C0 = CF.new(p.C0.Position * f) * (p.C0 - p.C0.Position)
			p.C1 = CF.new(p.C1.Position * f) * (p.C1 - p.C1.Position)
		end
	end
end)
prop("BasePart", "Position", function(p)
	return p.CFrame.Position
end, function(p, v)
	p.CFrame = p.CFrame - p.CFrame.Position + v
end)
prop("BasePart", "Orientation", function()
	return V3.zero
end)
prop("BasePart", "Rotation", function()
	return V3.zero
end)
prop("BasePart", "AssemblyLinearVelocity", function(p)
	return side(p).vel or V3.zero
end, function(p, v)
	assert(realTypeof(v) == "Vector3", "velocity must be a Vector3")
	side(p).vel = v
end)
prop("BasePart", "AssemblyAngularVelocity", function()
	return V3.zero
end)
prop("BasePart", "AssemblyMass", function()
	return 10
end)
local function worldOf(a)
	local p = a.Parent
	return p and p:IsA("BasePart") and p.CFrame or CF.new()
end
prop("Attachment", "WorldCFrame", function(a)
	return worldOf(a) * a.CFrame
end, function(a, cf)
	a.CFrame = worldOf(a):Inverse() * cf
end)
prop("Attachment", "WorldPosition", function(a)
	return (worldOf(a) * a.CFrame).Position
end, function(a, v)
	a.CFrame = worldOf(a):Inverse() * CF.new(v)
end)
prop("Attachment", "Position", function(a)
	return a.CFrame.Position
end, function(a, v)
	a.CFrame = a.CFrame - a.CFrame.Position + v
end)
prop("Attachment", "Orientation", function()
	return V3.zero
end)
-- the floor is y = 0 on every platform
-- with workspace attribute "TrueRay" a ray straight down meets what it would meet in the game: the fighters' bodies and
-- every part of the map that can be hit, unless the caller leaves them out
local grid, gridOf -- (another value of the attribute: look at the map again, islands come and go)
local function under(part, from, reach)
	local cf, size = part.CFrame, part.Size
	local o, d = cf:PointToObjectSpace(from), cf:VectorToObjectSpace(V3.new(0, -1, 0))
	local t0, t1 = -math.huge, math.huge
	local round = part.ClassName == "Part" and tostring(part.Shape):find("Cylinder")
	if round and math.abs(d.X) > 0.99 then
		if math.sqrt(o.Y * o.Y + o.Z * o.Z) > size.Y / 2 then
			return nil
		end
		t0, t1 = (size.X / 2 * -math.sign(d.X) - o.X) / d.X, (size.X / 2 * math.sign(d.X) - o.X) / d.X
	else
		for _, k in { "X", "Y", "Z" } do
			local h = size[k] / 2
			if math.abs(d[k]) < 1e-6 then
				if math.abs(o[k]) > h then
					return nil
				end
			else
				local a, b = (-h - o[k]) / d[k], (h - o[k]) / d[k]
				t0, t1 = math.max(t0, math.min(a, b)), math.min(t1, math.max(a, b))
			end
		end
	end
	return t0 <= t1 and t0 >= 0 and t0 <= reach and t0 or nil
end
local function solid(p)
	local ok, q = pcall(function() return p.CanQuery end)
	return p:IsA("BasePart") and not (ok and q == false)
end
local function trueRay(from, reach, params)
	if not grid or gridOf ~= WS:GetAttribute("TrueRay") then
		grid, gridOf = {}, WS:GetAttribute("TrueRay")
		for _, p in WS:FindFirstChild("Map"):GetDescendants() do
			if solid(p) then
				local r = p.Size.Magnitude / 2
				local c = p.CFrame.Position
				for x = (c.X - r) // 32, (c.X + r) // 32 do
					for z = (c.Z - r) // 32, (c.Z + r) // 32 do
						local key = x .. "," .. z
						grid[key] = grid[key] or {}
						table.insert(grid[key], p)
					end
				end
			end
		end
	end
	local best, at
	local function try(p)
		for _, no in params and params.FilterDescendantsInstances or {} do
			if p == no or p:IsDescendantOf(no) then
				return
			end
		end
		local t = under(p, from, reach)
		if t and (not best or t < best) then
			best, at = t, p
		end
	end
	for _, p in grid[from.X // 32 .. "," .. from.Z // 32] or {} do
		try(p)
	end
	for _, c in WS:GetChildren() do
		if c:FindFirstChild("HumanoidRootPart") then
			for _, p in c:GetDescendants() do
				if solid(p) then
					try(p)
				end
			end
		end
	end
	return best and { Position = from - V3.new(0, best, 0), Normal = V3.new(0, 1, 0), Instance = at, Material = roblox.Enum.Material.Grass, Distance = best }
end
local function ray(_, from, dir, params)
	if dir.Y < 0 and math.abs(dir.X) + math.abs(dir.Z) < 1e-3 and WS:GetAttribute("TrueRay") then
		return trueRay(from, -dir.Y, params)
	end
	if dir.Y < 0 and from.Y > 0 and from.Y + dir.Y <= 0 then
		local t = -from.Y / dir.Y
		local p = from + dir * t
		return { Position = p, Normal = V3.new(0, 1, 0), Instance = WS:FindFirstChildWhichIsA("BasePart", true), Material = roblox.Enum.Material.Grass, Distance = dir.Magnitude * t }
	end
	return nil
end
M("WorldRoot", "Raycast", ray)
M("WorldRoot", "BulkMoveTo", function(_, parts, cfs)
	for i, p in parts do
		p.CFrame = cfs[i]
	end
end)
M("Workspace", "GetServerTimeNow", function()
	return 1.79e9 + os.clock()
end)
for _, n in { "FillCylinder", "FillBall", "FillBlock", "SetMaterialColor", "Clear" } do
	M("Terrain", n, function() end)
end

-- camera, characters, GUI --------------------------------------------------------------------------------------
local cam = I.new("Camera")
cam.Parent = WS
prop("Workspace", "CurrentCamera", function()
	return cam
end)
prop("Workspace", "Terrain", function(w)
	return w:FindFirstChildOfClass("Terrain")
end)
I.new("Terrain").Parent = WS
local VX, VY = string.match(process.env.VP or "1280x720", "(%d+)x(%d+)")
local VP = V2.new(tonumber(VX), tonumber(VY))
local TRUE_VIEW = { on = false }
prop("Camera", "ViewportSize", function()
	return VP
end)
M("Camera", "ViewportPointToRay", function(c)
	return { Origin = c.CFrame.Position, Direction = c.CFrame.LookVector }
end)
M("Camera", "WorldToScreenPoint", function()
	return V3.new(640, 360, 10), true
end)
M("Camera", "WorldToViewportPoint", function(c, p)
	if TRUE_VIEW.on then -- for pictures: where the point really is on the screen
		local q, vp = c.CFrame:PointToObjectSpace(p), VP
		local k = vp.Y / 2 / math.tan(math.rad(c.FieldOfView or 70) / 2)
		return V3.new(vp.X / 2 + q.X / -q.Z * k, vp.Y / 2 - q.Y / -q.Z * k, -q.Z), q.Z < 0
	end
	return V3.new(640, 360, 10), true
end)
prop("Humanoid", "Health", function(h)
	return side(h).hp or 100
end, function(h, v)
	side(h).hp = math.clamp(v, 0, side(h).max or 100)
end)
prop("Humanoid", "MaxHealth", function(h)
	return side(h).max or 100
end, function(h, v)
	side(h).max = v
end)
prop("Humanoid", "MoveDirection", function()
	return V3.zero
end)
prop("Humanoid", "FloorMaterial", function()
	return roblox.Enum.Material.Grass
end)
prop("Motor6D", "Transform", function(m)
	return side(m).tr or CF.new()
end, function(m, v)
	assert(realTypeof(v) == "CFrame", "Transform must be a CFrame")
	side(m).tr = v
end)
-- where a piece really lies, for tests that set TRUE_VIEW.gui: x, y, w, h and the scale inside it (no automatic sizes)
local function place(g)
	if g:IsA("ScreenGui") or g.Name == "Root" then
		local u = g:FindFirstChildOfClass("UIScale")
		return 0, 0, VP.X, VP.Y, u and u.Scale or 1
	end
	local p = g.Parent
	if not p or not (p:IsA("GuiObject") or p:IsA("ScreenGui")) then
		return 100, 100, 200, 100, 1
	end
	local x, y, w, h, s = place(p)
	local function size(o)
		local u = o:FindFirstChildOfClass("UIScale")
		u = u and u.Scale or 1
		return (o.Size.X.Scale * w + o.Size.X.Offset * s) * u, (o.Size.Y.Scale * h + o.Size.Y.Offset * s) * u, u
	end
	local gw, gh, u = size(g)
	if p:IsA("ScrollingFrame") then
		x, y = x - p.CanvasPosition.X, y - p.CanvasPosition.Y
	end
	local list, grid = p:FindFirstChildOfClass("UIListLayout"), p:FindFirstChildOfClass("UIGridLayout")
	if not list and not grid then
		return x + g.Position.X.Scale * w + g.Position.X.Offset * s - g.AnchorPoint.X * gw, y + g.Position.Y.Scale * h + g.Position.Y.Offset * s - g.AnchorPoint.Y * gh, gw, gh, s * u
	end
	local all = {}
	for i, c in ipairs(p:GetChildren()) do
		if c:IsA("GuiObject") and c.Visible then
			table.insert(all, { c, c.LayoutOrder, i })
		end
	end
	table.sort(all, function(a, b)
		return a[2] < b[2] or a[2] == b[2] and a[3] < b[3]
	end)
	if grid then
		local cw, ch, px, py = grid.CellSize.X.Offset * s, grid.CellSize.Y.Offset * s, grid.CellPadding.X.Offset * s, grid.CellPadding.Y.Offset * s
		local across = math.max(1, math.floor((w + px + 0.01) / (cw + px)))
		for i, c in ipairs(all) do
			if c[1] == g then
				return x + (i - 1) % across * (cw + px), y + (i - 1) // across * (ch + py), cw, ch, s * u
			end
		end
	end
	local down = list.FillDirection == roblox.Enum.FillDirection.Vertical
	local at = 0
	for _, c in ipairs(all) do
		if c[1] == g then
			break
		end
		local a, b = size(c[1])
		at += (down and b or a) + list.Padding.Offset * s
	end
	return x + (down and 0 or at), y + (down and at or 0), gw, gh, s * u
end
prop("GuiObject", "AbsoluteSize", function(g)
	if TRUE_VIEW.gui and g.Name ~= "Root" then
		local _, _, w, h = place(g)
		return V2.new(w, h)
	end
	return side(g).absSize or (g.Name == "Root" and VP) or V2.new(200, 100)
end)
prop("GuiObject", "AbsolutePosition", function(g)
	if TRUE_VIEW.gui then
		local x, y = place(g)
		return V2.new(x, y)
	end
	return side(g).absPos or (g.Name == "Root" and V2.new(0, 0)) or V2.new(100, 100)
end)
prop("ScreenGui", "AbsolutePosition", function()
	return V2.new(0, 0)
end)
prop("ScreenGui", "AbsoluteSize", function()
	return VP
end)
prop("UIListLayout", "AbsoluteContentSize", function()
	return V2.new(200, 100)
end)
prop("TextLabel", "TextBounds", function()
	return V2.new(100, 20)
end)
M("ParticleEmitter", "Emit", function(e, n)
	assert(type(n) == "number" or n == nil, "Emit takes a number")
	local hook = side(WS).onEmit
	if hook then
		hook(e, n)
	end
end)
M("ReplicatedFirst", "RemoveDefaultLoadingScreen", function() end)
M("ContentProvider", "PreloadAsync", function() end)
prop("ImageLabel", "IsLoaded", function() return true end)
M("Trail", "Clear", function() end)
M("ParticleEmitter", "Clear", function() end)
-- sounds keep time on the simulator's clock: enough to check what would be heard and when
local snd = { clock = function() return 0 end, length = function(i) -- the own file is there, except for the two tests that bring it in themselves
	if i and not string.find(process.args[1], "^sound") then
		return string.find(i.SoundId, "98741079359483") and 388.39 or string.find(i.SoundId, "77408451737265") and 109.62 or string.find(i.SoundId, "116257763989236") and 3.75 or 240
	end
	return i and string.find(i.SoundId, "116257763989236") and 3.75 or 240
end, log = {} }
local function sndPos(i)
	local s = side(i)
	if not s.playing then
		return s.set or 0
	end
	return s.base + (snd.clock() - s.at) * i.PlaybackSpeed
end
M("Sound", "Play", function(i)
	local s = side(i)
	s.base, s.at, s.playing = s.set or 0, snd.clock(), true
	if snd.loading and snd.clock() < snd.loading then
		s.base = 0
	end
	if #snd.log < 5000 then
		table.insert(snd.log, { i = i, id = i.SoundId, at = snd.clock(), from = s.base, speed = i.PlaybackSpeed, volume = i.Volume })
	end
end)
M("Sound", "Stop", function(i)
	side(i).playing = false
end)
prop("Sound", "IsPlaying", function(i)
	return side(i).playing == true and (i.Looped or sndPos(i) < snd.length(i))
end)
prop("Sound", "TimePosition", sndPos, function(i, v)
	local s = side(i)
	s.set, s.base, s.at = v, v, snd.clock()
end)
prop("Sound", "TimeLength", function(i)
	return snd.loading and snd.clock() < snd.loading and 0 or snd.length(i)
end)
local EVENTS = { GuiButton = { "Activated", "MouseButton1Down", "MouseButton1Up", "MouseButton1Click" }, GuiObject = { "InputBegan", "InputEnded", "MouseEnter", "MouseLeave" }, Humanoid = { "Died" }, TextBox = { "FocusLost" } }
for c, l in EVENTS do
	for _, n in l do
		prop(c, n, function()
			return true
		end)
	end
end
local deadSignal = { Connect = function()
	return { Disconnect = function() end, Connected = true }
end, Wait = function()
	error("waiting on a property signal is not simulated")
end }
for _, n in { "ChildAdded", "ChildRemoved" } do
	prop("Instance", n, function()
		return deadSignal
	end)
end
M("Instance", "GetPropertyChangedSignal", function(i, n)
	local _ = i[n]
	return deadSignal
end)
M("Instance", "GetAttributeChangedSignal", function()
	return deadSignal
end)
M("Instance", "WaitForChild", function(i, n)
	local c = i:FindFirstChild(n)
	if not c then
		error("WaitForChild: " .. n .. " never appears in " .. i:GetFullName())
	end
	return c
end)
M("HttpService", "JSONEncode", function(_, t)
	return serde.encode("json", t)
end)
M("HttpService", "JSONDecode", function(_, s)
	return serde.decode("json", s)
end)

local E = roblox.Enum
local STYLE = { Linear = function(x)
	return x
end, Quad = function(x)
	return x * x
end, Back = function(x)
	return x * x * (2.7 * x - 1.7)
end }
M("TweenService", "GetValue", function(_, a, style, dir)
	local f = STYLE[style.Name] or function(x)
		return x * x
	end
	if dir.Name == "In" then
		return f(a)
	elseif dir.Name == "Out" then
		return 1 - f(1 - a)
	end
	return a < 0.5 and f(a * 2) / 2 or 1 - f(2 - a * 2) / 2
end)

-- globals ---------------------------------------------------------------------------------------------------------
local Random = {}
function Random.new(seed)
	local s = (seed or 12345) % 2147483647
	if s <= 0 then
		s += 2147483646
	end
	local r = {}
	local function nxt()
		s = s * 48271 % 2147483647
		return (s - 1) / 2147483646
	end
	for _ = 1, 3 do
		nxt()
	end
	function r:NextNumber(a, b)
		return a and a + (b - a) * nxt() or nxt()
	end
	function r:NextInteger(a, b)
		return math.floor(a + (b - a + 1) * nxt() * 0.999999)
	end
	function r:NextUnitVector()
		return V3.new(nxt() - 0.5, nxt() - 0.5, nxt() - 0.5).Unit
	end
	return r
end
local env = {
	game = dm, workspace = WS, Instance = I, Random = Random, Enum = E, print = print, warn = warn, os = os, task = { wait = function() return 0 end, spawn = function(f, ...) return f(...) end },
	RaycastParams = { new = function()
		return {}
	end },
	OverlapParams = { new = function()
		return {}
	end },
	TweenInfo = { new = function(t, st, d, rep, rev, del)
		assert(t == nil or type(t) == "number", "TweenInfo time")
		return { Time = t or 1, EasingStyle = st or E.EasingStyle.Quad, EasingDirection = d or E.EasingDirection.Out, RepeatCount = rep or 0, Reverses = rev or false, DelayTime = del or 0 }
	end },
}
for _, k in { "Axes", "BrickColor", "CFrame", "Color3", "ColorSequence", "ColorSequenceKeypoint", "Faces", "Font", "NumberRange", "NumberSequence", "NumberSequenceKeypoint", "PhysicalProperties", "Ray", "Rect", "Region3", "UDim", "UDim2", "Vector2", "Vector3" } do
	env[k] = (roblox :: any)[k]
end
local cache = {}
function env.require(inst)
	if realTypeof(inst) ~= "Instance" then
		error("require needs a ModuleScript, got " .. realTypeof(inst), 2)
	end
	local key = inst:GetFullName()
	if cache[key] == nil then
		cache[key] = false
		local e = table.clone(env)
		e.script = inst
		local code = side(inst).src or inst.Source
		local f = luau.load(code, { debugName = "@" .. inst.Name, environment = e, injectGlobals = true })
		cache[key] = f()
	elseif cache[key] == false then
		error("circular require of " .. key, 2)
	end
	return cache[key]
end

-- source tree ----------------------------------------------------------------------------------------------------------
local function folder(parent, name, class)
	local f = parent:FindFirstChild(name)
	if not f then
		f = I.new(class or "Folder")
		f.Name = name
		f.Parent = parent
	end
	return f
end
local SS, RS, L = service("ServerStorage"), service("ReplicatedStorage"), service("Lighting")
local function module(parent, name, src)
	local m = I.new("ModuleScript")
	m.Name = name
	m.Source = src
	m.Parent = parent
	return m
end
for _, n in { "Live", "ClientFx", "Map" } do
	folder(WS, n)
end
local A = folder(RS, "Assets")
for _, n in { "Guardians", "GuardianStages", "Beasts", "Summons", "Enemies", "Ult", "Scrolls", "Sounds", "Vfx" } do
	folder(A, n)
end
folder(folder(RS, "Remotes"), "x")
for _, c in { "Atmosphere", "BloomEffect", "Sky" } do
	folder(L, c, c)
end
folder(L, "Grade", "ColorCorrectionEffect")
local shared = folder(RS, "Shared")
for _, f in fs.readDir(ROOT .. "src/ReplicatedStorage/Shared") do
	module(shared, f:gsub("%.luau$", ""), fs.readFile(ROOT .. "src/ReplicatedStorage/Shared/" .. f))
end
local T = folder(SS, "Tools")
for _, f in fs.readDir(ROOT .. "src/ServerStorage/Tools") do
	module(T, f:gsub("%.luau$", ""), fs.readFile(ROOT .. "src/ServerStorage/Tools/" .. f))
end
env.require(T.Models).Build()
env.require(T.MapBuilder).Build()

-- place mode: "host @place out.rbxl" writes the finished place instead of running a test
if process.args[1] == "@place" then
	local e = table.clone(env)
	e.roblox, e.fs, e.serde, e.service, e.folder, e.side, e.OUT, e.ROOT = roblox, fs, serde, service, folder, side, process.args[2], ROOT
	luau.load(fs.readFile(ROOT .. "tools/place.luau"), { debugName = "@place", environment = e, injectGlobals = true })()
	return
end

local run = folder(SS, "SimRun")
module(run, "Sim", fs.readFile(ROOT .. "tools/sim/Sim.luau"))
local patched = serde.decode("json", fs.readFile(process.env.PATCHED or "/tmp/claude-0/s/451803826324/scratchpad/patched.json"))
for _, it in patched do
	local p = run
	for i = 1, #it[1] - 1 do
		p = folder(p, it[1][i])
	end
	module(p, it[1][#it[1]], it[2])
end
env.SimArgs = process.args
env.Host = { load = function(n)
	return luau.load(fs.readFile(ROOT .. "tools/sim/tests/" .. n .. ".luau"), { debugName = "@" .. n, environment = env, injectGlobals = true })()
end, snd = snd, side = side, write = function(name, v) fs.writeFile(name, serde.encode("json", v)) end, VP = VP, view = TRUE_VIEW }
local chunk = fs.readFile(ROOT .. "tools/sim/boot.luau") .. "\n" .. fs.readFile(ROOT .. "tools/sim/tests/lib.luau") .. "\n" .. fs.readFile(ROOT .. "tools/sim/tests/" .. process.args[1] .. ".luau")
local f = luau.load(chunk, { debugName = "@test", environment = env, injectGlobals = true })
f()
