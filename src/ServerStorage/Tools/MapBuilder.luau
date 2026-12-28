-- ServerStorage.Tools.MapBuilder (ModuleScript)
-- Edit-time world builder. Run once from the command bar: require(...:Clone()).Build()
-- Reads positions from Shared.Config, models from ServerStorage.Kit. Safe to run again.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Format = require(ReplicatedStorage.Shared.Format)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Icons = require(ReplicatedStorage.Shared.Icons)
local V = Icons.Vfx

local B = {}
local Kit = ServerStorage.Kit
local Assets = ReplicatedStorage.Assets
local Terrain = workspace.Terrain
local rgb = Color3.fromRGB
local rng = Random.new(77)
local Map
local M = Config.Map

local IVORY, NAVY, GOLD = rgb(240, 228, 204), rgb(40, 62, 132), rgb(255, 204, 76)
local ZONE_MAT = { bamboo = Enum.Material.Grass, ember = Enum.Material.Basalt, storm = Enum.Material.Sand, moon = Enum.Material.Slate, celestial = Enum.Material.Limestone,
	frost = Enum.Material.Snow, abyss = Enum.Material.Sand, dune = Enum.Material.Sand, fungal = Enum.Material.Grass, iron = Enum.Material.DiamondPlate, blood = Enum.Material.Slate, prism = Enum.Material.Glacier, grave = Enum.Material.Ground, astral = Enum.Material.Marble, void = Enum.Material.Basalt }

local function part(props, parent)
	local p = Instance.new(props.Cylinder and "Part" or (props.Class or "Part"))
	if props.Cylinder then
		p.Shape = Enum.PartType.Cylinder
	end
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Material = Enum.Material.SmoothPlastic
	for k, v in pairs(props) do
		if k ~= "Cylinder" and k ~= "Class" then
			p[k] = v
		end
	end
	p.Parent = parent
	return p
end

-- upright disc: top surface at pos.Y
local function disc(pos, radius, height, color, material, parent, extra)
	local p = part({ Cylinder = true, Size = Vector3.new(height, radius * 2, radius * 2), CFrame = CFrame.new(pos - Vector3.new(0, height / 2, 0)) * CFrame.Angles(0, 0, math.pi / 2), Color = color, Material = material }, parent)
	for k, v in pairs(extra or {}) do
		p[k] = v
	end
	return p
end

-- Paint on the ground: one flat sprite, no geometry worth speaking of. pos.Y is the ground's height.
local function paint(pos, size, tex, color, alpha, turn, parent)
	local image = V[tex] or string.find(tex, "^rbxassetid") and tex
	if not image then
		return
	end
	local p = part({ Name = "Paint", Size = Vector3.new(size, 0.05, size), CFrame = CFrame.new(pos + Vector3.new(0, 0.03, 0)) * CFrame.Angles(0, math.rad(turn or 0), 0), Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false }, parent)
	local d = Instance.new("Decal")
	d.Face, d.Texture, d.Color3, d.Transparency = Enum.NormalId.Top, image, color, alpha
	d.Parent = p
end

local function folder(name, parent)
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = parent
	return f
end

-- Kit pieces and figures are models with their base at the pivot, front -Z; single meshes work too.
local function place(name, cf, parent, scale, collide, src)
	src = src or Kit:FindFirstChild(name)
	if not src then
		warn("[MapBuilder] missing kit piece " .. name)
		return nil
	end
	local c = src:Clone()
	if c:IsA("Model") then
		if scale and scale ~= 1 then
			c:ScaleTo(scale)
		end
		c:PivotTo(cf)
	else
		if scale and scale ~= 1 then
			c.Size *= scale
		end
		c:PivotTo(cf)
	end
	c.Parent = parent
	if collide then
		local bcf, s
		if c:IsA("Model") then
			bcf, s = c:GetBoundingBox()
			s = cf:VectorToObjectSpace(bcf:VectorToWorldSpace(s))
			s = Vector3.new(math.abs(s.X), math.abs(s.Y), math.abs(s.Z))
			bcf = CFrame.new(bcf.Position) * cf.Rotation
		else
			bcf, s = c.CFrame, c.Size
		end
		local col = part({ Name = "Collider", Size = Vector3.new(s.X * collide, s.Y, s.Z * collide), CFrame = bcf, Transparency = 1, CanQuery = false, CastShadow = false }, parent)
		col.CanTouch = false
	end
	return c
end

-- A kit piece pulled to size: wide = width factor, tall = height factor (or a function of the part's name).
local function stretch(name, cf, wide, tall, parent, each)
	local src = Kit:FindFirstChild(name)
	if not src then
		warn("[MapBuilder] missing kit piece " .. name)
		return
	end
	local c = src:Clone()
	local at = c:GetPivot()
	for _, p in ipairs(c:GetChildren()) do
		if p:IsA("MeshPart") then
			local k = type(tall) == "function" and tall(p.Name) or tall
			local w = type(wide) == "table" and wide or { wide, wide }
			local rel = at:ToObjectSpace(p.CFrame)
			p.Size *= Vector3.new(w[1], k, w[2])
			p.CFrame = cf * CFrame.new(rel.Position * Vector3.new(w[1], k, w[2]))
			p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
			if each then
				each(p)
			end
			p.Parent = parent
		end
	end
	c:Destroy()
end

-- a light needs a part to sit in
local function lamplight(piece, color, range, brightness)
	if piece then
		local host = piece:IsA("Model") and piece.PrimaryPart or piece
		local a = Instance.new("Attachment")
		a.Position = Vector3.new(0, 7, 0)
		a.Parent = host
		local l = Instance.new("PointLight")
		l.Color, l.Range, l.Brightness = color, range, brightness
		l.Parent = a
	end
end

local function facing(pos, target)
	return CFrame.lookAt(pos, Vector3.new(target.X, pos.Y, target.Z))
end

local function polar(deg, r, y)
	local a = math.rad(deg)
	return Vector3.new(math.cos(a) * r, y or 0, math.sin(a) * r)
end

local function label(parent, name, size, offset, lines, maxDist)
	local g = Instance.new("BillboardGui")
	g.Name = name
	g.Size = size
	g.StudsOffsetWorldSpace = parent.CFrame:VectorToObjectSpace(offset) -- offsets follow the part's axes
	g.MaxDistance = maxDist or 140
	g.LightInfluence = 0
	g.AlwaysOnTop = false
	local n = #lines
	local total = 0
	for _, l in ipairs(lines) do
		total += l.h
	end
	local y = 0
	for _, l in ipairs(lines) do
		local t = Instance.new("TextLabel")
		t.Name = l.name
		t.BackgroundTransparency = 1
		t.Size = UDim2.new(1, 0, l.h / total, 0)
		t.Position = UDim2.new(0, 0, y / total, 0)
		t.Font = Enum.Font.FredokaOne
		t.TextScaled = true
		t.Text = l.text
		t.TextColor3 = l.color or Color3.new(1, 1, 1)
		local s = Instance.new("UIStroke")
		s.Thickness = 2.5
		s.Color = rgb(28, 22, 48)
		s.Parent = t
		t.Parent = g
		y += l.h
	end
	g.Parent = parent
	return g
end

local function light(parent, color, range, brightness)
	local l = Instance.new("PointLight")
	l.Color = color
	l.Range = range
	l.Brightness = brightness
	l.Parent = parent
end

-- Island built from parts: a tinted ground cap, a band of soil and rock layers that taper to a point, with
-- tilted boulders around the rim. No Terrain, so it saves in any file format and stays light on phones.
local LAND = {
	hub = { rgb(134, 188, 112), rgb(122, 92, 74), rgb(150, 142, 150) },
	bamboo = { rgb(116, 180, 96), rgb(116, 90, 68), rgb(146, 140, 136) },
	ember = { rgb(140, 100, 92), rgb(72, 48, 52), rgb(92, 72, 78) },
	storm = { rgb(222, 208, 170), rgb(150, 132, 112), rgb(118, 130, 154) },
	moon = { rgb(134, 118, 176), rgb(84, 70, 118), rgb(110, 100, 146) },
	celestial = { rgb(248, 232, 196), rgb(214, 184, 122), rgb(226, 216, 204) },
	titan = { rgb(124, 98, 116), rgb(74, 54, 70), rgb(94, 76, 94) },
	frost = { rgb(236, 246, 255), rgb(150, 188, 222), rgb(128, 156, 196) },
	abyss = { rgb(88, 146, 156), rgb(44, 78, 104), rgb(50, 88, 112) },
	dune = { rgb(244, 208, 140), rgb(206, 156, 94), rgb(186, 134, 92) },
	fungal = { rgb(98, 92, 138), rgb(70, 56, 92), rgb(86, 72, 112) },
	iron = { rgb(118, 114, 128), rgb(76, 66, 76), rgb(92, 78, 84) },
	blood = { rgb(98, 74, 94), rgb(62, 36, 54), rgb(78, 52, 70) },
	prism = { rgb(196, 176, 240), rgb(126, 98, 186), rgb(150, 122, 206) },
	grave = { rgb(104, 118, 108), rgb(66, 66, 70), rgb(84, 90, 92) },
	astral = { rgb(178, 188, 240), rgb(84, 92, 160), rgb(110, 118, 184) },
	void = { rgb(74, 58, 108), rgb(36, 24, 62), rgb(54, 38, 86) },
}
-- Meadows: patches of painted grass in the colour of the ground, and flowers (kit pieces meadow and blooms)
local BLOOM = {
	hub = rgb(255, 150, 190), bamboo = rgb(255, 236, 130), ember = rgb(255, 130, 60), storm = rgb(130, 200, 255), moon = rgb(240, 190, 255), celestial = rgb(255, 186, 90),
	frost = rgb(150, 214, 255), abyss = rgb(255, 150, 170), dune = rgb(255, 120, 90), fungal = rgb(130, 255, 214), iron = rgb(255, 170, 80), blood = rgb(255, 70, 100),
	prism = rgb(150, 240, 255), grave = rgb(200, 255, 220), astral = rgb(255, 230, 150), void = rgb(230, 130, 255),
}
local function meadow(pos, land, turn, parent, flowers)
	for _, kind in ipairs({ "meadow", flowers and "blooms" or nil }) do
		local g = place(kind, CFrame.new(pos) * CFrame.Angles(0, turn, 0), parent, 0.85 + turn % 1 * 0.4)
		local p = g and g:FindFirstChildWhichIsA("MeshPart", true)
		if p then -- the bare mesh: there are hundreds
			local h, s, v = (LAND[land] or LAND.hub)[1]:ToHSV()
			p.Color = kind == "blooms" and BLOOM[land] or Color3.fromHSV(h, math.min(1, s * 1.15), math.min(1, v * 1.35 + 0.06))
			p.CastShadow, p.Anchored, p.Name, p.Parent = false, true, kind, parent
			g:Destroy()
		end
	end
end
local function island(center, radius, material, depth, land, into)
	local c = LAND[land] or LAND.hub
	local f = into or Map.Ground
	disc(center, radius - 1.6, 2.4, c[1], material, f, { Name = "Ground" })
	local big = radius > 90
	local rim = math.clamp(radius / 50, 0.8, 1.7)
	stretch(big and "isle3" or rng:NextNumber() < 0.5 and "isle1" or "isle2", CFrame.new(center) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0), radius / 50, function(name)
		return name == "Rock" and depth / 50 or rim
	end, f, function(p)
		p.Color = p.Name == "Grass" and c[1] or p.Name == "Soil" and c[2] or c[3]
		p.Material = p.Name == "Grass" and material or p.Name == "Soil" and Enum.Material.Ground or Enum.Material.Rock
		p.CastShadow = false
	end)
end

-- A run of low wall, thirteen studs to a piece.
local function wall(cf, length, height, color, parent, realm)
	if realm then
		stretch("edge_" .. realm, cf, { length / 13, 1 }, 1, parent, function(p)
			p.Name = "Rim"
			p.CastShadow = false
		end)
	else
		stretch("wallseg", cf, length / 13, height / 3.3, parent, function(p)
			p.Color, p.Material = color, Enum.Material.SmoothPlastic
			p.Name = "Rim"
		end)
	end
	part({ Name = "RimWall", Size = Vector3.new(length, height, 2.2), CFrame = cf * CFrame.new(0, height / 2, 0), Transparency = 1, CanQuery = false, CanTouch = false, CastShadow = false }, parent)
end

-- Invisible ring of walls with gaps towards the given flat directions.
local function ringWall(center, radius, height, gaps, gapWidth, parent)
	local n = math.max(16, math.floor(radius / 3.4))
	for i = 1, n do
		local a = (i - 0.5) / n * math.pi * 2
		local dir = Vector3.new(math.cos(a), 0, math.sin(a))
		local open = false
		for _, g in ipairs(gaps) do
			local dot = dir:Dot(g)
			if dot > 0 and math.abs(dir:Cross(g).Y) * radius < gapWidth / 2 + 3 then
				open = true
			end
		end
		if not open then
			local pos = center + dir * radius + Vector3.new(0, height / 2 - 4, 0)
			part({ Name = "Wall", Size = Vector3.new(2 * math.pi * radius / n + 1.5, height, 2), CFrame = CFrame.lookAt(pos, pos + dir), Transparency = 1, CanQuery = false, CanTouch = false, CastShadow = false }, parent)
		end
	end
end

local function bridge(a, b, width, color, parent, realm)
	local len = (b - a).Magnitude
	local cf = CFrame.lookAt((a + b) / 2, b)
	part({ Name = "Deck", Size = Vector3.new(width, 2, len), CFrame = cf * CFrame.new(0, -0.75, 0), Transparency = 1, CastShadow = false }, parent)
	local n = math.max(1, math.floor(len / 14 + 0.5))
	local step = len / n
	for k = 1, n do
		local mid = cf * CFrame.new(0, 0.05, -len / 2 + (k - 0.5) * step)
		stretch("deckseg", mid, { width / 18, step / 14 }, 1, parent, function(p)
			p.Color, p.Material, p.Name = color, Enum.Material.Wood, "Planks"
		end)
		for side = -1, 1, 2 do
			local at = mid * CFrame.new(side * (width / 2 - 0.6), 0, 0)
			if realm then
				stretch("edge_" .. realm, at * CFrame.Angles(0, side * math.pi / 2, 0), { step / 13, 0.75 }, 0.9, parent, function(p)
					p.Name = "Rail"
					p.CastShadow = false
				end)
			else
				stretch("railseg", at, { 1, step / 14 }, 1, parent, function(p)
					p.Name = "Rail"
				end)
			end
		end
	end
	for side = -1, 1, 2 do
		part({ Name = "Wall", Size = Vector3.new(1, 30, len), CFrame = cf * CFrame.new(side * (width / 2 + 0.6), 14, 0), Transparency = 1, CanQuery = false, CastShadow = false }, parent)
	end
end

local function path(a, b, width, color, parent)
	local len = (b - a).Magnitude
	local cf = CFrame.lookAt((a + b) / 2, b)
	part({ Name = "Path", Size = Vector3.new(width, 1.2, len), CFrame = cf * CFrame.new(0, -0.4, 0), Color = color, Material = Enum.Material.Cobblestone }, parent)
	for _, side in ipairs({ -1, 1 }) do
		part({ Name = "Trim", Size = Vector3.new(1.2, 1.4, len), CFrame = cf * CFrame.new(side * width / 2, -0.35, 0), Color = rgb(150, 160, 186), Material = Enum.Material.Cobblestone }, parent)
	end
end

-- Hub ------------------------------------------------------------------------------------------------
local keepOut = {}
local function reserve(pos, r)
	table.insert(keepOut, { pos, r })
end
local function free(pos, r)
	for _, k in ipairs(keepOut) do
		if (Vector3.new(pos.X, 0, pos.Z) - Vector3.new(k[1].X, 0, k[1].Z)).Magnitude < k[2] + r then
			return false
		end
	end
	return true
end

local function buildHub()
	local hub = folder("Hub", Map)
	local O = Vector3.zero
	local R = M.hubRadius
	local IN, OUT, PLAZA = 139, 161, 84 -- the ring road's edges, and the plaza's
	local function P(deg, r, y)
		return polar(deg, r, y)
	end
	island(O, R, Enum.Material.Grass, 120)
	task.wait()
	local gateDir = Config.StageDir(0)
	local gateDeg = math.deg(math.atan2(gateDir.Z, gateDir.X))
	ringWall(O, R - 7, 44, { gateDir }, 30, hub)
	-- low parapet
	local n = 78
	for i = 1, n do
		local dir = polar(i / n * 360, 1)
		if dir:Dot(gateDir) < 0.9935 then
			local pos = dir * (R - 8)
			wall(CFrame.lookAt(pos, pos + dir), 19.7, 4.2, IVORY, hub)
			if i % 8 == 4 then
				place("banner", CFrame.lookAt(dir * (R - 13), O), hub, 1.15)
			end
		end
	end

	-- Paving. The pieces are laid stones without collision; plain hidden parts under them carry your feet.
	local function floorBox(cf, size)
		part({ Name = "Walk", Size = size, CFrame = cf * CFrame.new(0, -size.Y / 2, 0), Transparency = 1, CastShadow = false, CanTouch = false, CanQuery = false }, hub)
	end
	local function road(kind, wide, long, deg, r0, r1)
		local dir = polar(deg, 1)
		local steps = math.max(1, math.floor((r1 - r0) / long + 0.5))
		local step = (r1 - r0) / steps
		for k = 1, steps do
			local mid = dir * (r0 + (k - 0.5) * step)
			stretch(kind, CFrame.lookAt(mid, mid + dir), { 1, step / long }, 1, hub, function(p)
				p.Name, p.CastShadow = "Path", false
			end)
		end
		local mid = dir * (r0 + r1) / 2 + Vector3.new(0, 0.34, 0)
		floorBox(CFrame.lookAt(mid, mid + dir), Vector3.new(wide, 1, r1 - r0))
		for r = r0, r1, 6 do
			reserve(dir * r, wide / 2 + 1.5)
		end
	end
	local function avenue(deg, r0, r1)
		road("road", 22, 14, deg, r0, r1)
	end
	local function lane(deg, r0, r1)
		road("lane", 12, 10, deg, r0, r1)
	end
	-- a round forecourt; its middle is where you stand to use what is behind it
	local function court(pos, radius, lift, parent)
		local c = place("court", CFrame.new(pos + Vector3.new(0, lift or 0, 0)), parent or hub, radius / 16)
		for _, p in ipairs(c and c:GetDescendants() or {}) do
			if p:IsA("BasePart") then
				p.CastShadow = false
			end
		end
		disc(pos + Vector3.new(0, 0.34 + (lift or 0), 0), radius, 1, IVORY, Enum.Material.SmoothPlastic, hub, { Name = "Walk", Transparency = 1, CastShadow = false, CanTouch = false, CanQuery = false })
		reserve(pos, radius + 1)
	end
	local function lamp(pos, look, color, scale)
		local l = place("lamp", facing(pos, look or O), hub, scale or 1)
		if l then
			lamplight(l, color or rgb(255, 214, 140), 26, 0.9)
		end
		reserve(pos, 3)
	end
	local function pad(pos, radius, color, name, parent)
		return disc(pos + Vector3.new(0, 0.62, 0), radius, 0.3, color, Enum.Material.SmoothPlastic, parent, { Name = name, CanCollide = false, Transparency = 0.25 })
	end

	disc(Vector3.new(0, 0.2, 0), 160.4, 1.4, LAND.hub[1], Enum.Material.Grass, hub, { Name = "Lawn" })
	for k = 0, 23 do
		local cf = CFrame.Angles(0, math.rad(k * 15), 0)
		stretch("roadarc", cf, 1, 1, hub, function(p)
			p.Name, p.CastShadow = "Path", false
		end)
		floorBox(cf * CFrame.new(0, 0.34, -150), Vector3.new(42.6, 1, 22))
	end
	for k = 0, 7 do
		stretch("plazaarc", CFrame.Angles(0, math.rad(k * 45), 0), 1, 1, hub, function(p)
			p.Name, p.CastShadow = "Plaza", false
		end)
	end
	for k = 0, 3 do
		local a = math.rad(k * 90)
		paint(Vector3.new((math.cos(a) + math.sin(a)) * PLAZA / 2, 0.42, (math.sin(a) - math.cos(a)) * PLAZA / 2), PLAZA, "rbxassetid://77157019393400", rgb(255, 255, 255), 0, -k * 90, hub)
	end
	disc(Vector3.new(0, 0.34, 0), PLAZA, 1.4, IVORY, Enum.Material.SmoothPlastic, hub, { Name = "Walk", Transparency = 1, CastShadow = false, CanTouch = false, CanQuery = false })
	for i, r in ipairs({ 33, 28, 23 }) do
		disc(Vector3.new(0, 0.35 + i * 1.1, 0), r, 1.6, i == 2 and NAVY or rgb(220, 208, 184), Enum.Material.Cobblestone, hub, { Name = "Dais" })
	end
	place("monument", CFrame.new(0, 3.4, 0) * CFrame.Angles(0, math.pi, 0), hub, 1, 0.5)
	local glow = part({ Name = "MonumentGlow", Size = Vector3.new(1, 1, 1), CFrame = CFrame.new(0, 30, 0), Transparency = 1, CanCollide = false, CanQuery = false }, hub)
	light(glow, rgb(110, 220, 255), 60, 1.2)
	reserve(O, PLAZA + 3)
	for a = 0, 355, 5 do
		reserve(P(a, 150), 13.5)
	end
	-- four avenues: the islands (north), duels (east), the Hall of Fame (south), the Guardian Shrine (west)
	avenue(gateDeg, PLAZA, IN)
	avenue(gateDeg, OUT, R - 3)
	avenue(0, PLAZA, IN)
	avenue(0, OUT, 192)
	avenue(90, PLAZA, IN)
	avenue(180, PLAZA, IN)
	avenue(180, OUT, 199)
	for _, deg in ipairs({ gateDeg, 0, 90, 180 }) do
		court(P(deg, 150), 15.6, 0.3)
	end
	for i = 0, 7 do
		lamp(P(i * 45 + 22.5, 80, 0.3))
	end
	-- hedges, strings of lanterns and stone lions along the two long avenues
	local function flank(deg, r, side, off, kind, parent, scale)
		local dir = polar(deg, 1)
		local right = Vector3.new(-dir.Z, 0, dir.X)
		local pos = dir * r + right * side * off
		local look = kind == "hedge" and right * side or -right * side
		if kind == "komainu" then
			look = dir * (r > 150 and -1 or 1)
		end
		place(kind, CFrame.lookAt(pos, pos + look), parent, scale, kind == "komainu" and 0.9 or nil)
		reserve(pos, kind == "hedge" and 5.5 or 3)
	end
	local green = folder("Avenue", hub)
	for _, side in ipairs({ -1, 1 }) do
		for _, deg in ipairs({ gateDeg, 90 }) do
			for _, r in ipairs({ 91, 101.5, 118.5, 129 }) do
				flank(deg, r, side, 14.2, "hedge", green)
			end
		end
		for _, r in ipairs({ 178, 188.5, 206, 216.5 }) do
			flank(gateDeg, r, side, 14.2, "hedge", green)
		end
		flank(gateDeg, 168, side, 16.5, "komainu", green)
		flank(180, 168, side, 16.5, "komainu", green)
		flank(0, 168, side, 14.5, "planter", green)
		flank(0, 90, side, 14, "planter", green)
		flank(180, 114, side, 14, "planter", green)
		flank(180, 128, side, 14, "planter", green)
	end
	for _, at in ipairs({ { gateDeg, 110 }, { gateDeg, 197 }, { gateDeg, 226 }, { 90, 110 } }) do
		local pos = P(at[1], at[2])
		place("festoon", facing(pos, O), green, 1.12)
	end
	task.wait()

	-- Signposts where the avenues meet the ring road
	local signs = folder("Signs", hub)
	local function sign(deg, r, off, lines)
		local dir = polar(deg, 1)
		local right = Vector3.new(-dir.Z, 0, dir.X)
		local pos = dir * r + right * off
		local cf = CFrame.lookAt(pos, pos - dir) -- its face to whoever comes from the plaza
		place("signpost", cf, signs, 1)
		reserve(pos, 5)
		for i, l in ipairs(lines) do -- { text, -1 left | 1 right | 0 ahead, colour }, as seen from the plaza
			local b = part({ Name = "Board", Size = Vector3.new(8.6, 1.7, 0.4), CFrame = cf * CFrame.new(-l[2] * 1.4, 8.3 - (i - 1) * 2, -0.75), Color = rgb(96, 62, 44), CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false }, signs)
			for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do
				local g = Instance.new("SurfaceGui")
				g.Face, g.SizingMode, g.PixelsPerStud, g.LightInfluence, g.MaxDistance = face, Enum.SurfaceGuiSizingMode.PixelsPerStud, 36, 0, 110
				g.Parent = b
				local way = face == Enum.NormalId.Front and l[2] or -l[2]
				local t = Instance.new("TextLabel")
				t.Name = "Words"
				t.BackgroundTransparency = 1
				t.Position, t.Size = UDim2.fromScale(0.04, 0.08), UDim2.fromScale(0.92, 0.84)
				t.Font, t.TextScaled = Enum.Font.FredokaOne, true
				t.TextColor3 = l[3] or rgb(255, 240, 210)
				t.Text = way < 0 and "<  " .. l[1] or way > 0 and l[1] .. "  >" or l[1]
				t.Parent = g
			end
		end
	end
	sign(gateDeg, 131, 21, { { "ISLANDS", 0, rgb(255, 226, 120) }, { "WORLD BOSS  FORGE", 1 }, { "GIFTS  EYES  REALMS", -1 } })
	sign(90, 131, 21, { { "HALL OF FAME", 0, rgb(255, 226, 120) }, { "DOJO  AWAKENING", 1 }, { "SUMMONING", -1 } })
	sign(0, 131, 17, { { "DUELS", 0, rgb(255, 226, 120) }, { "SUMMONING", 1 }, { "FORGING PLACE", -1 } })
	sign(180, 131, 21, { { "SHRINE", 0, rgb(255, 226, 120) }, { "REALMS  EYES", 1 }, { "AWAKENING  DOJO", -1 } })
	task.wait()

	-- Training grounds (east): four inside the ring road, four outside, all of them touching it
	local training = folder("Training", Map)
	local spots = { P(-37, 112), P(-16.5, 112), P(16.5, 112), P(37, 112), P(-28, 179.5), P(-13.5, 179.5), P(13.5, 179.5), P(28, 179.5) }
	for i, def in ipairs(Config.Training) do
		local pos = spots[i]
		reserve(pos, 19)
		if i <= 4 then
			local deg = ({ -37, -16.5, 16.5, 37 })[i]
			lane(deg, PLAZA, 96)
			lane(deg, 127, IN)
		end
		local st = Instance.new("Model")
		st.Name = def.id
		st.Parent = training
		disc(pos + Vector3.new(0, 0.9, 0), 16, 1.4, rgb(226, 214, 190), Enum.Material.Cobblestone, st, { Name = "Base" })
		disc(pos + Vector3.new(0, 0.75, 0), 17.2, 1.2, def.c, Enum.Material.SmoothPlastic, st, { Name = "Ring" })
		disc(pos + Vector3.new(0, 0.95, 0), 13.2, 0.3, def.c, Enum.Material.SmoothPlastic, st, { Name = "Glow", Transparency = 0.75, CanCollide = false })
		local out = pos.Unit
		place("train_" .. def.id, CFrame.lookAt(pos + out * 7 + Vector3.new(0, 0.9, 0), pos - out * 20 + Vector3.new(0, 0.9, 0)), st, 1, 0.55)
		local prop = st:FindFirstChild("train_" .. def.id)
		if prop then
			prop.Name = "Prop"
		end
		local zone = part({ Name = "Zone", Size = Vector3.new(32, 14, 32), CFrame = CFrame.new(pos + Vector3.new(0, 5, 0)), Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false }, st)
		for a = 0, 3 do
			local p = pos + polar(a * 90 + 45, 16.4)
			stretch("gempost", CFrame.new(p + Vector3.new(0, 0.3, 0)), 1, 1, st, function(q)
				if q.Name == "Gem" then
					q.Color, q.Material = def.c, Enum.Material.Neon
				end
			end)
		end
		label(zone, "Label", UDim2.fromScale(17, 7), Vector3.new(0, 14, 0), {
			{ name = "Title", text = Format.mult(def.mult):upper() .. " CHI", color = def.c, h = 3 },
			{ name = "Name", text = def.name, h = 1.7 },
			{ name = "Req", text = def.rebirths .. " Rebirths", color = rgb(255, 220, 120), h = 1.7 },
		}, 190)
	end
	task.wait()

	-- Guardian Shrine (west): the first six guardians stand along the plaza, the next six along the ring road
	local shrine = folder("Shrine", Map)
	place("shrine", facing(P(180, 218), O), shrine, 1, 0.8)
	reserve(P(180, 218), 27)
	local inner, outer = { 133.5, 149.3, 165, 195, 210.7, 226.5 }, { 152.4, 162, 171.4, 188.6, 198, 207.6 }
	for i = 1, Config.MainGuardians do
		local def = Config.Guardians[i]
		local first = i <= 6
		local deg = first and inner[i] or outer[i - 6]
		local pos = P(deg, first and 97.5 or 174, 1.1)
		reserve(pos, 14.5)
		local cf = facing(pos, O)
		part({ Name = "Terrace", Size = Vector3.new(25, 1.4, 23), CFrame = cf * CFrame.new(0, -0.7, -1), Color = rgb(212, 200, 178), Material = Enum.Material.Cobblestone }, shrine)
		part({ Name = "TerraceRim", Size = Vector3.new(26.4, 1.1, 24.4), CFrame = cf * CFrame.new(0, -0.75, -1), Color = rgb(120, 132, 172), Material = Enum.Material.Cobblestone }, shrine)
		local rar = Config.Rarities[def.rarity]
		local st = Instance.new("Model")
		st.Name = def.id
		st.Parent = shrine
		place("pedestal", cf * CFrame.new(0, 0, 4), st, 1, 0.8)
		local guardian = Assets.Guardians:FindFirstChild(def.id)
		if guardian then
			local tall = guardian:GetAttribute("Height") or 9
			local c = place(nil, cf * CFrame.new(0, 4.6, 4), st, 8.5 / tall, nil, guardian)
			c.Name = "Display"
		end
		part({ Name = "Pad", Size = Vector3.new(9, 0.5, 7), CFrame = cf * CFrame.new(0, 0.25, -5), Color = rar.color, Material = Enum.Material.SmoothPlastic, CanCollide = false }, st)
		part({ Name = "PadRim", Size = Vector3.new(10.4, 0.36, 8.4), CFrame = cf * CFrame.new(0, 0.18, -5), Color = rar.dark, CanCollide = false }, st)
		local anchor = part({ Name = "Anchor", Size = Vector3.new(1, 1, 1), CFrame = cf * CFrame.new(0, 16, 4), Transparency = 1, CanCollide = false, CanQuery = false, CastShadow = false }, st)
		light(anchor, rar.color, 14, 0.9)
		label(anchor, "Label", UDim2.fromScale(13, 5.4), Vector3.new(0, 1.6, 0), {
			{ name = "Title", text = def.name, color = rar.color, h = 2 },
			{ name = "Mult", text = Format.mult(def.mult) .. " Chi", color = rgb(255, 226, 120), h = 1.5 },
			{ name = "State", text = Format.num(def.cost) .. " Coins", color = rgb(130, 255, 130), h = 1.5 },
		}, 95)
	end
	task.wait()

	-- Whatever has a house stands outside the ring road, behind a round forecourt that opens on the road.
	local function house(kind, deg, r, parent, scale, collide, size, radius)
		local pos = P(deg, r)
		reserve(pos, size)
		court(P(deg, OUT - 0.6 + (radius or 15.6)), radius or 15.6)
		for side = -1, 1, 2 do -- a tub of flowers on either side of the forecourt
			local at = P(deg, OUT + 5)
			local right = Vector3.new(-at.Unit.Z, 0, at.Unit.X)
			local spot = at + right * side * ((radius or 15.6) + 1.5)
			if free(spot, 1) then
				place("planter", CFrame.new(spot), hub, 0.9)
				reserve(spot, 3)
			end
		end
		return place(kind, facing(pos, O), parent, scale, collide)
	end
	local function spot(deg, radius)
		return P(deg, OUT - 0.6 + (radius or 15.6))
	end

	-- Awakening Bell and Technique Dojo (south-west)
	local awakenUp = folder("AwakenArea", Map)
	house("awakenUp", 136, 208, awakenUp, 1, 0.8, 18)
	local fpad = pad(spot(136), 8, rgb(255, 140, 60), "Pad", awakenUp)
	label(fpad, "Label", UDim2.fromScale(18, 5), Vector3.new(0, 26, 0), { { name = "Title", text = "AWAKENING BELL", color = rgb(255, 170, 80), h = 3 }, { name = "Sub", text = "Awaken guardians and yourself", h = 1.4 } }, 220)
	local dojo = folder("Dojo", Map)
	house("dojo", 118, 214, dojo, 1, 0.7, 26)
	local djPad = pad(spot(118), 7.5, rgb(255, 120, 160), "Pad", dojo)
	label(djPad, "Label", UDim2.fromScale(20, 5), Vector3.new(0, 30, 0), { { name = "Title", text = "TECHNIQUE DOJO", color = rgb(255, 150, 180), h = 2.6 }, { name = "Sub", text = "Learn five paths of ninja arts", h = 1.4 } }, 220)
	task.wait()

	-- Summoning square (south-east): the great gate, five scrolls in a row along the road, the fuser across it
	local scrolls = folder("Scrolls", Map)
	reserve(P(52, 222), 20)
	place("summongate", facing(P(52, 222), O), scrolls, 1, 0.3)
	for i, def in ipairs(Config.Scrolls) do
		local deg = 52 + (i - 3) * 7.9
		local pos = P(deg, 190)
		reserve(pos, 12)
		local st = Instance.new("Model")
		st.Name = def.id
		st.Parent = scrolls
		local cf = facing(pos, O)
		disc(pos + Vector3.new(0, 0.8, 0), 11, 1.2, rgb(212, 200, 178), Enum.Material.Cobblestone, st, { Name = "Base" })
		disc(pos + Vector3.new(0, 0.6, 0), 11.8, 1, def.c:Lerp(rgb(70, 60, 90), 0.35), Enum.Material.SmoothPlastic, st, { Name = "Rim" })
		place("scrollstand", cf + Vector3.new(0, 0.8, 0), st, 1, 0.8)
		local scroll = Assets.Scrolls:FindFirstChild(def.id)
		if scroll then
			local c = scroll:Clone()
			c.Name = "Display"
			c:PivotTo(cf + Vector3.new(0, 4.4, 0))
			c.Parent = st
		end
		court(P(deg, 169.6), 9.2)
		local sp = pad(P(deg, 169.6), 5.2, def.c, "Pad", st)
		label(sp, "Label", UDim2.fromScale(13, 5), Vector3.new(0, 16, 0), { { name = "Title", text = def.name, color = def.c, h = 2.4 }, { name = "Cost", text = Format.num(def.cost) .. " Coins", color = rgb(255, 226, 120), h = 1.8 } }, 130)
	end
	place("fuser", CFrame.lookAt(P(56, 108), P(56, 200)), scrolls, 1, 0.8)
	reserve(P(56, 108), 13)
	court(P(56, 128.6), 11)
	local fuPad = pad(P(56, 128.6), 6.5, rgb(255, 214, 90), "FusePad", scrolls)
	label(fuPad, "Label", UDim2.fromScale(15, 4.6), Vector3.new(0, 20, 0), { { name = "Title", text = "SPIRIT FUSER", color = rgb(255, 220, 110), h = 2.4 }, { name = "Sub", text = "3 summons become 1 Gilded", h = 1.4 } }, 150)
	task.wait()

	-- North-west: gifts beside the Eye Shrine, then the way to other realms
	local nw = folder("RewardArea", Map)
	house("chest", -98.4, 199, nw, 1.15, 0.85, 13)
	local cpad = pad(spot(-98.4), 6.5, rgb(255, 120, 120), "GiftPad", nw)
	label(cpad, "Label", UDim2.fromScale(15, 4.4), Vector3.new(0, 14, 0), { { name = "Title", text = "FREE GIFTS", color = rgb(255, 214, 90), h = 2.4 }, { name = "Sub", text = "Every 5, 15 and 60 minutes", h = 1.3 } }, 160)
	local eyes = folder("EyeShrine", Map)
	house("eyeshrine", -112.4, 208, eyes, 1, 0.5, 17)
	local ePad = pad(spot(-112.4), 7, rgb(214, 110, 255), "Pad", eyes)
	label(ePad, "Label", UDim2.fromScale(18, 5), Vector3.new(0, 26, 0), { { name = "Title", text = "EYE SHRINE", color = rgb(230, 150, 255), h = 2.6 }, { name = "Sub", text = "Spend Relics on a Spirit Eye", h = 1.4 } }, 220)
	house("portal", -131, 207, nw, 1, 0.5, 17)
	local realmPad = pad(spot(-131), 7, rgb(90, 210, 255), "RealmPad", nw)
	label(realmPad, "Label", UDim2.fromScale(16, 4.6), Vector3.new(0, 29, 0), { { name = "Title", text = "REALMS", color = rgb(130, 230, 255), h = 2.4 }, { name = "Sub", text = "Travel to unlocked realms", h = 1.3 } }, 200)
	task.wait()

	-- North-east: the World Boss portal and the Forge
	local boss = folder("BossArea", Map)
	house("portal", -64.5, 210, boss, 1.1, 0.5, 19)
	local ppad = pad(spot(-64.5), 7, rgb(200, 110, 255), "PortalPad", boss)
	label(ppad, "Label", UDim2.fromScale(20, 6), Vector3.new(0, 32, 0), { { name = "Title", text = "WORLD BOSS", color = rgb(255, 120, 110), h = 3 }, { name = "Sub", text = "Next fight soon", h = 1.8 } }, 240)
	-- the same smithy the work is done in (ForgeScene.PLACE): a great roof, open in front, with everything a smith needs under it
	local Smithy = ServerStorage:FindFirstChild("Smithy") or ReplicatedStorage:FindFirstChild("Assets") and ReplicatedStorage.Assets:FindFirstChild("Smithy")
	if Smithy and Smithy:FindFirstChild("f_hall") then
		local mid, k = P(-46, 214), 1.05
		reserve(mid, 24)
		court(P(-46, OUT - 0.6 + 15.6), 15.6)
		local home = facing(mid + Vector3.new(0, 0.3, 0), O)
		for name, at in pairs({
			f_hall = { 0, 0, 0, 0 }, f_furnace = { 0, 0.6, 9.6, 0 }, f_crucible = { -7.4, 0.6, 3, -28 }, f_moulds = { -6.6, 0.6, -4.2, 14 },
			f_anvil = { 0.6, 0.6, -1.6, -12 }, f_quench = { 8, 0.6, -5, -20 }, f_brew = { 9.4, 0.6, 3.2, -42 }, f_rack = { -11.6, 0.6, 7.6, 38 },
		}) do
			local piece = place(name, home * CFrame.new(at[1] * k, at[2] * k, at[3] * k) * CFrame.Angles(0, math.rad(at[4]), 0), boss, k, name ~= "f_hall" and 0.8 or nil, Smithy:FindFirstChild(name))
			for _, p in ipairs(piece and name ~= "f_hall" and piece:GetDescendants() or {}) do
				if p:IsA("BasePart") then
					p.CastShadow = false -- the roof shades them anyway: nothing to draw twice
				end
			end
		end
		disc(mid + Vector3.new(0, 0.42, 0), 19.2 * k, 0.5, rgb(58, 50, 62), Enum.Material.Slate, boss, { Name = "Bed", CanCollide = false }) -- no grass between the slabs
		for turn = 0, 45, 45 do -- the round floor, to walk on
			floorBox(home * CFrame.new(0, 0.62 * k, 0) * CFrame.Angles(0, math.rad(turn), 0), Vector3.new(27.4 * k, 1.2, 27.4 * k))
		end
		local fire = part({ Name = "ForgeFire", Size = Vector3.one, CFrame = home * CFrame.new(0, 6, 3), Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false }, boss)
		local glow = Instance.new("PointLight")
		glow.Color, glow.Range, glow.Brightness, glow.Shadows, glow.Parent = rgb(255, 140, 60), 30, 1.6, false, fire
	else
		house("relicshop", -46, 207, boss, 1.1, 0.8, 19)
	end
	local rpad = pad(spot(-46), 7, rgb(255, 176, 90), "RelicPad", boss)
	label(rpad, "Label", UDim2.fromScale(16, 4.6), Vector3.new(0, 30, 0), { { name = "Title", text = "FORGING PLACE", color = rgb(255, 176, 90), h = 2.4 }, { name = "Sub", text = "Weapons, crowns and the Workshop", h = 1.3 } }, 180)

	-- The Spirit Gate (draws for guardians, beasts and summons): moonlight on the plaza, in sight from where you arrive
	local sg = folder("SpiritGate", Map)
	place("summongate", facing(P(-59, 121), O), sg, 0.76, 0.5)
	reserve(P(-59, 121), 15)
	court(P(-59, 99), 15)
	local spad = pad(P(-59, 99), 6.8, rgb(168, 140, 255), "Pad", sg)
	label(spad, "Label", UDim2.fromScale(18, 5.4), Vector3.new(0, 24, 0), { { name = "Title", text = "SPIRIT GATE", color = rgb(200, 176, 255), h = 2.6 }, { name = "Sub", text = "Guardians, beasts and summons", h = 1.5 } }, 220)

	-- The Quiet Garden: whoever sits down here trains without lifting a hand, and finds Moon Pearls now and then
	local garden = folder("Garden", Map)
	local gp = P(-107, 112)
	reserve(gp, 21)
	lane(-107, PLAZA, 95)
	lane(-107, 129, IN)
	disc(gp + Vector3.new(0, 0.5, 0), 19, 1, rgb(150, 142, 170), Enum.Material.Cobblestone, garden, { Name = "Rim" })
	disc(gp + Vector3.new(0, 0.62, 0), 17.4, 1, rgb(226, 220, 206), Enum.Material.Sand, garden, { Name = "Floor" })
	paint(gp + Vector3.new(0, 0.68, 0), 33, "ripple", rgb(170, 150, 130), 0.45, 0, garden)
	paint(gp + Vector3.new(0, 0.7, 0), 13, "seal", rgb(200, 150, 255), 0.25, 0, garden)
	for k, off in ipairs({ -118, -72, 72, 118 }) do -- trees on both sides, the way through stays open
		local at = gp + polar(-107 + off, 16.3)
		place(k % 2 == 0 and "tree_sakura" or "tree_moon", CFrame.new(at + Vector3.new(0, 0.5, 0)) * CFrame.Angles(0, k * 1.3, 0), garden, k % 2 == 0 and 0.95 or 0.8, 0.18)
	end
	for side = -1, 1, 2 do
		local at = gp + polar(-107 + side * 40, 16)
		local l = place("lamp", facing(at + Vector3.new(0, 0.5, 0), gp), garden, 0.8)
		if l then
			lamplight(l, rgb(214, 180, 255), 24, 1)
		end
		place("rocks", CFrame.new(gp + polar(-107 + side * 95, 14.5) + Vector3.new(0, 0.4, 0)), garden, 0.6)
	end
	local gz = part({ Name = "Zone", Size = Vector3.new(35, 14, 35), CFrame = CFrame.new(gp + Vector3.new(0, 5, 0)), Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false }, garden)
	label(gz, "Label", UDim2.fromScale(22, 6), Vector3.new(0, 15, 0), { { name = "Title", text = "QUIET GARDEN", color = rgb(220, 190, 255), h = 2.8 }, { name = "Sub", text = "Rest here: you train by yourself", h = 1.5 }, { name = "Seal", text = "+12 Moon Pearls every 30 minutes", color = rgb(255, 226, 130), h = 1.4 } }, 220)
	task.wait()

	-- The Party Camp (south-west lawn): a fire, a hall with benches, and the pad that opens your party
	local camp = folder("PartyCamp", Map)
	local fire = P(104.5, 113)
	reserve(fire, 13)
	place("campfire", facing(fire, O), camp, 1, 0.3)
	local host = part({ Name = "FireLight", Size = Vector3.new(1, 1, 1), CFrame = CFrame.new(fire + Vector3.new(0, 4, 0)), Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false }, camp)
	light(host, rgb(255, 160, 80), 30, 1.3)
	place("pavilion", facing(P(120, 118), fire), camp, 0.92)
	reserve(P(120, 118), 15)
	part({ Name = "Walk", Size = Vector3.new(15.6, 1.2, 15.6), CFrame = facing(P(120, 118), fire) + Vector3.new(0, 0.6, 0), Transparency = 1, CanTouch = false, CanQuery = false, CastShadow = false }, camp)
	court(P(111.5, 94.5), 10.6)
	local mpad = pad(P(111.5, 94.5), 6.5, rgb(120, 230, 150), "Pad", camp)
	label(mpad, "Label", UDim2.fromScale(17, 5), Vector3.new(0, 15, 0), { { name = "Title", text = "PARTY CAMP", color = rgb(140, 255, 170), h = 2.6 }, { name = "Sub", text = "Play together, up to three", h = 1.4 } }, 200)

	-- The Wishing Tree (south-east lawn): an old cherry tree full of lanterns and paper wishes, a bench round its foot
	local wish = P(73.5, 111.5)
	reserve(wish, 21)
	lane(73.5, PLAZA, 95.5)
	lane(73.5, 127.5, IN)
	court(wish, 16.4)
	place("wishtree", facing(wish + Vector3.new(0, 0.2, 0), O), camp, 1.18, 0.16)
	paint(wish + Vector3.new(0, 0.62, 0), 30, "petal", rgb(255, 190, 214), 0.5, 20, camp)
	local under = part({ Name = "WishLight", Size = Vector3.new(1, 1, 1), CFrame = CFrame.new(wish + Vector3.new(0, 9, 0)), Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false }, camp)
	light(under, rgb(255, 196, 150), 34, 1.1)
	for k, off in ipairs({ 55, 90, 125, 235, 270, 305 }) do
		local at = wish + polar(73.5 + off, 18.4)
		if k % 3 == 2 then
			place("tree_sakura", CFrame.new(at - Vector3.new(0, 0.2, 0)) * CFrame.Angles(0, k, 0), camp, 0.8, 0.18)
		else
			place("flowers", CFrame.new(at - Vector3.new(0, 0.2, 0)) * CFrame.Angles(0, k * 1.7, 0), camp, 1.2)
		end
	end
	task.wait()

	-- Duel court (end of the east avenue): two giant blades crossed before a gate
	local arena = folder("DuelCourt", Map)
	reserve(P(0, 226), 19)
	place("duelgate", facing(P(0, 226), O), arena, 0.94, 0.62)
	local ring = P(0, 203, 0)
	reserve(ring, 14)
	disc(ring + Vector3.new(0, 0.5, 0), 12, 1, rgb(74, 66, 104), Enum.Material.Cobblestone, arena, { Name = "Rim" })
	disc(ring + Vector3.new(0, 0.62, 0), 10.4, 1, rgb(208, 196, 174), Enum.Material.Cobblestone, arena, { Name = "Floor" })
	local dpad = disc(ring + Vector3.new(0, 0.72, 0), 6.6, 0.4, rgb(255, 104, 92), Enum.Material.Neon, arena, { Name = "Pad", Transparency = 0.45, CanCollide = false })
	label(dpad, "Label", UDim2.fromScale(20, 7.4), Vector3.new(0, 11, 0), {
		{ name = "Title", text = "DUEL", color = rgb(255, 206, 84), h = 3 },
		{ name = "Sub", text = "One against one", h = 1.6 },
	}, 230)
	for side = -1, 1, 2 do
		local p = place("duelpost", facing(P(side * 4.4, 212, 0.2), O), arena, 0.8, 0.5)
		lamplight(p, rgb(255, 170, 110), 26, 0.9)
	end
	task.wait()

	-- The Hall of Fame (south): six boards in a wide arc of their own, the champions' cup before them
	local boards = folder("Boards", Map)
	court(P(90, 185), 24.6)
	place("cup", facing(P(90, 190, 0.3), O), boards, 1, 0.8)
	reserve(P(90, 226), 24)
	for _, deg in ipairs({ 77, 83, 97, 103 }) do -- nothing grows between the boards and whoever reads them
		reserve(P(deg, 205), 12)
	end
	for i, name in ipairs({ "Chi", "Coins", "Rebirths", "Duels", "Islands", "Playtime" }) do
		local pos = P(90 + (i - 3.5) * 5.75, 226)
		reserve(pos, 13)
		local cf = facing(pos, O)
		place("board", cf, boards, 1)
		local p = part({ Name = name, Size = Vector3.new(11.6, 13.6, 0.4), CFrame = cf * CFrame.new(0, 10.2, -1.2), Color = rgb(22, 28, 60) }, boards)
		local g = Instance.new("SurfaceGui")
		g.Name = "Gui"
		g.Face = Enum.NormalId.Front
		g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		g.PixelsPerStud = 40
		g.LightInfluence = 0
		g.Parent = p
		local t = Instance.new("TextLabel")
		t.Size = UDim2.new(1, 0, 0, 74)
		t.BackgroundTransparency = 1
		t.Font = Enum.Font.FredokaOne
		t.TextSize = 52
		t.Text = (name == "Coins" and "COINS EARNED" or name == "Islands" and "FURTHEST ISLAND" or name:upper())
		t.TextColor3 = rgb(255, 214, 90)
		t.Parent = g
		local list = Instance.new("Frame")
		list.Name = "List"
		list.BackgroundTransparency = 1
		list.Position = UDim2.fromOffset(14, 80)
		list.Size = UDim2.new(1, -28, 1, -90)
		list.Parent = g
		for r = 1, 10 do
			local row = Instance.new("Frame")
			row.Name = "Row" .. r
			row.Size = UDim2.new(1, 0, 0.094, 0)
			row.Position = UDim2.fromScale(0, (r - 1) * 0.1)
			row.BackgroundColor3 = r % 2 == 0 and rgb(40, 52, 104) or rgb(32, 40, 84)
			row.BorderSizePixel = 0
			row.Visible = r == 1
			row.Parent = list
			local function txt(nm, text, x, w, align, color)
				local l = Instance.new("TextLabel")
				l.Name = nm
				l.BackgroundTransparency = 1
				l.Position = UDim2.fromScale(x, 0.1)
				l.Size = UDim2.fromScale(w, 0.8)
				l.Font = Enum.Font.GothamBold
				l.TextScaled = true
				l.TextXAlignment = align
				l.TextColor3 = color
				l.Text = text
				l.Parent = row
			end
			txt("Rank", "#" .. r, 0.02, 0.12, Enum.TextXAlignment.Left, r <= 3 and rgb(255, 214, 90) or rgb(190, 200, 230))
			txt("Who", "Loading", 0.16, 0.5, Enum.TextXAlignment.Left, Color3.new(1, 1, 1))
			txt("Value", "", 0.66, 0.31, Enum.TextXAlignment.Right, rgb(140, 240, 160))
		end
	end

	-- spawn
	local sp = workspace:FindFirstChildOfClass("SpawnLocation") or Instance.new("SpawnLocation")
	sp.Name = "HubSpawn"
	sp.Anchored = true
	sp.Size = Vector3.new(14, 0.6, 14)
	sp.CFrame = CFrame.lookAt(Vector3.new(0, 0.5, 72), Vector3.new(0, 0.5, 0))
	sp.Transparency = 1
	sp.CanCollide = false
	sp.Neutral = true
	sp.Duration = 0
	for _, c in ipairs(sp:GetChildren()) do
		c:Destroy()
	end
	sp.Parent = Map
	disc(Vector3.new(0, 0.6, 72), 8, 0.4, rgb(90, 170, 255), Enum.Material.SmoothPlastic, hub, { Name = "SpawnGlow", Transparency = 0.6, CanCollide = false })

	-- lamps along the ring road, wherever nothing else opens on it
	for a = 4, 356, 8 do
		local pos = P(a, a // 8 % 2 == 0 and 136 or 164.5)
		if free(pos, 2) then
			lamp(pos)
			reserve(pos, 17)
		end
	end
	-- scenery: trees fill the lawns and the gaps between the houses, in small groves rather than one by one
	local deco = folder("Scenery", Map)
	local placed, tries = 0, 0
	while placed < 84 and tries < 2600 do
		tries += 1
		local pos = polar(rng:NextNumber(0, 360), rng:NextNumber() < 0.3 and rng:NextNumber(92, 134) or rng:NextNumber(168, R - 17))
		local kind = ({ "tree_sakura", "flowers", "tree_bamboo", "rocks", "tree_sakura", "tree_moon", "flowers" })[placed % 7 + 1]
		local tree = kind:find("tree") ~= nil
		local need = tree and 6.5 or 3
		if free(pos, need) then
			reserve(pos, need - 1)
			local size = rng:NextNumber(0.85, 1.35)
			place(kind, CFrame.new(pos - Vector3.new(0, 0.2, 0)) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0), deco, size, tree and 0.18 or nil)
			placed += 1
			for k = 1, tree and 2 or 0 do -- what grows at its foot
				local by = pos + polar(rng:NextNumber(0, 360), rng:NextNumber(5, 7.5))
				if free(by, 1.5) then
					place(k == 1 and "flowers" or "rocks", CFrame.new(by - Vector3.new(0, 0.2, 0)) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0), deco, k == 1 and 1 or 0.5)
				end
			end
		end
	end
	for x = -R, R, 10 do -- the lawns grow over
		for z = -R, R, 10 do
			local pos = Vector3.new(x + rng:NextNumber(-3, 3), 0.2, z + rng:NextNumber(-3, 3))
			local d = pos.Magnitude
			if d < R - 14 and d > PLAZA + 6 and math.abs(d - 150) > 17 and free(pos, 2.5) then
				meadow(pos, "hub", rng:NextNumber(0, 6.28), deco, placed % 3 == 0)
				placed += 1
			end
		end
	end
end

-- centre mark, its colour, how faint, inner colour, worn patches and theirs
local FLOOR = {
	bamboo = { "windstar", rgb(110, 150, 110), 0.5, rgb(255, 236, 170), "leaf", rgb(70, 120, 70) },
	ember = { "flame", rgb(255, 120, 50), 0.35, rgb(255, 200, 110), "fissure", rgb(255, 110, 40) },
	storm = { "vortex", rgb(90, 130, 200), 0.45, rgb(220, 240, 255), "ripple", rgb(110, 160, 220) },
	moon = { "crescent", rgb(214, 190, 255), 0.4, rgb(255, 236, 180), "brush", rgb(80, 60, 140) },
	celestial = { "rays", rgb(255, 206, 110), 0.4, rgb(255, 255, 240), "petal", rgb(236, 180, 110) },
	frost = { "windstar", rgb(120, 196, 255), 0.35, rgb(236, 250, 255), "crack", rgb(130, 190, 236) },
	abyss = { "ripple", rgb(70, 226, 220), 0.35, rgb(200, 255, 246), "vortex", rgb(50, 150, 180) },
	dune = { "rays", rgb(226, 150, 50), 0.4, rgb(255, 236, 160), "ripple", rgb(206, 150, 90) },
	fungal = { "seal", rgb(130, 255, 200), 0.35, rgb(214, 170, 255), "petal", rgb(150, 100, 210) },
	iron = { "ring", rgb(255, 150, 70), 0.3, rgb(255, 220, 150), "fissure", rgb(255, 130, 60) },
	blood = { "crescent", rgb(255, 70, 90), 0.3, rgb(255, 170, 170), "claw", rgb(190, 30, 60) },
	prism = { "gleam", rgb(236, 140, 255), 0.3, rgb(170, 246, 255), "shard", rgb(170, 130, 255) },
	grave = { "seal", rgb(110, 246, 180), 0.35, rgb(214, 255, 236), "crack", rgb(70, 160, 120) },
	astral = { "star", rgb(150, 176, 255), 0.3, rgb(255, 244, 190), "gleam", rgb(180, 196, 255) },
	void = { "vortex", rgb(196, 90, 255), 0.25, rgb(255, 200, 255), "fissure", rgb(170, 60, 255) },
}
-- Stage islands -----------------------------------------------------------------------------------------
local function buildStage(i)
	local stage = Config.Stages[i]
	local zone = Config.Zones[stage.zone]
	local c = Config.StageCenter(i)
	local R = M.islandRadius
	local dirIn, dirOut = Config.StageDir(i - 1), Config.StageDir(i)
	local f = folder("Stage" .. i, Map.Stages)
	f:SetAttribute("Index", i)
	island(c, R + 3, ZONE_MAT[zone.id], 62, zone.id, f)
	local last = i == #Config.Stages
	local act = (i - 1) % 3 + 1 -- three islands to a realm: its outskirts, its heart, the seat of its lord
	ringWall(c, R - 1, 40, last and { -dirIn } or { -dirIn, dirOut }, 20, f)
	-- rim stones
	for n = 1, 26 do
		local d = polar(n / 26 * 360, 1)
		if d:Dot(-dirIn) < 0.96 and (last or d:Dot(dirOut) < 0.96) then
			local p = c + d * (R - 0.5) - Vector3.new(0, 0.2, 0)
			wall(CFrame.lookAt(p, p + d), 2 * math.pi * R / 26 + 0.6, 2.9, zone.path, f, zone.id)
		end
	end
	-- arena floor ring and path
	disc(c + Vector3.new(0, 0.3, 0), 30, 1, zone.path, Enum.Material.Cobblestone, f, { Name = "Arena" })
	disc(c + Vector3.new(0, 0.26, 0), 32, 1, zone.c, Enum.Material.SmoothPlastic, f, { Name = "ArenaRim" })
	-- the realm's own mark, painted into the stone
	local art = FLOOR[zone.id]
	local face = math.deg(math.atan2(-dirOut.X, -dirOut.Z))
	local floor = Icons.Floors and Icons.Floors[zone.id]
	if floor then -- laid stone by stone, another picture in every realm; it covers the arena to its rim
		paint(c + Vector3.new(0, 0.32, 0), 64, floor, rgb(255, 255, 255), 0, face, f)
	else
		paint(c + Vector3.new(0, 0.32, 0), 58, "ring", art[2], 0.45, 0, f)
		paint(c + Vector3.new(0, 0.34, 0), 40, art[1], art[2], art[3], face, f)
		paint(c + Vector3.new(0, 0.36, 0), 21, "seal", art[4], 0.35, face + 22, f)
	end
	if stage.boss then -- where a lord waits, the stone itself glows
		paint(c + Vector3.new(0, 0.36, 0), 74, "ring", art[2], 0.3, 0, f)
	end
	for k = 0, 2 do
		-- worn patches where fights left their mark
		local p = c + polar(k * 120 + i * 37, 40 + (k * 5 + i) % 7)
		paint(p, 20 + (k * 3 + i) % 5 * 2, art[5], art[6], 0.6, k * 77 + i * 31, f)
	end
	path(c - dirIn * (R + 1) + Vector3.new(0, 0.25, 0), c - dirIn * 29 + Vector3.new(0, 0.25, 0), 16, zone.path, f)
	if not last then
		path(c + dirOut * 29 + Vector3.new(0, 0.25, 0), c + dirOut * (R + 1) + Vector3.new(0, 0.25, 0), 16, zone.path, f)
	end
	-- bridge in
	local from = i == 1 and (dirIn * (M.hubRadius - 4)) or (Config.StageCenter(i - 1) + dirIn * (R - 1))
	bridge(from, c - dirIn * (R - 1), 18, zone.path, f, zone.id)
	-- gate and veil at the entrance
	local gpos = c - dirIn * (R + 5)
	local gy = Vector3.new(0, 0.2, 0)
	place("gate_" .. zone.id, CFrame.lookAt(gpos + gy, gpos + gy - dirIn), f, act == 1 and 1.12 or act == 3 and 1.2 or 0.98)
	local veil = part({ Name = "Veil", Size = Vector3.new(17, 19, 0.5), CFrame = CFrame.lookAt(gpos + Vector3.new(0, 9.8, 0), gpos + Vector3.new(0, 9.8, 0) - dirIn), Color = zone.c, Material = Enum.Material.ForceField, Transparency = 0.1, CanCollide = false, CanQuery = false, CastShadow = false }, f)
	for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do
		local g = Instance.new("SurfaceGui")
		g.Name = "Sign" .. face.Name
		g.Face = face
		g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		g.PixelsPerStud = 30
		g.LightInfluence = 0
		g.MaxDistance = 260
		g.Parent = veil
		local bg = Instance.new("Frame")
		bg.Size = UDim2.fromScale(1, 1)
		bg.BackgroundColor3 = zone.c
		bg.BackgroundTransparency = 0.55
		bg.BorderSizePixel = 0
		bg.Name = "Tint"
		bg.Parent = g
		local function t(name, text, y, h, color)
			local l = Instance.new("TextLabel")
			l.Name = name
			l.BackgroundTransparency = 1
			l.Position = UDim2.fromScale(0.04, y)
			l.Size = UDim2.fromScale(0.92, h)
			l.Font = Enum.Font.FredokaOne
			l.TextScaled = true
			l.Text = text
			l.TextColor3 = color
			local s = Instance.new("UIStroke")
			s.Thickness = 4
			s.Color = rgb(28, 22, 48)
			s.Parent = l
			l.Parent = g
		end
		t("Zone", zone.name, 0.16, 0.09, rgb(255, 255, 255))
		t("Stage", stage.boss and ("ISLAND " .. i .. " - BOSS") or ("ISLAND " .. i), 0.27, 0.15, rgb(255, 236, 140))
		t("Rec", "Recommended Chi " .. Format.num(Formulas.advised(1, i)), 0.45, 0.1, rgb(180, 250, 255))
	end
	-- claim pad
	local pad = Config.StagePad(i)
	disc(pad + Vector3.new(0, 0.9, 0), 7.5, 1.2, rgb(120, 84, 20), Enum.Material.SmoothPlastic, f, { Name = "PadRim", CanCollide = false })
	local pd = disc(pad + Vector3.new(0, 1.1, 0), 6.6, 1, rgb(255, 208, 60), Enum.Material.SmoothPlastic, f, { Name = "Pad", CanCollide = false, Transparency = 0.6 })
	label(pd, "Label", UDim2.fromScale(12, 5), Vector3.new(0, 7, 0), { { name = "Title", text = "CLAIM", color = rgb(255, 255, 255), h = 1.6 }, { name = "Coins", text = "+" .. Format.num(stage.coins), color = rgb(255, 220, 90), h = 2.4 } }, 110)
	-- scenery: each of the three islands is laid out another way
	local tree = "tree_" .. zone.id
	local rocks = "rocks_" .. zone.id
	local far = i % 2 == 0 and 1 or -1 -- the side on which the islet with the landmark hangs
	local across = Vector3.new(-dirOut.Z, 0, dirOut.X)
	local taken = {}
	local function set(kind, p, scale, turn, room, collide)
		local flat = Vector3.new(p.X - c.X, 0, p.Z - c.Z)
		local d = flat.Unit
		if d:Dot(-dirIn) > 0 and math.abs(d:Cross(dirIn).Y) * flat.Magnitude < 9 + room or not last and d:Dot(dirOut) > 0 and math.abs(d:Cross(dirOut).Y) * flat.Magnitude < 9 + room or (p - pad).Magnitude < 8 + room then
			return false
		end
		for _, t in ipairs(taken) do
			if (t[1] - p).Magnitude < t[2] + room then
				return false
			end
		end
		table.insert(taken, { p, room })
		place(kind, CFrame.new(p - Vector3.new(0, 0.3, 0)) * (type(turn) == "number" and CFrame.Angles(0, turn, 0) or turn), f, scale, collide)
		return true
	end
	local function toward(p)
		return CFrame.lookAt(Vector3.new(p.X, 0, p.Z), Vector3.new(c.X, 0, c.Z)).Rotation
	end
	if act == 1 then
		-- outskirts: loose growth all the way round
		for k = 1, 11 do
			local p = c + polar(k / 11 * 360 + rng:NextNumber(-9, 9), rng:NextNumber(43, 53))
			set(k % 3 == 0 and rocks or tree, p, k % 3 == 0 and rng:NextNumber(0.8, 1.1) or rng:NextNumber(0.75, 1.2), rng:NextNumber(0, 6.28), 4.5)
		end
	elseif act == 2 then
		-- the heart: one great thing on the island itself, groves to both sides of it
		local spot
		for _, deg in ipairs({ 0, 14, -14, 28, -28, 180, 166, 194 }) do
			local d = (CFrame.Angles(0, math.rad(deg), 0) * across) * -far
			spot = c + d * 46.5
			if set("big_" .. zone.id, spot, 0.82, toward(spot), 11, 0.7) then
				break
			end
		end
		for k = 1, 14 do
			local p = c + polar(k / 14 * 360 + rng:NextNumber(-7, 7), rng:NextNumber(42, 54))
			local close = (p - spot).Magnitude
			if close < 34 or k % 4 == 0 then
				set(k % 4 == 0 and rocks or tree, p, k % 4 == 0 and 1 or rng:NextNumber(0.7, 1.05), rng:NextNumber(0, 6.28), 4)
			end
		end
	else
		-- the seat of the lord: ordered, everything faces the ring, and the way in is flanked
		for k = 1, 12 do
			local p = c + polar(face + 15 + k * 30, 40.5)
			set(rocks, p, k % 2 == 0 and 1.15 or 0.8, toward(p), 4)
		end
		for k = 1, 10 do
			local p = c + polar(face + k * 36, 53.5)
			set(tree, p, 1.15, rng:NextNumber(0, 6.28), 4.5)
		end
	end
	for k = 1, 46 do -- growth from the ring of the arena out to the rim, thicker outside
		local p = c + polar(k * 137.5, 36 + 17 * math.sqrt(k / 46))
		local d = p - c
		if math.abs(d:Cross(dirIn).Y) > 13 or d:Dot(-dirIn) < 0 and (last or d:Dot(dirOut) < 0 or math.abs(d:Cross(dirOut).Y) > 13) then
			if (Vector3.new(p.X, 0, p.Z) - Vector3.new(pad.X, 0, pad.Z)).Magnitude > 9 then
				meadow(p, zone.id, k * 1.7, f, k % 3 == 0)
			end
		end
	end
	for _, side in ipairs({ -1, 1 }) do
		local right = Vector3.new(-dirIn.Z, 0, dirIn.X)
		local lp = c - dirIn * (R - 8) + right * side * 12
		local lamp = place("lamp", CFrame.lookAt(lp, Vector3.new(c.X, lp.Y, c.Z)), f, 0.95)
		if lamp then
			lamplight(lamp, zone.c:Lerp(rgb(255, 240, 200), 0.5), 22, 0.8)
		end
	end
	-- the islet beside it: a smaller wonder first, then the realm's landmark, last the landmark at its greatest with a neighbour
	local reach = act == 3 and 126 or 118
	local sat = c + across * far * reach + Vector3.new(0, 4, 0) * (i % 3) + dirOut * (act == 2 and -14 or 18)
	sat = Vector3.new(sat.X, math.floor(sat.Y / 4) * 4, sat.Z)
	local wide = act == 3 and 36 or act == 2 and 31 or 26
	island(sat, wide, ZONE_MAT[zone.id], 44, zone.id, f)
	place((act == 1 and "big_" or "land_") .. zone.id, CFrame.lookAt(sat - Vector3.new(0, 0.4, 0), Vector3.new(c.X, sat.Y - 0.4, c.Z)), f, act == 1 and 1.25 or act == 2 and 1.2 or 1.62)
	for k = 1, act == 3 and 4 or 3 do
		local p = sat + polar(k * (act == 3 and 90 or 120) + 40, wide * 0.74)
		place(k == 1 and rocks or tree, CFrame.new(p - Vector3.new(0, 0.3, 0)) * CFrame.Angles(0, k, 0), f, 0.85)
	end
	if act ~= 2 then
		local by = c - across * far * (act == 3 and 104 or 98) + dirOut * (act == 3 and 4 or -26) + Vector3.new(0, act == 3 and 10 or -8, 0)
		by = Vector3.new(by.X, math.floor(by.Y / 4) * 4, by.Z)
		island(by, act == 3 and 20 or 14, ZONE_MAT[zone.id], 34, zone.id, f)
		place(act == 3 and "big_" .. zone.id or tree, CFrame.lookAt(by - Vector3.new(0, 0.4, 0), Vector3.new(c.X, by.Y - 0.4, c.Z)), f, act == 3 and 1.15 or 1.3)
	end
end

local function buildArena()
	local c = M.titanCenter
	local f = folder("TitanArena", Map)
	island(c, M.titanRadius + 8, Enum.Material.Basalt, 90, "titan")
	ringWall(c, M.titanRadius, 50, {}, 0, f)
	disc(c + Vector3.new(0, 0.3, 0), 60, 1, rgb(150, 130, 150), Enum.Material.Cobblestone, f, { Name = "Floor" })
	disc(c + Vector3.new(0, 0.26, 0), 63, 1, rgb(255, 120, 60), Enum.Material.SmoothPlastic, f, { Name = "FloorRim" })
	disc(c + Vector3.new(0, 0.36, 0), 24, 1, rgb(90, 70, 110), Enum.Material.Cobblestone, f, { Name = "Core" })
	paint(c + Vector3.new(0, 0.33, 0), 118, "ring", rgb(255, 130, 70), 0.35, 0, f)
	paint(c + Vector3.new(0, 0.38, 0), 46, "seal", rgb(255, 150, 90), 0.3, 0, f)
	for k = 0, 5 do
		paint(c + polar(k * 60 + 20, 88), 44 + k % 3 * 8, k % 2 == 0 and "fissure" or "crack", rgb(255, 104, 50), 0.4, k * 71, f)
	end
	for n = 1, 40 do
		local d = polar(n / 40 * 360, 1)
		local p = c + d * (M.titanRadius + 1) - Vector3.new(0, 0.3, 0)
		wall(CFrame.lookAt(p, p + d), 21.4, 7, rgb(112, 92, 128), f)
		if n % 4 == 0 then
			place("tree_ember", CFrame.new(c + d * (M.titanRadius - 9) - Vector3.new(0, 0.4, 0)) * CFrame.Angles(0, n, 0), f, 1.5, 0.5)
		elseif n % 4 == 2 then
			local b = place("banner", CFrame.lookAt(c + d * (M.titanRadius - 5), c), f, 1.7)
			if b then
				lamplight(b, rgb(255, 130, 70), 34, 1)
			end
		end
	end
	place("land_ember", CFrame.lookAt(c + Vector3.new(0, -2, -(M.titanRadius + 26)), c), f, 2)
	island(c + Vector3.new(0, 0, -(M.titanRadius + 34)), 36, Enum.Material.Basalt, 50, "titan")
end

local DUEL = {
	{ land = "hub", tree = "tree_sakura", floor = rgb(208, 196, 174), dark = rgb(120, 96, 116), mat = Enum.Material.Grass },
	{ land = "bamboo", tree = "tree_bamboo", floor = rgb(192, 186, 166), dark = rgb(70, 92, 92), mat = Enum.Material.Grass },
	{ land = "moon", tree = "tree_moon", floor = rgb(196, 188, 226), dark = rgb(66, 54, 104), mat = Enum.Material.Grass },
}
local function buildDuels()
	local D = Config.Duel
	local all = folder("Duels", Map)
	for i, c in ipairs(D.arenas) do
		local look = DUEL[(i - 1) % #DUEL + 1]
		local f = folder("Arena" .. i, all)
		island(c, D.edge + 4, look.mat, 70, look.land)
		ringWall(c, D.radius + 1.5, 44, {}, 0, f)
		ringWall(c, D.edge, 30, {}, 0, f)
		disc(c + Vector3.new(0, 0.2, 0), D.radius + 2.6, 1.2, look.dark, Enum.Material.Cobblestone, f, { Name = "Rim" })
		disc(c + Vector3.new(0, 0.3, 0), D.radius, 1.2, look.floor, Enum.Material.Cobblestone, f, { Name = "Floor" })
		disc(c + Vector3.new(0, 0.34, 0), 30, 1.2, rgb(255, 206, 84), Enum.Material.SmoothPlastic, f, { Name = "Band" })
		disc(c + Vector3.new(0, 0.38, 0), 28.8, 1.2, look.floor:Lerp(rgb(255, 255, 255), 0.25), Enum.Material.Cobblestone, f, { Name = "Inner" })
		paint(c + Vector3.new(0, 0.4, 0), 54, "ring", look.dark, 0.5, 0, f)
		paint(c + Vector3.new(0, 0.42, 0), 30, "slash", look.dark, 0.45, 45, f)
		paint(c + Vector3.new(0, 0.44, 0), 30, "slash", look.dark, 0.45, 135, f)
		for side = -1, 1, 2 do
			local hue = side < 0 and rgb(72, 150, 255) or rgb(255, 92, 76)
			local at = c + Vector3.new(side * D.apart, 0.46, 0)
			disc(at, 7.4, 1.2, hue, Enum.Material.SmoothPlastic, f, { Name = "Mark" })
			disc(at + Vector3.new(0, 0.04, 0), 6.2, 1.2, look.floor, Enum.Material.Cobblestone, f, { Name = "Mark" })
			disc(at + Vector3.new(0, 0.08, 0), 3, 1.2, hue, Enum.Material.SmoothPlastic, f, { Name = "Mark" })
		end
		for n = 0, 11 do
			local d = polar(n * 30 + 15, 1)
			local post = place("duelpost", CFrame.lookAt(c + d * (D.radius + 5), c), f, 1.05)
			if n % 2 == 0 then
				lamplight(post, rgb(255, 190, 120), 34, 0.8)
			end
		end
		place("duelgate", CFrame.lookAt(c + Vector3.new(0, 0, -(D.radius + 24)), c), f, 1.25)
		for side = -1, 1, 2 do
			local p = c + polar(-90 + side * 34, D.radius + 23)
			place("duelstand", CFrame.lookAt(p, Vector3.new(c.X, p.Y, c.Z)), f, 1)
			local q = c + polar(90 + side * 22, D.radius + 27)
			place("duelstand", CFrame.lookAt(q, Vector3.new(c.X, q.Y, c.Z)), f, 1)
			place("banner", CFrame.lookAt(c + polar(side * 12 + (side > 0 and 0 or 0), D.radius + 14), c), f, 1.3)
			place("banner", CFrame.lookAt(c + polar(180 + side * 12, D.radius + 14), c), f, 1.3)
			for k = -1, 1, 2 do
				place(look.tree, CFrame.new(c + polar((side > 0 and 0 or 180) + k * 27, D.radius + 27) - Vector3.new(0, 0.3, 0)) * CFrame.Angles(0, k + side, 0), f, 1.25)
			end
		end
		-- the balcony: spectators stand here, eight studs up, behind the ring's wall
		local b = c + Vector3.new(0, 0, D.stand)
		part({ Name = "Balcony", Size = Vector3.new(40, 6, 9), CFrame = CFrame.new(b + Vector3.new(0, 2.6, 0)), Color = look.dark, Material = Enum.Material.Cobblestone }, f)
		part({ Name = "BalconyTop", Size = Vector3.new(41.4, 0.6, 10.4), CFrame = CFrame.new(b + Vector3.new(0, 5.8, 0)), Color = look.floor, Material = Enum.Material.Cobblestone }, f)
		for side = -1, 1, 2 do
			part({ Name = "Wall", Size = Vector3.new(1, 20, 10.4), CFrame = CFrame.new(b + Vector3.new(side * 20.6, 14, 0)), Transparency = 1, CanQuery = false, CanTouch = false, CastShadow = false }, f)
			part({ Name = "Wall", Size = Vector3.new(41, 20, 1), CFrame = CFrame.new(b + Vector3.new(0, 14, side * 5.2)), Transparency = 1, CanQuery = false, CanTouch = false, CastShadow = false }, f)
			place("lamp", CFrame.lookAt(b + Vector3.new(side * 19, 6, 0), b + Vector3.new(side * 19, 6, -9)), f, 0.8)
		end
	end
end

function B.Build()
	local old = workspace:FindFirstChild("Map")
	if old then
		old:Destroy()
	end
	local live = workspace:FindFirstChildOfClass("SpawnLocation")
	Terrain:Clear()
	keepOut = {}
	Map = folder("Map", workspace)
	folder("Stages", Map)
	folder("Ground", Map)
	buildHub()
	task.wait()
	for i = 1, #Config.Stages do
		buildStage(i)
		task.wait()
	end
	buildArena()
	buildDuels()
	-- puffy cloud banks drifting below the islands
	local dome = game:GetService("Lighting"):FindFirstChildOfClass("Sky")
	if dome and Icons.Skies then
		pcall(function()
			dome.CelestialBodiesShown = false
			for k, face in ipairs({ "SkyboxFt", "SkyboxLf", "SkyboxBk", "SkyboxRt", "SkyboxUp", "SkyboxDn" }) do
				dome[face] = Icons.Skies.hub[k]
			end
		end)
	end
	local sky = folder("CloudBanks", Map)
	for k = 1, 108 do
		local z = k <= 46 and rng:NextNumber(-2900, 500) or rng:NextNumber(-20 - M.stageStart - #Config.Stages * M.stageStep - 300, -2900)
		local x = rng:NextNumber(90, 520) * (k % 2 == 0 and 1 or -1)
		local y = math.max(-20, (-z - M.stageStart) / M.stageStep * M.stageRise) - rng:NextNumber(60, 130)
		local base = Vector3.new(x, y, z)
		local size = rng:NextNumber(34, 78)
		for n = 0, 1 do -- a big one with a smaller neighbour
			place(n == k % 2 and "cloud1" or "cloud2", CFrame.new(base + Vector3.new(n * size * 1.1, n * 9, n * rng:NextNumber(-26, 26))) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0), sky, size / (n == 0 and 22 or 38))
		end
	end
	-- shadows are the dearest part of the picture: only what is big enough to read as a shape casts one
	for _, p in ipairs(Map:GetDescendants()) do
		if p:IsA("BasePart") and p.CastShadow and (p.Size.Magnitude < 5 or p:IsDescendantOf(sky) or p.Name == "Path" or p.Name == "Trim" or p:IsA("Part") and p.Shape == Enum.PartType.Cylinder and p.Size.X < 3) then
			p.CastShadow = false
		end
	end
	workspace.FallenPartsDestroyHeight = -400
	local clouds = Terrain:FindFirstChildOfClass("Clouds") or Instance.new("Clouds")
	clouds.Cover = 0.42
	clouds.Density = 0.35
	clouds.Color = rgb(255, 255, 255)
	clouds.Parent = Terrain
	return #Map:GetDescendants()
end

return B
