-- Client.HudPhone (ModuleScript)
-- The screen while playing, the same on a phone and on a PC (there with the letters of the keys): who fights beside you opens the
-- menu, five signs, one quest, Chi and health, the round buttons. In a fight the signs are gone.
local Players = game:GetService("Players")

local K = require(script.Parent.UIKit)
local State = require(script.Parent.State)
local Hud = require(script.Parent.Hud)
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Menus = require(script.Parent.Menus)
local Config = require(game:GetService("ReplicatedStorage").Shared.Config)
local Format = require(game:GetService("ReplicatedStorage").Shared.Format)
local Combat = require(script.Parent.Combat)
local new, C = K.new, K.C
local me = Players.LocalPlayer

local HudPhone = {}
function HudPhone.Isle() end

function HudPhone.Start()
	local ui, root = Hud.ui, Hud.root
	ui.toastMost = 2 -- never more than two lines of news at once

	local white, MID = Color3.new(1, 1, 1), Vector2.new(0.5, 0.5)
	local function u2(a, b, c, d)
		return UDim2.new(a, b, c, d)
	end
	local function naked(f) -- no plate, no edge, no shade
		f.BackgroundTransparency = 1
		for _, o in ipairs(f:GetChildren()) do
			if o:IsA("UIStroke") or o:IsA("UIGradient") then
				o:Destroy()
			end
		end
	end
	local fightRow, admin = root:FindFirstChild("FightRow"), root:FindFirstChild("AdminButton")
	-- what used to stand on the screen lies in here now, out of sight: the badges on it still tell when there is something to do
	local shelf = new("Frame", { Name = "Shelf", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false, Parent = root })
	for _, f in ipairs({ ui.dockF, ui.utilRow, ui.bag, ui.store, fightRow, admin, ui.coinPill, ui.pearlPill, ui.surgeRow }) do
		f.Parent = shelf
	end
	local function lit(id)
		local d = ui.dock[id] or ui.util[id]
		if d then
			return d.badge.Visible
		end
		local b = fightRow:FindFirstChild(id)
		return b ~= nil and b:FindFirstChild("Badge") ~= nil and b.Badge.Visible
	end
	local function dot(b, pos)
		local f = K.art(b, "disc", UDim2.fromOffset(20, 20), pos, MID, white, 0, 6)
		f.Name, f.Visible = "Dot", false
		K.art(f, "disc", UDim2.fromOffset(14, 14), UDim2.fromScale(0.5, 0.5), MID, Color3.fromRGB(255, 62, 84))
		return f
	end
	-- the letter that does the same on a keyboard
	local function letter(b, id, pos)
		local k = not K.isTouch() and (ui.dock[id] and ui.dock[id].key or id == "Admin" and "K")
		if k then
			local f = K.wear(K.art(b, "disc", UDim2.fromOffset(24, 24), pos, MID, nil, 0, 5), "ImageColor3", "ink")
			K.label(f, k, 14, u2(0, 0, 0, 0), u2(1, 0, 1, 0), white, nil, 0)
		end
	end
	local function open(b, id, pic)
		K.press(b, function()
			Menus.from = pic
			if id == "Bag" then
				State.Emit("OpenMenu", "Forge", "bag")
			else
				State.Emit("OpenMenu", id)
			end
		end)
	end

	-- THE MENU: five wide strokes painted over the left of the world, on them who plays and where one can go -----------------
	local w = Menus.Window("All", "", "Quests", C.blue, UDim2.fromScale(1, 1))
	w.frame.Position = UDim2.fromScale(0.5, 0.5)
	w.headless, w.own, w.head.Visible, w.dome.box.Visible, w.back.BackgroundTransparency = true, true, false, false, 1
	w.low.Visible = false
	w.shade.UIGradient.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(0.5, 0.5), NumberSequenceKeypoint.new(1, 0.86) })
	w.body.Position, w.body.Size = UDim2.new(), UDim2.fromScale(1, 1)
	local strokes = {}
	for i, s in ipairs({ { 884, 0.06, "ink", -1.4 }, { 822, 0.28, "ink", 1.1 }, { 866, 0.5, "ink", -0.8 }, { 806, 0.72, "ink", 1.4 }, { 850, 0.94, "ink", -1.2 } }) do
		local b = K.wear(K.art(w.body, "band", u2(0, s[1], 0.31, 0), u2(0, -70, s[2], 0), Vector2.new(0, 0.5), nil, 0.03, 0), "ImageColor3", s[3])
		b.Rotation = s[4]
		strokes[i] = b
	end
	local sheet = new("Frame", { Name = "Sheet", BackgroundTransparency = 1, Size = u2(0, 760, 1, 0), Parent = w.body })
	-- who plays: a stroke in the strong colour of the sky, the guardian steps out of it
	local card = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(730, 150), Position = UDim2.fromOffset(26, 14), Parent = sheet })
	K.wear(K.art(card, "band", UDim2.fromOffset(800, 170), u2(0, -96, 0.5, 6), Vector2.new(0, 0.5), nil, 0, 0), "ImageColor3", "main").Rotation = -1.5
	local sun = K.wear(K.art(card, "blot2", UDim2.fromOffset(236, 236), u2(0, 566, 0.5, 6), MID, nil, 0, 0), "ImageColor3", "glow")
	local face = K.viewport(card, nil, UDim2.fromOffset(330, 330), UDim2.fromOffset(566, -60), Vector2.new(0.5, 0), { side = 0.35, zoom = 1 })
	-- he rises from behind a stroke of ink
	local clip = new("Frame", { BackgroundTransparency = 1, ClipsDescendants = true, Size = u2(1, 200, 0, 250), Position = UDim2.fromOffset(0, -60), Parent = card })
	face.frame.Parent, face.frame.Position = clip, UDim2.fromOffset(566, 14)
	K.wear(K.art(card, "band", UDim2.fromOffset(960, 116), u2(0, -110, 0, 184), Vector2.new(0, 0.5), nil, 0, 2), "ImageColor3", "ink").Rotation = 1
	local who = K.label(card, me.DisplayName, 34, UDim2.fromOffset(18, 22), UDim2.fromOffset(420, 42), nil, Enum.TextXAlignment.Left, 2)
	who.TextWrapped = false
	local rank = K.label(card, "", 20, UDim2.fromOffset(18, 62), UDim2.fromOffset(420, 26), white, Enum.TextXAlignment.Left, 2)
	local road = K.vital(card, 330, 13, UDim2.fromOffset(18, 98), C.gold)
	local roadL = K.label(card, "", 17, UDim2.fromOffset(18, 114), UDim2.fromOffset(330, 22), white, Enum.TextXAlignment.Left, 2)
	local HUES = { Color3.fromRGB(255, 104, 120), Color3.fromRGB(255, 176, 46), Color3.fromRGB(58, 160, 255), Color3.fromRGB(62, 206, 138), Color3.fromRGB(164, 104, 255) }
	local cells = {}
	for i, t in ipairs({
		{ "Guardians", "Guardians", "Guardians", 0, 3 }, { "Awaken", "Awaken", "Awaken", 0, 5 }, { "Bag", "Bag", "Bag", 1, 2 }, { "Realms", "Islands", "Realms", 0, 4 },
		{ "Techniques", "Techniques", "Techniques", 2, 5 }, { "Beasts", "Beasts", "Beasts", 2, 1 }, { "Summons", "Summons", "Summons", 3, 3 }, { "Forge", "Forging", "Forge", 3, 2 },
		{ "Quests", "Quests", "Quests", 1, 4 }, { "Daily", "Daily", "Daily", 1, 1 }, { "Gifts", "Gifts", "Gifts", 1, 2 }, { "Banner", "Summon", "Summon", 3, 5 },
		{ "Talismans", "Status", "Status", 1, 3 }, { "Rebirth", "Rebirth", "Rebirth", 4, 4 }, { "Party", "Party", "Party", 1, 1 }, { "Store", "Store", "Store", 3, 2 },
	}) do
		local col, line = (i - 1) % 4, (i - 1) // 4
		local b = new("TextButton", { Name = t[1], Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromOffset(150, 106), Position = UDim2.fromOffset(18 + col * 180 + line % 2 * 14, 184 + line * 112), Parent = sheet })
		local blot = K.art(b, i % 2 == 0 and "blot1" or "blot2", UDim2.fromOffset(104, 92), u2(0.5, 0, 0, 40), MID, HUES[t[5]], 0, 0)
		blot.Rotation = i * 67 % 360
		local g = K.icon(b, t[3], UDim2.fromOffset(84, 84), u2(0.5, 0, 0, 37), MID)
		g.Rotation = ({ -6, 4, -3, 7 })[(i + line) % 4 + 1]
		local l = K.label(b, t[2], 21, u2(0, 0, 1, -30), u2(1, 0, 0, 29), white, nil, 2)
		local d = dot(b, u2(0.5, 42, 0, 12))
		letter(b, t[1], u2(0.5, -44, 0, 14))
		open(b, t[1], g)
		cells[t[1]] = { b = b, l = l, g = g, blot = blot, tone = HUES[t[5]], dot = d, from = t[4], name = t[2] }
	end
	local money = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(320, 40), Position = u2(1, -92, 0, 20), AnchorPoint = Vector2.new(1, 0), Parent = w.body })
	w.purse.Parent, w.purse.Position, w.purse.AnchorPoint = money, UDim2.fromScale(1, 0), Vector2.new(1, 0)
	local edge = {}
	for i, t in ipairs({ { "Close", nil }, { "Season", "Season" }, { "Duel", "Duel" }, { "Codes", "Codes" }, { "Settings", "Settings" }, { "Admin", "Crown" } }) do
		local b = new("TextButton", { Name = t[1], Text = "", BackgroundTransparency = 1, Size = UDim2.fromOffset(60, 60), Position = u2(1, -48, 0, 40 + (i - 1) * 78), AnchorPoint = MID, Parent = w.body })
		K.wear(K.art(b, "disc", u2(1, 5, 1, 7), u2(0.5, 0, 0.5, 3), MID), "ImageColor3", "ink")
		K.art(b, "disc", UDim2.fromScale(1, 1), UDim2.fromScale(0.5, 0.5), MID, C.ivory)
		if t[2] then
			local pic = t[1] == "Duel" and K.duelIcon(b, 46, UDim2.fromScale(0.5, 0.5), MID) or K.icon(b, t[2], UDim2.fromOffset(52, 52), UDim2.fromScale(0.5, 0.5), MID)
			open(b, t[1], pic)
			K.label(b, t[1], 20, u2(0, -132, 0, 0), u2(0, 122, 1, 0), white, Enum.TextXAlignment.Right, 2)
			letter(b, t[1], UDim2.fromScale(0.08, 0.1))
			if ui.util[t[1]] then
				cells[t[1]] = { dot = dot(b, UDim2.fromScale(0.9, 0.12)), from = 0 }
			end
		else
			K.glyph(b, "x", 34, UDim2.fromScale(0.5, 0.5), MID, Color3.fromRGB(255, 86, 96))
			K.press(b, Menus.Close)
		end
		edge[i] = b
	end
	local crown = edge[6]

	-- THE SCREEN ------------------------------------------------------------------------------------------------------------
	-- top left who fights beside you: his face in a ring of the brush opens the menu
	local home = new("TextButton", { Name = "Menu", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromOffset(84, 84), Position = UDim2.fromOffset(16, 72), Parent = root })
	local hoop = K.wear(K.art(home, "ring", UDim2.fromScale(1.5, 1.5), UDim2.fromScale(0.5, 0.5), MID, nil, 0, 0), "ImageColor3", "main")
	K.art(home, "disc", UDim2.fromScale(0.95, 0.95), UDim2.fromScale(0.5, 0.5), MID, white)
	local round = new("Frame", { BackgroundColor3 = white, ClipsDescendants = true, Size = UDim2.fromScale(0.84, 0.84), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = MID, Parent = home })
	K.round(round)
	local wash = new("UIGradient", { Rotation = 70, Parent = round })
	local look = K.viewport(round, nil, UDim2.fromOffset(122, 122), u2(0.5, 0, 0, 0), Vector2.new(0.5, 0), { side = 0.35, zoom = 1.02 })
	K.round(look.frame)
	local more = K.art(home, "disc", UDim2.fromOffset(32, 32), UDim2.fromScale(0.9, 0.88), MID, C.ivory, 0, 4)
	K.glyph(more, "list", 22, UDim2.fromScale(0.5, 0.5), MID, C.slate)
	open(home, "All")
	local tiles = { All = { b = home, dot = dot(home, u2(1, -8, 0, 8)) } }
	for i, t in ipairs({ { "Guardians", "Guardians" }, { "Bag", "Bag" }, { "Quests", "Quests" }, { "Realms", "Realms" }, { "Banner", "Summon" } }) do
		local b = new("TextButton", { Name = "Tile_" .. t[1], Text = "", BackgroundTransparency = 1, Size = UDim2.fromOffset(70, 68), Position = u2(1, -14 - (i - 1) * 78, 0, 10), AnchorPoint = Vector2.new(1, 0), Parent = root })
		local shade = K.icon(b, t[2], UDim2.fromOffset(70, 70), u2(0.5, 2, 0.5, 5), MID)
		shade.ImageColor3, shade.ImageTransparency = Color3.new(), 0.72
		local pic = K.icon(b, t[2], UDim2.fromOffset(70, 70), UDim2.fromScale(0.5, 0.5), MID)
		pic.Rotation, shade.Rotation = i % 2 == 0 and 4 or -4, i % 2 == 0 and 4 or -4
		open(b, t[1], pic)
		tiles[t[1]] = { b = b, dot = dot(b, u2(1, -8, 0, 10)) }
		letter(b, t[1], u2(0, 6, 0, 10))
	end
	-- the quest on a stroke of ink
	naked(ui.goal)
	ui.goal.AnchorPoint, ui.goal.Position, ui.goal.Size = Vector2.zero, UDim2.fromOffset(18, 176), UDim2.fromOffset(316, 60)
	ui.goalIcon.Visible = false
	K.wear(K.art(ui.goal, "band", UDim2.fromOffset(410, 78), u2(0, -64, 0.5, 0), Vector2.new(0, 0.5), nil, 0.16, 0), "ImageColor3", "ink").Rotation = -1
	K.icon(ui.goal, "Quests", UDim2.fromOffset(52, 52), u2(0, 16, 0.5, 0), MID).Rotation = -9
	ui.goalText.Position, ui.goalText.Size = UDim2.fromOffset(48, 5), UDim2.fromOffset(250, 28)
	ui.goalText:FindFirstChildOfClass("UITextSizeConstraint").MaxTextSize = 21
	ui.goalBar.back.BackgroundTransparency, ui.goalBar.back.Position, ui.goalBar.back.Size = 1, UDim2.fromOffset(48, 32), UDim2.fromOffset(250, 21)
	ui.goalBar.fill.Visible = false
	ui.goalBarL.TextXAlignment, ui.goalBarL.TextSize = Enum.TextXAlignment.Left, 17
	K.wear(ui.goalBarL, "TextColor3", "glow", 0.2)
	ui.goalHead.Visible = false
	ui.side.Position = u2(1, -16, 0, 90)
	-- below, in the middle: Chi, health in one stroke with the level at its head, the road to the next level as a hair
	ui.mult.Visible = false
	for _, l in ipairs(ui.bottomF:GetChildren()) do
		if l:IsA("ImageLabel") then
			l.Visible = false -- the star
		end
	end
	ui.ultArt.frame.Visible = false
	ui.bottomF.Size = UDim2.fromOffset(460, 96)
	ui.hpL.TextSize = 17
	ui.xp.back.Size, ui.xp.back.Position = UDim2.fromOffset(326, 6), u2(0.5, 14, 0, 87)
	ui.xp.fill.Parent.Size, ui.xp.fill.Parent.Position = UDim2.fromScale(1, 1), UDim2.new()
	ui.xpL.Visible = false
	local seal = K.wear(K.art(ui.bottomF, "blot1", UDim2.fromOffset(74, 74), u2(0.5, -196, 0, 72), MID, nil, 0, 3), "ImageColor3", "main")
	ui.lvl.Parent = ui.bottomF
	ui.lvl.Position, ui.lvl.Size, ui.lvl.TextSize, ui.lvl.TextXAlignment, ui.lvl.ZIndex = u2(0.5, -226, 0, 56), UDim2.fromOffset(60, 32), 27, Enum.TextXAlignment.Center, 4
	ui.toastMost = 1
	ui.toasts.Position = u2(0.5, 0, 0, 262)
	-- strikes by itself, once that is earned: at the end of the health
	local auto = new("TextButton", { Name = "Auto", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromOffset(46, 46), Position = u2(0.5, 236, 0, 70), AnchorPoint = MID, Visible = false, ZIndex = 5, Parent = ui.bottomF })
	K.wear(K.art(auto, "disc", u2(1, 5, 1, 7), u2(0.5, 0, 0.5, 2), MID, nil, 0, 0), "ImageColor3", "ink")
	local autoDisc = K.art(auto, "disc", UDim2.fromScale(1, 1), UDim2.fromScale(0.5, 0.5), MID, C.ivory, 0, 0)
	local autoPic = K.icon(auto, "Auto", UDim2.fromOffset(38, 38), UDim2.fromScale(0.5, 0.5), MID)
	K.press(auto, ui.swing)
	-- a gift of Chi lies ready beside him
	local boost = new("TextButton", { Name = "Boost", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromOffset(216, 54), Position = u2(0.5, 150, 0.5, 30), Visible = false, Parent = root })
	K.wear(K.cut(boost, "pill", u2(1, 6, 1, 6), u2(0.5, 0, 0.5, 3), MID), "ImageColor3", "ink")
	K.cut(boost, "pill", UDim2.fromScale(1, 1), nil, nil, C.green)
	local egg = K.icon(boost, "Chi", UDim2.fromOffset(66, 66), u2(0, 20, 0.5, -3), MID)
	local boostL = K.label(boost, "", 22, u2(0, 54, 0, 0), u2(1, -66, 1, -2), white, Enum.TextXAlignment.Left, 2)
	K.press(boost, function()
		K.burst(egg, 54, C.gold)
		for i = #ui.surge, 1, -1 do
			if string.sub(ui.surge[i].b.label.Text, 1, 1) == "+" then
				State.Request("Surge", i)
				return
			end
		end
	end)
	-- the round buttons: a disc in the colour of the skill, ink around it, a ring drawn with the brush
	local SIGN = { M1 = "cut", V = "guard", C = "dash3", Z = "spirit", F = "paw" }
	local TONE = { M1 = Color3.fromRGB(255, 112, 78), V = Color3.fromRGB(66, 156, 255), C = Color3.fromRGB(70, 206, 142), Z = Color3.fromRGB(46, 198, 214), F = Color3.fromRGB(255, 164, 44) }
	for a, s in pairs(ui.skills) do
		local b = s.button
		naked(b)
		local px = b.Size.X.Offset
		K.wear(K.art(b, "disc", u2(1, 7, 1, 9), u2(0.5, 0, 0.5, 3), MID, nil, 0, 0), "ImageColor3", "ink")
		local disc = K.art(b, "disc", UDim2.fromScale(1, 1), UDim2.fromScale(0.5, 0.5), MID, TONE[a] or C.purple, 0, 0)
		K.gradient(disc, white, Color3.fromRGB(180, 150, 220))
		local loop = K.art(b, "ring", UDim2.fromScale(1.02, 1.02), UDim2.fromScale(0.5, 0.5), MID, white, 0.35, 1)
		loop.Rotation = px * 31 % 360
		s.name.Visible = false
		local shade = s.art.front:Clone()
		shade.ZIndex, shade.Position, shade.Parent = 0, UDim2.new(0.5, 2, 0.5, 4), s.art.frame
		for _, o in ipairs(s.art.frame:GetChildren()) do
			if o:IsA("UIStroke") then
				o:Destroy()
			end
		end
		if SIGN[a] then
			s.art.frame.Visible = false
			local at = a == "M1" and 0.78 or 0.7
			K.wear(K.art(b, SIGN[a], UDim2.fromScale(at, at), u2(0.5, 2, 0.5, 4), MID, nil, 0.35, 2), "ImageColor3", "ink")
			K.art(b, SIGN[a], UDim2.fromScale(at, at), UDim2.fromScale(0.5, 0.5), MID, white, 0, 3)
		else
			s.art.plain = function(x1, x2, dim)
				local h, sat, v = x2:ToHSV()
				disc.ImageColor3 = dim and Color3.fromRGB(120, 108, 170) or Color3.fromHSV(h, math.clamp(sat, 0.35, 0.86), math.max(v, 0.9))
				loop.ImageColor3 = x1:Lerp(white, 0.4)
				shade.Image, shade.ImageColor3, shade.ImageTransparency = s.art.front.Image, K.mood.ink, 0.35
				shade.Size, shade.Rotation = s.art.front.Size, s.art.front.Rotation
			end
			s.art.redo()
		end
		-- ready again: light runs once around it
		s.shade:GetPropertyChangedSignal("Visible"):Connect(function()
			if not s.shade.Visible and b.Visible and not ui.hidden then
				K.burst(b, px * 0.5, loop.ImageColor3, 2)
				K.pop(loop, 0.4, 0, 0.6)
			end
		end)
	end

	-- the strokes are painted in one after the other, then he steps out, then the signs drop in from the corner
	w.come2 = function(was)
		if was and was ~= w then
			was.frame.Visible = false
		end
		w.shade.BackgroundTransparency = 1
		K.tween(w.shade, 0.3, { BackgroundTransparency = 0 })
		for i, b in ipairs(strokes) do
			K.enter(b, -980, 0, 0.36, (i - 1) * 0.035)
		end
		K.enter(card, -820, 0, 0.42, 0.1)
		K.pop(sun, 0.5, 0.24)
		K.pop(face.frame, 0.55, 0.26, 0.4)
		K.enter(who, -120, 0, 0.45, 0.24)
		K.enter(rank, -120, 0, 0.45, 0.28)
		road.set(0, true)
		K.enter(money, 0, -80, 0.4, 0.14, Enum.EasingStyle.Back)
		for i, b in ipairs(edge) do
			K.pop(b, 0.4, 0.12 + i * 0.05)
			b.Rotation = -120
			TweenService:Create(b, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0, false, 0.12 + i * 0.05), { Rotation = 0 }):Play()
		end
		for i, b in ipairs(sheet:GetChildren()) do
			if b:IsA("TextButton") then
				local n = (b.Position.X.Offset // 180) + (b.Position.Y.Offset - 184) // 112
				local c = cells[b.Name]
				K.pop(c.blot, 0.34, 0.16 + n * 0.035)
				K.pop(c.dot, 0.3, 0.42 + n * 0.035)
				K.pop(c.g, 0.42, 0.21 + n * 0.035, 1.9)
				K.fade(c.g, 0.1, 0.21 + n * 0.035)
				K.enter(c.l, 0, 26, 0.32, 0.22 + n * 0.035)
				K.fade(c.l, 0.2, 0.22 + n * 0.035)
			end
		end
	end
	w.go = function()
		K.tween(w.shade, 0.18, { BackgroundTransparency = 1 })
		K.leave(sheet, -900, 0, 0.17)
		for i, b in ipairs(strokes) do
			K.leave(b, -980, 0, 0.15 + i * 0.012)
		end
		K.leave(money, 0, -80, 0.15)
		for _, b in ipairs(edge) do
			K.tween(b:FindFirstChildOfClass("UIScale"), 0.15, { Scale = 0 })
		end
	end
	local plain = w.come2
	w.come2 = function(was)
		K.enter(sheet, 0, 0, 0.01)
		plain(was)
	end
	-- the pieces of the screen step aside for a window and come back after it
	local pieces = { { home, -160, 0 }, { ui.goal, -400, 0 }, { ui.bottomF, 0, 150 }, { ui.topF, 0, -170 }, { ui.side, 260, 0 }, { boost, 760, 0 } }
	for id, t in pairs(tiles) do
		if id ~= "All" then
			table.insert(pieces, { t.b, 0, -110 })
		end
	end
	for _, s in pairs(ui.skills) do
		table.insert(pieces, { s.button, 440, 60 })
	end
	local out = false
	State.On("Field", function(on)
		if on ~= out then
			return
		end
		out = not on
		ui.hidden, ui.popLayer.Visible = out, on
		for i, p in ipairs(pieces) do
			if on then
				K.back(p[1], 0.46, 0.06 + i % 8 * 0.022)
			else
				K.leave(p[1], p[2], p[3], 0.18)
			end
		end
	end)
	RunService.RenderStepped:Connect(function()
		if not out then
			hoop.Rotation = os.clock() * 14 % 360
		elseif w.frame.Visible then
			face.spin(math.sin(os.clock() * 0.8) * 0.2)
			sun.Rotation = os.clock() * 6 % 360
		end
		if Combat.auto then
			autoPic.Rotation = os.clock() * 120 % 360
		end
		if boost.Visible then
			egg.Rotation = math.sin(os.clock() * 5) * 7
		end
	end)

	local fight = false
	function HudPhone.Isle(on, status)
		for id, t in pairs(tiles) do
			t.b.Visible = not on or status == true and id == "All"
		end
	end
	local function step()
		local d = State.data
		if not d then
			return
		end
		fight = State.stage ~= nil or me:GetAttribute("InTitan") == true
		K.setMood(State.look and State.look.name)
		local any = false
		for id, c in pairs(cells) do
			local free = d.bestStage >= c.from
			c.dot.Visible = free and lit(id)
			any = any or c.dot.Visible and not tiles[id]
			if c.l then
				c.l.Text = free and c.name or "Island " .. c.from
				c.g.ImageColor3 = free and white or Color3.fromRGB(70, 56, 120)
				c.blot.ImageColor3 = free and c.tone or Color3.fromRGB(116, 98, 176)
			end
		end
		if not State.isle then
			for id, t in pairs(tiles) do
				t.b.Visible = not ui.dueling and (id == "All" or not fight)
				t.dot.Visible = id == "All" and any or id ~= "All" and lit(id)
			end
		end
		crown.Visible = me:GetAttribute("Admin") == true
		auto.Visible = State.playtime >= Config.AutoSwingAfter
		autoDisc.ImageColor3 = Combat.auto and C.green or C.ivory
		-- who stands beside you
		local def = Config.Guardians[Config.GuardianIndex[d.guardian]]
		if w.who ~= def.id then
			w.who = def.id
			local model = game:GetService("ReplicatedStorage").Assets.Guardians:FindFirstChild(def.look or def.id)
			face.set(model)
			look.set(model)
			wash.Color = ColorSequence.new(def.c1:Lerp(white, 0.35), def.c2)
		end
		rank.Text = "Level " .. d.level .. "    " .. def.name
		road.set(w.frame.Visible and d.bestStage / 45 or 0)
		roadL.Text = "Island " .. d.bestStage .. " of 45"
		ui.lvl.Text = tostring(d.level)
		-- the world boss says a word when it is near, not all day
		local s, left = workspace:GetAttribute("TitanState"), (workspace:GetAttribute("TitanEnd") or 0) - workspace:GetServerTimeNow()
		ui.titan.back.Visible = s ~= "countdown" or left < 60
		ui.ult.back.Visible = ui.halves[1].tap.Visible
		local gift = ""
		for i = #ui.surge, 1, -1 do
			if gift == "" and string.sub(ui.surge[i].b.label.Text, 1, 1) == "+" then
				gift = ui.surge[i].b.label.Text .. " Chi"
			end
		end
		local before = boost.Visible
		boost.Visible = gift ~= "" and not fight and not ui.dueling and not State.isle
		boostL.Text = gift
		if boost.Visible and not before and not out then
			K.enter(boost, 90, 0, 0.4)
		end
	end

	-- the size of the round buttons is the player's own wish (Settings)
	local size
	State.On("Stats", function(d)
		if size ~= d.settings.btnSize and ui.placeSkills then
			size = d.settings.btnSize
			ui.placeSkills()
		end
	end)
	step()
	task.spawn(function()
		while task.wait(0.2) do
			step()
		end
	end)
end

return HudPhone
