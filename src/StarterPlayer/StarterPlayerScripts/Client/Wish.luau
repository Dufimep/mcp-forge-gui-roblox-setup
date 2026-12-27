-- StarterPlayer.StarterPlayerScripts.Client.Wish (ModuleScript)
-- What a draw at the Spirit Gate looks like, from the first wave to the last card. Its scenes are WishSky (sea, clouds, the
-- line) and WishHall (whoever steps into the light). The server has rolled long before; nothing here decides anything.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Gate = require(ReplicatedStorage.Shared.Gate)
local Moves = require(ReplicatedStorage.Shared.Moves)
local Talismans = require(ReplicatedStorage.Shared.Talismans)
local State = require(script.Parent.State)
local Sound = require(script.Parent.Sound)
local K = require(script.Parent.UIKit)
local Fx = require(script.Parent.Fx)
local U = require(script.Parent.UltKit)
local W = require(script.Parent.WishKit)
local Sky = require(script.Parent.WishSky)
local Hall = require(script.Parent.WishHall)
local C, new = K.C, K.new
local V, WHITE, rnd = U.V, U.WHITE, U.rnd
local rgb = Color3.fromRGB
local u2, MID = UDim2.new, Vector2.new(0.5, 0.5)
local Assets = ReplicatedStorage:WaitForChild("Assets")
local TONE, DEEP, STARS, rank, sound, flash, shoot, wait, starRow, PIC = W.TONE, W.DEEP, W.STARS, W.rank, W.sound, W.flash, W.shoot, W.wait, W.starRow, W.PIC

local Wish = {}
Wish.Rank, Wish.Tone, Wish.Deep, Wish.Stars, Wish.StarRow = rank, TONE, DEEP, STARS, starRow

local SMALL = { relics = { "Relic" }, souls = { "Soul" }, dust = { "Dust" }, coins = { "Coin" }, talisman = { "Necklace" } }
-- what a result is called and drawn with
function Wish.Look(r)
	if r.kind == "guardian" then
		local g = Config.Guardians[Config.GuardianIndex[r.id]]
		local def = Config.Form(g, 5) -- the owner's own shows what it can become
		return { name = g.name, rarity = g.rarity, group = "Guardians", def = def, figure = def.look, word = Moves.Form(g.id, 5) }
	elseif r.kind == "beast" then
		local b = Config.BeastById[r.id]
		return { name = b.name, rarity = b.rarity, group = "Beasts", def = b, word = "Spirit Beast" }
	elseif r.kind == "summon" then
		local s = Config.Summons[r.id]
		return { name = s.name, rarity = s.rarity, group = "Summons", def = s, word = "Summon" }
	elseif r.kind == "talisman" then
		local rar = Talismans.Order[r.rarity]
		return { name = rar .. " Jewel", rarity = rar, icon = ({ "Ring", "Bracelet", "Belt", "Earring", "Necklace", "Jade", "Crown" })[r.rarity] or "Necklace" }
	elseif r.kind == "potion" then
		return { name = r.text, icon = r.key == "coins" and "PotionCoins" or "PotionPower" }
	end
	local s = SMALL[r.kind]
	return { name = r.text, icon = s[1], tint = s[2] }
end

-- Everything else comes flying up out of the clouds and turns once in the light ------------------------------------------------
local function trinket(s, r, look, alone, nth)
	local k = rank(r)
	local tone = look.rarity and Config.Rarities[look.rarity].color or TONE[k]
	local fresh = s.stage ~= "throat"
	local th = Sky.Throat(s)
	th.v = 26
	th.dye(tone:Lerp(WHITE, 0.06), tone:Lerp(DEEP[k], 0.35), 0.85 + k * 0.12)
	if fresh or not s.drift then
		s.drift = true
		shoot(s, function(x)
			return CFrame.lookAt(th.eye, th.eye + th.bend * 0.4 + Vector3.new(math.sin(x * 0.5) * 6, math.cos(x * 0.4) * 5, -100)) * CFrame.Angles(0, 0, math.sin(x * 0.3) * 0.12), 74
		end)
	end
	flash(s, tone:Lerp(WHITE, 0.5), 0.35 + k * 0.12, 0.3)
	sound(k == 2 and "unlock" or "click", k == 2 and 1.1 or rnd(0.95, 1.15), k == 2 and 0.8 or 0.6)
	sound("levelup", 1.2 - k * 0.1, 0.35)
	local w = W.words(s)
	local at = UDim2.fromScale(0.5, 0.43)
	local side = nth % 2 == 0 and 1 or -1
	-- behind it: its light, a dial that turns, for the better ones light broken into colours
	local function back(image, px0, px, color, alpha, turn, seconds)
		local im = K.icon(w, image, UDim2.fromOffset(px0, px0), at, MID)
		im.ImageColor3, im.ImageTransparency = color, alpha
		K.tween(im, seconds, { Size = UDim2.fromOffset(px, px), Rotation = turn }, Enum.EasingStyle.Quint)
		return im
	end
	back(V.glow, 200, 620, tone, 0.3, 0, 0.5)
	back(V.rays, 240, 620, tone:Lerp(WHITE, 0.2), 0.45, 50 * side, 1.6)
	back(PIC.dial, 760, 440, tone:Lerp(WHITE, 0.5), 0.25, 90 * side, 0.9)
	if k >= 2 then
		back(PIC.prism, 120, 560, WHITE, 0.25, 0, 0.6)
	end
	for i = 1, s.low and 3 or 4 + k * 2 do
		local a = i * 2.4 + nth
		local b = W.shard(w, 30 + i * 17 % 46, at, i * 5)
		b.ImageColor3 = tone:Lerp(WHITE, 0.6)
		K.tween(b, 0.9, { Position = u2(0.5, math.cos(a) * (190 + i * 31 % 90), 0.43, math.sin(a) * (150 + i * 23 % 60)), Rotation = 200 * side, ImageTransparency = 0.25 }, Enum.EasingStyle.Quint)
	end
	local star = K.icon(w, V.gleam, UDim2.fromOffset(90, 90), at, MID)
	star.ZIndex = 4
	K.tween(star, 0.4, { Size = UDim2.fromOffset(560, 560), ImageTransparency = 1, Rotation = 30 })
	local im = K.icon(w, look.icon, UDim2.fromOffset(210, 210), u2(0.5, 260 * side, 0.62, 0), MID)
	im.ImageColor3 = look.tint or WHITE
	im.Rotation, im.ZIndex = -38 * side, 3
	local sc = new("UIScale", { Scale = 0.15, Parent = im })
	K.tween(sc, 0.34, { Scale = 1 }, Enum.EasingStyle.Back)
	K.tween(im, 0.34, { Position = at, Rotation = 0 }, Enum.EasingStyle.Quint)
	local name = K.label(w, look.name, 46, u2(0.5, 60 * side, 0.745, 0), UDim2.fromOffset(1000, 58), WHITE, nil, 0, W.TITLE)
	name.AnchorPoint = MID
	K.tween(name, 0.4, { Position = UDim2.fromScale(0.5, 0.745) }, Enum.EasingStyle.Quint)
	local rule = new("Frame", { BackgroundColor3 = tone:Lerp(WHITE, 0.4), BorderSizePixel = 0, Size = UDim2.fromOffset(0, 2), Position = u2(0.5, 0, 0.745, 36), AnchorPoint = MID, Parent = w })
	new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1) }), Parent = rule })
	K.tween(rule, 0.5, { Size = UDim2.fromOffset(620, 2) }, Enum.EasingStyle.Quint)
	starRow(w, STARS[k], tone, 30, u2(0.5, 0, 0.745, 64), MID, 0.12)
	wait(s, 0.24)
	wait(s, alone and 6 or k == 2 and 1.6 or 0.95, true)
end

-- All of it side by side ---------------------------------------------------------------------------------------------------
local function summary(s, results, best)
	s.skip.Visible = false
	s.skipped = false
	local th = Sky.Throat(s)
	th.v = 14
	th.dye(TONE[best]:Lerp(WHITE, 0.1), s.banner.c2:Lerp(s.banner.c, 0.4), 0.7)
	shoot(s, function(x)
		return CFrame.lookAt(th.eye, th.eye + th.bend * 0.4 + Vector3.new(0, 0, -100)) * CFrame.Angles(0, 0, math.sin(x * 0.2) * 0.1), 66
	end)
	flash(s, WHITE, 0.6, 0.4)
	local w = W.words(s)
	local dim = new("Frame", { BackgroundColor3 = rgb(6, 5, 18), BackgroundTransparency = 0.45, Size = u2(1, 400, 1, 300), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = MID, Parent = w })
	new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.3, 0.7), NumberSequenceKeypoint.new(0.7, 0.7), NumberSequenceKeypoint.new(1, 0) }), Parent = dim })
	local head = K.label(w, s.banner.name:upper(), 30, u2(0.5, 0, 0.085, 0), UDim2.fromOffset(1000, 40), WHITE, nil, 0, W.WIDE)
	head.AnchorPoint = MID
	local rule = new("Frame", { BackgroundColor3 = s.banner.c:Lerp(WHITE, 0.3), BorderSizePixel = 0, Size = UDim2.fromOffset(0, 2), Position = u2(0.5, 0, 0.085, 30), AnchorPoint = MID, Parent = w })
	new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1) }), Parent = rule })
	K.tween(rule, 0.7, { Size = UDim2.fromOffset(900, 2) }, Enum.EasingStyle.Quint)
	-- the best stands first
	local order = {}
	for i, r in ipairs(results) do
		order[i] = { r = r, i = i }
	end
	table.sort(order, function(a, b)
		local x, y = rank(a.r), rank(b.r)
		return x == y and a.i < b.i or x > y
	end)
	local wide, high = 112, 452
	for i, o in ipairs(order) do
		local r = o.r
		local k, look = rank(r), Wish.Look(r)
		local rar = look.rarity and Config.Rarities[look.rarity]
		local tone = k == 4 and TONE[4] or rar and rar.color or TONE[k]
		local x = (i - (#order + 1) / 2) * (wide + 8)
		-- light behind the great ones, before the card itself
		if k >= 3 then
			local g = K.icon(w, V.glow, UDim2.fromOffset(wide * 3.4, high * 1.35), u2(0.5, x, 0.53, 0), MID)
			g.ScaleType, g.ImageColor3, g.ImageTransparency = Enum.ScaleType.Stretch, tone, 1
			K.tween(g, 1, { ImageTransparency = 0.35 })
		end
		local f = new("Frame", { Name = "Card", BackgroundColor3 = WHITE, Size = UDim2.fromOffset(wide, high), AnchorPoint = MID, Position = u2(0.5, x + 900, 0.53, i % 2 == 0 and 260 or -260), Rotation = 24, ClipsDescendants = true, ZIndex = 2, Parent = w })
		K.corner(f, 6)
		K.stroke(f, k == 4 and rgb(255, 226, 150) or tone:Lerp(WHITE, k >= 3 and 0.35 or 0.1), k >= 3 and 3.5 or 1.5)
		K.gradient(f, WHITE, WHITE, 90).Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, rgb(10, 9, 26)), ColorSequenceKeypoint.new(0.45, DEEP[k]:Lerp(rgb(10, 9, 26), 0.35)), ColorSequenceKeypoint.new(1, tone:Lerp(DEEP[k], 0.25)) })
		local cloud = K.icon(f, PIC.ring_b, UDim2.fromOffset(wide * 4, wide * 4), u2(0.5, 0, 0.42, 0), MID)
		cloud.ImageColor3, cloud.ImageTransparency, cloud.Rotation = tone, 0.35, i * 40
		K.tween(cloud, 30, { Rotation = i * 40 + 200 }, Enum.EasingStyle.Linear)
		local glow = K.icon(f, V.glow, UDim2.fromOffset(wide * 2.4, wide * 2.4), u2(0.5, 0, 0.44, 0), MID)
		glow.ImageColor3, glow.ImageTransparency = tone, 0.4
		if k >= 3 then
			local win = K.icon(f, PIC.rose, UDim2.fromOffset(wide * 2.5, wide * 2.5), u2(0.5, 0, 0.36, 0), MID)
			win.ImageColor3, win.ImageTransparency = tone, 0.45
			K.tween(win, 30, { Rotation = 160 }, Enum.EasingStyle.Linear)
		end
		local art = look.group and Assets[look.group]:FindFirstChild(look.figure or r.id)
		if art then
			K.viewport(f, art, UDim2.fromOffset(wide * 2.1, high * 0.7), u2(0.5, 0, 0.42, 0), MID, { side = 0.35, zoom = 0.98 }).frame.ZIndex = 3
		else
			local im = K.icon(f, look.icon, UDim2.fromOffset(88, 88), u2(0.5, 0, 0.42, 0), MID)
			im.ImageColor3, im.ZIndex = look.tint or WHITE, 3
		end
		local foot = new("Frame", { BackgroundColor3 = rgb(8, 7, 20), Size = UDim2.new(1, 0, 0, 170), Position = UDim2.fromScale(0, 1), AnchorPoint = Vector2.new(0, 1), ZIndex = 4, Parent = f })
		new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.45, 0.25), NumberSequenceKeypoint.new(1, 0.1) }), Parent = foot })
		local name = K.label(f, look.name, 15, u2(0, 5, 1, -108), u2(1, -10, 0, 52), WHITE, nil, 0, W.TITLE)
		name.ZIndex = 5
		starRow(f, STARS[k], k >= 3 and rgb(255, 224, 130) or tone:Lerp(WHITE, 0.4), 13, u2(0.5, 0, 1, -34), MID).ZIndex = 5
		local tag = r.new and "NEW" or r.full and "FULL" or r.stars and "STAR " .. r.stars
		if tag then
			local t = new("Frame", { BackgroundColor3 = r.new and rgb(150, 255, 190) or C.gold, Size = UDim2.new(1, 0, 0, 24), ZIndex = 5, Parent = f })
			K.label(t, tag, 14, UDim2.new(), UDim2.fromScale(1, 1), rgb(16, 20, 40), nil, 0, W.TITLE)
		end
		-- a gleam that runs over the card once it has landed
		local gleam = new("Frame", { BackgroundColor3 = WHITE, BackgroundTransparency = 0, Size = UDim2.new(1.6, 0, 0, 120), Position = UDim2.new(0.5, 0, 0, -140), AnchorPoint = MID, Rotation = -24, ZIndex = 6, Parent = f })
		new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.45), NumberSequenceKeypoint.new(1, 1) }), Parent = gleam })
		task.delay(0.045 * i, function()
			if f.Parent then
				K.tween(f, 0.55, { Position = u2(0.5, x, 0.53, 0), Rotation = 0 }, Enum.EasingStyle.Quint)
				sound("click", 0.85 + i * 0.05, 0.4)
				task.wait(0.4)
				if gleam.Parent then
					K.tween(gleam, 0.6, { Position = UDim2.new(0.5, 0, 1, 160) })
				end
			end
		end)
	end
	local tip = K.label(w, "TAP TO CONTINUE", 15, u2(0.5, 0, 0.955, 0), UDim2.fromOffset(400, 24), rgb(214, 220, 245), nil, 0, W.WIDE)
	tip.AnchorPoint = MID
	wait(s, 0.9)
	s.skipped = false
	wait(s, 30, true)
end

-- Shows a whole draw. Yields until it is over; layer is the full-screen frame the words go to.
function Wish.Play(bannerId, results, layer)
	local banner = Gate.ById[bannerId]
	local t0 = os.clock()
	while State.casting and os.clock() - t0 < 8 do
		task.wait()
	end
	local best = 1
	for _, r in ipairs(results) do
		best = math.max(best, rank(r))
	end
	Sound.Duck(8)
	local s
	local ok, err = pcall(function()
		s = W.open(banner, layer)
		if Sky.Sea(s) then
			Sky.Comet(s, results, best)
		end
		local nth = 0
		for _, r in ipairs(results) do
			local look = Wish.Look(r)
			if look.group then
				if not s.skipped or r.top then
					if r.top and not s.skipped then
						Sky.Line(s, rank(r))
					end
					Hall.Arrive(s, r, look)
					s.drift = false
				end
			elseif not s.skipped then
				nth += 1
				trinket(s, r, look, #results == 1, nth)
			end
		end
		if #results > 1 then
			summary(s, results, best)
		end
		flash(s, rgb(4, 3, 12), 1, 0.01)
		s.flash.BackgroundTransparency = 0
		task.wait(0.05)
	end)
	if s then
		W.close(s)
	end
	if not ok then
		error(err, 0)
	end
end

return Wish
