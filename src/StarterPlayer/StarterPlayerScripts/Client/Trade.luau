-- StarterPlayer.StarterPlayerScripts.Client.Trade (ModuleScript)
-- The window of a trade: your own things on the left, both sides of the deal on the right. A tap puts something in, every thing
-- can be looked at closely, theirs too. Both say "ready", then both see once more what goes and what comes, and seal it.
-- Everything is decided by TradeService; this only shows what it says.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local Forge = require(ReplicatedStorage.Shared.Forge)
local Format = require(ReplicatedStorage.Shared.Format)
local Potions = require(ReplicatedStorage.Shared.Potions)
local Rules = require(ReplicatedStorage.Shared.Trade)
local Talismans = require(ReplicatedStorage.Shared.Talismans)
local State = require(script.Parent.State)
local Sound = require(script.Parent.Sound)
local K = require(script.Parent.UIKit)
local Menus = require(script.Parent.Menus)
local Hud = require(script.Parent.Hud)
local C, new = K.C, K.new
local rgb = Color3.fromRGB
local WHITE = Color3.new(1, 1, 1)
local LEFT, RIGHT = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right

local TAB = { gear = "Weapons", jewel = "Jewels", mat = "Ores", flask = "Potions" }

local Trade = {}
local w
local deal, dealAt = nil, 0 -- what the server last said, and when
local page = "gear"
local looked -- { side = "bag" | "mine" | "theirs", key = }

local function u2(a, b, c, d)
	return UDim2.new(a, b, c, d)
end

-- How a thing looks: picture, colour, rank, name, a word for it, and what it can do.
local function describe(x)
	if x.kind == "gear" then
		local def = Forge.MadeDef(x.id, x.item)
		local r, step = Forge.Rank(x.item.q)
		local level = x.item.l or 0
		local lines = {}
		for _, l in ipairs(Forge.Lines(def, def.realm, level, x.item.q)) do
			table.insert(lines, Talismans.Text(l[1], l[2]))
		end
		return { icon = def.kind, color = r[3], rank = math.max(0, step - 3), name = def.name, short = Forge.KindById[def.kind].name, sub = r[2] .. " " .. Forge.KindById[def.kind].name .. (level > 0 and "  +" .. level or ""), lines = lines, count = level > 0 and "+" .. level or "", def = def }
	elseif x.kind == "jewel" then
		local item = x.item
		local r = Config.Rarities[Talismans.Order[item.r]]
		local lines = {}
		local key, v = Talismans.Main(item)
		table.insert(lines, Talismans.Text(key, v))
		for _, a in ipairs(item.a) do
			table.insert(lines, Talismans.Text(a[1], Talismans.Value(item, a[1], a[2])))
		end
		return { icon = Talismans.Picture(item), color = r.color or r.c, rank = item.r - 1, name = Talismans.Name(item), short = Talismans.Slots[item.s].name, sub = Talismans.Order[item.r] .. "  " .. Talismans.Slots[item.s].name .. ((item.l or 0) > 0 and "  +" .. item.l or ""), lines = lines, count = (item.l or 0) > 0 and "+" .. item.l or "" }
	elseif x.kind == "mat" then
		local m = Forge.MatById[x.id]
		local color, rank, word = Forge.Rarity(m)
		return { icon = m.id, color = color or m.c, rank = rank, name = m.name, short = m.ore and Forge.Short(m) or string.match(m.name, "%S+$"), sub = (word and word .. "  " or "") .. (m.ore and "Ore" or m.core and "Core of a lord" or "Material"), lines = { m.from }, count = Format.num(x.count or x.n) }
	end
	local p = Potions.ById[x.id]
	return { icon = "brew_" .. p.key, color = p.c, rank = 0, name = p.name, short = string.match(p.name, "^%S+"), sub = "Potion", lines = { p.text, math.floor(p.seconds / 60) .. " minutes" }, count = tostring(x.count or x.n) }
end

local function sent(key)
	for _, x in ipairs(deal and deal.mine or {}) do
		if x.key == key then
			return x.count
		end
	end
	return 0
end
local function put(key, n)
	return State.Request("TradePut", key, n)
end

local function build()
	w = Menus.Window("Trade", "Trade", "Trade", rgb(60, 150, 130), UDim2.fromOffset(990, 596))
	local body = w.body

	-- left: what you have
	local left = new("Frame", { Name = "Bag", BackgroundTransparency = 1, Size = u2(0, 446, 1, 0), Parent = body })
	local tabs = {}
	local row = new("Frame", { BackgroundTransparency = 1, Size = u2(1, 0, 0, 44), Parent = left })
	K.list(row, Enum.FillDirection.Horizontal, 6, Enum.HorizontalAlignment.Left)
	for i, id in ipairs({ "gear", "jewel", "mat", "flask" }) do
		tabs[id] = K.button({ Kind = "tab", Parent = row, Size = UDim2.fromOffset(106, 44), Color = C.grey, Text = TAB[id], TextSize = 18, LayoutOrder = i, OnClick = function()
			page, looked = id, nil
			w.refresh(State.data)
		end })
		tabs[id].frame.Name = id
	end
	local shelf = Menus.Scroll(left, u2(1, 0, 0, 300), u2(0, 0, 0, 50))
	shelf.Name = "Shelf"
	new("UIGridLayout", { CellSize = UDim2.fromOffset(98, 92), CellPadding = UDim2.fromOffset(7, 7), SortOrder = Enum.SortOrder.LayoutOrder, Parent = shelf })
	local none = K.label(left, "", 18, UDim2.fromOffset(30, 150), u2(1, -60, 0, 80), C.soft, nil, 0, K.Body)

	-- what is being looked at, and how many of it go
	local info = new("Frame", { Name = "Look", BackgroundColor3 = C.deep, BackgroundTransparency = 0.25, Size = u2(1, 0, 0, 142), Position = u2(0, 0, 1, -142), Parent = left })
	K.corner(info, 14)
	local rim = K.stroke(info, C.line, 2)
	local pic = K.icon(info, "Gifts", UDim2.fromOffset(78, 78), UDim2.fromOffset(10, 8))
	local name = K.label(info, "", 21, u2(0, 100, 0, 6), u2(1, -108, 0, 26), nil, LEFT, 2)
	name.TextWrapped, name.TextTruncate = false, Enum.TextTruncate.AtEnd
	local sub = K.label(info, "", 15, u2(0, 100, 0, 31), u2(1, -108, 0, 20), C.gold, LEFT, 0)
	local text = K.label(info, "", 15, u2(0, 100, 0, 51), u2(1, -108, 0, 40), C.ivory, LEFT, 0, K.Body)
	text.TextYAlignment = Enum.TextYAlignment.Top
	local steps = new("Frame", { Name = "Steps", BackgroundTransparency = 1, Size = u2(1, -16, 0, 42), Position = u2(0, 8, 1, -48), Parent = info })
	local amount = K.label(steps, "", 22, u2(0, 128, 0, 0), UDim2.fromOffset(80, 42), nil, nil, 2)
	local function step(label, x, wide, by)
		K.button({ Parent = steps, Size = UDim2.fromOffset(wide, 42), Position = UDim2.fromOffset(x, 0), Color = C.blue, Text = label, TextSize = 19, OnClick = function()
			local x0 = looked and Rules.Look(State.data, looked.key)
			if x0 then
				local n = by == "all" and x0.n or math.clamp(sent(looked.key) + by, 0, x0.n)
				if n ~= sent(looked.key) then
					put(looked.key, n)
				end
			end
		end }).frame.Name = "Step" .. label
	end
	step("-10", 0, 60, -10)
	step("-1", 66, 56, -1)
	step("+1", 214, 56, 1)
	step("+10", 276, 60, 10)
	step("All", 342, 84, "all")
	local back = K.button({ Parent = info, Size = UDim2.fromOffset(86, 42), Position = u2(0, 8, 1, -50), Color = C.red, Text = "Take back", TextSize = 16, OnClick = function()
		if looked then
			put(looked.key, 0)
		end
	end })
	back.frame.Name = "Back"

	-- right: the deal
	local right = new("Frame", { Name = "Deal", BackgroundTransparency = 1, Size = u2(1, -460, 1, 0), Position = u2(0, 460, 0, 0), Parent = body })
	local function side(id, y)
		local f = new("Frame", { Name = id, BackgroundColor3 = C.deep, BackgroundTransparency = 0.25, Size = u2(1, 0, 0, 211), Position = u2(0, 0, 0, y), Parent = right })
		K.corner(f, 14)
		local s = { stroke = K.stroke(f, C.line, 2), cells = {} }
		s.head = K.label(f, "", 19, u2(0, 14, 0, 4), u2(1, -150, 0, 26), nil, LEFT, 2)
		s.head.TextWrapped, s.head.TextTruncate = false, Enum.TextTruncate.AtEnd
		s.state = K.label(f, "", 17, u2(1, -146, 0, 4), UDim2.fromOffset(132, 26), C.green, RIGHT, 2)
		for i = 1, Rules.Most do
			local b = new("TextButton", { Name = "Cell" .. i, Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(110, 82), Position = UDim2.fromOffset(12 + (i - 1) % 4 * 116, 34 + (i - 1) // 4 * 88), Parent = f })
			local st = K.thing(b, "Gifts")
			K.press(b, function()
				local x = deal and deal[id][i]
				if x then
					looked = { side = id, key = x.key }
					w.refresh(State.data)
				end
			end)
			s.cells[i] = { b = b, st = st }
		end
		return s
	end
	local sides = { theirs = side("theirs", 0), mine = side("mine", 217) }
	local ready = K.button({ Parent = right, Size = u2(0.62, -6, 0, 62), Position = u2(0.38, 6, 1, -62), Color = C.green, Text = "", TextSize = 24, OnClick = function()
		if deal then
			State.Request("TradeReady", not deal.ready, deal.v)
		end
	end })
	ready.frame.Name = "Ready"
	local stop = K.button({ Parent = right, Size = u2(0.38, -6, 0, 62), Position = u2(0, 0, 1, -62), Color = C.red, Text = "Cancel", TextSize = 21, OnClick = function()
		Menus.Close()
	end })
	stop.frame.Name = "Cancel"

	-- the last look: lies over your things, so nothing can be moved by accident
	local last = new("Frame", { Name = "Last", BackgroundColor3 = C.deep, Active = true, Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 10, Parent = left })
	K.corner(last, 14)
	K.stroke(last, C.gold, 2)
	K.label(last, "Is this right?", 28, u2(0, 10, 0, 12), u2(1, -20, 0, 36), C.gold, nil, 2).ZIndex = 11
	local function column(title, x, color)
		K.label(last, title, 17, u2(x, 16, 0, 54), u2(0.5, -24, 0, 22), color, LEFT, 1.5).ZIndex = 11
		local t = K.label(last, "", 17, u2(x, 16, 0, 80), u2(0.5, -24, 0, 210), C.ivory, LEFT, 0, K.Body)
		t.TextYAlignment, t.ZIndex = Enum.TextYAlignment.Top, 11
		return t
	end
	local goes, comes = column("You give", 0, rgb(255, 170, 150)), column("You get", 0.5, rgb(160, 236, 170))
	local uneven = K.label(last, "", 18, u2(0, 16, 1, -186), u2(1, -32, 0, 48), rgb(255, 196, 110), nil, 1.5)
	uneven.ZIndex = 11
	local seal = K.button({ Parent = last, Size = u2(0.6, -18, 0, 62), Position = u2(0.4, 6, 1, -78), Color = C.gold, Text = "", TextSize = 24, OnClick = function()
		if deal then
			State.Request("TradeSeal", deal.v)
		end
	end })
	seal.frame.Name = "Seal"
	seal.frame.ZIndex = 11
	local no = K.button({ Parent = last, Size = u2(0.4, -18, 0, 62), Position = u2(0, 12, 1, -78), Color = C.grey, Text = "Go back", TextSize = 20, OnClick = function()
		State.Request("TradeReady", false)
	end })
	no.frame.Name = "No"
	no.frame.ZIndex = 11
	K.label(last, "Traded things cannot be taken back.", 15, u2(0, 16, 1, -112), u2(1, -32, 0, 24), C.soft, nil, 0, K.Body).ZIndex = 11

	local function words(list)
		if #list == 0 then
			return "Nothing"
		end
		local t = {}
		for i, x in ipairs(list) do
			t[i] = (x.kind ~= "gear" and x.kind ~= "jewel" and x.count .. "x " or "") .. describe(x).name
		end
		return table.concat(t, "\n")
	end

	local cards = {}
	-- only the words that count down: runs several times a second
	function w.tick()
		if not deal then
			return
		end
		local gone = os.clock() - dealAt
		local wait = math.ceil(deal.wait - gone)
		local empty = #deal.mine + #deal.theirs == 0
		if deal.ready then
			ready.set("Ready. Tap to undo", C.blue)
		elseif empty then
			ready.set("Put something in", C.grey)
		elseif wait > 0 then
			ready.set("Look at it... " .. wait, C.grey)
		else
			ready.set("I'm ready", C.green)
		end
		last.Visible = deal.last ~= nil
		if deal.last then
			local n = math.ceil(deal.last - gone)
			seal.set(deal.sure and "Waiting for them" or n > 0 and "Trade  " .. n or "Trade", (deal.sure or n > 0) and C.grey or C.gold)
		end
	end
	function w.refresh(d)
		if not deal then
			return
		end
		w.title.Text = "Trade with " .. deal.name
		for id, b in pairs(tabs) do
			b.set(TAB[id], id == page and C.gold or C.grey)
		end
		-- the shelf
		local list, seen = Rules.List(d, page), {}
		for i, x in ipairs(list) do
			seen[x.key] = true
			local c = cards[x.key]
			if not c then
				local b = new("TextButton", { Name = x.key, Text = "", AutoButtonColor = false, Parent = shelf })
				c = { b = b, st = K.thing(b, describe(x).icon) }
				cards[x.key] = c
				K.press(b, function()
					looked = { side = "bag", key = x.key }
					if sent(x.key) == 0 then
						put(x.key, 1)
					end
					w.refresh(State.data)
				end)
			end
			local o, n = describe(x), sent(x.key)
			c.b.LayoutOrder = i
			c.st.set({ color = o.color, rank = o.rank, name = o.short or o.name, count = n > 0 and x.n > 1 and n .. "/" .. Format.num(x.n) or o.count, dim = n >= x.n }).pick(looked ~= nil and looked.key == x.key and looked.side == "bag")
		end
		for key, c in pairs(cards) do
			if not seen[key] then
				c.b:Destroy()
				cards[key] = nil
			end
		end
		none.Text = #list > 0 and "" or page == "gear" and "No weapon to spare.\nWhat you wear and recipe pieces stay with you." or page == "jewel" and "No jewel to spare.\nJewels you wear or drew stay with you." or "Nothing here yet."
		-- the deal
		for id, s in pairs(sides) do
			local ok = id == "mine" and deal.ready or id == "theirs" and deal.theirReady
			s.head.Text = id == "mine" and "You give" or deal.name .. " gives"
			s.state.Text = ok and "Ready" or ""
			s.stroke.Color = ok and C.green or C.line
			for i, c in ipairs(s.cells) do
				local x = deal[id][i]
				c.b.Active = x ~= nil
				if x then
					local o = describe(x)
					c.st.icon(o.icon)
					c.st.ic.Visible = true
					c.st.set({ color = o.color, rank = o.rank, name = o.short or o.name, count = o.count }).pick(looked ~= nil and looked.key == x.key and looked.side == id)
				else
					c.st.ic.Visible = false
					c.st.set({ dim = true, name = "", count = "" }).pick(false)
				end
			end
		end
		-- a closer look
		local x
		if looked and looked.side ~= "bag" then
			for _, y in ipairs(deal[looked.side]) do
				x = y.key == looked.key and y or x
			end
		elseif looked then
			x = Rules.Look(d, looked.key)
		end
		looked = x and looked or nil
		pic.Visible = x ~= nil
		local mine = x ~= nil and looked.side ~= "theirs"
		local many = mine and (x.kind == "mat" or x.kind == "flask")
		steps.Visible = many == true
		text.Size = u2(1, -108, 0, many and 40 or 86)
		back.frame.Visible = mine and not many and sent(x.key) > 0
		if x then
			local o = describe(x)
			K.setIcon(pic, o.icon)
			name.Text, name.TextColor3 = o.name, o.color:Lerp(WHITE, 0.35)
			sub.Text = o.sub
			text.Text = table.concat(o.lines, "   ")
			rim.Color = o.color
			amount.Text = tostring(sent(x.key))
		else
			name.Text, sub.Text, text.Text = "", "", "Tap something of yours to put it in. Tap anything in the deal to look at it closely."
			rim.Color = C.line
		end
		-- the last look
		goes.Text, comes.Text = words(deal.mine), words(deal.theirs)
		local a, b = Rules.Total(deal.mine), Rules.Total(deal.theirs)
		uneven.Text = #deal.theirs == 0 and "You get nothing for this. It is a gift." or a > 60 and a > b * 2.5 and "You give much more than you get." or ""
		w.tick()
	end
	-- closing the window ends the trade
	function w.closed()
		if deal then
			deal = nil
			task.spawn(State.Request, "TradeLeave") -- (the window does not wait for the answer)
		end
	end
end

function Trade.Ask(p)
	if State.Request("TradeAsk", p.UserId) then
		State.Emit("Toast", "Trade offered to " .. p.DisplayName, "info")
		return true
	end
	return false
end
function Trade.Deal()
	return deal
end

function Trade.Start()
	build()
	State.On("Fx:Trade", function(x)
		local fresh, before = deal == nil, deal
		deal, dealAt = x, os.clock()
		if not x then
			if Menus.current == w then
				Menus.Close()
			end
			return
		elseif fresh then
			looked, page = nil, "gear"
			Sound.Play("unlock", 1.1, 0.5)
		elseif x.v ~= before.v then
			Sound.Play("tick", 1, 0.5)
			if before.ready then
				State.Emit("Toast", "The deal changed. Look again", "info")
			end
		elseif x.theirReady and not before.theirReady then
			Sound.Play("equip", 1.2, 0.4)
		end
		if Menus.current ~= w then
			Menus.Open("Trade")
			if Menus.current ~= w then -- something else has the screen: no trade then
				deal = nil
				State.Request("TradeLeave")
				return
			end
		end
		w.refresh(State.data)
	end)
	State.On("Fx:TradeDone", function(with, got)
		Sound.Play("levelup", 1, 0.6)
		local names = {}
		for i, x in ipairs(got) do
			names[i] = (x.kind ~= "gear" and x.kind ~= "jewel" and x.count .. "x " or "") .. describe(x).name
		end
		Hud.Announce("TRADED!", #names > 0 and "You got " .. table.concat(names, ", ", 1, math.min(3, #names)) .. (#names > 3 and " and more" or "") or "A gift for " .. with, rgb(150, 240, 200), 2.6)
	end)
	local acc = 0
	RunService.Heartbeat:Connect(function(dt)
		acc += dt
		if acc >= 0.2 then
			acc = 0
			if Menus.current == w and deal then
				w.tick()
			end
		end
	end)
	Players.PlayerRemoving:Connect(function(p)
		if deal and p.UserId == deal.id then
			State.Emit("Fx:Trade", nil)
		end
	end)
end

return Trade
