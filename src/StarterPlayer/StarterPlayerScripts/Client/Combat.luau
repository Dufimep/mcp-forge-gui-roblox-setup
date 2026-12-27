-- StarterPlayer.StarterPlayerScripts.Client.Combat (ModuleScript)
-- Input to attacks: mouse, keyboard, touch and gamepad. Plays the swing at once, asks the server, then
-- shows the hits the server confirms.
local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Config = require(ReplicatedStorage.Shared.Config)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Moves = require(ReplicatedStorage.Shared.Moves)
local Format = require(ReplicatedStorage.Shared.Format)
local State = require(script.Parent.State)
local Sound = require(script.Parent.Sound)
local Fx = require(script.Parent.Fx)
local Enemies = require(script.Parent.Enemies)
local CharAnim = require(script.Parent.CharAnim)
local Cosmetics = require(script.Parent.Cosmetics)
local Tech = require(script.Parent.Tech)
local BeastFx = require(script.Parent.BeastFx)
local StrikeFx = require(script.Parent.StrikeFx)
local Epic = require(script.Parent.Epic)
local Icons = require(ReplicatedStorage.Shared.Icons)
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

-- Actions: M1 strike, E / Q / T (and G) techniques, C Log Swap, R ultimate, F Beast Mode, Z summon, V shield, X Wrath or Time Over
local Combat = { ready = {}, auto = false, shield = false }
local me = Players.LocalPlayer
local combo = 0
local lastSwing, lastLen = 0, 0
local fighting -- the guardian the combo belongs to
local holding = false

local function root()
	local char = me.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hrp and hum and hum.Health > 0 then
		return hrp, hum, char
	end
	return nil
end

local function flat(v)
	return Vector3.new(v.X, 0, v.Z)
end

-- Aim: towards the mouse on PC; nearest foe (or facing) on touch, gamepad and Auto Swing.
local function aim(hrp, auto)
	local near = Enemies.Nearest(hrp.Position, 26)
	local last = UserInputService:GetLastInputType()
	local mouse = last == Enum.UserInputType.MouseButton1 or last == Enum.UserInputType.MouseMovement or last == Enum.UserInputType.Keyboard or last == Enum.UserInputType.MouseButton2
	if mouse and not auto and UserInputService.MouseEnabled and UserInputService.MouseBehavior ~= Enum.MouseBehavior.LockCenter then
		local pos = UserInputService:GetMouseLocation()
		local ray = workspace.CurrentCamera:ViewportPointToRay(pos.X, pos.Y)
		if ray.Direction.Y < -0.02 then
			local t = (hrp.Position.Y - 1 - ray.Origin.Y) / ray.Direction.Y
			local d = flat(ray.Origin + ray.Direction * t - hrp.Position)
			if d.Magnitude > 1 then
				return d.Unit, near
			end
		else
			local d = flat(ray.Direction)
			if d.Magnitude > 0.05 then
				return d.Unit, near
			end
		end
	end
	if near then
		local d = flat(near.pos - hrp.Position)
		if d.Magnitude > 0.5 then
			return d.Unit, near
		end
	end
	local look = flat(hrp.CFrame.LookVector)
	return look.Magnitude > 0.05 and look.Unit or Vector3.new(0, 0, -1), near
end

local function face(hrp, dir)
	local pos = hrp.Position
	hrp.CFrame = CFrame.lookAt(pos, pos + dir)
end

-- Where aimed techniques land: under the mouse, or on the nearest foe on touch and gamepad.
local function aimPoint(hrp, dir, reach, near)
	local last = UserInputService:GetLastInputType()
	local mouse = last == Enum.UserInputType.MouseButton1 or last == Enum.UserInputType.MouseMovement or last == Enum.UserInputType.Keyboard
	if mouse and UserInputService.MouseEnabled and UserInputService.MouseBehavior ~= Enum.MouseBehavior.LockCenter then
		local pos = UserInputService:GetMouseLocation()
		local ray = workspace.CurrentCamera:ViewportPointToRay(pos.X, pos.Y)
		if ray.Direction.Y < -0.02 then
			local t = (hrp.Position.Y - 3 - ray.Origin.Y) / ray.Direction.Y
			return ray.Origin + ray.Direction * t
		end
		return hrp.Position + dir * reach
	end
	return near and near.pos or hrp.Position + dir * reach * 0.5
end

local function serverLeft(attr)
	return math.max(0, (me:GetAttribute(attr) or 0) - workspace:GetServerTimeNow())
end

-- Seconds until an action is ready again (HUD rings read this too).
function Combat.Left(action)
	if BeastFx.Active() and (action == "E" or action == "Q" or action == "M1") then
		return math.max(0, (Combat.ready["B" .. action] or 0) - os.clock())
	end
	local slots = State.data and State.data.techSlots
	if action == "C" then
		return Tech.Remaining("log_swap")
	elseif slots and (action == "E" or action == "Q" or action == "T" or action == "G") then
		local own = Moves.Skill(State.data.guardian, Cosmetics.Stage(me), action, Moves.IsOver(me))
		local id = own or own == nil and slots[action]
		return id and Tech.Remaining(id) or 0
	elseif action == "Z" then
		return me:GetAttribute("SummonUntil") and 0 or serverLeft("SummonAt")
	elseif action == "V" then
		return serverLeft("ShieldAt")
	elseif action == "X" then
		return Moves.Over(me:GetAttribute("Guardian")) and 0 or serverLeft("WrathAt")
	elseif action == "P" then -- Second Chance
		return serverLeft("UndoAt")
	end
	return math.max(0, (Combat.ready[action] or 0) - os.clock())
end

-- What an action takes from the Spirit bar: all of it; half for the ultimate of a guardian whose bar has two halves; and
-- nothing while he is out of time (then it takes the rest of that time instead). The server counts the same way.
function Combat.Cost(action)
	local over = action == "R" and Moves.Over(me:GetAttribute("Guardian"))
	return over and (Moves.IsOver(me) and 0 or over.half) or Config.Ult.max
end

-- R and F spend a full Spirit bar. The server checks the bar and starts the show for everyone.
local function spend(action, hrp, char, auto)
	if CharAnim.Busy(char) then
		return false
	end
	local charge = me:GetAttribute("Ult") or 0
	if charge < Combat.Cost(action) and not me:GetAttribute("FreeUlt") then
		State.Emit("UltDenied", charge)
		return false
	end
	if action == "F" and State.data.beast == "" then
		State.Emit("Toast", "Bind a Spirit Beast first: open Beasts", "bad")
		return false
	end
	Combat.ready[action] = os.clock() + 0.8
	Remotes.Combat:FireServer(action, (aim(hrp, auto)))
	State.Emit("Used", action)
	return true
end

local function strike(hrp, hum, char, auto, now)
	local def = Cosmetics.GuardianDef(me)
	local stage = Cosmetics.Stage(me)
	-- the server counts the same way; "Combo" puts this right if a strike got lost on the way
	combo = fighting == def.id and now - lastSwing < lastLen + 0.5 and combo % Moves.Steps(def.id, stage) + 1 or 1
	local pace = Moves.Pace(me)
	local move = Moves.Strike(def.id, stage, combo, Config.Strike.cooldown, pace)
	fighting, lastSwing, lastLen = def.id, now, move.cd
	Combat.ready.M1 = now + move.cd
	Combat.strikeLen = move.cd
	local dir, near = aim(hrp, auto)
	Remotes.Combat:FireServer("M1", dir, combo)
	if not (auto and hum.MoveDirection.Magnitude > 0.1) or near then
		face(hrp, dir)
	end
	local steps = Moves.Steps(def.id, stage)
	Cosmetics.Strike(me, char, move, def.look or def.id, (holding or Combat.auto) and Moves.Strike(def.id, stage, combo % steps + 1, Config.Strike.cooldown, pace) or nil)
	StrikeFx.Play(me, hrp, def, dir, stage, combo)
	State.Emit("Strike", move, combo)
	-- a small step in keeps the strike on target
	if near then
		local gap = flat(near.pos - hrp.Position).Magnitude - near.def.radius
		if gap > 6 and gap < 15 and hum.FloorMaterial ~= Enum.Material.Air then
			local v = hrp.AssemblyLinearVelocity
			hrp.AssemblyLinearVelocity = Vector3.new(dir.X * 34, v.Y, dir.Z * 34)
		end
	end
	State.Emit("Used", "M1")
	return true
end

function Combat.Use(action, auto)
	local hrp, hum, char = root()
	if not hrp or hrp.Anchored or not State.data or State.casting or State.showing then
		return false
	end
	local now = os.clock()
	-- Beast Mode has its own claw, roar and orb
	if BeastFx.Active() then
		local def = Config.BeastMode[action]
		if not def or action == "seconds" then
			return false
		end
		if now < (Combat.ready["B" .. action] or 0) then
			return false
		end
		Combat.ready["B" .. action] = now + def.cooldown
		local dir = aim(hrp, auto)
		face(hrp, dir)
		Remotes.Combat:FireServer(action, dir)
		State.Emit("Used", action)
		return true
	end
	if Combat.Left(action) > 0.02 then
		return false
	end
	if action == "R" or action == "F" then
		return spend(action, hrp, char, auto)
	elseif action == "M1" then
		return strike(hrp, hum, char, auto, now)
	elseif action == "V" then
		Combat.ready.V = now + 0.3
		Combat.shield = true
		Remotes.Combat:FireServer("V", (aim(hrp, true)))
		State.Emit("Used", "V")
		return true
	elseif action == "X" and Moves.Over(me:GetAttribute("Guardian")) then -- Time Over: the whole bar
		if CharAnim.Busy(char) or Moves.IsOver(me) then
			return false
		end
		local charge = me:GetAttribute("Ult") or 0
		if charge < Config.Ult.max and not me:GetAttribute("FreeUlt") then
			State.Emit("UltDenied", charge)
			return false
		end
		Combat.ready.X = now + 0.8
		Remotes.Combat:FireServer("X", (aim(hrp, true)))
		State.Emit("Used", "X")
		return true
	elseif action == "X" then -- Wrath: only a guardian that has one
		if not Moves.Wrath(me:GetAttribute("Guardian")) or serverLeft("WrathUntil") > 0 then
			return false
		end
		Combat.ready.X = now + 0.6
		Remotes.Combat:FireServer("X", (aim(hrp, true)))
		State.Emit("Used", "X")
		return true
	elseif action == "Z" then
		if #State.data.equipped == 0 then
			State.Emit("Toast", "Equip a summon first: open a scroll at the Summoning Gate", "bad")
			return false
		end
		Combat.ready.Z = now + 0.6
		if me:GetAttribute("SummonUntil") then
			return false
		end
		Remotes.Combat:FireServer("Z", (aim(hrp, true)))
		State.Emit("Used", "Z")
		return true
	elseif CharAnim.Busy(char) then
		return false
	elseif action == "C" then
		Tech.ready.log_swap = now + 0.5
		local move = flat(hum.MoveDirection)
		-- slip away from where you are heading, or straight back
		Remotes.Combat:FireServer("C", move.Magnitude > 0.1 and -move.Unit or (aim(hrp, true)))
		return true
	end
	-- techniques
	local own, since = Moves.Skill(State.data.guardian, Cosmetics.Stage(me), action, Moves.IsOver(me))
	if own == false then
		State.Emit("Toast", "That technique wakes at evolution " .. (since or 5), "bad")
		Combat.ready[action] = now + 0.5
		return false
	end
	local id = own or State.data.techSlots[action]
	local tech = id and Config.TechById[id]
	if not tech and action == "G" then -- the fourth slot belongs to guardians that bring something for it
		return false
	end
	if not tech then
		local need = Config.SlotRebirth[action]
		State.Emit("Toast", need and State.data.rebirths < need and ("Slot " .. action .. " opens at " .. need .. " rebirths") or "No technique in slot " .. action .. ": open Techniques (I)", "bad")
		Combat.ready[action] = now + 0.5
		return false
	end
	if now < (Combat.ready.tech or 0) then
		return false
	end
	Combat.ready.tech = now + tech.charge + 0.12
	Tech.ready[id] = now + 0.7 -- until the server answers with the real cooldown
	local dir, near = aim(hrp, false)
	face(hrp, dir)
	Remotes.Combat:FireServer(action, dir, tech.aim and aimPoint(hrp, dir, tech.maxRange, near) or nil)
	State.Emit("Used", action)
	return true
end

-- Letting go of V lowers the shield.
function Combat.Release(action)
	if action == "V" and Combat.shield then
		Combat.shield = false
		Remotes.Combat:FireServer("V", false)
	end
end

function Combat.SetAuto(on)
	Combat.auto = on
	State.Emit("Auto", on)
end

-- the owner's guardian does not hit with light: a splash of ink with a burning rim
local function inkHit(pos, def, radius, crit, brief)
	if def.fx == "time" then -- (light instead, for the one who keeps the hours: a clean star, a thin line, a little gold)
		local s = math.clamp(radius, 1.6, 7) * (crit and 1.4 or 1)
		local white, gold = Color3.new(1, 1, 1), Color3.fromRGB(255, 214, 130)
		local hue = Fx.Vivid(def.c1, def.c2)
		Fx.Sprite(pos, Icons.Vfx.gleam, white, s * 1.4, s * 4.4, brief and 0.16 or 0.22, { bright = 2.8, rot = math.random(0, 90), z = s * 0.7 })
		Fx.Sprite(pos, Icons.Film.star, hue, s * 1.8, s * 3.4, brief and 0.2 or 0.28, { bright = 2.4, rot = math.random(0, 360), z = s * 0.6 })
		if not brief then
			local a = math.rad(math.random(-60, 60))
			local side = workspace.CurrentCamera.CFrame.RightVector * math.cos(a) + workspace.CurrentCamera.CFrame.UpVector * math.sin(a)
			Fx.Ray(pos - side * s * 2.6, pos + side * s * 2.6, s * 0.3, white, 0.18, { draw = 0.2, hold = 0.4, bright = 2.8 })
			Fx.Burst(pos, { tex = Icons.Vfx.star, c1 = gold, c2 = white, size = s * 0.3, count = crit and 7 or 4, speed = 26, life = 0.5, gravity = -14, drag = 3, bright = 2.4 })
			Fx.Burst(pos, { tex = Icons.Vfx.streak, c1 = white, c2 = hue, size = s * 0.7, count = crit and 8 or 5, speed = 38, life = 0.24, gravity = 0, drag = 6, bright = 2.4 })
		end
		return
	end
	local hue = def.form == 1 and def.c1 or Fx.Vivid(def.c1, def.c2)
	local s = math.clamp(radius, 1.6, 7) * (crit and 1.35 or 1)
	Fx.Sprite(pos, Icons.Film.inkburst, hue, s * 2.6, s * 4, brief and 0.24 or 0.34, { bright = 2, hot = def.form == 1 and 0.2 or 0.6, rot = math.random(0, 360), z = s * 0.6 })
	if not brief then
		Fx.Burst(pos, { tex = Icons.Vfx.streak, c1 = hue:Lerp(Color3.new(1, 1, 1), 0.5), c2 = hue, size = s * 0.7, count = crit and 8 or 5, speed = 34, life = 0.28, gravity = 0, drag = 6, bright = 2.2 })
		Fx.Burst(pos, { tex = Icons.Vfx.shard, c1 = Color3.fromRGB(12, 8, 18), c2 = hue, emit = 0, size = s * 0.32, count = 4, speed = 22, life = 0.55, gravity = -40, drag = 1.5, bright = 1 })
	end
end

local function onHits(action, hits, share, id)
	local hrp = root()
	local def = Cosmetics.GuardianDef(me)
	local crits = false
	local scale = action == "Tech" and (share and share >= 0.4 and 1.4 or 0.85) or (action == "Beast" and 1.3 or (action == "Summon" and 0.9 or 1))
	local plain = Color3.fromRGB(255, 92, 92)
	if action == "R" then
		-- ultimate: small numbers for the flurry, a huge one for the finisher
		scale = share and share >= 0.25 and 2 or 0.95
		plain = def.c1:Lerp(Color3.new(1, 1, 1), 0.15)
	elseif action == "Tech" and id and Config.TechById[id] then
		plain = Config.TechById[id].c1:Lerp(Color3.new(1, 1, 1), 0.2)
	elseif action == "Beast" or action == "Summon" then
		plain = Color3.fromRGB(255, 190, 120)
	end
	if def.look then
		-- whatever falls to it now falls in ink
		State.ink, State.inkAt = def.form == 1 and def.c1 or Fx.Vivid(def.c1, def.c2), os.clock()
		State.light = def.fx == "time" -- (with him: in light)
	end
	local film = action == "R" and def.look ~= nil -- its ultimates are drawn from the first stroke to the last
	local shown, most = 0, (State.lite or 0) >= 1 and 3 or 5 -- full effects for the first few of a crowd, light ones for the rest
	for _, h in ipairs(hits) do
		local e = Enemies.Get(h.id)
		if e and not e.part then
			e = nil
		end
		local pos, radius = nil, 2
		if e then
			pos = e.part.Position
			radius = e.def.radius
			if e.titan and hrp then
				pos = e.pos + (flat(hrp.Position - e.pos).Unit * radius * 0.7) + Vector3.new(0, 7, 0)
			end
			Enemies.Flash(e, h.crit)
			if not e.titan and not e.foe then
				Enemies.SetHp(e, h.hp)
			end
			if h.brk then
				Enemies.SetBreak(e, h.brk)
			end
			shown += 1
			if not film then
				if def.look then
					inkHit(pos, def, radius, h.crit, shown > most)
				else
					Fx.Hit(pos, def, h.crit, radius, shown > most, hrp and flat(pos - hrp.Position))
				end
			end
			if action == "M1" then
				StrikeFx.Touch(def, pos, radius, Cosmetics.Stage(me))
			end
			if shown <= 2 and (action == "M1" or h.crit) then
				Epic.Slash(pos, h.crit and Color3.fromRGB(255, 206, 80) or Fx.Vivid(def.c1, def.c2), math.clamp(radius * 1.7 + 2, 4, 12), h.crit)
			end
			if shown <= most * 2 or h.crit then
			Fx.Number(pos + Vector3.new(0, e.titan and 2 or e.def.height * (e.big or 1) * 0.4, 0), "-" .. Format.num(h.dmg), h.crit and Color3.fromRGB(255, 214, 70) or plain, scale * (h.crit and 1.3 or 1))
			end
		end
		crits = crits or h.crit
	end
	if hrp and #hits > 0 and (action == "M1" or action == "Tech" and share and share >= 0.4) then
		-- everything holds its breath where the blow lands: longer for the last of a combo and for a crit
		local move = Moves.Strike(def.id, Cosmetics.Stage(me), combo, Config.Strike.cooldown, Moves.Pace(me))
		local heavy = action == "Tech" or move.last
		-- only a blow that counts bites; quick ones flow on
		local hold = (heavy and 0.09 or crits and 0.05 or 0) / (action == "M1" and #move.hits > 2 and 1.6 or 1)
		if hold > 0 then
			Cosmetics.Stop(me, me.Character, hold)
		end
		for _, h in ipairs(hits) do
			local e = Enemies.Get(h.id)
			if e and not e.foe then
				Enemies.Reel(e, hrp.Position, heavy, hold)
			end
		end
		if heavy then
			Fx.Kick(hrp.CFrame.LookVector, crits and 1.3 or 0.9)
		end
	end
	if os.clock() > (Sound.calm or 0) then -- in a scene that is told by its own sounds the small blows are not heard
		Sound.Play(crits and "crit" or "hit", math.random(92, 110) / 100)
	end
	if action == "M1" and def.fx then
		Sound.Play("touch_" .. def.fx, math.random(94, 108) / 100, 0.45)
	end
end

local KC = Enum.KeyCode
local KEYS = {
	[KC.E] = "E", [KC.Q] = "Q", [KC.T] = "T", [KC.C] = "C", [KC.R] = "R", [KC.F] = "F", [KC.Z] = "Z", [KC.V] = "V", [KC.X] = "X", [KC.One] = "G",
	[KC.ButtonX] = "E", [KC.ButtonR1] = "Q", [KC.DPadUp] = "T", [KC.ButtonR3] = "C", [KC.ButtonY] = "R", [KC.ButtonL1] = "F", [KC.ButtonB] = "Z", [KC.ButtonL2] = "V", [KC.DPadDown] = "X", [KC.DPadLeft] = "G",
}

function Combat.Start()
	State.TechCooldown = function(tech)
		return State.data and Formulas.techCooldown(State.data, tech) or tech.cooldown
	end
	UserInputService.InputBegan:Connect(function(input, processed)
		if processed then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.KeyCode == Enum.KeyCode.ButtonR2 then
			holding = true
			Combat.Use("M1")
		else
			local action = KEYS[input.KeyCode]
			-- (X also closes a window: then it does nothing else)
			if action and not (action == "X" and require(script.Parent.Menus).current) then
				Combat.Use(action)
			end
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.KeyCode == Enum.KeyCode.ButtonR2 then
			holding = false
		elseif KEYS[input.KeyCode] == "V" then
			Combat.Release("V")
		end
	end)
	RunService.Heartbeat:Connect(function()
		if holding then
			Combat.Use("M1")
		elseif Combat.auto then
			Combat.Use("M1", true)
		end
	end)
	State.On("Fx:Hits", onHits)
	State.On("Fx:Hurt", function(amount)
		local hrp, _, char = root()
		if hrp then
			CharAnim.Play(char, "flinch", 1)
			Fx.Number(hrp.Position + Vector3.new(0, 3, 0), "-" .. Format.num(amount), Color3.fromRGB(255, 120, 140), 0.9)
			Fx.Shake(0.7)
			Sound.Play("hurt", math.random(92, 108) / 100)
		end
	end)
	-- other players' attacks
	State.On("Fx:Combo", function(n)
		combo = n
	end)
	State.On("Fx:Swing", function(userId, n, guardianId, dir, stage)
		local player = Players:GetPlayerByUserId(userId)
		local char = player and player.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		local def = Config.Form(guardianId, stage)
		if not hrp then
			return
		end
		if (hrp.Position - workspace.CurrentCamera.CFrame.Position).Magnitude > 170 then
			return
		end
		local pace = Moves.Pace(player)
		Cosmetics.Strike(player, char, Moves.Strike(def.id, stage, n, Config.Strike.cooldown, pace), def.look or def.id, Moves.Strike(def.id, stage, n + 1, Config.Strike.cooldown, pace))
		StrikeFx.Play(player, hrp, def, dir, stage, n)
	end)
	State.On("Fx:Blocked", function()
		local hrp = root()
		if hrp then
			local def = Cosmetics.GuardianDef(me)
			Fx.Number(hrp.Position + Vector3.new(0, 4, 0), "BLOCKED", def.c1, 0.9)
			Fx.Burst(hrp.Position, { tex = require(ReplicatedStorage.Shared.Icons).Vfx.gleam, c1 = Color3.new(1, 1, 1), c2 = def.c1, size = 1.4, count = 8, speed = 26, life = 0.3 })
			Sound.Play("crit", 0.8, 0.4)
		end
	end)
	State.On("Fx:GuardianEquipped", function()
		local _, _, char = root()
		if char then
			CharAnim.Play(char, "equip", 1)
		end
		Sound.Play("equip")
	end)
end

return Combat
