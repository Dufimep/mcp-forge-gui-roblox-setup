-- StarterPlayer.StarterPlayerScripts.Client.SalvWear (ModuleScript)
-- What Forgotten Salvation makes of its bearer: another outfit with every awakening, laid over the limbs of whoever wears it
-- (the face stays his own), a cape that hangs and blows, and one weapon that is four: sword, parted blade, great shears and
-- spear. The blade changes in the hand, on the clock of the blow (BodyMoves: arms).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Icons = require(ReplicatedStorage.Shared.Icons)
local State = require(script.Parent.State)
local CharAnim = require(script.Parent.CharAnim)
local Gait = require(script.Parent.Gait)
local Rig = require(script.Parent.Rig)
local V = Icons.Vfx
local WHITE = Color3.new(1, 1, 1)
local rad, clamp, exp = math.rad, math.clamp, math.exp
local Wear = {}
local UNIT = 2.5 -- of the models in one stud of a plain body
-- the limbs of that plain body, in studs
local STD = {
	Head = Vector3.new(1.2, 1.2, 1.2), UpperTorso = Vector3.new(2, 1.6, 1), LowerTorso = Vector3.new(2, 0.4, 1),
	UpperArm = Vector3.new(1, 1.169, 1), LowerArm = Vector3.new(1, 1.052, 1), Hand = Vector3.new(1, 0.3, 1),
	UpperLeg = Vector3.new(1, 1.217, 1), LowerLeg = Vector3.new(1, 1.193, 1), Foot = Vector3.new(1, 0.3, 1),
}
local function plain(name)
	return STD[name] or STD[string.gsub(string.gsub(name, "^Right", ""), "^Left", "")]
end

local function source(name)
	local home = ReplicatedStorage.Assets:FindFirstChild("Ult")
	return home and home:FindFirstChild(name)
end

-- The clothes ---------------------------------------------------------------------------------------------------------------
local KEEP = { Face = true, Eyebrow = true, Eyelash = true }
-- body: any model with the parts of an avatar (the menu dresses a doll). Returns { undo, spin }
-- The films show him before he has these clothes: k = 0 as he came, 1 dressed; foot: how high the ground is. The light that
-- dresses him goes from the boots up.
local bare = setmetatable({}, { __mode = "k" }) -- [character] = his own limbs and clothes, and how clear they were
Wear.Veiled = setmetatable({}, { __mode = "k" }) -- [character] = how clear the cape is just now (Gear)
function Wear.Veil(char, k, foot)
	Wear.Veiled[char] = k < 1 and 1 - clamp((k - 0.4) / 0.6, 0, 1) or nil
	local function share(p)
		local high = clamp((p.Position.Y - foot) / 7, 0, 1) * 0.75
		return clamp((k - high) / 0.25, 0, 1)
	end
	for p, t in pairs(bare[char] or {}) do
		if p.Parent then
			p.Transparency = math.max(t, share(p) >= 0.5 and 1 or 0)
		end
	end
	for _, d in ipairs(char:GetDescendants()) do
		if d:IsA("BasePart") and (d:FindFirstAncestor("SalvWear") or d:FindFirstAncestor("SalvCape") or d:FindFirstAncestor("GuardianArms")) then
			d.LocalTransparencyModifier = k >= 1 and 0 or 1 - share(d)
		end
	end
end
function Wear.Dress(char, form)
	local src = source("salvwear" .. form)
	if not src then
		return nil
	end
	local suit = Instance.new("Model")
	suit.Name = "SalvWear"
	local spin = {}
	local at = {} -- [joint of the model] = { limb, offset in the model, scale }
	for _, j in ipairs(src:GetChildren()) do
		local w = j:FindFirstChild("Joint")
		if w then
			local limb = char:FindFirstChild(j.Name)
			local std = plain(j.Name)
			if std and limb and limb:IsA("BasePart") then
				local s = limb.Size / std
				if j.Name == "Head" then -- a head is as wide as it is, whatever is on it
					local k = clamp((limb.Size.X + limb.Size.Y + limb.Size.Z) / 3 / 1.2, 0.8, 1.5)
					s = Vector3.new(k, k, k)
				end
				at[j.Name] = { part = limb, off = Vector3.zero, s = s / UNIT }
			end
		end
	end
	for _, j in ipairs(src:GetChildren()) do -- what turns by itself hangs from a limb
		local w = j:FindFirstChild("Joint")
		local up = w and w.Part0 and at[w.Part0.Name]
		if up and not at[j.Name] and w.Part0.Name ~= "Root" then
			local p = Instance.new("Part")
			p.Name, p.Size, p.Transparency = j.Name, Vector3.new(0.1, 0.1, 0.1), 1
			p.CanCollide, p.CanTouch, p.CanQuery, p.Massless, p.CastShadow = false, false, false, true, false
			local k = (up.s.X + up.s.Y) * 0.5
			local weld = Instance.new("Weld")
			weld.Part0, weld.Part1, weld.C0 = up.part, p, CFrame.new(w.C0.Position * up.s)
			weld.Parent = p
			p.CFrame = up.part.CFrame * weld.C0
			p.Parent = suit
			at[j.Name] = { part = p, off = Vector3.zero, s = Vector3.new(k, k, k) }
			spin[j.Name] = { w = weld, c0 = weld.C0 }
		end
	end
	local covered = {}
	for _, m in ipairs(src:GetChildren()) do
		local w = m:IsA("MeshPart") and m:FindFirstChildOfClass("Weld")
		local a = w and w.Part0 and at[w.Part0.Name]
		if a then
			local p = m:Clone()
			for _, d in ipairs(p:GetChildren()) do
				d:Destroy()
			end
			p.Size = m.Size * a.s
			p.CanCollide, p.CanTouch, p.CanQuery, p.Massless, p.Anchored = false, false, false, true, false
			local weld = Instance.new("Weld")
			weld.Part0, weld.Part1, weld.C0 = a.part, p, CFrame.new(w.C0.Position * a.s)
			weld.Parent = p
			p.CFrame = a.part.CFrame * weld.C0
			p.Parent = suit
			covered[w.Part0.Name] = true
		end
	end
	suit.Parent = char
	-- his own limbs and clothes step aside; with the hood up his hair does too
	local was = {}
	local function hide(p)
		if p:IsA("BasePart") and was[p] == nil then
			was[p] = p.Transparency
			p.Transparency = 1
		end
	end
	local function look(c)
		if c:IsA("Accessory") then
			local kind = c.AccessoryType.Name
			if not (KEEP[kind] or form >= 4 and kind == "Hair") then
				for _, d in ipairs(c:GetDescendants()) do
					hide(d)
				end
			end
		elseif c:IsA("BasePart") and c.Name ~= "Head" and c.Name ~= "HumanoidRootPart" and covered[c.Name] then
			hide(c)
		end
	end
	for _, c in ipairs(char:GetChildren()) do
		look(c)
	end
	local late = char.ChildAdded:Connect(function(c)
		task.defer(look, c)
	end)
	bare[char] = was
	return {
		model = suit, spin = spin,
		undo = function()
			late:Disconnect()
			bare[char] = nil
			for p, t in pairs(was) do
				if p.Parent then
					p.Transparency = t
				end
			end
			suit:Destroy()
		end,
	}
end

-- The cape: cloth that knows where his body is
function Wear.Cape(char, form)
	local torso, low = char:FindFirstChild("UpperTorso"), char:FindFirstChild("LowerTorso")
	local src = source("salvcape" .. form)
	if not (torso and low and src) then
		return nil
	end
	local k = (torso.Size.X / 2 + torso.Size.Y / 1.6) * 0.5
	local natural = src:GetAttribute("Height") or 13
	local cape = Rig.new(src, natural / UNIT * k)
	cape.seat = CFrame.new(0, -8 / UNIT * k, (torso.Size.Z - 1) * 0.4)
	cape.torso = torso
	if cape.cloth then
		local limbs = {}
		for _, n in ipairs({ "RightUpperLeg", "RightLowerLeg", "LeftUpperLeg", "LeftLowerLeg" }) do
			table.insert(limbs, char:FindFirstChild(n))
		end
		cape.cloth.hard = function(capsule, caps)
			local w, d = torso.Size.X, torso.Size.Z * 0.5 + 0.06
			local back = -torso.CFrame.LookVector
			for s = -1, 1, 2 do
				capsule(caps, torso.CFrame * Vector3.new(s * w * 0.22, torso.Size.Y * 0.3, 0), low.CFrame * Vector3.new(s * w * 0.2, -low.Size.Y * 0.3, 0), d, back)
			end
			for _, p in ipairs(limbs) do
				capsule(caps, p.CFrame * Vector3.new(0, p.Size.Y * 0.4, 0), p.CFrame * Vector3.new(0, -p.Size.Y * 0.4, 0), p.Size.Z * 0.5 + 0.02, back)
			end
		end
		cape.cloth.weight = 0.82
	end
	return cape
end

-- The weapon ----------------------------------------------------------------------------------------------------------------
-- In the units of its model: where the four parts turn, how far the point is from there, and where the hand holds it
local PIVOT, POINT, OUT = 4.3, 12.9, 8.7
local HOLD = { -2.0, -2.0, -2.7, -4.7 }
local LAY = CFrame.Angles(rad(-90), 0, 0)
local PALM = CFrame.new(0, -0.12, 0)
-- to its goal as fast as it can without shooting past it (over: a little past, and back)
local function pull(s, goal, w, dt)
	local x, v = s.x - goal, s.v
	local q = (v + x * w) * dt
	local e = exp(-w * dt)
	s.v = (v - q * w) * e
	s.x = goal + (x + q) * e
end

-- The four parts of a weapon model in one shape: open (degrees between the halves), out (0 the shaft inside, 1 all of it out), turn (the wheel)
function Wear.Shape(joints, k, open, out, turn)
	local function put(name, cf)
		local j = joints[name]
		if j then
			j.w.C0 = j.c0 * cf
		end
	end
	put("BladeA", CFrame.Angles(0, 0, rad(-open * 0.5)))
	put("BladeB", CFrame.Angles(0, 0, rad(open * 0.5)))
	put("Shaft", CFrame.new(0, (1 - out) * OUT * k, 0))
	local shaft = joints.Shaft
	if shaft and shaft.gone ~= (out < 0.06) then -- drawn in: nothing of it shows between the halves
		shaft.gone = out < 0.06
		for _, p in ipairs(shaft.skin) do
			p.Transparency = shaft.gone and 1 or 0
		end
	end
	put("Wheel", CFrame.Angles(0, 0, turn))
end

function Wear.Blade(form)
	local src = source(form >= 4 and "salvblade2" or "salvblade1")
	if not src then
		return nil
	end
	local model = src:Clone()
	local joints = {}
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") then
			d.CanCollide, d.CanQuery, d.CanTouch, d.Massless = false, false, false, true
			d.Anchored = d == model.PrimaryPart
		end
	end
	return model, joints
end
local function jointsOf(model, joints)
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("Weld") and d.Name == "Joint" and d.Part1 then
			joints[d.Part1.Name] = { w = d, c0 = d.C0, part = d.Part1, skin = {} }
		end
	end
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("Weld") and d.Name ~= "Joint" and d.Part0 and d.Part1 and joints[d.Part0.Name] then
			table.insert(joints[d.Part0.Name].skin, d.Part1)
		end
	end
end

-- Everything together, on a player. Returns what Gear needs: model, trail, cape, kill
function Wear.Put(char, def, own)
	local hand, hrp = char:FindFirstChild("RightHand"), char:FindFirstChild("HumanoidRootPart")
	if not hand or not hrp then
		return nil
	end
	local model, joints = Wear.Blade(def.form)
	local grip = model and CharAnim.Wield(char, true)
	if not grip then
		if model then
			model:Destroy()
		end
		return nil
	end
	local form = def.form
	local lite = State.lite or 0
	local low = lite >= 1 or State.data and State.data.settings.lowVfx
	local root = model.PrimaryPart
	local natural = model:GetAttribute("Height") or 16
	local k = def.sword / natural
	model:ScaleTo(k)
	jointsOf(model, joints)
	local a = { model = model, root = root, form = form, whose = def.look, mode = 1, open = 0, restAt = 0 }
	local w = Instance.new("Weld")
	w.Name, w.Part0, w.Part1 = "Wear", hand, root
	w.C0 = LAY
	model:PivotTo(hand.CFrame * LAY)
	root.Anchored = false
	w.Parent = root
	-- what is left in the air where an edge has been
	local function trail(joint, side, c1, c2)
		local part = joints[joint] and joints[joint].part or root
		local function mark(x, y)
			local at = Instance.new("Attachment")
			at.Position = Vector3.new(x * k, y * k, 0)
			at.Parent = part
			return at
		end
		local t = Instance.new("Trail")
		t.Attachment0, t.Attachment1, t.Texture, t.TextureMode = mark(side * 0.3, POINT * 0.34), mark(0, POINT * 0.98), V.streak, Enum.TextureMode.Stretch
		t.Color, t.Transparency = ColorSequence.new(c1, c2), NumberSequence.new(0.2, 1)
		t.Lifetime, t.LightEmission, t.LightInfluence, t.Enabled = 0.19, 0.9, 0, false
		t.Parent = part
		return t
	end
	a.trail = trail("BladeA", 1, WHITE:Lerp(def.c1, 0.35), def.c1)
	a.trailB = trail("BladeB", -1, WHITE:Lerp(def.c2, 0.4), def.c2)
	if form >= 3 and not low then -- gold dust of the hours he has lost
		local e = Instance.new("ParticleEmitter")
		e.Texture, e.LightEmission, e.LightInfluence = V.gleam, 0.9, 0
		e.Color = ColorSequence.new(Color3.fromRGB(255, 226, 150), def.c1)
		e.Rate, e.Lifetime, e.Speed, e.Drag = form * 1.4, NumberRange.new(0.7, 1.4), NumberRange.new(0.1, 0.7), 0.6
		e.SpreadAngle, e.Rotation, e.Acceleration = Vector2.new(180, 180), NumberRange.new(0, 90), Vector3.new(0, 0.7, 0)
		e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.3, 0.2), NumberSequenceKeypoint.new(1, 0) })
		e.Shape, e.ShapeStyle = Enum.ParticleEmitterShape.Sphere, Enum.ParticleEmitterShapeStyle.Volume
		local torso = char:FindFirstChild("UpperTorso")
		local at = Instance.new("Attachment")
		at.Parent = torso or hrp
		e.Parent = at
		a.off = { at }
	end
	model.Name = "GuardianArms"
	model.Parent = char
	a.dress = Wear.Dress(char, form)
	a.cape = (own or lite < 1) and Wear.Cape(char, form) or nil
	local hum = char:FindFirstChildOfClass("Humanoid")
	local S = { open = { x = 0, v = 0 }, out = { x = 0, v = 0 }, roll = { x = 90, v = 0 }, hold = { x = HOLD[1], v = 0 } }
	local turn, whirl = 0, 0
	a.shape = S
	CharAnim.After(char, function(st, dt, now)
		if not hand.Parent or not root.Parent then
			return
		end
		local g, _, two = grip()
		-- which of the four it is just now
		local anim, quick = st.anim, nil
		if a.force then
			a.mode, a.open = a.force[1], a.force[2] or 0
		elseif anim and anim.arms then
			local real = now - st.start
			for _, e in ipairs(anim.arms) do
				if CharAnim.Moment(st, e[1]) <= real then
					if a.mode ~= e[2] then
						whirl = 26 -- the wheel at its heart takes it over
					end
					a.mode, a.open, quick = e[2], e[3] or 0, e[4]
				end
			end
			a.restAt = now + 0.4
		elseif now > a.restAt then
			if a.mode ~= 1 then
				whirl = 20
			end
			a.mode, a.open = 1, 0
		end
		local mode = a.mode
		pull(S.open, a.open, quick and 120 or 38, dt)
		pull(S.out, mode == 4 and 1 or 0, 34, dt)
		pull(S.roll, mode == 3 and 0 or 90, 30, dt)
		pull(S.hold, HOLD[mode], 30, dt)
		whirl *= exp(-4 * dt)
		turn += (0.8 + whirl) * dt
		Wear.Shape(joints, k, S.open.x, S.out.x, turn)
		if a.trailB.Enabled ~= (a.trail.Enabled and S.open.x > 9) then
			a.trailB.Enabled = not a.trailB.Enabled
		end
		local at = CharAnim.At(char, "RightWrist")
		local r = g
		local ahead = (POINT - S.hold.x) * k
		if at then
			-- light as it is, the point stays off the ground
			local floor = hrp.Position.Y - (hum and hum.HipHeight or 2) - hrp.Size.Y * 0.5 + 0.12
			local from = at * PALM.Position
			local y = from.Y + (at.Rotation * g * Vector3.new(0, 0, -1)).Y * ahead - floor
			local gait = CharAnim.Gait(char)
			local flying = gait and gait.air > 0.5 or anim and anim.air
			local _, yaw = hrp.CFrame:ToEulerAnglesYXZ()
			a.lay = a.lay or {}
			local lies = Gait.Lay(a.lay, CFrame.Angles(0, yaw, 0), at.Rotation * g, Vector3.new(0, 0, -1), ahead, from.Y - floor, y, y < 0 and 0 or y, dt, anim ~= nil and not anim.idle, flying and "air" or false)
			r = at.Rotation:Inverse() * lies
		end
		local cf = PALM * r * LAY
		if at and two > 0.01 then
			local whole = CharAnim.Both(char, "Right", at * cf, -(mode == 4 and 2.6 or 1.15) * k, two)
			at = CharAnim.At(char, "RightWrist") or at
			cf = at:Inverse() * whole
		end
		w.C0 = cf * CFrame.Angles(0, rad(S.roll.x), 0) * CFrame.new(0, -(PIVOT + S.hold.x) * k, 0)
		-- the clock on his back keeps time
		local spin = a.dress and a.dress.spin
		if spin then
			local function go(name, by)
				local j = spin[name]
				if j then
					j.w.C0 = j.c0 * CFrame.Angles(0, 0, by)
				end
			end
			go("Clock", now * 0.12)
			go("ClockA", -now * 0.9)
			go("ClockB", -now * 0.075)
		end
	end)
	function a.kill()
		if a.dress then
			a.dress.undo()
		end
	end
	return a
end

return Wear
