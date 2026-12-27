-- StarterPlayer.StarterPlayerScripts.Client.Menus8 (ModuleScript)
-- The Forge. Six pages:
--   Forge     any ores into any mould you have found: a weapon of your own, worked by hand in the smithy (ForgeScene)
--   Recipes   what you know how to make. Nobody is told what else there is
--   Rack      everything you made: wear it, make it stronger, melt it
--   Brew      flasks: brewed here, drunk whenever you like
--   Bag       ores, materials and money: what each is for and where it comes from
--   Workshop  the Seal of the day and the relic recipes
-- Opened with a page name ("forge", "recipes", "rack", "brew", "bag", "work") or with the id of a piece or a material.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local Format = require(ReplicatedStorage.Shared.Format)
local Forge = require(ReplicatedStorage.Shared.Forge)
local Potions = require(ReplicatedStorage.Shared.Potions)
local Talismans = require(ReplicatedStorage.Shared.Talismans)
local State = require(script.Parent.State)
local Sound = require(script.Parent.Sound)
local K = require(script.Parent.UIKit)
local Menus = require(script.Parent.Menus)
local Gear = require(script.Parent.Gear)
local Scene = require(script.Parent.ForgeScene)
local C, new = K.C, K.new
local rgb = Color3.fromRGB
local V = K.Icons.Vfx
local Assets = ReplicatedStorage:WaitForChild("Assets")
local WHITE, MID = Color3.new(1, 1, 1), Vector2.new(0.5, 0.5)
local LEFT, RIGHT = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right
local OK, NO = rgb(150, 226, 160), rgb(240, 130, 124)

local Menus8 = {}
local function u2(a, b, c, d)
	return UDim2.new(a, b, c, d)
end

local PAGES = { forge = 1, recipes = 2, rack = 3, weapon = 3, crown = 3, brew = 4, bag = 5, guide = 5, work = 6 }
local w, bagged
local looked = {} -- [page] = id of the piece looked at
local mix = { kind = "sword", ores = {}, heart = nil }
local pages = {}

-- pictures of the bonus lines
local ICON = { dmg = "Damage", chi = "Chi", strike = "Strike", tech = "Techniques", ult = "Ult", summon = "Summons", crit = "Crit", critdmg = "Critdmg", health = "Health", coins = "Coin", luck = "Luck", spirit = "Spirit", guard = "Guard", brk = "Break" }
local WORD = { dmg = "damage", chi = "Chi", strike = "strikes", tech = "techniques", ult = "ultimates", summon = "summons", crit = "critical chance", critdmg = "critical damage", health = "health", coins = "Coins", luck = "loot luck", spirit = "Spirit", guard = "protection", brk = "Break power" }

-- Where a material grows, as the island to go to; nil when it is not open yet.
local function islandOf(d, m)
	if m.event or m.vein then
		return Forge.Realm(d) * 3 - 2
	end
	local first = m.ore and m.island or m.realm * 3 - 2
	return d.bestStage + 1 >= first and first or nil
end
local function go(m)
	if State.Request("Travel", (m.event or m.vein) and Forge.Realm(State.data) or m.realm) then
		Menus.Close()
	end
end

local function small(parent, text, x, y, width)
	return K.label(parent, text, 13, u2(0, x, 0, y), UDim2.fromOffset(width or 200, 18), C.soft, LEFT, 0)
end
local function glass(parent, x, y, wd, ht, color)
	local f = new("Frame", { BackgroundColor3 = C.deep, BackgroundTransparency = 0.35, Size = UDim2.fromOffset(wd, ht), Position = UDim2.fromOffset(x, y), Parent = parent })
	return f, K.paper(f, nil, color or C.ink, 0.12)
end

-- A line of what something can do: its picture and the words. set({ key, points }) or set(nil).
local function statLine(parent, x, y, width, size)
	size = size or 15
	local ic = K.icon(parent, "Damage", UDim2.fromOffset(size + 3, size + 3), u2(0, x, 0, y + 1))
	local t = K.label(parent, "", size, u2(0, x + size + 9, 0, y), UDim2.fromOffset(width - size - 9, size + 5), nil, LEFT, 0, K.Body)
	t.TextWrapped, t.TextTruncate = false, Enum.TextTruncate.AtEnd
	return function(line, color, more)
		ic.Visible, t.Visible = line ~= nil, line ~= nil
		if line then
			K.setIcon(ic, ICON[line[1]])
			t.Text = Talismans.Text(line[1], line[2]) .. (more or "")
			t.TextColor3 = color or C.ivory
		end
	end
end

-- One thing of a price: picture, have / need. Tapping it shows the thing in the Bag.
local function priceChip(parent, x, y, width)
	local f = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundColor3 = C.row, BackgroundTransparency = 0.3, Size = UDim2.fromOffset(width, 31), Position = UDim2.fromOffset(x, y), Parent = parent })
	K.corner(f, 8)
	local ic = K.icon(f, "Coin", UDim2.fromOffset(24, 24), u2(0, 6, 0.5, 0), Vector2.new(0, 0.5))
	local a = K.label(f, "", 15, u2(0, 34, 0, 0), u2(1, -40, 1, 0), nil, LEFT, 0)
	a.TextWrapped = false
	local chip = { frame = f }
	K.press(f, function()
		if chip.id then
			bagged = chip.id
			w.pick(5)
		end
	end)
	function chip.set(d, id, need)
		f.Visible = need ~= nil
		if need then
			local m = Forge.MatById[id]
			chip.id = m and id
			local have = m and Forge.Has(d, id) or d.coins
			K.setIcon(ic, m and id or "Coin")
			a.Text = Format.num(have) .. " / " .. Format.num(need)
			a.TextColor3 = have >= need and OK or NO
		end
	end
	return chip
end
local function price(chips, d, cost)
	for i, c in ipairs(chips) do
		local m = cost and cost.mats[i - 1]
		if i == 1 then
			c.set(d, "coins", cost and (cost.coins or 0) > 0 and cost.coins or nil)
		else
			c.set(d, m and m[1], m and m[2])
		end
	end
end

-- The work itself: the server takes the order, the smithy opens, and the window comes back with what was made.
local busy = false
local desk = {}
local function toFire(look, what, ores, heart, after)
	if busy or State.casting and not Scene.Live() then -- the smithy itself is no hindrance, whichever page stands before it
		return
	end
	busy = true
	if State.Request("ForgeBegin", what, ores, heart) then
		Menus.Close()
		local made, choice = Scene.Play({
			name = look.name, kind = look.kind, slot = look.slot, model = look.model, c = look.c, ores = look.ores, recipe = look.recipe,
			finish = function(scores)
				return State.Request("ForgeFinish", scores)
			end,
			stop = function()
				State.Request("ForgeStop")
			end,
		})
		if after then
			after(made)
		end
		if made then
			looked.rack = made
			if choice == "wear" and State.data.gear[look.slot] ~= made then
				State.Request("ForgeWear", made)
			elseif choice == "melt" then
				State.Request("ForgeBreak", made)
			end
		end
		busy = false
		Menus.Open("Forge", ores and "forge" or "recipes") -- back to the pot, for the next one
	end
	busy = false
end

-- Work of one's own -----------------------------------------------------------------------------------------------------
local function total()
	local n = 0
	for _, x in ipairs(mix.ores) do
		n += x[2]
	end
	return n
end
local function inMix(id)
	for i, x in ipairs(mix.ores) do
		if x[1] == id then
			return x[2], i
		end
	end
	return 0
end
local function put(d, id, n)
	local kind = Forge.KindById[mix.kind]
	local have, i = inMix(id)
	n = math.min(n, kind.ores - total(), Forge.Has(d, id) - have)
	if n <= 0 then
		return false
	elseif i then
		mix.ores[i][2] += n
	elseif #mix.ores >= Forge.MostOres then
		State.Emit("Toast", "Four kinds of ore at most", "bad")
		return false
	else
		table.insert(mix.ores, { id, n })
	end
	return true
end
local function takeOut(id)
	local n, i = inMix(id)
	if i then
		if n > 1 then
			mix.ores[i][2] -= 1
		else
			table.remove(mix.ores, i)
		end
	end
end

-- The pot in the middle, the moulds at its left, the ores at its right, and one big button. The pot itself is real: it hangs in the
-- smithy behind the glass (ForgeScene), and what is tapped falls into it.
local PAGE_NAMES = { "Forging", "Recipes", "Rack", "Brew", "Bag", "Workshop" }
local PAGE_COLORS = { C.orange, C.gold, C.blue, C.purple, C.cyan, C.gold }
-- a board at the side: its name, a line of gold, and what lies on it
local function board(parent, name, size, pos, anchor)
	local f = K.field(new("Frame", { Name = name, Active = true, Size = size, Position = pos, AnchorPoint = anchor, Parent = parent }))
	local t = K.label(f, name, 24, u2(0, 18, 0, 10), u2(1, -36, 0, 30), nil, LEFT, 2)
	t.TextWrapped = false
	new("Frame", { BackgroundColor3 = C.gold, Size = u2(1, -28, 0, 2), Position = u2(0, 14, 0, 46), Parent = f })
	return f
end
local function buildDesk()
	local root, gui = K.root("ForgeDesk", 45)
	gui.Enabled = false
	desk.gui = gui

	local purse = K.field(new("Frame", { Name = "Purse", Size = UDim2.fromOffset(150, 44), Position = UDim2.fromOffset(20, 16), Parent = root }))
	K.icon(purse, "Coin", UDim2.fromOffset(32, 32), u2(0, 8, 0.5, 0), Vector2.new(0, 0.5))
	local coins = K.label(purse, "", 21, u2(0, 46, 0, 0), u2(1, -54, 1, 0), C.gold, LEFT, 2)
	coins.TextWrapped = false
	local row = new("Frame", { Name = "Pages", BackgroundTransparency = 1, Size = UDim2.fromOffset(780, 44), Position = u2(0.5, 0, 0, 16), AnchorPoint = Vector2.new(0.5, 0), Parent = root })
	K.list(row, Enum.FillDirection.Horizontal, 8, Enum.HorizontalAlignment.Center)
	for i, n in ipairs(PAGE_NAMES) do
		K.button({ Parent = row, Size = UDim2.fromOffset(120, 44), Color = i == 1 and PAGE_COLORS[1] or C.grey, Text = n, TextSize = 20, LayoutOrder = i, OnClick = function()
			if i > 1 then
				w.pick(i)
			end
		end }).frame.Name = n
	end
	K.button({ Parent = root, Size = UDim2.fromOffset(52, 48), Position = u2(1, -20, 0, 14), AnchorPoint = Vector2.new(1, 0), Color = C.red, Text = "X", TextSize = 28, OnClick = Menus.Close }).frame.Name = "Close"

	-- the moulds
	local left = board(root, "Mould", UDim2.fromOffset(306, 424), u2(0, 20, 0.5, 34), Vector2.new(0, 0.5))
	local shapes = Menus.Scroll(left, u2(1, -16, 1, -60), UDim2.fromOffset(10, 54))
	new("UIGridLayout", { CellSize = UDim2.fromOffset(86, 86), CellPadding = UDim2.fromOffset(6, 7), SortOrder = Enum.SortOrder.LayoutOrder, Parent = shapes })
	local kinds = {}
	for i, k in ipairs(Forge.Kinds) do
		local b = new("TextButton", { Name = k.id, Text = "", AutoButtonColor = false, LayoutOrder = i, Parent = shapes })
		local st = K.card(b, C.grey)
		local ic = K.icon(b, k.id, UDim2.fromOffset(52, 52), u2(0.5, 0, 0, 6), Vector2.new(0.5, 0))
		local n = K.text({ Parent = b, Text = k.name, Size = u2(1, 0, 0, 20), Position = u2(0, 0, 1, -25), MaxSize = 15 })
		kinds[k.id] = { b = b, st = st, ic = ic, n = n, k = k }
		K.press(b, function()
			local d = State.data
			if d.bestStage < k.from then
				State.Emit("Toast", "Something waits on island " .. k.from, "bad")
				return
			end
			mix.kind = k.id
			-- what is too much for a smaller mould comes out again
			while total() > k.ores do
				takeOut(mix.ores[#mix.ores][1])
			end
			w.refresh(d)
		end)
	end

	-- the ores
	local right = board(root, "Your ores", UDim2.fromOffset(446, 476), u2(1, -16, 0.5, 34), Vector2.new(1, 0.5))
	local shelf = Menus.Scroll(right, u2(1, -14, 1, -124), UDim2.fromOffset(8, 54))
	new("UIGridLayout", { CellSize = UDim2.fromOffset(98, 92), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = shelf })
	local none = K.label(right, "No ores yet. Every island has its own: its foes carry it, elites and lords more of it.", 18, u2(0, 34, 0, 150), u2(1, -68, 0, 110), C.soft, nil, 0, K.Body)
	local cells, last = {}, nil
	-- the ore that was tapped last
	local infoName = K.label(right, "", 20, u2(0, 18, 1, -62), u2(1, -140, 0, 26), nil, LEFT, 2)
	local infoPower = K.label(right, "", 17, u2(1, -138, 1, -60), UDim2.fromOffset(120, 24), C.gold, RIGHT, 1.5)
	local infoText = K.label(right, "", 15, u2(0, 18, 1, -35), u2(1, -36, 0, 22), C.soft, LEFT, 0, K.Body)
	infoName.TextWrapped, infoText.TextWrapped = false, false
	for _, m in ipairs(Forge.Mats) do
		if m.ore then
			local b = new("TextButton", { Name = m.id, Text = "", AutoButtonColor = false, Parent = shelf })
			-- veins first, then the best island first
			b.LayoutOrder = m.vein and -100 - m.vein * 10 or 100 - m.island
			local color, rank = Forge.Rarity(m)
			local st = K.thing(b, m.id).set({ color = color, rank = rank, name = Forge.Short(m) })
			cells[m.id] = { b = b, st = st, n = st.n, m = m }
			K.press(b, function()
				last = m.id
				if not put(State.data, m.id, 1) and total() >= Forge.KindById[mix.kind].ores then
					State.Emit("Toast", "The pot is full. Tap an ore below to take it out", "bad")
				end
				w.refresh(State.data)
			end)
		end
	end

	-- under the pot: what is in it, what it would become, the button
	local mid = new("Frame", { Name = "Mix", BackgroundTransparency = 1, Size = UDim2.fromOffset(500, 250), Position = u2(0.5, -62, 1, -16), AnchorPoint = Vector2.new(0.5, 1), Parent = root })
	local slots = {}
	for i = 1, 5 do
		local heart = i == 5
		local b = new("TextButton", { Name = heart and "Heart" or "Slot" .. i, Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(78, 78), Position = UDim2.fromOffset(28 + (i - 1) * 88 + (heart and 12 or 0), 0), Parent = mid })
		local st = K.thing(b, "core")
		st.name.Visible = false
		st.ic.Size, st.ic.Position = UDim2.fromScale(0.8, 0.8), UDim2.fromScale(0.5, 0.48)
		slots[i] = { b = b, st = st, ic = st.ic, n = st.n }
		K.press(b, function()
			local d = State.data
			if not heart then
				if mix.ores[i] then
					last = mix.ores[i][1]
					takeOut(last)
				end
			else
				-- the hearts that are there, the best one first; one more tap leaves it out again
				local own = {}
				for z = #Config.Zones, 1, -1 do
					if Forge.Has(d, "c" .. z) > 0 then
						table.insert(own, "c" .. z)
					end
				end
				if #own == 0 then
					State.Emit("Toast", "A lord's core makes the whole mix nobler. You have none", "bad")
				end
				mix.heart = own[(table.find(own, mix.heart or "") or 0) + 1]
			end
			w.refresh(d)
		end)
	end
	local title = K.label(mid, "", 25, u2(0, 0, 0, 86), u2(1, 0, 0, 30), nil, nil, 2.5)
	local say = K.label(mid, "", 18, u2(0, 0, 0, 116), u2(1, 0, 0, 24), nil, nil, 2, K.Body)
	title.TextWrapped, say.TextWrapped = false, false
	local fire = K.button({ Parent = mid, Size = UDim2.fromOffset(330, 90), Position = UDim2.fromOffset(85, 150), Color = C.orange, Text = "", TextSize = 42, Radius = 20 })
	fire.frame.Name = "Fire"
	local cost = K.label(fire.face, "", 18, u2(0, 0, 1, -30), u2(1, 0, 0, 24), C.ivory, nil, 2)
	cost.ZIndex = 3
	local empty = K.button({ Parent = mid, Size = UDim2.fromOffset(74, 60), Position = UDim2.fromOffset(0, 165), Color = C.red, Text = "Empty", TextSize = 18, OnClick = function()
		mix.ores, mix.heart = {}, nil
		w.refresh(State.data)
	end })
	empty.frame.Name = "Empty"
	local fill = K.button({ Parent = mid, Size = UDim2.fromOffset(74, 60), Position = UDim2.fromOffset(426, 165), Color = C.blue, Text = "Fill", TextSize = 18, OnClick = function()
		if last and put(State.data, last, 99) then
			w.refresh(State.data)
		end
	end })
	fill.frame.Name = "Fill"
	-- (Coach) the next thing to tap on the way to a first weapon: an ore, the button that pours in the rest, the fire
	function desk.next()
		local d = State.data
		if not desk.on or not d then
			return nil
		elseif total() >= Forge.KindById[mix.kind].ores then
			return fire.frame
		elseif last and inMix(last) > 0 and Forge.Has(d, last) > inMix(last) then
			return fill.frame
		end
		local top, most = nil, 0
		for id, c in pairs(cells) do
			local n = Forge.Has(d, id) - inMix(id)
			if n > most or n == most and top and n > 0 and id < top then
				top, most = id, n
			end
		end
		return top and cells[top].b
	end
	K.press(fire.frame, function()
		local kind = Forge.KindById[mix.kind]
		if total() ~= kind.ores then
			State.Emit("Toast", "This mould takes " .. kind.ores .. " ores", "bad")
			return
		end
		local ores, list = table.clone(mix.ores), {}
		for _, x in ipairs(ores) do
			table.insert(list, { c = Forge.MatById[x[1]].c, n = x[2], id = x[1] })
		end
		local m = Forge.Mix(kind, ores, mix.heart)
		local def = Forge.MadeDef("new", { k = kind.id, g = m.g, q = 50, l = 0, t = m.t, o = m.o })
		toFire({ name = def.sub, kind = kind.id, slot = kind.slot, model = def, c = def.c, ores = list }, kind.id, ores, mix.heart, function(made)
			if made then
				mix.ores, mix.heart = {}, nil
			end
		end)
	end)

	return function(d)
		local kind = Forge.KindById[mix.kind]
		coins.Text = Format.num(d.coins)
		-- what was spent elsewhere is no longer in the pot
		for i = #mix.ores, 1, -1 do
			local x = mix.ores[i]
			x[2] = math.min(x[2], Forge.Has(d, x[1]))
			if x[2] <= 0 then
				table.remove(mix.ores, i)
			end
		end
		if mix.heart and Forge.Has(d, mix.heart) < 1 then
			mix.heart = nil
		end
		Scene.Pot(mix.ores, mix.heart)
		local nextOne
		for _, k in ipairs(Forge.Kinds) do
			local c, open = kinds[k.id], d.bestStage >= k.from
			-- of what is still to be found, only the next one shows that it is there
			c.b.Visible = open or not nextOne
			nextOne = nextOne or not open
			c.n.Text = open and k.name or "Island " .. k.from
			K.setIcon(c.ic, open and k.id or "Lock")
			c.ic.ImageTransparency = open and 0 or 0.4
			c.n.TextColor3 = open and C.ivory or C.soft
			c.st.set(k.id == kind.id and C.gold or C.grey)
			c.st.pick(k.id == kind.id)
		end
		local any = false
		for id, c in pairs(cells) do
			local n, used = Forge.Has(d, id), inMix(id)
			c.b.Visible = n > 0
			any = any or n > 0
			c.n.Text = "x" .. Format.num(n - used)
			c.st.pick(used > 0)
		end
		none.Visible = not any
		local lm = last and Forge.MatById[last]
		if not lm and any then
			for _, m in ipairs(Forge.Ores) do
				lm = Forge.Has(d, m.id) > 0 and m or lm
			end
		end
		infoName.Visible, infoPower.Visible, infoText.Visible = lm ~= nil, lm ~= nil, lm ~= nil
		if lm then
			last = lm.id
			local rare, _, word = Forge.Rarity(lm)
			infoName.Text, infoName.TextColor3 = lm.name, rare:Lerp(WHITE, 0.3)
			infoPower.Text = "Power " .. string.format("%.0f", lm.grade * 10)
			infoText.Text = word .. " " .. string.lower(Forge.Tempers[lm.temper]) .. " ore, good for " .. WORD[lm.trait]
		end

		for i = 1, 4 do
			local x, s = mix.ores[i], slots[i]
			local m = x and Forge.MatById[x[1]]
			s.ic.Visible = m ~= nil
			if m then
				K.setIcon(s.ic, m.id)
			end
			s.n.Text = x and "x" .. x[2] or ""
			local color, rank
			if m then
				color, rank = Forge.Rarity(m)
			end
			s.st.set({ color = color or C.grey, rank = rank })
		end
		local h = mix.heart and Forge.MatById[mix.heart]
		K.setIcon(slots[5].ic, h and h.id or "core")
		slots[5].st.set({ color = h and Forge.Rarity(h) or C.grey, rank = h and select(2, Forge.Rarity(h)) })
		slots[5].ic.ImageTransparency = h and 0 or 0.65

		local n = total()
		local m = n > 0 and Forge.Mix({ ores = n }, mix.ores, mix.heart)
		local full = n == kind.ores
		if m then
			local hw = Forge.HarmonyWord[1]
			for _, x in ipairs(Forge.HarmonyWord) do
				if m.h >= x[1] then
					hw = x
				end
			end
			local def = Forge.MadeDef("new", { k = kind.id, g = m.g, q = 60, l = 0, t = m.t, o = m.o })
			title.Text, title.TextColor3 = def.sub, def.c:Lerp(WHITE, 0.4)
			local crack = Forge.Crack(0.65, m.h)
			-- how the ores get on, and once the pot is full whether it is worth the fire
			local best = Forge.Lines(def, def.realm, 0, 60)[1]
			local worn = Forge.Def(d, d.gear[kind.slot])
			local now = worn and Forge.Lines(worn, Forge.RealmOf(worn, d), Forge.Level(d, d.gear[kind.slot]) or 0, Forge.Quality(d, d.gear[kind.slot]))[1][2]
			local much = full and Talismans.Text(best[1], best[2]) .. (now and " (yours " .. string.format("%.0f", now) .. ")" or "") .. ".  "
			say.Text = (much or "") .. (full and crack > 0.35 and "It will most likely crack" or hw[2])
			say.TextColor3 = full and crack > 0.35 and NO or hw[3]
			cost.Text = full and Format.num(Forge.MixCost(kind, mix.ores, mix.heart, m).coins or 0) .. " Coins" or ""
		else
			title.Text, title.TextColor3 = kind.name, C.ivory
			say.Text, say.TextColor3 = any and "Tap ores to throw them in" or kind.text, C.soft:Lerp(WHITE, 0.5)
			cost.Text = ""
		end
		fire.label.Position = UDim2.fromScale(0.5, full and 0.4 or 0.5)
		fire.set(full and "FORGE!" or n .. " / " .. kind.ores, full and C.orange or C.grey)
		empty.frame.Visible = n > 0
		fill.frame.Visible = lm ~= nil and not full
	end
end
-- On: the window gives way to the pot. Off: the window is back, and the smithy stays behind it until everything is closed.
function desk.show(on)
	if on and (State.stage or not Scene.Enter()) then
		State.Emit("Toast", "Finish the fight first", "bad")
		on = false
	end
	desk.on = on
	desk.gui.Enabled = on
	w.frame.Visible = not on
	Scene.Front(on)
	if on then
		Menus.Blur(false)
	end
	return on
end

-- A piece, looked at closely ----------------------------------------------------------------------------------------------
local function detail(page)
	local side, ss = glass(page, 550, 0, 338, 444, C.gold)
	local rays = K.icon(side, V.rays, UDim2.fromOffset(170, 170), u2(0, 74, 0, 74), Vector2.new(0.5, 0.5))
	rays.ImageTransparency = 0.78
	local vp = K.viewport(side, nil, UDim2.fromOffset(138, 142), u2(0, 4, 0, 4), nil, { zoom = 1.02 })
	local name = K.label(side, "", 21, u2(0, 146, 0, 12), u2(1, -156, 0, 48), nil, LEFT, 0)
	name.TextYAlignment = Enum.TextYAlignment.Top
	local rank = K.label(side, "", 17, u2(0, 146, 0, 62), u2(1, -156, 0, 22), nil, LEFT, 0)
	local where = K.label(side, "", 14, u2(0, 146, 0, 86), u2(1, -156, 0, 54), C.soft, LEFT, 0, K.Body)
	where.TextYAlignment = Enum.TextYAlignment.Top
	-- few lines stand under each other, many in two columns
	local rows, long = {}, {}
	for i = 1, 10 do
		rows[i] = statLine(side, i % 2 == 1 and 14 or 174, 150 + (i - 1) // 2 * 21, 154, 14)
		long[i] = i <= 4 and statLine(side, 14, 150 + (i - 1) * 25, 310, 17) or nil
	end
	local note = K.label(side, "", 14, u2(0, 14, 0, 258), u2(1, -28, 0, 36), nil, LEFT, 0, K.Body)
	note.TextYAlignment = Enum.TextYAlignment.Top
	local head = small(side, "", 14, 294, 310)
	local chips = {}
	for i = 1, 4 do
		chips[i] = priceChip(side, i % 2 == 1 and 14 or 174, 314 + (i - 1) // 2 * 35, 150)
	end
	RunService.RenderStepped:Connect(function(dt)
		if w.frame.Visible and page.Visible then
			rays.Rotation += dt * 8
			vp.turn = (vp.turn or 0) + dt * 0.8
			vp.spin(math.rad(62) + vp.turn)
		end
	end)
	local api = { side = side }
	-- id: the piece, or a recipe that was not made yet
	function api.show(d, id, def)
		local level = Forge.Level(d, id)
		if vp.shown ~= id then
			vp.shown, vp.turn = id, 0
			vp.set(Gear.Model(def))
		end
		ss.Color, rays.ImageColor3 = def.c, def.c
		name.Text = def.name .. ((level or 0) > 0 and "  +" .. level or "")
		local q = Forge.Quality(d, id)
		local r = level and Forge.Rank(q)
		rank.Text, rank.TextColor3 = r and r[2] or "Not made yet", r and r[3] or C.soft
		local kind = Forge.KindById[def.kind]
		where.Text = (def.made and def.name ~= def.sub and def.sub .. "\n" or "") .. (def.made and "Your own work, " .. (kind and kind.name or "") or def.event and def.event.name or Config.Zones[def.realm].name)
		local list = Forge.Lines(def, Forge.RealmOf(def, d), level or 0, level and q or 60)
		-- beside the main line stands what the piece that is worn now does
		local other = d.gear[def.slot]
		local worn = level and other ~= id and Forge.Def(d, other) or nil
		local now = worn and Forge.Lines(worn, Forge.RealmOf(worn, d), Forge.Level(d, other) or 0, Forge.Quality(d, other))[1][2]
		local more = now and string.format("  (worn %.0f%%)", now) or nil
		local first = now and (list[1][2] > now + 0.5 and OK or list[1][2] < now - 0.5 and NO) or C.gold
		for i, set in ipairs(rows) do
			set(#list > 4 and list[i] or nil, i == 1 and first or nil, i == 1 and more or nil)
			if long[i] then
				long[i](#list <= 4 and list[i] or nil, i == 1 and first or nil, i == 1 and more or nil)
			end
		end
		local pair = def.slot == "weapon" and Forge.Pairing(def.kind, d.guardian) or 0
		local soul = def.soul and Talismans.SoulById[def.soul]
		if soul then
			note.Text, note.TextColor3 = soul.name .. ": " .. soul.text, soul.c
		elseif pair > 0 then
			note.Text, note.TextColor3 = Forge.Chemistry[pair].name .. ". " .. Forge.Chemistry[pair].text, C.cyan
		else
			note.Text = ""
		end
	end
	function api.price(d, text, cost)
		head.Text = text
		price(chips, d, cost)
	end
	return api
end
local function pieceCard(parent, id, def)
	local b = new("TextButton", { Name = id, Text = "", AutoButtonColor = false, Parent = parent })
	local st = K.thing(b, def.made and def.kind or def.id, true).set({ color = def.c, name = def.name })
	st.n.TextColor3 = C.gold
	local mark = K.label(b, "", 12, u2(0, 7, 0, 4), UDim2.fromOffset(60, 18), C.cyan, LEFT, 1.5)
	return { b = b, st = st, ic = st.ic, n = st.name, lv = st.n, mark = mark, def = def }
end
local function pieceGrid(page)
	local grid = Menus.Scroll(page, UDim2.fromOffset(540, 414))
	new("UIGridLayout", { CellSize = UDim2.fromOffset(101, 114), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder, Parent = grid })
	return grid, K.label(page, "", 14, UDim2.fromOffset(8, 420), UDim2.fromOffset(524, 22), C.soft, LEFT, 0, K.Body)
end

-- Recipes ---------------------------------------------------------------------------------------------------------------
local function days(ev)
	local left = ev.to - State.Now()
	return left >= 172800 and math.floor(left / 86400) .. " days left" or left > 3600 and math.floor(left / 3600) .. " hours left" or "last hour"
end
local function buildRecipes(page)
	local grid, foot = pieceGrid(page)
	local cards = {}
	local look = detail(page)
	local none = K.label(page, "You know no recipe yet. Bring home a lord's core or a realm's material, and what can be made of it will come to you.", 18, UDim2.fromOffset(90, 150), UDim2.fromOffset(360, 110), C.soft, nil, 0, K.Body)
	local quick = K.button({ Parent = look.side, Size = UDim2.fromOffset(96, 48), Position = u2(0, 14, 1, -58), Color = C.blue, Text = "Hurry", TextSize = 17 })
	local fire = K.button({ Parent = look.side, Size = UDim2.fromOffset(204, 48), Position = u2(1, -14, 1, -58), AnchorPoint = Vector2.new(1, 0), Color = C.green, Text = "", TextSize = 20 })
	fire.frame.Name = "Fire"
	K.press(quick.frame, function()
		State.Request("ForgeCraft", looked.recipes)
	end)
	K.press(fire.frame, function()
		local def = Forge.ItemById[looked.recipes or ""]
		if def then
			local list = {}
			for _, m in ipairs(Forge.Cost(def, State.data).mats) do
				table.insert(list, { c = Forge.MatById[m[1]].c, n = math.min(6, m[2]), id = m[1] })
			end
			toFire({ name = def.name, kind = def.kind, slot = def.slot, model = def, c = def.c, ores = list, recipe = true }, def.id)
		end
	end)
	return function(d)
		local now, known, first = State.Now(), 0, nil
		for i, def in ipairs(Forge.Items) do
			local open = not def.month and Forge.Knows(d, def) and (not def.event or Forge.Open(def.event, now))
			local c = cards[def.id]
			if open and not c then
				c = pieceCard(grid, def.id, def)
				c.b.LayoutOrder = def.event and i - 1000 or -i
				c.ready = new("Frame", { Name = "Ready", BackgroundColor3 = OK, Size = UDim2.fromOffset(8, 8), Position = u2(1, -16, 0, 8), Visible = false, Parent = c.b })
				K.corner(c.ready, 4)
				K.press(c.b, function()
					looked.recipes = def.id
					w.refresh(State.data)
				end)
				cards[def.id] = c
			end
			if c then
				c.b.Visible = open
				if open then
					known += 1
					local level = Forge.Level(d, def.id)
					c.ic.ImageTransparency = level and 0 or 0.3
					c.mark.Text = def.event and "LIMITED" or level and "MADE" or ""
					c.mark.TextColor3 = def.event and C.gold or C.soft
					c.ready.Visible = Forge.Missing(d, Forge.Cost(def, d)) == nil
					if not first or def.event or not first.event and def.realm > first.realm then
						first = def
					end
				end
			end
		end
		none.Visible = known == 0
		look.side.Visible = known > 0
		foot.Text = known > 0 and known .. (known == 1 and " recipe" or " recipes") .. ". The others show themselves to whoever holds what they are made of" or ""
		local def = Forge.ItemById[looked.recipes or ""]
		if not def or not cards[def.id] or not cards[def.id].b.Visible then
			def = first
		end
		for id, c in pairs(cards) do
			c.st.pick(def ~= nil and id == def.id)
		end
		if not def then
			return
		end
		looked.recipes = def.id
		look.show(d, def.id, def)
		local shut = not def.event and d.bestStage < def.realm * 3 - 2
		local cost = Forge.Cost(def, d)
		local made = Forge.Level(d, def.id)
		look.price(d, def.event and "Limited, " .. days(def.event) .. ". It takes:" or made and "Forged anew, the better one is kept:" or "It takes:", cost)
		local bad = shut or Forge.Missing(d, cost) ~= nil
		fire.set(shut and "Island " .. def.realm * 3 - 2 .. " first" or "Forge it", bad and C.grey or C.green)
		quick.set("Hurry", bad and C.grey or C.blue)
	end
end

-- Rack ------------------------------------------------------------------------------------------------------------------------
local function buildRack(page)
	local grid, foot = pieceGrid(page)
	local cards = {}
	local look = detail(page)
	local none = K.label(page, "Nothing made yet. Your first blade is waiting in the ores you carry.", 18, UDim2.fromOffset(90, 160), UDim2.fromOffset(360, 80), C.soft, nil, 0, K.Body)
	local wear = K.button({ Parent = look.side, Size = UDim2.fromOffset(112, 48), Position = u2(0, 14, 1, -58), Color = C.green, Text = "", TextSize = 18 })
	local up = K.button({ Parent = look.side, Size = UDim2.fromOffset(112, 48), Position = u2(0, 134, 1, -58), Color = C.gold, Text = "", TextSize = 18 })
	local melt = K.button({ Parent = look.side, Size = UDim2.fromOffset(70, 48), Position = u2(0, 254, 1, -58), Color = C.red, Text = "Melt", TextSize = 16 })
	K.press(wear.frame, function()
		State.Request("ForgeWear", looked.rack)
	end)
	K.press(up.frame, function()
		State.Request("ForgeUp", looked.rack)
	end)
	local sure
	K.press(melt.frame, function()
		local id = looked.rack
		local def = Forge.Def(State.data, id)
		if not def or not def.made then
			State.Emit("Toast", "Only your own work can go back into the fire", "bad")
		elseif sure == id then
			sure = nil
			State.Request("ForgeBreak", id)
		else
			sure = id
			melt.set("Sure?", C.red)
			task.delay(3, function()
				sure = nil
				melt.set("Melt")
			end)
		end
	end)
	return function(d)
		local list, seen = {}, {}
		local function add(id)
			local def = Forge.Def(d, id)
			local level = def and Forge.Level(d, id)
			if level then
				local v = Forge.Lines(def, Forge.RealmOf(def, d), level, Forge.Quality(d, id))[1][2]
				table.insert(list, { id = id, def = def, level = level, v = v, on = d.gear[def.slot] == id })
				seen[id] = true
			end
		end
		for id in pairs(d.gear.own) do
			add(id)
		end
		for id in pairs(d.gear.made or {}) do
			add(id)
		end
		for id, c in pairs(cards) do
			if not seen[id] then
				c.b:Destroy()
				cards[id] = nil
			end
		end
		table.sort(list, function(a, b)
			if a.on ~= b.on then
				return a.on
			elseif a.def.slot ~= b.def.slot then
				return a.def.slot == "weapon"
			end
			return a.v == b.v and a.id < b.id or a.v > b.v
		end)
		for i, x in ipairs(list) do
			local c = cards[x.id]
			if not c then
				c = pieceCard(grid, x.id, x.def)
				K.press(c.b, function()
					looked.rack = x.id
					w.refresh(State.data)
				end)
				cards[x.id] = c
			end
			local r = Forge.Rank(Forge.Quality(d, x.id))
			c.b.LayoutOrder = i
			local _, step = Forge.Rank(Forge.Quality(d, x.id))
			c.st.set({ color = r[3], rank = math.max(0, step - 3), name = x.def.name })
			c.lv.Text = x.level > 0 and "+" .. x.level or ""
			c.mark.Text = x.on and "WORN" or ""
		end
		none.Visible = #list == 0
		look.side.Visible = #list > 0
		foot.Text = #list > 0 and "Your own work: " .. (function()
			local n = 0
			for _ in pairs(d.gear.made or {}) do
				n += 1
			end
			return n
		end)() .. " of " .. Forge.MostMade or ""
		if #list == 0 then
			return
		end
		if not cards[looked.rack or ""] then
			looked.rack = list[1].id
		end
		local id = looked.rack
		for k, c in pairs(cards) do
			c.st.pick(k == id)
		end
		local def, level = Forge.Def(d, id), Forge.Level(d, id)
		look.show(d, id, def)
		local full = level >= Forge.MaxLevel
		local cost = not full and Forge.UpCost(def, level, d) or nil
		look.price(d, full and "This piece is perfect" or "To +" .. level + 1 .. ", every line 8% stronger:", cost)
		local on = d.gear[def.slot] == id
		wear.set(on and "Take off" or "Wear", on and C.blue or C.green)
		up.set(full and "Max" or "To +" .. level + 1, (full or Forge.Missing(d, cost)) and C.grey or C.gold)
		if sure ~= id then
			melt.set("Melt", def.made and not on and C.red or C.grey)
		end
	end
end

-- Brews -----------------------------------------------------------------------------------------------------------------------
local function buildBrew(page)
	local list = Menus.Scroll(page, UDim2.fromScale(1, 1))
	new("UIGridLayout", { CellSize = UDim2.fromOffset(426, 102), CellPadding = UDim2.fromOffset(10, 10), SortOrder = Enum.SortOrder.LayoutOrder, Parent = list })
	local cards = {}
	for i, p in ipairs(Potions.List) do
		local f = new("Frame", { Name = p.key, LayoutOrder = i, Parent = list })
		local st = K.paper(f, nil, p.c)
		K.blot(f, i, 78, u2(0, 40, 0, 38), p.c)
		local ic = K.icon(f, "brew_" .. p.key, UDim2.fromOffset(62, 62), u2(0, 9, 0, 5))
		local have = K.label(f, "", 17, u2(0, 10, 1, -34), UDim2.fromOffset(60, 24), C.gold, nil, 0)
		K.label(f, p.name, 19, u2(0, 82, 0, 8), UDim2.fromOffset(220, 24), nil, LEFT, 0)
		local text = K.label(f, p.text .. ", " .. p.seconds // 60 .. " min", 14, u2(0, 82, 0, 32), UDim2.fromOffset(226, 20), C.soft, LEFT, 0, K.Body)
		local costs = {}
		for k = 1, 3 do
			local x = 82 + (k - 1) * 76
			costs[k] = { ic = K.icon(f, "Coin", UDim2.fromOffset(22, 22), u2(0, x, 0, 64)), l = K.label(f, "", 14, u2(0, x + 26, 0, 64), UDim2.fromOffset(48, 22), nil, LEFT, 0) }
		end
		local brew = K.button({ Parent = f, Size = UDim2.fromOffset(98, 40), Position = u2(1, -108, 0, 8), Color = C.blue, Text = "Brew", TextSize = 18, OnClick = function()
			State.Request("Brew", p.key)
		end })
		local drink = K.button({ Parent = f, Size = UDim2.fromOffset(98, 40), Position = u2(1, -108, 0, 54), Color = C.green, Text = "Drink", TextSize = 18, OnClick = function()
			State.Request("Drink", p.key)
		end })
		brew.frame.Name, drink.frame.Name = "BrewIt", "DrinkIt"
		cards[p.key] = { p = p, st = st, have = have, text = text, costs = costs, brew = brew, drink = drink }
	end
	return function(d)
		for key, c in pairs(cards) do
			local n = d.flasks and d.flasks[key] or 0
			c.have.Text = "x" .. n
			c.have.TextColor3 = n > 0 and C.gold or C.soft
			local left = d.potions and d.potions[key] or 0
			c.text.Text = left > 0 and c.p.text .. ", still " .. Format.time(left) or c.p.text .. ", " .. c.p.seconds // 60 .. " min"
			c.text.TextColor3 = left > 0 and C.cyan or C.soft
			c.st.Color = left > 0 and C.ivory or c.p.c
			local cost = Potions.Cost(c.p, d)
			for k, x in ipairs(c.costs) do
				local m = cost.mats[k - 1]
				K.setIcon(x.ic, m and m[1] or "Coin")
				x.l.Text = Format.num(m and m[2] or cost.coins)
				x.l.TextColor3 = (m and Forge.Has(d, m[1]) or d.coins) >= (m and m[2] or cost.coins) and OK or NO
			end
			c.brew.set("Brew", Forge.Missing(d, cost) and C.grey or C.blue)
			c.drink.set("Drink", n > 0 and C.green or C.grey)
		end
	end
end

-- Bag -------------------------------------------------------------------------------------------------------------------
local function buildBag(page)
	local grid = Menus.Scroll(page, u2(1, -348, 1, -64))
	new("UIGridLayout", { CellSize = UDim2.fromOffset(92, 110), CellPadding = UDim2.fromOffset(12, 12), SortOrder = Enum.SortOrder.LayoutOrder, Parent = grid })
	local cells = {}
	local function cell(id, icon, order, color)
		local b = new("TextButton", { Name = id, Text = "", AutoButtonColor = false, LayoutOrder = order, Parent = grid })
		local m = Forge.MatById[id]
		local rare, rank
		if m then
			rare, rank = Forge.Rarity(m)
		end
		local st = K.thing(b, icon)
		st.name.Visible = false
		local stars = K.glyph(b, "stars1", 80, u2(0.5, 0, 1, -32), Vector2.new(0.5, 0.5), rgb(255, 204, 60))
		stars.Visible = rank ~= nil
		if rank then
			stars.ImageRectOffset = K.Glyph("stars" .. math.min(rank, 6))
		end
		local ic, n = st.ic, st.n
		K.press(b, function()
			bagged = id
			w.refresh(State.data)
		end)
		cells[id] = { b = b, st = st, ic = ic, n = n, look = { color = rare or color, rank = rank, name = m and Forge.Short(m) or Forge.GuideName(id) } }
	end
	local money = {}
	for i, g in ipairs(Forge.Guide) do
		if g.key ~= "mats" and g.key ~= "ores" then
			money[g.key] = g
			cell(g.key, g.icon, i, g.c)
		end
	end
	for i, m in ipairs(Forge.Mats) do
		cell(m.id, m.id, m.event and 90 or m.vein and 95 - m.vein or 1000 - i, m.c)
	end
	-- the chosen thing on a card of its own: its picture bursts out of the colour of its rank, below what it is for
	local side = new("Frame", { BackgroundTransparency = 1, Size = u2(0, 336, 1, -72), Position = u2(1, -336, 0, 2), Parent = page })
	K.wear(K.cut(side, "sheet", u2(1, 6, 1, 8), u2(0.5, 0, 0.5, 4), MID, nil, 0, 0), "ImageColor3", "ink")
	K.cut(side, "sheet", UDim2.fromScale(1, 1), UDim2.fromScale(0.5, 0.5), MID, C.ivory, 0, 0)
	local top = K.cut(side, "sheet", u2(1, -16, 0, 188), u2(0.5, 0, 0, 8), Vector2.new(0.5, 0))
	local wash = new("UIGradient", { Rotation = 25, Parent = top })
	local rays = K.art(top, "rays", UDim2.fromOffset(250, 250), u2(1, -76, 0, 104), MID, WHITE, 0.35)
	local spot = K.art(top, "blot2", UDim2.fromOffset(176, 176), u2(1, -76, 0, 104), MID, WHITE, 0.62)
	local band = K.art(side, "band", UDim2.fromOffset(330, 68), u2(0, -22, 0, 34), Vector2.new(0, 0.5), nil, 0, 2)
	band.Rotation = -2.5
	local ic = K.icon(side, "Coin", UDim2.fromOffset(150, 150), u2(1, -84, 0, 114), MID)
	ic.ZIndex = 3
	local name = K.label(band, "", 26, u2(0, 34, 0, 0), u2(1, -60, 1, 0), WHITE, LEFT, 2)
	name.ZIndex = 3
	K.label(top, "You have", 17, u2(0, 18, 0, 72), u2(0, 140, 0, 22), WHITE, LEFT, 2)
	local have = K.label(top, "", 40, u2(0, 18, 0, 92), u2(0, 170, 0, 46), WHITE, LEFT, 2.4)
	local gems = {}
	for i = 1, 6 do
		gems[i] = K.icon(top, "Star", UDim2.fromOffset(34, 34), UDim2.fromOffset(30 + (i - 1) * 26, 158), MID)
		gems[i].Rotation = i * 23 % 30 - 15
	end
	local function heading(text, y)
		K.wear(K.art(side, "dash", UDim2.fromOffset(200, 30), u2(0, 10, 0, y + 11), Vector2.new(0, 0.5)), "ImageColor3", y > 250 and "pop" or "main")
		K.label(side, text, 17, u2(0, 24, 0, y), u2(1, -32, 0, 22), WHITE, LEFT, 0)
	end
	heading("Used for", 206)
	local use = K.label(side, "", 17, u2(0, 20, 0, 234), u2(1, -36, 0, 62), C.slate, LEFT, 0)
	use.TextYAlignment = Enum.TextYAlignment.Top
	heading("Where to find it", 300)
	local from = K.label(side, "", 17, u2(0, 20, 0, 328), u2(1, -36, 0, 62), C.slate, LEFT, 0)
	from.TextYAlignment = Enum.TextYAlignment.Top
	local dressed
	RunService.RenderStepped:Connect(function()
		if page.Visible and side.AbsoluteSize.X > 0 then
			local now = os.clock()
			rays.Rotation = now * 22 % 360
			ic.Position = u2(1, -84, 0, 114 + math.sin(now * 2.1) * 5)
		end
	end)
	local function dress(m, c)
		local rank
		if m then
			c, rank = Forge.Rarity(m)
		end
		local h, s, v = c:ToHSV()
		if s < 0.2 then -- the plainest rank is a clear blue, not grey
			h, s, v = 0.62, 0.56, 0.94
		end
		for i, g in ipairs(gems) do
			g.Visible = i <= (rank or 0)
		end
		if dressed ~= (m or c) then
			dressed = m or c
			ic.Rotation = -40
			K.tween(ic, 0.6, { Rotation = 6 }, Enum.EasingStyle.Back)
			K.pop(ic, 0.5, 0, 0.2)
			K.pop(spot, 0.5, 0.04, 0.3)
			K.enter(band, -260, 0, 0.4)
			K.enter(have, -60, 0, 0.4, 0.06)
			K.fade(have, 0.2, 0.06)
			for i, g in ipairs(gems) do
				if g.Visible then
					K.pop(g, 0.36, 0.12 + i * 0.06, 2.4)
					K.fade(g, 0.1, 0.12 + i * 0.06)
				end
			end
			K.fade(use, 0.3, 0.08)
			K.fade(from, 0.3, 0.14)
			K.shine(top, 0.15)
		end
		band.ImageColor3 = Color3.fromHSV((h + 0.02) % 1, math.min(1, s * 1.15), v * 0.66)
		wash.Color = ColorSequence.new(Color3.fromHSV((h + 0.02) % 1, math.min(1, s * 1.05), v * 0.84), Color3.fromHSV(h, s * 0.5, math.min(1, v * 1.15)))
	end
	local travel = K.button({ Parent = page, Size = UDim2.fromOffset(336, 58), Position = u2(1, -336, 1, -58), Color = C.gold, Text = "", TextSize = 23, Icon = "Realms" })
	local refine = K.button({ Parent = page, Size = UDim2.fromOffset(190, 56), Position = u2(0, 4, 1, -57), Color = C.purple, Text = "", TextSize = 18 })
	local melt = K.button({ Parent = page, Size = UDim2.fromOffset(220, 56), Position = u2(0, 208, 1, -57), Color = C.orange, Text = "", TextSize = 18 })
	K.press(travel.frame, function()
		local m = Forge.MatById[bagged]
		if m then
			go(m)
		elseif bagged == "pearls" then
			Menus.Open("Pearls")
		elseif bagged == "seals" then
			Menus.Open("Banner")
		elseif bagged == "souls" then
			Menus.Open("Realms")
		elseif bagged == "dust" then
			Menus.Open("Talismans")
		elseif bagged == "relics" then
			w.pick(6)
		else
			Menus.Open("Realms")
		end
	end)
	K.press(refine.frame, function()
		State.Request("ForgeRefine", Forge.MatById[bagged].realm)
	end)
	K.press(melt.frame, function()
		State.Request("ForgeMelt", bagged)
	end)
	local WAY = { coins = "Realms", pearls = "Pearl Shop", seals = "Spirit Gate", souls = "Realms", dust = "Jewels", relics = "Workshop" }
	return function(d)
		local now = State.Now()
		if not w.deal then
			w.deal = function()
				local list = {}
				for _, c in pairs(cells) do
					if c.b.Visible then
						table.insert(list, c.b)
					end
				end
				table.sort(list, function(a, b)
					return a.LayoutOrder < b.LayoutOrder
				end)
				for i = 1, math.min(#list, 25) do
					K.pop(list[i], 0.34, 0.08 + (i - 1) % 5 * 0.03 + (i - 1) // 5 * 0.05)
				end
			end
		end
		for id, c in pairs(cells) do
			local m = Forge.MatById[id]
			local n = m and Forge.Has(d, id) or d[id] or 0
			c.b.Visible = not m or n > 0 or (m.event and Forge.Open(m.event, now)) or (not m.event and not m.vein and d.bestStage + (m.ore and 1 or 3) >= (m.island or m.realm * 3 - 2))
			c.n.Text = Format.num(n)
			c.look.dim = n <= 0
			c.st.set(c.look).pick(id == bagged)
		end
		if not cells[bagged] then
			bagged = "m" .. Forge.Realm(d)
			cells[bagged].st.pick(true)
		end
		local m, g = Forge.MatById[bagged], money[bagged]
		K.setIcon(ic, m and m.id or g.icon)
		name.Text = (m or g).name
		dress(m, (m or g).c)
		local n = m and Forge.Has(d, bagged) or d[bagged] or 0
		have.Text = (n >= 1e6 and Format.num(n) or Format.comma and Format.comma(n) or Format.num(n))
		if m then
			use.Text = m.ore and "Weapons of your own. " .. Forge.Tempers[m.temper] .. ", lends " .. WORD[m.trait] or m.core and "Recipes, or thrown into a mix as its heart" or m.event and "The limited recipe of these days" or "Recipes of its realm, their levels, brews, and forms of guardians"
			from.Text = m.from
		else
			use.Text, from.Text = g.use, g.from
		end
		local open = not m or islandOf(d, m)
		travel.set(m and ((m.event or m.vein) and "Hunt for it" or "Go to " .. Config.Zones[m.realm].name) or WAY[bagged], open and C.blue or C.grey)
		refine.frame.Visible = m ~= nil and not m.core and not m.event and not m.ore
		if refine.frame.Visible then
			refine.set(Forge.Refine .. " into 1 core", n >= Forge.Refine and C.purple or C.grey)
		end
		melt.frame.Visible = m ~= nil and not (m.event and Forge.Open(m.event, now))
		if m then
			local k = m.core and Forge.Melt.core or m.vein and Forge.Melt.vein or Forge.Melt.mat
			melt.set("Melt " .. k .. ": +" .. Forge.MeltDust(m.id) .. " Dust", n >= k and C.orange or C.grey)
		end
	end
end

-- Workshop: the Seal of the day and everything that is paid with Relics --------------------------------------------------
local function buildWork(page)
	local list = Menus.Scroll(page, UDim2.fromScale(1, 1))
	new("UIGridLayout", { CellSize = UDim2.fromOffset(278, 196), CellPadding = UDim2.fromOffset(10, 10), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center, Parent = list })
	local function card(order, color, title, desc)
		local f = new("Frame", { LayoutOrder = order, Parent = list })
		K.paper(f, nil, color)
		K.blot(f, order, 104, u2(0, 54, 0, 56), color)
		K.label(f, title, 20, u2(0, 108, 0, 10), u2(1, -114, 0, 46), nil, LEFT, 2.5)
		local s = K.label(f, desc, 15, u2(0, 108, 0, 56), u2(1, -114, 0, 44), C.soft, LEFT, 1.5)
		s.TextYAlignment = Enum.TextYAlignment.Top
		local b = K.button({ Parent = f, Size = u2(1, -24, 0, 46), Position = u2(0, 12, 1, -54), Color = C.green, Text = "", TextSize = 20 })
		return f, b, s
	end
	local sf, sb, sd = card(1, rgb(196, 130, 255), "Spirit Seal", "One draw at the Spirit Gate. One a day")
	K.icon(sf, "Seal", UDim2.fromOffset(92, 92), u2(0, 8, 0, 8))
	local costs = {}
	for i = 1, 3 do
		local x = 12 + (i - 1) * 86
		costs[i] = { ic = K.icon(sf, "Coin", UDim2.fromOffset(26, 26), u2(0, x, 0, 110)), l = K.label(sf, "", 14, u2(0, x + 28, 0, 110), UDim2.fromOffset(58, 26), nil, LEFT, 1.5) }
	end
	K.press(sb.frame, function()
		State.Request("ForgeSeal")
	end)
	local cards = {}
	for i, it in ipairs(Config.RelicShop) do
		local f, b = card(i + 1, rgb(90, 230, 190), it.name, it.desc)
		if it.kind == "potion" then
			K.icon(f, it.icon, UDim2.fromOffset(88, 88), u2(0, 10, 0, 10))
		else
			local home = Assets:FindFirstChild(it.kind == "guardian" and "Guardians" or it.kind == "summon" and "Summons" or "Beasts")
			K.viewport(f, home and home:FindFirstChild(it.key), UDim2.fromOffset(100, 116), u2(0, 4, 0, 6))
		end
		K.press(b.frame, function()
			State.Request("BuyRelic", it.id)
		end)
		cards[i] = b
	end
	return function(d)
		local cost = Forge.SealCost(d)
		local done = d.forgeDay and d.forgeDay.day == math.floor(State.Now() / 86400) and d.forgeDay.n >= Forge.SealPerDay
		sd.Text = done and "Made today. The fire is ready again tomorrow" or "One draw at the Spirit Gate. One a day"
		for i, c in ipairs(costs) do
			local m = cost.mats[i - 1]
			local id, need = m and m[1] or "Coin", m and m[2] or cost.coins
			K.setIcon(c.ic, id)
			c.l.Text = Format.num(need)
			c.l.TextColor3 = (m and Forge.Has(d, id) or d.coins) >= need and OK or NO
		end
		sb.set(done and "Done today" or "Make a Seal", not done and not Forge.Missing(d, cost) and C.green or C.grey)
		for i, it in ipairs(Config.RelicShop) do
			local owned = (it.kind == "beast" and d.beasts[it.key]) or (it.kind == "guardian" and d.relicGuardians[it.key])
			local shut = it.needBest and d.bestStage < it.needBest
			local text = owned and "Owned" or shut and "Clear island " .. it.needBest or Format.num(it.cost) .. " Relics" .. (it.souls and " + " .. it.souls .. " Souls" or "")
			cards[i].set(text, owned and C.blue or (not shut and d.relics >= it.cost and d.souls >= (it.souls or 0) and C.green or C.grey))
		end
	end
end

-- Something was made without the smithy, or grew --------------------------------------------------------------------------------
local function flash(def, title, sub, color)
	local f = new("Frame", { Name = "Made", BackgroundColor3 = C.deep, BackgroundTransparency = 0.04, Size = UDim2.fromOffset(330, 226), Position = u2(0.5, 0, 0.5, 0), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 20, Parent = w.frame })
	K.paper(f, nil, color)
	local r = K.icon(f, V.rays, UDim2.fromOffset(220, 220), u2(0.5, 0, 0, 82), Vector2.new(0.5, 0.5))
	r.ImageColor3, r.ImageTransparency, r.ZIndex = color, 0.55, 20
	local ic = K.icon(f, def.made and def.kind or def.icon or def.id, UDim2.fromOffset(116, 116), u2(0.5, 0, 0, 24), Vector2.new(0.5, 0))
	ic.ZIndex = 21
	K.label(f, title, 23, u2(0, 8, 0, 152), u2(1, -16, 0, 32), nil, nil, 0).ZIndex = 21
	K.label(f, sub, 17, u2(0, 8, 0, 186), u2(1, -16, 0, 26), color:Lerp(WHITE, 0.3), nil, 0).ZIndex = 21
	local s = new("UIScale", { Scale = 0.6, Parent = f })
	K.tween(s, 0.35, { Scale = 1 }, Enum.EasingStyle.Quint)
	K.tween(r, 1.7, { Rotation = 60 }, Enum.EasingStyle.Linear)
	task.delay(1.5, function()
		K.tween(s, 0.18, { Scale = 0 })
		task.wait(0.2)
		f:Destroy()
	end)
end

function Menus8.Start()
	w = Menus.Window("Forge", "Forging Place", "Forge", rgb(224, 126, 66), UDim2.fromOffset(920, 584))
	local body = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = w.body })
	for i, n in ipairs({ "Pot", "Recipes", "Rack", "Brew", "Bag", "Work" }) do
		pages[i] = new("Frame", { Name = n, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false, Parent = body })
	end
	local fresh = { buildDesk(), buildRecipes(pages[2]), buildRack(pages[3]), buildBrew(pages[4]), buildBag(pages[5]), buildWork(pages[6]) }
	Menus.Tabs(w, PAGE_NAMES, PAGE_COLORS, function(i)
		if not desk.show(i == 1) and i == 1 then
			w.pick(looked.page or 3)
			return
		end
		looked.page = i > 1 and i or looked.page
		for k, p in ipairs(pages) do
			p.Visible = k == i
		end
		if State.data then
			w.refresh(State.data)
		end
	end, 139)
	function w.next()
		if desk.on then
			return desk.next()
		end
		return w.frame:FindFirstChild(PAGE_NAMES[1], true)
	end
	-- closed: home from the smithy, unless the work is just beginning
	function w.closed()
		desk.on, desk.gui.Enabled = false, false
		if not busy then
			Scene.Leave()
		end
	end
	local purse = K.label(w.head, "", 19, u2(1, -330, 0, 0), u2(0, 258, 1, 0), C.gold, RIGHT, 0)
	purse.Visible = false
	function w.refresh(d)
		if w.arg then
			local a = w.arg
			w.arg = nil
			local i = PAGES[a]
			local def = Forge.Def(d, a)
			if Forge.KindById[a] and d.bestStage >= Forge.KindById[a].from then
				mix.kind, i = a, 1
			elseif def then
				local has = Forge.Level(d, a) ~= nil
				looked[has and "rack" or "recipes"] = a
				i = has and 3 or 2
			elseif Forge.MatById[a] then
				bagged, i = a, 5
			end
			w.tab = i or w.tab
			w.pick(w.tab or 1)
			return
		elseif not w.tab or w.tab == 1 and not desk.on then
			w.pick(1)
			return
		end
		purse.Text = Format.num(d.coins) .. " Coins"
		fresh[w.tab](d)
	end
	State.On("Fx:Crafted", function(id, q, _, made)
		if State.forging then
			return -- the smithy shows it
		end
		local def = made and Forge.MadeDef(id, made) or Forge.ItemById[id]
		local r = Forge.Rank(q or Forge.Plain)
		Sound.Play("unlock", 1, 0.7)
		if def then
			looked.rack = id
			if w.frame.Visible then
				flash(def, def.name, r[2], r[3])
			end
		end
	end)
	State.On("Fx:GearUp", function(id, level)
		local def = Forge.Def(State.data, id)
		Sound.Play("awakenUp", 0.9 + level * 0.06, 0.5)
		if def and w.frame.Visible and level % 5 == 0 then
			flash(def, def.name .. " +" .. level, level >= Forge.MaxLevel and "Perfect" or "It begins to shine", def.c)
		end
	end)
	State.On("Fx:Brewed", function(key)
		local p = Potions.ById[key]
		Sound.Play("bubble_prison", 1.2, 0.4)
		if p and w.frame.Visible then
			flash({ icon = "brew_" .. p.key, c = p.c }, p.name, p.text, p.c)
		end
	end)
	State.On("Fx:Drank", function(key)
		Sound.Play("levelup", 1.1, 0.5)
		State.Emit("Toast", Potions.ById[key].name .. ": " .. Potions.ById[key].text, "good")
	end)
end

return Menus8
