-- StarterPlayer.StarterPlayerScripts.Client.Menus (ModuleScript)
-- Window system plus Guardians, Awaken, Beasts, Realms, Rebirth and Titles.
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Format = require(ReplicatedStorage.Shared.Format)
local State = require(script.Parent.State)
local Sound = require(script.Parent.Sound)
local K = require(script.Parent.UIKit)
local FormView = require(script.Parent.FormView)
local Gate = require(ReplicatedStorage.Shared.Gate)
local Forge = require(ReplicatedStorage.Shared.Forge)
local Moves = require(ReplicatedStorage.Shared.Moves)
local Shine = require(script.Parent.Shine)
local C, new = K.C, K.new

local Menus = { windows = {}, current = nil }
local root
local Assets = ReplicatedStorage:WaitForChild("Assets")
local rgb = Color3.fromRGB

local function u2(a, b, c, d)
	return UDim2.new(a, b, c, d)
end

local function blur(on)
	local b = Lighting:FindFirstChild("MenuBlur")
	if b then
		-- a full-screen blur is dear on a phone; the window stands out well enough without it
		on = on and (State.lite or 0) == 0
		b.Enabled = on or b.Enabled and b.Size > 0
		K.tween(b, 0.2, { Size = on and 14 or 0 })
	end
end
Menus.Blur = blur


function Menus.Close()
	local w = Menus.current
	if not w then
		return
	end
	Menus.current = nil
	if w.closed then
		w.closed()
	end
	blur(false)
	Sound.Play("shut", 1, 0.3)
	local tw = K.tween(w.scale, 0.14, { Scale = 0.6 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	tw.Completed:Connect(function(s)
		if s == Enum.PlaybackState.Completed and Menus.current ~= w then
			w.frame.Visible = false
		end
	end)
end

function Menus.Open(name, arg, fromPad)
	if name == "Relics" then -- what Relics pay for is made in the Workshop of the Forge
		name, arg = "Forge", "work"
	end
	local w = Menus.windows[name]
	if not w or not State.data or State.forging then
		return
	end
	if Menus.current == w and not arg then
		Menus.Close()
		return
	end
	if Menus.current ~= w then
		Sound.Play("open", 1, 0.35)
	end
	if Menus.current and Menus.current ~= w then
		Menus.current.frame.Visible = false
		if Menus.current.closed then
			Menus.current.closed()
		end
	end
	Menus.current = w
	w.fromPad = fromPad == true
	w.arg = arg or w.arg
	w.frame.Visible = true
	w.scale.Scale = 0.6
	K.tween(w.scale, 0.24, { Scale = 1 }, Enum.EasingStyle.Back)
	blur(true)
	if w.refresh then
		w.refresh(State.data)
	end
end

-- A titled window. Returns { frame, body, refresh = fn }.
function Menus.Window(name, title, icon, color, size)
	local f = K.panel(root, size, u2(0.5, 0, 0.5, -14), Vector2.new(0.5, 0.5))
	f.Name = name
	f.Visible = false
	f.Active = true
	K.pattern(f, 0.95, 20)
	local head = new("Frame", { BackgroundColor3 = color, Size = u2(1, 0, 0, 64), Parent = f })
	K.corner(head, 20)
	K.gradient(head, Color3.new(1, 1, 1), rgb(190, 190, 214))
	K.pattern(head, 0.84, 20)
	new("Frame", { BackgroundColor3 = C.gold, Size = u2(1, 0, 0, 3), Position = u2(0, 0, 1, -3), Parent = head })
	local headIcon = K.icon(head, icon, UDim2.fromOffset(60, 60), u2(0, 14, 0.5, 0), Vector2.new(0, 0.5))
	local t = K.label(head, title, 34, u2(0, 84, 0, 0), u2(1, -170, 1, 0), nil, Enum.TextXAlignment.Left, 3)
	t.TextWrapped = false
	local x = K.button({ Parent = head, Size = UDim2.fromOffset(50, 48), Position = u2(1, -60, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), Color = C.red, Text = "X", TextSize = 28, OnClick = Menus.Close })
	x.frame.Name = "Close"
	local body = new("Frame", { Name = "Body", BackgroundTransparency = 1, Size = u2(1, -32, 1, -84), Position = UDim2.fromOffset(16, 74), Parent = f })
	local w = { name = name, frame = f, body = body, head = head, title = t, icon = headIcon, scale = new("UIScale", { Parent = f }) }
	Menus.windows[name] = w
	return w
end

function Menus.Scroll(parent, size, pos, pad)
	local s = new("ScrollingFrame", { BackgroundTransparency = 1, Size = size, Position = pos or UDim2.new(), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 8, ScrollBarImageColor3 = C.gold, ScrollingDirection = Enum.ScrollingDirection.Y, Parent = parent })
	K.pad(s, 6, 6, 14, 6)
	return s
end
local Scroll = Menus.Scroll

-- Buttons across the top of a window body that switch pages.
function Menus.Tabs(w, names, colors, onPick, width)
	local row = new("Frame", { BackgroundTransparency = 1, Size = u2(1, 0, 0, 44), Parent = w.body })
	K.list(row, Enum.FillDirection.Horizontal, 10, Enum.HorizontalAlignment.Left)
	local buttons = {}
	local function pick(i)
		w.tab = i
		for k, b in ipairs(buttons) do
			b.set(names[k], k == i and colors[k] or C.grey)
		end
		onPick(i)
	end
	for i, n in ipairs(names) do
		buttons[i] = K.button({ Parent = row, Size = UDim2.fromOffset(width or 150, 44), Color = C.grey, Text = n, TextSize = 21, LayoutOrder = i, OnClick = function()
			pick(i)
		end })
		buttons[i].frame.Name = n
	end
	w.pick = pick
	return row
end

-- A row card with icon, two lines and a button.
function Menus.Row(parent, order, icon, color)
	local f = new("Frame", { BackgroundColor3 = color or C.row, Size = u2(1, 0, 0, 76), LayoutOrder = order, Parent = parent })
	K.corner(f, 16)
	K.stroke(f, C.ink, 3)
	K.gradient(f, Color3.new(1, 1, 1), rgb(176, 182, 214))
	local ic = K.icon(f, icon, UDim2.fromOffset(58, 58), u2(0, 10, 0.5, 0), Vector2.new(0, 0.5))
	local a = K.label(f, "", 22, u2(0, 78, 0, 8), u2(1, -250, 0, 30), nil, Enum.TextXAlignment.Left, 2.5)
	local b = K.label(f, "", 16, u2(0, 78, 0, 40), u2(1, -250, 0, 26), C.gold, Enum.TextXAlignment.Left, 2)
	local btn = K.button({ Parent = f, Size = UDim2.fromOffset(150, 52), Position = u2(1, -12, 0.5, 0), AnchorPoint = Vector2.new(1, 0.5), Color = C.green, Text = "", TextSize = 20 })
	return { frame = f, icon = ic, title = a, sub = b, btn = btn }
end
local Row = Menus.Row

-- A long name gets smaller letters instead of running out of its place
local function fit(label, size)
	label.TextScaled = true
	return new("UITextSizeConstraint", { MaxTextSize = size, Parent = label })
end

-- Guardians ------------------------------------------------------------------------------------------------
local function buildGuardians()
	local w = Menus.Window("Guardians", "Guardians", "Guardians", rgb(62, 132, 236), UDim2.fromOffset(900, 560))
	local grid = Scroll(w.body, u2(0.64, 0, 1, 0))
	new("UIGridLayout", { CellSize = UDim2.fromOffset(123, 150), CellPadding = UDim2.fromOffset(9, 10), SortOrder = Enum.SortOrder.LayoutOrder, Parent = grid })
	local side = new("Frame", { BackgroundColor3 = C.deep, Size = u2(0.36, -14, 1, -4), Position = u2(0.64, 14, 0, 2), Parent = w.body })
	K.corner(side, 18)
	local sideStroke = K.stroke(side, C.gold, 3)
	local vp = K.viewport(side, nil, u2(1, -20, 0, 184), u2(0, 10, 0, 8), nil, { side = 0.35 })
	local name = K.label(side, "", 26, u2(0, 8, 0, 188), u2(1, -16, 0, 32), nil, nil, 3)
	fit(name, 26)
	local rar = K.label(side, "", 18, u2(0, 8, 0, 219), u2(1, -16, 0, 22), nil, nil, 2)
	local mult = K.label(side, "", 24, u2(0, 8, 0, 241), u2(1, -16, 0, 28), C.gold, nil, 2.5)
	local moves = K.label(side, "", 15, u2(0, 8, 0, 268), u2(1, -16, 0, 56), C.soft, nil, 1.5, K.Body)
	fit(moves, 15)
	local bond = K.bar(side, u2(1, -40, 0, 22), u2(0, 20, 0, 327), rgb(240, 110, 170), nil, 11)
	local bondL = K.label(bond.back, "", 15, u2(0, 0, 0, 0), u2(1, 0, 1, 0), nil, nil, 2)
	local main = K.button({ Parent = side, Size = u2(1, -32, 0, 54), Position = u2(0, 16, 1, -118), Color = C.green, Text = "" })
	local second = K.button({ Parent = side, Size = u2(1, -32, 0, 46), Position = u2(0, 16, 1, -58), Color = C.orange, Text = "Awaken", TextSize = 22 })
	local cards = {}
	local picked
	local function show(d)
		local stage = Formulas.form(d, Config.Guardians[picked].id)
		local def = Config.Form(Config.Guardians[picked].id, stage)
		local r = Config.Rarities[def.rarity]
		-- the owner's own: everybody else sees a shadow of its last form
		local kept = def.own and not Formulas.ownsGuardian(d, def.id)
		local figure = kept and def.looks[#def.looks].look or def.look or def.id
		if vp.shown ~= figure then
			vp.shown = figure
			vp.set(Assets.Guardians:FindFirstChild(figure))
		end
		vp.frame.ImageColor3 = kept and Color3.new(0, 0, 0) or Color3.new(1, 1, 1)
		name.Text = def.name
		rar.Text = def.rarity
		rar.TextColor3 = r.color
		sideStroke.Color = r.color
		local lvl = Formulas.awakenLevel(d, def.id)
		local stars = Formulas.stars(d, def.id)
		mult.Text = "x" .. Format.num(Formulas.guardianMult(d, def.id)) .. " Chi" .. (lvl > 0 and ("   +" .. lvl) or "") .. (stars > 0 and "   Star " .. stars or "")
		local owned = Formulas.ownsGuardian(d, def.id)
		local road = ""
		if not owned and def.gate then
			local id, ends = Gate.LimitedNow(State.Now())
			road = def.crown and "\nCrown of the Eclipse, at the Spirit Gate" or not def.limited and "\nDrawn at the Spirit Gate" or id == def.id and "\nLimited: at the Gate for " .. math.max(1, math.ceil((ends - State.Now()) / 86400)) .. " more days" or "\nLimited: it will come back to the Gate"
		elseif not owned and (def.souls or 0) > 0 then
			road = "\nIsland " .. def.needBest .. (def.index >= Config.Trial.from and "  +  its trial" or "") .. "  +  " .. d.souls .. " / " .. def.souls .. " Souls"
		end
		moves.Text = "R  " .. Config.UltOf(def.id, stage).name .. "\n" .. def.passive.text .. road
		if kept then
			moves.Text = "It follows only those its master chooses.\nIt is in no banner and in no shop. It can only be given."
		elseif def.own then
			local list = {}
			for _, slot in ipairs(Config.TechSlots) do
				local id, since = Moves.Skill(def.id, stage, slot)
				table.insert(list, slot .. "  " .. (id and Config.TechById[id].name or "at evolution " .. (since or 5)))
			end
			local wrath = Moves.Wrath(def.id)
			local over = Moves.Over(def.id)
			moves.Text = "R  " .. Config.UltOf(def.id, stage).name .. "    " .. list[1] .. "\n" .. list[2] .. "    " .. list[3] .. (wrath and "\nX  Wrath: " .. wrath.name or "")
			if over then -- a fourth skill and a second bar: short words, so that all of it fits
				local short = {}
				for _, slot in ipairs({ "E", "Q", "T", "G" }) do
					local id = Moves.Skill(def.id, stage, slot)
					if id then
						table.insert(short, (slot == "G" and "1" or slot) .. "  " .. Config.TechById[id].short)
					end
				end
				moves.Text = "R  " .. Config.UltOf(def.id, stage).name .. "    X  " .. over.name .. "\n" .. table.concat(short, "  ")
			end
		end
		second.frame.Visible = owned
		main.frame.Visible = not kept
		bond.back.Visible = owned
		local bl, bx = Formulas.bond(d, def.id)
		local full = bl >= Formulas.bondCap(d)
		bond.set(full and 1 or bx / Formulas.bondNeed(bl))
		bondL.Text = "Bond " .. bl .. (full and "  (more in the next World Tier)" or "    " .. math.floor(bx) .. " / " .. Formulas.bondNeed(bl))
		local trial = not owned and Formulas.trialOpen(d, def)
		if kept then
			main.set("A GIFT ONLY", C.grey)
		elseif d.guardian == def.id and not owned then
			main.set("ON TRIAL", C.blue)
		elseif d.guardian == def.id then
			main.set(def.id == "monk" and "EQUIPPED" or "UNEQUIP", def.id == "monk" and C.grey or C.red)
		elseif owned then
			main.set("EQUIP", C.green)
		elseif trial then
			main.set("FACE ITS TRIAL", C.red)
		elseif def.gate then
			main.set("SPIRIT GATE", rgb(150, 84, 236))
		elseif def.relics then
			local gate = Formulas.guardianGate(d, def)
			main.set(gate or def.relics .. " Relics", gate and C.grey or rgb(40, 180, 140))
		elseif def.index == d.guardianTier + 1 then
			local gate = Formulas.guardianGate(d, def)
			main.set(gate or Format.num(def.cost) .. " Coins", not gate and d.coins >= def.cost and C.gold or C.grey)
		else
			main.set("LOCKED", C.grey)
		end
	end
	K.press(main.frame, function()
		local d = State.data
		local def = Config.Guardians[picked]
		if d.guardian == def.id then
			if def.id ~= "monk" then
				State.Request("UnequipGuardian")
			end
		elseif Formulas.ownsGuardian(d, def.id) then
			State.Request("EquipGuardian", def.id)
		elseif def.own then
			return
		elseif Formulas.trialOpen(d, def) then
			if State.Request("DuelTrial", def.id) then
				Menus.Close()
			end
		elseif def.gate then
			Menus.Open("Banner", def.crown and "sovereign" or def.limited and "limited" or "wander")
		elseif def.relics then
			Menus.Open("Relics")
		else
			State.Request("BuyGuardian", def.id)
		end
	end)
	K.press(second.frame, function()
		local id = Config.Guardians[picked].id
		Menus.Open("Awaken", id)
	end)
	for i, def in ipairs(Config.Guardians) do
		local r = Config.Rarities[def.rarity]
		local b = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundColor3 = r.dark, LayoutOrder = i, Parent = grid })
		K.corner(b, 16)
		local st = K.stroke(b, r.color, 3)
		K.gradient(b, Color3.new(1, 1, 1), rgb(140, 140, 170))
		local v = K.viewport(b, Assets.Guardians:FindFirstChild(def.looks and def.looks[#def.looks].look or def.id), UDim2.fromOffset(118, 92), u2(0.5, 0, 0, 4), Vector2.new(0.5, 0), { side = 0.35, zoom = 1.02 })
		local nameL = K.label(b, def.name, 15, u2(0, 4, 0, 92), u2(1, -8, 0, 34), nil, nil, 2)
		fit(nameL, 15)
		local m = K.label(b, "x" .. Format.num(def.mult), 17, u2(0, 6, 1, -26), u2(1, -12, 0, 22), C.gold, nil, 2)
		local lock = K.icon(b, "Lock", UDim2.fromOffset(38, 38), u2(0.5, 0, 0, 46), Vector2.new(0.5, 0.5))
		local eq = K.label(b, "EQUIPPED", 14, u2(0, 0, 0, 4), u2(1, 0, 0, 18), C.cyan, nil, 2)
		K.press(b, function()
			picked = i
			w.refresh(State.data)
		end)
		cards[i] = { b = b, st = st, v = v, m = m, name = nameL, lock = lock, eq = eq, color = r.color }
	end
	function w.refresh(d)
		picked = picked or Config.GuardianIndex[d.guardian]
		for i, c in ipairs(cards) do
			local def = Config.Guardians[i]
			local owned = Formulas.ownsGuardian(d, def.id)
			c.lock.Visible = not owned
			c.v.frame.ImageTransparency = (owned or def.own) and 0 or 0.55
			c.v.frame.ImageColor3 = def.own and not owned and Color3.new(0, 0, 0) or Color3.new(1, 1, 1)
			c.name.Text = def.own and not owned and "???" or def.name
			c.eq.Visible = d.guardian == def.id
			c.eq.Text = owned and "EQUIPPED" or "ON TRIAL"
			c.st.Thickness = i == picked and 5 or 3
			c.st.Color = i == picked and Color3.new(1, 1, 1) or c.color
			local lvl = Formulas.awakenLevel(d, def.id)
			c.m.Text = owned and ("x" .. Format.num(Formulas.guardianMult(d, def.id)) .. (lvl > 0 and "  +" .. lvl or "")) or (def.own and "A gift only" or def.gate and "Spirit Gate" or def.relics and def.relics .. " Relics" or Format.num(def.cost) .. " Coins")
		end
		show(d)
	end
	local angle = 0
	RunService.RenderStepped:Connect(function(dt)
		if w.frame.Visible then
			angle += dt * 0.9
			vp.spin(angle)
		end
	end)
end

-- Awaken ---------------------------------------------------------------------------------------------------
local function buildAwaken()
	local w = Menus.Window("Awaken", "Awaken", "Awaken", rgb(236, 130, 52), UDim2.fromOffset(820, 600))
	local pages = {}
	Menus.Tabs(w, { "Guardian", "Hero" }, { C.orange, C.blue }, function(i)
		pages[1].Visible = i == 1
		pages[2].Visible = i == 2
	end)
	-- guardian page
	local p1 = new("Frame", { BackgroundTransparency = 1, Size = u2(1, 0, 1, -54), Position = u2(0, 0, 0, 54), Parent = w.body })
	pages[1] = p1
	local list = Scroll(p1, u2(0, 208, 1, 0))
	K.list(list, nil, 8)
	local side = new("Frame", { BackgroundColor3 = C.deep, Size = u2(1, -222, 1, -4), Position = u2(0, 222, 0, 2), Parent = p1 })
	K.corner(side, 18)
	local ss = K.stroke(side, C.orange, 3)
	local view = FormView.New(side, { Size = u2(0.5, -10, 0, 240), Position = u2(0, 6, 0, 4) }, { shown = function()
		return w.frame.Visible and pages[1].Visible
	end })
	local name = K.label(side, "", 26, u2(0.5, 0, 0, 20), u2(0.5, -14, 0, 60), nil, Enum.TextXAlignment.Left, 3)
	local lvlL = K.label(side, "", 22, u2(0.5, 0, 0, 84), u2(0.5, -14, 0, 28), C.gold, Enum.TextXAlignment.Left, 2.5)
	local from = K.label(side, "", 20, u2(0.5, 0, 0, 116), u2(0.5, -14, 0, 56), nil, Enum.TextXAlignment.Left, 2)
	local learns = K.label(side, "", 17, u2(0.5, 0, 0, 178), u2(0.5, -14, 0, 84), rgb(190, 236, 255), Enum.TextXAlignment.Left, 1.5)
	learns.TextWrapped, learns.TextYAlignment = true, Enum.TextYAlignment.Top
	local letters = fit(learns, 17)
	local bar = K.bar(side, u2(1, -40, 0, 30), u2(0, 20, 0, 252), C.orange, nil, 14)
	local pips = K.label(bar.back, "", 17, u2(0, 0, 0, 0), u2(1, 0, 1, 0), nil, nil, 2)
	local go = K.button({ Parent = side, Size = u2(1, -80, 0, 62), Position = u2(0, 40, 1, -78), Color = C.gold, Text = "" })
	go.frame.Name = "Go"
	-- what a later form takes out of the bag: tap one to see where it grows
	local needs = {}
	for i = 1, 2 do
		local b = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundColor3 = C.row, Size = UDim2.fromOffset(212, 34), Position = u2(1, -224, 1, -82 + (i - 1) * 38), Visible = false, Parent = side })
		K.corner(b, 10)
		local n = { b = b, ic = K.icon(b, "m1", UDim2.fromOffset(32, 32), u2(0, 4, 0.5, 0), Vector2.new(0, 0.5)), l = K.label(b, "", 15, u2(0, 40, 0.5, -9), u2(1, -48, 0, 18), nil, Enum.TextXAlignment.Left, 1.5) }
		n.l.TextScaled = true
		K.press(b, function()
			Menus.Open("Forge", n.id)
		end)
		needs[i] = n
	end
	local rows = {}
	local picked, looking
	-- the five forms: tap one to see it
	local chips = {}
	for i = 1, 5 do
		local b = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundColor3 = C.deep, Size = u2(0.2, -8, 0, 78), Position = u2((i - 1) * 0.2, 4, 0, 292), Parent = side })
		K.corner(b, 12)
		local st = K.stroke(b, C.grey, 2.5)
		local n = K.label(b, "", 20, u2(0, 0, 0, 5), u2(1, 0, 0, 22), nil, nil, 2)
		local l = K.label(b, "", 14, u2(0, 2, 0, 28), u2(1, -4, 0, 46), nil, nil, 1.5)
		l.TextWrapped = true
		K.press(b, function()
			-- one that was reached is worn from now on; a later one is only looked at
			looking = i
			if State.data and i <= Formulas.stage(Formulas.awakenLevel(State.data, picked)) and i ~= Formulas.form(State.data, picked) then
				State.Request("SetForm", picked, i)
			end
			w.refresh(State.data)
			view.strike()
			Sound.Play((i == 5 and "fin_" or "st_") .. (Config.Form(picked, i).voice or picked), 1, 0.5)
		end)
		chips[i] = { b = b, st = st, n = n, l = l }
	end
	K.press(go.frame, function()
		looking = nil
		State.Request("Awaken", picked)
	end)
	-- hero page
	local p2 = Scroll(w.body, u2(1, 0, 1, -54), u2(0, 0, 0, 54))
	K.list(p2, nil, 10)
	pages[2] = p2
	local ups = {}
	for i, u in ipairs(Config.Upgrades) do
		local r = Row(p2, i, u.icon)
		K.press(r.btn.frame, function()
			State.Request("Upgrade", u.id)
		end)
		r.btn.frame.Name = "Up_" .. u.id
		ups[i] = r
	end
	-- (Coach) the next thing to tap on the way to a first own upgrade
	function w.next()
		return w.frame:FindFirstChild(w.tab == 2 and "Up_health" or "Hero", true)
	end
	function w.refresh(d)
		if not w.tab then
			w.pick(1)
		end
		if w.arg then
			picked = w.arg
			w.arg = nil
			w.pick(1)
		end
		if not picked or not Formulas.ownsGuardian(d, picked) then
			picked = d.guardian
		end
		for i, def in ipairs(Config.Guardians) do
			local owned = Formulas.ownsGuardian(d, def.id)
			local r = rows[i]
			if owned and not r then
				local rar = Config.Rarities[def.rarity]
				local b = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundColor3 = rar.dark, Size = u2(1, 0, 0, 58), LayoutOrder = -i, Parent = list })
				K.corner(b, 14)
				local st = K.stroke(b, rar.color, 2.5)
				K.viewport(b, Assets.Guardians:FindFirstChild(def.id), UDim2.fromOffset(54, 54), u2(0, 2, 0.5, 0), Vector2.new(0, 0.5), { side = 0.35 })
				local l = K.label(b, "", 16, u2(0, 58, 0, 0), u2(1, -64, 1, 0), nil, Enum.TextXAlignment.Left, 2)
				K.press(b, function()
					picked, looking = def.id, nil
					w.refresh(State.data)
				end)
				r = { b = b, l = l, st = st, color = rar.color }
				rows[i] = r
			end
			if r then
				local lv = Formulas.awakenLevel(d, def.id)
				r.l.Text = def.name .. (lv > 0 and "  +" .. lv or "")
				r.st.Color = def.id == picked and Color3.new(1, 1, 1) or r.color
			end
		end
		local def = Config.Guardians[Config.GuardianIndex[picked]]
		local lv = Formulas.awakenLevel(d, picked)
		local max = Config.Awaken.maxLevel
		local now = Formulas.stage(lv)
		local worn = Formulas.form(d, picked)
		local shown = looking or worn
		view.set(picked, shown)
		ss.Color = Config.Rarities[def.rarity].color
		name.Text = Moves.Form(picked, shown)
		lvlL.Text = "Stage " .. shown .. "  " .. Config.Awaken.stages[shown].name
		local own = Moves.Skills(picked, shown)
		def = Config.Form(picked, shown)
		if own then
			-- its evolutions are five fighters: what this one can do
			local list = { "R  " .. Config.UltOf(picked, shown).name }
			for _, slot in ipairs(Config.TechSlots) do
				table.insert(list, slot .. "  " .. (own[slot] and own[slot].name or "still asleep"))
			end
			local over, chance = Moves.Over(picked), Moves.Undo(picked, 5)
			if over then -- so much of it that two go on a line, by their short names
				local function word(slot)
					return own[slot] and own[slot].short or "asleep"
				end
				list = { "R  " .. Config.UltOf(picked, shown).name, "X  " .. over.name .. ": x" .. over.damage[shown] .. " for " .. over.seconds[shown] .. "s", "E  " .. word("E") .. "    Q  " .. word("Q"), "T  " .. word("T") .. "    1  " .. word("G"), shown >= chance.form and chance.name or chance.name .. ": from " .. chance.form }
			end
			letters.MaxTextSize = #list > 4 and 14 or 17
			learns.Text = table.concat(list, "\n")
		else
			letters.MaxTextSize = 17
			learns.Text = (shown > now and "Unlocks: " or "Has: ") .. Moves.Stages[shown].gain .. "\nLast strike: " .. Moves.Strike(picked, shown, Moves.Steps(picked, shown), Config.Strike.cooldown).n
		end
		for i, c in ipairs(chips) do
			local has = i <= now
			local def = Config.Form(picked, i)
			c.b.BackgroundColor3 = has and def.c2:Lerp(C.deep, 0.55) or C.deep:Lerp(Color3.new(0, 0, 0), 0.25)
			c.st.Color = i == shown and Color3.new(1, 1, 1) or has and def.c1 or C.grey
			c.st.Thickness = i == shown and 4 or 2.5
			c.n.Text = has and (i == worn and i .. "  ON" or tostring(i)) or "+" .. Config.Awaken.stages[i].from
			c.n.TextColor3 = has and def.c1 or C.gold
			c.l.Text = Moves.Form(picked, i)
			c.l.TextColor3 = has and Color3.new(1, 1, 1) or C.soft
		end
		local mats = lv < max and Formulas.awakenMats(d, picked, lv) or {}
		for i, n in ipairs(needs) do
			local m = mats[i]
			n.b.Visible = m ~= nil
			if m then
				local have = Forge.Has(d, m[1])
				n.id = m[1]
				K.setIcon(n.ic, m[1])
				n.l.Text = Forge.MatById[m[1]].name .. "  " .. have .. " / " .. m[2]
				n.l.TextColor3 = have >= m[2] and rgb(140, 255, 160) or rgb(255, 130, 130)
			end
		end
		go.frame.Size = #mats > 0 and u2(1, -252, 0, 62) or u2(1, -80, 0, 62)
		go.frame.Position = #mats > 0 and u2(0, 14, 1, -78) or u2(0, 40, 1, -78)
		local cur = Formulas.guardianMult(d, picked)
		bar.set(lv / max)
		pips.Text = "+" .. lv
		if lv >= max then
			from.Text = "x" .. Format.num(cur) .. " Chi\nFully awakened!"
			go.set("MAX", C.grey)
		else
			local nextStage = Config.Awaken.stages[Formulas.stage(lv) + 1]
			local per = def.gate and Config.Gate.awaken or Config.Awaken.perLevel
			from.Text = "x" .. Format.num(cur) .. "  to  x" .. Format.num(cur / (1 + per * lv) * (1 + per * (lv + 1))) .. " Chi" .. (nextStage and "\n" .. nextStage.name .. " at +" .. nextStage.from or "")
			local cost = Formulas.awakenCost(picked, lv, d)
			local souls = Formulas.awakenSouls(picked, lv)
			local gate, why = Formulas.awakenGate(d, picked)
			go.set(why == "bond" and gate:upper() or "AWAKEN  " .. Format.num(cost) .. " Coins" .. (souls > 0 and " + " .. souls .. " Souls" or ""), not gate and d.coins >= cost and C.gold or C.grey)
		end
		for i, u in ipairs(Config.Upgrades) do
			local r = ups[i]
			local l = Formulas.upgradeLevel(d, u.id)
			r.title.Text = u.name .. "  " .. l .. " / " .. u.max
			r.sub.Text = u.desc
			if l >= u.max then
				r.btn.set("MAX", C.grey)
			else
				local cost = Formulas.upgradeCost(u.id, l)
				r.btn.set(Format.num(cost) .. " Coins", d.coins >= cost and C.green or C.grey)
			end
		end
	end
end

-- Beasts -----------------------------------------------------------------------------------------------------
local function buildBeasts()
	local w = Menus.Window("Beasts", "Beasts", "Beasts", rgb(34, 172, 140), UDim2.fromOffset(700, 560))
	local s = Scroll(w.body, u2(1, 0, 1, -34))
	K.label(w.body, "Fill the Spirit bar and press F to become your beast for 10 seconds", 16, u2(0, 0, 1, -28), u2(1, 0, 0, 24), C.soft, nil, 1.5)
	K.list(s, nil, 10)
	local rows = {}
	for i, a in ipairs(Config.Beasts) do
		local r = Row(s, i, "Beasts", a.c2:Lerp(C.deep, 0.35))
		r.frame.Size = u2(1, 0, 0, 92)
		r.icon.Visible = false
		K.viewport(r.frame, Assets.Beasts:FindFirstChild(a.id), UDim2.fromOffset(86, 86), u2(0, 4, 0.5, 0), Vector2.new(0, 0.5), { side = 0.5 })
		r.title.Text = a.name .. "   x" .. a.mult .. " Chi"
		r.title.Position, r.title.Size = u2(0, 96, 0, 10), u2(1, -268, 0, 32)
		r.sub.Text = table.concat(a.moves, "  -  ")
		r.sub.Position, r.sub.Size = u2(0, 96, 0, 48), u2(1, -268, 0, 34)
		K.press(r.btn.frame, function()
			local d = State.data
			if d.beasts[a.id] then
				State.Request("EquipBeast", a.id)
			elseif a.gate then
				Menus.Open("Banner", "beasts")
			elseif a.relics then
				Menus.Open("Relics")
			else
				State.Request("BuyBeast", a.id)
			end
		end)
		rows[i] = r
	end
	function w.refresh(d)
		for i, a in ipairs(Config.Beasts) do
			local r = rows[i]
			local stars = Formulas.stars(d, a.id)
			r.title.Text = a.name .. "   x" .. Format.num(Formulas.beastMult(d, a.id)) .. " Chi" .. (stars > 0 and "   Star " .. stars or "")
			if d.beast == a.id then
				r.btn.set("UNEQUIP", C.red)
			elseif d.beasts[a.id] then
				r.btn.set("EQUIP", C.green)
			elseif a.gate then
				r.btn.set("SPIRIT GATE", rgb(150, 84, 236))
			elseif a.relics then
				r.btn.set(a.relics .. " Relics", rgb(40, 180, 140))
			else
				r.btn.set(Format.num(a.cost) .. " Coins", d.coins >= a.cost and C.gold or C.grey)
			end
		end
	end
end

-- Realms ------------------------------------------------------------------------------------------------------
local function buildRealms()
	local w = Menus.Window("Realms", "Realms", "Realms", rgb(88, 176, 72), UDim2.fromOffset(640, 606))
	-- World Tier: which strength the islands have
	local top = new("Frame", { BackgroundColor3 = C.deep, Size = u2(1, 0, 0, 82), Parent = w.body })
	K.corner(top, 16)
	K.stroke(top, C.ink, 3)
	local tierL = K.label(top, "", 26, u2(0, 70, 0, 6), u2(1, -140, 0, 34), rgb(130, 255, 196), nil, 3)
	local tierS = K.label(top, "", 16, u2(0, 66, 0, 40), u2(1, -132, 0, 38), C.soft, nil, 1.5)
	local function step(by, x, anchor, text)
		return K.button({ Parent = top, Size = UDim2.fromOffset(50, 50), Position = u2(x, x == 0 and 10 or -10, 0.5, 0), AnchorPoint = Vector2.new(anchor, 0.5), Color = C.blue, Text = text, TextSize = 30, OnClick = function()
			State.Request("SetWorld", Formulas.world(State.data) + by)
		end })
	end
	local less, more = step(-1, 0, 0, "-"), step(1, 1, 1, "+")
	local s = Scroll(w.body, u2(1, 0, 1, -152), u2(0, 0, 0, 90))
	K.list(s, nil, 10)
	local rows = {}
	for z, zone in ipairs(Config.Zones) do
		local r = Row(s, z, "Realms", zone.c:Lerp(C.deep, 0.45))
		r.title.Text = zone.name
		K.press(r.btn.frame, function()
			if State.Request("Travel", z) then
				Menus.Close()
			end
		end)
		-- what the land throws at you, beyond the Gate
		r.sub.Size = u2(1, -250, 0, 22)
		if zone.hazard then
			r.frame.Size = u2(1, 0, 0, 92)
			K.label(r.frame, "Beware: " .. Config.Hazards[zone.hazard].name, 14, u2(0, 78, 0, 62), u2(1, -250, 0, 22), rgb(255, 170, 150), Enum.TextXAlignment.Left, 1.5)
		end
		rows[z] = r
	end
	K.button({ Parent = w.body, Size = u2(1, -20, 0, 52), Position = u2(0, 10, 1, -54), Color = C.blue, Text = "Return to the Hub", OnClick = function()
		if State.Request("Travel", 0) then
			Menus.Close()
		end
	end })
	function w.refresh(d)
		local tier, max = Formulas.world(d), Formulas.worldMax(d)
		tierL.Text = "World Tier " .. tier
		if max == 1 then
			tierS.Text = "Clear island " .. #Config.Stages .. " to open World Tier 2: stronger foes, richer islands, Chi x" .. Config.World.chi
		elseif tier < max then
			tierS.Text = "Highest open: World Tier " .. max
		else
			local n = 0
			for _ in pairs(d.world.bosses) do
				n += 1
			end
			tierS.Text = "Defeat all " .. #Config.Zones .. " realm bosses here to open World Tier " .. max + 1 .. "   (" .. n .. " / " .. #Config.Zones .. ")"
		end
		less.set("-", tier > 1 and C.blue or C.grey)
		more.set("+", tier < max and C.blue or C.grey)
		for z, zone in ipairs(Config.Zones) do
			local r = rows[z]
			local open = Formulas.zoneUnlocked(d, z)
			local best = math.clamp(d.bestStage - zone.first + 1, 0, 3)
			r.sub.Text = "Islands " .. zone.first .. "-" .. (zone.first + 2) .. "   Chi " .. Format.num(Formulas.advised(tier, zone.first)) .. (tier == 1 and "   Cleared " .. best .. "/3" or tier < max and "" or d.world.bosses["z" .. z] and "   Boss defeated" or "   Boss waiting")
			r.btn.set(open and "GO" or "LOCKED", open and C.green or C.grey)
		end
	end
end

-- Rebirth -------------------------------------------------------------------------------------------------------
local function buildRebirth()
	local w = Menus.Window("Rebirth", "Rebirth", "Rebirth", rgb(150, 90, 232), UDim2.fromOffset(580, 430))
	local big = K.label(w.body, "", 40, u2(0, 0, 0, 8), u2(1, 0, 0, 50), nil, nil, 3)
	local info = K.label(w.body, "", 20, u2(0, 10, 0, 64), u2(1, -20, 0, 84), C.soft, nil, 2, K.Body)
	local bar = K.bar(w.body, u2(1, -60, 0, 40), u2(0, 30, 0, 160), C.purple, nil, 18)
	local barL = K.label(bar.back, "", 20, u2(0, 0, 0, 0), u2(1, 0, 1, 0), nil, nil, 2.5)
	local go = K.button({ Parent = w.body, Size = UDim2.fromOffset(300, 62), Position = u2(0.5, 0, 0, 216), AnchorPoint = Vector2.new(0.5, 0), Color = C.green, Text = "REBIRTH", TextSize = 32, OnClick = function()
		State.Request("Rebirth")
	end })
	local auto = K.button({ Parent = w.body, Size = UDim2.fromOffset(240, 46), Position = u2(0.5, 0, 0, 290), AnchorPoint = Vector2.new(0.5, 0), Color = C.grey, Text = "", TextSize = 20, OnClick = function()
		State.Request("AutoRebirth", not State.data.autoRebirth)
	end })
	function w.refresh(d)
		local need = Formulas.rebirthLevel(d.rebirths)
		big.Text = "x" .. (d.rebirths + 1) .. "   to   x" .. (d.rebirths + 2)
		info.Text = "Needs level " .. need .. ". Resets Level and Chi.\nKeeps Coins, Relics, Guardians, Techniques, Summons, Beasts and islands.\nOpens stronger training grounds and body arts."
		local p = math.clamp(d.level / need, 0, 1)
		bar.set(p)
		barL.Text = "Level " .. d.level .. " / " .. need
		go.set(p >= 1 and "REBIRTH" or "LEVEL " .. need, p >= 1 and C.green or C.grey)
		auto.set(d.autoRebirth and "Auto Rebirth: ON" or "Auto Rebirth: OFF", d.autoRebirth and C.green or C.grey)
	end
end

-- Titles -----------------------------------------------------------------------------------------------------------
local function buildTitles()
	local w = Menus.Window("Titles", "Titles", "Titles", rgb(222, 170, 48), UDim2.fromOffset(600, 540))
	local s = Scroll(w.body, UDim2.fromScale(1, 1))
	K.list(s, nil, 10)
	local rows = {}
	local list = { { id = "auto", name = "Automatic", desc = "Shows your best title", c = C.blue }, { id = "none", name = "No title", desc = "Hide the tag over your head", c = C.grey } }
	for _, t in ipairs(Config.Titles) do
		table.insert(list, t)
	end
	for i, t in ipairs(list) do
		local r = Row(s, i, "Titles", t.c:Lerp(C.deep, 0.6))
		r.title.Text = t.name
		r.title.TextColor3 = t.c:Lerp(Color3.new(1, 1, 1), 0.25)
		if t.rank then
			-- its rank in words beside it
			local rank = Config.Rarities[t.rank]
			local word = K.label(r.frame, t.rank, 14, u2(1, -262, 0, 12), UDim2.fromOffset(94, 22), rank.color, Enum.TextXAlignment.Right, 1.5)
			word.Name, word.TextWrapped = "Rank", false
			r.title.Size = u2(1, -346, 0, 30)
			r.word = word
		end
		r.sub.Text = t.desc
		r.sub.TextColor3 = C.soft
		K.press(r.btn.frame, function()
			State.Request("EquipTitle", t.id)
		end)
		rows[i] = r
	end
	function w.refresh(d)
		for i, t in ipairs(list) do
			local r = rows[i]
			local has = not t.need and not t.honor or Formulas.hasTitle(d, t)
			if t.id == "vip" then
				local sold = false
				for _, o in ipairs(State.store) do
					sold = sold or o.key == "vip"
				end
				r.frame.Visible = has or sold
			end
			if t.honor then -- what is given or won stays a secret until somebody has it
				r.frame.Visible = has
			end
			r.icon.ImageTransparency = has and 0 or 0.6
			if t.rank then
				Shine.Set(r.title, has and t or nil)
				if not has then
					r.title.TextColor3 = C.soft
				end
			end
			if d.title == t.id then
				r.btn.set("EQUIPPED", C.blue)
			elseif has then
				r.btn.set("EQUIP", C.green)
			else
				r.btn.set("LOCKED", C.grey)
			end
		end
	end
end

function Menus.Start()
	root = K.root("Menus", 10)
	Menus.root = root
	buildGuardians()
	buildAwaken()
	buildBeasts()
	buildRealms()
	buildRebirth()
	buildTitles()
	State.On("OpenMenu", Menus.Open)
	State.On("CloseMenu", Menus.Close)
	State.On("PadLeft", function(name)
		if Menus.current and Menus.current.name == name and Menus.current.fromPad then
			Menus.Close()
		end
	end)
	local function refresh(d)
		local w = Menus.current
		if w and w.refresh then
			w.refresh(d)
		end
	end
	State.On("Full", refresh)
	local n = 0
	State.On("Stats", function(d)
		n += 1
		if Menus.current and Menus.current.live then
			Menus.current.refresh(d)
		end
	end)
	Menus.windows.Rebirth.live = true
end

return Menus
