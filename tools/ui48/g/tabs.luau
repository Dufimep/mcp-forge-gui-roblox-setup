-- The pages of a window: words down the left side, the open one painted over with a stroke of the brush
function Menus.Tabs(w, names, colors, onPick, width)
	local row = new("Frame", { BackgroundTransparency = 1, Size = u2(1, 0, 0, 44), Parent = w.body })
	local side = w.frame ~= nil
	local list = side and new("Frame", { Name = "Tabs", BackgroundTransparency = 1, Size = u2(0, 200, 1, 0), Position = UDim2.fromOffset(-212, 26), Parent = w.body }) or row
	K.list(list, side and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal, side and 8 or 10, Enum.HorizontalAlignment.Left)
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
