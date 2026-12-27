-- StarterPlayer.StarterPlayerScripts.Client.Menus7 (ModuleScript)
-- The page of the Spirit Gate: a whole screen for each banner, with every chance and every past draw written down, and
-- the Pearl Shop beside it.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Format = require(ReplicatedStorage.Shared.Format)
local Gate = require(ReplicatedStorage.Shared.Gate)
local Live = require(ReplicatedStorage.Shared.Live)
local Moves = require(ReplicatedStorage.Shared.Moves)
local Talismans = require(ReplicatedStorage.Shared.Talismans)
local State = require(script.Parent.State)
local K = require(script.Parent.UIKit)
local FormView = require(script.Parent.FormView)
local Sound = require(script.Parent.Sound)
local Wk = require(script.Parent.WishKit)
local Menus = require(script.Parent.Menus)
local Menus5 = require(script.Parent.Menus5)
local C, new = K.C, K.new
local rgb = Color3.fromRGB
local V, STILL, PIC = K.Icons.Vfx, K.Icons.Still, K.Icons.Wish
local WHITE, INK = Color3.new(1, 1, 1), rgb(10, 7, 26)
local LEFT, RIGHT = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right
local MID = Vector2.new(0.5, 0.5)
local PEARL, SEAL, ROSE = rgb(206, 226, 255), rgb(206, 160, 255), rgb(236, 90, 150)
local Assets = ReplicatedStorage:WaitForChild("Assets")
local me = Players.LocalPlayer
local u2 = UDim2.new

local Menus7 = {}

-- the picture of anything that is sold or drawn; some are sprites that want a colour
local ART = { pearl = { "Pearl" }, seal = { "Seal" }, flame = { "Soul" }, shard = { "Necklace" } }
function Menus7.Art(parent, name, px, pos, anchor, tint)
	local a = ART[name] or { name }
	local im = K.icon(parent, a[1], UDim2.fromOffset(px, px), pos, anchor)
	im.ImageColor3 = a[2] and (tint or a[2]) or WHITE
	return im
end
local Art = Menus7.Art

-- What may lie in a pool, as { name, rarity, kind, id, model, icon, tint, c }
local function look(x, d)
	if x.guardian then
		local g = Config.Guardians[Config.GuardianIndex[x.guardian]]
		return { name = g.name, rarity = g.rarity, kind = "guardian", id = g.id, model = Assets.Guardians:FindFirstChild(g.id), c = g.c1, c2 = g.c2 }
	elseif x.beast then
		local b = Config.BeastById[x.beast]
		return { name = b.name, rarity = b.rarity, kind = "beast", id = b.id, model = Assets.Beasts:FindFirstChild(b.id), c = b.c1, c2 = b.c2 }
	elseif x.summon then
		local s = Config.Summons[x.summon]
		return { name = s.name, rarity = s.rarity, kind = "summon", id = x.summon, model = Assets.Summons:FindFirstChild(x.summon), c = s.c1, c2 = s.c2 or s.c1 }
	elseif x.talisman then
		return { name = Talismans.Order[x.talisman] .. " Jewel", rarity = Talismans.Order[x.talisman] }
	elseif x.souls then
		return { name = x.souls .. " Souls" }
	elseif x.relics then
		return { name = x.relics .. " Relics" }
	elseif x.dust then
		return { name = x.dust .. " Dust" }
	elseif x.potion then
		return { name = "x2 " .. (x.potion == "chi" and "Chi " or "Coins ") .. x.seconds // 60 .. " min" }
	end
	return { name = Format.num(Formulas.scaledCoins(x, d.bestStage)) .. " Coins" }
end
-- what this player may draw with
local function purse(d)
	return d.seals + (State.restricted and 0 or d.sealsPaid), d.pearls + (State.restricted and 0 or d.pearlsPaid)
end
Menus7.Purse = purse
local function percent(n)
	return string.format(n >= 10 and "%.1f%%" or n >= 0.0995 and "%.2f%%" or "%.3f%%", n):gsub("(%.%d-)0+%%", "%1%%"):gsub("%.%%", "%%")
end
local function pill(parent, w, h, pos, anchor, color)
	local f = new("Frame", { BackgroundColor3 = color or INK, BackgroundTransparency = 0.2, Size = UDim2.fromOffset(w, h), Position = pos, AnchorPoint = anchor or Vector2.zero, Parent = parent })
	K.corner(f, h / 2)
	return f
end
-- a sheet that slides over the page
local function sheet(parent, name, title, z)
	local shade = new("TextButton", { Name = name, Text = "", AutoButtonColor = false, BackgroundColor3 = INK, BackgroundTransparency = 0.35, Size = u2(1, 600, 1, 300), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = MID, Visible = false, ZIndex = z or 40, Parent = parent })
	local f = new("Frame", { BackgroundColor3 = rgb(17, 14, 36), BackgroundTransparency = 0.04, Size = UDim2.fromOffset(980, 590), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = MID, Active = true, Parent = shade })
	K.corner(f, 8)
	K.stroke(f, rgb(206, 212, 240), 1.5).Transparency = 0.55
	new("Frame", { BackgroundColor3 = WHITE, BackgroundTransparency = 0.8, BorderSizePixel = 0, Size = u2(1, -48, 0, 1), Position = u2(0, 24, 0, 58), Parent = f })
	local t = K.label(f, title, 24, u2(0, 24, 0, 10), u2(1, -190, 0, 42), nil, LEFT, 0, Wk.TITLE)
	local back = new("TextButton", { Name = "Back", Text = "Back", Font = Wk.TITLE, TextSize = 19, TextColor3 = INK, AutoButtonColor = false, BackgroundColor3 = rgb(246, 243, 234), Size = UDim2.fromOffset(116, 40), Position = u2(1, -20, 0, 9), AnchorPoint = Vector2.new(1, 0), Parent = f })
	K.corner(back, 20)
	K.press(back, function()
		shade.Visible = false
	end)
	return { shade = shade, frame = f, title = t }
end

-- The page ---------------------------------------------------------------------------------------------------------------
-- the huge word that is cut off by the edge of the screen
local MARKS = { sovereign = "ECLIPSE", limited = "LIMITED", wander = "WANDER", beasts = "BEAST", dream = "DREAM" }
-- the pictures of the film are fetched while one still looks at the page
local loaded = false
local function preload()
	if loaded then
		return
	end
	loaded = true
	task.spawn(function()
		local list = {}
		for _, id in pairs(PIC) do
			table.insert(list, id)
		end
		pcall(game:GetService("ContentProvider").PreloadAsync, game:GetService("ContentProvider"), list)
	end)
end
local function buildBanner()
	local w = Menus.Window("Banner", "Spirit Gate", "Summons", rgb(132, 70, 226), UDim2.fromScale(1, 1))
	for _, c in ipairs(w.frame:GetChildren()) do
		if c ~= w.scale then
			c:Destroy()
		end
	end
	w.frame.Size, w.frame.Position, w.frame.BackgroundTransparency = UDim2.fromScale(1, 1), UDim2.fromScale(0.5, 0.5), 1
	local body = new("Frame", { Name = "Body", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = w.frame })
	w.body, w.head = body, body
	local phone = K.isPhone()
	local banner = Gate.Banners[1]
	local at, turnAt, tops = 1, 0, {}
	local HX, HY = 0.675, 0.47 -- where whoever the banner is about stands
	local heart = UDim2.fromScale(HX, HY)
	local GOLD = rgb(255, 206, 92)
	local TITLE, BODY, WIDE = Wk.TITLE, Wk.BODY, Wk.WIDE

	-- The picture: a whirl of cloud in the colours of the banner, deep behind the figure and thin before it
	new("Frame", { BackgroundColor3 = INK, Size = u2(1, 700, 1, 400), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = MID, Active = true, Parent = body })
	local sky = new("ImageLabel", { BackgroundTransparency = 1, Size = u2(1, 700, 1, 400), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = MID, ScaleType = Enum.ScaleType.Crop, ImageTransparency = 0.5, Parent = body })
	local turns = {}
	local function layer(image, px, alpha, speed, z)
		local im = K.icon(body, image, UDim2.fromOffset(px, px), heart, MID)
		im.ImageTransparency = alpha
		turns[#turns + 1] = { im = im, v = speed, a = #turns * 70 }
		return im
	end
	local deep = layer(PIC.tunnel, 1900, 0.12, 2.2)
	local far = layer(PIC.ring_a, 1560, 0.1, 4)
	local glow = K.icon(body, V.glow, UDim2.fromOffset(1050, 980), heart, MID)
	glow.ImageTransparency = 0.2
	local mark = K.label(body, "", 214, u2(1, 70, 0, -84), UDim2.fromOffset(1900, 240), WHITE, RIGHT, 0, WIDE)
	mark.AnchorPoint, mark.TextWrapped, mark.TextTransparency = Vector2.new(1, 0), false, 0.62
	local sign = layer(PIC.rose, 640, 0.5, -3)
	local beams = layer(V.rays, 1000, 0.55, 5)
	local dial = layer(PIC.dial, 700, 0.35, -7)
	local motes = {}
	for i = 1, phone and 10 or 18 do
		local m = K.icon(body, V.star, UDim2.fromOffset(16, 16), UDim2.fromScale(0.5, 1), MID)
		motes[i] = { im = m, x = HX - 0.3 + (i * 0.618) % 1 * 0.6, k = i * 0.37 % 1, s = 8 + i * 7 % 18, v = 0.05 + (i * 0.29 % 1) * 0.07 }
	end
	local form = FormView.New(body, { Size = u2(0, 800, 1, 60), Position = u2(HX, 0, 0.5, 0), AnchorPoint = MID }, { dist = 38, shown = function()
		return w.frame.Visible and w.isForm
	end })
	local vp = K.viewport(body, nil, UDim2.fromOffset(660, 600), u2(HX, 0, HY, 0), MID, { side = 0.35 })
	local figures = {}
	for i, v in ipairs({ form.frame, vp.frame }) do
		figures[i] = new("UIScale", { Parent = v })
	end
	local near = layer(PIC.ring_c, 1700, 0.45, 9)
	-- glass that hangs in the air round the figure
	local glass = {}
	for i = 1, phone and 6 or 10 do
		local px = 34 + i * 37 % 74
		glass[i] = { im = Wk.shard(body, px, heart, i * 3), px = px, a = i * 2.4, rx = 290 + i * 61 % 210, ry = 170 + i * 47 % 130, v = 0.05 + i * 0.013 % 0.05, k = i }
	end
	-- quiet ground for the words
	local function shade(pos, size, anchor, rot, dark)
		local f = new("Frame", { BackgroundColor3 = INK, Size = size, Position = pos, AnchorPoint = anchor, Parent = body })
		new("UIGradient", { Rotation = rot, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, dark), NumberSequenceKeypoint.new(0.5, dark + (1 - dark) * 0.35), NumberSequenceKeypoint.new(1, 1) }), Parent = f })
	end
	shade(u2(0, -350, 0.5, 0), u2(0, 1130, 1, 400), Vector2.new(0, 0.5), 0, 0.04)
	shade(u2(0.5, 0, 1, 200), u2(1, 700, 0, 420), Vector2.new(0.5, 1), -90, 0.1)
	shade(u2(0.5, 0, 0, -200), u2(1, 700, 0, 300), Vector2.new(0.5, 0), 90, 0.45)

	-- top: where you are, what you have
	local crest = Art(body, "seal", 40, u2(0, 24, 0, 16))
	local title = K.label(body, "SPIRIT GATE", 20, u2(0, 70, 0, 14), UDim2.fromOffset(300, 44), WHITE, LEFT, 0, WIDE)
	title.Name = "Title"
	local x = new("TextButton", { Name = "Close", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromOffset(60, 52), Position = u2(1, -16, 0, 10), AnchorPoint = Vector2.new(1, 0), Parent = body })
	for i = -1, 1, 2 do
		new("Frame", { BackgroundColor3 = WHITE, BorderSizePixel = 0, Size = UDim2.fromOffset(34, 3), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = MID, Rotation = 45 * i, Parent = x })
	end
	K.press(x, Menus.Close)
	local function counter(icon, right, wide, open)
		local f = pill(body, wide, 40, u2(1, right, 0, 16), Vector2.new(1, 0))
		f.BackgroundTransparency = 0.4
		K.stroke(f, rgb(200, 206, 236), 1.5).Transparency = 0.5
		Art(f, icon, 36, u2(0, 4, 0.5, 0), Vector2.new(0, 0.5))
		local t = K.label(f, "", 20, u2(0, 42, 0, 0), u2(1, -88, 1, 0), WHITE, RIGHT, 0, TITLE)
		local b = new("TextButton", { Name = icon == "Pearl" and "MorePearls" or "MoreSeals", Text = "+", Font = TITLE, TextSize = 28, TextColor3 = GOLD, AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromOffset(46, 46), Position = u2(1, 0, 0.5, 0), AnchorPoint = Vector2.new(1, 0.5), Parent = f })
		K.press(b, open)
		return t
	end
	local seals = counter("Seal", -88, 164, function()
		Menus.Open("Pearls")
	end)
	local pearls = counter("Pearl", -264, 204, function()
		Menus.Open(#State.store > 0 and "Store" or "Pearls")
	end)

	-- left: the five banners, each a small picture of itself
	local HOME, STEP = 78, 93
	local rail = new("Frame", { BackgroundColor3 = WHITE, BorderSizePixel = 0, BackgroundTransparency = 0.8, Size = u2(0, 1, 1, 0), Position = u2(0, 216, 0, 0), Parent = body })
	new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0), NumberSequenceKeypoint.new(0.8, 0), NumberSequenceKeypoint.new(1, 1) }), Parent = rail })
	local tabs = {}
	for i, b in ipairs(Gate.Banners) do
		local f = new("TextButton", { Name = "Tab" .. i, Text = "", AutoButtonColor = false, BackgroundColor3 = WHITE, Size = UDim2.fromOffset(168, 82), Position = u2(0, 22, 0, HOME + (i - 1) * STEP), ClipsDescendants = true, Parent = body })
		K.corner(f, 4)
		local st = K.stroke(f, rgb(120, 124, 160), 1.5)
		K.gradient(f, b.c2:Lerp(INK, 0.55), b.c:Lerp(b.c2, 0.45), 0)
		local cloud = K.icon(f, PIC.ring_b, UDim2.fromOffset(300, 300), u2(1, -52, 0.5, 0), MID)
		cloud.ImageColor3, cloud.ImageTransparency, cloud.Rotation = b.c, 0.15, i * 50
		local halo = K.icon(f, V.glow, UDim2.fromOffset(150, 150), u2(1, -52, 0.5, 0), MID)
		halo.ImageColor3, halo.ImageTransparency = b.c:Lerp(WHITE, 0.2), 0.25
		local v = K.viewport(f, nil, UDim2.fromOffset(124, 116), u2(1, -50, 0.5, 8), MID, { side = 0.35, zoom = 0.8 })
		local foot = new("Frame", { BackgroundColor3 = INK, Size = UDim2.fromScale(1, 1), ZIndex = 2, Parent = f })
		new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(0.5, 0.55), NumberSequenceKeypoint.new(0.8, 1), NumberSequenceKeypoint.new(1, 1) }), Parent = foot })
		local n = K.label(f, b.name, 16, u2(0, 9, 0, 26), UDim2.fromOffset(98, 52), WHITE, LEFT, 0, TITLE)
		n.ZIndex, n.TextYAlignment = 3, Enum.TextYAlignment.Bottom
		if b.id == "limited" or b.id == "sovereign" then
			local tg = new("Frame", { BackgroundColor3 = GOLD, BorderSizePixel = 0, Size = UDim2.fromOffset(b.id == "limited" and 80 or 46, 20), ZIndex = 3, Parent = f })
			K.label(tg, b.id == "limited" and "LIMITED" or "TOP", 13, UDim2.new(), UDim2.fromScale(1, 1), INK, nil, 0, TITLE).TextScaled = false
		end
		local dim = new("Frame", { BackgroundColor3 = INK, BackgroundTransparency = 0.55, Size = UDim2.fromScale(1, 1), ZIndex = 4, Parent = f })
		tabs[i] = { f = f, st = st, v = v, dim = dim, cloud = cloud }
		K.press(f, function()
			w.pick(i)
		end)
	end

	-- beside them: what it is about
	local L = 240
	local tagL = K.label(body, "", 17, u2(0, L, 0, 76), UDim2.fromOffset(440, 24), GOLD, LEFT, 0, TITLE)
	local name = K.text({ Parent = body, Text = "", Size = UDim2.fromOffset(410, 58), Position = u2(0, L, 0, 98), TextXAlignment = LEFT, MaxSize = 50, Font = TITLE }, 0)
	local line = K.label(body, "", 17, u2(0, L + 2, 0, 156), UDim2.fromOffset(420, 24), rgb(214, 218, 240), LEFT, 0, BODY)
	local pityL = K.label(body, "", 18, u2(0, L, 0, 194), UDim2.fromOffset(300, 24), WHITE, LEFT, 0, TITLE)
	local pityN = K.label(body, "", 18, u2(0, L, 0, 194), UDim2.fromOffset(372, 24), GOLD, RIGHT, 0, TITLE)
	local gauge = new("Frame", { BackgroundColor3 = WHITE, BackgroundTransparency = 0.82, BorderSizePixel = 0, Size = UDim2.fromOffset(372, 6), Position = u2(0, L, 0, 222), Parent = body })
	K.corner(gauge, 3)
	local fill = new("Frame", { BackgroundColor3 = WHITE, BorderSizePixel = 0, Size = UDim2.fromScale(0, 1), Parent = gauge })
	K.corner(fill, 3)
	local fillG = new("UIGradient", { Parent = fill })
	local spark = K.icon(fill, V.gleam, UDim2.fromOffset(44, 44), UDim2.fromScale(1, 0.5), MID)
	local sure = K.label(body, "", 16, u2(0, L, 0, 234), UDim2.fromOffset(376, 60), rgb(214, 218, 240), LEFT, 0, BODY)
	sure.TextYAlignment = Enum.TextYAlignment.Top
	local ROWS = 304
	local rows = {}
	for i = 1, 5 do
		local f = new("TextButton", { Name = "Prize" .. i, Text = "", AutoButtonColor = false, BackgroundColor3 = WHITE, BorderSizePixel = 0, Size = UDim2.fromOffset(372, 36), Parent = body })
		local g = new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0.85) }), Parent = f })
		local tick = new("Frame", { BorderSizePixel = 0, Size = u2(0, 4, 1, 0), Parent = f })
		local dot = K.icon(f, STILL.star5, UDim2.fromOffset(22, 22), u2(0, 22, 0.5, 0), MID)
		local t = K.label(f, "", 17, u2(0, 42, 0, 0), u2(1, -130, 1, 0), nil, LEFT, 0, TITLE)
		local p = K.label(f, "", 17, u2(1, -94, 0, 0), u2(0, 86, 1, 0), GOLD, RIGHT, 0, TITLE)
		rows[i] = { f = f, g = g, tick = tick, dot = dot, t = t, p = p }
		K.press(f, function()
			at, turnAt = i, os.clock() + 14
			w.refresh(State.data)
		end)
	end

	-- the draws: two pale blades
	local PALE = rgb(246, 243, 234)
	local asked = 0
	local kick = 0
	local function draw(n, right)
		local WIDTH, H = 238, 74
		local f = new("TextButton", { Name = "Draw" .. n, Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromOffset(WIDTH, H), Position = u2(1, right, 1, -26), AnchorPoint = Vector2.new(1, 1), Parent = body })
		local parts = {}
		-- a hexagon out of two turned squares and a board; the first set, a little larger, is its rim of light
		for k = 0, 1 do
			local h = k == 0 and H + 6 or H
			for i = 0, 1 do
				parts[#parts + 1] = { k = k, f = new("Frame", { BorderSizePixel = 0, Size = UDim2.fromOffset(h / 2 ^ 0.5, h / 2 ^ 0.5), Rotation = 45, AnchorPoint = MID, Position = u2(i, H / 2 * (1 - 2 * i), 0.5, 0), Parent = f }) }
			end
			parts[#parts + 1] = { k = k, f = new("Frame", { BorderSizePixel = 0, Size = u2(1, -H, 0, h), AnchorPoint = MID, Position = UDim2.fromScale(0.5, 0.5), ClipsDescendants = true, Parent = f }) }
		end
		local board = parts[#parts].f
		local gleam = new("Frame", { BackgroundColor3 = WHITE, Size = UDim2.fromOffset(60, 200), AnchorPoint = MID, Rotation = 24, Position = u2(0, -80, 0.5, 0), Parent = board })
		new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.1), NumberSequenceKeypoint.new(1, 1) }), Parent = gleam })
		local label = K.label(f, "", 22, u2(0, 0, 0, 9), u2(1, 0, 0, 28), INK, nil, 0, TITLE)
		label.Name = "Label"
		local b = { frame = f, label = label, gleam = gleam }
		function b.set(text, color)
			label.Text = text
			for _, q in ipairs(parts) do
				q.f.BackgroundColor3 = q.k == 0 and color:Lerp(banner.c, 0.55) or color
				q.f.BackgroundTransparency = q.k == 0 and 0.35 or 0
			end
		end
		K.press(f, function()
			local d = State.data
			local own, have = purse(d)
			local use, cost = Gate.Price(banner, n, own)
			if cost > have then
				State.Emit("Toast", "You need " .. Format.num(cost - have) .. " more Moon Pearls", "bad")
				return
			end
			-- saved for a long time: a big spend wants a second tap
			if cost >= 1000 and os.clock() - asked > 4 then
				asked = os.clock()
				b.set("SURE?", GOLD)
				task.delay(4, function()
					if w.frame.Visible and State.data then
						w.refresh(State.data)
					end
				end)
				return
			end
			asked = 0
			kick = 1.6 -- the whirl wakes up while the Gate answers
			State.Request("GateDraw", banner.id, n)
		end)
		local row = new("Frame", { BackgroundTransparency = 1, Size = u2(1, 0, 0, 30), Position = u2(0, 0, 1, -37), Parent = f })
		K.list(row, Enum.FillDirection.Horizontal, 4, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
		local function price(icon, order)
			local im = Art(row, icon, 28)
			im.LayoutOrder = order
			local t = K.label(row, "", 19, UDim2.new(), UDim2.fromOffset(20, 28), rgb(58, 50, 92), LEFT, 0, TITLE)
			t.LayoutOrder, t.TextWrapped = order + 1, false
			return function(v)
				im.Visible, t.Visible = v > 0, v > 0
				t.Text = Format.num(v)
				t.Size = UDim2.fromOffset(#t.Text * 12 + 6, 28)
			end
		end
		b.seals, b.pearls = price("Seal", 1), price("Pearl", 3)
		return b
	end
	local ten = draw(10, -26)
	local one = draw(1, -26 - 238 - 18)

	-- over the draws: who it is
	local PLATE = u2(1, -30, 1, -118)
	local plate = new("Frame", { BackgroundColor3 = INK, BorderSizePixel = 0, Size = UDim2.fromOffset(400, 88), Position = PLATE, AnchorPoint = Vector2.new(1, 1), Parent = body })
	new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(0.6, 0.35), NumberSequenceKeypoint.new(1, 1) }), Parent = plate })
	local tile = new("Frame", { BackgroundColor3 = WHITE, BorderSizePixel = 0, Size = UDim2.fromOffset(6, 88), Parent = plate })
	local who = K.label(plate, "", 25, u2(0, 20, 0, 4), u2(1, -24, 0, 32), nil, LEFT, 0, TITLE)
	who.TextWrapped = false
	local rar = K.label(plate, "", 16, u2(0, 20, 0, 37), u2(1, -24, 0, 22), nil, LEFT, 0, TITLE)
	local note = K.label(plate, "", 16, u2(0, 20, 0, 61), u2(1, -24, 0, 22), rgb(214, 218, 240), LEFT, 0, BODY)
	local crown

	-- the small print, the past, the shop
	local odds, log
	local rounds = {}
	local function round(text, i, fn)
		local f = new("TextButton", { Name = text, Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromOffset(78, 80), Position = u2(0, L - 12 + (i - 1) * 88, 1, -20), AnchorPoint = Vector2.new(0, 1), Parent = body })
		local c = new("Frame", { BackgroundColor3 = PALE, Size = UDim2.fromOffset(50, 50), Position = u2(0.5, 0, 0, 2), AnchorPoint = Vector2.new(0.5, 0), Parent = f })
		K.corner(c, 25)
		local rim = K.stroke(c, PALE, 1.5)
		rim.Transparency = 0.4
		K.label(f, text, 16, u2(0, -10, 1, -24), u2(1, 20, 0, 22), WHITE, nil, 0, BODY)
		K.press(f, fn)
		rounds[i] = f
		return c
	end
	local function stroke_(parent, w_, h_, px, py, rot)
		return new("Frame", { BackgroundColor3 = INK, BorderSizePixel = 0, Size = UDim2.fromOffset(w_, h_), Position = u2(0.5, px, 0.5, py), AnchorPoint = MID, Rotation = rot or 0, Parent = parent })
	end
	local c1 = round("Details", 1, function()
		odds.shade.Visible = true
		w.refresh(State.data)
	end)
	for i = -1, 1 do
		stroke_(c1, 4, 4, -10, i * 8)
		stroke_(c1, 17, 4, 3, i * 8)
	end
	local c2 = round("History", 2, function()
		log.open()
	end)
	local face = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(26, 26), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = MID, Parent = c2 })
	K.corner(face, 13)
	K.stroke(face, INK, 3.5)
	stroke_(c2, 3.5, 11, 0, -4)
	stroke_(c2, 9, 3.5, 3, 0)
	local c3 = round("Shop", 3, function()
		Menus.Open("Pearls")
	end)
	Art(c3, "pearl", 40, UDim2.fromScale(0.5, 0.5), MID)

	-- how it all comes in. whole: the page has just opened; else only the banner has changed
	local entered = 0
	local function slide(o, to, from, delay, seconds)
		o.Position = to + from
		local mine = entered
		task.delay(delay, function()
			if mine == entered then
				K.tween(o, seconds or 0.55, { Position = to }, Enum.EasingStyle.Quint)
			end
		end)
	end
	local function fade(l, delay)
		l.TextTransparency = 1
		task.delay(delay, function()
			K.tween(l, 0.35, { TextTransparency = 0 })
		end)
	end
	local function burst(image, color, from, to, seconds, alpha, z)
		local im = K.icon(body, image, UDim2.fromOffset(from, from), heart, MID)
		im.ImageColor3, im.ImageTransparency, im.ZIndex = color, alpha or 0, z or 1
		K.tween(im, seconds, { Size = UDim2.fromOffset(to, to), ImageTransparency = 1, Rotation = 40 })
		task.delay(seconds, im.Destroy, im)
	end
	local spread = 1
	local function figureIn(big)
		for _, sc in ipairs(figures) do
			sc.Scale = big and 1.28 or 1.12
			K.tween(sc, big and 0.8 or 0.5, { Scale = 1 }, Enum.EasingStyle.Quint)
		end
		for _, v in ipairs({ form.frame, vp.frame }) do
			v.ImageTransparency = 1
			K.tween(v, 0.3, { ImageTransparency = 0 })
		end
		burst(V.gleam, banner.c:Lerp(WHITE, 0.6), 160, big and 1500 or 900, 0.5)
		spread = 0.1
	end
	local function enter(whole)
		entered += 1
		kick = whole and 1.5 or 1
		figureIn(true)
		burst(PIC.prism, WHITE, 120, 1500, 0.9, 0.35)
		Sound.Play("wish_star", whole and 1 or 1.25, 0.5)
		slide(mark, u2(1, 70, 0, -84), UDim2.fromOffset(420, 0), 0, 1.1)
		for i, l in ipairs({ tagL, name, line, pityL, pityN, sure }) do
			local home = l:GetAttribute("Home") or l.Position
			l:SetAttribute("Home", home)
			slide(l, home, UDim2.fromOffset(-46, 0), 0.04 * i, 0.5)
			fade(l, 0.04 * i)
		end
		slide(gauge, u2(0, L, 0, 222), UDim2.fromOffset(-46, 0), 0.16, 0.5)
		for i, r in ipairs(rows) do
			slide(r.f, u2(0, L, 0, ROWS + (i - 1) * 40), UDim2.fromOffset(-60, 0), 0.18 + i * 0.05, 0.5)
		end
		slide(plate, PLATE, UDim2.fromOffset(90, 0), 0.12, 0.6)
		if whole then
			for i, t in ipairs(tabs) do
				t.home = nil
				t.f.Position = u2(0, -230, 0, HOME + (i - 1) * STEP)
			end
			for i, b in ipairs({ one, ten }) do
				slide(b.frame, u2(1, i == 1 and -26 - 238 - 18 or -26, 1, -26), UDim2.fromOffset(0, 130), 0.1 + i * 0.07, 0.6)
			end
			for i, f in ipairs(rounds) do
				slide(f, u2(0, L - 12 + (i - 1) * 88, 1, -20), UDim2.fromOffset(0, 120), 0.08 + i * 0.05, 0.6)
			end
		end
		local mine = entered
		task.delay(0.55, function()
			if mine == entered and w.isForm and w.frame.Visible then
				form.strike()
			end
		end)
	end

	-- the whole truth about the chances
	odds = sheet(body, "Odds", "")
	local ds = Menus.Scroll(odds.frame, u2(0.58, -24, 1, -108), u2(0, 14, 0, 92))
	K.list(ds, nil, 5)
	for i, h in ipairs({ { "", 0 }, { "Normally", 0.3 }, { "Your next draw", 0.44 } }) do
		if i > 1 then
			K.label(odds.frame, h[1], 16, u2(h[2], 0, 0, 62), UDim2.fromOffset(130, 26), rgb(190, 194, 220), RIGHT, 0, BODY)
		end
	end
	local lines = {}
	for i = 1, 13 do
		local f = new("Frame", { BackgroundColor3 = C.row, Size = u2(1, 0, 0, 34), LayoutOrder = i, Parent = ds })
		K.corner(f, 10)
		local t = K.label(f, "", 16, u2(0, 14, 0, 0), u2(1, -222, 1, 0), nil, LEFT, 0, TITLE)
		local p = K.label(f, "", 16, u2(1, -208, 0, 0), u2(0, 90, 1, 0), C.ivory, RIGHT, 0, TITLE)
		local q = K.label(f, "", 16, u2(1, -112, 0, 0), u2(0, 100, 1, 0), GOLD, RIGHT, 0, TITLE)
		lines[i] = { f = f, t = t, p = p, q = q }
	end
	local rs = Menus.Scroll(odds.frame, u2(0.42, -14, 1, -84), u2(0.58, 0, 0, 68))
	local rules = K.label(rs, "", 17, UDim2.new(), u2(1, -4, 0, 0), rgb(222, 225, 244), LEFT, 0, BODY)
	rules.TextYAlignment, rules.AutomaticSize = Enum.TextYAlignment.Top, Enum.AutomaticSize.Y

	-- the past
	log = sheet(body, "Log", "Your last draws")
	local ls = Menus.Scroll(log.frame, u2(1, -28, 1, -84), u2(0, 14, 0, 68))
	K.list(ls, nil, 5)
	local none = K.label(log.frame, "Nothing yet. The Gate is waiting.", 20, u2(0, 0, 0.45, 0), u2(1, 0, 0, 40), rgb(190, 194, 220), nil, 0, BODY)
	local past = {}
	function log.open()
		log.shade.Visible = true
		local ok, list = State.Request("GateLog")
		list = ok and type(list) == "table" and list or {}
		none.Visible = #list == 0
		for i = 1, math.max(#list, #past) do
			local r, e = past[i], list[i]
			if not r then
				local f = new("Frame", { Name = "Draw", BackgroundColor3 = rgb(34, 30, 64), Size = u2(1, 0, 0, 36), LayoutOrder = i, Parent = ls })
				K.corner(f, 10)
				local st = K.stroke(f, C.ink, 1.5)
				r = { f = f, st = st, t = K.label(f, "", 17, u2(0, 14, 0, 0), u2(0.42, 0, 1, 0), nil, LEFT, 0, TITLE), b = K.label(f, "", 16, u2(0.44, 0, 0, 0), u2(0.24, 0, 1, 0), C.soft, LEFT, 0, BODY), n = K.label(f, "", 16, u2(0.68, 0, 0, 0), u2(0.12, 0, 1, 0), C.ivory, LEFT, 0, BODY), w = K.label(f, "", 16, u2(0.8, 0, 0, 0), u2(0.2, -14, 1, 0), C.soft, RIGHT, 0, BODY) }
				past[i] = r
			end
			r.f.Visible = e ~= nil
			if e then
				local l = look({ guardian = e.k == "guardian" and e.i or nil, beast = e.k == "beast" and e.i or nil, summon = e.k == "summon" and e.i or nil, talisman = e.k == "talisman" and e.r or nil, souls = 0 }, State.data)
				local named = l.rarity ~= nil
				r.t.Text, r.t.TextColor3 = named and l.name or tostring(e.i), named and Config.Rarities[l.rarity].color:Lerp(WHITE, 0.25) or WHITE
				r.st.Color = e.top and C.gold or C.ink
				r.b.Text = Gate.ById[e.b] and Gate.ById[e.b].name or ""
				r.n.Text = "Draw " .. tostring(e.n)
				local ago = math.max(0, State.Now() - e.t)
				r.w.Text = ago < 60 and "Just now" or Menus5.Left(ago) .. " ago"
			end
		end
	end

	-- what stands in the middle
	local function feature(d)
		local item = tops[at]
		local l = look(item, d)
		local r = Config.Rarities[l.rarity]
		local fresh = w.shownTop ~= banner.id .. l.id
		if fresh then
			w.shownTop = banner.id .. l.id
			w.isForm = l.kind == "guardian"
			if w.isForm then
				form.set(l.id, 5)
				vp.set(nil)
			else
				vp.set(l.model)
			end
			form.frame.Visible, vp.frame.Visible = w.isForm, not w.isForm
		end
		local own = l.kind == "guardian" and Formulas.ownsGuardian(d, l.id) or l.kind == "beast" and d.beasts[l.id] == true
		local tone = r.color:Lerp(WHITE, 0.2)
		who.Text, rar.TextColor3, tile.BackgroundColor3 = l.name, tone, r.color
		sign.Image = l.id == "eclipse" and STILL.crownseal or l.id == "chrono" and STILL.clock or PIC.rose
		rar.Text = l.rarity:upper() .. (own and "   STAR " .. Formulas.stars(d, l.id) .. " / " .. Config.Gate.maxStars or l.kind == "guardian" and "   " .. Moves.Form(l.id, 5) or "")
		note.Text = l.kind == "guardian" and "x" .. Config.Guardians[Config.GuardianIndex[l.id]].scale .. " your strongest path guardian" or l.kind == "beast" and "x" .. Config.BeastById[l.id].scale .. " your strongest beast" or "x" .. Format.num(Formulas.summonDefValue(d, l.id)) .. " Chi, grows with your islands"
		if fresh then
			if crown then
				crown:Destroy()
			end
			crown = Wk.starRow(body, item.star and 6 or 5, r.color, 30, u2(1, -400, 1, -210), Vector2.new(0, 1), 0.25)
			for im, c in pairs({ [deep] = banner.c2:Lerp(banner.c, 0.35), [far] = banner.c:Lerp(l.c, 0.35), [near] = banner.c:Lerp(WHITE, 0.15), [glow] = l.c2:Lerp(banner.c, 0.4), [sign] = l.c:Lerp(WHITE, 0.2), [beams] = r.color, [dial] = banner.c:Lerp(WHITE, 0.5) }) do
				K.tween(im, 0.5, { ImageColor3 = c })
			end
			for _, m in ipairs(motes) do
				m.im.ImageColor3 = l.c:Lerp(WHITE, 0.3)
			end
			if entered > 0 and os.clock() - (w.pickedAt or 0) > 0.2 then
				figureIn(false)
			end
		end
	end

	function w.refresh(d)
		if w.arg then
			local to = w.arg
			w.arg = nil
			for i, b in ipairs(Gate.Banners) do
				if b.id == to then
					w.pick(i)
					return
				end
			end
		end
		local now = State.Now()
		local where = Gate.At(d, banner)
		local pool, chances = Gate.Pool(banner, now), Gate.Odds(banner, where, now)
		local base, star = 0, 0
		table.clear(tops)
		for _, p in ipairs(pool) do
			if p.top then
				table.insert(tops, p)
				base += p.chance
				star += p.star and p.chance or 0
			end
		end
		at = math.min(at, #tops)
		feature(d)
		local own, have = purse(d)
		seals.Text, pearls.Text = Format.num(own), Format.num(have)
		for i, b in ipairs(Gate.Banners) do
			local t = tabs[i]
			local on = b == banner
			if t.on ~= on or not t.home then
				t.on, t.home = on, u2(0, on and 34 or 22, 0, HOME + (i - 1) * STEP)
				t.st.Color, t.st.Thickness = on and WHITE or rgb(120, 124, 160), on and 3 or 1.5
				K.tween(t.dim, 0.25, { BackgroundTransparency = on and 1 or 0.55 })
				K.tween(t.f, 0.45 + i * 0.07, { Position = t.home }, Enum.EasingStyle.Quint)
			end
			local id = Gate.Star(b, now)
			local first = Gate.Pool(b, now)[1]
			local l = look(id and { guardian = id } or first, d)
			if t.shown ~= l.id then
				t.shown = l.id
				t.v.set(l.model)
			end
		end
		sky.Image, sky.ImageColor3 = STILL[banner.sky], WHITE:Lerp(banner.c, 0.3)
		name.Text, line.Text = banner.name, banner.line
		mark.Text, mark.TextColor3 = MARKS[banner.id] or "", banner.c:Lerp(WHITE, 0.35)
		if banner.id == "limited" then
			local _, ends, after = Gate.LimitedNow(now)
			tagL.Text = "Leaves in " .. Menus5.Left(ends - now) .. ", then " .. Config.Guardians[Config.GuardianIndex[after]].name
		else
			tagL.Text = banner.id == "sovereign" and "The highest banner, always open" or "Always open"
		end
		for i, row in ipairs(rows) do
			local p = tops[i]
			row.f.Visible = p ~= nil
			if p then
				local l = look(p, d)
				local r = Config.Rarities[l.rarity]
				local on = i == at
				row.t.Text, row.t.TextColor3 = l.name, on and WHITE or r.color:Lerp(WHITE, 0.45)
				row.dot.ImageColor3, row.tick.BackgroundColor3 = p.star and GOLD or r.color, r.color
				row.p.Text = percent(p.chance)
				row.f.BackgroundColor3 = on and r.color:Lerp(INK, 0.35) or rgb(24, 20, 48)
				row.f.BackgroundTransparency = on and 0.1 or 0.4
			end
		end
		local n = where.n
		K.tween(fill, 0.5, { Size = UDim2.fromScale(math.clamp((n + 1) / banner.pity, 0.01, 1), 1) })
		fillG.Color = ColorSequence.new(banner.c, GOLD)
		pityL.Text = n + 1 >= banner.pity and "The next one is certain!" or "Certain within " .. banner.pity - n .. " draws"
		pityN.Text = n .. " / " .. banner.pity
		local starName = banner.star and Config.Guardians[Config.GuardianIndex[Gate.Star(banner, now)]].name
		sure.Text = (starName and (where.sure and "Your next top prize is " .. starName .. " for certain. " or math.floor(star / base * 100 + 0.5) .. "% of the top prizes are " .. starName .. "; if yours is not, the next one is. ") or "Then it is " .. banner.promise .. ". ")
			.. "Ten draws bring something Epic or better."
		for count, b in pairs({ [1] = one, [10] = ten }) do
			local use, cost = Gate.Price(banner, count, own)
			b.seals(use)
			b.pearls(cost)
			if not (count == 10 and os.clock() - asked < 3.8) then
				b.set("DRAW x" .. count, cost > have and rgb(158, 158, 176) or PALE)
			end
		end
		if odds.shade.Visible then
			odds.title.Text = banner.name .. ": every chance"
			local sum, sumNow = 0, 0
			for i, row in ipairs(lines) do
				local o = chances[i]
				row.f.Visible = o ~= nil or i == #chances + 1
				if o then
					local l = look(o.item, d)
					sum += o.item.chance
					sumNow += o.chance
					row.t.Text = l.name
					row.p.Text, row.q.Text = percent(o.item.chance), percent(o.chance)
					row.t.TextColor3 = l.rarity and Config.Rarities[l.rarity].color:Lerp(WHITE, 0.3) or WHITE
					row.f.BackgroundColor3 = o.item.top and rgb(88, 62, 24) or o.item.epic and rgb(62, 38, 104) or rgb(34, 30, 64)
				elseif i == #chances + 1 then
					row.t.Text, row.p.Text, row.q.Text, row.t.TextColor3 = "Together", percent(math.floor(sum * 1000 + 0.5) / 1000), percent(math.floor(sumNow * 1000 + 0.5) / 1000), C.gold
					row.f.BackgroundColor3 = rgb(10, 8, 24)
				end
			end
			rules.Text = "One draw costs " .. banner.cost .. " Spirit Seal" .. (banner.cost > 1 and "s" or "") .. " or " .. banner.cost * Gate.PerSeal .. " Moon Pearls and always gives exactly one thing from this list.\n\n"
				.. "The gold ones: " .. percent(base) .. " together. From draw " .. banner.soft .. " without one, that climbs with every draw, and draw " .. banner.pity .. " is " .. banner.promise .. " for certain. Now: " .. n .. " without.\n\n"
				.. (starName and "If a gold one is not " .. starName .. ", the next gold one is." .. (banner.id == "limited" and " This holds when the weeks change: then it is the limited guardian of that time." or "") .. "\n\n" or "")
				.. "At the latest every tenth draw is a violet or a gold one.\n\nThe counts are kept when you leave.\n\n"
				.. (banner.kind == "summon" and "Three of the same summon can be fused into a Gilded one.\n\n" or "A second copy becomes a star: +" .. math.floor(Config.Gate.star * 100 + 0.5) .. "% to its strength, up to " .. Config.Gate.maxStars .. " stars. After that a copy gives " .. Config.Gate.full.souls .. " Souls and " .. Config.Gate.full.relics .. " Relics.\n\n")
				.. (banner.kind == "summon" and "" or "A jewel's kind (1 of " .. #Talismans.Slots .. "), its powers (of " .. #Talismans.LineOrder .. ") and from Legendary up its soul (1 of " .. #Talismans.Souls .. ") are all equally likely.\n\n")
				.. "Seals go before Pearls, and what you earned goes before what you bought." .. (State.restricted and "\n\nPaid random items are not offered where you live. Seals and Pearls you earn by playing work as usual." or "")
		end
	end
	function w.pick(i)
		w.tab = i
		banner = Gate.Banners[i]
		at, turnAt, asked, w.pickedAt = 1, os.clock() + 9, 0, os.clock()
		if State.data then
			w.refresh(State.data)
		end
		if w.frame.Visible and w.seen then
			enter(false)
		end
	end
	w.tab = 1
	w.live = true
	local a = 0
	RunService.RenderStepped:Connect(function(dt)
		if not w.frame.Visible then
			w.seen = false
			return
		end
		if not w.seen then
			w.seen = true
			w.pickedAt = os.clock()
			enter(true)
			preload()
		end
		a += dt
		kick *= math.exp(-2.4 * dt)
		spread += (1 - spread) * (1 - math.exp(-3 * dt))
		for _, q in ipairs(turns) do
			q.a = (q.a + q.v * dt * (1 + 16 * kick)) % 360
			q.im.Rotation = q.a
		end
		sky.Position = UDim2.fromScale(0.5 + math.sin(a * 0.05) * 0.02, 0.5 + math.cos(a * 0.04) * 0.02)
		glow.ImageTransparency = 0.24 + 0.08 * math.sin(a * 1.3)
		for _, m in ipairs(motes) do
			local y = (m.k + a * m.v) % 1
			m.im.Position = UDim2.fromScale(m.x + math.sin(a * 0.6 + m.k * 9) * 0.015, 1.02 - y * 1.04)
			m.im.Size = UDim2.fromOffset(m.s, m.s)
			m.im.ImageTransparency = 0.2 + 0.8 * math.abs(y * 2 - 1)
		end
		for _, g in ipairs(glass) do
			local t = g.a + a * g.v
			local out = spread * (1 + 0.05 * math.sin(a * 0.9 + g.k))
			g.im.Position = u2(HX, math.cos(t) * g.rx * out, HY, math.sin(t) * g.ry * out + math.sin(a * 0.7 + g.k * 2) * 10)
			g.im.Rotation = g.k * 40 + a * (10 + g.k % 4 * 6)
			g.im.Size = UDim2.fromOffset(g.px * (0.3 + 0.7 * math.abs(math.cos(a * 0.8 + g.k))), g.px)
		end
		-- light runs over the blades now and then
		for i, b in ipairs({ one, ten }) do
			b.gleam.Position = u2((a * 0.45 + 0.12 * (2 - i)) % 2.2, -40, 0.5, 0)
		end
		spark.Rotation = a * 60
		spark.ImageTransparency = 0.25 + 0.25 * math.sin(a * 5)
		if not w.isForm then
			vp.spin(math.sin(a * 0.7) * 0.7)
		end
		if os.clock() > turnAt and #tops > 1 and not banner.star and not odds.shade.Visible and State.data then
			turnAt = os.clock() + 9
			at = at % #tops + 1
			feature(State.data)
		end
	end)
end

-- The Pearl Shop -----------------------------------------------------------------------------------------------------------
local function buildShop()
	local w = Menus.Window("Pearls", "Pearl Shop", "Pearl", rgb(92, 112, 220), UDim2.fromOffset(960, 600))
	K.button({ Parent = w.head, Size = UDim2.fromOffset(170, 44), Position = u2(1, -74, 0.5, 0), AnchorPoint = Vector2.new(1, 0.5), Color = C.green, Text = "Free Pearls", TextSize = 21, OnClick = function()
		Menus.Open("FreePearls")
	end }).frame.Name = "Free"
	local have = K.label(w.head, "", 24, u2(1, -540, 0, 0), u2(0, 280, 1, 0), WHITE, RIGHT, 3)
	local s = Menus.Scroll(w.body, u2(1, 0, 1, -30))
	new("UIGridLayout", { CellSize = UDim2.fromOffset(292, 132), CellPadding = UDim2.fromOffset(11, 11), SortOrder = Enum.SortOrder.LayoutOrder, Parent = s })
	local foot = K.label(w.body, "Moon Pearls come from daily and weekly quests, the daily chest, new islands, realm lords, goals, the season and the Quiet Garden.", 16, u2(0, 4, 1, -26), u2(1, -8, 0, 26), C.soft, nil, 1.5)
	foot.TextWrapped = true
	local function card(order, key, c)
		local f = new("Frame", { Name = key, BackgroundColor3 = c:Lerp(C.deep, 0.64), LayoutOrder = order, Parent = s })
		K.corner(f, 16)
		K.stroke(f, c, 2.5)
		K.gradient(f, WHITE, rgb(160, 160, 196))
		local t = K.label(f, "", 19, u2(0, 88, 0, 5), u2(1, -94, 0, 26), c:Lerp(WHITE, 0.45), LEFT, 2.5)
		local note = K.label(f, "", 16, u2(0, 88, 0, 31), u2(1, -94, 0, 50), C.ivory, LEFT, 1.5)
		local b = K.button({ Parent = f, Size = UDim2.fromOffset(150, 42), Position = u2(1, -8, 1, -7), AnchorPoint = Vector2.new(1, 1), Color = C.green, Text = "", TextSize = 21 })
		b.frame.Name = "Buy"
		local left = K.label(f, "", 16, u2(0, 10, 1, -44), u2(0, 118, 0, 32), C.soft, LEFT, 1.5)
		return { f = f, t = t, note = note, b = b, left = left }
	end
	local top = card(1, "topup", ROSE)
	Art(top.f, "pearl", 76, u2(0, 8, 0, 8))
	top.t.Text, top.note.Text = "More Moon Pearls", "In the Store, for Robux. Twice as many the first time"
	top.b.set("STORE", ROSE)
	K.press(top.b.frame, function()
		Menus.Open("Store")
	end)
	local coin = card(2, "coin", C.gold)
	Art(coin.f, "seal", 76, u2(0, 8, 0, 8))
	coin.t.Text, coin.note.Text = "Spirit Seal for Coins", "The price grows with your road and starts again every day"
	K.press(coin.b.frame, function()
		State.Request("BuySeal")
	end)
	local rest = card(3, "garden", rgb(150, 170, 255))
	Art(rest.f, "Rebirth", 72, u2(0, 10, 0, 10))
	rest.t.Text = "Quiet Garden"
	rest.note.Text = "+" .. Config.Gate.rest.pearls .. " Pearls for every " .. Config.Gate.rest.seconds // 60 .. " minutes of rest"
	K.press(rest.b.frame, function()
		if State.Request("Rest") then
			Menus.Close()
		end
	end)
	local cards, sureOf, sureAt = {}, nil, 0
	for i, def in ipairs(Gate.Shop) do
		local c = card(3 + i, def.key, def.c)
		c.t.Text, c.note.Text = def.name, def.text
		if def.contract then
			c.vp = K.viewport(c.f, nil, UDim2.fromOffset(84, 88), u2(0, 3, 0, 4), nil, { side = 0.35 })
		else
			Art(c.f, def.icon, 72, u2(0, 10, 0, 10), nil, def.c)
		end
		c.b.label.Size, c.b.label.Position = u2(1, -52, 0.72, 0), u2(0.5, 18, 0.52, 0)
		c.pearl = Art(c.b.face, "pearl", 34, u2(0, 7, 0.5, 0), Vector2.new(0, 0.5))
		K.press(c.b.frame, function()
			if def.price >= 1000 and c.can and not (sureOf == def.key and os.clock() - sureAt < 4) then
				sureOf, sureAt = def.key, os.clock()
				w.refresh(State.data)
				task.delay(4.1, function()
					if w.frame.Visible then
						w.refresh(State.data)
					end
				end)
				return
			end
			sureOf = nil
			State.Request("PearlShop", def.key)
		end)
		cards[i] = c
	end
	function w.refresh(d)
		local now = State.Now()
		local day = math.floor(now / 86400)
		have.Text = Format.num(d.pearls + d.pearlsPaid) .. " Pearls"
		top.f.Visible = false
		for _, o in ipairs(State.store) do
			top.f.Visible = top.f.Visible or string.sub(o.key, 1, 6) == "pearls"
		end
		local left = Config.Gate.coins.perDay - (d.sealShop.day == day and d.sealShop.n or 0)
		local price = Formulas.sealPrice(d, now)
		coin.b.set(left > 0 and Format.num(price) .. " Coins" or "TOMORROW", left > 0 and d.coins >= price and C.green or C.grey)
		coin.left.Text = left > 0 and left .. " left today" or ""
		rest.left.Text = (d.rest.day == day and d.rest.n or 0) .. " / " .. Config.Gate.rest.perDay .. " today"
		rest.b.set(me:GetAttribute("Resting") and "RESTING" or "GO REST", me:GetAttribute("Resting") and C.grey or C.blue)
		local bought = d.pearlShop.day == day and d.pearlShop.n or {}
		for i, def in ipairs(Gate.Shop) do
			local c = cards[i]
			local id = def.contract and (def.contract == "LIMITED" and Gate.LimitedNow(now) or def.contract)
			local own = def.perk and d.perks[def.perk] or id and Formulas.stars(d, id) >= Config.Gate.maxStars
			local gone = def.perDay and (bought[def.key] or 0) >= def.perDay
			local money = d.pearls + (def.random and State.restricted and 0 or d.pearlsPaid)
			c.can = not own and not gone and money >= def.price
			c.pearl.Visible = not own and not gone
			c.b.set(own and "YOURS" or gone and "TOMORROW" or sureOf == def.key and os.clock() - sureAt < 4 and "SURE?" or Format.num(def.price), c.can and (sureOf == def.key and C.gold or C.green) or C.grey)
			c.left.Text = def.perDay and not gone and def.perDay - (bought[def.key] or 0) .. " left today" or ""
			if id then
				if c.shown ~= id then
					c.shown = id
					c.vp.set(Assets.Guardians:FindFirstChild(id))
				end
				c.t.Text = Config.Guardians[Config.GuardianIndex[id]].name
				c.note.Text = Formulas.ownsGuardian(d, id) and "One more star for it, without a draw" or "Yours at once, without a draw"
			end
		end
	end
	w.live = true
end

-- Everywhere Moon Pearls are to be had for nothing, what is left there, and the way -------------------------------------------
local FREE = {
	sign = { "Daily", "Sign in", "Daily Rewards and the festival, one tap a day", "Daily" },
	daily = { "Quests", "Daily quests", "Five quests, and a chest after each of them", "Quests", 1 },
	road = { "Bag", "The traveller's chest", "Clear " .. Config.Road.every .. " islands, up to " .. Config.Road.perDay .. " times a day", "Realms" },
	rest = { "Rebirth", "Quiet Garden", Config.Gate.rest.pearls .. " Pearls for every " .. Config.Gate.rest.seconds // 60 .. " minutes of rest", "" },
	weekly = { "Quests", "Weekly quests", "Four quests and the chest of the week", "Quests", 2 },
	month = { "Quests", "Quest of the month", "Seven tasks and a treasure", "Quests", 3 },
	season = { "Season", "Season", "On steps 10, 30 and 50 of every season", "Season" },
	rank = { "Titles", "Rank", "On every " .. Config.RankPearls.every .. "th rank, for ever", "Season" },
	islands = { "Realms", "New islands", Config.Gate.island .. " for each, " .. Config.Gate.lord .. " more for a realm's lord", "Realms" },
	goals = { "Chest", "Goals of the long road", "One after the other, from the Frostfall Tundra on", "Guide" },
}
local function buildFree()
	local w = Menus.Window("FreePearls", "Free Moon Pearls", "Pearl", rgb(92, 112, 220), UDim2.fromOffset(760, 560))
	K.button({ Parent = w.head, Size = UDim2.fromOffset(150, 44), Position = u2(1, -74, 0.5, 0), AnchorPoint = Vector2.new(1, 0.5), Color = ROSE, Text = "Pearl Shop", TextSize = 21, OnClick = function()
		Menus.Open("Pearls")
	end }).frame.Name = "Shop"
	local top = K.label(w.body, "", 23, u2(0, 6, 0, 0), u2(1, -12, 0, 32), C.gold, LEFT, 2.5)
	local s = Menus.Scroll(w.body, u2(1, 0, 1, -40), u2(0, 0, 0, 38))
	K.list(s, nil, 8)
	local rows = {}
	local function go(def)
		if def[4] == "" then
			if State.Request("Rest") then
				Menus.Close()
			end
		else
			Menus.Open(def[4])
			if def[5] and Menus.current then
				Menus.current.pick(def[5])
			end
		end
	end
	function w.refresh(d)
		local sum = 0
		for i, x in ipairs(Live.Free(d, State.Now())) do
			local def, r = FREE[x.key], rows[x.key]
			if not r then
				r = Menus.Row(s, i, def[1], x.today and rgb(44, 78, 124) or nil)
				r.frame.Name = x.key
				r.title.Text, r.sub.Text = def[2], def[3]
				r.title.Size, r.sub.Size = u2(1, -330, 0, 30), u2(1, -330, 0, 26)
				r.n = K.label(r.frame, "", 24, u2(1, -262, 0, 0), u2(0, 112, 1, 0), PEARL, RIGHT, 2.5)
				Art(r.frame, "Pearl", 30, u2(1, -148, 0.5, 0), Vector2.new(0, 0.5))
				r.btn.frame.Size = UDim2.fromOffset(100, 52)
				K.press(r.btn.frame, function()
					go(def)
				end)
				rows[x.key] = r
			end
			r.n.Text = "+" .. Format.num(x.left)
			r.btn.set(x.left > 0 and "GO" or "DONE", x.left > 0 and C.green or C.grey)
			sum += x.today and x.left or 0
		end
		top.Text = sum > 0 and "Still free today: " .. Format.num(sum) .. " Moon Pearls" or "Everything of today is yours. More tomorrow!"
	end
	w.live = true
end

function Menus7.Start()
	buildBanner()
	buildFree()
	buildShop()
end

return Menus7
