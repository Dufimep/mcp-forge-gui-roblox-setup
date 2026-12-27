-- MOTION: how pieces come and go. The attribute Home keeps where a piece belongs while it is on its way, so that a second
-- start in between does not leave it somewhere else.
local moving = {} -- the one move each piece is on; a new one ends the old, so that its end cannot be taken for the new one's
local function move(o, from, to, t, wait, style, dir, done)
	if moving[o] then
		moving[o]:Cancel()
	end
	o.Position = from
	local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out, 0, false, wait or 0), { Position = to })
	moving[o] = tw
	tw.Completed:Connect(function(s)
		if moving[o] == tw then
			moving[o] = nil
			if s == Enum.PlaybackState.Completed and done then
				done()
			end
		end
	end)
	tw:Play()
end
-- comes in from beside its place
function K.enter(o, dx, dy, t, wait, style)
	local at = o:GetAttribute("Home") or o.Position
	o:SetAttribute("Home", at)
	move(o, at + UDim2.fromOffset(dx, dy), at, t or 0.36, wait, style, nil, function()
		o:SetAttribute("Home", nil)
	end)
end
-- goes out of the way; K.back brings it home
function K.leave(o, dx, dy, t)
	local at = o:GetAttribute("Home") or o.Position
	o:SetAttribute("Home", at)
	move(o, o.Position, at + UDim2.fromOffset(dx, dy), t or 0.2, 0, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
end
function K.back(o, t, wait)
	local at = o:GetAttribute("Home")
	if at then
		move(o, o.Position, at, t or 0.36, wait, Enum.EasingStyle.Back, nil, function()
			o:SetAttribute("Home", nil)
		end)
	end
end
-- grows out of nothing
function K.pop(o, t, wait, from)
	local s = o:FindFirstChildOfClass("UIScale") or new("UIScale", { Parent = o })
	s.Scale = from or 0
	TweenService:Create(s, TweenInfo.new(t or 0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0, false, wait or 0), { Scale = 1 }):Play()
end
-- words and signs appear; only for what nothing else fades meanwhile
local SEEN = { TextLabel = "TextTransparency", ImageLabel = "ImageTransparency" }
function K.fade(o, t, wait)
	local all = o:GetDescendants()
	table.insert(all, o)
	for _, d in ipairs(all) do
		local p = SEEN[d.ClassName]
		if p and d[p] < 1 then
			local at = d:GetAttribute("Seen") or d[p]
			d:SetAttribute("Seen", at)
			d[p] = 1
			local tw = TweenService:Create(d, TweenInfo.new(t or 0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, wait or 0), { [p] = at })
			tw.Completed:Connect(function(s)
				if s == Enum.PlaybackState.Completed then
					d:SetAttribute("Seen", nil)
				end
			end)
			tw:Play()
		end
	end
end
-- a ring that runs out from where something happened
function K.burst(parent, px, color, z)
	local r = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(px, px), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = z or 5, Parent = parent })
	K.round(r)
	local st = new("UIStroke", { Color = color or Color3.new(1, 1, 1), Thickness = 3, Parent = r })
	K.tween(r, 0.42, { Size = UDim2.fromOffset(px * 2.2, px * 2.2) }, Enum.EasingStyle.Quint)
	K.tween(st, 0.42, { Transparency = 1, Thickness = 0.5 }).Completed:Connect(function()
		r:Destroy()
	end)
end

-- LIFE: a slender bar between two gems. What was just lost stays pale for a moment, then runs after; low, it beats.
function K.vital(parent, w, h, pos, color, anchor)
	local tan = rgb(226, 206, 160)
	local back = new("Frame", { Name = "Vital", BackgroundTransparency = 1, Size = UDim2.fromOffset(w, h), Position = pos, AnchorPoint = anchor or Vector2.zero, Parent = parent })
	local track = new("Frame", { Name = "Track", BackgroundColor3 = rgb(22, 26, 40), BackgroundTransparency = 0.32, Size = UDim2.new(1, -h, 1, 0), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Parent = back })
	K.corner(track, 3)
	local rim = new("UIStroke", { Color = tan, Thickness = 1.2, Transparency = 0.35, Parent = track })
	local clip = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -4, 1, -4), Position = UDim2.fromOffset(2, 2), ClipsDescendants = true, Parent = track })
	local ghost = new("Frame", { Name = "Ghost", BackgroundColor3 = rgb(255, 238, 206), Size = UDim2.fromScale(0, 1), Parent = clip })
	local fill = new("Frame", { Name = "Fill", BackgroundColor3 = color, Size = UDim2.fromScale(0, 1), Parent = clip })
	new("UIGradient", { Color = ColorSequence.new(rgb(176, 186, 214), Color3.new(1, 1, 1)), Parent = fill })
	local gloss = new("Frame", { BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.74, Size = UDim2.fromScale(1, 0.42), Parent = fill })
	local head = new("Frame", { BackgroundColor3 = Color3.new(1, 1, 1), Size = UDim2.new(0.34, 0, 1, 0), Position = UDim2.fromScale(1, 0), AnchorPoint = Vector2.new(1, 0), Parent = fill })
	new("UIGradient", { Transparency = NumberSequence.new(1, 0.55), Parent = head })
	local spark = new("Frame", { BackgroundColor3 = Color3.new(1, 1, 1), Size = UDim2.new(0, 2, 1, 0), Position = UDim2.fromScale(1, 0), AnchorPoint = Vector2.new(1, 0), Parent = fill })
	local gems = {}
	for i = 0, 1 do
		local d = new("Frame", { Name = "Gem", BackgroundColor3 = rgb(22, 26, 40), Size = UDim2.fromOffset(h + 1, h + 1), Position = UDim2.new(i, i == 0 and h / 2 or -h / 2, 0.5, 0), AnchorPoint = Vector2.new(0.5, 0.5), Rotation = 45, ZIndex = 3, Parent = back })
		new("UIStroke", { Color = tan, Thickness = 1.4, Parent = d })
		gems[i + 1] = new("Frame", { BackgroundColor3 = color, Size = UDim2.new(1, -7, 1, -7), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 4, Parent = d })
	end
	local api = { back = back, fill = fill, value = 0, rim = rim }
	-- deep at the root, bright towards the point where it ends
	function api.tint(c)
		if api.color ~= c then
			api.color = c
			K.tween(fill, 0.25, { BackgroundColor3 = c })
			for _, g in ipairs(gems) do
				K.tween(g, 0.25, { BackgroundColor3 = c })
			end
		end
	end
	local beat
	function api.set(v, instant)
		v = math.clamp(v, 0, 1)
		if math.abs(v - api.value) < 0.0005 then
			return
		end
		local lost = api.value - v
		api.value = v
		if instant then
			fill.Size, ghost.Size = UDim2.fromScale(v, 1), UDim2.fromScale(v, 1)
			return
		end
		if lost > 0 then
			K.tween(fill, 0.1, { Size = UDim2.fromScale(v, 1) })
			TweenService:Create(ghost, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, 0.32), { Size = UDim2.fromScale(v, 1) }):Play()
			if lost > 0.03 then -- a real blow: the bar jolts and its rim flares
				rim.Color, rim.Transparency, rim.Thickness = Color3.new(1, 1, 1), 0, 2.4
				K.tween(rim, 0.4, { Color = tan, Transparency = 0.35, Thickness = 1.2 })
				track.Position = UDim2.new(0.5, 7, 0.5, 1)
				TweenService:Create(track, TweenInfo.new(0.38, Enum.EasingStyle.Elastic), { Position = UDim2.fromScale(0.5, 0.5) }):Play()
			end
		else
			K.tween(fill, 0.35, { Size = UDim2.fromScale(v, 1) }, Enum.EasingStyle.Quint)
			K.tween(ghost, 0.35, { Size = UDim2.fromScale(v, 1) }, Enum.EasingStyle.Quint)
		end
		local low = v > 0 and v <= 0.3
		if low and not beat then
			beat = TweenService:Create(spark, TweenInfo.new(0.45, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Size = UDim2.new(0, 14, 1, 0), BackgroundTransparency = 0.5 })
			beat:Play()
		elseif beat and not low then
			beat:Cancel()
			beat = nil
			spark.Size, spark.BackgroundTransparency = UDim2.new(0, 2, 1, 0), 0
		end
	end
	-- it opens from its middle
	function api.enter()
		back.Size = UDim2.fromOffset(h * 2, h)
		K.tween(back, 0.5, { Size = UDim2.fromOffset(w, h) }, Enum.EasingStyle.Quint)
	end
	return api
end

-- the plate over a foe: its name, a hair-thin bar with the pale remains of the last blow, a gem for those that matter
function K.foe(g, text, color, chief)
	local name = K.label(g, text, 20, UDim2.new(), UDim2.fromScale(1, 0.56), chief and color or Color3.new(1, 1, 1), nil, 1.4)
	name.TextScaled = true
	local h = chief and 9 or 7
	local back = new("Frame", { Name = "Life", BackgroundColor3 = rgb(22, 26, 40), BackgroundTransparency = 0.3, Size = UDim2.new(0.84, 0, 0, h), Position = UDim2.fromScale(0.5, 0.64), AnchorPoint = Vector2.new(0.5, 0), Parent = g })
	K.corner(back, 3)
	new("UIStroke", { Color = chief and rgb(236, 210, 150) or rgb(22, 26, 40), Thickness = 1, Transparency = 0.3, Parent = back })
	local ghost = new("Frame", { BackgroundColor3 = rgb(255, 238, 206), Size = UDim2.new(1, -2, 1, -2), Position = UDim2.fromOffset(1, 1), Parent = back })
	K.corner(ghost, 2)
	local fill = new("Frame", { Name = "Fill", BackgroundColor3 = rgb(246, 92, 84), Size = UDim2.new(1, -2, 1, -2), Position = UDim2.fromOffset(1, 1), Parent = back })
	K.corner(fill, 2)
	new("UIGradient", { Color = ColorSequence.new(Color3.new(1, 1, 1), rgb(206, 190, 200)), Rotation = 90, Parent = fill })
	if chief then
		local d = new("Frame", { BackgroundColor3 = color, Size = UDim2.fromOffset(12, 12), Position = UDim2.new(0, -4, 0.5, 0), AnchorPoint = Vector2.new(0.5, 0.5), Rotation = 45, ZIndex = 3, Parent = back })
		new("UIStroke", { Color = rgb(22, 26, 40), Thickness = 1.5, Parent = d })
	end
	local api = { back = back, name = name }
	function api.set(v)
		fill.Visible = v > 0.02
		K.tween(fill, 0.08, { Size = UDim2.new(v, -2, 1, -2) })
		TweenService:Create(ghost, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, 0.25), { Size = UDim2.new(v, -2, 1, -2) }):Play()
	end
	return api
end

