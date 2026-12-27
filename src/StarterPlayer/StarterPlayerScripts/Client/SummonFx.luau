-- StarterPlayer.StarterPlayerScripts.Client.SummonFx (ModuleScript)
-- Z: your best summon arrives giant in a burst of smoke and fights beside you in its own style
-- (stomp, projectile, beam, dash, storm). The server picks targets and deals the damage.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local State = require(script.Parent.State)
local Fx = require(script.Parent.Fx)
local Night = require(script.Parent.Night)
local U = require(script.Parent.UltKit)
local Epic = require(script.Parent.Epic)
local Rig = require(script.Parent.Rig)
local Alive = require(script.Parent.Alive)
local Cosmetics = require(script.Parent.Cosmetics)
local CharAnim = require(script.Parent.CharAnim)
local V, WHITE, UP, rnd = U.V, U.WHITE, U.UP, U.rnd

local SummonFx = {}
local me = Players.LocalPlayer
local live = {} -- [userId]

local function smoke(p, h)
	Fx.Burst(p + UP * h * 0.4, { tex = V.smoke, c1 = Color3.fromRGB(226, 228, 240), c2 = Color3.fromRGB(120, 122, 150), emit = 0, bright = 1, size = h * 0.42, grow = 1.5, endSize = h * 0.62, count = 16, speed = 26, life = 0.9, alpha = 0.12 })
	Fx.Burst(p + UP * h * 0.3, { tex = V.cloud, c1 = Color3.fromRGB(226, 228, 240), c2 = Color3.fromRGB(120, 122, 150), emit = 0, bright = 1, size = h * 0.3, grow = 1.4, endSize = h * 0.42, count = 8, speed = 18, life = 0.8, alpha = 0.2 })
end

local function stop(userId)
	local s = live[userId]
	if s then
		live[userId] = nil
		smoke(s.pos, s.h * 0.8)
		s.rig:kill()
	end
end

local function start(userId, id, pos, dir, seconds, gilded)
	local player = Players:GetPlayerByUserId(userId)
	local def = Config.Summons[id]
	if not def then
		return
	end
	stop(userId)
	local h = Config.Summon.height
	local char = player and player.Character
	if char then
		CharAnim.Play(char, "ground", 1.1)
	end
	U.sound({ mine = player == me, center = pos }, "summon", 1, 0.8)
	U.ground(pos, V.seal, def.c1, 4, h * 2.1, 0.9, { spin = 200, hold = 0.7, res = 512 })
	local rig = Rig.find("Summons", id, h)
	if gilded then
		rig:tint(Color3.fromRGB(255, 206, 70), 0.55)
	end
	rig.fly = def.fly
	local s = { player = player, rig = rig, def = def, h = h, pos = pos, home = pos, yaw = math.atan2(-dir.X, -dir.Z), born = os.clock() + 0.3, ends = os.clock() + seconds + 1, run = 0, phase = 0 }
	live[userId] = s
	Fx.After(0.3, function()
		smoke(pos, h)
		U.ground(pos, V.ring, def.c1, 6, h * 3, 0.45, {})
		U.ground(pos, V.crack, def.c2, h * 0.8, h * 1.5, 1.1, { hold = 0.5 })
		Fx.Shake(player == me and 1.6 or 0.5)
	end)
	if player == me then
		Night.Fall("summon", { dim = 0.56, tint = WHITE:Lerp(def.c1, 0.16), sky = def.c2, contrast = 0.1 }, 2.2)
	else
		Fx.Number(pos + UP * (h + 1), def.name, def.c1, 1)
	end
end

local ATTACK = {}
local function blow(s, at, style)
	Epic.Blow(at, { style = style, c1 = s.def.c1, c2 = s.def.c2, r = 8, power = 2, mine = s.player == me, calm = true })
end
function ATTACK.stomp(s, at)
	s.goal, s.leap, s.goalAt = at, true, os.clock()
	Fx.After(0.35, function()
		U.ground(at, V.ring, s.def.c1, 6, 30, 0.42, {})
		U.ground(at, V.fissure, s.def.c2, 10, 21, 1, { hold = 0.45 })
		Fx.Impact(at + UP * 2, 10, s.def.c1, s.def.c2, {})
		blow(s, at, "stone")
		Fx.Debris(at, s.def.c2, Enum.Material.Slate, 6, 1.3)
		Fx.Burst(at + UP, { tex = V.smoke, c1 = Color3.fromRGB(226, 228, 240), c2 = Color3.fromRGB(120, 122, 150), emit = 0, bright = 1, size = 4, grow = 1.5, endSize = 6, count = 10, speed = 30, life = 0.7, alpha = 0.3 })
		Fx.Shake(s.player == me and 1.3 or 0.4)
	end)
end
function ATTACK.dash(s, at)
	local flat = Vector3.new(at.X - s.pos.X, 0, at.Z - s.pos.Z)
	local d = flat.Magnitude > 0.1 and flat.Unit or Vector3.new(0, 0, -1)
	s.goal, s.fast, s.goalAt = at + d * 5, true, os.clock()
	local from = s.pos + UP * s.h * 0.4
	Fx.After(0.2, function()
		U.line(from, at + d * 8 + UP * s.h * 0.4, 1.2, s.def.c1, 0.3, { draw = 0.5, hold = 0.4 })
	end)
	Fx.After(0.35, function()
		for i = -1, 1, 2 do
			Fx.Flat(CFrame.lookAt(at + UP * 3, at + UP * 3 + d) * CFrame.Angles(0, 0, i * 0.8), V.slash, i == 1 and s.def.c1 or WHITE, 14, 22, 0.3, { spin = i * 120, bright = 2 })
		end
		Fx.Impact(at + UP * 3, 8, s.def.c1, s.def.c2, { smoke = false })
		blow(s, at, "body")
	end)
end
function ATTACK.projectile(s, at)
	local from = s.rig:at("Head").Position
	local t = U.trail(WHITE, s.def.c1, 2.4, 0.3)
	local mid = from:Lerp(at, 0.5) + UP * 7
	U.sphere(function(a)
		local p = from:Lerp(mid, a):Lerp(mid:Lerp(at + UP * 2, a), a)
		t.move(p)
		return p
	end, 2.4, 2.8, 0.35, s.def.c1, { t0 = 0, t1 = 0 })
	Fx.After(0.35, function()
		t.kill()
		Fx.Impact(at + UP * 2.5, 9, s.def.c1, s.def.c2, { tex = V.star })
		blow(s, at, "star")
		U.ground(at, V.ring, s.def.c1, 5, 20, 0.4, {})
		Fx.Burst(at + UP * 2, { tex = V.star, c1 = s.def.c1, c2 = s.def.c2, size = 1.6, count = 12, speed = 34, life = 0.5 })
	end)
end
function ATTACK.beam(s, at)
	local from = s.rig:at("Head").Position
	Fx.After(0.2, function()
		-- a stream of overlapping soft glows, not a tube
		for i = 0, 10 do
			local p = from:Lerp(at + UP * 2, i / 10)
			U.sprite(p, V.glow, i % 2 == 0 and s.def.c1 or s.def.c2, 3 + i * 0.3, 6 + i * 0.5, 0.35 + i * 0.012, { hold = 0.4, alpha = 0.1, bright = 1.8 })
			Fx.Burst(p, { tex = V.flame, c1 = s.def.c1, c2 = s.def.c2, size = 2.6, count = 2, speed = 7, life = 0.45, gravity = 10, emit = 0.8 })
		end
	end)
	Fx.After(0.35, function()
		U.beam(at, 24, 9, 0.5, s.def.c1, { from = 0.3 })
		blow(s, at, "fire")
		U.ground(at, V.fissure, s.def.c2, 8, 17, 0.9, { hold = 0.4 })
	end)
end
function ATTACK.storm(s, at)
	U.sprite(at + UP * 24, V.cloud, s.def.c2:Lerp(Color3.fromRGB(40, 40, 80), 0.6), 12, 24, 0.7, { alpha = 0.15, hold = 0.6 })
	Fx.After(0.32, function()
		U.strike(at, 34, s.def.c1, 0.35, { wide = 1.4 })
		U.Arc(s.rig:at("Head").Position, at + UP * 24, s.def.c1, s.def.c2, 0.25)
	end)
end

function SummonFx.Active(player)
	return live[(player or me).UserId] ~= nil
end

function SummonFx.Start()
	State.On("Fx:Summon", start)
	State.On("Fx:SummonAct", function(userId, attack, pos, at)
		local s = live[userId]
		if s and ATTACK[attack] then
			s.aim = at
			s.actAt = os.clock()
			ATTACK[attack](s, at)
			U.sound({ mine = s.player == me, center = at }, "summon_hit", rnd(0.95, 1.05), 0.4)
		end
	end)
	State.On("Fx:SummonEnd", stop)
	Players.PlayerRemoving:Connect(function(p)
		stop(p.UserId)
	end)
	RunService.RenderStepped:Connect(function(dt)
		local now = os.clock()
		for userId, s in pairs(live) do
			local hrp = s.player and s.player.Character and s.player.Character:FindFirstChild("HumanoidRootPart")
			if now > s.ends or not hrp then
				stop(userId)
				continue
			end
			-- trots along beside its master between attacks
			local back = hrp.CFrame * CFrame.new(9, 0, 4)
			local rest = Vector3.new(back.X, hrp.Position.Y - 3, back.Z)
			local goal, rate = rest, 4
			local lift = 0
			if s.goal then
				local t = now - s.goalAt
				if t > 0.6 then
					s.goal, s.leap, s.fast = nil, nil, nil
				else
					local d = Vector3.new(s.goal.X - s.pos.X, 0, s.goal.Z - s.pos.Z)
					goal = s.goal - (s.leap and d.Magnitude > 5 and d.Unit * 3 or Vector3.zero)
					rate = 11
					lift = s.leap and math.sin(math.min(1, t / 0.35) * math.pi) * 9 or 0
				end
			end
			local before = s.pos
			s.pos = s.pos:Lerp(goal, 1 - math.exp(-rate * dt))
			if (s.pos - rest).Magnitude > 90 then
				s.pos = rest
			end
			local step = Vector3.new(s.pos.X - before.X, 0, s.pos.Z - before.Z)
			local speed = step.Magnitude / math.max(dt, 1e-3)
			s.run += (math.clamp(speed / 14, 0, 1) - s.run) * math.min(1, dt * 8)
			s.phase += dt * (3 + 8 * s.run)
			local look = s.aim and s.actAt and now - s.actAt < 0.9 and Vector3.new(s.aim.X - s.pos.X, 0, s.aim.Z - s.pos.Z) or hrp.CFrame.LookVector
			local want = math.atan2(-look.X, -look.Z)
			s.yaw += ((want - s.yaw + math.pi) % (2 * math.pi) - math.pi) * (1 - math.exp(-9 * dt))
			local acting = s.actAt and now - s.actAt < 1
			s.rig.blend = acting and 1 - math.exp(-30 * dt) or nil
			s.rig.busy = acting
			Cosmetics.Walk(s.rig, s.phase, s.run, now)
			local pitch = 0
			if s.actAt and now - s.actAt < 0.6 then
				local t = (now - s.actAt) / 0.6
				-- drawn back, then the whole body goes into it
				local pull = t < 0.4 and math.sin(t / 0.4 * math.pi / 2) or 0
				local hit = t >= 0.4 and math.sin(((t - 0.4) / 0.6) ^ 0.6 * math.pi) or 0
				pitch = 0.22 * pull - 0.3 * hit
				local J = s.rig.joints
				s.rig.coil = pull * 1.2 - hit * 0.8
				s.rig:turn("Jaw", -30 * hit - 8 * pull, 0, 0)
				s.rig:turn("Head", 14 * pull - 16 * hit, 0, 0)
				if J.LegFR then
					s.rig:turn("LegFR", -14 * pull + 70 * hit, 0, 0)
					s.rig:turn("LegFL", -14 * pull + 52 * hit, 0, 0)
					s.rig:turn("ShinFR", -60 * pull - 10 * hit, 0, 0)
					s.rig:turn("ShinFL", -60 * pull - 10 * hit, 0, 0)
				elseif J.ArmR then
					s.rig:turn("ArmR", 150 * pull + 60 * hit, -30 * pull + 40 * hit, 0)
					s.rig:turn("ForeR", 70 * pull + 6 * hit, 0, 0)
					s.rig:turn("Body", 0, -24 * pull + 26 * hit, 0)
				end
				if J.WingR then
					s.rig:turn("WingR", 0, 30 * pull - 40 * hit, -46 * pull + 30 * hit)
					s.rig:turn("WingL", 0, -30 * pull + 40 * hit, 46 * pull - 30 * hit)
				end
			else
				s.rig.coil = nil			end
			local grow = (now - s.born) / 0.3
			s.rig:scale(math.max(0.05, U.back(math.clamp(grow, 0, 1))))
			s.rig:alpha(grow < 0 and 1 or 0)
			local bob = s.def.fly and 3 + math.sin(now * 2.6) * 0.8 or math.abs(math.sin(s.phase)) * 0.8 * s.run
			s.rig:put(CFrame.new(s.pos + UP * (bob + lift)) * CFrame.Angles(0, s.yaw, 0) * CFrame.Angles(pitch, 0, 0) * Alive.Lean(s.rig))
		end
	end)
end

return SummonFx
