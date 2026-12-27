-- StarterPlayer.StarterPlayerScripts.Client.Gear (ModuleScript)
-- Forged gear on every player's body, from the attributes Weapon and Crown ("w3:5" = that piece at level 5). A weapon rides on
-- the back or at the hip and is in the hand while its bearer strikes; it goes from one to the other in the hand, not by itself.
-- How it is held and used is in WeaponMoves. At +5 it sparkles, at +10 more so.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local Forge = require(ReplicatedStorage.Shared.Forge)
local Icons = require(ReplicatedStorage.Shared.Icons)
local Config = require(ReplicatedStorage.Shared.Config)
local State = require(script.Parent.State)
local CharAnim = require(script.Parent.CharAnim)
local Rig = require(script.Parent.Rig)
local Life = require(script.Parent.Life)
local Gait = require(script.Parent.Gait)
local BodyMoves = require(script.Parent.BodyMoves)
local SalvWear = require(script.Parent.SalvWear)
local V = Icons.Vfx
local me = Players.LocalPlayer
local WHITE = Color3.new(1, 1, 1)

local Gear = {}
local worn = {} -- [character] = { weapon = piece, crown = piece }
local PALM = CFrame.new(0, -0.12, 0)
local LAY = CFrame.Angles(math.rad(-90), 0, 0)

Gear.Parse = Forge.Parse

-- The sculpted piece itself, a copy; nil when the place was built without it. Work of one's own has the shape of its mould and
-- the colour of the ore it is mostly made of.
function Gear.Model(def)
	local home = ReplicatedStorage.Assets:FindFirstChild("Gear")
	local src = home and def and (home:FindFirstChild(def.look or def.id) or def.like and home:FindFirstChild(def.like))
	local m = src and src:Clone()
	if m then -- polished steel and gold catch a little of the sky
		for _, p in ipairs(m:GetDescendants()) do
			if p:IsA("MeshPart") and (p.Name == "Metal" or p.Name == "Trim") then
				p.Reflectance = p.Name == "Metal" and 0.16 or 0.1
			end
		end
	end
	if m and def.made then
		local plain = src.Name == def.look -- made for this: pale metal that takes the colour as it is
		for _, p in ipairs(m:GetDescendants()) do
			if p:IsA("MeshPart") then
				if p.Material == Enum.Material.Neon then
					p.Color = def.c:Lerp(WHITE, 0.35)
				elseif not plain then
					p.Color = WHITE:Lerp(def.c, 0.6)
				elseif p.Name == "Metal" then
					p.Color = def.c:Lerp(WHITE, 0.12)
				end
			end
		end
	end
	return m
end

local function drop(p, char)
	if p then
		if p.wired then
			CharAnim.After(char, nil)
			CharAnim.Wield(char, false)
			CharAnim.Forget(char)
		end
		p.model:Destroy()
		for _, h in ipairs(p.hats or {}) do
			if h.part.Parent then
				h.part.Transparency = h.t
			end
		end
	end
end

local function sparkle(part, at, def, level, size)
	if level < 5 or (State.lite or 0) >= 2 then
		return
	end
	local a = Instance.new("Attachment")
	a.Position = at
	a.Parent = part
	local e = Instance.new("ParticleEmitter")
	e.Texture, e.LightEmission, e.LightInfluence = V.gleam, 0.9, 0
	e.Color = ColorSequence.new(def.c, WHITE)
	e.Rate, e.Lifetime, e.Speed = level >= 10 and 7 or 3, NumberRange.new(0.5, 0.9), NumberRange.new(0.2, 0.8)
	e.SpreadAngle, e.Rotation = Vector2.new(180, 180), NumberRange.new(0, 90)
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.4, size), NumberSequenceKeypoint.new(1, 0) })
	e.Shape, e.ShapeStyle = Enum.ParticleEmitterShape.Sphere, Enum.ParticleEmitterShapeStyle.Volume
	e.Parent = a
end

local function put(char, slot, def, level)
	local set = worn[char]
	drop(set[slot], char)
	set[slot] = nil
	local model = def and Gear.Model(def)
	if not model then
		return
	end
	local root = model.PrimaryPart
	local p = { model = model, root = root }
	local w = Instance.new("Weld")
	w.Name = "Wear"
	if slot == "crown" then
		local head = char:FindFirstChild("Head")
		if not head then
			model:Destroy()
			return
		end
		model:ScaleTo(math.clamp(math.max(head.Size.X, head.Size.Z) * 0.5, 0.4, 1.1) * 1.06)
		w.Part0 = head
		p.at = CFrame.new(0, head.Size.Y * 0.04, 0)
		-- a hat of the avatar steps aside
		p.hats = {}
		for _, h in ipairs(char:GetChildren()) do
			if h:IsA("Accessory") and h.AccessoryType == Enum.AccessoryType.Hat then
				local part = h:FindFirstChild("Handle")
				if part then
					table.insert(p.hats, { part = part, t = part.Transparency })
					part.Transparency = 1
				end
			end
		end
	else
		local kind = BodyMoves.Arms[def.kind or ""] and def.kind or "sword"
		local kit = BodyMoves.Arms[kind]
		local side = kit.side or "Right"
		local torso, hand = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso"), char:FindFirstChild(side .. "Hand") or char:FindFirstChild(side .. " Arm")
		if not torso or not hand then
			model:Destroy()
			return
		end
		local cf, size = model:GetBoundingBox()
		local k = kit.long / math.max(1, size.Y)
		local mid = root.CFrame:PointToObjectSpace(cf.Position)
		model:ScaleTo(k)
		p.kind, p.kit, p.side, p.hand, p.seat = kind, kit, side, hand, "Waist"
		p.ahead, p.behind = (mid.Y + size.Y * 0.5) * k, math.max(0, size.Y * 0.5 - mid.Y) * k
		if kit.hip and char:FindFirstChild("LowerTorso") then
			-- at the left hip, the grip forward, the edge up
			torso, p.seat = char.LowerTorso, "Root"
			p.back = CFrame.new(-torso.Size.X * 0.5 - 0.16, torso.Size.Y * 0.35, -0.55) * CFrame.Angles(math.rad(kind == "dagger" and 126 or 112), 0, 0) * CFrame.Angles(0, math.rad(180), math.rad(6))
		else
			-- flat against the back, the grip over the right shoulder
			p.back = CFrame.new(0, 0.1, torso.Size.Z * 0.5 + 0.22) * CFrame.Angles(0, 0, math.rad(-146)) * CFrame.Angles(0, math.rad(90), 0) * CFrame.new(0, -mid.Y * k, -mid.Z * k)
		end
		p.torso, p.k = torso, 0
		w.Part0, p.at = torso, p.back
		local top = (mid.Y + size.Y * 0.5) * k
		local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
		a0.Position, a1.Position = Vector3.new(0, top * 0.35, 0), Vector3.new(0, top * 0.98, 0)
		a0.Parent, a1.Parent = root, root
		local t = Instance.new("Trail")
		t.Attachment0, t.Attachment1, t.Texture, t.TextureMode = a0, a1, V.streak, Enum.TextureMode.Stretch
		t.Color, t.Transparency = ColorSequence.new(def.c, WHITE), NumberSequence.new(level >= 10 and 0.15 or 0.45, 1)
		t.Lifetime, t.LightEmission, t.LightInfluence, t.Enabled = 0.16, 0.9, 0, false
		t.Parent = root
		p.trail = t
		sparkle(root, Vector3.new(0, top * 0.6, 0), def, level, 0.5)
	end
	model:PivotTo(w.Part0.CFrame * p.at)
	root.Anchored = false
	w.Part1, w.C0 = root, p.at
	w.Parent = root
	if slot == "crown" then
		sparkle(root, Vector3.new(0, w.Part0.Size.Y * 0.6, 0), def, level, 0.42)
	end
	p.weld = w
	model.Name = slot == "crown" and "ForgedCrown" or "ForgedWeapon"
	model.Parent = char
	set[slot] = p
end

local function dress(player, char)
	if not worn[char] then
		return
	end
	-- on the weakest devices only your own is drawn
	local show = player == me or (State.lite or 0) < 2
	for slot, attr in pairs({ weapon = "Weapon", crown = "Crown" }) do
		local def, level = Gear.Parse(player:GetAttribute(attr))
		put(char, slot, show and def or nil, level)
	end
end

local function smooth(a)
	return a * a * (3 - 2 * a)
end

-- Bodies without joints to pose: from the back into the hand in one step.
local function plain(p, on)
	if p.held ~= on then
		p.held = on
		p.weld.Part0 = on and p.hand or p.torso
		p.weld.C0 = on and PALM * LAY or p.back
	end
end

-- Every frame, after the body has its pose: the weapon is where the hand is, or on its way there, or on the way home.
local function carry(char, p)
	local a = p.kit.carry or { -128, 8, 10 }
	local home = CFrame.fromEulerAnglesYXZ(math.rad(a[1]), math.rad(a[2]), math.rad(a[3]))
	local grip = CharAnim.Wield(char, true, home)
	local hrp, hum = char:FindFirstChild("HumanoidRootPart"), char:FindFirstChildOfClass("Humanoid")
	if not grip or not hrp or not CharAnim.At(char, p.side .. "Wrist") then
		return
	end
	p.wired = true
	CharAnim.After(char, function(_, dt)
		if not p.root.Parent or not p.hand.Parent then
			return
		end
		p.k = p.drawn and math.min(1, p.k + dt * (p.rush and 13 or 5)) or math.max(0, p.k - dt * 3.4)
		if p.k <= 0 then
			if p.held ~= false then
				p.held, p.hold = false, nil
				p.weld.Part0, p.weld.C0 = p.torso, p.back
			end
			return
		end
		local at, from = CharAnim.At(char, p.side .. "Wrist"), CharAnim.At(char, p.seat)
		if not at or not from then
			return
		end
		local turn, _, two = grip()
		local cf = at * PALM * turn * LAY
		-- neither end goes into the ground
		local floor = hrp.Position.Y - (hum and hum.HipHeight or 2) - hrp.Size.Y * 0.5 + 0.08
		local palm, slid, fix = cf.Position, 0, CFrame.identity
		local function lift(sign, long)
			local dir = cf.UpVector * sign
			-- a shaft is drawn up through the hand first
			local under = floor - (palm.Y + dir.Y * long)
			if p.kit.near and under > 0 and dir.Y < -0.3 then
				local by = math.min(under / -dir.Y, 1.9)
				slid = by * sign
				long -= by
			end
			if long > 0.2 and palm.Y + dir.Y * long < floor then
				local want = math.clamp((floor - palm.Y) / long, -0.98, 0.98)
				local flat = Vector3.new(dir.X, 0, dir.Z)
				flat = flat.Magnitude > 0.05 and flat.Unit or hrp.CFrame.LookVector * sign
				local to = flat * math.sqrt(1 - want * want) + Vector3.new(0, want, 0)
				local axis = dir:Cross(to)
				if axis.Magnitude > 1e-4 then
					fix = CFrame.fromAxisAngle(axis.Unit, math.atan2(axis.Magnitude, dir:Dot(to)))
				end
			end
		end
		lift(1, p.ahead)
		if slid == 0 and fix == CFrame.identity then
			lift(-1, p.behind)
		end
		-- (what turns it off the ground comes and goes softly: a blade that swings through under the hand does not flip)
		p.fix = p.fix and p.fix:Lerp(fix, 1 - math.exp(-dt * (p.rush and 60 or 22))) or fix
		cf = CFrame.new(palm) * p.fix.Rotation * cf.Rotation * CFrame.new(0, -slid, 0)
		local s = smooth(p.k)
		if two * s > 0.01 then
			cf = CharAnim.Both(char, p.side, cf, p.kit.second, two * s, p.kit.near, slid)
			at = CharAnim.At(char, p.side .. "Wrist") or at
		end
		if s < 1 then
			-- a bow of a way: off the back and over the shoulder, not through it
			local rest = from * p.back
			-- (on the way home it lets go of the hand little by little, so the arm that comes down does not whip it round)
			local now = from:Inverse() * cf
			p.hold = p.hold and p.hold:Lerp(now, p.drawn and math.max(0.5, math.sqrt(s)) or math.clamp((s - 0.4) / 0.6, 0, 1)) or now
			cf = from * p.hold
			local out = (p.seat == "Root" and -from.RightVector * 0.5 or from.UpVector * 0.5 - from.LookVector * 0.7) * math.sin(math.pi * s)
			cf = rest:Lerp(cf, s) + out
			p.held = nil
			p.weld.Part0, p.weld.C0 = p.torso, from:Inverse() * cf
		else
			p.held, p.hold = true, nil
			p.weld.Part0, p.weld.C0 = p.hand, at:Inverse() * cf
		end
	end)
end

-- What kind of forged weapon this body fights with; nil when it has none, or its guardian's own sword in the hand.
function Gear.Kind(char)
	local set = worn[char]
	return set and not set.arms and set.weapon and set.weapon.wired and set.weapon.kind or nil
end

-- The bearer strikes: the weapon is in the hand for as long as that takes, and for the guard after it.
function Gear.Draw(char, seconds)
	local arms = worn[char] and worn[char].arms
	if arms then
		arms.cutUntil = math.max(arms.cutUntil or 0, os.clock() + seconds - 0.4)
		arms.trail.Enabled = true
		return
	end
	local p = worn[char] and worn[char].weapon
	if p then
		local now = os.clock()
		p.untilAt = math.max(p.untilAt or 0, now + seconds + (p.wired and 1.6 or 0))
		p.cutUntil = math.max(p.cutUntil or 0, now + seconds - 0.5)
		p.drawn, p.rush, p.act, p.calm = true, true, nil, 0
		if p.kind ~= "bow" then
			p.trail.Enabled = true
		end
		if not p.wired then
			plain(p, true)
		end
	end
end

-- One that is not needed: put away after the fight, and now and then taken out again for the pleasure of it.
local function tend(char, p, now, dt)
	if p.trail.Enabled and now > (p.cutUntil or 0) then
		p.trail.Enabled = false
	end
	if not p.wired then
		if p.held and now > (p.untilAt or 0) then
			plain(p, false)
		end
		return
	end
	local hip = p.seat == "Root"
	if p.act then
		local a = p.act
		if CharAnim.Fighting(char) then
			p.act = nil
		elseif a.take and now > a.take then -- the hand has it
			a.take = nil
			p.drawn, p.rush = true, false
		elseif a.play and now > a.play then
			a.play = nil
			if CharAnim.Calm(char) or CharAnim.Moving(char) == CharAnim.Anims[hip and "w_hiptake" or "w_take"] then
				CharAnim.Play(char, a.name, 1)
				p.untilAt = now + CharAnim.Anims[a.name].len - 0.08
				p.act = p.kit.home == a.name and { drop = p.untilAt - 0.45 } or nil
			else
				p.untilAt, p.act = now, nil
			end
		elseif a.drop and now > a.drop then
			p.drawn, p.act = false, nil
		end
		return
	end
	if p.drawn then
		p.calm = 0
		if now > (p.untilAt or 0) and not CharAnim.Fighting(char) then
			local m = CharAnim.Moving(char)
			if m and not m.idle then
				return -- (a technique, a fall: later)
			end
			CharAnim.Play(char, hip and "w_hipaway" or "w_away", 1)
			p.act = { drop = now + (hip and 0.33 or 0.3) }
		end
		return
	end
	p.calm = CharAnim.Calm(char) and (p.calm or 0) + dt or 0
	p.wait = p.wait or 5 + math.random() * 6
	if p.calm > p.wait and (State.lite or 0) < 2 then
		p.calm, p.wait = 0, 9 + math.random() * 12
		CharAnim.Play(char, hip and "w_hiptake" or "w_take", 1)
		p.act = { take = now + 0.2, play = now + 0.42, name = p.kit.idle[math.random(#p.kit.idle)] }
	end
end

-- Arms that come with a guardian ------------------------------------------------------------------------------------------
-- The bearer of a guardian with a sword of its own (Forms.sword: how long it is) carries that sword, always, and its cloak.
-- The blade is too heavy for him: its point goes to the ground whenever nothing holds it up, and scrapes there.
local function strip(char)
	local arms = worn[char] and worn[char].arms
	if arms then
		worn[char].arms = nil
		CharAnim.After(char, nil)
		CharAnim.Wield(char, false)
		arms.model:Destroy()
		for _, at in ipairs(arms.off or {}) do
			at:Destroy()
		end
		if arms.cape then
			arms.cape:kill()
		end
		if arms.kill then
			arms.kill()
		end
	end
end

local function legOf(char, side)
	return char:FindFirstChild(side .. "UpperLeg"), char:FindFirstChild(side .. "LowerLeg")
end

local function cloak(char, form)
	local torso, low, hrp, arm = char:FindFirstChild("UpperTorso"), char:FindFirstChild("LowerTorso"), char:FindFirstChild("HumanoidRootPart"), char:FindFirstChild("RightUpperArm")
	local home = ReplicatedStorage.Assets:FindFirstChild("Ult")
	local src = home and home:FindFirstChild(form >= 4 and "tidecape2" or "tidecape1")
	if not (torso and low and hrp and arm and src) then
		return nil
	end
	-- as wide as these shoulders: the knight's own arms are 2.8 from his middle, his shoulders 3.8 above the hip joint
	local u = (torso.Size.X + arm.Size.X) * 0.5 / 2.8
	local cape = Rig.new(src, 14 * u)
	local body = cape.joints.Body
	cape.seat = CFrame.new(0, torso.Size.Y * 0.24 - (body and body.c0.Position.Y or 6.7 * u) - 3.8 * u, 0.1)
	cape.torso = torso
	if cape.cloth then
		local rl, rs = legOf(char, "Right")
		local ll, ls = legOf(char, "Left")
		cape.cloth.hard = function(capsule, caps)
			local w, d = torso.Size.X, torso.Size.Z * 0.5 + 0.1
			local back = -torso.CFrame.LookVector
			for s = -1, 1, 2 do
				capsule(caps, torso.CFrame * Vector3.new(s * w * 0.24, torso.Size.Y * 0.3, 0), low.CFrame * Vector3.new(s * w * 0.22, -low.Size.Y * 0.3, 0), d, back)
			end
			for _, p in ipairs({ rl or false, rs or false, ll or false, ls or false }) do
				if p then
					capsule(caps, p.CFrame * Vector3.new(0, p.Size.Y * 0.4, 0), p.CFrame * Vector3.new(0, -p.Size.Y * 0.4, 0), p.Size.Z * 0.5 + 0.1, back)
				end
			end
		end
		cape.cloth.weight = 1.15
	end
	return cape
end

local function arm(player, char)
	strip(char)
	local def = Config.Form(player:GetAttribute("Guardian") or "", player:GetAttribute("GuardianStage"))
	local hand, hrp = char:FindFirstChild("RightHand"), char:FindFirstChild("HumanoidRootPart")
	if not worn[char] or not def or not def.sword or not hand or not hrp or player ~= me and (State.lite or 0) >= 2 then
		return
	end
	if def.dress then -- clothes and all
		worn[char].arms = SalvWear.Put(char, def, player == me)
		return
	end
	local home = ReplicatedStorage.Assets:FindFirstChild("Ult")
	local src = home and home:FindFirstChild("tide" .. def.form)
	local grip = src and CharAnim.Wield(char, true)
	if not grip then
		return
	end
	local model = src:Clone()
	local root = model.PrimaryPart
	local natural = model:GetAttribute("Height") or 16
	local cf = model:GetBoundingBox()
	local foot = root.CFrame:PointToObjectSpace(cf.Position).Y - natural * 0.5
	local k = def.sword / natural
	model:ScaleTo(k)
	-- where the hand closes, and how much blade there is before it
	local held = (foot + 2.85) * k
	local ahead = def.sword - 2.85 * k
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") then
			d.CanCollide, d.CanQuery, d.CanTouch, d.Massless = false, false, false, true
			if d ~= root then
				d.Anchored = false
			end
		end
	end
	local a = { model = model, root = root, form = def.form, whose = def.look, ahead = ahead }
	local w = Instance.new("Weld")
	w.Name, w.Part0, w.Part1 = "Wear", hand, root
	w.C0 = LAY * CFrame.new(0, -held, 0)
	model:PivotTo(hand.CFrame * w.C0)
	root.Anchored = false
	w.Parent = root
	local function mark(y)
		local at = Instance.new("Attachment")
		at.Position = Vector3.new(0, held + y, 0)
		at.Parent = root
		return at
	end
	local tip = mark(ahead * 0.97)
	local t = Instance.new("Trail")
	t.Attachment0, t.Attachment1, t.Texture, t.TextureMode = mark(ahead * 0.3), tip, V.streak, Enum.TextureMode.Stretch
	t.Color, t.Transparency = ColorSequence.new(def.c1, def.c2), NumberSequence.new(0.25, 1)
	t.Lifetime, t.LightEmission, t.LightInfluence, t.Enabled = 0.2, 0.85, 0, false
	t.Parent = root
	a.trail = t
	local function emit(at, texture, o)
		local e = Instance.new("ParticleEmitter")
		e.Texture, e.LightInfluence = texture, 0
		for key, v in pairs(o) do
			e[key] = v
		end
		e.Parent = at
		return e
	end
	local low = (State.lite or 0) >= 1 or State.data and State.data.settings.lowVfx
	-- the point on the stones: sparks, and grit
	a.sparks = emit(tip, V.gleam, { Rate = 0, LightEmission = 1, Color = ColorSequence.new(WHITE, def.c1), Lifetime = NumberRange.new(0.12, 0.3), Speed = NumberRange.new(5, 12), SpreadAngle = Vector2.new(46, 46), EmissionDirection = Enum.NormalId.Top, Acceleration = Vector3.new(0, -30, 0),
		Size = NumberSequence.new(0.34, 0), Rotation = NumberRange.new(0, 360) })
	-- what comes off the blade and off him: the abyss, more of it with every form
	local n = def.form
	Life.Abyss(root, Vector3.new(0, held + ahead * 0.45, 0), 4, n, def.c1, def.c2, low)
	local torso = char:FindFirstChild("UpperTorso")
	if torso then
		local _, at = Life.Abyss(torso, Vector3.new(0, 0.4, 0.5), 5.5, n, def.c1, def.c2, low)
		a.off = { at }
		if not low then
			local _, under = Life.Abyss(hrp, Vector3.new(0, -2.6, 0), 5, n, def.c1, def.c2, low)
			table.insert(a.off, under)
		end
	end
	model.Name = "GuardianArms"
	model.Parent = char
	a.cape = (player == me or (State.lite or 0) < 1) and cloak(char, def.form) or nil
	worn[char].arms = a
	local hum = char:FindFirstChildOfClass("Humanoid")
	local base = CFrame.new(0, -0.12, 0)
	CharAnim.After(char, function(st, dt)
		if not hand.Parent or not root.Parent then
			return
		end
		local g = grip()
		-- while a blow is on the arm holds it
		a.busy = (a.busy or 0) + ((st.anim and 1 or 0) - (a.busy or 0)) * (1 - math.exp(-(st.anim and 30 or 7) * dt))
		local gait = CharAnim.Gait(char)
		local at = CharAnim.At(char, "RightWrist")
		local r = g
		local scrape = 0
		if at then
			local floor = hrp.Position.Y - (hum and hum.HipHeight or 2) - hrp.Size.Y * 0.5 + 0.06
			local from = at * base.Position
			local dir = at.Rotation * g * Vector3.new(0, 0, -1)
			local y = from.Y + dir.Y * ahead - floor
			local flying = gait and gait.air or 0
			-- nothing holds it up: it sinks until the point is on the ground; and it never goes through
			local sag = gait and (1 - math.clamp((gait.shoulder or 0) * 1.6, 0, 1)) * (1 - flying) * math.clamp((ahead * 0.95 - math.abs(y)) / (ahead * 0.25), 0, 1) * (1 - (a.busy or 0)) or 0
			a.sag = (a.sag or 0) + (sag - (a.sag or 0)) * (1 - math.exp(-12 * dt))
			-- (planted: the ground holds the blade, it goes in)
			local planted = st.anim and st.anim.plant and os.clock() - st.start < st.anim.plant
			local want = planted and y or y < 0 and 0 or y * (1 - a.sag)
			local _, yaw = hrp.CFrame:ToEulerAnglesYXZ()
			a.lay = a.lay or {}
			local lies = Gait.Lay(a.lay, CFrame.Angles(0, yaw, 0), at.Rotation * g, Vector3.new(0, 0, -1), ahead, from.Y - floor, y, want, dt, st.anim ~= nil, planted and true or flying > 0.5 and "air" or false)
			r = at.Rotation:Inverse() * lies
			dir = lies * Vector3.new(0, 0, -1)
			if want < 0.12 and flying < 0.4 then
				local p = from + dir * ahead
				scrape = a.was and (p - a.was).Magnitude / math.max(dt, 1 / 240) or 0
				a.was = p
			else
				a.was = nil
			end
		end
		a.scrape = scrape
		a.sparks.Rate = scrape > 6 and scrape < 200 and math.min(low and 12 or 34, scrape * 1.4) or 0
		w.C0 = base * r * LAY * CFrame.new(0, -held, 0)
	end)
end

local function add(player)
	local function on(char)
		char:WaitForChild("HumanoidRootPart", 10)
		char:WaitForChild("Head", 6)
		char:WaitForChild("RightHand", 6)
		if not char.Parent then
			return
		end
		worn[char] = {}
		dress(player, char)
		task.delay(0.3, function()
			if worn[char] and char.Parent then
				arm(player, char)
			end
		end)
		-- hats and hair come a moment after the body
		task.delay(1.5, function()
			if worn[char] and char.Parent and worn[char].crown then
				dress(player, char)
			end
		end)
	end
	for _, attr in ipairs({ "Weapon", "Crown" }) do
		player:GetAttributeChangedSignal(attr):Connect(function()
			if player.Character then
				dress(player, player.Character)
			end
		end)
	end
	for _, attr in ipairs({ "Guardian", "GuardianStage" }) do
		player:GetAttributeChangedSignal(attr):Connect(function()
			-- both change together: once is enough
			task.defer(function()
				local char = player.Character
				if char and worn[char] then
					local def = Config.Form(player:GetAttribute("Guardian") or "", player:GetAttribute("GuardianStage"))
					local has = worn[char].arms
					if (def and def.sword and def.look or nil) ~= (has and has.whose) then
						arm(player, char)
					end
				end
			end)
		end)
	end
	player.CharacterAdded:Connect(on)
	player.CharacterRemoving:Connect(function(char)
		strip(char)
		worn[char] = nil
	end)
	if player.Character then
		task.spawn(on, player.Character)
	end
end

function Gear.Start()
	Players.PlayerAdded:Connect(add)
	for _, player in ipairs(Players:GetPlayers()) do
		add(player)
	end
	RunService.Heartbeat:Connect(function(dt)
		local now = os.clock()
		for char, set in pairs(worn) do
			local p = set.weapon
			local arms = set.arms
			if p and not arms then
				if not p.wired and now > (p.askAt or 0) then
					p.askAt = now + 0.5
					carry(char, p)
				end
				tend(char, p, now, dt)
			elseif p and p.wired then -- the guardian's sword has the hand now
				p.wired, p.drawn, p.act, p.k, p.held = nil, false, nil, 0, false
				p.weld.Part0, p.weld.C0 = p.torso, p.back
			end
			if arms then
				if arms.trail.Enabled and now > (arms.cutUntil or 0) then
					arms.trail.Enabled = false
				end
				-- one big blade at a time: the forged one waits unseen
				if p and not p.hid then
					p.hid = true
					for _, d in ipairs(p.model:GetDescendants()) do
						if d:IsA("BasePart") then
							d.LocalTransparencyModifier = 1
						end
					end
				end
			elseif p and p.hid then
				p.hid = nil
				for _, d in ipairs(p.model:GetDescendants()) do
					if d:IsA("BasePart") then
						d.LocalTransparencyModifier = 0
					end
				end
			end
		end
	end)
	RunService.RenderStepped:Connect(function()
		for char, set in pairs(worn) do
			local cape = set.arms and set.arms.cape
			if cape and cape.torso.Parent then
				local t = cape.torso
				-- gone when its wearer is: in the first person, in a scene that hides him
				local seen = (set.arms.dress or t.Transparency < 0.9) and t.LocalTransparencyModifier < 0.6
				cape:alpha(seen and (SalvWear.Veiled[t.Parent] or 0) or 1)
				if cape.cloth then
					local gait = CharAnim.Gait(char)
					local hrp, hum = char:FindFirstChild("HumanoidRootPart"), char:FindFirstChildOfClass("Humanoid")
					cape.cloth.floor = hrp and (gait and gait.air > 0.3 and hrp.Position.Y - 40 or hrp.Position.Y - (hum and hum.HipHeight or 2) - hrp.Size.Y * 0.5)
				end
				cape:put(t.CFrame * cape.seat)
			end
		end
	end)
end

return Gear
