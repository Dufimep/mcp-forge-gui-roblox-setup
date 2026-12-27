-- ServerScriptService.Server.Services.TitanService (ModuleScript)
-- The shared world boss: countdown, vote, join window, fight with telegraphed attacks, ranking,
-- payouts and drops. State is published through workspace attributes; motion streams to fighters.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local Bosses = require(ReplicatedStorage.Shared.Bosses)

local TitanService = {}
local S, Kit
local rng = Random.new()
local T = Config.Titan
local CENTER = Config.Map.titanCenter
local RADIUS = Config.Map.titanRadius

local state = "countdown"
local stateEnd = 0
local votes = {} -- [player] = id
local fighters = {} -- [player] = { damage, downUntil }
local boss -- { id, pos, yaw, hp, max, radius, ... }
local ground, brain -- marked ground and what drives the boss (BossKit)

function TitanService.Init(services)
	S = services
	Kit = services.Kit
end

local function flat(v)
	return Vector3.new(v.X, 0, v.Z)
end

local function setState(name, seconds)
	state = name
	stateEnd = workspace:GetServerTimeNow() + seconds
	workspace:SetAttribute("TitanState", name)
	workspace:SetAttribute("TitanEnd", stateEnd)
	workspace:SetAttribute("TitanLength", seconds)
end

local function publishVotes()
	for _, id in ipairs(T.votes) do
		local n = 0
		for player, v in pairs(votes) do
			if v == id and player.Parent then
				n += 1
			end
		end
		workspace:SetAttribute("Vote_" .. id, n)
	end
end

function TitanService.Vote(player, id)
	if state ~= "countdown" then
		return false, "Voting is closed"
	end
	if not table.find(T.votes, id) then
		return false
	end
	votes[player] = id
	publishVotes()
	return true
end

function TitanService.IsFighter(player)
	return fighters[player] ~= nil
end

local function toArena(player)
	local a = rng:NextNumber(0, math.pi * 2)
	local pos = CENTER + Vector3.new(math.cos(a) * (RADIUS - 46), 5, math.sin(a) * (RADIUS - 46))
	S.Stage.Teleport(player, CFrame.lookAt(pos, Vector3.new(CENTER.X, pos.Y, CENTER.Z)))
end

function TitanService.Join(player)
	if state ~= "join" and state ~= "fight" then
		return false, "No world boss right now"
	end
	if S.Duel.Busy(player) then
		return false, "Finish your duel first"
	end
	if not S.Stage.RootOf(player) then
		return false
	end
	S.Stage.EndRun(player, "claim")
	if not fighters[player] then
		fighters[player] = { damage = 0 }
		if state == "fight" and boss then
			-- late joiners add their share of health
			local extra = math.max(T.minHp, S.Data.Get(player).chi * T.hpPerChi) * (boss.hp / boss.max)
			boss.hp += extra
			boss.max += extra
			workspace:SetAttribute("TitanHp", boss.hp / boss.max)
		end
	end
	player:SetAttribute("InTitan", true)
	toArena(player)
	if boss then
		S.Sync.Fx(player, "TitanSpawn", { id = boss.kind, pos = boss.pos, hp = boss.hp, max = boss.max })
	end
	return true
end

function TitanService.Leave(player)
	if not fighters[player] then
		return false
	end
	local f = fighters[player]
	fighters[player] = nil
	player:SetAttribute("InTitan", nil)
	local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if hrp then
		hrp.Anchored = false
	end
	f.left = true
	S.Sync.Fx(player, "TitanGone")
	S.Stage.ToHub(player)
	return true
end

function TitanService.Target(player)
	if boss and state == "fight" and fighters[player] and not fighters[player].down then
		return boss
	end
	return nil
end

local function ranking()
	local list, total = {}, 0
	for player, f in pairs(fighters) do
		table.insert(list, { name = player.DisplayName, id = player.UserId, damage = f.damage })
		total += f.damage
	end
	table.sort(list, function(a, b)
		return a.damage > b.damage
	end)
	return list, total
end

local function finish(won)
	local list, total = ranking()
	for player, f in pairs(fighters) do
		local data = S.Data.Get(player)
		if data then
			if won and f.damage > 0 then
				local share = total > 0 and f.damage / total or 0
				local bonus = math.floor(T.damageRelics * math.min(1, share * math.max(1, #list * 0.6)))
				local relics = (T.winRelics + bonus) * (S.Live.Event().titan or 1)
				data.relics += relics
				data.stats.titan += 1
				data.souls += 3
				S.Loot.Drop(player, Formulas.lootPower(data) + 2, nil, 0.6, 3)
				local core = S.Forge.Titan(player)
				S.Reward.AddProgress(player, "titan", 1)
				local drops = { core }
				for _, d in ipairs(T.drops) do
					if rng:NextNumber() < d.chance then
						if d.id == "title" and not data.titleDrop then
							data.titleDrop = true
							table.insert(drops, d.name)
						elseif d.id == "beast" and not data.beasts.baku then
							data.beasts.baku = true
							table.insert(drops, d.name)
						elseif d.id == "summon" then
							S.Shop.AddSummon(data, "daruma")
							table.insert(drops, d.name)
						elseif d.id == "eye" then
							local id = S.Tech.RandomEye()
							S.Tech.GrantEye(player, data, id)
							table.insert(drops, Config.EyeById[id].name)
						end
					end
				end
				local rank = 0
				for i, r in ipairs(list) do
					if r.id == player.UserId then
						rank = i
					end
				end
				S.Sync.Fx(player, "TitanWin", { name = boss.name, relics = relics, win = T.winRelics, bonus = bonus, share = share, rank = rank, of = #list, drops = drops })
			else
				S.Sync.Fx(player, "TitanLose", { name = boss and boss.name or "The boss" })
			end
			S.Sync.MarkDirty(player)
		end
		local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if hrp then
			hrp.Anchored = false
		end
		f.down = nil
	end
	ground:clear()
	boss, brain = nil, nil
	workspace:SetAttribute("TitanHp", 0)
	workspace:SetAttribute("TitanWon", won)
	setState("after", T.after)
end

function TitanService.Damage(player, amount, shake)
	local f = fighters[player]
	if not boss or not f then
		return 0, 0
	end
	local now = os.clock()
	if now < (boss.broken or 0) then
		amount *= S.Loot.Soul(player, "breaker") and 3 or Config.Break.damage
	end
	local hp, dealt = brain:hurt(amount)
	f.damage += dealt
	boss.dirty = true
	if hp <= 0 then
		finish(true)
		return 0, dealt
	end
	if shake then
		TitanService.Stagger(player, shake)
	end
	return hp, dealt
end

-- Many hands shake it: the gauge is longer the more fighters there are.
function TitanService.Stagger(player, points)
	local now = os.clock()
	if not boss or now < (boss.broken or 0) or now < (boss.guard or 0) or now < (boss.hidden or 0) then
		return
	end
	boss.brk += points * (1 + S.Loot.Mods(player).brk)
	if boss.brk < boss.brkMax then
		return
	end
	boss.brk = 0
	boss.brkMax *= Config.Break.grow
	local seconds = Config.Break.seconds
	brain:cancel()
	brain.nextAt = now + seconds + 0.6
	boss.broken, boss.frozen = now + seconds, now + seconds
	for p in pairs(fighters) do
		S.Sync.Fx(p, "Break", "titan", seconds)
	end
	S.Data.Get(player).stats.breaks += 1
end

local function hurt(player, share)
	local f = fighters[player]
	local hrp, hum = S.Stage.RootOf(player)
	if not f or f.down or not hrp or (f.safe or 0) > os.clock() or S.Admin.IsGod(player) then
		return
	end
	if S.Combat.Parry(player) then
		f.safe = os.clock() + 0.35
		S.Ult.Add(player, Config.Parry.spirit)
		S.Data.Get(player).stats.parries += 1
		TitanService.Stagger(player, Config.Break.parry)
		S.Sync.Fx(player, "Parry", boss and boss.pos)
		return
	end
	S.Ult.Add(player, Config.Ult.gain.hurt)
	local amount = S.Combat.Guard(player, hum.MaxHealth * T.hit * share) * (1 - S.Loot.Mods(player).guard)
	if S.Over.Undo(player, amount) then
		return
	end
	if hum.Health - amount <= 0 then
		hum.Health = 1
		f.down = os.clock() + 5
		hrp.Anchored = true
		S.Sync.Fx(player, "TitanKO", 5)
	else
		hum.Health -= amount
		S.Sync.Fx(player, "Hurt", amount)
	end
end

function TitanService.Safe(player, seconds)
	local f = fighters[player]
	if f then
		f.safe = math.max(f.safe or 0, os.clock() + seconds)
	end
end

local function fxFighters(...)
	for p in pairs(fighters) do
		S.Sync.Fx(p, ...)
	end
end

local function spawnBoss()
	local best, bestN = T.votes[1], -1
	for _, id in ipairs(T.votes) do
		local n = workspace:GetAttribute("Vote_" .. id) or 0
		if n > bestN then
			best, bestN = id, n
		end
	end
	return best
end

local function beginFight()
	local id = workspace:GetAttribute("TitanId") or T.votes[1]
	local def = Config.Enemies[id]
	local hp, count = 0, 0
	for player in pairs(fighters) do
		count += 1
		local data = S.Data.Get(player)
		hp += math.max(T.minHp, (data and data.chi or 1) * T.hpPerChi)
	end
	hp, count = math.max(hp, T.minHp), math.max(1, count)
	boss = { id = "titan", kind = id, name = def.name, pos = CENTER, yaw = 0, hp = hp, max = hp, radius = def.radius, speed = def.speed, y = 0, brk = 0, brkMax = Config.Break.boss * (1 + 0.6 * (count - 1)) }
	local ctx = {
		center = CENTER, radius = RADIUS - 20, y = CENTER.Y, send = function(...)
			fxFighters(...)
		end,
		marks = function()
			local list = {}
			for player, f in pairs(fighters) do
				local hrp = S.Stage.RootOf(player)
				if hrp and not f.down and flat(hrp.Position - CENTER).Magnitude < RADIUS + 10 then
					table.insert(list, { key = player, pos = hrp.Position, vel = hrp.AssemblyLinearVelocity })
				end
			end
			return list
		end,
		hurt = function(player, share)
			hurt(player, share)
		end,
		adds = function() end, images = function() end,
		turned = function(phase, p)
			for player, f in pairs(fighters) do
				f.safe = math.max(f.safe or 0, os.clock() + Bosses.Show.phase + 0.4)
				S.Sync.Fx(player, "BossPhase", "titan", id, phase, p.name, p.line)
			end
		end,
	}
	ground = Kit.Zones(ctx)
	brain = Kit.Brain(boss, id, ctx, ground)
	brain.nextAt = os.clock() + 2.4
	boss.guard = os.clock() + 1.5
	workspace:SetAttribute("TitanHp", 1)
	setState("fight", T.fight)
	fxFighters("TitanSpawn", { id = id, pos = CENTER, hp = hp, max = hp, fresh = true })
end

local function nearest()
	local best, bestD
	for player, f in pairs(fighters) do
		local hrp = S.Stage.RootOf(player)
		if hrp and not f.down then
			local d = flat(hrp.Position - boss.pos).Magnitude
			if not bestD or d < bestD then
				best, bestD = hrp, d
			end
		end
	end
	return best, bestD
end

local function stepBoss(dt)
	local now = os.clock()
	ground:step(now)
	if not boss then
		return
	end
	local target, dist = nearest()
	if not target then
		return
	end
	local to = flat(target.Position - boss.pos)
	if Kit.Carry(boss, now) then
		return
	end
	local busy = brain:step(now)
	if busy or now < (boss.frozen or 0) or now < (boss.hidden or 0) then
		return
	end
	if to.Magnitude > 0.5 then
		boss.yaw = math.atan2(-to.X, -to.Z)
	end
	if dist > boss.radius + 10 then
		boss.pos += to.Unit * boss.speed * (boss.fury or 1) * dt
		local off = flat(boss.pos - CENTER)
		if off.Magnitude > RADIUS - 30 then
			boss.pos = CENTER + off.Unit * (RADIUS - 30)
		end
	end
end

-- Admin: bring the next world boss forward.
function TitanService.Brain()
	return brain
end

function TitanService.Hurry()
	if state ~= "countdown" then
		return false, "A world boss is already active"
	end
	setState("countdown", 3)
	return true
end

function TitanService.Debug(seconds)
	if state == "countdown" then
		setState("countdown", seconds)
	elseif state == "join" then
		setState("join", seconds)
	elseif state == "fight" and boss then
		boss.hp = boss.max * 0.02
	end
end

function TitanService.Start()
	setState("countdown", T.interval)
	publishVotes()
	Players.PlayerRemoving:Connect(function(player)
		votes[player] = nil
		fighters[player] = nil
		publishVotes()
	end)
	Players.PlayerAdded:Connect(function(player)
		player.CharacterAdded:Connect(function()
			if fighters[player] then
				TitanService.Leave(player)
			end
		end)
	end)
	local acc, rank = 0, 0
	RunService.Heartbeat:Connect(function(dt)
		acc += dt
		rank += dt
		if acc < 0.066 then
			return
		end
		local step = math.min(acc, 0.2)
		acc = 0
		local ok, err = pcall(function()
			local now = workspace:GetServerTimeNow()
			if state == "fight" and boss then
				local clock = os.clock()
				for player, f in pairs(fighters) do
					if f.down and clock >= f.down then
						f.down = nil
						f.safe = clock + 2.5
						local hrp, hum = S.Stage.RootOf(player)
						if hrp then
							hrp.Anchored = false
							hum.Health = hum.MaxHealth
							toArena(player)
						end
					end
					local hrp = S.Stage.RootOf(player)
					if hrp and (hrp.Position.Y < CENTER.Y - 50 or flat(hrp.Position - CENTER).Magnitude > RADIUS + 4) then
						toArena(player)
					end
				end
				stepBoss(step)
				if boss then
					for player in pairs(fighters) do
						Remotes.Motion:FireClient(player, "T", { boss.pos.X, boss.pos.Y + boss.y, boss.pos.Z, boss.yaw })
					end
				end
			end
			if rank >= 0.4 then
				rank = 0
				if boss and boss.dirty then
					boss.dirty = false
					workspace:SetAttribute("TitanHp", boss.hp / boss.max)
				end
				if state == "fight" then
					local list, total = ranking()
					fxFighters("TitanRank", list, total)
				end
			end
			if now >= stateEnd then
				if state == "countdown" then
					workspace:SetAttribute("TitanId", spawnBoss())
					setState("join", T.join)
					S.Sync.FxAll("TitanSoon", workspace:GetAttribute("TitanId"))
					for _, player in ipairs(Players:GetPlayers()) do
						local data = S.Data.Get(player)
						if data and data.autoJoin and not S.Stage.InRun(player) and not S.Duel.Busy(player) then
							TitanService.Join(player)
						end
					end
				elseif state == "join" then
					if next(fighters) == nil then
						votes = {}
						publishVotes()
						setState("countdown", T.interval)
						S.Sync.FxAll("TitanSkipped")
					else
						beginFight()
					end
				elseif state == "fight" then
					finish(false)
				elseif state == "after" then
					for player in pairs(table.clone(fighters)) do
						TitanService.Leave(player)
					end
					votes = {}
					publishVotes()
					setState("countdown", T.interval)
				end
			end
		end)
		if not ok then
			warn("[Titan] error:", err)
		end
	end)
end

return TitanService
