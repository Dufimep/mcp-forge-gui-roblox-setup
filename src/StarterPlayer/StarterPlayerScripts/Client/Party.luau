-- StarterPlayer.StarterPlayerScripts.Client.Party (ModuleScript)
-- Playing together: press a player to see who they are and ask them along, the card that asks you, the friends beside
-- your dock, the marks over their heads, the Party window, and lifting somebody who was knocked down.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Config = require(ReplicatedStorage.Shared.Config)
local State = require(script.Parent.State)
local Sound = require(script.Parent.Sound)
local K = require(script.Parent.UIKit)
local Fx = require(script.Parent.Fx)
local Hud = require(script.Parent.Hud)
local Menus = require(script.Parent.Menus)
local C, new = K.C, K.new
local rgb = Color3.fromRGB
local me = Players.LocalPlayer
local P = Config.Party
local TEAL, WHITE = rgb(38, 178, 164), Color3.new(1, 1, 1)
local LEFT = Enum.TextXAlignment.Left
local MID = Vector2.new(0.5, 0.5)
local mark = K.partyIcon

local Party = { list = nil } -- list: { leader = userId, members = { { id, name, user } } }
local function u2(a, b, c, d)
	return UDim2.new(a, b, c, d)
end

local function guardian(p)
	local id = p and p:GetAttribute("Guardian")
	return Config.Guardians[Config.GuardianIndex[id or ""] or 1]
end
local function humanoid(p)
	local char = p and p.Character
	return char and char:FindFirstChildOfClass("Humanoid"), char and char:FindFirstChild("HumanoidRootPart"), char and char:FindFirstChild("Head")
end
local function together(userId)
	for _, m in ipairs(Party.list and Party.list.members or {}) do
		if m.id == userId then
			return true
		end
	end
	return false
end
local function leading()
	return Party.list ~= nil and Party.list.leader == me.UserId
end
local function busy(p)
	return p:GetAttribute("InDuel") and "In a duel" or p:GetAttribute("InTitan") and "At the world boss" or nil
end
-- Where somebody is, in a few words; and whether you could follow them there.
local function place(p)
	local island = p:GetAttribute("Island")
	if busy(p) then
		return busy(p), false
	elseif island then
		local st = Config.Stages[island]
		return "Island " .. island .. (st and "  -  " .. Config.Zones[st.zone].name or ""), true
	end
	return "In the lobby", false
end

-- A round portrait: the player's own face, in the colours of the guardian that walks with them.
local function portrait(parent, px, pos, anchor)
	local g = guardian(nil)
	local e = K.emblem(parent, { "glow" }, g.c1, g.c2, px, pos, anchor)
	local rim = K.stroke(e.frame, g.c1, 3)
	local face = new("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 3, Parent = e.frame })
	new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = face })
	local small = K.emblem(e.frame, { "star" }, g.c1, g.c2, UDim2.fromScale(0.42, 0.42), UDim2.fromScale(1.04, 1.04), Vector2.new(1, 1))
	small.frame.ZIndex = 5
	small.front.ZIndex, small.back.ZIndex = 6, 6
	K.stroke(small.frame, C.ink, 2)
	local api = { frame = e.frame, rim = rim }
	function api.set(p, userId, dim)
		local d = guardian(p)
		e.set({ "glow", "rays" }, d.c1, d.c2, dim)
		small.set(K.Icons.UltArt[d.id], d.c1, d.c2, dim)
		rim.Color = d.c1
		if api.id ~= userId then
			api.id = userId
			face.Image = userId and userId > 0 and "rbxthumb://type=AvatarHeadShot&id=" .. userId .. "&w=150&h=150" or ""
		end
		face.ImageTransparency = dim and 0.55 or 0
	end
	return api
end

local function inviteTo(p)
	if State.Request("PartyInvite", p.UserId) then
		Sound.Play("equip")
		Party.sent[p] = os.clock() + P.cool
		Party.Refresh()
		return true
	end
	return false
end
Party.sent = setmetatable({}, { __mode = "k" })
-- What the button beside a player says now: text, colour, what it does.
local function offer(p)
	if together(p.UserId) then
		local _, follow = place(p)
		if follow and p:GetAttribute("Island") ~= (State.stage and State.stage.stage) then
			return "JOIN", C.green, function()
				if State.Request("PartyFollow", p.UserId) then
					Menus.Close()
				end
			end
		end
		return "FRIEND", C.grey
	elseif Party.list and #Party.list.members >= P.most then
		return "FULL", C.grey
	elseif p:GetAttribute("Party") then
		return "IN A PARTY", C.grey
	elseif (Party.sent[p] or 0) > os.clock() then
		return "SENT", C.grey
	end
	return "INVITE", C.green, function()
		inviteTo(p)
	end
end

-- The card of a player ---------------------------------------------------------------------------------------
local card
local function buildCard()
	local root = K.root("PlayerCard", 28)
	local shade = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false, Parent = root })
	local f = K.panel(root, UDim2.fromOffset(430, 290), u2(0.5, 0, 0.5, 0), MID)
	f.Name = "Card"
	f.Visible, f.Active = false, true
	K.pattern(f, 0.95, 20)
	local scale = new("UIScale", { Parent = f })
	local top = new("Frame", { BackgroundColor3 = TEAL, Size = u2(1, 0, 0, 12), Parent = f })
	K.corner(top, 20)
	local pic = portrait(f, 104, u2(0, 20, 0, 26))
	local name = K.label(f, "", 29, u2(0, 142, 0, 24), u2(1, -204, 0, 36), nil, LEFT, 3)
	name.TextWrapped, name.TextTruncate = false, Enum.TextTruncate.AtEnd
	local sub = K.label(f, "", 18, u2(0, 142, 0, 60), u2(1, -160, 0, 22), C.gold, LEFT, 2)
	local line = K.label(f, "", 17, u2(0, 142, 0, 84), u2(1, -160, 0, 22), C.soft, LEFT, 2)
	local where = K.label(f, "", 16, u2(0, 142, 0, 107), u2(1, -160, 0, 22), C.cyan, LEFT, 2)
	card = { frame = f }
	local ask = K.button({ Parent = f, Size = UDim2.fromOffset(226, 58), Position = u2(0, 20, 0, 150), Color = C.green, Text = "", TextSize = 23, OnClick = function()
		if card.act then
			card.act()
			if card.player and not together(card.player.UserId) then
				card.close()
			end
		end
	end })
	mark(ask.face, 38, u2(0, 9, 0.5, 0), Vector2.new(0, 0.5)).ZIndex = 3
	ask.label.Size, ask.label.Position = u2(1, -62, 0.72, 0), u2(0.5, 22, 0.52, 0)
	local duel = K.button({ Parent = f, Size = UDim2.fromOffset(150, 58), Position = u2(1, -20, 0, 150), AnchorPoint = Vector2.new(1, 0), Color = C.red, Text = "DUEL", TextSize = 23, OnClick = function()
		local p = card.player
		card.close()
		if p and State.Request("DuelAsk", p.UserId) then
			State.Emit("Toast", "Challenge sent to " .. p.DisplayName, "info")
		end
	end })
	K.duelIcon(duel.face, 34, u2(0, 9, 0.5, 0), Vector2.new(0, 0.5)).ZIndex = 3
	duel.label.Size, duel.label.Position = u2(1, -56, 0.72, 0), u2(0.5, 19, 0.52, 0)
	local swap = K.button({ Parent = f, Size = u2(1, -40, 0, 56), Position = u2(0, 20, 0, 216), Color = C.gold, Text = "Trade", TextSize = 23, OnClick = function()
		local p = card.player
		card.close()
		if p and State.Request("TradeAsk", p.UserId) then
			State.Emit("Toast", "Trade offered to " .. p.DisplayName, "info")
		end
	end })
	swap.frame.Name = "Trade"
	function card.close()
		card.player = nil
		f.Visible, shade.Visible = false, false
	end
	K.button({ Parent = f, Size = UDim2.fromOffset(46, 44), Position = u2(1, -12, 0, 22), AnchorPoint = Vector2.new(1, 0), Color = C.red, Text = "X", TextSize = 24, OnClick = card.close }).frame.Name = "Close"
	shade.Activated:Connect(card.close)
	function card.refresh()
		local p = card.player
		if not p then
			return
		elseif not p.Parent then
			card.close()
			return
		end
		local g = guardian(p)
		pic.set(p, p.UserId)
		name.Text = p.DisplayName
		sub.Text = "Level " .. (p:GetAttribute("Level") or 1) .. "   Rank " .. (p:GetAttribute("Rank") or 1)
		line.Text = g.name
		line.TextColor3 = g.c1:Lerp(WHITE, 0.3)
		where.Text = together(p.UserId) and "In your party  -  " .. place(p) or (place(p))
		local text, color, act = offer(p)
		card.act = act
		ask.set(text == "INVITE" and "INVITE TO PARTY" or text == "FRIEND" and "IN YOUR PARTY" or text, color)
		duel.set("DUEL", busy(p) and C.grey or C.red)
		swap.set(p:GetAttribute("Trading") and "Trading with somebody" or "Trade", (busy(p) or p:GetAttribute("Trading")) and C.grey or C.gold)
	end
	function card.open(p)
		card.player = p
		card.refresh()
		f.Visible, shade.Visible = true, true
		scale.Scale = 0.6
		K.tween(scale, 0.22, { Scale = 1 }, Enum.EasingStyle.Back)
		Sound.Play("open", 1.15, 0.35)
	end
end
function Party.Open(p)
	if p and p ~= me and p.Parent and State.data then
		card.open(p)
	end
end

-- Only in the lobby: on an island a finger is for fighting.
local function free()
	return State.data ~= nil and not State.stage and not Menus.current and not State.wish and not me:GetAttribute("InDuel") and not me:GetAttribute("InTitan") and not card.player
end
-- Who stands under this point of the screen.
local function under(x, y)
	local cam = workspace.CurrentCamera
	local best, bd
	for _, p in ipairs(Players:GetPlayers()) do
		local _, hrp = humanoid(p)
		if p ~= me and hrp then
			local far = (hrp.Position - cam.CFrame.Position).Magnitude
			local a, on = cam:WorldToViewportPoint(hrp.Position + Vector3.new(0, 2.8, 0))
			local b = cam:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3, 0))
			if on and far < 90 then
				local tall = math.max(30, b.Y - a.Y)
				local wide = math.max(20, tall * 0.36)
				local mid = (a.Y + b.Y) / 2
				if math.abs(x - a.X) < wide and math.abs(y - mid) < tall * 0.62 and (not bd or far < bd) then
					best, bd = p, far
				end
			end
		end
	end
	return best
end
Party.Under = under

local function listen()
	local down
	UserInputService.InputBegan:Connect(function(input, processed)
		local t = input.UserInputType
		if t == Enum.UserInputType.Touch or t == Enum.UserInputType.MouseButton1 then
			down = not processed and { t = os.clock(), at = input.Position } or nil
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		local t = input.UserInputType
		if (t == Enum.UserInputType.Touch or t == Enum.UserInputType.MouseButton1) and down then
			local d = down
			down = nil
			-- a finger on the glass must mean it: short, exact, and not while walking
			local touch = t == Enum.UserInputType.Touch
			local hum = humanoid(me)
			if touch and hum and hum.MoveDirection.Magnitude > 0.05 then
				return
			end
			if os.clock() - d.t < (touch and 0.22 or 0.35) and (input.Position - d.at).Magnitude < (touch and 9 or 16) and free() then
				local inset = GuiService:GetGuiInset()
				local p = under(d.at.X + inset.X, d.at.Y + inset.Y)
				if p then
					Party.Open(p)
				end
			end
		end
	end)
end

-- The friends' rows and names can be folded away; the choice is saved. A phone starts folded: the picture comes first.
function Party.IsOpen()
	local want = State.data and State.data.settings.partyOpen
	if want == nil then
		return not K.isTouch()
	end
	return want
end

-- Marks over heads: a button to ask somebody near you, the names of your friends, and a cry for help --------------
local marks = {} -- [player] = { gui, ... }
local function buildMark(p)
	local gui = new("BillboardGui", { Name = "PartyMark", Size = UDim2.fromOffset(150, 60), StudsOffsetWorldSpace = Vector3.new(0, 4.4, 0), AlwaysOnTop = true, Active = true, ResetOnSpawn = false, LightInfluence = 0, ClipsDescendants = false, Enabled = false, Parent = me:WaitForChild("PlayerGui") })
	local m = { gui = gui }
	local chip = new("TextButton", { Name = "Ask", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromOffset(46, 46), Position = u2(0.5, 0, 0.5, 0), AnchorPoint = MID, Parent = gui })
	mark(chip, 34, UDim2.fromScale(0.5, 0.5), MID)
	local plus = new("Frame", { BackgroundColor3 = C.green, Size = UDim2.fromOffset(17, 17), Position = u2(1, -1, 0, 1), AnchorPoint = Vector2.new(1, 0), ZIndex = 6, Parent = chip })
	K.corner(plus, 9)
	K.stroke(plus, C.ink, 2)
	K.label(plus, "+", 17, u2(0, 0, 0, -1), u2(1, 0, 1, 0), nil, nil, 1.5).ZIndex = 7
	K.press(chip, function()
		Party.Open(p)
	end)
	local tag = new("Frame", { Name = "Friend", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = gui })
	m.name = K.label(tag, "", 17, u2(0, 0, 0, 12), u2(1, 0, 0, 22), rgb(150, 255, 232), nil, 2.5)
	m.name.TextWrapped = false
	local tip = new("Frame", { BackgroundColor3 = rgb(96, 240, 214), Size = UDim2.fromOffset(11, 11), Position = u2(0.5, 0, 0, 42), AnchorPoint = MID, Rotation = 45, Parent = tag })
	K.stroke(tip, C.ink, 2)
	m.chip, m.tag, m.tip = chip, tag, tip
	marks[p] = m
	return m
end
local function stepMarks(now)
	local _, mine = humanoid(me)
	local open = free()
	local names = Party.IsOpen()
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= me then
			local m = marks[p]
			local _, hrp, head = humanoid(p)
			local friend = together(p.UserId)
			local far = mine and hrp and (hrp.Position - mine.Position).Magnitude or 1e9
			local show = head ~= nil and (friend and not State.film and far < 700 and (names or p:GetAttribute("Down") == true) or not friend and open and far < 42 and not p:GetAttribute("InDuel"))
			if show and not m then
				m = buildMark(p)
			end
			if m then
				m.gui.Enabled = show
				if show then
					m.gui.Adornee = head
					m.chip.Visible, m.tag.Visible = not friend, friend
					if friend then
						local down = p:GetAttribute("Down") == true
						if m.down ~= down or m.text ~= p.DisplayName then
							m.down, m.text = down, p.DisplayName
							m.name.Text = down and "LIFT " .. p.DisplayName .. "!" or p.DisplayName
							m.name.TextColor3 = down and rgb(255, 120, 110) or rgb(150, 255, 232)
							m.tip.BackgroundColor3 = down and rgb(255, 92, 92) or rgb(96, 240, 214)
						end
						m.tip.Position = u2(0.5, 0, 0, 42 + (down and math.sin(now * 9) * 4 or 0))
					end
				end
			end
		end
	end
	for p, m in pairs(marks) do
		if not p.Parent then
			m.gui:Destroy()
			marks[p] = nil
		end
	end
end

-- "X invites you" and "X set out" --------------------------------------------------------------------------------
local function buildAsk()
	local root = K.root("PartyCard", 31)
	local f = K.panel(root, UDim2.fromOffset(540, 140), u2(0.5, 0, 0, -170), Vector2.new(0.5, 0))
	f.Name = "Ask"
	f.Visible, f.Active = false, true
	K.pattern(f, 0.95, 20)
	K.stroke(f, TEAL, 4)
	local pic = portrait(f, 88, u2(0, 18, 0.5, -4), Vector2.new(0, 0.5))
	local name = K.label(f, "", 25, u2(0, 124, 0, 10), u2(1, -138, 0, 30), nil, LEFT, 3)
	name.TextWrapped, name.TextTruncate = false, Enum.TextTruncate.AtEnd
	local sub = K.label(f, "", 16, u2(0, 124, 0, 41), u2(1, -138, 0, 22), rgb(150, 255, 232), LEFT, 2)
	local time = new("Frame", { BackgroundColor3 = TEAL, Size = u2(1, -28, 0, 5), Position = u2(0, 14, 1, -10), Parent = f })
	K.corner(time, 3)
	local current, waiting = nil, {}
	local show
	local function close()
		current = nil
		K.tween(f, 0.2, { Position = u2(0.5, 0, 0, -170) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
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
		if not c then
			return
		end
		close()
		if c.trade then
			State.Request("TradeAnswer", c.id, yes)
		elseif c.island then
			if yes and State.Request("PartyFollow", c.id) then
				Menus.Close()
			end
		else
			State.Request("PartyAnswer", c.id, yes)
		end
	end
	local yes = K.button({ Parent = f, Size = UDim2.fromOffset(190, 50), Position = u2(0, 124, 0, 70), Color = C.green, Text = "JOIN", TextSize = 24, OnClick = function()
		answer(true)
	end })
	yes.frame.Name = "Yes"
	K.button({ Parent = f, Size = UDim2.fromOffset(150, 50), Position = u2(0, 328, 0, 70), Color = C.red, Text = "NOT NOW", TextSize = 21, OnClick = function()
		answer(false)
	end }).frame.Name = "No"
	function show(info)
		current = info
		pic.set(Players:GetPlayerByUserId(info.id), info.id)
		if info.trade then
			name.Text = info.name .. " wants to trade!"
			sub.Text = "Weapons, jewels, ores and potions"
		elseif info.island then
			local st = Config.Stages[info.island]
			name.Text = info.name .. " set out!"
			sub.Text = "Island " .. info.island .. "  -  " .. Config.Zones[st.zone].name
		else
			name.Text = info.name .. " invites you!"
			sub.Text = "Join the party: +" .. math.floor(P.bonus * 100 + 0.5) .. "% Chi and Coins per friend"
		end
		yes.set(info.trade and "TRADE" or info.island and "GO THERE" or "JOIN")
		f.Visible = true
		f.Position = u2(0.5, 0, 0, -170)
		K.tween(f, 0.35, { Position = u2(0.5, 0, 0, 96) }, Enum.EasingStyle.Back)
		local left = info.till - os.clock()
		time.Size = u2(1, -28, 0, 5)
		K.tween(time, left, { Size = u2(0, 0, 0, 5) }, Enum.EasingStyle.Linear)
		Sound.Play("unlock", 1.2, 0.4)
		task.delay(left, function()
			if current == info then
				close()
			end
		end)
	end
	local function come(info)
		info.till = os.clock() + info.seconds
		if info.island and Menus.current == Menus.windows.Party then
			return -- the window shows it already
		end
		if current and (current.id ~= info.id or (current.island ~= nil) ~= (info.island ~= nil) or current.trade ~= info.trade) then
			table.insert(waiting, info)
		else
			show(info)
		end
	end
	State.On("OpenMenu", function(name)
		if name == "Party" and current and current.island then
			close()
		end
	end)
	State.On("Fx:PartyAsk", come)
	State.On("Fx:TradeAsk", function(info)
		info.trade = true
		come(info)
	end)
	State.On("Fx:Trade", function(x)
		if x and current and current.trade then
			close()
		end
	end)
	State.On("Fx:PartyCall", come)
	State.On("Party", function(list)
		-- answered another way
		if current and not current.trade and (current.island == nil) == (list ~= nil) then
			close()
		end
		table.clear(waiting)
	end)
	State.On("Duel", function(on)
		if on and current then
			table.clear(waiting)
			close()
		end
	end)
	State.On("Stage", function()
		if current and current.island then
			close()
		end
	end)
end

-- Your friends, beside the dock --------------------------------------------------------------------------------
local frame
local function buildFrame()
	local root = K.root("PartyFrame", 0) -- under the HUD: big news may pass over it
	local f = new("Frame", { Name = "Friends", BackgroundTransparency = 1, Size = UDim2.fromOffset(226, 200), Position = UDim2.fromOffset(262, 156), Visible = false, Parent = root })
	local head = new("TextButton", { Name = "Head", Text = "", AutoButtonColor = false, BackgroundColor3 = TEAL, Size = UDim2.fromOffset(150, 30), Parent = f })
	K.corner(head, 15)
	K.stroke(head, C.ink, 2.5)
	K.gradient(head, WHITE, rgb(176, 190, 204))
	mark(head, 30, u2(0, -4, 0.5, 0), Vector2.new(0, 0.5))
	local count = K.label(head, "Party", 17, u2(0, 32, 0, 0), u2(1, -62, 1, 0), nil, LEFT, 2.5)
	count.TextWrapped = false
	local fold = new("Frame", { Name = "Fold", BackgroundColor3 = C.ink, BackgroundTransparency = 0.35, Size = UDim2.fromOffset(22, 22), Position = u2(1, -4, 0.5, 0), AnchorPoint = Vector2.new(1, 0.5), Parent = head })
	K.round(fold)
	local bar1 = new("Frame", { BackgroundColor3 = WHITE, Size = UDim2.fromOffset(11, 3), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = MID, Parent = fold })
	local bar2 = new("Frame", { BackgroundColor3 = WHITE, Size = UDim2.fromOffset(3, 11), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = MID, Parent = fold })
	K.corner(bar1, 2)
	K.corner(bar2, 2)
	-- a bigger place to hit than what is seen
	local hit = new("TextButton", { Name = "Hit", Text = "", BackgroundTransparency = 1, Size = u2(1, 16, 1, 14), Position = u2(0, -8, 0, -7), Parent = head })
	hit.Activated:Connect(function()
		local on = not Party.IsOpen()
		State.data.settings.partyOpen = on -- at once here; the server keeps it
		Sound.Play("click")
		task.spawn(State.Request, "Setting", "partyOpen", on)
		frame.refresh()
	end)
	local rows = {}
	for i = 1, P.most - 1 do
		local r = new("TextButton", { Name = "Friend" .. i, Text = "", AutoButtonColor = false, BackgroundColor3 = C.deep, BackgroundTransparency = 0.14, Size = UDim2.fromOffset(222, 60), Position = UDim2.fromOffset(0, 38 + (i - 1) * 68), Parent = f })
		K.corner(r, 16)
		local rim = K.stroke(r, C.ink, 2.5)
		local pic = portrait(r, 46, u2(0, 7, 0.5, 0), Vector2.new(0, 0.5))
		local name = K.label(r, "", 17, u2(0, 62, 0, 3), u2(1, -70, 0, 22), nil, LEFT, 2.5)
		name.TextWrapped, name.TextTruncate = false, Enum.TextTruncate.AtEnd
		local crown = K.label(r, "LEADER", 11, u2(1, -58, 0, 5), UDim2.fromOffset(52, 16), C.gold, nil, 2)
		local bar = K.bar(r, u2(1, -72, 0, 15), u2(0, 62, 0, 25), C.green, nil, 8)
		local note = K.label(r, "", 13, u2(0, 62, 0, 41), u2(1, -68, 0, 17), C.soft, LEFT, 1.5)
		note.TextWrapped, note.TextTruncate = false, Enum.TextTruncate.AtEnd
		local go = K.button({ Parent = r, Size = UDim2.fromOffset(74, 44), Position = u2(1, 8, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), Color = C.green, Text = "JOIN", TextSize = 19, OnClick = function()
			local p = rows[i].player
			if p then
				State.Request("PartyFollow", p.UserId)
			end
		end })
		K.press(r, function()
			if rows[i].player and not State.stage then
				Party.Open(rows[i].player)
			end
		end, true)
		rows[i] = { f = r, pic = pic, name = name, crown = crown, bar = bar, note = note, go = go, rim = rim }
	end
	frame = { f = f, rows = rows }
	function frame.refresh()
		local list = Party.list
		f.Visible = list ~= nil and not me:GetAttribute("InDuel") and not me:GetAttribute("Down") and not State.wish
		if not f.Visible then
			return
		end
		local open = Party.IsOpen()
		count.Text = (open and "Party " or "") .. #list.members .. " / " .. P.most
		head.Size = UDim2.fromOffset(open and 150 or 104, 30)
		bar2.Visible = not open
		local help = false
		local i = 0
		for _, m in ipairs(list.members) do
			local p = m.id ~= me.UserId and Players:GetPlayerByUserId(m.id)
			if p then
				i += 1
				local r = rows[i]
				r.player = p
				local hum = humanoid(p)
				local down = p:GetAttribute("Down") == true
				help = help or down
				r.f.Visible = open
				local share = hum and hum.MaxHealth > 0 and hum.Health / hum.MaxHealth or 0
				r.pic.set(p, m.id, down)
				r.name.Text = m.name
				r.crown.Visible = m.id == list.leader
				r.name.Size = u2(1, m.id == list.leader and -122 or -70, 0, 22)
				r.bar.set(down and 0 or share)
				r.bar.fill.BackgroundColor3 = share < 0.3 and C.red or share < 0.6 and C.orange or C.green
				r.rim.Color = down and C.red or C.ink
				local text, follow = place(p)
				local here = State.stage and State.stage.stage == p:GetAttribute("Island")
				r.note.Text = down and "DOWN! Go to them" or here and "At your side" or follow and "Island " .. p:GetAttribute("Island") or text
				r.note.TextColor3 = down and rgb(255, 140, 130) or here and rgb(150, 255, 232) or C.soft
				r.go.frame.Visible = follow and not here
			end
		end
		for k = i + 1, #rows do
			rows[k].player = nil
			rows[k].f.Visible = false
		end
		-- folded, the chip itself calls for help
		head.BackgroundColor3 = help and not open and (os.clock() % 0.6 < 0.3 and C.red or rgb(255, 150, 130)) or TEAL
	end
end

-- The Party window -------------------------------------------------------------------------------------------------
local function buildWindow()
	local w = Menus.Window("Party", "Party", "", TEAL, UDim2.fromOffset(800, 596))
	w.icon.Visible = false
	mark(w.head, 54, u2(0, 16, 0.5, 0), Vector2.new(0, 0.5))
	local slots = {}
	for i = 1, P.most do
		local f = new("Frame", { Name = "Slot" .. i, BackgroundColor3 = C.row, Size = u2(1 / 3, -10, 0, 218), Position = u2((i - 1) / 3, i == 1 and 0 or (i - 1) * 5, 0, 4), Parent = w.body })
		K.corner(f, 18)
		local rim = K.stroke(f, C.ink, 3)
		K.gradient(f, WHITE, rgb(140, 150, 196), 90)
		local pic = portrait(f, 96, u2(0.5, 0, 0, 14), Vector2.new(0.5, 0))
		local name = K.label(f, "", 22, u2(0, 8, 0, 114), u2(1, -16, 0, 28), nil, nil, 3)
		name.TextWrapped, name.TextTruncate = false, Enum.TextTruncate.AtEnd
		local sub = K.label(f, "", 15, u2(0, 8, 0, 141), u2(1, -16, 0, 20), C.gold, nil, 2)
		local lead = new("Frame", { BackgroundColor3 = C.gold, Size = UDim2.fromOffset(74, 22), Position = UDim2.fromOffset(10, 10), Parent = f })
		K.corner(lead, 11)
		K.stroke(lead, C.ink, 2)
		K.label(lead, "LEADER", 14, u2(0, 0, 0, 0), u2(1, 0, 1, 0), WHITE, nil, 2)
		local where = K.label(f, "", 15, u2(0, 8, 1, -42), u2(1, -16, 0, 22), C.soft, nil, 2)
		where.TextWrapped, where.TextTruncate = false, Enum.TextTruncate.AtEnd
		local s = { f = f, rim = rim, pic = pic, name = name, sub = sub, lead = lead, where = where }
		s.go = K.button({ Parent = f, Size = u2(1, -28, 0, 42), Position = u2(0.5, 0, 1, -10), AnchorPoint = Vector2.new(0.5, 1), Color = C.green, Text = "JOIN", TextSize = 20, OnClick = function()
			if s.act then
				s.act()
			end
		end })
		s.kick = K.button({ Parent = f, Size = UDim2.fromOffset(40, 38), Position = u2(1, -8, 0, 8), AnchorPoint = Vector2.new(1, 0), Color = C.red, Text = "X", TextSize = 19, OnClick = function()
			if s.member then
				State.Request("PartyKick", s.member.id)
			end
		end })
		-- an empty place
		s.free = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = f })
		local hole = new("Frame", { BackgroundColor3 = C.deep, BackgroundTransparency = 0.3, Size = UDim2.fromOffset(96, 96), Position = u2(0.5, 0, 0, 34), AnchorPoint = Vector2.new(0.5, 0), Parent = s.free })
		K.round(hole)
		K.stroke(hole, C.line, 3)
		K.label(hole, "+", 60, u2(0, 0, 0, -4), u2(1, 0, 1, 0), C.line, nil, 0)
		K.label(s.free, "Free place", 20, u2(0, 8, 0, 140), u2(1, -16, 0, 26), C.soft, nil, 2.5)
		K.label(s.free, "Invite somebody below", 14, u2(0, 8, 0, 166), u2(1, -16, 0, 20), C.line, nil, 1.5)
		slots[i] = s
	end
	-- what a party is good for
	local strip = new("Frame", { BackgroundColor3 = C.deep, BackgroundTransparency = 0.1, Size = u2(1, 0, 0, 40), Position = u2(0, 0, 0, 232), Parent = w.body })
	K.corner(strip, 14)
	K.stroke(strip, C.ink, 2.5)
	local pct = math.floor(P.bonus * 100 + 0.5)
	K.label(strip, "+" .. pct .. "% Chi and Coins for each friend at your side.   Foes hold out longer.   Friends can lift you up.", 16, u2(0, 12, 0, 0), u2(1, -24, 1, 0), rgb(170, 255, 236), nil, 2)
	-- and what friends from Roblox are good for
	local FR = Config.Friends
	local more = new("Frame", { Name = "Friends", BackgroundColor3 = C.deep, BackgroundTransparency = 0.1, Size = u2(1, 0, 0, 40), Position = u2(0, 0, 0, 278), Parent = w.body })
	K.corner(more, 14)
	K.stroke(more, C.gold, 2.5)
	local about = K.label(more, "", 16, u2(0, 12, 0, 0), u2(1, -24, 1, 0), rgb(255, 226, 150), nil, 2)
	local list = Menus.Scroll(w.body, u2(1, 0, 1, -392), u2(0, 0, 0, 326))
	K.list(list, nil, 8)
	local none = K.label(list, "Nobody else is on this server right now.\nInvite a friend from Roblox!", 20, UDim2.new(), u2(1, 0, 0, 84), C.soft, nil, 2.5)
	local out = K.button({ Parent = w.body, Size = UDim2.fromOffset(280, 52), Position = u2(0, 0, 1, 0), AnchorPoint = Vector2.new(0, 1), Color = C.blue, Text = "INVITE ROBLOX FRIENDS", TextSize = 19, OnClick = function()
		Hud.OpenMenu("Invite")
	end })
	out.frame.Name = "Outside"
	local leave = K.button({ Parent = w.body, Size = UDim2.fromOffset(210, 52), Position = u2(1, 0, 1, 0), AnchorPoint = Vector2.new(1, 1), Color = C.red, Text = "LEAVE PARTY", TextSize = 20, OnClick = function()
		State.Request("PartyLeave")
	end })
	leave.frame.Name = "Leave"
	local rows = {}
	function w.refresh()
		local here, got = me:GetAttribute("Friends") or 0, State.data and State.data.friends and State.data.friends.got or 0
		about.Text = "Roblox friends here: " .. (here > 0 and "+" .. math.floor(here * FR.bonus * 100 + 0.5) .. "% Chi" or "+" .. math.floor(FR.bonus * 100 + 0.5) .. "% Chi each") .. ".   New friend clears Island 1: " .. FR.seals .. " Seals for both  (" .. got .. "/" .. FR.invites .. ")"
		local members = Party.list and Party.list.members or { { id = me.UserId, name = me.DisplayName } }
		for i, s in ipairs(slots) do
			local m = members[i]
			s.member = m
			s.free.Visible = m == nil
			for _, o in ipairs({ s.pic.frame, s.name, s.sub, s.where }) do
				o.Visible = m ~= nil
			end
			s.lead.Visible = m ~= nil and Party.list ~= nil and Party.list.leader == m.id
			s.kick.frame.Visible = m ~= nil and leading() and m.id ~= me.UserId
			s.go.frame.Visible = false
			if m then
				local p = Players:GetPlayerByUserId(m.id) or m.id == me.UserId and me
				s.pic.set(p or nil, m.id)
				s.name.Text = m.name
				s.name.TextColor3 = m.id == me.UserId and rgb(170, 255, 236) or WHITE
				local g = guardian(p or nil)
				s.sub.Text = "Level " .. (p and p:GetAttribute("Level") or 1) .. "  -  " .. g.name
				s.rim.Color = m.id == me.UserId and TEAL or C.ink
				local text, color, act
				if p and p ~= me then
					text, color, act = offer(p)
				end
				s.act = act
				s.go.frame.Visible = act ~= nil
				s.where.Visible = act == nil
				s.where.Text = p and p ~= me and (place(p)) or p == me and "You" or ""
				if act then
					s.go.set("JOIN ISLAND " .. p:GetAttribute("Island"), color)
				end
			end
		end
		leave.frame.Visible = Party.list ~= nil
		local seen, n = {}, 0
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= me and not together(p.UserId) then
				n += 1
				seen[p] = true
				local r = rows[p]
				if not r then
					r = Menus.Row(list, 10, "", C.row)
					r.icon.Visible = false
					r.pic = portrait(r.frame, 54, u2(0, 12, 0.5, 0), Vector2.new(0, 0.5))
					r.trade = K.button({ Parent = r.frame, Size = UDim2.fromOffset(104, 48), Position = u2(1, -170, 0.5, 0), AnchorPoint = Vector2.new(1, 0.5), Color = C.gold, Text = "Trade", TextSize = 19, OnClick = function()
						if State.Request("TradeAsk", p.UserId) then
							State.Emit("Toast", "Trade offered to " .. p.DisplayName, "info")
						end
					end })
					r.trade.frame.Name = "Trade"
					r.title.Text = p.DisplayName
					K.press(r.btn.frame, function()
						if r.act then
							r.act()
						end
					end)
					rows[p] = r
				end
				r.pic.set(p, p.UserId)
				local g = guardian(p)
				r.sub.Text = "Level " .. (p:GetAttribute("Level") or 1) .. "  -  " .. g.name .. "  -  " .. (place(p))
				local text, color, act = offer(p)
				r.act = act
				r.btn.set(text, color)
				r.frame.LayoutOrder = act and 10 or 20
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
end

-- Lifting a friend --------------------------------------------------------------------------------------------------
local function buildLift()
	local root = K.root("PartyLift", 32)
	local bar = K.bar(root, UDim2.fromOffset(360, 34), u2(0.5, 0, 0.7, 0), rgb(96, 240, 214), MID, 16)
	bar.back.Visible = false
	local text = K.label(bar.back, "", 18, u2(0, 0, 0, 0), u2(1, 0, 1, 0), nil, nil, 2.5)
	local turn = 0
	State.On("Fx:Lift", function(seconds, name, helping)
		turn += 1
		local mine = turn
		bar.back.Visible = seconds ~= nil and seconds ~= false
		if not seconds then
			return
		end
		text.Text = helping and "Lifting " .. name .. "..." or name .. " is helping you up..."
		bar.back.Position = u2(0.5, 0, helping and 0.6 or 0.2, 0)
		bar.set(0, true)
		Fx.Run(seconds, function(a)
			if turn == mine then
				bar.set(a, true)
			end
		end, function()
			if turn == mine then
				task.wait(0.6)
				if turn == mine then
					bar.back.Visible = false
				end
			end
		end)
	end)
	State.On("Fx:Lifted", function(name)
		turn += 1
		bar.back.Visible = false
		if name then
			Hud.Announce("BACK ON YOUR FEET!", name .. " lifted you up", rgb(110, 255, 220), 1.8)
			Sound.Play("unlock", 1.1, 0.5)
		end
	end)
	State.On("Fx:LiftedUp", function(name)
		turn += 1
		bar.back.Visible = false
		State.Emit("Toast", "You lifted " .. name .. " up!", "good")
		Sound.Play("unlock", 1.1, 0.5)
	end)
end

function Party.Refresh()
	if frame then
		frame.refresh()
	end
	if card and card.player then
		card.refresh()
	end
	if Menus.current and Menus.current == Menus.windows.Party and State.data then
		Menus.current.refresh(State.data)
	end
end

function Party.Start()
	buildCard()
	buildAsk()
	buildFrame()
	buildWindow()
	buildLift()
	listen()
	State.On("Fx:Party", function(list)
		Party.list = list
		State.Emit("Party", list)
		Party.Refresh()
	end)
	State.On("Fx:PartyJoined", function(name, mine)
		Hud.Announce(mine and "YOU JOINED THE PARTY!" or name .. " JOINED!", mine and "Follow " .. name .. " or set out yourself: Realms" or "Set out together: Realms", rgb(110, 255, 220), 2.4)
		Sound.Play("levelup", 1.1, 0.5)
	end)
	local acc, far = 0, 0
	RunService.Heartbeat:Connect(function(dt)
		acc += dt
		far += dt
		if acc >= 0.1 then
			acc = 0
			stepMarks(os.clock())
			if Party.list then
				frame.refresh()
			elseif frame.f.Visible then
				frame.f.Visible = false
			end
		end
		if far >= 0.6 then
			far = 0
			Party.Refresh()
		end
	end)
end

return Party
