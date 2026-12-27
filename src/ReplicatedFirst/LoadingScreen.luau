-- ReplicatedFirst.LoadingScreen (LocalScript)
-- The title picture shown while the game loads: the guardian before the sun, wings beating, clouds passing.
-- It leaves once the game and the client are ready (it never waits longer than 12 s for the client). Pictures: assets/title.
local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local ID = { back = 74847616454169, cube = 99284058950245, guardian = 80436429176909, halo = 134144997289401, logo = 129034871036429, mist_a = 123885741861957, mist_b = 116389300103315, rays = 99777843377597, shine = 107335626551890, wing_l = 121885810997207, wing_r = 112794993564265 }
local SHOW = 3.4 -- seconds the finished picture stays at least
local rgb = Color3.fromRGB
local player = Players.LocalPlayer
local begin = os.clock()

local function make(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do
		o[k] = v
	end
	o.Parent = parent
	return o
end
local CENTER = Vector2.new(0.5, 0.5)
local pictures = {}
local function picture(name, z, parent, props)
	local p = make("ImageLabel", {
		Name = name, BackgroundTransparency = 1, BorderSizePixel = 0, Image = "rbxassetid://" .. ID[name], ZIndex = z,
	}, nil)
	for k, v in pairs(props) do
		p[k] = v
	end
	p.Parent = parent
	table.insert(pictures, p)
	return p
end
local function fade(parent, keys, rotation)
	local list = {}
	for i, k in ipairs(keys) do
		list[i] = NumberSequenceKeypoint.new(k[1], k[2])
	end
	return make("UIGradient", { Transparency = NumberSequence.new(list), Rotation = rotation or 0 }, parent)
end

local gui = make("ScreenGui", { Name = "Loading", IgnoreGuiInset = true, DisplayOrder = 100, ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Global }, nil)
local bg = make("Frame", { Name = "Root", Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(16, 8, 32), BorderSizePixel = 0, ClipsDescendants = true, Active = true }, gui)

-- What fills the screen: sky and clouds. What keeps its shape: `art`, a square around which everything is measured.
local sky = picture("back", 1, bg, { AnchorPoint = CENTER, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), ScaleType = Enum.ScaleType.Crop })
local art = make("Frame", { AnchorPoint = CENTER, Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1 }, bg)
local hero = make("Frame", { AnchorPoint = CENTER, BackgroundTransparency = 1 }, art)
local HERO, HERO_Y = 1.62, 0.523 -- the guardian's own square: its size, and where its middle stands
hero.Size = UDim2.fromScale(HERO, HERO)
hero.Position = UDim2.fromScale(0.5, HERO_Y)

local SUN = Vector2.new(0.5, 0.4587)
local rays = picture("rays", 2, hero, { AnchorPoint = CENTER, Position = UDim2.fromScale(SUN.X, SUN.Y), Size = UDim2.fromScale(1.25, 1.25), ImageTransparency = 0.45 })
local rays2 = picture("rays", 2, hero, { AnchorPoint = CENTER, Position = UDim2.fromScale(SUN.X, SUN.Y), Size = UDim2.fromScale(0.95, 0.95), ImageTransparency = 0.4 })
local halo = picture("halo", 3, hero, { AnchorPoint = CENTER, Position = UDim2.fromScale(SUN.X, SUN.Y), Size = UDim2.fromScale(0.552, 0.552) })

-- A wing hangs in a square whose middle is the shoulder, so that turning the square beats the wing.
local function wing(name, joint, box)
	local pivot = make("Frame", { AnchorPoint = CENTER, Position = UDim2.fromScale(joint, 0.53), Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, hero)
	picture(name, 4, pivot, { Position = UDim2.fromScale(box[1] - joint + 0.5, box[2] - 0.53 + 0.5), Size = UDim2.fromScale(box[3], box[4]) })
	return pivot
end
local left = wing("wing_l", 0.44, { 0, 0.3333, 0.5111, 0.4141 })
local right = wing("wing_r", 0.56, { 0.4531, 0.2676, 0.5462, 0.5658 })
picture("guardian", 5, hero, { Position = UDim2.fromScale(0.2129, 0.1491), Size = UDim2.fromScale(0.5742, 0.7832) })

local cubes = {}
for i, c in ipairs({ { 0.27, 0.63, 0.052, 4 }, { 0.725, 0.64, 0.06, 6 }, { 0.225, 0.735, 0.085, 6 }, { 0.785, 0.735, 0.07, 6 }, { 0.335, 0.30, 0.03, 4 }, { 0.69, 0.325, 0.034, 4 } }) do
	local p = picture("cube", c[4], hero, { AnchorPoint = CENTER, Size = UDim2.fromScale(c[3], c[3]) })
	cubes[i] = { p = p, x = c[1], y = c[2], s = i * 1.7 }
end

local mistB = picture("mist_b", 7, bg, { AnchorPoint = Vector2.new(0.5, 1), ScaleType = Enum.ScaleType.Stretch })
local mistA = picture("mist_a", 8, bg, { AnchorPoint = Vector2.new(0.5, 1), ScaleType = Enum.ScaleType.Stretch })
local shade = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(14, 5, 28), BorderSizePixel = 0, ZIndex = 9 }, bg)
fade(shade, { { 0, 0.72 }, { 0.25, 1 }, { 0.6, 1 }, { 0.86, 0.42 }, { 1, 0.12 } }, 90)

-- Sparks rising from below.
local GLOW = "rbxassetid://114316221622564"
local sparks = {}
local rand = Random.new()
for i = 1, 26 do
	local s = rand:NextNumber(0.006, 0.02)
	local p = make("ImageLabel", {
		AnchorPoint = CENTER, BackgroundTransparency = 1, Image = GLOW, ZIndex = if i % 3 == 0 then 10 else 6,
		ImageColor3 = if i % 4 == 0 then rgb(255, 240, 200) else rgb(255, 168, 70), Size = UDim2.fromScale(s, s), ImageTransparency = 1,
	}, art)
	sparks[i] = { p = p, x = rand:NextNumber(-0.55, 1.55), t = rand:NextNumber(), v = rand:NextNumber(0.10, 0.24), w = rand:NextNumber(0.01, 0.05), s = rand:NextNumber(0, 6) }
end

-- The name.
local LOGO, LOGO_Y = 0.84, 0.735
local name = make("Frame", { AnchorPoint = CENTER, Position = UDim2.fromScale(0.5, LOGO_Y), Size = UDim2.fromScale(LOGO, LOGO * 375 / 1024), BackgroundTransparency = 1 }, art)
local halogen = make("ImageLabel", { AnchorPoint = CENTER, Position = UDim2.fromScale(0.5, 0.48), Size = UDim2.fromScale(1.35, 1.9), BackgroundTransparency = 1, Image = GLOW, ImageColor3 = rgb(255, 120, 40), ImageTransparency = 0.72, ZIndex = 10 }, name)
local logo = picture("logo", 11, name, { Size = UDim2.fromScale(1, 1) })
local shine = picture("shine", 12, name, { Size = UDim2.fromScale(1, 1), ImageColor3 = rgb(255, 255, 240) })
local sweep = fade(shine, { { 0, 1 }, { 0.44, 1 }, { 0.5, 0.12 }, { 0.56, 1 }, { 1, 1 } }, 22)
sweep.Offset = Vector2.new(-1, 0)
local plain = make("TextLabel", { -- only if the pictures cannot be had
	Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Font = Enum.Font.Garamond, TextScaled = true, Text = "GUARDIAN\nRISING", TextColor3 = rgb(255, 214, 120), ZIndex = 11, Visible = false,
}, name)

-- The way still to go.
local rail = make("Frame", { AnchorPoint = CENTER, Position = UDim2.fromScale(0.5, 0.945), Size = UDim2.fromScale(0.78, 0.0065), BackgroundColor3 = rgb(8, 3, 18), BackgroundTransparency = 0.35, BorderSizePixel = 0, ZIndex = 13 }, art)
make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, rail)
make("UIStroke", { Color = rgb(255, 196, 104), Thickness = 1, Transparency = 0.55 }, rail)
local fill = make("Frame", { Size = UDim2.fromScale(0.03, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 14 }, rail)
make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, fill)
make("UIGradient", { Color = ColorSequence.new(rgb(255, 122, 44), rgb(255, 236, 170)) }, fill)
local tip = make("ImageLabel", { Name = "Tip", AnchorPoint = CENTER, Position = UDim2.fromScale(1, 0.5), Size = UDim2.fromScale(9, 9), SizeConstraint = Enum.SizeConstraint.RelativeYY, BackgroundTransparency = 1, Image = GLOW, ImageColor3 = rgb(255, 206, 120), ZIndex = 15 }, fill)

local veil = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(16, 8, 32), BorderSizePixel = 0, ZIndex = 12 }, bg) -- lifts when the pictures are there
local flash = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(255, 232, 190), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 20 }, bg)

local wide = 0
local function fit()
	local s = bg.AbsoluteSize
	local u = math.min(s.Y, s.X * 1.12)
	art.Size = UDim2.fromOffset(u, u)
	wide = math.max(s.X, u * 1.5)
end
bg:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
gui.Parent = player:WaitForChild("PlayerGui")
fit()
ReplicatedFirst:RemoveDefaultLoadingScreen()

local function to(o, seconds, props, style, dir)
	local t = TweenService:Create(o, TweenInfo.new(seconds, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
	t:Play()
	return t
end
local reached = 0.03
local function progress(v)
	if v > reached then
		reached = v
		to(fill, 0.6, { Size = UDim2.fromScale(v, 1) })
	end
end

local lifted -- when the picture came up
local leaving
local move = RunService.RenderStepped:Connect(function(dt)
	local now = os.clock()
	local t = now - begin
	local age = if lifted then now - lifted else 0
	local come = 1 - (1 - math.clamp(age / 1.6, 0, 1)) ^ 3 -- the camera settles
	local out = if leaving then ((now - leaving) / 0.5) ^ 2 else 0
	sky.Size = UDim2.fromScale(1.12 - 0.06 * come + 0.012 * math.sin(t * 0.21) + out * 0.10, 1.12 - 0.06 * come + 0.012 * math.sin(t * 0.21) + out * 0.10)
	local size = HERO * (1.14 - 0.14 * come + out * 0.35)
	hero.Size = UDim2.fromScale(size, size)
	hero.Position = UDim2.fromScale(0.5, HERO_Y + 0.03 * (1 - come) + 0.007 * math.sin(t * 1.05))
	halo.Rotation = t * 7
	rays.Rotation = t * -2.4
	rays2.Rotation = 40 + t * 3.6
	rays.ImageTransparency = 0.45 + 0.12 * math.sin(t * 1.3)
	local beat = math.sin(t * 1.05 + 0.6) * 2.6 + math.sin(t * 2.1) * 0.7 + 7 * (1 - come)
	left.Rotation = beat
	right.Rotation = -beat
	for _, c in ipairs(cubes) do
		c.p.Position = UDim2.fromScale(c.x + 0.006 * math.sin(t * 0.7 + c.s), c.y + 0.012 * math.sin(t * 1.2 + c.s))
		c.p.Rotation = 9 * math.sin(t * 0.8 + c.s)
	end
	local b, a = wide * 1.24, wide * 1.36
	mistB.Size = UDim2.fromOffset(b, b * 0.165)
	mistA.Size = UDim2.fromOffset(a, a * 0.1475)
	mistB.Position = UDim2.new(0.5, wide * 0.07 * math.sin(t * 0.16), 1, b * (0.028 + 0.05 * (1 - come) + out * 0.1))
	mistA.Position = UDim2.new(0.5, wide * -0.12 * math.sin(t * 0.22 + 0.5), 1, a * (0.062 + 0.09 * (1 - come) + out * 0.2))
	for _, s in ipairs(sparks) do
		s.t += dt * s.v
		if s.t > 1 then
			s.t, s.x = 0, rand:NextNumber(-0.55, 1.55)
		end
		s.p.Position = UDim2.fromScale(s.x + s.w * math.sin(t * 1.4 + s.s), 1.04 - 0.95 * s.t)
		s.p.ImageTransparency = 1 - 0.95 * math.sin(math.pi * s.t) * (0.7 + 0.3 * math.sin(t * 7 + s.s))
	end
	sweep.Offset = Vector2.new(-1 + 2 * math.clamp(((age - 0.9) % 3.6) / 0.95, 0, 1), 0)
	halogen.ImageTransparency = 0.74 + 0.07 * math.sin(t * 2)
	tip.ImageTransparency = 0.12 + 0.12 * math.sin(t * 6)
end)

-- The pictures first, but not at any price: after 4 s the curtain rises over whatever has come.
local here, all = 0, #pictures
task.spawn(function()
	for i, p in ipairs(pictures) do
		task.spawn(function()
			pcall(function()
				ContentProvider:PreloadAsync({ p })
			end)
			here += 1
			progress(0.03 + 0.4 * here / all)
		end)
	end
end)
while here < all and os.clock() - begin < 4 do
	task.wait()
end
lifted = os.clock()
to(veil, 0.9, { BackgroundTransparency = 1 })
name.Size = UDim2.fromScale(LOGO * 1.22, LOGO * 1.22 * 375 / 1024)
to(name, 1.1, { Size = UDim2.fromScale(LOGO, LOGO * 375 / 1024) }, Enum.EasingStyle.Quint)
task.spawn(function()
	pcall(function()
		task.wait(1)
		plain.Visible = not logo.IsLoaded
		while not logo.IsLoaded and gui.Parent do
			task.wait(0.2)
		end
		plain.Visible = false
	end)
end)

if not game:IsLoaded() then
	progress(0.6)
	game.Loaded:Wait()
end
progress(0.75)
local scripts = player:WaitForChild("PlayerScripts", 8)
local main = scripts and scripts:WaitForChild("ClientMain", 6)
while main and not main:GetAttribute("Started") and os.clock() - begin < 12 do
	task.wait(0.1)
end
progress(0.9)
while os.clock() - lifted < SHOW - 0.6 do
	task.wait()
end
progress(1)
task.wait(0.6)

-- Out through the sun, into the game.
leaving = os.clock()
to(flash, 0.42, { BackgroundTransparency = 0 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In).Completed:Wait()
move:Disconnect()
for _, o in ipairs(bg:GetChildren()) do
	if o ~= flash then
		o:Destroy()
	end
end
bg.BackgroundTransparency = 1
bg.Active = false
to(flash, 0.75, { BackgroundTransparency = 1 }).Completed:Wait()
gui:Destroy()
