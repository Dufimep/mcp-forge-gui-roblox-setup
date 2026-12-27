-- StarterPlayer.StarterPlayerScripts.Client.Ultimate (ModuleScript)
-- Plays ultimates: the cut-in (letterbox, hero shot, your own avatar, name banner), the choreography from
-- UltFxA / UltFxB, the wide camera, impact frames and the glow of a full bar. Damage is the server's.
local ContentProvider = game:GetService("ContentProvider")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local Icons = require(ReplicatedStorage.Shared.Icons)
local State = require(script.Parent.State)
local Sound = require(script.Parent.Sound)
local K = require(script.Parent.UIKit)
local Fx = require(script.Parent.Fx)
local Night = require(script.Parent.Night)
local U = require(script.Parent.UltKit)
local CharAnim = require(script.Parent.CharAnim)
local Cosmetics = require(script.Parent.Cosmetics)
local Portrait = require(script.Parent.Portrait)
local StrikeFx = require(script.Parent.StrikeFx)
local Epic = require(script.Parent.Epic)
local Enemies = require(script.Parent.Enemies)
local Moves = require(ReplicatedStorage.Shared.Moves)
local Impact = require(script.Parent.Impact)
local C, new = K.C, K.new
local V = U.V

local Ultimate = {}
local me = Players.LocalPlayer
local INTRO = Config.Ult.intro
local UP = Vector3.yAxis
local MOVES = {}
for _, name in ipairs({ "UltFxA", "UltFxB", "UltFxC", "VarekhUlt", "CaldrithUlt", "SalvUlt" }) do
	for id, fn in pairs(require(script.Parent[name])) do
		MOVES[id] = fn
	end
end

-- which pictures of ink stand for the great blows of an element
local INK_RUNS = {
	steel = "cut", wind = "cut", leaf = "cut", blood = "cut", bolt = "shatter", ice = "shatter", steam = "shatter", sand = "ink", spire = "ink", wave = "ink", moon = "ink",
	void = "ink", time = "shatter", abyss = "ink", petal = "cut", fire = "burst", sun = "burst", star = "burst", eclipse = "last",
}
local ui = {}
local frame -- ColorCorrection of the impact frame
local current -- my cast

local function u2(a, b, c, d)
	return UDim2.new(a, b, c, d)
end

-- Screen ---------------------------------------------------------------------------------------------
local function build()
	local root = K.root("Ultimate", 20)
	ui.root = root
	ui.flash = new("Frame", { BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, Size = u2(1, 4, 1, 4), Position = UDim2.fromOffset(-2, -2), ZIndex = 1, Parent = root })
	ui.dim = new("Frame", { BackgroundColor3 = C.ink, BackgroundTransparency = 1, Size = u2(1, 4, 1, 4), Position = UDim2.fromOffset(-2, -2), ZIndex = 2, Parent = root })
	ui.speed = new("ImageLabel", { BackgroundTransparency = 1, Image = V.speed, ImageTransparency = 1, Size = u2(1.3, 0, 1.3, 0), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 3, Parent = root })
	ui.top = new("Frame", { BackgroundColor3 = Color3.fromRGB(10, 6, 24), Size = u2(1, 4, 0, 84), Position = u2(0, -2, 0, -90), ZIndex = 4, Parent = root })
	ui.bottom = new("Frame", { BackgroundColor3 = Color3.fromRGB(10, 6, 24), Size = u2(1, 4, 0, 84), Position = u2(0, -2, 1, 6), ZIndex = 4, Parent = root })
	ui.topLine = new("Frame", { BackgroundColor3 = C.gold, Size = u2(1, 0, 0, 3), Position = u2(0, 0, 1, 0), ZIndex = 5, Parent = ui.top })
	ui.bottomLine = new("Frame", { BackgroundColor3 = C.gold, Size = u2(1, 0, 0, 3), Position = u2(0, 0, 0, -3), ZIndex = 5, Parent = ui.bottom })
	local b = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(980, 190), Position = u2(-0.6, 0, 0.72, 0), AnchorPoint = Vector2.new(0.5, 0.5), Rotation = -5, Visible = false, ZIndex = 6, Parent = root })
	ui.banner = b
	ui.brush2 = new("ImageLabel", { BackgroundTransparency = 1, Image = V.brush, Size = u2(1.06, 0, 1.06, 0), Position = u2(-0.015, 8, -0.01, 10), ZIndex = 6, Parent = b })
	ui.brush = new("ImageLabel", { BackgroundTransparency = 1, Image = V.brush, Size = u2(1, 0, 1, 0), ZIndex = 7, Parent = b })
	ui.icon = new("Frame", { BackgroundColor3 = C.ink, Size = UDim2.fromOffset(196, 196), Position = u2(0, 40, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), ZIndex = 9, Parent = b })
	new("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = ui.icon })
	ui.ring = new("UIStroke", { Thickness = 6, Color = C.gold, Parent = ui.icon })
	ui.face, ui.world, ui.faceCam = Portrait.Viewport(ui.icon, { Size = u2(1, -6, 1, -6), Position = u2(0, 3, 0, 3), ZIndex = 10 })
	new("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = ui.face })
	ui.kind = K.label(b, "ULTIMATE", 24, u2(0, 250, 0, 26), UDim2.fromOffset(400, 30), C.gold, Enum.TextXAlignment.Left, 3)
	ui.kind.ZIndex = 9
	ui.name = K.text({ Parent = b, Text = "", Size = UDim2.fromOffset(640, 76), Position = u2(0, 248, 0, 50), TextXAlignment = Enum.TextXAlignment.Left, MaxSize = 68, ZIndex = 9 }, 4.5)
	ui.tag = K.label(b, "", 26, u2(0, 252, 0, 126), UDim2.fromOffset(620, 34), Color3.new(1, 1, 1), Enum.TextXAlignment.Left, 3)
	ui.tag.ZIndex = 9

	frame = Instance.new("ColorCorrectionEffect")
	frame.Name = "UltImpact"
	frame.Parent = Lighting
end

local function near(pos, range)
	return (workspace.CurrentCamera.CFrame.Position - pos).Magnitude < (range or 170)
end

local function screenFlash(color, alpha, life)
	ui.flash.BackgroundColor3 = color
	Fx.Run(life, function(a)
		ui.flash.BackgroundTransparency = 1 - alpha * (1 - a)
	end, function()
		ui.flash.BackgroundTransparency = 1
	end)
end

-- One or two frames of stark black and white on the biggest hits.
local function impactFrame(seconds)
	Fx.Run(seconds, function(a)
		-- corrections add up, and a total below -1 would invert the hues
		local other = Lighting:FindFirstChild("Grade")
		frame.Saturation = math.clamp(-1 - Night.grade.Saturation - (other and other.Saturation or 0), -1, 0)
		frame.Contrast = a < 0.5 and 0.8 or 0.35
		frame.Brightness = a < 0.5 and -0.1 or 0.04
	end, function()
		frame.Saturation, frame.Contrast, frame.Brightness = 0, 0, 0
	end)
end

-- Cut-in ------------------------------------------------------------------------------------------------
local function bars(on)
	local style = on and Enum.EasingStyle.Back or Enum.EasingStyle.Quad
	K.tween(ui.top, 0.22, { Position = u2(0, -2, 0, on and -4 or -90) }, style)
	K.tween(ui.bottom, 0.22, { Position = u2(0, -2, 1, on and -80 or 6) }, style)
end

local function cutIn(def, ult, x)
	local r = Config.Rarities[def.rarity]
	local char = me.Character
	ui.face.Visible = char ~= nil and Portrait.Face(ui.face, ui.world, ui.faceCam, char)
	ui.ring.Color = def.c1
	ui.icon.BackgroundColor3 = def.c2:Lerp(C.ink, 0.55)
	ui.kind.Text = (Moves.Form(def.id, x.stage) or def.name):upper()
	ui.kind.TextColor3 = r.color:Lerp(Color3.new(1, 1, 1), 0.35)
	ui.name.Text = ult.name
	ui.tag.Text = ult.tag
	ui.tag.TextColor3 = def.c1:Lerp(Color3.new(1, 1, 1), 0.4)
	ui.brush.ImageColor3 = def.c2:Lerp(Color3.fromRGB(16, 8, 34), 0.62)
	ui.brush2.ImageColor3 = def.c1:Lerp(def.c2, 0.35)
	ui.topLine.BackgroundColor3, ui.bottomLine.BackgroundColor3 = def.c1, def.c1
	ui.speed.ImageColor3 = def.c1:Lerp(Color3.new(1, 1, 1), 0.5)
	bars(true)
	ui.banner.Visible = true
	ui.banner.Position = u2(-0.6, 0, 0.72, 0)
	K.tween(ui.dim, 0.15, { BackgroundTransparency = 0.62 })
	local flip = 0
	Fx.Run(INTRO + 0.24, function(a, dt)
		local t = a * (INTRO + 0.24)
		local x
		if t < 0.32 then
			x = -0.6 + 1.08 * Fx.Out(U.span(t, 0.08, 0.32))
		elseif t < INTRO - 0.04 then
			x = 0.48 + 0.035 * U.span(t, 0.32, INTRO)
		else
			x = 0.515 + 1.15 * U.span(t, INTRO - 0.04, INTRO + 0.16) ^ 2
		end
		ui.banner.Position = u2(x, 0, 0.72, 0)
		ui.icon.Rotation = -8 + math.sin(t * 9) * 4
		local pop = 1 + 0.35 * (1 - Fx.Out(U.span(t, 0.2, 0.42)))
		ui.icon.Size = UDim2.fromOffset(196 * pop, 196 * pop)
		flip += dt
		if flip > 0.045 then
			flip = 0
			ui.speed.Rotation = (ui.speed.Rotation + 180 + math.random(-4, 4)) % 360
		end
		ui.speed.ImageTransparency = t < INTRO and 0.45 or 0.45 + 0.55 * U.span(t, INTRO, INTRO + 0.24)
	end, function()
		ui.banner.Visible = false
		ui.speed.ImageTransparency = 1
	end)
	Fx.After(INTRO - 0.05, function()
		K.tween(ui.dim, 0.12, { BackgroundTransparency = 1 })
	end)
end

-- Camera --------------------------------------------------------------------------------------------------
local camParams = RaycastParams.new()
camParams.FilterType = Enum.RaycastFilterType.Exclude
local function clear(look, pos, x)
	camParams.FilterDescendantsInstances = { x.char, workspace.ClientFx, workspace.Live }
	local hit = workspace:Raycast(look, pos - look, camParams)
	if hit then
		return look + (hit.Position - look) * 0.93
	end
	return pos
end

local function cameraShot(x, ult)
	local t = x.t + x.lead -- seconds since the key press
	if x.lens then
		local cf, fov, free = x.lens(x.t)
		if cf then
			return free and cf or CFrame.new(clear(cf.Position + cf.LookVector * 4, cf.Position, x)) * cf.Rotation, fov or 60
		end
	end
	local hero = x.hrp.Position
	if t < x.lead then
		local a = t / INTRO
		local ang = math.rad(-34 + 46 * Fx.Out(a))
		local d = CFrame.Angles(0, ang, 0) * x.dir
		local dist = 9.5 - 2.6 * Fx.Out(a)
		local look = hero + UP * (0.9 + 0.5 * a)
		return CFrame.lookAt(clear(look, hero + d * dist + UP * (-1 + 1.4 * a), x), look) * CFrame.Angles(0, 0, math.rad(6 - 8 * a)), 58 - 8 * a
	end
	-- from the side, a little behind: the guardian, the caster and what it hits are all in the picture
	local w = ult.cam
	local s = t - INTRO
	local push = Fx.Out(U.span(s, 0, 0.5))
	local drift = U.smooth(s / x.time)
	local look = x.origin:Lerp(x.center, 0.62) + UP * (w[4] + 1)
	local pos = x.origin - x.dir * (w[1] * (0.7 + 0.3 * push) + drift * 5) + UP * (w[2] + 2 + drift * 2) + x.right * (w[3] * (1.12 - 0.12 * push - drift * 0.08))
	return CFrame.lookAt(clear(look, pos, x), look), 70
end

local function behind(x, zoom)
	local p = x.hrp.Position
	local pos = p - x.dir * zoom * 0.92 + UP * zoom * 0.4
	return CFrame.lookAt(clear(p + UP * 1.5, pos, x), p + UP * 1.5)
end

-- Root the caster: no walking or jumping until the cast is over.
local rooted -- { hum, walk, jump }
local function controls(on)
	if not on then
		local char = me.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum and not rooted then
			rooted = { hum = hum, walk = hum.WalkSpeed, jump = hum.JumpPower }
			hum.WalkSpeed, hum.JumpPower = 0, 0
		end
	elseif rooted then
		local r = rooted
		rooted = nil
		if r.hum.Parent then
			-- leave it alone if the server set a new value meanwhile
			if r.hum.WalkSpeed == 0 then
				r.hum.WalkSpeed = r.walk
			end
			if r.hum.JumpPower == 0 then
				r.hum.JumpPower = r.jump
			end
		end
	end
end

Ultimate.Controls = controls -- (the opening film holds you still as well)

local function finish(x)
	if x.over then
		return
	end
	x.over = true
	if current == x then
		current = nil
		State.casting, State.film = false, nil
		RunService:UnbindFromRenderStep("GuardianUlt")
		local cam = workspace.CurrentCamera
		if x.camera then
			cam.CameraType = Enum.CameraType.Custom
			cam.FieldOfView = x.fov
			if x.char.Parent and x.hrp.Parent then
				cam.CFrame = behind(x, x.zoom)
			end
		end
		controls(true)
		bars(false)
		ui.banner.Visible = false
		ui.dim.BackgroundTransparency = 1
		State.Emit("UltCutin", false)
		if x.veil then
			x.veil = nil
			Enemies.Veil()
		end
		Impact.Clear()
	end
end

local function startMine(x, def, ult)
	if current then
		finish(current)
	end
	current = x
	State.casting = true
	State.film = ult.solo and x.hue or nil
	State.Emit("CloseMenu")
	State.Emit("UltCutin", true)
	local hrp = x.hrp
	hrp.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + x.dir)
	hrp.AssemblyLinearVelocity = Vector3.zero
	controls(false)
	if x.lead > 0 then
		cutIn(def, ult, x)
	else
		bars(true)
	end
	local cam = workspace.CurrentCamera
	x.fov = Epic.Settle()
	x.zoom = math.clamp((cam.CFrame.Position - cam.Focus.Position).Magnitude, 10, 24)
	x.camera = State.data == nil or State.data.settings.ultCam ~= false
	if x.camera then
		cam.CameraType = Enum.CameraType.Scriptable
	else
		-- no camera work: the HUD comes back as soon as the name has shown
		Fx.After(x.lead + 0.16, function()
			if current == x then
				bars(false)
				State.Emit("UltCutin", false)
			end
		end)
	end
	if x.camera then
		local total = x.lead + x.time
		RunService:BindToRenderStep("GuardianUlt", Enum.RenderPriority.Camera.Value + 1, function()
			if not x.char.Parent or not hrp.Parent then
				finish(x)
				return
			end
			local cf, fov = cameraShot(x, ult)
			local left = total - (x.t + x.lead)
			if left < 0.4 then
				local k = U.smooth(1 - left / 0.4)
				cf = cf:Lerp(behind(x, x.zoom), k)
				fov += (x.fov - fov) * k
			end
			cam.CFrame = cf
			cam.FieldOfView = fov + Epic.Lens()
			-- nobody stands in the picture while the caster is introduced
			if x.t < 0 then
				x.veil = true
				Enemies.Veil(cf.Position, hrp.Position + UP)
			elseif x.lens then
				-- a directed shot: whoever stands right in front of the lens is not in it
				x.veil = true
				Enemies.Veil(cf.Position, cf.Position + cf.LookVector * 17, x.alone)
			elseif x.veil then
				x.veil = nil
				Enemies.Veil()
			end
		end)
	end
	Fx.After(x.lead + x.time - 0.35, function()
		if current == x then
			bars(false)
			State.Emit("UltCutin", false)
		end
	end)
	Fx.After(x.lead + x.time, function()
		finish(x)
	end)
	local hum = x.char:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.Died:Once(function()
			finish(x)
		end)
	end
	-- a safety net in real time, in case the effects clock ever stalls
	task.delay(x.lead + x.time + 1.2, finish, x)
end

-- Cast -------------------------------------------------------------------------------------------------------
-- From the fourth form on the guardian strikes once more, with its own secret fifth blow, giant-sized.
local function second(x, def, ult, player, stage)
	local move = Moves.Strike(def.id, 5, 5, Config.Strike.cooldown)
	local start = ult.time + Moves.EncoreAt - move.hits[#move.hits].t
	x.at(math.max(0, start - 0.12), function()
		local spot = CFrame.lookAt(x.origin - x.dir * 5 - x.right * 8 + UP * 3, x.origin - x.dir * 5 - x.right * 8 + UP * 3 + x.dir)
		local g = U.giant(x, 30, Moves.EncoreTime + 0.9, function()
			return spot
		end, { appear = 0.12 })
		g.act(Cosmetics.ActName(move), 0.95)
		U.beam(x.origin, 60, 8, 0.7, x.hue, { from = 0.2, hold = 0.3 })
		U.sound(x, "ult_ready", 0.8, 0.6)
	end)
	x.at(math.max(0, start), function()
		StrikeFx.Encore(player, def, x.center, x.dir, stage)
	end)
	-- the music holds its breath, then everything comes down at once
	x.at(ult.time + Moves.EncoreAt - 0.35, function()
		if x.mine then
			Sound.Hush(0.5)
		end
		U.sound(x, "riser", 2.2, 0.5, 0.4)
	end)
	x.at(ult.time + Moves.EncoreAt, function()
		Epic.Blow(x.center, { style = def.fx, c1 = x.c1, c2 = x.c2, r = math.clamp(ult.radius * 0.6, 9, 16), power = 3, mine = x.mine })
		x.shake(stage >= 5 and 3.4 or 2.2)
		x.hitStop(stage >= 5 and 0.1 or 0.07)
		if stage >= 5 then
			x.impact(0.09)
			x.flash(def.c1, 0.7, 0.3)
			U.beam(x.center, 110, ult.radius * 1.1, 0.7, x.hue, { from = 0.4, hold = 0.35, alpha = 0.15 })
			U.ground(x.center, V.ring, def.c1, ult.radius, ult.radius * 3, 0.55, { res = 512 })
			U.ground(x.center, V.fissure, x.hue, ult.radius, ult.radius * 2, 1.4, { hold = 0.5, res = 512 })
		end
	end)
end

-- Everything a scene needs to know and to call. lead: seconds of introduction before its clock reads 0
local function scene(player, char, hrp, def, ult, stage, origin, dir, time, lead)
	local mine = player == me
	local x = {
		stage = stage, time = time, lead = lead,
		char = char, hrp = hrp, def = def, c1 = def.c1, c2 = def.c2, hue = Fx.Vivid(def.c1, def.c2), mine = mine, low = Fx.Low(), t = -lead,
		origin = origin, dir = dir, right = Vector3.new(-dir.Z, 0, dir.X), center = origin + dir * ult.reach, ult = ult, player = player, fx = ui,
	}
	function x.at(t, fn)
		Fx.After(t - x.t, fn)
	end
	function x.sound(name, pitch, volume)
		U.sound(x, name, pitch, volume)
	end
	function x.shake(n)
		local d = (workspace.CurrentCamera.CFrame.Position - x.center).Magnitude
		Fx.Shake(n * (mine and 1 or 0.6) * math.clamp(1.3 - d / 150, 0, 1))
	end
	function x.flash(color, alpha, life)
		if not x.low and near(x.center) then
			screenFlash(color, (mine and 0.6 or 0.3) * alpha, life * 0.75)
		end
	end
	-- the figures of the scene: the caster, whatever giants it calls (UltKit adds them), and who is struck
	x.cast = { char }
	-- run: pictures of ink (Impact), by default the ones of the guardian's own element; at: the point of the blow
	function x.impact(seconds, run, at)
		if mine and not x.low then
			impactFrame(seconds)
			local models = table.clone(x.cast)
			for _, m in ipairs(x.lead > 0 and Impact.Near(x.center, ult.radius * 1.1, 6) or {}) do
				table.insert(models, m)
			end
			Impact.Show(run or INK_RUNS[def.fx] or "burst", { at = at or x.center + UP * 5, models = models, c1 = x.c1, c2 = x.c2 })
		end
	end
	function x.hitStop(seconds)
		if mine and not x.low then
			Fx.HitStop(seconds)
		end
	end
	function x.grade(props)
		if mine then
			props.sky = def.c2
			Night.Fall("ult", props, x.time - x.t - 0.4)
		end
	end
	function x.anim(name, speed)
		CharAnim.Play(char, name, speed or 1)
		Cosmetics.Trail(player, x.time - x.t)
	end
	function x.hide(from, to)
		x.at(from, function()
			local parts = {}
			for _, p in ipairs(char:GetDescendants()) do
				if p:IsA("BasePart") then
					table.insert(parts, p)
				end
			end
			Fx.Run(to - from, function()
				for _, p in ipairs(parts) do
					p.LocalTransparencyModifier = 1
				end
			end, function()
				for _, p in ipairs(parts) do
					p.LocalTransparencyModifier = 0
				end
			end)
		end)
	end
	-- its own clock
	Fx.Run(lead + time + 0.5, function(_, dt)
		x.t += dt
	end)
	return x
end

local function play(userId, guardianId, origin, dir, stage, over)
	local player = Players:GetPlayerByUserId(userId)
	local char = player and player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	stage = math.clamp(tonumber(stage) or 1, 1, 5)
	local def = Config.GuardianIndex[guardianId] and Config.Form(guardianId, stage)
	local ult = def and Config.UltOf(guardianId, stage, over)
	if not hrp or not ult then
		return
	end
	local mine = player == me
	local encore = not ult.solo and Moves.Encore(stage) > 0
	local x = scene(player, char, hrp, def, ult, stage, origin, dir, ult.time + (encore and Moves.EncoreTime or 0), INTRO)

	-- gather: seal, sparks and a light at the feet while the name is on screen
	CharAnim.Play(char, "ultCharge", 1)
	Cosmetics.Act(player, "cast", 1.1)
	Fx.After(INTRO - 0.1, function()
		Cosmetics.Hide(player, x.time - 0.2)
	end)
	Cosmetics.Trail(player, INTRO)
	U.sound(x, "ult_cast", 1, 0.8)
	if mine then
		Fx.After(INTRO - 0.22, function()
			Sound.Hush(0.3)
		end)
	end
	Epic.Charge(origin, INTRO, { c1 = def.c1, c2 = def.c2, r = 11, power = 2 })
	local order = Config.Rarities[def.rarity].order
	U.ground(origin, V.seal, x.hue, 4, 15 + order, INTRO + 0.5, { spin = 260, hold = 0.7, res = 512, alpha = 0.1 })
	U.ground(origin, V.rays, def.c2, 4, 20 + order, INTRO, { spin = -90, hold = 0.6, alpha = 0.35 })
	U.gather(origin + UP * 4, 5, INTRO * 0.62, { c1 = def.c1, c2 = def.c2, rate = 34 + order * 6, width = 0.05 })
	U.rising(origin, 5, INTRO, { tex = V.streak, c1 = def.c1, c2 = def.c2, rate = 22 + order * 4, size = 1.4, speed = 16, life = 0.6, gravity = 20, spread = 6 })
	Fx.After(0.6, function()
		-- power snaps upward
		U.beam(origin, 46 + order * 4, 9 + order, 0.8, x.hue, { from = 0.2, hold = 0.3 })
		U.beam(origin, 40, 3, 0.6, Color3.new(1, 1, 1), { from = 0.2, hold = 0.25, alpha = 0.2 })
		U.ground(origin, V.ring, x.hue, 4, 24, 0.5, {})
		Fx.Burst(origin + UP * 3, { tex = V.gleam, c1 = def.c1, c2 = def.c2, size = 1.2, count = 10 + order * 2, speed = 26, life = 0.7, gravity = 10 })
		U.sprite(hrp.Position + UP * 8, V.gleam, Color3.new(1, 1, 1), 2, 16, 0.4, { spin = 50, bright = 1.6 })
		x.shake(0.8)
	end)
	if mine then
		startMine(x, def, ult)
	else
		Fx.Number(hrp.Position + UP * 7, ult.name .. "!", def.c1, 1.5)
	end
	Fx.After(INTRO, function()
		if mine then
			x.flash(def.c1:Lerp(Color3.new(1, 1, 1), 0.5), 0.5, 0.2)
			Epic.Lines(def.c1:Lerp(Color3.new(1, 1, 1), 0.4), 0.45, 0.9)
			Epic.Edge(x.hue, 0.34, 0.9)
			Epic.Punch(9, 0.5)
		end
		U.sound(x, "ult_open", 1, 0.7)
		if ult.solo then
			-- a scene of its own from the first picture to the last: nothing of the common stage
			local ok, err = pcall(MOVES[def.look], x)
			if not ok then
				warn("[Ultimate] " .. def.look .. ":", err)
			end
			return
		end
		-- a dark stage under the effects, and a light in the guardian's colour over it
		local mid = origin:Lerp(x.center, 0.65)
		U.disc(mid, 10, 42, x.time + 0.1, Color3.fromRGB(20, 14, 44):Lerp(def.c2, 0.08), { mat = Enum.Material.SmoothPlastic, t0 = 0.2, hold = 0.82, grow = 0.16, h = 0.1, y = 0.33 })
		U.ground(mid, V.ring, x.hue, 20, 98, x.time + 0.1, { hold = 0.8, res = 512, y = 0.45, alpha = 0.72, bright = 1.2 })
		U.glow(mid + UP * 20, x.hue:Lerp(Color3.new(1, 1, 1), 0.2), 36, 1.6, x.time)
		local fn = MOVES[guardianId]
		local ok, err = pcall(fn, x)
		if not ok then
			warn("[Ultimate] " .. guardianId .. ":", err)
		end
		-- each awakening puts more of the guardian's own element around the stage
		if stage >= 2 then
			for i = 1, x.low and 3 or 2 + stage do
				local p = U.polar(mid, i / (2 + stage) * math.pi * 2 + 0.4, 34)
				U.beam(p, 24 + stage * 7, 2.4 + stage * 0.5, x.time - 0.3, i % 2 == 0 and x.hue or def.c1, { from = 0.3, hold = 0.7, alpha = 0.5 })
				U.ground(p, V.seal, x.hue, 4, 7 + stage, x.time - 0.3, { spin = 90, hold = 0.7, alpha = 0.3 })
			end
		end
		StrikeFx.Grand.ult(x, ult)
		if encore then
			second(x, def, ult, player, stage)
		end
	end)
end

-- Load a guardian's props the moment it is in hand, so its first ultimate never shows an empty stage.
local NEEDS = {
	monk = { "palm" }, frost = { "icecluster" }, bloom = { "arrow" }, storm = { "drum" }, colossus = { "spire", "mountain" },
	solar = { "sun" }, lunar = { "moon" }, celestial = { "dragonhead" }, asura = { "blade" },
	varekh1 = { "voiddome" }, varekh2 = { "voiddome", "thorn", "halowheel" }, varekh3 = { "voiddome", "darksun", "halowheel" },
	caldrith1 = { "voiddome", "ruinpillar", "ruinarch", "tide1" }, caldrith2 = { "voiddome", "ruinpillar", "ruinarch", "tide2" }, caldrith3 = { "voiddome", "ruinpillar", "ruinarch", "tide3" },
	caldrith4 = { "voiddome", "ruinpillar", "ruinarch", "tide4", "brokenmoon" }, caldrith5 = { "voiddome", "ruinpillar", "ruinarch", "tide1", "tide2", "tide3", "tide4", "tide5", "brokenmoon" },
	salvation1 = { "voiddome", "bigclock", "skyglass", "accretion", "eclipse1", "eclipse2", "eclipse3", "salvfang", "skygear", "salvmeteor", "otherworld" },
	varekh4 = { "voiddome", "vowsword" }, varekh5 = { "voiddome", "dawnsword", "halowheel", "voidcube", "darksun" },
	prism = { "icecluster" }, wyrm = { "icecluster", "dragonhead" }, chrono = { "blade" }, eclipse = { "blade", "sun" },
}
for i = 2, 5 do
	NEEDS["salvation" .. i] = NEEDS.salvation1
end
local loaded = {}
local function preload()
	local def = me:GetAttribute("Guardian") and Cosmetics.GuardianDef(me)
	local id = def and (def.look or def.id)
	if not id or loaded[id] then
		return
	end
	loaded[id] = true
	Impact.Warm()
	if id == "salvation" or id == "varekh" then
		Fx.Fetch({ Icons.Film.blackhole, Icons.Film.vortex }) -- they fill the view
	end
	local list = { ReplicatedStorage.Assets.Guardians:FindFirstChild(id) }
	for _, n in ipairs(NEEDS[id] or {}) do
		table.insert(list, ReplicatedStorage.Assets.Ult:FindFirstChild(n))
	end
	task.spawn(function()
		pcall(function()
			ContentProvider:PreloadAsync(list)
		end)
	end)
end

-- Full bar: sparks rise around anyone whose ultimate is ready ----------------------------------------------
local glows = {} -- [player] = { objects }
local function refreshGlow(player)
	local two = Moves.Over(player:GetAttribute("Guardian")) -- (half a bar is already an ultimate there)
	local full = (player:GetAttribute("Ult") or 0) >= (two and two.half or Config.Ult.max)
	local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local have = glows[player]
	if have and (not full or have.hrp ~= hrp) then
		for _, o in ipairs(have) do
			o:Destroy()
		end
		glows[player] = nil
		have = nil
	end
	if full and hrp and not have then
		local def = Cosmetics.GuardianDef(player)
		local a = Instance.new("Attachment")
		a.Position = Vector3.new(0, -2.6, 0)
		a.Parent = hrp
		local list = { a, hrp = hrp }
		for i, tex in ipairs({ V.streak, V.gleam }) do
			local e = Instance.new("ParticleEmitter")
			e.Texture = tex
			e.Color = ColorSequence.new(def.c1, def.c2)
			e.LightEmission, e.LightInfluence = 0.8, 0
			e.Rate = i == 1 and 16 or 7
			e.Lifetime = NumberRange.new(0.5, 0.9)
			e.Speed = NumberRange.new(7, 12)
			e.SpreadAngle = Vector2.new(8, 8)
			e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(0.4, i == 1 and 1.5 or 0.9), NumberSequenceKeypoint.new(1, 0) })
			e.Transparency = NumberSequence.new(0.25, 1)
			e.Shape = Enum.ParticleEmitterShape.Cylinder
			if i == 1 then
				e.Rotation = NumberRange.new(90)
				e.Orientation = Enum.ParticleOrientation.VelocityParallel
			end
			e.Parent = a
		end
		glows[player] = list
	end
end

local function watch(player)
	player:GetAttributeChangedSignal("Ult"):Connect(function()
		refreshGlow(player)
	end)
	player:GetAttributeChangedSignal("Guardian"):Connect(function()
		local have = glows[player]
		if have then
			for _, o in ipairs(have) do
				o:Destroy()
			end
			glows[player] = nil
		end
		refreshGlow(player)
	end)
	player.CharacterAdded:Connect(function(char)
		char:WaitForChild("HumanoidRootPart", 8)
		refreshGlow(player)
	end)
	refreshGlow(player)
end

-- A film of its own with the caster in it, on this screen only: the evolution of a guardian. Returns its clock, or nil if
-- it cannot be shown now (no body, no camera work wanted, something else is playing).
function Ultimate.Scene(def, stage, time, fn)
	local char = me.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp or current or State.casting or State.showing or State.data and State.data.settings.ultCam == false then
		return nil
	end
	local look = hrp.CFrame.LookVector * Vector3.new(1, 0, 1)
	local dir = look.Magnitude > 0.1 and look.Unit or -Vector3.zAxis
	local ult = { solo = true, reach = 10, radius = 16, time = time, cam = { 24, 12, 24, 6 } }
	local x = scene(me, char, hrp, def, ult, stage, Fx.Ground(hrp.Position), dir, time, 0)
	Cosmetics.Hide(me, time - 0.2)
	startMine(x, def, ult)
	local ok, err = pcall(fn, x)
	if not ok then
		warn("[Ultimate] scene:", err)
		finish(x)
	end
	return x
end

function Ultimate.Start()
	build()
	State.On("Fx:Ult", play)
	State.On("Fx:UltReady", function()
		local hrp = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
		local def = Cosmetics.GuardianDef(me)
		Sound.Play("ult_ready", 1, 0.6)
		if hrp then
			local g = Fx.Ground(hrp.Position)
			U.ground(g, V.ring, def.c1, 4, 22, 0.6, {})
			U.ground(g, V.rays, def.c2, 6, 20, 0.7, { spin = 60 })
			Fx.Burst(hrp.Position, { tex = V.gleam, c1 = def.c1, c2 = def.c2, size = 1.2, count = 14, speed = 22, life = 0.7, gravity = 8 })
		end
	end)
	me:GetAttributeChangedSignal("Guardian"):Connect(preload)
	me:GetAttributeChangedSignal("GuardianStage"):Connect(preload)
	preload()
	me.CharacterRemoving:Connect(function()
		if current then
			finish(current)
		end
	end)
	for _, p in ipairs(Players:GetPlayers()) do
		task.spawn(watch, p)
	end
	Players.PlayerAdded:Connect(watch)
	Players.PlayerRemoving:Connect(function(p)
		glows[p] = nil
	end)
end

return Ultimate
