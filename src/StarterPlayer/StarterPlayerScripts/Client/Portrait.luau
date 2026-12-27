-- StarterPlayer.StarterPlayerScripts.Client.Portrait (ModuleScript)
-- A live close-up of a character's own avatar for cut-ins, plus 3D previews of any figure for menus.
local RunService = game:GetService("RunService")
local Rig = require(script.Parent.Rig)
local Alive = require(script.Parent.Alive)

local Portrait = {}

local function viewport(parent, props)
	local v = Instance.new("ViewportFrame")
	v.BackgroundTransparency = 1
	v.Ambient = Color3.fromRGB(190, 184, 220)
	v.LightColor = Color3.new(1, 1, 1)
	v.LightDirection = Vector3.new(-0.4, -0.8, 0.6)
	for k, val in pairs(props) do
		v[k] = val
	end
	local world = Instance.new("WorldModel")
	world.Parent = v
	local cam = Instance.new("Camera")
	cam.Parent = v
	v.CurrentCamera = cam
	v.Parent = parent
	return v, world, cam
end
Portrait.Viewport = viewport

-- Fills a viewport with a still copy of the character's face and shoulders.
function Portrait.Face(v, world, cam, char)
	world:ClearAllChildren()
	local head = char:FindFirstChild("Head")
	if not head then
		return false
	end
	local was = char.Archivable
	char.Archivable = true
	local ok, copy = pcall(function()
		return char:Clone()
	end)
	char.Archivable = was
	if not ok or not copy then
		return false
	end
	for _, d in ipairs(copy:GetDescendants()) do
		if d:IsA("LuaSourceContainer") or d:IsA("BillboardGui") or d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Light") or d:IsA("Sound") then
			d:Destroy()
		elseif d:IsA("BasePart") then
			d.Anchored = true
		end
	end
	copy.Parent = world
	local h = copy:FindFirstChild("Head")
	if not h then
		return false
	end
	local f = h.CFrame
	cam.FieldOfView = 30
	cam.CFrame = CFrame.lookAt((f * CFrame.new(0.5, 0.1, -3.4)).Position, (f * CFrame.new(0, 0.05, 0)).Position)
	return true
end

-- A mirror: a copy of the character in the viewport that does what the character does, weapon and all. Returns step(),
-- to be called every frame while it is seen; it makes a new copy by itself when something is put on or taken off.
local LOUD = { "LuaSourceContainer", "BillboardGui", "ParticleEmitter", "Trail", "Beam", "Light", "Sound", "Highlight", "JointInstance", "Constraint", "Animator", "ForceField" }
function Portrait.Mirror(world, char)
	local pairsOf, count, checked = {}, -1, 0
	local function parts(of)
		local list = {}
		for _, d in ipairs(of:GetDescendants()) do
			if d:IsA("BasePart") then
				table.insert(list, d)
			end
		end
		return list
	end
	local function copy(live)
		world:ClearAllChildren()
		table.clear(pairsOf)
		count = #live
		local was = char.Archivable
		char.Archivable = true
		local ok, twin = pcall(function()
			return char:Clone()
		end)
		char.Archivable = was
		if not ok or not twin then
			return
		end
		local own = parts(twin)
		for _, d in ipairs(twin:GetDescendants()) do
			for _, class in ipairs(LOUD) do
				if d:IsA(class) then
					d:Destroy()
					break
				end
			end
		end
		for i, p in ipairs(own) do
			p.Anchored = true
			if #own == #live then
				pairsOf[i] = { p, live[i] }
			end
		end
		local hum = twin:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		end
		twin.Parent = world
	end
	return function(turn)
		local base = char.Parent and char:FindFirstChild("HumanoidRootPart")
		if not base then
			return false
		end
		local now = os.clock()
		if now - checked > 0.4 then
			checked = now
			local live = parts(char)
			if #live ~= count then
				copy(live)
			end
		end
		local to = CFrame.Angles(0, turn or 0, 0) * base.CFrame:Inverse()
		for _, p in ipairs(pairsOf) do
			if p[1].Parent and p[2].Parent then
				p[1].CFrame = to * p[2].CFrame
			end
		end
		return true
	end
end

-- A slowly turning figure. Returns { set = fn(src, height, tint), kill = fn }.
function Portrait.Preview(parent, props)
	local v, world, cam = viewport(parent, props)
	local rig, place
	local yaw = 0.5
	cam.FieldOfView = 32
	local conn
	local api = { frame = v }
	function api.set(src, height, opts)
		opts = opts or {}
		if rig then
			rig:kill()
			rig = nil
		end
		if not src then
			return
		end
		height = height or 6
		rig = Rig.new(src, height, world)
		if opts.tint then
			rig:tint(opts.tint, opts.amount or 0.5, opts.mat)
		end
		if opts.dark then
			rig:tint(Color3.fromRGB(28, 20, 48), 0.94)
		end
		place = Rig.Loose(rig.model, rig.joints)
		rig:put(CFrame.Angles(0, yaw, 0))
		place()
		local size = rig.model:GetExtentsSize()
		local r = math.max(size.Y, size.X * 0.95, size.Z * 0.8) * 0.5
		local mid = rig.model:GetBoundingBox().Position
		local d = r / math.tan(math.rad(16)) * (opts.zoom or 1.12)
		cam.CFrame = CFrame.lookAt(Vector3.new(0, mid.Y + r * 0.22, -d), Vector3.new(0, mid.Y, 0))
	end
	conn = RunService.RenderStepped:Connect(function(dt)
		if not v.Parent then
			conn:Disconnect()
			return
		end
		if rig and v.Visible and not api.still then
			yaw += dt * 0.7
			if not rig.joints.Hand then
				Alive.Walk(rig, 0, 0, os.clock())
			end
			rig:put(CFrame.Angles(0, yaw, 0))
			place()
		end
	end)
	function api.kill()
		conn:Disconnect()
		if rig then
			rig:kill()
		end
		v:Destroy()
	end
	return api
end

return Portrait
