-- StarterPlayer.StarterPlayerScripts.Client.UIKit (ModuleScript)
-- UI building blocks: one visual language for the whole HUD (navy panels, gold hairlines,
-- chunky candy buttons, Fredoka headings), plus motion helpers and the responsive root.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Icons = require(ReplicatedStorage.Shared.Icons)
local Sound = require(script.Parent.Sound)

local K = {}
local GLYPH = {}
for i, n in ipairs(string.split("list ghost sun user lightning paw-print bird hammer arrows-clockwise scroll calendar-check gift shooting-star medal ticket users-three trophy storefront gear-six compass backpack sword shield person-simple-run star star-four diamond x check lock-simple plus crown mask-happy sparkle flame cards caret-right hand-pointing drop wind hand-fist eye chart-bar caret-down stars1 stars2 stars3 stars4 stars5 stars6", " ")) do
	GLYPH[n] = Vector2.new((i - 1) % 8 * 128, (i - 1) // 8 * 128)
end
local rgb = Color3.fromRGB
K.Icons = Icons
K.Head = Enum.Font.GothamBlack
K.Body = Enum.Font.GothamBold
K.Title = K.Head
K.C = {
	ink = rgb(46, 26, 92), navy = rgb(74, 54, 150), deep = rgb(52, 34, 108), row = rgb(88, 66, 168), line = rgb(255, 224, 150),
	gold = rgb(255, 206, 58), ivory = rgb(255, 250, 238), soft = rgb(226, 220, 250), slate = rgb(60, 40, 112),
	green = rgb(84, 212, 92), red = rgb(255, 86, 96), blue = rgb(58, 152, 255), purple = rgb(158, 96, 255), orange = rgb(255, 148, 44), grey = rgb(142, 134, 186), cyan = rgb(76, 220, 246),
}
local C = K.C

function K.new(class, props, children)
	local o = Instance.new(class)
	local parent
	for k, v in pairs(props or {}) do
		if k == "Parent" then
			parent = v
		else
			o[k] = v
		end
	end
	if o:IsA("GuiObject") and (not props or props.BorderSizePixel == nil) then
		o.BorderSizePixel = 0
	end
	for _, c in ipairs(children or {}) do
		c.Parent = o
	end
	if parent then
		o.Parent = parent
	end
	return o
end
local new = K.new
-- THE LOOK: everything is painted or cut out by hand, and takes its colours from the sky it stands under.
local WHITE, MID = Color3.new(1, 1, 1), Vector2.new(0.5, 0.5)
for i, n in ipairs(string.split("Guardians Awaken Bag Realms Techniques Beasts Summons Forge Quests Daily Gifts Summon Status Rebirth Party Store Settings Codes Crown Coin Pearl Chi Lock Check Star Duel Medal Season Sword Shield Wing Heart Home Fire Water Chest", " ")) do -- 36 drawn pictures of 170
	Icons.Cell[n] = { "rbxassetid://98043985605719", Vector2.new((i - 1) % 6 * 170, (i - 1) // 6 * 170), Vector2.new(170, 170) }
end
for a, b in pairs({ Titles = "Medal", Health = "Heart", Weapon = "Sword", Admin = "Crown", Realm = "Realms", Banner = "Summon", Guard = "Shield" }) do
	Icons.Cell[a] = Icons.Cell[b]
end
local ART = { band = { 1, 0, 0, 1024, 190 }, line = { 1, 0, 194, 1024, 118 }, ring = { 1, 0, 316, 370, 370 }, splash = { 1, 374, 316, 360, 360 }, rays = { 1, 738, 316, 280, 280 }, blot1 = { 1, 0, 690, 240, 240 }, blot2 = { 1, 244, 690, 240, 240 }, swish = { 1, 488, 690, 330, 150 }, glow = { 1, 488, 844, 128, 128 }, glint = { 1, 620, 844, 120, 120 }, petal = { 1, 744, 844, 80, 80 }, sheen = { 1, 828, 844, 128, 128 }, pill = { 1, 0, 936, 330, 86 }, card = { 2, 0, 0, 300, 348 }, disc = { 2, 304, 0, 300, 300 }, tag = { 2, 608, 0, 410, 120 }, sheet = { 2, 0, 352, 660, 420 }, row = { 2, 0, 776, 1024, 120 }, dash = { 2, 0, 900, 660, 60 }, cut = { 2, 612, 126, 176, 176 }, guard = { 2, 792, 126, 176, 176 }, dash3 = { 2, 668, 352, 176, 176 }, spirit = { 2, 848, 352, 176, 176 }, paw = { 2, 668, 532, 176, 176 }, burst5 = { 2, 848, 532, 176, 176 }, edge = { 1, 830, 690, 86, 150 } }
-- a stroke of the brush, a blot, a cut-out: white, coloured here
function K.art(parent, name, size, pos, anchor, color, clear, z)
	local a = ART[name]
	return new("ImageLabel", { Name = name, BackgroundTransparency = 1, Image = a[1] == 1 and "rbxassetid://123417150258784" or "rbxassetid://73689007716328", ImageRectOffset = Vector2.new(a[2], a[3]), ImageRectSize = Vector2.new(a[4], a[5]), ImageColor3 = color or WHITE, ImageTransparency = clear or 0, Size = size, Position = pos or UDim2.new(), AnchorPoint = anchor or Vector2.zero, ScaleType = Enum.ScaleType.Stretch, ZIndex = z or 1, Parent = parent })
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
		halves[i] = new("ImageLabel", { BackgroundTransparency = 1, ImageRectOffset = Vector2.new(2, 0), ImageRectSize = Vector2.new(1020, 790), Size = UDim2.new(0.5, 3, 1, 0), Position = UDim2.new((i - 1) * 0.5, -1, 0, 0), ScaleType = Enum.ScaleType.Stretch, Parent = img })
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

function K.corner(o, r)
	return new("UICorner", { CornerRadius = UDim.new(0, r or 14), Parent = o })
end
function K.stroke(o, color, t, text)
	local none = not text and (color == nil or color == C.ink)
	return new("UIStroke", { Transparency = none and 1 or text and 0.12 or 0, Color = color or C.ink, Thickness = math.min(t or 2.5, 2), ApplyStrokeMode = text and Enum.ApplyStrokeMode.Contextual or Enum.ApplyStrokeMode.Border, Parent = o })
end
function K.gradient(o, a, b, rot)
	return new("UIGradient", { Color = ColorSequence.new(a, a:Lerp(b, 0.6)), Rotation = rot or 90, Parent = o })
end
function K.list(o, dir, pad, align, valign)
	return new("UIListLayout", { FillDirection = dir or Enum.FillDirection.Vertical, Padding = UDim.new(0, pad or 8), HorizontalAlignment = align or Enum.HorizontalAlignment.Center, VerticalAlignment = valign or Enum.VerticalAlignment.Top, SortOrder = Enum.SortOrder.LayoutOrder, Parent = o })
end
function K.pad(o, l, t, r, b)
	return new("UIPadding", { PaddingLeft = UDim.new(0, l), PaddingTop = UDim.new(0, t or l), PaddingRight = UDim.new(0, r or l), PaddingBottom = UDim.new(0, b or t or l), Parent = o })
end

-- Text with the thick ink outline used everywhere on the HUD.
function K.text(props, strokeT)
	local p = { BackgroundTransparency = 1, Font = K.Head, TextColor3 = Color3.new(1, 1, 1), TextScaled = true, Text = "" }
	for k, v in pairs(props) do
		if k ~= "MaxSize" then
			p[k] = v
		end
	end
	local t = new("TextLabel", p)
	t.FontFace = Font.new("rbxasset://fonts/families/Nunito.json", p.Font == K.Body and Enum.FontWeight.ExtraBold or Enum.FontWeight.Heavy)
	if strokeT ~= 0 then
		K.stroke(t, C.ink, strokeT or 2.5, true)
	end
	if p.TextScaled and props.MaxSize then
		new("UITextSizeConstraint", { MaxTextSize = props.MaxSize, Parent = t })
	end
	return t
end
local baseText = K.text
-- Phones draw the 640-unit design on ~390 points: nothing may be set smaller than this there.
local MIN_PHONE = 16
local phone
function K.isPhone()
	if phone == nil then
		local cam = workspace.CurrentCamera
		if not cam or cam.ViewportSize.Y < 10 then
			return false
		end
		phone = K.isTouch() and cam.ViewportSize.Y < 620
	end
	return phone
end
function K.label(parent, text, size, pos, dims, color, align, strokeT, font)
	if size < MIN_PHONE and K.isPhone() then
		size = MIN_PHONE
	end
	return baseText({ Parent = parent, Text = text, TextScaled = false, TextSize = size, Position = pos, Size = dims, TextColor3 = color or Color3.new(1, 1, 1), TextXAlignment = align or Enum.TextXAlignment.Center, Font = font or K.Head, TextWrapped = true }, strokeT)
end

-- the edge of a side frame, in its colour
function K.edge(o, color)
	return K.stroke(o, color, 3)
end

-- a white glyph; color: another colour. shade: a soft shadow, for what stands on the open screen
function K.glyph(parent, name, px, pos, anchor, color, shade)
	local function put(at, c, t)
		return new("ImageLabel", { Name = "Glyph", BackgroundTransparency = 1, Image = "rbxassetid://123268093555134", ImageRectOffset = GLYPH[name], ImageRectSize = Vector2.new(128, 128), ImageColor3 = c, ImageTransparency = t, Size = UDim2.fromOffset(px, px), Position = at, AnchorPoint = anchor or Vector2.zero, ScaleType = Enum.ScaleType.Fit, Parent = parent })
	end
	pos = pos or UDim2.new()
	if shade then
		put(pos + UDim2.fromOffset(1.5, 2), C.ink, 0.5)
	end
	return put(pos, color or Color3.new(1, 1, 1), 0)
end
function K.Glyph(name)
	return GLYPH[name]
end
function K.icon(parent, id, size, pos, anchor)
	local cell = Icons.Cell[id]
	return new("ImageLabel", { BackgroundTransparency = 1, Image = cell and cell[1] or Icons[id] or id or "", ImageRectOffset = cell and cell[2] or Vector2.zero, ImageRectSize = cell and cell[3] or Vector2.zero, Size = size, Position = pos or UDim2.new(), AnchorPoint = anchor or Vector2.zero, ScaleType = Enum.ScaleType.Fit, Parent = parent })
end
-- another picture on the same label
function K.setIcon(label, id)
	local cell = Icons.Cell[id]
	label.Image = cell and cell[1] or Icons[id] or id or ""
	label.ImageRectOffset = cell and cell[2] or Vector2.zero
	label.ImageRectSize = cell and cell[3] or Vector2.zero
end

function K.tween(o, t, props, style, dir)
	local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end

-- Press / hover feedback for any button.
function K.press(btn, onClick, silent)
	local scale = btn:FindFirstChildOfClass("UIScale") or new("UIScale", { Parent = btn })
	local function to(v, t)
		K.tween(scale, t or 0.12, { Scale = v }, Enum.EasingStyle.Back)
	end
	btn.MouseEnter:Connect(function()
		to(1.06)
	end)
	btn.MouseLeave:Connect(function()
		to(1)
	end)
	btn.MouseButton1Down:Connect(function()
		to(0.9, 0.07)
	end)
	btn.MouseButton1Up:Connect(function()
		to(1.04)
	end)
	btn.Activated:Connect(function(...)
		to(1)
		-- what the press does may have a sound of its own (a page that opens); otherwise it is the plain one
		local before = Sound.pressed
		task.spawn(onClick, ...)
		if not silent and Sound.pressed == before then
			Sound.Play(btn:GetAttribute("Card") and "card" or "click")
		end
	end)
	return btn
end

-- What is a disc says so itself
function K.round(o)
	return new("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = o })
end
-- A field: something lies in here. Dark navy with the thick ink edge, like every plate on the HUD.
function K.field(o, clear)
	o.BackgroundTransparency = 1
	K.wear(K.cut(o, "sheet", UDim2.fromScale(1, 1), nil, nil, nil, clear or 0.1, 0), "ImageColor3", "ink")
	K.corner(o, 18)
	K.stroke(o, C.ink, 3)
	return o
end
-- A tile in the colour of what it stands for (grey: a plain row of the menu). set(color), pick(true): the one looked at, edged in white
local PLAIN = { [C.grey] = true, [C.soft] = true }
local function plate(o)
	o.BackgroundTransparency = 1
	local hold = K.cut(o, "card", UDim2.new(1, 14, 1, 16), UDim2.new(0.5, 0, 0.5, 2), MID, WHITE, 1, 0)
	local lip = K.cut(o, "card", UDim2.new(1, 4, 1, 6), UDim2.new(0.5, 0, 0.5, 3), MID, C.ink, 0.1, 0)
	local face = K.cut(o, "card", UDim2.new(1, 0, 1, -2), UDim2.fromScale(0.5, 0.5), MID, nil, 0, 0)
	local st = K.stroke(o, WHITE, 2.5)
	st.Transparency = 1
	local g = new("UIGradient", { Rotation = 65, Parent = face })
	local api = { frame = o, stroke = st, face = face, lip = lip }
	function api.set(c, dim)
		local a, b = rgb(188, 214, 255), rgb(112, 134, 226)
		local h, s, v = c:ToHSV()
		if s > 0.2 and not PLAIN[c] then
			a, b = Color3.fromHSV(h, s * 0.62, math.min(1, v * 1.12)), Color3.fromHSV((h > 0.07 and h < 0.2 and h - 0.055 or h + 0.03) % 1, math.min(1, s * 1.1), v * (h > 0.07 and h < 0.2 and 0.9 or 0.74)) -- gold goes to amber, not to olive
		end
		if dim then
			a, b = a:Lerp(rgb(98, 82, 152), 0.7), b:Lerp(rgb(84, 68, 140), 0.7)
		end
		g.Color = ColorSequence.new(a, b)
		return api
	end
	function api.pick(v)
		if (v == true) ~= (api.on == true) then
			api.on = v == true
			hold.ImageTransparency = api.on and 0 or 1
			K.tween(o, 0.3, { Rotation = api.on and -4 or 0 }, Enum.EasingStyle.Back)
			if api.on then
				K.shine(o, 0.05)
			end
		end
		return api
	end
	return api
end
function K.card(o, color)
	return plate(o, 16).set(color)
end
-- Paper to read on, cut out by hand: the dark of the sky, or a colour of its own. What comes back takes .Color for its edge, .Face and .Clear for the paper.
function K.paper(o, color, edge, clear)
	o.BackgroundTransparency = 1
	local rim = K.cut(o, "card", UDim2.new(1, 6, 1, 6), UDim2.fromScale(0.5, 0.5), MID, edge, edge and 0 or 1, 0)
	local face = K.cut(o, "card", UDim2.fromScale(1, 1), nil, nil, color, clear, 0)
	if not color then
		K.wear(face, "ImageColor3", "ink")
	end
	return setmetatable({}, { __newindex = function(_, k, v)
		if k == "Color" then
			rim.ImageColor3 = v
		elseif k == "Face" then
			face.ImageColor3 = v
		elseif k == "Clear" then
			face.ImageTransparency = v
		end
	end })
end
-- and the blot of colour a picture lies on
function K.blot(o, i, px, pos, color)
	return K.art(o, i % 2 == 0 and "blot1" or "blot2", UDim2.fromOffset(px, px), pos, MID, color, 0, 0)
end
-- A thing somebody owns, in a grid: a tile in the colour of its rank, its picture, its name, how many of it. tall: the name stands
-- below the picture, in two lines. set({ color, count, name, dim }), icon(id), pick(on)
function K.thing(b, icon, tall)
	b:SetAttribute("Card", true)
	local tile = plate(b)
	local ic = K.icon(b, icon, tall and UDim2.fromScale(0.68, 0.54) or UDim2.fromScale(0.84, 0.74), UDim2.fromScale(0.5, tall and 0.37 or 0.45), Vector2.new(0.5, 0.5))
	local spot = K.art(b, "blot1", UDim2.fromScale(0.92, tall and 0.66 or 0.82), UDim2.fromScale(0.5, tall and 0.37 or 0.45), MID, WHITE, 0.7, 0)
	spot.Rotation = b.LayoutOrder * 47 % 360
	if tall then
		K.wear(K.art(b, "row", UDim2.new(1.06, 0, 0, 44), UDim2.new(0.5, 0, 1, 2), Vector2.new(0.5, 1), nil, 0.05), "ImageColor3", "ink")
	else
		K.cut(b, "pill", UDim2.new(0.8, 0, 0, 25), UDim2.new(0.5, 0, 1, 1), Vector2.new(0.5, 1), C.ivory)
	end
	local name = K.label(b, "", 15, tall and UDim2.new(0, 3, 1, -41) or UDim2.fromOffset(4, 2), tall and UDim2.new(1, -6, 0, 40) or UDim2.new(1, -8, 0, 20), nil, nil, 1.5)
	if not tall then
		name.TextWrapped, name.TextTruncate = false, Enum.TextTruncate.AtEnd
	end
	local n = K.label(b, "", 17, tall and UDim2.new(0, 4, 0, 3) or UDim2.new(0, 4, 1, -22), UDim2.new(1, -9, 0, 20), tall and C.ivory or C.slate, tall and Enum.TextXAlignment.Right or Enum.TextXAlignment.Center, tall and 1.5 or 0)
	n.TextWrapped = false
	local api = { frame = b, ic = ic, name = name, n = n }
	function api.set(o)
		tile.set(o.color or C.soft, o.dim)
		ic.ImageTransparency = o.dim and 0.6 or 0
		if o.count then
			n.Text = o.count
		end
		if o.name then
			name.Text = o.name
		end
		return api
	end
	function api.icon(id)
		K.setIcon(ic, id)
	end
	api.pick = tile.pick
	tile.set(C.soft)
	return api
end

-- Candy button: coloured face on a darker lip.
function K.button(props)
	local color = props.Color or C.green
	local b = new("TextButton", { Text = "", BackgroundTransparency = 1, AutoButtonColor = false, Size = props.Size, Position = props.Position or UDim2.new(), AnchorPoint = props.AnchorPoint or Vector2.zero, LayoutOrder = props.LayoutOrder or 0, Parent = props.Parent })
	local lip = K.cut(b, "pill", UDim2.new(1, 6, 1, 5), UDim2.new(0.5, 0, 0, 2), Vector2.new(0.5, 0), C.ink)
	local face = new("Frame", { Name = "Face", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, -4), Parent = b })
	local skin = K.cut(face, "pill", UDim2.fromScale(1, 1))
	K.gradient(skin, WHITE, rgb(196, 176, 220))
	local gloss = K.art(face, "dash", UDim2.new(0.62, 0, 0.26, 0), UDim2.new(0.07, 0, 0.1, 0), nil, WHITE, 0.52)
	local wide = props.Size.X.Scale > 0 or props.Size.X.Offset >= 118
	local tall = props.Size.Y.Scale > 0 and 40 or props.Size.Y.Offset
	local pic = wide and props.Icon
	local t = K.text({ Name = "Label", Parent = face, Text = props.Text or "", TextColor3 = C.slate, Size = UDim2.new(1, pic and -(tall + 22) or -22, 0.74, 0), Position = UDim2.new(0.5, pic and tall / 2 - 4 or 0, 0.52, 0), AnchorPoint = MID, MaxSize = props.TextSize and math.min(props.TextSize + 2, 27) or 25, ZIndex = 2 }, 1.5)
	local rim = t:FindFirstChildOfClass("UIStroke")
	if pic then
		local mark = K.icon(face, props.Icon, UDim2.fromOffset(tall + 4, tall + 4), UDim2.new(0, -4, 0.5, -2), Vector2.new(0, 0.5))
		mark.ZIndex, mark.Rotation = 3, -7
	end
	local function tone(c)
		local off = c == C.grey
		local pale = c == C.gold or c == C.ivory or c == C.cyan
		skin.ImageColor3 = off and rgb(132, 120, 184) or c
		lip.ImageColor3 = off and rgb(72, 54, 128) or c:Lerp(rgb(70, 16, 90), 0.62)
		gloss.ImageTransparency = off and 0.8 or 0.52
		t.TextColor3 = off and C.soft or pale and C.slate or WHITE
		rim.Transparency = (off or pale) and 1 or 0.35
		rim.Color = c:Lerp(rgb(70, 16, 90), 0.7)
	end
	tone(color)
	-- the paint goes down onto its lip under the thumb and springs back
	b.MouseButton1Down:Connect(function()
		K.tween(face, 0.05, { Position = UDim2.fromOffset(0, 4) })
	end)
	local function up()
		K.tween(face, 0.22, { Position = UDim2.new() }, Enum.EasingStyle.Back)
	end
	b.MouseButton1Up:Connect(up)
	b.MouseLeave:Connect(up)
	b.Activated:Connect(function()
		up()
		if wide then
			K.burst(face, tall * 0.8, WHITE, 0)
			K.shine(face)
		end
	end)
	if props.OnClick then
		K.press(b, props.OnClick, props.Silent)
	end
	local api = { frame = b, label = t, face = face }
	function api.set(text, newColor)
		t.Text = text
		if newColor then
			tone(newColor)
		end
	end
	return api
end

function K.bar(parent, size, pos, color, anchor, height)
	local back = new("Frame", { BackgroundColor3 = C.ink, BackgroundTransparency = 0.12, Size = size, Position = pos, AnchorPoint = anchor or Vector2.zero, Parent = parent })
	K.corner(back, height or 14)
	K.stroke(back, C.ink, 3)
	local clip = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -4, 1, -4), Position = UDim2.fromOffset(2, 2), ClipsDescendants = true, Parent = back })
	K.corner(clip, height and height - 3 or 11)
	local fill = new("Frame", { Name = "Fill", BackgroundColor3 = color, Size = UDim2.fromScale(0, 1), Parent = clip })
	K.corner(fill, height and height - 3 or 11)
	K.gradient(fill, Color3.new(1, 1, 1), rgb(200, 200, 210))
	local api = { back = back, fill = fill, value = 0 }
	function api.set(v, instant)
		v = math.clamp(v, 0, 1)
		if math.abs(v - api.value) < 0.0005 then
			return
		end
		api.value = v
		if instant then
			fill.Size = UDim2.fromScale(v, 1)
		else
			K.tween(fill, 0.22, { Size = UDim2.fromScale(v, 1) })
		end
	end
	return api
end

-- A panel with the blade pattern behind its content.
function K.panel(parent, size, pos, anchor, color)
	local f = new("Frame", { BackgroundColor3 = color or C.navy, BackgroundTransparency = 0.05, Size = size, Position = pos, AnchorPoint = anchor or Vector2.zero, Parent = parent })
	K.corner(f, 18)
	K.stroke(f, C.ink, 4)
	K.gradient(f, Color3.new(1, 1, 1), rgb(180, 186, 220))
	return f
end

function K.pattern(parent, transparency, radius)
	local img = new("ImageLabel", { Name = "Pattern", BackgroundTransparency = 1, Image = Icons.Pattern, ImageTransparency = 1, ScaleType = Enum.ScaleType.Tile, TileSize = UDim2.fromOffset(96, 96), Size = UDim2.fromScale(1, 1), Parent = parent })
	K.corner(img, radius or 18)
	return img
end

-- A 3D preview of an asset (a part-built figure or a single mesh). Its front (-Z) faces the camera.
function K.viewport(parent, src, size, pos, anchor, opts)
	opts = opts or {}
	local v = new("ViewportFrame", { BackgroundTransparency = 1, Size = size, Position = pos or UDim2.new(), AnchorPoint = anchor or Vector2.zero, Ambient = rgb(186, 182, 214), LightColor = rgb(255, 250, 240), LightDirection = Vector3.new(-0.6, -1, -0.8), Parent = parent })
	local holder = new("WorldModel", { Parent = v })
	local cam = new("Camera", { FieldOfView = 30, Parent = v })
	v.CurrentCamera = cam
	local api = { frame = v }
	local base
	local function aim(size3)
		local r = math.max(size3.Y, size3.X * 0.92, size3.Z * 0.8) * 0.5
		local dist = r / math.tan(math.rad(15)) * (opts.zoom or 1.1)
		cam.CFrame = CFrame.lookAt(Vector3.new(dist * (opts.side or 0.3), dist * 0.16, -dist * 0.95), Vector3.zero)
	end
	function api.set(model)
		holder:ClearAllChildren()
		api.part = nil
		if not model then
			return
		end
		local m = model:Clone()
		if m:IsA("BasePart") then
			m.Anchored = true
			local wrap = Instance.new("Model")
			m.Parent = wrap
			wrap.PrimaryPart = m
			m = wrap
		end
		-- static copies need no welds: every part is anchored and moved by its pivot
		for _, d in ipairs(m:GetDescendants()) do
			if d:IsA("BasePart") then
				d.Anchored = true
				if d.Name == "Root" then
					d.Transparency = 1
				end
			elseif d:IsA("JointInstance") or d:IsA("WeldConstraint") then
				d:Destroy()
			end
		end
		m.Parent = holder
		api.part = m
		local mid, box = m:GetBoundingBox()
		base = CFrame.new(-mid.Position) * m:GetPivot()
		m:PivotTo(base)
		aim(box)
	end
	function api.spin(angle)
		if api.part then
			api.part:PivotTo(CFrame.Angles(0, angle, 0) * base)
		end
	end
	function api.tint(color, amount)
		if api.part then
			for _, d in ipairs(api.part:GetDescendants()) do
				if d:IsA("BasePart") then
					d.Color = d.Color:Lerp(color, amount)
				end
			end
		end
	end
	api.set(src)
	return api
end

-- A round emblem made of one or two effect sprites on a coloured disc (techniques, ultimates, eyes).
function K.emblem(parent, art, c1, c2, px, pos, anchor)
	local f = new("Frame", { Name = "Emblem", BackgroundColor3 = Color3.new(1, 1, 1), Size = typeof(px) == "UDim2" and px or UDim2.fromOffset(px, px), Position = pos or UDim2.new(), AnchorPoint = anchor or Vector2.zero, ClipsDescendants = false, Parent = parent })
	new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = f })
	local grad = new("UIGradient", { Rotation = 60, Parent = f })
	local back = new("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1.06, 1.06), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Parent = f })
	local front = new("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(0.78, 0.78), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Parent = f })
	local api = { frame = f, front = front, back = back }
	local last
	function api.redo()
		api.set(table.unpack(last, 1, 4))
	end
	function api.set(a, x1, x2, dim)
		last = { a, x1, x2, dim }
		a = a or { "star" }
		local k = dim and 0.55 or 0
		local dark = rgb(12, 8, 26)
		grad.Color = ColorSequence.new(x2:Lerp(dark, 0.25 + k * 0.5), x2:Lerp(dark, 0.72))
		front.Image = Icons.Vfx[a[1] == "boltsheet" and "bolt" or a[1]] or Icons.Still[a[1]] or ""
		front.Rotation = a.rot or 0
		front.ImageColor3 = x1:Lerp(Color3.new(1, 1, 1), 0.25):Lerp(rgb(110, 110, 130), k)
		back.Image = a[2] and (Icons.Vfx[a[2]] or Icons.Still[a[2]]) or ""
		back.Visible = a[2] ~= nil
		back.ImageColor3 = x2:Lerp(Color3.new(1, 1, 1), 0.3):Lerp(rgb(80, 80, 100), k)
		back.ImageTransparency = 0.3
		if api.plain then -- the round buttons paint their own disc
			f.BackgroundTransparency, back.Visible = 1, false
			front.ImageColor3, front.ImageTransparency, front.Size = WHITE, dim and 0.45 or 0, UDim2.fromScale(0.9, 0.9)
			api.plain(x1, x2, dim)
		end
	end
	api.set(art, c1, c2)
	return api
end

-- Two crossed blades on a red and blue disc: the mark of a duel.
function K.duelIcon(parent, px, pos, anchor)
	local f = new("Frame", { Name = "DuelIcon", BackgroundColor3 = Color3.new(1, 1, 1), Size = UDim2.fromOffset(px, px), Position = pos or UDim2.new(), AnchorPoint = anchor or Vector2.zero, Parent = parent })
	new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = f })
	new("UIGradient", { Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, rgb(58, 134, 255)), ColorSequenceKeypoint.new(0.46, rgb(40, 60, 170)), ColorSequenceKeypoint.new(0.54, rgb(170, 34, 60)), ColorSequenceKeypoint.new(1, rgb(255, 92, 84)) }), Parent = f })
	K.stroke(f, C.ink, 3)
	for side = -1, 1, 2 do
		-- blade, guard, grip
		local b = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(0.2, 1.02), Position = UDim2.fromScale(0.5, 0.48), AnchorPoint = Vector2.new(0.5, 0.5), Rotation = side * 42, Parent = f })
		local blade = new("Frame", { BackgroundColor3 = Color3.new(1, 1, 1), Size = UDim2.fromScale(0.52, 0.66), Position = UDim2.fromScale(0.5, 0), AnchorPoint = Vector2.new(0.5, 0), Parent = b })
		new("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = blade })
		K.gradient(blade, rgb(255, 255, 255), side == 1 and rgb(150, 200, 255) or rgb(255, 184, 170))
		K.stroke(blade, C.ink, math.max(1.2, px / 34))
		local guard = new("Frame", { BackgroundColor3 = C.gold, Size = UDim2.fromScale(1.5, 0.09), Position = UDim2.fromScale(0.5, 0.65), AnchorPoint = Vector2.new(0.5, 0), Parent = b })
		new("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = guard })
		K.stroke(guard, C.ink, math.max(1.2, px / 34))
		local grip = new("Frame", { BackgroundColor3 = rgb(96, 62, 60), Size = UDim2.fromScale(0.44, 0.22), Position = UDim2.fromScale(0.5, 0.74), AnchorPoint = Vector2.new(0.5, 0), Parent = b })
		new("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = grip })
		K.stroke(grip, C.ink, math.max(1.2, px / 34))
	end
	return f
end

-- Three friends side by side: the mark of a party.
function K.partyIcon(parent, px, pos, anchor)
	local f = new("Frame", { Name = "PartyIcon", BackgroundColor3 = Color3.new(1, 1, 1), Size = UDim2.fromOffset(px, px), Position = pos or UDim2.new(), AnchorPoint = anchor or Vector2.zero, Parent = parent })
	new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = f })
	K.gradient(f, rgb(64, 220, 190), rgb(22, 96, 132))
	K.stroke(f, C.ink, 3)
	local line = math.max(1.2, px / 30)
	for i, s in ipairs({ { 0.27, 0.36, 0.2, rgb(255, 214, 110) }, { 0.73, 0.36, 0.2, rgb(150, 214, 255) }, { 0.5, 0.31, 0.27, Color3.new(1, 1, 1) } }) do
		local x, y, r, c = s[1], s[2], s[3], s[4]
		local clip = new("Frame", { BackgroundTransparency = 1, ClipsDescendants = true, Size = UDim2.fromScale(r * 2.1, r * 1.2), Position = UDim2.fromScale(x, y + r * 0.62), AnchorPoint = Vector2.new(0.5, 0), ZIndex = i, Parent = f })
		local body = new("Frame", { BackgroundColor3 = c, Size = UDim2.fromScale(0.86, 1.6), Position = UDim2.fromScale(0.5, 0.06), AnchorPoint = Vector2.new(0.5, 0), ZIndex = i, Parent = clip })
		new("UICorner", { CornerRadius = UDim.new(0.45, 0), Parent = body })
		K.stroke(body, C.ink, line)
		local head = new("Frame", { BackgroundColor3 = c, Size = UDim2.fromScale(r, r), Position = UDim2.fromScale(x, y), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = i, Parent = f })
		new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = head })
		K.stroke(head, C.ink, line)
	end
	return f
end

-- A cooldown ring: set(0..1) shows that share of the circle, clockwise from the top.
function K.ring(parent, inset, thickness, color)
	local holder = new("Frame", { Name = "Ring", BackgroundTransparency = 1, Size = UDim2.new(1, -inset * 2, 1, -inset * 2), Position = UDim2.fromOffset(inset, inset), Visible = false, ZIndex = 5, Parent = parent })
	local grads = {}
	for i = 1, 2 do
		local clip = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(0.5, thickness, 1, thickness * 2), Position = i == 1 and UDim2.new(0.5, 0, 0, -thickness) or UDim2.new(0, -thickness, 0, -thickness), ClipsDescendants = true, ZIndex = 5, Parent = holder })
		local c = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(2, -thickness * 2, 1, -thickness * 2), Position = i == 1 and UDim2.new(-1, thickness, 0, thickness) or UDim2.new(0, thickness, 0, thickness), ZIndex = 5, Parent = clip })
		new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = c })
		local s = new("UIStroke", { Color = color or Color3.new(1, 1, 1), Thickness = thickness, Parent = c })
		grads[i] = new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(0.501, 1), NumberSequenceKeypoint.new(1, 1) }), Parent = s })
	end
	local api = { frame = holder }
	function api.set(k)
		holder.Visible = k > 0.001
		local deg = math.clamp(k, 0, 1) * 360
		grads[1].Rotation = math.min(180, deg)
		grads[2].Rotation = math.max(180, deg)
	end
	api.set(0)
	return api
end

-- Responsive root: every HUD layer lives in a 1280x720 design space scaled to the screen.
-- MOTION: how pieces come and go. The attribute Home keeps where a piece belongs while it is on its way, so that a second
-- start in between does not leave it somewhere else.
local moving = {} -- the one move each piece is on; a new one ends the old, so that its end cannot be taken for the new one's
local function move(o, from, to, t, wait, style, dir, done)
	if moving[o] then
		moving[o]:Cancel()
	end
	o.Position = from
	local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out, 0, false, wait or 0), { Position = to })
	moving[o] = tw
	tw.Completed:Connect(function(s)
		if moving[o] == tw then
			moving[o] = nil
			if s == Enum.PlaybackState.Completed and done then
				done()
			end
		end
	end)
	tw:Play()
end
-- comes in from beside its place
function K.enter(o, dx, dy, t, wait, style)
	local at = o:GetAttribute("Home") or o.Position
	o:SetAttribute("Home", at)
	move(o, at + UDim2.fromOffset(dx, dy), at, t or 0.36, wait, style, nil, function()
		o:SetAttribute("Home", nil)
	end)
end
-- goes out of the way; K.back brings it home
function K.leave(o, dx, dy, t)
	local at = o:GetAttribute("Home") or o.Position
	o:SetAttribute("Home", at)
	move(o, o.Position, at + UDim2.fromOffset(dx, dy), t or 0.2, 0, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
end
function K.back(o, t, wait)
	local at = o:GetAttribute("Home")
	if at then
		move(o, o.Position, at, t or 0.36, wait, Enum.EasingStyle.Back, nil, function()
			o:SetAttribute("Home", nil)
		end)
	end
end
-- grows out of nothing
function K.pop(o, t, wait, from)
	local s = o:FindFirstChildOfClass("UIScale") or new("UIScale", { Parent = o })
	s.Scale = from or 0
	TweenService:Create(s, TweenInfo.new(t or 0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0, false, wait or 0), { Scale = 1 }):Play()
end
-- words and signs appear; only for what nothing else fades meanwhile
local SEEN = { TextLabel = "TextTransparency", ImageLabel = "ImageTransparency" }
function K.fade(o, t, wait)
	local all = o:GetDescendants()
	table.insert(all, o)
	for _, d in ipairs(all) do
		local p = SEEN[d.ClassName]
		if p and d[p] < 1 then
			local at = d:GetAttribute("Seen") or d[p]
			d:SetAttribute("Seen", at)
			d[p] = 1
			local tw = TweenService:Create(d, TweenInfo.new(t or 0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, wait or 0), { [p] = at })
			tw.Completed:Connect(function(s)
				if s == Enum.PlaybackState.Completed then
					d:SetAttribute("Seen", nil)
				end
			end)
			tw:Play()
		end
	end
end
-- ink flies where something was touched, and a ring runs out from it
function K.burst(parent, px, color, z)
	local c = color or WHITE
	local s = K.art(parent, "splash", UDim2.fromOffset(px * 0.7, px * 0.7), UDim2.fromScale(0.5, 0.5), MID, c, 0.05, z or 5)
	s.Rotation = os.clock() * 700 % 360
	K.tween(s, 0.34, { Size = UDim2.fromOffset(px * 2.4, px * 2.4) }, Enum.EasingStyle.Quint)
	TweenService:Create(s, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, 0.1), { ImageTransparency = 1 }):Play()
	local r = K.art(parent, "ring", UDim2.fromOffset(px, px), UDim2.fromScale(0.5, 0.5), MID, WHITE, 0.1, z or 5)
	K.tween(r, 0.44, { Size = UDim2.fromOffset(px * 3, px * 3), Rotation = 150 }, Enum.EasingStyle.Quint)
	K.tween(r, 0.44, { ImageTransparency = 1 }).Completed:Connect(function()
		s:Destroy()
		r:Destroy()
	end)
end
-- light runs over it
function K.shine(o, wait, z)
	local clip = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ClipsDescendants = true, ZIndex = z or 6, Parent = o })
	local s = K.art(clip, "sheen", UDim2.new(0.8, 0, 1.3, 0), UDim2.fromScale(-0.9, 0.5), Vector2.new(0, 0.5), nil, 0.35)
	TweenService:Create(s, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut, 0, false, wait or 0), { Position = UDim2.fromScale(1.3, 0.5) }):Play()
	task.delay((wait or 0) + 0.6, function()
		clip:Destroy()
	end)
end
-- THE PAGE TURNS: three strokes of a wide brush cross the screen; while they cover it the page behind them is changed
local canvas
local function stage()
	if not (canvas and canvas.Parent) then
		canvas = new("ScreenGui", { Name = "Brush", IgnoreGuiInset = true, ResetOnSpawn = false, DisplayOrder = 80, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = Players.LocalPlayer:WaitForChild("PlayerGui") })
	end
	return canvas
end
function K.sweep(back, colors)
	local g, m = stage(), K.mood
	for i, c in ipairs(colors or { m.pop, m.main, m.ink }) do
		local y = ({ 0.14, 0.86, 0.5 })[i]
		local b = K.art(g, "band", UDim2.fromScale(1.75, i == 3 and 0.74 or 0.66), UDim2.fromScale(back and 2.0 or -1.0, y + (back and -0.12 or 0.12)), MID, c, 0, i)
		b.Rotation = back and 171 or -9
		local t = TweenService:Create(b, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, (i - 1) * 0.035), { Position = UDim2.fromScale(0.5, y) })
		t.Completed:Connect(function()
			TweenService:Create(b, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, (3 - i) * 0.03), { Position = UDim2.fromScale(back and -1.1 or 2.1, y + (back and 0.12 or -0.12)) }):Play()
			task.delay(0.4, function()
				b:Destroy()
			end)
		end)
		t:Play()
	end
end
K.COVER = 0.2 -- seconds until the strokes have closed over the screen
-- the picture that was touched flies over to its new place
function K.fly(from, to, wait)
	local g = stage()
	local s0, s1 = from.AbsoluteSize, to.AbsoluteSize
	if s0.X < 4 or s1.X < 4 then
		return
	end
	local function at(o)
		local p = o.AbsolutePosition + o.AbsoluteSize / 2 - g.AbsolutePosition
		return UDim2.fromOffset(p.X, p.Y)
	end
	local c = from:Clone()
	for _, k in ipairs(c:GetChildren()) do
		k:Destroy()
	end
	c.AnchorPoint, c.Position, c.Size, c.ZIndex, c.Parent = MID, at(from), UDim2.fromOffset(s0.X, s0.Y), 10, g
	to.Visible = false
	K.tween(c, 0.16, { Size = UDim2.fromOffset(s0.X * 1.9, s0.Y * 1.9), Rotation = -12 }, Enum.EasingStyle.Back)
	task.delay(0.16, function()
		K.tween(c, 0.34, { Position = at(to), Size = UDim2.fromOffset(s1.X, s1.Y), Rotation = to.Rotation }, Enum.EasingStyle.Quint)
		task.delay(0.35, function()
			c:Destroy()
			to.Visible = true
			K.pop(to, 0.3, 0, 1.35)
		end)
	end)
end

-- LIFE: one stroke of the brush. What was just lost stays pale for a moment, then runs after; low, it beats.
function K.vital(parent, w, h, pos, color, anchor)
	local a = ART.dash
	local back = new("Frame", { Name = "Vital", BackgroundTransparency = 1, Size = UDim2.fromOffset(w, h), Position = pos, AnchorPoint = anchor or Vector2.zero, Parent = parent })
	local track = new("Frame", { Name = "Track", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = MID, Parent = back })
	local rim = K.wear(K.art(track, "dash", UDim2.new(1.04, 14, 1, h * 1.5), UDim2.new(0.5, 6, 0.5, 0), MID, nil, 0.12), "ImageColor3", "ink")
	local function stroke(c, z)
		return K.art(track, "dash", UDim2.new(0, 0, 1, h * 0.72), UDim2.new(0, -2, 0.5, 0), Vector2.new(0, 0.5), c, 0, z)
	end
	local function cut(o, v, t, wait, style)
		local goal = { Size = UDim2.new(v, 0, 1, h * 0.72), ImageRectSize = Vector2.new(a[4] * 0.8 * v, a[5]) }
		if t then
			TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, wait or 0), goal):Play()
		else
			o.Size, o.ImageRectSize = goal.Size, goal.ImageRectSize
		end
	end
	local ghost, fill = stroke(rgb(255, 240, 214), 2), stroke(color, 3)
	ghost.Name, fill.Name = "Ghost", "Fill"
	local gloss = new("Frame", { BackgroundColor3 = WHITE, BackgroundTransparency = 0.6, Size = UDim2.new(1, -h, 0, math.max(2, h * 0.16)), Position = UDim2.new(0, h * 0.4, 0.3, 0), ZIndex = 2, Parent = fill })
	K.round(gloss)
	local tip = K.art(fill, "glint", UDim2.fromOffset(h * 2.6, h * 2.6), UDim2.new(1, -h * 0.2, 0.5, 0), MID, nil, 0.1, 3)
	local api = { back = back, fill = fill, value = 0, rim = rim, track = track }
	function api.tint(c)
		if api.color ~= c then
			api.color = c
			K.tween(fill, 0.25, { ImageColor3 = c })
		end
	end
	local beat
	function api.set(v, instant)
		v = math.clamp(v, 0, 1)
		if math.abs(v - api.value) < 0.0005 then
			return
		end
		local lost = api.value - v
		api.value = v
		if instant then
			cut(fill, v)
			cut(ghost, v)
			return
		end
		if lost > 0 then
			cut(fill, v, 0.1)
			cut(ghost, v, 0.5, 0.32)
			if lost > 0.03 then -- a real blow: the bar jolts, sparks fly from where it ends now
				track.Position, track.Rotation = UDim2.new(0.5, 9, 0.5, 2), 1.6
				TweenService:Create(track, TweenInfo.new(0.42, Enum.EasingStyle.Elastic), { Position = UDim2.fromScale(0.5, 0.5), Rotation = 0 }):Play()
				local at = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(), Position = UDim2.fromScale(v, 0.5), ZIndex = 5, Parent = track })
				K.burst(at, h * 1.5, api.color or color)
				task.delay(0.6, function()
					at:Destroy()
				end)
			end
		else
			cut(fill, v, 0.4, 0, Enum.EasingStyle.Quint)
			cut(ghost, v, 0.4, 0, Enum.EasingStyle.Quint)
			if lost < -0.03 then
				K.shine(track)
			end
		end
		local low = v > 0 and v <= 0.3
		if low and not beat then
			beat = TweenService:Create(tip, TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Size = UDim2.fromOffset(h * 5, h * 5), Rotation = 45 })
			beat:Play()
		elseif beat and not low then
			beat:Cancel()
			beat = nil
			tip.Size, tip.Rotation = UDim2.fromOffset(h * 2.6, h * 2.6), 0
		end
	end
	-- it is painted from its middle outwards
	function api.enter()
		back.Size = UDim2.fromOffset(h * 2, h)
		K.tween(back, 0.5, { Size = UDim2.fromOffset(w, h) }, Enum.EasingStyle.Quint)
	end
	return api
end

-- the plate over a foe: its name, a hair-thin bar with the pale remains of the last blow, a gem for those that matter
function K.foe(g, text, color, chief)
	local name = K.label(g, text, 20, UDim2.new(), UDim2.fromScale(1, 0.56), chief and color or Color3.new(1, 1, 1), nil, 1.4)
	name.TextScaled = true
	local h = chief and 11 or 8
	local back = new("Frame", { Name = "Life", BackgroundColor3 = C.ink, BackgroundTransparency = 0.3, Size = UDim2.new(0.84, 0, 0, h), Position = UDim2.fromScale(0.5, 0.64), AnchorPoint = Vector2.new(0.5, 0), Parent = g })
	K.corner(back, 3)
	new("UIStroke", { Color = chief and rgb(236, 210, 150) or C.ink, Thickness = 1, Transparency = 0.3, Parent = back })
	local ghost = new("Frame", { BackgroundColor3 = rgb(255, 238, 206), Size = UDim2.new(1, -2, 1, -2), Position = UDim2.fromOffset(1, 1), Parent = back })
	K.corner(ghost, 2)
	local fill = new("Frame", { Name = "Fill", BackgroundColor3 = rgb(255, 74, 92), Size = UDim2.new(1, -2, 1, -2), Position = UDim2.fromOffset(1, 1), Parent = back })
	K.corner(fill, 2)
	new("UIGradient", { Color = ColorSequence.new(Color3.new(1, 1, 1), rgb(206, 190, 200)), Rotation = 90, Parent = fill })
	if chief then
		local d = new("Frame", { BackgroundColor3 = color, Size = UDim2.fromOffset(12, 12), Position = UDim2.new(0, -4, 0.5, 0), AnchorPoint = Vector2.new(0.5, 0.5), Rotation = 45, ZIndex = 3, Parent = back })
		new("UIStroke", { Color = C.ink, Thickness = 1.5, Parent = d })
	end
	local api = { back = back, name = name }
	function api.set(v)
		fill.Visible = v > 0.02
		K.tween(fill, 0.08, { Size = UDim2.new(v, -2, 1, -2) })
		TweenService:Create(ghost, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, 0.25), { Size = UDim2.new(v, -2, 1, -2) }):Play()
	end
	return api
end

function K.root(name, order)
	local gui = new("ScreenGui", { Name = name, ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = order or 1, ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
	pcall(function()
		gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	end)
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	local root = new("Frame", { Name = "Root", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = gui })
	local scale = new("UIScale", { Parent = root })
	local function fit()
		local size = gui.AbsoluteSize
		if size.X < 10 then
			return
		end
		local touch = K.isTouch() and size.Y < 620
		local s = math.clamp(math.min(size.X / (touch and 1180 or 1280), size.Y / (touch and 640 or 720)), 0.5, 1.6)
		scale.Scale = s
		root.Size = UDim2.fromScale(1 / s, 1 / s)
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	fit()
	return root, gui, scale
end

function K.isTouch()
	local UIS = game:GetService("UserInputService")
	if not UIS.TouchEnabled then
		return false
	end
	local ok, preferred = pcall(function()
		return UIS.PreferredInput == Enum.PreferredInput.Touch
	end)
	return (ok and preferred) or not UIS.KeyboardEnabled
end

return K
