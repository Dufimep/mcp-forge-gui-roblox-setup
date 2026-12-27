-- StarterPlayer.StarterPlayerScripts.Client.UIKit (ModuleScript)
-- UI building blocks: one visual language for the whole HUD (navy panels, gold hairlines,
-- chunky candy buttons, Fredoka headings), plus motion helpers and the responsive root.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Icons = require(ReplicatedStorage.Shared.Icons)
local Sound = require(script.Parent.Sound)

local K = {}
local rgb = Color3.fromRGB
K.Icons = Icons
K.Head = Enum.Font.FredokaOne
K.Body = Enum.Font.GothamBold
K.Title = K.Head
K.C = {
	ink = rgb(24, 18, 46), navy = rgb(32, 42, 92), deep = rgb(20, 26, 62), row = rgb(44, 56, 116), line = rgb(86, 104, 184),
	gold = rgb(255, 206, 84), ivory = rgb(255, 247, 230), soft = rgb(188, 200, 236),
	green = rgb(86, 214, 92), red = rgb(255, 92, 102), blue = rgb(72, 160, 255), purple = rgb(170, 104, 255), orange = rgb(255, 160, 60), grey = rgb(112, 122, 152), cyan = rgb(110, 226, 255),
}
local C = K.C

function K.new(class, props, children)
	local o = Instance.new(class)
	local parent
	for k, v in pairs(props or {}) do
		if k == "Parent" then
			parent = v
		else
			o[k] = v
		end
	end
	if o:IsA("GuiObject") and (not props or props.BorderSizePixel == nil) then
		o.BorderSizePixel = 0
	end
	for _, c in ipairs(children or {}) do
		c.Parent = o
	end
	if parent then
		o.Parent = parent
	end
	return o
end
local new = K.new

function K.corner(o, r)
	return new("UICorner", { CornerRadius = UDim.new(0, r or 14), Parent = o })
end
function K.stroke(o, color, t, text)
	return new("UIStroke", { Color = color or C.ink, Thickness = t or 2.5, ApplyStrokeMode = text and Enum.ApplyStrokeMode.Contextual or Enum.ApplyStrokeMode.Border, Parent = o })
end
function K.gradient(o, a, b, rot)
	return new("UIGradient", { Color = ColorSequence.new(a, b), Rotation = rot or 90, Parent = o })
end
function K.list(o, dir, pad, align, valign)
	return new("UIListLayout", { FillDirection = dir or Enum.FillDirection.Vertical, Padding = UDim.new(0, pad or 8), HorizontalAlignment = align or Enum.HorizontalAlignment.Center, VerticalAlignment = valign or Enum.VerticalAlignment.Top, SortOrder = Enum.SortOrder.LayoutOrder, Parent = o })
end
function K.pad(o, l, t, r, b)
	return new("UIPadding", { PaddingLeft = UDim.new(0, l), PaddingTop = UDim.new(0, t or l), PaddingRight = UDim.new(0, r or l), PaddingBottom = UDim.new(0, b or t or l), Parent = o })
end

-- Text with the thick ink outline used everywhere on the HUD.
function K.text(props, strokeT)
	local p = { BackgroundTransparency = 1, Font = K.Head, TextColor3 = Color3.new(1, 1, 1), TextScaled = true, Text = "" }
	for k, v in pairs(props) do
		if k ~= "MaxSize" then
			p[k] = v
		end
	end
	local t = new("TextLabel", p)
	if strokeT ~= 0 then
		K.stroke(t, C.ink, strokeT or 2.5, true)
	end
	if p.TextScaled and props.MaxSize then
		new("UITextSizeConstraint", { MaxTextSize = props.MaxSize, Parent = t })
	end
	return t
end
local baseText = K.text
-- Phones draw the 640-unit design on ~390 points: nothing may be set smaller than this there.
local MIN_PHONE = 16
local phone
function K.isPhone()
	if phone == nil then
		local cam = workspace.CurrentCamera
		if not cam or cam.ViewportSize.Y < 10 then
			return false
		end
		phone = K.isTouch() and cam.ViewportSize.Y < 620
	end
	return phone
end
function K.label(parent, text, size, pos, dims, color, align, strokeT, font)
	if size < MIN_PHONE and K.isPhone() then
		size = MIN_PHONE
	end
	return baseText({ Parent = parent, Text = text, TextScaled = false, TextSize = size, Position = pos, Size = dims, TextColor3 = color or Color3.new(1, 1, 1), TextXAlignment = align or Enum.TextXAlignment.Center, Font = font or K.Head, TextWrapped = true }, strokeT)
end

-- the edge of a side frame, in its colour
function K.edge(o, color)
	return K.stroke(o, color, 3)
end

function K.icon(parent, id, size, pos, anchor)
	local cell = Icons.Cell[id]
	return new("ImageLabel", { BackgroundTransparency = 1, Image = cell and cell[1] or Icons[id] or id or "", ImageRectOffset = cell and cell[2] or Vector2.zero, ImageRectSize = cell and cell[3] or Vector2.zero, Size = size, Position = pos or UDim2.new(), AnchorPoint = anchor or Vector2.zero, ScaleType = Enum.ScaleType.Fit, Parent = parent })
end
-- another picture on the same label
function K.setIcon(label, id)
	local cell = Icons.Cell[id]
	label.Image = cell and cell[1] or Icons[id] or id or ""
	label.ImageRectOffset = cell and cell[2] or Vector2.zero
	label.ImageRectSize = cell and cell[3] or Vector2.zero
end

function K.tween(o, t, props, style, dir)
	local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end

-- Press / hover feedback for any button.
function K.press(btn, onClick, silent)
	local scale = btn:FindFirstChildOfClass("UIScale") or new("UIScale", { Parent = btn })
	local function to(v, t)
		K.tween(scale, t or 0.12, { Scale = v }, Enum.EasingStyle.Back)
	end
	btn.MouseEnter:Connect(function()
		to(1.06)
	end)
	btn.MouseLeave:Connect(function()
		to(1)
	end)
	btn.MouseButton1Down:Connect(function()
		to(0.9, 0.07)
	end)
	btn.MouseButton1Up:Connect(function()
		to(1.04)
	end)
	btn.Activated:Connect(function(...)
		if not silent then
			Sound.Play("click")
		end
		to(1)
		onClick(...)
	end)
	return btn
end

-- What is a disc says so itself
function K.round(o)
	return new("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = o })
end
-- A field: something lies in here. Dark navy with the thick ink edge, like every plate on the HUD.
function K.field(o, clear)
	o.BackgroundColor3, o.BackgroundTransparency = C.deep, clear or 0.12
	K.corner(o, 18)
	K.stroke(o, C.ink, 3)
	return o
end
-- A tile in the colour of what it stands for (grey: a plain row of the menu). set(color), pick(true): the one looked at, edged in white
local PLAIN = { [C.grey] = true, [C.soft] = true }
local function plate(o, radius)
	o.BackgroundTransparency = 0
	K.corner(o, radius or 14)
	local st = K.stroke(o, C.ink, 3)
	K.gradient(o, Color3.new(1, 1, 1), rgb(168, 172, 202))
	local api, color, on = { frame = o, stroke = st }, nil, false
	local function show()
		st.Color = on and Color3.new(1, 1, 1) or PLAIN[color] and C.ink or color
		st.Thickness = on and 4.5 or 3
	end
	function api.set(c, dim)
		color = c
		o.BackgroundColor3 = PLAIN[c] and C.row or c:Lerp(C.deep, dim and 0.8 or 0.62)
		show()
		return api
	end
	function api.pick(v)
		on = v == true
		show()
		return api
	end
	return api
end
function K.card(o, color)
	return plate(o, 16).set(color)
end
-- A thing somebody owns, in a grid: a tile in the colour of its rank, its picture, its name, how many of it. tall: the name stands
-- below the picture, in two lines. set({ color, count, name, dim }), icon(id), pick(on)
function K.thing(b, icon, tall)
	local tile = plate(b)
	local ic = K.icon(b, icon, tall and UDim2.fromScale(0.68, 0.54) or UDim2.fromScale(0.74, 0.66), UDim2.fromScale(0.5, tall and 0.37 or 0.53), Vector2.new(0.5, 0.5))
	local name = K.label(b, "", 15, tall and UDim2.new(0, 3, 1, -42) or UDim2.fromOffset(3, 2), tall and UDim2.new(1, -6, 0, 38) or UDim2.new(1, -6, 0, 20), nil, nil, 2)
	if not tall then
		name.TextWrapped, name.TextTruncate = false, Enum.TextTruncate.AtEnd
	end
	local n = K.label(b, "", 17, tall and UDim2.new(0, 4, 0, 3) or UDim2.new(0, 4, 1, -23), UDim2.new(1, -9, 0, 20), C.gold, Enum.TextXAlignment.Right, 2.4)
	n.TextWrapped = false
	local api = { frame = b, ic = ic, name = name, n = n }
	function api.set(o)
		tile.set(o.color or C.soft, o.dim)
		ic.ImageTransparency = o.dim and 0.6 or 0
		if o.count then
			n.Text = o.count
		end
		if o.name then
			name.Text = o.name
		end
		return api
	end
	function api.icon(id)
		K.setIcon(ic, id)
	end
	api.pick = tile.pick
	tile.set(C.soft)
	return api
end

-- Candy button: coloured face on a darker lip.
function K.button(props)
	local color = props.Color or C.green
	local b = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundColor3 = color:Lerp(C.ink, 0.45), Size = props.Size, Position = props.Position or UDim2.new(), AnchorPoint = props.AnchorPoint or Vector2.zero, LayoutOrder = props.LayoutOrder or 0, Parent = props.Parent })
	K.corner(b, props.Radius or 14)
	K.stroke(b, C.ink, 3)
	local face = new("Frame", { Name = "Face", BackgroundColor3 = color, Size = UDim2.new(1, 0, 1, -5), Parent = b })
	K.corner(face, props.Radius or 14)
	local grad = K.gradient(face, Color3.new(1, 1, 1), rgb(205, 205, 215))
	local shine = new("Frame", { BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.72, Size = UDim2.new(1, -12, 0.34, 0), Position = UDim2.fromOffset(6, 4), Parent = face })
	K.corner(shine, 10)
	local t = K.text({ Name = "Label", Parent = face, Text = props.Text or "", Size = UDim2.new(1, -16, 0.72, 0), Position = UDim2.fromScale(0.5, 0.52), AnchorPoint = Vector2.new(0.5, 0.5), MaxSize = props.TextSize or 26, ZIndex = 2 })
	if props.Icon then
		K.icon(face, props.Icon, UDim2.new(0, 30, 0, 30), UDim2.new(0, 8, 0.5, 0), Vector2.new(0, 0.5)).ZIndex = 2
		t.Size = UDim2.new(1, -52, 0.72, 0)
		t.Position = UDim2.new(0.5, 18, 0.52, 0)
	end
	if props.OnClick then
		K.press(b, props.OnClick, props.Silent)
	end
	local api = { frame = b, label = t, face = face }
	function api.set(text, newColor)
		t.Text = text
		if newColor then
			face.BackgroundColor3 = newColor
			b.BackgroundColor3 = newColor:Lerp(C.ink, 0.45)
		end
	end
	return api
end

function K.bar(parent, size, pos, color, anchor, height)
	local back = new("Frame", { BackgroundColor3 = C.deep, Size = size, Position = pos, AnchorPoint = anchor or Vector2.zero, Parent = parent })
	K.corner(back, height or 14)
	K.stroke(back, C.ink, 3)
	local clip = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -8, 1, -8), Position = UDim2.fromOffset(4, 4), ClipsDescendants = true, Parent = back })
	K.corner(clip, height and height - 3 or 11)
	local fill = new("Frame", { Name = "Fill", BackgroundColor3 = color, Size = UDim2.fromScale(0, 1), Parent = clip })
	K.corner(fill, height and height - 3 or 11)
	K.gradient(fill, Color3.new(1, 1, 1), rgb(200, 200, 210))
	local api = { back = back, fill = fill, value = 0 }
	function api.set(v, instant)
		v = math.clamp(v, 0, 1)
		if math.abs(v - api.value) < 0.0005 then
			return
		end
		api.value = v
		if instant then
			fill.Size = UDim2.fromScale(v, 1)
		else
			K.tween(fill, 0.22, { Size = UDim2.fromScale(v, 1) })
		end
	end
	return api
end

-- A panel with the blade pattern behind its content.
function K.panel(parent, size, pos, anchor, color)
	local f = new("Frame", { BackgroundColor3 = color or C.navy, Size = size, Position = pos, AnchorPoint = anchor or Vector2.zero, Parent = parent })
	K.corner(f, 20)
	K.stroke(f, C.ink, 4)
	K.gradient(f, Color3.new(1, 1, 1), rgb(180, 186, 220))
	return f
end

function K.pattern(parent, transparency, radius)
	local img = new("ImageLabel", { Name = "Pattern", BackgroundTransparency = 1, Image = Icons.Pattern, ImageTransparency = transparency or 0.9, ScaleType = Enum.ScaleType.Tile, TileSize = UDim2.fromOffset(96, 96), Size = UDim2.fromScale(1, 1), Parent = parent })
	K.corner(img, radius or 18)
	return img
end

-- A 3D preview of an asset (a part-built figure or a single mesh). Its front (-Z) faces the camera.
function K.viewport(parent, src, size, pos, anchor, opts)
	opts = opts or {}
	local v = new("ViewportFrame", { BackgroundTransparency = 1, Size = size, Position = pos or UDim2.new(), AnchorPoint = anchor or Vector2.zero, Ambient = rgb(186, 182, 214), LightColor = rgb(255, 250, 240), LightDirection = Vector3.new(-0.6, -1, -0.8), Parent = parent })
	local holder = new("WorldModel", { Parent = v })
	local cam = new("Camera", { FieldOfView = 30, Parent = v })
	v.CurrentCamera = cam
	local api = { frame = v }
	local base
	local function aim(size3)
		local r = math.max(size3.Y, size3.X * 0.92, size3.Z * 0.8) * 0.5
		local dist = r / math.tan(math.rad(15)) * (opts.zoom or 1.1)
		cam.CFrame = CFrame.lookAt(Vector3.new(dist * (opts.side or 0.3), dist * 0.16, -dist * 0.95), Vector3.zero)
	end
	function api.set(model)
		holder:ClearAllChildren()
		api.part = nil
		if not model then
			return
		end
		local m = model:Clone()
		if m:IsA("BasePart") then
			m.Anchored = true
			local wrap = Instance.new("Model")
			m.Parent = wrap
			wrap.PrimaryPart = m
			m = wrap
		end
		-- static copies need no welds: every part is anchored and moved by its pivot
		for _, d in ipairs(m:GetDescendants()) do
			if d:IsA("BasePart") then
				d.Anchored = true
				if d.Name == "Root" then
					d.Transparency = 1
				end
			elseif d:IsA("JointInstance") or d:IsA("WeldConstraint") then
				d:Destroy()
			end
		end
		m.Parent = holder
		api.part = m
		local mid, box = m:GetBoundingBox()
		base = CFrame.new(-mid.Position) * m:GetPivot()
		m:PivotTo(base)
		aim(box)
	end
	function api.spin(angle)
		if api.part then
			api.part:PivotTo(CFrame.Angles(0, angle, 0) * base)
		end
	end
	function api.tint(color, amount)
		if api.part then
			for _, d in ipairs(api.part:GetDescendants()) do
				if d:IsA("BasePart") then
					d.Color = d.Color:Lerp(color, amount)
				end
			end
		end
	end
	api.set(src)
	return api
end

-- A round emblem made of one or two effect sprites on a coloured disc (techniques, ultimates, eyes).
function K.emblem(parent, art, c1, c2, px, pos, anchor)
	local f = new("Frame", { Name = "Emblem", BackgroundColor3 = Color3.new(1, 1, 1), Size = typeof(px) == "UDim2" and px or UDim2.fromOffset(px, px), Position = pos or UDim2.new(), AnchorPoint = anchor or Vector2.zero, ClipsDescendants = false, Parent = parent })
	new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = f })
	local grad = new("UIGradient", { Rotation = 60, Parent = f })
	local back = new("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1.06, 1.06), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Parent = f })
	local front = new("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(0.78, 0.78), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Parent = f })
	local api = { frame = f, front = front, back = back }
	function api.set(a, x1, x2, dim)
		a = a or { "star" }
		local k = dim and 0.55 or 0
		local dark = rgb(12, 8, 26)
		grad.Color = ColorSequence.new(x2:Lerp(dark, 0.25 + k * 0.5), x2:Lerp(dark, 0.72))
		front.Image = Icons.Vfx[a[1]] or Icons.Still[a[1]] or ""
		front.Rotation = a.rot or 0
		front.ImageColor3 = x1:Lerp(Color3.new(1, 1, 1), 0.25):Lerp(rgb(110, 110, 130), k)
		back.Image = a[2] and (Icons.Vfx[a[2]] or Icons.Still[a[2]]) or ""
		back.Visible = a[2] ~= nil
		back.ImageColor3 = x2:Lerp(Color3.new(1, 1, 1), 0.3):Lerp(rgb(80, 80, 100), k)
		back.ImageTransparency = 0.3
	end
	api.set(art, c1, c2)
	return api
end

-- Two crossed blades on a red and blue disc: the mark of a duel.
function K.duelIcon(parent, px, pos, anchor)
	local f = new("Frame", { Name = "DuelIcon", BackgroundColor3 = Color3.new(1, 1, 1), Size = UDim2.fromOffset(px, px), Position = pos or UDim2.new(), AnchorPoint = anchor or Vector2.zero, Parent = parent })
	new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = f })
	new("UIGradient", { Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, rgb(58, 134, 255)), ColorSequenceKeypoint.new(0.46, rgb(40, 60, 170)), ColorSequenceKeypoint.new(0.54, rgb(170, 34, 60)), ColorSequenceKeypoint.new(1, rgb(255, 92, 84)) }), Parent = f })
	K.stroke(f, C.ink, 3)
	for side = -1, 1, 2 do
		-- blade, guard, grip
		local b = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(0.2, 1.02), Position = UDim2.fromScale(0.5, 0.48), AnchorPoint = Vector2.new(0.5, 0.5), Rotation = side * 42, Parent = f })
		local blade = new("Frame", { BackgroundColor3 = Color3.new(1, 1, 1), Size = UDim2.fromScale(0.52, 0.66), Position = UDim2.fromScale(0.5, 0), AnchorPoint = Vector2.new(0.5, 0), Parent = b })
		new("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = blade })
		K.gradient(blade, rgb(255, 255, 255), side == 1 and rgb(150, 200, 255) or rgb(255, 184, 170))
		K.stroke(blade, C.ink, math.max(1.2, px / 34))
		local guard = new("Frame", { BackgroundColor3 = C.gold, Size = UDim2.fromScale(1.5, 0.09), Position = UDim2.fromScale(0.5, 0.65), AnchorPoint = Vector2.new(0.5, 0), Parent = b })
		new("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = guard })
		K.stroke(guard, C.ink, math.max(1.2, px / 34))
		local grip = new("Frame", { BackgroundColor3 = rgb(96, 62, 60), Size = UDim2.fromScale(0.44, 0.22), Position = UDim2.fromScale(0.5, 0.74), AnchorPoint = Vector2.new(0.5, 0), Parent = b })
		new("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = grip })
		K.stroke(grip, C.ink, math.max(1.2, px / 34))
	end
	return f
end

-- Three friends side by side: the mark of a party.
function K.partyIcon(parent, px, pos, anchor)
	local f = new("Frame", { Name = "PartyIcon", BackgroundColor3 = Color3.new(1, 1, 1), Size = UDim2.fromOffset(px, px), Position = pos or UDim2.new(), AnchorPoint = anchor or Vector2.zero, Parent = parent })
	new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = f })
	K.gradient(f, rgb(64, 220, 190), rgb(22, 96, 132))
	K.stroke(f, C.ink, 3)
	local line = math.max(1.2, px / 30)
	for i, s in ipairs({ { 0.27, 0.36, 0.2, rgb(255, 214, 110) }, { 0.73, 0.36, 0.2, rgb(150, 214, 255) }, { 0.5, 0.31, 0.27, Color3.new(1, 1, 1) } }) do
		local x, y, r, c = s[1], s[2], s[3], s[4]
		local clip = new("Frame", { BackgroundTransparency = 1, ClipsDescendants = true, Size = UDim2.fromScale(r * 2.1, r * 1.2), Position = UDim2.fromScale(x, y + r * 0.62), AnchorPoint = Vector2.new(0.5, 0), ZIndex = i, Parent = f })
		local body = new("Frame", { BackgroundColor3 = c, Size = UDim2.fromScale(0.86, 1.6), Position = UDim2.fromScale(0.5, 0.06), AnchorPoint = Vector2.new(0.5, 0), ZIndex = i, Parent = clip })
		new("UICorner", { CornerRadius = UDim.new(0.45, 0), Parent = body })
		K.stroke(body, C.ink, line)
		local head = new("Frame", { BackgroundColor3 = c, Size = UDim2.fromScale(r, r), Position = UDim2.fromScale(x, y), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = i, Parent = f })
		new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = head })
		K.stroke(head, C.ink, line)
	end
	return f
end

-- A cooldown ring: set(0..1) shows that share of the circle, clockwise from the top.
function K.ring(parent, inset, thickness, color)
	local holder = new("Frame", { Name = "Ring", BackgroundTransparency = 1, Size = UDim2.new(1, -inset * 2, 1, -inset * 2), Position = UDim2.fromOffset(inset, inset), Visible = false, ZIndex = 5, Parent = parent })
	local grads = {}
	for i = 1, 2 do
		local clip = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(0.5, thickness, 1, thickness * 2), Position = i == 1 and UDim2.new(0.5, 0, 0, -thickness) or UDim2.new(0, -thickness, 0, -thickness), ClipsDescendants = true, ZIndex = 5, Parent = holder })
		local c = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(2, -thickness * 2, 1, -thickness * 2), Position = i == 1 and UDim2.new(-1, thickness, 0, thickness) or UDim2.new(0, thickness, 0, thickness), ZIndex = 5, Parent = clip })
		new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = c })
		local s = new("UIStroke", { Color = color or Color3.new(1, 1, 1), Thickness = thickness, Parent = c })
		grads[i] = new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(0.501, 1), NumberSequenceKeypoint.new(1, 1) }), Parent = s })
	end
	local api = { frame = holder }
	function api.set(k)
		holder.Visible = k > 0.001
		local deg = math.clamp(k, 0, 1) * 360
		grads[1].Rotation = math.min(180, deg)
		grads[2].Rotation = math.max(180, deg)
	end
	api.set(0)
	return api
end

-- Responsive root: every HUD layer lives in a 1280x720 design space scaled to the screen.
function K.root(name, order)
	local gui = new("ScreenGui", { Name = name, ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = order or 1, ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
	pcall(function()
		gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	end)
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	local root = new("Frame", { Name = "Root", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = gui })
	local scale = new("UIScale", { Parent = root })
	local function fit()
		local size = gui.AbsoluteSize
		if size.X < 10 then
			return
		end
		local touch = K.isTouch() and size.Y < 620
		local s = math.clamp(math.min(size.X / (touch and 1180 or 1280), size.Y / (touch and 640 or 720)), 0.5, 1.6)
		scale.Scale = s
		root.Size = UDim2.fromScale(1 / s, 1 / s)
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	fit()
	return root, gui, scale
end

function K.isTouch()
	local UIS = game:GetService("UserInputService")
	if not UIS.TouchEnabled then
		return false
	end
	local ok, preferred = pcall(function()
		return UIS.PreferredInput == Enum.PreferredInput.Touch
	end)
	return (ok and preferred) or not UIS.KeyboardEnabled
end

return K
