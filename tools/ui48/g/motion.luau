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
-- ink flies where something was touched, and a ring runs out from it
function K.burst(parent, px, color, z)
	local c = color or WHITE
	local s = K.art(parent, "splash", UDim2.fromOffset(px * 0.7, px * 0.7), UDim2.fromScale(0.5, 0.5), MID, c, 0.05, z or 5)
	s.Rotation = os.clock() * 700 % 360
	K.tween(s, 0.34, { Size = UDim2.fromOffset(px * 2.4, px * 2.4) }, Enum.EasingStyle.Quint)
	TweenService:Create(s, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, 0.1), { ImageTransparency = 1 }):Play()
	local r = K.art(parent, "ring", UDim2.fromOffset(px, px), UDim2.fromScale(0.5, 0.5), MID, WHITE, 0.1, z or 5)
	K.tween(r, 0.44, { Size = UDim2.fromOffset(px * 3, px * 3), Rotation = 150 }, Enum.EasingStyle.Quint)
	K.tween(r, 0.44, { ImageTransparency = 1 }).Completed:Connect(function()
		s:Destroy()
		r:Destroy()
	end)
end
-- light runs over it
function K.shine(o, wait, z)
	local clip = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ClipsDescendants = true, ZIndex = z or 6, Parent = o })
	local s = K.art(clip, "sheen", UDim2.new(0.8, 0, 1.3, 0), UDim2.fromScale(-0.9, 0.5), Vector2.new(0, 0.5), nil, 0.35)
	TweenService:Create(s, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut, 0, false, wait or 0), { Position = UDim2.fromScale(1.3, 0.5) }):Play()
	task.delay((wait or 0) + 0.6, function()
		clip:Destroy()
	end)
end
-- THE PAGE TURNS: three strokes of a wide brush cross the screen; while they cover it the page behind them is changed
local canvas
local function stage()
	if not (canvas and canvas.Parent) then
		canvas = new("ScreenGui", { Name = "Brush", IgnoreGuiInset = true, ResetOnSpawn = false, DisplayOrder = 80, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = Players.LocalPlayer:WaitForChild("PlayerGui") })
	end
	return canvas
end
function K.sweep(back, colors)
	local g, m = stage(), K.mood
	for i, c in ipairs(colors or { m.pop, m.main, m.ink }) do
		local y = ({ 0.14, 0.86, 0.5 })[i]
		local b = K.art(g, "band", UDim2.fromScale(1.75, i == 3 and 0.74 or 0.66), UDim2.fromScale(back and 2.0 or -1.0, y + (back and -0.12 or 0.12)), MID, c, 0, i)
		b.Rotation = back and 171 or -9
		local t = TweenService:Create(b, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, (i - 1) * 0.035), { Position = UDim2.fromScale(0.5, y) })
		t.Completed:Connect(function()
			TweenService:Create(b, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, (3 - i) * 0.03), { Position = UDim2.fromScale(back and -1.1 or 2.1, y + (back and 0.12 or -0.12)) }):Play()
			task.delay(0.4, function()
				b:Destroy()
			end)
		end)
		t:Play()
	end
end
K.COVER = 0.2 -- seconds until the strokes have closed over the screen
-- the picture that was touched flies over to its new place
function K.fly(from, to, wait)
	local g = stage()
	local s0, s1 = from.AbsoluteSize, to.AbsoluteSize
	if s0.X < 4 or s1.X < 4 then
		return
	end
	local function at(o)
		local p = o.AbsolutePosition + o.AbsoluteSize / 2 - g.AbsolutePosition
		return UDim2.fromOffset(p.X, p.Y)
	end
	local c = from:Clone()
	for _, k in ipairs(c:GetChildren()) do
		k:Destroy()
	end
	c.AnchorPoint, c.Position, c.Size, c.ZIndex, c.Parent = MID, at(from), UDim2.fromOffset(s0.X, s0.Y), 10, g
	to.Visible = false
	K.tween(c, 0.16, { Size = UDim2.fromOffset(s0.X * 1.9, s0.Y * 1.9), Rotation = -12 }, Enum.EasingStyle.Back)
	task.delay(0.16, function()
		K.tween(c, 0.34, { Position = at(to), Size = UDim2.fromOffset(s1.X, s1.Y), Rotation = to.Rotation }, Enum.EasingStyle.Quint)
		task.delay(0.35, function()
			c:Destroy()
			to.Visible = true
			K.pop(to, 0.3, 0, 1.35)
		end)
	end)
end

-- LIFE: one stroke of the brush. What was just lost stays pale for a moment, then runs after; low, it beats.
function K.vital(parent, w, h, pos, color, anchor)
	local a = ART.dash
	local back = new("Frame", { Name = "Vital", BackgroundTransparency = 1, Size = UDim2.fromOffset(w, h), Position = pos, AnchorPoint = anchor or Vector2.zero, Parent = parent })
	local track = new("Frame", { Name = "Track", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = MID, Parent = back })
	local rim = K.wear(K.art(track, "dash", UDim2.new(1.04, 14, 1, h * 1.5), UDim2.new(0.5, 6, 0.5, 0), MID, nil, 0.12), "ImageColor3", "ink")
	local function stroke(c, z)
		return K.art(track, "dash", UDim2.new(0, 0, 1, h * 0.72), UDim2.new(0, -2, 0.5, 0), Vector2.new(0, 0.5), c, 0, z)
	end
	local function cut(o, v, t, wait, style)
		local goal = { Size = UDim2.new(v, 0, 1, h * 0.72), ImageRectSize = Vector2.new(a[4] * 0.8 * v, a[5]) }
		if t then
			TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, wait or 0), goal):Play()
		else
			o.Size, o.ImageRectSize = goal.Size, goal.ImageRectSize
		end
	end
	local ghost, fill = stroke(rgb(255, 240, 214), 2), stroke(color, 3)
	ghost.Name, fill.Name = "Ghost", "Fill"
	local gloss = new("Frame", { BackgroundColor3 = WHITE, BackgroundTransparency = 0.6, Size = UDim2.new(1, -h, 0, math.max(2, h * 0.16)), Position = UDim2.new(0, h * 0.4, 0.3, 0), ZIndex = 2, Parent = fill })
	K.round(gloss)
	local tip = K.art(fill, "glint", UDim2.fromOffset(h * 2.6, h * 2.6), UDim2.new(1, -h * 0.2, 0.5, 0), MID, nil, 0.1, 3)
	local api = { back = back, fill = fill, value = 0, rim = rim, track = track }
	function api.tint(c)
		if api.color ~= c then
			api.color = c
			K.tween(fill, 0.25, { ImageColor3 = c })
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
			cut(fill, v)
			cut(ghost, v)
			return
		end
		if lost > 0 then
			cut(fill, v, 0.1)
			cut(ghost, v, 0.5, 0.32)
			if lost > 0.03 then -- a real blow: the bar jolts, sparks fly from where it ends now
				track.Position, track.Rotation = UDim2.new(0.5, 9, 0.5, 2), 1.6
				TweenService:Create(track, TweenInfo.new(0.42, Enum.EasingStyle.Elastic), { Position = UDim2.fromScale(0.5, 0.5), Rotation = 0 }):Play()
				local at = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(), Position = UDim2.fromScale(v, 0.5), ZIndex = 5, Parent = track })
				K.burst(at, h * 1.5, api.color or color)
				task.delay(0.6, function()
					at:Destroy()
				end)
			end
		else
			cut(fill, v, 0.4, 0, Enum.EasingStyle.Quint)
			cut(ghost, v, 0.4, 0, Enum.EasingStyle.Quint)
			if lost < -0.03 then
				K.shine(track)
			end
		end
		local low = v > 0 and v <= 0.3
		if low and not beat then
			beat = TweenService:Create(tip, TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Size = UDim2.fromOffset(h * 5, h * 5), Rotation = 45 })
			beat:Play()
		elseif beat and not low then
			beat:Cancel()
			beat = nil
			tip.Size, tip.Rotation = UDim2.fromOffset(h * 2.6, h * 2.6), 0
		end
	end
	-- it is painted from its middle outwards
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
	local h = chief and 11 or 8
	local back = new("Frame", { Name = "Life", BackgroundColor3 = C.ink, BackgroundTransparency = 0.3, Size = UDim2.new(0.84, 0, 0, h), Position = UDim2.fromScale(0.5, 0.64), AnchorPoint = Vector2.new(0.5, 0), Parent = g })
	K.corner(back, 3)
	new("UIStroke", { Color = chief and rgb(236, 210, 150) or C.ink, Thickness = 1, Transparency = 0.3, Parent = back })
	local ghost = new("Frame", { BackgroundColor3 = rgb(255, 238, 206), Size = UDim2.new(1, -2, 1, -2), Position = UDim2.fromOffset(1, 1), Parent = back })
	K.corner(ghost, 2)
	local fill = new("Frame", { Name = "Fill", BackgroundColor3 = rgb(255, 74, 92), Size = UDim2.new(1, -2, 1, -2), Position = UDim2.fromOffset(1, 1), Parent = back })
	K.corner(fill, 2)
	new("UIGradient", { Color = ColorSequence.new(Color3.new(1, 1, 1), rgb(206, 190, 200)), Rotation = 90, Parent = fill })
	if chief then
		local d = new("Frame", { BackgroundColor3 = color, Size = UDim2.fromOffset(12, 12), Position = UDim2.new(0, -4, 0.5, 0), AnchorPoint = Vector2.new(0.5, 0.5), Rotation = 45, ZIndex = 3, Parent = back })
		new("UIStroke", { Color = C.ink, Thickness = 1.5, Parent = d })
	end
	local api = { back = back, name = name }
	function api.set(v)
		fill.Visible = v > 0.02
		K.tween(fill, 0.08, { Size = UDim2.new(v, -2, 1, -2) })
		TweenService:Create(ghost, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, 0.25), { Size = UDim2.new(v, -2, 1, -2) }):Play()
	end
	return api
end

