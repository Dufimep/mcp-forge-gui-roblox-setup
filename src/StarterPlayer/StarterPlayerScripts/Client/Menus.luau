-- StarterPlayer.StarterPlayerScripts.Client.Menus (ModuleScript)
-- Window system plus Guardians, Awaken, Beasts, Realms, Rebirth and Titles.
local GuiService = game:GetService("GuiService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage.Shared.Config)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Format = require(ReplicatedStorage.Shared.Format)
local State = require(script.Parent.State)
local Sound = require(script.Parent.Sound)
local K = require(script.Parent.UIKit)
local FormView = require(script.Parent.FormView)
local Gate = require(ReplicatedStorage.Shared.Gate)
local Forge = require(ReplicatedStorage.Shared.Forge)
local Moves = require(ReplicatedStorage.Shared.Moves)
local Shine = require(script.Parent.Shine)
local C, new = K.C, K.new

local Menus = { windows = {}, current = nil }
local root
local Assets = ReplicatedStorage:WaitForChild("Assets")
local rgb = Color3.fromRGB

local function u2(a, b, c, d)
	return UDim2.new(a, b, c, d)
end

local function blur(on)
	local b = Lighting:FindFirstChild("MenuBlur")
	if b then
		-- a full-screen blur is dear on a phone; the window stands out well enough without it
		on = on and (State.lite or 0) == 0
		b.Enabled = on or b.Enabled and b.Size > 0
		K.tween(b, 0.2, { Size = on and 14 or 0 })
	end
end
Menus.Blur = blur
-- the screen of the fight goes away while a window is open
local function field(on)
	State.Emit("Field", on)
	GuiService.TouchControlsEnabled = on -- the stick and JUMP lay over the pages
end


function Menus.Close()
	local w = Menus.current
	if not w then
		return
	end
	Menus.current = nil
	if w.closed then
		w.closed()
	end
	blur(false)
	field(true)
	Sound.Play("shut")
	w.scale.Scale = 1
	local tw = K.tween(w.scale, 0.2, { Scale = 0.999 })
	if w.go then
		w.go()
	else
		K.sweep(true)
	end
	tw.Completed:Connect(function(s)
		if s == Enum.PlaybackState.Completed and Menus.current ~= w then
			w.frame.Visible = false
		end
	end)
end

function Menus.Open(name, arg, fromPad)
	if name == "Relics" then -- what Relics pay for is made in the Workshop of the Forge
		name, arg = "Forge", "work"
	end
	local w = Menus.windows[name]
	if not w or not State.data or State.forging then
		return
	end
	if Menus.current == w and not arg then
		Menus.Close()
		return
	end
	if Menus.current ~= w then
		Sound.Play(name == "All" and "open" or "page")
	end
	if Menus.current and Menus.current ~= w then
		Menus.current.frame.Visible = false
		if Menus.current.closed then
			Menus.current.closed()
		end
	end
	local was = Menus.current
	K.setMood(State.look and State.look.name)
	Menus.current = w
	w.scale.Scale = 1
	w.fromPad = fromPad == true
	w.arg = arg or w.arg
	w.frame.Visible = true
	blur(true)
	field(false)
	w.count(State.data)
	if w.refresh then
		w.refresh(State.data)
	end
	w.come(was)
end

-- A titled window. Returns { frame, body, refresh = fn }.
local SIGN = { Guardians = "Guardians", Awaken = "Awaken", Beasts = "Beasts", Realms = "Realms", Rebirth = "Rebirth", Titles = "Medal", Quests = "Quests", Daily = "Daily", Gifts = "Gifts", Settings = "Settings", Codes = "Codes", Store = "Store", Party = "Party", Techniques = "Techniques", Summons = "Summons", Forge = "Forge", Season = "Season", Duel = "Duel", Pearls = "Pearl", FreePearls = "Pearl", Admin = "Crown", Fuse = "Summons", Guide = "Quests" }
local MID, WHITE = Vector2.new(0.5, 0.5), Color3.new(1, 1, 1)
-- beside a narrow page stands who fights beside you: one figure for all windows
local guest
local function visit(w, back)
	local d = State.data
	local def = Config.Guardians[Config.GuardianIndex[d.guardian]]
	if not guest then
		local at = new("Frame", { Name = "Guest", BackgroundTransparency = 1, Size = UDim2.fromOffset(760, 760), AnchorPoint = MID, ZIndex = 3 })
		guest = { at = at, ring = K.wear(K.art(at, "ring", UDim2.fromScale(0.74, 0.74), UDim2.fromScale(0.5, 0.5), MID, nil, 0.05, 1), "ImageColor3", "glow") }
		guest.vp = K.viewport(at, nil, UDim2.fromScale(1, 1), nil, nil, { side = 0.5, zoom = 1.02 })
		guest.vp.frame.ZIndex = 2
		RunService.RenderStepped:Connect(function()
			if Menus.current and Menus.current.guest then
				local now = os.clock()
				guest.ring.Rotation = now * 9 % 360
				guest.vp.spin(-0.35 + math.sin(now * 0.7) * 0.12)
				guest.vp.frame.Position = UDim2.fromOffset(0, math.sin(now * 1.5) * 6)
			end
		end)
	end
	guest.at.Parent, guest.at.Position = back, u2(1, w.shift and -130 or -178, 0.5, 34)
	if guest.id ~= d.guardian then
		guest.id = d.guardian
		guest.vp.set(Assets.Guardians:FindFirstChild(def.look or def.id))
	end
	K.enter(guest.at, 460, 0, 0.7, 0.12)
	K.pop(guest.ring, 0.7, 0.2, 0.3)
end
function Menus.Window(name, title, icon, color, size)
	local f = new("Frame", { Name = name, BackgroundTransparency = 1, Size = size, Position = u2(0.5, 0, 0.5, -4), AnchorPoint = MID, Visible = false, Active = true, Parent = root })
	-- the whole screen behind it is the painted sky of the island you stand on; ink runs in from the left, where the words are
	local back = new("Frame", { Name = "Back", Active = true, BackgroundColor3 = C.ink, Size = UDim2.fromScale(1, 1), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = MID, ZIndex = -5, ClipsDescendants = true, Parent = f })
	local sky = K.sky(back)
	local shade = K.wear(new("Frame", { Name = "Shade", Size = UDim2.fromScale(1, 1), ZIndex = 2, Parent = back }), "BackgroundColor3", "ink")
	local tint = new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(0.3, 0.58), NumberSequenceKeypoint.new(0.62, 0.86), NumberSequenceKeypoint.new(1, 0.94) }), Rotation = 12, Parent = shade })
	-- and a little at the foot, so that small words stand on it
	local low = K.wear(new("Frame", { Name = "Low", Size = UDim2.fromScale(1, 0.34), Position = UDim2.fromScale(0, 0.66), ZIndex = 2, Parent = back }), "BackgroundColor3", "ink")
	new("UIGradient", { Transparency = NumberSequence.new(1, 0.35), Rotation = 90, Parent = low })
	local head = new("Frame", { Name = "Head", BackgroundTransparency = 1, Size = u2(1, 0, 0, 64), Position = u2(0.5, 0, 0, 0), AnchorPoint = Vector2.new(0.5, 0), Parent = f })
	local swash = K.wear(K.art(head, "band", UDim2.fromOffset(470, 92), u2(0, -46, 0.5, 2), Vector2.new(0, 0.5), nil, 0, 0), "ImageColor3", "main")
	swash.Rotation = -2
	local headIcon = K.icon(head, SIGN[name] or "Star", UDim2.fromOffset(74, 74), u2(0, 52, 0.5, 2), MID)
	headIcon.Rotation = -8
	local t = K.label(head, title, 31, u2(0, 102, 0, -1), u2(0.5, -102, 1, 0), WHITE, Enum.TextXAlignment.Left, 2)
	t.TextWrapped = false
	local x = new("TextButton", { Name = "Close", Text = "", BackgroundTransparency = 1, Size = UDim2.fromOffset(58, 58), Position = u2(1, 4, 0.5, 2), AnchorPoint = Vector2.new(1, 0.5), Parent = head })
	K.wear(K.art(x, "disc", u2(1, 5, 1, 7), u2(0.5, 0, 0.5, 3), MID), "ImageColor3", "ink")
	K.art(x, "disc", UDim2.fromScale(1, 1), UDim2.fromScale(0.5, 0.5), MID, C.ivory)
	K.glyph(x, "x", 34, UDim2.fromScale(0.5, 0.5), MID, rgb(255, 86, 96))
	K.press(x, Menus.Close)
	-- the money is told where it is spent
	local purse = new("Frame", { Name = "Purse", BackgroundTransparency = 1, Size = UDim2.fromOffset(320, 40), Position = u2(1, -74, 0.5, 2), AnchorPoint = Vector2.new(1, 0.5), Parent = head })
	K.list(purse, Enum.FillDirection.Horizontal, 26, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)
	local function coin(id, order)
		local p = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(122, 36), LayoutOrder = order, Parent = purse })
		K.wear(K.cut(p, "pill", UDim2.fromScale(1, 1), nil, nil, nil, 0.18), "ImageColor3", "ink")
		local pic = K.icon(p, id, UDim2.fromOffset(48, 48), u2(0, 6, 0.5, -1), MID)
		if id == "Pearl" then -- where they are to be had for free
			K.press(new("TextButton", { Name = "Free", Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 3, Parent = p }), function()
				Menus.Open("FreePearls")
			end)
		end
		return K.label(p, "", 20, u2(0, 30, 0, 0), u2(1, -46, 1, 0), nil, Enum.TextXAlignment.Right, 0), pic
	end
	local a, aPic = coin("Pearl", 1)
	local b, bPic = coin("Coin", 2)
	local had = {}
	local function count(d)
		if f.Visible then
			for _, e in ipairs({ { "coins", b, bPic }, { "pearls", a, aPic } }) do
				local now = d[e[1]] + (e[1] == "pearls" and d.pearlsPaid or 0)
				if had[e[1]] ~= now then
					e[2].Text = Format.num(now)
					if had[e[1]] then
						K.pop(e[3], 0.4, 0, 1.5)
					end
					had[e[1]] = now
				end
			end
		end
	end
	State.On("Stats", count)
	-- the head runs from one edge of the screen to the other, whatever the size of the page
	local w
	local function wide()
		local s = root.AbsoluteSize / root:FindFirstChildOfClass("UIScale").Scale
		local dx = -(w and w.shift or 0)
		back.Size, back.Position = UDim2.fromOffset(s.X + 60, s.Y + 60), u2(0.5, dx, 0.5, 4)
		head.Size, head.Position = UDim2.fromOffset(s.X - 44, 64), u2(0.5, dx, 0.5, 8 - s.Y / 2)
	end
	root:GetPropertyChangedSignal("AbsoluteSize"):Connect(wide)
	wide()
	local body = new("Frame", { Name = "Body", BackgroundTransparency = 1, Size = u2(1, 0, 1, -76), Position = UDim2.fromOffset(0, 72), Parent = f })
	-- how it comes in: under the strokes of the brush, then title, words and page one after the other
	local turn = 0
	local function bare(v)
		back.Visible, body.Visible, head.Visible = v, v, v and not w.headless
	end
	local function come(was)
		turn += 1
		local mine, from = turn, Menus.from
		Menus.from = nil
		if not w.own then
			sky.set(K.mood.name)
		end
		if w.come2 then
			return w.come2(was, from)
		end
		K.sweep(false, w.own and { K.Moods[sky.name].pop, K.Moods[sky.name].main, K.Moods[sky.name].ink })
		bare(false)
		if was and was ~= w then -- the old page stays until the strokes have closed over it
			was.frame.Visible = true
		end
		task.delay(K.COVER, function()
			if was and was ~= w and Menus.current ~= was then
				was.frame.Visible = false
			end
			if mine ~= turn then
				return
			end
			bare(true)
			sky.box.Size, sky.box.Position = UDim2.fromScale(1.24, 1.24), UDim2.fromScale(-0.12, -0.12)
			K.tween(sky.box, 1.1, { Size = UDim2.fromScale(1, 1), Position = UDim2.new() }, Enum.EasingStyle.Quint)
			K.enter(swash, -560, 0, 0.42, 0.02)
			if from and from.Parent then
				K.fly(from, headIcon)
			else
				K.pop(headIcon, 0.5, 0.1)
			end
			K.enter(t, -90, 0, 0.45, 0.12)
			K.fade(t, 0.25, 0.12)
			K.enter(purse, 0, -80, 0.5, 0.16, Enum.EasingStyle.Back)
			x.Rotation = -200
			TweenService:Create(x, TweenInfo.new(0.6, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0, false, 0.16), { Rotation = 0 }):Play()
			K.pop(x, 0.45, 0.16)
			K.enter(body, 0, 70, 0.5, 0.04)
			if w.guest then
				visit(w, back)
			end
			for i, b in ipairs(w.words or {}) do
				K.enter(b.word, -120, 0, 0.42, 0.1 + i * 0.05, Enum.EasingStyle.Back)
				K.fade(b.word, 0.2, 0.1 + i * 0.05)
			end
			if w.deal then
				w.deal()
			end
			if w.came then
				w.came()
			end
		end)
	end
	RunService.RenderStepped:Connect(function(dt)
		if f.Visible and back.Visible and not w.headless then
			sky.step(os.clock(), dt)
		end
	end)
	w = { guest = size.X.Scale == 0 and size.X.Offset < 780, come = come, wide = wide, dome = sky, swash = swash, bare = bare, shade = shade, low = low, name = name, frame = f, body = body, head = head, title = t, icon = headIcon, back = back, tint = tint, purse = purse, count = count, scale = new("UIScale", { Parent = f }) }
	Menus.windows[name] = w
	return w
end

function Menus.Scroll(parent, size, pos, pad)
	local s = new("ScrollingFrame", { BackgroundTransparency = 1, Size = size, Position = pos or UDim2.new(), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 8, ScrollBarImageColor3 = C.ivory, ScrollingDirection = Enum.ScrollingDirection.Y, Parent = parent })
	K.pad(s, 6, 6, 14, 6)
	return s
end
local Scroll = Menus.Scroll

-- Buttons across the top of a window body that switch pages.
-- The pages of a window: words down the left side, the open one painted over with a stroke of the brush
function Menus.Tabs(w, names, colors, onPick, width)
	local row = new("Frame", { BackgroundTransparency = 1, Size = u2(1, 0, 0, 44), Parent = w.body })
	local side = w.frame ~= nil
	local list = side and new("Frame", { Name = "Tabs", BackgroundTransparency = 1, Size = u2(0, 200, 1, 0), Position = UDim2.fromOffset(-212, 26), Parent = w.body }) or row
	K.list(list, side and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal, side and 8 or 10, Enum.HorizontalAlignment.Left)
	if side then
		local top = math.max(0, w.frame.Size.Y.Offset / 2 - 240) -- right under the head
		w.body.Position, w.body.Size = UDim2.fromOffset(0, top), u2(1, 0, 1, -top - 4)
		w.frame.Position = u2(0.5, 96, 0.5, -4)
		w.shift = 96
		w.wide()
	end
	local buttons, words = {}, {}
	local function pick(i)
		local was = w.tab
		w.tab = i
		for k, b in ipairs(buttons) do
			b.set(names[k], k == i and colors[k] or C.grey)
		end
		for k, t in ipairs(words) do
			local on = k == i
			t.word.TextColor3, t.size.MaxTextSize = on and WHITE or rgb(236, 230, 252), on and 29 or 23
			t.light.Visible = on
			if on and was ~= i then
				t.light.Size, t.light.ImageRectSize = UDim2.new(0, 0, 1, 14), Vector2.new(0, t.high)
				K.tween(t.light, 0.32, { Size = u2(1, 40, 1, 14), ImageRectSize = Vector2.new(1024, t.high) }, Enum.EasingStyle.Quint)
				K.pop(t.word, 0.36, 0, 0.72)
			end
		end
		onPick(i)
		if side and was and was ~= i then -- the page turns in from the side it lies on
			for _, p in ipairs(w.body:GetChildren()) do
				if p ~= list and p ~= row and p:IsA("GuiObject") and p.Visible then
					K.enter(p, 0, was < i and 90 or -90, 0.45, 0, Enum.EasingStyle.Back)
				end
			end
			if w.deal then
				w.deal()
			end
		end
	end
	w.words = words
	for i, n in ipairs(names) do
		if side then
			local b = new("TextButton", { Name = n, Text = "", BackgroundTransparency = 1, Size = UDim2.fromOffset(200, 50), LayoutOrder = i, Parent = list })
			local light = K.wear(K.art(b, "line", u2(1, 40, 1, 14), u2(0, -30, 0.5, 0), Vector2.new(0, 0.5), nil, 0, 0), "ImageColor3", i % 2 == 1 and "main" or "pop")
			light.Rotation = i % 2 == 0 and 2 or -2
			local l = K.label(b, n, 29, u2(0, 6, 0, 0), u2(1, -10, 1, 0), nil, Enum.TextXAlignment.Left, 2)
			l.TextScaled = true
			words[i] = { word = l, light = light, high = light.ImageRectSize.Y, size = l:FindFirstChildOfClass("UITextSizeConstraint") or new("UITextSizeConstraint", { MaxTextSize = 23, Parent = l }) }
			K.press(b, function()
				Sound.Play("tab")
				pick(i)
			end)
		else
			buttons[i] = K.button({ Parent = row, Size = UDim2.fromOffset(width or 150, 40), Color = C.grey, Text = n, TextSize = 21, LayoutOrder = i, OnClick = function()
				Sound.Play("tab")
				pick(i)
			end })
			buttons[i].frame.Name = n
		end
	end
	w.pick = pick
	return list
end
-- One stroke of a broad brush, for a line to stand on
function Menus.Stroke(f)
	K.wear(K.art(f, "row", u2(1, 24, 1, 6), u2(0.5, 4, 0.5, 0), MID, nil, 0.1, 0), "ImageColor3", "ink")
end
-- A row card with icon, two lines and a button.
function Menus.Row(parent, order, icon, color)
	local f = new("Frame", { BackgroundTransparency = 1, Size = u2(1, 0, 0, 80), LayoutOrder = order, Parent = parent })
	Menus.Stroke(f)
	local ic = K.icon(f, icon, UDim2.fromOffset(58, 58), u2(0, 10, 0.5, 0), Vector2.new(0, 0.5))
	local a = K.label(f, "", 22, u2(0, 78, 0, 8), u2(1, -250, 0, 30), nil, Enum.TextXAlignment.Left, 2.5)
	local b = K.label(f, "", 16, u2(0, 78, 0, 40), u2(1, -250, 0, 26), C.gold, Enum.TextXAlignment.Left, 2)
	local btn = K.button({ Parent = f, Size = UDim2.fromOffset(150, 52), Position = u2(1, -12, 0.5, 0), AnchorPoint = Vector2.new(1, 0.5), Color = C.green, Text = "", TextSize = 20 })
	return { frame = f, icon = ic, title = a, sub = b, btn = btn }
end
local Row = Menus.Row

-- A long name gets smaller letters instead of running out of its place
local function fit(label, size)
	label.TextScaled = true
	return new("UITextSizeConstraint", { MaxTextSize = size, Parent = label })
end

-- Guardians ------------------------------------------------------------------------------------------------
local function buildGuardians()
	local w = Menus.Window("Guardians", "Guardians", "Guardians", rgb(62, 132, 236), UDim2.fromOffset(1130, 610))
	w.own = true -- its sky is that of the guardian, not that of the island
	w.tint.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(0.3, 0.62), NumberSequenceKeypoint.new(0.62, 0.86), NumberSequenceKeypoint.new(1, 0.3) })
	w.tint.Rotation = 0
	-- the faces, down the left edge
	local grid = new("ScrollingFrame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(120, 540), Position = u2(0, K.isTouch() and -106 or -72, 0, 6), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 0, Parent = w.body })
	K.list(grid, Enum.FillDirection.Vertical, 8, Enum.HorizontalAlignment.Left)
	-- what else belongs to a guardian
	w.words = {}
	new("Folder", { Name = "Tabs", Parent = w.body })
	local strokes = {}
	for i, t in ipairs({ { "Attributes", nil, "Guardians" }, { "Awaken", "Awaken", "Awaken" }, { "Techniques", "Techniques", "Techniques" }, { "Weapon", "Forge", "Sword" }, { "Beasts", "Beasts", "Beasts" } }) do
		local b = new("TextButton", { Name = t[1], Text = "", BackgroundTransparency = 1, Size = UDim2.fromOffset(216, 54), Position = UDim2.fromOffset(20, 40 + (i - 1) * 64), Parent = w.body })
		if i == 1 then
			strokes[1] = K.art(b, "line", u2(1, 40, 1, 18), u2(0, -22, 0.5, 0), Vector2.new(0, 0.5), nil, 0, 0)
			strokes[1].Rotation = -2
		end
		local pic = K.icon(b, t[3], UDim2.fromOffset(i == 1 and 54 or 44, i == 1 and 54 or 44), u2(0, 20, 0.5, 0), MID)
		pic.Rotation = i % 2 == 0 and 5 or -6
		local word = K.label(b, t[1], i == 1 and 28 or 23, u2(0, 52, 0, 0), u2(1, -50, 1, 0), i == 1 and WHITE or rgb(236, 230, 252), Enum.TextXAlignment.Left, 2)
		w.words[i] = { word = word, pic = pic }
		if t[2] then
			K.press(b, function()
				Menus.from = pic
				Menus.Open(t[2])
			end)
		end
	end
	-- it stands in a ring drawn with one turn of the brush
	local flood = new("Frame", { Name = "Flood", BackgroundColor3 = WHITE, Size = UDim2.new(), Position = u2(0.5, -20, 0.5, 0), AnchorPoint = MID, ZIndex = -4, Visible = false, Parent = w.frame })
	K.round(flood)
	local ring = K.art(w.body, "ring", UDim2.fromOffset(600, 600), u2(0.5, -20, 0.5, -20), MID, WHITE, 0.08, 0)
	local halo = K.art(w.body, "glow", UDim2.fromOffset(900, 900), u2(0.5, -20, 0.5, -20), MID, WHITE, 0.35, 0)
	local spill = K.art(w.body, "splash", UDim2.fromOffset(300, 300), u2(0.5, -20, 0.5, -10), MID, WHITE, 1, 0)
	local vp = K.viewport(w.body, nil, UDim2.fromOffset(760, 700), u2(0.5, -20, 0, -86), Vector2.new(0.5, 0), { side = 0.35, zoom = 1.02 })
	local side = new("Frame", { BackgroundTransparency = 1, Size = u2(0, 340, 1, 0), Position = u2(1, -330, 0, 0), Parent = w.body })
	local under = K.art(side, "band", UDim2.fromOffset(430, 84), u2(0, -34, 0, 34), Vector2.new(0, 0.5), nil, 0, 0)
	under.Rotation = -2
	local name = K.label(side, "", 36, u2(0, 0, 0, 10), u2(1, 0, 0, 46), nil, Enum.TextXAlignment.Left, 2)
	fit(name, 36)
	local starsF = new("Frame", { BackgroundTransparency = 1, Size = u2(1, 0, 0, 34), Position = u2(0, 0, 0, 74), Parent = side })
	local gems = {}
	for i = 1, 8 do
		gems[i] = K.icon(starsF, "Star", UDim2.fromOffset(38, 38), UDim2.fromOffset(14 + (i - 1) * 32, 17), MID)
		gems[i].Rotation = i * 23 % 30 - 15
	end
	local rar = K.label(side, "", 19, u2(0, 0, 0, 108), u2(1, 0, 0, 24), nil, Enum.TextXAlignment.Left, 2)
	local lines = {}
	for i, t in ipairs({ { "Chi power", "Chi" }, { "Awaken", "Awaken" }, { "Ultimate", "Summon" } }) do
		local l = new("Frame", { BackgroundTransparency = 1, Size = u2(1, 0, 0, 42), Position = u2(0, 0, 0, 138 + (i - 1) * 46), Parent = side })
		K.art(l, "row", u2(1, 34, 1, 4), u2(0, -14, 0.5, 0), Vector2.new(0, 0.5), C.ink, 0.12, 0).Rotation = i % 2 == 0 and 0.6 or -0.6
		K.icon(l, t[2], UDim2.fromOffset(42, 42), u2(0, 12, 0.5, -1), MID).Rotation = -6
		K.label(l, t[1], 19, u2(0, 40, 0, 0), u2(0.5, 0, 1, 0), C.soft, Enum.TextXAlignment.Left, 0)
		lines[i] = K.label(l, "", 20, u2(0.3, 0, 0, 0), u2(0.7, -8, 1, 0), WHITE, Enum.TextXAlignment.Right, 0)
		lines[i].TextWrapped = false
	end
	local mult = new("TextLabel", { Visible = false, Parent = side })
	local moves = K.label(side, "", 18, u2(0, 0, 0, 282), u2(1, 0, 0, 50), rgb(214, 255, 150), Enum.TextXAlignment.Left, 2)
	moves.TextYAlignment = Enum.TextYAlignment.Top
	fit(moves, 18)
	local bond = K.bar(side, u2(1, 0, 0, 16), u2(0, 0, 0, 362), rgb(255, 112, 160), nil, 8)
	local bondL = K.label(side, "", 18, u2(0, 0, 0, 336), u2(1, 0, 0, 24), WHITE, Enum.TextXAlignment.Left, 2)
	local main = K.button({ Parent = side, Size = u2(1, 0, 0, 58), Position = u2(0, 0, 1, -140), Color = C.orange, Text = "" })
	local second = K.button({ Parent = side, Size = u2(1, 0, 0, 58), Position = u2(0, 0, 1, -74), Color = C.gold, Text = "Awaken", TextSize = 25, Icon = "Awaken" })
	local shownId, turned, power = nil, 0, 0
	RunService.RenderStepped:Connect(function(dt)
		if not w.frame.Visible then
			return
		end
		local now = os.clock()
		local k = math.clamp((now - turned) / 0.9, 0, 1)
		vp.spin(-2.4 * (1 - k) ^ 3 + math.sin(now * 0.7) * 0.14)
		vp.frame.Position = u2(0.5, -20, 0, -86 + math.sin(now * 1.5) * 5)
		ring.Rotation = now * 9 % 360 - 300 * (1 - k) ^ 4
		halo.ImageTransparency = 0.42 + math.sin(now * 1.9) * 0.08
		-- its strength is counted up
		if power > 0 then
			local e = 1 - (1 - math.clamp((now - turned - 0.15) / 0.7, 0, 1)) ^ 3
			lines[1].Text = "x" .. Format.num(e >= 1 and power or math.floor(power * e * 10) / 10)
		end
	end)
	-- another one steps forward: its colour floods the screen from where it stands, the ring is drawn anew, ink flies
	local function step(def, first)
		local m = K.Moods[K.skyFor(def.c2)]
		turned = os.clock()
		if first then
			w.dome.set(m.name)
		else
			flood.BackgroundColor3, flood.BackgroundTransparency, flood.Size, flood.Visible = m.main, 0, UDim2.new(), true
			K.tween(flood, 0.3, { Size = UDim2.fromOffset(1700, 1700) }, Enum.EasingStyle.Quad)
			local mine = turned
			task.delay(0.26, function()
				w.dome.set(m.name)
				if mine == turned then
					K.tween(flood, 0.35, { BackgroundTransparency = 1 }).Completed:Connect(function()
						flood.Visible = flood.BackgroundTransparency < 1
					end)
				end
			end)
		end
		ring.ImageColor3, halo.ImageColor3, spill.ImageColor3 = m.glow, m.glow, m.pop
		w.swash.ImageColor3, under.ImageColor3, strokes[1].ImageColor3, w.shade.BackgroundColor3 = m.main, m.main, m.pop, m.ink
		ring.Size = UDim2.fromOffset(260, 260)
		TweenService:Create(ring, TweenInfo.new(0.7, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0, false, 0.08), { Size = UDim2.fromOffset(600, 600) }):Play()
		spill.ImageTransparency, spill.Size, spill.Rotation = 0, UDim2.fromOffset(240, 240), turned * 90 % 360
		K.tween(spill, 0.7, { Size = UDim2.fromOffset(980, 980) }, Enum.EasingStyle.Quint)
		TweenService:Create(spill, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, 0.3), { ImageTransparency = 1 }):Play()
		K.pop(vp.frame, 0.55, 0.05, 0.55)
		K.enter(under, -480, 0, 0.42, 0.06)
		K.enter(name, 120, 0, 0.45, 0.12)
		K.fade(name, 0.25, 0.12)
		for i, g in ipairs(gems) do
			if g.Visible then
				K.pop(g, 0.42, 0.2 + i * 0.07, 2.6)
				K.fade(g, 0.12, 0.2 + i * 0.07)
			end
		end
		for i, l in ipairs(lines) do
			K.enter(l.Parent, 420, 0, 0.46, 0.1 + i * 0.06, Enum.EasingStyle.Back)
		end
		K.enter(rar, 160, 0, 0.42, 0.14)
		K.enter(moves, 160, 0, 0.42, 0.34)
		K.enter(main.frame, 420, 0, 0.5, 0.26, Enum.EasingStyle.Back)
		K.enter(second.frame, 420, 0, 0.5, 0.33, Enum.EasingStyle.Back)
		K.shine(second.frame, 0.95)
	end
	w.came = function()
		if w.def then
			for _, b in ipairs(grid:GetChildren()) do -- the one in hand is on the screen
				if b:IsA("TextButton") and b.LayoutOrder == w.def.index then
					grid.CanvasPosition = Vector2.new(0, math.max(0, b.AbsolutePosition.Y - grid.AbsolutePosition.Y + grid.CanvasPosition.Y - grid.AbsoluteSize.Y / 2))
				end
			end
			step(w.def, true)
		end
	end
	local function dress(def, r, d)
		rar.TextColor3 = r.color:Lerp(WHITE, 0.45)
		lines[3].Parent:FindFirstChildOfClass("TextLabel").Text = ""
		moves.Text = string.gsub(moves.Text, "^R[^\n]*\n", "")
		for i, g in ipairs(gems) do
			g.Visible = i <= math.min(r.order, 7)
		end
		power = Formulas.guardianMult(d, def.id)
		lines[2].Text = "+" .. Formulas.awakenLevel(d, def.id)
		lines[3].Text = Config.UltOf(def.id, Formulas.form(d, def.id)).name
		w.def = def
		if shownId ~= def.id then
			local first = shownId == nil or not w.back.Visible
			shownId = def.id
			step(def, first)
		end
	end
	local cards = {}
	local picked
	local function show(d)
		local stage = Formulas.form(d, Config.Guardians[picked].id)
		local def = Config.Form(Config.Guardians[picked].id, stage)
		local r = Config.Rarities[def.rarity]
		-- the owner's own: everybody else sees a shadow of its last form
		local kept = def.own and not Formulas.ownsGuardian(d, def.id)
		local figure = kept and def.looks[#def.looks].look or def.look or def.id
		if vp.shown ~= figure then
			vp.shown = figure
			vp.set(Assets.Guardians:FindFirstChild(figure))
		end
		vp.frame.ImageColor3 = kept and Color3.new(0, 0, 0) or Color3.new(1, 1, 1)
		name.Text = def.name
		rar.Text = def.rarity
		rar.TextColor3 = r.color
		dress(def, r, d)
		local lvl = Formulas.awakenLevel(d, def.id)
		local stars = Formulas.stars(d, def.id)
		mult.Text = "x" .. Format.num(Formulas.guardianMult(d, def.id)) .. " Chi" .. (lvl > 0 and ("   +" .. lvl) or "") .. (stars > 0 and "   Star " .. stars or "")
		local owned = Formulas.ownsGuardian(d, def.id)
		local road = ""
		if not owned and def.gate then
			local id, ends = Gate.LimitedNow(State.Now())
			road = def.crown and "\nCrown of the Eclipse, at the Spirit Gate" or not def.limited and "\nDrawn at the Spirit Gate" or id == def.id and "\nLimited: at the Gate for " .. math.max(1, math.ceil((ends - State.Now()) / 86400)) .. " more days" or "\nLimited: it will come back to the Gate"
		elseif not owned and (def.souls or 0) > 0 then
			road = "\nIsland " .. def.needBest .. (def.index >= Config.Trial.from and "  +  its trial" or "") .. "  +  " .. d.souls .. " / " .. def.souls .. " Souls"
		end
		moves.Text = def.passive.text .. road
		if kept then
			moves.Text = "It follows only those its master chooses.\nIt is in no banner and in no shop. It can only be given."
		elseif def.own then
			local list = {}
			for _, slot in ipairs(Config.TechSlots) do
				local id, since = Moves.Skill(def.id, stage, slot)
				table.insert(list, slot .. "  " .. (id and Config.TechById[id].name or "at evolution " .. (since or 5)))
			end
			local wrath = Moves.Wrath(def.id)
			local over = Moves.Over(def.id)
			moves.Text = "R  " .. Config.UltOf(def.id, stage).name .. "    " .. list[1] .. "\n" .. list[2] .. "    " .. list[3] .. (wrath and "\nX  Wrath: " .. wrath.name or "")
			if over then -- a fourth skill and a second bar: short words, so that all of it fits
				local short = {}
				for _, slot in ipairs({ "E", "Q", "T", "G" }) do
					local id = Moves.Skill(def.id, stage, slot)
					if id then
						table.insert(short, (slot == "G" and "1" or slot) .. "  " .. Config.TechById[id].short)
					end
				end
				moves.Text = "R  " .. Config.UltOf(def.id, stage).name .. "    X  " .. over.name .. "\n" .. table.concat(short, "  ")
			end
		end
		second.frame.Visible = owned
		main.frame.Visible = not kept
		bond.back.Visible = owned
		local bl, bx = Formulas.bond(d, def.id)
		local full = bl >= Formulas.bondCap(d)
		bond.set(full and 1 or bx / Formulas.bondNeed(bl))
		bondL.Text = "Bond " .. bl .. (full and "  (more in the next World Tier)" or "    " .. math.floor(bx) .. " / " .. Formulas.bondNeed(bl))
		local trial = not owned and Formulas.trialOpen(d, def)
		if kept then
			main.set("A GIFT ONLY", C.grey)
		elseif d.guardian == def.id and not owned then
			main.set("ON TRIAL", C.blue)
		elseif d.guardian == def.id then
			main.set(def.id == "monk" and "EQUIPPED" or "UNEQUIP", def.id == "monk" and C.grey or C.red)
		elseif owned then
			main.set("EQUIP", C.green)
		elseif trial then
			main.set("FACE ITS TRIAL", C.red)
		elseif def.gate then
			main.set("SPIRIT GATE", rgb(150, 84, 236))
		elseif def.relics then
			local gate = Formulas.guardianGate(d, def)
			main.set(gate or def.relics .. " Relics", gate and C.grey or rgb(40, 180, 140))
		elseif def.index == d.guardianTier + 1 then
			local gate = Formulas.guardianGate(d, def)
			main.set(gate or Format.num(def.cost) .. " Coins", not gate and d.coins >= def.cost and C.gold or C.grey)
		else
			main.set("LOCKED", C.grey)
		end
	end
	K.press(main.frame, function()
		local d = State.data
		local def = Config.Guardians[picked]
		if d.guardian == def.id then
			if def.id ~= "monk" then
				State.Request("UnequipGuardian")
			end
		elseif Formulas.ownsGuardian(d, def.id) then
			State.Request("EquipGuardian", def.id)
		elseif def.own then
			return
		elseif Formulas.trialOpen(d, def) then
			if State.Request("DuelTrial", def.id) then
				Menus.Close()
			end
		elseif def.gate then
			Menus.Open("Banner", def.crown and "sovereign" or def.limited and "limited" or "wander")
		elseif def.relics then
			Menus.Open("Relics")
		else
			State.Request("BuyGuardian", def.id)
		end
	end)
	K.press(second.frame, function()
		local id = Config.Guardians[picked].id
		Menus.Open("Awaken", id)
	end)
	for i, def in ipairs(Config.Guardians) do
		local r = Config.Rarities[def.rarity]
		-- a face in a cut-out round; behind the chosen one a stroke of the brush reaches in from the edge
		local b = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromOffset(118, 76), LayoutOrder = i, Parent = grid })
		local tag = K.art(b, "line", UDim2.fromOffset(170, 84), u2(0, -50, 0.5, 0), Vector2.new(0, 0.5), C.gold, 0, 0)
		tag.Visible = false
		K.art(b, "disc", UDim2.fromOffset(71, 72), u2(0, 11, 0.5, 2), Vector2.new(0, 0.5), C.ink)
		local disc = K.art(b, "disc", UDim2.fromOffset(66, 66), u2(0, 13, 0.5, 0), Vector2.new(0, 0.5))
		local inner = new("Frame", { BackgroundColor3 = WHITE, ClipsDescendants = true, Size = UDim2.fromScale(0.86, 0.86), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = MID, Parent = disc })
		K.round(inner)
		local h, s, v = r.color:ToHSV()
		new("UIGradient", { Color = ColorSequence.new(Color3.fromHSV(h, s * 0.55, math.min(1, v * 1.15)), Color3.fromHSV((h + 0.03) % 1, math.min(1, s * 1.1), v * 0.7)), Rotation = 70, Parent = inner })
		local st = tag
		local v = K.viewport(inner, Assets.Guardians:FindFirstChild(def.looks and def.looks[#def.looks].look or def.id), UDim2.fromOffset(112, 112), u2(0.5, 0, 0, 1), Vector2.new(0.5, 0), { side = 0.35, zoom = 1.02 })
		K.round(v.frame)
		local m, nameL, lock = K.label(b, "", 12, u2(0, 0, 0, 0), u2(0, 0, 0, 0)), K.label(b, "", 12, u2(0, 0, 0, 0), u2(0, 0, 0, 0)), K.icon(b, "Lock", UDim2.fromOffset(28, 28), u2(0, 88, 1, 0), Vector2.new(1, 1))
		m.Visible, nameL.Visible = false, false
		local eq = K.icon(b, "Check", UDim2.fromOffset(30, 30), u2(0, 90, 0, 0), Vector2.new(1, 0))
		tag:GetPropertyChangedSignal("Visible"):Connect(function()
			if tag.Visible then
				K.enter(tag, -170, 0, 0.36)
				K.pop(disc, 0.42, 0, 0.6)
			end
		end)
		K.press(b, function()
			Sound.Play("guard")
			picked = i
			w.refresh(State.data)
		end)
		cards[i] = { b = b, st = st, v = v, m = m, name = nameL, lock = lock, eq = eq, color = r.color }
	end
	function w.refresh(d)
		picked = picked or Config.GuardianIndex[d.guardian]
		for i, c in ipairs(cards) do
			local def = Config.Guardians[i]
			local owned = Formulas.ownsGuardian(d, def.id)
			c.lock.Visible = not owned
			c.v.frame.ImageTransparency = (owned or def.own) and 0 or 0.55
			c.v.frame.ImageColor3 = def.own and not owned and Color3.new(0, 0, 0) or Color3.new(1, 1, 1)
			c.name.Text = def.own and not owned and "???" or def.name
			c.eq.Visible = d.guardian == def.id
			c.st.Visible = i == picked
			local lvl = Formulas.awakenLevel(d, def.id)
			c.m.Text = owned and ("x" .. Format.num(Formulas.guardianMult(d, def.id)) .. (lvl > 0 and "  +" .. lvl or "")) or (def.own and "A gift only" or def.gate and "Spirit Gate" or def.relics and def.relics .. " Relics" or Format.num(def.cost) .. " Coins")
		end
		show(d)
	end
end

-- Awaken ---------------------------------------------------------------------------------------------------
local function buildAwaken()
	local w = Menus.Window("Awaken", "Awaken", "Awaken", rgb(236, 130, 52), UDim2.fromOffset(820, 600))
	local pages = {}
	Menus.Tabs(w, { "Guardian", "Hero" }, { C.orange, C.blue }, function(i)
		pages[1].Visible = i == 1
		pages[2].Visible = i == 2
	end)
	-- guardian page
	local p1 = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = w.body })
	pages[1] = p1
	local list = Scroll(p1, u2(0, 208, 1, 0))
	K.list(list, nil, 8)
	local side = new("Frame", { BackgroundColor3 = C.deep, Size = u2(1, -222, 1, -4), Position = u2(0, 222, 0, 2), Parent = p1 })
	local ss = K.paper(side, nil, C.orange)
	local view = FormView.New(side, { Size = u2(0.5, -10, 0, 240), Position = u2(0, 6, 0, 4) }, { shown = function()
		return w.frame.Visible and pages[1].Visible
	end })
	local name = K.label(side, "", 26, u2(0.5, 0, 0, 20), u2(0.5, -14, 0, 60), nil, Enum.TextXAlignment.Left, 3)
	local lvlL = K.label(side, "", 22, u2(0.5, 0, 0, 84), u2(0.5, -14, 0, 28), C.gold, Enum.TextXAlignment.Left, 2.5)
	local from = K.label(side, "", 20, u2(0.5, 0, 0, 116), u2(0.5, -14, 0, 56), nil, Enum.TextXAlignment.Left, 2)
	local learns = K.label(side, "", 17, u2(0.5, 0, 0, 178), u2(0.5, -14, 0, 84), rgb(190, 236, 255), Enum.TextXAlignment.Left, 1.5)
	learns.TextWrapped, learns.TextYAlignment = true, Enum.TextYAlignment.Top
	local letters = fit(learns, 17)
	local bar = K.bar(side, u2(1, -40, 0, 30), u2(0, 20, 0, 252), C.orange, nil, 14)
	local pips = K.label(bar.back, "", 17, u2(0, 0, 0, 0), u2(1, 0, 1, 0), nil, nil, 2)
	local go = K.button({ Parent = side, Size = u2(1, -80, 0, 62), Position = u2(0, 40, 1, -78), Color = C.gold, Text = "" })
	go.frame.Name = "Go"
	-- what a later form takes out of the bag: tap one to see where it grows
	local needs = {}
	for i = 1, 2 do
		local b = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundColor3 = C.row, Size = UDim2.fromOffset(212, 34), Position = u2(1, -224, 1, -82 + (i - 1) * 38), Visible = false, Parent = side })
		K.corner(b, 10)
		local n = { b = b, ic = K.icon(b, "m1", UDim2.fromOffset(32, 32), u2(0, 4, 0.5, 0), Vector2.new(0, 0.5)), l = K.label(b, "", 15, u2(0, 40, 0.5, -9), u2(1, -48, 0, 18), nil, Enum.TextXAlignment.Left, 1.5) }
		n.l.TextScaled = true
		K.press(b, function()
			Menus.Open("Forge", n.id)
		end)
		needs[i] = n
	end
	local rows = {}
	local picked, looking
	-- the five forms: tap one to see it
	local chips = {}
	for i = 1, 5 do
		local b = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundColor3 = C.deep, Size = u2(0.2, -8, 0, 78), Position = u2((i - 1) * 0.2, 4, 0, 292), Parent = side })
		local st = K.paper(b, C.deep, C.grey)
		local n = K.label(b, "", 20, u2(0, 0, 0, 5), u2(1, 0, 0, 22), nil, nil, 2)
		local l = K.label(b, "", 14, u2(0, 2, 0, 28), u2(1, -4, 0, 46), nil, nil, 1.5)
		l.TextWrapped = true
		K.press(b, function()
			-- one that was reached is worn from now on; a later one is only looked at
			looking = i
			if State.data and i <= Formulas.stage(Formulas.awakenLevel(State.data, picked)) and i ~= Formulas.form(State.data, picked) then
				State.Request("SetForm", picked, i)
			end
			w.refresh(State.data)
			view.strike()
			Sound.Play((i == 5 and "fin_" or "st_") .. (Config.Form(picked, i).voice or picked), 1, 0.5)
		end)
		chips[i] = { b = b, st = st, n = n, l = l }
	end
	K.press(go.frame, function()
		looking = nil
		State.Request("Awaken", picked)
	end)
	-- hero page
	local p2 = Scroll(w.body, UDim2.fromScale(1, 1))
	K.list(p2, nil, 10)
	pages[2] = p2
	local ups = {}
	for i, u in ipairs(Config.Upgrades) do
		local r = Row(p2, i, u.icon)
		K.press(r.btn.frame, function()
			State.Request("Upgrade", u.id)
		end)
		r.btn.frame.Name = "Up_" .. u.id
		ups[i] = r
	end
	-- (Coach) the next thing to tap on the way to a first own upgrade
	function w.next()
		return w.frame:FindFirstChild(w.tab == 2 and "Up_health" or "Hero", true)
	end
	function w.refresh(d)
		if not w.tab then
			w.pick(1)
		end
		if w.arg then
			picked = w.arg
			w.arg = nil
			w.pick(1)
		end
		if not picked or not Formulas.ownsGuardian(d, picked) then
			picked = d.guardian
		end
		for i, def in ipairs(Config.Guardians) do
			local owned = Formulas.ownsGuardian(d, def.id)
			local r = rows[i]
			if owned and not r then
				local rar = Config.Rarities[def.rarity]
				local b = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundColor3 = rar.dark, Size = u2(1, 0, 0, 58), LayoutOrder = -i, Parent = list })
				local st = K.paper(b, rar.dark, rar.color)
				K.viewport(b, Assets.Guardians:FindFirstChild(def.id), UDim2.fromOffset(54, 54), u2(0, 2, 0.5, 0), Vector2.new(0, 0.5), { side = 0.35 })
				local l = K.label(b, "", 16, u2(0, 58, 0, 0), u2(1, -64, 1, 0), nil, Enum.TextXAlignment.Left, 2)
				K.press(b, function()
					picked, looking = def.id, nil
					w.refresh(State.data)
				end)
				r = { b = b, l = l, st = st, color = rar.color }
				rows[i] = r
			end
			if r then
				local lv = Formulas.awakenLevel(d, def.id)
				r.l.Text = def.name .. (lv > 0 and "  +" .. lv or "")
				r.st.Color = def.id == picked and Color3.new(1, 1, 1) or r.color
			end
		end
		local def = Config.Guardians[Config.GuardianIndex[picked]]
		local lv = Formulas.awakenLevel(d, picked)
		local max = Config.Awaken.maxLevel
		local now = Formulas.stage(lv)
		local worn = Formulas.form(d, picked)
		local shown = looking or worn
		view.set(picked, shown)
		ss.Color = Config.Rarities[def.rarity].color
		name.Text = Moves.Form(picked, shown)
		lvlL.Text = "Stage " .. shown .. "  " .. Config.Awaken.stages[shown].name
		local own = Moves.Skills(picked, shown)
		def = Config.Form(picked, shown)
		if own then
			-- its evolutions are five fighters: what this one can do
			local list = { "R  " .. Config.UltOf(picked, shown).name }
			for _, slot in ipairs(Config.TechSlots) do
				table.insert(list, slot .. "  " .. (own[slot] and own[slot].name or "still asleep"))
			end
			local over, chance = Moves.Over(picked), Moves.Undo(picked, 5)
			if over then -- so much of it that two go on a line, by their short names
				local function word(slot)
					return own[slot] and own[slot].short or "asleep"
				end
				list = { "R  " .. Config.UltOf(picked, shown).name, "X  " .. over.name .. ": x" .. over.damage[shown] .. " for " .. over.seconds[shown] .. "s", "E  " .. word("E") .. "    Q  " .. word("Q"), "T  " .. word("T") .. "    1  " .. word("G"), shown >= chance.form and chance.name or chance.name .. ": from " .. chance.form }
			end
			letters.MaxTextSize = #list > 4 and 14 or 17
			learns.Text = table.concat(list, "\n")
		else
			letters.MaxTextSize = 17
			learns.Text = (shown > now and "Unlocks: " or "Has: ") .. Moves.Stages[shown].gain .. "\nLast strike: " .. Moves.Strike(picked, shown, Moves.Steps(picked, shown), Config.Strike.cooldown).n
		end
		for i, c in ipairs(chips) do
			local has = i <= now
			local def = Config.Form(picked, i)
			c.st.Face = has and def.c2:Lerp(C.deep, 0.3) or C.deep
			c.st.Color = i == shown and Color3.new(1, 1, 1) or has and def.c1 or C.grey
			c.n.Text = has and (i == worn and i .. "  ON" or tostring(i)) or "+" .. Config.Awaken.stages[i].from
			c.n.TextColor3 = has and def.c1 or C.gold
			c.l.Text = Moves.Form(picked, i)
			c.l.TextColor3 = has and Color3.new(1, 1, 1) or C.soft
		end
		local mats = lv < max and Formulas.awakenMats(d, picked, lv) or {}
		for i, n in ipairs(needs) do
			local m = mats[i]
			n.b.Visible = m ~= nil
			if m then
				local have = Forge.Has(d, m[1])
				n.id = m[1]
				K.setIcon(n.ic, m[1])
				n.l.Text = Forge.MatById[m[1]].name .. "  " .. have .. " / " .. m[2]
				n.l.TextColor3 = have >= m[2] and rgb(140, 255, 160) or rgb(255, 130, 130)
			end
		end
		go.frame.Size = #mats > 0 and u2(1, -252, 0, 62) or u2(1, -80, 0, 62)
		go.frame.Position = #mats > 0 and u2(0, 14, 1, -78) or u2(0, 40, 1, -78)
		local cur = Formulas.guardianMult(d, picked)
		bar.set(lv / max)
		pips.Text = "+" .. lv
		if lv >= max then
			from.Text = "x" .. Format.num(cur) .. " Chi\nFully awakened!"
			go.set("MAX", C.grey)
		else
			local nextStage = Config.Awaken.stages[Formulas.stage(lv) + 1]
			local per = def.gate and Config.Gate.awaken or Config.Awaken.perLevel
			from.Text = "x" .. Format.num(cur) .. "  to  x" .. Format.num(cur / (1 + per * lv) * (1 + per * (lv + 1))) .. " Chi" .. (nextStage and "\n" .. nextStage.name .. " at +" .. nextStage.from or "")
			local cost = Formulas.awakenCost(picked, lv, d)
			local souls = Formulas.awakenSouls(picked, lv)
			local gate, why = Formulas.awakenGate(d, picked)
			go.set(why == "bond" and gate:upper() or "AWAKEN  " .. Format.num(cost) .. " Coins" .. (souls > 0 and " + " .. souls .. " Souls" or ""), not gate and d.coins >= cost and C.gold or C.grey)
		end
		for i, u in ipairs(Config.Upgrades) do
			local r = ups[i]
			local l = Formulas.upgradeLevel(d, u.id)
			r.title.Text = u.name .. "  " .. l .. " / " .. u.max
			r.sub.Text = u.desc
			if l >= u.max then
				r.btn.set("MAX", C.grey)
			else
				local cost = Formulas.upgradeCost(u.id, l)
				r.btn.set(Format.num(cost) .. " Coins", d.coins >= cost and C.green or C.grey)
			end
		end
	end
end

-- Beasts -----------------------------------------------------------------------------------------------------
local function buildBeasts()
	local w = Menus.Window("Beasts", "Beasts", "Beasts", rgb(34, 172, 140), UDim2.fromOffset(700, 560))
	local s = Scroll(w.body, u2(1, 0, 1, -34))
	K.label(w.body, "Fill the Spirit bar and press F to become your beast for 10 seconds", 16, u2(0, 0, 1, -28), u2(1, 0, 0, 24), C.soft, nil, 1.5)
	K.list(s, nil, 10)
	local rows = {}
	for i, a in ipairs(Config.Beasts) do
		local r = Row(s, i, "Beasts", a.c2:Lerp(C.deep, 0.35))
		r.frame.Size = u2(1, 0, 0, 92)
		r.icon.Visible = false
		K.viewport(r.frame, Assets.Beasts:FindFirstChild(a.id), UDim2.fromOffset(86, 86), u2(0, 4, 0.5, 0), Vector2.new(0, 0.5), { side = 0.5 })
		r.title.Text = a.name .. "   x" .. a.mult .. " Chi"
		r.title.Position, r.title.Size = u2(0, 96, 0, 10), u2(1, -268, 0, 32)
		r.sub.Text = table.concat(a.moves, "  -  ")
		r.sub.Position, r.sub.Size = u2(0, 96, 0, 48), u2(1, -268, 0, 34)
		K.press(r.btn.frame, function()
			local d = State.data
			if d.beasts[a.id] then
				State.Request("EquipBeast", a.id)
			elseif a.gate then
				Menus.Open("Banner", "beasts")
			elseif a.relics then
				Menus.Open("Relics")
			else
				State.Request("BuyBeast", a.id)
			end
		end)
		rows[i] = r
	end
	function w.refresh(d)
		for i, a in ipairs(Config.Beasts) do
			local r = rows[i]
			local stars = Formulas.stars(d, a.id)
			r.title.Text = a.name .. "   x" .. Format.num(Formulas.beastMult(d, a.id)) .. " Chi" .. (stars > 0 and "   Star " .. stars or "")
			if d.beast == a.id then
				r.btn.set("UNEQUIP", C.red)
			elseif d.beasts[a.id] then
				r.btn.set("EQUIP", C.green)
			elseif a.gate then
				r.btn.set("SPIRIT GATE", rgb(150, 84, 236))
			elseif a.relics then
				r.btn.set(a.relics .. " Relics", rgb(40, 180, 140))
			else
				r.btn.set(Format.num(a.cost) .. " Coins", d.coins >= a.cost and C.gold or C.grey)
			end
		end
	end
end

-- Realms ------------------------------------------------------------------------------------------------------
local function buildRealms()
	local w = Menus.Window("Realms", "Realms", "Realms", rgb(88, 176, 72), UDim2.fromOffset(640, 606))
	-- World Tier: which strength the islands have
	local top = new("Frame", { BackgroundColor3 = C.deep, Size = u2(1, 0, 0, 82), Parent = w.body })
	K.paper(top)
	local tierL = K.label(top, "", 26, u2(0, 70, 0, 6), u2(1, -140, 0, 34), rgb(130, 255, 196), nil, 3)
	local tierS = K.label(top, "", 16, u2(0, 66, 0, 40), u2(1, -132, 0, 38), C.soft, nil, 1.5)
	local function step(by, x, anchor, text)
		return K.button({ Parent = top, Size = UDim2.fromOffset(50, 50), Position = u2(x, x == 0 and 10 or -10, 0.5, 0), AnchorPoint = Vector2.new(anchor, 0.5), Color = C.blue, Text = text, TextSize = 30, OnClick = function()
			State.Request("SetWorld", Formulas.world(State.data) + by)
		end })
	end
	local less, more = step(-1, 0, 0, "-"), step(1, 1, 1, "+")
	local s = Scroll(w.body, u2(1, 0, 1, -152), u2(0, 0, 0, 90))
	K.list(s, nil, 10)
	local rows = {}
	for z, zone in ipairs(Config.Zones) do
		local r = Row(s, z, "Realms", zone.c:Lerp(C.deep, 0.45))
		r.title.Text = zone.name
		K.press(r.btn.frame, function()
			if State.Request("Travel", z) then
				Menus.Close()
			end
		end)
		-- what the land throws at you, beyond the Gate
		r.sub.Size = u2(1, -250, 0, 22)
		if zone.hazard then
			r.frame.Size = u2(1, 0, 0, 92)
			K.label(r.frame, "Beware: " .. Config.Hazards[zone.hazard].name, 14, u2(0, 78, 0, 62), u2(1, -250, 0, 22), rgb(255, 170, 150), Enum.TextXAlignment.Left, 1.5)
		end
		rows[z] = r
	end
	K.button({ Parent = w.body, Size = u2(1, -20, 0, 52), Position = u2(0, 10, 1, -54), Color = C.blue, Text = "Return to the Hub", OnClick = function()
		if State.Request("Travel", 0) then
			Menus.Close()
		end
	end })
	function w.refresh(d)
		local tier, max = Formulas.world(d), Formulas.worldMax(d)
		tierL.Text = "World Tier " .. tier
		if max == 1 then
			tierS.Text = "Clear island " .. #Config.Stages .. " to open World Tier 2: stronger foes, richer islands, Chi x" .. Config.World.chi
		elseif tier < max then
			tierS.Text = "Highest open: World Tier " .. max
		else
			local n = 0
			for _ in pairs(d.world.bosses) do
				n += 1
			end
			tierS.Text = "Defeat all " .. #Config.Zones .. " realm bosses here to open World Tier " .. max + 1 .. "   (" .. n .. " / " .. #Config.Zones .. ")"
		end
		less.set("-", tier > 1 and C.blue or C.grey)
		more.set("+", tier < max and C.blue or C.grey)
		for z, zone in ipairs(Config.Zones) do
			local r = rows[z]
			local open = Formulas.zoneUnlocked(d, z)
			local best = math.clamp(d.bestStage - zone.first + 1, 0, 3)
			r.sub.Text = "Islands " .. zone.first .. "-" .. (zone.first + 2) .. "   Chi " .. Format.num(Formulas.advised(tier, zone.first)) .. (tier == 1 and "   Cleared " .. best .. "/3" or tier < max and "" or d.world.bosses["z" .. z] and "   Boss defeated" or "   Boss waiting")
			r.btn.set(open and "GO" or "LOCKED", open and C.green or C.grey)
		end
	end
end

-- Rebirth -------------------------------------------------------------------------------------------------------
local function buildRebirth()
	local w = Menus.Window("Rebirth", "Rebirth", "Rebirth", rgb(150, 90, 232), UDim2.fromOffset(580, 430))
	local big = K.label(w.body, "", 40, u2(0, 0, 0, 8), u2(1, 0, 0, 50), nil, nil, 3)
	local info = K.label(w.body, "", 20, u2(0, 10, 0, 64), u2(1, -20, 0, 84), C.soft, nil, 2, K.Body)
	local bar = K.bar(w.body, u2(1, -60, 0, 40), u2(0, 30, 0, 160), C.purple, nil, 18)
	local barL = K.label(bar.back, "", 20, u2(0, 0, 0, 0), u2(1, 0, 1, 0), nil, nil, 2.5)
	local go = K.button({ Parent = w.body, Size = UDim2.fromOffset(300, 62), Position = u2(0.5, 0, 0, 216), AnchorPoint = Vector2.new(0.5, 0), Color = C.green, Text = "REBIRTH", TextSize = 32, OnClick = function()
		State.Request("Rebirth")
	end })
	local auto = K.button({ Parent = w.body, Size = UDim2.fromOffset(240, 46), Position = u2(0.5, 0, 0, 290), AnchorPoint = Vector2.new(0.5, 0), Color = C.grey, Text = "", TextSize = 20, OnClick = function()
		State.Request("AutoRebirth", not State.data.autoRebirth)
	end })
	function w.refresh(d)
		local need = Formulas.rebirthLevel(d.rebirths)
		big.Text = "x" .. (d.rebirths + 1) .. "   to   x" .. (d.rebirths + 2)
		info.Text = "Needs level " .. need .. ". Resets Level and Chi.\nKeeps Coins, Relics, Guardians, Techniques, Summons, Beasts and islands.\nOpens stronger training grounds and body arts."
		local p = math.clamp(d.level / need, 0, 1)
		bar.set(p)
		barL.Text = "Level " .. d.level .. " / " .. need
		go.set(p >= 1 and "REBIRTH" or "LEVEL " .. need, p >= 1 and C.green or C.grey)
		auto.set(d.autoRebirth and "Auto Rebirth: ON" or "Auto Rebirth: OFF", d.autoRebirth and C.green or C.grey)
	end
end

-- Titles -----------------------------------------------------------------------------------------------------------
local function buildTitles()
	local w = Menus.Window("Titles", "Titles", "Titles", rgb(222, 170, 48), UDim2.fromOffset(600, 540))
	local s = Scroll(w.body, UDim2.fromScale(1, 1))
	K.list(s, nil, 10)
	local rows = {}
	local list = { { id = "auto", name = "Automatic", desc = "Shows your best title", c = C.blue }, { id = "none", name = "No title", desc = "Hide the tag over your head", c = C.grey } }
	for _, t in ipairs(Config.Titles) do
		table.insert(list, t)
	end
	for i, t in ipairs(list) do
		local r = Row(s, i, "Titles", t.c:Lerp(C.deep, 0.6))
		r.title.Text = t.name
		r.title.TextColor3 = t.c:Lerp(Color3.new(1, 1, 1), 0.25)
		if t.rank then
			-- its rank in words beside it
			local rank = Config.Rarities[t.rank]
			local word = K.label(r.frame, t.rank, 14, u2(1, -262, 0, 12), UDim2.fromOffset(94, 22), rank.color, Enum.TextXAlignment.Right, 1.5)
			word.Name, word.TextWrapped = "Rank", false
			r.title.Size = u2(1, -346, 0, 30)
			r.word = word
		end
		r.sub.Text = t.desc
		r.sub.TextColor3 = C.soft
		K.press(r.btn.frame, function()
			State.Request("EquipTitle", t.id)
		end)
		rows[i] = r
	end
	function w.refresh(d)
		for i, t in ipairs(list) do
			local r = rows[i]
			local has = not t.need and not t.honor or Formulas.hasTitle(d, t)
			if t.id == "vip" then
				local sold = false
				for _, o in ipairs(State.store) do
					sold = sold or o.key == "vip"
				end
				r.frame.Visible = has or sold
			end
			if t.honor then -- what is given or won stays a secret until somebody has it
				r.frame.Visible = has
			end
			r.icon.ImageTransparency = has and 0 or 0.6
			if t.rank then
				Shine.Set(r.title, has and t or nil)
				if not has then
					r.title.TextColor3 = C.soft
				end
			end
			if d.title == t.id then
				r.btn.set("EQUIPPED", C.blue)
			elseif has then
				r.btn.set("EQUIP", C.green)
			else
				r.btn.set("LOCKED", C.grey)
			end
		end
	end
end

function Menus.Start()
	root = K.root("Menus", 10)
	Menus.root = root
	buildGuardians()
	buildAwaken()
	buildBeasts()
	buildRealms()
	buildRebirth()
	buildTitles()
	State.On("OpenMenu", Menus.Open)
	State.On("CloseMenu", Menus.Close)
	State.On("PadLeft", function(name)
		if Menus.current and Menus.current.name == name and Menus.current.fromPad then
			Menus.Close()
		end
	end)
	local function refresh(d)
		local w = Menus.current
		if w and w.refresh then
			w.refresh(d)
		end
	end
	State.On("Full", refresh)
	local n = 0
	State.On("Stats", function(d)
		n += 1
		if Menus.current and Menus.current.live then
			Menus.current.refresh(d)
		end
	end)
	Menus.windows.Rebirth.live = true
end

return Menus
