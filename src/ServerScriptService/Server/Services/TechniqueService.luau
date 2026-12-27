-- ServerScriptService.Server.Services.TechniqueService (ModuleScript)
-- Techniques: learning, slots, mastery, Spirit Eyes, buffs, and every hit of every cast.
-- The client only asks for "slot E in this direction, aimed here"; cooldowns, aim limits, hit timing
-- and damage are decided here from the data in Shared.Techniques.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Moves = require(ReplicatedStorage.Shared.Moves)

local TechniqueService = {}
local S, Hit
local rng = Random.new()
local cools = {} -- [player] = { [tech id] = os.clock when ready }
local busy = {} -- [player] = os.clock when the wind-up ends
local buffs = {} -- [player] = { [attr] = { untilT, tech, base, orbs } }
local NEAR = 280

function TechniqueService.Init(services)
	S = services
	Hit = services.Hit
end

local function guard(name, fn, ...)
	local ok, err = pcall(fn, ...)
	if not ok then
		warn("[Technique] " .. name .. " error:", err)
	end
end

local function later(t, name, fn, ...)
	task.delay(math.max(0, t), guard, name, fn, ...)
end

local function owns(player, data, id)
	if Formulas.ownsTech(data, id) then
		return true
	end
	local session = S.Session[player]
	return session ~= nil and session.trial ~= nil and session.trial[id] == true
end
TechniqueService.Owns = owns

-- Buffs --------------------------------------------------------------------------------------------
function TechniqueService.Buff(player, attr)
	local b = buffs[player] and buffs[player][attr]
	if b and os.clock() < b.untilT then
		return b
	end
	return nil
end

function TechniqueService.DamageBoost(player)
	local m = 1
	local rage, zen = TechniqueService.Buff(player, "BuffRage"), TechniqueService.Buff(player, "BuffZen")
	if rage then
		m += rage.tech.buff.damage
	end
	if zen then
		m += zen.tech.buff.damage
	end
	if TechniqueService.Buff(player, "Tired") then
		m -= 0.25
	end
	return m
end

function TechniqueService.RangeBoost(player)
	local zen = TechniqueService.Buff(player, "BuffZen")
	return zen and zen.tech.buff.range or 0
end

function TechniqueService.SpeedBoost(player)
	local n = 0
	for _, attr in ipairs({ "BuffStorm", "BuffRage" }) do
		local b = TechniqueService.Buff(player, attr)
		n += b and b.tech.buff.speed or 0
	end
	return n - (TechniqueService.Buff(player, "Tired") and 4 or 0)
end

-- Incoming damage kept while a stone wall stands (1 = all of it).
function TechniqueService.Taken(player)
	local wall = TechniqueService.Buff(player, "BuffWall")
	return wall and 1 - wall.tech.wall.dr or 1
end

local function setBuff(player, attr, seconds, tech, extra)
	buffs[player] = buffs[player] or {}
	local b = extra or {}
	b.untilT = os.clock() + seconds
	b.tech = tech
	buffs[player][attr] = b
	player:SetAttribute(attr, workspace:GetServerTimeNow() + seconds)
	S.Stage.Refresh(player)
	task.delay(seconds + 0.05, function()
		if player.Parent and buffs[player] and buffs[player][attr] == b then
			buffs[player][attr] = nil
			player:SetAttribute(attr, nil)
			S.Stage.Refresh(player)
			if tech and tech.buff and tech.buff.tired and not b.cleared then
				setBuff(player, "Tired", tech.buff.tired, nil)
			end
		end
	end)
	return b
end

function TechniqueService.ClearBuffs(player)
	for attr, b in pairs(buffs[player] or {}) do
		b.cleared = true
		player:SetAttribute(attr, nil)
	end
	buffs[player] = nil
end

-- A strike landed: Storm Mantle arcs onward, Black Orbs hurl one orb.
function TechniqueService.OnStrike(player, struck, ctx)
	local data = S.Data.Get(player)
	if not data then
		return
	end
	local base = math.max(1, data.chi) * Hit.Boost(player)
	local storm = TechniqueService.Buff(player, "BuffStorm")
	if storm and struck[1] then
		local skip = {}
		for _, t in ipairs(struck) do
			skip[t.e] = true
		end
		local from = struck[1].e.pos
		local t = Hit.Nearest(player, from, 18, skip) or struck[1]
		S.Sync.FxAllNear(from, NEAR, "TechArc", player.UserId, "storm_mantle", { from, t.e.pos })
		Hit.Report(player, "Tech", { Hit.One(player, t, base * storm.tech.buff.arc, { stun = 0.2 }, nil, "Tech", 0.1) }, 0.2, "storm_mantle")
	end
	local orbs = TechniqueService.Buff(player, "BuffOrbs")
	if orbs and orbs.orbs > 0 then
		orbs.orbs -= 1
		player:SetAttribute("Orbs", orbs.orbs)
		local t = struck[1] or Hit.Nearest(player, ctx.origin, 34)
		local pos = t and t.e.pos or ctx.origin + ctx.dir * 20
		S.Sync.FxAllNear(pos, NEAR, "TechOrb", player.UserId, pos)
		local factor = Formulas.techFactor(data, orbs.tech) / orbs.tech.buff.orbs
		later(0.28, "orb", function()
			Hit.Hit(player, { r = 11, launch = 8, knock = 6 }, { origin = pos, dir = ctx.dir, center = pos }, base * factor, "Tech", { share = 0.3, id = "black_orbs" })
		end)
		if orbs.orbs <= 0 then
			buffs[player].BuffOrbs = nil
			player:SetAttribute("BuffOrbs", nil)
		end
	end
end

-- Mastery -------------------------------------------------------------------------------------------
local function train(player, data, tech)
	local m = data.mastery[tech.id]
	if not m then
		m = { level = 0, xp = 0 }
		data.mastery[tech.id] = m
	end
	if m.level >= Config.Mastery.max then
		return
	end
	m.xp += 1
	if m.xp >= Formulas.masteryNeed(m.level) then
		m.xp = 0
		m.level += 1
		S.Sync.Fx(player, "Mastery", tech.id, m.level)
	end
	S.Sync.MarkDirty(player)
end

-- Casting ---------------------------------------------------------------------------------------------
local run = {}

-- Damage over time on the targets it caught.
local function burn(player, tech, c, targets, once)
	local d = tech.dot
	local lit, count = {}, 0
	for _, t in ipairs(targets) do
		if not once[t.e] then
			once[t.e] = true
			lit[t.e] = t
			count += 1
		end
	end
	if count == 0 then
		return
	end
	for i = 1, d.ticks do
		later(i * d.every, tech.id, function()
			local rows, alive = {}, {}
			for _, t in ipairs(Hit.Targets(player)) do
				alive[t.e] = t
			end
			for e, t in pairs(table.clone(lit)) do
				if alive[e] then
					table.insert(rows, Hit.One(player, t, c.base * d.share, nil, nil, "Tech", d.share))
				else
					lit[e] = nil
					if d.spread and count < 12 then
						-- the fire jumps when its host falls
						for other, o in pairs(alive) do
							if not once[other] and Hit.Flat(other.pos - e.pos).Magnitude <= d.spread + other.radius then
								once[other] = true
								lit[other] = o
								count += 1
								S.Sync.Fx(player, "TechBurn", tech.id, o.titan and "titan" or other.id, (d.ticks - i) * d.every)
							end
						end
					end
				end
			end
			Hit.Report(player, "Tech", rows, d.share, tech.id)
		end)
	end
	for e, t in pairs(lit) do
		S.Sync.Fx(player, "TechBurn", tech.id, t.titan and "titan" or e.id, d.ticks * d.every)
	end
end

-- Fixed list of timed shapes.
function run.hits(player, tech, c)
	local burning = {}
	for _, h in ipairs(tech.hits) do
		later(h.t, tech.id, function()
			local struck = Hit.Hit(player, h, c, c.base * h.share, "Tech", { share = h.share, id = tech.id })
			c.landed(struck)
			if tech.dot then
				burn(player, tech, c, struck, burning)
			end
		end)
	end
end

-- Flies ahead until it touches someone or runs out of range, then bursts.
function run.projectile(player, tech, c)
	local p, b = tech.projectile, tech.burst
	local travelled = 4
	task.spawn(guard, tech.id, function()
		local pos = c.origin + c.dir * travelled
		while travelled < p.range do
			local size = p.radius + (p.grow or 0) * 0.4 * travelled / p.range
			local touched
			for _, t in ipairs(Hit.Targets(player)) do
				if Hit.Flat(t.e.pos - pos).Magnitude <= size + t.e.radius then
					touched = true
				end
			end
			if touched then
				break
			end
			local dt = task.wait(0.04)
			travelled = math.min(p.range, travelled + p.speed * dt)
			pos = c.origin + c.dir * travelled
		end
		if not player.Parent then
			return
		end
		S.Sync.FxAllNear(pos, NEAR, "TechBurst", player.UserId, tech.id, pos)
		local ctx = { origin = pos, dir = c.dir, center = pos }
		for i = 1, b.ticks do
			later((i - 1) * b.every, tech.id, function()
				c.landed(Hit.Hit(player, { r = b.r, pull = b.pull, stun = 0.2 }, ctx, c.base * b.share, "Tech", { share = b.share, id = tech.id }))
			end)
		end
		later(b.ticks * b.every, tech.id, function()
			local f = b.final
			c.landed(Hit.Hit(player, { r = b.r, knock = f.knock, launch = f.launch }, ctx, c.base * f.share, "Tech", { share = f.share, id = tech.id }))
		end)
	end)
end

-- Fireballs that curve onto foes in front of you.
function run.fan(player, tech, c)
	local f = tech.fan
	for i, pos in ipairs(c.points) do
		later(f.t + (i - 1) * f.step, tech.id, function()
			c.landed(Hit.Hit(player, { r = f.r, knock = 3 }, { origin = pos, dir = c.dir, center = pos }, c.base / f.n, "Tech", { share = 1 / f.n, id = tech.id }))
		end)
	end
end

-- A front that rolls forward and strikes each foe once.
function run.sweep(player, tech, c)
	local w = tech.sweep
	local once, burning = {}, {}
	local steps = math.max(4, math.floor(w.time / 0.07))
	for i = 1, steps do
		later(w.time * i / steps, tech.id, function()
			local reach = w.length * i / steps
			local struck = Hit.Hit(player, { line = reach, w = w.w, knock = w.knock, launch = w.launch }, c, c.base * w.share, "Tech", { once = once, share = w.share, id = tech.id })
			c.landed(struck)
			if tech.dot then
				burn(player, tech, c, struck, burning)
			end
		end)
	end
	if w.final then
		later(w.time + 0.05, tech.id, function()
			local f = w.final
			local pos = c.origin + c.dir * w.length
			c.landed(Hit.Hit(player, { r = f.r, knock = f.knock, launch = f.launch }, { origin = pos, dir = c.dir, center = pos }, c.base * f.share, "Tech", { share = f.share, id = tech.id }))
		end)
	end
end

function run.chain(player, tech, c)
	local ch = tech.chain
	local skip, from, points = {}, c.origin, { c.origin + Vector3.new(0, 3, 0) }
	local list = {}
	for i = 1, ch.jumps do
		local t = Hit.Nearest(player, from, i == 1 and ch.first or ch.range, skip)
		if not t then
			break
		end
		skip[t.e] = true
		from = t.e.pos
		table.insert(list, t)
		table.insert(points, t.e.pos)
	end
	if #list == 0 then
		table.insert(points, c.origin + c.dir * 22)
	end
	S.Sync.FxAllNear(c.origin, NEAR, "TechArc", player.UserId, tech.id, points)
	-- a lone target takes the arcs the others would have
	local each = ch.share * (#list == 1 and 1.6 or 1)
	for i, t in ipairs(list) do
		later((i - 1) * ch.every, tech.id, function()
			if not Hit.Live(player, t) then
				return
			end
			Hit.Report(player, "Tech", { Hit.One(player, t, c.base * each, { stun = ch.stun, knock = 2 }, c.origin, "Tech", each) }, each, tech.id)
			c.landed({ t })
		end)
	end
end

function run.prison(player, tech, c)
	local p = tech.prison
	local t = Hit.Nearest(player, c.origin, p.range)
	if not t then
		S.Sync.FxAllNear(c.origin, NEAR, "TechPrison", player.UserId, tech.id, c.origin + c.dir * 14, 3, 0.6)
		return
	end
	if t.duel then
		S.Duel.Stun(t.e, p.stun)
	elseif not t.titan then
		S.Stage.Stun(player, t.e, p.stun)
	end
	S.Sync.FxAllNear(c.origin, NEAR, "TechPrison", player.UserId, tech.id, t.e.pos, t.e.radius, p.ticks * p.every)
	local function tick(share, h)
		if Hit.Live(player, t) then
			Hit.Report(player, "Tech", { Hit.One(player, t, c.base * share, h, c.origin, "Tech", share) }, share, tech.id)
			c.landed({ t })
		end
	end
	for i = 1, p.ticks do
		later(i * p.every - 0.05, tech.id, tick, p.share)
	end
	later(p.ticks * p.every + 0.05, tech.id, tick, p.final, { knock = 8, launch = 8 })
end

function run.buff(player, tech, c)
	local b = tech.buff
	local seconds = b.seconds * (1 + 0.03 * Formulas.mastery(c.data, tech.id))
	setBuff(player, b.attr, seconds, tech, { orbs = b.orbs })
	if b.orbs then
		player:SetAttribute("Orbs", b.orbs)
	end
end

function run.wall(player, tech)
	setBuff(player, "BuffWall", tech.wall.seconds, tech)
end

function run.clones(player, tech, c)
	local k = tech.clones
	local ticks = math.floor(k.seconds / k.tick)
	for i = 1, ticks do
		for n = 1, k.count do
			later(i * k.tick + n * 0.12, tech.id, function()
				local hrp = S.Stage.RootOf(player)
				if not hrp or S.Ult.IsCasting(player) then
					return
				end
				local list = {}
				for _, t in ipairs(Hit.Targets(player)) do
					if Hit.Flat(t.e.pos - hrp.Position).Magnitude - t.e.radius <= k.range then
						table.insert(list, t)
					end
				end
				local t = list[(n - 1) % math.max(1, #list) + 1]
				if t then
					S.Sync.FxAllNear(hrp.Position, NEAR, "CloneStrike", player.UserId, n, t.e.pos, t.e.radius)
					Hit.Report(player, "Tech", { Hit.One(player, t, c.base * k.share, nil, nil, "Tech", k.share) }, k.share, tech.id)
				end
			end)
		end
	end
end

-- Where the fan's fireballs land: the foe nearest each ray, or empty ground at 70% range.
local function fanPoints(player, tech, c)
	local f = tech.fan
	local points = {}
	local base = math.atan2(c.dir.X, c.dir.Z)
	local targets = Hit.Targets(player)
	for i = 1, f.n do
		local a = base + math.rad((i - (f.n + 1) / 2) * f.spread / (f.n - 1))
		local d = Vector3.new(math.sin(a), 0, math.cos(a))
		local pos = c.origin + d * f.range * 0.7
		local best = f.range
		for _, t in ipairs(targets) do
			local off = Hit.Flat(t.e.pos - c.origin)
			if off.Magnitude < best and off.Magnitude > 0.5 and off.Unit:Dot(d) > 0.94 then
				best = off.Magnitude
				pos = Vector3.new(t.e.pos.X, c.origin.Y, t.e.pos.Z)
			end
		end
		points[i] = pos
	end
	return points
end

local function begin(player, tech, c, startPos)
	local hrp = S.Stage.RootOf(player)
	if not hrp or S.Ult.IsCasting(player) or not S.Data.Get(player) then
		return
	end
	if tech.still and Hit.Flat(hrp.Position - startPos).Magnitude > 3 then
		S.Sync.Toast(player, tech.name .. " was broken: stand still for " .. tech.charge .. " s", "bad")
		S.Sync.FxAllNear(hrp.Position, NEAR, "TechCancel", player.UserId, tech.id)
		cools[player][tech.id] = os.clock() + 2
		S.Sync.Fx(player, "TechCool", tech.id, 2)
		return
	end
	-- projectiles and thrown moves leave from where you stand now, as long as that is close by
	if not tech.aim then
		local now = Vector3.new(hrp.Position.X, c.origin.Y, hrp.Position.Z)
		local reach = (tech.dash or 0) + 8
		if Hit.Flat(now - c.origin).Magnitude <= reach and not tech.dash then
			c.origin = now
		elseif tech.dash then
			c.origin = c.origin + c.dir * tech.dash
		end
	end
	for kind, fn in pairs(run) do
		if tech[kind] then
			guard(tech.id, fn, player, tech, c)
		end
	end
end

function TechniqueService.IsBusy(player)
	return (busy[player] or 0) > os.clock()
end

function TechniqueService.Cast(player, slot, dir, aim)
	local data = S.Data.Get(player)
	local hrp = S.Stage.RootOf(player)
	if not data or not hrp or TechniqueService.IsBusy(player) then
		return
	end
	-- a guardian with techniques of its own answers in the place of what is equipped there
	local own, since = Moves.Skill(data.guardian, player:GetAttribute("GuardianStage") or 1, slot, S.Over.Is(player))
	if own == nil and not Config.SlotRebirth[slot] then
		return -- a slot that only some guardians have
	end
	if own == false then
		S.Sync.Toast(player, since and "That technique wakes at evolution " .. since or "Nothing answers", "bad")
		return
	end
	local id = own or data.techSlots[slot]
	local tech = id and Config.TechById[id]
	local session = S.Session[player]
	if not tech or tech.swap or not session or not own and not owns(player, data, id) then
		return
	end
	if not own and data.rebirths < Config.SlotRebirth[slot] and not (session.trial and session.trial[id]) then
		return
	end
	local now = os.clock()
	cools[player] = cools[player] or {}
	if (cools[player][id] or 0) > now and not session.noCooldown then
		return
	end
	local wait = Formulas.techCooldown(data, tech)
	if not S.Duel.Busy(player) then
		local full = wait
		if S.Loot.Soul(player, "seal") and rng:NextNumber() < 0.2 then
			wait = 0.4
			S.Sync.Fx(player, "SoulFx", "seal", hrp.Position)
		end
		if wait < full then
			S.Sync.Fx(player, "TechCool", id, wait)
		end
	end
	cools[player][id] = now + wait * 0.9
	busy[player] = now + tech.charge + 0.12

	local y = Hit.Floor(player.Character, hrp.Position)
	local origin = Vector3.new(hrp.Position.X, y, hrp.Position.Z)
	local paid = false
	local c = {
		data = data, origin = origin, dir = dir, base = math.max(1, data.chi) * Formulas.techFactor(data, tech) * Hit.Boost(player),
		landed = function(struck)
			if not paid and #struck > 0 then
				paid = true
				S.Ult.Add(player, Config.Ult.gain.tech)
				if tech.heal and not S.Duel.Busy(player) then
					local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
					if hum and hum.Health > 0 then
						hum.Health = math.min(hum.MaxHealth, hum.Health + hum.MaxHealth * tech.heal)
					end
				end
			end
		end,
	}
	if tech.aim then
		-- the aim point is clamped to the technique's range, whatever the client says
		local want = Hit.Sane(aim) and Hit.Flat(aim - origin) or dir * tech.maxRange * 0.5
		if want.Magnitude > tech.maxRange then
			want = want.Unit * tech.maxRange
		end
		c.center = origin + want
		c.origin = c.center
	end
	if tech.fan then
		c.points = fanPoints(player, tech, c)
	end
	if own and tech.safe then -- he is in the air, or outside of time
		local safe = tech.charge + tech.safe
		S.Stage.Safe(player, safe)
		S.Titan.Safe(player, safe)
		S.Duel.Safe(player, math.min(safe, 1.6))
	end
	train(player, data, tech)
	data.stats.techs = (data.stats.techs or 0) + 1
	S.Reward.AddProgress(player, "techs", 1)
	S.Sync.FxAllNear(hrp.Position, NEAR, "Tech", player.UserId, id, origin, dir, c.center, c.points)
	later(tech.charge, id, begin, player, tech, c, hrp.Position)
end

-- C: Log Swap. A log stays behind, you slip back, and nothing touches you for a moment.
function TechniqueService.Swap(player, dir)
	local data = S.Data.Get(player)
	local hrp = S.Stage.RootOf(player)
	local tech = Config.TechById.log_swap
	local session = S.Session[player]
	if not data or not hrp or not session then
		return
	end
	local now = os.clock()
	cools[player] = cools[player] or {}
	if (cools[player].log_swap or 0) > now and not session.noCooldown then
		return
	end
	cools[player].log_swap = now + tech.cooldown * 0.9
	local char = player.Character
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { char }
	local from = hrp.Position
	local back = -dir
	local reach = tech.back
	local wall = workspace:Raycast(from, back * (reach + 2), params)
	if wall then
		reach = math.max(0, wall.Distance - 2.5)
	end
	-- never swap out over open air
	while reach > 1 and not workspace:Raycast(from + back * reach + Vector3.new(0, 2, 0), Vector3.new(0, -14, 0), params) do
		reach -= 2
	end
	reach = math.max(0, reach)
	-- slipped away in the last moment: time stumbles, and the log is ready again at once
	if S.Stage.Threat(player, from, Config.Flash.window) then
		S.Stage.Flashed(player, from)
		cools[player].log_swap = now + 0.7
		S.Sync.Fx(player, "TechCool", "log_swap", 0.8)
	end
	if S.Loot.Soul(player, "moon") and not S.Duel.Busy(player) then
		later(0.45, "decoy", S.Loot.Blast, player, "moon", from - Vector3.new(0, 3, 0), 14, 4)
	end
	S.Stage.Safe(player, tech.safe)
	S.Titan.Safe(player, tech.safe)
	S.Duel.Safe(player, tech.safe)
	char:PivotTo(CFrame.lookAt(from + back * reach + Vector3.new(0, 0.5, 0), from + dir * 4 + Vector3.new(0, 0.5, 0)))
	hrp.AssemblyLinearVelocity = Vector3.zero
	data.stats.techs = (data.stats.techs or 0) + 1
	S.Reward.AddProgress(player, "techs", 1)
	S.Sync.FxAllNear(from, NEAR, "Swap", player.UserId, from, dir)
end

function TechniqueService.ResetCooldowns(player)
	cools[player] = {}
	S.Sync.Fx(player, "TechCool", "all", 0)
end

-- Learning -------------------------------------------------------------------------------------------
function TechniqueService.Learn(player, id)
	local data = S.Data.Get(player)
	local tech = type(id) == "string" and Config.TechById[id]
	if not tech or tech.source ~= "dojo" then
		return false, "That is not taught at the Dojo"
	end
	if data.techs[id] then
		return false, "You already know " .. tech.name
	end
	local before = Formulas.techBefore(tech)
	if before and not data.techs[before.id] then
		return false, "Learn " .. before.name .. " first"
	end
	if data.bestStage < tech.needBest then
		return false, "Clear island " .. tech.needBest .. " first"
	end
	if data.coins < tech.cost then
		return false, "Not enough Coins"
	end
	data.coins -= tech.cost
	data.techs[id] = true
	-- fill an empty slot straight away
	for _, slot in ipairs(Config.TechSlots) do
		if data.techSlots[slot] == "" and data.rebirths >= Config.SlotRebirth[slot] then
			data.techSlots[slot] = id
			break
		end
	end
	S.Sync.Fx(player, "TechLearned", id)
	S.Sync.MarkDirty(player)
	return true
end

function TechniqueService.Put(data, slot, id)
	for s, other in pairs(data.techSlots) do
		if other == id and s ~= slot then
			data.techSlots[s] = data.techSlots[slot] -- swap places
		end
	end
	data.techSlots[slot] = id
end

function TechniqueService.Equip(player, slot, id)
	local data = S.Data.Get(player)
	if type(slot) ~= "string" or not Config.SlotRebirth[slot] then
		return false, "Unknown slot"
	end
	if data.rebirths < Config.SlotRebirth[slot] then
		return false, "Slot " .. slot .. " opens at Rebirth " .. Config.SlotRebirth[slot]
	end
	if id == "" then
		data.techSlots[slot] = ""
	else
		local tech = type(id) == "string" and Config.TechById[id]
		if not tech or tech.swap or not owns(player, data, id) then
			return false, "You haven't learned that yet"
		end
		TechniqueService.Put(data, slot, id)
	end
	S.Sync.MarkDirty(player)
	return true
end

-- Spirit Eyes ------------------------------------------------------------------------------------------
function TechniqueService.GrantEye(player, data, id)
	local eye = Config.EyeById[id]
	if data.eyes[id] then
		data.relics += Config.EyeRoll.refund
		return false
	end
	data.eyes[id] = true
	if data.eye == "" or Config.EyeById[data.eye].mult < eye.mult then
		data.eye = id
	end
	return true
end

function TechniqueService.RandomEye()
	local total = 0
	for _, e in ipairs(Config.Eyes) do
		total += e.weight
	end
	local r = rng:NextNumber() * total
	for _, e in ipairs(Config.Eyes) do
		r -= e.weight
		if r <= 0 then
			return e.id
		end
	end
	return Config.Eyes[1].id
end

function TechniqueService.RollEye(player)
	local data = S.Data.Get(player)
	if data.relics < Config.EyeRoll.cost then
		return false, "Not enough Relics"
	end
	data.relics -= Config.EyeRoll.cost
	local id = TechniqueService.RandomEye()
	local new = TechniqueService.GrantEye(player, data, id)
	S.Sync.Fx(player, "EyeRoll", id, new)
	S.Sync.MarkDirty(player)
	return true
end

function TechniqueService.EquipEye(player, id)
	local data = S.Data.Get(player)
	if id ~= "" and not (type(id) == "string" and Config.EyeById[id] and data.eyes[id]) then
		return false, "You don't own that eye"
	end
	data.eye = data.eye == id and "" or id
	S.Sync.MarkDirty(player)
	return true
end

function TechniqueService.Start()
	Players.PlayerRemoving:Connect(function(player)
		cools[player] = nil
		busy[player] = nil
		buffs[player] = nil
	end)
end

return TechniqueService
