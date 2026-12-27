local SIGN = { Guardians = "Guardians", Awaken = "Awaken", Beasts = "Beasts", Realms = "Realms", Rebirth = "Rebirth", Titles = "Medal", Quests = "Quests", Daily = "Daily", Gifts = "Gifts", Settings = "Settings", Codes = "Codes", Store = "Store", Party = "Party", Techniques = "Techniques", Summons = "Summons", Forge = "Forge", Season = "Season", Duel = "Duel" }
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
	guest.at.Parent, guest.at.Position = back, u2(1, -178, 0.5, 34)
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
	local head = new("Frame", { Name = "Head", BackgroundTransparency = 1, Size = u2(1, 0, 0, 64), Position = u2(0.5, 0, 0, 0), AnchorPoint = Vector2.new(0.5, 0), Parent = f })
	local swash = K.wear(K.art(head, "band", UDim2.fromOffset(470, 92), u2(0, -46, 0.5, 2), Vector2.new(0, 0.5), nil, 0, 0), "ImageColor3", "main")
	swash.Rotation = -2
	local headIcon = K.icon(head, SIGN[name] or "Star", UDim2.fromOffset(84, 84), u2(0, 52, 0.5, 0), MID)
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
		return K.label(p, "", 20, u2(0, 30, 0, 0), u2(1, -46, 1, 0), nil, Enum.TextXAlignment.Right, 0), pic
	end
	local a, aPic = coin("Pearl", 1)
	local b, bPic = coin("Coin", 2)
	local had = {}
	local function count(d)
		if f.Visible then
			for _, e in ipairs({ { "coins", b, bPic }, { "pearls", a, aPic } }) do
				local now = d[e[1]]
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
	w = { guest = size.X.Scale == 0 and size.X.Offset < 780, come = come, wide = wide, dome = sky, swash = swash, bare = bare, shade = shade, name = name, frame = f, body = body, head = head, title = t, icon = headIcon, back = back, tint = tint, purse = purse, count = count, scale = new("UIScale", { Parent = f }) }
	Menus.windows[name] = w
	return w
end

