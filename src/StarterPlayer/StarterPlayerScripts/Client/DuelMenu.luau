-- StarterPlayer.StarterPlayerScripts.Client.DuelMenu (ModuleScript)
-- The Duel window: your rank, rivals on this server, the quick match, the ladder of Echoes and duels to watch;
-- and the card that drops in when somebody challenges you.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Format = require(ReplicatedStorage.Shared.Format)
local State = require(script.Parent.State)
local Sound = require(script.Parent.Sound)
local K = require(script.Parent.UIKit)
local Menus = require(script.Parent.Menus)
local C, new = K.C, K.new
local rgb = Color3.fromRGB
local me = Players.LocalPlayer
local D = Config.Duel

local DuelMenu = {}
local function u2(a, b, c, d)
	return UDim2.new(a, b, c, d)
end
local LEFT, RIGHT = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right

local function guardian(id)
	return Config.Guardians[Config.GuardianIndex[id] or 1]
end

local function crest(parent, id, px, pos, anchor)
	local g = guardian(id)
	local e = K.emblem(parent, K.Icons.UltArt[g.id], g.c1, g.c2, px, pos, anchor)
	K.stroke(e.frame, C.ink, 3)
	return e
end

-- A row without the picture: an emblem instead.
local function row(parent, order, color)
	local r = Menus.Row(parent, order, "", color)
	r.icon.Visible = false
	r.crest = crest(r.frame, "monk", 54, u2(0, 12, 0.5, 0), Vector2.new(0, 0.5))
	function r.face(id, dim)
		local g = guardian(id)
		r.crest.set(K.Icons.UltArt[g.id], g.c1, g.c2, dim)
	end
	return r
end

local function buildWindow()
	local w = Menus.Window("Duel", "Duel", "", rgb(206, 62, 84), UDim2.fromOffset(760, 580))
	w.icon.Visible = false
	K.duelIcon(w.head, 54, u2(0, 16, 0.5, 0), Vector2.new(0, 0.5))
	-- your rank
	local card = new("Frame", { BackgroundColor3 = C.deep, BackgroundTransparency = 0.1, Size = u2(1, 0, 0, 84), Parent = w.body })
	K.corner(card, 16)
	K.stroke(card, C.ink, 3)
	local badge = K.emblem(card, { "star", "rays" }, C.gold, C.orange, 60, u2(0, 12, 0.5, 0), Vector2.new(0, 0.5))
	K.stroke(badge.frame, C.ink, 3)
	local rankL = K.label(card, "", 26, u2(0, 86, 0, 6), u2(0.5, -86, 0, 32), nil, LEFT, 3)
	local recL = K.label(card, "", 18, u2(0.5, 0, 0, 10), u2(0.5, -16, 0, 26), C.soft, RIGHT, 2.5)
	local bar = K.bar(card, u2(1, -102, 0, 28), u2(0, 86, 0, 46), C.gold, nil, 12)
	local barL = K.label(bar.back, "", 15, u2(0, 0, 0, 0), u2(1, 0, 1, 0), nil, nil, 2)
	local pages = {}
	local function page()
		local p = new("Frame", { BackgroundTransparency = 1, Size = u2(1, 0, 1, -146), Position = u2(0, 0, 0, 146), Visible = false, Parent = w.body })
		table.insert(pages, p)
		return p
	end
	local tabs = Menus.Tabs(w, { "Rivals", "Echo Ladder", "Watch" }, { rgb(66, 140, 236), rgb(150, 100, 236), rgb(46, 172, 130) }, function(i)
		for k, p in ipairs(pages) do
			p.Visible = k == i
		end
		if State.data then
			w.refresh(State.data)
		end
	end, 200)
	tabs.Position = u2(0, 0, 0, 94)

	-- Rivals: anyone waiting, or somebody you name
	local p1 = page()
	local quick = new("Frame", { BackgroundColor3 = rgb(58, 74, 150), Size = u2(1, 0, 0, 72), Parent = p1 })
	K.corner(quick, 16)
	K.stroke(quick, C.ink, 3)
	K.gradient(quick, Color3.new(1, 1, 1), rgb(176, 182, 214))
	K.duelIcon(quick, 50, u2(0, 12, 0.5, 0), Vector2.new(0, 0.5))
	K.label(quick, "Quick Match", 25, u2(0, 78, 0, 8), u2(1, -270, 0, 30), nil, LEFT, 3)
	local quickL = K.label(quick, "", 16, u2(0, 78, 0, 40), u2(1, -270, 0, 24), C.gold, LEFT, 2)
	local quickB = K.button({ Parent = quick, Size = UDim2.fromOffset(170, 52), Position = u2(1, -12, 0.5, 0), AnchorPoint = Vector2.new(1, 0.5), Color = C.green, Text = "FIND", TextSize = 24, OnClick = function()
		State.Request("DuelQueue", me:GetAttribute("DuelQueue") == nil)
	end })
	local list = Menus.Scroll(p1, u2(1, 0, 1, -82), u2(0, 0, 0, 82))
	K.list(list, nil, 10)
	local none = K.label(list, "Nobody else is here right now.\nClimb the Echo Ladder, or invite a friend!", 22, UDim2.new(), u2(1, 0, 0, 90), C.soft, nil, 2.5)
	local rows, waiting = {}, {}
	local function rivals()
		local seen, n = {}, 0
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= me then
				n += 1
				seen[p] = true
				local r = rows[p]
				if not r then
					r = row(list, 10, C.row)
					r.title.Text = p.DisplayName
					K.press(r.btn.frame, function()
						if State.Request("DuelAsk", p.UserId) then
							waiting[p] = os.clock() + D.askTime
							State.Emit("Toast", "Challenge sent to " .. p.DisplayName, "info")
							w.refresh(State.data)
						end
					end)
					rows[p] = r
				end
				local points = p:GetAttribute("DuelPoints") or 0
				local rank = Config.DuelRank(points)
				r.face(p:GetAttribute("Guardian") or "monk")
				r.sub.Text = rank.name .. "   " .. points .. " points"
				r.sub.TextColor3 = rank.c
				local busy = p:GetAttribute("InDuel") or p:GetAttribute("InTitan")
				local asked = (waiting[p] or 0) > os.clock()
				r.btn.set(busy and "BUSY" or asked and "SENT" or "DUEL", (busy or asked) and C.grey or C.red)
				r.frame.LayoutOrder = busy and 20000 or 10000 - math.min(9000, points)
			end
		end
		for p, r in pairs(rows) do
			if not seen[p] then
				r.frame:Destroy()
				rows[p] = nil
			end
		end
		none.Visible = n == 0
	end

	-- The ladder
	local p2 = page()
	K.label(p2, "Every guardian left an Echo that fights by itself. Beat one to wake the next.", 17, u2(0, 4, 0, 0), u2(1, -8, 0, 24), C.soft, nil, 2)
	local ladder = Menus.Scroll(p2, u2(1, 0, 1, -30), u2(0, 0, 0, 30))
	K.list(ladder, nil, 10)
	local steps = {}
	for i, e in ipairs(D.echoes) do
		local r = row(ladder, i, C.row)
		r.title.Text = i .. ". " .. e.name
		K.press(r.btn.frame, function()
			State.Request("DuelEcho", i)
		end)
		steps[i] = r
	end

	-- Duels going on
	local p3 = page()
	local live = {}
	K.list(p3, nil, 10)
	local quiet = K.label(p3, "No duels are being fought right now.", 22, UDim2.new(), u2(1, 0, 0, 90), C.soft, nil, 2.5)
	quiet.LayoutOrder = 9
	for i = 1, #D.arenas do
		local r = Menus.Row(p3, i, "", C.row)
		r.icon.Visible = false
		K.duelIcon(r.frame, 54, u2(0, 12, 0.5, 0), Vector2.new(0, 0.5))
		K.press(r.btn.frame, function()
			State.Request("DuelWatch", i)
		end)
		r.btn.set("WATCH", C.blue)
		live[i] = r
	end

	function w.refresh(d)
		local rank, nextUp = Config.DuelRank(d.duel.points)
		rankL.Text = rank.name
		rankL.TextColor3 = rank.c
		badge.set({ "star", "rays" }, rank.c, rank.c:Lerp(C.ink, 0.3))
		recL.Text = d.duel.wins .. " won   " .. d.duel.losses .. " lost" .. (d.duel.streak >= 2 and "   streak " .. d.duel.streak or "")
		bar.fill.BackgroundColor3 = rank.c
		bar.set(nextUp and (d.duel.points - rank.from) / (nextUp.from - rank.from) or 1)
		barL.Text = nextUp and d.duel.points .. " / " .. nextUp.from .. " points to " .. nextUp.name or d.duel.points .. " points: the highest rank"
		if w.tab == 1 then
			local since = me:GetAttribute("DuelQueue")
			quickL.Text = since and "Looking for a rival...  " .. Format.time(math.max(0, workspace:GetServerTimeNow() - since)) or "Health and power are equal: only skill counts"
			quickB.set(since and "CANCEL" or "FIND", since and C.red or C.green)
			rivals()
		elseif w.tab == 2 then
			for i, r in ipairs(steps) do
				local e = D.echoes[i]
				local beaten, open = i <= d.duel.echo, i == d.duel.echo + 1
				r.face(e.guardian, not (beaten or open))
				r.sub.Text = beaten and "Beaten. Fight it again any time" or open and "First win: +" .. D.win .. " points, +" .. e.relics .. " Relics" or "Beat " .. D.echoes[i - 1].name .. " first"
				r.sub.TextColor3 = beaten and C.green or open and C.gold or C.soft
				r.btn.set(beaten and "AGAIN" or open and "FIGHT" or "LOCKED", beaten and C.blue or open and C.red or C.grey)
			end
			if not w.placed then
				w.placed = true
				ladder.CanvasPosition = Vector2.new(0, math.max(0, d.duel.echo - 1) * 86)
			end
		else
			local any = false
			for i, r in ipairs(live) do
				local s = workspace:GetAttribute("Duel" .. i)
				local a, b, x, y = string.match(s or "", "^(.*)|(.*)|(%d+)|(%d+)$")
				r.frame.Visible = a ~= nil
				if a then
					any = true
					r.title.Text = a .. "  vs  " .. b
					r.sub.Text = x .. " : " .. y .. "   Arena " .. i
				end
			end
			quiet.Visible = not any
		end
	end
	w.pick(1)
	-- keep the list, the queue clock and the live duels fresh while the window is open
	task.spawn(function()
		while true do
			task.wait(0.5)
			if Menus.current == w and State.data then
				w.refresh(State.data)
			end
		end
	end)
end

-- "X challenges you!"
local function buildCard()
	local root = K.root("DuelCard", 30)
	local f = K.panel(root, UDim2.fromOffset(500, 128), u2(0.5, 0, 0, -160), Vector2.new(0.5, 0))
	f.Visible = false
	f.Active = true
	local face
	local name = K.label(f, "", 25, u2(0, 90, 0, 10), u2(1, -106, 0, 30), nil, LEFT, 3)
	name.TextWrapped = false
	name.TextTruncate = Enum.TextTruncate.AtEnd
	local sub = K.label(f, "", 17, u2(0, 90, 0, 40), u2(1, -106, 0, 22), C.gold, LEFT, 2)
	local time = new("Frame", { BackgroundColor3 = C.gold, Size = u2(1, -24, 0, 5), Position = u2(0, 12, 1, -10), Parent = f })
	K.corner(time, 3)
	local current, waiting = nil, {}
	local show
	local function close()
		current = nil
		K.tween(f, 0.2, { Position = u2(0.5, 0, 0, -160) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		task.delay(0.22, function()
			if not current then
				f.Visible = false
				local nextUp = table.remove(waiting, 1)
				if nextUp and nextUp.till > os.clock() + 1 then
					show(nextUp)
				end
			end
		end)
	end
	local function answer(yes)
		local c = current
		if c then
			close()
			State.Request("DuelAnswer", c.userId, yes)
		end
	end
	K.button({ Parent = f, Size = UDim2.fromOffset(150, 44), Position = u2(0, 90, 0, 68), Color = C.green, Text = "ACCEPT", TextSize = 22, OnClick = function()
		answer(true)
	end })
	K.button({ Parent = f, Size = UDim2.fromOffset(150, 44), Position = u2(0, 252, 0, 68), Color = C.red, Text = "NO", TextSize = 22, OnClick = function()
		answer(false)
	end })
	function show(info)
		current = info
		if face then
			face.frame:Destroy()
		end
		face = crest(f, info.guardian, 62, u2(0, 14, 0.5, -4), Vector2.new(0, 0.5))
		local rank = Config.DuelRank(info.points)
		name.Text = info.name .. " challenges you!"
		sub.Text = rank.name .. "   " .. info.points .. " points"
		sub.TextColor3 = rank.c
		f.Visible = true
		f.Position = u2(0.5, 0, 0, -160)
		K.tween(f, 0.35, { Position = u2(0.5, 0, 0, 104) }, Enum.EasingStyle.Back)
		local left = info.till - os.clock()
		time.Size = u2(1, -24, 0, 5)
		K.tween(time, left, { Size = u2(0, 0, 0, 5) }, Enum.EasingStyle.Linear)
		Sound.Play("equip")
		task.delay(left, function()
			if current == info then
				close()
			end
		end)
	end
	State.On("Fx:DuelAsk", function(info)
		info.till = os.clock() + info.seconds
		if current and current.userId ~= info.userId then
			table.insert(waiting, info)
		else
			show(info)
		end
	end)
	State.On("Duel", function(on)
		if on then
			table.clear(waiting)
			if current then
				close()
			end
		end
	end)
end

function DuelMenu.Start()
	buildWindow()
	buildCard()
end

return DuelMenu
