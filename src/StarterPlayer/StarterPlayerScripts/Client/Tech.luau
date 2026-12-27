-- StarterPlayer.StarterPlayerScripts.Client.Tech (ModuleScript)
-- Plays techniques for everyone nearby: hand seals, the charge in the caster's hands, the eye cut-in
-- for the great ones, the effect itself (TechFxA / TechFxB) and the auras of timed techniques.
-- Damage, cooldowns and hit timing belong to the server.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local State = require(script.Parent.State)
local Sound = require(script.Parent.Sound)
local K = require(script.Parent.UIKit)
local Fx = require(script.Parent.Fx)
local Night = require(script.Parent.Night)
local U = require(script.Parent.UltKit)
local CharAnim = require(script.Parent.CharAnim)
local Cosmetics = require(script.Parent.Cosmetics)
local Enemies = require(script.Parent.Enemies)
local Portrait = require(script.Parent.Portrait)
local Shapes = require(script.Parent.Shapes)
local Epic = require(script.Parent.Epic)
local Gear = require(script.Parent.Gear)
local Impact = require(script.Parent.Impact)
local new = K.new
local V, UP, WHITE = U.V, U.UP, U.WHITE

local Tech = { ready = {} } -- ready[id] = os.clock() when usable again (display only)
local me = Players.LocalPlayer
local MOVES = {}
for _, name in ipairs({ "TechFxA", "TechFxB", "VarekhTech", "CaldrithTech", "SalvTech" }) do
	for id, fn in pairs(require(script.Parent[name])) do
		MOVES[id] = fn
	end
end
local live = {} -- [userId] = the cast being charged
local ui

local function u2(a, b, c, d)
	return UDim2.new(a, b, c, d)
end

-- Eye cut-in: a thin band across the screen with your own face, eyes lit in the technique's colour ----------
local function build()
	local root = K.root("TechCut", 19)
	ui = { root = root }
	local band = new("Frame", { BackgroundColor3 = Color3.fromRGB(12, 8, 28), Size = u2(1, 8, 0.2, 0), Position = u2(-1.1, 0, 0.27, 0), ClipsDescendants = true, Visible = false, BorderSizePixel = 0, Parent = root })
	ui.band = band
	ui.grad = new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.15), NumberSequenceKeypoint.new(0.6, 0), NumberSequenceKeypoint.new(1, 0.5) }), Parent = band })
	ui.speed = new("ImageLabel", { BackgroundTransparency = 1, Image = V.streak, ImageTransparency = 0.4, Size = u2(2, 0, 1.6, 0), Position = u2(-0.5, 0, -0.3, 0), ScaleType = Enum.ScaleType.Stretch, Parent = band })
	ui.lineA = new("Frame", { Size = u2(1, 0, 0, 4), BorderSizePixel = 0, ZIndex = 4, Parent = band })
	ui.lineB = new("Frame", { Size = u2(1, 0, 0, 4), Position = u2(0, 0, 1, -4), BorderSizePixel = 0, ZIndex = 4, Parent = band })
	ui.face, ui.world, ui.cam = Portrait.Viewport(band, { Size = u2(0.42, 0, 2.6, 0), Position = u2(0.02, 0, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), ZIndex = 2 })
	ui.eyes = {}
	for i = 1, 2 do
		ui.eyes[i] = new("ImageLabel", { BackgroundTransparency = 1, Image = V.gleam, Size = UDim2.fromOffset(70, 70), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 3, Parent = band })
	end
	ui.name = K.text({ Parent = band, Text = "", Size = u2(0.5, 0, 0.62, 0), Position = u2(0.46, 0, 0.12, 0), TextXAlignment = Enum.TextXAlignment.Left, MaxSize = 74, ZIndex = 5 }, 4.5)
	ui.sub = K.text({ Parent = band, Text = "", Size = u2(0.5, 0, 0.24, 0), Position = u2(0.462, 0, 0.7, 0), TextXAlignment = Enum.TextXAlignment.Left, MaxSize = 26, ZIndex = 5 }, 2.5)
end

local function cutIn(tech, char)
	local seen = Portrait.Face(ui.face, ui.world, ui.cam, char)
	ui.face.Visible = seen
	-- tight on the eyes
	local head = seen and ui.world:FindFirstChildWhichIsA("Model") and ui.world:FindFirstChildWhichIsA("Model"):FindFirstChild("Head")
	if head then
		local f = head.CFrame
		ui.cam.FieldOfView = 26
		ui.cam.CFrame = CFrame.lookAt((f * CFrame.new(0, 0.12, -4)).Position, (f * CFrame.new(0, 0.12, 0)).Position)
	end
	ui.name.Text = tech.name
	ui.sub.Text = tech.source == "own" and "EVOLUTION " .. tech.form or Config.Elements[tech.element].name:upper() .. (tech.source == "eye" and " ART" or " TECHNIQUE")
	ui.sub.TextColor3 = tech.c1:Lerp(WHITE, 0.4)
	ui.speed.ImageColor3 = tech.c1
	ui.band.BackgroundColor3 = tech.c2:Lerp(Color3.fromRGB(10, 6, 24), 0.75)
	ui.lineA.BackgroundColor3, ui.lineB.BackgroundColor3 = tech.c1, tech.c1
	ui.band.Visible = true
	for i, e in ipairs(ui.eyes) do
		e.ImageColor3 = tech.c1
		e.Position = u2(0.23 + (i == 1 and -0.028 or 0.028), 0, 0.5, 0)
	end
	Fx.Run(0.62, function(a)
		local t = a * 0.62
		local x = t < 0.12 and -1.1 * (1 - Fx.Out(t / 0.12)) or (t > 0.5 and 1.1 * ((t - 0.5) / 0.12) ^ 2 or 0)
		ui.band.Position = u2(x, -4, 0.27, 0)
		ui.speed.Position = u2(-0.6 + a * 0.5, 0, -0.3, 0)
		local glint = 40 + 60 * math.abs(math.sin(math.min(1, t / 0.3) * math.pi))
		for _, e in ipairs(ui.eyes) do
			e.Size = UDim2.fromOffset(glint * 1.6, glint)
			e.Visible = seen
		end
	end, function()
		ui.band.Visible = false
	end)
end

-- Pushes your own character forward for a dash technique ---------------------------------------------------------
local function dash(hrp, dir, dist, seconds)
	local start = os.clock()
	local conn
	conn = RunService.Heartbeat:Connect(function()
		if not hrp.Parent or os.clock() - start > seconds then
			conn:Disconnect()
			if hrp.Parent then
				hrp.AssemblyLinearVelocity = Vector3.new(dir.X * 12, math.min(0, hrp.AssemblyLinearVelocity.Y), dir.Z * 12)
			end
			return
		end
		hrp.AssemblyLinearVelocity = Vector3.new(dir.X * dist / seconds, 1, dir.Z * dist / seconds)
	end)
end

local CAST = { void = "eye", time = "eye", eclipse = "eye", ice = "water", abyss = "water" } -- the breath before it, of those that have none of their own
local CHARGE = { -- body pose while charging, and on release
	gust_barrage = { nil, "push" }, spiral_core = { "palmCharge", "palmDrive" }, grand_spiral = { "overhead", "throw" }, gale_star = { "overhead", "throw" },
	ember_volley = { nil, "breath" }, blaze_orb = { nil, "breath" }, flame_dragon = { nil, "breath" }, inferno_tide = { nil, "breath" },
	thunder_palm = { "palmCharge", "palmDrive" }, arc_chain = { nil, "command" }, storm_mantle = { "power" }, heaven_bolt = { "overhead", "throw" },
	bubble_prison = { nil, "command" }, tidal_serpent = { nil, "command" }, tsunami_wave = { nil, "push" },
	rising_spires = { nil, "ground" }, stone_bulwark = { nil, "ground" }, boulder_crash = { nil, "push" },
	eclipse_flame = { "command" }, moon_illusion = { "command" }, void_rift = { "command" }, heaven_repulsion = { "palmCharge", "push" }, gravity_star = { "overhead", "throw" }, black_orbs = { "power" },
	mirror_clones = { nil, nil }, hundred_palm = { "palmCharge", "palms" }, crimson_overdrive = { "power" }, zen_mode = { "meditate" },
	vk_step = { nil, "slash1" }, vk_halo = { "overhead", "throw" }, vk_thorns = { nil, "ground" }, vk_thread = { "command", "fanOut" }, vk_sun = { "overhead", "throw" }, vk_wing = { "power", "fanOut" },
	vk_lance = { "palmCharge", "thrust" }, vk_siphon = { "command", "power" }, vk_mark = { "command" }, vk_dawn = { "palmCharge", "sweep" }, vk_six = { "raiseSky", "ground" }, vk_blacksun = { "overhead", "throw" },
}

-- What a bearer and his guardian do together, blow for blow: { when it starts, the move, the seconds of its hits, its end }
-- (seconds as in the technique's own hits: 0 is the end of the charge)
local TOGETHER = {
	cd_thrust = { { -0.24, "cd_lunge", { 0.05 }, 0.85 } },
	cd_undertow = { { -0.26, "cd_lunge", { 0.05 }, 0.36 }, { 0.36, "cd_rise", { 0.62 }, 1.25 } },
	cd_mire = { { -0.42, "cd_sling", { 0.04 }, 0.95 } },
	cd_falling = { { -0.2, "cd_somer", { 0.24 }, 0.42 }, { 0.36, "cd_somer", { 0.74 }, 0.92 }, { 0.88, "cd_somer", { 1.26 }, 2 } },
	cd_wave = { { -0.5, "cd_rise", { 0.06 }, 0.62 }, { 0.62, "cd_heave", { 1.05 }, 1.9 } },
	cd_kneel = { { -0.95, "cd_kneel", { -0.62, 0.02 }, 1.5 } },
	cd_moonwake = { { -0.3, "cd_cutR", { 0.05 }, 0.17 }, { 0.17, "cd_cutL", { 0.3 }, 0.46 }, { 0.44, "cd_heave", { 0.72 }, 1.5 } },
	cd_moon = { { -0.6, "cd_call", { 0.1, 1.85 }, 2.4 } },
	cd_relent = { { -0.34, "cd_somer", { 0.3 }, 0.42 }, { 0.42, "cd_somer", { 0.74 }, 0.86 }, { 0.86, "cd_somer", { 1.16 }, 1.26 }, { 1.26, "cd_somer", { 1.56 }, 1.8 }, { 1.8, "cd_somer", { 2.4 }, 3.2 } },
	cd_horizon = { { -0.46, "cd_cutR", { 0.05 }, 1.2 } },
	cd_seven = { { -0.6, "cd_call", { 0.1, 1.7 }, 2.4 } },
	cd_hollow = { { -0.9, "cd_kneel", { -0.55, 0.28 }, 1.1 }, { 1.7, "cd_somer", { 2.6 }, 3.5 } },
}
for i = 1, 5 do -- Forgotten Salvation does the same seven things in every form, only larger
	for id, list in pairs({
		sv_break = { { -0.5, "sv_break", { 0.03, 1.78 }, 2.5 } }, sv_rain = { { -0.62, "sv_call", { 0.02, 0.5 }, 2 } }, sv_leap = { { -0.34, "sv_leap", { 1.02 }, 2.15 } },
		sv_second = { { -0.3, "sv_second", { 0.05, 0.5 }, 1.4 } }, sv_reality = { { -0.7, "sv_reality", { 0.1, 0.5, 0.9, 1.95 }, 3.2 } }, sv_over = { { -0.8, "sv_sky", { 0.12, 3.05 }, 3.6 } },
		sv_ourselves = { { -1.35, "sv_ourselves", { 0.06 }, 2.25 } },
	}) do
		TOGETHER[id .. i] = list
	end
end

function Tech.PoseFor(id)
	return CHARGE[id]
end

local function play(userId, id, origin, dir, center, points)
	local tech = Config.TechById[id]
	local player = Players:GetPlayerByUserId(userId)
	local char = player and player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not tech or not hrp then
		return
	end
	local mine = player == me
	local x = {
		char = char, hrp = hrp, player = player, tech = tech, c1 = tech.c1, c2 = tech.c2, hue = Fx.Vivid(tech.c1, tech.c2), mine = mine, low = Fx.Low(), t = -tech.charge,
		origin = origin, dir = dir, right = Vector3.new(-dir.Z, 0, dir.X), center = center or origin + dir * 14, points = points, def = Cosmetics.GuardianDef(player),
	}
	live[userId] = x
	if mine and tech.source == "own" then
		Impact.Warm()
	end
	function x.at(t, fn)
		Fx.After(t - x.t, function()
			if not x.cancelled then
				fn()
			end
		end)
	end
	function x.sound(name, pitch, volume)
		U.sound(x, name, pitch, volume)
	end
	function x.shake(n)
		local d = (workspace.CurrentCamera.CFrame.Position - x.center).Magnitude
		Fx.Shake(n * (mine and 0.8 or 0.4) * math.clamp(1.3 - d / 120, 0, 1))
	end
	-- the great techniques may light up the rim of the screen; the quick ones come too often for that
	function x.flash(color, alpha, life)
		if mine and tech.big then
			Epic.Edge(color, math.clamp(alpha, 0, 1) * 0.5, life + 0.25)
		end
	end
	function x.impact() end
	function x.hitStop(seconds)
		if mine and tech.big and not x.low then
			Fx.HitStop(seconds)
		end
	end
	function x.anim(name, speed)
		CharAnim.Play(char, name, speed or 1)
	end
	-- the caster's leading hand, and the space above the head
	local hand = char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm") or hrp
	function x.hand()
		return hand.Parent and hand.Position or hrp.Position
	end
	function x.over(y)
		return hrp.Position + UP * (y or 9)
	end
	function x.ahead(n, y)
		return x.origin + dir * n + UP * (y or 0)
	end
	Fx.Run(tech.charge + tech.time + 0.6, function(_, dt)
		x.t += dt
	end, function()
		if live[userId] == x then
			live[userId] = nil
		end
	end)

	if mine then
		hrp.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + dir)
		Tech.ready[id] = os.clock() + (State.TechCooldown and State.TechCooldown(tech) or tech.cooldown)
		State.Emit("TechUsed", id)
		-- night falls: deep for the great techniques, dusk for the quick ones
		Night.Fall("tech", { dim = tech.big and 0.44 or 0.54, tint = WHITE:Lerp(x.c1, 0.16), sky = x.c2, sat = 0.06, contrast = 0.1 }, tech.charge + math.clamp(tech.time, 0.5, 3))
	end
	-- seals first, then the charge pose
	local pose = CHARGE[id] or {}
	local seals = tech.seals or 0
	if seals > 0 then
		local n = math.min(3, seals)
		local len = CharAnim.Anims["seal" .. n].len
		CharAnim.Play(char, "seal" .. n, len / math.max(0.12, math.min(len, tech.charge)))
		for i = 1, n do
			x.at(-tech.charge + (i - 0.5) * math.min(tech.charge, len) / n, function()
				local p = hrp.Position + dir * 1.6 + UP * 0.4
				U.sprite(p, V.gleam, x.c1, 1, 5, 0.18, { spin = 40, bright = 1.6 })
				Fx.Burst(p, { tex = V.gleam, c1 = x.c1, c2 = WHITE, size = 0.5, count = 3, speed = 10, life = 0.25 })
				x.sound("cast_gesture", 1 + i * 0.08, 0.4)
			end)
		end
	end
	if pose[1] then
		if seals > 0 and tech.charge > 0.5 then
			x.at(-tech.charge * 0.55, function()
				x.anim(pose[1])
			end)
		elseif seals == 0 then
			x.anim(pose[1])
		end
	end
	if tech.big then
		if mine then
			cutIn(tech, char)
		end
	else
		Fx.Number(hrp.Position + UP * 3.6, tech.name, x.c1:Lerp(WHITE, 0.3), 0.85)
	end
	x.sound("cast_" .. (CAST[tech.style] or tech.style or tech.element), 1, 0.5)
	-- the guardian joins in
	local both = TOGETHER[id]
	if both then
		for _, m in ipairs(both) do
			x.at(m[1], function()
				local hits = {}
				for i, t in ipairs(m[3]) do
					hits[i] = t - m[1]
				end
				local o = { hits = hits, hit = hits[1], beat = 0, total = m[4] - m[1], style = x.def and x.def.look or x.def and x.def.id }
				Gear.Draw(char, o.total + 0.4)
				CharAnim.Play(char, m[2], 1, o)
				Cosmetics.Act(player, m[2], 1, table.clone(o))
			end)
		end
	end
	local act = both and "" or tech.projectile and "hold" or (tech.dash and "lunge") or (tech.big and "cast") or "raise"
	if both then
		act = nil
	elseif act == "lunge" then
		x.at(-0.02, function()
			Cosmetics.Act(player, act)
		end)
	else
		Cosmetics.Act(player, act, act == "hold" and 0.68 / math.max(0.3, tech.charge) or act == "cast" and 0.78 / math.max(0.4, tech.charge + 0.1) or 1.4)
	end
	local fn = MOVES[id]
	if fn and fn.charge then
		pcall(fn.charge, x)
	elseif tech.charge > 0.2 then
		U.gather(hrp.Position + dir * 1.4, 5, tech.charge * 0.7, { c1 = x.c1, c2 = WHITE, rate = 22, width = 0.07 })
	end
	if tech.charge >= 0.3 then
		Epic.Charge(hrp.Position, tech.charge, { c1 = x.c1, c2 = x.c2, r = tech.big and 10 or 6, power = tech.big and 2 or 1, mine = mine })
		if tech.big then
			U.sound(x, "riser", math.clamp(2.9 / tech.charge, 0.8, 2.2), 0.55, tech.charge + 0.05)
		end
	end
	Cosmetics.Quiet(player, tech.charge + tech.time + 0.3)
	Epic.Land(x)
	x.at(0, function()
		if not hrp.Parent then
			return
		end
		if tech.leap then
			-- he really goes there: over whatever is in between, to where there is ground
			if mine and not hrp.Anchored then
				local to = x.center - origin
				local far = math.max(0, Vector3.new(to.X, 0, to.Z).Magnitude - 3)
				if far > 2 and Fx.Grounded(origin + dir * far) then
					x.at(tech.leap[1], function()
						dash(hrp, dir, far, tech.leap[2] - tech.leap[1])
					end)
				end
			end
		elseif tech.dash then
			if mine and not hrp.Anchored then
				dash(hrp, dir, tech.dash, 0.17)
			end
		elseif not tech.aim then
			x.origin = Vector3.new(hrp.Position.X, origin.Y, hrp.Position.Z)
		end
		if pose[2] then
			x.anim(pose[2])
		end
		x.sound(tech.voice or tech.id, 1, 0.65)
		if fn then
			local ok, err = pcall(fn.main, x)
			if not ok then
				warn("[Tech] " .. id .. ":", err)
			end
		end
	end)
end

-- Auras of timed techniques ------------------------------------------------------------------------------------
local auras = {} -- [player] = { [attr] = { objects } }
local AURA = {
	BuffStorm = "storm_mantle", BuffRage = "crimson_overdrive", BuffZen = "zen_mode",
}
local function setAura(player, attr)
	auras[player] = auras[player] or {}
	local have = auras[player][attr]
	if have then
		for _, o in ipairs(have) do
			o:Destroy()
		end
		auras[player][attr] = nil
	end
	local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not hrp or not player:GetAttribute(attr) then
		return
	end
	local tech = Config.TechById[AURA[attr]]
	local list = {}
	local a = Instance.new("Attachment")
	a.Position = Vector3.new(0, -2.2, 0)
	a.Parent = hrp
	table.insert(list, a)
	local tex = attr == "BuffStorm" and V.bolt or attr == "BuffRage" and V.flame or V.leaf
	local e = Cosmetics.Emitter(a, tex, tech.c1, tech.c2, {
		Rate = attr == "BuffStorm" and 26 or 20, Lifetime = NumberRange.new(0.3, 0.7), Speed = NumberRange.new(4, 9), SpreadAngle = Vector2.new(30, 30), Acceleration = Vector3.new(0, attr == "BuffZen" and 3 or 12, 0),
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(0.4, 1.5), NumberSequenceKeypoint.new(1, 0) }), Transparency = NumberSequence.new(0.3, 1), Rotation = NumberRange.new(-60, 60),
	})
	e.Shape = Enum.ParticleEmitterShape.Cylinder
	local hl = Instance.new("Highlight")
	hl.OutlineColor, hl.FillColor, hl.OutlineTransparency, hl.FillTransparency = tech.c1, tech.c2, 0.25, attr == "BuffRage" and 0.72 or 0.86
	hl.DepthMode = Enum.HighlightDepthMode.Occluded
	hl.Adornee = player.Character
	hl.Parent = player.Character
	table.insert(list, hl)
	auras[player][attr] = list
end

-- Black Orbs circling a caster
local orbs = {} -- [player] = { parts }
local function setOrbs(player)
	local n = player:GetAttribute("BuffOrbs") and (player:GetAttribute("Orbs") or 0) or 0
	local list = orbs[player] or {}
	orbs[player] = list
	while #list > n do
		table.remove(list):Destroy()
	end
	while #list < n do
		local p = Shapes.New("bead")
		p.Material, p.Color = Enum.Material.SmoothPlastic, Color3.fromRGB(14, 6, 24)
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.Size = Vector3.new(1.5, 1.5, 1.5)
		local g = Instance.new("BillboardGui")
		g.Size, g.LightInfluence = UDim2.fromScale(3.4, 3.4), 0
		local im = Instance.new("ImageLabel")
		im.BackgroundTransparency, im.Size, im.Image, im.ImageColor3, im.ImageTransparency = 1, UDim2.fromScale(1, 1), V.ring, Color3.fromRGB(190, 120, 255), 0.1
		im.Parent = g
		g.Parent = p
		p.Parent = workspace.ClientFx
		table.insert(list, p)
	end
end

local function watch(player)
	for attr in pairs(AURA) do
		player:GetAttributeChangedSignal(attr):Connect(function()
			setAura(player, attr)
		end)
	end
	player:GetAttributeChangedSignal("Orbs"):Connect(function()
		setOrbs(player)
	end)
	player:GetAttributeChangedSignal("BuffOrbs"):Connect(function()
		setOrbs(player)
	end)
end

function Tech.Remaining(id)
	return math.max(0, (Tech.ready[id] or 0) - os.clock())
end

function Tech.Start()
	build()
	for id, fn in pairs(MOVES) do
		if type(fn) == "function" then
			MOVES[id] = { main = fn }
		end
	end
	State.On("Fx:Tech", play)
	State.On("Fx:TechCancel", function(userId)
		local x = live[userId]
		if x then
			x.cancelled = true
			live[userId] = nil
		end
	end)
	State.On("Fx:TechCool", function(id, seconds)
		if id == "all" then
			table.clear(Tech.ready)
		else
			Tech.ready[id] = os.clock() + seconds
		end
		State.Emit("TechUsed", id)
	end)
	State.On("Fx:TechBurst", function(userId, id, pos)
		local x = live[userId]
		local tech = Config.TechById[id]
		local fn = MOVES[id]
		if fn and fn.burst then
			local player = Players:GetPlayerByUserId(userId)
			x = x and x.tech == tech and x or { c1 = tech.c1, c2 = tech.c2, hue = Fx.Vivid(tech.c1, tech.c2), tech = tech, mine = player == me, low = Fx.Low(), center = pos, dir = Vector3.new(0, 0, -1), t = 0, shake = Fx.Shake, sound = Sound.Play, flash = function() end, impact = function() end, hitStop = function() end, at = Fx.After }
			x.stopped = true
			x.center = pos
			pcall(fn.burst, x, pos)
			local b = tech.burst
			if b then
				Fx.After((b.ticks or 0) * (b.every or 0), function()
					Epic.Blow(pos, { style = tech.style or tech.element, c1 = x.c1, c2 = x.c2, r = b.r * 0.65, power = tech.big and 3 or 2, mine = x.mine })
				end)
			end
		end
	end)
	State.On("Fx:TechArc", function(userId, id, points)
		local tech = Config.TechById[id]
		for i = 1, #points - 1 do
			Fx.After((i - 1) * 0.09, function()
				Fx.Bolt(points[i] + UP * (i == 1 and 0 or 2.4), points[i + 1] + UP * 2.4, tech.c1, tech.c2, 0.42, 1.7, 2.2)
				Fx.Impact(points[i + 1] + UP * 2.4, 5, tech.c1, tech.c2, { tex = V.bolt, smoke = false })
				-- each leap is answered from the sky
				local hue = Fx.Vivid(tech.c1, tech.c2)
				U.sprite(points[i + 1] + UP * 13, U.F.strike, hue, 28, 28, 0.42, { wide = 0.7, bright = 2.8, hot = 1, z = 0.5 })
				U.sprite(points[i + 1] + UP * 3, U.F.arcs, hue, 11, 19, 0.46, { bright = 2.6, hot = 1, z = 2, rot = i * 70 })
				U.ground(points[i + 1], V.fissure, tech.c2, 6, 12, 0.7, { hold = 0.3 })
			end)
		end
	end)
	State.On("Fx:TechOrb", function(userId, pos)
		local player = Players:GetPlayerByUserId(userId)
		local list = player and orbs[player]
		local from = list and list[#list] and list[#list].Position or pos + UP * 8
		local col = Config.TechById.black_orbs
		local t = U.trail(col.c1, col.c2, 1.6, 0.25)
		U.sphere(function(a)
			local p = from:Lerp(pos + UP * 2, a * a)
			t.move(p)
			return p
		end, 1.5, 1.5, 0.16, Color3.fromRGB(14, 6, 24), { mat = Enum.Material.SmoothPlastic, t0 = 0, t1 = 0 })
		Fx.After(0.16, function()
			t.kill()
			U.sphere(pos + UP * 2, 2, 9, 0.3, col.c1, { mat = U.FIELD, t0 = 0 })
			U.sprite(pos + UP * 2, V.shatter, col.c1, 5, 13, 0.3, {})
			Fx.Impact(pos + UP * 2, 5, col.c1, col.c1, { smoke = false, flash = 0.7 })
		end)
	end)
	State.On("Fx:TechPrison", function(userId, id, pos, radius, seconds)
		local fn = MOVES[id]
		if fn and fn.prison then
			local tech = Config.TechById[id]
			fn.prison({ c1 = tech.c1, c2 = tech.c2, hue = Fx.Vivid(tech.c1, tech.c2), low = Fx.Low() }, pos, radius, seconds)
		end
	end)
	State.On("Fx:TechBurn", function(id, target, seconds)
		local tech = Config.TechById[id]
		local dark = id == "eclipse_flame"
		local acc = 0
		Fx.Run(seconds, function(_, dt)
			local e = Enemies.Get(target)
			if not e then
				return
			end
			acc += dt * (Fx.Low() and 6 or 14)
			while acc >= 1 do
				acc -= 1
				local r = e.def.radius
				Fx.Burst(e.pos + Vector3.new(U.rnd(-r, r) * 0.6, U.rnd(0, e.def.height * 0.7), U.rnd(-r, r) * 0.6), { tex = V.flame, c1 = dark and Color3.fromRGB(20, 6, 30) or tech.c1, c2 = dark and Color3.fromRGB(86, 20, 120) or tech.c2, emit = dark and 0 or 0.8, size = 1.6 + r * 0.3, count = 1, speed = 4, life = 0.5, gravity = 14 })
			end
		end)
	end)
	State.On("Fx:CloneStrike", function(userId, n, pos, radius)
		if MOVES.mirror_clones.strike then
			MOVES.mirror_clones.strike(userId, n, pos, radius)
		end
	end)
	State.On("Fx:Swap", function(userId, from, dir)
		local player = Players:GetPlayerByUserId(userId)
		if player == me then
			Tech.ready.log_swap = os.clock() + Config.TechById.log_swap.cooldown
			State.Emit("TechUsed", "log_swap")
		end
		MOVES.log_swap.main({ from = from, dir = dir, player = player })
	end)
	for _, p in ipairs(Players:GetPlayers()) do
		watch(p)
	end
	Players.PlayerAdded:Connect(watch)
	Players.PlayerRemoving:Connect(function(p)
		for _, o in ipairs(orbs[p] or {}) do
			o:Destroy()
		end
		orbs[p], auras[p] = nil, nil
	end)
	RunService.RenderStepped:Connect(function()
		local now = os.clock()
		for player, list in pairs(orbs) do
			local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
			for i, p in ipairs(list) do
				p.CFrame = hrp and CFrame.new(U.polar(hrp.Position, now * 1.8 + i / 6 * math.pi * 2, 5, 1.4 + math.sin(now * 2 + i) * 0.7)) or CFrame.new(0, -4000, 0)
			end
		end
	end)
end

return Tech
