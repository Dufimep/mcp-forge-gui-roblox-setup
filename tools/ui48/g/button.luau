	local b = new("TextButton", { Text = "", BackgroundTransparency = 1, AutoButtonColor = false, Size = props.Size, Position = props.Position or UDim2.new(), AnchorPoint = props.AnchorPoint or Vector2.zero, LayoutOrder = props.LayoutOrder or 0, Parent = props.Parent })
	local lip = K.cut(b, "pill", UDim2.new(1, 6, 1, 5), UDim2.new(0.5, 0, 0, 2), Vector2.new(0.5, 0), C.ink)
	local face = new("Frame", { Name = "Face", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, -4), Parent = b })
	local skin = K.cut(face, "pill", UDim2.fromScale(1, 1))
	K.gradient(skin, WHITE, rgb(196, 176, 220))
	local gloss = K.art(face, "dash", UDim2.new(0.62, 0, 0.26, 0), UDim2.new(0.07, 0, 0.1, 0), nil, WHITE, 0.52)
	local wide = props.Size.X.Scale > 0 or props.Size.X.Offset >= 118
	local tall = props.Size.Y.Scale > 0 and 40 or props.Size.Y.Offset
	local pic = wide and props.Icon
	local t = K.text({ Name = "Label", Parent = face, Text = props.Text or "", TextColor3 = C.slate, Size = UDim2.new(1, pic and -(tall + 22) or -22, 0.74, 0), Position = UDim2.new(0.5, pic and tall / 2 - 4 or 0, 0.52, 0), AnchorPoint = MID, MaxSize = props.TextSize and math.min(props.TextSize + 2, 27) or 25, ZIndex = 2 }, 1.5)
	local rim = t:FindFirstChildOfClass("UIStroke")
	if pic then
		local mark = K.icon(face, props.Icon, UDim2.fromOffset(tall + 4, tall + 4), UDim2.new(0, -4, 0.5, -2), Vector2.new(0, 0.5))
		mark.ZIndex, mark.Rotation = 3, -7
	end
	local function tone(c)
		local off = c == C.grey
		local pale = c == C.gold or c == C.ivory or c == C.cyan
		skin.ImageColor3 = off and rgb(132, 120, 184) or c
		lip.ImageColor3 = off and rgb(72, 54, 128) or c:Lerp(rgb(70, 16, 90), 0.62)
		gloss.ImageTransparency = off and 0.8 or 0.52
		t.TextColor3 = off and C.soft or pale and C.slate or WHITE
		rim.Transparency = (off or pale) and 1 or 0.35
		rim.Color = c:Lerp(rgb(70, 16, 90), 0.7)
	end
	tone(color)
	-- the paint goes down onto its lip under the thumb and springs back
	b.MouseButton1Down:Connect(function()
		K.tween(face, 0.05, { Position = UDim2.fromOffset(0, 4) })
	end)
	local function up()
		K.tween(face, 0.22, { Position = UDim2.new() }, Enum.EasingStyle.Back)
	end
	b.MouseButton1Up:Connect(up)
	b.MouseLeave:Connect(up)
	b.Activated:Connect(function()
		up()
		if wide then
			K.burst(face, tall * 0.8, WHITE, 0)
			K.shine(face)
		end
	end)
