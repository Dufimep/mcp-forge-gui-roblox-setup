-- StarterPlayer.StarterPlayerScripts.Client.Menus5 (ModuleScript)
-- The Season window: the free season path with Rank, the event of the week, and the news of every update. Also what
-- you see when a Rank, a Bond or a World Tier rises.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Format = require(ReplicatedStorage.Shared.Format)
local Live = require(ReplicatedStorage.Shared.Live)
local State = require(script.Parent.State)
local Sound = require(script.Parent.Sound)
local K = require(script.Parent.UIKit)
local Fx = require(script.Parent.Fx)
local Menus = require(script.Parent.Menus)
local Hud = require(script.Parent.Hud)
local C, new = K.C, K.new
local rgb = Color3.fromRGB
local V = K.Icons.Vfx
local WHITE = Color3.new(1, 1, 1)
local LEFT = Enum.TextXAlignment.Left
local SOUL = rgb(190, 140, 255)
local PINK = rgb(255, 150, 200)

local Menus5 = {}
local me = Players.LocalPlayer
local w

local function u2(a, b, c, d)
	return UDim2.new(a, b, c, d)
end

-- "51d 4h", "3h 12m", "9m"
local function left(seconds)
	seconds = math.max(0, math.floor(seconds))
	local d, h, m = seconds // 86400, seconds % 86400 // 3600, seconds % 3600 // 60
	return d > 0 and d .. "d " .. h .. "h" or h > 0 and h .. "h " .. m .. "m" or m .. "m"
end
Menus5.Left = left

local function art(r)
	if r.talisman then
		return ({ "Ring", "Bracelet", "Belt", "Earring", "Necklace", "Jade", "Crown" })[r.talisman], WHITE
	elseif r.souls then
		return "Soul", WHITE
	elseif r.dust then
		return "Dust", WHITE
	elseif r.relics then
		return "Relic", WHITE
	elseif r.pearls then
		return "Pearl", WHITE
	elseif r.seals then
		return "Seal", WHITE
	elseif r.potion then
		return r.potion == "chi" and "PotionPower" or "PotionCoins", WHITE
	end
	return "Coin", WHITE
end

-- Season page -------------------------------------------------------------------------------------------------------
local function buildSeason(page)
	local top = new("Frame", { BackgroundColor3 = C.row, Size = u2(1, 0, 0, 92), Parent = page })
	K.corner(top, 16)
	local ts = K.stroke(top, C.ink, 3)
	K.gradient(top, WHITE, rgb(150, 152, 190))
	local em = K.emblem(top, { "crescent", "rays" }, WHITE, C.navy, 74, u2(0, 10, 0.5, 0), Vector2.new(0, 0.5))
	local name = K.label(top, "", 24, u2(0, 96, 0, 6), u2(1, -330, 0, 30), nil, LEFT, 3)
	local ends = K.label(top, "", 16, u2(1, -226, 0, 8), UDim2.fromOffset(212, 24), C.soft, Enum.TextXAlignment.Right, 2)
	local bar = K.bar(top, u2(1, -330, 0, 34), u2(0, 96, 0, 46), rgb(150, 110, 255), nil, 16)
	local barL = K.label(bar.back, "", 18, u2(0, 0, 0, 0), u2(1, 0, 1, 0), nil, nil, 2.5)
	local claim = K.button({ Parent = top, Size = UDim2.fromOffset(204, 46), Position = u2(1, -14, 1, -9), AnchorPoint = Vector2.new(1, 1), Color = C.green, Text = "", TextSize = 21, OnClick = function()
		State.Request("ClaimSeason")
	end })
	-- Rank
	local rank = new("Frame", { BackgroundColor3 = C.deep, Size = u2(1, 0, 0, 44), Position = u2(0, 0, 0, 100), Parent = page })
	K.corner(rank, 14)
	K.stroke(rank, C.ink, 3)
	local rl = K.label(rank, "", 20, u2(0, 14, 0, 0), u2(0, 250, 1, 0), C.gold, LEFT, 2.5)
	local rb = K.bar(rank, u2(1, -540, 0, 24), u2(0, 270, 0.5, 0), C.gold, Vector2.new(0, 0.5), 12)
	local rbL = K.label(rb.back, "", 15, u2(0, 0, 0, 0), u2(1, 0, 1, 0), nil, nil, 2)
	local rr = K.label(rank, "", 16, u2(1, -262, 0, 0), u2(0, 250, 1, 0), C.cyan, Enum.TextXAlignment.Right, 2)
	-- the path
	local s = Menus.Scroll(page, u2(1, 0, 1, -152), u2(0, 0, 0, 152))
	new("UIGridLayout", { CellSize = UDim2.fromOffset(93, 96), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder, Parent = s })
	local cells = {}
	for i = 1, Live.Tiers do
		local r = Live.Reward(i)
		local big = i % 10 == 0
		local f = new("Frame", { BackgroundColor3 = big and rgb(92, 62, 30) or C.row, LayoutOrder = i, Parent = s })
		K.corner(f, 14)
		local st = K.stroke(f, C.ink, 3)
		local icon, tint = art(r)
		local ic = K.icon(f, icon, UDim2.fromOffset(46, 46), u2(0.5, 0, 0, 20), Vector2.new(0.5, 0))
		ic.ImageColor3 = tint
		local n = K.label(f, tostring(i), 16, u2(0, 6, 0, 2), u2(1, -12, 0, 20), big and C.gold or C.soft, LEFT, 2)
		local t = K.label(f, r.text, 13, u2(0, 3, 1, -30), u2(1, -6, 0, 28), nil, nil, 1.5)
		local ok = K.label(f, "OK", 15, u2(1, -30, 0, 2), UDim2.fromOffset(26, 20), C.green, nil, 2)
		cells[i] = { f = f, st = st, ic = ic, t = t, n = n, ok = ok, tint = tint, big = big }
	end
	local shownTier
	return function(d)
		local now = State.Now()
		local season = Live.Season(now)
		local mine = d.season.n == season.n and d.season or { points = 0, got = 0 }
		local tier, at, need = Live.TierOf(mine.points)
		name.Text, name.TextColor3 = "Season " .. season.n .. ": " .. season.name, season.c:Lerp(WHITE, 0.3)
		ts.Color = season.c:Lerp(C.ink, 0.3)
		em.set({ "crescent", "rays" }, season.c:Lerp(WHITE, 0.4), season.c:Lerp(C.ink, 0.4))
		ends.Text = "Ends in " .. left(season.ends - now)
		bar.set(at / need)
		barL.Text = "Step " .. tier .. "     " .. math.floor(at) .. " / " .. need .. " points"
		local open = tier - mine.got
		claim.set(open > 0 and "CLAIM " .. open or "KEEP FIGHTING", open > 0 and C.green or C.grey)
		local r = d.rank or 1
		rl.Text = "Rank " .. r .. "   " .. Formulas.rankName(r)
		rb.set((d.rankXp or 0) / Formulas.rankNeed(r))
		rbL.Text = Format.num(math.floor(d.rankXp or 0)) .. " / " .. Format.num(Formulas.rankNeed(r))
		rr.Text = "+" .. math.floor(Config.Rank.per * (r - 1) * 100 + 0.5) .. "% Chi, never resets"
		for i, c in ipairs(cells) do
			local got, ready = i <= mine.got, i > mine.got and i <= tier
			c.ok.Visible = got
			c.st.Color = ready and C.gold or i == tier + 1 and WHITE or C.ink
			c.f.BackgroundTransparency = got and 0.55 or 0
			c.ic.ImageTransparency = got and 0.55 or i <= tier + 1 and 0 or 0.25
			c.n.TextColor3 = ready and C.green or c.big and C.gold or C.soft
		end
		if shownTier ~= tier then
			shownTier = tier
			s.CanvasPosition = Vector2.new(0, math.max(0, (tier // 8 - 1) * 104))
		end
	end
end

-- This week -----------------------------------------------------------------------------------------------------------
local WAYS = { { "Enemy", "kills" }, { "Elite", "elites" }, { "Island cleared", "stages" }, { "Boss", "bosses" }, { "Duel won", "duels" }, { "World boss", "titan" }, { "Daily quest", "daily" }, { "Weekly quest", "weekly" } }
local function buildWeek(page)
	local function card(y, h, px)
		local f = new("Frame", { BackgroundColor3 = C.row, Size = u2(1, 0, 0, h), Position = u2(0, 0, 0, y), Parent = page })
		K.corner(f, 18)
		local st = K.stroke(f, C.ink, 4)
		K.gradient(f, WHITE, rgb(150, 152, 190))
		local em = K.emblem(f, { "star" }, WHITE, C.navy, px, u2(0, 16, 0.5, 0), Vector2.new(0, 0.5))
		return f, st, em
	end
	local f, st, em = card(2, 150, 118)
	local head = K.label(f, "", 17, u2(0, 156, 0, 12), u2(1, -170, 0, 24), C.soft, LEFT, 2)
	local name = K.label(f, "", 34, u2(0, 156, 0, 36), u2(1, -170, 0, 44), nil, LEFT, 3)
	local text = K.label(f, "", 20, u2(0, 156, 0, 84), u2(1, -170, 0, 52), WHITE, LEFT, 2)
	local g, gs, gem = card(162, 76, 58)
	local nextHead = K.label(g, "", 16, u2(0, 92, 0, 8), u2(1, -106, 0, 22), C.soft, LEFT, 2)
	local nextName = K.label(g, "", 18, u2(0, 92, 0, 28), u2(1, -106, 0, 42), nil, LEFT, 2)
	local weekend = K.label(page, "", 18, u2(0, 4, 0, 246), u2(1, -8, 0, 28), C.gold, nil, 2)
	K.label(page, "What earns season points, Rank and Bond", 18, u2(0, 4, 0, 276), u2(1, -8, 0, 26), nil, nil, 2)
	local grid = new("Frame", { BackgroundTransparency = 1, Size = u2(1, 0, 0, 130), Position = u2(0, 0, 0, 306), Parent = page })
	new("UIGridLayout", { CellSize = u2(0.333, -8, 0, 36), CellPadding = UDim2.fromOffset(8, 7), SortOrder = Enum.SortOrder.LayoutOrder, Parent = grid })
	for i, way in ipairs(WAYS) do
		local c = new("Frame", { BackgroundColor3 = C.deep, LayoutOrder = i, Parent = grid })
		K.corner(c, 12)
		K.label(c, way[1], 17, u2(0, 14, 0, 0), u2(1, -80, 1, 0), C.ivory, LEFT, 1.5)
		K.label(c, "+" .. Config.Deeds.points[way[2]], 19, u2(1, -76, 0, 0), u2(0, 64, 1, 0), C.gold, Enum.TextXAlignment.Right, 2)
	end
	return function()
		local now = State.Now()
		local e, n = Live.Event(now), Live.Event(now, 1)
		head.Text = "THIS WEEK      " .. (Live.Updates.force and "on until further notice" or "ends in " .. left(Live.WeekEnds(now) - now))
		name.Text, name.TextColor3, text.Text = e.name, e.c:Lerp(WHITE, 0.25), e.text
		st.Color = e.c:Lerp(C.ink, 0.25)
		em.set({ e.icon, "rays" }, e.c:Lerp(WHITE, 0.35), e.c:Lerp(C.ink, 0.45))
		nextHead.Text = "Next week"
		nextName.Text, nextName.TextColor3 = n.name .. ":  " .. n.text, n.c:Lerp(WHITE, 0.4)
		gs.Color = C.ink
		gem.set({ n.icon, "rays" }, n.c:Lerp(WHITE, 0.35), n.c:Lerp(C.ink, 0.45))
		weekend.Text = Live.Weekend(now) and "WEEKEND: season points count x" .. Live.Updates.Weekend or "On Saturday and Sunday season points count x" .. Live.Updates.Weekend
	end
end

-- News ---------------------------------------------------------------------------------------------------------------------
local function buildNews(page)
	local s = Menus.Scroll(page, UDim2.fromScale(1, 1))
	K.list(s, nil, 12)
	for i, n in ipairs(Live.Updates.News) do
		local f = new("Frame", { BackgroundColor3 = C.row, Size = u2(1, 0, 0, 58 + 30 * #n.notes), LayoutOrder = i, Parent = s })
		K.corner(f, 16)
		K.stroke(f, i == 1 and (n.c or C.gold) or C.ink, 3)
		K.label(f, "UPDATE " .. n.version .. "   " .. n.title, 25, u2(0, 18, 0, 8), u2(1, -36, 0, 34), n.c or C.gold, LEFT, 3)
		for k, note in ipairs(n.notes) do
			local y = 48 + (k - 1) * 30
			local dot = K.icon(f, V.star, UDim2.fromOffset(18, 18), u2(0, 20, 0, y + 5))
			dot.ImageColor3 = n.c or C.gold
			K.label(f, note, 18, u2(0, 46, 0, y), u2(1, -64, 0, 28), C.ivory, LEFT, 1.5)
		end
	end
	return function(d)
		if d.seen ~= Live.Updates.Version and not Menus5.told then
			Menus5.told = true
			State.Request("SeenNews")
		end
	end
end

-- What a rise looks like ---------------------------------------------------------------------------------------------
local function root()
	return me.Character and me.Character:FindFirstChild("HumanoidRootPart")
end
local function rise(c1, c2, big)
	local hrp = root()
	if hrp then
		Fx.Column(hrp, c1, c2, big)
	end
end

local function effects()
	State.On("Fx:RankUp", function(rank)
		rise(C.gold, rgb(255, 250, 220), rank % 5 == 0)
		if rank % 5 == 0 then
			Hud.Announce("RANK " .. rank, Formulas.rankName(rank) .. "   -   +" .. math.floor(Config.Rank.per * (rank - 1) * 100 + 0.5) .. "% Chi for good", C.gold, 2.2)
		else
			State.Emit("Toast", "Rank " .. rank .. "!  +1% Chi for good", "good")
		end
		Sound.Play("levelup", 0.85, 0.5)
	end)
	State.On("Fx:BondUp", function(id, level)
		local def = Config.Guardians[Config.GuardianIndex[id]]
		rise(def.c1, PINK, level % 10 == 0)
		if level % 10 == 0 then
			Hud.Announce("BOND " .. level, def.name .. " trusts you", PINK, 2.2)
		else
			State.Emit("Toast", "Bond " .. level .. " with " .. def.name, "good")
		end
		Sound.Play("unlock", 1.25, 0.35)
	end)
	State.On("Fx:SeasonStep", function(tier)
		State.Emit("Toast", "Season step " .. tier .. " reached: a reward is waiting", "good")
	end)
	State.On("Fx:WorldUp", function(tier)
		Hud.Announce("WORLD TIER " .. tier, "Your Chi x" .. Config.World.chi .. ". The islands rise again, stronger and richer", rgb(120, 255, 190), 5, true)
		rise(rgb(120, 255, 190), WHITE, true)
		Fx.Shake(3)
		Sound.Play("boss", 0.8, 0.7)
		Sound.Play("unlock", 0.9, 0.7)
	end)
end

function Menus5.Start()
	w = Menus.Window("Season", "Season", "Star", rgb(120, 84, 226), UDim2.fromOffset(880, 590))
	local pages, refresh = {}, {}
	for i = 1, 3 do
		pages[i] = new("Frame", { BackgroundTransparency = 1, Size = u2(1, 0, 1, -54), Position = u2(0, 0, 0, 54), Visible = false, Parent = w.body })
	end
	refresh[1], refresh[2], refresh[3] = buildSeason(pages[1]), buildWeek(pages[2]), buildNews(pages[3])
	function w.refresh(d)
		if w.arg then
			local to = w.arg
			w.arg = nil
			w.pick(to)
			return
		end
		refresh[w.tab](d)
	end
	Menus.Tabs(w, { "Season", "This week", "News" }, { rgb(150, 110, 255), C.orange, C.blue }, function(i)
		for k, p in ipairs(pages) do
			p.Visible = k == i
		end
		if State.data then
			refresh[i](State.data)
		end
	end)
	w.pick(1)
	w.live = true
	effects()
	-- after an update everybody sees the news once, when nothing else is going on
	local asked
	State.On("Full", function(d)
		if asked or d.seen == Live.Updates.Version then
			return
		end
		asked = true
		task.delay(5, function()
			if d.bestStage == 0 and d.rebirths == 0 then
				State.Request("SeenNews") -- old news mean nothing to somebody who has just come
				return
			end
			while State.guided or State.casting or Menus.current do -- the film about the aim of the game goes first
				task.wait(1)
			end
			if not Menus.current and not State.stage and not me:GetAttribute("InDuel") and not me:GetAttribute("InTitan") then
				Menus.Open("Season", 3)
			end
		end)
	end)
end

return Menus5
