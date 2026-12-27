	local w = Menus.Window("Guardians", "Guardians", "Guardians", rgb(62, 132, 236), UDim2.fromOffset(1130, 610))
	w.own = true -- its sky is that of the guardian, not that of the island
	w.tint.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(0.3, 0.62), NumberSequenceKeypoint.new(0.62, 0.86), NumberSequenceKeypoint.new(1, 0.3) })
	w.tint.Rotation = 0
	-- the faces, down the left edge
	local grid = new("ScrollingFrame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(120, 540), Position = u2(0, -106, 0, 6), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 0, Parent = w.body })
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
