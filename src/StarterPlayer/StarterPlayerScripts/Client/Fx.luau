-- StarterPlayer.StarterPlayerScripts.Client.Fx (ModuleScript)
-- World effects: pooled particles, sprites, soft rays, debris, telegraphs, damage numbers and every guardian's
-- element (strikes live in StrikeFx, techniques in TechFx, ultimates in Ultimate). All motion is time-based, so it looks the same at any frame rate.
-- House rules: something dark sits behind every bright hit; what flies points where it is going; a hit is read in
-- order (flash, burst, ring, then smoke and embers that outlive it); energy is soft light, never a plastic tube.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage.Shared.Config)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Format = require(ReplicatedStorage.Shared.Format)
local Icons = require(ReplicatedStorage.Shared.Icons)
local State = require(script.Parent.State)
local Sound = require(script.Parent.Sound)
local Shapes = require(script.Parent.Shapes)

local Fx = {}
local V, F = Icons.Vfx, Icons.Film
Fx.F, Fx.Still = F, Icons.Still
local folder = workspace:WaitForChild("ClientFx")
local rng = Random.new()
local camera = workspace.CurrentCamera
local WHITE = Color3.new(1, 1, 1)
local INK = Color3.fromRGB(10, 6, 18)
local UP = Vector3.yAxis

local function low()
	return (State.lite or 0) >= 2 or State.data and State.data.settings.lowVfx
end

-- Timeline: every effect is a function of its 0..1 progress -------------------------------------------
local jobs = {}
local function run(life, step, done)
	table.insert(jobs, { t = 0, life = life, step = step, done = done })
end
Fx.Run = run

-- Runs fn after a delay on the same clock as the effects, so hit-stop slows both together.
local function nothing() end
function Fx.After(seconds, fn)
	if seconds <= 0 then
		fn()
	else
		run(seconds, nothing, fn)
	end
end

-- Hit-stop: the effects clock slows for a moment on a huge impact.
Fx.Speed = 1
local stopUntil = 0
function Fx.HitStop(seconds)
	stopUntil = os.clock() + seconds
end

RunService.RenderStepped:Connect(function(dt)
	dt *= os.clock() < stopUntil and 0.06 or Fx.Speed
	for i = #jobs, 1, -1 do
		local j = jobs[i]
		j.t += dt
		local a = math.min(1, j.t / j.life)
		local ok, err = pcall(j.step, a, dt)
		if not ok then
			warn("[Fx] effect:", err)
		end
		if a >= 1 or not ok then
			table.remove(jobs, i)
			if j.done then
				local fine, why = pcall(j.done)
				if not fine then
					warn("[Fx] effect end:", why)
				end
			end
		end
	end
end)

local function outCubic(a)
	return 1 - (1 - a) ^ 3
end

-- Of a palette's two colours, the one that carries the hue. White and near-black are accents: rings, beams and
-- smoke take this colour, so an effect still says whose it is at its brightest.
local function vivid(c1, c2)
	local _, s1, v1 = c1:ToHSV()
	local _, s2, v2 = c2:ToHSV()
	return s2 + v2 * 0.8 > s1 + v1 * 0.8 + 0.05 and c2 or c1
end
Fx.Vivid = vivid

-- Parts pool --------------------------------------------------------------------------------------------
local free = {}
local FORM = { ball = "facet", block = "chip1", cone = "spike" }
local function getPart(shape)
	local list = free[shape]
	local p = list and table.remove(list)
	if not p then
		if shape == "cyl" then
			p = Instance.new("Part")
			p.Shape = Enum.PartType.Cylinder
			p.Anchored = true
			p.CanCollide = false
			p.CanQuery = false
			p.CanTouch = false
			p.CastShadow = false
			p.TopSurface = Enum.SurfaceType.Smooth
			p.BottomSurface = Enum.SurfaceType.Smooth
		else
			p = Shapes.New(FORM[shape] or shape)
		end
		p.Parent = folder
	end
	return p
end
local function freePart(p, shape)
	p.Transparency = 1
	p.CFrame = CFrame.new(0, -5000, 0)
	free[shape] = free[shape] or {}
	if #free[shape] > 60 then
		p:Destroy()
	else
		table.insert(free[shape], p)
	end
end

-- Films ---------------------------------------------------------------------------------------------------------
-- Where a single picture used to be drawn, its film plays: the same call, but the thing itself moves.
local FLAT = {
	[V.slash] = F.slash, [V.crescent] = F.crescent, [V.claw] = F.claw, [V.vortex] = F.vortex, [V.fissure] = F.fissure, [V.crack] = F.fissure,
	[V.burst] = F.star, [V.streak] = F.cut,
}
local BOARD = {
	[V.slash] = F.slash, [V.crescent] = F.crescent, [V.claw] = F.claw, [V.vortex] = F.vortex, [V.fissure] = F.fissure, [V.crack] = F.fissure,
	[V.burst] = F.star, [V.flame] = F.flame, [V.boltsheet] = F.strike,
}
local CELL, FINE, NONE = Vector2.new(254, 254), Vector2.new(510, 510), Vector2.zero
-- every picture of a film has an empty rim of 14 of its 256 pixels, so it is drawn that much larger than it was asked for
local RIM = 254 / 228
Fx.Rim = RIM
local function drawing(film, a, life, play)
	if film.loop then
		return math.floor(a * life * film.loop) % 16
	end
	a = math.min(1, a / (play or 1))
	if film.quick and life > film.quick * 3 then
		local t = a * life
		return t < film.quick and math.floor(t / film.quick * 5) or 5 + math.min(10, math.floor((t - film.quick) / (life - film.quick) * 11))
	end
	return math.min(15, math.floor(a * 16))
end
-- A film can have large sheets too (hd): the same drawings, 512 pixels wide instead of 256, four to a sheet. They are for what
-- fills the view, where the small ones would look coarse. Until they have arrived the small sheet plays; a weak phone keeps
-- to the small ones, and no more than MOST films are fetched large in one visit, for the phone's memory.
local FILLS, MOST = 0.3, 8
local large, fetched, shelf = {}, 0, nil
-- a sheet that nothing shows is put away and blinks when it comes back, so all of them stay on show, too small and faint to see
local function keep(id)
	if not shelf then
		shelf = Instance.new("ScreenGui")
		shelf.Name, shelf.ResetOnSpawn, shelf.DisplayOrder = "FilmShelf", false, -50
		shelf.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	end
	local im = Instance.new("ImageLabel")
	im.BackgroundTransparency, im.ImageTransparency, im.Size, im.Image = 1, 0.98, UDim2.fromOffset(1, 1), id
	im.Parent = shelf
	return im
end
local function fetch(film)
	if not film.hd or low() then
		return false
	end
	if large[film] == nil and fetched < MOST then
		fetched += 1
		large[film] = false
		task.spawn(function()
			local sheets, there = {}, 0
			for _, id in ipairs(film.hd) do
				table.insert(sheets, keep(id))
			end
			pcall(function()
				game:GetService("ContentProvider"):PreloadAsync(sheets, function(_, status)
					there += status == Enum.AssetFetchStatus.Success and 1 or 0
				end)
			end)
			large[film] = there == #film.hd
		end)
	end
	return large[film] == true
end
local function fine(film, size, at)
	if not (film and film.hd) or size < FILLS * (at - workspace.CurrentCamera.CFrame.Position).Magnitude then
		return false
	end
	return fetch(film)
end
-- what a great scene will need large, asked for before it begins: the first time is as sharp as the second
function Fx.Fetch(films)
	for _, film in ipairs(films) do
		fetch(film)
	end
end
-- x: a pooled sprite that remembers what its pictures show; film may be nil (a plain picture)
local function dress(x, images, tex, film, sharp)
	local image = film and (sharp and film.hd[1] or film.id) or tex
	x.wants = film and not sharp and large[film] == false or nil
	if x.tex ~= image or x.film ~= film then
		x.tex, x.film, x.n, x.sheets = image, film, nil, sharp and film.hd or nil
		for _, im in ipairs(images) do
			im.Image, im.ImageRectSize, im.ImageRectOffset = image, film and (sharp and FINE or CELL) or NONE, NONE
		end
	end
end
local function turnPage(x, images, film, a, life, play)
	-- the large sheets came while it is already playing: the same drawing goes on, only sharper
	if x.wants and large[film] then
		x.wants = nil
		dress(x, images, nil, film, true)
	end
	local n = drawing(film, a, life, play)
	if x.n ~= n then
		x.n = n
		local at, sheet = Vector2.new(n % 4 * 256 + 1, math.floor(n / 4) * 256 + 1), nil
		if x.sheets then
			at, sheet = Vector2.new(n % 2 * 512 + 1, math.floor(n % 4 / 2) * 512 + 1), x.sheets[math.floor(n / 4) + 1]
		end
		for _, im in ipairs(images) do
			if sheet and im.Image ~= sheet then
				im.Image = sheet
			end
			im.ImageRectOffset = at
		end
	end
end
-- a new thing is white-hot for a breath, then takes its colour (hot 0..1)
local function heated(color, hot, a)
	return a < 0.24 and color:Lerp(WHITE, hot * (1 - a / 0.24)) or color
end

-- The floor under a place. Fighters are no floor: a ray that starts above a head would find the head, and everything
-- that belongs on the ground would hang up there.
local floorParams, floorAt = RaycastParams.new(), -1
floorParams.FilterType = Enum.RaycastFilterType.Exclude
local function floorHit(pos, up, down)
	local now = os.clock()
	if now - floorAt > 0.5 or now < floorAt then
		floorAt = now
		local skip = { folder, workspace:FindFirstChild("Live") }
		for _, p in ipairs(Players:GetPlayers()) do
			if p.Character then
				table.insert(skip, p.Character)
			end
		end
		floorParams.FilterDescendantsInstances = skip
	end
	return workspace:Raycast(pos + Vector3.new(0, up, 0), Vector3.new(0, -up - down, 0), floorParams)
end
Fx.Floor = floorHit
local function ground(pos)
	local hit = floorHit(pos, 3, 24)
	return hit and hit.Position or pos - Vector3.new(0, 3, 0)
end
-- What lies on the ground lies on what you see of it (paving and paint are a little higher than the island itself).
-- lift: how far above the floor; without it, only what would vanish under the floor is raised.
local LIE = 0.24
local function lay(cf, lift)
	local hit = floorHit(cf.Position, 4, 14)
	if not hit then
		return cf
	end
	local d = cf.Position.Y - hit.Position.Y
	if lift then
		return cf + Vector3.new(0, math.max(lift, LIE) - d, 0)
	end
	return d < LIE and cf + Vector3.new(0, LIE + math.clamp(d + 0.5, 0, 0.5) * 0.3 - d, 0) or cf
end
-- A cut that leans over runs into the floor with its low side and ends there in a straight line, as if torn off. It is raised
-- a little and laid flatter until it only grazes the floor. What stands upright (a chop, a gate) may touch the ground.
local GRAZE = 0.4
local function graze(cf, r)
	local n = cf.UpVector
	local lean = math.sqrt(math.max(0, 1 - n.Y * n.Y))
	if lean < 0.03 or lean > 0.77 then
		return cf
	end
	local hit = floorHit(cf.Position, 4, 14)
	if not hit then
		return cf
	end
	local h = cf.Position.Y - hit.Position.Y
	if h - GRAZE >= r * lean then
		return cf
	end
	local lift = math.clamp(GRAZE + r * lean * 0.65 - h, 0, math.max(1, r * 0.14))
	local most = math.clamp((h + lift - GRAZE) / r, 0, lean)
	local turn = CFrame.fromAxisAngle(n:Cross(n.Y > 0 and UP or -UP).Unit, math.asin(lean) - math.asin(most))
	return turn * cf.Rotation + cf.Position + UP * lift
end

-- Glowing flat sprite lying in a plane (slash arcs, shockwaves, cracks).
local flats = {}
function Fx.Flat(cf, tex, color, from, to, life, opts)
	opts = opts or {}
	if opts.under == false and cf.UpVector.Y > 0.99 then
		cf = lay(cf, opts.lift)
	else
		cf = graze(cf, math.max(from, to) * 0.47)
	end
	local f = table.remove(flats)
	if not f then
		local p = Instance.new("Part")
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = false
		p.Transparency = 1
		p.Size = Vector3.new(1, 0.05, 1)
		f = { part = p, images = {}, guis = {} }
		for _, face in ipairs({ Enum.NormalId.Top, Enum.NormalId.Bottom }) do
			local g = Instance.new("SurfaceGui")
			g.Face = face
			g.CanvasSize = Vector2.new(256, 256)
			g.LightInfluence = 0
			g.Brightness = 1.25
			g.ClipsDescendants = true
			local im = Instance.new("ImageLabel")
			im.BackgroundTransparency = 1
			im.Size = UDim2.fromScale(1, 1)
			im.Parent = g
			g.Parent = p
			table.insert(f.images, im)
			table.insert(f.guis, g)
		end
		p.Parent = folder
	end
	local bright = opts.bright or 1.25
	if f.bright ~= bright then
		f.bright = bright
		for _, g in ipairs(f.guis) do
			g.Brightness = bright
		end
	end
	local res = opts.res or 256
	if f.res ~= res then
		f.res = res
		for _, g in ipairs(f.guis) do
			g.CanvasSize = Vector2.new(res, res)
		end
	end
	local film = type(tex) == "table" and tex or not opts.still and FLAT[tex] or nil
	dress(f, f.images, tex, film, fine(film, math.max(from, to), cf.Position))
	if film and not film.loop then
		if film.own then
			from += (to - from) * 0.72
		end
	end
	f.images[2].Rotation = opts.mirror and 180 or 0
	f.guis[2].Enabled = opts.under ~= false
	local rim = film and RIM or 1
	local base = opts.alpha or 0
	local function set(a)
		local s = from + (to - from) * (opts.linear and a or outCubic(a))
		f.part.Size = Vector3.new(s * rim, 0.05, s * rim)
		f.part.CFrame = cf * CFrame.new(0, 0, -(opts.travel or 0) * a) * CFrame.Angles(0, math.rad((opts.spin or 0) * (opts.linear and a or outCubic(a))), 0)
		local hold = opts.hold or 0.25
		if film then
			turnPage(f, f.images, film, a, life, opts.play)
			hold = film.loop and hold or 0.88
		end
		local t = a < hold and base or base + (1 - base) * ((a - hold) / (1 - hold))
		if opts.fadeIn and a < opts.fadeIn then
			t = base + (1 - base) * (1 - a / opts.fadeIn)
		end
		local c = opts.cool and color:Lerp(opts.cool, math.clamp((a - 0.1) / 0.7, 0, 1)) or color
		if opts.hot then
			c = heated(c, opts.hot, a)
		end
		for _, im in ipairs(f.images) do
			im.ImageTransparency = t
			im.ImageColor3 = c
		end
	end
	set(0)
	run(life, set, function()
		f.part.CFrame = CFrame.new(0, -5000, 0)
		if #flats < 70 then
			table.insert(flats, f)
		else
			f.part:Destroy()
		end
	end)
end

-- Camera-facing sprite. o: hold, alpha, last (alpha at its end), bright, spin, rot, wide, size(a), linear, fadeIn, z (studs towards the camera), near
local boards = {}
function Fx.Sprite(pos, tex, color, s0, s1, life, o)
	o = o or {}
	local b = table.remove(boards)
	if not b then
		local p = Instance.new("Part")
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
		p.Transparency = 1
		p.Size = Vector3.new(0.1, 0.1, 0.1)
		local g = Instance.new("BillboardGui")
		g.LightInfluence = 0
		g.Size = UDim2.fromScale(1, 1)
		local im = Instance.new("ImageLabel")
		im.BackgroundTransparency = 1
		im.Size = UDim2.fromScale(1, 1)
		im.Parent = g
		g.Parent = p
		p.Parent = folder
		b = { p = p, g = g, im = im }
	end
	b.g.Enabled = true
	-- light that fills the view would only blind: what is very large burns less
	local vast = math.clamp(1.25 - math.max(s0, s1) / 90, 0.55, 1)
	b.g.Brightness = (o.bright or 1.2) > 1.6 and 1.6 + (o.bright - 1.6) * (vast - 0.55) / 0.45 or o.bright or 1.2
	local hot = o.hot and o.hot * vast
	local film = type(tex) == "table" and tex or not o.still and BOARD[tex] or nil
	b.ims = b.ims or { b.im }
	dress(b, b.ims, tex, film, fine(film, math.max(s0, s1), type(pos) == "function" and pos(0) or pos))
	b.im.ImageColor3 = color
	local alpha, hold, rim = o.alpha or 0, o.hold or 0.3, film and RIM or 1
	if film and not film.loop then
		hold = 0.88
		if film.own then
			s0 += (s1 - s0) * 0.72
		end
	end
	-- a big cloud whose foot is under the floor would be cut off there in a straight line. Drawn a little closer to the eye
	-- and just as much smaller it looks the same, and stands in front of the floor
	local floor = film and math.max(s0, s1) > 5 and Fx.Ground((type(pos) == "function" and pos(0) or pos) + UP * 2).Y
	local function set(a)
		if film then
			turnPage(b, b.ims, film, a, life, o.play)
		end
		if hot then
			b.im.ImageColor3 = heated(color, hot, a)
		end
		local s = o.size and o.size(a) or s0 + (s1 - s0) * (o.linear and a or outCubic(a))
		local at = type(pos) == "function" and pos(a) or pos
		if o.z then
			local d = workspace.CurrentCamera.CFrame.Position - at
			at += d * (o.z / math.max(d.Magnitude, math.abs(o.z) + 1))
		end
		local wide = type(o.wide) == "function" and o.wide(a) or s * (o.wide or 1)
		if floor then
			local eye = workspace.CurrentCamera.CFrame
			-- (o.ref: of two that belong together, how much larger the other one is: they move as one)
			local high, foot = eye.Position.Y - floor, at.Y - floor - s * (o.ref or 1) * 0.47 * eye.UpVector.Y
			if high > 2 and foot < 0 then
				local k = math.max(0.6, high / (high - foot))
				at, s, wide = eye.Position:Lerp(at, k), s * k, wide * k
			end
		end
		b.g.Size = UDim2.fromScale(wide * rim, s * rim)
		b.p.CFrame = CFrame.new(at)
		b.im.Rotation = (type(o.rot) == "function" and o.rot(a) or o.rot or 0) + (o.spin or 0) * a
		local t = alpha + ((o.last or 1) - alpha) * math.clamp((a - hold) / math.max(0.001, 1 - hold), 0, 1)
		if o.fadeIn and a < o.fadeIn then
			t = alpha + (1 - alpha) * (1 - a / o.fadeIn)
		end
		-- with the camera inside it, a cloud would be one flat colour over the whole view: it thins out as it comes near
		-- (a tall thin thing does not fill it, and strokes of ink are meant to: o.full)
		local broad = math.min(s, wide * 1.5)
		if broad > 7 and not o.full then
			local k = (workspace.CurrentCamera.CFrame.Position - at).Magnitude / broad
			if o.near and k < 0.55 then
				t = math.max(t, 0.85)
			elseif k < 0.8 then
				t += (1 - t) * math.clamp((0.8 - k) / 0.45, 0, 0.92)
			end
		end
		b.im.ImageTransparency = t
	end
	set(0)
	run(life, set, function()
		b.g.Enabled = false
		if #boards < 120 then
			table.insert(boards, b)
		else
			b.p:Destroy()
		end
	end)
end
local sprite = Fx.Sprite

-- Soft shaft of light standing on the ground.
function Fx.Shaft(pos, h, w, life, color, o)
	o = o or {}
	local s0 = h * (o.from or 0.55)
	local function where(a)
		return pos + UP * (s0 + (h - s0) * outCubic(a)) * 0.5
	end
	-- a thin one is a gleam; a broad one is a living column
	sprite(where, V.beam, color, s0, h, life, { wide = w / h, hold = o.hold or 0.2, alpha = w >= 3 and math.max(0.45, o.alpha or 0) or o.alpha or 0, bright = o.bright or 1.8, fadeIn = 0.08, z = o.z })
	if w >= 3 then
		sprite(where, F.pillar, color, s0, h, life, { wide = w * 1.15 / h, hold = o.hold or 0.2, alpha = o.alpha or 0, bright = o.bright or 1.8, fadeIn = 0.08, z = (o.z or 0) + 0.4, hot = o.hot or 0.5 })
	end
end

-- Soft straight ray between two points: a Beam with a glow stretched along it, so its sides and ends fade out.
-- o: hold, draw (share of its life it takes to be drawn from a to b), bright, alpha
local rays = {}
function Fx.Ray(a0, b0, width, color, life, o)
	o = o or {}
	local r = table.remove(rays)
	if not r then
		local x, y, b = Instance.new("Attachment"), Instance.new("Attachment"), Instance.new("Beam")
		x.Parent, y.Parent = workspace.Terrain, workspace.Terrain
		b.Attachment0, b.Attachment1 = x, y
		b.Texture, b.TextureMode, b.TextureLength, b.TextureSpeed = V.glow, Enum.TextureMode.Stretch, 1, 0
		b.FaceCamera, b.Segments = true, 4
		b.LightInfluence = 0
		b.Parent = workspace.Terrain
		r = { x = x, y = y, b = b }
	end
	local b, hold, alpha = r.b, o.hold or 0.1, o.alpha or 0
	b.Color = ColorSequence.new(color)
	b.LightEmission, b.Brightness = o.emit or 0.6, o.bright or 2
	b.Transparency = NumberSequence.new(alpha)
	r.x.WorldPosition, r.y.WorldPosition = a0, b0
	b.Enabled = true
	run(life, function(a)
		local k = o.draw and math.clamp(a / o.draw, 0.02, 1) or 1
		local f = math.clamp((a - hold) / (1 - hold), 0, 1)
		if o.draw and a <= o.draw + 0.1 then
			r.y.WorldPosition = a0:Lerp(b0, k)
		end
		b.Width0, b.Width1 = width * (1 - f), width * (1 - f)
		if f > 0 then
			b.Transparency = NumberSequence.new(alpha + (1 - alpha) * f * 0.6)
		end
	end, function()
		b.Enabled = false
		if #rays < 90 then
			table.insert(rays, r)
		else
			b:Destroy()
			r.x:Destroy()
			r.y:Destroy()
		end
	end)
end
local ray = Fx.Ray

-- Particle bursts --------------------------------------------------------------------------------------------
-- Every look has its own emitters: a burst that looks like an earlier one only moves an emitter and fires it, so
-- nothing is rewritten under particles still in the air. A look gets another emitter when it fires twice in a frame.
local ALONG = { [V.streak] = 0, [V.flame] = -90, [V.shard] = -90 } -- these fly along their path (turn that points them forward)
local HEAT = { [V.streak] = 2.2, [V.gleam] = 2, [V.star] = 1.8, [V.bolt] = 1.8, [V.burst] = 1.8, [V.shard] = 1.5, [V.flame] = 1.35, [V.glow] = 1.3 }
local looksOf, slots, SLOTS = {}, {}, 130
local frameNo = 0
RunService.Heartbeat:Connect(function()
	frameNo += 1
end)
local function step(n, by) -- rounds to steps, so nearly equal bursts share an emitter
	return n > 0 and math.exp(math.round(math.log(n) / by) * by) or 0
end
local function hex(c)
	return math.floor(c.R * 63 + 0.5) * 4096 + math.floor(c.G * 63 + 0.5) * 64 + math.floor(c.B * 63 + 0.5)
end

-- smoke and big flames are films too: every puff rolls, every tongue licks
local CLOUD = { [V.smoke] = F.smoke, [V.cloud] = F.smoke }
local function paint(e, o, size, speed, life)
	local tex = o.tex or V.glow
	local film = type(tex) == "table" and tex or CLOUD[tex] or tex == V.flame and size >= 1.9 and F.flame or nil
	local c1, c2 = o.c1 or WHITE, o.c2 or o.c1 or WHITE
	local emit = o.emit or 0.55
	e.Texture = film and film.id or tex
	e.FlipbookLayout = film and Enum.ParticleFlipbookLayout.Grid4x4 or Enum.ParticleFlipbookLayout.None
	if film then
		e.FlipbookMode, e.FlipbookStartRandom = Enum.ParticleFlipbookMode.OneShot, false
	end
	if o.c3 or tex == V.flame and emit > 0.2 then
		-- hot, then coloured, then burnt out
		e.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, c1), ColorSequenceKeypoint.new(0.45, c2), ColorSequenceKeypoint.new(1, o.c3 or c2:Lerp(Color3.new(), 0.45)) })
	else
		e.Color = ColorSequence.new(c1, c2)
	end
	e.LightEmission, e.LightInfluence = emit, o.lit or 0
	local b = o.bright or emit > 0.25 and HEAT[tex] or 1
	e.Brightness = emit > 0.25 and math.min(b * 1.6, math.max(b, 6)) or b -- what glows really burns, also by day
	e.ZOffset = o.z or 0
	local grow, tail = o.grow or 1, (o.endSize or 0) / math.max(0.01, o.size or 1.4)
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, size), NumberSequenceKeypoint.new(0.3, size * grow), NumberSequenceKeypoint.new(1, size * tail) })
	local alpha = o.alpha or 0
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, alpha), NumberSequenceKeypoint.new(film and 0.85 or 0.6, math.min(1, alpha + (film and 0 or 0.15))), NumberSequenceKeypoint.new(1, 1) })
	e.Speed = NumberRange.new(speed * (o.even or 0.35), speed)
	e.Lifetime = NumberRange.new(life * 0.6, life)
	local spread = o.spread or (o.dir and 0 or 180)
	e.SpreadAngle = Vector2.new(spread, spread)
	e.Acceleration = Vector3.new(0, o.gravity or -10, 0)
	e.Drag = o.drag or 3
	local turn = not film and ALONG[tex]
	if turn and speed > 1 then
		e.Orientation = Enum.ParticleOrientation.VelocityParallel
		e.Rotation, e.RotSpeed = NumberRange.new(turn), NumberRange.new(0)
	else
		e.Orientation = Enum.ParticleOrientation.FacingCamera
		if film == F.flame then
			e.Rotation, e.RotSpeed = NumberRange.new(-14, 14), NumberRange.new(-20, 20)
			return
		end
		e.Rotation, e.RotSpeed = NumberRange.new(0, 360), NumberRange.new(-(o.turn or 180), o.turn or 180)
	end
end

local function slotFor(key)
	local list = looksOf[key]
	if not list then
		list = {}
		looksOf[key] = list
	end
	for _, s in ipairs(list) do
		if s.frame ~= frameNo then
			return s, true
		end
	end
	local s
	if #slots < SLOTS then
		local a, e = Instance.new("Attachment"), Instance.new("ParticleEmitter")
		a.Parent = workspace.Terrain
		e.Enabled = false
		e.Parent = a
		s = { a = a, e = e, free = 0 }
		table.insert(slots, s)
	else
		-- the emitter whose last particle died longest ago changes its look
		for _, c in ipairs(slots) do
			if not s or c.free < s.free then
				s = c
			end
		end
		local old = looksOf[s.key]
		if old then
			table.remove(old, table.find(old, s) or #old + 1)
			if #old == 0 then
				looksOf[s.key] = nil
			end
		end
		list = looksOf[key] or {}
		looksOf[key] = list
	end
	s.key = key
	table.insert(list, s)
	return s, false
end

-- opts: tex, c1, c2, c3 (burnt-out colour), emit, bright, size, grow, endSize, alpha, speed, life, spread, dir (fires along
-- it), gravity, drag, count, z (layer: below 0 is behind), lit (1 = lit by the scene), ink (adds black copies between the bright ones)
function Fx.Burst(pos, opts)
	local size, speed, life = step(opts.size or 1.4, 0.16), step(opts.speed or 18, 0.2), step(opts.life or 0.5, 0.16)
	local key = string.format("%s|%d|%d|%d|%.2f|%.2f|%.1f|%.1f|%.2f|%.2f|%.1f|%.1f|%.1f|%.1f|%.1f|%.1f|%.2f|%d|%d", type(opts.tex) == "table" and opts.tex.id or opts.tex or "", hex(opts.c1 or WHITE), hex(opts.c2 or opts.c1 or WHITE), opts.c3 and hex(opts.c3) or -1,
		size, life, speed, opts.grow or 1, (opts.endSize or 0) / math.max(0.01, opts.size or 1.4), opts.alpha or 0, opts.gravity or -10, opts.drag or 3, opts.spread or (opts.dir and 0 or 180), opts.emit or 0.55, opts.z or 0, opts.bright or -1, opts.even or 0.35, opts.turn or 180, opts.lit or 0)
	local s, same = slotFor(key)
	if not same then
		paint(s.e, opts, size, speed, life)
	end
	s.frame, s.free = frameNo, os.clock() + life
	if opts.dir then
		-- an emitter fires along its attachment's up axis
		local d = opts.dir.Unit
		local side = math.abs(d.Y) > 0.98 and Vector3.xAxis or d:Cross(UP).Unit
		s.a.WorldCFrame = CFrame.fromMatrix(pos, side, d)
	else
		s.a.WorldCFrame = CFrame.new(pos)
	end
	local count = math.max(1, math.floor((opts.count or 10) * (low() and 0.5 or 1)))
	s.e:Emit(count)
	if opts.ink and not low() then
		Fx.Burst(pos, { tex = opts.tex, c1 = INK, emit = 0, size = opts.size, grow = opts.grow, endSize = opts.endSize, alpha = 0.1, speed = (opts.speed or 18) * 0.85, life = opts.life, spread = opts.spread, dir = opts.dir, gravity = opts.gravity, drag = opts.drag, count = math.ceil(count * 0.35), z = (opts.z or 0) + 0.3 })
	end
end
local burst = Fx.Burst

function Fx.Flash(pos, color, range, life)
	if low() then
		return
	end
	local p = getPart("bar")
	p.Size = Vector3.new(0.2, 0.2, 0.2)
	p.CFrame = CFrame.new(pos)
	local l = Instance.new("PointLight")
	l.Color = color:Lerp(WHITE, 0.3)
	l.Parent = p
	range = math.min(range * 1.25, 34)
	-- the light spreads as it dies
	run(life or 0.3, function(a)
		l.Brightness = 3.6 * (1 - a) ^ 1.5
		l.Range = range * (0.5 + 0.5 * outCubic(a))
	end, function()
		l:Destroy()
		freePart(p, "bar")
	end)
end

-- One hit, in the order the eye reads it. r: its reach in studs; o: tex (what flies out), dust (smoke colour), smoke
-- = false, embers = false, flash (0..1), body (sprite of the shapes that carry its mass).
function Fx.Impact(pos, r, c1, c2, o)
	o = o or {}
	local hue = vivid(c1, c2)
	local lite = low()
	-- 0: something dark behind, and one sharp flash: the biggest shape it ever makes, gone in a tenth of a second
	burst(pos, { tex = V.glow, c1 = INK, emit = 0, bright = 1, size = r * 2, grow = 1.2, endSize = r * 2.6, count = 1, speed = 0, life = 0.3, alpha = 0.55, gravity = 0, z = -math.min(4, r * 0.3), turn = 0 })
	local f = o.flash or 1
	if f > 0 then
		sprite(pos, V.gleam, c1:Lerp(hue, 0.25), r * 1.4 * f, r * 3 * f, 0.13, { bright = 2.2, rot = rng:NextNumber(-20, 20), hold = 0.35, z = 1.5 })
		sprite(pos, V.glow, c1:Lerp(hue, 0.65), r * 1.5 * f, r * 0.5, 0.16, { bright = 1.8, hold = 0.2, z = 1 })
	end
	Fx.Flash(pos + UP * r * 0.2, hue, r * 1.8, 0.4)
	-- then the thing itself, its splinters flying straight out and stopping dead
	Fx.After(0.03, function()
		sprite(pos, F.star, c1:Lerp(WHITE, 0.45), r * 1.5, r * 3, 0.26, { bright = 2.6, rot = rng:NextNumber(0, 90), z = 1.2 })
		if o.body ~= false then
			Fx.Body(pos, r, o.style or o.tex == V.flame and "fire" or o.tex == V.petal and "petal" or o.tex == V.leaf and "leaf" or o.tex == V.bolt and "bolt" or "body", c1, c2)
		end
		burst(pos, { tex = V.streak, c1 = c1, c2 = hue, size = math.min(6, r * 0.42), count = math.floor(8 + r * 0.5), speed = math.min(170, r * 12), life = 0.34, gravity = 0, drag = 8, z = 1, ink = true })
		if o.tex and o.tex ~= V.streak then
			burst(pos, { tex = o.tex, c1 = c1, c2 = c2, size = math.min(3.4, r * 0.2), count = math.floor(5 + r * 0.35), speed = math.min(70, r * 5), life = 0.7, gravity = o.tex == V.flame and 16 or -24, drag = 2.4 })
		end
	end)
	-- the body: what is still there when the flash has gone
	Fx.After(0.06, function()
		if o.smoke ~= false then
			local dust = o.dust or Color3.fromRGB(196, 184, 176)
			burst(pos, { tex = V.smoke, c1 = dust:Lerp(hue, 0.35), c2 = dust:Lerp(INK, 0.2), emit = 0, bright = 1, size = r * 0.42, grow = 1.5, endSize = r * 0.75, count = lite and 4 or 8, speed = r * 5, life = 1.05, alpha = 0.32, gravity = 5, drag = 6, z = -0.5, turn = 40 })
		end
		if o.embers ~= false and not lite then
			burst(pos, { tex = V.glow, c1 = c1:Lerp(WHITE, 0.4), c2 = hue, size = 0.55, count = math.floor(6 + r * 0.6), speed = r * 4, life = 1.3, gravity = 5, drag = 3, bright = 2.6, emit = 0.9 })
		end
	end)
end

-- Flying debris chunks.
function Fx.Debris(pos, color, material, count, size)
	for _ = 1, low() and math.floor(count / 2) or count do
		local kind = rng:NextNumber() < 0.5 and "chip1" or "chip2"
		local p = getPart(kind)
		local s = size * rng:NextNumber(0.5, 1.2)
		p.Size = Vector3.new(s, s * 0.85, s) * 1.25
		p.Color = color
		p.Material = material
		p.Transparency = 0
		local vel = Vector3.new(rng:NextNumber(-16, 16), rng:NextNumber(16, 34), rng:NextNumber(-16, 16))
		local spin = Vector3.new(rng:NextNumber(-8, 8), rng:NextNumber(-8, 8), rng:NextNumber(-8, 8))
		local at, rot = pos, Vector3.zero
		run(rng:NextNumber(0.6, 0.95), function(a, dt)
			vel += Vector3.new(0, -90 * dt, 0)
			at += vel * dt
			rot += spin * dt
			p.CFrame = CFrame.new(at) * CFrame.Angles(rot.X, rot.Y, rot.Z)
			p.Transparency = a > 0.7 and (a - 0.7) / 0.3 or 0
		end, function()
			freePart(p, kind)
		end)
	end
end

-- Camera shake, strongest near the source.
local shake = 0
function Fx.Shake(amount)
	if not low() then
		shake = math.max(shake, amount)
	end
end
-- A push of the camera along a blow: out quickly, back softly. Not for those who turned shaking off.
local kick, kickAt, kickDir = 0, 0, Vector3.zero
function Fx.Kick(dir, amount)
	if not low() then
		kick, kickAt, kickDir = math.min(1.6, amount), os.clock(), Vector3.new(dir.X, -0.15, dir.Z)
	end
end
-- Last frame's shake is taken back before Roblox moves the camera, or the view would drift away with every hit.
local shaken, still
RunService:BindToRenderStep("GuardianSteady", Enum.RenderPriority.Camera.Value - 1, function()
	if shaken then
		camera = workspace.CurrentCamera
		if camera.CFrame == shaken then
			camera.CFrame = still
		end
		shaken = nil
	end
end)
RunService:BindToRenderStep("GuardianShake", Enum.RenderPriority.Camera.Value + 2, function(dt)
	local t = os.clock() - kickAt
	local push = t < 0.4 and kick * math.min(1, t / 0.045) * math.exp(-11 * math.max(0, t - 0.045)) or 0
	if shake > 0.01 or push > 0.01 then
		camera = workspace.CurrentCamera
		still = camera.CFrame
		camera.CFrame = (still + kickDir * push) * CFrame.new(rng:NextNumber(-1, 1) * shake * 0.35, rng:NextNumber(-1, 1) * shake * 0.35, 0) * CFrame.Angles(0, 0, math.rad(rng:NextNumber(-1, 1) * shake * 0.5))
		shaken = camera.CFrame
		shake *= math.exp(-7 * dt)
	end
end)

-- Damage numbers -------------------------------------------------------------------------------------------------
local numbers = {}
function Fx.Number(pos, text, color, size)
	local s = State.data and State.data.settings
	if s and not s.damageNumbers then
		return
	end
	local n = table.remove(numbers)
	if not n then
		local p = getPart("bar")
		p.Transparency = 1
		p.Size = Vector3.new(0.1, 0.1, 0.1)
		local g = Instance.new("BillboardGui")
		g.AlwaysOnTop = true
		g.LightInfluence = 0
		g.MaxDistance = 220
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1
		t.Size = UDim2.fromScale(1, 1)
		t.Font = Enum.Font.FredokaOne
		t.TextScaled = true
		t.AutoLocalize = false -- numbers: nothing to translate, and many a second
		local st = Instance.new("UIStroke")
		st.Thickness = 2.5
		st.Color = Color3.fromRGB(40, 8, 24)
		st.Parent = t
		t.Parent = g
		g.Parent = p
		n = { part = p, gui = g, text = t, stroke = st }
	end
	n.gui.Enabled = true
	n.text.Text = text
	n.text.TextColor3 = color
	local start = pos + Vector3.new(rng:NextNumber(-1.6, 1.6), rng:NextNumber(0, 1.4), rng:NextNumber(-1.6, 1.6))
	local drift = rng:NextNumber(-2, 2)
	size = size or 1
	run(0.8, function(a)
		local pop = a < 0.14 and 0.6 + a / 0.14 * 0.75 or 1.35 - math.min(1, (a - 0.14) / 0.12) * 0.35
		n.gui.Size = UDim2.fromScale(6.4 * size * pop, 1.9 * size * pop)
		n.part.CFrame = CFrame.new(start + Vector3.new(drift * a, 4.2 * outCubic(a), 0))
		local f = a > 0.6 and (a - 0.6) / 0.4 or 0
		n.text.TextTransparency = f
		n.stroke.Transparency = f
	end, function()
		n.gui.Enabled = false
		if #numbers < 50 then
			table.insert(numbers, n)
		else
			n.part:Destroy()
		end
	end)
end

-- Telegraphs: a red zone that fills up, then bursts.
function Fx.Telegraph(info)
	local pos = info.pos + Vector3.new(0, 0.55, 0)
	local r = info.radius
	pos = lay(CFrame.new(pos)).Position
	local outer = getPart("cyl")
	outer.Material = Enum.Material.Neon
	outer.Color = Color3.fromRGB(255, 50, 50)
	outer.Size = Vector3.new(0.12, r * 2, r * 2)
	outer.CFrame = CFrame.new(pos) * CFrame.Angles(0, 0, math.pi / 2)
	outer.Transparency = 0.72
	local inner = getPart("cyl")
	inner.Material = Enum.Material.Neon
	inner.Color = Color3.fromRGB(255, 120, 60)
	inner.Transparency = 0.5
	Fx.Flat(CFrame.new(pos + Vector3.new(0, 0.12, 0)), V.ring, Color3.fromRGB(255, 190, 160), r * 2.35, r * 2.35, info.time, { hold = 0.95, under = false })
	run(info.time, function(a)
		inner.Size = Vector3.new(0.16, r * 2 * a, r * 2 * a)
		inner.CFrame = CFrame.new(pos + Vector3.new(0, 0.05, 0)) * CFrame.Angles(0, 0, math.pi / 2)
		outer.Transparency = 0.72 - 0.14 * math.sin(a * 18)
	end, function()
		freePart(outer, "cyl")
		freePart(inner, "cyl")
		local c = info.color or Color3.fromRGB(255, 120, 60)
		Fx.Flat(CFrame.new(pos + Vector3.new(0, 0.1, 0)), V.ring, c, r, r * 2.9, 0.4, { under = false })
		Fx.Flat(CFrame.new(pos) * CFrame.Angles(0, rng:NextNumber(0, 6), 0), V.crack, c, r * 1.5, r * 1.9, 1.1, { hold = 0.5, under = false })
		Fx.Impact(pos + UP * 1.5, r, c:Lerp(WHITE, 0.4), c, { tex = V.shard })
		Fx.Debris(pos, Color3.fromRGB(120, 108, 110), Enum.Material.Slate, info.big and 7 or 4, info.big and 1.8 or 1.1)
		local char = Players.LocalPlayer.Character
		if char and (char:GetPivot().Position - pos).Magnitude < r * 3 then
			Fx.Shake(info.big and 1.6 or 0.8)
		end
		Sound.Play("slam", info.big and 0.85 or 1.15, info.big and 0.5 or 0.25)
	end)
end

-- Elements: one eruption of a guardian's kit --------------------------------------------------------------------
local Element = {}

function Element.spike(pos, s, c1, c2, mat)
	local p = getPart("spike")
	p.Material = mat or Enum.Material.Glass
	p.Color = c1:Lerp(c2, rng:NextNumber(0, 0.7))
	local tilt = CFrame.Angles(math.rad(rng:NextNumber(-16, 16)), rng:NextNumber(0, 6), math.rad(rng:NextNumber(-16, 16)))
	local h = s * rng:NextNumber(0.85, 1.2)
	burst(pos, { tex = V.shard, c1 = WHITE, c2 = c1, size = 0.9, count = 5, speed = 20, life = 0.4 })
	run(0.75, function(a)
		local g = a < 0.18 and outCubic(a / 0.18) or (a > 0.7 and 1 - (a - 0.7) / 0.3 or 1)
		p.Size = Vector3.new(s * 0.42, math.max(0.05, h * g), s * 0.42)
		p.CFrame = CFrame.new(pos) * tilt * CFrame.new(0, h * g * 0.5, 0)
		p.Transparency = a > 0.7 and (a - 0.7) / 0.3 or 0.05
	end, function()
		freePart(p, "spike")
	end)
end

function Element.pillar(pos, s, c1, c2, tex)
	Fx.Shaft(pos, s * 2.4, s * 1.3, 0.5, c2, { from = 0.3, alpha = 0.1 })
	Fx.Shaft(pos, s * 1.9, s * 0.6, 0.4, c1, { from = 0.3, bright = 2.4, z = 0.5 })
	burst(pos, { tex = tex or V.flame, c1 = c1, c2 = c2, size = s * 0.34, count = 9, speed = s * 4, life = 0.6, gravity = 24, spread = 35 })
	burst(pos, { tex = V.smoke, c1 = c2:Lerp(INK, 0.55), c2 = INK, emit = 0, size = s * 0.34, grow = 1.5, endSize = s * 0.6, count = 3, speed = s * 1.6, life = 0.9, gravity = 10, spread = 40, alpha = 0.4, z = -0.5 })
end

-- Forked lightning as soft light: a wide coloured glow and a thin white core along the same crooked path.
function Fx.Bolt(a0, b0, c1, c2, life, width, jag)
	local d = b0 - a0
	local n = math.clamp(math.floor(d.Magnitude / 4.5), 3, 8)
	width, jag = width or 1, jag or 1.7
	local hue = vivid(c1, c2)
	local prev = a0
	for i = 1, n do
		local p = a0 + d * (i / n)
		if i < n then
			p += Vector3.new(rng:NextNumber(-jag, jag), rng:NextNumber(-jag, jag), rng:NextNumber(-jag, jag))
		end
		-- each piece runs past its ends, so the soft tips overlap into one line
		local over = (p - prev) * 0.32
		ray(prev - over, p + over, 3.4 * width, hue, life, { hold = 0.3, bright = 1.7 })
		ray(prev - over, p + over, 1.1 * width, WHITE, life * 1.1, { hold = 0.4, bright = 2.6 })
		if i < n and i % 2 == 0 then
			local side = Vector3.new(rng:NextNumber(-1, 1), rng:NextNumber(-0.6, 0.8), rng:NextNumber(-1, 1)) * d.Magnitude * 0.14
			ray(p, p + side, 1.3 * width, hue, life * 0.7, { hold = 0.2, bright = 2 })
		end
		prev = p
	end
end

function Element.bolt(pos, s, c1, c2)
	Fx.Bolt(pos + Vector3.new(rng:NextNumber(-7, 7), 38, rng:NextNumber(-7, 7)), pos, c1, c2, 0.28, 1.2, 3)
	burst(pos, { tex = V.bolt, c1 = c1, c2 = c2, size = 1.8, count = 8, speed = 28, life = 0.4 })
	Fx.Flat(CFrame.new(pos + Vector3.new(0, 0.4, 0)), V.burst, c1, s * 0.6, s * 2, 0.35, { under = false })
	Fx.Flat(CFrame.new(pos + Vector3.new(0, 0.3, 0)), V.fissure, c1, s * 0.9, s * 1.5, 0.9, { under = false, hold = 0.3, cool = c2:Lerp(INK, 0.8) })
	Fx.Flash(pos + Vector3.new(0, 3, 0), c1, 22, 0.25)
end

function Element.orb(pos, s, c1, c2, tex, implode)
	s = math.min(s, implode and 4.6 or 6)
	local at = pos + Vector3.new(0, s * 0.45, 0)
	local hue = vivid(c1, c2)
	local function size(a)
		return implode and s * 1.2 * math.sin(math.min(1, a * 1.15) * math.pi) ^ 0.6 or s * (0.4 + 0.6 * outCubic(a))
	end
	sprite(at, V.glow, INK, 1, 1, 0.55, { size = function(a) return size(a) * 3 end, alpha = 0.35, hold = 0.5, bright = 1, z = -0.6 })
	sprite(at, V.disk, hue, 1, 1, 0.55, { size = function(a) return size(a) * 2 end, spin = implode and -260 or 200, hold = 0.45, bright = 2 })
	sprite(at, V.glow, implode and INK or c1:Lerp(WHITE, 0.4), 1, 1, 0.55, { size = function(a) return size(a) * 1.5 end, hold = 0.35, bright = implode and 1 or 2.4, z = 0.5 })
	Fx.After(0.5, function()
		burst(at, { tex = tex or V.star, c1 = c1, c2 = c2, size = 1.3, count = 10, speed = 30, life = 0.5 })
	end)
	Fx.Flat(CFrame.new(at) * CFrame.Angles(rng:NextNumber(-0.5, 0.5), 0, rng:NextNumber(-0.5, 0.5)), V.ring, hue, s * 0.8, s * 2, 0.55, {})
end

function Element.meteor(pos, s, c1, c2)
	local from = pos + Vector3.new(rng:NextNumber(-12, 12), 34, rng:NextNumber(-12, 12))
	local function where(a)
		return from:Lerp(pos, a * a)
	end
	sprite(where, V.glow, c1:Lerp(WHITE, 0.4), s, s * 1.2, 0.32, { hold = 0.95, bright = 2.6 })
	ray(from, pos, s * 0.8, c2, 0.42, { draw = 0.75, hold = 0.7 })
	run(0.32, function(a)
		burst(where(a), { tex = V.flame, c1 = c1, c2 = c2, size = s * 0.4, count = 1, speed = 6, life = 0.35, gravity = 10 })
	end, function()
		Element.pillar(pos, s, c1, c2)
		Fx.Flat(CFrame.new(pos + Vector3.new(0, 0.3, 0)), V.crack, c1, s, s * 1.6, 0.9, { hold = 0.5, under = false, cool = c2:Lerp(INK, 0.8) })
		Fx.Flash(pos + Vector3.new(0, 2, 0), c2, 20, 0.3)
	end)
end

function Element.star(pos, s, c1, c2)
	local from = pos + Vector3.new(10, 36, 6)
	sprite(function(a)
		return from:Lerp(pos, a)
	end, V.gleam, c1, s * 0.9, s * 1.1, 0.3, { hold = 0.95, spin = 160, bright = 2.6 })
	ray(from, pos, s * 0.45, vivid(c1, c2), 0.42, { draw = 0.72, hold = 0.7 })
	Fx.After(0.3, function()
		Fx.Flat(CFrame.new(pos + Vector3.new(0, 0.4, 0)), V.star, c1, s * 0.8, s * 2.6, 0.5, { under = false, spin = 60 })
		burst(pos, { tex = V.star, c1 = c1, c2 = c2, size = 1.5, count = 9, speed = 30, life = 0.6 })
	end)
end

function Element.beam(pos, s, c1, c2)
	Fx.Shaft(pos, 60, s * 1.5, 0.55, c2, { from = 0.8, hold = 0.35, alpha = 0.15 })
	Fx.Shaft(pos, 60, s * 0.6, 0.45, c1, { from = 0.8, hold = 0.3, bright = 2.6, z = 0.5 })
	Fx.Flat(CFrame.new(pos + Vector3.new(0, 0.4, 0)), V.burst, c2, s * 0.6, s * 2.6, 0.6, { under = false, spin = 40 })
	burst(pos, { tex = V.glow, c1 = c1, c2 = c2, size = 1.4, count = 8, speed = 24, life = 0.6, gravity = 20, spread = 40 })
	Fx.Flash(pos + Vector3.new(0, 3, 0), c1, 24, 0.35)
end

local function slab(pos, s, c1, c2)
	local p = getPart("chip2")
	p.Material = Enum.Material.Sandstone
	p.Color = c2
	local rot = CFrame.Angles(math.rad(rng:NextNumber(-14, 14)), rng:NextNumber(0, 6), math.rad(rng:NextNumber(-14, 14)))
	p.Size = Vector3.new(s * 0.62, s * 1.05, s * 0.62)
	burst(pos, { tex = V.smoke, c1 = c1, emit = 0.1, size = s * 0.35, grow = 1.5, endSize = s * 0.4, count = 4, speed = 14, life = 0.6, alpha = 0.3 })
	run(0.8, function(a)
		local g = a < 0.15 and outCubic(a / 0.15) or (a > 0.7 and 1 - (a - 0.7) / 0.3 or 1)
		p.CFrame = CFrame.new(pos + Vector3.new(0, -s * 0.5 + s * 0.85 * g, 0)) * rot
		p.Transparency = a > 0.75 and (a - 0.75) / 0.25 or 0
	end, function()
		freePart(p, "chip2")
	end)
end

-- kit = { element, texture, particle gravity }
local KITS = {
	palm = { tex = V.glow, grav = 6, el = function(p, s, a, b) Element.orb(p, s * 0.7, a, b, V.gleam) end },
	leaf = { tex = V.leaf, grav = -4, el = function(p, s, a, b) burst(p, { tex = V.leaf, c1 = a, c2 = b, emit = 0.2, size = 1.4, count = 8, speed = 26, life = 0.8 }) end },
	wave = { tex = V.glow, grav = -30, el = function(p, s, a, b) Element.orb(p, s * 0.8, a, b, V.glow) burst(p, { tex = V.glow, c1 = a, c2 = b, size = 1.6, count = 8, speed = 30, life = 0.6, gravity = -60, spread = 50 }) end },
	abyss = { tex = V.smoke, grav = -8, el = function(p, s, a, b) Element.orb(p, s * 1.05, a, Color3.fromRGB(12, 8, 26), V.star, true) end },
	time = { tex = V.star, grav = 2, el = Element.star },
	fire = { tex = V.flame, grav = 18, el = Element.pillar },
	ice = { tex = V.shard, grav = -14, el = function(p, s, a, b) Element.spike(p, s * 1.15, a, b, Enum.Material.Glass) end },
	petal = { tex = V.petal, grav = -4, el = function(p, s, a, b) burst(p, { tex = V.petal, c1 = a, c2 = b, emit = 0.3, size = 1.5, count = 9, speed = 24, life = 0.9 }) end },
	bolt = { tex = V.bolt, grav = 0, el = Element.bolt },
	void = { tex = V.glow, grav = 0, el = function(p, s, a, b) Element.orb(p, s * 1.05, a, Color3.fromRGB(26, 6, 48), V.star, true) end },
	stone = { tex = V.smoke, grav = -20, el = slab },
	sun = { tex = V.star, grav = 14, el = Element.beam },
	moon = { tex = V.gleam, grav = 0, el = Element.star },
	star = { tex = V.star, grav = 2, el = Element.star },
	eclipse = { tex = V.gleam, grav = 4, el = function(p, s, a, b) Element.orb(p, s * 1.05, a, Color3.fromRGB(26, 6, 48), V.rays, true) end },
	blood = { tex = V.shard, grav = 0, el = function(p, s, a, b) Element.pillar(p, s * 0.8, a, b, V.shard) end },
}

-- Shared with the ultimates
Fx.Lay = lay
-- is there anything to stand on under this place?
function Fx.Grounded(pos)
	return floorHit(pos, 8, 22) ~= nil
end
Fx.Part, Fx.Free, Fx.Low, Fx.Ground, Fx.Element, Fx.Kits, Fx.Out = getPart, freePart, low, ground, Element, KITS, outCubic

-- One swing, from the back to the front: a dark edge so it reads on bright ground, a wide halo in the guardian's second
-- colour, a sheet leaning a little out of the plane (the cut has a body), the blade itself, white-hot, and its edge.
local function sweep(cf, tex, def, from, to, life, o)
	local hue = vivid(def.c1, def.c2)
	local slow = math.max(life, 0.3)
	local function layer(color, k, len, bright, alpha, lift, hot, lean, under)
		Fx.Flat(cf * CFrame.new(0, lift, 0) * CFrame.Angles(0, 0, lean or 0), tex, color, from * k, to * k, slow * len, { spin = o.spin, travel = o.travel, hold = o.hold or 0.2, bright = bright, alpha = alpha, under = under, hot = hot, res = to > 14 and 512 or 256 })
	end
	if not low() then
		layer(INK, 1.08, 1.3, 1, 0.35 + math.clamp((to - 30) / 60, 0, 0.45), -0.14)
		layer(def.c2:Lerp(hue, 0.4), 1.1, 1.35, 2, 0.35, -0.06, nil, 0.1)
		layer(hue, 0.86, 1.15, 2.2, 0.15, 0.1, 0.4, -0.12)
	end
	layer(hue, 1, 1.05, 2.8, 0, 0, 0.9)
	layer(def.c1:Lerp(WHITE, 0.65), 0.97, 0.7, 3, 0.1, 0.12, 1)
end

Fx.Sweep = sweep

-- What an element does to the place it strikes: the film that carries the mass of the blow.
local BODY = {
	fire = F.boom, sun = F.boom, palm = F.boom, stone = F.boom, sand = F.boom, blood = F.boom, spire = F.boom, body = F.boom, light = F.boom, star = F.boom,
	wave = F.splash, water = F.splash, ice = F.crystal, prism = F.crystal, bolt = F.arcs, lightning = F.arcs, void = F.implode, moon = F.implode, soul = F.implode, eclipse = F.implode,
	petal = F.petals, leaf = F.petals, wind = F.petals, steel = F.star, time = F.star, abyss = F.inkburst,
}
-- pos: its middle; r: its reach. o: life, alpha, bright, z
function Fx.Body(pos, r, style, c1, c2, o)
	o = o or {}
	local film = BODY[style] or F.boom
	local hue = vivid(c1, c2)
	local k, life, turn = 2.5, 0.55, rng:NextNumber(-25, 25)
	if film == F.splash then
		-- it stands on the ground
		k, life, turn = 2.7, 0.75, 0
		pos += UP * r * 0.75
	elseif film == F.arcs then
		k, life, turn = 3, 0.42, rng:NextNumber(0, 360)
	elseif film == F.crystal then
		k, life = 2.6, 0.8
	elseif film == F.implode then
		k, life = 3, 0.6
	elseif film == F.inkburst then
		k, life, turn = 2.9, 0.5, rng:NextNumber(0, 360)
	elseif film == F.petals then
		k, life, turn = 3.2, 0.9, rng:NextNumber(0, 360)
	end
	life = o.life or life
	-- well in front of what it hits and a little up: the ground must not cut it
	local z = o.z or math.min(r * 0.55, 9)
	if film ~= F.splash then
		pos += UP * r * 0.3
	end
	sprite(pos, film, hue, r * k * 0.72, r * k, life, { hot = 0.65, bright = o.bright or 2.4, rot = turn, z = z, alpha = o.alpha })
	if not low() and not o.single then
		-- behind it the same light, wide and soft; in front the white of its heart, gone first
		sprite(pos, V.glow, hue, r * k * 0.9, r * k * 1.5, life * 0.55, { bright = 1.8, alpha = 0.35, hold = 0.1, z = -0.6 })
		if film ~= F.implode and film ~= F.inkburst then
			sprite(pos, film, c1:Lerp(WHITE, 0.45), r * k * 0.5, r * k * 0.62, life * 0.45, { bright = 2.4, rot = turn + 40, z = z + 0.5, alpha = 0.12 })
		end
	end
end

-- brief: one of many foes struck at once; its film alone is enough
-- away: the way the blow went (level), so that what it knocks loose flies on with it
function Fx.Hit(pos, def, crit, radius, brief, away)
	local kit = KITS[def.fx] or KITS.palm
	local hue = vivid(def.c1, def.c2)
	if brief then
		Fx.Body(pos, crit and 4 or 2.8, def.fx, def.c1, def.c2, { single = true, life = 0.32 })
		return
	end
	burst(pos, { tex = V.glow, c1 = INK, emit = 0, bright = 1, size = crit and 9 or 6, grow = 1.2, endSize = crit and 10 or 6.5, count = 1, speed = 0, life = 0.2, alpha = 0.62, gravity = 0, z = -1.5 })
	-- the frame of the blow: a star of ink and light
	sprite(pos, F.star, def.fx == "abyss" and hue or def.c1:Lerp(WHITE, 0.55), crit and 9 or 6, crit and 15 or 9.5, 0.26, { rot = rng:NextNumber(-30, 30), bright = 3, z = 1.6 })
	Fx.Body(pos, crit and 5.2 or 3.3, def.fx, def.c1, def.c2, { life = crit and 0.46 or 0.36 })
	burst(pos, { tex = V.streak, c1 = def.c1:Lerp(WHITE, 0.5), c2 = hue, size = crit and 4.2 or 3, count = crit and 14 or 8, speed = crit and 160 or 118, life = 0.28, gravity = 0, drag = 12, z = 1 }) -- shot out, then stopped dead
	Fx.Flash(pos + UP, hue, crit and 20 or 13, crit and 0.32 or 0.22) -- and what stands around is lit by it
	burst(pos, { tex = kit.tex, c1 = def.c1, c2 = def.c2, size = 1.3, count = 5, speed = 26, life = 0.5, gravity = kit.grav or -10 })
	-- the way of the blow: most of the light is thrown on behind the one who was struck
	if away and away.Magnitude > 0.1 then
		away = (away.Unit + UP * 0.22).Unit
		burst(pos, { tex = V.streak, c1 = WHITE, c2 = hue, size = crit and 4.6 or 3.4, count = crit and 9 or 5, speed = crit and 190 or 140, life = 0.26, gravity = 0, drag = 11, dir = away, spread = 24, z = 1 })
	end
	-- what is left when the light has gone: a breath of its colour, slowly thinning out
	if not low() then
		Fx.After(0.1, function()
			burst(pos, { tex = V.smoke, c1 = hue:Lerp(WHITE, 0.55), c2 = hue:Lerp(WHITE, 0.25), emit = 0.2, bright = 1.2, size = crit and 2.4 or 1.7, grow = 1.6, endSize = crit and 4.4 or 3, count = crit and 4 or 2, speed = 9, life = 0.85, alpha = 0.62, gravity = 6, drag = 3, z = -0.6, turn = 50 })
		end)
	end
	-- the ground answers: the wave runs out from the feet of whoever was struck, and the dust with it
	if not low() then
		local floor = ground(pos)
		if pos.Y - floor.Y < 9 then
			local r = math.clamp(radius, 2, 6) * (crit and 1.5 or 1)
			Fx.After(0.03, function()
				Fx.Flat(CFrame.new(floor + UP * 0.3), V.ring, hue:Lerp(WHITE, 0.35), r * 1.6, r * 5.6, crit and 0.42 or 0.34, { under = false, hold = 0.25, bright = crit and 2.2 or 1.8, alpha = crit and 0 or 0.1 })
				burst(floor + UP * 0.5, { tex = V.smoke, c1 = Color3.fromRGB(214, 206, 198), c2 = Color3.fromRGB(150, 142, 140), emit = 0, bright = 1, size = 1.7, grow = 1.7, endSize = 2.8, count = crit and 7 or 4, speed = r * 10, life = 0.6, alpha = 0.55, gravity = 3, drag = 7, z = -0.4, turn = 40, lit = 0.5 })
			end)
			if crit then
				Fx.Debris(floor + UP * 0.4, Color3.fromRGB(150, 140, 134), Enum.Material.Slate, 4, 0.42) -- chips of the floor itself
			end
		end
	end
	if crit then
		sprite(pos, V.gleam, Color3.fromRGB(255, 226, 120), 8, 22 + radius, 0.16, { bright = 2.8, rot = rng:NextNumber(-20, 20), hold = 0.3, z = 2, wide = 1.4 })
		Fx.Shake(0.45)
	end
end

function Fx.Defeat(pos, color, big)
	local s = big and 2.4 or 1
	Fx.Impact(pos, 5 * s, color:Lerp(WHITE, 0.4), color, { tex = V.star, dust = Color3.fromRGB(236, 230, 226) })
	Fx.Flat(CFrame.new(pos), V.ring, color, 2 * s, 11 * s, 0.4, {})
	Fx.Debris(pos, color, Enum.Material.SmoothPlastic, big and 12 or 5, big and 1.2 or 0.5)
end

-- Vertical light column for level ups, rebirths and unlocks.
function Fx.Column(hrp, c1, c2, big)
	local g = ground(hrp.Position)
	local h, w, life = big and 60 or 26, big and 22 or 13, big and 1.2 or 0.7
	Fx.Shaft(g, h, w, life, vivid(c1, c2), { from = 0.3, hold = 0.3, alpha = 0.25 })
	Fx.Shaft(g, h * 0.8, w * 0.4, life * 0.8, c1:Lerp(WHITE, 0.4), { from = 0.3, hold = 0.25, alpha = 0.2, bright = 2.4, z = -1 })
	Fx.Flat(CFrame.new(g + Vector3.new(0, 0.4, 0)), V.ring, c1, 4, big and 34 or 18, big and 0.9 or 0.55, { under = false })
	Fx.Flat(CFrame.new(g + Vector3.new(0, 0.45, 0)), V.burst, c2, 4, big and 26 or 13, 0.6, { under = false, spin = 80 })
	burst(hrp.Position, { tex = V.star, c1 = c1, c2 = c2, size = 1.3, count = big and 40 or 18, speed = big and 34 or 22, life = 0.9, gravity = 16 })
	burst(g + UP, { tex = V.streak, c1 = WHITE, c2 = c1, size = big and 3 or 2, count = big and 18 or 9, speed = big and 60 or 36, life = 0.6, gravity = 10, drag = 2, spread = 14 })
	Fx.Flash(hrp.Position, c1, big and 44 or 24, 0.6)
end

return Fx
