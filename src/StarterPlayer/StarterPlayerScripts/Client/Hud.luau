-- StarterPlayer.StarterPlayerScripts.Client.Hud (ModuleScript)
-- The always-on HUD: currencies, dock, utility row, chi / level / health, surges, attack buttons,
-- boss banners, announcements, goal card, gain popups, knock-out panel, reveals and toasts.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SocialService = game:GetService("SocialService")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")

local Config = require(ReplicatedStorage.Shared.Config)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Moves = require(ReplicatedStorage.Shared.Moves)
local Live = require(ReplicatedStorage.Shared.Live)
local Format = require(ReplicatedStorage.Shared.Format)
local Talismans = require(ReplicatedStorage.Shared.Talismans)
local Forge = require(ReplicatedStorage.Shared.Forge)
local Tutorial = require(ReplicatedStorage.Shared.Tutorial)
local Month = require(ReplicatedStorage.Shared.Month)
local Potions = require(ReplicatedStorage.Shared.Potions)
local Abuse = require(ReplicatedStorage.Shared.Abuse)
local State = require(script.Parent.State)
local Sound = require(script.Parent.Sound)
local Voice = require(script.Parent.Voice)
local Epic = require(script.Parent.Epic)
local K = require(script.Parent.UIKit)
local Fx = require(script.Parent.Fx)
local Combat = require(script.Parent.Combat)
local BeastFx = require(script.Parent.BeastFx)
local World = require(script.Parent.World)
local CharAnim = require(script.Parent.CharAnim)
local C, new = K.C, K.new

local Hud = {}
local me = Players.LocalPlayer
local root, top
local touch = K.isTouch()
local ui = {}
Hud.ui = ui

local function u2(xs, xo, ys, yo)
	return UDim2.new(xs, xo, ys, yo)
end

-- Toasts ---------------------------------------------------------------------------------------------------
local toastList
local lastToast = {}
local toast, showEvents
function toast(text, kind)
	if State.wish or State.result then
		-- the film of a draw or the result of a duel is on the screen: the news waits until it is over
		task.spawn(function()
			repeat
				task.wait(0.25)
			until not State.wish and not State.result
			toast(text, kind)
		end)
		return
	end
	if lastToast[text] and os.clock() - lastToast[text] < 1.2 then
		return
	end
	lastToast[text] = os.clock()
	local color = kind == "bad" and C.red or (kind == "good" and C.green or C.blue)
	local shown = {}
	for _, c in ipairs(toastList:GetChildren()) do
		if c:IsA("Frame") then
			table.insert(shown, c)
		end
	end
	for i = 1, #shown - (ui.toastMost or 4) + 1 do
		shown[i]:Destroy()
	end
	local f = new("Frame", { BackgroundColor3 = C.deep, Size = u2(0, 0, 0, 40), AutomaticSize = Enum.AutomaticSize.X, Parent = toastList })
	K.corner(f, 20)
	K.stroke(f, color, 2.5)
	K.pad(f, 18, 0, 18, 0)
	local l = K.label(f, text, 19, u2(0, 0, 0, 0), u2(0, 0, 1, 0), Color3.new(1, 1, 1), nil, 0, K.Body)
	l.AutomaticSize = Enum.AutomaticSize.X
	l.TextWrapped = false
	local s = new("UIScale", { Scale = 0.4, Parent = f })
	K.tween(s, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
	if kind == "bad" then
		Sound.Play("error")
	end
	task.delay(2.6, function()
		K.tween(s, 0.2, { Scale = 0 })
		task.wait(0.22)
		f:Destroy()
	end)
end

-- Announcements --------------------------------------------------------------------------------------------
local annToken = 0
local function announce(title, sub, color, seconds, big)
	annToken += 1
	local token = annToken
	ui.annTitle.Text = title
	ui.annTitle.TextColor3 = color or C.gold
	ui.annSub.Text = sub or ""
	ui.ann.Visible = true
	ui.annScale.Scale = 0.3
	K.tween(ui.annScale, 0.3, { Scale = big and 1.2 or 1 }, Enum.EasingStyle.Back)
	task.delay(seconds or 1.8, function()
		if token == annToken then
			K.tween(ui.annScale, 0.18, { Scale = 0 })
			task.wait(0.2)
			if token == annToken then
				ui.ann.Visible = false
			end
		end
	end)
end
Hud.Announce = announce
function Hud.OpenMenu(name)
	ui.openMenu(name)
end

-- Gain popups near the character -----------------------------------------------------------------------------
local popups = {}
local function gain(amount, click)
	if ui.hidden then
		return
	end
	local cam = workspace.CurrentCamera
	local hrp = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
	if not hrp then
		return
	end
	local v, on = cam:WorldToViewportPoint(hrp.Position)
	if not on then
		return
	end
	local p = table.remove(popups)
	if not p then
		local f = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(170, 34), AnchorPoint = Vector2.new(0.5, 0.5), Parent = ui.popLayer })
		local l = K.label(f, "", 24, u2(0, 0, 0, 0), u2(1, -34, 1, 0), C.cyan, Enum.TextXAlignment.Right, 2.5)
		l.TextWrapped = false
		local im = K.icon(f, "Chi", UDim2.fromOffset(32, 32), u2(1, -32, 0.5, 0), Vector2.new(0, 0.5))
		p = { f = f, l = l, im = im, scale = new("UIScale", { Parent = f }) }
	end
	p.f.Visible = true
	p.l.Text = "+" .. Format.num(amount)
	p.l.TextTransparency = 0
	p.im.ImageTransparency = 0
	local s = ui.rootScale.Scale
	local x = v.X / s + math.random(-150, 150)
	local y = v.Y / s + math.random(-70, 40)
	local size = click and 0.85 or 1
	Fx.Run(0.85, function(a)
		p.scale.Scale = size * (a < 0.15 and 0.5 + a / 0.15 * 0.6 or 1.1 - math.min(1, (a - 0.15) / 0.15) * 0.1)
		p.f.Position = UDim2.fromOffset(x, y - 46 * (1 - (1 - a) ^ 2))
		local t = a > 0.6 and (a - 0.6) / 0.4 or 0
		p.l.TextTransparency = t
		p.im.ImageTransparency = t
	end, function()
		p.f.Visible = false
		if #popups < 14 then
			table.insert(popups, p)
		else
			p.f:Destroy()
		end
	end)
end

-- Coins flying to the counter
local function coinFly(n, icon, target)
	target = target or ui.coinPill
	local s = ui.rootScale.Scale
	local goal = (target.AbsolutePosition + Vector2.new(24, target.AbsoluteSize.Y / 2)) / s
	local start = workspace.CurrentCamera.ViewportSize / s / 2
	for i = 1, math.min(n, 12) do
		local im = K.icon(ui.popLayer, icon or "Coin", UDim2.fromOffset(38, 38), UDim2.fromOffset(start.X, start.Y), Vector2.new(0.5, 0.5))
		local mid = start + Vector2.new(math.random(-160, 160), math.random(-130, 90))
		task.delay(i * 0.035, function()
			Fx.Run(0.75, function(a)
				local p
				if a < 0.35 then
					p = start:Lerp(mid, 1 - (1 - a / 0.35) ^ 2)
				else
					p = mid:Lerp(goal, ((a - 0.35) / 0.65) ^ 2)
				end
				im.Position = UDim2.fromOffset(p.X, p.Y)
			end, function()
				im:Destroy()
				local sc = target:FindFirstChildOfClass("UIScale")
				if sc then
					sc.Scale = 1.12
					K.tween(sc, 0.2, { Scale = 1 })
				end
			end)
		end)
	end
end

-- Build -------------------------------------------------------------------------------------------------------
local function pill(parent, y, icon, color, onPlus)
	local f = new("Frame", { BackgroundColor3 = C.deep, BackgroundTransparency = 0.12, Size = UDim2.fromOffset(152, 38), Position = UDim2.fromOffset(16, y), Parent = parent })
	K.corner(f, 19)
	K.stroke(f, C.ink, 2.5)
	new("UIScale", { Parent = f })
	K.icon(f, icon, UDim2.fromOffset(44, 44), u2(0, -8, 0.5, 0), Vector2.new(0, 0.5))
	local l = K.text({ Parent = f, Text = "0", Size = u2(1, onPlus and -78 or -48, 0.74, 0), Position = u2(0, 40, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = color, MaxSize = 24 }, 2)
	if onPlus then
		-- on a phone the whole pill is the button; the plus alone is too small for a thumb
		local phone = K.isPhone()
		local b = new(phone and "Frame" or "TextButton", { BackgroundColor3 = C.green, Size = UDim2.fromOffset(28, 28), Position = u2(1, -5, 0.5, 0), AnchorPoint = Vector2.new(1, 0.5), Parent = f })
		if phone then
			local hit = new("TextButton", { Name = "PlusHit", BackgroundTransparency = 1, Text = "", Size = u2(1, 16, 1, 14), Position = u2(0.5, 0, 0.5, 0), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 9, Parent = f })
			K.press(hit, onPlus)
		else
			b.Text, b.AutoButtonColor = "", false
		end
		K.corner(b, 14)
		K.stroke(b, C.ink, 2)
		K.label(b, "+", 26, u2(0, 0, 0, -2), u2(1, 0, 1, 0), nil, nil, 2)
		if not phone then
			K.press(b, onPlus)
		end
	end
	return f, l
end

local DOCK = {
	{ "Guardians", "Guardians", Color3.fromRGB(62, 132, 236), "B" },
	{ "Awaken", "Awaken", Color3.fromRGB(236, 130, 52), "U" },
	{ "Techniques", "Techniques", Color3.fromRGB(232, 84, 132), "I" },
	{ "Summons", "Summons", Color3.fromRGB(60, 176, 214), "P" },
	{ "Beasts", "Beasts", Color3.fromRGB(34, 172, 140), "N" },
	{ "Realms", "Realms", Color3.fromRGB(88, 176, 72), "M" },
	{ "Rebirth", "Rebirth", Color3.fromRGB(150, 90, 232), "H" },
	{ "Quests", "Quests", Color3.fromRGB(226, 92, 88), "J" },
	{ "Forge", "Forging", Color3.fromRGB(214, 96, 46), "Y", icon = "w10" },
}
local UTIL = { { "Season", "Season" }, { "Duel", "Duel" }, { "Codes", "Codes" }, { "Daily", "Daily" }, { "Gifts", "Gifts" }, { "Party", "Party" }, { "Settings", "Settings" } }

local function badge(parent, text)
	local b = new("Frame", { Name = "Badge", BackgroundColor3 = C.red, Size = UDim2.fromOffset(24, 24), Position = u2(1, 5, 0, -7), AnchorPoint = Vector2.new(1, 0), Visible = false, ZIndex = 5, Parent = parent })
	K.corner(b, 12)
	K.stroke(b, C.ink, 2)
	K.label(b, text or "!", 18, u2(0, 0, 0, 0), u2(1, 0, 1, 0), nil, nil, 1.5).ZIndex = 6
	return b
end

local function openMenu(name)
	if name == "Invite" then
		local ok = pcall(function()
			if SocialService:CanSendGameInviteAsync(me) then
				local options
				pcall(function()
					options = Instance.new("ExperienceInviteOptions")
					options.PromptMessage = "Bring a friend: Spirit Seals for both of you!"
				end)
				SocialService:PromptGameInvite(me, options)
			else
				toast("Invites aren't available here", "bad")
			end
		end)
		if not ok then
			toast("Invites open in the published game", "info")
		end
		return
	end
	State.Emit("OpenMenu", name)
end

ui.openMenu = openMenu

local function buildLeft()
	local coin, coinL = pill(root, 78, "Coin", C.gold)
	-- two kinds of money, and one bag for everything else
	local pearl, pearlL = pill(root, 124, "Pearl", Color3.fromRGB(200, 230, 255), function()
		openMenu("FreePearls")
	end)
	local bag = new("TextButton", { Name = "Bag", Text = "", AutoButtonColor = false, BackgroundColor3 = Color3.fromRGB(150, 92, 44), Size = UDim2.fromOffset(152, 38), Position = UDim2.fromOffset(16, 170), Parent = root })
	K.corner(bag, 19)
	K.stroke(bag, C.ink, 2.5)
	K.gradient(bag, Color3.new(1, 1, 1), Color3.fromRGB(176, 180, 204))
	new("UIScale", { Parent = bag })
	ui.bagIcon = K.icon(bag, "m1", UDim2.fromOffset(42, 42), u2(0, -6, 0.5, 0), Vector2.new(0, 0.5))
	ui.bagL = K.label(bag, "Bag", 21, u2(0, 42, 0, 0), u2(1, -52, 1, 0), nil, Enum.TextXAlignment.Left, 2.5)
	K.press(bag, function()
		State.Emit("OpenMenu", "Forge", "bag")
	end)
	ui.coinPill, ui.coinL, ui.pearlPill, ui.pearlL, ui.bag = coin, coinL, pearl, pearlL, bag
	-- the store, while it has something to sell
	local st = new("TextButton", { Name = "Store", Text = "", AutoButtonColor = false, BackgroundColor3 = Color3.fromRGB(226, 70, 130), Size = UDim2.fromOffset(66, 66), Position = UDim2.fromOffset(178, 78), Visible = false, Parent = root })
	K.corner(st, 20)
	K.stroke(st, C.ink, 3)
	K.gradient(st, Color3.new(1, 1, 1), Color3.fromRGB(176, 180, 204))
	K.icon(st, "Gifts", UDim2.fromOffset(46, 46), u2(0.5, 0, 0, 2), Vector2.new(0.5, 0))
	K.label(st, "Store", 16, u2(0, -6, 1, -21), u2(1, 12, 0, 21), nil, nil, 2.5)
	K.press(st, function()
		openMenu("Store")
	end)
	ui.store = st
	local dock = new("Frame", { Name = "Dock", BackgroundTransparency = 1, Size = UDim2.fromOffset(170, 340), Position = UDim2.fromOffset(14, 222), Parent = root })
	ui.dockF = dock
	ui.dock = {}
	for i, d in ipairs(DOCK) do
		local cols = 3
		local col, row = (i - 1) % cols, math.floor((i - 1) / cols)
		local b = new("TextButton", { Name = d[1], Text = "", AutoButtonColor = false, BackgroundColor3 = d[3], Size = UDim2.fromOffset(70, 70), Position = UDim2.fromOffset(col * 78, row * 82), Parent = dock })
		K.corner(b, 22)
		K.stroke(b, C.ink, 3)
		K.gradient(b, Color3.new(1, 1, 1), Color3.fromRGB(176, 180, 204))
		local rim = new("Frame", { BackgroundTransparency = 1, Size = u2(1, -8, 1, -8), Position = UDim2.fromOffset(4, 4), Parent = b })
		K.corner(rim, 18)
		local rs = K.stroke(rim, Color3.new(1, 1, 1), 1.5)
		rs.Transparency = 0.55
		K.icon(b, d.icon or d[1], UDim2.fromOffset(50, 50), u2(0.5, 0, 0, 2), Vector2.new(0.5, 0))
		K.label(b, d[2], 15, u2(0, -6, 1, -21), u2(1, 12, 0, 22), nil, nil, 2.5)
		if not touch then
			local key = new("Frame", { BackgroundColor3 = C.ink, BackgroundTransparency = 0.15, Size = UDim2.fromOffset(19, 19), Position = UDim2.fromOffset(-4, -4), Parent = b })
			K.corner(key, 6)
			K.label(key, d[4], 13, u2(0, 0, 0, 0), u2(1, 0, 1, 0), C.soft, nil, 0)
		end
		local bd = badge(b)
		K.press(b, function()
			openMenu(d[1])
		end)
		ui.dock[d[1]] = { button = b, badge = bd, key = d[4] }
	end
	ui.rebPct = K.label(ui.dock.Rebirth.button, "0%", 15, u2(1, -40, 0, -9), UDim2.fromOffset(52, 20), C.green, nil, 2.5)
end

local function buildUtility()
	local row = new("Frame", { Name = "Utility", BackgroundTransparency = 1, Size = UDim2.fromOffset(478, 76), Position = u2(1, -14, 0, 8), AnchorPoint = Vector2.new(1, 0), Parent = root })
	K.list(row, Enum.FillDirection.Horizontal, 4, Enum.HorizontalAlignment.Right)
	ui.utilRow = row
	ui.util = {}
	for i, d in ipairs(UTIL) do
		local b = new("TextButton", { Name = d[1], Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromOffset(64, 74), LayoutOrder = i, Parent = row })
		if d[1] == "Duel" then
			K.duelIcon(b, 50, u2(0.5, 0, 0, 2), Vector2.new(0.5, 0))
		elseif d[1] == "Party" then
			K.partyIcon(b, 50, u2(0.5, 0, 0, 2), Vector2.new(0.5, 0))
		elseif d[1] == "Season" then
			K.emblem(b, { "crescent", "star" }, Color3.fromRGB(220, 204, 255), Color3.fromRGB(104, 70, 214), 50, u2(0.5, 0, 0, 2), Vector2.new(0.5, 0))
		else
			K.icon(b, d[1], UDim2.fromOffset(54, 54), u2(0.5, 0, 0, 0), Vector2.new(0.5, 0))
		end
		K.label(b, d[2], 17, u2(0, -4, 1, -22), u2(1, 8, 0, 20), nil, nil, 2.5)
		local bd = badge(b)
		K.press(b, function()
			openMenu(d[1])
		end)
		ui.util[d[1]] = { button = b, badge = bd }
	end
end

local function buildBottom()
	local f = new("Frame", { Name = "Bottom", BackgroundTransparency = 1, Size = UDim2.fromOffset(500, 228), Position = u2(0.5, 0, 1, -10), AnchorPoint = Vector2.new(0.5, 1), Parent = root })
	ui.bottomF = f
	-- chi
	local pw = new("Frame", { BackgroundTransparency = 1, Size = u2(1, 0, 0, 48), Parent = f })
	K.list(pw, Enum.FillDirection.Horizontal, 8, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
	ui.mult = K.label(pw, "x1", 19, u2(0, 0, 0, 0), UDim2.fromOffset(96, 30), C.gold, Enum.TextXAlignment.Right, 2.5)
	ui.mult.LayoutOrder = 1
	ui.mult.TextWrapped = false
	local ic = K.icon(pw, "Chi", UDim2.fromOffset(46, 46))
	ic.LayoutOrder = 2
	ui.chi = K.label(pw, "0 Chi", 34, u2(0, 0, 0, 0), UDim2.fromOffset(0, 46), Color3.fromRGB(150, 240, 255), Enum.TextXAlignment.Left, 3)
	ui.chi.AutomaticSize = Enum.AutomaticSize.X
	ui.chi.TextWrapped = false
	ui.chi.LayoutOrder = 3
	-- ultimate
	local ult = K.bar(f, UDim2.fromOffset(424, 32), u2(0.5, 10, 0, 50), C.purple, Vector2.new(0.5, 0), 14)
	ult.back.Name = "Ultimate"
	ui.ult = ult
	ui.ultStroke = ult.back:FindFirstChildOfClass("UIStroke")
	ult.fill:FindFirstChildOfClass("UIGradient"):Destroy()
	ui.ultGrad = new("UIGradient", { Color = ColorSequence.new(Color3.new(1, 1, 1)), Parent = ult.fill })
	ui.ultShine = new("Frame", { BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.45, Size = u2(0, 46, 1, 20), Position = u2(-0.2, 0, 0.5, 0), AnchorPoint = Vector2.new(0.5, 0.5), Rotation = 18, Visible = false, ZIndex = 3, Parent = ult.fill.Parent })
	new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.2), NumberSequenceKeypoint.new(1, 1) }), Parent = ui.ultShine })
	ui.ultMarks = {}
	for i = 1, 3 do
		ui.ultMarks[i] = new("Frame", { BackgroundColor3 = C.ink, BackgroundTransparency = 0.35, Size = u2(0, 3, 1, -8), Position = u2(i / 4, -1, 0, 4), ZIndex = 4, Parent = ult.back })
	end
	-- a guardian whose bar has two halves (Time Over): a post in the middle, a word in each half, and each half is a button
	ui.halves = {}
	ui.halfPost = new("Frame", { Name = "Half", BackgroundColor3 = C.gold, Size = u2(0, 6, 1, 14), Position = u2(0.5, 0, 0.5, 0), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 7, Visible = false, Parent = ult.back })
	K.corner(ui.halfPost, 3)
	K.stroke(ui.halfPost, C.ink, 2.5)
	for i, action in ipairs({ "R", "X" }) do
		local l = K.label(ult.back, "", 17, u2(i == 1 and 0 or 0.5, i == 1 and 34 or 10, 0, 0), u2(0.5, i == 1 and -42 or -18, 1, 0), nil, nil, 2.5)
		l.ZIndex, l.TextWrapped, l.Visible, l.Name = 6, false, false, "Half" .. i
		local tap = new("TextButton", { Name = "Tap" .. i, Text = "", BackgroundTransparency = 1, Size = u2(0.5, 0, 1, touch and 30 or 0), Position = u2(i == 1 and 0 or 0.5, 0, 0.5, touch and -8 or 0), AnchorPoint = Vector2.new(0, 0.5), ZIndex = 9, Visible = false, Parent = ult.back })
		tap.Activated:Connect(function()
			Combat.Use(Moves.IsOver(me) and "R" or action)
		end)
		ui.halves[i] = { label = l, tap = tap }
	end
	ui.ultL = K.label(ult.back, "", 18, u2(0, 34, 0, 0), u2(1, -44, 1, 0), nil, nil, 2.5)
	ui.ultL.ZIndex = 6
	ui.ultL.TextWrapped = false
	ui.ultScale = new("UIScale", { Parent = ult.back })
	ui.ultArt = K.emblem(f, { "star" }, C.gold, C.purple, 54, u2(0, 24, 0, 39), Vector2.new(0.5, 0))
	ui.ultArt.frame.ZIndex = 7
	K.stroke(ui.ultArt.frame, C.ink, 3)
	ui.ultIconScale = new("UIScale", { Parent = ui.ultArt.frame })
	if not touch then -- on a phone only the round button starts it: this bar lies where thumbs rest
		local tap = new("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 8, Parent = ult.back })
		tap.Activated:Connect(function()
			Combat.Use("R")
		end)
	end
	-- health
	ui.hp = K.vital(f, 372, 20, u2(0.5, 14, 0, 60), C.green, Vector2.new(0.5, 0))
	ui.hpL = K.label(ui.hp.back, "100 / 100", 15, u2(0, 0, 0, 0), u2(1, 0, 1, 0), nil, nil, 2)
	-- level
	ui.xp = K.bar(f, UDim2.fromOffset(424, 38), u2(0.5, 10, 0, 118), C.gold, Vector2.new(0.5, 0), 16)
	K.icon(f, "Star", UDim2.fromOffset(54, 54), u2(0, 24, 0, 110), Vector2.new(0.5, 0))
	ui.lvl = K.label(ui.xp.back, "Level 1", 21, u2(0, 34, 0, 0), u2(0.6, -34, 1, 0), nil, Enum.TextXAlignment.Left, 2.5)
	ui.xpL = K.label(ui.xp.back, "0 / 0", 18, u2(0.6, 0, 0, 0), u2(0.4, -14, 1, 0), nil, Enum.TextXAlignment.Right, 2.5)
	-- the strike you just made, over the bars (under them it fell off the edge of the screen)
	ui.strike = K.label(f, "", 24, u2(0.5, 10, 0, -34), UDim2.fromOffset(420, 30), nil, nil, 3)
	ui.strike.AnchorPoint = Vector2.new(0.5, 0)
	ui.strike.TextTransparency = 1
	ui.strikeStroke = ui.strike:FindFirstChildOfClass("UIStroke")
	State.On("Strike", function(move)
		local def = Config.Guardians[Config.GuardianIndex[me:GetAttribute("Guardian")] or 1]
		local last = move.last
		ui.strike.Text = last and (move.n:upper() .. "!") or move.n
		ui.strike.TextColor3 = last and C.gold or def.c1:Lerp(Color3.new(1, 1, 1), 0.35)
		ui.strike.TextSize = last and 30 or 22
		ui.strike.TextTransparency = 0
		K.tween(ui.strike, 0.9, { TextTransparency = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		if ui.strikeStroke then
			ui.strikeStroke.Transparency = 0
			K.tween(ui.strikeStroke, 0.9, { Transparency = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		end
	end)
	-- surges + auto
	local row = new("Frame", { BackgroundTransparency = 1, Size = u2(1, 0, 0, 54), Position = UDim2.fromOffset(0, 164), Parent = f })
	K.list(row, Enum.FillDirection.Horizontal, 8, Enum.HorizontalAlignment.Center)
	ui.surge, ui.surgeRow = {}, row
	for i, s in ipairs(Config.Surges) do
		local color = ({ C.blue, C.purple, C.orange })[i]
		local b = K.button({ Parent = row, Size = UDim2.fromOffset(118, 54), Color = color, Text = "", TextSize = 22, LayoutOrder = i, OnClick = function()
			State.Request("Surge", i)
		end })
		K.icon(b.face, "Chi", UDim2.fromOffset(34, 34), u2(0, 2, 0.5, 0), Vector2.new(0, 0.5))
		b.label.Size = u2(1, -42, 0.6, 0)
		b.label.Position = u2(0.5, 16, 0.42, 0)
		local sub = K.label(b.face, K.isPhone() and string.match(s.name, "%S+") or s.name, 12, u2(0, 34, 1, -18), u2(1, -38, 0, 14), C.ivory, nil, 1.5)
		ui.surge[i] = { b = b, sub = sub, color = color }
	end
	function ui.swing()
		if State.playtime < Config.AutoSwingAfter then
			toast("Auto Swing unlocks in " .. Format.time(Config.AutoSwingAfter - State.playtime), "info")
		else
			Combat.SetAuto(not Combat.auto)
		end
	end
	local ab = K.button({ Parent = row, Size = UDim2.fromOffset(92, 54), Color = C.grey, Text = "", TextSize = 17, LayoutOrder = 9, OnClick = function()
		ui.swing()
	end })
	K.icon(ab.face, "Auto", UDim2.fromOffset(38, 38), u2(0, 0, 0.5, 0), Vector2.new(0, 0.5))
	ab.label.Size = u2(1, -42, 0.6, 0)
	ab.label.Position = u2(0.5, 18, 0.5, 0)
	ui.auto = ab
end

-- The combat cluster. Offsets are from the middle of the jump button on touch, from the corner on PC.
local CLUSTER = touch and {
	{ "M1", 104, -132, 0, C.orange }, { "E", 78, -108, -112, C.blue }, { "Q", 78, -22, -126, C.blue }, { "T", 70, 62, -124, C.blue },
	{ "R", 98, -64, -226, C.deep }, { "F", 78, 36, -216, C.deep }, { "Z", 72, -162, -204, Color3.fromRGB(60, 176, 214) }, { "V", 64, -212, -112, Color3.fromRGB(90, 120, 200) }, { "C", 58, -218, -16, Color3.fromRGB(120, 96, 76) }, { "X", 74, -250, -194, Color3.fromRGB(58, 24, 96) },
} or {
	{ "M1", 96, -72, -70, C.orange }, { "E", 76, -170, -58, C.blue }, { "Q", 76, -256, -58, C.blue }, { "T", 76, -342, -58, C.blue },
	{ "R", 98, -72, -182, C.deep }, { "F", 78, -172, -156, C.deep }, { "Z", 70, -258, -148, Color3.fromRGB(60, 176, 214) }, { "V", 62, -334, -144, Color3.fromRGB(90, 120, 200) }, { "C", 56, -160, -236, Color3.fromRGB(120, 96, 76) }, { "X", 76, -250, -234, Color3.fromRGB(58, 24, 96) },
}
-- What only some guardians have: a fourth skill, a second passive, another form to change into
for _, d in ipairs(touch and { { "G", 72, -300, -200, C.blue }, { "P", 62, -330, -110, C.deep }, { "N", 74, -330, -20, C.purple } } or { { "G", 72, -426, -56, C.blue }, { "P", 60, -334, -224, C.deep }, { "N", 66, -412, -140, C.purple } }) do
	table.insert(CLUSTER, d)
end
-- Where the thumbs find it all when he has so much of it (touch): how large, how far from the right edge and from the lower one.
-- The attack lies in the corner, the skills in a row beside it, what is needed less often above them; Roblox's jump button
-- moves up beside the summon. His ultimate is the bar itself.
local THUMBS = {
	M1 = { 106, -76, -78 }, E = { 82, -184, -68 }, Q = { 78, -272, -66 }, T = { 76, -355, -64 }, G = { 72, -436, -62 },
	X = { 78, -148, -160 }, P = { 66, -232, -154 }, V = { 66, -308, -150 }, N = { 88, -52, -190 },
	C = { 70, -138, -246 }, Z = { 66, -216, -236 }, jump = { 70, -296, -232 }, F = { 70, -50, -284 }, R = { 98, -640, -300 },
}
local ROMAN = { "I", "II", "III", "IV", "V" }
-- the guardian whose Spirit bar has two halves, if he is in hand
local function twofold()
	return Moves.Over(me:GetAttribute("Guardian"))
end
local LABEL = { G = "", P = "", N = "Form", X = "Wrath", M1 = "ATTACK", Z = "Summon", V = "Shield", C = "Log Swap", F = "Beast", R = "" }
local ART = { X = { { "flame", "claw" }, Color3.fromRGB(206, 160, 255), Color3.fromRGB(70, 20, 130) }, M1 = { { "claw" }, C.gold, C.orange }, Z = { { "smoke", "ring" }, C.ivory, Color3.fromRGB(60, 176, 214) }, V = { { "ring", "rays" }, Color3.fromRGB(210, 230, 255), Color3.fromRGB(80, 110, 220) }, C = { { "leaf", "smoke" }, Color3.fromRGB(244, 224, 190), Color3.fromRGB(150, 104, 60) }, F = { { "claw", "flame" }, C.gold, Color3.fromRGB(230, 90, 40) } }

local function buildAttack()
	ui.skills = {}
	for _, d in ipairs(CLUSTER) do
		local action, px = d[1], d[2]
		local b = new("TextButton", { Name = "Skill_" .. action, Text = "", AutoButtonColor = false, BackgroundColor3 = d[5], Size = UDim2.fromOffset(px, px), Position = u2(1, d[3] - (touch and 98 or 0), 1, d[4] - (touch and 90 or 0)), AnchorPoint = Vector2.new(0.5, 0.5), Parent = root })
		K.corner(b, px / 2)
		K.stroke(b, C.ink, 4)
		K.gradient(b, Color3.new(1, 1, 1), Color3.fromRGB(150, 150, 184))
		local spin, fill, face
		if action == "R" or action == "F" then
			-- both glow at a full Spirit bar: the ultimate or the beast, your choice
			spin = K.icon(root, K.Icons.Vfx.rays, UDim2.fromOffset(px * 1.8, px * 1.8), b.Position, Vector2.new(0.5, 0.5))
			spin.ZIndex = 0
			spin.Visible = false
			-- fills from the bottom as the bar charges
			face = new("Frame", { BackgroundColor3 = C.gold, Size = u2(1, -8, 1, -8), Position = UDim2.fromOffset(4, 4), Parent = b })
			K.corner(face, px / 2)
			fill = new("UIGradient", { Rotation = 90, Parent = face })
		end
		local art = ART[action] or { { "star" }, C.gold, C.purple }
		local em = K.emblem(b, art[1], art[2], art[3], UDim2.fromScale(0.8, 0.8), UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))
		local rim = K.stroke(em.frame, C.gold, 2)
		rim.Transparency = 0.25
		if fill then
			em.frame.BackgroundTransparency = 1
		end
		local name = K.label(b, LABEL[action] or "", action == "M1" and 18 or 13, u2(0.5, 0, 1, -5), UDim2.fromOffset(px + 22, 30), nil, nil, 2.5)
		name.AnchorPoint = Vector2.new(0.5, 0.5)
		name.ZIndex = 7
		local shade = new("Frame", { BackgroundColor3 = C.ink, BackgroundTransparency = 0.4, Size = u2(1, 0, 1, 0), Visible = false, ZIndex = 4, Parent = b })
		K.corner(shade, px / 2)
		local cd = K.label(shade, "", 26, u2(0, 0, 0, 0), u2(1, 0, 1, 0), nil, nil, 2.5)
		cd.ZIndex = 6
		local ring = K.ring(b, 3, 5, C.gold)
		-- mastery
		local star
		if action == "E" or action == "Q" or action == "T" then
			star = new("Frame", { BackgroundColor3 = C.deep, Size = UDim2.fromOffset(40, 20), Position = u2(1, 6, 0, -2), AnchorPoint = Vector2.new(1, 0), ZIndex = 7, Visible = false, Parent = b })
			K.corner(star, 10)
			K.stroke(star, C.ink, 2)
			K.icon(star, "Star", UDim2.fromOffset(22, 22), u2(0, -3, 0.5, 0), Vector2.new(0, 0.5)).ZIndex = 8
			local l = K.label(star, "0", 14, u2(0, 18, 0, 0), u2(1, -20, 1, 0), C.gold, nil, 0)
			l.ZIndex = 8
			l.Name = "Level"
		end
		if not touch then
			local key = new("Frame", { BackgroundColor3 = C.deep, Size = UDim2.fromOffset(action == "M1" and 40 or 24, 22), Position = u2(0, -4, 0, -2), ZIndex = 6, Parent = b })
			K.corner(key, 8)
			K.stroke(key, C.ink, 2)
			key.Visible = action ~= "P" and action ~= "N" -- those have no key
			K.label(key, action == "M1" and "CLICK" or action == "G" and "1" or action, action == "M1" and 12 or 15, u2(0, 0, 0, 0), u2(1, 0, 1, 0), C.soft, nil, 0).ZIndex = 7
		end
		local scale = new("UIScale", { Parent = b })
		local pressed = false
		b.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
				pressed = true
				K.tween(scale, 0.07, { Scale = 0.88 })
				if action == "P" or action == "N" then
					if action == "N" then
						ui.changeForm()
					else
						ui.tellChance()
					end
					return
				end
				task.spawn(function()
					repeat
						Combat.Use(action, true)
						task.wait()
					until not pressed or action ~= "M1"
				end)
			end
		end)
		local function up()
			if pressed then
				pressed = false
				Combat.Release(action)
			end
			K.tween(scale, 0.12, { Scale = 1 }, Enum.EasingStyle.Back)
		end
		b.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
				up()
			end
		end)
		b.MouseLeave:Connect(up)
		ui.skills[action] = { shade = shade, cd = cd, name = name, button = b, art = em, scale = scale, ring = ring, star = star, spin = spin, fill = fill, face = face, at = d, total = 1 }
	end
	-- the next of the forms he has reached; after the last comes the first
	local changed = 0
	function ui.changeForm()
		local d = State.data
		local id = d and d.guardian
		if not id or os.clock() - changed < 1 then
			return
		end
		changed = os.clock()
		local most = Formulas.stage(Formulas.awakenLevel(d, id))
		if most < 2 then
			toast("Awaken him once, then you can change his form here", "info")
			return
		end
		State.Request("SetForm", id, (me:GetAttribute("GuardianStage") or 1) % most + 1)
	end
	function ui.tellChance()
		local own = Moves.Undo(me:GetAttribute("Guardian"), me:GetAttribute("GuardianStage"))
		if own then
			local left = Combat.Left("P")
			toast(own.name .. " works by itself: a blow that would fell you never happened. " .. (left > 0 and "Again in " .. math.ceil(left) .. "s" or "Ready"), "info")
		end
	end
	if touch then
		-- sit around Roblox's own jump button, whatever its size on this device
		local jump, home, mine, busy
		local function place()
			if busy then
				return
			end
			busy = true
			local s = ui.rootScale.Scale
			local wide, high = root.AbsoluteSize.X / s, root.AbsoluteSize.Y / s
			-- the player's own wish (Settings: Buttons)
			local own = 0.8 + 0.5 * (State.data and State.data.settings.btnSize or 0.4)
			local thumbs = twofold() ~= nil
			if jump and (not mine or jump.Position ~= mine[1] or jump.Size ~= mine[2]) then
				home = { jump.Position, jump.Size } -- where Roblox has put it
			end
			if thumbs then
				local grow = math.clamp(own, 0.75, math.clamp(wide / 1180 * 0.9, 0.9, 1.25))
				-- the bars in the middle make room for the row of skills
				ui.bottomF.Position = UDim2.new(0, math.min(wide / 2, wide + (THUMBS.G[2] - THUMBS.G[1] / 2 - 10) * grow - 240), 1, -10)
				for action, k in pairs(ui.skills) do
					local at = THUMBS[action]
					k.button.Size = UDim2.fromOffset(at[1] * grow, at[1] * grow)
					k.button.Position = UDim2.fromOffset(wide + at[2] * grow, high + at[3] * grow)
				end
				if jump then
					local at = THUMBS.jump
					local px = at[1] * grow * s
					local to = root.AbsolutePosition + Vector2.new(wide + at[2] * grow, high + at[3] * grow) * s - jump.Parent.AbsolutePosition
					mine = { UDim2.fromOffset(math.round(to.X - px / 2), math.round(to.Y - px / 2)), UDim2.fromOffset(math.round(px), math.round(px)) }
					if jump.Position ~= mine[1] or jump.Size ~= mine[2] then
						jump.Size, jump.Position = mine[2], mine[1]
					end
				end
			else
				ui.bottomF.Position = u2(0.5, 0, 1, -10)
				if mine then
					mine = nil
					jump.Size, jump.Position = home[2], home[1]
				end
				if not jump then
					for _, k in pairs(ui.skills) do
						k.button.Size = UDim2.fromOffset(k.at[2], k.at[2])
						k.button.Position = u2(1, k.at[3] - 98, 1, k.at[4] - 90)
					end
				else
					local size = jump.AbsoluteSize / s
					if size.X < 5 then
						busy = false
						return
					end
					local mid = (jump.AbsolutePosition - root.AbsolutePosition) / s + size / 2
					-- the layout is drawn for a 116 unit jump button; grow it for bigger ones
					local grow = math.max(1, (size.X / 2 + 58) / 116) * math.max(1, own)
					for _, k in pairs(ui.skills) do
						local px = k.at[2] * own
						local x = math.min(mid.X + k.at[3] * grow, wide - px / 2 - 4)
						k.button.Size = UDim2.fromOffset(px, px)
						k.button.Position = UDim2.fromOffset(x, math.max(px / 2 + 4, mid.Y + k.at[4] * grow))
					end
				end
			end
			for _, k in pairs(ui.skills) do
				if k.spin then
					local px = k.button.Size.X.Offset
					k.spin.Position = k.button.Position
					k.spin.Size = UDim2.fromOffset(px * 1.8, px * 1.8)
				end
			end
			busy = false
		end
		ui.placeSkills = place
		me:GetAttributeChangedSignal("Guardian"):Connect(place)
		Hud.gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			task.defer(place)
		end)
		task.spawn(function()
			local tg = me.PlayerGui:WaitForChild("TouchGui", 15)
			local b = tg and tg:WaitForChild("TouchControlFrame", 10)
			jump = b and b:WaitForChild("JumpButton", 10)
			place()
			if jump then
				jump:GetPropertyChangedSignal("AbsolutePosition"):Connect(place)
				jump:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)
			end
		end)
		place()
	else -- beside a longer row of skills the bars in the middle move over
		local function place()
			local wide = root.AbsoluteSize.X / ui.rootScale.Scale
			ui.bottomF.Position = twofold() and UDim2.new(0, math.min(wide / 2, wide - 470 - 244), 1, -10) or u2(0.5, 0, 1, -10)
		end
		ui.placeSkills = place
		me:GetAttributeChangedSignal("Guardian"):Connect(place)
		Hud.gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			task.defer(place)
		end)
		place()
	end
end

-- Names, art and stars of the technique buttons (or of the beast's own moves).
local function refreshSlots(d)
	if not d then
		return
	end
	local beast = BeastFx.Active() and Config.BeastById[d.beast ~= "" and d.beast or me:GetAttribute("Beast")]
	local two = not beast and Moves.Over(d.guardian) or nil
	local over = Moves.IsOver(me)
	for _, slot in ipairs({ "E", "Q", "T", "G" }) do
		local s = ui.skills[slot]
		local own, since = Moves.Skill(d.guardian, me:GetAttribute("GuardianStage") or 1, slot, over)
		local tech = Config.TechById[own or own == nil and d.techSlots[slot]]
		local need = Config.SlotRebirth[slot] or 0
		s.off = false
		if beast then
			local move = slot == "E" and 2 or slot == "Q" and 3 or nil
			s.off = move == nil
			s.name.Text = move and beast.moves[move] or ""
			s.art.set(move and K.Icons.BeastArt[slot] or { "ring" }, beast.c1, beast.c2, move == nil)
			if s.star then
				s.star.Visible = false
			end
		elseif tech then
			-- phones have room for one word under a button
			s.name.Text = tech.short or K.isPhone() and #tech.name > 9 and string.match(tech.name, "(%S+)$") or tech.name
			s.art.set(K.Icons.Tech[tech.id], tech.c1, tech.c2)
			if s.star then
				local level = Formulas.mastery(d, tech.id)
				s.star.Visible = level > 0
				s.star.Level.Text = tostring(level)
			end
		else
			local locked = need > d.rebirths and not me:GetAttribute("Admin")
			s.name.Text = since and "Evolution " .. since or locked and ("Rebirth " .. need) or "Empty"
			s.art.set({ "ring" }, C.soft, C.grey, true)
			if s.star then
				s.star.Visible = false
			end
			s.off = true
		end
		s.button.Visible = not s.off -- what cannot be used has no button
	end
	local m1 = ui.skills.M1
	m1.name.Text = beast and beast.moves[1] or "ATTACK"
	local g = Config.Form(me:GetAttribute("Guardian") or "monk", me:GetAttribute("GuardianStage"))
	m1.art.set({ beast and "claw" or "slash" }, beast and beast.c1 or g.c1, beast and beast.c2 or g.c2)
	-- Wrath: only while a guardian that has one is in hand
	local anger, wr = ui.skills.X, Moves.Wrath(d.guardian)
	anger.button.Visible = wr ~= nil or two ~= nil
	-- Time Over: his second passive, and the way from one of his forms to the next
	local form, most = me:GetAttribute("GuardianStage") or 1, two and Formulas.stage(Formulas.awakenLevel(d, d.guardian)) or 1
	local chance, change = ui.skills.P, ui.skills.N
	chance.button.Visible = two ~= nil and Moves.Undo(d.guardian, form) ~= nil
	change.button.Visible = two ~= nil and most > 1
	ui.skills.R.button.Visible = two == nil -- his bar is the button
	ui.skills.C.name.Text = two and "Dash" or LABEL.C
	if two then
		local f = Config.Form(d.guardian, form)
		local has = Moves.Undo(d.guardian, form)
		chance.off = has == nil
		chance.name.Text = has and "Chance" or "Evolution 3"
		chance.art.set({ "gleam", "ring" }, f.c1, f.c2, not has)
		change.name.Text = "Form " .. ROMAN[form]
		change.art.set({ "crescent", "ring" }, f.c1, C.purple)
	end
	if wr and not ui.wrath then
		local f = Config.Form(d.guardian, me:GetAttribute("GuardianStage"))
		anger.name.Text = "Wrath"
		anger.art.set({ "flame", "claw" }, f.c1, f.c2)
	end
	local z = ui.skills.Z
	z.off = #d.equipped == 0
	z.name.Text = z.off and "No summon" or "Summon"
	if touch then
		z.button.Visible = not z.off
	end
end

local function buildTop()
	local f = new("Frame", { Name = "TopBar", BackgroundTransparency = 1, Size = UDim2.fromOffset(430, 160), Position = u2(0.5, touch and -30 or 0, 0, 10), AnchorPoint = Vector2.new(0.5, 0), Parent = root })
	ui.topF = f
	ui.titan = K.bar(f, UDim2.fromOffset(330, 36), u2(0, 0, 0, 0), C.orange, nil, 16)
	ui.titanL = K.label(ui.titan.back, "WORLD BOSS", 19, u2(0, 0, 0, 0), u2(1, 0, 1, 0), nil, nil, 2.5)
	ui.join = K.button({ Parent = f, Size = UDim2.fromOffset(92, 38), Position = UDim2.fromOffset(338, -1), Color = C.green, Text = "JOIN", TextSize = 22, OnClick = function()
		State.Request(me:GetAttribute("InTitan") and "LeaveTitan" or "JoinTitan")
	end })
	ui.join.frame.Visible = false
	ui.votes = {}
	local vr = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(330, 30), Position = UDim2.fromOffset(0, 42), Parent = f })
	K.list(vr, Enum.FillDirection.Horizontal, 8)
	ui.voteRow = vr
	for i, id in ipairs(Config.Titan.votes) do
		local def = Config.Enemies[id]
		local b = K.button({ Parent = vr, Size = UDim2.fromOffset(150, 30), Color = def.c:Lerp(C.ink, 0.35), Text = def.name, TextSize = 16, Radius = 10, LayoutOrder = i, OnClick = function()
			if State.Request("Vote", id) then
				toast("Voted for " .. def.name, "good")
			end
		end })
		ui.votes[id] = b
	end
	-- stage boss
	ui.boss = K.vital(f, 560, 24, u2(0.5, 0, 0, 58), Color3.fromRGB(255, 54, 84), Vector2.new(0.5, 0))
	ui.bossS = K.art(ui.boss.back, "band", UDim2.fromOffset(440, 74), u2(0.5, 0, 0, -24), Vector2.new(0.5, 0.5), Color3.fromRGB(214, 30, 72), 0, 0)
	ui.bossS.Rotation = -1.5
	ui.bossL = K.label(ui.boss.back, "", 30, u2(0, 0, 0, -44), u2(1, 0, 0, 38), nil, nil, 2)
	ui.bossN = K.label(ui.boss.back, "", 18, u2(0, 0, 0, 0), u2(1, 0, 1, 0), nil, nil, 1.5)
	ui.boss.back.Visible = false
	ui.stageL = K.label(f, "", 23, u2(0, 0, 0, 96), UDim2.fromOffset(380, 30), C.ivory, nil, 3)
	-- fighters ranking and drops
	ui.rank = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(330, 120), Position = UDim2.fromOffset(0, 46), Visible = false, Parent = f })
	ui.rankRows = {}
	for i = 1, 4 do
		local r = new("Frame", { BackgroundColor3 = C.deep, BackgroundTransparency = 0.25, Size = UDim2.fromOffset(172, 24), Position = UDim2.fromOffset(0, (i - 1) * 27), Visible = false, Parent = ui.rank })
		K.corner(r, 8)
		local fill = new("Frame", { BackgroundColor3 = i == 1 and C.gold or C.blue, BackgroundTransparency = 0.45, Size = u2(0, 0, 1, 0), Parent = r })
		K.corner(fill, 8)
		local n = K.label(r, "", 15, u2(0, 8, 0, 0), u2(1, -60, 1, 0), nil, Enum.TextXAlignment.Left, 1.5)
		n.TextWrapped = false
		n.TextTruncate = Enum.TextTruncate.AtEnd
		local p = K.label(r, "", 15, u2(1, -54, 0, 0), UDim2.fromOffset(48, 24), C.gold, Enum.TextXAlignment.Right, 1.5)
		ui.rankRows[i] = { f = r, fill = fill, n = n, p = p }
	end
	for i, d in ipairs(Config.Titan.drops) do
		local r = new("Frame", { BackgroundColor3 = d.c:Lerp(C.ink, 0.6), BackgroundTransparency = 0.2, Size = UDim2.fromOffset(150, 24), Position = UDim2.fromOffset(180, (i - 1) * 27), Parent = ui.rank })
		K.corner(r, 8)
		K.label(r, d.name, 12, u2(0, 6, 0, 0), u2(1, -42, 1, 0), nil, Enum.TextXAlignment.Left, 1)
		K.label(r, (d.chance * 100) .. "%", 13, u2(1, -40, 0, 0), UDim2.fromOffset(36, 24), d.c, Enum.TextXAlignment.Right, 1)
	end
	-- join prompt
	local jp = new("Frame", { BackgroundColor3 = C.navy, Size = UDim2.fromOffset(420, 64), Position = u2(0.5, 0, 0, 96), AnchorPoint = Vector2.new(0.5, 0), Visible = false, Parent = root })
	K.corner(jp, 18)
	K.stroke(jp, C.gold, 3)
	ui.jpScale = new("UIScale", { Parent = jp })
	ui.jpL = K.label(jp, "", 21, u2(0, 16, 0, 0), u2(1, -190, 1, 0), nil, Enum.TextXAlignment.Left, 2)
	K.button({ Parent = jp, Size = UDim2.fromOffset(104, 46), Position = u2(1, -160, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), Color = C.green, Text = "JOIN", OnClick = function()
		jp.Visible = false
		State.Request("JoinTitan")
	end })
	K.button({ Parent = jp, Size = UDim2.fromOffset(42, 46), Position = u2(1, -50, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), Color = C.red, Text = "X", OnClick = function()
		jp.Visible = false
	end })
	ui.jp = jp
end

local function buildMid()
	ui.popLayer = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 8, Parent = root })
	local a = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(760, 130), Position = UDim2.fromScale(0.5, 0.27), AnchorPoint = Vector2.new(0.5, 0.5), Visible = false, ZIndex = 9, Parent = root })
	ui.annScale = new("UIScale", { Parent = a })
	ui.annTitle = K.label(a, "", 58, u2(0, 0, 0, 0), u2(1, 0, 0, 76), C.gold, nil, 5)
	ui.annSub = K.label(a, "", 26, u2(0, 0, 0, 76), u2(1, 0, 0, 40), C.cyan, nil, 3.5)
	ui.ann = a
	-- goal card
	local g = new("Frame", { BackgroundColor3 = C.deep, BackgroundTransparency = 0.12, Size = UDim2.fromOffset(268, 74), Position = u2(1, -16, 0, 104), AnchorPoint = Vector2.new(1, 0), Parent = root })
	K.corner(g, 18)
	K.stroke(g, C.ink, 3)
	ui.goal = g
	ui.goalIcon = K.icon(g, "Guardians", UDim2.fromOffset(50, 50), u2(0, 10, 0.5, 0), Vector2.new(0, 0.5))
	ui.goalHead = K.label(g, "NEXT GOAL", 13, u2(0, 68, 0, 7), u2(1, -76, 0, 16), C.gold, Enum.TextXAlignment.Left, 1.5)
	ui.goalText = K.label(g, "", 17, u2(0, 68, 0, 21), u2(1, -76, 0, 24), nil, Enum.TextXAlignment.Left, 2)
	ui.goalText.TextWrapped, ui.goalHead.TextWrapped = false, false
	ui.goalText.TextScaled = true
	new("UITextSizeConstraint", { MaxTextSize = 17, Parent = ui.goalText })
	ui.goalBar = K.bar(g, u2(1, -84, 0, 18), u2(0, 68, 1, -26), C.green, nil, 9)
	ui.goalBarL = K.label(ui.goalBar.back, "", 12, u2(0, 0, 0, 0), u2(1, 0, 1, 0), nil, nil, 1.5)
	-- a finished goal is claimed by tapping the card
	local tap = new("TextButton", { Name = "Claim", Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 5, Parent = g })
	ui.goalScale = new("UIScale", { Parent = g })
	tap.Activated:Connect(function()
		if ui.goalStep then
			State.Emit("Explain", ui.goalStep) -- the coach says it again
		elseif ui.goalReady and not ui.goalBusy then
			ui.goalBusy = true
			Sound.Play("click")
			State.Request("ClaimGoal")
			ui.goalBusy = false
		end
	end)
	-- potion timers
	-- under the goal: events an admin has started, then the potions at work
	ui.side = new("Frame", { Name = "Side", BackgroundTransparency = 1, Size = UDim2.fromOffset(250, 200), Position = u2(1, -16, 0, 186), AnchorPoint = Vector2.new(1, 0), Parent = root })
	K.list(ui.side, Enum.FillDirection.Vertical, 6, Enum.HorizontalAlignment.Right)
	ui.events = {}
	for i, e in ipairs(Abuse.List) do
		local f = new("Frame", { Name = "Event_" .. e.id, BackgroundColor3 = C.deep, BackgroundTransparency = 0.12, Size = UDim2.fromOffset(236, 40), Visible = false, LayoutOrder = i, Parent = ui.side })
		K.corner(f, 12)
		new("UIStroke", { Color = e.c, Thickness = 1.6, Transparency = 0.15, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = f })
		local wash = new("Frame", { BackgroundColor3 = e.c, Size = UDim2.fromScale(1, 1), Parent = f })
		K.corner(wash, 12)
		new("UIGradient", { Transparency = NumberSequence.new(0.55, 0.95), Parent = wash })
		K.icon(f, e.icon, UDim2.fromOffset(34, 34), u2(0, 6, 0.5, 0), Vector2.new(0, 0.5))
		local name = K.label(f, e.name, 17, u2(0, 46, 0, 0), u2(1, -108, 1, 0), nil, Enum.TextXAlignment.Left, 2)
		name.TextWrapped = false
		ui.events[e.id] = { f = f, l = K.label(f, "", 17, u2(1, -64, 0, 0), u2(0, 56, 1, 0), e.c:Lerp(Color3.new(1, 1, 1), 0.4), Enum.TextXAlignment.Right, 2) }
	end
	ui.potions = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(236, 64), LayoutOrder = 50, Parent = ui.side })
	K.list(ui.potions, Enum.FillDirection.Horizontal, 8, Enum.HorizontalAlignment.Right)
	ui.pot = {}
	for _, p in ipairs(Potions.List) do
		local f = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(56, 64), Visible = false, Parent = ui.potions })
		K.icon(f, "brew_" .. p.key, UDim2.fromOffset(44, 44), u2(0.5, 0, 0, 0), Vector2.new(0.5, 0))
		ui.pot[p.key] = { f = f, l = K.label(f, "", 20, u2(0, -6, 1, -22), u2(1, 12, 0, 22), C.green, nil, 2) }
	end
	-- timed techniques
	local buffRow = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(330, 58), Position = u2(0.5, 0, 1, -246), AnchorPoint = Vector2.new(0.5, 1), Parent = root })
	K.list(buffRow, Enum.FillDirection.Horizontal, 8, Enum.HorizontalAlignment.Center)
	ui.buffs = {}
	for attr, id in pairs({ BuffStorm = "storm_mantle", BuffOrbs = "black_orbs", BuffRage = "crimson_overdrive", BuffZen = "zen_mode", BuffWall = "stone_bulwark" }) do
		local tech = Config.TechById[id]
		local f = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(46, 58), Visible = false, Parent = buffRow })
		K.stroke(K.emblem(f, K.Icons.Tech[id], tech.c1, tech.c2, 40, u2(0.5, 0, 0, 0), Vector2.new(0.5, 0)).frame, C.ink, 2)
		ui.buffs[attr] = { f = f, l = K.label(f, "", 14, u2(0, -6, 1, -18), u2(1, 12, 0, 18), C.green, nil, 2) }
	end
	-- Beast Mode timer
	ui.beast = K.bar(root, UDim2.fromOffset(300, 30), u2(0.5, 0, 1, -252), C.orange, Vector2.new(0.5, 1), 14)
	ui.beastL = K.label(ui.beast.back, "", 17, u2(0, 0, 0, 0), u2(1, 0, 1, 0), nil, nil, 2.5)
	ui.beast.back.Visible = false
	-- hurt vignette
	ui.hurt = new("Frame", { BackgroundColor3 = C.red, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 1, Parent = root })
	new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 1), NumberSequenceKeypoint.new(1, 0) }), Parent = ui.hurt })
	-- knock-out panel
	local ko = new("Frame", { BackgroundColor3 = C.ink, BackgroundTransparency = 0.35, Size = UDim2.fromScale(1, 1), Visible = false, Active = true, ZIndex = 12, Parent = root })
	ui.ko = ko
	ui.koTitle = K.label(ko, "KNOCKED DOWN!", 58, u2(0.5, 0, 0.3, 0), UDim2.fromOffset(800, 70), C.orange, nil, 5)
	ui.koTitle.AnchorPoint = Vector2.new(0.5, 0.5)
	ui.koTime = K.label(ko, "", 44, u2(0.5, 0, 0.4, 0), UDim2.fromOffset(300, 56), C.red, nil, 4)
	ui.koTime.AnchorPoint = Vector2.new(0.5, 0.5)
	ui.koTip = K.label(ko, "", 22, u2(0.5, 0, 0.48, 0), UDim2.fromOffset(800, 30), C.gold, nil, 2.5)
	ui.koTip.AnchorPoint = Vector2.new(0.5, 0.5)
	local row = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(700, 84), Position = u2(0.5, 0, 0.6, 0), AnchorPoint = Vector2.new(0.5, 0.5), Parent = ko })
	K.list(row, Enum.FillDirection.Horizontal, 16)
	local function choice(text, sub, color, id, order)
		local b = K.button({ Parent = row, Size = UDim2.fromOffset(212, 84), Color = color, Text = text, TextSize = 28, LayoutOrder = order, OnClick = function()
			ui.ko.Visible = false
			State.Request("KnockChoice", id)
		end })
		b.label.Position = u2(0.5, 0, 0.38, 0)
		b.label.Size = u2(1, -16, 0.5, 0)
		local s = K.label(b.face, sub, 15, u2(0, 0, 1, -28), u2(1, 0, 0, 22), C.ivory, nil, 1.5)
		return b, s
	end
	ui.koWind = choice("Second Wind", "Full health, once per run", C.green, "wind", 1)
	ui.koRetry = choice("Retry", "Restart this island", C.blue, "retry", 2)
	local _, leaveSub = choice("Go Home", "", C.red, "leave", 3)
	ui.koLeave = leaveSub
	-- offline / reveal layer lives in Menus
	toastList = new("Frame", { Name = "Toasts", BackgroundTransparency = 1, Size = UDim2.fromOffset(700, 200), Position = u2(0.5, 0, 0, 150), AnchorPoint = Vector2.new(0.5, 0), Parent = top })
	K.list(toastList, Enum.FillDirection.Vertical, 8)
	ui.toasts = toastList
end

-- Tutorial and goals -------------------------------------------------------------------------------------------
-- where each of the first steps is done, and what stands there
local function pad(folder, name)
	local f = workspace.Map:FindFirstChild(folder)
	local p = f and f:FindFirstChild(name)
	return p and p.Position
end
local function island(d) -- the next one to win; with the first realm behind you the pad of the realms
	local i = math.min(d.bestStage + 1, #Config.Stages)
	if i > 3 then
		return pad("RewardArea", "RealmPad"), "Realms"
	end
	return Config.StageEntry(i), "Island " .. i
end
local WHERE = {
	[2] = function()
		return workspace.Map.Training.dummy.Zone.Position - Vector3.new(0, 4, 0), "Straw Dummies"
	end,
	[4] = island,
	[5] = function(d)
		if d.coins < Tutorial.Jade then
			return island(d)
		end
		local st = workspace.Map.Shrine:FindFirstChild("jade")
		return st and st.Pad.Position, "Jade Sentinel"
	end,
	[6] = function(d)
		if d.coins < Tutorial.Bamboo then
			return island(d)
		end
		local st = workspace.Map.Scrolls:FindFirstChild("bamboo")
		return st and st.Pad.Position, "Bamboo Scroll"
	end,
	[7] = function(d)
		if d.coins < Tutorial.Second then
			return island(d)
		end
		return pad("Dojo", "Pad"), "Technique Dojo"
	end,
	[8] = function(d)
		if Forge.Missing(d, Forge.Cost(Forge.ItemById.w1, d)) then
			return island(d)
		end
		return pad("BossArea", "RelicPad"), "Forging Place"
	end,
}
Hud.Where = WHERE
-- what to do once the Coins are there
local READY = {
	[5] = function(d) return d.coins >= Tutorial.Jade and "Step on its shrine" end,
	[6] = function(d) return d.coins >= Tutorial.Bamboo and "Go to the scroll" end,
	[7] = function(d) return d.coins >= Tutorial.Second and "Visit the Dojo" end,
	[8] = function(d) return not Forge.Missing(d, Forge.Cost(Forge.ItemById.w1, d)) and "Open the Forging Place" end,
}
-- What a goal pays, in a word or two.
function Hud.Prize(goal, d)
	if goal.talisman then
		return Talismans.Order[goal.talisman] .. " loot"
	elseif goal.souls then
		return "+" .. goal.souls .. " Souls"
	elseif goal.relics then
		return "+" .. goal.relics .. " Relics"
	elseif goal.pearls then
		return "+" .. goal.pearls .. " Pearls"
	elseif goal.seals then
		return "+" .. goal.seals .. (goal.seals == 1 and " Seal" or " Seals")
	elseif goal.dust then
		return "+" .. goal.dust .. " Dust"
	end
	return "+" .. Format.num(Formulas.scaledCoins(goal, d.bestStage)) .. " Coins"
end
-- Between two islands, back in the hub: once in a life the question whether the game may go among the favorites, and once a
-- visit a word about friends, to whoever plays alone.
local askedFriend = false
local function askSocial(d)
	if d.bestStage < 1 or not d.friends or State.guided or State.stage or State.casting or me:GetAttribute("InDuel") or me:GetAttribute("InTitan") or me:GetAttribute("Watching") then
		return
	end
	if d.bestStage >= 3 and not d.friends.fav then
		d.friends.fav = true
		task.spawn(State.Request, "FavAsked")
		task.delay(3, function()
			if not RunService:IsStudio() and not State.stage then
				pcall(function()
					game:GetService("AvatarEditorService"):PromptSetFavorite(game.PlaceId, Enum.AvatarItemType.Asset, true)
				end)
			end
		end)
	elseif not askedFriend and (me:GetAttribute("Friends") or 0) == 0 then
		askedFriend = true
		task.delay(6, function()
			if not State.stage then
				toast("More with friends: +" .. math.floor(Config.Friends.bonus * 100 + 0.5) .. "% Chi for each one here. See Party", "info")
			end
		end)
	end
end
local refreshGoal
function refreshGoal(d)
	if State.guided then
		return -- the film or the training isle speaks now
	end
	local n = d.tutorial + 1
	local step = Tutorial.Steps[n]
	local busy = State.stage ~= nil or me:GetAttribute("InTitan") or me:GetAttribute("InDuel") or me:GetAttribute("Watching")
	local a, b = 0, 1
	if step then
		a, b = step.get(d)
		if a >= b and os.clock() > (ui.askAt or 0) then
			-- the server judges and pays it ("TutorialPaid"); should it see things differently, we ask again a little later
			ui.askAt = os.clock() + 4
			task.spawn(function()
				if State.Request("Tutorial", n) and State.data then
					State.data.tutorial = math.max(State.data.tutorial, n)
					ui.askAt = 0
					task.delay(1.1, function()
						if State.data then
							refreshGoal(State.data)
						end
					end)
				end
			end)
		end
	end
	-- something that could be done for the first time comes before the next quest (Coach finds it)
	local e = State.errand
	if e and not busy then
		ui.goalStep = "errand"
		ui.goalHead.Text, ui.goalHead.TextColor3 = "NEW FOR YOU", C.cyan
		ui.goalText.Text = e.text
		K.setIcon(ui.goalIcon, e.icon)
		ui.goalBar.set(1)
		ui.goalBarL.Text = e.hint
		World.Guide(e.where and e.where(), e.name)
		return
	end
	ui.goalStep = step and n or nil
	if step then
		ui.goalHead.Text = "QUEST " .. n .. " / " .. Tutorial.Count .. "   " .. Tutorial.Prize(n)
		ui.goalHead.TextColor3 = C.gold
		ui.goalText.Text = step.text
		K.setIcon(ui.goalIcon, step.icon)
		local hint = a < b and READY[n] and READY[n](d)
		ui.goalBar.set(hint and 1 or a / b)
		ui.goalBarL.Text = hint or (Format.num(a) .. " / " .. Format.num(b))
		if not busy and WHERE[n] then
			World.Guide(WHERE[n](d))
		else
			World.Guide(nil)
		end
		return
	end
	World.Guide(nil)
	local goal = Config.Goal((d.goal or 0) + 1)
	ui.goalReady = false
	local have, want = Formulas.progress(d, goal.need[1]), goal.need[2]
	local done = have >= want
	ui.goalReady = done
	ui.goalHead.Text = done and "GOAL " .. (d.goal + 1) .. " DONE!" or "GOAL " .. (d.goal + 1) .. "   " .. Hud.Prize(goal, d)
	ui.goalHead.TextColor3 = done and C.green or C.gold
	ui.goalText.Text = goal.text
	K.setIcon(ui.goalIcon, done and "Gifts" or "Quests")
	ui.goalBar.set(math.min(1, have / want))
	ui.goalBarL.Text = done and "TAP TO CLAIM" or Format.num(math.min(have, want)) .. " / " .. Format.num(want)
	if done and ui.goalShown ~= d.goal then
		ui.goalShown = d.goal
		ui.goalScale.Scale = 1.15
		K.tween(ui.goalScale, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
		Sound.Play("unlock", 1.1, 0.4)
		toast("Goal done: " .. goal.text .. ". Tap the card to claim", "good")
	end
end

local function refreshBadges(d)
	local ready = false
	local day = math.floor(State.Now() / 86400)
	for kind, list in pairs({ daily = Config.Today(day), weekly = Config.Quests.weekly }) do
		local prog = kind == "daily" and d.quests.daily or d.quests.weekly
		local claimed = kind == "daily" and d.quests.dailyClaimed or d.quests.weeklyClaimed
		for _, q in ipairs(list) do
			if not claimed[q.id] and (prog[q.id] or 0) >= q.goal * (q.unit or 1) then
				ready = true
			end
		end
		if kind == "daily" then
			local n = Config.Active(day, claimed)
			ready = ready or n > 0 and not claimed["c" .. n]
		else
			local all = not claimed.all
			for _, q in ipairs(list) do
				all = all and claimed[q.id] == true
			end
			ready = ready or all
		end
	end
	if d.month.n > 0 then
		for _, t in ipairs(Month.Tasks(d.month.n)) do
			ready = ready or not d.month.got[t.id] and Month.Done(d, t)
		end
		ready = ready or not d.month.open and Month.Count(d, d.month.n) >= Month.Need
	end
	ui.dock.Quests.badge.Visible = ready
	local nextGuardian = d.guardianTier < Config.MainGuardians and Config.Guardians[d.guardianTier + 1]
	ui.dock.Guardians.badge.Visible = nextGuardian and (Formulas.trialOpen(d, nextGuardian) or d.coins >= nextGuardian.cost and not Formulas.guardianGate(d, nextGuardian)) or false
	ui.dock.Awaken.badge.Visible = Formulas.awakenLevel(d, d.guardian) < Config.Awaken.maxLevel and d.coins >= Formulas.awakenCost(d.guardian, Formulas.awakenLevel(d, d.guardian), d) and not Formulas.awakenGate(d, d.guardian)
	local pct = math.clamp(d.level / Formulas.rebirthLevel(d.rebirths), 0, 1)
	ui.rebPct.Text = math.floor(pct * 100) .. "%"
	ui.dock.Rebirth.badge.Visible = false
	-- something new can be forged, or what is worn can be improved
	local work = false
	for _, def in ipairs(Forge.Items) do
		if not work and not def.month and not Forge.Level(d, def.id) and (def.event and Forge.Open(def.event, State.Now()) or not def.event and d.bestStage >= def.realm * 3 - 2 and def.realm >= Forge.Realm(d) - 1) then
			work = Forge.Missing(d, Forge.Cost(def, d)) == nil
		end
	end
	ui.dock.Forge.badge.Visible = work
	local learn = false
	for _, tech in ipairs(Config.Techniques) do
		if tech.source == "dojo" and not d.techs[tech.id] and d.bestStage >= tech.needBest and d.coins >= tech.cost then
			local before = Formulas.techBefore(tech)
			learn = learn or not before or d.techs[before.id] == true
		end
	end
	ui.dock.Techniques.badge.Visible = learn
	ui.rebPct.TextColor3 = pct >= 1 and C.gold or C.green
	ui.util.Daily.badge.Visible = Live.CanSign(d, State.Now()) or d.newcomer.got == "" and d.newcomer.n >= Config.Newcomer.days
	local gift = false
	for _, t in ipairs(State.gifts or {}) do
		gift = gift or State.Now() >= t
	end
	ui.util.Gifts.badge.Visible = gift
	ui.util.Season.badge.Visible = d.season ~= nil and d.season.n == Live.Season(State.Now()).n and Live.TierOf(d.season.points) > d.season.got or d.seen ~= Live.Updates.Version
	local titles = 0
	for _, t in ipairs(Config.Titles) do
		titles += Formulas.hasTitle(d, t) and 1 or 0
	end
	if ui.titleCount and titles > ui.titleCount then
		toast("New title unlocked!", "good")
	end
	ui.titleCount = titles
end

-- what is on for everybody stands on the Workspace, with its end
function showEvents()
	local now = State.Now()
	for id, x in pairs(ui.events) do
		local left = (workspace:GetAttribute("Abuse_" .. id) or 0) - now
		x.f.Visible = left > 0
		if left > 0 then
			x.l.Text = string.format("%d:%02d", left // 60, left % 60)
		end
	end
end

local shown = { chi = 0, coins = 0 }
local function refreshStats(d, mult)
	ui.xp.set(d.xp / Formulas.xpNeeded(d.level))
	ui.lvl.Text = tostring(d.level)
	ui.xpL.Text = Format.num(d.xp) .. " / " .. Format.num(Formulas.xpNeeded(d.level))
	ui.pearlL.Text = Format.num(d.pearls + (State.restricted and 0 or d.pearlsPaid))
	ui.bagIcon.Image = K.Icons.Sheets.mats
	K.setIcon(ui.bagIcon, "m" .. Forge.Realm(d))
	ui.store.Visible = not ui.dueling and not State.isle and (#State.store > 0 or me:GetAttribute("Admin") == true)
	mult = mult or State.mult
	if mult then
		ui.mult.Text = Format.mult(mult.total)
	end
	local now = State.Now()
	local base = Formulas.breakdown(d, 1).total
	for i, s in ipairs(Config.Surges) do
		local it = ui.surge[i]
		local left = (d.surges[i] or 0) - now
		if left > 0 then
			it.b.set(Format.time(left), C.grey)
		else
			it.b.set("+" .. Format.num(base * s.seconds), it.color)
		end
	end
	for key, p in pairs(ui.pot) do
		local left = d.potions[key] or 0
		p.f.Visible = left > 0
		p.l.Text = Format.time(left)
	end
	showEvents()
	local autoLeft = Config.AutoSwingAfter - State.playtime
	if autoLeft > 0 then
		ui.auto.set(Format.time(autoLeft), C.grey)
	else
		ui.auto.set(Combat.auto and "ON" or "OFF", Combat.auto and C.green or C.blue)
	end
	refreshSlots(d)
	refreshGoal(d)
	askSocial(d)
	refreshBadges(d)
end

-- Spirit bar and the R / F buttons. The charge lives in the player's Ult attribute.
local function setFill(s, v)
	local cut = math.clamp(1 - v, 0.001, 0.998)
	s.fill.Transparency = v >= 0.998 and NumberSequence.new(0.05) or NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(cut, 1), NumberSequenceKeypoint.new(math.min(0.999, cut + 0.001), 0.05), NumberSequenceKeypoint.new(1, 0.05) })
end
local function refreshUlt()
	local def = Config.Form(me:GetAttribute("Guardian") or "monk", me:GetAttribute("GuardianStage"))
	local ult = Config.UltOf(def.id, me:GetAttribute("GuardianStage"))
	local beast = Config.BeastById[me:GetAttribute("Beast") or ""]
	local charge = me:GetAttribute("Ult") or 0
	local full = charge >= Config.Ult.max or me:GetAttribute("FreeUlt") == true
	local v = full and 1 or charge / Config.Ult.max
	local two, over = twofold(), Moves.IsOver(me)
	local half = two and (over or full or charge >= two.half) or false
	if not (two and over) then -- (while he is out of time the bar is that time)
		ui.ult.set(v)
	end
	ui.ultGrad.Color = ColorSequence.new(def.c2, def.c1)
	ui.ult.fill.BackgroundColor3 = Color3.new(1, 1, 1)
	local r, f = touch and "ULTIMATE" or "R  " .. ult.name, touch and "BEAST" or beast and "F  " .. beast.name
	ui.ultL.Text = full and ((beast and (r .. "   or   " .. f) or (touch and ult.name .. " ready" or r)):upper()) or ("Spirit   " .. math.floor(v * 100) .. "%")
	ui.ultL.TextColor3 = full and Color3.fromRGB(255, 246, 190) or Color3.new(1, 1, 1)
	for _, m in ipairs(ui.ultMarks) do
		m.Visible = two == nil
	end
	ui.ultL.Visible, ui.halfPost.Visible = two == nil, two ~= nil and not over
	ui.ult.back.Size = two and touch and UDim2.fromOffset(470, 36) or UDim2.fromOffset(424, 32)
	for i, h in ipairs(ui.halves) do
		h.label.Visible, h.tap.Visible = two ~= nil, two ~= nil
	end
	if two then
		local name = Config.UltOf(def.id, me:GetAttribute("GuardianStage"), over).name:upper()
		local ready = Color3.fromRGB(255, 246, 190)
		local a, b2 = ui.halves[1].label, ui.halves[2].label
		a.Text = half and (touch and "" or "R  ") .. name or name .. "  " .. math.floor(math.min(1, charge / two.half) * 100) .. "%"
		a.Size = over and u2(0.72, -42, 1, 0) or u2(0.5, -42, 1, 0)
		b2.Position = over and u2(0.72, 6, 0, 0) or u2(0.5, 10, 0, 0)
		b2.Size = over and u2(0.28, -12, 1, 0) or u2(0.5, -18, 1, 0)
		a.TextColor3 = half and ready or Color3.new(1, 1, 1)
		if not over then
			local part = math.clamp((charge - two.half) / (Config.Ult.max - two.half), 0, 1)
			b2.Text = full and (touch and "" or "X  ") .. two.name:upper() or two.name:upper() .. (part > 0 and "  " .. math.floor(part * 100) .. "%" or "")
			b2.TextColor3 = full and ready or half and Color3.new(1, 1, 1) or C.soft
		end
		local x = ui.skills.X
		if not over then
			x.name.Text = two.name
			x.name.TextColor3 = full and C.gold or Color3.new(1, 1, 1)
			x.art.set({ "clock" }, def.c1, def.c2, not full)
			x.ring.set(full and 1 or 0)
		end
	end
	ui.ultStroke.Color = (full or half) and C.gold or C.ink
	ui.ultShine.Visible = full
	ui.ultArt.set(K.Icons.UltArt[def.look or def.id], def.c1, def.c2)
	local s = ui.skills.R
	local w = two and (over and 1 or math.min(1, v * Config.Ult.max / two.half)) or v -- what the ultimate itself still waits for
	s.art.set(K.Icons.UltArt[def.look or def.id], def.c1, def.c2, not (full or half))
	s.name.Text = (full or half) and "ULTIMATE" or math.floor(w * 100) .. "%"
	s.name.TextColor3 = (full or half) and C.gold or Color3.new(1, 1, 1)
	s.face.BackgroundColor3 = def.c2:Lerp(def.c1, 0.3)
	setFill(s, w)
	s.spin.Visible = (full or half) and not two
	s.spin.ImageColor3 = def.c1
	local b = ui.skills.F
	b.art.set({ "claw", "flame" }, beast and beast.c1 or C.soft, beast and beast.c2 or C.grey, not (full and beast))
	b.name.Text = beast and beast.name or "No beast"
	b.name.TextColor3 = full and beast and C.gold or Color3.new(1, 1, 1)
	b.face.BackgroundColor3 = beast and beast.c2 or C.grey
	setFill(b, beast and v or 0)
	b.spin.Visible = full and beast ~= nil
	b.button.Visible = beast ~= nil
	b.spin.ImageColor3 = beast and beast.c1 or C.gold
	if full and not ui.ultFull then
		ui.ultScale.Scale = 1.16
		K.tween(ui.ultScale, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
	end
	if half and not ui.ultHalf and not over then
		ui.ultScale.Scale = 1.1
		K.tween(ui.ultScale, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
	end
	ui.ultFull, ui.ultHalf = full, half
end

local function titanBar()
	local s = workspace:GetAttribute("TitanState")
	local left = math.max(0, (workspace:GetAttribute("TitanEnd") or 0) - workspace:GetServerTimeNow())
	local len = workspace:GetAttribute("TitanLength") or 1
	local id = workspace:GetAttribute("TitanId")
	local def = id and Config.Enemies[id]
	local inside = me:GetAttribute("InTitan")
	local name = def and def.name:upper() or "WORLD BOSS"
	ui.voteRow.Visible = s == "countdown" and left < 90 and State.stage == nil
	ui.rank.Visible = inside and s == "fight" or false
	if s == "countdown" then
		ui.titan.fill.BackgroundColor3 = C.orange
		ui.titan.set(1 - left / len)
		ui.titanL.Text = "WORLD BOSS IN " .. Format.time(left)
	elseif s == "join" then
		ui.titan.fill.BackgroundColor3 = C.orange
		ui.titan.set(1 - left / len)
		ui.titanL.Text = name .. " LANDS IN " .. Format.time(left)
	elseif s == "fight" then
		local hp = workspace:GetAttribute("TitanHp") or 1
		ui.titan.fill.BackgroundColor3 = C.red
		ui.titan.set(hp)
		ui.titanL.Text = inside and (name .. "  " .. math.ceil(hp * 100) .. "%  " .. Format.time(left)) or (name .. " IS HERE!")
	elseif s == "after" then
		ui.titan.fill.BackgroundColor3 = C.green
		ui.titan.set(left / len)
		ui.titanL.Text = (workspace:GetAttribute("TitanWon") and (name .. " DEFEATED  ") or (name .. " ESCAPED  ")) .. Format.time(left)
	end
	local canJoin = s == "join" or s == "fight"
	ui.join.frame.Visible = inside or canJoin or false
	ui.join.set(inside and "LEAVE" or "JOIN", inside and C.red or C.green)
	for vid, b in pairs(ui.votes) do
		b.label.Text = Config.Enemies[vid].name .. "  " .. (workspace:GetAttribute("Vote_" .. vid) or 0)
	end
	if ui.jp.Visible and (not canJoin or inside) then
		ui.jp.Visible = false
	end
	if inside and s == "join" and left <= 10 and left > 0 then
		local n = math.ceil(left)
		if ui.lastCount ~= n then
			ui.lastCount = n
			announce(tostring(n), name .. " is coming...", Color3.new(1, 1, 1), 0.8)
			Sound.Play("click", 0.8)
		end
	end
end

-- After a server teleport, turn the camera towards where the action is.
local function faceCamera(look)
	task.wait(0.06)
	local hrp = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
	if hrp then
		local d = Vector3.new(look.X, 0, look.Z)
		d = d.Magnitude > 0.1 and d.Unit or Vector3.new(0, 0, -1)
		local cam = workspace.CurrentCamera
		local zoom = math.clamp((cam.CFrame.Position - cam.Focus.Position).Magnitude, 12, 22)
		cam.CFrame = CFrame.lookAt(hrp.Position - d * zoom + Vector3.new(0, zoom * 0.42, 0), hrp.Position + Vector3.new(0, 1.5, 0))
	end
end

function Hud.Start()
	pcall(function()
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)
	end)
	pcall(function()
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
	end)
	local gui, scale
	root, gui, scale = K.root("Hud", 1)
	Hud.root = root
	ui.rootScale = scale
	top = K.root("Toasts", 50)
	Hud.gui = gui
	buildMid()
	buildLeft()
	buildUtility()
	buildBottom()
	buildAttack()
	buildTop()

	for _, name in ipairs({ "Ult", "FreeUlt", "Guardian", "GuardianStage", "Beast" }) do
		me:GetAttributeChangedSignal(name):Connect(refreshUlt)
	end
	me:GetAttributeChangedSignal("GuardianStage"):Connect(function()
		refreshSlots(State.data) -- a new form may bring techniques of its own
	end)
	me:GetAttributeChangedSignal("Guardian"):Connect(function()
		refreshSlots(State.data)
	end)
	refreshUlt()
	State.On("UltDenied", function(charge)
		local two = twofold()
		toast(two and (charge < two.half and "Fill the first half of the bar for his ultimate" or "Fill the whole bar for " .. two.name) or "Spirit " .. math.floor(charge / Config.Ult.max * 100) .. "%. Fight to fill it!", "info")
		Fx.Run(0.3, function(a)
			ui.ult.back.Position = u2(0.5, 10 + math.sin(a * 22) * 9 * (1 - a), 0, 50)
		end)
	end)
	State.On("Beast", function(on, def, seconds)
		ui.beastEnd = on and os.clock() + seconds or nil
		ui.beastDef = def
		ui.beast.back.Visible = on
		if on then
			ui.beast.fill.BackgroundColor3 = def.c2
			announce(def.name:upper() .. "!", "Beast Mode", def.c1, 1.4, true)
		end
		if State.data then
			refreshSlots(State.data)
		end
	end)
	State.On("Wrath", function(on, def, seconds, ink)
		ui.wrath = on and { seconds = seconds } or nil
		if on then
			announce(def.name:upper(), "Damage x" .. def.damage[me:GetAttribute("GuardianStage") or 1] .. ", faster strikes. He hunts for you", ink.core, 1.5, true)
		else
			ui.skills.X.art.frame.Size = UDim2.fromScale(0.8, 0.8)
		end
		refreshSlots(State.data)
	end)
	State.On("Over", function(on, own, seconds, ink)
		ui.wrath = on and { seconds = seconds } or nil
		if on then
			announce(own.name:upper(), Voice.Lines.over[1], ink.gold, 1.5, true)
		else
			ui.skills.X.art.frame.Size = UDim2.fromScale(0.8, 0.8)
		end
		refreshSlots(State.data)
		refreshUlt()
	end)
	State.On("Undo", function()
		announce("SECOND CHANCE", Voice.Lines.undo[1], C.gold, 1.5, true)
	end)
	State.On("Fx:Mastery", function(id, level)
		local tech = Config.TechById[id]
		toast(tech.name .. " mastery " .. level .. "!", "good")
		Sound.Play("levelup", 1.25, 0.3)
	end)
	State.On("Used", function(action)
		local s = ui.skills[action]
		if s then
			s.scale.Scale = 1.12
			K.tween(s.scale, 0.2, { Scale = 1 })
		end
	end)
	-- a duel needs a clear screen: only your own bars and buttons stay
	State.On("Duel", function(on)
		ui.topF.Visible, ui.dockF.Visible, ui.utilRow.Visible, ui.goal.Visible = not on, not on, not on, not on
		ui.dueling = on
		ui.store.Visible = not on and (#State.store > 0 or me:GetAttribute("Admin") == true)
		if on then
			ui.jp.Visible = false
		end
	end)
	-- on the training isle only what is being learned is on the screen
	State.On("Isle", function(on)
		ui.topF.Visible, ui.dockF.Visible, ui.utilRow.Visible, ui.goal.Visible, ui.bag.Visible, ui.side.Visible = not on, not on, not on, not on, not on, not on
		ui.store.Visible = not on and not ui.dueling and (#State.store > 0 or me:GetAttribute("Admin") == true)
		ui.jp.Visible, ui.surgeRow.Visible = false, not on
	end)
	State.On("UltCutin", function(on)
		gui.Enabled = not on
		toastList.Visible = not State.wish -- old news has no place in the film of a draw
	end)
	State.On("Result", function(on) -- nothing lies over the result of a duel
		State.result = on or nil
		toastList.Visible = not on
	end)
	State.On("Fx:Face", faceCamera)
	State.On("Toast", toast)
	State.On("Fx:Toast", toast)
	State.On("Full", function(d)
		refreshStats(d)
	end)
	State.On("Stats", refreshStats)
	State.On("Auto", function()
		if State.data then
			refreshStats(State.data)
		end
	end)
	State.On("Fx:Gain", gain)
	State.On("CoinFly", coinFly)
	-- materials fly into the Bag; one never held before is worth a word
	local met = {}
	State.On("Materials", function(list)
		local d = State.data
		for i, m in ipairs(list) do
			local mat = Forge.MatById[m[1]]
			if mat then
				task.delay((i - 1) * 0.2, coinFly, math.min(3, m[2]), m[1], ui.bag)
				if d and not d.mats[m[1]] and not met[m[1]] then
					toast("New material: " .. mat.name .. ". Take it to the Forging Place!", "good")
				elseif mat.core then
					toast("+" .. m[2] .. " " .. mat.name, "good")
				end
				met[m[1]] = true
			end
		end
	end)
	State.On("Fx:LevelUp", function(level)
		local hrp = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
		if hrp and os.clock() - (ui.lastLevelFx or 0) > 3 then
			ui.lastLevelFx = os.clock()
			Fx.Column(hrp, C.gold, Color3.fromRGB(255, 244, 190))
			Sound.Play("levelup", 1, 0.22)
		end
		local sc = ui.lvl:FindFirstChildOfClass("UIScale") or new("UIScale", { Parent = ui.lvl })
		sc.Scale = 1.25
		K.tween(sc, 0.3, { Scale = 1 })
	end)
	State.On("Fx:Rebirth", function(n)
		local hrp = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
		if hrp then
			Fx.Column(hrp, C.purple, C.cyan, true)
			CharAnim.Play(me.Character, "cheer", 1)
		end
		Sound.Play("rebirth")
		announce("REBIRTH " .. n .. "!", "Chi multiplier x" .. (n + 1), C.purple, 2.4, true)
	end)
	State.On("Fx:Surge", function(_, amount)
		local hrp = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
		if hrp then
			Fx.Column(hrp, C.cyan, C.blue)
		end
		Sound.Play("levelup", 0.8, 0.5)
		announce("+" .. Format.num(amount) .. " CHI", "Chi Surge!", C.cyan, 1.6)
	end)
	-- what a wave pays: a quiet line, never in the way of the fight; the pictures of what fell stand beside it
	State.On("Fx:WavePaid", function(x)
		toast("Wave " .. x.n .. ":  +" .. Format.num(x.coins) .. " Coins   +" .. Format.num(x.chi) .. " Chi", "good")
		coinFly(3)
		if x.mats and #x.mats > 0 then
			State.Emit("Materials", x.mats)
		end
	end)
	State.On("Fx:Flask", function(key)
		local p = Potions.ById[key]
		toast("A " .. p.name .. " fell: " .. p.text, "good")
	end)
	State.On("Fx:Abuse", function(id, _, by)
		local e = Abuse.ById[id]
		announce(string.upper(e.name), e.text .. (by and "   by " .. by or ""), e.c, 3.4, true)
		Epic.Edge(e.c, 0.5, 1.6)
		Fx.Shake(0.8)
		Sound.Play("wave", 0.8, 0.8)
		showEvents()
	end)
	State.On("Fx:AbuseOver", function(id)
		toast(Abuse.ById[id].name .. " is over", "info")
		showEvents()
	end)
	State.On("Fx:Rain", function(text)
		toast("Gift Rain:  " .. text, "good")
		coinFly(4)
	end)
	State.On("Fx:RoadChest", function(text)
		announce("The traveller's chest", text, C.gold, 2.2)
		Sound.Play("unlock", 1, 0.5)
	end)
	State.On("Fx:Reward", function(text)
		announce(text, "Reward claimed", C.gold, 1.7)
		Sound.Play("coin")
		coinFly(8)
	end)
	State.On("Fx:Awakened", function(id, level)
		local def = Config.Guardians[Config.GuardianIndex[id]]
		Sound.Play("awakenUp")
		toast(def.name .. " +" .. level .. " awakened!", "good")
	end)
	State.On("Fx:Upgraded", function(id, level)
		Sound.Play("awakenUp", 1.15)
		toast(Config.UpgradeById[id].name .. " level " .. level, "good")
	end)
	State.On("Fx:RealmUnlocked", function(z)
		local zone = Config.Zones[z]
		task.wait(2)
		announce("NEW REALM!", zone.name .. " unlocked", zone.c, 2.6, true)
		Sound.Play("unlock")
	end)
	State.On("Fx:Hurt", function()
		ui.hurt.BackgroundTransparency = 0.45
		K.tween(ui.hurt, 0.4, { BackgroundTransparency = 1 })
	end)
	State.On("Stage", function(info)
		local stage = Config.Stages[info.stage]
		local zone = Config.Zones[stage.zone]
		if info.state == "fight" then
			ui.stageL.Text = "Island " .. info.stage .. (info.waves > 1 and "  -  Wave " .. math.max(1, info.wave) .. "/" .. info.waves or "") .. "  -  " .. info.left .. " left"
		elseif info.state == "cleared" then
			ui.stageL.Text = "Island " .. info.stage .. " cleared!"
		else
			ui.stageL.Text = "Return to Island " .. info.stage
		end
		local x = info.extra
		if x == "start" then
			announce(stage.boss and ("BOSS: " .. Config.Enemies[stage.boss].name:upper()) or ("ISLAND " .. info.stage), (Formulas.world(State.data) > 1 and "World Tier " .. Formulas.world(State.data) .. "  -  " or "") .. zone.name .. "  -  Recommended " .. Format.num(Formulas.advised(Formulas.world(State.data), info.stage)) .. " Chi", stage.boss and C.red or zone.c, 1.9)
		elseif x == "wave" and info.wave > 1 then
			announce("WAVE " .. info.wave .. " / " .. info.waves, stage.boss and info.wave == info.waves and "The boss is coming..." or info.left .. " foes left", zone.c, 1.1)
			Sound.Play("wave", 1.25, 0.3)
		elseif type(x) == "table" and x.clear then
			local rank = x.rank and Config.Style.ranks[x.rank]
			if x.idle then
				announce("ISLAND CLEARED!", "Your friends did the work: fight along and it counts for you too", C.gold, 2.6, true)
				return
			end
			announce(x.newBest and "ISLAND CONQUERED!" or "ISLAND CLEARED!", (rank and rank.bonus > 0 and "Style " .. rank.name .. ": +" .. math.floor(rank.bonus * 100 + 0.5) .. "%.  " or "") .. "Claim +" .. Format.num(x.pay) .. " Coins or push on for more", rank and x.rank >= 5 and rank.c or C.gold, 2.6)
			Sound.Play("wave")
			if me.Character then
				CharAnim.Play(me.Character, "cheer", 1)
			end
		end
	end)
	State.On("RunEnd", function(info)
		ui.stageL.Text = ""
		ui.boss.back.Visible = false
		ui.ko.Visible = false
		if info.coins > 0 then
			announce("+" .. Format.num(info.coins) .. " COINS", info.reason == "claim" and "Run complete!" or "Consolation reward", C.gold, 2)
			Sound.Play("coin")
			coinFly(12)
		end
	end)
	State.On("BossBar", function(name, hp, max)
		local new = name and not ui.boss.back.Visible
		ui.boss.back.Visible = name ~= nil
		if name then
			ui.boss.set(hp / max, new)
			ui.bossL.Text = name
			ui.bossN.Text = Format.num(hp) .. " / " .. Format.num(max)
			if new then -- it opens from its middle, the name comes down into place
				ui.boss.enter()
				K.enter(ui.bossS, -900, 0, 0.42)
				K.enter(ui.bossL, 160, 0, 0.5, 0.14)
				K.fade(ui.bossL, 0.4, 0.12)
			end
		end
	end)
	State.On("Fx:KnockOut", function(info)
		ui.koTitle.Text = "KNOCKED DOWN!"
		ui.koTip.Text = info.weak and "This island wants " .. Format.num(info.rec) .. " Chi. Train, awaken or wear better loot first!" or "Keep moving, jump over the shockwaves, and raise the shield in the last moment!"
		if info.party then
			ui.koTip.Text = "Hold on! A friend can lift you up"
		end
		ui.ko.BackgroundTransparency = info.party and 0.62 or 0.35 -- their fight goes on
		ui.koRetry.frame.Visible = not info.party
		ui.koWind.frame.Visible = info.wind
		ui.koLeave.Text = info.coins > 0 and ("Keep +" .. Format.num(info.coins) .. " Coins") or "Back to the hub"
		ui.ko.Visible = true
		local stop = os.clock() + info.time
		ui.koStop = stop
		task.spawn(function()
			while ui.ko.Visible and os.clock() < stop and ui.koStop == stop do
				ui.koTime.Text = string.format("%.1f", stop - os.clock())
				task.wait(0.1)
			end
			if ui.koStop == stop then
				ui.ko.Visible = false
			end
		end)
	end)
	State.On("Fx:Lifted", function()
		ui.ko.Visible = false
	end)
	State.On("Fx:TitanKO", function(t)
		announce("KNOCKED OUT!", "Back on your feet in " .. t .. "s", C.red, t - 0.4)
	end)
	State.On("Fx:TitanSoon", function(id)
		if me:GetAttribute("InTitan") or State.guided then
			return
		end
		ui.jpL.Text = Config.Enemies[id].name .. " is landing! Join the fight for Relics."
		ui.jp.Visible = true
		ui.jpScale.Scale = 0.4
		K.tween(ui.jpScale, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
		Sound.Play("boss", 1, 0.4)
	end)
	State.On("Fx:TitanSpawn", function(info)
		if info.fresh then
			announce("FIGHT!", "Beat " .. Config.Enemies[info.id].name, C.orange, 1.8, true)
		end
	end)
	State.On("Fx:TitanRank", function(list, total)
		for i, row in ipairs(ui.rankRows) do
			local r = list[i]
			row.f.Visible = r ~= nil
			if r then
				local share = total > 0 and r.damage / total or 0
				row.n.Text = "#" .. i .. "  " .. r.name
				row.n.TextColor3 = r.id == me.UserId and C.cyan or Color3.new(1, 1, 1)
				row.p.Text = math.floor(share * 100 + 0.5) .. "%"
				row.fill.Size = UDim2.fromScale(share, 1)
			end
		end
	end)
	State.On("Fx:TitanWin", function(info)
		local sub = "+" .. info.relics .. " Relics  (" .. info.win .. " win + " .. info.bonus .. " damage)  -  " .. math.floor(info.share * 100 + 0.5) .. "% damage, #" .. info.rank .. " of " .. info.of
		announce(info.name:upper() .. " DEFEATED!", sub, C.gold, 4, true)
		Sound.Play("unlock")
		coinFly(12, "Relic", ui.bag)
		if me.Character then
			CharAnim.Play(me.Character, "cheer", 1)
		end
		for _, d in ipairs(info.drops) do
			toast("RARE DROP: " .. d, "good")
		end
	end)
	State.On("Fx:TitanLose", function(info)
		announce(info.name:upper() .. " ESCAPED", "Get stronger and try again!", C.red, 3)
	end)
	State.On("Fx:TitanSkipped", function()
		ui.jp.Visible = false
	end)

	local keys = {}
	for _, d in ipairs(DOCK) do
		keys[Enum.KeyCode[d[4]]] = d[1]
	end
	UserInputService.InputBegan:Connect(function(input, processed)
		if processed or UserInputService:GetFocusedTextBox() then
			return
		end
		if keys[input.KeyCode] then
			State.Emit("OpenMenu", keys[input.KeyCode])
		elseif input.KeyCode == Enum.KeyCode.G and State.playtime >= Config.AutoSwingAfter then
			Combat.SetAuto(not Combat.auto)
		elseif input.KeyCode == Enum.KeyCode.X and not input.UserInputType.Name:find("Gamepad") then
			State.Emit("CloseMenu")
		end
	end)

	local acc = 0
	RunService.RenderStepped:Connect(function(dt)
		local d = State.data
		if d then
			local k = 1 - math.exp(-9 * dt)
			shown.chi += (d.chi - shown.chi) * k
			shown.coins += (d.coins - shown.coins) * k
			if math.abs(d.chi - shown.chi) < math.max(0.5, d.chi * 0.0005) then
				shown.chi = d.chi
			end
			if math.abs(d.coins - shown.coins) < math.max(0.5, d.coins * 0.0005) then
				shown.coins = d.coins
			end
			local pt = Format.num(math.floor(shown.chi)) .. " Chi"
			if ui.chi.Text ~= pt then
				ui.chi.Text = pt
			end
			local ct = Format.num(math.floor(shown.coins))
			if ui.coinL.Text ~= ct then
				ui.coinL.Text = ct
			end
		end
		local hum = me.Character and me.Character:FindFirstChildOfClass("Humanoid")
		if hum and hum.MaxHealth > 0 then
			-- in a duel this bar is the duel's own health
			local hp, max = State.duelHp or hum.Health, State.duelHp and Config.Duel.hp or hum.MaxHealth
			local r = hp / max
			ui.hp.set(r)
			ui.hp.tint(r > 0.5 and Color3.fromRGB(78, 226, 92) or r > 0.3 and Color3.fromRGB(255, 184, 40) or Color3.fromRGB(255, 62, 84))
			ui.hpL.Text = math.ceil(hp) .. " / " .. math.ceil(max)
		end
		local now = os.clock()
		if ui.ultFull or ui.ultHalf then
			local beat = math.sin(now * 6)
			ui.ultShine.Position = u2((now * 0.7) % 1.5 - 0.25, 0, 0.5, 0)
			ui.ultIconScale.Scale = 1.08 + beat * 0.07
			for _, action in ipairs({ "R", "F" }) do
				local s = ui.skills[action]
				s.spin.Rotation = now * (action == "R" and 70 or -70) % 360
				local k = 0.8 + (s.spin.Visible and beat * 0.05 or 0)
				s.art.frame.Size = UDim2.fromScale(k, k)
			end
		else
			ui.ultIconScale.Scale = 1
		end
		for action, s in pairs(ui.skills) do
			local left = Combat.Left(action)
			if action ~= "M1" and action ~= "R" and action ~= "F" and left > 0.05 then
				if left > (s.left or 0) + 0.05 then
					s.total = left
				end
				s.left = left
				s.shade.Visible = true
				s.cd.Text = left >= 10 and tostring(math.ceil(left)) or string.format("%.1f", left)
				s.ring.set(math.min(1, left / s.total))
			else
				s.left = 0
				s.shade.Visible = s.off == true
				s.cd.Text = ""
				s.ring.set(0)
			end
		end
		-- a summon that is out counts down on its own button
		local out = (me:GetAttribute("SummonUntil") or 0) - workspace:GetServerTimeNow()
		if out > 0 then
			ui.skills.Z.ring.set(out / Config.Summon.seconds)
			ui.skills.Z.name.Text = Format.time(math.ceil(out))
			ui.skills.Z.counting = true
		elseif ui.skills.Z.counting then
			ui.skills.Z.counting = nil
			refreshSlots(d)
		end
		-- Wrath burns down on its button, and beats
		local rage = math.max(me:GetAttribute("WrathUntil") or 0, me:GetAttribute("OverUntil") or 0) - workspace:GetServerTimeNow()
		local wr = ui.wrath
		if wr and rage > 0 then
			local x = ui.skills.X
			x.ring.set(math.min(1, rage / wr.seconds))
			x.name.Text = string.format("%.1f", rage)
			if twofold() then
				ui.ult.set(math.min(1, rage / wr.seconds))
				ui.halves[2].label.Text = string.format("%.1fs", rage)
			end
			local k = 0.8 + math.max(0, math.sin(now * 7)) * 0.09
			x.art.frame.Size = UDim2.fromScale(k, k)
		end
		if ui.beastEnd then
			local leftB = math.max(0, ui.beastEnd - now)
			ui.beast.set(leftB / Config.BeastMode.seconds)
			ui.beastL.Text = ui.beastDef.name:upper() .. "   " .. string.format("%.1f", leftB) .. "s"
		end
		for attr, b in pairs(ui.buffs) do
			local leftA = (me:GetAttribute(attr) or 0) - workspace:GetServerTimeNow()
			b.f.Visible = leftA > 0
			if leftA > 0 then
				b.l.Text = math.ceil(leftA) .. "s"
			end
		end
		acc += dt
		if acc > 0.2 then
			acc = 0
			titanBar()
		end
	end)
end

return Hud
