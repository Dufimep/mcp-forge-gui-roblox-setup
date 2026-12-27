-- records what an effect draws: vfx <kind> <id> <out.json> <t0,t1,...>   (kind: tech | ult | beast | summon | st | boom)
-- st: guardian_form_step, e.g. st:monk_5_5; an ult may name a form too: ult:monk_4; beast moves: bm:fox_E
local kind, id, OUT = SimArgs[2], SimArgs[3], SimArgs[4]
local form, nth
if kind == "st" then local a = string.split(id, "_") id, form, nth = a[1], a[2], tonumber(a[3]) elseif kind == "own" then local a = string.split(id, "_") if #a == 2 then table.insert(a, 1, "varekh") end id, form, nth = a[1], a[2], a[3] elseif kind == "ult" and select(2, string.gsub(id, "_", "")) == 2 then local a = string.split(id, "_") id, form, nth = a[1], a[2], a[3] elseif kind == "ult" or kind == "bm" or kind == "wish" or kind == "wrath" then local a = string.split(id, "_") id, form = a[1], a[2] end
local times = {} for s in string.gmatch(SimArgs[5] or "0.1,0.3,0.6,1", "[^,]+") do table.insert(times, tonumber(s)) end
-- open ground, facing away from the statue
Sim.home = CFrame.new(0, me.Character:GetPivot().Position.Y, 44) * CFrame.Angles(0, math.pi, 0) me.Character:PivotTo(Sim.home)
adm("chi", "1000000") adm("noCooldown") Sim.run(1.2) adm("stage", kind ~= "bm" and kind ~= "wish" and form or "5") Sim.run(0.5)
do -- gear=w3:5,k3:1 dresses the player
	local w, k = string.match(SimArgs[7] or "", "gear=([%w_:]+)%+([%w_:]+)")
	if w then
		local d = Data.Get(me) for slot, x in { weapon = w, crown = k } do local id, l = string.match(x, "([%w_]+):(%d+)") d.gear[slot] = id d.gear.own[id] = tonumber(l) end
		require(root.Services.SyncService).MarkDirty(me) Sim.run(1.2)
	end
end
local function ring() -- a fresh ring of practice dummies
	if me:GetAttribute("Dummies") then adm("dummies") Sim.run(0.6) end
	for _ = 1, 5 do if me:GetAttribute("Dummies") then break end adm("dummies") Sim.run(0.6) end
end
local mob = string.match(SimArgs[7] or "", "mob=(%w+)")
if mob then -- monsters of a realm stand where the straw dummies would
	local Y = require(root.Services.SyncService) local fx = Y.Fx
	Y.Fx = function(p, n, d, ...) if n == "EnemySpawn" and d.kind == "dummy" then d = table.clone(d) d.kind = mob end return fx(p, n, d, ...) end
end
workspace:SetAttribute("TrueRay", 1) -- the floor you see, not a plain at zero
if kind ~= "mo" and kind ~= "du" and kind ~= "boss" and kind ~= "ca" and kind ~= "co" and kind ~= "ga" then ring() end
local cam = workspace.CurrentCamera
local function get(o, k, d) local ok, v = pcall(function() return o[k] end) if ok and v ~= nil then return v end return d end
local function r3(x) return math.floor(x * 1000 + 0.5) / 1000 end
local function cf(c) local q = {} for _, v in { c:GetComponents() } do table.insert(q, r3(v)) end return q end
local function rgb(c) return { r3(c.R), r3(c.G), r3(c.B) } end
local function v3(v) return { r3(v.X), r3(v.Y), r3(v.Z) } end
local function seq(s) local t = {} for _, k in s.Keypoints do table.insert(t, typeof(k.Value) == "Color3" and { r3(k.Time), rgb(k.Value) } or { r3(k.Time), r3(k.Value) }) end return t end
local shot, clock = { frames = {}, emits = {}, trails = {} }, 0
Host.side(workspace).onEmit = function(e, n)
	local a = e.Parent
	local at, face if a:IsA("Attachment") then at, face = a.WorldPosition, a.WorldCFrame else at, face = a.Position, a.CFrame end
	table.insert(shot.emits, { t = r3(clock), n = n or 1, p = v3(at), c = cf(face), fb = get(e, "FlipbookLayout", Enum.ParticleFlipbookLayout.None).Name == "Grid4x4" or nil, tex = e.Texture, color = seq(e.Color), size = seq(e.Size), alpha = seq(e.Transparency), squash = seq(get(e, "Squash", NumberSequence.new(0))), speed = { e.Speed.Min, e.Speed.Max }, life = { e.Lifetime.Min, e.Lifetime.Max }, spread = { e.SpreadAngle.X, e.SpreadAngle.Y }, acc = v3(e.Acceleration), drag = e.Drag, rot = { e.Rotation.Min, e.Rotation.Max }, spin = { e.RotSpeed.Min, e.RotSpeed.Max }, le = get(e, "LightEmission", 0), li = get(e, "LightInfluence", 1), b = get(e, "Brightness", 1), z = get(e, "ZOffset", 0), o = get(e, "Orientation", Enum.ParticleOrientation.FacingCamera).Name, ts = get(e, "TimeScale", 1), dir = get(e, "EmissionDirection", Enum.NormalId.Top).Name })
end
-- figures are welded to an anchored root; the simulator has no physics, so follow the welds here
local function solver(root)
	local by, memo = {}, {}
	for _, w in root:GetDescendants() do if (w:IsA("Weld") or w:IsA("Motor6D")) and w.Part1 then by[w.Part1] = w end end
	local function at(p)
		local c = memo[p]
		if not c then
			local w = by[p]
			c = w and w.Part0 and at(w.Part0) * w.C0 * (w:IsA("Motor6D") and w.Transform or CFrame.new()) * get(w, "C1", CFrame.new()):Inverse() or p.CFrame
			memo[p] = c
		end
		return c
	end
	return at
end
local function snap(root, out)
	local at = solver(root)
	local shades = {} -- a Highlight darkens what it is laid over
	for _, h in root:GetDescendants() do if h.ClassName == "Highlight" and h.Enabled and h.FillTransparency < 0.98 and h.Adornee then for _, p in h.Adornee:GetDescendants() do if p:IsA("BasePart") then shades[p] = h end end end end
	for _, p in root:GetDescendants() do
		if p:IsA("BasePart") and at(p).Position.Y > -900 then
			local here = at(p)
			local t = 1 - (1 - p.Transparency) * (1 - get(p, "LocalTransparencyModifier", 0))
			local m = p:FindFirstChildOfClass("SpecialMesh")
			if t < 0.985 and not (m and m.MeshType.Name == "Head") or t < 0.985 then
				local s, h = p.Size, p.ClassName == "WedgePart" and "Wedge" or p.ClassName == "CornerWedgePart" and "CornerWedge" or p.ClassName == "Part" and p.Shape.Name or "Block"
				if p.ClassName == "MeshPart" then h = "Mesh:" .. string.match(p.MeshId, "[%w]+$") end
				if m then h = m.MeshType.Name if h == "FileMesh" then h = "Cone" s = m.Scale * Vector3.new(2.01, 0.75, 2.01) else s = Vector3.new(s.X * m.Scale.X, s.Y * m.Scale.Y, s.Z * m.Scale.Z) end end
				table.insert(out.parts, { s = v3(s), c = cf(here), k = rgb(shades[p] and p.Color:Lerp(shades[p].FillColor, 1 - shades[p].FillTransparency) or p.Color), m = p.Material.Name, t = r3(t), h = h, n = p.Parent == me.Character and p.Name or nil })
			end
			for _, g in p:GetChildren() do
				if (g:IsA("SurfaceGui") or g:IsA("BillboardGui")) and g.Enabled then
					local im = g:FindFirstChildOfClass("ImageLabel")
					if im and im.ImageTransparency < 0.99 then
						local top = g:IsA("SurfaceGui")
						if not top or g.Face.Name == "Top" then
							table.insert(out.guis, { top = top, c = cf(p.CFrame), s = top and { r3(p.Size.X), r3(p.Size.Z) } or { r3(g.Size.X.Scale), r3(g.Size.Y.Scale) }, cell = get(im, "ImageRectSize", Vector2.zero).X > 0 and { im.ImageRectOffset.X, im.ImageRectOffset.Y, im.ImageRectSize.X, im.ImageRectSize.Y } or nil, tex = im.Image, k = rgb(im.ImageColor3), t = r3(im.ImageTransparency), b = r3(g.Brightness), rot = r3(im.Rotation) })
						end
					end
				elseif g:IsA("PointLight") and g.Brightness > 0.02 then
					table.insert(out.lights, { p = v3(p.Position), k = rgb(g.Color), r = g.Range, b = r3(g.Brightness) })
				end
			end
		end
	end
end
local L = game:GetService("Lighting")
local grade = L:FindFirstChild("UltGrade")
local dir = me.Character:GetPivot().LookVector
local function capture(t)
	local out = { t = t, parts = {}, guis = {}, lights = {}, who = {}, trails = {} }
	snap(workspace.ClientFx, out)
	local live = { parts = out.who, guis = out.guis, lights = out.lights } snap(workspace.Live, live)
	for _, c in workspace:GetChildren() do if c:IsA("Model") and c:FindFirstChild("HumanoidRootPart") then snap(c, live) end end
	if me.Character.Parent ~= workspace then snap(me.Character, live) end
	for tr, h in shot.live do
		if #h.pts > 1 then table.insert(out.trails, { pts = table.clone(h.pts), w = h.w, life = tr.Lifetime, color = seq(tr.Color), alpha = seq(tr.Transparency), ws = seq(tr.WidthScale), le = tr.LightEmission, tex = get(tr, "Texture", ""), b = get(tr, "Brightness", 1) }) end
	end
	out.beams = {}
	for _, b in workspace.Terrain:GetChildren() do
		if b:IsA("Beam") and b.Enabled then table.insert(out.beams, { a = v3(b.Attachment0.WorldPosition), b = v3(b.Attachment1.WorldPosition), w = r3((b.Width0 + b.Width1) / 2), k = rgb(b.Color.Keypoints[1].Value), t = r3(b.Transparency.Keypoints[1].Value), le = b.LightEmission, br = b.Brightness, tex = b.Texture }) end
	end
	local bloom = L:FindFirstChildOfClass("BloomEffect")
	out.light = { bi = bloom and r3(bloom.Intensity) or 0.25, bt = bloom and r3(bloom.Threshold) or 2, b = r3(L.Brightness), amb = rgb(L.OutdoorAmbient), ec = r3(L.ExposureCompensation), tint = grade and rgb(grade.TintColor) or { 1, 1, 1 }, bright = grade and r3(grade.Brightness) or 0, con = grade and r3(grade.Contrast) or 0, sat = grade and r3(grade.Saturation) or 0 }
	out.bare = require(root.Client.VarekhKit).Bare or nil
	out.me = v3(me.Character:GetPivot().Position) out.cam = cf(cam.CFrame) out.camType = cam.CameraType.Name out.fov = cam.FieldOfView
	table.insert(shot.frames, out)
end
shot.live = {}
local function watch()
	for _, t in workspace.ClientFx:GetDescendants() do
		if t:IsA("Trail") and t.Enabled and t.Attachment0 and t.Attachment1 then
			local h = shot.live[t] or { pts = {} } shot.live[t] = h
			local a, b = t.Attachment0.WorldPosition, t.Attachment1.WorldPosition
			h.w = r3((a - b).Magnitude) table.insert(h.pts, 1, { clock, v3((a + b) / 2) })
		end
	end
	for t, h in shot.live do while #h.pts > 0 and clock - h.pts[#h.pts][1] > t.Lifetime do table.remove(h.pts) end if #h.pts == 0 then shot.live[t] = nil end end
end
local with = string.match(SimArgs[7] or "", "with=(%w+)") if with and kind ~= "du" then adm("try", with) Sim.run(0.8) end
-- where the player's own camera would be: behind and above the caster
local back = me.Character:GetPivot().Position - dir * 17 + Vector3.new(0, 9, 0)
local home = CFrame.lookAt(back, me.Character:GetPivot().Position + dir * 8 + Vector3.new(0, 2, 0))
cam.CFrame = home
local base = 0
if kind == "tech" then
	local t = C.TechById[id] base = t.charge or 0
	if not t.swap then adm("tryTech", "E:" .. id) for _ = 1, 20 do if State.data.techSlots.E == id then break end Sim.run(0.15) end end
	ring() reset() Sim.run(0.1) cam.CFrame = home shot.emits = {}
	Sim.key(t.swap and "C" or "E")
elseif kind == "bl" then -- bl:<shape>_<hex>_<size>_<life>: one mesh film on its own
	local q = string.split(id, "_") ring() reset() require(root.Client.Cosmetics).Hide(me, 999) Sim.run(0.5) cam.CFrame = home shot.emits = {}
	local at = me.Character:GetPivot().Position + dir * 13 - Vector3.new(0, 2.9, 0) local lie = ({ slash = 3, orb = 4, lance = 3, nose = 3, comet = 3, claw = 4, burst = 4, halo = 0.4 })[q[1]] or 0
	local face = q[1] == "claw" and CFrame.lookAt(at, at + dir) or CFrame.lookAt(at, at + dir)
	require(root.Client.Blades).Play(q[1], face + Vector3.new(0, lie, 0), tonumber(q[3]) * 0.7, tonumber(q[3]), tonumber(q[4] or 0.6), { c = Color3.fromHex(q[2]) })
elseif kind == "own" then -- own:<form>_<E|Q|T>: a technique of the owner's guardian
	local greater = #nth == 2 -- E2, Q2, T2: what it is in Time Over
	local mod = require(root.Shared[string.upper(string.sub(id, 1, 1)) .. string.sub(id, 2)])
	nth = string.sub(nth, 1, 1) base = (greater and mod.Skills2 or mod.Skills)[tonumber(form)][nth].charge
	adm("try", id) adm("stage", form) Sim.run(1.4)
	if greater then adm("fillUlt") Sim.run(0.3) Sim.key("X") Sim.run(2.6) end
	reset() Sim.run(0.3) cam.CFrame = home shot.emits = {} Sim.key(nth == "G" and "One" or nth)
elseif kind == "ult" then
	local own_ = id == "varekh" or id == "caldrith" or id == "salvation"
	if own_ then base = C.Ult.intro end -- the times of its films are counted from the first picture
	adm("try", id) if own_ and form then adm("stage", form) end Sim.run(0.6) adm("fillUlt") Sim.run(own_ and 3.6 or 0.3) if nth then Sim.key("X") Sim.run(3) end reset() Sim.run(0.1) shot.emits = {} Sim.key("R")
elseif kind == "over" then -- over:<form>: out of time
	adm("try", "salvation") adm("stage", id) Sim.run(3) adm("fillUlt") Sim.run(0.3) reset() Sim.run(0.2) cam.CFrame = home shot.emits = {} Sim.key("X")
elseif kind == "wrath" then -- wrath:<id>_<form>: he loses his temper (acts: attack@t strikes along)
	adm("try", id) Sim.run(3) reset() Sim.run(0.3) cam.CFrame = home shot.emits = {} Sim.key("X")
elseif kind == "rise" then -- rise:<stage>: the film of an evolution
	local who, step = string.match(id, "^(%a+)_(%d)$") who, step = who or "varekh", step or id
	adm("try", who) Sim.run(0.3) adm("stage", step) Sim.run(4) reset() Sim.run(0.2) shot.emits = {} State.Emit("Evolve", who, tonumber(step))
elseif kind == "beast" then
	adm("tryBeast", id) Sim.run(0.8) adm("fillUlt") Sim.run(0.3) reset() shot.emits = {} Sim.key("F")
elseif kind == "wish" then
	-- wish:<banner>_<k>:times   k: what is drawn (1 small, 2 ten with a guardian, 3 ten with the poster's, id: that thing)
	local star = require(root.Shared.Gate).Star(require(root.Shared.Gate).ById[id], Sim.os.time())
	local small = { { kind = "relics", text = "120 Relics" }, { kind = "talisman", rarity = 5, text = "Talisman", epic = true }, { kind = "dust", text = "140 Dust" } }
	local list = form == "1" and { small[1] } or form == "2" and { small[1], small[2], small[3], { kind = "guardian", id = "reaper", new = true, stars = 0, top = true } } or form == "3" and { { kind = "guardian", id = star, new = true, stars = 0, top = true, star = true } } or form == "ten" and { small[1], { kind = "souls", text = "300 Souls" }, small[2], small[3], small[1], { kind = "guardian", id = star, new = false, stars = 2, top = true, star = true }, small[3], { kind = "summon", id = "drakeling", new = true, epic = true }, small[1], small[3] } or C.Summons[form] and { { kind = "summon", id = form, new = true, epic = true } } or { { kind = C.BeastById[form] and "beast" or "guardian", id = form, new = true, stars = 0, top = true } }
	shot.emits = {} require(root.Services.SyncService).Fx(me, "GateDraw", id, list)
elseif kind == "summon" then
	reset() shot.emits = {} adm("summonNow", id)
elseif kind == "st" then
	adm("try", id) Sim.run(0.3) if tonumber(form) then adm("stage", form) end Sim.run(0.8) reset() Sim.run(0.3)
	local M = require(root.Shared.Moves)
	if nth == 0 then Sim.run(1.2) end
	for n = 1, nth do
		if n == nth then Sim.run(0.02) shot.emits = {} end
		Sim.mouse() if n < nth then Sim.run(0.05) Sim.mouse(true) Sim.run(M.Strike(id, tonumber(form), n, C.Strike.cooldown).cd + 0.36) end
	end
elseif kind == "bm" then
	adm("tryBeast", id) Sim.run(0.8) adm("fillUlt") Sim.run(0.3) reset() Sim.key("F") Sim.run(2.6) shot.emits = {}
	if form == "M1" then Sim.mouse() else Sim.key(form) end
	back = me.Character:GetPivot().Position - dir * 30 + Vector3.new(0, 26, 0) home = CFrame.lookAt(back, me.Character:GetPivot().Position + dir * 12 + Vector3.new(0, 4, 0))
end
if string.find(SimArgs[7] or "", "cine") then -- for the trailer: the own guardian is not seen through
	local Rig, Cos = require(root.Client.Rig), require(root.Client.Cosmetics)
	local alpha, wear, wings = Rig.alpha, Cos.WearFollow, Cos.WingsFollow
	local function full(t) return t >= 0.97 and t or 0 end
	Rig.alpha = function(self, t, limbs) return alpha(self, full(t), limbs and full(limbs)) end
	Cos.WearFollow = function(a, b, c, t) return wear(a, b, c, string.find(SimArgs[7], "wear") and full(t) or 1) end
	Cos.WingsFollow = function(a, b, c, t) return wings(a, b, c, full(t)) end
end
local mover
if kind == "ca" or kind == "co" then
	local CA, BM = require(root.Client.CharAnim), require(root.Client.BodyMoves)
	require(root.Client.Cosmetics).Hide(me, 999) Sim.run(0.8) shot.emits = {}
	for _, p in me.Character:GetChildren() do if p:IsA("BasePart") then local n = p.Name p.Color = n == "Head" and Color3.fromRGB(250, 214, 170) or string.find(n, "Hand") and Color3.fromRGB(255, 226, 190) or string.find(n, "Foot") and Color3.fromRGB(40, 40, 60) or string.find(n, "Torso") and Color3.fromRGB(70, 110, 230) or string.find(n, "^Right") and Color3.fromRGB(240, 120, 50) or string.find(n, "^Left") and Color3.fromRGB(70, 190, 110) or p.Color end end
	if string.find(id, "^[cs][dv]_") then adm("try", string.find(id, "^cd_") and "caldrith" or "salvation") adm("stage", string.match(SimArgs[7] or "", "form=(%d)") or "3") Sim.run(1.4) require(root.Client.Cosmetics).Hide(me, 999) Sim.run(0.8) shot.emits = {} end
	if string.find(id, "^sv_") then local h = me.Character.Head h.Size = Vector3.new(1.2, 1.2, 1.2) h.Shape = Enum.PartType.Ball end
	if kind == "co" then
		local M = require(root.Shared.Moves) local a = string.split(id, "_") adm("try", a[1]) Sim.run(0.8) require(root.Client.Cosmetics).Hide(me, 999) Sim.run(0.8) shot.emits = {} Sim.mouse()
	else
		local style for g, l in BM.Styles do if table.find(l, id) then style = g end end
		-- forged weapons: ca:<move>@<item>  (the weapon it is shown with)
		local mv, item = string.match(id, "^(.-)@(.+)$") if mv then id = mv local G = require(root.Client.Gear) me:SetAttribute("Weapon", item .. ":1") Sim.run(1.2) local kd = G.Kind(me.Character) if not kd then print("not wired " .. item) end style = "w_" .. tostring(kd) shot.emits = {}
			if string.sub(mv, 1, 2) == "S_" then local b = BM.Arms[kd].blows[1] CA.Play(me.Character, b, 1, { hits = { 0.1 }, total = 0.3, style = style }) G.Draw(me.Character, 0.5) Sim.run(1.1) id = "" else G.Draw(me.Character, BM.Moves[mv] and BM.Moves[mv].len or 1) if BM.Moves[mv] and BM.Moves[mv].idle then Sim.run(0.25) end end end
		if id ~= "" then CA.Play(me.Character, id, 1, BM.Moves[id] and not BM.Moves[id].idle and { hits = BM.Moves[id].beats, total = BM.Moves[id].len, style = style or string.find(id, "^sv_") and "salvation" .. (string.match(SimArgs[7] or "", "form=(%d)") or "3") or "monk" } or nil) end
	end
end
if kind == "ga" then -- the gait: ga:<carriage>_<idle | walk | run | fast | stop | jump | turn>[_<camera degrees>]
	local a = string.split(id, "_") local CA = require(root.Client.CharAnim) local own = require(root.Shared.Own)
	local g, form_ = string.match(a[1], "^(%a+)(%d)$")
	adm("try", own.ById[g] and g or a[1] == "default" and "monk" or a[1]) if form_ then adm("stage", form_) end Sim.run(0.8)
	if not string.find(SimArgs[7] or "", "both") then require(root.Client.Cosmetics).Hide(me, 999) end Sim.run(0.8) shot.emits = {}
	if a[1] == "default" then CA.Carry(me.Character, "default") end
	for _, p in me.Character:GetChildren() do if p:IsA("BasePart") then local n = p.Name p.Color = n == "Head" and Color3.fromRGB(250, 214, 170) or string.find(n, "Hand") and Color3.fromRGB(255, 226, 190) or string.find(n, "Foot") and Color3.fromRGB(40, 40, 60) or string.find(n, "Torso") and Color3.fromRGB(70, 110, 230) or string.find(n, "^Right") and Color3.fromRGB(240, 120, 50) or string.find(n, "^Left") and Color3.fromRGB(70, 190, 110) or p.Color end end
	if string.find(id, "^salvation") then local h = me.Character.Head h.Size = Vector3.new(1.2, 1.2, 1.2) h.Shape = Enum.PartType.Ball end
	local hrp, how, turn_ = me.Character.HumanoidRootPart, a[2], math.rad(tonumber(a[3]) or 80)
	local pos, yaw, vy, y0, t = hrp.Position, math.pi, 0, hrp.Position.Y, 0
	mover = function(dt)
		t += dt
		local v = ({ idle = 0, walk = 7, run = 20, fast = 28, jump = 20, turn = 20, stop = t < 0.9 and 20 or 0 })[how] or 0
		if how == "turn" then yaw += dt * 2.6 end
		if how == "jump" and t > 0.5 and t - dt <= 0.5 then vy = 50 end
		if vy ~= 0 or pos.Y > y0 then vy -= 196 * dt end
		local dir_ = CFrame.Angles(0, yaw, 0).LookVector
		pos += dir_ * v * dt + Vector3.new(0, vy * dt, 0) if pos.Y <= y0 then pos = Vector3.new(pos.X, y0, pos.Z) if vy < 0 then vy = 0 end end
		me.Character:PivotTo(CFrame.new(pos) * CFrame.Angles(0, yaw, 0)) hrp.AssemblyLinearVelocity = dir_ * v + Vector3.new(0, vy, 0)
		local mid = Vector3.new(pos.X, y0 + (string.find(SimArgs[7] or "", "both") and 2.5 or 0.4), pos.Z)
		home = CFrame.lookAt(mid + CFrame.Angles(0, yaw + turn_, 0).LookVector * (string.find(SimArgs[7] or "", "both") and 26 or 11) + Vector3.new(0, 1.2, 0), mid) cam.FieldOfView = 45
		if string.find(SimArgs[7] or "", "him") then -- the guardian fills the picture; deed=<act> makes it do something
			local G = require(root.Client.Cosmetics).Figure(me)
			if G and G.pos then
				local face_ = G.walk and G.walk.yaw or G.yaw
				mid = Vector3.new(G.pos.X, y0 - 3 + G.h * 0.45, G.pos.Z) home = CFrame.lookAt(mid + CFrame.Angles(0, face_ + turn_, 0).LookVector * G.h * 2.6 + Vector3.new(0, 1.5, 0), mid)
				local deed = string.match(SimArgs[7], "deed=([%w_]+)") if deed and not G.did and t > 0.45 then G.did = true require(root.Client.Cosmetics).Act(me, deed, 1) end
			end
		end
	end
	for _ = 1, 30 do mover(1 / 60) Sim.run(1 / 60, nil, 1 / 60) end
	if how == "stop" or how == "jump" then t = 0 end
end
if kind == "du" then -- a duel with an Echo: du:<index>_<strike | burst | ult | ko>
	local Du, a = require(root.Services.DuelService), string.split(id, "_") State.data.duel.echo = 14 Data.Get(me).duel.echo = 14
	C.Duel.arenas[1] = Vector3.new(0, 0, 30) req("DuelEcho", tonumber(a[1])) Sim.run(5.4)
	local m = Du.Match(me) local bot = m.sides[2] local want = a[2] bot.pos = Vector3.new(5, 0, 30) bot.level = table.clone(bot.level) bot.level.dodge = 0 bot.level.speed = 0
	me.Character:PivotTo(CFrame.lookAt(Vector3.new(-6, 3, 30), Vector3.new(5, 3, 30))) bot.next, bot.burstAt, bot.meter = 1e9, 1e9, 0 Sim.run(0.6) dir = Vector3.new(1, 0, 0)
	if with then adm("try", with) Sim.run(0.8) else require(root.Client.Cosmetics).Hide(me, 999) end back = Vector3.new(-3, 8, 45) home = CFrame.lookAt(back, Vector3.new(0.5, 4.4, 30)) shot.emits = {}
	if want == "strike" then bot.level.think = 0.3 bot.next = 0 elseif want == "ult" then bot.level.ult = true bot.meter = 100 bot.next = 0 elseif want == "burst" then bot.level.think = 0.3 bot.level.burst = true bot.burstAt = 0 bot.next = 0 me.Character:PivotTo(CFrame.lookAt(Vector3.new(-13, 3, 30), Vector3.new(5, 3, 30)))
	elseif want == "ko" then bot.hp = 1 require(root.Client.Combat).Use("M1") end
end
if kind == "mo" then -- one figure on its own: mo:Folder_name_walk1 | act.<name> | idle | attack | cast | die
	local Rig, Alive, Cos = require(root.Client.Rig), require(root.Client.Alive), require(root.Client.Cosmetics)
	local group, name, how = string.match(id, "^(%a+)_(%w+)_(.+)$")
	local at = CFrame.new(me.Character:GetPivot().Position + dir * 8 - Vector3.new(0, 3, 0)) * CFrame.lookAt(Vector3.zero, dir).Rotation
	Cos.Hide(me, 999) adm("chi", "10") Sim.run(0.6)
	if group == "Enemies" and how ~= "idle" and string.sub(how, 1, 4) ~= "walk" then
		local E, St = require(root.Client.Enemies), State
		St.Emit("Fx:EnemySpawn", { id = 9000, kind = name, pos = at.Position, hp = 10, max = 10 })
		local e = E.list[9000] e.def = table.clone(e.def) Sim.run(1) shot.emits = {}
		if how == "die" then St.Emit("Fx:EnemyDie", { id = 9000, chi = 5 }) elseif how == "hit" then E.Flash(e) elseif how == "reel" then E.Flash(e) E.Reel(e, me.Character:GetPivot().Position, true, 0.08) elseif string.match(how, "^attack%d") then e.nth = 3 + tonumber(string.sub(how, 7)) E.Act(e, "attack") else E.Act(e, how) end
	else
		local def = C.Guardians[C.GuardianIndex[name] or 0] local who, nth = string.match(name, "^(%a+)(%d)$") if who and C.GuardianIndex[who] then def = C.Form(who, tonumber(nth)) end
		local rig = group == "Guardians" and Cos.BuildGuardian(def, tonumber(nth) or 4, 11) or Rig.find(group, name, 8) rig.fly = how == "fly"
		if rig.regalia then rig.regalia.kill() rig.regalia = nil end
		local run = tonumber(string.match(how, "^walk([%d%.]+)")) or 0 local act = Cos.Acts[string.match(how, "^act%.(.+)") or ""]
		local phase, t0, go, go2 = 0, nil, 0, 0
		mover = function(dt)
			go2 = (go2 or 0) + dt local now = go2 t0 = t0 or now + 1.2 phase += dt * (3 + 8 * run) go += run * 20 * dt
			local place = at
			if rig.def then local t = now - t0
				local fwd, up = Cos.Pose(rig, act and t >= 0 and t < act.len and act or nil, math.max(0, t), 1 - math.exp(-(act and t >= 0 and 28 or 9) * dt), now)
				place = at * CFrame.new(0, up * 11, -fwd * 11)
			else Alive.Walk(rig, phase, run, now) end
			-- it runs on the spot in the picture: the springs are told it moves
			rig.soft.pos = place.Position - at.LookVector * (run * 20 * dt) rig:put(place)
		end
		for _ = 1, 72 do mover(1 / 60) Sim.run(1 / 60, nil, 1 / 60) end
	end
end
local script_
if kind == "boss" then -- boss:<kind>_<move | intro | short | phase | fall | break | act.<act>.<seconds>>_<phase>   times are from the start of the move
	local St, E, Kit, B = State, require(root.Client.Enemies), require(root.Services.BossKit), require(root.Shared.Bosses)
	local a = string.split(id, "_") local name, how, ph = a[1], a[2], tonumber(a[3]) or 1
	local titan = B.List[name].size ~= nil
	local y, c0 = me.Character:GetPivot().Position.Y - 3, me.Character:GetPivot().Position
	local mid = Vector3.new(c0.X, y, c0.Z) + dir * (titan and 44 or 24)
	adm("chi", "10") Sim.run(0.5)
	local pos = mid
	if titan then St.Emit("Fx:TitanSpawn", { id = name, pos = pos, hp = 10, max = 10 }) else St.Emit("Fx:EnemySpawn", { id = 9000, kind = name, pos = pos, hp = 10, max = 10, boss = true }) end
	local key = titan and "titan" or 9000
	local e = E.Get(key) e.yaw = math.atan2(dir.X, dir.Z) e.targetYaw = e.yaw
	local sv = { id = key, pos = pos, y = 0, yaw = e.yaw, hp = 100, max = 100 }
	local marks = { { key = "x", pos = c0, vel = Vector3.zero } }
	local ctx ctx = { center = mid, radius = titan and 60 or 46, y = y, send = function(k, ...) St.Emit("Fx:" .. k, ...) end, marks = function() return marks end, hurt = function() end, adds = function(n) for i = 1, n do local p = mid + Vector3.new(i * 7 - 14, 0, 8) St.Emit("Fx:Rift", p) end end, images = function(n) for i = 1, n do St.Emit("Fx:EnemySpawn", { id = 9100 + i, kind = name, pos = mid + Vector3.new(i * 24 - 36, 0, 6), hp = 10, max = 10, image = true }) end end, turned = function() end }
	local zones = Kit.Zones(ctx) local brain = Kit.Brain(sv, name, ctx, zones) brain.phase = ph brain.nextAt = 1e9
	if ph > 1 and how ~= "phase" then require(root.Client.BossFx).Aura(e, ph) end
	Sim.run(1) shot.emits = {}
	script_ = function(dt)
		local now = Sim.now()
		if Kit.Carry(sv, now) then else local to = marks[1].pos - sv.pos if now >= brain.busy then sv.yaw = math.atan2(-to.X, -to.Z) end end
		brain:step(now) zones:step(now)
		e.target, e.targetYaw = sv.pos + Vector3.new(0, sv.y, 0), sv.yaw
	end
	back = c0 - dir * 15 + Vector3.new(0, 9, 0) home = CFrame.lookAt(back, c0 + dir * 14 + Vector3.new(0, titan and 9 or 4, 0)) cam.CFrame = home
	local p = B.List[name].phases[ph] require(root.Client.Cosmetics).Hide(me, 999)
	if how == "intro" or how == "short" then St.Emit("Fx:BossIntro", key, name, how == "intro", B.Show[how])
	elseif how == "phase" then St.Emit("Fx:BossPhase", key, name, ph, p.name, p.line)
	elseif how == "fall" then if titan then St.Emit("Fx:TitanWin", {}) else St.Emit("Fx:EnemyDie", { id = 9000, chi = 5, souls = 2, finish = true }) end script_ = nil
	elseif how == "break" then St.Emit("Fx:Break", key, 4.5)
	elseif string.sub(how, 1, 4) == "act." then local q = string.split(how, ".") local h = e.def.height home = CFrame.lookAt(pos + CFrame.Angles(0, sv.yaw - 0.6, 0):VectorToWorldSpace(Vector3.new(0, h * 0.55, -h * 1.08)), pos + Vector3.new(0, h * 0.46, 0)) cam.CFrame = home sv.pos = pos E.Act(e, q[2], tonumber(q[3] .. (q[4] and "." .. q[4] or "")))
	else brain:cast(how, marks[1]) end
end
if kind == "wf" then -- wf:<kind>.<ore>: the weapon comes out, five blows, it goes home again (acts: idle = plays with it instead)
	local CA, BM, G = require(root.Client.CharAnim), require(root.Client.BodyMoves), require(root.Client.Gear)
	require(root.Client.Cosmetics).Hide(me, 999) me:SetAttribute("Weapon", id .. ":1") Sim.run(1.2) shot.emits = {}
	for _, p in me.Character:GetChildren() do if p:IsA("BasePart") then local n = p.Name p.Color = n == "Head" and Color3.fromRGB(247, 212, 172) or string.find(n, "Hand") and Color3.fromRGB(247, 212, 172) or string.find(n, "Foot") and Color3.fromRGB(36, 32, 40) or string.find(n, "LowerLeg") and Color3.fromRGB(50, 46, 60) or string.find(n, "UpperLeg") and Color3.fromRGB(64, 60, 84) or string.find(n, "LowerArm") and Color3.fromRGB(150, 44, 48) or string.find(n, "LowerTorso") and Color3.fromRGB(196, 150, 70) or Color3.fromRGB(176, 52, 56) end end
	local kd = G.Kind(me.Character) print("kind", kd) local arms = BM.Arms[kd]
	local n, at_, t_ = 0, 0.35, 0
	script_ = function(dt)
		t_ += dt
		if t_ >= at_ and n < 5 then
			n += 1 local b = arms.blows[n] local len = BM.Moves[b].len
			G.Draw(me.Character, 0.9) CA.Play(me.Character, b, 1, { hits = BM.Moves[b].beats, total = math.max(0.42, len * 0.8), style = "w_" .. kd })
			at_ = t_ + math.max(0.42, len * 0.8)
		end
	end
end
shot.kind, shot.id, shot.dir, shot.base = kind, id, v3(dir), base
local x = SimArgs[6] and { string.split(SimArgs[6], "@") } or nil
local acts = {} if SimArgs[6] then for s in string.gmatch(SimArgs[6], "[^,]+") do local k, t = string.match(s, "(%w+)@([%d%.]+)") table.insert(acts, { k = k, t = tonumber(t) }) end end
if string.find(SimArgs[7] or "", "ui") then -- a film: every sound it asks for, with its time (tools/filmsound.py mixes them)
	local So = require(root.Client.Sound) local play = So.Play shot.sounds = {}
	local Bk = require(root.Shared.Sounds) if not Bk.Own then Bk.Adopt(1, require(root.Shared.SoundPack)) end if not Bk.Fx.vo_over then Bk.Adopt(2, require(root.Shared.SoundPack2)) end
	So.Say = function(name, volume, seconds) table.insert(shot.sounds, { clock - base, name, 1, volume or 1, seconds or 0 }) end
	for _, d in me.PlayerGui:GetDescendants() do if d.Name == "Toasts" and d:IsA("GuiObject") then d.Visible = false end end -- what the test itself did is not part of it
	So.Play = function(name, pitch, volume, seconds) table.insert(shot.sounds, { clock - base, name, pitch or 1, volume or 0.55, seconds or 0 }) return play(name, pitch, volume, seconds) end
end
for _, want in times do
	while clock < want + base - 1e-6 do
		if mover then mover(1 / 60) end if script_ then script_(1 / 60) end
		Sim.run(1 / 60, nil, 1 / 60) clock += 1 / 60
		if id == "varekh" or kind == "ga" or string.find(id, "^[cs][dv]_") or string.find(id, "caldrith") or string.find(id, "salvation") then local at, set = solver(me.Character), {} for _, p in me.Character:GetDescendants() do if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then set[p] = at(p) end end for p, c in set do p.CFrame = c end end -- hands are where the welds hold them
		if kind ~= "ult" and kind ~= "wish" and kind ~= "rise" and not (kind == "boss" and cam.CameraType.Name == "Scriptable") then cam.CFrame = home end
		if kind == "st" and clock > 0.05 then Sim.mouse(true) end
		for _, a in acts do if not a.done and clock >= a.t then a.done = true if a.k == "M" then Sim.mouse() Sim.run(0.03) Sim.mouse(true) else Sim.key(a.k) end end end
		watch()
	end
	capture(clock)
	if string.find(SimArgs[7] or "", "ui") then
		UIN = (UIN or 0) + 1
		-- no physics here: the shapes of an impact frame are put where the welds hold their originals
		for m, list in pairs(require(root.Client.Impact).Casts) do if list[1] and list[1].to.Position.Y > -5000 then local where = solver(m) for _, it in ipairs(list) do it.to.CFrame = where(it.from) end end end
		local g = {} for _, s in ipairs(me.PlayerGui:GetChildren()) do if s:IsA("ScreenGui") and s.Name ~= "TouchGui" then local d = Host.load("dump")(s) if d then table.insert(g, d) end end end
		Host.write(string.gsub(OUT, "%.json$", "") .. "_ui" .. UIN .. ".json", { w = Host.VP.X, h = Host.VP.Y, clear = true, guis = g })
	end
end
shot.live = nil shot.home = cf(home)
Host.write(OUT, shot) say(kind, id, #shot.frames, "frames", #shot.emits, "emits")
for _, l in ipairs(Sim.report(true)) do say(l) end
