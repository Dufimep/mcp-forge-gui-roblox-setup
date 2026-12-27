-- StarterPlayer.StarterPlayerScripts.Client.WrathFx (ModuleScript)
-- Wrath, seen and heard: it doubles both of them up, gets out with a roar, and as long as it lasts knight and bearer burn
-- in black fire with a lit edge, and he throws himself at the nearest foe by himself. What it does is the server's
-- business (WrathService); the picture follows the attribute WrathUntil, so whoever comes later sees it too.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Moves = require(ReplicatedStorage.Shared.Moves)
local Fx = require(script.Parent.Fx)
local U = require(script.Parent.UltKit)
local K = require(script.Parent.VarekhKit)
local C = require(script.Parent.CaldrithKit)
local State = require(script.Parent.State)
local Sound = require(script.Parent.Sound)
local CharAnim = require(script.Parent.CharAnim)
local Cosmetics = require(script.Parent.Cosmetics)
local Epic = require(script.Parent.Epic)
local Impact = require(script.Parent.Impact)
local Night = require(script.Parent.Night)
local Gear = require(script.Parent.Gear)
local V, F, STILL, UP, rnd, polar = U.V, U.F, U.STILL, U.UP, U.rnd, U.polar

local WrathFx = {}
local me = Players.LocalPlayer
local on = {} -- [player] = what burns

local function left(player)
	return (player:GetAttribute("WrathUntil") or 0) - workspace:GetServerTimeNow()
end
function WrathFx.Active(player)
	return on[player or me] ~= nil
end

local function scene(player, at)
	local mine = player == me
	return { low = Fx.Low(), mine = mine, center = at, shake = function(n)
		local d = (workspace.CurrentCamera.CFrame.Position - at).Magnitude
		Fx.Shake(n * (mine and 1 or 0.4) * math.clamp(1.3 - d / 120, 0, 1))
	end, flash = function() end, impact = function() end, hitStop = function(s)
		if mine then
			Fx.HitStop(s)
		end
	end }
end

-- the black outline of a figure: one Highlight for the bearer, one for the knight
local function shade(model, ink, fill)
	local h = Instance.new("Highlight")
	h.DepthMode = Enum.HighlightDepthMode.Occluded
	h.FillColor, h.OutlineColor = Color3.fromRGB(6, 2, 14), ink.hue
	h.FillTransparency, h.OutlineTransparency = 1, 1
	h.Adornee, h.Parent = model, model
	return { h = h, fill = fill }
end
-- eyes that leave a line of light behind them
local function eyes(part, where, size, ink)
	local a = Instance.new("Attachment")
	a.Position = where
	a.Parent = part
	local e = Instance.new("ParticleEmitter")
	e.Texture, e.LightEmission, e.LightInfluence, e.Brightness = V.gleam, 1, 0, 3
	e.Color = ColorSequence.new(ink.core, ink.hue)
	e.Rate, e.Lifetime, e.Speed = 34, NumberRange.new(0.16, 0.24), NumberRange.new(0)
	e.Size = NumberSequence.new(size, 0)
	e.ZOffset = size
	e.Parent = a
	return a
end

local function kill(player)
	local w = on[player]
	if not w then
		return
	end
	on[player] = nil
	for _, o in ipairs(w.own) do
		if o.Parent then
			o:Destroy()
		end
	end
	if w.fig then
		for _, o in ipairs(w.fig.own) do
			o:Destroy()
		end
	end
	if w.hrp.Parent then -- it goes out: one last breath of smoke
		C.mist(w.hrp.Position, 2.2, 7, w.ink, { speed = 12, spread = 180, life = 1.2 })
		U.sound({ mine = player == me, center = w.hrp.Position }, "wrath_end", 1, 0.6)
	end
	if player == me then
		Night.Lift("wrath")
		State.Emit("Wrath", false)
	end
end

local function burn(player)
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if on[player] or not hrp or left(player) <= 0 or not Moves.Wrath(player:GetAttribute("Guardian")) then
		return
	end
	local ink = C.Ink[math.clamp(Cosmetics.Stage(player), 1, 5)]
	local w = { player = player, char = char, hrp = hrp, ink = ink, born = os.clock(), next = {}, own = {}, side = 1 }
	on[player] = w
	w.shade = shade(char, ink, 0.45)
	table.insert(w.own, w.shade.h)
	local head = char:FindFirstChild("Head")
	if head then
		table.insert(w.own, eyes(head, Vector3.new(-0.22, 0.1, -0.62), 0.42, ink))
		table.insert(w.own, eyes(head, Vector3.new(0.22, 0.1, -0.62), 0.42, ink))
	end
	if player == me then
		local def = Cosmetics.GuardianDef(me)
		Night.Fall("wrath", { dim = 0.68, tint = Color3.new(1, 1, 1):Lerp(ink.core, 0.24), sky = ink.hue, sat = -0.06, contrast = 0.14 }, left(player))
		State.Emit("Wrath", true, Moves.Wrath(def.id), left(player), ink)
	end
end

-- every so often, for each of what burns
local function due(w, key, now, every)
	if now >= (w.next[key] or 0) then
		w.next[key] = now + every
		return true
	end
end

local function step(w, now, camPos)
	local player, ink, hrp = w.player, w.ink, w.hrp
	if not hrp.Parent or player.Character ~= w.char or left(player) <= 0 then
		kill(player)
		return
	end
	local far = (hrp.Position - camPos).Magnitude
	if far > 170 then
		return
	end
	local mine, low = player == me, Fx.Low() or player ~= me and far > 80
	-- it comes over them and goes again; and all the while it beats
	local rise = math.min(1, (now - w.born - 0.35) / 0.3) * math.min(1, left(player) / 0.5)
	local beat = 0.5 + 0.5 * math.sin((now - w.born) * 7)
	local g = Cosmetics.Figure(player)
	if g and g.rig ~= (w.fig and w.fig.rig) then -- another figure (an evolution, a new life)
		local rig = g.rig
		w.fig = { rig = rig, own = {} }
		local s = shade(rig.model, ink, 0.5)
		w.fig.shade = s
		table.insert(w.fig.own, s.h)
		local j = rig.joints.Head
		if j then
			table.insert(w.fig.own, eyes(j.w.Part1, Vector3.new(-g.h * 0.022, g.h * 0.05, -g.h * 0.07), g.h * 0.06, ink))
			table.insert(w.fig.own, eyes(j.w.Part1, Vector3.new(g.h * 0.022, g.h * 0.05, -g.h * 0.07), g.h * 0.06, ink))
		end
	end
	local seen = g and not g.parked and g.alpha < 0.7
	for _, s in ipairs({ w.shade, w.fig and w.fig.shade }) do
		local k = math.max(0, rise) * (s == w.shade and 1 or seen and 1 or 0)
		s.h.FillTransparency = 1 - (1 - s.fill) * k * (0.9 + 0.1 * beat)
		s.h.OutlineTransparency = 1 - k * (0.72 + 0.28 * beat)
	end
	if rise <= 0 then
		return
	end
	local function foot()
		return hrp.Position - UP * 3
	end
	-- the bearer: black fire behind and round them, dark at their feet, sparks of it that crack
	-- (it starts behind their back, not on the floor: there its foot would show)
	if due(w, "fire", now, low and 0.42 or 0.26) then
		w.side = -w.side
		local side, up = w.side * rnd(0.2, 1.2), rnd(-1.6, 0.4)
		C.fire(function()
			return hrp.Position + hrp.CFrame.RightVector * side + UP * up
		end, rnd(5.6, 8.4), rnd(0.55, 0.75), ink, { z = -1.8, wide = 0.8 })
	end
	-- (few puffs, each large and dense: every one is a see-through layer, and that is what a phone pays for)
	if due(w, "smoke", now, low and 0.26 or 0.13) then
		Fx.Burst(hrp.Position + UP * rnd(-2.8, 1) + hrp.CFrame.RightVector * rnd(-1, 1), { tex = V.smoke, c1 = ink.smoke, c2 = K.BLACK, emit = 0, bright = 1, size = 1.9, grow = 1.6, endSize = 4, count = 1, speed = 3, life = 0.9, alpha = 0.06, dir = UP - hrp.CFrame.LookVector * 0.3, spread = 40, drag = 1, gravity = 7, z = -1.4 })
	end
	if due(w, "floor", now, low and 1 or 0.55) then
		U.ground(foot(), V.glow, K.BLACK, 7, 11, 1.1, { hold = 0.4, y = 0.24, bright = 1 })
		U.ground(foot(), F.vortex, ink.hue, 6, 11, 1, { spin = -200, hold = 0.4, bright = 2, res = 512, y = 0.36, alpha = 0.1 })
	end
	if due(w, "arc", now, rnd(0.45, 0.95)) then
		local r, off = rnd(0, 360), hrp.CFrame.RightVector * rnd(-1.2, 1.2) + UP * rnd(-1, 1.6)
		U.sprite(function()
			return hrp.Position + off
		end, F.arcs, ink.core, 5, 7.5, 0.26, { bright = 2.4, rot = r, z = 1 })
	end
	-- the knight, the same and much larger
	if seen then
		local h = g.h
		local function sole()
			local cf = g.rig.cf or g.rig.root.CFrame
			return cf.Position
		end
		if due(w, "fire2", now, low and 0.5 or 0.3) then
			local side, up = rnd(-0.17, 0.17) * h, rnd(0.18, 0.46) * h
			C.fire(function()
				local cf = g.rig.cf or g.rig.root.CFrame
				return cf.Position + cf.RightVector * side + UP * up
			end, h * rnd(0.6, 0.88), rnd(0.6, 0.8), ink, { z = -h * 0.2, wide = 0.8 })
		end
		if due(w, "smoke2", now, low and 0.4 or 0.2) then
			local j = g.rig:at(({ "Body", "Head", "Hand", "ArmL" })[math.random(1, 4)])
			Fx.Burst(j.Position, { tex = V.smoke, c1 = ink.smoke, c2 = K.BLACK, emit = 0, bright = 1, size = h * 0.14, grow = 1.7, endSize = h * 0.3, count = 1, speed = h * 0.14, life = 0.9, alpha = 0.04, dir = UP, spread = 50, drag = 1, gravity = 7, z = -h * 0.1 })
		end
		if due(w, "floor2", now, low and 1 or 0.6) then
			U.ground(sole(), V.glow, K.BLACK, h * 0.5, h * 0.8, 1.1, { hold = 0.4, y = 0.26, bright = 1 })
			U.ground(sole(), F.fissure, ink.hue, h * 0.3, h * 0.62, 0.9, { bright = 2, y = 0.4 })
		end
		if due(w, "arc2", now, rnd(0.5, 1.1)) then
			local r = rnd(0, 360)
			local off = UP * rnd(0.3, 0.8) * h
			U.sprite(function()
				return sole() + off
			end, F.arcs, ink.core, h * 0.4, h * 0.6, 0.28, { bright = 2.4, rot = r, z = h * 0.1 })
		end
	end
	if mine and due(w, "beat", now, 0.9) then
		Epic.Edge(ink.hue, 0.22, 0.85)
		Sound.Play("wrath_beat", 1, 0.5)
	end
end

-- The moment it gets out ----------------------------------------------------------------------------------------------------
local function start(userId, guardian, seconds, stage)
	local player = Players:GetPlayerByUserId(userId)
	local char = player and player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp or (hrp.Position - workspace.CurrentCamera.CFrame.Position).Magnitude > 220 then
		return
	end
	local ink = C.Ink[math.clamp(stage or 1, 1, 5)]
	local mine = player == me
	local foot = Fx.Ground(hrp.Position)
	local x = scene(player, foot)
	burn(player)
	Gear.Draw(char, 2)
	CharAnim.Play(char, "cd_rage", 1)
	Cosmetics.Act(player, "cd_rage", 1)
	-- it draws in everything there is
	U.gather(hrp.Position, 24, 0.52, { c1 = ink.core, c2 = ink.hue, rate = x.low and 40 or 100, width = 0.32 })
	U.ground(foot, F.vortex, ink.hue, 34, 9, 0.6, { spin = 420, bright = 2.2, res = 512, y = 0.4 })
	U.ground(foot, F.vortex, K.BLACK, 32, 8, 0.6, { spin = 420, bright = 1, res = 512, y = 0.52 })
	U.sound(x, "wrath_up", 1, 0.8)
	if mine then
		Impact.Warm()
		Fx.After(0.34, function()
			Sound.Hush(0.2)
		end)
	end
	Fx.After(0.6, function()
		if not hrp.Parent then
			return
		end
		foot = Fx.Ground(hrp.Position)
		local g = Cosmetics.Figure(player)
		local r = 13 + (stage or 1) * 1.6
		U.sound(x, "wrath_roar", 1.06 - (stage or 1) * 0.04, 1)
		if mine then
			if Impact.Can() then
				Impact.Show("ink", { at = hrp.Position, models = { char, g and g.rig.model or nil }, c1 = ink.core, c2 = ink.hue })
			end
			Epic.Punch(12, 0.5)
			Epic.Lines(ink.hue, 0.55, 1)
			Epic.Edge(ink.hue, 0.6, 1)
			Fx.HitStop(0.07)
		end
		C.slam(x, foot, r, ink, 3, { flash = ink.core })
		U.sphere(hrp.Position, 4, r * 3.4, 0.45, ink.hue, { mat = U.FIELD, t0 = 0.2 })
		K.burst(hrp.Position + UP * 4, r * 2.6, ink.hue, 0.5, { z = -4 })
		for i = 1, x.low and 4 or 7 do
			K.talons(polar(foot, i / 7 * math.pi * 2 + 0.4, r * 0.7), rnd(8, 13), ink.hue, 0.8, { z = i * 0.1 })
		end
		if g and not g.parked then -- and his roar on top of it: rings, out of his helmet
			for i = 0, 2 do
				Fx.After(i * 0.11, function()
					local j = g.rig.root.Parent and g.rig:at("Head")
					if j then
						U.sprite(j.Position, V.ring, i == 1 and ink.core or ink.hue, g.h * 0.2, g.h * (1.1 + i * 0.25), 0.4, { bright = 2.2, z = 1 })
					end
				end)
			end
			C.mist(g.rig:at("Body").Position, g.h * 0.12, x.low and 5 or 12, ink, { speed = g.h * 1.3, spread = 180, life = 1.2 })
		end
		x.shake(2.6)
	end)
end

-- He goes for somebody by himself
local TILT = { 0, 0.35, 0, -0.35, 0 }
local function blow(userId, n, at, stage)
	local player = Players:GetPlayerByUserId(userId)
	local w = player and on[player]
	if not w or (at - workspace.CurrentCamera.CFrame.Position).Magnitude > 200 then
		return
	end
	local def = Moves.Wrath(player:GetAttribute("Guardian"))
	local ink, mine = w.ink, player == me
	local g = Cosmetics.Figure(player)
	local name = Cosmetics.Hunt(player, at, n, def.wind)
	local from = g and g.pos or w.hrp.Position
	local x = scene(player, at)
	local to = Vector3.new(at.X - from.X, 0, at.Z - from.Z)
	local dir = to.Magnitude > 0.5 and to.Unit or w.hrp.CFrame.LookVector
	if to.Magnitude > 8 then -- the air where he was
		C.mist(from + UP * 3, 2.4, 4, ink, { speed = 10, spread = 80, life = 0.8 })
		U.line(from + UP * 4, at + UP * 5 - dir * 4, 2.4, ink.hue, 0.3, { draw = 0.4, hold = 0.4 })
	end
	U.sound(x, "wrath_leap", rnd(0.94, 1.06), mine and 0.55 or 0.35)
	Fx.After(def.wind, function()
		local r = def.r[stage] or 10
		local mid = at + UP * 5
		if name == "cd_cutR" or name == "cd_cutL" then
			C.arc(CFrame.lookAt(mid - dir * 4, mid + dir) * CFrame.Angles(0, 0, TILT[(n - 1) % 5 + 1] + (name == "cd_cutL" and math.pi or 0)), r * 1.9, 0.4, ink, { spin = -95, travel = 5, echo = not x.low })
			C.drops(mid, 1.4, 5, 46, ink, { dir = dir + UP * 0.4 })
			U.ground(at, F.fissure, ink.hue, r * 0.9, r * 1.5, 0.8, { bright = 2 })
		elseif name == "cd_lunge" then
			C.cut(CFrame.lookAt(mid, mid + dir) * CFrame.Angles(0, math.pi / 2, 0), r * 2.6, ink, 0.34)
			K.burst(mid, r * 1.5, ink.hue, 0.34, { z = 2 })
			C.mist(mid, 2, 4, ink, { speed = 30, dir = dir, spread = 30 })
		else
			C.slam(x, at, r * 0.72, ink, 1, { quiet = true })
			K.talons(at + dir * 2, r * 0.9, ink.hue, 0.7)
			x.shake(0.8)
		end
		U.sound(x, "wrath_blow", rnd(0.92, 1.05), mine and 0.7 or 0.4)
	end)
end

function WrathFx.Start()
	State.On("Fx:Wrath", start)
	State.On("Fx:WrathBlow", blow)
	local function watch(player)
		player:GetAttributeChangedSignal("WrathUntil"):Connect(function()
			if player:GetAttribute("WrathUntil") then
				burn(player)
			else
				kill(player)
			end
		end)
		burn(player)
	end
	for _, p in ipairs(Players:GetPlayers()) do
		watch(p)
	end
	Players.PlayerAdded:Connect(watch)
	Players.PlayerRemoving:Connect(function(player)
		kill(player)
	end)
	RunService.RenderStepped:Connect(function()
		local now, camPos = os.clock(), workspace.CurrentCamera.CFrame.Position
		for _, w in pairs(on) do
			step(w, now, camPos)
		end
	end)
end

return WrathFx
