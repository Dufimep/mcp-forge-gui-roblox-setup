-- StarterPlayer.StarterPlayerScripts.Client.Enemies (ModuleScript)
-- Draws this player's enemies and the world boss from the server's Motion stream: smooth
-- interpolation, walk bob, attack lunges, hit flashes, health bars and defeat bursts.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local Format = require(ReplicatedStorage.Shared.Format)
local State = require(script.Parent.State)
local Sound = require(script.Parent.Sound)
local Fx = require(script.Parent.Fx)
local Rig = require(script.Parent.Rig)
local Alive = require(script.Parent.Alive)
local BossAnim = require(script.Parent.BossAnim)
local BossFx = require(script.Parent.BossFx)
local Epic = require(script.Parent.Epic)
local Icons = require(ReplicatedStorage.Shared.Icons)
local Forge = require(ReplicatedStorage.Shared.Forge)
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local Enemies = { list = {}, titan = nil }
local folder = workspace:WaitForChild("Live")

-- look: { name, color, size, brk } of an elite or a treasure spirit
local function makeBar(part, def, boss, look)
	look = look or {}
	local g = Instance.new("BillboardGui")
	-- mostly screen-sized so plates stay readable and never fill the view up close
	g.Size = boss and UDim2.new(2, 110, 0.4, 24) or UDim2.new(1, 62, 0.25, 16)
	g.StudsOffsetWorldSpace = Vector3.new(0, def.height * 0.5 * (look.size or 1) + (boss and 2.6 or 1.4), 0)
	g.LightInfluence = 0
	g.MaxDistance = 120
	local name = Instance.new("TextLabel")
	name.BackgroundTransparency = 1
	name.Size = UDim2.fromScale(1, 0.55)
	name.Font = Enum.Font.FredokaOne
	name.TextScaled = true
	name.TextColor3 = boss and Color3.fromRGB(255, 130, 120) or look.color or Color3.new(1, 1, 1)
	name.Text = look.name or def.name
	local st = Instance.new("UIStroke")
	st.Thickness = 2
	st.Color = Color3.fromRGB(24, 18, 46)
	st.Parent = name
	name.Parent = g
	local back = Instance.new("Frame")
	back.Size = UDim2.fromScale(0.9, 0.3)
	back.Position = UDim2.fromScale(0.05, 0.62)
	back.BackgroundColor3 = Color3.fromRGB(24, 18, 46)
	back.BorderSizePixel = 0
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0.5, 0)
	c.Parent = back
	local fill = Instance.new("Frame")
	fill.Size = UDim2.new(1, -4, 1, -4)
	fill.Position = UDim2.fromOffset(2, 2)
	fill.BackgroundColor3 = boss and Color3.fromRGB(255, 80, 90) or look.color or Color3.fromRGB(110, 230, 100)
	fill.BorderSizePixel = 0
	c:Clone().Parent = fill
	fill.Parent = back
	back.Parent = g
	local brk
	if look.brk then
		-- the guard: broken, it takes far more
		g.Size = UDim2.new(1.6, 90, 0.34, 22)
		brk = Instance.new("Frame")
		brk.Size = UDim2.new(0, 0, 0.1, 0)
		brk.Position = UDim2.fromScale(0.05, 0.95)
		brk.BackgroundColor3 = Color3.fromRGB(255, 220, 110)
		brk.BorderSizePixel = 0
		c:Clone().Parent = brk
		brk.Parent = g
	end
	g.Parent = part
	return fill, g, brk
end

-- What an elite burns with: one emitter each, never more.
local AURA = { giant = "smoke", swift = "leaf", volatile = "flame", vampire = "petal", warded = "star", storm = "bolt", splitter = "ripple", phantom = "smoke", berserk = "flame" }
local function aura(rig, h, tex, c, rate)
	local a = Instance.new("Attachment")
	a.Position = Vector3.new(0, h * 0.35, 0)
	a.Parent = rig.root
	local p = Instance.new("ParticleEmitter")
	p.Texture = Icons.Vfx[tex or "star"]
	p.Color = ColorSequence.new(c:Lerp(Color3.new(1, 1, 1), 0.35), c)
	p.LightEmission, p.LightInfluence, p.Brightness = 0.7, 0, 1.5
	p.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, h * 0.06), NumberSequenceKeypoint.new(0.3, h * 0.16), NumberSequenceKeypoint.new(1, 0) })
	p.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(0.3, 0.2), NumberSequenceKeypoint.new(1, 1) })
	p.Lifetime = NumberRange.new(0.5, 0.9)
	p.Rate = Fx.Low() and rate * 0.5 or rate
	p.Speed = NumberRange.new(h * 0.4, h * 0.8)
	p.SpreadAngle = Vector2.new(24, 24)
	p.Rotation, p.RotSpeed = NumberRange.new(0, 360), NumberRange.new(-120, 120)
	p.Shape, p.ShapeStyle = Enum.ParticleEmitterShape.Cylinder, Enum.ParticleEmitterShapeStyle.Volume
	p.Parent = a
	return a
end

local function makePart(kind, def)
	local rig = Rig.find("Enemies", kind, def.height, folder)
	-- an invisible part at the middle carries the name plate and answers "where is it"
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Transparency = true, false, false, false, 1
	p.Size = Vector3.new(0.4, 0.4, 0.4)
	p.Parent = folder
	local hl = rig:glow(Color3.new(1, 1, 1), Color3.new(1, 1, 1), 1, 1)
	hl.Enabled = false
	return p, hl, rig
end

local function spawnEnemy(info)
	local def = Config.Enemies[info.kind]
	local p, hl, rig = makePart(info.kind, def)
	local trait = info.elite and Config.Affixes[info.elite]
	local big = trait and trait.size or info.lucky and 1.15 or 1
	local look
	if trait then
		look = { name = trait.name .. " " .. def.name, color = trait.c, size = big, brk = info.brk }
	elseif info.lucky then
		look = { name = "Treasure Spirit", color = Config.Lucky.c }
	end
	local fill, gui, brkBar = makeBar(p, def, info.boss, look)
	local e = {
		big = big, elite = info.elite, trait = trait, lucky = info.lucky, image = info.image, brkBar = brkBar, brk = 0,
		id = info.id, kind = info.kind, def = def, part = p, rig = rig, hl = hl, fill = fill, gui = gui, boss = info.boss,
		pos = info.pos, target = info.pos, yaw = 0, targetYaw = 0, hp = info.hp, max = info.max, phase = math.random() * 6, born = os.clock(), moved = 0, flash = 0,
	}
	Enemies.list[info.id] = e
	if trait then
		rig:tint(trait.c, 0.3)
		aura(rig, def.height * big, AURA[info.elite], trait.c, 14)
		State.Emit("Elite", trait, def)
	elseif info.lucky then
		rig:tint(Config.Lucky.c, 0.62, Enum.Material.Neon)
		aura(rig, def.height, "star", Config.Lucky.c, 16)
		State.Emit("LuckyCame")
	elseif info.image then
		rig:tint(Color3.fromRGB(176, 110, 255), 0.55)
		rig:alpha(0.45)
	end
	Fx.Burst(info.pos + Vector3.new(0, 2, 0), { tex = require(ReplicatedStorage.Shared.Icons).Vfx.smoke, emit = 0.2, size = 2.4, grow = 1.4, endSize = 3, count = 6, speed = 10, life = 0.5, alpha = 0.3 })
	if info.boss then
		State.Emit("BossBar", def.name, info.hp, info.max, info.kind)
	end
end

function Enemies.SetHp(e, hp)
	e.hp = hp
	local r = math.clamp(hp / e.max, 0, 1)
	e.fill.Size = UDim2.new(r, -4, 1, -4)
	e.fill.Visible = r > 0.02
	if e.boss then
		State.Emit("BossBar", e.def.name, hp, e.max)
	end
end

-- share 0..1 of the way to a Break
function Enemies.SetBreak(e, share)
	e.brk = share
	if e.boss then
		State.Emit("BossBreak", share)
	elseif e.brkBar then
		e.brkBar.Size = UDim2.new(0.9 * math.clamp(share, 0, 1), 0, 0.1, 0)
	end
end

-- Whoever stands between the camera and what it looks at becomes a shade for as long as this is asked for; no
-- arguments: everybody is back.
local veiled = {}
function Enemies.Veil(eye, look, all)
	for _, e in pairs(Enemies.list) do
		local on = false
		if eye then
			local at, line = e.part.Position, look - eye
			local k = math.clamp((at - eye):Dot(line) / math.max(0.01, line:Dot(line)), 0, 0.85)
			on = (at - (eye + line * k)).Magnitude < e.def.height * e.big * 0.55 + 2.2 or all == true
		end
		if on and not veiled[e] then
			veiled[e] = e.rig.fade or 0
			e.rig:alpha(0.94)
			e.gui.Enabled = false
		elseif not on and veiled[e] then
			e.rig:alpha(veiled[e])
			e.gui.Enabled = true
			veiled[e] = nil
		end
	end
	if not eye then
		table.clear(veiled)
	end
end

function Enemies.Center(e)
	return e.part.Position
end

-- An enemy, the world boss or the rival of a duel by the id the server uses.
function Enemies.Get(id)
	if id == "titan" then
		return Enemies.titan
	elseif id == "duel" then
		return Enemies.foe
	end
	return Enemies.list[id]
end

function Enemies.Flash(e, crit)
	if e.foe then
		State.Emit("DuelFlash", e, crit)
		return
	end
	e.flash = 1
	e.punch = 1
	if e.titan or os.clock() - (e.joltAt or 0) > 0.09 then
		e.joltAt = os.clock()
		e.rig:jolt((e.titan and 0.12 or e.boss and 0.35 or 0.8) * (crit and 1.5 or 1))
	end
	e.hl.FillColor = crit and Color3.fromRGB(255, 224, 120) or Color3.new(1, 1, 1)
end

-- Struck: it reels away from the blow, twisting, and hangs there for the moment the blow holds.
function Enemies.Reel(e, from, heavy, hold)
	local d = e.pos - from
	local yaw = math.atan2(-d.X, -d.Z) - e.yaw
	e.reel = math.min(1.25, (e.reel or 0) * 0.5 + (heavy and 1.1 or 0.7))
	e.reelX, e.reelZ = math.cos(yaw), math.sin(yaw) -- where the blow came from, seen from its own eyes
	e.reelY = (math.random(0, 1) * 2 - 1) * (heavy and 0.55 or 0.3)
	e.stop = os.clock() + (e.titan and 0 or e.boss and hold * 0.5 or hold)
	if heavy and not e.boss and not e.titan then
		e.hopAt = os.clock()
	end
end

local function remove(id)
	local e = Enemies.list[id]
	if e then
		Enemies.list[id] = nil
		e.rig:kill()
		e.part:Destroy()
	end
end

local function rewards(e, info, at)
	if info.chi then
		Fx.Number(at + Vector3.new(0, 2, 0), "+" .. Format.num(info.chi), Color3.fromRGB(120, 226, 255), 0.75)
	end
	if info.coins and info.coins > 0 then
		Fx.Number(at + Vector3.new(0, 4, 0), "+" .. Format.num(info.coins) .. " Coins", Color3.fromRGB(255, 214, 80), 0.75)
		Sound.Play("coin", 1.3, 0.25)
		State.Emit("CoinFly", 3)
	end
	if info.souls then
		Fx.Number(at + Vector3.new(0, 6, 0), "+" .. Format.num(info.souls) .. (info.souls == 1 and " Soul" or " Souls"), Color3.fromRGB(196, 150, 255), 1)
		Sound.Play("unlock", 0.8, 0.4)
	end
	if info.mats and info.mats[1] then
		for i, m in ipairs(info.mats) do
			local mat = Forge.MatById[m[1]]
			Fx.Number(at + Vector3.new(0, 7 + i * 1.8, 0), "+" .. m[2] .. " " .. mat.name, mat.c:Lerp(Color3.new(1, 1, 1), 0.25), mat.core and 1.05 or 0.8)
		end
		State.Emit("Materials", info.mats)
	end
	if info.relics then
		Fx.Number(at + Vector3.new(0, 8, 0), "+" .. info.relics .. " Relics", Color3.fromRGB(120, 255, 206), 1)
	end
end

local function defeat(info)
	local e = Enemies.list[info.id]
	if not e then
		return
	end
	Enemies.list[info.id] = nil
	if info.finish then
		-- a boss falls: that is a scene of its own
		rewards(e, info, e.part.Position)
		State.Emit("BossBar", nil)
		BossFx.Fall(e)
		return
	elseif e.image or not info.chi and not info.other and not e.boss and e.kind ~= "dummy" then
		-- swept away with its master
		local at = e.part.Position
		Fx.Burst(at, { tex = Icons.Vfx.smoke, c1 = Color3.fromRGB(226, 196, 255), c2 = Color3.fromRGB(110, 70, 190), emit = 0.3, size = 2.6, grow = 1.5, endSize = 4, count = 7, speed = 14, life = 0.6, alpha = 0.25 })
		e.rig:kill()
		e.part:Destroy()
		if info.chi then
			rewards(e, info, at)
		end
		return
	end
	local zone = Config.Zones[1]
	if State.stage then
		zone = Config.Zones[Config.Stages[State.stage.stage].zone]
	end
	local at = e.part.Position
	e.gui:Destroy()
	local cf = e.rig.root.CFrame
	local h = e.def.height * (e.big or 1)
	local k = (e.boss or e.elite) and 0.95 or 0.42
	e.hl.Enabled = true
	e.hl.FillTransparency = 0.25
	-- thrown back, limbs flying, falls over, then goes up in light
	local rig, J = e.rig, e.rig.joints
	local way = math.random(0, 1) * 2 - 1
	local how = J.LegFR and math.random(1, 2) or math.random(1, 3) -- over backwards | whirled into the air | on its face
	rig.busy, rig.blend, rig.coil = true, 0.35, nil
	rig:jolt(1.6)
	Fx.Run(k, function(a)
		local fall = math.min(1, a / 0.55)
		fall = fall < 0.78 and (fall / 0.78) ^ 2 or 1 - math.sin((fall - 0.78) / 0.22 * math.pi) * 0.08
		local gone = math.max(0, (a - 0.6) / 0.4)
		e.hl.FillTransparency = 0.7 - 0.6 * gone
		rig:scale(math.max(0.02, 1 - gone ^ 2) * (e.big or 1))
		rig:turn("Head", 34 * fall, 12 * way, 0)
		rig:turn("Jaw", -30, 0, 0)
		if J.LegFR then
			for i, q in ipairs({ "FR", "FL", "BR", "BL" }) do
				rig:turn("Leg" .. q, (i <= 2 and 50 or -34) * fall + math.sin(a * 24 + i * 2) * 12, 0, 0)
				rig:turn("Shin" .. q, -46 * fall, 0, 0)
			end
		else
			rig:turn("ArmR", 120 * fall + math.sin(a * 26) * 14, 0, 46 * fall)
			rig:turn("ArmL", 104 * fall + math.sin(a * 23) * 14, 0, -46 * fall)
			rig:turn("LegBR", 52 * fall, 0, 0)
			rig:turn("LegBL", 24 * fall, 0, 0)
			rig:turn("ShinBR", -56 * fall, 0, 0)
			rig:turn("ShinBL", -30 * fall, 0, 0)
			rig:turn("WingR", 0, 0, -50 * fall)
			rig:turn("WingL", 0, 0, 50 * fall)
		end
		local lie = J.LegFR and CFrame.Angles(0, 0, way * 1.35 * fall) or CFrame.Angles(1.3 * fall, 0.3 * way * fall, 0)
		local hop = math.sin(math.min(1, a / 0.5) * math.pi) * h * (how == 2 and 0.75 or 0.16)
		if how == 2 then
			lie = CFrame.Angles(0, way * 9 * math.min(1, a / 0.62), 0) * CFrame.Angles(1.1 * fall, 0, way * 0.6 * fall)
		elseif how == 3 then
			lie = CFrame.Angles(-1.25 * fall, 0.4 * way * fall, 0)
		end
		rig:put(cf * CFrame.new(0, hop + gone * h * 0.35, h * (how == 3 and -0.2 or 0.3) * fall) * lie)
	end, function()
		e.rig:kill()
		e.part:Destroy()
		local c = e.trait and e.trait.c or e.lucky and Config.Lucky.c or zone.c
		local ink = State.film or State.ink and os.clock() - State.inkAt < 2.5 and State.ink
		if ink then
			-- inside a directed ultimate they go the way everything else there goes: in ink, or in light
			if State.light then
				Fx.Sprite(at, Icons.Vfx.gleam, Color3.new(1, 1, 1), h * 0.5, h * 2, 0.3, { bright = 2.6, rot = math.random(0, 90) })
				Fx.Burst(at, { tex = Icons.Vfx.star, c1 = Color3.fromRGB(255, 214, 130), c2 = ink, size = h * 0.09, count = 6, speed = h * 3, life = 0.8, gravity = 10, drag = 3, bright = 2.4 })
			end
			Fx.Sprite(at, State.light and Icons.Film.star or Icons.Film.inkburst, ink, h * 1.6, h * 2.2, 0.45, { bright = 2.2, hot = 0.6, rot = math.random(0, 360) })
			if State.film then
				return
			end
		else
			Fx.Defeat(at, c, e.boss or e.elite)
		end
		if e.boss or e.elite then
			Fx.Shake(e.boss and 2 or 1.2)
		end
		if e.elite then
			-- what held it together lets go
			Epic.Blow(e.pos, { style = "void", c1 = c:Lerp(Color3.new(1, 1, 1), 0.4), c2 = c, r = 7, power = 1, calm = true })
		end
		if e.elite == "volatile" then
			BossFx.Erupt("fire", e.pos, 9, true)
		end
	end)
	Sound.Play("defeat", e.boss and 0.7 or math.random(90, 120) / 100)
	rewards(e, info, at)
	if e.boss then
		State.Emit("BossBar", nil)
	end
end

-- World boss --------------------------------------------------------------------------------------------
local function clearTitan()
	if Enemies.titan then
		Enemies.titan.rig:kill()
		Enemies.titan.part:Destroy()
		Enemies.titan = nil
	end
end

local function spawnTitan(info)
	clearTitan()
	local def = Config.Enemies[info.id]
	local p, hl, rig = makePart(info.id, def)
	local t = { id = "titan", kind = info.id, def = def, part = p, rig = rig, hl = hl, pos = info.pos, target = info.pos, yaw = 0, targetYaw = 0, hp = info.hp, max = info.max, phase = 0, born = os.clock(), boss = true, titan = true, flash = 0, moved = 0 }
	Enemies.titan = t
	if info.fresh then
		-- falls from the sky
		t.dropUntil = os.clock() + 0.9
		task.delay(0.9, function()
			BossFx.Erupt("rock", info.pos, 24, true)
			BossFx.Roar(t, 1.3)
			Fx.Shake(3)
		end)
		Sound.Play("boss", 0.9, 0.8)
	end
end

-- seconds: when the blow lands (the server's mark goes off then)
function Enemies.Act(e, act, seconds)
	e.act = act
	e.actAt = os.clock()
	e.actLen = seconds
	e.mirror = not e.mirror
	e.nth = (e.nth or math.random(0, 3)) + 1
	e.under = act == "burrow" and os.clock() + 4 or nil
	e.landed = nil
end
BossFx.Act = Enemies.Act

-- What the limbs do in an attack: every build strikes with what it has.
local function limbs(e, rig, pull, hit, high, now)
	local J = rig.joints
	local up = math.max(pull, high)
	local side = e.id == "titan" and 1 or (tonumber(e.id) or 0) % 2 * 2 - 1
	rig:turn("Jaw", -10 * up - 36 * hit, 0, 0)
	local var = e.act == "attack" and not e.titan and (e.nth or 0) % 4 or 0
	if J.LegFR and var == 1 then
		-- one paw high, raked across
		local R, L = side > 0 and "R" or "L", side > 0 and "L" or "R"
		rig:turn("LegF" .. R, 116 * pull + 34 * hit, 0, side * (24 * pull - 30 * hit))
		rig:turn("ShinF" .. R, -64 * pull - 6 * hit, 0, 0)
		rig:turn("LegF" .. L, 16 * pull - 20 * hit, 0, 0)
		rig:turn("Body", 14 * pull - 8 * hit, side * (-18 * pull + 26 * hit), side * (10 * pull - 14 * hit))
		rig:turn("Head", -8 * pull + 6 * hit, side * (20 * pull - 24 * hit), 0)
		rig:turn("Tail", 10 * pull, side * (30 * pull - 40 * hit), 0)
	elseif J.LegFR and var == 2 then
		-- a bite: low, long, and shaken
		for _, k in ipairs({ "FR", "FL" }) do
			rig:turn("Leg" .. k, 44 * pull + 10 * hit, 0, 0)
			rig:turn("Shin" .. k, -84 * pull - 20 * hit, 0, 0)
		end
		rig:turn("Body", -14 * pull + 4 * hit, 0, 0)
		rig:turn("Head", 26 * pull - 20 * hit, math.sin(now * 46) * 22 * hit, math.sin(now * 46) * 16 * hit)
		rig:turn("Jaw", -44 * pull - 8 * hit, 0, 0)
		rig:turn("Tail", 34 * pull - 10 * hit, math.sin(now * 20) * 14 * pull, 0)
	elseif J.LegFR and var == 3 then
		-- round on itself, tail first
		for i, k in ipairs({ "FR", "FL", "BR", "BL" }) do
			rig:turn("Leg" .. k, 24 * pull + (i % 2 == 0 and 40 or -40) * hit, 0, 0)
			rig:turn("Shin" .. k, -50 * pull - 30 * hit, 0, 0)
		end
		rig:turn("Body", 0, side * (-24 * pull + 20 * hit), 0)
		rig:turn("Tail", 30 * hit, side * (40 * pull - 70 * hit), 0)
		rig:turn("Head", 0, side * (24 * pull - 30 * hit), 0)
	elseif J.ArmR and not J.LegFR and var == 1 then
		-- both hands over the head, down with all its weight
		rig:turn("ArmR", 186 * pull + 48 * hit, 6 * hit, 12 * pull)
		rig:turn("ArmL", 186 * pull + 48 * hit, -6 * hit, -12 * pull)
		rig:turn("ForeR", 54 * pull + 4 * hit, 0, 0)
		rig:turn("ForeL", 54 * pull + 4 * hit, 0, 0)
		rig:turn("Body", 16 * pull - 34 * hit, 0, 0)
		rig:turn("Head", 4 * pull + 18 * hit, 0, 0)
		rig:turn("LegBR", -16 * pull + 50 * hit, 0, 0)
		rig:turn("ShinBR", -20 * pull - 60 * hit, 0, 0)
		rig:turn("LegBL", 10 * pull - 24 * hit, 0, 0)
		rig:turn("ShinBL", -24 * pull - 10 * hit, 0, 0)
	elseif J.ArmR and not J.LegFR and var == 2 then
		-- arms out, a full turn
		rig:turn("ArmR", 84 * pull + 88 * hit, side * (-30 * pull) - 70 * hit, 0)
		rig:turn("ArmL", 84 * pull + 88 * hit, side * (-30 * pull) + 70 * hit, 0)
		rig:turn("ForeR", 50 * pull + 4 * hit, 0, 0)
		rig:turn("ForeL", 50 * pull + 4 * hit, 0, 0)
		rig:turn("Body", -8 * pull - 6 * hit, side * -44 * pull, 0)
		rig:turn("Head", 0, side * 36 * pull, 0)
		rig:turn("LegBR", 24 * pull + 20 * hit, 0, 8 * hit)
		rig:turn("LegBL", 24 * pull - 16 * hit, 0, -8 * hit)
		rig:turn("ShinBR", -50 * pull - 40 * hit, 0, 0)
		rig:turn("ShinBL", -50 * pull - 10 * hit, 0, 0)
	elseif J.ArmR and J.LegBR and not J.LegFR and var == 3 then
		-- a kick with the whole leg
		local R, L = side > 0 and "R" or "L", side > 0 and "L" or "R"
		rig:turn("LegB" .. R, 92 * pull + 98 * hit, 0, 0)
		rig:turn("ShinB" .. R, -112 * pull - 4 * hit, 0, 0)
		rig:turn("LegB" .. L, -6 * pull - 20 * hit, 0, 0)
		rig:turn("ShinB" .. L, -20 * pull - 12 * hit, 0, 0)
		rig:turn("Body", -8 * pull + 16 * hit, side * (16 * pull - 18 * hit), 0)
		rig:turn("Head", 4 * pull - 12 * hit, 0, 0)
		rig:turn("Arm" .. R, 60 * pull - 40 * hit, 0, side * (10 * pull + 34 * hit))
		rig:turn("Arm" .. L, 70 * pull + 90 * hit, 0, 0)
		rig:turn("Fore" .. R, 80 * pull + 40 * hit, 0, 0)
		rig:turn("Fore" .. L, 80 * pull + 60 * hit, 0, 0)
	elseif J.LegFR then
		if high > 0 then -- up on the hind legs
			for _, k in ipairs({ "FR", "FL" }) do
				rig:turn("Leg" .. k, 88 * high, 0, 0)
				rig:turn("Shin" .. k, -70 * high, 0, 0)
			end
			rig:turn("Head", 20 * high, 0, 0)
		else -- crouches, then springs
			for _, k in ipairs({ "FR", "FL", "BR", "BL" }) do
				local front = string.sub(k, 1, 1) == "F"
				rig:turn("Leg" .. k, (front and 26 or 30) * pull + (front and 70 or -52) * hit, 0, 0)
				rig:turn("Shin" .. k, -58 * pull - (front and 8 or 14) * hit, 0, 0)
			end
			rig:turn("Head", -12 * pull + 12 * hit, 0, 0)
			rig:turn("Hip", 8 * pull - 10 * hit, 0, 0)
			rig:turn("Tail", 22 * pull - 26 * hit, 0, 0)
		end
	elseif J.ArmR then
		if high > 0 then -- both arms to the sky, then down
			rig:turn("ArmR", 176 * high, 0, 14 * high)
			rig:turn("ArmL", 176 * high, 0, -14 * high)
			rig:turn("ForeR", 30 * high + 6 * math.sin(now * 30) * high, 0, 0)
			rig:turn("ForeL", 30 * high + 6 * math.sin(now * 31) * high, 0, 0)
			rig:turn("Head", 16 * high, 0, 0)
			rig:turn("Body", 6 * high, 0, 0)
		elseif hit > 0 and (e.act == "cast" or e.act == "slam" or e.act == "charge" or e.act == "leap") then
			rig:turn("ArmR", 52 * hit, 8 * hit, 0)
			rig:turn("ArmL", 52 * hit, -8 * hit, 0)
			rig:turn("ForeR", 6, 0, 0)
			rig:turn("ForeL", 6, 0, 0)
			rig:turn("Body", -22 * hit, 0, 0)
			rig:turn("LegBR", 34 * hit, 0, 0)
			rig:turn("ShinBR", -48 * hit, 0, 0)
		else
			-- coils away, then the hips, the shoulder and the hand come round one after another
			local R, L = side > 0 and "R" or "L", side > 0 and "L" or "R"
			rig:turn("Body", 6 * pull - 16 * hit, side * (-32 * pull + 36 * hit), 0)
			rig:turn("Head", -4 * pull + 8 * hit, side * (24 * pull - 24 * hit), 0)
			rig:turn("Arm" .. R, 132 * pull + 74 * hit, side * (-46 * pull + 54 * hit), side * 10 * pull)
			rig:turn("Fore" .. R, 84 * pull + 4 * hit, 0, 0)
			rig:turn("Arm" .. L, 58 * pull - 34 * hit, 0, -side * (8 * pull + 26 * hit))
			rig:turn("Fore" .. L, 64 * pull + 40 * hit, 0, 0)
			rig:turn("LegB" .. L, 12 * pull + 44 * hit, 0, 0)
			rig:turn("ShinB" .. L, -26 * pull - 46 * hit, 0, 0)
			rig:turn("LegB" .. R, -14 * pull - 26 * hit, 0, 0)
			rig:turn("ShinB" .. R, -20 * pull - 8 * hit, 0, 0)
		end
	else
		rig:turn("Head", 22 * up - 26 * hit, 0, 0)
	end
	if J.WingR then -- opened wide, then beaten forward
		rig:turn("WingR", 0, 24 * up - 52 * hit, 44 * up - 34 * hit)
		rig:turn("WingL", 0, -24 * up + 52 * hit, -44 * up + 34 * hit)
	end
end

-- Follows a value like something with weight: it sets off softly, arrives softly and never jumps, at any frame rate.
-- s: { value, speed }, w: how briskly
local function glide(s, want, w, dt)
	local x = s[1] - want
	local v = s[2] or x * 0
	local q = (v + x * w) * dt
	local e = math.exp(-w * dt)
	s[2] = (v - q * w) * e
	s[1] = want + (x + q) * e
	return s[1]
end
Enemies.Glide = glide

local TAU = math.pi * 2
-- Whom it looks at: the player nearest to it, chosen anew a few times a second (Alive turns the head there)
local function watched(e, now)
	if now > (e.lookAt or 0) then
		e.lookAt = now + 0.3 + math.random() * 0.2
		local best, who = 70, nil
		for _, p in ipairs(Players:GetPlayers()) do
			local char = p.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			local d = hrp and (hrp.Position - e.pos).Magnitude
			if d and d < best then
				best, who = d, hrp
			end
		end
		e.watch = who
	end
	return e.watch and e.watch.Parent and e.watch.Position + Vector3.new(0, 1.5, 0) or nil
end

local function stepOne(e, dt, now)
	local before = e.pos
	local g = e.glide
	if not g then
		g = { at = { e.pos }, yaw = { e.yaw }, pitch = { 0 }, fwd = { 0 }, up = { 0 }, sy = { 1 }, turn = { 0 }, roll = { 0 }, spin = { 0 }, high = { 0 } }
		e.glide = g
	end
	if g.at[1] ~= e.pos then
		g.at[1], g.at[2] = e.pos, nil -- it was put somewhere else
	end
	if (e.target - e.pos).Magnitude > 60 then
		g.at[1], g.at[2] = e.target, nil
	end
	-- positions come in a few times a second: between them it keeps its speed instead of starting and stopping
	e.pos = glide(g.at, e.target, 21, dt)
	g.yaw[1] = e.yaw
	e.yaw = glide(g.yaw, e.yaw + (e.targetYaw - e.yaw + math.pi) % TAU - math.pi, 17, dt)
	local speed = (e.pos - before).Magnitude / math.max(dt, 1e-3)
	e.moved += (math.clamp(speed / 10, 0, 1) - e.moved) * math.min(1, dt * 8)
	e.phase += dt * (5 + e.moved * 7)
	local size = e.big or 1
	e.grown = (e.grown or size) + (size - (e.grown or size)) * (1 - math.exp(-5 * dt)) -- a new phase makes it swell
	local h = e.def.height * e.grown
	local bob = math.abs(math.sin(e.phase)) * 0.12 * h * e.moved + math.sin(now * 2.4 + e.phase * 0.1) * 0.02 * h
	if e.def.fly then
		bob = e.def.fly + math.sin(now * 2.6) * 0.6
	end
	local sway = math.sin(e.phase) * 0.14 * e.moved
	local pitch, forward, sx, sy = 0, 0, 1, 1
	local whirl = 0 -- turns on the spot during a blow
	if e.stop then
		if now < e.stop then
			e.actAt = (e.actAt or 0) + dt
			sway += math.sin(now * 70) * 0.025
		else
			e.stop = nil
		end
	end
	local pull, hit, high = 0, 0, 0 -- drawn back, striking, reared up: 0..1 each
	sy = 1 + math.sin(e.phase * 2) * 0.05 * e.moved + math.sin(now * 2.4) * 0.012
	local pose, turned -- a boss's keyed move
	local near = e.titan or (e.pos - workspace.CurrentCamera.CFrame.Position).Magnitude < 90
	if e.dazeUntil then
		if now >= e.dazeUntil then
			e.dazeUntil = nil
			e.loose = now + 0.4
		elseif near then
			e.rig.blend, e.rig.busy = nil, true
			pose = BossAnim.Dazed(e.rig, e.kind, now - e.dazeAt, e.dazeUntil - now, now, dt)
		end
	end
	if not pose and e.act and e.actLen and BossAnim.Has(e.kind, e.act) then
		e.rig.blend, e.rig.busy = nil, true
		pose = BossAnim.Step(e.rig, e.kind, e.act, now - e.actAt, e.actLen, now, dt, e.mirror)
		if not pose then
			e.act, e.actLen = nil, nil
			e.loose = now + 0.4
		end
	end
	if pose then
		pitch, turned, forward = pose.pitch, pose, pose.fwd * h
		bob = bob * 0.3 + pose.up * h
		sy *= pose.sq
		sway = 0
	elseif e.under and now < e.under then
		bob = -1.6 * h
	end
	if e.act and not pose then
		local t = now - e.actAt
		if e.act == "attack" then
			local wind = e.actLen or (e.boss and 0.6 or 0.42)
			if t < wind + 0.46 then
				-- it draws back and keeps drawing, falls into the blow just before it lands, and swings on after it
				local draw = math.min(1, t / (wind * 0.8))
				local fall = math.clamp((t - wind + 0.11) / 0.2, 0, 1)
				local rest = math.clamp((t - wind - 0.14) / 0.32, 0, 1)
				fall = fall * fall * (3 - 2 * fall)
				rest = rest * rest * (3 - 2 * rest)
				pull = (draw * draw * (3 - 2 * draw) * 0.9 + 0.1 * math.min(1, t / wind)) * (1 - fall)
				hit = fall * (1 - rest)
				pitch, forward = 0.28 * pull - 0.42 * hit, (0.36 * hit - 0.15 * pull) * h
				sy *= 1 - 0.1 * pull + 0.08 * hit
				local a = math.clamp((t - wind) / 0.46, 0, 1)
				local var = e.titan and 0 or (e.nth or 0) % 4
				if var == 1 then
					bob += math.sin(math.min(1, a * 2.2) * math.pi) * 0.16 * h
				elseif (e.rig.joints.LegFR and var == 3 or not e.rig.joints.LegFR and var == 2) or not e.rig.joints.LegFR and not e.rig.joints.ArmR and var % 2 == 1 then
					local q = math.min(1, a / 0.9)
					whirl = q * q * (3 - 2 * q) * math.pi * 2 * (e.mirror and 1 or -1)
					pitch *= 0.3
				end
			else
				e.act = nil
			end
		elseif e.act == "leap" then
			if t < 0.95 then
				local a = math.min(1, t / 0.7)
				pull = a
				sy *= 1 - 0.24 * a
			elseif t < 1.5 then
				high = 1
				sy *= 1.12
				pitch = 0.2 - 0.6 * (t - 0.95) / 0.55
			else
				local a = math.min(1, (t - 1.5) / 0.3)
				hit = 1 - a
				sy *= 0.72 + 0.28 * a
				if not e.landed then
					e.landed = true
					e.rig:jolt(1.1)
				end
				if a >= 1 then
					e.act, e.landed = nil, nil
				end
			end
		else -- cast, slam, charge: rears up, trembles, then crashes down
			local wind = e.actLen or (e.act == "slam" and 1.3 or 1)
			if t < wind then
				local a = math.sin(math.min(1, t / wind * 1.2) * math.pi / 2)
				high = a
				pitch, forward = 0.3 * a, -0.06 * h * a
				bob += 0.06 * h * a + math.sin(now * 40) * 0.006 * h * a
			elseif t < wind + 0.55 then
				local a = (t - wind) / 0.55
				local q = math.min(1, a * 4.5)
				local r = math.max(0, (a - 0.4) / 0.6)
				hit = q * (2 - q) * (1 - r * r * (3 - 2 * r))
				high = (1 - q) ^ 2
				pitch = 0.3 * high - 0.36 * hit
				sy *= 1 - 0.12 * hit
				if not e.landed then
					e.landed = true
					e.rig:jolt(0.8)
				end
			else
				e.act, e.landed = nil, nil
			end
		end
	end
	-- every part of the movement has weight: no pose is ever jumped into
	pitch, forward = glide(g.pitch, pitch, 38, dt), glide(g.fwd, forward / h, 38, dt) * h
	sy, high = glide(g.sy, sy, 34, dt), glide(g.high, high, 34, dt)
	if turned then
		local yaw = turned.yaw
		g.turn[1] -= math.floor((g.turn[1] - yaw) / TAU + 0.5) * TAU
		turned.yaw, turned.roll = glide(g.turn, yaw, 40, dt), glide(g.roll, turned.roll, 34, dt)
	end
	sx = 2 - sy
	if (e.punch or 0) > 0 then
		e.punch = math.max(0, e.punch - dt * 6)
		local amt = e.titan and 0.02 or (e.boss and 0.05 or 0.16)
		sy *= 1 - amt * e.punch
		sx *= 1 + amt * e.punch
		forward -= (e.boss and 0.1 or 0.9) * e.punch
	end
	local reel = e.reel or 0
	local tilt, tiltZ, twist = 0, 0, 0
	if reel > 0.01 then
		if not e.stop then
			e.reel = reel * math.exp(-7.5 * dt)
		end
		local amt = e.titan and 0.02 or e.boss and 0.06 or 0.5
		tilt, tiltZ, twist = e.reelX * amt * reel, -e.reelZ * amt * reel, e.reelY * amt * 1.4 * reel
	elseif reel > 0 then
		e.reel = 0
	end
	if e.hopAt then
		local a = (now - e.hopAt) / 0.32
		if a >= 1 then
			e.hopAt = nil
		else
			bob += math.sin(a * math.pi) * 0.3 * h
		end
	end
	if e.gui then
		-- no name tags across a scene
		e.gui.Enabled = not (State.casting or State.showing) and now > (e.showUntil or 0) and not (e.under and now < e.under)
	end
	if e.flash > 0 then
		e.flash = math.max(0, e.flash - dt * 7)
		e.hl.Enabled = e.flash > 0.02
		e.hl.FillTransparency = 1 - e.flash * 0.75
	end
	local grow = math.min(1, (now - e.born) / 0.25)
	local scale = e.titan and 1 or (0.2 + 0.8 * (1 - (1 - grow) ^ 3))
	local drop = 0
	if e.dropUntil and now < e.dropUntil then
		drop = ((e.dropUntil - now) / 0.9) ^ 0.5 * 160
	end
	local rig = e.rig
	-- in steps: a new size costs a rebuild of every part, so breathing alone does not ask for one
	rig:scale(scale * e.grown * (sx * 0.35 + sy * 0.65))
	local stand = CFrame.new(e.pos + Vector3.new(0, bob + drop, 0)) * CFrame.Angles(0, e.yaw, 0) * CFrame.new(0, 0, -forward)
	if turned then
		rig:put(stand * CFrame.Angles(0, turned.yaw, 0) * CFrame.Angles(pitch, 0, turned.roll))
	else
		rig:put(stand * CFrame.Angles(-tilt, twist + whirl, tiltZ) * CFrame.Angles(pitch, 0, sway * 0.5) * Alive.Lean(rig, e.titan and 0.4 or 0.8))
	end
	e.part.CFrame = CFrame.new(e.pos + Vector3.new(0, bob + drop + h * 0.5 * scale, 0))
	-- limbs, only for what is near enough to see
	if pose then
		rig.fly = e.def.fly ~= nil
	elseif near then
		if e.act then
			e.loose = now + 0.4
		end
		rig.blend = now < (e.loose or 0) and 1 - math.exp(-30 * dt) or nil
		rig.busy, rig.fly = e.act ~= nil, e.def.fly ~= nil
		rig.coil = (pull + high * 0.8 - hit * 0.9) * 1.1
		rig.eyes = watched(e, now)
		Alive.Walk(rig, e.phase, e.moved, now)
		if e.act then
			limbs(e, rig, pull, hit, high, now)
		elseif reel > 0.15 and not e.boss then
			-- caught off balance: arms and head fly
			local J = rig.joints
			rig:turn("Head", 30 * reel * e.reelX, 26 * reel * e.reelY, 0)
			rig:turn("Jaw", -26 * reel, 0, 0)
			if J.ArmR and not J.LegFR then
				rig:turn("ArmR", 30 * reel, 0, 50 * reel)
				rig:turn("ArmL", 44 * reel, 0, -50 * reel)
				rig:turn("Body", 14 * reel * e.reelX, 24 * reel * e.reelY, 0)
				rig:turn("LegBR", 26 * reel, 0, 0)
				rig:turn("ShinBR", -34 * reel, 0, 0)
			end
			e.loose = now + 0.2
		end
		if e.kind == "hydra" then
			for i = 0, 7 do
				rig:turn(i == 3 and "Head" or "Head" .. i, math.sin(now * 1.6 + i) * 9 + 16 * (pull + high) - 24 * hit * (0.6 + 0.4 * math.sin(i * 2)), math.sin(now * 1.1 + i * 1.7) * 14, 0)
			end
		end
	end
end

function Enemies.Nearest(pos, range)
	local best, bestD
	for _, e in pairs(Enemies.list) do
		local d = Vector3.new(e.pos.X - pos.X, 0, e.pos.Z - pos.Z).Magnitude - e.def.radius * (e.big or 1)
		if d < range and (not bestD or d < bestD) and not (e.under and os.clock() < e.under) then
			best, bestD = e, d
		end
	end
	local t = Enemies.titan
	if t then
		local d = Vector3.new(t.pos.X - pos.X, 0, t.pos.Z - pos.Z).Magnitude - t.def.radius
		if d < range and (not bestD or d < bestD) then
			best, bestD = t, d
		end
	end
	-- a duel: the rival is seen from anywhere in the ring
	local foe = Enemies.foe
	if foe and foe.part then
		local d = Vector3.new(foe.pos.X - pos.X, 0, foe.pos.Z - pos.Z).Magnitude - foe.def.radius
		if d < math.max(range, 70) then
			best, bestD = foe, d
		end
	end
	return best, bestD
end

function Enemies.Start()
	Remotes.Motion.OnClientEvent:Connect(function(kind, packet)
		if kind == "E" then
			for i = 1, #packet, 5 do
				local e = Enemies.list[packet[i]]
				if e then
					e.target = Vector3.new(packet[i + 1], packet[i + 2], packet[i + 3])
					e.targetYaw = packet[i + 4]
				end
			end
		elseif kind == "T" and Enemies.titan then
			local t = Enemies.titan
			t.target = Vector3.new(packet[1], packet[2], packet[3])
			t.targetYaw = packet[4]
		end
	end)
	RunService.RenderStepped:Connect(function(dt)
		local now = os.clock()
		for _, e in pairs(Enemies.list) do
			stepOne(e, dt, now)
		end
		if Enemies.titan then
			stepOne(Enemies.titan, dt, now)
		end
	end)
	State.On("Fx:EnemySpawn", spawnEnemy)
	State.On("Fx:EnemyDie", defeat)
	State.On("Fx:EnemyClear", function()
		for id in pairs(table.clone(Enemies.list)) do
			remove(id)
		end
		State.Emit("BossBar", nil)
	end)
	State.On("Fx:EnemyAct", function(id, act, seconds)
		local e = Enemies.Get(id)
		if e and not e.dazeUntil then
			Enemies.Act(e, act, seconds)
			if e.boss and seconds then
				BossFx.Stir(e, act, seconds)
			end
		end
	end)
	State.On("Fx:EnemyGone", function(id)
		local e = Enemies.list[id]
		if e then
			Fx.Burst(e.part.Position, { tex = Icons.Vfx.star, c1 = Config.Lucky.c, c2 = Config.Lucky.c, size = 1.6, count = 12, speed = 24, life = 0.7, gravity = -20 })
			State.Emit("Toast", "The Treasure Spirit got away", "bad")
			remove(id)
		end
	end)
	State.On("Fx:BossIntro", function(id, kind, long, hold)
		local e = Enemies.Get(id)
		if e then
			BossFx.Intro(e, kind, long, hold)
		end
	end)
	State.On("Fx:BossPhase", function(id, kind, phase, name, line)
		local e = Enemies.Get(id)
		if e then
			e.act, e.under = nil, nil
			State.Emit("BossPhaseIs", phase)
			BossFx.Phase(e, kind, phase, name, line)
		end
	end)
	State.On("Fx:Break", function(id, seconds)
		local e = Enemies.Get(id)
		if e then
			BossFx.Break(e, seconds)
			State.Emit("Broken", e, seconds)
		end
	end)
	State.On("Fx:EnemyHp", function(id, hp)
		local e = Enemies.list[id]
		if e then
			Enemies.SetHp(e, hp)
		end
	end)
	-- a party's foes: what the others did to them, and a boss that is already under way
	State.On("Fx:EnemyHps", function(rows)
		for _, r in ipairs(rows) do
			local e = Enemies.list[r[1]]
			if e then
				e.max = r[3]
				Enemies.SetHp(e, r[2])
				if r[4] then
					Enemies.SetBreak(e, r[4])
				end
			end
		end
	end)
	State.On("Fx:BossJoin", function(id, _, phase)
		if Enemies.list[id] then
			for n = 2, phase do
				State.Emit("BossPhaseIs", n)
			end
		end
	end)
	State.On("Fx:Telegraph", Fx.Telegraph)
	State.On("Fx:TitanSpawn", spawnTitan)
	State.On("Fx:TitanAct", function(act)
		if Enemies.titan then
			Enemies.Act(Enemies.titan, act)
		end
	end)
	State.On("Fx:TitanGone", clearTitan)
	local function titanEnd()
		local t = Enemies.titan
		if t then
			Enemies.titan = nil
			BossFx.Fall(t)
		end
	end
	State.On("Fx:TitanWin", titanEnd)
	State.On("Fx:TitanLose", clearTitan)
end

return Enemies
