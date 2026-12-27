	-- the chosen thing on a card of its own: its picture bursts out of the colour of its rank, below what it is for
	local side = new("Frame", { BackgroundTransparency = 1, Size = u2(0, 336, 1, -72), Position = u2(1, -336, 0, 2), Parent = page })
	K.wear(K.cut(side, "sheet", u2(1, 6, 1, 8), u2(0.5, 0, 0.5, 4), MID, nil, 0, 0), "ImageColor3", "ink")
	K.cut(side, "sheet", UDim2.fromScale(1, 1), UDim2.fromScale(0.5, 0.5), MID, C.ivory, 0, 0)
	local top = K.cut(side, "sheet", u2(1, -16, 0, 188), u2(0.5, 0, 0, 8), Vector2.new(0.5, 0))
	local wash = new("UIGradient", { Rotation = 25, Parent = top })
	local rays = K.art(top, "rays", UDim2.fromOffset(250, 250), u2(1, -76, 0, 104), MID, WHITE, 0.35)
	local spot = K.art(top, "blot2", UDim2.fromOffset(176, 176), u2(1, -76, 0, 104), MID, WHITE, 0.62)
	local band = K.art(side, "band", UDim2.fromOffset(330, 68), u2(0, -22, 0, 34), Vector2.new(0, 0.5), nil, 0, 2)
	band.Rotation = -2.5
	local ic = K.icon(side, "Coin", UDim2.fromOffset(150, 150), u2(1, -84, 0, 114), MID)
	ic.ZIndex = 3
	local name = K.label(band, "", 26, u2(0, 34, 0, 0), u2(1, -60, 1, 0), WHITE, LEFT, 2)
	name.ZIndex = 3
	K.label(top, "You have", 17, u2(0, 18, 0, 72), u2(0, 140, 0, 22), WHITE, LEFT, 2)
	local have = K.label(top, "", 40, u2(0, 18, 0, 92), u2(0, 170, 0, 46), WHITE, LEFT, 2.4)
	local gems = {}
	for i = 1, 6 do
		gems[i] = K.icon(top, "Star", UDim2.fromOffset(34, 34), UDim2.fromOffset(30 + (i - 1) * 26, 158), MID)
		gems[i].Rotation = i * 23 % 30 - 15
	end
	local function heading(text, y)
		K.wear(K.art(side, "dash", UDim2.fromOffset(200, 30), u2(0, 10, 0, y + 11), Vector2.new(0, 0.5)), "ImageColor3", y > 250 and "pop" or "main")
		K.label(side, text, 17, u2(0, 24, 0, y), u2(1, -32, 0, 22), WHITE, LEFT, 0)
	end
	heading("Used for", 206)
	local use = K.label(side, "", 17, u2(0, 20, 0, 234), u2(1, -36, 0, 62), C.slate, LEFT, 0)
	use.TextYAlignment = Enum.TextYAlignment.Top
	heading("Where to find it", 300)
	local from = K.label(side, "", 17, u2(0, 20, 0, 328), u2(1, -36, 0, 62), C.slate, LEFT, 0)
	from.TextYAlignment = Enum.TextYAlignment.Top
	local dressed
	RunService.RenderStepped:Connect(function()
		if page.Visible and side.AbsoluteSize.X > 0 then
			local now = os.clock()
			rays.Rotation = now * 22 % 360
			ic.Position = u2(1, -84, 0, 114 + math.sin(now * 2.1) * 5)
		end
	end)
	local function dress(m, c)
		local rank
		if m then
			c, rank = Forge.Rarity(m)
		end
		local h, s, v = c:ToHSV()
		if s < 0.2 then -- the plainest rank is a clear blue, not grey
			h, s, v = 0.62, 0.56, 0.94
		end
		for i, g in ipairs(gems) do
			g.Visible = i <= (rank or 0)
		end
		if dressed ~= (m or c) then
			dressed = m or c
			ic.Rotation = -40
			K.tween(ic, 0.6, { Rotation = 6 }, Enum.EasingStyle.Back)
			K.pop(ic, 0.5, 0, 0.2)
			K.pop(spot, 0.5, 0.04, 0.3)
			K.enter(band, -260, 0, 0.4)
			K.enter(have, -60, 0, 0.4, 0.06)
			K.fade(have, 0.2, 0.06)
			for i, g in ipairs(gems) do
				if g.Visible then
					K.pop(g, 0.36, 0.12 + i * 0.06, 2.4)
					K.fade(g, 0.1, 0.12 + i * 0.06)
				end
			end
			K.fade(use, 0.3, 0.08)
			K.fade(from, 0.3, 0.14)
			K.shine(top, 0.15)
		end
		band.ImageColor3 = Color3.fromHSV((h + 0.02) % 1, math.min(1, s * 1.15), v * 0.66)
		wash.Color = ColorSequence.new(Color3.fromHSV((h + 0.02) % 1, math.min(1, s * 1.05), v * 0.84), Color3.fromHSV(h, s * 0.5, math.min(1, v * 1.15)))
	end
	local travel = K.button({ Parent = page, Size = UDim2.fromOffset(336, 58), Position = u2(1, -336, 1, -58), Color = C.gold, Text = "", TextSize = 23, Icon = "Realms" })
	local refine = K.button({ Parent = page, Size = UDim2.fromOffset(190, 56), Position = u2(0, 4, 1, -57), Color = C.purple, Text = "", TextSize = 18 })
	local melt = K.button({ Parent = page, Size = UDim2.fromOffset(220, 56), Position = u2(0, 208, 1, -57), Color = C.orange, Text = "", TextSize = 18 })
