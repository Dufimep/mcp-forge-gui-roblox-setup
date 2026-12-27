-- ServerScriptService.Server.Services.StageService (ModuleScript)
-- Per-player stage runs. The server owns every enemy as plain data (position, health, attacks);
-- the owning client draws and animates them from the Motion stream.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Bosses = require(ReplicatedStorage.Shared.Bosses)
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local StageService = {}
local S, Kit
local runs = {}
local rng = Random.new()
local R = Config.Map.islandRadius
local KO_TIME = 8
local TOGETHER = 8 -- foes on the field at once; the rest of a wave waits its turn
local C = Config.Combatants

local centers, pads, entries = {}, {}, {}
for i = 1, #Config.Stages do
	centers[i] = Config.StageCenter(i)
	pads[i] = Config.StagePad(i)
	entries[i] = Config.StageEntry(i)
end

function StageService.Init(services)
	S = services
	Kit = services.Kit
end

local function flat(v)
	return Vector3.new(v.X, 0, v.Z)
end

local function rootOf(player)
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if hum and hrp and hum.Health > 0 then
		return hrp, hum
	end
	return nil
end
StageService.RootOf = rootOf

function StageService.InRun(player)
	return runs[player] ~= nil
end
function StageService.RunOf(player)
	return runs[player]
end
function StageService.Teleport(player, cf)
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if hrp then
		hrp.Anchored = false
		hrp.AssemblyLinearVelocity = Vector3.zero
		char:PivotTo(cf)
		S.Sync.Fx(player, "Face", cf.LookVector)
	end
end

function StageService.ToHub(player)
	local jitter = Vector3.new(rng:NextNumber(-8, 8), 0, rng:NextNumber(-4, 4))
	StageService.Teleport(player, Config.HubSpawn + jitter)
end

-- To the Quiet Garden, where resting trains you.
function StageService.ToRest(player)
	local map = workspace:FindFirstChild("Map")
	local zone = map and map:FindFirstChild("Garden") and map.Garden:FindFirstChild("Zone")
	if not zone or S.Titan.IsFighter(player) or S.Duel.Busy(player) then
		return false, "Not right now"
	end
	if runs[player] then
		StageService.EndRun(player, "claim")
	end
	local at = zone.Position + Vector3.new(rng:NextNumber(-7, 7), -1.5, rng:NextNumber(-7, 7))
	StageService.Teleport(player, CFrame.lookAt(at, at + Vector3.new(at.X, 0, at.Z))) -- towards the trees, the open side behind you
	return true
end

-- Health and speed from upgrades.
function StageService.Refresh(player)
	local data = S.Data.Get(player)
	local _, hum = rootOf(player)
	if data and hum then
		local max = math.max(20, Formulas.maxHealth(data))
		local ratio = hum.Health / math.max(1, hum.MaxHealth)
		hum.MaxHealth = max
		hum.Health = max * ratio
		local session = S.Session[player]
		local bonus = S.Tech.SpeedBoost(player) + (S.Ult.InBeast(player) and Config.BeastMode.speed or 0) + S.Wrath.Speed(player) + S.Over.Speed(player)
		hum.WalkSpeed = session and session.speed or math.max(10, Formulas.walkSpeed(data) + bonus)
		hum.UseJumpPower = true
		hum.JumpPower = 54
	end
end

-- The field ---------------------------------------------------------------------------------------------
-- What a party shares: the island, its foes, waves, boss and marked ground. Each of them still has a run of their own
-- (Style, Second Wind, what they earned, whether they are down). A run hands every question about the field on to it.
local PARTY = Config.Party
local fields = {}
local SHARED = {}
for _, k in ipairs({ "stage", "center", "dir", "enemies", "queue", "pending", "waves", "wave", "waveCount", "left", "total", "sent", "waveSize", "nextId", "hit", "hard", "elites", "turn", "power", "rec", "zone",
	"world", "ctx", "ground", "brain", "sendAt", "landAt", "breather", "sendPacket", "sandbox", "members", "allDealt", "hurtIds",
	"foes", "advised", "lordHit" }) do
	SHARED[k] = true
end
local RunMeta = {
	__index = function(run, k)
		local f = rawget(run, "field")
		if k == "state" then
			return rawget(run, "ko") and "down" or f.state
		end
		return SHARED[k] and f[k] or nil
	end,
	__newindex = function(run, k, v)
		if k == "state" then
			if v == "down" then
				rawset(run, "ko", true)
			else
				rawset(run, "ko", nil)
				run.field.state = v
			end
		elseif SHARED[k] then
			run.field[k] = v
		else
			rawset(run, k, v)
		end
	end,
}

-- Everyone on this field, with their own run.
local function each(run, fn)
	for _, m in ipairs(table.clone(run.members)) do
		local r = runs[m]
		if r and r.field == run.field then
			fn(m, r)
		end
	end
end
local function say(run, kind, ...)
	for _, m in ipairs(run.members) do
		S.Sync.Fx(m, kind, ...)
	end
end
local function standing(run)
	local list = {}
	each(run, function(m, r)
		local hrp = not r.ko and rootOf(m)
		if hrp then
			table.insert(list, { player = m, run = r, hrp = hrp })
		end
	end)
	return list
end
local function crowd(n)
	return 1 + PARTY.hp * (n - 1)
end

local function sendState(player, run, extra)
	if player:GetAttribute("Island") ~= run.stage and not run.sandbox then
		player:SetAttribute("Island", run.stage)
	end
	S.Sync.Fx(player, "Stage", {
		stage = run.stage, state = run.state == "won" and "fight" or run.state, left = run.left, total = run.total, wave = run.wave, waves = run.waveCount,
		best = run.best, first = run.first, extra = extra, party = #run.members > 1 and #run.members or nil,
	})
end
local function tellState(run, extra)
	each(run, function(m, r)
		sendState(m, r, extra)
	end)
end

local function clearEnemies(run)
	run.enemies = {}
	run.queue = {}
	run.pending = {}
	run.brain = nil
	run.ground:clear()
	say(run, "EnemyClear")
end

-- Style -------------------------------------------------------------------------------------------
local function addStyle(player, run, points)
	run.style = math.clamp(run.style + points, 0, 100)
	local rank = Config.StyleRank(run.style)
	local v = math.floor(run.style + 0.5)
	if player:GetAttribute("Style") ~= v then
		player:SetAttribute("Style", v)
	end
	if rank ~= run.rank then
		run.rank = rank
		local data = S.Data.Get(player)
		if data and rank > data.stats.style then
			data.stats.style = rank
			S.Sync.MarkDirty(player)
		end
	end
end
function StageService.StyleRank(player)
	local run = runs[player]
	return run and run.rank or 1
end

-- Every confirmed hit of a move: Style, and the strike-counting souls.
function StageService.Landed(player, action, id)
	local run = runs[player]
	if not run or run.sandbox or run.state ~= "fight" then
		return
	end
	run.lastHit = os.clock()
	local key = action == "M1" and "M1" or action .. tostring(id or "")
	local gain = Config.Style.hit
	-- a move you have not used for a while is worth more than the same one again
	if not run.used[key] or os.clock() - run.used[key] > 6 then
		gain += Config.Style.fresh
	end
	run.used[key] = os.clock()
	addStyle(player, run, gain)
end

-- Damage a foe of this strength does to this player: 1 at the advised Chi, less for whoever trained, more for the bold.
local function hitRatio(player, advised)
	local data = S.Data.Get(player)
	return math.clamp((advised / math.max(1, data.chi)) ^ 0.4, 0.5, 1.8)
end

-- Runs ------------------------------------------------------------------------------------------
local function pickAffix(island)
	local total = 0
	for _, id in ipairs(Config.AffixOrder) do
		total += island >= (Config.Affixes[id].from or 1) and Config.Affixes[id].weight or 0
	end
	local x = rng:NextNumber() * total
	for _, id in ipairs(Config.AffixOrder) do
		local a = Config.Affixes[id]
		if island >= (a.from or 1) then
			x -= a.weight
			if x <= 0 then
				return id
			end
		end
	end
	return "giant"
end

-- opts: boss, elite (trait), lucky, image, add, share (of the usual health)
local function spawnEnemy(run, kind, pos, opts)
	opts = opts or {}
	local base = Config.Enemies[kind]
	local id = run.nextId
	run.nextId += 1
	local trait = opts.elite and Config.Affixes[opts.elite]
	local size = trait and trait.size or 1
	local body = Config.Bodies[kind]
	local hp = run.rec * (opts.boss and C.bossHp * run.foes.lord or (opts.image and C.hpFactor * 1.5 or C.hpFactor) * run.foes.hp) * (body and body[1] or 1) * (opts.share or 1) * (trait and trait.hp or 1) * (opts.lucky and Config.Lucky.hp or 1) * crowd(#run.members)
	local e = {
		id = id, kind = kind, def = base, pos = pos, yaw = 0, hp = hp, max = hp, radius = base.radius * size, boss = opts.boss, elite = opts.elite, trait = trait, lucky = opts.lucky,
		image = opts.image, add = opts.add, cool = rng:NextNumber(0.7, 1.7), speed = base.speed * rng:NextNumber(1, 1.16) * (trait and trait.speed or 1) * (opts.lucky and Config.Lucky.speed or 1), y = 0,
		role = Config.Roles[kind] or "claw", brk = 0, brkMax = opts.boss and Config.Break.boss or trait and Config.Elite.brk or nil, born = os.clock(), hit = (trait and trait.hit or 1) * (body and body[2] or 1),
	}
	if opts.lucky then
		e.gone = os.clock() + Config.Lucky.seconds
	end
	run.enemies[id] = e
	say(run, "EnemySpawn", { id = id, kind = kind, pos = pos, hp = hp, max = hp, boss = opts.boss, elite = opts.elite, lucky = opts.lucky, image = opts.image, brk = e.brkMax ~= nil })
	return e
end

local function counted(e)
	return not e.lucky and not e.image and not e.add
end

-- Somewhere on the ring, away from whoever stands there.
local function gateSpot(run, n, of)
	local first = standing(run)[1]
	local hrp = first and first.hrp
	local to = hrp and flat(run.center - hrp.Position) or Vector3.zero
	local face = to.Magnitude > 4 and math.atan2(to.Z, to.X) or run.turn
	local a = face + (of > 1 and (n - (of + 1) / 2) / of * 4.2 or 0) + rng:NextNumber(-0.12, 0.12)
	local r = R * (0.52 + 0.22 * (n % 2))
	return run.center + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)
end

local function startBoss(run, kind)
	local dir = run.dir
	local e = spawnEnemy(run, kind, run.center + dir * 24, { boss = true })
	local ctx = run.ctx
	run.brain = Kit.Brain(e, kind, ctx, run.ground, run.hard)
	-- the entrance: long the first time you meet it, short afterwards
	local long = false
	each(run, function(m)
		local session = S.Session[m]
		if session then
			session.met = session.met or {}
			long = long or not session.met[kind]
			session.met[kind] = true
		end
	end)
	local hold = Bosses.Show[long and "intro" or "short"]
	e.guard, e.frozen = os.clock() + hold, os.clock() + hold
	run.brain.nextAt = os.clock() + hold + 0.5
	each(run, function(_, r)
		r.safeUntil = math.max(r.safeUntil or 0, os.clock() + hold)
	end)
	say(run, "BossIntro", e.id, kind, long, hold)
	return e
end

-- A wave is over: Coins, Chi and ores for everyone who fought it, more with every wave; the last one opens the island's chest.
local function wavePaid(run, last)
	local n = run.wave
	each(run, function(m, r)
		local data = S.Data.Get(m)
		if r.ko or not data or #run.members > 1 and r.dealt < run.allDealt * PARTY.least then
			return
		end
		local w = C.wave
		local coins = math.floor(Formulas.stageCoins(run.world, run.stage) * (S.Live.Event().coins or 1) * (w.coins + w.more * (n - 1)) * Formulas.coinMult(data))
		data.coins += coins
		data.stats.coinsEarned += coins
		local chi = S.Progression.GetBreakdown(m, data).total * w.chi * n
		S.Progression.AddChi(m, data, chi)
		S.Reward.AddProgress(m, "waves", 1)
		local mats = S.Forge.Wave(m, run, n, last)
		S.Sync.Fx(m, "WavePaid", { n = n, last = last or nil, coins = coins, chi = chi, mats = mats })
		S.Sync.MarkDirty(m)
	end)
end

-- Sends the next wave on its way. Foes step out of rifts a moment after these open.
local function nextWave(run)
	run.wave += 1
	local w = run.waves[run.wave]
	local mobs = run.zone.mobs
	run.turn = rng:NextNumber(0, 6.28)
	local list = {}
	for n = 1, w.n do
		local elite = run.stage > 1 and rng:NextNumber() < run.elites and pickAffix(run.stage) or nil
		-- beyond the Gate every sixth foe is a guest from an earlier realm
		local kind = mobs[(n % #mobs) + 1]
		if run.zone.hazard and n % 6 == 0 then
			local from = Config.Zones[rng:NextInteger(1, run.stage // 3)] or run.zone
			kind = from.mobs[rng:NextInteger(1, #from.mobs)]
		end
		table.insert(list, { kind = kind, elite = elite })
	end
	if w.elite then
		list[1] = { kind = mobs[2], elite = pickAffix(run.stage) }
	end
	local koi = false
	each(run, function(m)
		koi = koi or S.Loot.Soul(m, "koi")
	end)
	if run.stage > 1 and rng:NextNumber() < Config.Lucky.chance * (koi and 2 or 1) * (S.Live.Event().lucky or 1) then
		table.insert(list, { kind = "tanuki", lucky = true })
	end
	run.queue = list
	run.waveSize = #list
	run.sent = 0
	if w.boss then
		startBoss(run, w.boss)
	end
	tellState(run, run.wave > 1 and "wave" or "start")
end

-- waves: list of { n = foes, boss = kind, elite = true }
function StageService.Begin(run, waves)
	run.field.state = "fight"
	run.allDealt = 0
	each(run, function(_, r)
		r.away, r.crane, r.dealt = 0, nil, 0
	end)
	clearEnemies(run)
	run.waves, run.wave, run.waveCount = waves, 0, #waves
	run.total = 0
	for _, w in ipairs(waves) do
		run.total += w.n + (w.boss and 1 or 0)
	end
	run.left = run.total
	nextWave(run)
end

local function contextOf(run)
	return {
		center = run.center, radius = R, y = run.center.Y,
		send = function(kind, ...)
			say(run, kind, ...)
		end,
		marks = function()
			local list = {}
			for _, f in ipairs(run.field.state == "fight" and standing(run) or {}) do
				table.insert(list, { key = f.player, pos = f.hrp.Position, vel = f.hrp.AssemblyLinearVelocity })
			end
			return list
		end,
		-- what a blow does depends on who it finds
		hurt = function(player, share, z)
			StageService.HurtPlayer(player, (z.flat or C.bossHit * share * run.lordHit) * hitRatio(player, run.advised), z.from or run.brain and run.brain.e)
		end,
		adds = function(n)
			local mobs = run.zone.mobs
			for i = 1, n do
				spawnEnemy(run, mobs[i % #mobs + 1], gateSpot(run, i, n), { add = true, share = 0.5 })
			end
		end,
		images = function(n)
			local e = run.brain and run.brain.e
			for i = 1, n do
				if e then
					spawnEnemy(run, e.kind, gateSpot(run, i, n), { image = true })
				end
			end
		end,
		turned = function(phase, p)
			local e = run.brain.e
			for _, o in pairs(run.enemies) do
				o.frozen = math.max(o.frozen or 0, os.clock() + Bosses.Show.phase)
				o.wind = nil
			end
			each(run, function(m, r)
				r.safeUntil = math.max(r.safeUntil or 0, os.clock() + Bosses.Show.phase + 0.4)
				S.Ult.Add(m, 12)
			end)
			say(run, "BossPhase", e.id, e.kind, phase, p.name, p.line)
		end,
	}
end

-- One player's own part in a field.
local function enter(player, field)
	local run = setmetatable({ field = field, first = 0, best = -1, away = 0, style = 0, rank = 1, used = {}, bonus = 0, parries = 0, dealt = 0 }, RunMeta)
	table.insert(field.members, player)
	fields[field] = run
	runs[player] = run
	player:SetAttribute("Style", 0)
	return run
end

-- More hands, tougher foes: whoever comes or goes changes what is left to beat, never by how much of it is done.
local function rescale(run, before)
	local k = crowd(math.max(1, #run.members)) / crowd(math.max(1, before))
	if k == 1 or run.sandbox then
		return
	end
	for _, e in pairs(run.enemies) do
		e.hp *= k
		e.max *= k
		run.hurtIds[e.id] = true
	end
end

-- An empty run around a middle point.
function StageService.NewRun(player, center)
	local run = enter(player, {
		stage = 99, state = "fight", center = center, dir = Vector3.new(0, 0, -1), enemies = {}, queue = {}, pending = {}, waves = {}, wave = 0, waveCount = 0, left = 0, total = 0, sent = 0,
		nextId = 1, hit = 1, lordHit = 1, advised = 1, foes = Config.FoesBeyond, hard = 1, elites = 0, turn = 0, power = 1, rec = 1, zone = Config.Zones[1], world = 1, members = {}, allDealt = 0, hurtIds = {},
	})
	run.ctx = contextOf(run)
	run.ground = Kit.Zones(run.ctx)
	return run
end

local function startStage(run, index)
	-- nobody is carried into a realm they have not opened themselves
	local zone = Config.Stages[index].zone
	each(run, function(m)
		if #run.members > 1 and not Formulas.zoneUnlocked(S.Data.Get(m), zone) then
			StageService.Stay(m, zone)
		end
	end)
	if #run.members == 0 then
		return
	end
	local stage = Config.Stages[index]
	run.stage = index
	run.center, run.dir = centers[index], Config.StageDir(index)
	run.ctx.center, run.ctx.y = run.center, run.center.Y
	local tier = run.world
	run.rec, run.zone, run.power = Formulas.stageRec(tier, index), Config.Zones[stage.zone], index + #Config.Stages * (tier - 1)
	run.foes, run.advised = Formulas.foes(tier, index), Formulas.advised(tier, index)
	local climb = 1 + C.hitPerStage * (index - 1 + 4 * (tier - 1))
	run.hit, run.lordHit = climb * run.foes.hit, climb * run.foes.lordHit
	run.elites = (Config.Elite.chance + 0.006 * index) * (1 + Config.World.elites * (tier - 1)) * (S.Live.Event().elites or 1)
	run.hard = 1 + math.min(0.7, Config.World.quick * (tier - 1))
	StageService.Begin(run, stage.waves)
	each(run, function(m)
		if S.Data.Get(m).chi < run.advised * 0.4 and stage.boss then
			S.Sync.Toast(m, "Far stronger than you. Dodge, parry, or train first", "bad")
		end
	end)
end

-- What an island pays in the World Tier of this run, with the event of the week.
local function islandCoins(run, index)
	return Formulas.stageCoins(run.world, index) * (S.Live.Event().coins or 1)
end

local function payout(player, run, share)
	local data = S.Data.Get(player)
	if not data or run.best < run.first then
		return 0
	end
	local amount = math.floor(islandCoins(run, run.best) * Formulas.coinMult(data) * share * (1 + run.bonus))
	if amount > 0 then
		data.coins += amount
		data.stats.coinsEarned += amount
	end
	return amount
end

local tellDown
local function leaveField(player, run)
	runs[player] = nil
	player:SetAttribute("Down", nil)
	local before = #run.members
	local i = table.find(run.members, player)
	if i then
		table.remove(run.members, i)
	end
	if #run.members == 0 then
		fields[run.field] = nil
		return
	end
	fields[run.field] = runs[run.members[1]]
	rescale(run, before)
	tellState(run)
	tellDown(run)
end

local function endRun(player, reason)
	local run = runs[player]
	if not run then
		return
	end
	leaveField(player, run)
	player:SetAttribute("Style", nil)
	player:SetAttribute("Island", nil)
	local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if hrp then
		hrp.Anchored = false
	end
	S.Sync.Fx(player, "EnemyClear")
	local share = reason == "claim" and 1 or (reason == "fall" and Config.DeathShare or 0)
	local amount = payout(player, run, share)
	S.Sync.Fx(player, "RunEnd", { reason = reason, coins = amount, best = run.best })
	S.Sync.MarkDirty(player)
end
StageService.EndRun = endRun

-- What an island won means for one of those who won it.
local function wonBy(player, run)
	run.bonus = select(2, Config.StyleRank(run.style)).bonus + PARTY.bonus * (#run.members - 1)
	local data = S.Data.Get(player)
	local _, hum = rootOf(player)
	if hum then
		hum.Health = math.min(hum.MaxHealth, hum.Health + hum.MaxHealth * 0.4)
	end
	-- being there is not enough: an island counts for those who did their part
	if #run.members > 1 and run.dealt < run.allDealt * PARTY.least then
		run.joined = true -- islands count one after the other
		sendState(player, run, { clear = true, pay = run.best >= run.first and math.floor(islandCoins(run, run.best) * Formulas.coinMult(data) * (1 + run.bonus)) or 0, newBest = false, rank = run.rank, bonus = run.bonus, idle = true })
		return
	end
	run.best = math.max(run.best, run.stage)
	data.stats.stages += 1
	S.Reward.AddProgress(player, "stages", 1)
	if #run.members > 1 then
		S.Reward.AddProgress(player, "party", 1)
	end
	S.Reward.Road(player)
	local newBest = run.world == 1 and run.stage > data.bestStage and (not run.joined or run.stage == data.bestStage + 1)
	if newBest then
		data.bestStage = run.stage
		S.Gate.Give(data, Config.Gate.island)
		if run.stage % 3 == 0 then
			-- a realm lord's first fall: a mark for ever, and Moon Pearls
			S.Gate.Give(data, Config.Gate.lord)
			S.Sync.Fx(player, "RealmMark", run.stage / 3, Config.Gate.lord)
			if Config.Zones[run.stage / 3 + 1] then
				S.Sync.Fx(player, "RealmUnlocked", run.stage / 3 + 1)
			end
		end
	end
	local pay = math.floor(islandCoins(run, run.best) * Formulas.coinMult(data) * (1 + run.bonus))
	sendState(player, run, { clear = true, pay = pay, newBest = newBest, rank = run.rank, bonus = run.bonus })
	if run.stage % 3 == 0 and run.stage <= #Config.Stages then
		S.Live.RealmBoss(player, run.stage / 3, run.world)
	end
	S.Sync.MarkDirty(player)
end

local getUp
local function stageCleared(run)
	run.ground:clear()
	run.field.state = "cleared"
	each(run, function(m, r)
		if r.ko then -- the fight is over: whoever lay down gets up again
			r.ko = nil
			getUp(m, r)
			S.Sync.Fx(m, "Lifted")
		end
	end)
	each(run, wonBy)
end

local function startRun(player, index)
	local run = StageService.NewRun(player, centers[index])
	run.first, run.best, run.secondWind = index, index - 1, true
	run.world = Formulas.world(S.Data.Get(player))
	startStage(run, index)
	S.Party.SetOut(player, index)
end

-- Knock-out -----------------------------------------------------------------------------------------
local function knockOut(player, run)
	if run.state == "down" then
		return
	end
	local hrp, hum = rootOf(player)
	-- things that will not let you fall
	if not run.crane and S.Loot.Soul(player, "crane") then
		run.crane = true
		hum.Health = hum.MaxHealth * 0.4
		run.safeUntil = os.clock() + 1.5
		S.Sync.Fx(player, "Saved", "Crane's Promise")
		return
	end
	addStyle(player, run, -100)
	run.state = "down"
	player:SetAttribute("Down", true)
	run.koAt, run.koTime = os.clock(), KO_TIME
	if hrp then
		hum.Health = 1
		hrp.Anchored = true
	end
	local data = S.Data.Get(player)
	local consolation = run.best >= run.first and math.floor(islandCoins(run, run.best) * Formulas.coinMult(data) * Config.DeathShare) or 0
	run.fallen = { rec = run.advised, wind = run.secondWind, coins = consolation, weak = data.chi < run.advised * 0.7 }
	tellDown(run)
end

-- Tells everyone who is down what they can hope for: a friend who still stands may lift them up; if nobody does, the
-- choice is the same as alone.
function tellDown(run)
	local up = #standing(run) > 0
	each(run, function(m, r)
		if r.ko and r.fallen and r.fallen.party ~= up then
			r.koAt, r.koTime, r.lift = os.clock(), up and PARTY.wait or KO_TIME, 0
			r.fallen.party, r.fallen.time, r.fallen.wind = up, r.koTime, r.secondWind
			S.Sync.Fx(m, "KnockOut", r.fallen)
		end
	end)
end

function getUp(player, run)
	local hrp, hum = rootOf(player)
	if hrp then
		hrp.Anchored = false
		hum.Health = hum.MaxHealth
	end
	run.fallen = nil
	player:SetAttribute("Down", nil)
	run.safeUntil = os.clock() + 2
end

-- A friend beside you for a moment, and you stand again.
local function lifting(player, run, dt)
	local hrp = rootOf(player)
	local near
	for _, f in ipairs(hrp and standing(run) or {}) do
		if flat(f.hrp.Position - hrp.Position).Magnitude < PARTY.reach then
			near = f
		end
	end
	local helper = near and near.player
	if helper ~= run.helper then
		if run.helper and run.helper.Parent then
			S.Sync.Fx(run.helper, "Lift")
		end
		run.helper, run.lift = helper, 0
		S.Sync.Fx(player, "Lift", helper and PARTY.lift, helper and helper.DisplayName)
		if helper then
			S.Sync.Fx(helper, "Lift", PARTY.lift, player.DisplayName, true)
		end
	end
	run.lift = near and (run.lift or 0) + dt or 0
	if near and run.lift >= PARTY.lift then
		run.ko, run.lift, run.helper = nil, 0, nil
		getUp(player, run)
		local _, hum = rootOf(player)
		if hum then
			hum.Health = hum.MaxHealth * PARTY.health
		end
		S.Sync.Fx(player, "Lifted", near.player.DisplayName)
		S.Sync.Fx(near.player, "LiftedUp", player.DisplayName)
		S.Ult.Add(near.player, 10)
		sendState(player, run)
		tellDown(run)
	end
end

function StageService.ToEntry(player, run)
	local at = entries[run.stage]
	StageService.Teleport(player, CFrame.lookAt(at + Vector3.new(0, 4, 0), run.center + Vector3.new(0, 4, 0)))
end

function StageService.KnockChoice(player, choice)
	local run = runs[player]
	if not run or run.state ~= "down" then
		return false
	end
	if choice == "wind" then
		if not run.secondWind then
			return false, "Second Wind already used this run"
		end
		run.secondWind = false
		if #standing(run) == 0 then -- nobody was up: what was marked meanwhile is over
			run.ground:clear()
		end
		run.ko = nil
		getUp(player, run)
		sendState(player, run)
		tellDown(run)
	elseif choice == "retry" then
		if #standing(run) > 0 then
			return false, "Your party is still fighting"
		end
		each(run, function(m, r)
			r.ko = nil
			getUp(m, r)
			StageService.ToEntry(m, r)
			if m ~= player then
				S.Sync.Fx(m, "Lifted")
			end
		end)
		startStage(run, run.stage)
	else
		local _, hum = rootOf(player)
		if hum then
			hum.Health = hum.MaxHealth
		end
		endRun(player, "fall")
		StageService.ToHub(player)
	end
	return true
end

-- Ultimates: hold every enemy still, keep the caster safe, and shove what survives.
function StageService.Freeze(player, seconds)
	local run = runs[player]
	if run then
		local untilT = os.clock() + seconds
		for _, e in pairs(run.enemies) do
			e.frozen = math.max(e.frozen or 0, untilT)
			e.wind = nil
		end
		-- marked ground waits as long as the foes do
		for _, z in ipairs(run.ground.list) do
			z.at += seconds
		end
		if #run.ground.list > 0 then
			say(run, "ZonesHold", seconds)
		end
	end
end

function StageService.Safe(player, seconds)
	local run = runs[player]
	if run then
		run.safeUntil = math.max(run.safeUntil or 0, os.clock() + seconds)
	end
end

function StageService.Push(player, e, center, h)
	local run = runs[player]
	if not run or not run.enemies[e.id] then
		return
	end
	local weight = e.boss and 0.12 or e.elite and 0.4 or 1
	local off = flat(e.pos - center)
	if not e.leap then
		if h.pull and off.Magnitude > 3 then
			e.pos -= off.Unit * math.min(h.pull * weight, off.Magnitude - 2)
		end
		if h.knock then
			local dir = off.Magnitude > 0.5 and off.Unit or Vector3.new(0, 0, -1)
			e.pos += dir * h.knock * weight
		end
	end
	local heavy = e.boss or e.elite == "giant"
	if h.lift and not heavy and not e.leap then
		-- held in the air for as long as the stun lasts
		e.air = { t = os.clock(), len = h.stun or 1, h = h.lift, hold = true }
	elseif h.launch and not heavy and not e.leap then
		e.air = { t = os.clock(), len = 0.35 + h.launch * 0.03, h = h.launch }
	end
	local out = flat(e.pos - run.center)
	if out.Magnitude > R - 5 then
		local p = run.center + out.Unit * (R - 5)
		e.pos = Vector3.new(p.X, e.pos.Y, p.Z)
	end
end

-- Techniques: stop an enemy for a moment. Bosses shrug it off, elites most of it: only a Break holds them.
function StageService.Stun(player, e, seconds)
	local run = runs[player]
	if run and run.enemies[e.id] and not e.boss then
		e.frozen = math.max(e.frozen or 0, os.clock() + seconds * (e.elite and 0.4 or 1))
		e.wind = nil
	end
end

-- Break -------------------------------------------------------------------------------------------------
function StageService.Stagger(player, e, points)
	local run = runs[player]
	local now = os.clock()
	if not run or not e.brkMax or run.enemies[e.id] ~= e or now < (e.broken or 0) or now < (e.guard or 0) or now < (e.hidden or 0) then
		return
	end
	e.brk += points * (1 + S.Loot.Mods(player).brk)
	if e.brk < e.brkMax then
		return
	end
	e.brk = 0
	e.brkMax *= Config.Break.grow
	local seconds = Config.Break.seconds * (e.boss and 1 or 0.8)
	if e.boss and run.brain then
		run.brain:cancel()
		run.brain.nextAt = now + seconds + 0.6
	end
	e.broken = now + seconds
	e.frozen = math.max(e.frozen or 0, e.broken)
	e.wind, e.leap, e.y = nil, nil, 0
	addStyle(player, run, Config.Style.breaks)
	local data = S.Data.Get(player)
	data.stats.breaks += 1
	each(run, function(m)
		S.Ult.Add(m, 8)
	end)
	say(run, "Break", e.id, seconds)
end

-- Perfect timing ---------------------------------------------------------------------------------------------
-- A blow is about to land on this spot: seconds left, or nil.
function StageService.Threat(player, pos, within)
	local run = runs[player]
	if not run or run.state ~= "fight" or run.sandbox then
		return nil
	end
	local best = run.ground:threat(pos, within)
	local now = os.clock()
	for _, e in pairs(run.enemies) do
		if e.wind and e.wind - now <= within and e.wind > now and flat(pos - e.pos).Magnitude <= e.radius + 7 then
			best = math.min(best or 9, e.wind - now)
		end
	end
	return best
end

function StageService.Flashed(player, pos)
	local run = runs[player]
	if not run then
		return
	end
	local untilT = os.clock() + Config.Flash.slow
	for _, e in pairs(run.enemies) do
		e.frozen = math.max(e.frozen or 0, untilT)
		e.wind = nil
	end
	if run.brain then
		StageService.Stagger(player, run.brain.e, Config.Break.flash)
	end
	addStyle(player, run, Config.Style.flash)
	S.Ult.Add(player, Config.Flash.spirit)
	S.Data.Get(player).stats.flashes += 1
	S.Sync.Fx(player, "FlashStep", pos)
end

-- Server-side damage to a player; never kills, it knocks out instead.
function StageService.HurtPlayer(player, amount, from)
	local run = runs[player]
	local hrp, hum = rootOf(player)
	if not hrp or not run or run.state ~= "fight" or (run.safeUntil or 0) > os.clock() or S.Admin.IsGod(player) then
		return
	end
	if S.Combat.Parry(player) then
		addStyle(player, run, Config.Style.parry)
		S.Ult.Add(player, Config.Parry.spirit)
		S.Data.Get(player).stats.parries += 1
		run.safeUntil = os.clock() + 0.35
		if from and run.enemies[from.id] == from then
			if from.brkMax then
				StageService.Stagger(player, from, Config.Break.parry)
			else
				from.frozen = os.clock() + Config.Parry.stun
				from.wind = nil
			end
		end
		S.Sync.Fx(player, "Parry", from and from.pos)
		if S.Loot.Soul(player, "sun") then
			S.Loot.Blast(player, "sun", hrp.Position - Vector3.new(0, 3, 0), 17, 5)
		end
		return
	end
	S.Ult.Add(player, Config.Ult.gain.hurt)
	amount = S.Combat.Guard(player, amount) * (1 - S.Loot.Mods(player).guard)
	if S.Over.Undo(player, amount) then
		run.safeUntil = math.max(run.safeUntil or 0, os.clock() + 1)
		return
	end
	if run.gentle then -- whoever is learning never falls
		amount = math.clamp(hum.Health - hum.MaxHealth * 0.25, 0, amount)
	end
	addStyle(player, run, -Config.Style.hurt * math.clamp(amount / hum.MaxHealth * 4, 0.35, 1))
	if from and from.elite == "vampire" and run.enemies[from.id] == from then
		from.hp = math.min(from.max, from.hp + from.max * 0.12)
		say(run, "EnemyHp", from.id, from.hp, true)
	end
	if hum.Health - amount <= 0 then
		knockOut(player, run)
	else
		hum.Health -= amount
		S.Sync.Fx(player, "Hurt", amount)
	end
end

-- Combat interface ------------------------------------------------------------------------------------
function StageService.Targets(player)
	local run = runs[player]
	local list = {}
	if run and run.state == "fight" then
		local now = os.clock()
		for _, e in pairs(run.enemies) do
			if now >= (e.hidden or 0) then
				table.insert(list, e)
			end
		end
	end
	return list
end

-- What one of the party earns for a fallen foe.
local function earn(player, run, e, extra)
	-- the longer it stood, the more it was worth
	local heft = not (e.boss or e.add) and math.clamp((e.max / (run.rec * C.hpFactor * run.foes.hp * crowd(#run.members))) ^ C.heft.pow, 1, C.heft.most) or 1
	extra *= heft
	local data = S.Data.Get(player)
	S.Ult.Add(player, e.boss and Config.Ult.gain.boss or Config.Ult.gain.kill)
	data.stats.kills += 1
	S.Reward.AddProgress(player, "kills", 1)
	addStyle(player, run, Config.Style.kill)
	local b = S.Progression.GetBreakdown(player, data)
	local gain = b.total * (e.boss and C.chi.boss or e.elite and C.chi.elite or e.add and 1 or C.chi.mob) * extra
	S.Progression.AddChi(player, data, gain)
	-- coins: a share of the island's claim
	local worth = islandCoins(run, run.stage)
	local coins = worth * (e.lucky and Config.Lucky.coins or e.boss and C.coins.boss or e.elite and C.coins.elite or e.add and 0 or C.coins.mob) * Formulas.coinMult(data) * extra / heft * (1 + (heft - 1) * C.heft.coins)
	coins = coins >= 1 and math.floor(coins) or (rng:NextNumber() < coins and 1 or 0)
	if coins > 0 then
		data.coins += coins
		data.stats.coinsEarned += coins
	end
	-- souls and loot
	local souls, luck, first = 0, select(2, Config.StyleRank(run.style)).bonus, false
	local power = run.power
	if e.boss then
		data.stats.bosses += 1
		S.Reward.AddProgress(player, "bosses", 1)
		first = run.stage > data.bestStage or run.world > 1 and run.world == data.world.max and not data.world.bosses["z" .. math.ceil(run.stage / 3)]
		souls = (first and 4 or 2) + (run.world - 1)
		S.Loot.Drop(player, power, e.pos, luck + (first and 1 or 0), first and 3 or 2)
		if rng:NextNumber() < C.flask then
			S.Sync.Fx(player, "Flask", S.Reward.Flask(player), 1)
		end
	elseif e.elite then
		data.stats.elites += 1
		S.Reward.AddProgress(player, "elites", 1)
		local ev = S.Live.Event()
		souls = rng:NextNumber() < Config.Elite.souls + (ev.souls or 0) and 1 or 0
		if rng:NextNumber() < Config.Elite.drop * (ev.loot or 1) then
			S.Loot.Drop(player, power, e.pos, luck)
		end
	elseif e.lucky then
		data.relics += Config.Lucky.relics
		S.Loot.Drop(player, power, e.pos, luck + 0.6, 2)
	end
	data.souls += souls
	local mats = S.Forge.Fell(player, run, e, first, heft)
	S.Sync.Fx(player, "EnemyDie", { mats = #mats > 0 and mats or nil, id = e.id, chi = gain, coins = coins, souls = souls > 0 and souls or nil, relics = e.lucky and Config.Lucky.relics or nil, finish = e.boss })
	if S.Loot.Soul(player, "hunger") then
		local _, hum = rootOf(player)
		if hum and not run.ko then
			hum.Health = math.min(hum.MaxHealth, hum.Health + hum.MaxHealth * 0.05)
		end
	end
end

local function fell(player, run, e)
	run.enemies[e.id] = nil
	if e.image then
		S.Ult.Add(player, Config.Ult.gain.kill)
		say(run, "EnemyDie", { id = e.id })
		return
	end
	-- everyone who has landed a blow lately is paid in full; whoever only watches gets nothing
	local now, paid = os.clock(), {}
	each(run, function(m, r)
		if m == player or now - (r.lastHit or -1e9) < PARTY.active then
			table.insert(paid, { m, r })
		else
			S.Sync.Fx(m, "EnemyDie", { id = e.id, finish = e.boss, other = true })
		end
	end)
	for _, p in ipairs(paid) do
		earn(p[1], p[2], e, 1 + PARTY.bonus * (#paid - 1))
	end
	if e.elite == "splitter" and run.field.state == "fight" then
		for side = -1, 1, 2 do
			local at = e.pos + Vector3.new(side * 3.5, 0, 0)
			say(run, "Rift", at)
			spawnEnemy(run, e.kind, at, { add = true, share = 0.7 })
		end
	end
	if e.elite == "volatile" and run.field.state == "fight" then
		run.ground:add({ k = "circle", p = Vector3.new(e.pos.X, run.center.Y, e.pos.Z), r = 13, t = 1, flat = C.hit * 2.2 * run.hit, fx = "fire" })
	end
	if counted(e) then
		run.left = math.max(0, run.left - 1)
		if e.boss then
			-- its servants fall with it; the island is won once the dust settles
			for id in pairs(run.enemies) do
				say(run, "EnemyDie", { id = id })
			end
			run.enemies, run.queue, run.pending, run.brain = {}, {}, {}, nil
			run.ground:clear()
			run.field.state = "won"
			each(run, function(_, r)
				r.safeUntil = os.clock() + Bosses.Show.finish + 1
			end)
			say(run, "BossFinish", e.id, e.kind, e.pos)
			task.delay(Bosses.Show.finish, function()
				local r = fields[run.field]
				if r and r.field.state == "won" then
					stageCleared(r)
				end
			end)
			return
		end
		tellState(run)
	end
end

function StageService.Damage(player, e, amount)
	local run = runs[player]
	if not run or run.enemies[e.id] ~= e then
		return 0, 0
	end
	local now = os.clock()
	if now < (e.hidden or 0) or now < (e.guard or 0) then
		return e.hp, 0
	end
	if now < (e.broken or 0) then
		amount *= S.Loot.Soul(player, "breaker") and 3 or Config.Break.damage
	elseif e.trait and e.trait.ward then
		amount *= 1 - e.trait.ward
	end
	local had = e.hp
	if e.boss and run.brain then
		local _, dealt = run.brain:hurt(amount)
		amount = dealt
	else
		e.hp = math.max(0, e.hp - amount)
	end
	local dealt = had - e.hp -- what really went through, not how hard the blow was
	run.dealt += dealt
	run.allDealt += dealt
	run.lastHit = now
	if #run.members > 1 then
		run.hurtIds[e.id] = true
	end
	if not e.boss and not e.elite then
		e.stun = math.max(e.stun or 0, 0.16)
	end
	if run.sandbox then
		if e.hp <= 0 then
			-- practice dummies pay nothing and stand back up
			run.enemies[e.id] = nil
			S.Sync.Fx(player, "EnemyDie", { id = e.id })
			if run.felled then -- a lesson on the training isle: its teacher counts
				run.felled(e)
				return e.hp, amount
			end
			task.delay(2.2, function()
				if runs[player] == run then
					StageService.SpawnDummy(player, run, e.home)
				end
			end)
		end
		return e.hp, amount
	end
	if e.hp <= 0 then
		fell(player, run, e)
	end
	return e.hp, amount
end

-- Enemy AI ----------------------------------------------------------------------------------------------
-- Marks ground on behalf of an ordinary foe. Only a few may do so at once, so there is always a way out.
local function mark(run, e, z)
	z.flat = C.hit * (z.dmg or 1) * run.hit * e.hit
	z.from = e
	run.ground:add(z)
end

local function act(player, run, e, dist, to, now)
	local y = run.center.Y
	local role = e.role
	local busy = #run.ground.list >= 5
	if e.elite == "storm" and now >= (e.call or 0) and dist < 60 then
		e.call = now + 2.3
		local hrp = rootOf(player)
		mark(run, e, { p = Vector3.new(hrp.Position.X, y, hrp.Position.Z), r = 6.5, t = 0.95, dmg = 1.1, fx = "bolt" })
	end
	if e.elite == "phantom" and now >= (e.call or now + 2) then
		-- gone, and suddenly at your side
		e.call = now + 4
		local hrp = rootOf(player)
		local a = rng:NextNumber(0, 6.28)
		local goal = hrp.Position + Vector3.new(math.cos(a), 0, math.sin(a)) * (e.radius + 4)
		local off = flat(goal - run.center)
		goal = off.Magnitude > R - 8 and run.center + off.Unit * (R - 8) or goal
		say(run, "Rift", Vector3.new(goal.X, y, goal.Z))
		e.leap = { from = e.pos, to = Vector3.new(goal.X, e.pos.Y, goal.Z), wait = now + 0.35, land = now + 0.42, hop = 0 }
		e.cool = math.min(e.cool, 0.7)
		return true
	elseif e.elite == "phantom" then
		e.call = e.call or now + 2
	elseif e.elite == "berserk" then
		e.fury = 1 + 1.1 * (1 - e.hp / e.max)
	end
	if e.cool > 0 then
		return false
	end
	if role == "volley" and dist < 42 and dist > 7 and not busy then
		e.cool = rng:NextNumber(2.6, 3.6) * (e.trait and e.trait.cool or 1)
		e.hold = now + 1
		local d = to.Unit
		for k = -1, 1 do
			mark(run, e, { k = "line", p = Vector3.new(e.pos.X, y, e.pos.Z), d = Bosses.Turn(d, k * 24), l = 46, w = 2.6, t = 0.95, dmg = 1, fx = run.zone.fx })
		end
		say(run, "EnemyAct", e.id, "cast", 0.95)
		return true
	elseif role == "pounce" and dist < 32 and dist > 7 and not busy then
		e.cool = rng:NextNumber(2.4, 3.4) * (e.trait and e.trait.cool or 1)
		local hrp = rootOf(player)
		local spot = Vector3.new(hrp.Position.X, y, hrp.Position.Z)
		mark(run, e, { p = spot, r = 6.5 * (e.trait and e.trait.size or 1), t = 0.95, dmg = 1.35, fx = run.zone.fx })
		e.leap = { from = e.pos, to = Vector3.new(spot.X, e.pos.Y, spot.Z), wait = now + 0.4, land = now + 0.95, hop = 11 }
		say(run, "EnemyAct", e.id, "slam", 0.95)
		return true
	elseif role == "bolt" and dist < 40 and dist > 9 and not busy then
		e.cool = rng:NextNumber(2.4, 3.4) * (e.trait and e.trait.cool or 1)
		e.hold = now + 0.9
		local hrp = rootOf(player)
		local lead = flat(hrp.AssemblyLinearVelocity) * 0.35
		mark(run, e, { p = Vector3.new(hrp.Position.X + lead.X, y, hrp.Position.Z + lead.Z), r = 5.2, t = 1, fx = run.zone.fx })
		say(run, "EnemyAct", e.id, "cast", 0.9)
		return true
	elseif role == "rush" and dist < 26 and dist > 8 and not busy then
		e.cool = rng:NextNumber(2.2, 3.2) * (e.trait and e.trait.cool or 1)
		local d = to.Unit
		mark(run, e, { k = "line", p = Vector3.new(e.pos.X, y, e.pos.Z), d = d, l = dist + 10, w = 3.2, t = 0.75, dmg = 1.15, fx = "wind" })
		local goal = e.pos + d * (dist + 6)
		local off = flat(goal - run.center)
		if off.Magnitude > R - 6 then
			goal = run.center + off.Unit * (R - 6)
		end
		e.leap = { from = e.pos, to = Vector3.new(goal.X, e.pos.Y, goal.Z), wait = now + 0.72, land = now + 0.94, hop = 1.5 }
		say(run, "EnemyAct", e.id, "attack", 0.72)
		return true
	elseif role == "slam" and dist < e.radius + 7 and not busy then
		e.cool = rng:NextNumber(2, 2.8) * (e.trait and e.trait.cool or 1)
		e.hold = now + 1
		mark(run, e, { p = Vector3.new(e.pos.X, y, e.pos.Z) + to.Unit * math.min(dist, 5), r = 8 * (e.trait and e.trait.size or 1), t = 0.85, dmg = 1.6, fx = "rock" })
		say(run, "EnemyAct", e.id, "slam", 0.85)
		return true
	end
	return false
end

local function stepRun(run, dt)
	local fighters = standing(run)
	if #fighters == 0 then
		return
	end
	local now = os.clock()
	local center = run.center
	-- fresh foes step in while there is room
	if #run.queue > 0 and now >= (run.sendAt or 0) then
		local out = 0
		for _, e in pairs(run.enemies) do
			out += e.boss and 0 or 1
		end
		if out + #run.pending < math.min(11, TOGETHER + (run.stage - 4) // 12) then
			run.sendAt = now + (run.sent < 4 and 0.12 or 0.4)
			run.sent += 1
			local q = table.remove(run.queue, 1)
			local pos = gateSpot(run, run.sent, run.waveSize)
			say(run, "Rift", pos, q.elite, q.lucky)
			table.insert(run.pending, { at = now + (q.elite and 1 or 0.65), pos = pos, q = q })
		end
	end
	for i = #run.pending, 1, -1 do
		local p = run.pending[i]
		if now >= p.at then
			table.remove(run.pending, i)
			spawnEnemy(run, p.q.kind, p.pos, p.q)
		end
	end

	-- the land itself fights too, beyond the Gate
	local h = run.zone.hazard and not run.sandbox and Config.Hazards[run.zone.hazard]
	if h and now >= (run.landAt or 0) then
		local late = run.landAt ~= nil
		run.landAt = now + h.every * rng:NextNumber(0.85, 1.25)
		local resting = run.brain and (now < run.brain.nextAt - 1.5 or now < run.brain.busy)
		local f = fighters[rng:NextInteger(1, #fighters)]
		if late and not resting and (f.run.safeUntil or 0) < now and #run.ground.list < 4 then
			local flatHit = C.hit * h.hit * run.hit
			local p = Vector3.new(f.hrp.Position.X, center.Y, f.hrp.Position.Z)
			for n = 1, h.n do
				if h.line then
					local d = Bosses.Turn(Vector3.xAxis, rng:NextNumber(0, 360))
					run.ground:add({ k = "line", p = p - d * (h.line / 2), d = d, l = h.line, w = h.w, t = h.t + n * 0.2, flat = flatHit, fx = run.zone.fx })
				else
					local off = n == 1 and Vector3.zero or Bosses.Turn(Vector3.xAxis, rng:NextNumber(0, 360)) * rng:NextNumber(9, 24)
					run.ground:add({ k = "circle", p = p + off, r = h.r, t = h.t + n * 0.14, flat = flatHit, fx = run.zone.fx, look = h.look })
				end
			end
		end
	end

	run.ground:step(now)
	if run.field.state ~= "fight" then
		return
	end
	fighters = standing(run)
	if #fighters == 0 then
		return
	end
	for _, f in ipairs(fighters) do
		-- Style cools down once the hits stop
		if f.run.style > 0 and now - (f.run.lastHit or 0) > 1.6 then
			addStyle(f.player, f.run, -Config.Style.decay * dt)
		end
		f.pos = f.hrp.Position
		f.inArena = flat(f.pos - center).Magnitude < R + 6
	end
	-- each foe goes for whoever is nearest, those on the island first
	local function foeOf(e)
		local best, bd
		for _, f in ipairs(fighters) do
			local d = flat(f.pos - e.pos).Magnitude + (f.inArena and 0 or 1000) - (e.foe == f.player and 6 or 0)
			if not bd or d < bd then
				best, bd = f, d
			end
		end
		e.foe = best.player
		return best
	end
	local packet = run.sendPacket and {} or nil
	local alive = 0
	for _, e in pairs(run.enemies) do
		if counted(e) then
			alive += 1
		end
		local foe = foeOf(e)
		local player, inArena = foe.player, foe.inArena
		local to = flat(foe.pos - e.pos)
		local dist = to.Magnitude
		if dist > 0.1 and not e.leap and now >= (e.broken or 0) and not (e.boss and run.brain and now < run.brain.busy) then
			e.yaw = e.lucky and math.atan2(to.X, to.Z) or math.atan2(-to.X, -to.Z)
		end
		local thinking = false
		if e.boss and run.brain then
			thinking = run.brain:step(now)
		end
		if e.lucky and now >= e.gone then
			run.enemies[e.id] = nil
			say(run, "EnemyGone", e.id)
		elseif Kit.Carry(e, now) then
			e.wind = nil
		elseif e.frozen and now < e.frozen then
			e.wind = nil
		elseif e.passive then
			-- dummies drift back to where they stood
			e.frozen = nil
			local back = flat(e.home - e.pos)
			if back.Magnitude > 0.2 then
				e.pos += back * math.min(1, dt * 1.6)
			end
		elseif thinking then
			e.wind = nil
		elseif e.wind then
			if now >= e.wind then
				e.wind = nil
				e.cool = (e.boss and 1.3 or rng:NextNumber(0.9, 1.4)) * (e.trait and e.trait.cool or 1)
				if dist <= e.radius + 6 then
					StageService.HurtPlayer(player, (e.boss and C.bossHit * 0.7 * run.lordHit or (e.image and C.hit * 1.2 or C.hit) * run.hit) * e.hit * hitRatio(player, run.advised), e)
					if runs[player] ~= foe.run or foe.run.state ~= "fight" then
						return
					end
				end
			end
		elseif (e.stun or 0) > 0 then
			e.stun -= dt
		elseif inArena and now >= (e.hidden or 0) then
			e.cool -= dt
			if not (not e.boss and not e.lucky and act(player, run, e, dist, to, now)) and now >= (e.hold or 0) then
				local reach = e.radius + 3
				-- those who strike from afar keep their distance; the treasure spirit runs
				local way = 0
				if e.lucky then
					way = dist < 34 and -1 or 0
				elseif e.role == "bolt" and not e.boss and not e.image and e.elite ~= "swift" then
					way = dist > 27 and 1 or dist < 15 and -0.8 or 0
				elseif dist > reach then
					way = 1
				end
				if way ~= 0 and dist > 0.1 then
					local move = to.Unit * e.speed * way * (e.fury or 1)
					if e.lucky then
						-- along the rim rather than into it
						local off = flat(e.pos - center)
						if off.Magnitude > R - 14 then
							local side = Vector3.new(-off.Z, 0, off.X).Unit
							move = side * e.speed * (side:Dot(to) > 0 and -1 or 1)
						end
					end
					for _, o in pairs(run.enemies) do
						if o ~= e then
							local away = flat(e.pos - o.pos)
							local m = away.Magnitude
							if m > 0.05 and m < e.radius + o.radius then
								move += away / m * 9
							end
						end
					end
					e.pos += move * dt
					local off = flat(e.pos - center)
					if off.Magnitude > R - 5 then
						local p = center + off.Unit * (R - 5)
						e.pos = Vector3.new(p.X, e.pos.Y, p.Z)
					end
				elseif e.cool <= 0 and not e.lucky and dist <= reach + 1 then
					e.wind = now + (e.boss and 0.6 or 0.42)
					say(run, "EnemyAct", e.id, "attack")
				end
			end
		end
		local airY = 0
		if e.air then
			local a = (now - e.air.t) / e.air.len
			if a >= 1 then
				e.air = nil
			else
				airY = (e.air.hold and math.clamp(math.min(a * 5, (1 - a) * 7), 0, 1) or math.sin(a * math.pi)) * e.air.h
			end
		end
		if packet then
			table.insert(packet, e.id)
			table.insert(packet, math.floor(e.pos.X * 10) / 10)
			table.insert(packet, math.floor((e.pos.Y + e.y + airY) * 10) / 10)
			table.insert(packet, math.floor(e.pos.Z * 10) / 10)
			table.insert(packet, math.floor(e.yaw * 100) / 100)
		end
	end
	if packet then
		for _, m in ipairs(#packet > 0 and run.members or {}) do
			Remotes.Motion:FireClient(m, "E", packet)
		end
		-- what the others did to them
		if next(run.hurtIds) then
			local rows = {}
			for id in pairs(run.hurtIds) do
				local e = run.enemies[id]
				if e then
					table.insert(rows, { id, e.hp, e.max, e.brkMax and math.floor(e.brk / e.brkMax * 100) / 100 or nil })
				end
			end
			run.hurtIds = {}
			if #rows > 0 then
				say(run, "EnemyHps", rows)
			end
		end
	end
	-- the wave is over: the next one, or the island is yours (a treasure spirit may still be caught)
	if not run.sandbox and alive == 0 and #run.queue == 0 and #run.pending == 0 then
		if run.wave < run.waveCount then
			run.breather = run.breather or now + 0.7
			if now >= run.breather then
				run.breather = nil
				wavePaid(run)
				nextWave(run)
			end
		elseif next(run.enemies) == nil then
			if run.wave > 0 then
				wavePaid(run, true)
			end
			stageCleared(run)
		end
	else
		run.breather = nil
	end
end

-- Admin practice ring: passive dummies around a point, no rewards --------------------------------------
function StageService.SpawnDummy(player, run, pos)
	local def = Config.Enemies.dummy
	local id = run.nextId
	run.nextId += 1
	local data = S.Data.Get(player)
	local hp = math.max(500, (data and data.chi or 1) * 60)
	run.enemies[id] = { id = id, kind = "dummy", def = def, pos = pos, home = pos, yaw = 0, hp = hp, max = hp, radius = def.radius, cool = 99, speed = 0, hit = 1, role = "claw", brk = 0, y = 0, passive = true }
	S.Sync.Fx(player, "EnemySpawn", { id = id, kind = "dummy", pos = pos, hp = hp, max = hp })
end

-- A real foe on a field that pays nothing: health and blows as on an island that wants so much Chi.
function StageService.Foe(run, kind, pos, chi)
	run.rec, run.advised = chi, chi
	return spawnEnemy(run, kind, pos)
end

function StageService.Sandbox(player, on)
	local hrp = rootOf(player)
	if not on then
		if runs[player] and runs[player].sandbox then
			endRun(player, "sandbox")
		end
		return true
	end
	if not hrp or S.Duel.Busy(player) then
		return false, "Finish your duel first"
	end
	if runs[player] then
		if not runs[player].sandbox then
			return false, "Finish your run first"
		end
		endRun(player, "sandbox")
	end
	local look = flat(hrp.CFrame.LookVector)
	look = look.Magnitude > 0.05 and look.Unit or Vector3.new(0, 0, -1)
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = { player.Character }
	params.FilterType = Enum.RaycastFilterType.Exclude
	local hit = workspace:Raycast(hrp.Position, Vector3.new(0, -30, 0), params)
	local y = hit and hit.Position.Y or hrp.Position.Y - 3
	local center = Vector3.new(hrp.Position.X, y, hrp.Position.Z) + look * 20
	local run = StageService.NewRun(player, center)
	run.sandbox = true
	for i = 1, 8 do
		local a = i / 8 * math.pi * 2
		local d = i % 2 == 0 and 14 or 6
		StageService.SpawnDummy(player, run, center + Vector3.new(math.cos(a) * d, 0, math.sin(a) * d))
	end
	return true
end

function StageService.InSandbox(player)
	return runs[player] ~= nil and runs[player].sandbox == true
end

-- Admin: jump straight into any island's fight.
function StageService.BossBrain(player)
	local run = runs[player]
	return run and run.brain
end

function StageService.AdminStart(player, index)
	if S.Titan.IsFighter(player) or S.Duel.Busy(player) then
		return false, "Leave the arena first"
	end
	if not rootOf(player) then
		return false
	end
	endRun(player, "admin")
	StageService.Teleport(player, CFrame.lookAt(entries[index] + Vector3.new(0, 4, 0), centers[index] + Vector3.new(0, 4, 0)))
	startRun(player, index)
	return true
end

-- Where a player stands -------------------------------------------------------------------------------
local function islandAt(pos)
	local i = math.floor((-Config.Map.stageStart - pos.Z) / Config.Map.stageStep + 1.5)
	for n = math.max(1, i - 1), math.min(#centers, i + 1) do
		local c = centers[n]
		if flat(pos - c).Magnitude < R - 5 and math.abs(pos.Y - c.Y) < 30 then
			return n
		end
	end
	return nil
end

local function watchPlayer(player, dt)
	local data = S.Data.Get(player)
	local hrp = rootOf(player)
	if not data or not hrp or S.Titan.IsFighter(player) or S.Duel.Busy(player) then
		return
	end
	local pos = hrp.Position
	local run = runs[player]
	if run and run.sandbox then
		if flat(pos - run.center).Magnitude > 110 or pos.Y < run.center.Y - 40 then
			endRun(player, "sandbox")
		end
		return
	end
	local floorY = run and centers[run.stage].Y or 0
	if pos.Y < floorY - 60 then
		if run and run.state ~= "down" then
			StageService.Teleport(player, CFrame.new(entries[run.stage] + Vector3.new(0, 5, 0)))
		elseif not run then
			StageService.ToHub(player)
		end
		return
	end
	local island = islandAt(pos)
	if not run then
		if island then
			local zone = Config.Stages[island].zone
			local friend = StageService.Friend(player, island)
			if friend and StageService.Join(player, friend, true) ~= false then
				return
			elseif island == Config.Zones[zone].first and Formulas.zoneUnlocked(data, zone) then
				startRun(player, island)
			else
				S.Sync.Toast(player, "Start a run from a realm's first island", "bad")
				StageService.ToHub(player)
			end
		end
		return
	end
	if run.state == "down" then
		lifting(player, run, dt)
		if run.ko and os.clock() - run.koAt > (run.koTime or KO_TIME) + 0.5 then
			StageService.KnockChoice(player, "leave")
		end
		return
	end
	local inHub = Vector2.new(pos.X, pos.Z).Magnitude < Config.Map.hubRadius - 6 and pos.Y < 60
	if inHub and run.state ~= "won" then
		endRun(player, "claim")
		return
	end
	if run.state == "fight" then
		if flat(pos - centers[run.stage]).Magnitude > R + 24 then
			run.away += dt
			local all = run.away > 1.2
			for _, f in ipairs(standing(run)) do
				all = all and f.run.away > 1.2
			end
			if all then -- nobody is left on the island
				run.field.state = "idle"
				clearEnemies(run)
				tellState(run)
			end
		else
			run.away = 0
		end
	elseif run.state == "idle" then
		if island == run.stage then
			startStage(run, run.stage)
		end
	elseif run.state == "cleared" then
		if island == run.stage + 1 then
			startStage(run, run.stage + 1)
		elseif flat(pos - pads[run.stage]).Magnitude < 8 and math.abs(pos.Y - pads[run.stage].Y) < 12 then
			endRun(player, "claim")
			StageService.ToHub(player)
		end
	end
	-- a friend went on ahead: the claim pad of the island behind still takes you home
	local behind = #run.members > 1 and run.state == "fight" and run.best >= run.first and run.best < run.stage and pads[run.best]
	if behind and flat(pos - behind).Magnitude < 8 and math.abs(pos.Y - behind.Y) < 12 then
		endRun(player, "claim")
		StageService.ToHub(player)
		return
	end
	if island and runs[player] and island > run.stage + 1 then
		StageService.Teleport(player, CFrame.new(entries[run.stage] + Vector3.new(0, 5, 0)))
	end
end

-- Playing together -----------------------------------------------------------------------------------------
-- Someone of the same party who fights on this island.
function StageService.Friend(player, island)
	for _, m in ipairs(S.Party.Members(player)) do
		local r = m ~= player and runs[m]
		if r and not r.sandbox and r.stage == island then
			return m
		end
	end
	return nil
end

-- Steps onto a friend's field. The realm has to be open to you, and the World Tier too.
function StageService.Join(player, friend, there)
	local data, run = S.Data.Get(player), runs[friend]
	if not run or run.sandbox or not S.Party.Same(player, friend) then
		return false, "Your friend is not on an island"
	elseif runs[player] and runs[player].field == run.field then
		return false, "You are already there"
	elseif S.Titan.IsFighter(player) or S.Duel.Busy(player) then
		return false, "Finish your fight first"
	elseif not rootOf(player) then
		return false, "Wait until you are back on your feet"
	elseif runs[player] and runs[player].ko then
		return false, "Get up first"
	end
	local zone = Config.Stages[run.stage].zone
	if not Formulas.zoneUnlocked(data, zone) then
		return false, "Clear the " .. Config.Zones[zone - 1].name .. " first"
	elseif run.world > Formulas.worldMax(data) then
		return false, "Your friend plays World Tier " .. run.world .. ". Yours goes up to " .. Formulas.worldMax(data)
	elseif #run.members >= PARTY.most then
		return false, "That island is full"
	end
	endRun(player, "claim")
	if runs[friend] ~= run then
		return false, "Your friend just left"
	end
	local before = #run.members
	local mine = enter(player, run.field)
	mine.joined, mine.secondWind, mine.first, mine.best = true, true, run.stage, run.stage - 1
	mine.safeUntil = os.clock() + 2
	rescale(mine, before)
	if not there then
		StageService.ToEntry(player, mine)
	end
	S.Sync.Fx(player, "EnemyClear")
	for _, e in pairs(mine.enemies) do
		S.Sync.Fx(player, "EnemySpawn", { id = e.id, kind = e.kind, pos = e.pos, hp = e.hp, max = e.max, boss = e.boss, elite = e.elite, lucky = e.lucky, image = e.image, brk = e.brkMax ~= nil })
		if e.boss and mine.brain then
			S.Sync.Fx(player, "BossJoin", e.id, e.kind, mine.brain.phase)
		end
	end
	tellState(mine)
	tellDown(mine)
	each(mine, function(m)
		if m ~= player then
			S.Sync.Toast(m, player.DisplayName .. " joined the fight", "good")
		end
	end)
	return true
end

-- The realm ahead is still closed to this one: home, with everything earned.
function StageService.Stay(player, zone)
	endRun(player, "claim")
	StageService.ToHub(player)
	S.Sync.Toast(player, "The " .. Config.Zones[zone].name .. " is still closed to you. Clear the " .. Config.Zones[zone - 1].name .. " first", "info")
end

-- Whoever leaves the party leaves the shared island too.
function StageService.Part(player)
	local run = runs[player]
	if run and #run.members > 1 then
		endRun(player, run.ko and "fall" or "claim")
		StageService.ToHub(player)
	end
end

-- Realms menu: start from a realm's first island, or go home.
function StageService.Travel(player, zone)
	local data = S.Data.Get(player)
	if S.Titan.IsFighter(player) then
		return false, "Leave the boss arena first"
	end
	if S.Duel.Busy(player) then
		return false, "Finish your duel first"
	end
	if zone == 0 then
		endRun(player, "claim")
		StageService.ToHub(player)
		return true
	end
	local def = Config.Zones[zone or -1]
	if not def then
		return false, "Unknown realm"
	end
	if not Formulas.zoneUnlocked(data, zone) then
		return false, "Clear the " .. Config.Zones[zone - 1].name .. " first"
	end
	endRun(player, "claim")
	local dir = Config.StageDir(def.first - 1)
	local pos = Config.StageCenter(def.first) - dir * (R + 12) + Vector3.new(0, 2, 0)
	StageService.Teleport(player, CFrame.lookAt(pos, pos + dir))
	return true
end

local function onCharacter(player, char)
	local hum = char:WaitForChild("Humanoid", 10)
	if not hum then
		return
	end
	endRun(player, "fall")
	S.Ult.EndBeast(player)
	S.Wrath.End(player)
	S.Over.End(player)
	S.Tech.ClearBuffs(player)
	S.Summon.Dismiss(player)
	task.wait()
	StageService.Refresh(player)
	hum.BreakJointsOnDeath = true
end

function StageService.OnProfileLoaded(player)
	if player.Character then
		task.spawn(onCharacter, player, player.Character)
	end
	player.CharacterAdded:Connect(function(char)
		onCharacter(player, char)
	end)
end

function StageService.Start()
	Players.PlayerRemoving:Connect(function(player)
		local run = runs[player]
		if run then
			leaveField(player, run)
		end
	end)
	local acc, pack, watch = 0, 0, 0
	RunService.Heartbeat:Connect(function(dt)
		acc += dt
		pack += dt
		watch += dt
		if acc >= 0.05 then
			local step = math.min(acc, 0.2)
			acc = 0
			local send = pack >= 0.066
			if send then
				pack = 0
			end
			for field, run in pairs(table.clone(fields)) do
				if field.state == "fight" then
					field.sendPacket = send
					local ok, err = pcall(stepRun, run, step)
					if not ok then
						warn("[Stage] step error:", err)
					end
				end
			end
		end
		if watch >= 0.15 then
			local step = watch
			watch = 0
			for _, player in ipairs(Players:GetPlayers()) do
				local ok, err = pcall(watchPlayer, player, step)
				if not ok then
					warn("[Stage] watch error:", err)
				end
			end
		end
	end)
end

return StageService
