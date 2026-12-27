-- StarterPlayer.StarterPlayerScripts.Client.BeastFx (ModuleScript)
-- Beast Mode: for ten seconds you ARE your spirit beast. The character fades into the chest of a giant
-- that walks, leaps and fights with three moves of its own (BeastMoves). Damage is the server's.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local State = require(script.Parent.State)
local Sound = require(script.Parent.Sound)
local Fx = require(script.Parent.Fx)
local Night = require(script.Parent.Night)
local U = require(script.Parent.UltKit)
local Rig = require(script.Parent.Rig)
local Alive = require(script.Parent.Alive)
local Cosmetics = require(script.Parent.Cosmetics)
local CharAnim = require(script.Parent.CharAnim)
local BeastMoves = require(script.Parent.BeastMoves)
local Moves = require(ReplicatedStorage.Shared.Moves)
local V, WHITE, UP, rnd, polar = U.V, U.WHITE, U.UP, U.rnd, U.polar

local BeastFx = {}
local me = Players.LocalPlayer
local B = Config.BeastMode
local beasts = {} -- [player] = live beast
local zoom -- my camera limits before the change

local function fadeChar(char, k)
	for _, p in ipairs(char:GetDescendants()) do
		if p:IsA("BasePart") then
			p.LocalTransparencyModifier = k
		end
	end
end

local function stop(player)
	local b = beasts[player]
	if not b then
		return
	end
	beasts[player] = nil
	local at = b.pos + UP * 5
	b.rig:kill()
	b.trail.kill()
	if b.char.Parent then
		fadeChar(b.char, 0)
	end
	Fx.Burst(at, { tex = V.smoke, c1 = WHITE, c2 = b.def.c1, emit = 0.3, size = 5, grow = 1.5, endSize = 7, count = 16, speed = 26, life = 0.8, alpha = 0.2 })
	Fx.Burst(at, { tex = V.star, c1 = b.def.c1, c2 = b.def.c2, size = 1.6, count = 18, speed = 34, life = 0.8 })
	if player == me and zoom then
		me.CameraMinZoomDistance, me.CameraMaxZoomDistance = zoom[1], zoom[2]
		zoom = nil
		local hum = b.char:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.CameraOffset = Vector3.zero
		end
		State.Emit("Beast", false)
	end
end

local function start(userId, beastId, seconds)
	local player = Players:GetPlayerByUserId(userId)
	local char = player and player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local def = Config.BeastById[beastId]
	if not hrp or not def then
		return
	end
	stop(player)
	local rig = Rig.find("Beasts", beastId, B.height)
	rig:glow(def.c1, def.c2, 0.2, 0.9)
	rig.fly = def.fly
	local g = Fx.Ground(hrp.Position)
	local b = { player = player, char = char, hrp = hrp, rig = rig, def = def, born = os.clock(), ends = os.clock() + seconds, pos = g, yaw = nil, phase = 0, run = 0, trail = U.trail(def.c1, def.c2, 6, 0.5), act = nil }
	beasts[player] = b
	CharAnim.Play(char, "power", 1)
	-- the change: the cloak swallows the caster, then the beast bursts out of it
	local x = { c1 = def.c1, c2 = def.c2, hue = Fx.Vivid(def.c1, def.c2), low = Fx.Low(), mine = player == me, center = g, shake = Fx.Shake, flash = function() end, impact = function() end, hitStop = function(s)
		if player == me then
			Fx.HitStop(s)
		end
	end }
	U.ground(g, V.seal, x.hue, 6, 40, 1.4, { spin = 260, hold = 0.75, res = 512, alpha = 0.1 })
	U.gather(g + UP * 6, 22, 0.5, { c1 = def.c1, c2 = def.c2, rate = 90, width = 0.3 })
	U.sphere(g + UP * 5, 3, 20, 0.6, x.hue, { mat = U.FIELD, t0 = 0.1, t1 = 0.3 })
	U.beam(g, 60, 24, 0.9, x.hue, { from = 0.3, hold = 0.35, bright = 1.5 })
	U.beam(g, 60, 7, 0.7, def.c1, { from = 0.3, hold = 0.3, bright = 1.5, z = 1 })
	U.sound({ mine = player == me, center = g }, "bs_" .. beastId .. "_up", 1, 0.9)
	Fx.After(0.6, function()
		if beasts[player] == b then
			U.shock(x, g, 20, { dust = WHITE, shake = 2.4, stop = 0.06, flash = false })
			BeastMoves.Arrive(BeastMoves.Scene(player, def, g, hrp.CFrame.LookVector, "E", nil))
			U.sound(x, "slam", 0.8, 0.8)
		end
	end)
	if player == me then
		Night.Fall("beast", { dim = 0.5, tint = WHITE:Lerp(def.c1, 0.2), sky = def.c2, sat = 0.08, contrast = 0.12 }, 2.2)
		zoom = { me.CameraMinZoomDistance, me.CameraMaxZoomDistance }
		me.CameraMaxZoomDistance = math.max(zoom[2], 46)
		me.CameraMinZoomDistance = 32
		local hum = char:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.CameraOffset = Vector3.new(0, 9, 0) -- look over its back
		end
		State.Emit("Beast", true, def, seconds)
	end
end

local AHEAD = { lunge = true, claw = true, horn = true, breath = true, orb = true, charge = true, wings = true }
local function act(b, name, len, hit)
	b.act, b.actAt, b.actLen, b.actHit, b.shook = name, os.clock(), len, hit or 0.2, nil
end

local function move(userId, action, origin, dir)
	local player = Players:GetPlayerByUserId(userId)
	local b = player and beasts[player]
	if not b then
		return
	end
	local def = b.def
	local s = { mine = player == me, center = origin }
	if player == me and action ~= "M1" then
		Night.Fall("beast", { dim = 0.6, tint = WHITE:Lerp(def.c1, 0.16), sky = def.c2, contrast = 0.1 }, 1.6)
	end
	local move = Moves.Beasts[def.id][action]
	local function mouth()
		return b.rig.root.Parent and (b.rig:at("Head").Position + dir * 5) or origin + UP * 12
	end
	b.side = -(b.side or 1)
	U.sound(s, "bs_" .. def.id .. "_" .. action, rnd(0.95, 1.05), action == "M1" and 0.6 or 0.85)
	if not move.orb then
		local last = move.hits[#move.hits].t
		act(b, move.act, last + (action == "M1" and 0.26 or 0.45), move.hits[1].t)
		BeastMoves.Play(BeastMoves.Scene(player, def, origin, dir, action, mouth), action)
	else
		act(b, "orb", B.Q.charge + 0.5, B.Q.charge)
		local T = B.Q.charge
		b.orb = os.clock()
		U.gather(mouth(), 22, T * 0.9, { c1 = def.c1, c2 = def.c2, rate = 110, width = 0.35 })
		U.orb(mouth, function(a)
			return 0.8 + 6.5 * a
		end, T, def.c1, def.c2)
		Fx.After(T, function()
			b.shot = true
			local from = mouth()
			local t = U.trail(def.c1, def.c2, 8, 0.45)
			local life = (B.Q.range - 6) / 80
			b.shotDone = false
			local function where(a)
				return b.shotDone and Vector3.new(0, -4000, 0) or from:Lerp(origin + dir * B.Q.range + UP * 4, a)
			end
			U.orb(where, 7.5, life, def.c1, def.c2)
			Fx.Run(life, function(a)
				if not b.shotDone then
					local at = where(a)
					t.move(at)
					Fx.Burst(at, { tex = V.streak, c1 = def.c1, c2 = def.c2, size = 3, count = 1, speed = 40, life = 0.35, gravity = 0, dir = -dir, spread = 30 })
				end
			end, t.kill)
			Fx.Impact(from, 9, def.c1, def.c2, { smoke = false })
			Fx.Flat(CFrame.lookAt(from, from + dir) * CFrame.Angles(math.pi / 2, 0, 0), V.ring, WHITE, 6, 28, 0.35, {})
			U.sound(s, "ult_boom", 1.4, 0.5)
			Fx.Shake(player == me and 1.4 or 0.4)
		end)
	end
end

local function burst(userId, pos, radius)
	local player = Players:GetPlayerByUserId(userId)
	local b = player and beasts[player]
	local def = b and b.def or Config.Beasts[1]
	if b then
		b.shotDone = true
	end
	local x = { c1 = def.c1, c2 = def.c2, hue = Fx.Vivid(def.c1, def.c2), low = Fx.Low(), mine = player == me, center = pos, shake = Fx.Shake, flash = function() end, impact = function() end, hitStop = function(s)
		if player == me then
			Fx.HitStop(s)
		end
	end }
	U.shock(x, pos, radius, { dust = WHITE, shake = 3, stop = 0.08, flash = false })
	U.sphere(pos + UP * 4, 6, radius * 2, 0.45, x.hue, { mat = U.FIELD, t0 = 0.1 })
	U.beam(pos, 90, 36, 0.9, def.c1, { from = 0.4, hold = 0.35 })
	U.sound({ mine = player == me, center = pos }, "ult_thunder", 1, 0.8)
end

local function step(b, dt, now)
	local hrp, rig = b.hrp, b.rig
	if not hrp.Parent or not b.char.Parent then
		stop(b.player)
		return
	end
	local ground = Fx.Ground(hrp.Position)
	local air = math.clamp(hrp.Position.Y - 3 - ground.Y, 0, 30)
	local before = b.pos
	b.pos = Vector3.new(hrp.Position.X, hrp.Position.Y - 3, hrp.Position.Z)
	local moved = Vector3.new(b.pos.X - before.X, 0, b.pos.Z - before.Z)
	local speed = moved.Magnitude / math.max(dt, 1e-3)
	b.run += (math.clamp(speed / 22, 0, 1) - b.run) * math.min(1, dt * 8)
	b.phase += dt * (3 + 8 * b.run)
	local _, yaw = hrp.CFrame:ToEulerAnglesYXZ()
	b.yaw = b.yaw or yaw
	b.yaw += ((yaw - b.yaw + math.pi) % (2 * math.pi) - math.pi) * (1 - math.exp(-9 * dt))
	-- into a move and out of it on springs, not in jumps
	if b.act then
		b.loose = now + 0.4
	end
	rig.blend = now < (b.loose or 0) and 1 - math.exp(-30 * dt) or nil
	rig.busy, rig.coil = b.act ~= nil, nil
	Cosmetics.Walk(rig, b.phase, b.run, now)
	local pitch, fwd, up, turn = -0.06 * b.run, 0, 0, 0
	if b.act then
		local t = (now - b.actAt) / b.actLen
		if t >= 1 then
			b.act = nil
		elseif b.act == "claw" then
			-- the paw goes up and back, then across; the shoulders turn with it
			local up1 = math.sin(math.min(1, t / 0.22) * math.pi / 2) * (1 - U.smooth((t - 0.2) / 0.12))
			local s = math.sin(math.clamp((t - 0.14) / 0.6, 0, 1) ^ 0.6 * math.pi)
			local k = b.side > 0 and "FR" or "FL"
			pitch, fwd = 0.16 * up1 - 0.32 * s, 5 * s - 1 * up1
			rig:turn("Leg" .. k, 118 * up1 + 72 * s, (-34 * up1 + 46 * s) * b.side, 0)
			rig:turn("Shin" .. k, -70 * up1 - 6 * s, 0, 0)
			rig:turn("Body", 0, (-16 * up1 + 20 * s) * b.side, 0)
			rig:turn("Head", 10 * up1 - 12 * s, (12 * up1 - 14 * s) * b.side, 0)
			rig:turn("Jaw", -24 * s, 0, 0)
			rig:turn(b.side > 0 and "WingR" or "WingL", 0, b.side * (60 * s - 24 * up1), 0)
		elseif b.act == "lunge" then -- the whole body goes, jaws first
			local s = math.sin(math.min(1, t * 1.4) * math.pi)
			local crouch = math.sin(math.min(1, t / 0.2) * math.pi) * (t < 0.2 and 1 or 0)
			pitch, fwd, up = -0.16 * s - 0.1 * crouch, 9 * s - 1.5 * crouch, 1.6 * s
			rig.coil = crouch - s * 0.6
			rig:turn("Jaw", -38 * s, 0, 0)
			rig:turn("Head", 14 * s - 10 * crouch, 0, 0)
			rig:turn("LegFR", 66 * s, 0, 0)
			rig:turn("LegFL", 58 * s, 0, 0)
			rig:turn("ShinFR", -46 * crouch - 8 * s, 0, 0)
			rig:turn("ShinFL", -46 * crouch - 8 * s, 0, 0)
			rig:turn("LegBR", -46 * s + 24 * crouch, 0, 0)
			rig:turn("LegBL", -40 * s + 24 * crouch, 0, 0)
			rig:turn("ShinBR", -20 * s - 50 * crouch, 0, 0)
			rig:turn("ShinBL", -20 * s - 50 * crouch, 0, 0)
			rig:turn("Hip", -10 * s, 0, 0)
		elseif b.act == "slam" then -- up on the hind legs, then all its weight
			local time = now - b.actAt
			local rise = math.clamp(time / b.actHit, 0, 1)
			local fall = math.clamp((time - b.actHit) / 0.08, 0, 1)
			local out = math.clamp((t - 0.6) / 0.4, 0, 1)
			local s = math.sin(rise * math.pi / 2) * (1 - fall)
			pitch, up = 0.5 * s - 0.14 * fall * (1 - out), 3 * s
			rig:turn("LegFR", 100 * s + 14 * fall * (1 - out), 0, 0)
			rig:turn("LegFL", 92 * s + 14 * fall * (1 - out), 0, 0)
			rig:turn("ShinFR", -74 * s, 0, 0)
			rig:turn("ShinFL", -66 * s, 0, 0)
			rig:turn("LegBR", -20 * s, 0, 0)
			rig:turn("LegBL", -20 * s, 0, 0)
			rig:turn("Head", 18 * s - 20 * fall * (1 - out), 0, 0)
			rig:turn("Jaw", -20 * s, 0, 0)
			if fall > 0 and not b.shook then
				b.shook = true
				rig:jolt(0.8)
			end
		elseif b.act == "spin" then
			turn = U.smooth(math.min(1, t * 1.25)) * math.pi * 2 * b.side
			rig:turn("Tail", 10, 30 * math.sin(t * math.pi), 0)
		elseif b.act == "horn" then -- head to the ground, then thrown up
			local s = math.sin(math.min(1, t * 1.3) * math.pi)
			local low = 1 - math.clamp((now - b.actAt) / b.actHit, 0, 1)
			pitch, fwd = 0.34 * s - 0.4 * low, 5 * s
			rig:turn("Head", 34 * s - 40 * low, 0, 0)
		elseif b.act == "charge" then
			local s = math.sin(math.min(1, t) * math.pi)
			fwd, up = 16 * s, math.abs(math.sin(t * math.pi * 4)) * 3
			pitch = 0.14 * math.sin(t * math.pi * 8)
			rig:turn("LegFR", 70 * math.sin(t * 25), 0, 0)
			rig:turn("LegFL", -70 * math.sin(t * 25), 0, 0)
		elseif b.act == "breath" then -- drawn in, then held open
			local pull = math.clamp((now - b.actAt) / b.actHit, 0, 1)
			local out = pull >= 1 and 1 - U.smooth((t - 0.85) / 0.15) or 0
			pitch, fwd = 0.2 * pull * (1 - out) - 0.1 * out, -2 * out
			rig:turn("Head", 16 * pull * (1 - out) - 8 * out + math.sin(now * 50) * out, 0, 0)
			rig:turn("Jaw", -38 * out, 0, 0)
		elseif b.act == "wings" then
			local open = math.sin(math.min(1, t * 1.2) * math.pi)
			up, pitch = 3.5 * open, 0.2 * open
			rig:turn("WingR", 0, 50 * math.cos(t * math.pi * 1.6), 34 * open)
			rig:turn("WingL", 0, -50 * math.cos(t * math.pi * 1.6), -34 * open)
			rig:turn("LegFR", 40 * open, 0, 0)
			rig:turn("LegFL", 40 * open, 0, 0)
		elseif b.act == "roar" then
			local rear = math.sin(math.min(1, t / 0.4) * math.pi / 2) * (1 - U.smooth((t - 0.75) / 0.25))
			pitch, up = 0.42 * rear, 2 * rear
			rig:turn("Head", 24 * rear + math.sin(now * 60) * 1.5, 0, 0)
			rig:turn("Jaw", -32 * rear, 0, 0)
			rig:turn("WingR", 0, 0, 40 * rear)
			rig:turn("WingL", 0, 0, -40 * rear)
		else
			local k = math.min(1, (now - b.actAt) / B.Q.charge)
			local kick = now - b.actAt > B.Q.charge and math.sin(math.min(1, (now - b.actAt - B.Q.charge) / 0.5) * math.pi) or 0
			pitch, fwd = 0.16 * k * (1 - kick) - 0.2 * kick, -2 * kick
			rig:turn("Head", 10 * k, 0, 0)
			rig:turn("Jaw", -34 * k, 0, 0)
		end
	end
	local grow = (now - b.born - 0.45) / 0.4
	local leaving = math.clamp((b.ends - now) / 0.35, 0, 1)
	rig:scale(math.max(0.05, U.back(math.clamp(grow, 0, 1))) * (0.4 + 0.6 * leaving))
	local bob = math.abs(math.sin(b.phase)) * 0.9 * b.run + (b.def.fly and 2 + math.sin(now * 2.4) * 0.8 or 0)
	rig:put(CFrame.new(b.pos + UP * (bob + up)) * CFrame.Angles(0, b.yaw + turn, 0) * CFrame.new(0, 0, -fwd) * CFrame.Angles(pitch + air * 0.01, 0, 0) * Alive.Lean(rig, b.act and 0.3 or 0.8))
	b.trail.move(b.pos + UP * 6)
	local close = (workspace.CurrentCamera.CFrame.Position - (b.pos + UP * 8)).Magnitude < 14
	-- what it sends ahead must be seen by the one who sends it: your own beast thins while it attacks forward
	local want = close and 0.8 or 0
	if b.player == me and b.act and AHEAD[b.act] then
		local toCam = workspace.CurrentCamera.CFrame.Position - b.pos
		if (hrp.CFrame.LookVector * Vector3.new(1, 0, 1)):Dot(toCam) < 0 then
			want = math.max(want, 0.62)
		end
	end
	b.alpha = (b.alpha or 0) + (want - (b.alpha or 0)) * (1 - math.exp(-(want > (b.alpha or 0) and 22 or 6) * dt))
	rig:alpha(grow < 0 and 1 or b.alpha)
	if grow > 0 then
		fadeChar(b.char, 1)
	end
	-- heavy footsteps
	if b.run > 0.5 and air < 1 and not b.def.fly then
		local beat = math.floor(b.phase / math.pi)
		if beat ~= b.beat then
			b.beat = beat
			Fx.Burst(ground + UP * 0.5, { tex = V.smoke, c1 = WHITE, emit = 0.1, size = 2.6, grow = 1.5, endSize = 4, count = 3, speed = 12, life = 0.5, alpha = 0.5 })
			if b.player == me then
				Fx.Shake(0.22)
			end
		end
	end
end

function BeastFx.Active(player)
	return beasts[player or me] ~= nil
end

function BeastFx.Start()
	State.On("Fx:BeastMode", start)
	State.On("Fx:BeastMove", move)
	State.On("Fx:BeastBurst", burst)
	local function watch(player)
		player:GetAttributeChangedSignal("BeastUntil"):Connect(function()
			if not player:GetAttribute("BeastUntil") then
				stop(player)
			end
		end)
	end
	for _, p in ipairs(Players:GetPlayers()) do
		watch(p)
	end
	Players.PlayerAdded:Connect(watch)
	Players.PlayerRemoving:Connect(stop)
	RunService.RenderStepped:Connect(function(dt)
		local now = os.clock()
		for player, b in pairs(beasts) do
			if now > b.ends + 0.6 then
				stop(player)
			else
				step(b, dt, now)
			end
		end
	end)
end

return BeastFx
