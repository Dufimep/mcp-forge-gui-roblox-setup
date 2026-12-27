-- ServerScriptService.Server.Services.CombatService (ModuleScript)
-- Every combat key arrives here as "this action, in this direction". Strikes, the beast's own moves
-- and the Spirit Shield are resolved here; techniques, ultimates and summons go to their services.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Moves = require(ReplicatedStorage.Shared.Moves)
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local CombatService = {}
local S, Hit
local last = {} -- [player] = { [action] = os.clock }
local budgets = {} -- [player] = { t, n }
local combos = {} -- [player] = { n, at, cd, carry }: the server counts the combo itself
local shields = {} -- [player] = { on, untilT, readyAt, token }

function CombatService.Init(services)
	S = services
	Hit = services.Hit
end

local function ready(player, action, cooldown)
	local t = last[player]
	if not t then
		t = {}
		last[player] = t
	end
	local now = os.clock()
	local session = S.Session[player]
	if t[action] and now - t[action] < cooldown * 0.9 and not (session and session.noCooldown and action ~= "M1") then
		return false
	end
	t[action] = now
	return true
end

-- Spirit Shield ----------------------------------------------------------------------------------------
local function lowerShield(player)
	local sh = shields[player]
	if sh and sh.on then
		sh.on = false
		-- a perfect parry leaves the shield ready for the next blow
		local wait = sh.perfect and Config.Parry.again or Config.Shield.cooldown
		sh.perfect = nil
		sh.readyAt = os.clock() + wait
		local session = S.Session[player]
		if session and session.noCooldown then
			sh.readyAt = 0
		end
		player:SetAttribute("Shielding", nil)
		player:SetAttribute("ShieldAt", workspace:GetServerTimeNow() + (sh.readyAt > 0 and wait or 0))
	end
end

local function raiseShield(player, data)
	local sh = shields[player]
	if not sh then
		sh = { readyAt = 0 }
		shields[player] = sh
	end
	if sh.on or os.clock() < sh.readyAt then
		return
	end
	local seconds = Config.Shield.seconds + Formulas.passive(data, "shield")
	sh.on = true
	sh.at = os.clock()
	sh.token = {}
	player:SetAttribute("Shielding", workspace:GetServerTimeNow() + seconds)
	local token = sh.token
	task.delay(seconds, function()
		if shields[player] == sh and sh.token == token then
			lowerShield(player)
		end
	end)
end

-- Raised in the last moment before a blow: nothing gets through.
function CombatService.Parry(player)
	local sh = shields[player]
	if sh and sh.on and os.clock() - sh.at <= Config.Parry.window then
		sh.perfect = true
		return true
	end
	return false
end

-- Damage that gets through to the player: shield, stone wall, Beast Mode and Wrath all cut it.
function CombatService.Guard(player, amount)
	local sh = shields[player]
	if sh and sh.on then
		amount *= 1 - Config.Shield.cut
		S.Sync.Fx(player, "Blocked")
	end
	if S.Ult.InBeast(player) then
		amount *= Config.BeastMode.taken
	end
	return amount * S.Tech.Taken(player) * S.Wrath.Taken(player) * S.Over.Taken(player)
end

-- Strikes --------------------------------------------------------------------------------------------------
-- The shape list of a move, on its own clock. Everything is measured from where the attacker stood.
local function land(player, hits, ctx, base, action, id, onFirst)
	local first = true
	local function one(x)
		if S.Ult.IsCasting(player) then
			return
		end
		local struck = Hit.Hit(player, x, ctx, base * x.share, action, { share = x.share, id = id })
		if #struck > 0 and first and onFirst then
			first = false
			onFirst(struck)
		end
	end
	for _, x in ipairs(hits) do
		if x.t <= 0 then
			one(x)
		else
			task.delay(x.t, function()
				local ok, err = pcall(one, x)
				if not ok then
					warn("[Combat] hit error:", err)
				end
			end)
		end
	end
end

local function strike(player, data, hrp, dir, said)
	local now = os.clock()
	local c = combos[player]
	if not c then
		c = { n = 0, at = 0, cd = 0, carry = 0 }
		combos[player] = c
	end
	if now - c.at < c.cd * 0.9 then
		return
	end
	local stage = player:GetAttribute("GuardianStage") or 1
	local count = Moves.Steps(data.guardian, stage)
	c.n = c.id == data.guardian and now - c.at < c.cd + 0.6 and c.n % count + 1 or 1
	c.id = data.guardian
	local move = Moves.Strike(data.guardian, stage, c.n, Config.Strike.cooldown, S.Wrath.Pace(player) * S.Over.Pace(player))
	c.at, c.cd = now, move.cd
	if said ~= c.n then
		S.Sync.Fx(player, "Combo", c.n) -- its picture fell out of step with the count
	end
	-- click training: every strike is worth a share of one second of Chi
	data.stats.swings += 1
	S.Reward.AddProgress(player, "swings", 1)
	local b = S.Progression.GetBreakdown(player, data)
	-- slow strikes are worth more, quick ones less: a second of training is the same with every guardian
	local gain = b.total * move.w * Config.Strike.chi
	S.Progression.AddChi(player, data, gain)
	S.Sync.Fx(player, "Gain", gain, true)
	S.Ult.Add(player, Config.Ult.gain.swing * move.w)
	S.Sync.FxNear(hrp.Position, 220, player, "Swing", player.UserId, c.n, data.guardian, dir, stage)
	local ctx = { origin = hrp.Position, dir = dir, center = hrp.Position }
	local base = math.max(1, data.chi) * Config.Strike.factor * move.share * (1 + Formulas.passive(data, "strike")) * Hit.Boost(player)
	local hits = move.hits
	local boost = 1 + S.Tech.RangeBoost(player)
	if boost > 1 then
		hits = {}
		for i, x in ipairs(move.hits) do
			local wide = table.clone(x)
			for _, f in ipairs({ "r", "line", "w", "range" }) do
				wide[f] = wide[f] and wide[f] * boost
			end
			hits[i] = wide
		end
	end
	-- buffs that answer a strike count plain strikes, so a quick guardian does not feed them faster
	c.carry = math.min(2, c.carry + move.w)
	S.Loot.OnStrike(player, hrp.Position)
	local struckAny = false
	land(player, hits, ctx, base, "M1", c.n, function(struck)
		struckAny = true
		S.Ult.Add(player, Config.Ult.gain.M1 * move.w)
		while c.carry >= 1 do
			c.carry -= 1
			S.Tech.OnStrike(player, struck, ctx)
		end
	end)
	if not struckAny and hits[1].t <= 0 and c.carry >= 1 then
		c.carry -= 1
		S.Tech.OnStrike(player, {}, ctx)
	end
end

-- Beast Mode moves: claw, roar, charged orb ------------------------------------------------------------------
local function beastMove(player, data, hrp, action, dir)
	local def = Config.BeastMode[action]
	if not def or not ready(player, "B" .. action, def.cooldown) then
		return
	end
	local y = Hit.Floor(player.Character, hrp.Position)
	local origin = Vector3.new(hrp.Position.X, y, hrp.Position.Z)
	local base = math.max(1, data.chi) * def.factor * Hit.Boost(player)
	local move = (Moves.Beasts[data.beast] or Moves.Beasts.fox)[action]
	S.Sync.FxAllNear(hrp.Position, 320, "BeastMove", player.UserId, action, origin, dir)
	if action == "M1" then
		data.stats.swings += 1
		S.Reward.AddProgress(player, "swings", 1)
		local b = S.Progression.GetBreakdown(player, data)
		S.Progression.AddChi(player, data, b.total * Config.Strike.chi)
		S.Sync.Fx(player, "Gain", b.total * Config.Strike.chi, true)
	end
	if not move.orb then
		land(player, move.hits, { origin = origin, dir = dir, center = origin }, base, "Beast", action)
	else
		-- the orb leaves after its charge and bursts on the first foe or at full range
		task.delay(def.charge, function()
			pcall(function()
				if not S.Stage.RootOf(player) then
					return
				end
				local travelled = 6
				local pos = origin + dir * travelled
				while travelled < def.range do
					local touched = false
					for _, t in ipairs(Hit.Targets(player)) do
						touched = touched or Hit.Flat(t.e.pos - pos).Magnitude <= 6 + t.e.radius
					end
					if touched then
						break
					end
					travelled = math.min(def.range, travelled + 80 * task.wait(0.04))
					pos = origin + dir * travelled
				end
				S.Sync.FxAllNear(pos, 360, "BeastBurst", player.UserId, pos, def.radius)
				Hit.Hit(player, { r = def.radius, knock = 16, launch = 14 }, { origin = pos, dir = dir, center = pos }, base, "Beast", { share = 1 })
			end)
		end)
	end
end

local SLOT = { E = true, Q = true, T = true, G = true } -- G: only a guardian of one's own has something there
local KNOWN = { M1 = true, E = true, Q = true, T = true, C = true, R = true, F = true, Z = true, V = true, X = true, G = true }

local function onCombat(player, action, dir, aim)
	if type(action) ~= "string" or not KNOWN[action] then
		return
	end
	local now = os.clock()
	local budget = budgets[player]
	if not budget or now - budget.t > 1 then
		budget = { t = now, n = 0 }
		budgets[player] = budget
	end
	budget.n += 1
	if budget.n > 25 then
		return
	end
	local data = S.Data.Get(player)
	if not data then
		return
	end
	if action == "V" and dir == false then
		lowerShield(player)
		return
	end
	if not Hit.Sane(dir) then
		return
	end
	dir = Hit.Flat(dir)
	if dir.Magnitude < 0.01 or dir.Magnitude > 100 then
		return
	end
	dir = dir.Unit
	local hrp = S.Stage.RootOf(player)
	if not hrp or hrp.Anchored or S.Ult.IsCasting(player) then
		return
	end
	S.Duel.Saw(player, action)
	if S.Ult.InBeast(player) then
		if action == "M1" or action == "E" or action == "Q" then
			beastMove(player, data, hrp, action, dir)
		end
		return
	end
	if action == "V" then
		raiseShield(player, data)
	elseif action == "R" then
		S.Ult.Cast(player, dir)
	elseif action == "F" then
		S.Ult.BeastMode(player)
	elseif action == "X" then
		if Moves.Over(data.guardian) then
			S.Over.Begin(player)
		else
			S.Wrath.Begin(player)
		end
	elseif action == "Z" then
		S.Summon.Call(player, dir)
	elseif action == "C" then
		S.Tech.Swap(player, dir)
	elseif SLOT[action] then
		S.Tech.Cast(player, action, dir, aim)
	elseif not S.Tech.IsBusy(player) then
		strike(player, data, hrp, dir, aim)
	end
end

function CombatService.Reset(player)
	last[player] = nil
	if shields[player] then
		shields[player].readyAt = 0
	end
	player:SetAttribute("ShieldAt", nil)
	S.Wrath.Reset(player)
	S.Over.Reset(player)
end

function CombatService.Start()
	Remotes.Combat.OnServerEvent:Connect(function(player, action, dir, aim)
		local ok, err = pcall(onCombat, player, action, dir, aim)
		if not ok then
			warn("[Combat] error:", err)
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		last[player] = nil
		combos[player] = nil
		budgets[player] = nil
		shields[player] = nil
	end)
end

return CombatService
