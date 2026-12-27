-- The pages of a window: words down the left side, the open one larger
function Menus.Tabs(w, names, colors, onPick, width)
	local row = new("Frame", { BackgroundTransparency = 1, Size = u2(1, 0, 0, 44), Parent = w.body })
	local side = w.frame ~= nil
	local list = side and new("Frame", { Name = "Tabs", BackgroundTransparency = 1, Size = u2(0, 200, 1, 0), Position = UDim2.fromOffset(-212, 26), Parent = w.body }) or row
	K.list(list, side and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal, side and 6 or 10, Enum.HorizontalAlignment.Left)
	if side then
		w.body.Position, w.body.Size = UDim2.fromOffset(0, 30), u2(1, 0, 1, -34)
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
			t.word.TextColor3, t.size.MaxTextSize = on and Color3.new(1, 1, 1) or rgb(206, 208, 212), on and 27 or 23
			t.light.Visible = on
			if on and was ~= i then
				t.light.Size = u2(0, 0, 0, 3)
				K.tween(t.light, 0.4, { Size = u2(1, 0, 0, 3) }, Enum.EasingStyle.Quint)
				t.gem.Rotation = -180
				K.tween(t.gem, 0.5, { Rotation = 0 }, Enum.EasingStyle.Back)
			end
			t.gem.ImageColor3, t.gem.Size = on and Color3.new(1, 1, 1) or rgb(180, 184, 194), UDim2.fromOffset(on and 21 or 14, on and 21 or 14)
		end
		onPick(i)
		if side and was and was ~= i then -- the page turns in from the side it lies on
			for _, p in ipairs(w.body:GetChildren()) do
				if p ~= list and p ~= row and p:IsA("GuiObject") and p.Visible then
					K.enter(p, 0, was < i and 60 or -60, 0.36)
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
			local light = new("Frame", { BackgroundColor3 = Color3.new(1, 1, 1), Size = u2(1, 0, 0, 3), Position = u2(0, 0, 0.5, 2), Parent = b })
			new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 1) }), Parent = light })
			local gem = K.glyph(b, "diamond", 14, u2(0, 11, 0.5, 0), Vector2.new(0.5, 0.5))
			local l = K.label(b, n, 27, u2(0, 30, 0, 0), u2(1, -30, 1, 0), nil, Enum.TextXAlignment.Left, 1)
			l.TextScaled = true
			words[i] = { word = l, gem = gem, light = light, size = l:FindFirstChildOfClass("UITextSizeConstraint") or new("UITextSizeConstraint", { MaxTextSize = 23, Parent = l }) }
			K.press(b, function()
				pick(i)
			end)
		else
			buttons[i] = K.button({ Parent = row, Size = UDim2.fromOffset(width or 150, 40), Color = C.grey, Text = n, TextSize = 21, LayoutOrder = i, OnClick = function()
				pick(i)
			end })
			buttons[i].frame.Name = n
		end
	end
	w.pick = pick
	return row
end

