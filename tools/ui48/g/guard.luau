	local w = Menus.Window("Guardians", "Guardians", "Guardians", rgb(62, 132, 236), UDim2.fromOffset(1130, 610))
	-- the faces, in a strip down the left edge
	local strip = new("Frame", { Name = "Strip", BackgroundColor3 = rgb(70, 82, 112), BackgroundTransparency = 0.35, Size = UDim2.fromOffset(84, 1000), Position = u2(0, -104, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), Parent = w.body })
	local grid = new("ScrollingFrame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(110, 516), Position = u2(0, -104, 0, 12), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 0, Parent = w.body })
	K.list(grid, Enum.FillDirection.Vertical, 6, Enum.HorizontalAlignment.Left)
	-- what else belongs to a guardian
	w.words = {}
	new("Folder", { Name = "Tabs", Parent = w.body })
	for i, t in ipairs({ { "Attributes" }, { "Awaken", "Awaken" }, { "Techniques", "Techniques" }, { "Weapon", "Forge" }, { "Beasts", "Beasts" } }) do
		local b = new("TextButton", { Name = t[1], Text = "", BackgroundTransparency = 1, Size = UDim2.fromOffset(200, 50), Position = UDim2.fromOffset(16, 34 + (i - 1) * 58), Parent = w.body })
		if i == 1 then
			local light = new("Frame", { BackgroundColor3 = Color3.new(1, 1, 1), Size = u2(1, 0, 0, 3), Position = u2(0, 0, 0.5, 2), Parent = b })
			new("UIGradient", { Transparency = NumberSequence.new(0.4, 1), Parent = light })
		end
		local gem = K.glyph(b, "diamond", i == 1 and 21 or 14, u2(0, 11, 0.5, 0), Vector2.new(0.5, 0.5), i ~= 1 and rgb(198, 202, 212) or nil)
		local word = K.label(b, t[1], i == 1 and 27 or 23, u2(0, 30, 0, 0), u2(1, -30, 1, 0), i == 1 and Color3.new(1, 1, 1) or rgb(222, 224, 230), Enum.TextXAlignment.Left, 1)
		w.words[i] = { gem = gem, word = word }
		if t[2] then
			K.press(b, function()
				Menus.Open(t[2])
			end)
		end
	end
	-- stars over its sky
	local rng, sky = Random.new(7), {}
	for i = 1, 26 do
		local s = K.glyph(w.frame, i % 3 == 0 and "star-four" or "diamond", rng:NextInteger(5, i % 3 == 0 and 22 or 9), u2(0.5, rng:NextInteger(-620, 620), 0.5, rng:NextInteger(-300, 300)), nil, i % 5 == 0 and rgb(255, 232, 170) or nil)
		s.ZIndex = -3
		sky[i] = { s = s, x = s.Position.X.Offset, y = s.Position.Y.Offset, v = rng:NextNumber(6, 20), p = rng:NextNumber(0, 6) }
	end
	local vp = K.viewport(w.body, nil, UDim2.fromOffset(600, 560), u2(0.5, -20, 0, -12), Vector2.new(0.5, 0), { side = 0.35, zoom = 0.98 })
	local side = new("Frame", { BackgroundTransparency = 1, Size = u2(0, 330, 1, 0), Position = u2(1, -330, 0, 0), Parent = w.body })
	local name = K.label(side, "", 32, u2(0, 0, 0, 8), u2(1, 0, 0, 40), nil, Enum.TextXAlignment.Left, 0)
	fit(name, 32)
	local starsF = new("Frame", { BackgroundTransparency = 1, Size = u2(1, 0, 0, 28), Position = u2(0, 0, 0, 50), Parent = side })
	local gems = {}
	for i = 1, 8 do
		gems[i] = K.glyph(starsF, "star", 25, UDim2.fromOffset((i - 1) * 27, 0), nil, rgb(255, 204, 70))
	end
	local rar = K.label(side, "", 17, u2(0, 0, 0, 82), u2(1, 0, 0, 22), nil, Enum.TextXAlignment.Left, 0)
	local lines = {}
	for i, t in ipairs({ "Chi power", "Awaken", "Ultimate" }) do
		local l = new("Frame", { BackgroundColor3 = C.ink, BackgroundTransparency = i % 2 == 1 and 0.8 or 1, Size = u2(1, 0, 0, 34), Position = u2(0, 0, 0, 114 + (i - 1) * 36), Parent = side })
		K.corner(l, 4)
		K.label(l, t, 18, u2(0, 10, 0, 0), u2(0.5, 0, 1, 0), C.soft, Enum.TextXAlignment.Left, 0)
		lines[i] = K.label(l, "", 18, u2(0.3, 0, 0, 0), u2(0.7, -10, 1, 0), nil, Enum.TextXAlignment.Right, 0)
		lines[i].TextWrapped = false
	end
	local mult = new("TextLabel", { Visible = false, Parent = side })
	local moves = K.label(side, "", 17, u2(0, 0, 0, 232), u2(1, 0, 0, 72), rgb(174, 226, 150), Enum.TextXAlignment.Left, 0, K.Body)
	moves.TextYAlignment = Enum.TextYAlignment.Top
	fit(moves, 17)
	local bond = K.bar(side, u2(1, 0, 0, 10), u2(0, 0, 0, 340), C.gold, nil, 5)
	local bondL = K.label(side, "", 17, u2(0, 0, 0, 312), u2(1, 0, 0, 24), C.soft, Enum.TextXAlignment.Left, 0)
	local main = K.button({ Parent = side, Size = u2(1, 0, 0, 50), Position = u2(0, 0, 1, -122), Color = C.orange, Text = "" })
	local second = K.button({ Parent = side, Size = u2(1, 0, 0, 50), Position = u2(0, 0, 1, -62), Color = C.orange, Text = "Awaken", TextSize = 22 })
	local sun, seen, shownId, turned = nil, nil, nil, 0
	w.tint.Transparency = NumberSequence.new(0)
	RunService.RenderStepped:Connect(function(dt)
		if not w.frame.Visible then
			shownId = Menus.current == w and shownId or nil
			return
		end
		local now = os.clock()
		for _, s in ipairs(sky) do
			local y = (s.y - now * s.v + 320) % 640 - 320
			s.s.Position = u2(0.5, s.x + math.sin(now * 0.4 + s.p) * 8, 0.5, y)
			s.s.ImageTransparency = 0.5 + 0.4 * math.sin(now * 1.7 + s.p)
		end
		local k = math.clamp((now - turned) / 0.9, 0, 1)
		vp.spin(-1.9 * (1 - k) ^ 3 + math.sin(now * 0.7) * 0.12)
		if sun and seen ~= sun then
			seen = seen and seen:Lerp(sun, 1 - math.exp(-9 * dt)) or sun
			if math.abs(seen.R - sun.R) + math.abs(seen.G - sun.G) + math.abs(seen.B - sun.B) < 0.01 then
				seen = sun
			end
			local t, night = seen, rgb(24, 28, 50)
			w.tint.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, t:Lerp(rgb(16, 20, 36), 0.66)), ColorSequenceKeypoint.new(0.45, t:Lerp(night, 0.28)), ColorSequenceKeypoint.new(0.72, t:Lerp(Color3.new(1, 1, 1), 0.16)), ColorSequenceKeypoint.new(0.8, t:Lerp(night, 0.4)), ColorSequenceKeypoint.new(1, t:Lerp(night, 0.15)) })
		end
	end)
	local function dress(def, r, d)
		moves.Text = string.gsub(moves.Text, "^R[^\n]*\n", "")
		for i, g in ipairs(gems) do
			g.Visible = i <= math.min(r.order, 7)
		end
		lines[1].Text = "x" .. Format.num(Formulas.guardianMult(d, def.id))
		lines[2].Text = "+" .. Formulas.awakenLevel(d, def.id)
		lines[3].Text = Config.UltOf(def.id, Formulas.form(d, def.id)).name
		w.title.Text = def.name
		-- the colour of its spirit, strong, with a lit horizon behind its feet
		local h, sat = def.c1:Lerp(def.c2, 0.75):ToHSV()
		local t = Color3.fromHSV(h, math.clamp(sat, 0.3, 0.62), 0.66)
		sun = t
		if shownId ~= def.id then
			-- another one steps forward: it turns to face him, its stars light up, its lines slide in
			shownId, turned = def.id, os.clock()
			K.enter(vp.frame, 0, 46, 0.5)
			K.enter(name, 70, 0, 0.42)
			K.fade(name, 0.3)
			for i, g in ipairs(gems) do
				if g.Visible then
					K.pop(g, 0.4, 0.12 + i * 0.07)
				end
			end
			for i, l in ipairs(lines) do
				K.enter(l.Parent, 90, 0, 0.42, 0.04 + i * 0.05)
				K.fade(l.Parent, 0.3, 0.04 + i * 0.05)
			end
			K.enter(moves, 90, 0, 0.42, 0.24)
			K.enter(main.frame, 110, 0, 0.45, 0.16)
			K.enter(second.frame, 110, 0, 0.45, 0.22)
		end
	end
