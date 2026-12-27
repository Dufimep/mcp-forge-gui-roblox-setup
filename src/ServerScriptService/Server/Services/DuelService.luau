-- ServerScriptService.Server.Services.DuelService (ModuleScript)
-- One against one: challenges, a quick-match queue, spirit Echoes to fight alone, rounds, ranks and spectators.
-- The server owns everything that counts: health, hits, the clock, the Echo's mind and every reward. Hits come in
-- through HitKit like all damage; here they are turned into duel health, where Chi, level and health upgrades mean nothing.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Moves = require(ReplicatedStorage.Shared.Moves)
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local DuelService = {}
local S, Hit
local D = Config.Duel
local rng = Random.new()
local matches = {} -- [arena] = match { arena, center, sides, state, round, ends, watchers }
local inside = {} -- [player] = fighter
local watching = {} -- [player] = match
local asks = {} -- [challenged] = { [challenger] = os.clock when it runs out }
local askedAt = {} -- [player] = os.clock of the last challenge sent
local queue = {} -- players waiting for a quick match, oldest first
local pairsPaid = {} -- "id:id" = duels already paid between these two on this server

function DuelService.Init(services)
	S = services
	Hit = services.Hit
end

local function flat(v)
	return Vector3.new(v.X, 0, v.Z)
end

-- Who is where -------------------------------------------------------------------------------------------------
-- Fighting or watching: everything that would carry the player elsewhere asks this first.
function DuelService.Busy(player)
	return inside[player] ~= nil or watching[player] ~= nil
end

function DuelService.Match(player)
	return inside[player] and inside[player].m
end

local function tell(m, ...)
	for _, f in ipairs(m.sides) do
		if f.player and inside[f.player] == f then
			S.Sync.Fx(f.player, ...)
		end
	end
	for p in pairs(m.watchers) do
		S.Sync.Fx(p, ...)
	end
end

-- What the hub shows: "name|name|score|score" per arena.
local function publish(i)
	local m = matches[i]
	workspace:SetAttribute("Duel" .. i, m and string.format("%s|%s|%d|%d", (string.gsub(m.sides[1].name, "|", "")), (string.gsub(m.sides[2].name, "|", "")), m.sides[1].wins, m.sides[2].wins) or nil)
end

local function rootOf(f)
	return f.player and S.Stage.RootOf(f.player)
end

local function hold(f, on)
	local hrp = f.player and f.player.Character and f.player.Character:FindFirstChild("HumanoidRootPart")
	if hrp then
		hrp.Anchored = on
	end
end

local function spot(m, side)
	return m.center + Vector3.new(side == 1 and -D.apart or D.apart, 0, 0)
end

local function stand(m, f)
	local at, mid = spot(m, f.side), m.center
	if f.player then
		S.Stage.Teleport(f.player, CFrame.lookAt(at + Vector3.new(0, 3.2, 0), mid + Vector3.new(0, 3.2, 0)))
	else
		f.pos, f.dir, f.plan, f.dash, f.combo = at, (mid - at).Unit, nil, nil, 0
		f.frozen, f.stunned, f.shield = 0, 0, 0
	end
end

-- A clean slate before a round: nothing carries over from outside, and nobody keeps a cooldown.
local function freshen(f)
	f.hp, f.lost, f.safe, f.shovedAt = f.max, { t = 0, n = 0 }, 0, 0
	local p = f.player
	if p then
		S.Ult.EndBeast(p)
		S.Tech.ClearBuffs(p)
		S.Tech.ResetCooldowns(p)
		S.Summon.Dismiss(p)
		S.Combat.Reset(p)
		S.Stage.Refresh(p)
		local _, hum = S.Stage.RootOf(p)
		if hum then
			hum.Health = hum.MaxHealth
		end
	end
end

-- Helpers from the admin panel would make a duel unfair.
local function helped(player)
	local session = S.Session[player]
	return session ~= nil and (session.noCooldown or session.freeUlt or session.god or session.speed or (session.trial and next(session.trial) ~= nil)) and true or false
end

-- May this player start a duel now?
local function free(player)
	local data = S.Data.Get(player)
	if not data then
		return false, "Still loading"
	elseif inside[player] then
		return false, "Already in a duel"
	elseif S.Titan.IsFighter(player) then
		return false, "Leave the boss arena first"
	elseif not S.Stage.RootOf(player) then
		return false, "Wait until you are back on your feet"
	end
	return true
end

local function arenaFree()
	for i = 1, #D.arenas do
		if not matches[i] then
			return i
		end
	end
	return nil
end

local function unqueue(player)
	for i = #queue, 1, -1 do
		if queue[i] == player then
			table.remove(queue, i)
			player:SetAttribute("DuelQueue", nil)
		end
	end
end

-- Rounds ---------------------------------------------------------------------------------------------------------
local finish

local function card(f)
	return { name = f.name, userId = f.player and f.player.UserId, guardian = f.guardian, stage = f.stage, points = f.points, echo = f.level and f.level.index }
end

local function briefing(m, you)
	return { arena = m.arena, you = you, sides = { card(m.sides[1]), card(m.sides[2]) }, wins = D.wins, hp = D.hp, score = { m.sides[1].wins, m.sides[2].wins }, center = m.center }
end

local function countdown(m)
	m.round += 1
	local wait = D.count + (m.round == 1 and 1.7 or 0) -- the first round opens with both names
	m.state, m.ends = "count", os.clock() + wait
	for _, f in ipairs(m.sides) do
		freshen(f)
		stand(m, f)
		hold(f, true)
	end
	tell(m, "DuelCount", m.round, { m.sides[1].wins, m.sides[2].wins }, wait)
	publish(m.arena)
end

local function roundOver(m, winner, how)
	if m.state ~= "fight" then
		return
	end
	if winner then
		m.sides[winner].wins += 1
	end
	m.state, m.ends = "rest", os.clock() + D.rest
	tell(m, "DuelRound", winner or 0, { m.sides[1].wins, m.sides[2].wins }, how)
	publish(m.arena)
end

local function begin(a, b)
	local i = arenaFree()
	if not i then
		return false, "Every arena is taken. Try again in a moment"
	end
	local m = { arena = i, center = D.arenas[i], sides = { a, b }, round = 0, state = "count", ends = 0, watchers = {} }
	matches[i] = m
	for side, f in ipairs(m.sides) do
		f.m, f.side, f.id, f.radius, f.max, f.hp, f.wins, f.safe, f.dealt = m, side, "duel", 2.4, D.hp, D.hp, 0, 0, 0
		f.lost, f.shovedAt, f.pos = { t = 0, n = 0 }, 0, spot(m, side)
		if f.player then
			local p = f.player
			unqueue(p)
			asks[p] = nil
			if watching[p] then
				watching[p].watchers[p] = nil
				watching[p] = nil
				p:SetAttribute("Watching", nil)
			end
			S.Stage.EndRun(p, "claim")
			inside[p] = f
			f.spirit = S.Ult.Get(p)
			S.Ult.Set(p, D.startSpirit)
			p:SetAttribute("InDuel", i)
		end
	end
	for side, f in ipairs(m.sides) do
		if f.player then
			S.Sync.Fx(f.player, "DuelStart", briefing(m, side))
		end
	end
	countdown(m)
	return true
end

local function fighter(player)
	local data = S.Data.Get(player)
	return { player = player, name = player.DisplayName, guardian = data.guardian, stage = player:GetAttribute("GuardianStage") or 1, points = data.duel.points, chi = data.chi, helped = helped(player) }
end

-- What losing a trial teaches: each loss makes the next try a little easier, until it is won.
local function resolve(player, level)
	local loss = S.Data.Get(player).trialLoss
	return loss.id == level.guardian and Config.Trial.resolve * math.min(Config.Trial.most, loss.n) or 0
end

local function echoOf(level)
	return { bot = true, level = level, name = level.name, guardian = level.guardian, stage = level.stage, points = 0, meter = 0, next = 0, combo = 0, turn = 1, dodgeAt = 0, dir = Vector3.new(0, 0, -1) }
end

-- Damage ------------------------------------------------------------------------------------------------------------
-- dmg is in duel health. Returns what went through and what is left.
local function hurt(m, by, foe, dmg, h, center)
	local now = os.clock()
	if m.state ~= "fight" or (foe.safe or 0) > now or dmg ~= dmg then
		return 0, foe.hp
	end
	if by.player and foe.bot then
		dmg *= 1 + (by.resolve or 0)
	elseif by.bot and foe.player then
		dmg /= 1 + (foe.resolve or 0)
	end
	if foe.player then
		if S.Admin.IsGod(foe.player) then
			return 0, foe.hp
		end
		dmg = S.Combat.Guard(foe.player, dmg)
	elseif (foe.shield or 0) > now then
		dmg *= 1 - Config.Shield.cut
	end
	-- nobody falls in one blow
	local lost = foe.lost
	if now - lost.t > D.burstTime then
		lost.t, lost.n = now, 0
	end
	dmg = math.clamp(dmg, 0, math.max(0, D.burst - lost.n))
	-- nor under one ultimate, however long it lasts
	local big = by.big
	if big and now < big.ends then
		dmg = math.min(dmg, math.max(0, D.ultMost - big.n))
		big.n += dmg
	end
	lost.n += dmg
	foe.hp = math.max(0, foe.hp - dmg)
	by.dealt += dmg
	if foe.player then
		if dmg >= 1 then
			S.Ult.Add(foe.player, Config.Ult.gain.hurt)
			S.Sync.Fx(foe.player, "Hurt", dmg)
		end
	else
		foe.meter = math.min(100, foe.meter + dmg * 0.09)
		foe.flinch = now + 0.12
	end
	-- the shove: an Echo is moved here, a player's own client moves the player
	if h then
		local off = flat(foe.pos - center)
		local away = off.Magnitude > 0.5 and off.Unit or by.dir or Vector3.new(0, 0, -1)
		local push = math.clamp((h.knock or 0) - (h.pull or 0), -8, 14)
		if foe.bot then
			if push < 0 then
				push = math.max(push, -math.max(0, off.Magnitude - 4))
			end
			foe.pos += away * push * 0.8
		elseif (push ~= 0 or h.launch) and now - foe.shovedAt > 0.45 then
			foe.shovedAt = now
			S.Sync.Fx(foe.player, "DuelPush", away * push, math.clamp(h.launch or h.lift or 0, 0, 12))
		end
		if h.stun then
			DuelService.Stun(foe, h.stun)
		end
	end
	if foe.hp <= 0 then
		roundOver(m, by.side, "ko")
	end
	return dmg, foe.hp
end

-- HitKit: what this player may hit.
function DuelService.Target(player)
	local f = inside[player]
	if not f or f.m.state ~= "fight" then
		return nil
	end
	local foe = f.m.sides[3 - f.side]
	if foe.player then
		local hrp = S.Stage.RootOf(foe.player)
		if not hrp then
			return nil
		end
		foe.pos = hrp.Position - Vector3.new(0, 3, 0)
	end
	return foe
end

function DuelService.Damage(player, foe, amount, h, center)
	local f = inside[player]
	local data = S.Data.Get(player)
	if not f or not data or f.m.sides[3 - f.side] ~= foe then
		return 0, 0
	end
	-- the hit was worked out from this player's Chi: take that back out
	f.chi = math.max(f.chi, data.chi, 1)
	return hurt(f.m, f, foe, amount / f.chi * D.perPower, h, center)
end

-- An ultimate begins: all of it together takes no more than D.ultMost.
function DuelService.Big(player, seconds)
	local f = inside[player]
	if f then
		f.big = { ends = os.clock() + seconds, n = 0 }
	end
end

-- Short, and never twice in a row.
function DuelService.Stun(foe, seconds)
	local now = os.clock()
	if (foe.stunFree or 0) > now then
		return
	end
	seconds = math.min(seconds, 0.7)
	foe.stunFree = now + seconds + 2.5
	if foe.bot then
		foe.stunned = now + seconds
		foe.plan = nil
	else
		local _, hum = S.Stage.RootOf(foe.player)
		if hum then
			hum.WalkSpeed = 5
			S.Sync.Fx(foe.player, "DuelStun", seconds)
			task.delay(seconds, S.Stage.Refresh, foe.player)
		end
	end
end

function DuelService.Safe(player, seconds)
	local f = inside[player]
	if f then
		f.safe = math.max(f.safe or 0, os.clock() + seconds)
	end
end

-- An Echo watches an ultimate like every other foe does; a real opponent is free to run from it.
function DuelService.Freeze(player, seconds)
	local f = inside[player]
	local foe = f and f.m.sides[3 - f.side]
	if foe and foe.bot then
		foe.frozen = os.clock() + seconds
		foe.plan = nil
	end
end

-- The Echo's eyes: it sees a technique coming and may slip away or raise its shield.
function DuelService.Saw(player, action)
	local f = inside[player]
	local foe = f and f.m.sides[3 - f.side]
	if foe and foe.bot and f.m.state == "fight" and (action == "E" or action == "Q" or action == "T" or action == "M1") then
		foe.seen = { action = action, at = os.clock() }
	end
end

-- The Echo ---------------------------------------------------------------------------------------------------------------
local function reachOf(move)
	local best = 0
	for _, h in ipairs(move.hits) do
		best = math.max(best, h.line and h.line * 0.8 or h.range and h.range * 0.88 or (h.front or 0) + h.r * 0.75)
	end
	return best
end

local function plan(m, b, kind, seconds, fn, extra)
	b.plan = { at = os.clock() + seconds, fn = fn, kind = kind }
	tell(m, "EchoAct", kind, seconds, b.dir, extra)
end

local function swing(m, b, foe)
	b.combo = b.combo % math.min(b.level.chain, Moves.Steps(b.guardian, b.stage)) + 1
	local n = b.combo
	local move = Moves.Strike(b.guardian, b.stage, n, Config.Strike.cooldown)
	local wind = (n == 1 and 0.24 or 0.1) + b.level.think * (n == 1 and 0.36 or 0.2)
	plan(m, b, "wind", wind, function()
		local origin, dir, round = b.pos, b.dir, m.round
		tell(m, "EchoStrike", n, dir, b.pos)
		b.meter = math.min(100, b.meter + 2)
		for _, h in ipairs(move.hits) do
			task.delay(h.t, function()
				local hrp = rootOf(foe)
				if hrp and m.state == "fight" and m.round == round and b.stunned < os.clock() and Hit.Inside(h, { origin = origin, dir = dir, center = origin }, hrp.Position, foe.radius) then
					hurt(m, b, foe, D.perPower * move.share * h.share * b.level.power * 2.4, h, origin)
				end
			end)
		end
		b.next = os.clock() + move.cd + (n >= math.min(b.level.chain, Moves.Steps(b.guardian, b.stage)) and 0.35 + b.level.think * rng:NextNumber(0.9, 1.6) or 0.04)
	end, n)
end

-- A circle on the ground to step out of, then the guardian's fifth strike comes down in it.
local function blast(m, b, foe, big)
	local hrp = rootOf(foe)
	if not hrp then
		return
	end
	local v = hrp.AssemblyLinearVelocity
	local lead = flat(v) * (b.level.dodge * 0.5)
	local at = Vector3.new(hrp.Position.X, m.center.Y, hrp.Position.Z) + (lead.Magnitude > 9 and lead.Unit * 9 or lead)
	local radius, wait = big and 24 or 11, big and 1.75 or 0.75 + b.level.think * 0.45
	b.dir = (flat(at - b.pos).Magnitude > 0.5 and flat(at - b.pos).Unit) or b.dir
	tell(m, "Telegraph", { pos = at + Vector3.new(0, 0.1, 0), radius = radius, time = wait, color = Color3.fromRGB(255, 60, 50), big = big })
	if big then
		b.meter = 0
	end
	plan(m, b, big and "ult" or "burst", wait, function()
		tell(m, "EchoBlast", at, b.dir, big == true)
		local root = rootOf(foe)
		if root and flat(root.Position - at).Magnitude <= radius and root.Position.Y - at.Y < (big and 60 or 14) then
			hurt(m, b, foe, (big and 240 or 105) * b.level.power, { knock = big and 12 or 6, launch = big and 10 or 6 }, at)
		end
		b.next = os.clock() + 0.5 + b.level.think
	end)
end

local function dodge(m, b, dir)
	local now = os.clock()
	b.dodgeAt = now + 1.8 + b.level.think * 2
	b.safe = now + 0.28
	b.plan = nil
	local side = Vector3.new(-dir.Z, 0, dir.X) * (rng:NextNumber() < 0.5 and 1 or -1)
	b.dash = { from = b.pos, to = b.pos + side * 15 - dir * rng:NextNumber(0, 6), t0 = now, len = 0.24 }
	tell(m, "EchoAct", "dash", 0.24, side)
end

local function clampInside(m, pos)
	local off = flat(pos - m.center)
	if off.Magnitude > D.radius - 5 then
		off = off.Unit * (D.radius - 5)
	end
	return Vector3.new(m.center.X + off.X, m.center.Y, m.center.Z + off.Z)
end

local function think(m, b, foe, dt)
	local now = os.clock()
	local hrp = rootOf(foe)
	if not hrp or b.frozen > now or b.stunned > now then
		b.pos = clampInside(m, b.pos)
		return
	end
	local L = b.level
	local to = flat(hrp.Position - b.pos)
	local dist = to.Magnitude
	local dir = dist > 0.2 and to.Unit or b.dir
	if b.dash then
		local k = math.min(1, (now - b.dash.t0) / b.dash.len)
		b.pos = clampInside(m, b.dash.from:Lerp(b.dash.to, 1 - (1 - k) ^ 2))
		if k >= 1 then
			b.dash = nil
		end
		return
	end
	-- it answers what it sees, more often the higher it stands on the ladder
	local seen = b.seen
	if seen and now - seen.at > 0.1 + L.think * 0.25 then
		b.seen = nil
		local near = dist < (seen.action == "M1" and 17 or 40)
		if near and b.dodgeAt < now and rng:NextNumber() < L.dodge * (seen.action == "M1" and 0.35 or 1) then
			dodge(m, b, dir)
			return
		elseif near and L.shield and (b.shieldAt or 0) < now and rng:NextNumber() < L.dodge * 0.8 then
			b.shield, b.shieldAt = now + 1.3, now + 7
			tell(m, "EchoAct", "shield", 1.3, b.dir)
		end
	end
	if b.plan then
		if now >= b.plan.at then
			local fn = b.plan.fn
			b.plan = nil
			fn()
		elseif b.plan.kind == "wind" and b.plan.at - now > 0.12 then
			b.dir = dir -- it keeps you in sight until the blow is on its way
		end
		return
	end
	b.dir = dir
	b.meter = math.min(100, b.meter + dt * 2.2)
	local first = Moves.Strike(b.guardian, b.stage, b.combo % math.min(L.chain, Moves.Steps(b.guardian, b.stage)) + 1, Config.Strike.cooldown)
	local want = math.max(6, math.min(reachOf(first) * 0.8, 24))
	if now >= b.next then
		if L.ult and b.meter >= 100 then
			blast(m, b, foe, true)
			return
		elseif L.burst and (b.burstAt or 0) < now and dist > 14 then
			b.burstAt = now + 4 + L.think * 4
			blast(m, b, foe, false)
			return
		elseif dist <= want + 2 then
			swing(m, b, foe)
			return
		end
	end
	-- footwork: close in, keep the measure, circle
	if (b.turnAt or 0) < now then
		b.turnAt = now + rng:NextNumber(0.9, 2.2)
		b.turn = rng:NextNumber() < 0.5 and 1 or -1
	end
	local side = Vector3.new(-dir.Z, 0, dir.X) * b.turn
	local go
	if dist > want + 1 then
		go = (dir + side * 0.25).Unit
	elseif dist < want * 0.45 then
		go = (side * 0.8 - dir).Unit * 0.75
	else
		go = side * 0.55
	end
	b.pos = clampInside(m, b.pos + go * L.speed * dt)
end

-- The end ---------------------------------------------------------------------------------------------------------------
local function today()
	return math.floor(os.time() / 86400)
end

local function pairKey(a, b)
	local x, y = a.player.UserId, b.player.UserId
	return math.min(x, y) .. ":" .. math.max(x, y)
end

local function settle(m, f, won, reason)
	local foe = m.sides[3 - f.side]
	local data = S.Data.Get(f.player)
	if not data then
		return nil
	end
	local r = { won = won, before = data.duel.points, dealt = math.floor(f.dealt), taken = math.floor(foe.dealt), lines = {} }
	local d = data.duel
	if f.helped or helped(f.player) then
		r.note = "Admin helpers were on: this duel does not count"
	else
		if won then
			d.wins += 1
			d.streak += 1
			d.best = math.max(d.best, d.streak)
			S.Reward.AddProgress(f.player, "duels", 1)
		else
			d.losses += 1
			d.streak = 0
		end
		if foe.bot then
			if won and foe.level.index == d.echo + 1 then
				-- the first time you beat an Echo
				d.echo += 1
				d.points += D.win
				data.relics += foe.level.relics
				table.insert(r.lines, "+" .. foe.level.relics .. " Relics")
				r.unlocked = Config.Duel.echoes[d.echo + 1] and Config.Duel.echoes[d.echo + 1].name or "the end of the ladder"
			end
			-- the trial of a guardian
			local def = Config.Guardians[Config.GuardianIndex[foe.level.guardian]]
			if won and def.index >= Config.Trial.from and not data.trials[def.id] then
				data.trials[def.id] = true
				local relics = 10 * (S.Live.Event().trial or 1)
				data.relics += relics
				table.insert(r.lines, "+" .. relics .. " Relics")
				if not Formulas.ownsGuardian(data, def.id) then
					r.trial = def.id
				end
				data.trialLoss = { id = "", n = 0 }
			elseif not won and reason ~= "left" and not Formulas.trialDone(data, def) then
				local loss = data.trialLoss
				if loss.id ~= def.id then
					loss.id, loss.n = def.id, 0
				end
				loss.n += 1
				r.resolve = Config.Trial.resolve * math.min(Config.Trial.most, loss.n)
			end
		else
			local gap = math.clamp(((foe.start or 0) - (f.start or 0)) / 40, -10, 15)
			if won then
				d.points += math.floor(D.win + gap)
			else
				d.points = math.max(0, d.points - math.max(4, math.floor(D.lose - gap)))
			end
		end
		-- Coins and Relics: a number of paid duels a day, and only a few against the same person
		if d.day ~= today() then
			d.day, d.paid = today(), 0
		end
		local key = not foe.bot and pairKey(f, foe)
		local tired = key and (pairsPaid[key] or 0) >= D.samePair
		if reason == "left" and not won then
			r.note = "You left the duel"
		elseif d.paid >= D.paidPerDay then
			r.note = "Daily duel rewards collected: come back tomorrow for more"
		elseif tired then
			r.note = "No more rewards against the same rival for now"
		else
			d.paid += 1
			local share = foe.bot and 0.5 or 1
			local def = won and D.reward.win or D.reward.lose
			table.insert(r.lines, S.Reward.Grant(f.player, { scale = def.scale * share }))
			if won and not foe.bot then
				table.insert(r.lines, S.Reward.Grant(f.player, { relics = D.reward.relics }))
			end
			r.paid, r.paidOf = d.paid, D.paidPerDay
		end
	end
	r.points, r.streak = d.points, d.streak
	S.Sync.MarkDirty(f.player)
	return r
end

function finish(m, winner, reason)
	if m.state == "over" then
		return
	end
	m.state, m.ends = "over", os.clock() + D.result
	for _, f in ipairs(m.sides) do
		if f.player then
			local data = S.Data.Get(f.player)
			f.start = data and data.duel.points or 0
		else
			f.start = 0
		end
	end
	local results = {}
	for side, f in ipairs(m.sides) do
		if f.player then
			results[side] = settle(m, f, side == winner, reason)
		end
	end
	if not m.sides[1].bot and not m.sides[2].bot then
		local key = pairKey(m.sides[1], m.sides[2])
		pairsPaid[key] = (pairsPaid[key] or 0) + 1
	end
	for side, f in ipairs(m.sides) do
		if f.player and inside[f.player] == f then
			hold(f, false)
			S.Ult.EndBeast(f.player)
			S.Wrath.End(f.player)
			S.Over.End(f.player)
			S.Summon.Dismiss(f.player)
			S.Sync.Fx(f.player, "DuelEnd", winner, reason, { m.sides[1].wins, m.sides[2].wins }, results[side], D.result)
		end
	end
	for p in pairs(m.watchers) do
		S.Sync.Fx(p, "DuelEnd", winner, reason, { m.sides[1].wins, m.sides[2].wins }, nil, D.result)
	end
	publish(m.arena)
end

local function release(f, home)
	local p = f.player
	if not p or inside[p] ~= f then
		return
	end
	inside[p] = nil
	hold(f, false)
	p:SetAttribute("InDuel", nil)
	if p.Parent then
		S.Ult.EndBeast(p)
		S.Wrath.End(p)
		S.Over.End(p)
		S.Tech.ClearBuffs(p)
		S.Summon.Dismiss(p)
		S.Ult.Set(p, f.spirit or 0)
		S.Stage.Refresh(p)
		S.Sync.Fx(p, "DuelGone")
		if home then
			S.Stage.ToHub(p)
		end
	end
end

local function close(m)
	if matches[m.arena] ~= m then
		return
	end
	matches[m.arena] = nil
	m.state = "closed"
	for _, f in ipairs(m.sides) do
		release(f, true)
	end
	for p in pairs(table.clone(m.watchers)) do
		DuelService.Watch(p, 0)
	end
	publish(m.arena)
end

-- Walking out loses the duel; after it is over it is just the way home.
function DuelService.Leave(player, dead)
	local f = inside[player]
	if not f then
		if watching[player] then
			return DuelService.Watch(player, 0)
		end
		return false
	end
	local m = f.m
	finish(m, 3 - f.side, "left")
	release(f, not dead)
	local foe = m.sides[3 - f.side]
	if not foe.player or inside[foe.player] ~= foe then
		close(m)
	else
		m.alone = true
		S.Sync.Fx(foe.player, "DuelAlone")
	end
	return true
end

-- The character was reset: the duel goes on without it.
function DuelService.Died(player)
	if inside[player] then
		DuelService.Leave(player, true)
	elseif watching[player] then
		watching[player].watchers[player] = nil
		watching[player] = nil
		player:SetAttribute("Watching", nil)
		S.Sync.Fx(player, "DuelGone")
	end
end

-- Both say yes (an Echo always does) and it starts over.
function DuelService.Again(player)
	local f = inside[player]
	if not f or f.m.state ~= "over" then
		return false
	end
	local m = f.m
	if m.alone then
		return false, "Your rival has left"
	end
	f.again = true
	local foe = m.sides[3 - f.side]
	if foe.player and not foe.again then
		S.Sync.Fx(foe.player, "DuelAgain", player.DisplayName)
		return true
	end
	if foe.bot then
		-- on to the next Echo after a win, once more with the same after a loss
		local data = S.Data.Get(player)
		local won = f.wins > foe.wins
		local level = D.echoes[won and foe.level.index <= data.duel.echo and math.min(foe.level.index + 1, data.duel.echo + 1) or foe.level.index] or foe.level
		f.resolve = resolve(player, level)
		m.sides[foe.side] = echoOf(level)
		local e = m.sides[foe.side]
		e.m, e.side, e.id, e.radius, e.max, e.hp, e.wins, e.safe, e.dealt = m, foe.side, "duel", 2.4, D.hp, D.hp, 0, 0, 0
		e.lost, e.shovedAt, e.pos = { t = 0, n = 0 }, 0, spot(m, foe.side)
	end
	m.round = 0
	for side, x in ipairs(m.sides) do
		x.wins, x.dealt, x.again = 0, 0, nil
		if x.player then
			local data = S.Data.Get(x.player)
			x.points, x.guardian, x.stage, x.helped = data.duel.points, data.guardian, x.player:GetAttribute("GuardianStage") or 1, helped(x.player)
			S.Ult.Set(x.player, D.startSpirit)
		end
	end
	for side, x in ipairs(m.sides) do
		if x.player then
			S.Sync.Fx(x.player, "DuelStart", briefing(m, side))
		end
	end
	for p in pairs(m.watchers) do
		S.Sync.Fx(p, "DuelStart", briefing(m, 0))
	end
	countdown(m)
	return true
end

-- Finding a duel ------------------------------------------------------------------------------------------------------------
local function playerById(userId)
	return type(userId) == "number" and userId == userId and Players:GetPlayerByUserId(userId) or nil
end

function DuelService.Ask(player, userId)
	local target = playerById(userId)
	if not target or target == player then
		return false, "That player is not here any more"
	end
	local ok, why = free(player)
	if not ok then
		return false, why
	end
	local now = os.clock()
	if askedAt[player] and now - askedAt[player] < D.askEvery then
		return false, "One challenge at a time"
	end
	if helped(player) then
		return false, "Turn the admin helpers off first: a duel is fair"
	end
	local data = S.Data.Get(target)
	if not data then
		return false, target.DisplayName .. " is still loading"
	elseif data.settings.duelAsk == false then
		return false, target.DisplayName .. " is not taking challenges"
	elseif inside[target] then
		return false, target.DisplayName .. " is in a duel"
	elseif S.Titan.IsFighter(target) then
		return false, target.DisplayName .. " is fighting the world boss"
	end
	-- they already asked you: that is a yes
	if asks[player] and (asks[player][target] or 0) > now then
		return DuelService.Answer(player, target.UserId, true)
	end
	askedAt[player] = now
	asks[target] = asks[target] or {}
	asks[target][player] = now + D.askTime
	local mine = S.Data.Get(player)
	S.Sync.Fx(target, "DuelAsk", { userId = player.UserId, name = player.DisplayName, points = mine.duel.points, guardian = mine.guardian, seconds = D.askTime })
	return true
end

function DuelService.Answer(player, userId, yes)
	local from = playerById(userId)
	local list = asks[player]
	local till = from and list and list[from]
	if not till then
		return false, "That challenge is over"
	end
	list[from] = nil
	if till < os.clock() then
		return false, "Too late: the challenge ran out"
	end
	if not yes then
		S.Sync.Toast(from, player.DisplayName .. " declined the duel", "info")
		return true
	end
	for _, p in ipairs({ player, from }) do
		local ok, why = free(p)
		if not ok then
			return false, p == player and why or p.DisplayName .. ": " .. why
		end
	end
	if helped(player) then
		return false, "Turn the admin helpers off first: a duel is fair"
	end
	local ok, why = begin(fighter(from), fighter(player))
	if not ok then
		S.Sync.Toast(from, why, "bad")
	end
	return ok, why
end

local function pairUp()
	for i = #queue, 1, -1 do
		local p = queue[i]
		if not p.Parent or not free(p) then
			table.remove(queue, i)
			p:SetAttribute("DuelQueue", nil)
		end
	end
	while #queue >= 2 and arenaFree() do
		-- the one who has waited longest meets the nearest rank
		local a = queue[1]
		local mine = S.Data.Get(a).duel.points
		local best, gap
		for i = 2, #queue do
			local d = math.abs(S.Data.Get(queue[i]).duel.points - mine)
			if not gap or d < gap then
				best, gap = queue[i], d
			end
		end
		begin(fighter(a), fighter(best))
	end
end

function DuelService.Queue(player, on)
	if not on then
		unqueue(player)
		return true
	end
	local ok, why = free(player)
	if not ok then
		return false, why
	end
	if helped(player) then
		return false, "Turn the admin helpers off first: a duel is fair"
	end
	if not table.find(queue, player) then
		table.insert(queue, player)
		player:SetAttribute("DuelQueue", workspace:GetServerTimeNow())
	end
	pairUp()
	return true
end

function DuelService.Echo(player, index)
	index = tonumber(index)
	local level = index and D.echoes[index]
	if not level then
		return false, "Unknown Echo"
	end
	local ok, why = free(player)
	if not ok then
		return false, why
	end
	local data = S.Data.Get(player)
	if index > data.duel.echo + 1 and not Formulas.trialOpen(data, Config.Guardians[Config.GuardianIndex[level.guardian]]) then
		return false, "Beat " .. D.echoes[index - 1].name .. " first"
	end
	local f = fighter(player)
	f.resolve = resolve(player, level)
	return begin(f, echoOf(level))
end

-- A guardian's trial is its Echo, open as soon as its island is cleared, wherever you stand on the ladder.
function DuelService.Trial(player, id)
	local index = type(id) == "string" and Config.GuardianIndex[id]
	if not index then
		return false, "Unknown guardian"
	end
	local data, def = S.Data.Get(player), Config.Guardians[index]
	if not Formulas.trialOpen(data, def) then
		return false, Formulas.trialDone(data, def) and "You already won this trial" or data.bestStage < (def.needBest or 0) and "Clear island " .. def.needBest .. " first" or "Unlock " .. Config.Guardians[index - 1].name .. " first"
	end
	return DuelService.Echo(player, index)
end

-- Watching: from the stand, behind the arena's wall.
function DuelService.Watch(player, index)
	index = tonumber(index) or 0
	local old = watching[player]
	if index == 0 then
		if not old then
			return false
		end
		watching[player] = nil
		old.watchers[player] = nil
		player:SetAttribute("Watching", nil)
		S.Sync.Fx(player, "DuelGone")
		if player.Parent then
			S.Stage.ToHub(player)
		end
		return true
	end
	local m = matches[index]
	if not m then
		return false, "That duel is over"
	end
	local ok, why = free(player)
	if not ok then
		return false, why
	end
	if old then
		old.watchers[player] = nil
	end
	unqueue(player)
	S.Stage.EndRun(player, "claim")
	watching[player] = m
	m.watchers[player] = true
	player:SetAttribute("Watching", index)
	local at = m.center + Vector3.new(rng:NextNumber(-12, 12), 9.2, D.stand)
	S.Stage.Teleport(player, CFrame.lookAt(at, Vector3.new(m.center.X, at.Y, m.center.Z)))
	S.Sync.Fx(player, "DuelStart", briefing(m, 0))
	if m.state == "fight" then
		S.Sync.Fx(player, "DuelGo", m.round, workspace:GetServerTimeNow() + (m.ends - os.clock()))
	end
	return true
end

-- The clock --------------------------------------------------------------------------------------------------------------------
local function step(m, dt, send)
	local now = os.clock()
	if m.state == "count" then
		if now >= m.ends then
			m.state, m.ends = "fight", now + D.time
			for _, f in ipairs(m.sides) do
				hold(f, false)
				if f.bot then
					f.next = now + 0.4 + f.level.think
				end
			end
			tell(m, "DuelGo", m.round, workspace:GetServerTimeNow() + D.time)
		end
	elseif m.state == "fight" then
		for side, f in ipairs(m.sides) do
			if f.bot then
				think(m, f, m.sides[3 - side], dt)
			else
				-- nobody leaves the ring on foot, on a technique or through the floor
				local hrp = rootOf(f)
				if hrp and (flat(hrp.Position - m.center).Magnitude > D.radius + 3 or hrp.Position.Y < m.center.Y - 12 or hrp.Position.Y > m.center.Y + 60) then
					stand(m, f)
				end
			end
		end
		if m.state == "fight" and now >= m.ends then
			local a, b = m.sides[1].hp, m.sides[2].hp
			roundOver(m, a > b and 1 or b > a and 2 or nil, "time")
		end
	elseif m.state == "rest" then
		if now >= m.ends then
			local a, b = m.sides[1].wins, m.sides[2].wins
			if a >= D.wins or b >= D.wins then
				finish(m, a > b and 1 or 2, "ko")
			elseif m.round >= D.rounds then
				finish(m, a >= b and (a > b and 1 or (m.sides[1].dealt >= m.sides[2].dealt and 1 or 2)) or 2, "time")
			else
				countdown(m)
			end
		end
	elseif m.state == "over" and now >= m.ends then
		close(m)
	end
	if send and m.state ~= "closed" then
		local bot = m.sides[1].bot and m.sides[1] or m.sides[2].bot and m.sides[2]
		local packet = { m.sides[1].hp, m.sides[2].hp }
		if bot then
			packet[3], packet[4], packet[5], packet[6] = bot.pos.X, bot.pos.Y, bot.pos.Z, math.atan2(-bot.dir.X, -bot.dir.Z)
		end
		for _, f in ipairs(m.sides) do
			if f.player and inside[f.player] == f then
				Remotes.Motion:FireClient(f.player, "D", packet)
			end
		end
		for p in pairs(m.watchers) do
			Remotes.Motion:FireClient(p, "D", packet)
		end
	end
end

function DuelService.Start()
	Players.PlayerRemoving:Connect(function(player)
		unqueue(player)
		if inside[player] then
			DuelService.Leave(player, true)
		end
		if watching[player] then
			watching[player].watchers[player] = nil
			watching[player] = nil
		end
		asks[player], askedAt[player] = nil, nil
		for _, list in pairs(asks) do
			list[player] = nil
		end
	end)
	local acc, tick = 0, 0
	RunService.Heartbeat:Connect(function(dt)
		acc += dt
		if acc < 0.05 then
			return
		end
		local s = math.min(acc, 0.2)
		acc = 0
		tick += 1
		for _, m in pairs(table.clone(matches)) do
			local ok, err = pcall(step, m, s, true)
			if not ok then
				warn("[Duel] step error:", err)
			end
		end
		if tick % 20 == 0 and #queue > 0 then
			local ok, err = pcall(pairUp)
			if not ok then
				warn("[Duel] queue error:", err)
			end
		end
	end)
end

return DuelService
