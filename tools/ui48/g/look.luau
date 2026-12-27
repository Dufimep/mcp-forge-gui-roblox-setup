-- THE LOOK: everything is painted or cut out by hand, and takes its colours from the sky it stands under.
local WHITE, MID = Color3.new(1, 1, 1), Vector2.new(0.5, 0.5)
for i, n in ipairs(string.split("@CEL", " ")) do -- 36 drawn pictures of 170
	Icons.Cell[n] = { "rbxassetid://999000113", Vector2.new((i - 1) % 6 * 170, (i - 1) // 6 * 170), Vector2.new(170, 170) }
end
for a, b in pairs({ Titles = "Medal", Health = "Heart", Weapon = "Sword", Admin = "Crown", Realm = "Realms", Banner = "Summon", Guard = "Shield" }) do
	Icons.Cell[a] = Icons.Cell[b]
end
local ART = { @ART }
-- a stroke of the brush, a blot, a cut-out: white, coloured here
function K.art(parent, name, size, pos, anchor, color, clear, z)
	local a = ART[name]
	return new("ImageLabel", { Name = name, BackgroundTransparency = 1, Image = a[1] == 1 and "rbxassetid://999000112" or "rbxassetid://999000115", ImageRectOffset = Vector2.new(a[2], a[3]), ImageRectSize = Vector2.new(a[4], a[5]), ImageColor3 = color or WHITE, ImageTransparency = clear or 0, Size = size, Position = pos or UDim2.new(), AnchorPoint = anchor or Vector2.zero, ScaleType = Enum.ScaleType.Stretch, ZIndex = z or 1, Parent = parent })
end
-- the same with corners that keep their shape
local CUT = { card = { 44, 0.42 }, pill = { 42, 0.62 }, sheet = { 40, 0.6 }, disc = { 148, 1 } }
function K.cut(parent, name, size, pos, anchor, color, clear, z)
	local o, c, a = K.art(parent, name, size, pos, anchor, color, clear, z), CUT[name], ART[name]
	o.ScaleType, o.SliceCenter, o.SliceScale = Enum.ScaleType.Slice, Rect.new(c[1], c[1], a[4] - c[1], a[5] - c[1]), c[2]
	return o
end
-- ink: the dark of a sky; main: its strong colour; pop: the one that answers it; glow: its light
local MOOD = {}
for n, m in pairs({
	hub = { rgb(66, 38, 122), rgb(255, 112, 112), rgb(118, 96, 246), rgb(255, 216, 122) }, bamboo = { rgb(14, 70, 82), rgb(26, 184, 130), rgb(255, 168, 56), rgb(220, 255, 150) },
	ember = { rgb(96, 20, 44), rgb(255, 92, 48), rgb(255, 188, 48), rgb(255, 226, 130) }, storm = { rgb(26, 46, 104), rgb(48, 128, 240), rgb(255, 206, 66), rgb(190, 232, 255) },
	moon = { rgb(48, 26, 120), rgb(140, 92, 248), rgb(255, 176, 104), rgb(255, 238, 178) }, celestial = { rgb(110, 54, 106), rgb(255, 150, 58), rgb(176, 108, 236), rgb(255, 244, 190) },
	frost = { rgb(30, 60, 142), rgb(48, 148, 252), rgb(255, 124, 172), rgb(206, 244, 255) }, abyss = { rgb(4, 60, 98), rgb(8, 172, 196), rgb(255, 146, 92), rgb(170, 255, 240) },
	dune = { rgb(112, 58, 40), rgb(244, 140, 40), rgb(28, 166, 172), rgb(255, 238, 176) }, fungal = { rgb(40, 32, 118), rgb(24, 180, 172), rgb(218, 98, 240), rgb(176, 255, 220) },
	iron = { rgb(92, 42, 36), rgb(240, 116, 44), rgb(66, 150, 212), rgb(255, 220, 140) }, blood = { rgb(92, 10, 46), rgb(240, 46, 80), rgb(255, 172, 78), rgb(255, 190, 180) },
	prism = { rgb(98, 46, 138), rgb(232, 94, 218), rgb(62, 176, 255), rgb(255, 226, 255) }, grave = { rgb(20, 70, 76), rgb(48, 172, 142), rgb(190, 142, 246), rgb(210, 255, 226) },
	astral = { rgb(28, 24, 120), rgb(84, 98, 255), rgb(255, 160, 84), rgb(196, 208, 255) }, void = { rgb(54, 8, 108), rgb(176, 58, 255), rgb(255, 84, 168), rgb(240, 190, 255) },
	titan = { rgb(96, 24, 44), rgb(255, 96, 52), rgb(255, 196, 60), rgb(255, 224, 150) }, duel = { rgb(84, 34, 112), rgb(255, 104, 128), rgb(120, 104, 246), rgb(255, 220, 160) },
}) do
	MOOD[n] = { name = n, ink = m[1], main = m[2], pop = m[3], glow = m[4] }
end
K.Moods, K.mood = MOOD, MOOD.hub
-- what takes the colour of the sky with it
local worn = {}
function K.wear(o, prop, key, light)
	local e = { o, prop, key, light }
	table.insert(worn, e)
	o[prop] = light and K.mood[key]:Lerp(WHITE, light) or K.mood[key]
	return o
end
function K.setMood(name)
	local m = MOOD[name] or MOOD.hub
	if m == K.mood then
		return
	end
	K.mood = m
	for i = #worn, 1, -1 do
		local e = worn[i]
		if e[1].Parent then
			e[1][e[2]] = e[4] and m[e[3]]:Lerp(WHITE, e[4]) or m[e[3]]
		else
			table.remove(worn, i)
		end
	end
end
-- the sky that goes with a colour
function K.skyFor(c)
	local h, s, v = c:ToHSV()
	h *= 360
	if s < 0.3 then
		return v > 0.6 and "celestial" or "astral"
	end
	return h < 14 and "blood" or h < 34 and "ember" or h < 58 and "celestial" or h < 165 and "bamboo" or h < 192 and "abyss" or h < 222 and "frost" or h < 254 and "astral" or h < 292 and "moon" or h < 335 and "prism" or "blood"
end
-- the painted sky of a realm as the back of a page: it drifts, light turns in it, and what falls there falls here too
local FALLS = { hub = "petal", bamboo = "petal", ember = "glow", storm = "swish", moon = "glint", celestial = "glint", frost = "glow", abyss = "glow", dune = "swish", fungal = "glow", iron = "glow", blood = "petal", prism = "glint", grave = "petal", astral = "glint", void = "glint" }
function K.sky(parent)
	local box = new("Frame", { Name = "Sky", BackgroundTransparency = 1, ClipsDescendants = true, Size = UDim2.fromScale(1, 1), ZIndex = -4, Parent = parent })
	-- two sides of the sky next to each other, so that it stays sharp on a wide screen
	local img = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1.34, 1.1), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = MID, Parent = box })
	local halves = {}
	for i = 1, 2 do
		halves[i] = new("ImageLabel", { BackgroundTransparency = 1, ImageRectOffset = Vector2.new(0, 0), ImageRectSize = Vector2.new(1024, 790), Size = UDim2.new(0.5, 1, 1, 0), Position = UDim2.fromScale((i - 1) * 0.5, 0), ScaleType = Enum.ScaleType.Stretch, Parent = img })
	end
	local rays = K.art(box, "rays", UDim2.fromOffset(1500, 1500), UDim2.fromScale(0.62, 0.3), MID, nil, 0.72, 2)
	local rng, bits = Random.new(5), {}
	for i = 1, 14 do
		bits[i] = { o = K.art(box, "petal", UDim2.fromOffset(24, 24), nil, MID, nil, 0, 3), x = rng:NextNumber(), y = rng:NextNumber(), v = rng:NextNumber(0.03, 0.09), s = rng:NextNumber(0.5, 1.3), p = rng:NextNumber(0, 6) }
	end
	local api = { box = box, img = img, rays = rays }
	function api.set(name)
		if api.name == name then
			return
		end
		api.name = name
		local faces = Icons.Skies[name] or Icons.Skies.hub
		local first = name == "hub" and 2 or 1 -- where the great clouds stand
		halves[1].Image, halves[2].Image = faces[first], faces[first + 1]
		local m, kind = MOOD[name] or MOOD.hub, FALLS[name] or "petal"
		local a = ART[kind]
		rays.ImageColor3 = m.glow
		for i, b in ipairs(bits) do
			b.o.ImageRectOffset, b.o.ImageRectSize = Vector2.new(a[2], a[3]), Vector2.new(a[4], a[5])
			b.o.ImageColor3 = i % 3 == 0 and WHITE or m.glow:Lerp(m.main, i % 2 * 0.45)
			b.px = b.s * (kind == "glow" and 30 or kind == "swish" and 90 or 26)
			b.up = kind == "glow" and -1 or 1
		end
	end
	function api.step(now, dt)
		img.Position = UDim2.new(0.5 + math.sin(now * 0.11) * 0.1, 0, 0.5 + math.sin(now * 0.17) * 0.018, 0)
		rays.Rotation = now * 3 % 360
		for _, b in ipairs(bits) do
			b.y = (b.y + b.v * b.up * dt * 1.6) % 1
			local x = b.x + math.sin(now * 0.7 + b.p) * 0.03
			b.o.Position = UDim2.fromScale(x, b.y * 1.1 - 0.05)
			b.o.Rotation = b.p * 57 + now * 40 * b.up
			b.o.Size = UDim2.fromOffset(b.px, b.px * (0.55 + 0.45 * math.abs(math.sin(now * 1.6 + b.p))))
			b.o.ImageTransparency = 0.15 + 0.5 * math.abs(b.y - 0.5) * 2
		end
	end
	api.set("hub")
	return api
end
