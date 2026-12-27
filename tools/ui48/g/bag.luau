	-- the chosen thing: its name on the colour of its rank, the picture, then what it is for on paper
	local side = new("Frame", { BackgroundColor3 = Color3.fromRGB(240, 234, 222), Size = u2(0, 330, 1, -64), Position = u2(1, -330, 0, 2), Parent = page })
	K.corner(side, 4)
	local top = new("Frame", { BackgroundColor3 = Color3.new(1, 1, 1), Size = u2(1, 0, 0, 190), Parent = side })
	K.corner(top, 4)
	local wash = new("UIGradient", { Rotation = 25, Parent = top })
	local band = new("Frame", { Size = u2(1, 0, 0, 44), Parent = top })
	K.corner(band, 4)
	local ic = K.icon(top, "Coin", UDim2.fromOffset(136, 136), u2(1, -10, 0, 49), Vector2.new(1, 0))
	local name = K.label(band, "", 25, u2(0, 16, 0, 0), u2(1, -24, 1, 0), nil, LEFT, 0)
	K.label(top, "You have", 16, u2(0, 16, 0, 62), u2(0, 140, 0, 22), rgb(224, 226, 232), LEFT, 0)
	local have = K.label(top, "", 34, u2(0, 16, 0, 84), u2(0, 170, 0, 42), nil, LEFT, 0)
	local stars = K.glyph(top, "stars1", 150, u2(0, 12, 0, 158), Vector2.new(0, 0.5), rgb(255, 204, 60))
	K.label(side, "Used for", 17, u2(0, 16, 0, 202), u2(1, -32, 0, 22), rgb(168, 130, 72), LEFT, 0)
	local use = K.label(side, "", 17, u2(0, 16, 0, 224), u2(1, -32, 0, 62), C.slate, LEFT, 0)
	use.TextYAlignment = Enum.TextYAlignment.Top
	K.label(side, "Where to find it", 17, u2(0, 16, 0, 290), u2(1, -32, 0, 22), rgb(168, 130, 72), LEFT, 0)
	local from = K.label(side, "", 17, u2(0, 16, 0, 312), u2(1, -32, 0, 62), C.slate, LEFT, 0)
	from.TextYAlignment = Enum.TextYAlignment.Top
	local dressed
	local function dress(m, c)
		local rank
		if m then
			c, rank = Forge.Rarity(m)
		end
		if dressed ~= (m or c) then
			dressed = m or c
			K.pop(ic, 0.42, 0, 0.3)
			K.enter(name, -40, 0, 0.35)
			K.enter(have, -30, 0, 0.35, 0.04)
			K.enter(stars, -30, 0, 0.35, 0.08)
			K.fade(use, 0.3, 0.05)
			K.fade(from, 0.3, 0.1)
		end
		band.BackgroundColor3 = c:Lerp(rgb(88, 92, 116), 0.42)
		wash.Color = ColorSequence.new(c:Lerp(rgb(62, 66, 92), 0.72), c:Lerp(rgb(150, 146, 156), 0.32))
		stars.Visible = rank ~= nil
		if rank then
			stars.ImageRectOffset = K.Glyph("stars" .. math.min(rank, 6))
		end
	end
	local travel = K.button({ Parent = page, Size = UDim2.fromOffset(330, 50), Position = u2(1, -330, 1, -50), Color = C.gold, Text = "", TextSize = 22 })
	local refine = K.button({ Parent = page, Size = UDim2.fromOffset(190, 50), Position = u2(0, 4, 1, -50), Color = C.purple, Text = "", TextSize = 17 })
	local melt = K.button({ Parent = page, Size = UDim2.fromOffset(220, 50), Position = u2(0, 206, 1, -50), Color = C.orange, Text = "", TextSize = 17 })
