-- StarterPlayer.StarterPlayerScripts.Client.FightHud (ModuleScript)
-- What a fight adds to the HUD: phase marks and the Break bar on a boss's health, the Style letter, hints, Souls,
-- loot cards, plus the two buttons that open the Spirit Gate and the talismans.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local Bosses = require(ReplicatedStorage.Shared.Bosses)
local Format = require(ReplicatedStorage.Shared.Format)
local Talismans = require(ReplicatedStorage.Shared.Talismans)
local Tutorial = require(ReplicatedStorage.Shared.Tutorial)
local Gate = require(ReplicatedStorage.Shared.Gate)
local State = require(script.Parent.State)
local Sound = require(script.Parent.Sound)
local K = require(script.Parent.UIKit)
local Fx = require(script.Parent.Fx)
local Hud = require(script.Parent.Hud)
local C, new = K.C, K.new
local rgb = Color3.fromRGB
local V = K.Icons.Vfx
local SOUL = rgb(190, 140, 255)
local GOLD = rgb(255, 220, 110)

local FightHud = {}
local me = Players.LocalPlayer
local my = {}
local function u2(a, b, c, d)
	return UDim2.new(a, b, c, d)
end

-- Phase marks and the Break strip, on any health bar --------------------------------------------------------------
local function dress(bar)
	local api = { notches = {} }
	for i = 1, 3 do
		local n = new("Frame", { BackgroundColor3 = C.ink, Size = u2(0, 5, 1, -4), AnchorPoint = Vector2.new(0.5, 0), Position = u2(0.5, 0, 0, 2), Visible = false, ZIndex = 3, Parent = bar.back })
		local gem = new("Frame", { BackgroundColor3 = GOLD, Size = UDim2.fromOffset(12, 12), AnchorPoint = Vector2.new(0.5, 0.5), Position = u2(0.5, 0, 0, 0), Rotation = 45, ZIndex = 4, Parent = n })
		K.stroke(gem, C.ink, 2)
		api.notches[i] = { f = n, gem = gem }
	end
	local strip = new("Frame", { BackgroundColor3 = C.ink, Size = u2(1, -26, 0, 15), Position = u2(0, 13, 1, 0), Visible = false, Parent = bar.back })
	K.corner(strip, 5)
	K.stroke(strip, C.ink, 2)
	local fill = new("Frame", { BackgroundColor3 = GOLD, Size = UDim2.fromScale(0, 1), Parent = strip })
	K.corner(fill, 5)
	local word = K.label(strip, "BREAK", 14, u2(0, 0, 0, 0), u2(1, 0, 1, 0), Color3.new(1, 1, 1), nil, 1.5)
	word.TextSize = 14
	api.strip, api.fill, api.word = strip, fill, word
	function api.boss(kind)
		local b = kind and Bosses.List[kind]
		for i, n in ipairs(api.notches) do
			local p = b and b.phases[i + 1]
			n.f.Visible = p ~= nil
			if p then
				n.f.Position = u2(p.at, 0, 0, 2)
				n.gem.BackgroundColor3 = GOLD
			end
		end
		api.def, api.phase = b, 1
		strip.Visible = b ~= nil
		api.brk(0)
	end
	function api.brk(share)
		if api.busy and os.clock() < api.busy then
			return
		end
		fill.Size = UDim2.fromScale(math.clamp(share, 0, 1), 1)
		fill.BackgroundColor3 = share > 0.75 and rgb(255, 150, 70) or GOLD
	end
	function api.turn(n)
		api.phase = n
		for i, x in ipairs(api.notches) do
			x.gem.BackgroundColor3 = i < n and rgb(96, 84, 120) or GOLD
		end
	end
	function api.broken(seconds)
		api.busy = os.clock() + seconds
		local stop = api.busy
		word.Text = "BROKEN: DOUBLE DAMAGE"
		task.spawn(function()
			while os.clock() < stop and api.busy == stop do
				fill.Size = UDim2.fromScale((stop - os.clock()) / seconds, 1)
				fill.BackgroundColor3 = os.clock() % 0.24 < 0.12 and Color3.new(1, 1, 1) or rgb(255, 150, 70)
				RunService.RenderStepped:Wait()
			end
			if api.busy == stop then
				api.busy = nil
				word.Text = "BREAK"
				api.brk(0)
			end
		end)
	end
	return api
end

-- Style ---------------------------------------------------------------------------------------------------------------
local function buildStyle(root)
	local f = new("Frame", { Name = "Style", BackgroundTransparency = 1, Size = UDim2.fromOffset(124, 104), Position = u2(1, -292, 0, 88), AnchorPoint = Vector2.new(1, 0), Visible = false, Parent = root })
	my.style = f
	my.styleGlow = K.icon(f, V.rays, UDim2.fromOffset(150, 150), u2(0.5, 0, 0, 40), Vector2.new(0.5, 0.5))
	my.styleGlow.ImageTransparency = 0.45
	my.styleL = K.text({ Parent = f, Text = "D", Size = u2(1, 0, 0, 82), Position = u2(0, 0, 0, 0), MaxSize = 82 }, 5)
	my.styleScale = new("UIScale", { Parent = my.styleL })
	local back = new("Frame", { BackgroundColor3 = C.ink, Size = u2(1, -20, 0, 10), Position = u2(0, 10, 0, 82), Parent = f })
	K.corner(back, 5)
	K.stroke(back, C.ink, 2)
	my.styleFill = new("Frame", { BackgroundColor3 = GOLD, Size = UDim2.fromScale(0, 1), Parent = back })
	K.corner(my.styleFill, 5)
	my.styleSub = K.label(f, "", 14, u2(0, -20, 0, 93), u2(1, 40, 0, 18), C.ivory, nil, 2)
	local rank = 1
	local function show()
		local p = me:GetAttribute("Style") or 0
		local n, r = Config.StyleRank(p)
		local after = Config.Style.ranks[n + 1]
		f.Visible = p > 1 and not me:GetAttribute("InDuel")
		my.styleL.Text = r.name
		my.styleL.TextColor3 = r.c
		my.styleGlow.ImageColor3 = r.c
		my.styleGlow.Visible = n >= 4
		my.styleFill.BackgroundColor3 = r.c
		my.styleFill.Size = UDim2.fromScale(after and math.clamp((p - r.from) / (after.from - r.from), 0, 1) or 1, 1)
		my.styleSub.Text = r.bonus > 0 and ("+" .. math.floor(r.bonus * 100 + 0.5) .. "% Coins") or "STYLE"
		if n ~= rank then
			if n > rank then
				my.styleScale.Scale = 1.7
				K.tween(my.styleScale, 0.28, { Scale = 1 }, Enum.EasingStyle.Back)
				if n >= 5 then
					Sound.Play("ult_ready", 0.9 + n * 0.08, 0.4)
				end
			end
			rank = n
		end
	end
	me:GetAttributeChangedSignal("Style"):Connect(show)
	RunService.RenderStepped:Connect(function(dt)
		if f.Visible and my.styleGlow.Visible then
			my.styleGlow.Rotation += dt * 40
		end
	end)
end

-- Loot card -----------------------------------------------------------------------------------------------------------
local cards = {}
-- on a phone the right side belongs to the thumbs: cards come in beside the left buttons
local function cardAt(i, out)
	if K.isPhone() then
		return u2(0, out and -300 or 262, 0, 236 + (i - 1) * 74)
	end
	return u2(1, out and 300 or -284, 0, 300 + (i - 1) * 74)
end
local function placeCards()
	for i, c in ipairs(cards) do
		K.tween(c.f, 0.2, { Position = cardAt(i) })
	end
end
local function lootCard(item, dust)
	local slot = Talismans.Slots[item.s]
	local r = Config.Rarities[Talismans.Order[item.r]]
	while #cards >= (K.isPhone() and 2 or 4) do
		table.remove(cards, 1).f:Destroy()
	end
	local f = new("Frame", { BackgroundColor3 = r.dark, Size = UDim2.fromOffset(268, 66), Position = cardAt(#cards + 1, true), Parent = my.layer })
	K.corner(f, 16)
	K.stroke(f, r.color, 3)
	K.gradient(f, Color3.new(1, 1, 1), rgb(150, 150, 180))
	K.icon(f, Talismans.Picture(item), UDim2.fromOffset(54, 54), u2(0, 8, 0.5, 0), Vector2.new(0, 0.5))
	K.label(f, Talismans.Name(item), 18, u2(0, 68, 0, 7), u2(1, -76, 0, 24), nil, Enum.TextXAlignment.Left, 2).TextWrapped = false
	local key, value = Talismans.Main(item)
	K.label(f, dust and ("Bag full: +" .. dust .. " Dust") or Talismans.Text(key, value), 15, u2(0, 68, 0, 32), u2(1, -76, 0, 24), dust and C.soft or r.color, Enum.TextXAlignment.Left, 1.5).TextWrapped = false
	local card = { f = f }
	table.insert(cards, card)
	placeCards()
	task.delay(3.4, function()
		local at = table.find(cards, card)
		if at then
			table.remove(cards, at)
			K.tween(f, 0.25, { Position = cardAt(at, true) })
			task.wait(0.26)
			f:Destroy()
			placeCards()
		end
	end)
end
local function loot(item, pos, dust)
	local r = Config.Rarities[Talismans.Order[item.r]]
	if pos then
		local tall = 14 + item.r * 7
		Fx.Shaft(pos, tall, 2 + item.r * 0.8, 1.2 + item.r * 0.25, r.color, { from = 0.2, hold = 0.6, alpha = 0.15 })
		Fx.Burst(pos + Vector3.new(0, 3, 0), { tex = V.star, c1 = Color3.new(1, 1, 1), c2 = r.color, size = 1, count = 4 + item.r * 2, speed = 22, life = 0.7, gravity = 24 })
	end
	lootCard(item, dust)
	if item.r >= 5 then
		Hud.Announce(Talismans.Order[item.r]:upper() .. " LOOT!", item.u and (Talismans.SoulById[item.u].name .. ": " .. Talismans.SoulById[item.u].text) or Talismans.Name(item), r.color, 3.4, true)
		Sound.Play("hatch", 1, 0.8)
		Fx.Shake(0.8)
	else
		Sound.Play(item.r >= 3 and "unlock" or "equip", 0.9 + item.r * 0.1, 0.35)
	end
end

-- Buttons ---------------------------------------------------------------------------------------------------------------
local function buildButtons(root, ui)
	local row = new("Frame", { Name = "FightRow", BackgroundTransparency = 1, Size = UDim2.fromOffset(268, 54), Position = u2(1, -16, 0, 186), AnchorPoint = Vector2.new(1, 0), Parent = root })
	my.row = row
	local function btn(name, x, color, text, art)
		local b = K.button({ Parent = row, Size = UDim2.fromOffset(130, 52), Position = UDim2.fromOffset(x, 0), Color = color, Text = text, TextSize = 19, OnClick = function()
			State.Emit("OpenMenu", name)
		end })
		b.frame.Name = name
		b.label.Size = u2(1, -50, 0.44, 0)
		b.label.Position = u2(0.5, 20, 0.34, 0)
		K.emblem(b.face, art, Color3.new(1, 1, 1), color:Lerp(C.ink, 0.25), 38, u2(0, 5, 0.5, 0), Vector2.new(0, 0.5))
		local sub = K.label(b.face, "", 13, u2(0, 46, 1, -23), u2(1, -50, 0, 18), C.ivory, nil, 1.5)
		sub.TextWrapped = false
		local dot = new("Frame", { Name = "Badge", BackgroundColor3 = C.red, Size = UDim2.fromOffset(24, 24), Position = u2(1, 5, 0, -7), AnchorPoint = Vector2.new(1, 0), Visible = false, ZIndex = 5, Parent = b.frame })
		K.corner(dot, 12)
		K.stroke(dot, C.ink, 2)
		K.label(dot, "!", 18, u2(0, 0, 0, 0), u2(1, 0, 1, 0), nil, nil, 1.5).ZIndex = 6
		return b, sub, dot
	end
	my.gate, my.gateSub, my.gateDot = btn("Banner", 0, rgb(96, 84, 214), "SUMMON", { "crescent", "rays" })
	K.icon(my.gate.face, "Pearl", UDim2.fromOffset(22, 22), u2(0, 46, 1, -25))
	my.tal, my.talSub, my.talDot = btn("Talismans", 138, rgb(196, 76, 130), "STATUS", { "claw", "ring" })
	ui.side.Position = K.isTouch() and u2(1, -294, 0, 98) or u2(1, -16, 0, 248) -- (on a phone the round buttons lie below)
end

local function refresh(d)
	if not d.seals or not my.row then
		return
	end
	local seals = d.seals + (State.restricted and 0 or d.sealsPaid)
	local pearls = d.pearls + (State.restricted and 0 or d.pearlsPaid)
	my.gateSub.Text = Format.num(pearls)
	my.gateDot.Visible = seals + pearls / Gate.PerSeal >= 10 -- enough for ten at once
	local n = 0
	for _ in pairs(d.talismans or {}) do
		n += 1
	end
	my.talSub.Text = n .. " / " .. Talismans.Bag
	my.talDot.Visible = Tutorial.Better(d) -- a jewel in the bag beats the one worn
end

-- A line in the middle of the fight that says what to do.
local hintN = 0
local function hint(text, color, seconds)
	hintN += 1
	local n = hintN
	my.hint.Text, my.hint.TextColor3, my.hint.Visible = text, color or GOLD, true
	my.hintScale.Scale = 1.4
	K.tween(my.hintScale, 0.2, { Scale = 1 }, Enum.EasingStyle.Back)
	task.delay(seconds or 2, function()
		if n == hintN then
			my.hint.Visible = false
		end
	end)
end
FightHud.Hint = hint

function FightHud.Start()
	local ui, root = Hud.ui, Hud.root
	my.layer = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 7, Parent = root })
	local island, titan = dress(ui.boss), dress(ui.titan)
	ui.bossL.ZIndex, ui.titanL.ZIndex = 6, 6
	buildStyle(root)
	buildButtons(root, ui)
	my.hint = K.text({ Parent = my.layer, Text = "", Size = UDim2.fromOffset(700, 46), Position = u2(0.5, 0, 0.36, 0), AnchorPoint = Vector2.new(0.5, 0.5), MaxSize = 38, Visible = false }, 4)
	my.hintScale = new("UIScale", { Parent = my.hint })
	State.On("BossBar", function(name, _, _, kind)
		if not name then
			island.boss(nil)
			my.kind = nil
		elseif kind and kind ~= my.kind then
			my.kind = kind
			island.boss(kind)
		end
	end)
	State.On("BossBreak", function(share)
		local bar = me:GetAttribute("InTitan") and titan or island
		bar.brk(share)
	end)
	State.On("BossPhaseIs", function(n)
		local bar = me:GetAttribute("InTitan") and titan or island
		bar.turn(n)
	end)
	State.On("Broken", function(e, seconds)
		if e.titan then
			titan.broken(seconds)
		elseif e.boss then
			island.broken(seconds)
		end
	end)
	State.On("Fx:TitanSpawn", function(info)
		titan.boss(info.id)
		if info.phase then
			titan.turn(info.phase)
		end
	end)
	local function off()
		titan.boss(nil)
	end
	State.On("Fx:TitanGone", off)
	State.On("Fx:TitanWin", off)
	State.On("Fx:TitanLose", off)

	State.On("Hint", hint)
	State.On("Elite", function(trait, def)
		hint(trait.name:upper() .. " " .. def.name:upper() .. "  -  " .. trait.text, trait.c, 2.4)
		Sound.Play("boss", 1.5, 0.28)
	end)
	State.On("LuckyCame", function()
		hint("TREASURE SPIRIT!  Catch it before it slips away", Config.Lucky.c, 2.6)
		Sound.Play("unlock", 1.3, 0.6)
	end)
	State.On("Fx:Loot", loot)

	State.On("Duel", function(on)
		my.row.Visible = not on
	end)
	-- on the training isle this row is away, but for the lesson about Status
	State.On("Isle", function(on, status)
		my.row.Visible = not on or status == true
		my.gate.frame.Visible = not on
	end)
	State.On("Full", refresh)
	State.On("Stats", refresh)
end

return FightHud
