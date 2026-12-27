# the game's screens painted: the sky of the island behind every window, strokes of a brush, cut-out shapes, drawn icons (brush.py, cel.py)
import json
S='/tmp/claude-0/s/451803826324/scratchpad/lean/'; O='/home/user/guardian-rising/'
C='src/StarterPlayer/StarterPlayerScripts/Client/'
def load(n): return open(O+C+n).read()
def save(n,s): open(S+C+n,'w').write(s)
def part(n): return open(S+'g/'+n+'.luau').read()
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
'''	ink = rgb(46, 26, 92), navy = rgb(74, 54, 150), deep = rgb(52, 34, 108), row = rgb(88, 66, 168), line = rgb(255, 224, 150),
	gold = rgb(255, 206, 58), ivory = rgb(255, 250, 238), soft = rgb(226, 220, 250), slate = rgb(60, 40, 112),
	green = rgb(84, 212, 92), red = rgb(255, 86, 96), blue = rgb(58, 152, 255), purple = rgb(158, 96, 255), orange = rgb(255, 148, 44), grey = rgb(142, 134, 186), cyan = rgb(76, 220, 246),''')
k=r(k,'''function K.stroke(o, color, t, text)
	return new("UIStroke", {''','''function K.stroke(o, color, t, text)
	local none = not text and (color == nil or color == C.ink)
	return new("UIStroke", { Transparency = none and 1 or text and 0.12 or 0,''')
k=r(k,'Thickness = t or 2.5, ApplyStrokeMode','Thickness = math.min(t or 2.5, 2), ApplyStrokeMode')
k=r(k,'	return new("UIGradient", { Color = ColorSequence.new(a, b), Rotation = rot or 90, Parent = o })','	return new("UIGradient", { Color = ColorSequence.new(a, a:Lerp(b, 0.6)), Rotation = rot or 90, Parent = o })')
k=r(k,'	if strokeT ~= 0 then\n		K.stroke(t','	t.FontFace = Font.new("rbxasset://fonts/families/Nunito.json", p.Font == K.Body and Enum.FontWeight.ExtraBold or Enum.FontWeight.Heavy)\n	if strokeT ~= 0 then\n		K.stroke(t')
rects=json.load(open(S+'brush.json')); cel=json.load(open(S+'../cel/cells.json'))
art=', '.join('%s = { %d, %s }'%(n.lstrip('2'),2 if n[0]=='2' else 1,', '.join(map(str,v))) for n,v in rects.items())
k=r(k,'local new = K.new\n','local new = K.new\n'+part('look').replace('@CEL',' '.join(cel)).replace('@ART',art))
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
k=r(k,'o.BackgroundColor3, o.BackgroundTransparency = C.deep, clear or 0.12\n	K.corner(o, 18)','o.BackgroundTransparency = 1\n	K.wear(K.cut(o, "sheet", UDim2.fromScale(1, 1), nil, nil, nil, clear or 0.1, 0), "ImageColor3", "ink")\n	K.corner(o, 18)')
i=k.index('local PLAIN = '); j=k.index('function K.card(o, color)')
k=k[:i]+part('plate')+k[j:]
# a thing: its picture on the colour of its rank
i=k.index('	local name = K.label(b, "", 15, tall and'); j=k.index('	local api = { frame = b, ic = ic, name = name, n = n }')
k=k[:i]+part('thing')+k[j:]
k=r(k,'UDim2.fromScale(0.74, 0.66), UDim2.fromScale(0.5, tall and 0.37 or 0.53)','UDim2.fromScale(0.84, 0.74), UDim2.fromScale(0.5, tall and 0.37 or 0.45)')
# the button
i=k.index('	local b = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundColor3 = color:Lerp(C.ink, 0.45), Size = props.Size'); j=k.index('	if props.OnClick then\n		K.press(b, props.OnClick, props.Silent)')
k=k[:i]+part('button')+k[j:]
k=r(k,'''			face.BackgroundColor3 = newColor
			b.BackgroundColor3 = newColor:Lerp(C.ink, 0.45)
''','			tone(newColor)\n')
# bars: a thin line in a dark groove
k=r(k,'local back = new("Frame", { BackgroundColor3 = C.deep, Size = size, Position = pos, AnchorPoint = anchor or Vector2.zero, Parent = parent })','local back = new("Frame", { BackgroundColor3 = C.ink, BackgroundTransparency = 0.12, Size = size, Position = pos, AnchorPoint = anchor or Vector2.zero, Parent = parent })')
k=r(k,'Size = UDim2.new(1, -8, 1, -8), Position = UDim2.fromOffset(4, 4), ClipsDescendants = true, Parent = back })','Size = UDim2.new(1, -4, 1, -4), Position = UDim2.fromOffset(2, 2), ClipsDescendants = true, Parent = back })')
k=r(k,'local f = new("Frame", { BackgroundColor3 = color or C.navy, Size = size','local f = new("Frame", { BackgroundColor3 = color or C.navy, BackgroundTransparency = 0.05, Size = size')
k=r(k,'	K.corner(f, 20)\n	K.stroke(f, C.ink, 4)','	K.corner(f, 18)\n	K.stroke(f, C.ink, 4)')
k=r(k,'ImageTransparency = transparency or 0.9,','ImageTransparency = 1,')
# an emblem without its disc (the round buttons)
k=r(k,'	function api.set(a, x1, x2, dim)\n','	local last\n	function api.redo()\n		api.set(table.unpack(last, 1, 4))\n	end\n	function api.set(a, x1, x2, dim)\n		last = { a, x1, x2, dim }\n')
k=r(k,'front.Image = Icons.Vfx[a[1]]','front.Image = Icons.Vfx[a[1] == "boltsheet" and "bolt" or a[1]]')
k=r(k,'''		back.ImageTransparency = 0.3
	end
''','''		back.ImageTransparency = 0.3
		if api.plain then -- the round buttons paint their own disc
			f.BackgroundTransparency, back.Visible = 1, false
			front.ImageColor3, front.ImageTransparency, front.Size = WHITE, dim and 0.45 or 0, UDim2.fromScale(0.9, 0.9)
			api.plain(x1, x2, dim)
		end
	end
''')
k=r(k,'function K.root(name, order)',part('motion')+'function K.root(name, order)')
save('UIKit.luau',k)

m=load('Menus.luau')
i=m.index('function Menus.Window('); j=m.index('function Menus.Scroll(')
m=m[:i]+part('window')+m[j:]
m=r(m,'local RunService = game:GetService("RunService")\n','local RunService = game:GetService("RunService")\nlocal TweenService = game:GetService("TweenService")\n')
m=r(m,'	blur(true)\n	if w.refresh','	blur(true)\n	field(false)\n	w.count(State.data)\n	if w.refresh')
m=r(m,'	blur(false)\n','	blur(false)\n	field(true)\n')
m=r(m,'Menus.Blur = blur\n','Menus.Blur = blur\n-- the screen of the fight goes away while a window is open\nlocal function field(on)\n	State.Emit("Field", on)\nend\n')
i=m.index('function Menus.Tabs('); j=m.index('-- A row card with icon',i)
m=m[:i]+part('tabs')+m[j:]
m=r(m,'	local tw = K.tween(w.scale, 0.14, { Scale = 0.6 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)\n','	w.scale.Scale = 1\n	local tw = K.tween(w.scale, 0.2, { Scale = 0.999 })\n	if w.go then\n		w.go()\n	else\n		K.sweep(true)\n	end\n')
m=r(m,'	w.scale.Scale = 0.6\n	K.tween(w.scale, 0.24, { Scale = 1 }, Enum.EasingStyle.Back)\n','')
m=r(m,'	if w.refresh then\n		w.refresh(State.data)\n	end\nend\n','	if w.refresh then\n		w.refresh(State.data)\n	end\n	w.come(was)\nend\n')
m=r(m,'	Menus.current = w\n','	local was = Menus.current\n	K.setMood(State.look and State.look.name)\n	Menus.current = w\n	w.scale.Scale = 1\n')
m=r(m,'ScrollBarImageColor3 = C.gold','ScrollBarImageColor3 = C.ivory')
m=r(m,'	local f = new("Frame", { BackgroundColor3 = color or C.row, Size = u2(1, 0, 0, 76), LayoutOrder = order, Parent = parent })\n	K.corner(f, 16)','	local f = new("Frame", { BackgroundTransparency = 1, Size = u2(1, 0, 0, 80), LayoutOrder = order, Parent = parent })\n	K.wear(K.art(f, "row", u2(1, 24, 1, 6), u2(0.5, 4, 0.5, 0), MID, nil, 0.1, 0), "ImageColor3", "ink")')
# the guardians: a row of faces above, the figure in the middle, its powers on the right
i=m.index('	local w = Menus.Window("Guardians"'); j=m.index('	local cards = {}\n	local picked\n',i)
m=m[:i]+part('guard')+m[j:]
i=m.index('		local b = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundColor3 = r.dark'); j=m.index('		K.press(b, function()\n			picked = i',i)
m=m[:i]+part('guardcard')+m[j:]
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
''','''	b.BackgroundTransparency = 1
	K.wear(K.art(b, "band", u2(1, 150, 1, 54), u2(0.5, 16, 0.5, 0), Vector2.new(0.5, 0.5), nil, 0.06, 0), "ImageColor3", "ink")
''')
c=r(c,'	K.corner(disc, 58)\n	K.stroke(disc, C.ink, 4)\n	K.gradient(disc, Color3.new(1, 1, 1), Color3.fromRGB(150, 150, 190))\n','	disc.BackgroundTransparency = 1\n')
save('Coach.luau',c)
h=load('HudPhone.luau')
a=h.index('	-- everything that opens a window'); b=h.index('	-- the size of the round buttons')
h=h[:a]+part('hud')+h[b:]
h=r(h,'	HudPhone.Fold(false)\n	step()\n','	step()\n')
h=r(h,'local Hud = require(script.Parent.Hud)\n','local Hud = require(script.Parent.Hud)\nlocal RunService = game:GetService("RunService")\nlocal TweenService = game:GetService("TweenService")\nlocal Menus = require(script.Parent.Menus)\nlocal Config = require(game:GetService("ReplicatedStorage").Shared.Config)\nlocal Format = require(game:GetService("ReplicatedStorage").Shared.Format)\n')
save('HudPhone.luau',h)

u=load('Hud.luau')
u=r(u,'"Level " .. d.level .. "   Rank " .. (d.rank or 1)','tostring(d.level)')
u=r(u,'ui.hp = K.bar(f, UDim2.fromOffset(404, 22), u2(0.5, 10, 0, 90), C.green, Vector2.new(0.5, 0), 11)','ui.hp = K.vital(f, touch and 372 or 420, 20, touch and u2(0.5, 14, 0, 60) or u2(0.5, 10, 0, 93), C.green, Vector2.new(0.5, 0))')
u=r(u,'ui.boss = K.bar(f, UDim2.fromOffset(380, 34), u2(0.5, -25, 0, 46), C.red, Vector2.new(0.5, 0), 15)','ui.boss = K.vital(f, 560, 24, u2(0.5, 0, 0, 58), C.red, Vector2.new(0.5, 0))')
u=r(u,'ui.bossL = K.label(ui.boss.back, "", 18, u2(0, 0, 0, 0), u2(1, 0, 1, 0), nil, nil, 2.5)','ui.bossS = K.art(ui.boss.back, "band", UDim2.fromOffset(440, 74), u2(0.5, 0, 0, -24), Vector2.new(0.5, 0.5), Color3.fromRGB(214, 30, 72), 0, 0)\n	ui.bossS.Rotation = -1.5\n	ui.bossL = K.label(ui.boss.back, "", 30, u2(0, 0, 0, -44), u2(1, 0, 0, 38), nil, nil, 2)\n	ui.bossN = K.label(ui.boss.back, "", 18, u2(0, 0, 0, 0), u2(1, 0, 1, 0), nil, nil, 1.5)')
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
				K.enter(ui.bossS, -900, 0, 0.42)
				K.enter(ui.bossL, 160, 0, 0.5, 0.14)
				K.fade(ui.bossL, 0.4, 0.12)
			end
''')
u=r(u,'			ui.hp.fill.BackgroundColor3 = r > 0.5 and C.green or (r > 0.25 and C.orange or C.red)','			ui.hp.tint(r > 0.5 and Color3.fromRGB(78, 226, 92) or r > 0.3 and Color3.fromRGB(255, 184, 40) or Color3.fromRGB(255, 62, 84))')
u=r(u,'u2(0.5, 0, 0, 58), C.red, Vector2.new(0.5, 0))','u2(0.5, 0, 0, 58), Color3.fromRGB(255, 54, 84), Vector2.new(0.5, 0))')
u=r(u,'local function gain(amount, click)\n','local function gain(amount, click)\n	if ui.hidden then\n		return\n	end\n')
save('Hud.luau',u)
q=load('Menus2.luau')
q=r(q,'K.button({ Parent = w.head, Size = UDim2.fromOffset(130, 44), Position = u2(1, -74, 0.5, 0)','K.button({ Parent = w.head, Size = UDim2.fromOffset(130, 44), Position = u2(1, -420, 0.5, 0)')
q=r(q,'BackgroundColor3 = rgb(92, 62, 30), Size = u2(1, 0, 0, 112)','BackgroundTransparency = 1, Size = u2(1, 0, 0, 112)')
q=r(q,'	for i, def in ipairs(Config.Activity) do\n		local at =','	K.wear(K.cut(act, "sheet", u2(1, 10, 1, -4), u2(0.5, 0, 0.5, 0), Vector2.new(0.5, 0.5), nil, 0.08, 0), "ImageColor3", "main")\n	for i, def in ipairs(Config.Activity) do\n		local at =')
save('Menus2.luau',q)

q=load('Menus8.luau')
q=r(q,'local WHITE = Color3.new(1, 1, 1)\n','local WHITE, MID = Color3.new(1, 1, 1), Vector2.new(0.5, 0.5)\n')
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
q=q[:i]+part('bag')+q[j:]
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
