-- StarterPlayer.StarterPlayerScripts.Client.Admin (ModuleScript)
-- Admin panel (K, or the shield button): try any guardian, beast, summon, technique and eye, hand out
-- currency, and jump around for testing. Only built for admins, and the server re-checks every request.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Config = require(ReplicatedStorage.Shared.Config)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Format = require(ReplicatedStorage.Shared.Format)
local Abuse = require(ReplicatedStorage.Shared.Abuse)
local State = require(script.Parent.State)
local K = require(script.Parent.UIKit)
local Menus = require(script.Parent.Menus)
local C, new = K.C, K.new
local rgb = Color3.fromRGB

local Admin = {}
local me = Players.LocalPlayer
local Assets = ReplicatedStorage:WaitForChild("Assets")
local built = false
local w
local target -- another player, or nil for yourself

local function u2(a, b, c, d)
	return UDim2.new(a, b, c, d)
end

local function send(command, value)
	return State.Request("Admin", command, value, target and target.UserId or nil)
end

-- "1500", "2.5M", "1e9"
local SUFFIX = { K = 1e3, M = 1e6, B = 1e9, T = 1e12, QA = 1e15, QI = 1e18 }
local function parse(text)
	text = string.upper((string.gsub(text, "[%s,]", "")))
	local n = tonumber(text)
	if n then
		return n
	end
	local num, suf = string.match(text, "^([%d%.]+)(%a+)$")
	return num and SUFFIX[suf] and tonumber(num) and tonumber(num) * SUFFIX[suf] or nil
end

local function card(parent, size, pos, color)
	local f = new("Frame", { BackgroundColor3 = color or C.row, Size = size, Position = pos, Parent = parent })
	K.corner(f, 16)
	K.stroke(f, C.ink, 3)
	K.gradient(f, Color3.new(1, 1, 1), rgb(176, 182, 214))
	return f
end

local function box(parent, text, size, pos)
	local b = new("TextBox", { BackgroundColor3 = C.deep, Text = text, PlaceholderText = "Amount", Font = K.Head, TextSize = 22, TextColor3 = C.ivory, PlaceholderColor3 = C.grey, ClearTextOnFocus = true, Size = size, Position = pos, Parent = parent })
	K.corner(b, 12)
	K.stroke(b, C.ink, 2.5)
	return b
end

local pages = {}

-- Guardians page --------------------------------------------------------------------------------------------
local function buildGuardians(p)
	local grid = Menus.Scroll(p, u2(0.62, 0, 1, 0))
	new("UIGridLayout", { CellSize = UDim2.fromOffset(132, 122), CellPadding = UDim2.fromOffset(8, 9), SortOrder = Enum.SortOrder.LayoutOrder, Parent = grid })
	local side = new("Frame", { BackgroundColor3 = C.deep, Size = u2(0.38, -12, 1, -2), Position = u2(0.62, 12, 0, 1), Parent = p })
	K.corner(side, 18)
	local stroke = K.stroke(side, C.gold, 3)
	local vp = K.viewport(side, nil, u2(0.6, -8, 0, 168), u2(0, 4, 0, 4))
	local art = K.emblem(side, { "star" }, C.gold, C.purple, 88, u2(0.8, 0, 0, 84), Vector2.new(0.5, 0.5))
	K.stroke(art.frame, C.ink, 3)
	local name = K.label(side, "", 23, u2(0, 8, 0, 168), u2(1, -16, 0, 28), nil, nil, 3)
	local sub = K.label(side, "", 16, u2(0, 8, 0, 195), u2(1, -16, 0, 20), C.gold, nil, 2)
	local ult = K.label(side, "", 17, u2(0, 8, 0, 215), u2(1, -16, 0, 22), nil, nil, 2.5)
	local picked = 1
	local try = K.button({ Parent = side, Size = u2(1, -24, 0, 46), Position = u2(0, 12, 0, 240), Color = C.green, Text = "TRY THIS GUARDIAN", TextSize = 22, OnClick = function()
		send("try", Config.Guardians[picked].id)
	end })
	try.frame.Name = "Try"
	-- the owner's own guardian is given to others with this button, and taken back; both ask a second time
	local unlock
	local sure -- { what, until when }
	local function gift(def)
		return target ~= nil and def.own == true and me:GetAttribute("Owner") == true
	end
	unlock = K.button({ Parent = side, Size = u2(0.5, -16, 0, 40), Position = u2(0, 12, 0, 292), Color = C.blue, Text = "UNLOCK", TextSize = 18, OnClick = function()
		local def = Config.Guardians[picked]
		if not gift(def) then
			send("unlock", def.id)
			return
		end
		local what = (target:GetAttribute("Entrusted") and "takeBack" or "give") .. target.UserId
		if sure and sure.what == what and os.clock() < sure.till then
			sure = nil
			send(target:GetAttribute("Entrusted") and "takeBack" or "give", def.id)
		else
			local mine = { what = what, till = os.clock() + 4 }
			sure = mine
			task.delay(4.1, function()
				if sure == mine then
					sure = nil
					if Menus.current == w then
						w.refresh(State.data)
					end
				end
			end)
		end
		w.refresh(State.data)
	end })
	unlock.frame.Name = "Unlock"
	K.button({ Parent = side, Size = u2(0.5, -16, 0, 40), Position = u2(0.5, 4, 0, 292), Color = C.orange, Text = "AWAKEN +10", TextSize = 18, OnClick = function()
		send("awakenUp", Config.Guardians[picked].id)
	end })
	-- manifestation stage
	local stages = {}
	for i = 0, 5 do
		local b = K.button({ Parent = side, Size = u2(1 / 6, -8, 0, 38), Position = u2(i / 6, 6, 0, 338), Color = C.grey, Text = i == 0 and "Real" or tostring(i), TextSize = i == 0 and 14 or 19, OnClick = function()
			send("stage", i)
			-- a look at another evolution of the owner's guardian starts with the film of it
			local id = me:GetAttribute("Guardian")
			if i > 1 and i > (me:GetAttribute("GuardianStage") or 1) and id and Config.Form(id, i).look then
				State.Emit("Evolve", id, i)
			end
		end })
		b.frame.Name = "Stage" .. i
		stages[i] = b
	end
	K.button({ Parent = side, Size = u2(0.5, -16, 0, 40), Position = u2(0, 12, 0, 384), Color = C.purple, Text = "FILL SPIRIT", TextSize = 18, OnClick = function()
		send("fillUlt")
	end }).frame.Name = "Fill"
	local dummies = K.button({ Parent = side, Size = u2(0.5, -16, 0, 40), Position = u2(0.5, 4, 0, 384), Color = C.grey, Text = "DUMMIES", TextSize = 18, OnClick = function()
		if send("dummies") then
			Menus.Close()
		end
	end })
	local cards = {}
	for i, def in ipairs(Config.Guardians) do
		local r = Config.Rarities[def.rarity]
		local b = new("TextButton", { Name = def.id, Text = "", AutoButtonColor = false, BackgroundColor3 = r.dark, LayoutOrder = i, Parent = grid })
		K.corner(b, 14)
		local st = K.stroke(b, r.color, 3)
		K.gradient(b, Color3.new(1, 1, 1), rgb(140, 140, 170))
		K.viewport(b, Assets.Guardians:FindFirstChild(def.looks and def.looks[#def.looks].look or def.id), UDim2.fromOffset(84, 78), u2(0, 0, 0, 2), nil, { side = 0.35 })
		K.emblem(b, K.Icons.UltArt[def.id], def.c1, def.c2, 38, u2(1, -6, 0, 20), Vector2.new(1, 0))
		K.label(b, def.name, 14, u2(0, 4, 1, -44), u2(1, -8, 0, 32), nil, nil, 2)
		local tag = K.label(b, "", 12, u2(0, 0, 1, -16), u2(1, 0, 0, 14), C.cyan, nil, 1.5)
		K.press(b, function()
			picked = i
			w.refresh(State.data)
		end)
		cards[i] = { st = st, tag = tag, color = r.color }
	end
	local shown
	pages.guardians = function(d)
		local def = Config.Guardians[picked]
		local r = Config.Rarities[def.rarity]
		local u = Config.Ults[def.id]
		if shown ~= picked then
			shown = picked
			vp.set(Assets.Guardians:FindFirstChild(def.looks and def.looks[#def.looks].look or def.id))
		end
		art.set(K.Icons.UltArt[def.id], def.c1, def.c2)
		name.Text = def.name
		sub.Text = def.rarity .. "   x" .. Format.num(Formulas.guardianMult(d, def.id)) .. " Chi"
		sub.TextColor3 = r.color
		ult.Text = "R  " .. u.name
		ult.TextColor3 = def.c1:Lerp(Color3.new(1, 1, 1), 0.3)
		ult.Text ..= string.format("   %gx", Formulas.ultFactor(def))
		local real = Formulas.stage(Formulas.awakenLevel(d, d.guardian))
		local now = (target or me):GetAttribute("GuardianStage") or real
		for n, b2 in pairs(stages) do
			b2.set(n == 0 and "Real" or tostring(n), n > 0 and n == now and C.gold or C.grey)
		end
		stroke.Color = r.color
		local self = target == nil
		local owned = self and Formulas.ownsGuardian(d, def.id)
		local held = self and d.guardian == def.id
		try.set(held and "AT YOUR SIDE" or "TRY THIS GUARDIAN", held and C.grey or C.green)
		if gift(def) then
			local has = target:GetAttribute("Entrusted") == true
			local asked = sure ~= nil and sure.what == (has and "takeBack" or "give") .. target.UserId
			unlock.set(asked and "SURE? TAP AGAIN" or has and "TAKE BACK" or "GIVE", asked and C.gold or has and C.red or C.green)
		else
			unlock.set(owned and "OWNED" or "UNLOCK", owned and C.grey or C.blue)
		end
		local on = (target or me):GetAttribute("Dummies")
		dummies.set(on and "DUMMIES: ON" or "DUMMIES", on and C.green or C.grey)
		for i, c in ipairs(cards) do
			local s = Config.Guardians[i]
			c.st.Color = i == picked and Color3.new(1, 1, 1) or c.color
			c.st.Thickness = i == picked and 5 or 3
			c.tag.Text = self and (d.guardian == s.id and (Formulas.ownsGuardian(d, s.id) and "EQUIPPED" or "ON TRIAL") or (Formulas.ownsGuardian(d, s.id) and "OWNED" or "")) or ""
		end
	end
	local angle = 0
	RunService.RenderStepped:Connect(function(dt)
		if w.frame.Visible then
			angle += dt
			vp.spin(angle)
		end
	end)
end

-- Beasts and summons ---------------------------------------------------------------------------------------
local function buildFigures(p, list, group, buttons)
	local grid = Menus.Scroll(p, u2(1, 0, 1, 0))
	new("UIGridLayout", { CellSize = UDim2.fromOffset(222, 158), CellPadding = UDim2.fromOffset(10, 10), SortOrder = Enum.SortOrder.LayoutOrder, Parent = grid })
	for i, def in ipairs(list) do
		local b = new("Frame", { Name = def.id, BackgroundColor3 = def.c2:Lerp(C.deep, 0.35), LayoutOrder = i, Parent = grid })
		K.corner(b, 14)
		K.stroke(b, def.c1:Lerp(C.ink, 0.2), 3)
		K.viewport(b, Assets[group]:FindFirstChild(def.id), UDim2.fromOffset(112, 104), u2(0, 2, 0, 2), nil, { side = 0.5 })
		K.label(b, def.name, 17, u2(0, 112, 0, 8), u2(1, -118, 0, 46), nil, nil, 2)
		K.label(b, (def.gate and "Gate x" .. (def.scale or def.mult) or "x" .. def.mult) .. "\n" .. (def.attack or def.kind), 14, u2(0, 112, 0, 56), u2(1, -118, 0, 40), C.gold, nil, 1.5)
		for k, x in ipairs(buttons) do
			local n = #buttons
			K.button({ Parent = b, Size = u2(1 / n, -10, 0, 40), Position = u2((k - 1) / n, 5, 1, -46), Color = x[3], Text = x[2], TextSize = 17, OnClick = function()
				if send(x[1], def.id) and x[4] then
					Menus.Close()
				end
			end }).frame.Name = x[1]
		end
	end
end

-- Techniques and eyes --------------------------------------------------------------------------------------
local function buildTechs(p)
	local grid = Menus.Scroll(p, u2(0.62, 0, 1, -92))
	new("UIGridLayout", { CellSize = UDim2.fromOffset(104, 104), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder, Parent = grid })
	local side = new("Frame", { BackgroundColor3 = C.deep, Size = u2(0.38, -12, 1, -2), Position = u2(0.62, 12, 0, 1), Parent = p })
	K.corner(side, 18)
	local stroke = K.stroke(side, C.gold, 3)
	local art = K.emblem(side, { "star" }, C.gold, C.purple, 84, u2(0, 12, 0, 12))
	local name = K.label(side, "", 22, u2(0, 106, 0, 10), u2(1, -114, 0, 30), nil, Enum.TextXAlignment.Left, 2.5)
	local info = K.label(side, "", 14, u2(0, 106, 0, 42), u2(1, -114, 0, 60), C.soft, Enum.TextXAlignment.Left, 1, K.Body)
	local picked = Config.Techniques[1].id
	local slots = {}
	for i, slot in ipairs(Config.TechSlots) do
		local b = K.button({ Parent = side, Size = u2(1 / 3, -14, 0, 54), Position = u2((i - 1) / 3, 7, 0, 112), Color = C.green, Text = "TRY " .. slot, TextSize = 21, OnClick = function()
			send("tryTech", slot .. ":" .. picked)
		end })
		b.frame.Name = "Try" .. slot
		slots[slot] = b
	end
	K.label(side, "Mastery", 18, u2(0, 0, 0, 174), u2(1, 0, 0, 24), C.gold, nil, 2)
	local levels = {}
	for i = 0, 10 do
		local b = K.button({ Parent = side, Size = u2(1 / 11, -4, 0, 38), Position = u2(i / 11, 2, 0, 200), Color = C.grey, Text = tostring(i), TextSize = 16, Radius = 8, OnClick = function()
			send("mastery", picked .. ":" .. i)
		end })
		b.frame.Name = "Mastery" .. i
		levels[i] = b
	end
	local cool = K.button({ Parent = side, Size = u2(1, -24, 0, 46), Position = u2(0, 12, 0, 252), Color = C.grey, Text = "", TextSize = 20, OnClick = function()
		send("noCooldown")
	end })
	cool.frame.Name = "NoCooldown"
	local dummies = K.button({ Parent = side, Size = u2(1, -24, 0, 46), Position = u2(0, 12, 0, 304), Color = C.grey, Text = "", TextSize = 20, OnClick = function()
		if send("dummies") then
			Menus.Close()
		end
	end })
	K.button({ Parent = side, Size = u2(1, -24, 0, 46), Position = u2(0, 12, 0, 356), Color = C.purple, Text = "UNLOCK EVERY TECHNIQUE", TextSize = 19, OnClick = function()
		send("techs")
	end })
	local cards = {}
	for i, tech in ipairs(Config.Techniques) do
		if not tech.swap then
			local b = new("TextButton", { Name = tech.id, Text = "", AutoButtonColor = false, BackgroundColor3 = tech.c2:Lerp(C.deep, 0.5), LayoutOrder = i, Parent = grid })
			K.corner(b, 14)
			local st = K.stroke(b, C.ink, 3)
			K.emblem(b, K.Icons.Tech[tech.id], tech.c1, tech.c2, 60, u2(0.5, 0, 0, 6), Vector2.new(0.5, 0))
			K.label(b, tech.name, 13, u2(0, 3, 1, -38), u2(1, -6, 0, 34), nil, nil, 2)
			K.press(b, function()
				picked = tech.id
				w.refresh(State.data)
			end)
			cards[tech.id] = st
		end
	end
	-- eyes along the bottom
	local row = new("Frame", { BackgroundTransparency = 1, Size = u2(0.62, 0, 0, 84), Position = u2(0, 0, 1, -86), Parent = p })
	K.list(row, Enum.FillDirection.Horizontal, 6, Enum.HorizontalAlignment.Left)
	local eyes = {}
	for i, e in ipairs(Config.Eyes) do
		local b = new("TextButton", { Name = e.id, Text = "", AutoButtonColor = false, BackgroundColor3 = e.c2:Lerp(C.deep, 0.4), Size = UDim2.fromOffset(91, 82), LayoutOrder = i, Parent = row })
		K.corner(b, 14)
		local st = K.stroke(b, C.ink, 3)
		K.emblem(b, { e.motif, "disk" }, e.c1, e.c2, 46, u2(0.5, 0, 0, 4), Vector2.new(0.5, 0))
		K.label(b, e.name, 12, u2(0, 2, 1, -30), u2(1, -4, 0, 28), nil, nil, 1.5)
		K.press(b, function()
			send("tryEye", e.id)
		end)
		eyes[e.id] = st
	end
	pages.techs = function(d)
		local tech = Config.TechById[picked]
		art.set(K.Icons.Tech[picked], tech.c1, tech.c2)
		name.Text = tech.name
		info.Text = tech.desc .. string.format("\n%gx Chi   %gs cooldown", tech.factor or 0, tech.cooldown)
		stroke.Color = tech.c1
		for slot, b in pairs(slots) do
			b.set((d.techSlots[slot] == picked and "ON " or "TRY ") .. slot, d.techSlots[slot] == picked and C.blue or C.green)
		end
		local m = Formulas.mastery(d, picked)
		for n, b in pairs(levels) do
			b.set(tostring(n), n == m and C.gold or C.grey)
		end
		local who = target or me
		local nc, dm = who:GetAttribute("NoCooldown"), who:GetAttribute("Dummies")
		cool.set(nc and "NO COOLDOWNS: ON" or "NO COOLDOWNS: OFF", nc and C.green or C.grey)
		dummies.set(dm and "DUMMIES: ON" or "PLACE DUMMIES", dm and C.green or C.orange)
		for id, st in pairs(cards) do
			st.Color = id == picked and Color3.new(1, 1, 1) or C.ink
		end
		for id, st in pairs(eyes) do
			st.Color = d.eye == id and C.gold or C.ink
		end
	end
end

-- Give page ------------------------------------------------------------------------------------------------
local GIVE = {
	{ "chi", "Chi", "Chi", { 1e3, 1e6, 1e9 } }, { "coins", "Coins", "Coin", { 1e3, 1e5, 1e7 } },
	{ "relics", "Relics", "Relic", { 100, 1000, 10000 } }, { "rebirths", "Rebirths", "Rebirth", { 1, 10, 50 } },
	{ "souls", "Souls", "Soul", { 5, 25, 100 } }, { "dust", "Dust", "Dust", { 50, 500, 5000 } },
	{ "mats", "Materials", "m1", { 5, 50, 500 } },
	{ "seals", "Seals", K.Icons.Seal, { 1, 10, 100 } },
	{ "pearls", "Pearls", K.Icons.Pearl, { 1000, 10000, 100000 } },
}
local function buildGive(page)
	local p = Menus.Scroll(page, UDim2.fromScale(1, 1))
	for i, g in ipairs(GIVE) do
		local f = card(p, u2(1, -4, 0, 46), u2(0, 2, 0, (i - 1) * 49))
		f.Name = g[1]
		K.icon(f, g[3], UDim2.fromOffset(42, 42), u2(0, 14, 0.5, 0), Vector2.new(0, 0.5))
		K.label(f, g[2], 24, u2(0, 88, 0, 0), u2(0, 130, 1, 0), nil, Enum.TextXAlignment.Left, 2.5)
		local b = box(f, Format.num(g[4][1]), UDim2.fromOffset(150, 44), u2(0, 220, 0.5, -22))
		for k, v in ipairs(g[4]) do
			K.button({ Parent = f, Size = UDim2.fromOffset(88, 42), Position = u2(0, 292 + k * 96, 0.5, -21), Color = C.blue, Text = "+" .. Format.num(v), TextSize = 19, OnClick = function()
				send(g[1], v)
			end })
		end
		K.button({ Parent = f, Size = UDim2.fromOffset(130, 44), Position = u2(1, -144, 0.5, -22), Color = C.green, Text = "GIVE", TextSize = 24, OnClick = function()
			local v = parse(b.Text)
			if v then
				send(g[1], v)
			else
				State.Emit("Toast", "Type a number like 2500, 1.5M or 1e9", "bad")
			end
		end })
	end
	local y = #GIVE * 49 + 2
	for i, b in ipairs({ { "unlockAll", "ALL GUARDIANS", C.purple }, { "beasts", "ALL BEASTS", rgb(34, 172, 140) }, { "realms", "ALL REALMS", rgb(88, 176, 72) }, { "techs", "ALL TECHNIQUES", rgb(232, 84, 132) } }) do
		K.button({ Parent = p, Size = u2(1 / 4, -10, 0, 44), Position = u2((i - 1) / 4, 4, 0, y), Color = b[3], Text = b[2], TextSize = 20, OnClick = function()
			send(b[1])
		end })
	end
	for i, b in ipairs({ { "rank 5", "+5 RANK", rgb(214, 150, 40) }, { "bond 5", "+5 BOND", rgb(232, 84, 132) }, { "season 1000", "+1000 SEASON", rgb(150, 100, 236) }, { "world 1", "NEXT WORLD TIER", rgb(66, 140, 236) } }) do
		local b2 = K.button({ Parent = p, Size = u2(1 / 4, -10, 0, 44), Position = u2((i - 1) / 4, 4, 0, y + 49), Color = b[3], Text = b[2], TextSize = 20, OnClick = function()
			send("road", b[1])
		end })
		b2.frame.Name = "Road" .. i
	end
	-- titles that nobody can earn: a tap gives, another takes back
	local n = 0
	for _, t in ipairs(Config.Titles) do
		if t.given then
			n += 1
			local b3 = K.button({ Parent = p, Size = u2(1 / 3, -10, 0, 44), Position = u2((n - 1) / 3, 4, 0, y + 98), Color = rgb(120, 96, 210), Text = "TITLE: " .. t.name, TextSize = 19, OnClick = function()
				send("honor", t.id)
			end })
			b3.frame.Name = "Honor_" .. t.id
		end
	end
	-- one player starts from zero, or goes back to where they were: the owner alone, and only on a second tap. Above the list,
	-- where nobody has to look for it. Who owns the game is known only once the save is there, later than this page is built
	local strip = new("Frame", { Name = "Anew", BackgroundTransparency = 1, Size = u2(1, -20, 0, 44), Position = u2(0, 6, 0, 2), Parent = page })
	for i, r in ipairs({ { "reset", "RESET TO ZERO", C.red }, { "unreset", "UNDO RESET", C.grey } }) do
		local b, asked, whom
		b = K.button({ Parent = strip, Size = u2(0.5, -10, 0, 44), Position = u2((i - 1) / 2, 4, 0, 0), Color = r[3], Text = r[2], TextSize = 20, OnClick = function()
			if not target then
				State.Emit("Toast", "Pick a player at the top first", "bad")
			elseif asked and whom == target and os.clock() - asked < 5 then
				asked = nil
				b.set("...", C.grey)
				send(r[1], target.Name)
				b.set(r[2], r[3])
			else
				local now = os.clock()
				asked, whom = now, target
				b.set("SURE? @" .. target.Name, C.orange)
				task.delay(5, function()
					if asked == now then
						asked = nil
						b.set(r[2], r[3])
					end
				end)
			end
		end })
		b.frame.Name = r[1]
	end
	local function crown()
		local on = me:GetAttribute("Owner") == true
		strip.Visible = on
		p.Position, p.Size = u2(0, 0, 0, on and 52 or 0), u2(1, 0, 1, on and -52 or 0)
	end
	me:GetAttributeChangedSignal("Owner"):Connect(crown)
	crown()
end

-- Tools page ---------------------------------------------------------------------------------------------------
local function buildTools(p)
	local toggles = {}
	local defs = {
		{ "freeUlt", "Unlimited ultimates", "FreeUlt" }, { "noCooldown", "No cooldowns", "NoCooldown" }, { "god", "God mode", "God" }, { "dummies", "Practice dummies", "Dummies" },
	}
	for i, t in ipairs(defs) do
		local f = card(p, u2(0.5, -8, 0, 58), u2(0, 2, 0, (i - 1) * 64))
		K.label(f, t[2], 21, u2(0, 16, 0, 0), u2(1, -150, 1, 0), nil, Enum.TextXAlignment.Left, 2.5)
		local b = K.button({ Parent = f, Size = UDim2.fromOffset(112, 46), Position = u2(1, -122, 0.5, -23), Color = C.red, Text = "OFF", TextSize = 22, OnClick = function()
			send(t[1])
		end })
		b.frame.Name = t[1]
		toggles[i] = { b = b, attr = t[3] }
	end
	local sp = card(p, u2(0.5, -8, 0, 58), u2(0, 2, 0, 256))
	K.label(sp, "Walk speed", 21, u2(0, 16, 0, 0), u2(0, 130, 1, 0), nil, Enum.TextXAlignment.Left, 2.5)
	for i, v in ipairs({ 0, 40, 70, 110 }) do
		K.button({ Parent = sp, Size = UDim2.fromOffset(68, 44), Position = u2(1, -300 + (i - 1) * 73, 0.5, -22), Color = v == 0 and C.grey or C.blue, Text = v == 0 and "Off" or tostring(v), TextSize = 19, OnClick = function()
			send("speed", v)
		end })
	end
	for i, b in ipairs({ { "fillUlt", "FILL SPIRIT", C.purple }, { "beastNow", "BEAST MODE NOW", rgb(34, 172, 140) }, { "heal", "HEAL", C.green }, { "titan", "CALL WORLD BOSS", C.orange }}) do
		local col, row = (i - 1) % 2, math.floor((i - 1) / 2)
		K.button({ Parent = p, Size = u2(0.25, -10, 0, 46), Position = u2(col * 0.25, 2, 0, 322 + row * 52), Color = b[3], Text = b[2], TextSize = 19, OnClick = function()
			if send(b[1]) and (b[1] == "hub" or b[1] == "beastNow") then
				Menus.Close()
			end
		end }).frame.Name = b[1]
	end
	-- loot and bosses
	for i, b in ipairs({
		{ "loot", "LEGENDARY LOOT", C.gold, 5 }, { "loot", "DIVINE LOOT", rgb(60, 170, 200), 7 }, 
		{ "bossPhase", "NEXT PHASE", C.red }, { "hub", "GO TO HUB", C.blue },
	}) do
		local col, row = (i - 1) % 3, math.floor((i - 1) / 3)
		K.button({ Parent = p, Size = u2(1 / 6, -8, 0, 46), Position = u2(0.5 + col / 6, 4, 1, -100 + row * 52), Color = b[3], Text = b[2], TextSize = 17, OnClick = function()
			if send(b[1], b[4]) and b[1] == "hub" then
				Menus.Close()
			end
		end }).frame.Name = b[1] .. (b[4] or "")
	end
	local f = card(p, u2(0.5, -8, 1, -108), u2(0.5, 4, 0, 0), C.deep)
	K.label(f, "Jump to an island", 22, u2(0, 0, 0, 8), u2(1, 0, 0, 28), C.gold, nil, 2.5)
	local grid = new("Frame", { BackgroundTransparency = 1, Size = u2(1, -20, 1, -50), Position = u2(0, 10, 0, 44), Parent = f })
	new("UIGridLayout", { CellSize = u2(1 / 6, -7, 1 / 8, -7), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = grid })
	for i, st in ipairs(Config.Stages) do
		local zone = Config.Zones[st.zone]
		local b = K.button({ Parent = grid, Size = UDim2.fromOffset(100, 50), Color = zone.c:Lerp(C.ink, 0.2), Text = st.boss and (i .. " BOSS") or tostring(i), TextSize = 22, LayoutOrder = i, OnClick = function()
			if send("island", i) then
				Menus.Close()
			end
		end })
		b.frame.Name = "Island" .. i
	end
	pages.tools = function()
		local who = target or me
		for _, t in ipairs(toggles) do
			local on = who:GetAttribute(t.attr) == true
			t.b.set(on and "ON" or "OFF", on and C.green or C.red)
		end
	end
end

-- Events page: what is started here, every server gets
local function buildEvents(p)
	K.label(p, "Starts on every server at once. The odds of the Spirit Gate never change.", 17, u2(0, 6, 0, 0), u2(1, -12, 0, 30), C.soft, Enum.TextXAlignment.Left, 0, K.Body)
	local list = Menus.Scroll(p, u2(1, 0, 1, -34), u2(0, 0, 0, 34))
	new("UIGridLayout", { CellSize = u2(0.5, -6, 0, 108), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder, Parent = list })
	local rows = {}
	for i, e in ipairs(Abuse.List) do
		local f = card(list, UDim2.fromOffset(100, 108), UDim2.new(), nil)
		f.Name, f.LayoutOrder = "Event_" .. e.id, i
		K.icon(f, e.icon, UDim2.fromOffset(46, 46), u2(0, 10, 0, 6))
		K.label(f, e.name, 21, u2(0, 66, 0, 6), u2(1, -160, 0, 26), e.c:Lerp(Color3.new(1, 1, 1), 0.3), Enum.TextXAlignment.Left, 2)
		local t = K.label(f, e.text, 15, u2(0, 66, 0, 31), u2(1, -74, 0, 22), C.soft, Enum.TextXAlignment.Left, 0, K.Body)
		t.TextWrapped = false
		local left = K.label(f, "", 19, u2(1, -92, 0, 6), UDim2.fromOffset(80, 26), C.green, Enum.TextXAlignment.Right, 2)
		for k, m in ipairs(Abuse.Minutes) do
			K.button({ Parent = f, Size = u2(0.25, -8, 0, 42), Position = u2((k - 1) * 0.25, 8, 1, -50), Color = C.green, Text = m .. " min", TextSize = 18, OnClick = function()
				send("event", e.id .. ":" .. m)
			end }).frame.Name = "For" .. m
		end
		K.button({ Parent = f, Size = u2(0.25, -12, 0, 42), Position = u2(0.75, 4, 1, -50), Color = C.red, Text = "Stop", TextSize = 18, OnClick = function()
			send("event", e.id .. ":0")
		end }).frame.Name = "Stop"
		rows[e.id] = left
	end
	pages.events = function()
		for id, l in pairs(rows) do
			local s = (workspace:GetAttribute("Abuse_" .. id) or 0) - State.Now()
			l.Text = s > 0 and string.format("%d:%02d", s // 60, s % 60) or ""
		end
	end
end

local function build()
	if built then
		return
	end
	built = true
	w = Menus.Window("Admin", "Admin", "Admin", rgb(196, 66, 84), UDim2.fromOffset(980, 580))
	local frames = {}
	Menus.Tabs(w, { "Guardians", "Beasts", "Summons", "Techniques", "Give", "Tools", "Events" }, { C.blue, rgb(34, 172, 140), rgb(60, 176, 214), rgb(232, 84, 132), C.gold, C.purple, C.red }, function(i)
		for k, f in ipairs(frames) do
			f.Visible = k == i
		end
	end, 126)
	for i = 1, 7 do
		frames[i] = new("Frame", { Name = "Page" .. i, BackgroundTransparency = 1, Size = u2(1, 0, 1, -54), Position = u2(0, 0, 0, 54), Visible = i == 1, Parent = w.body })
	end
	buildGuardians(frames[1])
	buildFigures(frames[2], Config.Beasts, "Beasts", { { "tryBeast", "TRY", C.green }, { "beastNow", "BEAST NOW", C.orange, true } })
	local summons = {}
	for id, def in pairs(Config.Summons) do
		table.insert(summons, { id = id, name = def.name, mult = def.mult, gate = def.gate, scale = def.scale, attack = def.attack, c1 = def.c1, c2 = def.c2 })
	end
	table.sort(summons, function(x, y)
		return x.mult < y.mult or (x.mult == y.mult and x.id < y.id)
	end)
	buildFigures(frames[3], summons, "Summons", { { "summonNow", "SUMMON NOW", C.green, true } })
	buildTechs(frames[4])
	buildGive(frames[5])
	buildTools(frames[6])
	buildEvents(frames[7])
	-- who the buttons act on
	local pick = K.button({ Parent = w.head, Size = UDim2.fromOffset(300, 46), Position = u2(1, -376, 0.5, -23), Color = C.deep, Text = "", TextSize = 20, OnClick = function()
		local list = Players:GetPlayers()
		local at = table.find(list, target or me) or 0
		local nextP = list[at % #list + 1]
		target = nextP ~= me and nextP or nil
		w.refresh(State.data)
	end })
	pick.frame.Name = "Target"
	-- a gift that arrives or goes back changes the button at once
	local function hear(p)
		p:GetAttributeChangedSignal("Entrusted"):Connect(function()
			if p == target and Menus.current == w then
				w.refresh(State.data)
			end
		end)
	end
	for _, p in ipairs(Players:GetPlayers()) do
		hear(p)
	end
	Players.PlayerAdded:Connect(hear)
	function w.refresh(d)
		if not w.tab then
			w.pick(1)
		end
		if target and not target.Parent then
			target = nil
		end
		pick.set(target and ("Player: " .. target.DisplayName) or "Player: Me")
		for _, f in pairs(pages) do
			f(d)
		end
	end
	-- shield button under the top bar
	local hud = me.PlayerGui:WaitForChild("Hud", 10)
	local root = hud and hud:WaitForChild("Root", 5)
	if root then
		local b = new("TextButton", { Name = "AdminButton", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromOffset(66, 78), Position = UDim2.fromOffset(252, 76), Parent = root })
		K.icon(b, "Admin", UDim2.fromOffset(60, 60), u2(0.5, 0, 0, 0), Vector2.new(0.5, 0))
		K.label(b, "Admin", 17, u2(0, -6, 1, -20), u2(1, 12, 0, 20), C.gold, nil, 2.5)
		if not K.isTouch() then
			local key = new("Frame", { BackgroundColor3 = C.ink, BackgroundTransparency = 0.15, Size = UDim2.fromOffset(19, 19), Position = UDim2.fromOffset(-2, 0), Parent = b })
			K.corner(key, 6)
			K.label(key, "K", 13, u2(0, 0, 0, 0), u2(1, 0, 1, 0), C.soft, nil, 0)
		end
		K.press(b, function()
			State.Emit("OpenMenu", "Admin")
		end)
	end
	-- K opens the panel, [ and ] step through the guardians without it
	UserInputService.InputBegan:Connect(function(input, processed)
		if processed or UserInputService:GetFocusedTextBox() or State.casting or not State.data then
			return
		end
		if input.KeyCode == Enum.KeyCode.K then
			State.Emit("OpenMenu", "Admin")
		elseif input.KeyCode == Enum.KeyCode.LeftBracket or input.KeyCode == Enum.KeyCode.RightBracket then
			local step = input.KeyCode == Enum.KeyCode.RightBracket and 1 or -1
			local at = Config.GuardianIndex[me:GetAttribute("Guardian") or "monk"] or 1
			State.Request("Admin", "try", Config.Guardians[(at - 1 + step) % #Config.Guardians + 1].id)
		end
	end)
	local function live()
		if Menus.current == w then
			w.refresh(State.data)
		end
	end
	for _, a in ipairs({ "FreeUlt", "God", "Dummies", "NoCooldown", "GuardianStage" }) do
		me:GetAttributeChangedSignal(a):Connect(live)
	end
end

function Admin.Start()
	local function check()
		if me:GetAttribute("Admin") then
			build()
		end
	end
	me:GetAttributeChangedSignal("Admin"):Connect(check)
	check()
end

return Admin
