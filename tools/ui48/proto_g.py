# the game's screens in the manner the user asked for (clean HUD with white glyphs, windows over the whole screen, cream pills)
import sys
S='/tmp/claude-0/s/451803826324/scratchpad/lean/'; O='/home/user/guardian-rising/'
C='src/StarterPlayer/StarterPlayerScripts/Client/'
def load(n): return open(O+C+n).read()
def save(n,s): open(S+C+n,'w').write(s)
def r(s,a,b,n=1):
    assert s.count(a)==n,(s.count(a),a[:90]); return s.replace(a,b)
k=load('UIKit.luau')
names=open(S+'glyphs.txt').read().split()
k=r(k,'local K = {}\n','''local K = {}
local GLYPH = {}
for i, n in ipairs(string.split("%s", " ")) do
	GLYPH[n] = Vector2.new((i - 1) %% 8 * 128, (i - 1) // 8 * 128)
end
'''%' '.join(names))
k=r(k,'K.Head = Enum.Font.FredokaOne','K.Head = Enum.Font.GothamBlack')
k=r(k,'''	ink = rgb(24, 18, 46), navy = rgb(32, 42, 92), deep = rgb(20, 26, 62), row = rgb(44, 56, 116), line = rgb(86, 104, 184),
	gold = rgb(255, 206, 84), ivory = rgb(255, 247, 230), soft = rgb(188, 200, 236),
	green = rgb(86, 214, 92), red = rgb(255, 92, 102), blue = rgb(72, 160, 255), purple = rgb(170, 104, 255), orange = rgb(255, 160, 60), grey = rgb(112, 122, 152), cyan = rgb(110, 226, 255),''',
'''	ink = rgb(24, 29, 42), navy = rgb(62, 72, 98), deep = rgb(40, 47, 67), row = rgb(84, 96, 124), line = rgb(211, 196, 160),
	gold = rgb(255, 216, 140), ivory = rgb(236, 229, 216), soft = rgb(214, 219, 230), slate = rgb(73, 83, 102),
	green = rgb(150, 206, 96), red = rgb(236, 112, 100), blue = rgb(104, 176, 236), purple = rgb(176, 140, 228), orange = rgb(240, 178, 92), grey = rgb(122, 130, 150), cyan = rgb(150, 226, 240),''')
k=r(k,'''function K.stroke(o, color, t, text)
	return new("UIStroke", {''','''function K.stroke(o, color, t, text)
	local none = not text and (color == nil or color == C.ink)
	return new("UIStroke", { Transparency = none and 1 or text and 0.5 or 0,''')
k=r(k,'Thickness = t or 2.5, ApplyStrokeMode','Thickness = math.min(t or 2.5, text and 1.3 or 2), ApplyStrokeMode')
k=r(k,'	return new("UIGradient", { Color = ColorSequence.new(a, b), Rotation = rot or 90, Parent = o })','	return new("UIGradient", { Color = ColorSequence.new(a, a:Lerp(b, 0.1)), Rotation = rot or 90, Parent = o })')
k=r(k,'	if strokeT ~= 0 then\n		K.stroke(t','	t.FontFace = Font.new("rbxasset://fonts/families/Nunito.json", p.Font == K.Body and Enum.FontWeight.Bold or Enum.FontWeight.ExtraBold)\n	if strokeT ~= 0 then\n		K.stroke(t')
k=r(k,'function K.icon(parent, id','''-- a white glyph; color: another colour. shade: a soft shadow, for what stands on the open screen
function K.glyph(parent, name, px, pos, anchor, color, shade)
	local function put(at, c, t)
		return new("ImageLabel", { Name = "Glyph", BackgroundTransparency = 1, Image = "rbxassetid://999000111", ImageRectOffset = GLYPH[name], ImageRectSize = Vector2.new(128, 128), ImageColor3 = c, ImageTransparency = t, Size = UDim2.fromOffset(px, px), Position = at, AnchorPoint = anchor or Vector2.zero, ScaleType = Enum.ScaleType.Fit, Parent = parent })
	end
	pos = pos or UDim2.new()
	if shade then
		put(pos + UDim2.fromOffset(1.5, 2), C.ink, 0.5)
	end
	return put(pos, color or Color3.new(1, 1, 1), 0)
end
function K.Glyph(name)
	return GLYPH[name]
end
function K.icon(parent, id''')
# fields and cards
k=r(k,'o.BackgroundColor3, o.BackgroundTransparency = C.deep, clear or 0.12\n	K.corner(o, 18)','o.BackgroundColor3, o.BackgroundTransparency = C.ink, clear or 0.62\n	K.corner(o, 8)')
i=k.index('local PLAIN = '); j=k.index('function K.card(o, color)')
k=k[:i]+'''local PLAIN = { [C.grey] = true, [C.soft] = true }
local function plate(o, radius)
	o.BackgroundTransparency = 0
	K.corner(o, 8)
	local st = K.stroke(o, Color3.new(1, 1, 1), 2.5)
	st.Transparency = 1
	local g = new("UIGradient", { Rotation = 60, Parent = o })
	local api = { frame = o, stroke = st }
	function api.set(c, dim)
		o.BackgroundColor3 = Color3.new(1, 1, 1)
		local a, b = rgb(74, 82, 104), rgb(112, 121, 142)
		if not PLAIN[c] then
			a, b = c:Lerp(rgb(70, 74, 98), 0.74), c:Lerp(rgb(146, 142, 150), 0.34)
		end
		if dim then
			a, b = a:Lerp(rgb(66, 74, 96), 0.6), b:Lerp(rgb(66, 74, 96), 0.6)
		end
		g.Color = ColorSequence.new(a, b)
		return api
	end
	function api.pick(v)
		st.Transparency = v == true and 0 or 1
		return api
	end
	return api
end
'''+k[j:]
# a thing: its picture on the colour of its rank, a cream foot
i=k.index('	local name = K.label(b, "", 15, tall and'); j=k.index('	local api = { frame = b, ic = ic, name = name, n = n }')
k=k[:i]+'''	local foot = new("Frame", { Name = "Foot", BackgroundColor3 = C.ivory, Size = UDim2.new(1, 0, 0, tall and 42 or 24), Position = UDim2.fromScale(0, 1), AnchorPoint = Vector2.new(0, 1), Parent = b })
	K.corner(foot, 8)
	local name = K.label(b, "", 15, tall and UDim2.new(0, 3, 1, -41) or UDim2.fromOffset(4, 2), tall and UDim2.new(1, -6, 0, 40) or UDim2.new(1, -8, 0, 20), tall and C.slate or nil, nil, tall and 0 or 1.5)
	if not tall then
		name.TextWrapped, name.TextTruncate = false, Enum.TextTruncate.AtEnd
	end
	local n = K.label(b, "", 16, tall and UDim2.new(0, 4, 0, 3) or UDim2.new(0, 4, 1, -22), UDim2.new(1, -9, 0, 20), tall and C.ivory or C.slate, tall and Enum.TextXAlignment.Right or Enum.TextXAlignment.Center, tall and 1.5 or 0)
	n.TextWrapped = false
'''+k[j:]
k=r(k,'UDim2.fromScale(0.74, 0.66), UDim2.fromScale(0.5, tall and 0.37 or 0.53)','UDim2.fromScale(0.74, 0.62), UDim2.fromScale(0.5, tall and 0.37 or 0.47)')
# the cream pill
i=k.index('	local b = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundColor3 = color:Lerp(C.ink, 0.45), Size = props.Size'); j=k.index('	if props.OnClick then\n		K.press(b, props.OnClick, props.Silent)')
k=k[:i]+'''	local b = new("TextButton", { Text = "", BackgroundTransparency = 1, AutoButtonColor = false, Size = props.Size, Position = props.Position or UDim2.new(), AnchorPoint = props.AnchorPoint or Vector2.zero, LayoutOrder = props.LayoutOrder or 0, Parent = props.Parent })
	local face = new("Frame", { Name = "Face", BackgroundColor3 = C.ivory, Size = UDim2.new(1, 0, 1, 0), Parent = b })
	K.round(face)
	local rim = new("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 1.5, Transparency = 0.45, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = face })
	local wide = props.Size.X.Scale > 0 or props.Size.X.Offset >= 118
	local tall = props.Size.Y.Scale > 0 and 40 or props.Size.Y.Offset
	local t = K.text({ Name = "Label", Parent = face, Text = props.Text or "", TextColor3 = C.slate, Size = UDim2.new(1, wide and -(tall + 14) or -14, 0.72, 0), Position = UDim2.new(0.5, wide and (tall - 10) / 2 or 0, 0.52, 0), AnchorPoint = Vector2.new(0.5, 0.5), MaxSize = props.TextSize and math.min(props.TextSize, 24) or 23, ZIndex = 2 }, 0)
	local mark, hoop
	if wide then -- the sign on its left: a hoop in the colour of what it does
		mark = new("Frame", { Name = "Mark", BackgroundColor3 = C.slate, Size = UDim2.fromOffset(tall - 12, tall - 12), Position = UDim2.new(0, 6, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), ZIndex = 2, Parent = face })
		K.round(mark)
		if props.Icon then
			K.icon(mark, props.Icon, UDim2.fromScale(0.78, 0.78), UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5)).ZIndex = 3
		else
			hoop = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(0.44, 0.44), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 3, Parent = mark })
			K.round(hoop)
			hoop = new("UIStroke", { Color = color, Thickness = 3.5, Parent = hoop })
		end
	end
	local function tone(c)
		local off = c == C.grey
		face.BackgroundColor3 = off and rgb(96, 105, 126) or C.ivory
		t.TextColor3 = off and C.soft or not wide and c == C.red and rgb(196, 74, 66) or C.slate
		rim.Transparency = off and 0.75 or 0.45
		if hoop then
			hoop.Color = off and C.grey or c
		end
	end
	tone(color)
'''+k[j:]
k=r(k,'''			face.BackgroundColor3 = newColor
			b.BackgroundColor3 = newColor:Lerp(C.ink, 0.45)
''','			tone(newColor)\n')
# bars: a thin line in a dark groove
k=r(k,'local back = new("Frame", { BackgroundColor3 = C.deep, Size = size, Position = pos, AnchorPoint = anchor or Vector2.zero, Parent = parent })','local back = new("Frame", { BackgroundColor3 = C.ink, BackgroundTransparency = 0.45, Size = size, Position = pos, AnchorPoint = anchor or Vector2.zero, Parent = parent })')
k=r(k,'Size = UDim2.new(1, -8, 1, -8), Position = UDim2.fromOffset(4, 4), ClipsDescendants = true, Parent = back })','Size = UDim2.new(1, -4, 1, -4), Position = UDim2.fromOffset(2, 2), ClipsDescendants = true, Parent = back })')
k=r(k,'local f = new("Frame", { BackgroundColor3 = color or C.navy, Size = size','local f = new("Frame", { BackgroundColor3 = color or C.navy, BackgroundTransparency = 0.08, Size = size')
k=r(k,'	K.corner(f, 20)\n	K.stroke(f, C.ink, 4)','	K.corner(f, 10)\n	K.stroke(f, C.ink, 4)')
k=r(k,'ImageTransparency = transparency or 0.9,','ImageTransparency = 1,')
# an emblem without its disc (the round buttons)
k=r(k,'''		back.ImageTransparency = 0.3
	end
''','''		back.ImageTransparency = 0.3
		if api.plain then
			f.BackgroundTransparency, back.Visible = 1, false
			front.ImageColor3, front.ImageTransparency = Color3.new(1, 1, 1):Lerp(x1, 0.12), dim and 0.3 or 0
		end
	end
''')
k=r(k,'function K.root(name, order)',open(S+'g/motion.luau').read()+'function K.root(name, order)')
k=r(k,'	if props.OnClick then\n		K.press(b, props.OnClick, props.Silent)','	if mark then\n		b.Activated:Connect(function()\n			K.burst(mark, 22, color == C.grey and C.soft or color)\n		end)\n	end\n	if props.OnClick then\n		K.press(b, props.OnClick, props.Silent)')
save('UIKit.luau',k)

m=load('Menus.luau')
i=m.index('function Menus.Window('); j=m.index('function Menus.Scroll(')
m=m[:i]+'''local SIGN = { Guardians = "user", Awaken = "sun", Beasts = "paw-print", Realms = "compass", Rebirth = "arrows-clockwise", Titles = "medal", Quests = "scroll", Daily = "calendar-check", Gifts = "gift", Settings = "gear-six", Codes = "ticket", Store = "storefront", Party = "users-three", Techniques = "lightning", Summons = "bird", Forge = "hammer", Season = "medal", Duel = "trophy" }
local TAN = rgb(222, 200, 154)
function Menus.Window(name, title, icon, color, size)
	local f = new("Frame", { Name = name, BackgroundTransparency = 1, Size = size, Position = u2(0.5, 0, 0.5, -4), AnchorPoint = Vector2.new(0.5, 0.5), Visible = false, Active = true, Parent = root })
	-- the whole screen behind it: dark above, the world out of focus below
	local back = new("Frame", { Name = "Back", Active = true, BackgroundColor3 = Color3.new(1, 1, 1), Size = UDim2.fromScale(1, 1), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = -5, Parent = f })
	local tint = new("UIGradient", { Color = ColorSequence.new(rgb(38, 44, 64), rgb(92, 104, 130)), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.04), NumberSequenceKeypoint.new(0.4, 0.16), NumberSequenceKeypoint.new(1, 0.42) }), Rotation = 90, Parent = back })
	local head = new("Frame", { Name = "Head", BackgroundTransparency = 1, Size = u2(1, 0, 0, 64), Position = u2(0.5, 0, 0, 0), AnchorPoint = Vector2.new(0.5, 0), Parent = f })
	local headIcon = K.glyph(head, SIGN[name] or "star-four", 40, u2(0, 128, 0.5, 0), Vector2.new(0, 0.5), TAN)
	local t = K.label(head, title, 23, u2(0, 182, 0, 0), u2(0.5, -182, 1, 0), TAN, Enum.TextXAlignment.Left, 0)
	t.TextWrapped = false
	local x = new("TextButton", { Name = "Close", Text = "", AutoButtonColor = false, BackgroundColor3 = C.ivory, Size = UDim2.fromOffset(50, 50), Position = u2(1, 0, 0.5, 0), AnchorPoint = Vector2.new(1, 0.5), Parent = head })
	K.round(x)
	local hoop = new("Frame", { BackgroundTransparency = 1, Size = u2(1, -9, 1, -9), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Parent = x })
	K.round(hoop)
	new("UIStroke", { Color = C.slate, Thickness = 3, Parent = hoop })
	K.glyph(x, "x", 25, UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5), rgb(52, 60, 78))
	K.press(x, Menus.Close)
	-- the money is told where it is spent
	local purse = new("Frame", { Name = "Purse", BackgroundTransparency = 1, Size = UDim2.fromOffset(300, 34), Position = u2(1, -72, 0.5, 0), AnchorPoint = Vector2.new(1, 0.5), Parent = head })
	K.list(purse, Enum.FillDirection.Horizontal, 14, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)
	local function coin(id, order)
		local p = new("Frame", { BackgroundColor3 = C.ink, BackgroundTransparency = 0.5, Size = UDim2.fromOffset(118, 30), LayoutOrder = order, Parent = purse })
		K.round(p)
		new("UIStroke", { Color = TAN, Thickness = 1, Transparency = 0.7, Parent = p })
		K.icon(p, id, UDim2.fromOffset(26, 26), u2(0, 6, 0.5, 0), Vector2.new(0, 0.5))
		return K.label(p, "", 18, u2(0, 36, 0, 0), u2(1, -50, 1, 0), nil, Enum.TextXAlignment.Right, 0)
	end
	local a, b = coin("Pearl", 1), coin("Coin", 2)
	local function count(d)
		if f.Visible then
			b.Text, a.Text = Format.num(d.coins), Format.num(d.pearls)
		end
	end
	State.On("Stats", count)
	-- the head runs from one edge of the screen to the other, whatever the size of the page
	local w
	local function wide()
		local s = root.AbsoluteSize / root:FindFirstChildOfClass("UIScale").Scale
		local dx = -(w and w.shift or 0)
		back.Size, back.Position = UDim2.fromOffset(s.X + 60, s.Y + 60), u2(0.5, dx, 0.5, 4)
		head.Size, head.Position = UDim2.fromOffset(s.X - 44, 64), u2(0.5, dx, 0.5, 8 - s.Y / 2)
	end
	root:GetPropertyChangedSignal("AbsoluteSize"):Connect(wide)
	wide()
	local body = new("Frame", { Name = "Body", BackgroundTransparency = 1, Size = u2(1, 0, 1, -76), Position = UDim2.fromOffset(0, 72), Parent = f })
	-- how it comes in: the dark, the title from the left, the cross turning in, the words one by one, the page from the side
	local function come(was)
		if w.come2 then
			return w.come2(was)
		end
		if was then
			back.BackgroundTransparency = 0
		else
			back.BackgroundTransparency = 1
			K.tween(back, 0.28, { BackgroundTransparency = 0 })
		end
		K.enter(head, 0, 0, 0.01)
		K.enter(headIcon, -70, 0, 0.45)
		K.enter(t, -110, 0, 0.45, 0.03)
		K.fade(t, 0.3, 0.05)
		K.enter(purse, 0, -70, 0.4, 0.06)
		x.Rotation = -140
		K.tween(x, 0.45, { Rotation = 0 }, Enum.EasingStyle.Quint)
		K.pop(x, 0.4, 0.05)
		K.enter(body, was and 60 or 110, 0, 0.42)
		local tabs = body:FindFirstChild("Tabs")
		if tabs then
			for i, b in ipairs(w.words) do
				K.enter(b.gem, -60, 0, 0.36, 0.05 + i * 0.045)
				K.enter(b.word, -60, 0, 0.36, 0.05 + i * 0.045)
				K.fade(b.word, 0.25, 0.05 + i * 0.045)
			end
		end
		if w.deal then
			w.deal()
		end
	end
	w = { come = come, wide = wide, name = name, frame = f, body = body, head = head, title = t, icon = headIcon, back = back, tint = tint, purse = purse, count = count, scale = new("UIScale", { Parent = f }) }
	Menus.windows[name] = w
	return w
end

'''+m[j:]
m=r(m,'	blur(true)\n	if w.refresh','	blur(true)\n	field(false)\n	w.count(State.data)\n	if w.refresh')
m=r(m,'	blur(false)\n','	blur(false)\n	field(true)\n')
m=r(m,'Menus.Blur = blur\n','Menus.Blur = blur\n-- the screen of the fight goes away while a window is open\nlocal function field(on)\n	State.Emit("Field", on)\nend\n')
i=m.index('function Menus.Tabs('); j=m.index('-- A row card with icon',i)
m=m[:i]+open(S+'g/tabs.luau').read()+m[j:]
m=r(m,'	local tw = K.tween(w.scale, 0.14, { Scale = 0.6 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)\n','	w.scale.Scale = 1\n	local tw = K.tween(w.back, 0.2, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)\n	if w.go then\n		w.go()\n	else\n		K.leave(w.body, 1100, 0, 0.2)\n		K.leave(w.head, 0, -90, 0.18)\n	end\n')
m=r(m,'	w.scale.Scale = 0.6\n	K.tween(w.scale, 0.24, { Scale = 1 }, Enum.EasingStyle.Back)\n','')
m=r(m,'	if w.refresh then\n		w.refresh(State.data)\n	end\nend\n','	if w.refresh then\n		w.refresh(State.data)\n	end\n	w.come(was)\nend\n')
m=r(m,'	Menus.current = w\n','	local was = Menus.current\n	Menus.current = w\n')
m=r(m,'ScrollBarImageColor3 = C.gold','ScrollBarImageColor3 = C.ivory')
m=r(m,'	local f = new("Frame", { BackgroundColor3 = color or C.row, Size = u2(1, 0, 0, 76), LayoutOrder = order, Parent = parent })\n	K.corner(f, 16)','	local f = new("Frame", { BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.88, Size = u2(1, 0, 0, 76), LayoutOrder = order, Parent = parent })\n	K.corner(f, 8)')
# the guardians: a row of faces above, the figure in the middle, its powers on the right
i=m.index('	local w = Menus.Window("Guardians"'); j=m.index('	local cards = {}\n	local picked\n',i)
m=m[:i]+open(S+'g/guard.luau').read()+m[j:]
i=m.index('		local b = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundColor3 = r.dark'); j=m.index('		K.press(b, function()\n			picked = i',i)
m=m[:i]+open(S+'g/guardcard.luau').read()+m[j:]
m=r(m,'			c.st.Thickness = i == picked and 5 or 3\n			c.st.Color = i == picked and Color3.new(1, 1, 1) or c.color\n','			c.st.Visible = i == picked\n')
m=r(m,'		sideStroke.Color = r.color\n','		dress(def, r, d)\n')
m=r(m,'			c.eq.Text = owned and "EQUIPPED" or "ON TRIAL"\n','')
m=r(m,'moves.Text = "R  " .. Config.UltOf(def.id, stage).name .. "\\n" .. def.passive.text .. road','moves.Text = def.passive.text .. road')
m=r(m,'''	local angle = 0
	RunService.RenderStepped:Connect(function(dt)
		if w.frame.Visible then
			angle += dt * 0.9
			vp.spin(angle)
		end
	end)
end

-- Awaken ''','end\n\n-- Awaken ')
save('Menus.luau',m)

c=load('Coach.luau')
c=r(c,'	ui.road.Visible = on\n','	ui.road.Visible = false\n')
c=r(c,'''	K.corner(b, 24)
	K.stroke(b, C.ink, 4)
	K.gradient(b, Color3.new(1, 1, 1), Color3.fromRGB(184, 190, 224))
''','''	b.BackgroundColor3 = C.ink
	new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.12, 0.3), NumberSequenceKeypoint.new(0.8, 0.35), NumberSequenceKeypoint.new(1, 1) }), Parent = b })
''')
c=r(c,'	K.corner(disc, 58)\n	K.stroke(disc, C.ink, 4)\n	K.gradient(disc, Color3.new(1, 1, 1), Color3.fromRGB(150, 150, 190))\n','	disc.BackgroundTransparency = 1\n')
save('Coach.luau',c)
h=load('HudPhone.luau')
a=h.index('	-- everything that opens a window'); b=h.index('	-- the size of the round buttons')
h=h[:a]+open(S+'g/hud.luau').read()+h[b:]
h=r(h,'	HudPhone.Fold(false)\n	step()\n','	step()\n')
h=r(h,'local Hud = require(script.Parent.Hud)\n','local Hud = require(script.Parent.Hud)\nlocal Menus = require(script.Parent.Menus)\nlocal Config = require(game:GetService("ReplicatedStorage").Shared.Config)\nlocal Format = require(game:GetService("ReplicatedStorage").Shared.Format)\n')
save('HudPhone.luau',h)

u=load('Hud.luau')
u=r(u,'"Level " .. d.level .. "   Rank " .. (d.rank or 1)','"Lv. " .. d.level')
u=r(u,'ui.hp = K.bar(f, UDim2.fromOffset(404, 22), u2(0.5, 10, 0, 90), C.green, Vector2.new(0.5, 0), 11)','ui.hp = K.vital(f, touch and 372 or 420, 15, touch and u2(0.5, 0, 0, 62) or u2(0.5, 10, 0, 93), C.green, Vector2.new(0.5, 0))')
u=r(u,'ui.boss = K.bar(f, UDim2.fromOffset(380, 34), u2(0.5, -25, 0, 46), C.red, Vector2.new(0.5, 0), 15)','ui.boss = K.vital(f, 520, 16, u2(0.5, 0, 0, 58), C.red, Vector2.new(0.5, 0))')
u=r(u,'ui.bossL = K.label(ui.boss.back, "", 18, u2(0, 0, 0, 0), u2(1, 0, 1, 0), nil, nil, 2.5)','ui.bossL = K.label(ui.boss.back, "", 24, u2(0, 0, 0, -36), u2(1, 0, 0, 30), Color3.fromRGB(255, 232, 196), nil, 1.5)\n	ui.bossN = K.label(ui.boss.back, "", 15, u2(0, 0, 0, 0), u2(1, 0, 1, 0), nil, nil, 1.5)')
u=r(u,'''		ui.boss.back.Visible = name ~= nil
		if name then
			ui.boss.set(hp / max)
			ui.bossL.Text = name .. "   " .. Format.num(hp) .. " / " .. Format.num(max)
''','''		local new = name and not ui.boss.back.Visible
		ui.boss.back.Visible = name ~= nil
		if name then
			ui.boss.set(hp / max, new)
			ui.bossL.Text = name
			ui.bossN.Text = Format.num(hp) .. " / " .. Format.num(max)
			if new then -- it opens from its middle, the name comes down into place
				ui.boss.enter()
				K.enter(ui.bossL, 0, -40, 0.5, 0.12)
				K.fade(ui.bossL, 0.4, 0.12)
			end
''')
u=r(u,'			ui.hp.fill.BackgroundColor3 = r > 0.5 and C.green or (r > 0.25 and C.orange or C.red)','			ui.hp.tint(r > 0.5 and Color3.fromRGB(112, 222, 96) or r > 0.3 and Color3.fromRGB(255, 184, 64) or Color3.fromRGB(255, 78, 84))')
u=r(u,'u2(0.5, 0, 0, 58), C.red, Vector2.new(0.5, 0))','u2(0.5, 0, 0, 58), Color3.fromRGB(240, 62, 76), Vector2.new(0.5, 0))')
u=r(u,'local function gain(amount, click)\n','local function gain(amount, click)\n	if ui.hidden then\n		return\n	end\n')
save('Hud.luau',u)
q=load('Menus2.luau')
q=r(q,'K.button({ Parent = w.head, Size = UDim2.fromOffset(130, 44), Position = u2(1, -74, 0.5, 0)','K.button({ Parent = w.head, Size = UDim2.fromOffset(130, 44), Position = u2(1, -346, 0.5, 0)')
q=r(q,'BackgroundColor3 = rgb(92, 62, 30), Size = u2(1, 0, 0, 112)','BackgroundColor3 = C.ink, BackgroundTransparency = 0.6, Size = u2(1, 0, 0, 112)')
save('Menus2.luau',q)

q=load('Menus8.luau')
q=r(q,'	local purse = K.label(w.head, "", 19, u2(1, -330, 0, 0), u2(0, 258, 1, 0), C.gold, RIGHT, 0)\n','	local purse = K.label(w.head, "", 19, u2(1, -330, 0, 0), u2(0, 258, 1, 0), C.gold, RIGHT, 0)\n	purse.Visible = false\n')
q=r(q,'CellSize = UDim2.fromOffset(98, 112), CellPadding = UDim2.fromOffset(7, 7), SortOrder = Enum.SortOrder.LayoutOrder, Parent = grid })\n	local cells = {}\n	local function cell(id','CellSize = UDim2.fromOffset(92, 110), CellPadding = UDim2.fromOffset(12, 12), SortOrder = Enum.SortOrder.LayoutOrder, Parent = grid })\n	local cells = {}\n	local function cell(id')
i=q.index('local function buildBag(page)'); j=q.index('local st = K.thing(b, icon, true)',i)
q=q[:j]+"""local st = K.thing(b, icon)
		st.name.Visible = false
		local stars = K.glyph(b, "stars1", 80, u2(0.5, 0, 1, -32), Vector2.new(0.5, 0.5), rgb(255, 204, 60))
		stars.Visible = rank ~= nil
		if rank then
			stars.ImageRectOffset = K.Glyph("stars" .. math.min(rank, 6))
		end"""+q[j+len('local st = K.thing(b, icon, true)'):]
q=r(q,'	local grid = Menus.Scroll(page, u2(1, -348, 1, 0))\n	new("UIGridLayout", { CellSize = UDim2.fromOffset(92','	local grid = Menus.Scroll(page, u2(1, -348, 1, -64))\n	new("UIGridLayout", { CellSize = UDim2.fromOffset(92')
i=q.index('	local side = new("Frame", { BackgroundColor3 = C.deep, Size = u2(0, 338, 1, -4)'); j=q.index('	K.press(travel.frame, function()',i)
q=q[:i]+open(S+'g/bag.luau').read()+q[j:]
q=r(q,'		ss.Color = (m or g).c\n','		dress(m, (m or g).c)\n')
q=r(q,'have.Text = "You have " .. (','have.Text = (')
q=r(q,'		for id, c in pairs(cells) do\n			local m = Forge.MatById[id]\n','		if not w.deal then\n			w.deal = function()\n				local list = {}\n				for _, c in pairs(cells) do\n					if c.b.Visible then\n						table.insert(list, c.b)\n					end\n				end\n				table.sort(list, function(a, b)\n					return a.LayoutOrder < b.LayoutOrder\n				end)\n				for i = 1, math.min(#list, 25) do\n					K.pop(list[i], 0.34, 0.08 + (i - 1) % 5 * 0.03 + (i - 1) // 5 * 0.05)\n				end\n			end\n		end\n		for id, c in pairs(cells) do\n			local m = Forge.MatById[id]\n')
save('Menus8.luau',q)

e=load('Enemies.luau')
i=e.index('	local name = Instance.new("TextLabel")\n	name.BackgroundTransparency = 1\n	name.Size = UDim2.fromScale(1, 0.55)'); j=e.index('	local brk\n	if look.brk then',i)
e=e[:i]+"""	local fill = K.foe(g, look.name or def.name, boss and Color3.fromRGB(255, 176, 120) or look.color or Color3.new(1, 1, 1), boss or look.color ~= nil)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0.5, 0)
"""+e[j:]
e=r(e,'	e.fill.Size = UDim2.new(r, -4, 1, -4)\n	e.fill.Visible = r > 0.02\n','	e.fill.set(r)\n')
if 'local K = ' not in e: e=r(e,'local Epic = require(script.Parent.Epic)\n','local Epic = require(script.Parent.Epic)\nlocal K = require(script.Parent.UIKit)\n')
save('Enemies.luau',e)
