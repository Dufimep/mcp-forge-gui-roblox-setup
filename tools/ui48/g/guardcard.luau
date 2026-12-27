		-- a round face; the chosen one lies on a paper tag that reaches from the edge
		local b = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromOffset(104, 66), LayoutOrder = i, Parent = grid })
		local tag = new("Frame", { BackgroundColor3 = C.ivory, Size = UDim2.fromOffset(140, 66), Position = UDim2.fromOffset(-52, 0), Visible = false, Parent = b })
		K.round(tag)
		local tip = K.glyph(tag, "star-four", 24, u2(1, 14, 0.5, 0), Vector2.new(0.5, 0.5))
		local disc = new("Frame", { BackgroundColor3 = Color3.new(1, 1, 1), ClipsDescendants = true, Size = UDim2.fromOffset(56, 56), Position = u2(0, 14, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), Parent = b })
		K.round(disc)
		new("UIGradient", { Color = ColorSequence.new(r.color:Lerp(rgb(70, 74, 98), 0.55), r.color:Lerp(rgb(170, 166, 174), 0.3)), Rotation = 60, Parent = disc })
		new("UIStroke", { Color = r.color:Lerp(C.slate, 0.25), Thickness = 2.5, Parent = disc })
		local st = tag
		local v = K.viewport(disc, Assets.Guardians:FindFirstChild(def.looks and def.looks[#def.looks].look or def.id), UDim2.fromOffset(104, 104), u2(0.5, 0, 0, 2), Vector2.new(0.5, 0), { side = 0.35, zoom = 1.02 })
		K.round(v.frame)
		local m, nameL, lock = K.label(b, "", 12, u2(0, 0, 0, 0), u2(0, 0, 0, 0)), K.label(b, "", 12, u2(0, 0, 0, 0), u2(0, 0, 0, 0)), K.glyph(b, "lock-simple", 20, u2(0, 72, 1, -2), Vector2.new(1, 1), C.ivory)
		m.Visible, nameL.Visible = false, false
		local eq = K.glyph(b, "check", 20, u2(0, 74, 0, 2), Vector2.new(1, 0), rgb(150, 230, 120))
		tag:GetPropertyChangedSignal("Visible"):Connect(function()
			if tag.Visible then
				K.enter(tag, -96, 0, 0.36)
				K.pop(tip, 0.4, 0.14)
				K.tween(tip, 0.7, { Rotation = tip.Rotation + 180 }, Enum.EasingStyle.Quint)
				K.pop(disc, 0.34, 0, 0.7)
			end
		end)
