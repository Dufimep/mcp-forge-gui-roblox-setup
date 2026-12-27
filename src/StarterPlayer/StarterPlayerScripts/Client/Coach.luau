-- StarterPlayer.StarterPlayerScripts.Client.Coach (ModuleScript)
-- Teaches by doing. Your guardian speaks in a bubble at the top, a ring shows which button, a pillar of light shows where.
--   once: the film (Intro), then the training isle (the server leads: GuideService; here it is only shown)
--   in the lobby: whoever could do something for the first time (forge an ore, wear a jewel, ...) is led to it, step by step
--   after that: a word on every new quest, the road to the last island always in sight, and the window "How to play"
-- Nothing here ever takes a touch away from the game, except its own few buttons.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local Tutorial = require(ReplicatedStorage.Shared.Tutorial)
local Talismans = require(ReplicatedStorage.Shared.Talismans)
local Forge = require(ReplicatedStorage.Shared.Forge)
local State = require(script.Parent.State)
local Sound = require(script.Parent.Sound)
local Fx = require(script.Parent.Fx)
local BossFx = require(script.Parent.BossFx)
local World = require(script.Parent.World)
local Hud = require(script.Parent.Hud)
local HudPhone = require(script.Parent.HudPhone)
local Menus = require(script.Parent.Menus)
local Intro = require(script.Parent.Intro)
local K = require(script.Parent.UIKit)
local new, C = K.new, K.C
local me = Players.LocalPlayer
local Assets = ReplicatedStorage:WaitForChild("Assets")
local touch = K.isTouch()

local Coach = {}
local ui = {}
local LAST = #Config.Stages

local function u2(a, b, c, d)
	return UDim2.new(a, b, c, d)
end

-- What is said ---------------------------------------------------------------------------------------------------------------
local function skill(action)
	return function()
		local s = Hud.ui.skills[action]
		return s and s.button.Visible and s.button or action == "R" and Hud.ui.ult.back or nil
	end
end
-- On the way to a button inside a window: first what opens the window, then what the window itself says comes next (w.next).
local function through(window, opener, what)
	return function()
		local w = Menus.windows[window]
		if w and Menus.current == w then
			return w.next(what)
		end
		return not Menus.current and opener and Hud.root:FindFirstChild(opener, true) or nil
	end
end
-- word: the headline; line: what to do; at: which button (key: how it is called on a keyboard); spot, name: where
local SAY = {
	move = { word = "WALK TO THE LIGHT", line = touch and "Move with your left thumb, look around with your right" or "Walk with W A S D, hold the right mouse button to look around", c = C.cyan, spot = "ring", name = "Come here" },
	strike = { word = "STRIKE THE STRAW MEN", line = touch and "Tap ATTACK, or hold it. Your guardian strikes with you" or "Click, or hold the mouse button. Your guardian strikes with you", c = C.orange, at = skill("M1"), key = "CLICK" },
	train = { word = "GROW YOUR CHI", line = "Stand in the circle. The more Chi, the harder you hit", c = C.green, spot = "stones", name = "Training circle" },
	tech = { word = "USE A TECHNIQUE", line = touch and "Tap the round button. It hits many foes at once" or "Press E. It hits many foes at once", c = C.blue, at = skill("E"), key = "E" },
	dodge = { word = "RED GROUND BURNS", line = "Step out of the red circle before it fills up", c = C.red },
	fight = { word = "NOW A REAL FIGHT", line = "Beat all three. Keep moving, strike, use your technique", c = C.orange },
	wear = { word = "FOES DROP ITEMS", line = "They left a necklace! Open STATUS, then Jewels, and wear it: more damage", c = Color3.fromRGB(255, 130, 190), at = through("Talismans", "Talismans", "wear") },
	ult = { word = "YOUR ULTIMATE", line = touch and "Your Spirit bar is full. Tap the glowing button!" or "Your Spirit bar is full. Press R!", c = C.gold, at = skill("R"), key = "R" },
	awaken = { word = "UPGRADE YOUR GUARDIAN", line = "Islands pay Coins. Coins make your guardian stronger. Go to the bell", c = C.purple, spot = "altar", name = "Awakening Bell" },
	road = { word = "THE ROAD LIES OPEN", line = "Step through the gate. " .. LAST .. " islands, and the Void Throne at the end", c = C.gold, spot = "gate", name = "Start the road" },
}
-- the same for the quests in the lobby
local QUEST = {
	{ line = touch and "Tap ATTACK. Every blow gives Chi" or "Click to strike. Every blow gives Chi", at = skill("M1"), key = "CLICK" },
	{ line = "Follow the arrows and stand in the circle of the straw men" },
	{ line = touch and "Tap the round button next to ATTACK" or "Press E", at = skill("E"), key = "E" },
	{ line = "Follow the arrows over the bridge and beat every foe there" },
	{ line = "Islands pay Coins. With enough of them, step on the shrine of the Jade Sentinel" },
	{ line = "Islands pay Coins. A Bamboo Scroll holds a summon that fights beside you" },
	{ line = "The Dojo sells techniques. Islands pay the Coins for it" },
	{ line = "Foes drop ores and cores. Take ten Bamboo Cores to the Forging Place" },
}
-- What somebody is led to in the lobby (Tutorial.Errands says when). text, hint: on the card of the quests; word, line: what the
-- guardian says; at: which button; where, name: the light; after(d): what it was good for, said once it is done
local PINK = Color3.fromRGB(255, 130, 190)
local function lines(def, d, id) -- what a forged piece adds, in words
	local out = {}
	for i, x in ipairs(Forge.Lines(def, Forge.RealmOf(def, d), Forge.Level(d, id) or 0, Forge.Quality(d, id))) do
		if i <= 3 then
			table.insert(out, Talismans.Text(x[1], x[2]))
		end
	end
	return table.concat(out, ", ")
end
local ERRAND = {
	status = { text = "Look at your Status", icon = "Status", hint = "Tap STATUS", word = function(d)
		return d.stats.talismans > 1 and "YOUR JEWELS MAKE YOU STRONG" or "THAT IS YOUR FIRST JEWEL"
	end, c = PINK, line = "Foes drop them: necklace, ring, jade. Each one makes you stronger. Tap STATUS and look", at = through("Talismans", "Talismans", "wear") },
	forge = { text = "Forge your first sword", icon = "sword", hint = "Follow the light", word = "YOUR ORE CAN BE A SWORD", c = C.orange, line = function(d)
		return "You carry " .. Tutorial.OreCount(d) .. " ores. A sword of your own adds damage. Follow the light to the Forging Place!"
	end, at = through("Forge"), where = function()
		return workspace.Map.BossArea.RelicPad.Position
	end, name = "Forging Place", after = function(d)
		local id = d.gear.weapon
		local def = Forge.Def(d, id)
		if def then
			return "YOUR FIRST " .. (def.kind and Forge.KindById[def.kind] and Forge.KindById[def.kind].name:upper() or "WEAPON") .. "!", "It adds " .. lines(def, d, id) .. ". You carry it now. Better ore makes a better one"
		end
	end },
	better = { text = "Wear something better", icon = "Necklace", hint = "Tap STATUS", word = "YOU FOUND A BETTER JEWEL", c = PINK, line = "It waits in your bag. Open STATUS, then Jewels, and tap Wear best", at = through("Talismans", "Talismans", "better"), after = function()
		return "STRONGER!", "Look there again after every island. A green dot shows where something better waits"
	end },
	level = { text = "Make a jewel stronger", icon = "Dust", hint = "Tap STATUS", word = "DUST MAKES JEWELS STRONGER", c = C.purple, line = "You have enough for one level. Open STATUS, then Jewels, and tap the golden button", at = through("Talismans", "Talismans", "level"), after = function()
		return "ONE LEVEL MORE!", "Every level adds a tenth. Break the jewels you don't need: that gives new Dust"
	end },
	hero = { text = "Train yourself", icon = "UpHealth", hint = "Tap Awaken", word = "TRAIN YOURSELF, TOO", c = C.green, line = "Coins also buy health, speed and critical hits. Open Awaken, then Hero", at = through("Awaken", "Awaken"), after = function()
		return "TOUGHER!", "Train there whenever you have Coins left. See all your numbers in STATUS"
	end },
}

-- Build ----------------------------------------------------------------------------------------------------------------------
local WIDE, HIGH = 720, 104
local function build()
	local root, gui = K.root("Coach", 12)
	ui.root, ui.gui = root, gui
	-- the bubble
	local b = new("Frame", { Name = "Bubble", BackgroundColor3 = C.navy, Size = UDim2.fromOffset(WIDE, HIGH), Position = u2(0.5, 0, 0, -150), AnchorPoint = Vector2.new(0.5, 0), Visible = false, Parent = root })
	K.corner(b, 24)
	K.stroke(b, C.ink, 4)
	K.gradient(b, Color3.new(1, 1, 1), Color3.fromRGB(184, 190, 224))
	ui.bubble = b
	ui.bubbleScale = new("UIScale", { Parent = b })
	-- whoever speaks leans out of it
	local disc = new("Frame", { Name = "Who", BackgroundColor3 = C.purple, Size = UDim2.fromOffset(116, 116), Position = u2(0, -34, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), ZIndex = 3, Parent = b })
	K.corner(disc, 58)
	K.stroke(disc, C.ink, 4)
	K.gradient(disc, Color3.new(1, 1, 1), Color3.fromRGB(150, 150, 190))
	ui.disc = disc
	ui.face = K.viewport(disc, nil, u2(1, 6, 1, 26), u2(0.5, 0, 1, 2), Vector2.new(0.5, 1), { side = 0.32, zoom = 0.86 })
	ui.face.frame.ZIndex = 4
	ui.word = K.label(b, "", 28, u2(0, 98, 0, 8), u2(1, -210, 0, 34), C.gold, Enum.TextXAlignment.Left, 3)
	ui.word.Name, ui.word.TextWrapped = "Word", false
	ui.line = K.label(b, "", 20, u2(0, 98, 0, 41), u2(1, -116, 0, 54), Color3.new(1, 1, 1), Enum.TextXAlignment.Left, 1.5, K.Body)
	ui.line.Name, ui.line.TextYAlignment = "Line", Enum.TextYAlignment.Top
	-- how far: a chip at its lower edge
	local chip = new("Frame", { Name = "Count", BackgroundColor3 = C.green, Size = UDim2.fromOffset(98, 36), Position = u2(1, -14, 0, -12), AnchorPoint = Vector2.new(1, 0), Visible = false, ZIndex = 5, Parent = b })
	K.corner(chip, 18)
	K.stroke(chip, C.ink, 3)
	ui.chip = chip
	ui.chipScale = new("UIScale", { Parent = chip })
	ui.count = K.label(chip, "", 21, u2(0, 0, 0, 0), u2(1, 0, 1, 0), nil, nil, 2.5)
	ui.count.ZIndex = 6
	-- one pearl for every lesson
	local row = new("Frame", { Name = "Lessons", BackgroundTransparency = 1, Size = u2(1, 0, 0, 16), Position = u2(0, 0, 1, -7), ZIndex = 6, Parent = b })
	K.list(row, Enum.FillDirection.Horizontal, 8, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
	ui.row, ui.pearls = row, {}
	for i = 1, #Tutorial.Lessons do
		local p = new("Frame", { BackgroundColor3 = C.deep, Size = UDim2.fromOffset(14, 14), LayoutOrder = i, Parent = row })
		K.corner(p, 7)
		K.stroke(p, C.ink, 2.5)
		ui.pearls[i] = p
	end
	-- skip
	ui.skip = K.button({ Parent = root, Size = UDim2.fromOffset(104, 46), Position = u2(1, -16, 0, 16), AnchorPoint = Vector2.new(1, 0), Color = C.grey, Text = "Skip", TextSize = 21, OnClick = function()
		if os.clock() - (ui.sure or -9) < 4 then
			State.Request("IsleLeave")
		else
			ui.sure = os.clock()
			ui.skip.set("Sure?", C.red)
			task.delay(4, function()
				ui.skip.set("Skip", C.grey)
			end)
		end
	end })
	ui.skip.frame.Name = "SkipIsle"
	ui.skip.frame.Visible = false
	-- the ring around a button, and its sign
	local ring = new("Frame", { Name = "Ring", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Visible = false, ZIndex = 20, Parent = root })
	local function hoop(t, color)
		local h = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), ZIndex = 20, Parent = ring })
		new("UICorner", { Parent = h })
		return h, new("UIStroke", { Color = color, Thickness = t, Parent = h })
	end
	ui.hoopA, ui.strokeA = hoop(6, C.gold)
	ui.hoopB, ui.strokeB = hoop(4, Color3.new(1, 1, 1))
	ui.ring = ring
	local tag = new("Frame", { Name = "Tap", BackgroundTransparency = 1, Size = UDim2.fromOffset(104, 56), AnchorPoint = Vector2.new(0.5, 1), Visible = false, ZIndex = 21, Parent = root })
	local tip = new("Frame", { BackgroundColor3 = C.gold, Size = UDim2.fromOffset(20, 20), Position = u2(0.5, 0, 0, 41), AnchorPoint = Vector2.new(0.5, 0.5), Rotation = 45, ZIndex = 21, Parent = tag })
	K.stroke(tip, C.ink, 3)
	local plate = new("Frame", { BackgroundColor3 = C.gold, Size = u2(1, 0, 0, 42), ZIndex = 22, Parent = tag })
	K.corner(plate, 14)
	K.stroke(plate, C.ink, 3)
	ui.tagL = K.label(plate, "TAP", 24, u2(0, 0, 0, 0), u2(1, 0, 1, 0), nil, nil, 3)
	ui.tagL.ZIndex = 23
	ui.tag, ui.tagTip, ui.tagPlate = tag, tip, plate
end

-- The bubble ----------------------------------------------------------------------------------------------------------------
local spoken = 0
local function speak(word, line, color, seconds)
	spoken += 1
	local n = spoken
	local id = me:GetAttribute("Guardian") or "monk"
	if ui.who ~= id then
		ui.who = id
		local def = Config.Guardians[Config.GuardianIndex[id] or 1]
		ui.face.set(Assets.Guardians:FindFirstChild(id))
		ui.disc.BackgroundColor3 = def.c1:Lerp(C.purple, 0.35)
	end
	ui.word.Text, ui.word.TextColor3 = word, color or C.gold
	ui.line.Text = line
	ui.line.MaxVisibleGraphemes = 0
	local b = ui.bubble
	if not b.Visible or b.Position.Y.Offset < 0 then
		b.Position = u2(0.5, 24, 0, -150)
	end
	ui.talking = true
	b.Visible = not ui.away
	K.tween(b, 0.42, { Position = u2(0.5, 24, 0, State.isle and 16 or ui.low or 16) }, Enum.EasingStyle.Back)
	ui.bubbleScale.Scale = 1.05
	K.tween(ui.bubbleScale, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
	local long = utf8.len(line) or #line
	Fx.Run(math.min(1.1, long * 0.018), function(a)
		if n == spoken then
			ui.line.MaxVisibleGraphemes = math.floor(long * a)
		end
	end, function()
		if n == spoken then
			ui.line.MaxVisibleGraphemes = -1
		end
	end)
	if seconds then
		task.delay(seconds, function()
			if n == spoken then
				Coach.Quiet()
			end
		end)
	end
end
function Coach.Quiet()
	spoken += 1
	ui.talking = false
	local n = spoken
	K.tween(ui.bubble, 0.3, { Position = u2(0.5, 24, 0, -150) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	task.delay(0.32, function()
		if n == spoken then
			ui.bubble.Visible = false
		end
	end)
	Coach.Point(nil)
end
Coach.Speak = speak

local function count(a, b)
	local on = b ~= nil and b > 1
	ui.chip.Visible = on
	if on then
		local text = a .. " / " .. b
		if ui.count.Text ~= text then
			ui.count.Text = text
			ui.chip.BackgroundColor3 = a >= b and C.green or C.blue
			ui.chipScale.Scale = 1.3
			K.tween(ui.chipScale, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
		end
	end
end

-- The ring -------------------------------------------------------------------------------------------------------------------
-- target: a button, or a function that finds it
function Coach.Point(target, text)
	ui.target = target
	ui.tagL.Text = text or "TAP"
	ui.tag.Size = UDim2.fromOffset(math.max(84, #ui.tagL.Text * 17 + 34), 56)
end
local function seen(o) -- is it on the screen?
	while o and not o:IsA("ScreenGui") do
		if o:IsA("GuiObject") and not o.Visible then
			return false
		end
		o = o.Parent
	end
	return o ~= nil and o.Enabled
end
local function follow()
	local t = ui.target
	if type(t) == "function" then
		t = t()
	end
	local on = t ~= nil and t.Parent ~= nil and seen(t)
	local layer = on and t:FindFirstAncestorOfClass("ScreenGui")
	on = on and (not State.casting or layer.Name == "ForgeDesk") -- (at the desk of the smithy the camera is not yours, but you choose)
	ui.ring.Visible, ui.tag.Visible = on, on
	if not on then
		return
	end
	ui.gui.DisplayOrder = math.max(12, layer.DisplayOrder + 1)
	local s = ui.root:FindFirstChildOfClass("UIScale").Scale
	local size = t.AbsoluteSize / s
	local mid = (t.AbsolutePosition + t.AbsoluteSize / 2 - ui.root.AbsolutePosition) / s
	local now = os.clock()
	local beat = 0.5 + 0.5 * math.sin(now * 6.5)
	local grow = 12 + 9 * beat
	ui.ring.Position = UDim2.fromOffset(mid.X, mid.Y)
	ui.ring.Size = UDim2.fromOffset(size.X + grow, size.Y + grow)
	local round = math.abs(size.X - size.Y) < 8 and UDim.new(0.5, 0) or UDim.new(0, 20)
	ui.hoopA.UICorner.CornerRadius, ui.hoopB.UICorner.CornerRadius = round, round
	local out = now * 0.9 % 1 -- a second ring runs outward
	ui.hoopB.Size = u2(1, 46 * out, 1, 46 * out)
	ui.strokeB.Transparency = out
	-- the sign stands above it, or below where there is no room
	local bob = 5 * math.abs(math.sin(now * 4.4))
	local above = mid.Y - size.Y / 2 > 92
	local x = math.clamp(mid.X, 60, ui.root.AbsoluteSize.X / s - 60)
	ui.tag.AnchorPoint = Vector2.new(0.5, above and 1 or 0)
	ui.tag.Position = UDim2.fromOffset(x, above and mid.Y - size.Y / 2 - 12 - bob or mid.Y + size.Y / 2 + 14 + bob)
	ui.tagTip.Position = u2(0.5, math.clamp(mid.X - x, -34, 34), 0, above and 41 or 15)
	ui.tagPlate.Position = u2(0, 0, 0, above and 0 or 14)
end

-- The training isle -----------------------------------------------------------------------------------------------------------
local lesson -- { n, a, b, can }
local function praise(word)
	BossFx.Word(word, C.green, 1.1, 0.85)
	Sound.Play("levelup", 1.15, 0.35)
end
local PRAISE = { "WELL DONE!", "STRONG!", "MORE CHI!", "WHAT A BLOW!", "TOO FAST FOR THEM!", "VICTORY!", "", "UNSTOPPABLE!", "STRONGER NOW!", "" }

local function awakenButton() -- the big button in the window of the bell; its X once that is done
	local w = Menus.windows.Awaken
	return w and Menus.current == w and w.frame:FindFirstChild("Go", true) or nil
end

local function show(n, a, b, can)
	local id = Tutorial.Lessons[n]
	local s = SAY[id]
	local fresh = not lesson or lesson.n ~= n
	lesson = { n = n, a = a, b = b, can = can }
	if fresh then
		local line = s.line
		if can == false then -- it cannot be done just now, or was done long ago
			line = id == "awaken" and "Coins from the islands make it stronger. Go to the bell and look" or id == "wear" and "Jewels make you stronger. What you wear, and what is better, stands in STATUS" or line
		end
		speak(s.word, line, s.c)
		local status = id == "wear"
		State.Emit("Isle", true, status)
		if touch then
			HudPhone.Isle(true, status)
		end
		for i, p in ipairs(ui.pearls) do
			p.BackgroundColor3 = i < n and C.green or i == n and C.gold or C.deep
			p.Size = i == n and UDim2.fromOffset(20, 20) or UDim2.fromOffset(14, 14)
		end
		local spot = s.spot and Tutorial.Isle + Tutorial.Spots[s.spot]
		World.Guide(spot, s.name)
		if id == "awaken" then
			Coach.Point(awakenButton, touch and "TAP" or "CLICK")
		elseif s.at then
			Coach.Point(s.at, touch and "TAP" or s.key)
		else
			Coach.Point(nil)
		end
		if id == "road" then
			task.delay(1.2, function()
				if State.isle and lesson and lesson.n == n then
					Menus.Open("Guide", "road")
				end
			end)
		end
	elseif id == "strike" and a >= 3 then
		Coach.Point(nil) -- that is understood
	end
	count(a, b)
end

local function isle(on, lessons)
	State.isle = on or nil
	State.guided = on and "isle" or nil
	State.Emit("Isle", on)
	if touch then
		HudPhone.Isle(on)
	end
	ui.skip.frame.Visible = on
	ui.row.Visible = on
	if on then
		lesson = nil
	else
		lesson = nil
		count()
		Coach.Quiet()
		World.Guide(nil)
		if Menus.current and (Menus.current.name == "Awaken" or Menus.current.name == "Guide" or Menus.current.name == "Talismans") then
			Menus.Close()
		end
		if State.data then
			State.Emit("Stats", State.data) -- the card of the quests wakes up
		end
	end
end

-- The window "How to play": what you do here, where it leads, and how far you are -------------------------------------------------
local TILES = {
	{ "TRAIN", "Chi", C.green, "Strike and stand in the circles. More Chi, harder blows" },
	{ "CONQUER", "Realms", C.orange, "Beat every foe of an island. It pays Coins and ores" },
	{ "UPGRADE", "Guardians", C.purple, "Awaken guardians, learn techniques, forge weapons" },
	{ "VOID THRONE", "Ult", C.red, "Again and again, until island " .. LAST .. ". That is the goal!" },
}
-- name, picture, colour, what it adds, where it comes from, the window it is used in
local THINGS = {
	{ "Ores", "o1", C.orange, "Melt them into weapons", "From every foe of the islands", "Forge", "bag" },
	{ "Weapons", "sword", C.red, "Damage plus a bonus of its own", "Forging Place: 8 ores make a sword", "Forge", "rack" },
	{ "Crowns", "Crown", C.gold, "More Chi and more health", "Forging Place, after island 3", "Forge", "rack" },
	{ "Jewels", "Necklace", PINK, "Damage, health, Chi: wear six", "From elites and bosses", "Talismans" },
	{ "Dust", "Dust", C.purple, "Makes a jewel stronger", "Break the jewels you don't need", "Talismans" },
	{ "Potions", "brew_might", C.green, "Boosts: Chi, Coins, damage", "Forging Place, page Brew", "Forge", "brew" },
	{ "Coins", "Coin", C.gold, "Awaken guardians, train yourself", "Beat islands and quests", "Awaken" },
	{ "Moon Pearls", "Pearl", C.cyan, "Call new guardians", "Quests, daily gifts and first wins", "Banner" },
}
local function buildGuide()
	local w = Menus.Window("Guide", "How to play", "Quests", C.blue, UDim2.fromOffset(880, 560))
	local main = new("Frame", { Name = "Main", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = w.body })
	local things = new("Frame", { Name = "Things", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false, Parent = w.body })
	for i, t in ipairs(TILES) do
		local f = new("Frame", { BackgroundColor3 = t[3]:Lerp(C.ink, 0.5), Size = u2(0.25, -16, 0, 236), Position = u2(0.25 * (i - 1), 8, 0, 6), Parent = main })
		K.corner(f, 20)
		K.stroke(f, C.ink, 3)
		K.gradient(f, Color3.new(1, 1, 1), Color3.fromRGB(176, 176, 204))
		K.icon(f, t[2], UDim2.fromOffset(92, 92), u2(0.5, 0, 0, 12), Vector2.new(0.5, 0))
		local h = K.label(f, t[1], 25, u2(0, 4, 0, 106), u2(1, -8, 0, 32), t[3]:Lerp(Color3.new(1, 1, 1), 0.25), nil, 3)
		h.TextScaled, h.TextWrapped = true, false
		new("UITextSizeConstraint", { MaxTextSize = 25, Parent = h })
		local l = K.label(f, t[4], 17, u2(0, 10, 0, 140), u2(1, -20, 0, 90), nil, nil, 1.5, K.Body)
		l.TextYAlignment = Enum.TextYAlignment.Top
		local num = new("Frame", { BackgroundColor3 = t[3], Size = UDim2.fromOffset(34, 34), Position = UDim2.fromOffset(-6, -6), ZIndex = 3, Parent = f })
		K.corner(num, 17)
		K.stroke(num, C.ink, 3)
		K.label(num, tostring(i), 20, u2(0, 0, 0, 0), u2(1, 0, 1, 0), nil, nil, 2.5).ZIndex = 4
	end
	-- the road
	local bar = K.bar(main, u2(1, -40, 0, 40), u2(0, 20, 0, 298), C.gold, nil, 18)
	local barL = K.label(bar.back, "", 20, u2(0, 0, 0, 0), u2(1, 0, 1, 0), nil, nil, 2.5)
	local head = K.label(main, "YOUR ROAD TO THE VOID THRONE", 21, u2(0, 24, 0, 256), u2(1, -48, 0, 34), C.gold, Enum.TextXAlignment.Left, 2.5)
	head.TextWrapped = false
	local nextL = K.label(main, "", 19, u2(0, 24, 0, 344), u2(1, -48, 0, 30), C.soft, nil, 1.5, K.Body)
	local go = K.button({ Parent = main, Size = UDim2.fromOffset(360, 66), Position = u2(0.5, 0, 1, -72), AnchorPoint = Vector2.new(0.5, 0), Color = C.green, Text = "LET'S GO!", TextSize = 32, OnClick = function()
		State.Request("IsleGo")
		Menus.Close()
	end })
	go.frame.Name = "Go"
	local items = K.button({ Parent = main, Size = UDim2.fromOffset(256, 58), Position = u2(0.5, -404, 1, -66), Color = C.green, Text = "Items", TextSize = 22, OnClick = function()
		w.things = true
		w.refresh(State.data)
	end })
	items.frame.Name = "Items"
	local film = K.button({ Parent = main, Size = UDim2.fromOffset(256, 58), Position = u2(0.5, -128, 1, -66), Color = C.purple, Text = "Watch the intro", TextSize = 22, OnClick = function()
		Menus.Close()
		task.delay(0.3, function()
			if not Coach.Film() then
				State.Emit("Toast", "Not in a fight. Try again in the lobby", "info")
			end
		end)
	end })
	film.frame.Name = "Film"
	local learn = K.button({ Parent = main, Size = UDim2.fromOffset(256, 58), Position = u2(0.5, 148, 1, -66), Color = C.orange, Text = "Training Isle", TextSize = 22, OnClick = function()
		Menus.Close()
		State.Request("IsleStart")
	end })
	learn.frame.Name = "Learn"
	-- what every item is for
	for i, t in ipairs(THINGS) do
		local f = new("TextButton", { Name = t[1], Text = "", AutoButtonColor = false, BackgroundColor3 = t[3]:Lerp(C.ink, 0.62), Size = u2(0.5, -12, 0, 92), Position = u2((i - 1) % 2 * 0.5, 6, 0, 4 + (i - 1) // 2 * 100), Parent = things })
		K.corner(f, 18)
		K.stroke(f, C.ink, 3)
		K.gradient(f, Color3.new(1, 1, 1), Color3.fromRGB(186, 186, 212))
		K.icon(f, t[2], UDim2.fromOffset(74, 74), u2(0, 8, 0.5, 0), Vector2.new(0, 0.5))
		K.label(f, t[1], 21, u2(0, 92, 0, 6), u2(1, -100, 0, 26), t[3]:Lerp(Color3.new(1, 1, 1), 0.3), Enum.TextXAlignment.Left, 2.5).TextWrapped = false
		local what = K.label(f, t[4], 18, u2(0, 92, 0, 32), u2(1, -100, 0, 24), nil, Enum.TextXAlignment.Left, 1.5, K.Body)
		local from = K.label(f, t[5], 16, u2(0, 92, 0, 58), u2(1, -100, 0, 24), C.soft, Enum.TextXAlignment.Left, 1.5, K.Body)
		what.TextWrapped, from.TextWrapped = false, false
		K.press(f, function()
			Menus.Open(t[6], t[7])
		end)
	end
	local back = K.button({ Parent = things, Size = UDim2.fromOffset(250, 58), Position = u2(0.5, 0, 1, -66), AnchorPoint = Vector2.new(0.5, 0), Color = C.blue, Text = "Back", TextSize = 24, OnClick = function()
		w.things = nil
		w.refresh(State.data)
	end })
	back.frame.Name = "Back"
	function w.refresh(d)
		w.mode, w.arg = w.arg or w.mode, nil
		local road = w.mode == "road" and State.isle ~= nil
		local page = w.things == true and not State.isle
		main.Visible, things.Visible = not page, page
		go.frame.Visible, film.frame.Visible, learn.frame.Visible, items.frame.Visible = road, not State.isle, not State.isle, not State.isle
		w.title.Text = road and "This is your road" or page and "What every item is for" or "How to play"
		local a, b = Tutorial.Road(d)
		bar.set(math.max(0.02, a / b))
		barL.Text = a .. " / " .. b .. " islands"
		local step = Tutorial.Steps[d.tutorial + 1]
		nextL.Text = a >= b and "The throne is yours. The World Tiers wait beyond it" or road and "Every island is a little stronger. Grow, then go further" or step and "Next: " .. step.text or "Next: beat island " .. a + 1 .. ". Too strong? Train and upgrade first"
		learn.set(d.guide.isle and "Training Isle" or "Training Isle  +" .. Tutorial.IslePrize.coins .. " Coins")
		learn.label.TextScaled = true
	end
	w.closed = function()
		w.mode, w.things = nil, nil
	end
end

-- The road, always in sight -----------------------------------------------------------------------------------------------------
local function buildRoad()
	local f = new("TextButton", { Name = "Road", Text = "", AutoButtonColor = false, BackgroundColor3 = C.deep, BackgroundTransparency = 0.12, Size = UDim2.fromOffset(330, 30), Position = UDim2.fromOffset(0, 42), Visible = false, Parent = Hud.ui.topF })
	K.corner(f, 12)
	K.stroke(f, C.ink, 2.5)
	ui.road = f
	ui.roadFill = new("Frame", { BackgroundColor3 = C.purple, Size = u2(0, 0, 1, -8), Position = UDim2.fromOffset(4, 4), Parent = f })
	K.corner(ui.roadFill, 8)
	ui.roadL = K.label(f, "", 16, u2(0, 0, 0, 0), u2(1, 0, 1, 0), nil, nil, 2)
	ui.roadL.ZIndex = 2
	K.press(f, function()
		State.Emit("OpenMenu", "Guide")
	end)
end
local function road()
	local d = State.data
	if not d then
		return
	end
	local a, b = Tutorial.Road(d)
	local on = a < b and not State.guided and State.stage == nil and not Hud.ui.voteRow.Visible and not me:GetAttribute("InTitan") and not me:GetAttribute("InDuel") and not me:GetAttribute("Watching")
	ui.road.Visible = on
	if on and ui.roadAt ~= a then
		ui.roadAt = a
		ui.roadL.Text = "VOID THRONE   " .. a .. " / " .. b
		ui.roadFill.Size = u2(math.max(0.03, a / b), -8, 1, -8)
	end
end

-- The way in -------------------------------------------------------------------------------------------------------------------
local function calm() -- nothing else is going on
	return not State.casting and not State.showing and not State.stage and not State.forging and not me:GetAttribute("InTitan") and not me:GetAttribute("InDuel") and not me:GetAttribute("Watching")
end
function Coach.Film(done)
	if not calm() then
		return false
	end
	State.guided = State.guided or "film"
	local ok = Intro.Play(function()
		if State.guided == "film" then
			State.guided = nil
		end
		if done then
			done()
		end
	end)
	if not ok and State.guided == "film" then
		State.guided = nil
	end
	return ok
end

local function welcome(d)
	local fresh = d.bestStage == 0 and d.rebirths == 0
	local film = not d.guide.film and d.bestStage <= Tutorial.FilmUpTo and d.rebirths == 0
	local learn = fresh and not d.guide.isle
	if workspace:GetAttribute("NoIntro") or not film and not learn then
		return
	end
	State.guided = "film" -- (news and other windows wait)
	task.spawn(function()
		-- the loading picture has gone, the character stands
		local t0 = os.clock()
		while me.PlayerGui:FindFirstChild("Loading") and os.clock() - t0 < 60 do
			task.wait(0.2)
		end
		task.wait(0.4)
		while os.clock() - t0 < 90 and not (calm() and me.Character and me.Character:FindFirstChild("HumanoidRootPart")) do
			task.wait(0.3)
		end
		if film then
			local over = false
			if d.settings.ultCam ~= false and Coach.Film(function()
				over = true
			end) then
				while not over do
					task.wait(0.1)
				end
			end
			State.guided = "film"
			task.spawn(State.Request, "FilmSeen")
		end
		if learn then
			for _ = 1, 20 do
				if State.Request("IsleStart") or State.isle then
					return
				end
				task.wait(1)
			end
		end
		State.guided = nil
		State.Emit("Stats", State.data)
		if film and not fresh then
			-- somebody who has played already: where they stand, and what comes next
			task.wait(0.8)
			if calm() and not Menus.current then
				Menus.Open("Guide")
			end
		end
	end)
end

function Coach.Start()
	build()
	buildGuide()
	buildRoad()
	ui.low = touch and 88 or 92 -- in the lobby the bubble hangs under the bar of the world boss
	local met = false
	State.On("Full", function(d)
		if not met then
			met = true
			welcome(d)
		end
		road()
	end)
	State.On("Fx:IsleBegin", function()
		isle(true)
	end)
	State.On("Fx:Lesson", function(n, a, b, can)
		if not State.isle then
			isle(true)
		end
		show(n, a, b, can)
	end)
	State.On("Fx:LessonDone", function(n)
		if PRAISE[n] ~= "" then
			praise(PRAISE[n])
		end
		if ui.pearls[n] then
			ui.pearls[n].BackgroundColor3 = C.green
		end
		Coach.Point(nil)
		World.Guide(nil)
		local id = Tutorial.Lessons[n]
		if id == "wear" and State.data then
			-- what it was good for, in its own numbers
			for key, item in pairs(State.data.talismans) do
				if State.data.worn["s" .. item.s] == key then
					local line, value = Talismans.Main(item)
					praise(Talismans.Text(line, value):upper() .. "!")
					break
				end
			end
		end
		if id == "awaken" or id == "wear" then
			task.delay(1, function()
				if Menus.current and Menus.current.name == (id == "awaken" and "Awaken" or "Talismans") then
					Menus.Close()
				end
			end)
		end
	end)
	State.On("Fx:Dodged", function(well)
		BossFx.Word(well and "DODGED!" or "TOO SLOW!", well and C.cyan or C.red, 0.8, 0.6)
	end)
	State.On("Fx:IsleGift", function(coins)
		State.Emit("Toast", "A gift for your first upgrade: +" .. coins .. " Coins", "good")
		State.Emit("CoinFly", 8)
		Sound.Play("coin")
	end)
	State.On("Fx:IsleEnd", function()
		isle(false)
	end)
	State.On("Fx:IsleDone", function(text)
		task.wait(0.5)
		Hud.Announce("YOUR ROAD BEGINS!", text or "Go and take the Void Throne", C.gold, 3, true)
		Sound.Play("unlock", 1, 0.5)
		if text then
			State.Emit("CoinFly", 10)
		end
	end)
	-- a quest is done and paid; the next one is explained
	State.On("Fx:TutorialPaid", function(n, text)
		Hud.Announce("QUEST DONE!", text, C.green, 1.8)
		Sound.Play("unlock", 1.1, 0.4)
		if Tutorial.Steps[n].pay.coins then
			State.Emit("CoinFly", 8)
		end
	end)
	local told = 0
	local function explain(n, seconds)
		local s, q = Tutorial.Steps[n], QUEST[n]
		if not s then
			return
		end
		told = n
		count()
		ui.row.Visible = false
		speak(s.text, q.line, C.gold, seconds or 8)
		Coach.Point(q.at, touch and "TAP" or q.key)
	end
	-- something that can be done for the first time: said once by itself, then the ring and the light stay until it is done
	local said, left = {}, {} -- [id] = it was said; how often somebody went to fight instead
	local since = 0
	local function lead(e, seconds)
		said[e.id] = true
		since = os.clock()
		count()
		ui.row.Visible = false
		speak(type(e.word) == "function" and e.word(State.data) or e.word, type(e.line) == "function" and e.line(State.data) or e.line, e.c, seconds or 9)
		Coach.Point(e.at, touch and "TAP" or "CLICK")
	end
	local after -- { word, line, colour }: waits until nothing else is going on
	local function errands(d)
		local lobby = not State.guided and not State.stage and not me:GetAttribute("InTitan") and not me:GetAttribute("InDuel") and not me:GetAttribute("Watching") and not workspace:GetAttribute("NoIntro")
		local old, now = State.errand, nil
		if lobby then
			for _, e in ipairs(Tutorial.Errands) do
				if (left[e.id] or 0) < 2 and e.on(d) then
					now = ERRAND[e.id]
					now.id = e.id
					break
				end
			end
		end
		if now ~= old then
			State.errand = now
			if old and said[old.id] then
				if State.guided ~= "isle" then -- on the isle the lesson is speaking already
					Coach.Quiet()
				end
				if State.stage then
					left[old.id] = (left[old.id] or 0) + 1
				elseif lobby then
					-- done. What was it good for?
					local word, line = nil, nil
					if old.after then
						word, line = old.after(d)
					end
					after = word and { word, line, old.c } or nil
					if Tutorial.Tips[old.id] and not d.guide.tips[old.id] then
						d.guide.tips[old.id] = true
						task.spawn(State.Request, "Tip", old.id)
					end
				end
			end
			State.Emit("Stats", d) -- the card and the light follow
		end
		-- seen is done
		if now and now.id == "status" and Menus.current and Menus.current.name == "Talismans" then
			d.guide.tips.status = true
			task.spawn(State.Request, "Tip", "status")
		end
		return now
	end
	State.On("Explain", function(n)
		if State.guided then
			return
		elseif n == "errand" and State.errand then
			lead(State.errand)
		elseif type(n) == "number" then
			explain(n)
		end
	end)
	State.On("Stage", function(info)
		-- the very first island: a last word on the way in
		if info.extra == "start" and info.stage == 1 and State.data and State.data.bestStage == 0 and not ui.first then
			ui.first = true
			task.delay(2, function()
				if State.stage and not State.guided then
					ui.row.Visible = false
					count()
					speak("BEAT EVERY FOE", "Step out of red ground. A full Spirit bar means: ultimate!", C.orange, 7)
				end
			end)
		end
	end)
	local quietSince, acc = os.clock(), 0
	RunService.RenderStepped:Connect(function(dt)
		if ui.target or ui.ring.Visible then
			follow()
		end
		acc += dt
		if acc < 0.25 then
			return
		end
		acc = 0
		road()
		-- over an open window only the ring speaks
		local away = Menus.current ~= nil
		if away ~= ui.away then
			ui.away = away
			ui.bubble.Visible = ui.talking == true and not away
		end
		-- short news find their place below the bubble
		local under = ui.talking == true and not away
		if under ~= ui.under then
			ui.under = under
			Hud.ui.toasts.Position = u2(0.5, 0, 0, under and 232 or 150)
		end
		-- a new quest is explained by itself, once nothing else is going on
		local d = State.data
		local e = d and errands(d)
		if e and said[e.id] and not ui.target and os.clock() - since > 1 then
			Coach.Point(e.at, touch and "TAP" or "CLICK") -- the bubble has gone, the ring stays
		end
		if not d or State.guided or not calm() or Menus.current then
			quietSince = os.clock()
		elseif after then
			if os.clock() - quietSince > 0.5 then
				Sound.Play("unlock", 1.1, 0.5)
				ui.row.Visible = false
				count()
				speak(after[1], after[2], after[3], 10)
				after, quietSince = nil, os.clock() + 9 -- (time to read it)
			end
		elseif e then
			if not said[e.id] and os.clock() - quietSince > 2 and not Hud.ui.ann.Visible then
				lead(e)
			end
		elseif d.tutorial < Tutorial.Count and told ~= d.tutorial + 1 and os.clock() - quietSince > 2.4 and not Hud.ui.ann.Visible then
			explain(d.tutorial + 1)
		elseif told > 0 and told <= d.tutorial and ui.target and not State.isle and not e then
			Coach.Point(nil)
		end
	end)
end

return Coach
