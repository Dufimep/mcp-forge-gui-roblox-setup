-- StarterPlayer.StarterPlayerScripts.Client.Menus4 (ModuleScript)
-- Status: who you are. In the middle your guardian, round it the eight places of your equipment (forged weapon and crown, six
-- jewels), beside it every number, the bag of jewels, and the sets with the pair of weapon and guardian.
-- The window is still called "Talismans" inside, like the save.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Config = require(ReplicatedStorage.Shared.Config)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Format = require(ReplicatedStorage.Shared.Format)
local Talismans = require(ReplicatedStorage.Shared.Talismans)
local State = require(script.Parent.State)
local Sound = require(script.Parent.Sound)
local K = require(script.Parent.UIKit)
local Menus = require(script.Parent.Menus)
local Portrait = require(script.Parent.Portrait)
local Shine = require(script.Parent.Shine)
local Forge = require(ReplicatedStorage.Shared.Forge)
local C, new = K.C, K.new
local Players = game:GetService("Players")
local Assets = ReplicatedStorage:WaitForChild("Assets")
local rgb = Color3.fromRGB
local V = K.Icons.Vfx
local RIGHT = Enum.TextXAlignment.Right
local WHITE = Color3.new(1, 1, 1)
local LEFT = Enum.TextXAlignment.Left

local Menus4 = {}
local function u2(a, b, c, d)
	return UDim2.new(a, b, c, d)
end
local function rarity(item)
	return Config.Rarities[Talismans.Order[item.r]]
end

-- What a number is called, its picture, and how to read it out of a save. pct: a share; the others are plain.
local function points(x)
	return x >= 100 and tostring(math.floor(x + 0.5)) or (string.format("%.1f", x):gsub("%.0$", ""))
end
local function plus(key)
	return function(_, s)
		return s[key], "+" .. points(s[key] * 100) .. "%"
	end
end
local STATS = {
	{ "Attack" },
	{ "Damage", "Damage", plus("dmg") },
	{ "Strike", "Strikes", plus("strike") },
	{ "Techniques", "Techniques", plus("tech") },
	{ "Ult", "Ultimate", plus("ult") },
	{ "Summon", "Summons", plus("summon") },
	{ "Crit", "Critical chance", function(d, s)
		local v = math.min(1, Formulas.critChance(d) + s.crit)
		return s.crit, points(v * 100) .. "%"
	end },
	{ "Critdmg", "Critical damage", function(_, s)
		return s.critdmg, points((Config.Crit.mult + s.critdmg) * 100) .. "%"
	end },
	{ "Break", "Break power", plus("brk") },
	{ "Body" },
	{ "Health", "Health", function(d, s)
		return s.health, Format.num(Formulas.maxHealth(d))
	end },
	{ "Guard", "Damage taken", function(_, s)
		return s.guard, s.guard > 0 and "-" .. points(s.guard * 100) .. "%" or "as it comes"
	end },
	{ "Speed", "Speed", function(d)
		return Formulas.upgradeLevel(d, "speed"), tostring(Formulas.walkSpeed(d))
	end },
	{ "Fortune" },
	{ "Chi", "Chi", function(d)
		local all = Formulas.breakdown(d).total
		return all - 1, "x" .. Format.num(all)
	end },
	{ "Coin", "Coins", function(d)
		local m = Formulas.coinMult(d)
		return m - 1, "x" .. points(m)
	end },
	{ "Spirit", "Spirit gained", plus("spirit") },
	{ "Luck", "Loot luck", plus("luck") },
}
-- the places round the figure: left column, right column
local PLACES = {
	{ "weapon", "Weapon", "Weapon" }, { 1, "Necklace", "Necklace" }, { 5, "Earring", "Earring" }, { 4, "Bracelet", "Bracelet" },
	{ "crown", "Crown", "Crown" }, { 2, "Jade", "Jade" }, { 3, "Ring", "Ring" }, { 6, "Belt", "Belt" },
}

local function buildStatus()
	local w = Menus.Window("Talismans", "Status", "Status", rgb(120, 170, 236), UDim2.fromOffset(980, 600))
	local picked, asked, place = nil, nil, nil
	local info -- a forged piece looked at: "weapon" or "crown"
	-- the figure -----------------------------------------------------------------------------------------------------
	local left = new("Frame", { Name = "Figure", BackgroundTransparency = 1, Size = u2(0, 470, 1, 0), Parent = w.body })
	-- the light of your guardian, in its own colour
	local rays = K.icon(left, V.rays, UDim2.fromOffset(430, 430), u2(0.5, 0, 0, 196), Vector2.new(0.5, 0.5))
	local floor = K.icon(left, V.glow, UDim2.fromOffset(440, 440), u2(0.5, 0, 0, 196), Vector2.new(0.5, 0.5))
	rays.ImageTransparency, floor.ImageTransparency = 0.72, 0.6
	-- the guardian stands behind you, dim and larger; in front the player, as they are at this moment
	local shadow = K.viewport(left, nil, UDim2.fromOffset(340, 384), u2(0.5, 0, 0, 0), Vector2.new(0.5, 0), { side = 0.2 })
	shadow.frame.ImageTransparency = 0.3
	local me = Players.LocalPlayer
	local glass, world, cam = Portrait.Viewport(left, { Name = "You", Size = UDim2.fromOffset(286, 384), Position = u2(0.5, 0, 0, 0), AnchorPoint = Vector2.new(0.5, 0), ZIndex = 2 })
	cam.FieldOfView = 26
	cam.CFrame = CFrame.lookAt(Vector3.new(1.2, 1.6, -15.5), Vector3.new(0, 0.25, 0))
	local mirror, of
	local slots = {}
	for i, p in ipairs(PLACES) do
		local right = i > 4
		local b = new("TextButton", { Name = "Place_" .. p[2], Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(98, 90), Position = u2(right and 1 or 0, right and -100 or 2, 0, (i - 1) % 4 * 96), Parent = left })
		local card = K.thing(b, p[3])
		card.name.Visible = false
		local ic = card.ic
		ic.Size, ic.Position = UDim2.fromOffset(60, 60), UDim2.fromScale(0.5, 0.42)
		local l = K.text({ Parent = b, Size = u2(1, -6, 0, 19), Position = u2(0, 3, 1, -24), TextColor3 = C.soft, MaxSize = 15 })
		local dot = new("Frame", { Name = "Better", BackgroundColor3 = C.green, Size = UDim2.fromOffset(10, 10), Position = u2(1, -14, 0, 5), Visible = false, Parent = b })
		K.corner(dot, 5)
		K.press(b, function()
			place = p[1]
			if type(p[1]) == "number" then
				info, picked = nil, State.data.worn["s" .. p[1]] or nil
				w.pick(2)
			else
				info, picked = p[1], nil
				w.pick(2)
			end
			w.refresh(State.data)
		end)
		slots[i] = { b = b, card = card, ic = ic, l = l, dot = dot, at = p }
	end
	-- who it is: the name, what others call them, how strong they are
	local foot = new("Frame", { Size = u2(1, -8, 0, 116), Position = u2(0, 4, 1, -118), Parent = left })
	K.field(foot)
	local me2 = K.label(foot, me.DisplayName, 24, u2(0, 20, 0, 10), u2(1, -190, 0, 30), Color3.new(1, 1, 1), LEFT, 0, K.Title)
	me2.TextWrapped, me2.TextTruncate, me2.AutoLocalize = false, Enum.TextTruncate.AtEnd, false
	local called = K.label(foot, "", 16, u2(0, 20, 0, 40), u2(1, -190, 0, 20), C.gold, LEFT, 0)
	called.TextWrapped = false
	local who = K.label(foot, "", 15, u2(0, 20, 0, 62), u2(1, -190, 0, 20), C.ivory, LEFT, 0, K.Body)
	who.TextWrapped = false
	local pair = K.label(foot, "", 15, u2(0, 20, 0, 84), u2(0.5, -20, 0, 20), C.soft, LEFT, 0, K.Body)
	pair.TextWrapped = false
	local sets = K.label(foot, "", 15, u2(0.5, 0, 0, 84), u2(0.5, -20, 0, 20), C.soft, RIGHT, 0, K.Body)
	sets.TextWrapped = false
	K.label(foot, "MIGHT", 13, u2(1, -170, 0, 12), UDim2.fromOffset(150, 18), C.soft, RIGHT, 0)
	local might = K.label(foot, "", 36, u2(1, -200, 0, 30), UDim2.fromOffset(180, 44), C.gold, RIGHT, 0)
	-- the right half -------------------------------------------------------------------------------------------------
	local right = new("Frame", { Name = "Pages", BackgroundTransparency = 1, Size = u2(1, -488, 1, 0), Position = u2(0, 488, 0, 0), Parent = w.body })
	local pages = {}
	local tabs = { body = right }
	Menus.Tabs(tabs, { "Stats", "Jewels", "Sets" }, { C.cyan, C.cyan, C.cyan }, function(i)
		w.tab = i
		for k, p in ipairs(pages) do
			p.Visible = k == i
		end
		if i ~= 2 then
			place, info = nil, nil
		end
		if State.data and w.refresh then
			w.refresh(State.data)
		end
	end, 136)
	w.pick = tabs.pick
	-- 1: every number
	local first = new("Frame", { BackgroundTransparency = 1, Size = u2(1, 0, 1, -52), Position = u2(0, 0, 0, 52), Parent = right })
	pages[1] = first
	local p1 = Menus.Scroll(first, u2(1, 0, 1, -58))
	K.list(p1, nil, 3)
	local rows = {}
	for i, s in ipairs(STATS) do
		if #s == 1 then
			local h = K.label(p1, s[1]:upper(), 14, UDim2.new(), u2(1, 0, 0, i == 1 and 22 or 32), C.soft, LEFT, 0)
			h.LayoutOrder, h.TextYAlignment = i, Enum.TextYAlignment.Bottom
		else
			local f = new("Frame", { BackgroundColor3 = C.deep, BackgroundTransparency = 0.2, Size = u2(1, 0, 0, 34), LayoutOrder = i, Parent = p1 })
			K.corner(f, 12)
			local ic = K.icon(f, s[1], UDim2.fromOffset(20, 20), u2(0, 11, 0.5, 0), Vector2.new(0, 0.5))
			K.label(f, s[2], 17, u2(0, 42, 0, 0), u2(0.6, -42, 1, 0), C.ivory, LEFT, 0, K.Body)
			rows[#rows + 1] = { f = f, ic = ic, v = K.label(f, "", 19, u2(0.5, 0, 0, 0), u2(0.5, -14, 1, 0), C.ivory, RIGHT, 0), read = s[3] }
		end
	end
	local train = K.button({ Parent = first, Size = u2(0.5, -5, 0, 48), Position = u2(0, 0, 1, -50), Color = C.gold, Text = "Train yourself", TextSize = 19, OnClick = function()
		Menus.Open("Awaken")
		Menus.current.pick(2)
	end })
	local wake = K.button({ Parent = first, Size = u2(0.5, -5, 0, 48), Position = u2(0.5, 5, 1, -50), Color = C.gold, Text = "Awaken guardian", TextSize = 19, OnClick = function()
		Menus.Open("Awaken", State.data.guardian)
	end })
	-- 2: the bag, and the one looked at
	local p2 = new("Frame", { BackgroundTransparency = 1, Size = u2(1, 0, 1, -52), Position = u2(0, 0, 0, 52), Visible = false, Parent = right })
	pages[2] = p2
	local side = new("Frame", { Name = "Look", Size = u2(1, 0, 0, 214), Parent = p2 })
	local look = K.paper(side, nil, C.grey)
	local spot = K.blot(side, 1, 92, u2(0, 52, 0, 50), C.grey)
	local em = K.icon(side, "Gifts", UDim2.fromOffset(64, 64), u2(0, 20, 0, 18))
	local name = K.label(side, "", 23, u2(0, 100, 0, 12), u2(1, -112, 0, 28), C.ivory, LEFT, 0)
	name.TextWrapped = false
	local rar = K.label(side, "", 16, u2(0, 100, 0, 40), u2(1, -112, 0, 20), nil, LEFT, 0, K.Body)
	rar.TextWrapped = false
	local main = K.label(side, "", 21, u2(0, 100, 0, 62), u2(1, -112, 0, 26), C.gold, LEFT, 0)
	local lines = K.label(side, "", 16, u2(0, 20, 0, 94), u2(1, -36, 0, 62), C.ivory, LEFT, 0, K.Body)
	lines.TextYAlignment = Enum.TextYAlignment.Top
	local cmp = K.label(side, "", 15, u2(1, -186, 0, 66), UDim2.fromOffset(172, 20), nil, RIGHT, 0, K.Body)
	local wear = K.button({ Parent = side, Size = u2(0.36, -14, 0, 42), Position = u2(0, 12, 1, -52), Color = C.green, Text = "", TextSize = 19 })
	local lvl = K.button({ Parent = side, Size = u2(0.36, -8, 0, 42), Position = u2(0.36, 6, 1, -52), Color = C.gold, Text = "", TextSize = 17 })
	local sell = K.button({ Parent = side, Size = u2(0.28, -14, 0, 42), Position = u2(0.72, 4, 1, -52), Color = C.red, Text = "", TextSize = 17 })
	local bagL = K.label(p2, "", 16, u2(0, 2, 0, 222), UDim2.fromOffset(170, 38), C.soft, LEFT, 0, K.Body)
	local best = K.button({ Parent = p2, Size = UDim2.fromOffset(118, 38), Position = u2(1, -266, 0, 222), Color = C.cyan, Text = "Wear best", TextSize = 17, OnClick = function()
		State.Request("WearBest")
	end })
	local up = 2 -- Common and Uncommon
	local crush = K.button({ Parent = p2, Size = UDim2.fromOffset(140, 38), Position = u2(1, -140, 0, 222), Color = C.red, Text = "", TextSize = 16, OnClick = function()
		State.Request("SalvageAll", up)
	end })
	local grid = Menus.Scroll(p2, u2(1, 0, 1, -268), u2(0, 0, 0, 268))
	new("UIGridLayout", { CellSize = UDim2.fromOffset(62, 62), CellPadding = UDim2.fromOffset(7, 7), SortOrder = Enum.SortOrder.LayoutOrder, Parent = grid })
	local empty = K.label(p2, "", 18, u2(0, 20, 0, 296), u2(1, -40, 0, 70), C.soft, nil, 0, K.Body)
	local cells = {}
	-- 3: the pair and the sets
	local p3 = Menus.Scroll(right, u2(1, 0, 1, -52), u2(0, 0, 0, 52))
	p3.Visible = false
	K.list(p3, nil, 7)
	pages[3] = p3
	local function block(order, icon, h)
		local f = new("Frame", { Size = u2(1, 0, 0, h), LayoutOrder = order, Parent = p3 })
		local c = { f = f, card = K.paper(f, nil, C.grey), ic = K.icon(f, icon, UDim2.fromOffset(30, 30), u2(0, 14, 0, 12)) }
		c.t = K.label(f, "", 19, u2(0, 58, 0, 7), u2(1, -130, 0, 24), C.ivory, LEFT, 0)
		c.n = K.label(f, "", 17, u2(1, -78, 0, 7), UDim2.fromOffset(64, 24), C.gold, RIGHT, 0)
		c.l = K.label(f, "", 16, u2(0, 58, 0, 31), u2(1, -72, 1, -36), C.soft, LEFT, 0, K.Body)
		c.l.TextYAlignment, c.l.RichText = Enum.TextYAlignment.Top, true
		return c
	end
	local bond = block(0, "Bond", 84)
	local setRows = {}
	for i, s in ipairs(Talismans.Sets) do
		local c = block(i, "ring_" .. s.id, 96)
		c.t.Text = s.name
		setRows[i] = c
	end

	K.press(wear.frame, function()
		if info then
			Menus.Open("Forge", info)
		elseif picked then
			State.Request("Wear", picked)
		end
	end)
	K.press(lvl.frame, function()
		if picked then
			State.Request("TalismanUp", picked)
		end
	end)
	K.press(sell.frame, function()
		local item = State.data.talismans[picked]
		-- nothing good is broken by one stray tap
		if item and (item.r >= 4 or (item.l or 0) > 0) and asked ~= picked then
			asked = picked
			sell.set("SURE?", C.red)
			return
		end
		asked = nil
		State.Request("Salvage", picked)
	end)
	local function worn(d, item)
		return d.worn["s" .. item.s]
	end
	-- a forged piece: { name, colour, rank word, lines }
	local function forged(d, slot)
		local def = d.gear and Forge.Def(d, d.gear[slot])
		if not def then
			return nil
		end
		local q = Forge.Quality(d, d.gear[slot])
		local rank = Forge.Rank(q)
		local level = def.made and (def.made.l or 0) or d.gear.own[d.gear[slot]] or 0
		local out = {}
		for _, x in ipairs(Forge.Lines(def, Forge.Realm(d), level, q)) do
			table.insert(out, Talismans.Text(x[1], x[2]))
		end
		return { name = def.name .. (level > 0 and "  +" .. level or ""), rank = rank[2], color = def.c or rank[3] or C.gold, kind = def.kind, lines = out }
	end
	local function show(d)
		local item = picked and d.talismans[picked]
		lvl.frame.Visible, sell.frame.Visible = item ~= nil and item ~= false, item ~= nil and item ~= false
		wear.frame.Visible = info ~= nil or lvl.frame.Visible
		cmp.Text = ""
		if info then
			local f = forged(d, info)
			look.Color, spot.ImageColor3 = f and f.color or C.grey, f and f.color or C.grey
			K.setIcon(em, f and f.kind or info == "weapon" and "Weapon" or "Crown")
			em.ImageTransparency = f and 0 or 0.5
			name.Text = f and f.name or info == "weapon" and "No weapon yet" or "No crown yet"
			rar.Text, rar.TextColor3 = f and f.rank .. " work" or "Forged by hand", f and f.color or C.soft
			main.Text = f and f.lines[1] or ""
			lines.Text = f and table.concat(f.lines, "\n", 2) or "Bring ore from the islands to the Forging Place and make one of your own."
			wear.set("Forging Place", C.green)
			return
		end
		if not item then
			look.Color, spot.ImageColor3 = C.grey, C.grey
			K.setIcon(em, place and Talismans.Slots[place].icon or "Gifts")
			em.ImageTransparency = 0.5
			name.Text, rar.Text, main.Text = place and "No " .. Talismans.Slots[place].name:lower() .. " yet" or "Nothing picked", "", ""
			lines.Text = place and "Bosses, elites and treasure spirits drop jewels." or "Tap a jewel to look at it."
			return
		end
		local s, r = Talismans.Slots[item.s], rarity(item)
		local on = worn(d, item) == picked
		look.Color, spot.ImageColor3 = r.color, r.color
		K.setIcon(em, Talismans.Picture(item))
		em.ImageTransparency = 0
		name.Text = Talismans.Name(item) .. ((item.l or 0) > 0 and "  +" .. item.l or "")
		rar.Text, rar.TextColor3 = Talismans.Order[item.r] .. "   Power " .. item.p .. "   " .. Talismans.Sets[Talismans.Set(item)].name, r.color
		local key, value = Talismans.Main(item)
		main.Text = Talismans.Text(key, value)
		local t = {}
		for _, a in ipairs(item.a) do
			table.insert(t, (Talismans.Text(a[1], Talismans.Value(item, a[1], a[2])):gsub(" ", "\u{A0}"))) -- a line breaks between bonuses, not inside one
		end
		local u = item.u and Talismans.SoulById[item.u]
		lines.Text = table.concat(t, "     ") .. (u and "\n" .. u.name .. ": " .. u.text or "")
		local other = worn(d, item) and d.talismans[worn(d, item)]
		if on then
			cmp.Text, cmp.TextColor3 = "Worn", C.cyan
		elseif other then
			local diff = Talismans.Score(item) / Talismans.Score(other) - 1
			cmp.Text = string.format(diff >= 0 and "%d%% better" or "%d%% weaker", math.abs(diff) * 100)
			cmp.TextColor3 = diff >= 0 and C.green or C.red
		end
		wear.set(on and "Take off" or "Wear", on and C.cyan or C.green)
		local full = (item.l or 0) >= Talismans.MaxLevel
		local cost = Talismans.UpgradeCost(item)
		lvl.set(full and "Max level" or "+1   " .. Format.num(cost) .. " Dust", not full and d.dust >= cost and C.gold or C.grey)
		if asked ~= picked then
			sell.set("Break +" .. (Talismans.Salvage[item.r] + math.floor((item.l or 0) * 2 * Talismans.Strength[item.r])), on and C.grey or C.red)
		end
	end
	-- (Coach) the next thing to tap: to wear what is picked, to put on the best, to make it stronger
	function w.next(what)
		if w.tab ~= 2 then
			return right:FindFirstChild("Jewels", true)
		end
		local d = State.data
		local item = picked and d.talismans[picked]
		if what == "level" and not (item and worn(d, item) == picked) then
			-- first the place of the rarest one that is worn
			local to, r = nil, 0
			for _, x in ipairs(slots) do
				local on = d.talismans[d.worn["s" .. x.at[1]] or ""]
				if on and on.r > r then
					to, r = x.b, on.r
				end
			end
			return to
		end
		return what == "better" and best.frame or what == "level" and lvl.frame or wear.frame
	end
	function w.refresh(d)
		local list, top = {}, {}
		for key, item in pairs(d.talismans) do
			local x = { key = key, item = item, score = Talismans.Score(item), on = worn(d, item) == key }
			if type(place) ~= "number" or item.s == place then
				table.insert(list, x)
			end
			top[item.s] = math.max(top[item.s] or 0, x.score)
		end
		table.sort(list, function(a, b)
			if a.on ~= b.on then
				return a.on
			elseif a.item.r ~= b.item.r then
				return a.item.r > b.item.r
			elseif a.score ~= b.score then
				return a.score > b.score
			end
			return a.key < b.key
		end)
		if picked and not d.talismans[picked] then
			picked = nil
		end
		if not info then
			picked = picked or (list[1] and list[1].key)
		end
		-- the figure
		local stage = Formulas.form(d, d.guardian)
		if w.figure ~= d.guardian .. stage then
			w.figure = d.guardian .. stage
			local def = Config.Form(d.guardian, stage)
			local base = Config.Guardians[Config.GuardianIndex[d.guardian]]
			shadow.set(Assets.Guardians:FindFirstChild(base.looks and base.looks[#base.looks].look or base.id))
			shadow.frame.ImageColor3 = rgb(150, 156, 180):Lerp(def.c1, 0.25)
			floor.ImageColor3 = def.c1:Lerp(WHITE, 0.2)
			rays.ImageColor3 = def.c1:Lerp(WHITE, 0.4)
		end
		who.Text = "Level " .. d.level .. "   " .. Config.Form(d.guardian, stage).name
		local titled
		for _, t in ipairs(Config.Titles) do
			if t.id == me:GetAttribute("Title") then
				titled = t
			end
		end
		called.Text = titled and "\u{201C}" .. titled.name .. "\u{201D}" or "No title"
		Shine.Set(called, titled)
		if not titled then
			called.TextColor3 = C.soft
		end
		for _, s in ipairs(slots) do
			local at = s.at[1]
			local color, text, icon, better, step = nil, s.at[2], s.at[3], false, nil
			if type(at) == "number" then
				local item = d.talismans[d.worn["s" .. at] or ""]
				if item then
					color, icon, step = rarity(item).color, Talismans.Picture(item), rarity(item).order
					text = "+" .. (item.l or 0)
				end
				better = (top[at] or 0) > (item and Talismans.Score(item) or 0) + 0.01
			else
				local f = forged(d, at)
				if f then
					color, text, icon = f.color, f.rank, f.kind or icon
				end
			end
			s.card.set({ color = color or C.grey, rank = step }).pick(w.tab == 2 and place == at)
			K.setIcon(s.ic, icon)
			s.ic.ImageTransparency = color and 0 or 0.55
			s.l.Text, s.l.TextColor3 = text, color and color:Lerp(WHITE, 0.35) or C.soft
			s.dot.Visible = better
		end
		local stats = Talismans.Stats(d)
		local bonds = Forge.Chemistry[stats.pair]
		pair.Text, pair.TextColor3 = bonds and bonds.name or "No weapon bond", bonds and C.cyan or C.soft
		local n = Talismans.Worn(d)
		local on = {}
		for k, c in pairs(n) do
			if c >= 2 then
				table.insert(on, Talismans.Sets[k].name .. " " .. (c >= 6 and 6 or c >= 4 and 4 or 2))
			end
		end
		sets.Text = #on > 0 and table.concat(on, ", ") or "No set yet"
		might.Text = Format.num(Formulas.might(d))
		if w.tab == 1 then
			for _, r in ipairs(rows) do
				local gain, text = r.read(d, stats)
				local some = gain > 0
				r.v.Text, r.v.TextColor3 = text, some and C.gold or C.soft
				r.ic.ImageTransparency = some and 0 or 0.45
			end
		elseif w.tab == 3 then
			bond.t.Text = bonds and bonds.name or "Weapon and guardian"
			bond.l.Text = bonds and bonds.text or "Carry the same kind of weapon as your guardian, and you strike together."
			bond.card.Color = bonds and C.cyan or C.grey
			for i, c in ipairs(setRows) do
				local set, have = Talismans.Sets[i], n[i] or 0
				c.n.Text = have .. " / 6"
				c.card.Color = have >= 2 and set.c or C.grey
				c.f.LayoutOrder = 10 - have * 10 + i
				local t = {}
				for _, x in ipairs({ { 2, set.two }, { 4, set.four }, { 6, set.six } }) do
					local text = x[1] .. ":  " .. Talismans.Text(x[2][1], x[2][2])
					table.insert(t, have >= x[1] and '<font color="#F4F0E6">' .. text .. "</font>" or text)
				end
				c.l.Text = table.concat(t, "\n")
			end
		else
			local total, weak = 0, 0
			for key, item in pairs(d.talismans) do
				total += 1
				if item.r <= up and (item.l or 0) == 0 and worn(d, item) ~= key then
					weak += 1
				end
			end
			empty.Visible = #list == 0
			empty.Text = "Nothing here yet.\nBosses, elites and treasure spirits drop jewels."
			bagL.Text = "Bag  " .. total .. " / " .. Talismans.Bag .. "\nDust  " .. Format.num(d.dust)
			crush.set("Break " .. weak .. " weak", weak > 0 and C.red or C.grey)
			best.set("Wear best", total > 0 and C.cyan or C.grey)
			for i, x in ipairs(list) do
				local c = cells[i]
				if not c then
					local b = new("TextButton", { Text = "", AutoButtonColor = false, LayoutOrder = i, Parent = grid })
					c = { b = b, card = K.thing(b, "Gifts") }
					c.card.name.Visible = false
					c.ic, c.l = c.card.ic, c.card.n
					c.ic.Size, c.ic.Position = UDim2.fromScale(0.74, 0.74), UDim2.fromScale(0.5, 0.5)
					c.on = new("Frame", { BackgroundColor3 = C.cyan, Size = UDim2.fromOffset(8, 8), Position = UDim2.fromOffset(6, 6), Parent = b })
					K.corner(c.on, 4)
					c.star = K.icon(b, "Star", UDim2.fromOffset(14, 14), u2(1, -18, 0, 4))
					K.press(b, function()
						picked, asked, info = c.key, nil, nil
						w.refresh(State.data)
					end)
					cells[i] = c
				end
				local r = rarity(x.item)
				c.key = x.key
				c.b.Visible = true
				c.card.set({ color = r.color, rank = r.order }).pick(x.key == picked)
				K.setIcon(c.ic, Talismans.Picture(x.item))
				c.l.Text = (x.item.l or 0) > 0 and "+" .. x.item.l or tostring(x.item.p)
				c.on.Visible = x.on
				c.star.Visible = x.item.u ~= nil
			end
			for i = #list + 1, #cells do
				cells[i].b.Visible = false
			end
			show(d)
		end
	end
	w.pick(1)
	State.On("Fx:TalismanUp", function(_, level)
		Sound.Play("awakenUp", 0.9 + level * 0.06, 0.5)
		if w.frame.Visible then
			local sc = em:FindFirstChildOfClass("UIScale") or new("UIScale", { Parent = em })
			sc.Scale = 1.3
			K.tween(sc, 0.4, { Scale = 1 }, Enum.EasingStyle.Quint)
		end
	end)
	local turn = 0
	RunService.RenderStepped:Connect(function(dt)
		if w.frame.Visible then
			turn += dt
			rays.Rotation = turn * 8
			if of ~= me.Character then
				of = me.Character
				mirror = of and Portrait.Mirror(world, of)
			end
			if mirror then
				mirror(0.28 + math.sin(turn * 0.5) * 0.22)
			end
		end
	end)
end

function Menus4.Start()
	buildStatus()
end

return Menus4
