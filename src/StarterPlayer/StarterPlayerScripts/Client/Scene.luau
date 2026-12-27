-- StarterPlayer.StarterPlayerScripts.Client.Scene (ModuleScript)
-- What lies far away is taken out of the picture, so what is near may look better: the trees, lamps and gates of
-- distant islands and arenas leave the world until you come close; beyond that the islands themselves go. The rest is weather:
-- shooting stars, far lightning, gusts and sparks. Never more than a handful of parts, all of them reused.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Tutorial = require(ReplicatedStorage.Shared.Tutorial)
local Icons = require(ReplicatedStorage.Shared.Icons)
local State = require(script.Parent.State)
local Sound = require(script.Parent.Sound)
local V = Icons.Vfx
local rgb = Color3.fromRGB

local Scene = { groups = {} }
local me = Players.LocalPlayer
-- how far islands keep their dressing: { show, hide } in studs, by State.lite
local REACH = { [0] = { 900, 980 }, { 470, 540 }, { 330, 400 } }
local ARENA = { 420, 520 } -- arenas stand alone in the sky; nothing of them is worth drawing from afar

-- Grass and flowers are only there where the device keeps up (State.lite below 2).
local turf, bare = {}, false
-- Only what has no part in where you can stand: models and meshes. Plain parts (floors, walls, pads) stay.
local function group(folder, at, arena)
	if not folder then
		return
	end
	local box = Instance.new("Folder")
	box.Name = "Dressing"
	local grass = Instance.new("Folder")
	grass.Name = "Meadow"
	local n = 0
	for _, c in ipairs(folder:GetChildren()) do
		if c:IsA("Model") or c:IsA("MeshPart") then
			c.Parent = (c.Name == "meadow" or c.Name == "blooms") and grass or box
			n += 1
		end
	end
	if n > 0 then
		if #grass:GetChildren() > 0 then
			grass.Parent = box
			table.insert(turf, { f = grass, home = box })
		end
		box.Parent = folder
		table.insert(Scene.groups, { box = box, home = folder, at = at, arena = arena, on = true })
	else
		box:Destroy()
	end
end

-- Whole islands and cloud banks a long way up or down the road: forty-five are too many for a phone, and nobody can see
-- them. Whatever you are about to stand on is back at once, not one a frame.
local AFAR = { [0] = 1250, 850, 640 }
local whole, wholeAt, wholeLite = {}, nil, nil
local function entire(it, z)
	if it then
		table.insert(whole, { it = it, home = it.Parent, z = z, on = true })
	end
end
Scene.whole = whole
local function cullWhole(pos)
	local here, lite = math.floor(math.min(pos.Z, -80) / 84), State.lite or 0 -- in the hub only the start of the road is in sight
	if here == wholeAt and lite == wholeLite then
		return
	end
	wholeAt, wholeLite = here, lite
	local reach, back = AFAR[lite] or AFAR[2], false
	for _, w in ipairs(whole) do
		local on = math.abs(w.z - here * 84) <= reach
		if on ~= w.on then
			w.on, back = on, back or on
			w.it.Parent = on and w.home or nil
		end
	end
	if back then
		State.Emit("Islands")
	end
end

-- One group changes hands a frame, the nearest first, so nothing stutters.
function Scene.Cull(pos)
	cullWhole(pos)
	if bare ~= ((State.lite or 0) >= 2) then
		bare = not bare
		for _, t in ipairs(turf) do
			t.f.Parent = not bare and t.home or nil
		end
	end
	local reach = REACH[State.lite or 0] or REACH[2]
	local best, near
	for _, g in ipairs(Scene.groups) do
		local d = (g.at - pos).Magnitude
		local r = g.arena and ARENA or reach
		local want = d < (g.on and r[2] or r[1])
		if want ~= g.on and (not near or d < near) then
			best, near = g, d
		end
	end
	if best then
		best.on = not best.on
		best.box.Parent = best.on and best.home or nil
	end
	return best
end

-- Lamps: a phone pays for every light in the world, so only the ones nearest to you burn. Judged four times a second.
local LAMPS = { [0] = { 40, 260 }, { 10, 130 }, { 5, 90 } } -- how many, how far, by State.lite
local lamps, lampAt = {}, 0
local function byDistance(a, b)
	return a.d < b.d
end
function Scene.Lamps(pos, now)
	if now < lampAt then
		return
	end
	lampAt = now + 0.25
	local most = LAMPS[State.lite or 0] or LAMPS[2]
	for _, l in ipairs(lamps) do
		l.d = (l.at - pos).Magnitude - (l.on and 6 or 0) -- a little loyalty, so two at the same distance don't take turns
	end
	table.sort(lamps, byDistance)
	for i, l in ipairs(lamps) do
		local on = i <= most[1] and l.d < most[2]
		if on ~= l.on then
			l.on, l.light.Enabled = on, on
		end
	end
end

-- Weather -----------------------------------------------------------------------------------------------------------
local rng = Random.new()
local far, face
local function glare()
	far = Instance.new("Part")
	far.Name = "FarLight"
	far.Anchored, far.CanCollide, far.CanQuery, far.CanTouch, far.CastShadow, far.Transparency = true, false, false, false, false, 1
	far.Size = Vector3.new(1, 1, 1)
	local g = Instance.new("BillboardGui")
	g.LightInfluence, g.Brightness, g.Enabled = 0, 2, false
	g.Size = UDim2.fromScale(60, 140)
	face = Instance.new("ImageLabel")
	face.BackgroundTransparency, face.Size = 1, UDim2.fromScale(1, 1)
	face.Parent = g
	g.Parent = far
	far.Parent = workspace.ClientFx
end
local show -- { t, len, from, to, fade }
local function star(eye, look)
	local flat = Vector3.new(look.X, 0, look.Z)
	flat = flat.Magnitude > 0.1 and flat.Unit or Vector3.zAxis
	local side = flat:Cross(Vector3.yAxis)
	local from = eye + flat * 420 + side * rng:NextNumber(-260, 260) + Vector3.new(0, rng:NextNumber(170, 260), 0)
	local way = side * (rng:NextNumber() < 0.5 and -1 or 1) * rng:NextNumber(150, 230) - Vector3.new(0, rng:NextNumber(60, 110), 0)
	far.BillboardGui.Size = UDim2.fromScale(90, 9)
	face.Image, face.ImageColor3 = V.streak, rgb(226, 220, 255)
	face.Rotation = math.deg(math.atan2(-way.Y, way:Dot(side))) -- along its way as the player sees it
	show = { t = 0, len = 0.75, from = from, to = from + way }
end
local function strike(eye, look)
	local flat = Vector3.new(look.X, 0, look.Z)
	flat = flat.Magnitude > 0.1 and flat.Unit or Vector3.zAxis
	local side = flat:Cross(Vector3.yAxis)
	local at = eye + flat * 460 + side * rng:NextNumber(-300, 300) + Vector3.new(0, 90, 0)
	far.BillboardGui.Size = UDim2.fromScale(rng:NextNumber(60, 100), 230)
	face.Image, face.ImageColor3, face.Rotation = V.bolt, rgb(196, 220, 255), rng:NextNumber(-8, 8)
	show = { t = 0, len = 0.42, from = at, to = at, blink = true }
	task.delay(0.9, Sound.Play, "zap", 0.45, 0.16)
end
local EVENTS = { moon = { star, 3, 8 }, celestial = { star, 8, 16 }, storm = { strike, 5, 12 }, frost = { star, 9, 20 }, blood = { strike, 9, 18 }, prism = { star, 5, 11 }, grave = { strike, 12, 26 }, astral = { star, 1.5, 4 }, void = { strike, 4, 10 } }
local wait = 4

function Scene.Weather(dt, cam)
	if show then
		show.t += dt
		local u = show.t / show.len
		if u >= 1 then
			show, far.BillboardGui.Enabled = nil, false
		else
			far.CFrame = CFrame.new(show.from:Lerp(show.to, u))
			far.BillboardGui.Enabled = true
			face.ImageTransparency = show.blink and ((u < 0.18 or u > 0.32 and u < 0.5) and 0.05 or 0.35 + u * 0.65) or 1 - math.sin(u * math.pi) * 0.9
		end
		return
	end
	wait -= dt
	local e = State.look and EVENTS[State.look.name]
	if wait > 0 or not e then
		return
	end
	wait = rng:NextNumber(e[2], e[3]) * ((State.lite or 0) >= 2 and 3 or 1)
	if not State.casting and not State.showing then
		e[1](cam.Position, cam.LookVector)
	end
end

function Scene.Start()
	local map = workspace:WaitForChild("Map")
	for _, d in ipairs(map:GetDescendants()) do
		if d:IsA("PointLight") and d.Enabled then
			local p = d.Parent
			table.insert(lamps, { light = d, on = true, at = p:IsA("Attachment") and p.WorldPosition or p.Position })
		end
	end
	Scene.lamps = lamps
	for i = 1, #Config.Stages do
		group(map.Stages:FindFirstChild("Stage" .. i), Config.StageCenter(i))
		entire(map.Stages:FindFirstChild("Stage" .. i), Config.StageCenter(i).Z)
	end
	for _, b in ipairs(map:FindFirstChild("CloudBanks") and map.CloudBanks:GetChildren() or {}) do
		local p = b:IsA("BasePart") and b or b:FindFirstChildWhichIsA("BasePart", true)
		entire(p and b, p and p.Position.Z)
	end
	group(map:FindFirstChild("TitanArena"), Config.Map.titanCenter, true)
	for i, c in ipairs(Config.Duel.arenas) do
		group(map.Duels:FindFirstChild("Arena" .. i), c, true)
	end
	-- the training isle stands alone behind the lobby; the server builds it a moment after the start
	task.spawn(function()
		local isle = map:WaitForChild("Tutorial", 60)
		if isle then
			task.wait(1)
			group(isle, Tutorial.Isle)
		end
	end)
	-- the hub's own dressing goes once you are well along the road; what the hub is used for stays
	group(map:FindFirstChild("Scenery"), Vector3.zero)
	group(map:FindFirstChild("Hub"), Vector3.zero)
	glare()
	RunService.RenderStepped:Connect(function(dt)
		local cam = workspace.CurrentCamera.CFrame
		local hrp = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
		-- after a jump across the world everything around you is back within two or three frames
		local eye = State.eye or hrp and hrp.Position -- (a film may be looking at another place)
		if eye then
			Scene.Cull(eye)
			Scene.Lamps(eye, os.clock())
		end
		Scene.Weather(dt, cam)
	end)
end

return Scene
