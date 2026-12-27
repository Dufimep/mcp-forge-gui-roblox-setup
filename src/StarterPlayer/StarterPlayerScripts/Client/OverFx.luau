-- StarterPlayer.StarterPlayerScripts.Client.OverFx (ModuleScript)
-- Time Over, seen and heard: he looks at his watch, shuts it, and from then on nothing around him keeps time any more: the
-- colour is gone out of the world, a clock lies turning under his feet, and where he has just been he still is, for a
-- moment. And Second Chance: the blow that would have felled him runs backwards. What they do is the server's business
-- (OverService); the picture follows the attribute OverUntil, so whoever comes later sees it too.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Moves = require(ReplicatedStorage.Shared.Moves)
local Fx = require(script.Parent.Fx)
local U = require(script.Parent.UltKit)
local K = require(script.Parent.VarekhKit)
local S = require(script.Parent.SalvKit)
local State = require(script.Parent.State)
local Sound = require(script.Parent.Sound)
local Voice = require(script.Parent.Voice)
local CharAnim = require(script.Parent.CharAnim)
local Cosmetics = require(script.Parent.Cosmetics)
local Epic = require(script.Parent.Epic)
local Impact = require(script.Parent.Impact)
local Night = require(script.Parent.Night)
local Gear = require(script.Parent.Gear)
local V, F, STILL, UP, WHITE, rnd, polar, span = U.V, U.F, U.STILL, U.UP, U.WHITE, U.rnd, U.polar, U.span

local OverFx = {}
local me = Players.LocalPlayer
local on = {} -- [player] = what of him is out of time

local function left(player)
	return (player:GetAttribute("OverUntil") or 0) - workspace:GetServerTimeNow()
end
function OverFx.Active(player)
	return on[player or me] ~= nil
end

local function scene(player, at)
	local mine = player == me
	return { low = Fx.Low(), mine = mine, center = at, c1 = WHITE, c2 = WHITE, char = player.Character, shake = function(n)
		local d = (workspace.CurrentCamera.CFrame.Position - at).Magnitude
		Fx.Shake(n * (mine and 1 or 0.4) * math.clamp(1.3 - d / 120, 0, 1))
	end }
end

local function finish(player)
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
	if player == me then
		Night.Lift("over")
		State.Emit("Over", false)
	end
	if w.hrp.Parent then -- the clock goes on
		local foot = Fx.Ground(w.hrp.Position)
		U.ground(foot, STILL.clock, w.ink.gold, 15, 4, 0.5, { still = true, res = 512, bright = 2, y = 0.6, spin = -180 })
		U.ground(foot, V.ring, w.ink.core, 4, 26, 0.5, { res = 512, bright = 2.2 })
		S.motes(foot, 4, 0.5, w.ink, { rate = 30, speed = 9 })
		U.sound({ mine = player == me, center = foot }, "sv_tick", 0.9, 0.8)
	end
end

local function begin(player)
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if on[player] or not hrp or left(player) <= 0 or not Moves.Over(player:GetAttribute("Guardian")) then
		return
	end
	local ink = S.Ink[math.clamp(Cosmetics.Stage(player), 1, 5)]
	local w = { player = player, char = char, hrp = hrp, ink = ink, born = os.clock(), next = {}, own = {}, seconds = left(player), was = hrp.Position }
	on[player] = w
	-- his outline is light
	local h = Instance.new("Highlight")
	h.DepthMode = Enum.HighlightDepthMode.Occluded
	h.FillColor, h.OutlineColor = ink.hue, ink.core
	h.FillTransparency, h.OutlineTransparency = 0.86, 1
	h.Adornee, h.Parent = char, char
	w.line = h
	table.insert(w.own, h)
	if player == me then
		Night.Fall("over", { dim = 0.8, tint = WHITE:Lerp(ink.core, 0.55), sky = ink.hue, sat = -0.34, contrast = 0.14 }, left(player))
		State.Emit("Over", true, Moves.Over(player:GetAttribute("Guardian")), w.seconds, ink)
	end
end

local function due(w, key, now, every)
	if now >= (w.next[key] or 0) then
		w.next[key] = now + every
		return true
	end
end

local function step(w, now, camPos)
	local player, ink, hrp = w.player, w.ink, w.hrp
	local rest = left(player)
	if not hrp.Parent or player.Character ~= w.char or rest <= 0 then
		finish(player)
		return
	end
	local far = (hrp.Position - camPos).Magnitude
	if far > 170 then
		return
	end
	local mine, low = player == me, Fx.Low() or player ~= me and far > 80
	local rise = math.clamp((now - w.born - 1.15) / 0.3, 0, 1)
	-- in the last three seconds it flickers: every second one tick
	local late = rest < 3 and 0.5 + 0.5 * math.abs(math.cos(rest * math.pi)) or 1
	w.line.OutlineTransparency = 1 - 0.75 * rise * late
	if rise <= 0 then
		return
	end
	local function foot()
		return Fx.Ground(hrp.Position)
	end
	-- the clock under his feet: it goes with him, one face passes into the next
	if due(w, "dial", now, 0.5) then
		local p = foot()
		U.ground(p, STILL.clock, late < 0.9 and ink.gold or ink.core, 13, 14.5, 0.86, { still = true, res = 512, bright = 1.7, y = 0.55, spin = 34, hold = 0.35, alpha = 0.25 })
		U.ground(p, V.glow, ink.hue, 12, 15, 0.8, { bright = 1, y = 0.35, hold = 0.35, alpha = 0.55 })
	end
	if due(w, "ring", now, low and 1.6 or 0.9) then
		U.ground(foot(), V.ring, ink.gold, 5, 17, 0.8, { res = 512, bright = 1.8, y = 0.7, alpha = 0.2 })
	end
	if due(w, "dust", now, low and 0.3 or 0.12) then
		local p = polar(foot(), rnd(0, 6.28), rnd(1.6, 5), rnd(0.2, 1))
		Fx.Burst(p, { tex = V.star, c1 = ink.gold, c2 = ink.core, size = rnd(0.4, 0.8), count = 1, speed = 4, life = 1.2, gravity = 5, dir = UP, spread = 20, bright = 2.4 })
	end
	-- the halo: a second clock, thin as a breath, standing behind his shoulders
	if due(w, "halo", now, 0.6) and not low then
		local size = 8.4
		U.sprite(function()
			return hrp.Position + UP * 1.6 - (camPos - hrp.Position).Unit * 2.4
		end, STILL.clock, ink.core, size, size * 1.06, 1, { still = true, res = 512, bright = 1.5, alpha = 0.55, hold = 0.4, spin = 40, z = -2 })
	end
	-- where he was
	local v = (hrp.Position - w.was)
	if not low and due(w, "ghost", now, 0.16) then
		if v.Magnitude > 1.1 then
			U.ghost(w.char, ink.hue, 0.42, nil, { t0 = 0.55, body = true })
		end
		w.was = hrp.Position
	end
	if mine and rest < 3.05 and due(w, "tick", now, 1) then
		Sound.Play("sv_tick", 1.1, 0.5)
		Epic.Edge(ink.gold, 0.2, 0.5)
	end
end

-- The moment he shuts the watch ------------------------------------------------------------------------------------------------
local function start(userId, guardian, seconds, stage)
	local player = Players:GetPlayerByUserId(userId)
	local char = player and player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp or (hrp.Position - workspace.CurrentCamera.CFrame.Position).Magnitude > 220 then
		return
	end
	local ink = S.Ink[math.clamp(stage or 1, 1, 5)]
	local mine = player == me
	local foot = Fx.Ground(hrp.Position)
	local dir = Vector3.new(hrp.CFrame.LookVector.X, 0, hrp.CFrame.LookVector.Z)
	dir = dir.Magnitude > 0.05 and dir.Unit or Vector3.new(0, 0, -1)
	local x = scene(player, foot)
	begin(player)
	Gear.Draw(char, 2.6)
	local o = { hits = { 0.62, 1.15 }, hit = 1.15, beat = 0, total = 2.4 }
	CharAnim.Play(char, "sv_over", 1, o)
	Cosmetics.Act(player, "sv_over", 1, table.clone(o))
	Voice.Say(x, 0.25, "over")
	U.before(x, 1.15, "sv_over")
	-- every clock there is comes to look
	local r = 22 + (stage or 1) * 1.5
	local tall = 24 + (stage or 1) * 3
	local spot = foot + dir * (r + 6) + UP * tall * 0.46
	S.clock(tall, 2.3, function()
		return CFrame.lookAt(spot, spot - dir)
	end, { appear = 0.5, gone = 0.5, hours = function(t)
		return t < 1.15 and 10.6 + 1.4 * (t / 1.15) ^ 2 or 12
	end })
	S.dial(foot, r, 2.4, ink, { from = 0.12, spin = 90 })
	for i = 0, 2 do
		Fx.After(0.05 + i * 0.36, function()
			U.sound(x, "sv_tick", 0.86 + i * 0.1, 0.8)
			U.ground(foot, V.ring, i == 2 and ink.gold or ink.core, r * 1.6, 5, 0.34, { res = 512, bright = 2, y = 0.9 })
		end)
	end
	U.gather(hrp.Position + UP * 0.6, 16, 1, { c1 = ink.gold, c2 = ink.core, rate = x.low and 30 or 76, width = 0.14 })
	if mine then
		Impact.Warm()
		S.Still({ mine = true, tech = {}, c2 = ink.hue }, 1.3, { sat = -0.75, dim = 0.4 })
		Fx.After(0.92, function()
			Sound.Hush(0.22)
		end)
	end
	Fx.After(1.15, function()
		if not hrp.Parent then
			return
		end
		foot = Fx.Ground(hrp.Position)
		local g = Cosmetics.Figure(player)
		if mine then
			if Impact.Can() then
				local run = S.Tick(ink.hue)
				table.insert(run, S.Nova(ink.hue, ink.gold)[2])
				Impact.Show(run, { at = hrp.Position, models = { char, g and g.rig.model or nil }, c1 = ink.core, c2 = ink.hue })
			end
			Epic.Punch(12, 0.5)
			Epic.Lines(ink.core, 0.5, 1)
			Epic.Edge(ink.gold, 0.5, 0.9)
			Fx.HitStop(0.08)
		end
		S.blast(x, foot, 15 + (stage or 1) * 1.4, ink, 3, { quiet = true })
		S.glass(CFrame.lookAt(foot + UP * 11 + dir * 7, foot + UP * 11), 26, 0, 1.3, { hue = ink.hue, appear = 0, fall = 26, fly = 1.5, hit = false })
		for i = 1, x.low and 4 or 8 do
			S.pillar(polar(foot, i / 8 * math.pi * 2 + 0.3, r * 0.78), 26, 4.4, i % 2 == 0 and ink.gold or ink.hue, 0.7)
		end
		U.sphere(hrp.Position, 4, r * 3, 0.45, ink.core, { t0 = 0.4 })
		U.sound(x, "sv_over", 1, 1)
		x.shake(2.2)
	end)
end

-- The blow that never happened ---------------------------------------------------------------------------------------------------
local function undo(userId, pos)
	local player = Players:GetPlayerByUserId(userId)
	local char = player and player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp or (pos - workspace.CurrentCamera.CFrame.Position).Magnitude > 200 then
		return
	end
	local ink = S.Ink[math.clamp(Cosmetics.Stage(player), 1, 5)]
	local mine = player == me
	local foot = Fx.Ground(pos)
	local x = scene(player, foot)
	if mine and Impact.Can() then
		Impact.Show(S.Tick(ink.gold), { at = pos, models = { char }, c1 = ink.gold, c2 = ink.hue })
	end
	if mine then
		S.Still({ mine = true, tech = {}, c2 = ink.gold }, 1.3, { sat = -0.7, dim = 0.4, tint = Color3.fromRGB(255, 232, 192) })
		Sound.Hush(0.12)
		Epic.Edge(ink.gold, 0.7, 0.9)
		State.Emit("Undo")
	end
	U.sound(x, "sv_stop", 1, 1)
	Voice.Say(x, 0.3, "undo")
	S.dial(foot, 15, 1.4, ink, { from = 1.3, spin = -220, color = ink.gold })
	-- the hand runs back
	S.clock(14, 1.5, function()
		local cam = workspace.CurrentCamera.CFrame.Position
		local p = hrp.Position + UP * 4
		local away = Vector3.new(p.X - cam.X, 0, p.Z - cam.Z)
		away = away.Magnitude > 0.1 and away.Unit or Vector3.new(0, 0, -1)
		return CFrame.lookAt(p + away * 7, p)
	end, { appear = 0.1, hours = function(t)
		return -2.4 * Fx.Out(span(t, 0.05, 1))
	end })
	-- everywhere he fell, he gets up, and all of them are him
	for i = 1, x.low and 4 or 8 do
		local d = polar(Vector3.zero, i / 8 * math.pi * 2, 1)
		U.ghost(char, i % 2 == 0 and ink.gold or ink.hue, 0.75, nil, { t0 = 0.45, hold = 0.8, body = true, move = function(a)
			return d * 11 * (1 - a) ^ 2
		end })
	end
	for i = 0, 3 do
		Fx.After(i * 0.13, function()
			U.ground(foot, V.ring, i % 2 == 0 and ink.gold or ink.core, 40 - i * 4, 4, 0.4, { res = 512, bright = 2.2, y = 0.8 })
		end)
	end
	Fx.After(0.5, function()
		U.sound(x, "sv_back", 1, 0.9)
	end)
	Fx.After(0.8, function()
		if hrp.Parent then
			local p = hrp.Position
			U.sprite(p, V.gleam, WHITE, 6, 26, 0.36, { bright = 2.8, z = 2 })
			U.sprite(p, V.glow, ink.gold, 8, 18, 0.5, { bright = 2, alpha = 0.2 })
			S.pillar(foot, 34, 6, ink.gold, 0.7)
			U.ground(foot, STILL.shock, ink.gold, 6, 40, 0.44, { still = true, res = 512, bright = 2.4 })
			S.motes(foot, 5, 0.9, ink, { rate = 40, speed = 10 })
			if mine then
				Fx.Number(p + UP * 5, "SECOND CHANCE", ink.gold, 1.5)
			end
			U.sound(x, "sv_leap", 1.2, 0.7)
			x.shake(1)
		end
	end)
end

function OverFx.Start()
	State.On("Fx:Over", start)
	State.On("Fx:Undo", undo)
	local function watch(player)
		player:GetAttributeChangedSignal("OverUntil"):Connect(function()
			if left(player) > 0 then
				begin(player)
			else
				finish(player)
			end
		end)
	end
	Players.PlayerAdded:Connect(watch)
	for _, p in ipairs(Players:GetPlayers()) do
		watch(p)
	end
	Players.PlayerRemoving:Connect(finish)
	RunService.Heartbeat:Connect(function()
		if next(on) then
			local now, cam = os.clock(), workspace.CurrentCamera.CFrame.Position
			for _, w in pairs(table.clone(on)) do
				step(w, now, cam)
			end
		end
	end)
	-- someone who was already out of time when we came
	task.spawn(function()
		while task.wait(1.5) do
			for _, p in ipairs(Players:GetPlayers()) do
				if not on[p] and left(p) > 0 then
					begin(p)
				end
			end
		end
	end)
end

return OverFx
