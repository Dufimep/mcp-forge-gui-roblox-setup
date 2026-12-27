-- StarterPlayer.StarterPlayerScripts.Client.Menus2 (ModuleScript)
-- Summons, Scrolls, Fuser, Quests, Daily, Gifts, Codes, Settings, Welcome Back and the
-- full-screen reveals (guardian unlock, hatch, gift reel).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Config = require(ReplicatedStorage.Shared.Config)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Format = require(ReplicatedStorage.Shared.Format)
local State = require(script.Parent.State)
local Sound = require(script.Parent.Sound)
local K = require(script.Parent.UIKit)
local Fx = require(script.Parent.Fx)
local Menus = require(script.Parent.Menus)
local Live = require(ReplicatedStorage.Shared.Live)
local Month = require(ReplicatedStorage.Shared.Month)
local Forge = require(ReplicatedStorage.Shared.Forge)
local Potions = require(ReplicatedStorage.Shared.Potions)
local Gear = require(script.Parent.Gear)
local CharAnim = require(script.Parent.CharAnim)
local C, new = K.C, K.new
local rgb = Color3.fromRGB
local Assets = ReplicatedStorage:WaitForChild("Assets")
local me = Players.LocalPlayer

local Menus2 = {}

local function u2(a, b, c, d)
	return UDim2.new(a, b, c, d)
end
local Scroll, Row = Menus.Scroll, Menus.Row
local GOLD_TINT = rgb(255, 206, 70)

local function tintGold(api, gilded)
	if gilded then
		api.tint(GOLD_TINT, 0.55)
	end
end

-- Summons ---------------------------------------------------------------------------------------------
local function buildFollowers()
	local w = Menus.Window("Summons", "Summons", "Summons", rgb(60, 176, 214), UDim2.fromOffset(860, 560))
	local counts = K.label(w.head, "", 19, u2(0, 250, 0, 0), u2(1, -330, 1, 0), C.ivory, Enum.TextXAlignment.Right, 2)
	local grid = Scroll(w.body, u2(0.66, 0, 1, -58))
	new("UIGridLayout", { CellSize = UDim2.fromOffset(98, 116), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder, Parent = grid })
	local empty = K.label(w.body, "No summons yet.\nOpen a scroll at the Summoning Gate!", 24, u2(0, 0, 0.3, 0), u2(0.66, 0, 0, 80), C.soft, nil, 2)
	local side = new("Frame", { BackgroundColor3 = C.deep, Size = u2(0.34, -14, 1, -4), Position = u2(0.66, 14, 0, 2), Parent = w.body })
	K.corner(side, 18)
	local ss = K.stroke(side, C.cyan, 3)
	local vp = K.viewport(side, nil, u2(1, -20, 0, 200), u2(0, 10, 0, 6))
	local name = K.label(side, "", 25, u2(0, 6, 0, 206), u2(1, -12, 0, 32), nil, nil, 3)
	local rar = K.label(side, "", 18, u2(0, 6, 0, 238), u2(1, -12, 0, 22), nil, nil, 2)
	local mult = K.label(side, "", 22, u2(0, 6, 0, 262), u2(1, -12, 0, 28), C.gold, nil, 2.5)
	local eq = K.button({ Parent = side, Size = u2(1, -32, 0, 52), Position = u2(0, 16, 1, -120), Color = C.green, Text = "" })
	local del = K.button({ Parent = side, Size = u2(1, -32, 0, 46), Position = u2(0, 16, 1, -60), Color = C.red, Text = "Release", TextSize = 21 })
	local row = new("Frame", { BackgroundTransparency = 1, Size = u2(0.66, 0, 0, 50), Position = u2(0, 0, 1, -50), Parent = w.body })
	K.list(row, Enum.FillDirection.Horizontal, 10, Enum.HorizontalAlignment.Left)
	K.button({ Parent = row, Size = UDim2.fromOffset(160, 48), Color = C.blue, Text = "Equip Best", TextSize = 20, OnClick = function()
		State.Request("EquipBest")
	end })
	K.button({ Parent = row, Size = UDim2.fromOffset(160, 48), Color = C.grey, Text = "Unequip All", TextSize = 20, OnClick = function()
		State.Request("UnequipAll")
	end })
	local confirm = 0
	local relAll
	relAll = K.button({ Parent = row, Size = UDim2.fromOffset(186, 48), Color = C.red, Text = "Release Unused", TextSize = 18, OnClick = function()
		if os.clock() - confirm < 3 then
			confirm = 0
			relAll.set("Release Unused", C.red)
			State.Request("DeleteUnequipped")
		else
			confirm = os.clock()
			relAll.set("Tap to confirm", C.orange)
			task.delay(3, function()
				relAll.set("Release Unused", C.red)
			end)
		end
	end })
	local picked
	local cards = {}
	K.press(eq.frame, function()
		if picked then
			State.Request("EquipSummon", picked)
		end
	end)
	K.press(del.frame, function()
		if picked then
			State.Request("DeleteSummon", picked)
		end
	end)
	function w.refresh(d)
		local keys = {}
		for key in pairs(d.summons) do
			table.insert(keys, key)
		end
		table.sort(keys, function(a, b)
			local ea, eb = table.find(d.equipped, a) ~= nil, table.find(d.equipped, b) ~= nil
			if ea ~= eb then
				return ea
			end
			local va, vb = Formulas.summonValue(d.summons[a], d), Formulas.summonValue(d.summons[b], d)
			if va ~= vb then
				return va > vb
			end
			return a < b
		end)
		counts.Text = "Equipped " .. #d.equipped .. "/" .. Formulas.summonSlots(d) .. "    Space " .. #keys .. "/" .. Config.SummonSpace
		empty.Visible = #keys == 0
		if not picked or not d.summons[picked] then
			picked = keys[1]
		end
		for key, c in pairs(cards) do
			if not d.summons[key] then
				c.b:Destroy()
				cards[key] = nil
			end
		end
		for i, key in ipairs(keys) do
			local summon = d.summons[key]
			local def = Config.Summons[summon.id]
			local r = Config.Rarities[def.rarity]
			local c = cards[key]
			if not c then
				local b = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundColor3 = r.dark, Parent = grid })
				K.corner(b, 14)
				local st = K.stroke(b, summon.gilded and C.gold or r.color, 3)
				local v = K.viewport(b, Assets.Summons:FindFirstChild(summon.id), UDim2.fromOffset(90, 82), u2(0.5, 0, 0, 2), Vector2.new(0.5, 0))
				tintGold(v, summon.gilded)
				local value = K.label(b, "", 18, u2(0, 4, 1, -30), u2(1, -8, 0, 24), C.gold, nil, 2)
				local on = new("Frame", { BackgroundColor3 = C.green, Size = UDim2.fromOffset(20, 20), Position = u2(1, -24, 0, 4), Parent = b })
				K.corner(on, 10)
				K.stroke(on, C.ink, 2)
				K.press(b, function()
					picked = key
					w.refresh(State.data)
				end)
				c = { b = b, on = on, st = st, value = value, color = summon.gilded and C.gold or r.color }
				cards[key] = c
			end
			c.b.LayoutOrder = i
			c.value.Text = "x" .. Format.num(Formulas.summonValue(summon, d))
			c.on.Visible = table.find(d.equipped, key) ~= nil
			c.st.Color = key == picked and Color3.new(1, 1, 1) or c.color
		end
		side.Visible = picked ~= nil
		if picked then
			local summon = d.summons[picked]
			local def = Config.Summons[summon.id]
			local r = Config.Rarities[def.rarity]
			if w.shown ~= picked then
				w.shown = picked
				vp.set(Assets.Summons:FindFirstChild(summon.id))
				tintGold(vp, summon.gilded)
			end
			name.Text = (summon.gilded and "Gilded " or "") .. def.name
			rar.Text = def.rarity
			rar.TextColor3 = r.color
			ss.Color = summon.gilded and C.gold or r.color
			mult.Text = "x" .. Format.num(Formulas.summonValue(summon, d)) .. " Chi"
			local on = table.find(d.equipped, picked)
			eq.set(on and "UNEQUIP" or "EQUIP", on and C.red or C.green)
		end
	end
	local angle = 0
	RunService.RenderStepped:Connect(function(dt)
		if w.frame.Visible then
			angle += dt * 0.8
			vp.spin(angle)
		end
	end)
end

-- Scroll --------------------------------------------------------------------------------------------------
local function buildScroll()
	local w = Menus.Window("Scroll", "Scroll", "Scroll_bamboo", rgb(90, 190, 120), UDim2.fromOffset(640, 470))
	local row = new("Frame", { BackgroundTransparency = 1, Size = u2(1, 0, 0, 220), Position = u2(0, 0, 0, 8), Parent = w.body })
	K.list(row, Enum.FillDirection.Horizontal, 10)
	local cells = {}
	for i = 1, 5 do
		local b = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundColor3 = C.row, Size = UDim2.fromOffset(112, 212), LayoutOrder = i, Parent = row })
		K.corner(b, 16)
		local st = K.stroke(b, C.ink, 3)
		local v = K.viewport(b, nil, UDim2.fromOffset(104, 96), u2(0.5, 0, 0, 4), Vector2.new(0.5, 0))
		local n = K.label(b, "", 15, u2(0, 4, 0, 100), u2(1, -8, 0, 36), nil, nil, 2)
		local m = K.label(b, "", 17, u2(0, 4, 0, 136), u2(1, -8, 0, 22), C.gold, nil, 2)
		local p = K.label(b, "", 18, u2(0, 4, 0, 158), u2(1, -8, 0, 22), nil, nil, 2)
		local x = K.label(b, "", 13, u2(0, 4, 0, 184), u2(1, -8, 0, 20), C.red, nil, 1.5)
		cells[i] = { b = b, st = st, v = v, n = n, m = m, p = p, x = x }
		K.press(b, function()
			State.Request("AutoDelete", Config.ScrollById[w.scroll].summons[i][1])
		end)
	end
	K.label(w.body, "Tap a summon to auto-release it", 16, u2(0, 0, 0, 236), u2(1, 0, 0, 22), C.soft, nil, 1.5)
	local one = K.button({ Parent = w.body, Size = UDim2.fromOffset(250, 68), Position = u2(0.5, -262, 0, 280), Color = C.green, Text = "", OnClick = function()
		State.Request("Hatch", w.scroll, 1)
	end })
	local three = K.button({ Parent = w.body, Size = UDim2.fromOffset(250, 68), Position = u2(0.5, 12, 0, 280), Color = C.blue, Text = "", OnClick = function()
		State.Request("Hatch", w.scroll, 3)
	end })
	function w.refresh(d)
		if w.arg then
			w.scroll = w.arg
			w.arg = nil
		end
		w.scroll = w.scroll or "bamboo"
		local scroll = Config.ScrollById[w.scroll]
		w.title.Text = scroll.name
		w.icon.Image = K.Icons["Scroll_" .. scroll.id]
		w.head.BackgroundColor3 = scroll.c
		for i, e in ipairs(scroll.summons) do
			local c = cells[i]
			local def = Config.Summons[e[1]]
			local r = Config.Rarities[def.rarity]
			if c.id ~= e[1] then
				c.id = e[1]
				c.v.set(Assets.Summons:FindFirstChild(e[1]))
			end
			c.b.BackgroundColor3 = r.dark
			c.st.Color = r.color
			c.n.Text = def.name
			c.m.Text = "x" .. def.mult
			c.p.Text = e[2] .. "%"
			c.p.TextColor3 = r.color
			c.x.Text = d.autoDelete[e[1]] and "AUTO RELEASE" or ""
			c.v.frame.ImageTransparency = d.autoDelete[e[1]] and 0.6 or 0
		end
		local shut = scroll.needBest and d.bestStage < scroll.needBest
		one.set(shut and "Clear island " .. scroll.needBest or "Open 1   " .. Format.num(scroll.cost), not shut and d.coins >= scroll.cost and C.green or C.grey)
		three.set(shut and "Clear island " .. scroll.needBest or "Open 3   " .. Format.num(scroll.cost * 3), not shut and d.coins >= scroll.cost * 3 and C.blue or C.grey)
	end
end

-- Fuser ---------------------------------------------------------------------------------------------------
local function buildFuse()
	local w = Menus.Window("Fuse", "Spirit Fuser", "Summons", rgb(222, 170, 48), UDim2.fromOffset(600, 520))
	local s = Scroll(w.body, UDim2.fromScale(1, 1))
	K.list(s, nil, 10)
	local empty = K.label(w.body, "Bring 3 of the same summon\nto fuse a Gilded one (x2)", 24, u2(0, 0, 0.35, 0), u2(1, 0, 0, 80), C.soft, nil, 2)
	local rows = {}
	function w.refresh(d)
		local counts = {}
		for _, summon in pairs(d.summons) do
			if not summon.gilded then
				counts[summon.id] = (counts[summon.id] or 0) + 1
			end
		end
		local any = false
		for id, def in pairs(Config.Summons) do
			local n = counts[id] or 0
			local r = rows[id]
			if n > 0 and not r then
				r = Row(s, 0, "", Config.Rarities[def.rarity].dark)
				K.viewport(r.frame, Assets.Summons:FindFirstChild(id), UDim2.fromOffset(66, 66), u2(0, 6, 0.5, 0), Vector2.new(0, 0.5))
				K.press(r.btn.frame, function()
					State.Request("Fuse", id)
				end)
				rows[id] = r
			end
			if r then
				r.frame.Visible = n > 0
				r.frame.LayoutOrder = math.floor(-n * 100 - def.mult)
				r.title.Text = def.name .. "   " .. n .. "/" .. Config.FuseCount
				local value = Formulas.summonDefValue(d, id)
				r.sub.Text = "x" .. Format.num(value) .. "  to  x" .. Format.num(value * Config.GildedMult)
				r.btn.set("FUSE", n >= Config.FuseCount and C.gold or C.grey)
				any = any or n > 0
			end
		end
		empty.Visible = not any
	end
end

-- Quests -----------------------------------------------------------------------------------------------------
local function plainText(def, d)
	if def.relics then
		return "+" .. def.relics .. " Relics"
	elseif def.coins or def.scale then
		local best = math.max(1, d.bestStage)
		local amount = def.coins and Formulas.scaledCoins(def, d.bestStage) or math.max(25, Formulas.scaledCoins(def, best))
		return "+" .. Format.num(amount) .. " Coins"
	elseif def.potion then
		return "x2 " .. (def.potion == "chi" and "Chi " or "Coins ") .. Format.time(def.seconds)
	elseif def.scroll then
		return def.count .. "x " .. Config.ScrollById[def.scroll].name
	elseif def.summon then
		return Config.Summons[def.summon].name
	elseif def.flask then
		return def.count .. "x " .. Potions.ById[def.flask].name
	end
	return ""
end
local function sealText(n)
	return "+" .. n .. (n == 1 and " Seal" or " Seals")
end
local function rewardText(def, d)
	local text = plainText(def, d)
	local list = text ~= "" and { text } or {}
	if def.pearls then
		table.insert(list, "+" .. def.pearls .. " Moon Pearls")
	end
	if def.seals then
		table.insert(list, sealText(def.seals))
	end
	if def.flasks then
		table.insert(list, "+" .. def.flasks .. (def.flasks == 1 and " potion" or " potions"))
	end
	if def.ores then
		table.insert(list, "+" .. def.ores .. " ores")
	end
	return table.concat(list, "   ")
end
local function rewardIcon(def)
	if def.relics then
		return "Relic"
	elseif def.potion then
		return def.potion == "chi" and "PotionPower" or "PotionCoins"
	elseif def.flask then
		return "brew_" .. def.flask
	elseif def.scroll then
		return "Scroll_" .. def.scroll
	elseif def.summon then
		return "Summons"
	end
	return def.coins and "Coin" or "Pearl"
end

local function buildQuests()
	local w = Menus.Window("Quests", "Quests", "Quests", rgb(226, 92, 88), UDim2.fromOffset(660, 540))
	K.button({ Parent = w.head, Size = UDim2.fromOffset(130, 44), Position = u2(1, -74, 0.5, 0), AnchorPoint = Vector2.new(1, 0.5), Color = rgb(222, 170, 48), Text = "Titles", TextSize = 21, Icon = "Titles", OnClick = function()
		Menus.Open("Titles")
	end })
	local kind = "daily"
	local pages = {}
	Menus.Tabs(w, { "Daily", "Weekly", "Monthly" }, { C.red, C.purple, C.gold }, function(i)
		kind = ({ "daily", "weekly", "monthly" })[i]
		for k, p in pairs(pages) do
			p.Visible = k == kind
		end
		if State.data and w.refresh then
			w.refresh(State.data)
		end
	end, 126)
	local timer = K.label(w.body, "", 17, u2(0, 412, 0, 0), u2(1, -418, 0, 44), C.gold, Enum.TextXAlignment.Right, 2)
	local rows = { daily = {}, weekly = {} } -- daily: one for everything a day may ask for, five of them shown
	for k, list in pairs(Config.Quests) do
		local s = Scroll(w.body, u2(1, 0, 1, -54), u2(0, 0, 0, 54))
		K.list(s, nil, 10)
		pages[k] = s
		for i, q in ipairs(list) do
			local r = Row(s, i, q.icon)
			r.frame.Size = u2(1, 0, 0, 84)
			r.title.Text = string.format(q.text, q.goal)
			r.title.Position = u2(0, 78, 0, 4)
			r.bar = K.bar(r.frame, u2(1, -270, 0, 22), u2(0, 78, 0, 36), C.green, nil, 10)
			r.barL = K.label(r.bar.back, "", 14, u2(0, 0, 0, 0), u2(1, 0, 1, 0), nil, nil, 1.5)
			r.sub.Position = u2(0, 78, 0, 58)
			r.sub.Size = u2(1, -250, 0, 22)
			K.press(r.btn.frame, function()
				State.Request("ClaimQuest", k, q.id)
			end)
			rows[k][i] = r
		end
	end
	local function open(k)
		return function()
			State.Request("ClaimQuest", k, "all")
		end
	end
	-- the week: all of them done, a chest
	local wk = Row(pages.weekly, 0, "Chest", rgb(92, 62, 30))
	wk.title.Text = "Chest of the week"
	wk.sub.Text = string.gsub(rewardText(Config.QuestChest.weekly, State.data or { bestStage = 1 }), "Moon ", "")
	K.press(wk.btn.frame, open("weekly"))
	-- the day: every quest claimed fills a fifth of the bar and opens its next chest; a tap on any opens all that are ready
	local act = new("TextButton", { Name = "Activity", Text = "", AutoButtonColor = false, BackgroundColor3 = rgb(92, 62, 30), Size = u2(1, 0, 0, 112), LayoutOrder = 0, Parent = pages.daily })
	K.corner(act, 16)
	K.stroke(act, C.ink, 3)
	K.gradient(act, Color3.new(1, 1, 1), rgb(176, 182, 214))
	K.press(act, open("daily"))
	local actL = K.label(act, "", 19, u2(0, 12, 0, 6), u2(0, 92, 1, -12), C.gold, nil, 2)
	local actBar = K.bar(act, u2(1, -160, 0, 16), u2(0, 112, 0, 40), C.gold, nil, 8)
	local chests = {}
	for i, def in ipairs(Config.Activity) do
		local at = i / #Config.Activity
		local c = K.icon(actBar.back, "Chest", UDim2.fromOffset(i == 5 and 62 or 50, i == 5 and 62 or 50), UDim2.fromScale(at, 0.5), Vector2.new(0.5, 0.5))
		local t = K.label(actBar.back, "+" .. def.pearls .. (def.seals and "  +1 Seal" or ""), 16, u2(at, -60, 0, 38), UDim2.fromOffset(120, 22), rgb(200, 230, 255), nil, 2)
		chests[i] = { icon = c, text = t, words = t.Text }
	end
	-- the traveller, met on the road every so many islands
	local road = Row(pages.daily, 90, "Bag")
	road.title.Text = "The traveller's chest"
	road.title.Size = u2(1, -90, 0, 30)
	road.sub.Position, road.sub.Size = u2(0, 78, 0, 40), u2(1, -90, 0, 26)
	road.btn.frame.Visible = false
	-- the month: its treasure on top, its tasks below
	local mp = Scroll(w.body, u2(1, 0, 1, -54), u2(0, 0, 0, 54))
	K.list(mp, nil, 10)
	pages.monthly = mp
	local top = new("Frame", { Name = "Treasure", Size = u2(1, 0, 0, 178), LayoutOrder = 0, Parent = mp })
	K.field(top)
	local light = K.icon(top, K.Icons.Vfx.rays, UDim2.fromOffset(210, 210), u2(0, 92, 0.5, 0), Vector2.new(0.5, 0.5))
	light.ImageTransparency = 0.7
	local vp = K.viewport(top, nil, UDim2.fromOffset(164, 166), u2(0, 10, 0, 6), nil, { zoom = 1.02 })
	local L = Enum.TextXAlignment.Left
	local mName = K.label(top, "", 24, u2(0, 184, 0, 10), u2(1, -196, 0, 30), nil, L, 2.5)
	local mText = K.label(top, "", 16, u2(0, 184, 0, 40), u2(1, -196, 0, 44), C.soft, L, 0, K.Body)
	mText.TextYAlignment = Enum.TextYAlignment.Top
	local mBar = K.bar(top, u2(1, -360, 0, 24), u2(0, 184, 0, 96), C.gold, nil, 10)
	local mBarL = K.label(mBar.back, "", 14, u2(0, 0, 0, 0), u2(1, 0, 1, 0), nil, nil, 1.5)
	local mMore = K.label(top, "", 15, u2(0, 184, 0, 126), u2(1, -352, 0, 42), C.gold, L, 0, K.Body)
	mMore.TextYAlignment = Enum.TextYAlignment.Top
	local mGo = K.button({ Parent = top, Size = UDim2.fromOffset(150, 56), Position = u2(1, -12, 1, -14), AnchorPoint = Vector2.new(1, 1), Color = C.green, Text = "", TextSize = 20, OnClick = function()
		State.Request("ClaimQuest", "monthly", "open")
	end })
	RunService.RenderStepped:Connect(function(dt)
		if w.frame.Visible and mp.Visible then
			light.Rotation += dt * 8
			vp.turn = (vp.turn or 0) + dt * 0.8
			vp.spin(math.rad(62) + vp.turn)
		end
	end)
	local tasks, month = {}, nil
	local function showMonth(d)
		local n = d.month.n
		if n == 0 then
			n = Month.Now(State.Now())
		end
		local def = Month.Of(n)
		local item = Forge.ItemById[def.id]
		if month ~= n then
			month = n
			vp.set(Gear.Model(item))
			light.ImageColor3 = def.c
			mName.Text, mName.TextColor3 = def.name .. ": " .. def.item, def.c:Lerp(Color3.new(1, 1, 1), 0.3)
			mText.Text = "A " .. (def.slot == "weapon" and "weapon" or "crown") .. " that grows with you, and the title \"" .. def.title .. "\". Only in this month."
			mMore.Text = "Also " .. Month.Prize.seals .. " Spirit Seals and " .. Month.Prize.pearls .. " Moon Pearls"
			for _, r in ipairs(tasks) do
				r.frame:Destroy()
			end
			table.clear(tasks)
			for i, t in ipairs(Month.Tasks(n)) do
				local r = Row(mp, i, t.icon)
				r.frame.Name = "Month_" .. t.id
				r.title.Text = string.format(t.text, t.goal)
				r.bar = K.bar(r.frame, u2(1, -270, 0, 24), u2(0, 78, 0, 42), C.green, nil, 10)
				r.barL = K.label(r.bar.back, "", 14, u2(0, 0, 0, 0), u2(1, 0, 1, 0), nil, nil, 1.5)
				r.sub.Visible = false
				r.task = t
				K.press(r.btn.frame, function()
					State.Request("ClaimQuest", "monthly", t.id)
				end)
				tasks[i] = r
			end
		end
		local done = Month.Count(d, n)
		mBar.set(math.min(1, done / Month.Need))
		mBarL.Text = math.min(done, Month.Need) .. " / " .. Month.Need .. " tasks"
		mGo.set(d.month.open and "YOURS" or done >= Month.Need and "TAKE IT" or "Any " .. Month.Need, not d.month.open and done >= Month.Need and C.green or C.grey)
		for _, r in ipairs(tasks) do
			local unit = r.task.unit or 1
			local have = math.min(r.task.goal * unit, d.month.p[r.task.id] or 0)
			r.bar.set(have / (r.task.goal * unit))
			r.barL.Text = Format.num(math.floor(have / unit)) .. " / " .. Format.num(r.task.goal)
			local full = Month.Done(d, r.task)
			r.btn.set(d.month.got[r.task.id] and "CLAIMED" or full and "CLAIM" or "+" .. Month.Task.pearls .. " Pearls", full and not d.month.got[r.task.id] and C.green or C.grey)
		end
	end
	function w.refresh(d)
		if not w.tab then
			w.pick(1)
		end
		local now = State.Now()
		local left = kind == "daily" and 86400 - now % 86400 or 604800 - (now + 259200) % 604800
		if kind == "monthly" then
			left = Month.Left(now)
		end
		timer.Text = (kind == "monthly" and "Ends in " or "Resets in ") .. (left > 86400 and math.floor(left / 86400) .. "d " or "") .. Format.time(left % 86400)
		local today = Config.Today(math.floor(now / 86400))
		for k, list in pairs(Config.Quests) do
			local prog = k == "daily" and d.quests.daily or d.quests.weekly
			local claimed = k == "daily" and d.quests.dailyClaimed or d.quests.weeklyClaimed
			for i, q in ipairs(list) do
				local r = rows[k][i]
				if k == "daily" then
					local at = table.find(today, q)
					r.frame.Visible = at ~= nil
					r.frame.LayoutOrder = at or 0
				end
				local goal = q.goal * (q.unit or 1)
				local have = math.min(goal, prog[q.id] or 0)
				r.bar.set(have / goal)
				r.barL.Text = Format.num(math.floor(have / (q.unit or 1))) .. " / " .. q.goal
				r.sub.Text = rewardText(q, d)
				if claimed[q.id] then
					r.btn.set("CLAIMED", C.grey)
				elseif have >= goal then
					r.btn.set("CLAIM", C.green)
				else
					r.btn.set(math.floor(have / goal * 100) .. "%", C.grey)
				end
			end
		end
		local n, claimed = 0, d.quests.weeklyClaimed
		for _, q in ipairs(Config.Quests.weekly) do
			n += claimed[q.id] and 1 or 0
		end
		local all = #Config.Quests.weekly
		wk.btn.set(claimed.all and "OPENED" or n >= all and "OPEN" or n .. " / " .. all, not claimed.all and n >= all and C.green or C.grey)
		n = Config.Active(math.floor(now / 86400), d.quests.dailyClaimed)
		actBar.set(n / #chests)
		actL.Text = "Activity\n" .. n * 20 .. " / 100"
		for i, c in ipairs(chests) do
			local got = d.quests.dailyClaimed["c" .. i]
			c.icon.ImageTransparency = got and 0.65 or 0
			c.icon.ImageColor3 = (got or i <= n) and Color3.new(1, 1, 1) or rgb(120, 120, 150)
			c.text.Text = got and "DONE" or i <= n and "OPEN" or c.words
			c.text.TextColor3 = got and C.soft or i <= n and C.green or rgb(200, 230, 255)
		end
		local c = Config.Road
		road.sub.Text = "In " .. c.every - d.road.n .. " islands:  +1 potion   +" .. c.ores .. " ores   +" .. c.pearls .. " Moon Pearls"
		showMonth(d)
	end
	w.live = true
end

-- Daily ------------------------------------------------------------------------------------------------------------
-- Three things to sign in for (the week in a row, the festival, the newcomer's days), one button for all of them.
local function buildDaily()
	local w = Menus.Window("Daily", "Daily Rewards", "Daily", rgb(70, 140, 236), UDim2.fromOffset(740, 536))
	local NAMES = { "Daily", "Festival", "New player" }
	local pages = {}
	local tabs = Menus.Tabs(w, NAMES, { C.blue, C.purple, C.gold }, function(i)
		for k, p in ipairs(pages) do
			p.Visible = k == i
		end
		w.title.Text = i == 2 and w.fest and w.fest.name or "Daily Rewards"
	end, 150)
	local note = K.label(w.body, "", 17, u2(0, 490, 0, 0), u2(1, -494, 0, 44), C.gold, Enum.TextXAlignment.Right, 2)
	for i = 1, 3 do
		pages[i] = new("Frame", { Name = "Page" .. i, BackgroundTransparency = 1, Size = u2(1, 0, 0, 312), Position = u2(0, 0, 0, 52), Parent = w.body })
	end
	-- seven days on a page, the last one large
	local function week(page, list)
		local cards = {}
		for i, def in ipairs(list) do
			local last = i == 7
			local col, row = (i - 1) % 3, math.floor((i - 1) / 3)
			local f = new("Frame", { BackgroundColor3 = last and rgb(190, 110, 40) or C.row, Size = last and UDim2.fromOffset(170, 300) or UDim2.fromOffset(166, 144), Position = last and UDim2.fromOffset(534, 4) or UDim2.fromOffset(col * 176, 4 + row * 156), Parent = page })
			K.corner(f, 16)
			local st = K.stroke(f, C.ink, 3)
			K.gradient(f, Color3.new(1, 1, 1), rgb(170, 176, 210))
			K.label(f, "Day " .. i, 20, u2(0, 0, 0, 4), u2(1, 0, 0, 26), nil, nil, 2.5)
			if def.summon then
				K.viewport(f, Assets.Summons:FindFirstChild(def.summon), u2(1, -16, 0, 170), u2(0, 8, 0, 34))
			else
				K.icon(f, rewardIcon(def), last and UDim2.fromOffset(120, 120) or UDim2.fromOffset(62, 62), last and u2(0.5, 0, 0, 62) or u2(0.5, 0, 0, 30), Vector2.new(0.5, 0))
			end
			local t = K.label(f, "", 17, u2(0, 4, 1, -50), u2(1, -8, 0, 24), C.gold, nil, 2)
			local s = K.label(f, "", 16, u2(0, 4, 1, -26), u2(1, -8, 0, 22), C.green, nil, 2)
			local pearls = def.pearls and rewardIcon(def) ~= "Pearl"
			if def.seals or pearls then
				local em = K.icon(f, pearls and "Pearl" or "Seal", UDim2.fromOffset(38, 38), u2(1, -4, 0, 32), Vector2.new(1, 0))
				K.label(em, "+" .. (pearls and def.pearls or def.seals), 17, u2(0, -10, 1, -10), u2(1, 20, 0, 20), rgb(236, 230, 255), nil, 2.5)
			end
			cards[i] = { st = st, t = t, s = s, def = def }
		end
		return function(d, done, nextDay) -- done: signed so often; nextDay: the one waiting today, or nil
			for i, c in ipairs(cards) do
				local text = plainText(c.def, d)
				c.t.Text = text ~= "" and text or "+" .. c.def.pearls .. " Pearls"
				c.s.Text = i <= done and "CLAIMED" or i == nextDay and "TODAY" or ""
				c.st.Color = i == nextDay and C.gold or C.ink
			end
		end
	end
	local showWeek, showFest = week(pages[1], Config.Daily), nil
	-- the newcomer: seven days, then one of three
	local N = Config.Newcomer
	local nText = K.label(pages[3], "", 21, u2(0, 8, 0, 4), u2(1, -16, 0, 28), nil, nil, 2.5)
	local nBar = K.bar(pages[3], u2(1, -60, 0, 22), u2(0, 30, 0, 38), C.gold, nil, 10)
	local nBarL = K.label(nBar.back, "", 15, u2(0, 0, 0, 0), u2(1, 0, 1, 0), nil, nil, 1.5)
	local picks, sureOf, sureAt = {}, nil, 0
	for i, id in ipairs(N.guardians) do
		local g = Config.Guardians[Config.GuardianIndex[id]]
		local f = new("Frame", { Name = id, BackgroundColor3 = g.c2:Lerp(C.deep, 0.5), Size = UDim2.fromOffset(222, 240), Position = UDim2.fromOffset((i - 1) * 236 + 5, 70), Parent = pages[3] })
		K.corner(f, 16)
		K.stroke(f, g.c2, 3)
		K.gradient(f, Color3.new(1, 1, 1), rgb(170, 176, 210))
		K.viewport(f, Assets.Guardians:FindFirstChild(id), u2(1, -12, 0, 132), u2(0, 6, 0, 4), nil, { side = 0.35 })
		K.label(f, g.name, 20, u2(0, 4, 0, 134), u2(1, -8, 0, 26), g.c1, nil, 2.5)
		K.label(f, g.passive.text, 15, u2(0, 6, 0, 158), u2(1, -12, 0, 34), C.ivory, nil, 1.5).TextWrapped = true
		local b = K.button({ Parent = f, Size = UDim2.fromOffset(150, 40), Position = u2(0.5, 0, 1, -6), AnchorPoint = Vector2.new(0.5, 1), Color = C.green, Text = "", TextSize = 20 })
		b.frame.Name = "Choose"
		picks[i] = { b = b }
		K.press(b.frame, function()
			-- it can be done once only: a second tap says that it is meant
			if State.data.newcomer.n >= N.days and not (sureOf == i and os.clock() - sureAt < 4) then
				sureOf, sureAt = i, os.clock()
				w.refresh(State.data)
			elseif State.Request("ChooseGuardian", id) then
				Menus.Close()
			end
		end)
	end
	local go = K.button({ Parent = w.body, Size = UDim2.fromOffset(320, 60), Position = u2(0.5, 0, 1, -62), AnchorPoint = Vector2.new(0.5, 0), Color = C.green, Text = "", TextSize = 28, OnClick = function()
		State.Request("ClaimDaily")
	end })
	go.frame.Name = "Claim"
	function w.refresh(d)
		local now = State.Now()
		local today = math.floor(now / 86400)
		local fest, ends = Live.Festival(now)
		if fest and fest ~= w.fest then
			pages[2]:ClearAllChildren()
			showFest = week(pages[2], fest.gifts)
			w.fest = fest
		end
		local new = d.newcomer
		tabs[NAMES[2]].Visible, tabs[NAMES[3]].Visible = fest ~= nil, new.got == ""
		if not w.tab or w.tab == 2 and not fest or w.tab == 3 and new.got ~= "" then
			w.pick(1)
		end
		local claimed = d.daily.last == today
		local streak = (claimed or d.daily.last == today - 1) and d.daily.streak or 0
		local done = streak == 0 and 0 or ((streak - 1) % 7 + 1)
		if not claimed and done == 7 then
			done = 0
		end
		showWeek(d, done, not claimed and done + 1 or nil)
		if fest then
			local n, open = Live.Signed(d, fest, now)
			showFest(d, n, open and n + 1 or nil)
		end
		note.Text = w.tab == 2 and fest and "Any 7 days.  Ends in " .. math.ceil((ends - now) / 86400) .. "d" or ""
		nText.Text = "Sign in on any " .. N.days .. " days and choose a guardian"
		nBar.set(new.n / N.days)
		nBarL.Text = new.n .. " / " .. N.days
		for i, p in ipairs(picks) do
			local sure = sureOf == i and os.clock() - sureAt < 4
			p.b.set(new.n < N.days and "Day " .. N.days or sure and "SURE?" or "CHOOSE", new.n < N.days and C.grey or sure and C.gold or C.green)
		end
		local can = Live.CanSign(d, now)
		go.set(can and "CLAIM TODAY" or "Back in " .. Format.time(86400 - now % 86400), can and C.green or C.grey)
	end
	w.live = true
end

-- Gifts -----------------------------------------------------------------------------------------------------------
local function buildGifts()
	local w = Menus.Window("Gifts", "Free Gifts", "Gifts", rgb(222, 86, 96), UDim2.fromOffset(720, 440))
	local cols = {}
	for i, g in ipairs(Config.Gifts) do
		local f = new("Frame", { BackgroundColor3 = g.c:Lerp(C.deep, 0.4), Size = UDim2.fromOffset(216, 340), Position = UDim2.fromOffset((i - 1) * 228, 4), Parent = w.body })
		K.corner(f, 18)
		K.stroke(f, C.ink, 3)
		K.gradient(f, Color3.new(1, 1, 1), rgb(170, 170, 206))
		K.label(f, g.name, 23, u2(0, 0, 0, 6), u2(1, 0, 0, 30), nil, nil, 2.5)
		K.icon(f, "Gifts", UDim2.fromOffset(86, 86), u2(0.5, 0, 0, 38), Vector2.new(0.5, 0))
		local total = 0
		for _, r in ipairs(g.rolls) do
			total += r.w
		end
		local grid = new("Frame", { BackgroundTransparency = 1, Size = u2(1, -16, 0, 132), Position = UDim2.fromOffset(8, 130), Parent = f })
		new("UIGridLayout", { CellSize = UDim2.fromOffset(62, 62), CellPadding = UDim2.fromOffset(5, 6), HorizontalAlignment = Enum.HorizontalAlignment.Center, Parent = grid })
		for _, r in ipairs(g.rolls) do
			local cell = new("Frame", { BackgroundColor3 = C.deep, Parent = grid })
			K.corner(cell, 12)
			K.stroke(cell, C.ink, 2)
			K.icon(cell, rewardIcon(r), UDim2.fromOffset(38, 38), u2(0.5, 0, 0, 2), Vector2.new(0.5, 0))
			K.label(cell, math.floor(r.w / total * 100 + 0.5) .. "%", 14, u2(0, 0, 1, -20), u2(1, 0, 0, 18), C.gold, nil, 1.5)
		end
		local b = K.button({ Parent = f, Size = u2(1, -24, 0, 56), Position = u2(0, 12, 1, -66), Color = C.green, Text = "", OnClick = function()
			if State.Now() >= ((State.gifts or {})[i] or math.huge) then
				if State.Request("ClaimGift", i) then
					Menus.Close()
				end
			end
		end })
		cols[i] = b
	end
	function w.refresh()
		for i, b in ipairs(cols) do
			local left = ((State.gifts or {})[i] or 0) - State.Now()
			b.set(left <= 0 and "CLAIM" or Format.time(left), left <= 0 and C.green or C.grey)
		end
	end
	w.live = true
end

-- Codes --------------------------------------------------------------------------------------------------------------
local function buildCodes()
	local w = Menus.Window("Codes", "Codes", "Codes", rgb(62, 132, 236), UDim2.fromOffset(480, 300))
	local box = new("TextBox", { BackgroundColor3 = C.deep, Size = u2(1, -40, 0, 60), Position = u2(0, 20, 0, 20), Font = K.Head, TextSize = 26, TextColor3 = Color3.new(1, 1, 1), PlaceholderText = "Enter a code", PlaceholderColor3 = C.soft, Text = "", ClearTextOnFocus = true, Parent = w.body })
	box.Name = "Box"
	K.corner(box, 16)
	K.stroke(box, C.gold, 2.5)
	local b = K.button({ Parent = w.body, Size = UDim2.fromOffset(240, 60), Position = u2(0.5, 0, 0, 104), AnchorPoint = Vector2.new(0.5, 0), Color = C.green, Text = "REDEEM", TextSize = 28, OnClick = function()
		if box.Text ~= "" then
			State.Request("RedeemCode", box.Text)
			box.Text = ""
		end
	end })
	b.frame.Name = "Redeem"
end

-- Settings --------------------------------------------------------------------------------------------------------------
local function buildSettings()
	local w = Menus.Window("Settings", "Settings", "Settings", rgb(90, 108, 160), UDim2.fromOffset(540, 540))
	local s = Scroll(w.body, UDim2.fromScale(1, 1))
	K.list(s, nil, 10)
	local sliders = {}
	local function slider(order, key, text, color)
		local f = new("Frame", { BackgroundColor3 = color, Size = u2(1, 0, 0, 62), LayoutOrder = order, Parent = s })
		K.corner(f, 16)
		K.stroke(f, C.ink, 3)
		K.label(f, text, 24, u2(0, 18, 0, 0), UDim2.fromOffset(120, 62), nil, Enum.TextXAlignment.Left, 2.5)
		local track = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundColor3 = C.deep, Size = u2(1, -190, 0, 20), Position = u2(0, 160, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), Parent = f })
		K.corner(track, 10)
		K.stroke(track, C.ink, 2)
		local knob = new("Frame", { BackgroundColor3 = C.gold, Size = UDim2.fromOffset(32, 32), AnchorPoint = Vector2.new(0.5, 0.5), Position = u2(1, 0, 0.5, 0), Parent = track })
		K.corner(knob, 16)
		K.stroke(knob, C.ink, 2.5)
		local dragging, value = false, 1
		local function move(x)
			value = math.clamp((x - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1)
			knob.Position = u2(value, 0, 0.5, 0)
		end
		track.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				move(input.Position.X)
			end
		end)
		UserInputService.InputChanged:Connect(function(input)
			if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				move(input.Position.X)
			end
		end)
		UserInputService.InputEnded:Connect(function(input)
			if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
				dragging = false
				State.Request("Setting", key, value)
			end
		end)
		sliders[key] = function(v)
			if not dragging then
				knob.Position = u2(v, 0, 0.5, 0)
			end
		end
	end
	slider(1, "music", "Music", rgb(66, 110, 200))
	slider(2, "sfx", "Effects", rgb(200, 120, 50))
	if K.isTouch() then
		slider(2, "btnSize", "Buttons", rgb(70, 150, 130)) -- how big the round fighting buttons are
	end
	local toggles = {}
	local function toggle(order, key, text, get, set)
		local r = Row(s, order, "")
		r.frame.Size = u2(1, 0, 0, 62)
		r.title.Text = text
		r.title.Position = u2(0, 18, 0, 0)
		r.title.Size = u2(1, -190, 1, 0)
		r.btn.frame.Size = UDim2.fromOffset(120, 46)
		K.press(r.btn.frame, set)
		toggles[key] = function(d)
			local on = get(d)
			r.btn.set(on and "ON" or "OFF", on and C.green or C.red)
		end
	end
	for i, t in ipairs({ { "damageNumbers", "Damage numbers" }, { "showGuardian", "Show my guardian" }, { "showBeast", "Show my beast cloak" }, { "showSummons", "Show summons" }, { "showGear", "Show my forged gear" }, { "ultCam", "Ultimate camera" }, { "autoGfx", "Auto graphics (smoother)" }, { "lowVfx", "Low effects mode" } }) do
		toggle(2 + i, t[1], t[2], function(d)
			return d.settings[t[1]] ~= false
		end, function()
			State.Request("Setting", t[1], State.data.settings[t[1]] == false)
		end)
	end
	-- what this game is about, the film and the training isle once more
	local how = Row(s, 0, "")
	how.frame.Size = u2(1, 0, 0, 62)
	how.title.Text = "How to play"
	how.title.Position = u2(0, 18, 0, 0)
	how.title.Size = u2(1, -190, 1, 0)
	how.btn.frame.Size = UDim2.fromOffset(120, 46)
	how.btn.frame.Name = "Guide"
	how.btn.set("OPEN", C.blue)
	K.press(how.btn.frame, function()
		Menus.Open("Guide")
	end)
	toggle(11, "autoJoin", "Auto-join world boss", function(d)
		return d.autoJoin
	end, function()
		State.Request("AutoJoin", not State.data.autoJoin)
	end)
	toggle(12, "duelAsk", "Players may challenge me", function(d)
		return d.settings.duelAsk ~= false
	end, function()
		State.Request("Setting", "duelAsk", State.data.settings.duelAsk == false)
	end)
	toggle(13, "partyAsk", "Players may invite me to a party", function(d)
		return d.settings.partyAsk ~= false
	end, function()
		State.Request("Setting", "partyAsk", State.data.settings.partyAsk == false)
	end)
	toggle(14, "tradeAsk", "Players may offer me a trade", function(d)
		return d.settings.tradeAsk ~= false
	end, function()
		State.Request("Setting", "tradeAsk", State.data.settings.tradeAsk == false)
	end)
	-- (whoever made the voice of Forgotten Salvation asks to be named: assets/voice/README.md)
	K.label(s, "Made by Cogitans gamedev\nVoice: VOICEVOX:青山龍星", 16, u2(0, 0, 0, 0), u2(1, 0, 0, 46), C.soft, nil, 2).LayoutOrder = 99
	function w.refresh(d)
		sliders.music(d.settings.music)
		sliders.sfx(d.settings.sfx)
		if sliders.btnSize then
			sliders.btnSize(d.settings.btnSize or 0.4)
		end
		for _, f in pairs(toggles) do
			f(d)
		end
	end
end

local function buildOffline()
	local w = Menus.Window("Offline", "Welcome Back!", "Chi", rgb(62, 132, 236), UDim2.fromOffset(480, 330))
	local t = K.label(w.body, "", 20, u2(0, 0, 0, 10), u2(1, 0, 0, 30), C.soft, nil, 2)
	local a = K.label(w.body, "", 42, u2(0, 0, 0, 48), u2(1, 0, 0, 60), C.cyan, nil, 3.5)
	K.button({ Parent = w.body, Size = UDim2.fromOffset(260, 64), Position = u2(0.5, 0, 0, 134), AnchorPoint = Vector2.new(0.5, 0), Color = C.green, Text = "CLAIM", TextSize = 30, OnClick = function()
		Menus.Close()
		State.Request("ClaimOffline")
	end })
	function w.refresh(d)
		t.Text = "Your guardian trained for " .. Format.time(d.offline.seconds)
		a.Text = "+" .. Format.num(d.offline.amount) .. " Chi"
	end
end

-- Reveals -----------------------------------------------------------------------------------------------------------------
local layer, queue, showing = nil, {}, false
local function nextReveal()
	if showing or #queue == 0 then
		return
	end
	showing = true
	local fn = table.remove(queue, 1)
	task.spawn(function()
		local ok, err = pcall(fn)
		if not ok then
			warn("[Reveal]", err)
		end
		layer:ClearAllChildren()
		layer.Visible = false
		showing = false
		nextReveal()
	end)
end
local function enqueue(fn)
	table.insert(queue, fn)
	nextReveal()
end

local function waitClick(maxTime)
	local done = false
	local con = UserInputService.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			done = true
		end
	end)
	local t = os.clock()
	while not done and os.clock() - t < maxTime do
		task.wait()
	end
	con:Disconnect()
end

local function rays(parent, color, size, pos)
	local r = K.icon(parent, K.Icons.Vfx.burst, UDim2.fromOffset(size, size), pos, Vector2.new(0.5, 0.5))
	r.ImageColor3 = color
	local r2 = K.icon(parent, K.Icons.Vfx.burst, UDim2.fromOffset(size * 0.8, size * 0.8), pos, Vector2.new(0.5, 0.5))
	r2.ImageColor3 = Color3.new(1, 1, 1)
	r2.ImageTransparency = 0.4
	task.spawn(function()
		while r.Parent do
			local dt = task.wait()
			r.Rotation += 40 * dt
			r2.Rotation -= 60 * dt
		end
	end)
	return r
end

local function guardianReveal(id)
	local def = Config.Guardians[Config.GuardianIndex[id]]
	local r = Config.Rarities[def.rarity]
	layer.Visible = true
	layer.BackgroundTransparency = 1
	K.tween(layer, 0.25, { BackgroundTransparency = 0.25 })
	Sound.Play("unlock")
	local hrp = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
	if hrp then
		Fx.Column(hrp, def.c1, def.c2, true)
		CharAnim.Play(me.Character, "cheer", 1)
	end
	rays(layer, r.color, 720, UDim2.fromScale(0.5, 0.43))
	local vp = K.viewport(layer, Assets.Guardians:FindFirstChild(id), UDim2.fromOffset(440, 420), UDim2.fromScale(0.5, 0.43), Vector2.new(0.5, 0.5), { side = 0.3 })
	local sc = new("UIScale", { Scale = 0.1, Parent = vp.frame })
	K.tween(sc, 0.6, { Scale = 1 }, Enum.EasingStyle.Elastic)
	local head = K.label(layer, "NEW GUARDIAN UNLOCKED!", 44, u2(0.5, 0, 0.1, 0), UDim2.fromOffset(900, 60), C.gold, nil, 5)
	head.AnchorPoint = Vector2.new(0.5, 0.5)
	local nm = K.label(layer, def.name, 50, u2(0.5, 0, 0.79, 0), UDim2.fromOffset(900, 60), Color3.new(1, 1, 1), nil, 5)
	nm.AnchorPoint = Vector2.new(0.5, 0.5)
	local sub = K.label(layer, def.rarity .. "   x" .. Format.num(Formulas.guardianMult(State.data, id)) .. " Chi", 30, u2(0.5, 0, 0.865, 0), UDim2.fromOffset(900, 40), r.color, nil, 4)
	sub.AnchorPoint = Vector2.new(0.5, 0.5)
	local tip = K.label(layer, "Tap to continue", 18, u2(0.5, 0, 0.93, 0), UDim2.fromOffset(400, 24), C.soft, nil, 2)
	tip.AnchorPoint = Vector2.new(0.5, 0.5)
	local alive = true
	local a = -2.5
	local con = RunService.RenderStepped:Connect(function(dt)
		a += dt * 1.6
		vp.spin(a)
	end)
	task.wait(0.5)
	waitClick(3.2)
	con:Disconnect()
end

local function hatchReveal(scrollId, results)
	local scroll = Config.ScrollById[scrollId]
	layer.Visible = true
	layer.BackgroundTransparency = 1
	K.tween(layer, 0.2, { BackgroundTransparency = 0.25 })
	local n = #results
	local holders = {}
	Sound.Play("hatch")
	for i = 1, n do
		local x = 0.5 + (i - (n + 1) / 2) * 0.27
		local f = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(320, 420), Position = UDim2.fromScale(x, 0.47), AnchorPoint = Vector2.new(0.5, 0.5), Parent = layer })
		local vp = K.viewport(f, Assets.Scrolls:FindFirstChild(scrollId), UDim2.fromOffset(250, 270), u2(0.5, 0, 0.4, 0), Vector2.new(0.5, 0.5))
		holders[i] = { f = f, vp = vp }
	end
	-- shake, then crack
	local t0 = os.clock()
	while os.clock() - t0 < 0.95 do
		local a = (os.clock() - t0) / 0.95
		for _, h in ipairs(holders) do
			h.vp.frame.Rotation = math.sin(a * a * 60) * (4 + a * 14)
		end
		task.wait()
	end
	for i, res in ipairs(results) do
		local h = holders[i]
		local def = Config.Summons[res.id]
		local r = Config.Rarities[def.rarity]
		local ry = rays(h.f, r.color, 420, u2(0.5, 0, 0.4, 0))
		ry.ZIndex = 0
		h.vp.frame.Rotation = 0
		h.vp.set(Assets.Summons:FindFirstChild(res.id))
		h.vp.frame.ZIndex = 3
		local sc = new("UIScale", { Scale = 0.2, Parent = h.vp.frame })
		K.tween(sc, 0.5, { Scale = 1 }, Enum.EasingStyle.Back)
		K.label(h.f, def.name, 32, u2(0, -20, 0, 312), u2(1, 40, 0, 40), nil, nil, 4)
		K.label(h.f, def.rarity, 23, u2(0, 0, 0, 350), u2(1, 0, 0, 28), r.color, nil, 3)
		K.label(h.f, res.deleted and "Auto-released" or ("x" .. def.mult .. " Chi"), 23, u2(0, 0, 0, 380), u2(1, 0, 0, 28), res.deleted and C.red or C.gold, nil, 3)
	end
	local head = K.label(layer, "SUMMONED!", 44, u2(0.5, 0, 0.09, 0), UDim2.fromOffset(700, 56), C.gold, nil, 5)
	head.AnchorPoint = Vector2.new(0.5, 0.5)
	local a = 0
	local con = RunService.RenderStepped:Connect(function(dt)
		a += dt
		for _, h in ipairs(holders) do
			h.vp.spin(math.sin(a * 1.6) * 0.5)
		end
	end)
	task.wait(0.4)
	waitClick(2.4)
	con:Disconnect()
end

local function gemReveal(title, sub, icon, model, gilded)
	layer.Visible = true
	layer.BackgroundTransparency = 1
	K.tween(layer, 0.2, { BackgroundTransparency = 0.35 })
	Sound.Play("unlock", 1.1)
	rays(layer, C.gold, 560, UDim2.fromScale(0.5, 0.42))
	local im
	if model then
		local vp = K.viewport(layer, model, UDim2.fromOffset(340, 340), UDim2.fromScale(0.5, 0.42), Vector2.new(0.5, 0.5))
		tintGold(vp, gilded)
		im = vp.frame
	else
		im = K.icon(layer, icon, UDim2.fromOffset(200, 200), UDim2.fromScale(0.5, 0.42), Vector2.new(0.5, 0.5))
	end
	local sc = new("UIScale", { Scale = 0.1, Parent = im })
	K.tween(sc, 0.5, { Scale = 1 }, Enum.EasingStyle.Back)
	for _, l in ipairs({ { "UNLOCKED!", 0.12, 44, C.gold }, { title, 0.72, 46, Color3.new(1, 1, 1) }, { sub, 0.8, 26, C.cyan } }) do
		local t = K.label(layer, l[1], l[3], u2(0.5, 0, l[2], 0), UDim2.fromOffset(900, 60), l[4], nil, 4.5)
		t.AnchorPoint = Vector2.new(0.5, 0.5)
	end
	task.wait(0.3)
	waitClick(2)
end

local function reel(index, pick, text)
	local g = Config.Gifts[index]
	layer.Visible = true
	layer.BackgroundTransparency = 1
	K.tween(layer, 0.2, { BackgroundTransparency = 0.35 })
	local head = K.label(layer, "REWARD ???", 46, u2(0.5, 0, 0.3, 0), UDim2.fromOffset(700, 60), C.red, nil, 5)
	head.AnchorPoint = Vector2.new(0.5, 0.5)
	local strip = new("Frame", { BackgroundColor3 = C.ink, BackgroundTransparency = 0.1, Size = u2(1, 40, 0, 160), Position = u2(0.5, 0, 0.5, 0), AnchorPoint = Vector2.new(0.5, 0.5), ClipsDescendants = true, Parent = layer })
	local move = new("Frame", { BackgroundTransparency = 1, Size = u2(0, 0, 1, 0), Position = u2(0.5, 0, 0, 0), Parent = strip })
	local N, stop = 40, 34
	local function roll()
		local total = 0
		for _, r in ipairs(g.rolls) do
			total += r.w
		end
		local x = math.random() * total
		for _, r in ipairs(g.rolls) do
			x -= r.w
			if x <= 0 then
				return r
			end
		end
		return g.rolls[1]
	end
	for i = 1, N do
		local r = i == stop and g.rolls[pick] or roll()
		local c = new("Frame", { BackgroundColor3 = g.c:Lerp(C.deep, r.w < 12 and 0 or 0.55), Size = UDim2.fromOffset(140, 140), Position = UDim2.fromOffset((i - 1) * 152, 10), Parent = move })
		K.corner(c, 18)
		K.stroke(c, C.ink, 4)
		K.icon(c, rewardIcon(r), UDim2.fromOffset(84, 84), u2(0.5, 0, 0, 10), Vector2.new(0.5, 0))
		K.label(c, rewardText(r, State.data), 17, u2(0, 4, 1, -42), u2(1, -8, 0, 36), nil, nil, 2)
	end
	new("Frame", { BackgroundColor3 = C.gold, Size = u2(0, 5, 1, 0), Position = u2(0.5, -2, 0, 0), ZIndex = 5, Parent = strip })
	local goal = -((stop - 1) * 152 + 70 + math.random(-46, 46))
	local lastCell = 0
	local t0, T = os.clock(), 3.4
	while os.clock() - t0 < T do
		local a = (os.clock() - t0) / T
		local e = 1 - (1 - a) ^ 4
		local x = goal * e
		move.Position = u2(0.5, x, 0, 0)
		local cell = math.floor(-x / 152)
		if cell ~= lastCell then
			lastCell = cell
			Sound.Play("click", 1.3, 0.2)
		end
		task.wait()
	end
	move.Position = u2(0.5, goal, 0, 0)
	head.Text = text
	head.TextColor3 = C.gold
	Sound.Play("coin")
	State.Emit("CoinFly", 8)
	task.wait(1.1)
end

function Menus2.Start()
	buildFollowers()
	buildScroll()
	buildFuse()
	buildQuests()
	buildDaily()
	buildGifts()
	buildCodes()
	buildSettings()
	buildOffline()
	Menus2.Enqueue = enqueue
	Menus2.Layer = function()
		return layer
	end
	Menus2.Rays, Menus2.WaitClick = rays, waitClick
	local root = K.root("Reveal", 30)
	layer = new("Frame", { BackgroundColor3 = rgb(14, 10, 34), BackgroundTransparency = 0.25, Size = u2(1, 4, 1, 4), Position = UDim2.fromOffset(-2, -2), Visible = false, Active = true, Parent = root })
	State.On("Fx:GuardianUnlocked", function(id)
		enqueue(function()
			guardianReveal(id)
		end)
	end)
	State.On("Fx:Hatch", function(scrollId, results)
		enqueue(function()
			hatchReveal(scrollId, results)
		end)
	end)
	State.On("Fx:Unlocked", function(title, sub, group, id)
		local model = group and Assets:FindFirstChild(group) and Assets[group]:FindFirstChild(id)
		enqueue(function()
			gemReveal(title, sub, "Beasts", model)
		end)
	end)
	-- the treasure of the month
	State.On("Fx:MonthPrize", function(index, text)
		local m = Month.List[index]
		enqueue(function()
			gemReveal(m.item, "Title: " .. m.title .. "\n" .. text, m.slot == "weapon" and "Weapon" or "Crown", Gear.Model(Forge.ItemById[m.id]), true)
		end)
	end)
	State.On("Fx:Honor", function(id)
		local t = Config.TitleById[id]
		if t then
			enqueue(function()
				gemReveal(t.name, t.desc, "Titles", nil, true)
			end)
		end
	end)
	State.On("Fx:Fused", function(id)
		Sound.Play("awakenUp")
		enqueue(function()
			gemReveal("Gilded " .. Config.Summons[id].name, "x" .. Format.num(Formulas.summonDefValue(State.data, id) * Config.GildedMult) .. " Chi", "Summons", Assets.Summons:FindFirstChild(id), true)
		end)
	end)
	State.On("Fx:GiftReel", function(index, pick, text)
		enqueue(function()
			reel(index, pick, text)
		end)
	end)
	local offered = false
	State.On("Full", function(d)
		if not offered then
			offered = true
			if (d.offline.amount or 0) > 0 then
				task.delay(2, function()
					while State.guided do
						task.wait(0.5)
					end
					Menus.Open("Offline")
				end)
			end
		end
	end)
end

return Menus2
