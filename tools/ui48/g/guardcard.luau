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
