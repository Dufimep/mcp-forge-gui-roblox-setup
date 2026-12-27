-- StarterPlayer.StarterPlayerScripts.Client.WishKit (ModuleScript)
-- What every scene of a draw is made with: pictures and solid pieces standing in the world, the camera, the words on the
-- glass, waiting. A stage is one scene; opening the next one takes the last one away.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local State = require(script.Parent.State)
local Sound = require(script.Parent.Sound)
local K = require(script.Parent.UIKit)
local Fx = require(script.Parent.Fx)
local U = require(script.Parent.UltKit)
local Epic = require(script.Parent.Epic)
local Shapes = require(script.Parent.Shapes)
local Night = require(script.Parent.Night)
local new = K.new
local WHITE = U.WHITE
local rgb = Color3.fromRGB
local u2, MID = UDim2.new, Vector2.new(0.5, 0.5)
local folder = workspace:WaitForChild("ClientFx")

local W = {}
W.HOME = Vector3.new(0, 3200, 0)
W.PIC = K.Icons.Wish
-- lettering of the Gate: plain and wide, no outlines
W.TITLE, W.BODY, W.WIDE = K.Head, K.Body, K.Head
-- 1 something useful, 2 the second rank, 3 a prize, 4 the one on the poster
W.TONE = { rgb(112, 186, 255), rgb(196, 112, 255), rgb(255, 192, 74), rgb(255, 172, 60) }
W.DEEP = { rgb(24, 60, 150), rgb(84, 26, 160), rgb(170, 84, 14), rgb(120, 20, 60) }
W.BLOOD = rgb(255, 46, 62)
W.STARS = { 3, 4, 5, 6 }
W.UPRIGHT = CFrame.Angles(math.pi / 2, 0, 0) -- a panel that looks towards the camera (+z)

function W.rank(r)
	return r.star and 4 or r.top and 3 or r.epic and 2 or 1
end

-- A picture standing in the world. Its face looks along the CFrame's up axis.
function W.panel(s, cf, w, h, image, color, transparency, bright, film)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Transparency, p.Size, p.CFrame = 1, Vector3.new(w, 0.05, h), cf
	local g = Instance.new("SurfaceGui")
	g.Face, g.LightInfluence, g.Brightness = Enum.NormalId.Top, 0, bright or 1
	g.CanvasSize = Vector2.new(1024 * math.min(1, w / h), 1024 * math.min(1, h / w))
	local im = Instance.new("ImageLabel")
	im.BackgroundTransparency, im.Size, im.Position, im.AnchorPoint = 1, UDim2.fromScale(1, 1), UDim2.fromScale(0.5, 0.5), MID
	im.Image, im.ImageColor3, im.ImageTransparency = image, color or WHITE, transparency or 0
	im.Parent = g
	g.Parent = p
	p.Parent = s.model
	if film then
		im.ImageRectSize = Vector2.new(256, 256)
		table.insert(s.films, im)
	end
	return im, p, g
end

-- dark walls all round a scene, so that the sky of the world never looks in. room: half its width, height, length.
-- Returns put(cf), for a scene that moves along
function W.walls(s, cf, room, color)
	local list = {}
	for i = 0, 5 do
		local axis, side = i // 2, i % 2 * 2 - 1
		local n = Vector3.new(axis == 0 and 1 or 0, axis == 1 and 1 or 0, axis == 2 and 1 or 0)
		local size = room * 2 * (Vector3.one - n) + n * 4 + (Vector3.one - n) * 8
		list[i + 1] = { p = W.solid(s, "block", size, CFrame.new(), color), at = CFrame.new(n * side * (room + Vector3.one * 2)) }
	end
	local function put(at)
		for _, x in ipairs(list) do
			x.p.CFrame = at * x.at
		end
	end
	put(cf)
	return put, list
end

function W.solid(s, shape, size, cf, color, mat)
	local p
	if shape == "disc" then
		p = Instance.new("Part")
		p.Shape = Enum.PartType.Cylinder
	else
		p = Shapes.New(shape)
	end
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Material, p.Color, p.Size, p.CFrame = mat or Enum.Material.SmoothPlastic, color, size, cf
	p.Parent = s.model
	return p
end

-- pieces that belong together (the water and its foam): same measure for each, about one point. k: studs for each stud of
-- the model, sideways and upwards. Returns the part and where it sits when nothing is turned
function W.piece(s, shape, k, ky, color, mat)
	local home = ReplicatedStorage.Assets:FindFirstChild("Fx")
	local model = home and home:FindFirstChild(shape)
	local src = model and model:FindFirstChildWhichIsA("MeshPart", true)
	local p = Shapes.New(shape)
	local size, at = Vector3.new(100, 20, 100), Vector3.zero
	if src then
		size, at = src.Size, src.Position - model:GetPivot().Position
	end
	p.Material, p.Color = mat or Enum.Material.SmoothPlastic, color
	p.Size = Vector3.new(size.X * k, size.Y * ky, size.Z * k)
	p.Parent = s.model
	return p, CFrame.new(at.X * k, at.Y * ky, at.Z * k)
end

-- one scene goes, the next one comes
-- the light of the scene. The realm's sun would shine straight into the face of whoever stands in the hall and burn
-- white armour to paper: in there only a breath of it is left, and the lamp does the work. The smithy is darker still: it is
-- lit by its fire.
local OWN = { hall = true, forge = true } -- scenes with a light of their own
local function light(name)
	local hall = name == "hall"
	if name == "forge" then
		Night.Fall("wish", { dim = 0.5, clear = true, contrast = 0.05, sat = 0, sun = 0.12 }, 600)
		return
	end
	Night.Fall("wish", { dim = 0.8, clear = true, contrast = hall and 0.06 or 0.12, sat = 0.08, sun = hall and 0.3 or nil }, 600)
end
function W.stage(s, name)
	if s.stage == name then
		return false
	end
	if s.leave then
		s.leave()
	end
	if (OWN[s.stage] and s.stage) ~= (OWN[name] and name) then
		light(name)
	end
	s.stage = name
	s.model:ClearAllChildren()
	table.clear(s.films)
	table.clear(s.spins)
	s.step = nil
	return true
end

function W.sound(name, pitch, volume)
	Sound.Play(name, pitch, volume)
end
function W.shoot(s, fn)
	s.shot, s.shotAt = fn, s.t
end
function W.flash(s, color, alpha, life)
	s.flash.BackgroundColor3 = color
	s.flash.BackgroundTransparency = 1 - alpha
	K.tween(s.flash, life, { BackgroundTransparency = 1 })
end
-- waits; a tap (when it may) or SKIP ends it early
function W.wait(s, seconds, tap)
	local t = os.clock()
	s.tapped = false
	while os.clock() - t < seconds and not s.skipped and not (tap and s.tapped) do
		task.wait()
	end
	return not s.skipped
end
function W.bezier(a, b, c, t)
	return a:Lerp(b, t):Lerp(b:Lerp(c, t), t)
end
function W.words(s)
	s.words:ClearAllChildren()
	return s.words
end

-- a row of lights, one for each star; first: seconds until the first one flares up
function W.starRow(parent, n, tone, px, pos, anchor, first)
	local w = n * (px + 4)
	local f = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(w, px), Position = pos, AnchorPoint = anchor or Vector2.zero, Parent = parent })
	for i = 1, n do
		local at = UDim2.fromOffset((i - 0.5) * (px + 4), px / 2)
		local im = K.icon(f, U.STILL.star5, UDim2.fromOffset(px * 1.15, px * 1.15), at, MID)
		im.ImageColor3 = tone:Lerp(WHITE, 0.25)
		if first then
			local sc = new("UIScale", { Scale = 0, Parent = im })
			local flare = K.icon(f, U.V.gleam, UDim2.fromOffset(px * 3.4, px * 3.4), at, MID)
			flare.ImageColor3, flare.ImageTransparency = tone:Lerp(WHITE, 0.5), 1
			task.delay(first + i * 0.08, function()
				if im.Parent then
					im.Rotation = -70
					K.tween(im, 0.4, { Rotation = 0 })
					K.tween(sc, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
					flare.ImageTransparency = 0
					K.tween(flare, 0.45, { ImageTransparency = 1, Rotation = 40 })
					W.sound("click", 1.1 + i * 0.09, 0.35)
				end
			end)
		end
	end
	return f
end

-- glass -----------------------------------------------------------------------------------------------------------------
-- a splinter on the screen: one of sixteen
function W.shard(parent, px, at, k)
	k = (k or math.random(0, 15)) % 16
	local im = K.icon(parent, W.PIC.shards, UDim2.fromOffset(px, px), at, MID)
	im.ImageRectSize, im.ImageRectOffset = Vector2.new(256, 256), Vector2.new(k % 4 * 256, k // 4 * 256)
	return im
end
-- the screen breaks: splinters fly at whoever looks, turning over, and fall out of sight
function W.shatter(s, tone, n, power)
	n = Fx.Low() and math.ceil(n * 0.55) or n
	local list = {}
	local view = workspace.CurrentCamera.ViewportSize
	local layer = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 45, Parent = s.layer })
	for i = 1, n do
		local a = i * 2.39996
		local r = math.sqrt((i - 0.5) / n)
		local x, y = 0.5 + math.cos(a) * r * 0.55, 0.5 + math.sin(a) * r * 0.55
		local px = U.rnd(70, 250) * (1.15 - 0.4 * r)
		local im = W.shard(layer, px, UDim2.fromScale(x, y), i % 16)
		im.ImageColor3 = i % 3 == 0 and WHITE or tone:Lerp(WHITE, 0.55)
		im.Rotation = U.rnd(0, 360)
		local out = Vector2.new(x - 0.5, y - 0.5)
		table.insert(list, { im = im, x = x, y = y, vx = out.X * U.rnd(1.4, 3.4) * power, vy = out.Y * U.rnd(1.2, 2.8) * power - U.rnd(0.1, 0.5), px = px, rot = im.Rotation, spin = U.rnd(-260, 260), flip = U.rnd(4, 11), phase = U.rnd(0, 6), grow = U.rnd(0.6, 2.2) })
	end
	local shape = view.X / math.max(1, view.Y)
	Fx.Run(1.5, function(a)
		local t = a * 1.5
		for _, q in ipairs(list) do
			-- slow at the first moment, as if time held its breath
			local u = t < 0.16 and t * 0.35 or t - 0.104
			local w = math.cos(q.phase + u * q.flip)
			q.im.Position = UDim2.fromScale(q.x + q.vx * u, q.y + q.vy * u * math.min(shape, 1.8) * 0.6 + 1.5 * u * u)
			q.im.Rotation = q.rot + q.spin * u
			local px = q.px * (1 + q.grow * u)
			q.im.Size = UDim2.fromOffset(px * math.max(0.12, math.abs(w)), px)
			q.im.ImageTransparency = math.clamp((t - 0.85) / 0.5, 0, 1)
		end
	end, function()
		layer:Destroy()
	end)
end

-- the whole film ------------------------------------------------------------------------------------------------------------
-- keep: the window that asks for the stage stays open over it
function W.open(banner, layer, keep)
	local s = { model = Instance.new("Model"), films = {}, spins = {}, t = 0, shotAt = 0, low = Fx.Low(), banner = banner, layer = layer }
	s.model.Name = "Wish"
	s.model.Parent = folder
	layer.Visible = true
	layer.BackgroundTransparency = 1
	s.flash = new("Frame", { BackgroundColor3 = rgb(4, 3, 12), Size = UDim2.fromScale(1, 1), ZIndex = 60, Parent = layer })
	s.words = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 20, Parent = layer })
	-- bars of a cinema, for the great moments
	s.bars = {}
	for i = 0, 1 do
		s.bars[i + 1] = new("Frame", { Name = "Bar", BackgroundColor3 = Color3.new(0, 0, 0), Size = u2(1, 0, 0, 0), Position = UDim2.fromScale(0, i), AnchorPoint = Vector2.new(0, i), ZIndex = 46, Parent = layer })
	end
	-- SKIP: a quiet word in the corner, wide enough for a thumb
	local b = new("TextButton", { Name = "Skip", Text = "", AutoButtonColor = false, BackgroundColor3 = rgb(10, 10, 26), BackgroundTransparency = 0.45, Size = UDim2.fromOffset(136, 46), Position = u2(1, -22, 0, 20), AnchorPoint = Vector2.new(1, 0), ZIndex = 70, Parent = layer })
	K.corner(b, 23)
	K.stroke(b, rgb(190, 200, 235), 1.5).Transparency = 0.45
	K.label(b, "SKIP  >>", 18, u2(), UDim2.fromScale(1, 1), rgb(232, 236, 255), nil, 0, W.TITLE)
	K.press(b, function()
		s.skipped = true
	end)
	s.skip = b
	local cam = workspace.CurrentCamera
	s.fov, s.was = Epic.Settle(), cam.CFrame
	State.casting, State.wish = true, true
	if not keep then
		State.Emit("CloseMenu")
	end
	State.Emit("UltCutin", true)
	cam.CameraType = Enum.CameraType.Scriptable
	light()
	RunService:BindToRenderStep("SpiritWish", Enum.RenderPriority.Camera.Value + 1, function(dt)
		s.t += dt
		if s.step then
			s.step(dt)
		end
		if s.shot then
			local cf, fov = s.shot(s.t - s.shotAt)
			cam.CFrame = cf
			cam.FieldOfView = math.clamp((fov or 60) + Epic.Lens(), 5, 118)
		end
		for _, x in ipairs(s.spins) do
			x[1].Rotation += x[2] * dt
		end
		local cell = math.floor(s.t * 14) % 16
		for _, im in ipairs(s.films) do
			im.ImageRectOffset = Vector2.new(cell % 4 * 256, math.floor(cell / 4) * 256)
		end
	end)
	s.taps = UserInputService.InputBegan:Connect(function(input)
		local t = input.UserInputType
		if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch or input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.ButtonA then
			s.tapped = true
		end
	end)
	return s
end
function W.bar(s, share, seconds)
	for _, b in ipairs(s.bars) do
		K.tween(b, seconds, { Size = u2(1, 0, share, 0) })
	end
end

function W.close(s)
	RunService:UnbindFromRenderStep("SpiritWish")
	if s.taps then
		s.taps:Disconnect()
	end
	if s.leave then
		s.leave()
	end
	Night.Lift("wish")
	State.casting, State.wish = false, nil
	State.Emit("UltCutin", false)
	local cam = workspace.CurrentCamera
	if s.fov then
		cam.CameraType = Enum.CameraType.Custom
		cam.FieldOfView, cam.CFrame = s.fov, s.was
	end
	s.model:Destroy()
end

-- the one who draws: a still copy of the player, to be moved as a whole
function W.double(s)
	local char = Players.LocalPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then
		return
	end
	local was = char.Archivable
	char.Archivable = true
	local ok, copy = pcall(function()
		return char:Clone()
	end)
	char.Archivable = was
	if not ok or not copy then
		return
	end
	for _, d in ipairs(copy:GetDescendants()) do
		if d:IsA("LuaSourceContainer") or d:IsA("BillboardGui") or d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Light") or d:IsA("Sound") or d:IsA("Highlight") then
			d:Destroy()
		elseif d:IsA("BasePart") then
			d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch = true, false, false, false
			d.LocalTransparencyModifier = 0
		end
	end
	copy.Name = "Drawer"
	copy.PrimaryPart = copy:FindFirstChild("HumanoidRootPart")
	copy.Parent = s.model
	return copy
end

return W
