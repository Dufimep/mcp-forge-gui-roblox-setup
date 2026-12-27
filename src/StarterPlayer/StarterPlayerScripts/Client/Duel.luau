-- StarterPlayer.StarterPlayerScripts.Client.Duel (ModuleScript)
-- One against one as you see it: the opponent (a player, or a guardian's Echo drawn here from the server's stream),
-- the fight's own HUD, the countdown, the knock-out and the result. The server decides all of it.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local Format = require(ReplicatedStorage.Shared.Format)
local Moves = require(ReplicatedStorage.Shared.Moves)
local State = require(script.Parent.State)
local Sound = require(script.Parent.Sound)
local K = require(script.Parent.UIKit)
local Fx = require(script.Parent.Fx)
local Alive = require(script.Parent.Alive)
local Cosmetics = require(script.Parent.Cosmetics)
local CharAnim = require(script.Parent.CharAnim)
local StrikeFx = require(script.Parent.StrikeFx)
local Enemies = require(script.Parent.Enemies)
local FormView = require(script.Parent.FormView)
local C, new = K.C, K.new
local V = K.Icons.Vfx
local rgb = Color3.fromRGB
local WHITE = Color3.new(1, 1, 1)
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local me = Players.LocalPlayer
local D = Config.Duel

local Duel = { match = nil }
local ui = {}
local root
local HUES = { rgb(86, 176, 255), rgb(255, 104, 92) } -- you, your rival
local ECHO_HEIGHT = 9.5

local function u2(a, b, c, d)
	return UDim2.new(a, b, c, d)
end

local function guardian(id)
	return Config.Guardians[Config.GuardianIndex[id] or 1]
end

-- your side of the screen is the left one; a spectator sees the first fighter there
local function seat(side)
	local you = Duel.match and Duel.match.you or 1
	return (you == 2) and 3 - side or side
end

local function characterOf(side)
	local s = Duel.match and Duel.match.sides[side]
	local p = s and s.userId and Players:GetPlayerByUserId(s.userId)
	return p and p.Character, p
end

-- The Echo: a guardian that fights on its own ------------------------------------------------------------------------
local echo

local function clearEcho()
	if echo then
		Cosmetics.Undress(echo.rig)
		echo.rig:kill()
		echo.part:Destroy()
		echo = nil
	end
	Enemies.foe = nil
end

local function makeEcho(card, center, side)
	clearEcho()
	local def = guardian(card.guardian)
	local part = new("Part", { Name = "Echo", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.new(4, ECHO_HEIGHT, 3), Parent = workspace.ClientFx })
	local rig = Cosmetics.BuildGuardian(def, card.stage, ECHO_HEIGHT, workspace.ClientFx)
	local at = center + Vector3.new(side == 1 and -D.apart or D.apart, 0, 0)
	echo = {
		foe = true, id = "duel", def = { radius = 2.4, height = ECHO_HEIGHT, name = card.name }, g = def, stage = card.stage, rig = rig, part = part, side = side,
		pos = at, target = at, yaw = side == 1 and -math.pi / 2 or math.pi / 2, born = os.clock(), alpha = 1, fall = nil, punch = 0,
	}
	echo.targetYaw = echo.yaw
	part.CFrame = CFrame.new(at + Vector3.new(0, ECHO_HEIGHT * 0.5, 0))
	return echo
end

local function windTime(act)
	return act.keys[2] and act.keys[2].t or act.len * 0.3
end

local function stepEcho(dt, now)
	local e = echo
	if not e then
		return
	end
	local rig, h = e.rig, ECHO_HEIGHT
	e.pos = e.pos:Lerp(e.target, 1 - math.exp(-(e.dashing and now < e.dashing and 26 or 13) * dt))
	e.yaw += ((e.targetYaw - e.yaw + math.pi) % (2 * math.pi) - math.pi) * (1 - math.exp(-10 * dt))
	local fwd, up, turn = 0, 0, 0
	if e.act then
		-- the wind-up is stretched to the server's timing, the blow itself is quick
		local peak = windTime(e.act)
		if e.windUntil then
			e.t = peak * math.clamp(1 - (e.windUntil - now) / e.windLen, 0, 1)
			if now > e.windUntil + 0.6 then
				e.act, e.windUntil = nil, nil
			end
		else
			e.t += dt * (e.rate or 1.3)
		end
		if e.act and e.t >= e.act.len then
			e.act = nil
		end
	end
	if e.act then
		fwd, up = Cosmetics.Pose(rig, e.act, e.t, 1 - math.exp(-24 * dt), now)
		if e.act.spin and not e.windUntil then
			turn = math.min(1, e.t / (e.act.len * 0.8)) * math.rad(e.act.spin)
		end
	else
		Cosmetics.Pose(rig, nil, 0, 1 - math.exp(-9 * dt), now)
	end
	local cf = CFrame.new(e.pos + Vector3.new(0, 0.35 + math.sin(now * 1.7) * 0.22, 0)) * CFrame.Angles(0, e.yaw, 0) * CFrame.new(0, up * h * 0.7, -fwd * h * 0.45) * CFrame.Angles(0, turn, 0)
	local want = rig.def.look and 0 or math.max(0.06, rig.base * 0.4)
	if e.fall then
		-- it drops to its knees, tips over and goes back to light
		local a = math.min(1, (now - e.fall) / 1.5)
		local drop = 1 - (1 - math.min(1, a * 2.2)) ^ 3
		cf = CFrame.new(e.pos - Vector3.new(0, drop * h * 0.2, 0)) * CFrame.Angles(0, e.yaw, 0) * CFrame.Angles(math.rad(-34 * drop - 40 * math.max(0, a - 0.35)), 0, math.rad(9 * drop))
		want = math.clamp((a - 0.45) / 0.5, 0.05, 1)
	else
		cf *= Alive.Lean(rig, e.act and 0.4 or 1)
	end
	e.punch = math.max(0, e.punch - dt * 6)
	local grow = math.min(1, (now - e.born) / 0.7)
	rig:scale((0.3 + 0.7 * (1 - (1 - grow) ^ 3)) * (1 + e.punch * 0.05))
	rig:put(cf)
	e.alpha += (want - e.alpha) * (1 - math.exp(-9 * dt))
	rig:alpha(e.alpha)
	Cosmetics.WingsFollow(rig, cf, now, e.alpha)
	Cosmetics.WearFollow(rig, cf, now, e.alpha)
	e.part.CFrame = CFrame.new(e.pos + Vector3.new(0, h * 0.5, 0))
	if e.shieldUntil then
		if now > e.shieldUntil then
			e.shieldUntil = nil
		elseif now > (e.shieldTick or 0) then
			e.shieldTick = now + 0.16
			local at = e.part.Position
			Fx.Sprite(at, V.ring, e.g.c1, h * 0.92, h * 1.12, 0.3, { spin = 90 })
			Fx.Sprite(at, V.seal, e.g.c2, h * 0.7, h * 0.78, 0.3, { spin = -60 })
		end
	end
end

-- A blow has landed on the foe (Combat draws the numbers).
function Duel.Flash(e, crit)
	if e.rig then
		e.punch = 1
		if os.clock() - (e.joltAt or 0) > 0.09 then
			e.joltAt = os.clock()
			e.rig:jolt(crit and 0.9 or 0.55)
		end
	elseif e.char then
		CharAnim.Play(e.char, "flinch", 1)
	end
end

-- HUD -------------------------------------------------------------------------------------------------------------------
local function lifeBar(parent, left)
	local W = 330
	local box = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(W, 92), Position = u2(0.5, left and -48 or 48, 0, 0), AnchorPoint = Vector2.new(left and 1 or 0, 0), Parent = parent })
	local anchor = left and 1 or 0
	local back = new("Frame", { BackgroundColor3 = C.deep, Size = u2(1, 0, 0, 36), Position = u2(0, 0, 0, 26), Parent = box })
	K.corner(back, 12)
	K.stroke(back, C.ink, 3)
	local clip = new("Frame", { BackgroundTransparency = 1, Size = u2(1, -8, 1, -8), Position = UDim2.fromOffset(4, 4), ClipsDescendants = true, Parent = back })
	local function layer(color, z)
		local f = new("Frame", { BackgroundColor3 = color, Size = UDim2.fromScale(1, 1), Position = UDim2.fromScale(anchor, 0), AnchorPoint = Vector2.new(anchor, 0), ZIndex = z, Parent = clip })
		K.corner(f, 8)
		return f
	end
	local ghost = layer(rgb(255, 236, 170), 1)
	local fill = layer(HUES[left and 1 or 2], 2)
	K.gradient(fill, WHITE, rgb(178, 178, 200))
	local align = left and Enum.TextXAlignment.Left or Enum.TextXAlignment.Right
	local name = K.label(box, "", 20, u2(0, left and 58 or 0, 0, 0), u2(1, -58, 0, 24), nil, align, 2.5)
	name.TextWrapped = false
	name.TextTruncate = Enum.TextTruncate.AtEnd
	local num = K.label(back, "", 17, u2(0, 0, 0, 0), u2(1, 0, 1, 0), nil, nil, 2)
	num.ZIndex = 3
	local sub = K.label(box, "", 15, u2(0, left and 0 or 76, 0, 66), u2(1, -76, 0, 20), C.soft, align, 2)
	sub.TextWrapped = false
	local crest = K.emblem(box, nil, WHITE, C.blue, 50, u2(left and 0 or 1, left and -2 or 2, 0, -8), Vector2.new(left and 0 or 1, 0))
	crest.frame.ZIndex = 4
	K.stroke(crest.frame, C.ink, 3)
	local pips = {}
	for i = 1, D.wins do
		local p = new("Frame", { BackgroundColor3 = C.deep, Size = UDim2.fromOffset(20, 20), Position = u2(left and 1 or 0, left and -(i * 28) + 4 or (i - 1) * 28 + 4, 0, 68), Rotation = 45, Parent = box })
		K.corner(p, 4)
		K.stroke(p, C.ink, 2.5)
		pips[i] = p
	end
	local shown = 1
	local bar = { box = box, value = 1 }
	function bar.set(hp, max)
		local v = math.clamp(hp / max, 0, 1)
		bar.value = v
		fill.Size = UDim2.fromScale(v, 1)
		num.Text = tostring(math.ceil(hp))
		if v > shown then
			shown = v
		end
	end
	function bar.step(dt)
		if shown > bar.value then
			shown = math.max(bar.value, shown - dt * math.max(0.12, (shown - bar.value) * 2.2))
		end
		ghost.Size = UDim2.fromScale(shown, 1)
	end
	function bar.card(s)
		local def = guardian(s.guardian)
		name.Text = s.name
		sub.Text = s.echo and ("Echo " .. s.echo .. " / " .. #D.echoes) or Config.DuelRank(s.points or 0).name
		sub.TextColor3 = s.echo and def.c1 or Config.DuelRank(s.points or 0).c
		crest.set(K.Icons.UltArt[def.id], def.c1, def.c2)
	end
	function bar.wins(n)
		for i, p in ipairs(pips) do
			local on = i <= n
			if on and p.BackgroundColor3 ~= C.gold then
				local sc = p:FindFirstChildOfClass("UIScale") or new("UIScale", { Parent = p })
				sc.Scale = 2.2
				K.tween(sc, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
			end
			p.BackgroundColor3 = on and C.gold or C.deep
		end
	end
	return bar
end

local function buildHud()
	local f = new("Frame", { Name = "Fight", BackgroundTransparency = 1, Size = UDim2.fromOffset(780, 96), Position = u2(0.5, 0, 0, 12), AnchorPoint = Vector2.new(0.5, 0), Visible = false, Parent = root })
	ui.fight = f
	ui.bars = { lifeBar(f, true), lifeBar(f, false) }
	local clock = new("Frame", { BackgroundColor3 = C.navy, Size = UDim2.fromOffset(74, 66), Position = u2(0.5, 0, 0, 6), AnchorPoint = Vector2.new(0.5, 0), Parent = f })
	K.corner(clock, 20)
	K.stroke(clock, C.gold, 3)
	ui.clock = K.label(clock, "", 34, u2(0, 0, 0, 0), u2(1, 0, 1, -2), nil, nil, 3)
	ui.round = K.label(f, "", 15, u2(0.5, -50, 0, 74), UDim2.fromOffset(100, 20), C.gold, nil, 2)
	ui.leave = K.button({ Parent = root, Size = UDim2.fromOffset(118, 42), Position = u2(1, -14, 0, 14), AnchorPoint = Vector2.new(1, 0), Color = C.red, Text = "Give up", TextSize = 20, OnClick = function()
		if Duel.match and Duel.match.you == 0 then
			State.Request("DuelWatch", 0)
		elseif ui.sure and os.clock() < ui.sure then
			ui.sure = nil
			State.Request("DuelLeave")
		else
			-- leaving loses the duel: ask once more on the same button
			ui.sure = os.clock() + 2.5
			ui.leave.set("Sure?", C.orange)
		end
	end })
	ui.leave.frame.Visible = false
	-- the big word in the middle
	local w = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(900, 170), Position = UDim2.fromScale(0.5, 0.36), AnchorPoint = Vector2.new(0.5, 0.5), Visible = false, ZIndex = 5, Parent = root })
	ui.word = w
	ui.wordScale = new("UIScale", { Parent = w })
	ui.wordL = K.label(w, "", 96, u2(0, 0, 0, 0), u2(1, 0, 0, 110), C.gold, nil, 7)
	ui.wordS = K.label(w, "", 26, u2(0, 0, 0, 112), u2(1, 0, 0, 34), WHITE, nil, 3.5)
end

local function word(text, sub, color, hold)
	ui.wordL.Text, ui.wordS.Text = text, sub or ""
	ui.wordL.TextColor3 = color or C.gold
	ui.word.Visible = true
	ui.wordScale.Scale = 2.1
	K.tween(ui.wordScale, 0.26, { Scale = 1 }, Enum.EasingStyle.Back)
	local id = {}
	ui.wordId = id
	task.delay(hold or 1.2, function()
		if ui.wordId == id then
			K.tween(ui.wordScale, 0.16, { Scale = 0 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			task.wait(0.17)
			if ui.wordId == id then
				ui.word.Visible = false
			end
		end
	end)
end

-- Before the first round: both fighters slide in from their sides.
local function splash(m, seconds)
	local layer = new("Frame", { BackgroundColor3 = C.ink, BackgroundTransparency = 0.35, Size = UDim2.fromScale(1, 1), ZIndex = 4, Parent = root })
	local views = {}
	for i = 1, 2 do
		local s = m.sides[seat(i)]
		local def = guardian(s.guardian)
		local left = i == 1
		local x = left and 0 or 1
		local band = new("Frame", { BackgroundColor3 = def.c2:Lerp(C.ink, 0.45), Size = u2(0.5, -6, 0, 230), Position = u2(left and -0.6 or 1.6, 0, 0.5, 0), AnchorPoint = Vector2.new(x, 0.5), Parent = layer })
		K.gradient(band, left and rgb(120, 120, 140) or WHITE, left and WHITE or rgb(120, 120, 140), 0)
		K.pattern(band, 0.86)
		new("Frame", { BackgroundColor3 = def.c1, Size = u2(1, 0, 0, 5), Parent = band })
		new("Frame", { BackgroundColor3 = def.c1, Size = u2(1, 0, 0, 5), Position = u2(0, 0, 1, -5), Parent = band })
		local v = FormView.New(band, { Size = UDim2.fromOffset(250, 290), Position = u2(left and 1 or 0, left and -20 or 20, 1, 6), AnchorPoint = Vector2.new(left and 1 or 0, 1) }, { turn = false })
		v.set(def.id, math.max(1, s.stage))
		task.delay(0.45, v.strike)
		views[i] = v
		local align = left and Enum.TextXAlignment.Right or Enum.TextXAlignment.Left
		local tx = left and u2(0, 14, 0, 0) or u2(0, 270, 0, 0)
		local wide = u2(1, -284, 0, 0)
		local n = K.label(band, s.name, 34, tx + u2(0, 0, 0, 62), wide + u2(0, 0, 0, 44), nil, align, 4)
		n.TextWrapped = false
		n.TextScaled = true
		new("UITextSizeConstraint", { MaxTextSize = 34, Parent = n })
		local rank = Config.DuelRank(s.points or 0)
		K.label(band, s.echo and ("Echo " .. s.echo .. " of " .. #D.echoes) or rank.name, 22, tx + u2(0, 0, 0, 108), wide + u2(0, 0, 0, 28), s.echo and def.c1 or rank.c, align, 3)
		K.label(band, Moves.Form(def.id, math.max(1, s.stage)), 18, tx + u2(0, 0, 0, 138), wide + u2(0, 0, 0, 24), C.soft, align, 2.5)
		K.tween(band, 0.32, { Position = u2(x, 0, 0.5, 0) }, Enum.EasingStyle.Back)
	end
	local vs = K.label(layer, "VS", 92, UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(220, 120), C.gold, nil, 8)
	vs.AnchorPoint = Vector2.new(0.5, 0.5)
	vs.ZIndex = 6
	local sc = new("UIScale", { Scale = 0, Parent = vs })
	task.delay(0.26, function()
		sc.Scale = 2.6
		K.tween(sc, 0.22, { Scale = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		Sound.Play("crit", 0.7, 0.7)
		Fx.Shake(1)
	end)
	Sound.Play("equip", 0.9)
	Fx.Run(seconds, function(_, dt)
		for _, v in ipairs(views) do
			v.step(dt or 1 / 60)
		end
	end)
	task.delay(seconds - 0.25, function()
		K.tween(layer, 0.24, { BackgroundTransparency = 1 })
		for _, b in ipairs(layer:GetChildren()) do
			if b:IsA("Frame") then
				K.tween(b, 0.24, { Position = b.AnchorPoint.X < 0.5 and u2(-0.6, 0, 0.5, 0) or u2(1.6, 0, 0.5, 0) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			end
		end
		K.tween(sc, 0.2, { Scale = 0 })
		task.wait(0.26)
		for _, v in ipairs(views) do
			v.clear()
		end
		layer:Destroy()
	end)
end

-- The result ---------------------------------------------------------------------------------------------------------------
local function buildResult()
	local f = K.panel(root, UDim2.fromOffset(560, 440), u2(0.5, 0, 0.53, 0), Vector2.new(0.5, 0.5))
	f.Name = "Result"
	f.Visible = false
	f.Active = true
	f.ZIndex = 6
	K.pattern(f, 0.94, 20)
	ui.res = f
	ui.resScale = new("UIScale", { Parent = f })
	f:GetPropertyChangedSignal("Visible"):Connect(function()
		State.Emit("Result", f.Visible)
	end)
	ui.resT = K.label(f, "", 62, u2(0, 0, 0, 12), u2(1, 0, 0, 70), C.gold, nil, 5)
	ui.resS = K.label(f, "", 21, u2(0, 20, 0, 82), u2(1, -40, 0, 26), C.soft, nil, 2.5)
	local card = new("Frame", { BackgroundColor3 = C.deep, BackgroundTransparency = 0.1, Size = u2(1, -48, 0, 92), Position = UDim2.fromOffset(24, 118), Parent = f })
	K.corner(card, 16)
	K.stroke(card, C.ink, 3)
	ui.resCrest = K.emblem(card, { "star", "rays" }, C.gold, C.orange, 62, u2(0, 14, 0.5, 0), Vector2.new(0, 0.5))
	K.stroke(ui.resCrest.frame, C.ink, 3)
	ui.resRank = K.label(card, "", 24, u2(0, 92, 0, 8), u2(1, -200, 0, 32), nil, Enum.TextXAlignment.Left, 3)
	ui.resGain = K.label(card, "", 26, u2(1, -120, 0, 8), UDim2.fromOffset(106, 32), C.green, Enum.TextXAlignment.Right, 3)
	ui.resBar = K.bar(card, u2(1, -108, 0, 26), u2(0, 92, 0, 50), C.gold, nil, 12)
	ui.resBarL = K.label(ui.resBar.back, "", 14, u2(0, 0, 0, 0), u2(1, 0, 1, 0), nil, nil, 2)
	ui.resLines = K.label(f, "", 23, u2(0, 20, 0, 218), u2(1, -40, 0, 56), C.gold, nil, 3)
	ui.resNote = K.label(f, "", 17, u2(0, 20, 0, 270), u2(1, -40, 0, 76), C.soft, nil, 2)
	ui.again = K.button({ Parent = f, Size = UDim2.fromOffset(250, 64), Position = u2(0.5, -8, 1, -20), AnchorPoint = Vector2.new(1, 1), Color = C.green, Text = "REMATCH", TextSize = 28, OnClick = function()
		if State.Request("DuelAgain") then
			local foe = Duel.match and Duel.match.sides[3 - math.max(1, Duel.match.you)]
			if foe and not foe.echo then
				ui.again.set("WAITING...", C.grey)
			end
		end
	end })
	ui.home = K.button({ Parent = f, Size = UDim2.fromOffset(250, 64), Position = u2(0.5, 8, 1, -20), AnchorPoint = Vector2.new(0, 1), Color = C.blue, Text = "GO HOME", TextSize = 28, OnClick = function()
		State.Request("DuelLeave")
	end })
end

local function showResult(m, winner, reason, score, r, seconds)
	local watching = m.you == 0
	local won = winner == m.you
	local foe = m.sides[watching and 2 or 3 - m.you]
	ui.resT.Text = watching and m.sides[winner].name .. " WINS" or won and "VICTORY!" or "DEFEAT"
	ui.resT.TextSize = watching and 42 or 62
	ui.resT.TextColor3 = watching and C.gold or won and C.gold or rgb(255, 130, 130)
	local a, b = score[seat(1)], score[seat(2)]
	ui.resS.Text = a .. " : " .. b .. (reason == "left" and (won and "   Your rival walked away" or "   Forfeit") or r and ("   Damage " .. Format.num(r.dealt) .. " dealt, " .. Format.num(r.taken) .. " taken") or "")
	ui.resCrest.frame.Parent.Visible = r ~= nil
	ui.resLines.Text = r and table.concat(r.lines, "   ") or ""
	local notes = {}
	if r then
		local rank, nextUp = Config.DuelRank(r.points)
		local before = Config.DuelRank(r.before)
		ui.resRank.Text = rank.name
		ui.resRank.TextColor3 = rank.c
		ui.resCrest.set({ "star", "rays" }, rank.c, rank.c:Lerp(C.ink, 0.3))
		local gain = r.points - r.before
		ui.resGain.Text = gain ~= 0 and (gain > 0 and "+" or "") .. gain or ""
		ui.resGain.TextColor3 = gain >= 0 and C.green or C.red
		local span = nextUp and nextUp.from - rank.from or 1
		local old = before == rank and nextUp and (r.before - rank.from) / span or 0
		ui.resBar.set(math.clamp(old, 0, 1))
		ui.resBar.fill.BackgroundColor3 = rank.c
		task.delay(0.5, function()
			ui.resBar.set(nextUp and math.clamp((r.points - rank.from) / span, 0, 1) or 1)
		end)
		ui.resBarL.Text = nextUp and (r.points .. " / " .. nextUp.from .. " to " .. nextUp.name) or r.points .. " points: the highest rank"
		if rank ~= before and gain > 0 then
			table.insert(notes, "NEW RANK: " .. rank.name .. "!")
		end
		if r.trial then
			table.insert(notes, "TRIAL WON! " .. Config.Guardians[Config.GuardianIndex[r.trial]].name .. " will follow you now")
			Duel.trial = true
		elseif r.resolve then
			table.insert(notes, "You learned from it: you fight " .. math.floor(r.resolve * 100 + 0.5) .. "% stronger next time")
		end
		if r.unlocked then
			table.insert(notes, "Unlocked: " .. r.unlocked)
		end
		if r.streak and r.streak >= 2 then
			table.insert(notes, r.streak .. " wins in a row!")
		end
		if r.note then
			table.insert(notes, r.note)
		elseif r.paid then
			table.insert(notes, "Paid duels today: " .. r.paid .. " / " .. r.paidOf)
		end
	end
	ui.resNote.Text = table.concat(notes, #notes > 2 and "   -   " or "\n")
	ui.again.frame.Visible = not watching
	ui.again.set(r and r.trial and "ONCE MORE" or foe.echo and (won and foe.echo <= State.data.duel.echo and foe.echo < #D.echoes and "NEXT ECHO" or "TRY AGAIN") or "REMATCH", C.green)
	ui.home.frame.Position = u2(0.5, watching and 125 or 8, 1, -20)
	ui.homeAt = os.clock() + seconds
	ui.res.Visible = true
	ui.leave.frame.Visible = false
	ui.resScale.Scale = 0.3
	K.tween(ui.resScale, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
	Sound.Play(watching and "wave" or won and "unlock" or "defeat")
end

-- Start and end --------------------------------------------------------------------------------------------------------------
local function setHp(packet)
	local m = Duel.match
	m.hp[1], m.hp[2] = packet[1], packet[2]
	for i = 1, 2 do
		ui.bars[i].set(m.hp[seat(i)], D.hp)
	end
	State.duelHp = m.hp[m.you]
	local foe = Enemies.foe
	if foe then
		foe.hp = m.hp[foe.side]
	end
end

local function gone()
	Duel.match, State.duelHp = nil, nil
	clearEcho()
	ui.fight.Visible, ui.leave.frame.Visible, ui.res.Visible, ui.word.Visible = false, false, false, false
	State.Emit("Duel", false)
end

local function start(b)
	local m = { you = b.you, sides = b.sides, hp = { D.hp, D.hp }, score = b.score, arena = b.arena, state = "count", center = b.center, first = true }
	Duel.match = m
	clearEcho()
	State.Emit("CloseMenu")
	ui.res.Visible = false
	ui.fight.Visible = true
	ui.leave.frame.Visible = true
	ui.leave.set(b.you == 0 and "Leave" or "Give up", C.red)
	for i = 1, 2 do
		ui.bars[i].card(m.sides[seat(i)])
		ui.bars[i].wins(m.score[seat(i)])
	end
	for side, s in ipairs(m.sides) do
		if s.echo then
			makeEcho(s, b.center, side)
			if m.you ~= 0 then
				Enemies.foe = echo
			end
		elseif side ~= m.you and m.you ~= 0 then
			Enemies.foe = { foe = true, id = "duel", side = side, player = Players:GetPlayerByUserId(s.userId), def = { radius = 2.4, height = 6, name = s.name }, pos = b.center, hp = D.hp }
		end
	end
	setHp({ D.hp, D.hp })
	State.Emit("Duel", true)
end

local function knockOut(side)
	local s = Duel.match.sides[side]
	local char = characterOf(side)
	if s.echo and echo then
		echo.fall, echo.act = os.clock(), nil
		Fx.Defeat(echo.part.Position, echo.g.c1, true)
	elseif char then
		CharAnim.Play(char, "kneel", 1)
	end
	local win = characterOf(3 - side)
	if win then
		CharAnim.Play(win, "victory", 1)
	elseif echo then
		echo.act, echo.t, echo.windUntil, echo.rate = Cosmetics.Acts.heaven or Cosmetics.Acts.palm, 0, nil, 0.8
	end
end

function Duel.Start()
	root = K.root("Duel", 3)
	buildHud()
	buildResult()
	State.On("Fx:DuelStart", start)
	State.On("DuelFlash", Duel.Flash)
	State.On("Fx:DuelCount", function(n, score, seconds)
		local m = Duel.match
		if not m then
			return
		end
		m.state, m.score, m.round = "count", score, n
		m.goAt = os.clock() + seconds
		ui.round.Text = "Round " .. n
		ui.clock.Text = tostring(D.time)
		ui.res.Visible = false
		setHp({ D.hp, D.hp })
		if echo then
			echo.fall, echo.act, echo.windUntil = nil, nil, nil
			echo.born = os.clock()
		end
		local lead = seconds - 3
		if n == 1 and lead > 0.5 then
			splash(m, lead + 0.55)
		end
		for k = 3, 1, -1 do
			task.delay(seconds - k, function()
				if Duel.match == m and m.state == "count" and m.round == n then
					word(tostring(k), k == 3 and "Round " .. n or nil, WHITE, 0.8)
					Sound.Play("click", 0.7 + (3 - k) * 0.12, 0.9)
				end
			end)
		end
	end)
	State.On("Fx:DuelGo", function(n, ends)
		local m = Duel.match
		if m then
			m.state, m.ends, m.round = "fight", ends, n
			ui.round.Text = "Round " .. n
			word("FIGHT!", nil, C.orange, 0.7)
			Sound.Play("wave", 1.1, 0.8)
		end
	end)
	State.On("Fx:DuelRound", function(winner, score, how)
		local m = Duel.match
		if not m then
			return
		end
		m.state, m.score = "rest", score
		for i = 1, 2 do
			ui.bars[i].wins(score[seat(i)])
		end
		if winner == 0 then
			word("DRAW", "Once more!", C.cyan, 1.9)
			return
		end
		if how == "ko" then
			Fx.HitStop(0.16)
			Fx.Shake(2.4)
			Sound.Play("slam", 0.8)
		end
		knockOut(3 - winner)
		local name = m.sides[winner].name
		word(how == "ko" and "K.O.!" or "TIME!", m.you == 0 and name .. " takes the round" or winner == m.you and "The round is yours" or name .. " takes the round", winner == m.you and C.gold or m.you == 0 and C.gold or rgb(255, 120, 120), 2.1)
	end)
	State.On("Fx:DuelEnd", function(winner, reason, score, r, seconds)
		local m = Duel.match
		if m then
			m.state = "over"
			for i = 1, 2 do
				ui.bars[i].wins(score[seat(i)])
			end
			showResult(m, winner, reason, score, r, seconds)
		end
	end)
	State.On("Fx:DuelAgain", function(name)
		if ui.res.Visible then
			ui.resNote.Text = name .. " wants a rematch!"
			ui.again.set("REMATCH!", C.gold)
			Sound.Play("wave", 1.3, 0.5)
		end
	end)
	State.On("Fx:DuelAlone", function()
		ui.again.frame.Visible = false
		ui.home.frame.Position = u2(0.5, 125, 1, -20)
		State.Emit("Toast", "Your rival has left", "info")
	end)
	State.On("Fx:DuelGone", function()
		gone()
		-- after a trial won, the guardian waits in its window
		if Duel.trial then
			Duel.trial = nil
			State.Emit("OpenMenu", "Guardians")
		end
	end)
	-- being hit: the server says how far, this client moves its own body
	State.On("Fx:DuelPush", function(v, up)
		local hrp = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
		if not hrp or hrp.Anchored then
			return
		end
		local jump = up * 4
		Fx.Run(0.17, function(a)
			if hrp.Parent then
				local y = jump > 0 and jump * (1 - a * 0.5) or hrp.AssemblyLinearVelocity.Y
				hrp.AssemblyLinearVelocity = Vector3.new(v.X * 5.4, y, v.Z * 5.4) * (1 - a * 0.35)
			end
		end)
	end)
	State.On("Fx:DuelStun", function(seconds)
		local hrp = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
		if hrp then
			Fx.Number(hrp.Position + Vector3.new(0, 4.5, 0), "STUNNED", rgb(190, 220, 255), 1)
			Fx.Run(seconds, function(a)
				if math.floor(a * 12) ~= math.floor((a - 0.02) * 12) then
					Fx.Sprite(hrp.Position + Vector3.new(math.cos(a * 20) * 1.8, 3.2, math.sin(a * 20) * 1.8), V.star, rgb(255, 236, 140), 1, 0.4, 0.3, { spin = 200 })
				end
			end)
		end
	end)
	-- the Echo's moves
	State.On("Fx:EchoAct", function(kind, seconds, dir, n)
		local e = echo
		if not e then
			return
		end
		local now = os.clock()
		if kind == "wind" or kind == "burst" or kind == "ult" then
			local move = Moves.Strike(e.g.id, e.stage, kind == "wind" and n or 5, Config.Strike.cooldown)
			e.act = Cosmetics.Acts[Cosmetics.ActName(move)]
			e.t, e.windLen, e.windUntil = 0, seconds, now + seconds
			e.targetYaw = math.atan2(-dir.X, -dir.Z)
			-- a glint on the blade: now is the time to move
			if kind ~= "wind" or n == 1 then
				Fx.Sprite(e.part.Position + Vector3.new(0, 3, 0), V.gleam, kind == "wind" and WHITE or rgb(255, 120, 90), 1, kind == "ult" and 14 or 7, math.min(0.4, seconds), { spin = 90 })
				Sound.Play("click", kind == "wind" and 1.7 or 1.2, 0.5)
			end
			if kind == "ult" then
				word(e.g.ult and type(e.g.ult) == "table" and e.g.ult.name or "ULTIMATE!", e.def.name .. " gathers everything", e.g.c1, 1.3)
				Sound.Play("ult_cast")
			end
		elseif kind == "dash" then
			e.dashing = now + seconds + 0.1
			Fx.Ray(e.part.Position, e.part.Position + dir * 15, 5, e.g.c1, 0.35, {})
			Fx.Sprite(e.part.Position, V.speed, e.g.c1, 8, 11, 0.25, {})
			Sound.Play("whirl", 1.4, 0.4)
		elseif kind == "shield" then
			e.shieldUntil = now + seconds
			Sound.Play("cast_eye", 1.2, 0.5)
		end
	end)
	State.On("Fx:EchoStrike", function(n, dir, pos)
		local e = echo
		if e then
			local move = Moves.Strike(e.g.id, e.stage, n, Config.Strike.cooldown)
			local act = Cosmetics.Acts[Cosmetics.ActName(move)]
			e.act, e.windUntil = act, nil
			e.t = math.max(e.t or 0, windTime(act))
			e.rate = math.clamp((act.len - windTime(act)) / (move.cd * 1.2), 0.9, 2.2)
			e.targetYaw = math.atan2(-dir.X, -dir.Z)
			e.target = Vector3.new(pos.X, pos.Y, pos.Z)
			StrikeFx.Play(nil, e.part, e.g, dir, e.stage, n)
		end
	end)
	State.On("Fx:EchoBlast", function(at, dir, big)
		local e = echo
		if e then
			e.windUntil = nil
			e.rate = 1.2
			StrikeFx.Encore(nil, e.g, at, dir, e.stage, big and 1.6 or 0.85)
			Fx.Shake(big and 2.6 or 1)
			if big then
				Sound.Play("ult_boom")
				Fx.HitStop(0.08)
			end
		end
	end)
	Remotes.Motion.OnClientEvent:Connect(function(kind, p)
		if kind == "D" and Duel.match then
			setHp(p)
			if echo and p[3] then
				echo.target = Vector3.new(p[3], p[4], p[5])
				if not echo.windUntil or echo.windUntil - os.clock() > 0.12 then
					echo.targetYaw = p[6]
				end
			end
		end
	end)
	RunService.RenderStepped:Connect(function(dt)
		local m = Duel.match
		if not m then
			return
		end
		local now = os.clock()
		stepEcho(dt, now)
		local foe = Enemies.foe
		if foe and foe.player then
			local char = foe.player.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			foe.char, foe.part = char, hrp
			if hrp then
				foe.pos = hrp.Position - Vector3.new(0, 3, 0)
			end
		end
		ui.bars[1].step(dt)
		ui.bars[2].step(dt)
		if m.state == "fight" and m.ends then
			local left = math.max(0, m.ends - workspace:GetServerTimeNow())
			local s = math.ceil(left)
			if m.shown ~= s then
				m.shown = s
				ui.clock.Text = tostring(s)
				ui.clock.TextColor3 = s <= 10 and C.red or WHITE
				if s <= 5 and s > 0 then
					Sound.Play("click", 1.2, 0.6)
				end
			end
		end
		if ui.sure and now > ui.sure then
			ui.sure = nil
			ui.leave.set("Give up", C.red)
		end
		if ui.res.Visible and ui.homeAt then
			ui.home.label.Text = "GO HOME (" .. math.max(0, math.ceil(ui.homeAt - now)) .. ")"
		end
	end)
end

return Duel
