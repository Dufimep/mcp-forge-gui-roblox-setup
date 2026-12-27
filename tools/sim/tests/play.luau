local tick0 = 0
-- a newcomer's first minutes with pictures: play <minutes> <skill> touch nocode [seed]. As bot.luau, on the real screen
local OUT, touch = "/tmp/claude-0/s/451803826324/scratchpad/view/play", true
local dump = Host.load("dump")
local function snap(name)
	local g = {} for _, s in ipairs(me.PlayerGui:GetChildren()) do if s:IsA("ScreenGui") and s.Name ~= "TouchGui" then local d = dump(s) if d then table.insert(g, d) end end end
	Host.write(OUT .. "/" .. name .. ".json", { w = Host.VP.X, h = Host.VP.Y, touch = touch, guis = g })
end
local shots = { 0.3, 1, 2, 3, 4, 5, 6, 8, 10, 12 } local said = {}
Sim.remotes.Fx.OnClientEvent:Connect(function(k, x) if k == "Toast" or k == "Announce" then table.insert(said, tostring(x)) end end)
-- a player from zero, through the real server code: bot <minutes> <skill 0..1> noclient [seconds of real time]
-- skill: how often it strikes on time and steps out of marked ground. Prints when every milestone falls.
local function recOf(i) return F.stageRec(F.world(Data.Get(me)), i) end
local function bestOf() local x = Data.Get(me) if F.world(x) == 1 then return x.bestStage end local n = 0 for _ in x.world.bosses do n += 1 end return n * 3 end
local minutes, skill = tonumber(SimArgs[2] or 10), tonumber(SimArgs[3] or 0.8)
local St, Prog = require(root.Services.StageService), require(root.Services.ProgressionService)
local d = function() return Data.Get(me) end
local dice = Random.new(tonumber(SimArgs[6] or 7))
local function ask(...) local a = table.pack(...) local r = {} Sim.task.spawn(function() r = table.pack(Sim.remotes.Request.OnServerInvoke(me, table.unpack(a, 1, a.n))) end) return r[1], r[2] end
local function act(a, dir, aim) Sim.remotes.Combat.OnServerEvent:Fire(me, a, dir, aim) end
tick0 = Sim.now() local start = Sim.now() local function clock() return Sim.now() - start end
local function stamp() local t = clock() return string.format("%3d:%02d", t // 60, t % 60) end
local Fmt = require(root.Shared.Format)
local Fg = root.Shared:FindFirstChild("Forge") and require(root.Shared.Forge) -- nil: a version before the Forge
local marks, kos, zonesDanger = {}, 0, {}
Sim.remotes.Fx.OnClientEvent:Connect(function(k, x) if k == "KnockOut" then kos += 1 elseif k == "Zones" then for _, z in ipairs(x) do z.at = Sim.now() + z.t z.dodge = dice:NextNumber() < skill table.insert(zonesDanger, z) end elseif k == "ZonesOff" then zonesDanger = {} end end)
local pos = me.Character:GetPivot().Position
local function look(to) local f = Vector3.new(to.X - pos.X, 0, to.Z - pos.Z) return f.Magnitude > 0.05 and f.Unit or Vector3.new(0, 0, -1) end
local function place(p) pos = p me.Character:PivotTo(CFrame.new(p)) end
local function step(dt) Sim.run(dt, nil, dt) pos = me.Character:GetPivot().Position if shots[1] and Sim.now() - tick0 > shots[1] * 60 then local n = string.format("p%04.1f", shots[1]) table.remove(shots, 1) snap(n) say("SHOT", n) end end
local function walk(to, dt) local v = Vector3.new(to.X - pos.X, 0, to.Z - pos.Z) local m = math.min(v.Magnitude, F.walkSpeed(d()) * dt) if v.Magnitude > 0.1 then place(Vector3.new(pos.X, to.Y, pos.Z) + v.Unit * m) end return v.Magnitude end
-- shopping: the best rise in Chi for the money, waiting a little for something better
local function sumMult() return F.summonMult(d()) end
local function shop()
	local data = d()
	for _ = 1, 12 do
		local list = {}
		local cur = F.guardianMult(data, C.Guardians[data.guardianTier].id)
		local nextG = C.Guardians[data.guardianTier + 1]
		if data.guardianTier < C.MainGuardians and nextG and nextG.cost and data.bestStage >= nextG.needBest and data.souls >= nextG.souls and F.trialDone(data, nextG) then table.insert(list, { gain = math.max(1.01, nextG.mult / cur), cost = nextG.cost, f = function() return ask("BuyGuardian", nextG.id) end, must = true, n = nextG.name }) end
		local lv = F.awakenLevel(data, data.guardian)
		if lv < C.Awaken.maxLevel and not F.awakenGate(data, data.guardian) then table.insert(list, { gain = C.Guardians[C.GuardianIndex[data.guardian]].gate and 1.03 or (1 + C.Awaken.perLevel * (lv + 1)) / (1 + C.Awaken.perLevel * lv), cost = F.awakenCost(data.guardian, lv, data), f = function() return ask("Awaken", data.guardian) end, n = "awaken" }) end
		local bm = 1 for _, x in ipairs(C.Beasts) do if x.cost and data.beasts[x.id] then bm = math.max(bm, x.mult) end end
		for _, x in ipairs(C.Beasts) do if x.cost and not data.beasts[x.id] and x.mult > bm then table.insert(list, { gain = x.mult / bm, cost = x.cost, f = function() return ask("BuyBeast", x.id) end, n = x.name }) end end
		for _, sc in ipairs(C.Scrolls) do if data.bestStage < (sc.needBest or 0) then continue end local rare = C.Summons[sc.summons[3][1]].mult * 3 if sumMult() < rare * 1.4 then table.insert(list, { gain = 1 + 0.5 * math.clamp(rare * 1.4 / sumMult() - 1, 0.05, 1), cost = sc.cost * 3, f = function() local o, m = ask("Hatch", sc.id, 3) ask("EquipBest") if o == false then ask("DeleteUnequipped") end return o end, n = sc.name }) end end
		for _, t in ipairs(C.Techniques) do if t.source == "dojo" and not data.techs[t.id] and data.bestStage >= t.needBest then local before = F.techBefore(t) if not before or F.ownsTech(data, before.id) then table.insert(list, { gain = 1.15, cost = math.max(1, t.cost), f = function() return ask("LearnTech", t.id) end, n = t.name }) end end end
		for _, u in ipairs(C.Upgrades) do local l = F.upgradeLevel(data, u.id) if l < u.max and (u.id == "health" or u.id == "coins" or u.id == "crit" or u.id == "summons") then table.insert(list, { gain = u.id == "summons" and 1.3 or 1.07, cost = F.upgradeCost(u.id, l), f = function() return ask("Upgrade", u.id) end, n = u.name }) end end
		local best, bv for _, x in ipairs(list) do local v = math.log(x.gain) / x.cost ^ 0.6 if not best or v > bv then best, bv = x, v end end
		local got = false
		local function take(x) local c0 = data.coins local o = x.f() ~= false if o then say("BUY", string.format("%.1f", clock() / 60), data.bestStage, x.n, x.cost, C.Stages[math.max(1, data.bestStage)].coins, string.format("%.2f", F.coinMult(data)), Fmt.num(c0)) end return o end if best and best.cost <= data.coins then got = take(best) end
		if not got then for _, x in ipairs(list) do if x.cost <= data.coins * 0.25 then if take(x) then got = true break end end end end
		if not got then break end
	end
	if Fg and SimArgs[10] ~= "noforge" then
		for r = Fg.Realm(data), 1, -1 do for _, slot in ipairs(Fg.Slots) do local def = Fg.ItemById[slot.key .. r] local worn = Fg.ItemById[data.gear[slot.id]]
			if not data.gear.own[def.id] and (not worn or worn.realm < r) then local cost = Fg.Cost(def, data) if not Fg.Missing(data, cost) and cost.coins <= data.coins * 0.7 then if ask("ForgeCraft", def.id) then say("BUY", string.format("%.1f", clock() / 60), data.bestStage, "craft " .. def.name, cost.coins, C.Stages[math.max(1, data.bestStage)].coins, string.format("%.2f", F.coinMult(data)), Fmt.num(data.coins + cost.coins)) step(0.1) end end end
		end end
		for _, slot in ipairs(Fg.Slots) do local def = Fg.ItemById[data.gear[slot.id]] for _ = 1, 4 do local lv = def and data.gear.own[def.id] if not lv or lv >= Fg.MaxLevel then break end local cost = Fg.UpCost(def, lv, data) if not Fg.Missing(data, cost) and cost.coins <= data.coins * 0.3 then ask("ForgeUp", def.id) step(0.1) else break end end end
	end
	ask("WearBest") local n = 0 for _ in data.talismans do n += 1 end if n > 25 then ask("SalvageAll", 4) end for s = 1, 3 do local key = data.worn["s" .. s] if key then for _ = 1, 3 do if ask("TalismanUp", key) == false then break end end end end ask("ClaimGoal")
	-- strongest guardian worn
	local top, tv = data.guardian, 0 for _, g in ipairs(C.Guardians) do if F.ownsGuardian(data, g.id) then local v = F.guardianMult(data, g.id) if v > tv then top, tv = g.id, v end end end if top ~= data.guardian then ask("EquipGuardian", top) end
	-- relics: beast, guardian, eyes, potion
	if data.relics >= 260 and not data.beasts.baku and data.bestStage < 12 then ask("BuyRelic", "b_baku") end
	-- Moon Pearls: ten at a time, first the spirits, then beasts, then summons
	if data.seals + data.pearls / 100 >= 20 then local banner = not (data.relicGuardians.reaper or data.relicGuardians.fan or data.relicGuardians.prism or data.relicGuardians.crimson or data.relicGuardians.wyrm or data.relicGuardians.chrono) and "wander" or (data.stats.pulls or 0) % 30 < 10 and "beasts" or (data.stats.pulls or 0) % 30 < 20 and "limited" or "dream" ask("DeleteUnequipped") ask("GateDraw", banner, 10) ask("EquipBest") end
	do local top, tv = data.beast, 0 for _, x in ipairs(C.Beasts) do if data.beasts[x.id] then local v = F.beastMult(data, x.id) if v > tv then top, tv = x.id, v end end end if top ~= data.beast then ask("EquipBeast", top) end end
	if data.trials.asura and data.relics >= C.Guardians[C.GuardianIndex.asura].relics and data.bestStage >= C.Guardians[C.GuardianIndex.asura].needBest and not data.relicGuardians.asura and data.guardianTier < 9 then ask("BuyRelic", "g_asura") end
	if data.trials.kirin and data.relics >= C.Guardians[C.GuardianIndex.kirin].relics and data.bestStage >= C.Guardians[C.GuardianIndex.kirin].needBest and not data.relicGuardians.kirin and data.guardianTier < 11 then ask("BuyRelic", "g_kirin") end
	if data.relics >= C.EyeRoll.cost and not data.eyes.halo and not data.eyes.starfall and not data.eyes.eclipse then ask("RollEye") end
	local e, ev = nil, 0 for id in data.eyes do if C.EyeById[id].mult > ev then e, ev = id, C.EyeById[id].mult end end if e and data.eye ~= e then ask("EquipEye", e) end
	-- the three strongest techniques
	local own = {} for _, t in ipairs(C.Techniques) do if F.ownsTech(data, t.id) and not t.swap and not t.still then table.insert(own, t) end end table.sort(own, function(a, b2) return a.factor / a.cooldown > b2.factor / b2.cooldown end)
	for i, s in ipairs(C.TechSlots) do if own[i] and data.rebirths >= C.SlotRebirth[s] and data.techSlots[s] ~= own[i].id then ask("EquipTech", s, own[i].id) end end
end
local function freebies()
	for i = 1, #C.Surges do if (d().surges[i] or 0) <= Sim.os.time() then ask("Surge", i) end end
	for i in ipairs(C.Gifts) do ask("ClaimGift", i) end
	for kind, list in { daily = C.Today(math.floor(Sim.os.time() / 86400)), weekly = C.Quests.weekly } do for _, q in ipairs(list) do if not (d().quests[kind .. "Claimed"] or {})[q.id] and ((d().quests[kind] or {})[q.id] or 0) >= q.goal * (q.unit or 1) then ask("ClaimQuest", kind, q.id) end end end
	Sim.run(0.05, nil, 0.05)
end
-- a trial: not fought here (duel tests do that); it costs the time of one to three tries and is then won
local trials = 0 local S_live = require(root.Services.LiveService)
local function trial()
	local data = d() local g = C.Guardians[data.guardianTier + 1] if data.guardianTier < C.MainGuardians and F.trialOpen(data, g) then local t = 150 * (dice:NextNumber() < skill and 1 or 2) for _ = 1, t do step(1) end data.trials[g.id] = true trials += 1 S_live.Deed(me, "duels", 1) end
end
local bossTimes = {} local bar = {} -- share of the advised Chi it dares with, per island
-- which way is out of marked ground, and does it hit here?
local function hits(z, p)
	local off = Vector3.new(p.X - (z.p and z.p.X or 0), 0, p.Z - (z.p and z.p.Z or 0))
	if z.k == "line" then local a = off:Dot(z.d) local s = off - z.d * a return a > -3 and a < z.l + 2 and s.Magnitude < z.w + 2, s.Magnitude > 0.1 and s.Unit or Vector3.new(-z.d.Z, 0, z.d.X) end
	if z.k == "ring" then return off.Magnitude < z.r and off.Magnitude > z.n - 2, -(off.Magnitude > 0.1 and off.Unit or Vector3.zero) end
	if z.k == "safe" then local best, bd for _, s in ipairs(z.spots) do local v = Vector3.new(s.p.X - p.X, 0, s.p.Z - p.Z) if not bd or v.Magnitude < bd then best, bd = s, v.Magnitude if v.Magnitude < s.r - 2 then return false end z.way = v.Unit end end return true, z.way end
	if z.k == "wave" then return false end
	return off.Magnitude < z.r + 2, off.Magnitude > 0.1 and off.Unit or Vector3.new(1, 0, 0)
end
local best0, reb0, tier0, gl, rl = 0, 0, 1, {}, {}
local w0, wb = 1, 0
local function milestones()
	local x = d()
	if x.world.max > w0 then w0, wb = x.world.max, 0 say(stamp(), "ISLAND WORLD", w0, "chi", Fmt.num(x.chi), "rate", Fmt.num(F.breakdown(x, 1).total), "reb", x.rebirths, "tier", x.guardianTier, "rank", x.rank, "bond", F.progress(x, "bond"), "souls", x.souls) elseif w0 > 1 and bestOf() > wb then wb = bestOf() say(stamp(), "ISLAND W" .. w0 .. " boss", wb) end
	if x.bestStage > best0 then best0 = x.bestStage say(stamp(), "ISLAND", x.bestStage, "chi", Fmt.num(x.chi), "of advised", string.format("%.2f", x.chi / C.Stages[x.bestStage].rec), "rate/s", Fmt.num(F.breakdown(x, 1).total), "rebirths", x.rebirths, "tier", x.guardianTier, "awaken", F.awakenLevel(x, x.guardian), "beast", x.beast, "summons", string.format("%.1f", F.summonMult(x)), "coins earned", Fmt.num(x.stats.coinsEarned), "falls", kos, "souls", x.souls, "gear", string.format("%.2f/%.2f", F.breakdown(x, 1).gear, 1 + require(root.Shared.Talismans).Stats(x).dmg)) marks[best0] = clock() end
	if x.guardianTier > tier0 then tier0 = x.guardianTier table.insert(gl, string.format("%s@%d", C.Guardians[tier0].id, clock() // 60)) end
	if x.rebirths >= reb0 + (reb0 < 5 and 1 or 5) then reb0 = x.rebirths table.insert(rl, string.format("%d@%d", reb0, clock() // 60)) end
end
local DT, hop = 0.1, nil
local boss0
local function fight(only)
	-- walks a run as far as it goes
	local zone = 1 for z = 1, #C.Zones do if F.zoneUnlocked(d(), z) then zone = z end end if only then zone = only end
	local i = C.Zones[zone].first ask("Travel", zone) step(0.2) place(C.StageEntry(i) + Vector3.new(0, 4, 0)) step(0.3)
	local waited, since = 0, clock()
	boss0 = nil
	while St.InRun(me) do
		if clock() > minutes * 60 then return end
		local list = St.Targets(me)
		local data = d()
		if #list > 0 then
			waited = 0
			local b for _, e in ipairs(list) do if e.boss then b = e end end if b and not boss0 then boss0 = clock() end
			local near, nd for _, e in ipairs(list) do local v = (Vector3.new(e.pos.X, pos.Y, e.pos.Z) - pos).Magnitude if not nd or v < nd then near, nd = e, v end end
			local dir = look(near.pos)
			local out, soon
			for n = #zonesDanger, 1, -1 do local z = zonesDanger[n]
				local left = z.at - Sim.now()
				if z.k == "wave" then
					-- jumps over the shockwave: lifted while it passes
					local t = z.at + (Vector3.new(z.p.X - pos.X, 0, z.p.Z - pos.Z)).Magnitude / z.s - Sim.now()
					if z.dodge and t < 0.25 and t > -0.2 then hop = Sim.now() + 0.4 end
					if left < -2 then table.remove(zonesDanger, n) end
				elseif left < -0.05 then table.remove(zonesDanger, n)
				elseif z.dodge then local inside, way = hits(z, pos) if inside then out = way soon = math.min(soon or 9, left) end end
			end
			-- perfect parry: raised right before it lands, when there is no way out any more
			if soon and soon < 0.25 and dice:NextNumber() < skill * 0.6 then act("V", dir) end
			if out then walk(pos + out * 20, DT) elseif nd > near.radius + 6 then walk(near.pos + Vector3.new(0, 4, 0), DT) end
			if hop and hop > Sim.now() then me.Character:PivotTo(CFrame.new(pos.X, near.pos.Y + 9, pos.Z)) elseif hop then hop = nil place(Vector3.new(pos.X, near.pos.Y + 4, pos.Z)) end
			if nd < near.radius + 30 then for _, s in ipairs({ "R", "Z", "E", "Q", "T" }) do if dice:NextNumber() < skill * 0.5 then act(s, dir, near.pos) end end end
			if (me:GetAttribute("Ult") or 0) >= 100 and data.beast ~= "" and near.boss and dice:NextNumber() < 0.3 then act("F", dir) end
			if nd < near.radius + 14 and dice:NextNumber() < 0.55 + 0.4 * skill then act("M1", dir, 1) end
			local hum = me.Character.Humanoid if hum.Health < hum.MaxHealth * 0.6 and dice:NextNumber() < 0.2 * skill then act("V", dir) end
			step(DT)
		else
			local fell = false
			if me.Character.HumanoidRootPart.Anchored then
				step(1) local o = ask("KnockChoice", "wind") if o == false then ask("KnockChoice", "leave") fell = true end step(0.3)
				if fell then break end
			elseif St.RunOf(me).state ~= "cleared" and St.RunOf(me).state ~= "idle" then
				-- between waves: marked ground still counts, otherwise back to the middle
				step(DT)
			else
				-- cleared: on to the next island, or home from the last one
				if boss0 then table.insert(bossTimes, string.format("%d:%.0fs", i, clock() - boss0)) boss0 = nil end milestones()
				local here = i for n = 1, #C.Stages do if (C.StageCenter(n) - pos).Magnitude < 70 then here = n end end
				if only and here >= only * 3 then ask("Travel", 0) step(0.3) break end if here < #C.Stages and data.chi > recOf(here + 1) * 0.05 then local to = C.StageEntry(here + 1) + Vector3.new(0, 4, 0) for _ = 1, 100 do if walk(to, DT) < 2 then break end step(DT) end i = here + 1 else ask("Travel", 0) step(0.3) end
				waited += 1 step(0.3) if waited > 12 then ask("Travel", 0) step(0.3) break end
			end
		end
	end
	ask("Travel", 0) step(0.3) milestones()
end
-- the simulator takes everybody for the owner: a player like any other has none of the guardians that are given away
do local x = d() for _, id in { "varekh", "caldrith", "salvation" } do x.relicGuardians[id] = nil end if not F.ownsGuardian(x, x.guardian) then x.guardian = "monk" end me:SetAttribute("Admin", nil) end
for _, code in ipairs(SimArgs[5] == "nocode" and {} or { "GUARDIAN", "PLUSONE", "HANDSEAL", "BOSSTIME" }) do ask("RedeemCode", code) step(0.3) end ask("ClaimDaily") ask("Tutorial", 1)
local at = tonumber(string.match(SimArgs[9] or "", "^at(%d+)$")) or SimArgs[9] == "world" and #C.Stages
local bought, income0 = {}, 0 local fights = 0
if at then -- where the plan (tools/pace.py) expects a player who has cleared `at` islands
	local R = { [5] = 10, [10] = 16, [15] = 25, [20] = 35, [25] = 43, [30] = 50, [35] = 57, [40] = 62, [45] = 67 }
	local x = d() local k = 1 for n = 2, C.MainGuardians do if at > C.Guardians[n].needBest then k = n end end
	x.bestStage, x.rebirths, x.guardianTier, x.guardian, x.rank, x.tutorial, x.goal = at, R[at] or 25, k, C.Guardians[k].id, ({ [5] = 14, [10] = 25, [15] = 40, [20] = 55, [25] = 70, [30] = 85, [35] = 95, [40] = 105, [45] = 115 })[at] or 40, 8, 999 x.duel.echo = k
	x.coins, x.souls, x.dust, x.chi, x.seals = C.Stages[at].coins * 40, C.Guardians[k].souls // 3, 1500 + at * 120, C.Stages[at].rec * 0.1, 0 x.level = F.rebirthLevel(x.rebirths) - 15
	local BAT, SAT = { fox = 1, wolf = 4, bear = 7, tortoise = 11, qilin = 16, dragon = 23, phoenix = 30, serpent = 38 }, { bamboo = 1, storm = 5, celestial = 9, abyss = 18, void = 30 }
	for _, b in ipairs(C.Beasts) do if b.cost and BAT[b.id] <= at then x.beasts[b.id] = true x.beast = b.id end end for _, t in ipairs(C.Techniques) do if t.source == "dojo" and t.needBest < at - 2 then x.techs[t.id] = true end end
	for z = 1, Fg and at // 3 or 0 do x.mats["m" .. z], x.mats["c" .. z] = 30, 3 end
	x.upgrades = { crit = 10, coins = at >= 30 and 17 or at >= 20 and 14 or 10, health = at >= 30 and 20 or at >= 20 and 16 or at >= 15 and 13 or 10, summons = at > 24 and 2 or 1, speed = 4 } for n = 1, k do x.awaken[C.Guardians[n].id] = n < k and 8 or 4 x.bond[C.Guardians[n].id] = { l = n < k and 14 or 10, x = 0 } end
	if at > 6 then x.relicGuardians.fan = true end if at > 20 then x.relicGuardians.reaper, x.stars.fan, x.beasts.tiger = true, 1, true end if at > 36 then x.relicGuardians.crimson, x.stars.reaper, x.beasts.starroc = true, 2, true end
	if at >= #C.Stages then x.world = { tier = 2, max = 2, bosses = {} } end for _ = 1, 30 do require(root.Services.LootService).Drop(me, at, nil, 1) end ask("WearBest")
	local scroll for _, sc in ipairs(C.Scrolls) do if at >= SAT[sc.id] then scroll = sc end end for i = 1, 5 do x.summons[tostring(500 + i)] = { id = scroll.summons[3][1] } end ask("EquipBest") x.stats.coinsEarned = 0
	say("START at", at, "tier", k, "rate/s", Fmt.num(F.breakdown(x, 1).total), "chi", Fmt.num(x.chi), "= of next", string.format("%.2f", x.chi / recOf(math.min(#C.Stages, at + 1))))
end
local trips = 0
local dare, lastBest = SimArgs[7] and tonumber(SimArgs[7]) or 0.1, 0
while clock() < minutes * 60 do
	freebies() trial() shop() milestones() ask("ClaimSeason")
	local data = d()
	-- a rebirth when it comes cheap, never right before a fight that is within reach
	local target = math.min(#C.Stages, bestOf() + 1)
	if data.level >= F.rebirthLevel(data.rebirths) and (SimArgs[6] == "11" or data.chi < recOf(target) * dare * 0.6 or data.chi / F.breakdown(data, 1).total < 400) then ask("Rebirth") step(0.2) end
	-- a form waits for something from another realm: over there for a while
	local lvl = F.awakenLevel(data, data.guardian)
	if Fg and SimArgs[10] ~= "train" and lvl < C.Awaken.maxLevel and select(2, F.awakenGate(data, data.guardian)) == "mats" and dice:NextNumber() < 0.5 then
		local z for _, m in ipairs(F.awakenMats(data, data.guardian, lvl)) do if Fg.Has(data, m[1]) < m[2] then z = Fg.MatById[m[1]].realm end end
		if z and data.chi >= recOf(z * 3) * dare and F.zoneUnlocked(data, z) then trips += 1 fight(z) shop() end
	end
	if data.chi >= recOf(target) * dare or (data.chi >= recOf(math.max(1, bestOf())) * 2 and dice:NextNumber() < 0.5) or SimArgs[10] ~= "train" and data.chi >= recOf(math.max(1, bestOf())) * dare * 0.6 and dice:NextNumber() < 0.3 then
		local before, w0, k = bestOf(), F.world(data), kos fight() shop()
		if bestOf() > before or F.world(d()) > w0 then dare = math.max(SimArgs[7] and tonumber(SimArgs[7]) or 0.1, dare * 0.7) elseif kos > k then dare = math.min(3, dare * 1.35) end
		if not at and d().bestStage >= #C.Stages and not marks.done then marks.done = clock() say(stamp(), "FINISHED the last island") if not SimArgs[8] then break end end
	else
		-- train: the best ground it may use, striking all the while
		local ground for n, g in ipairs(C.Training) do if data.rebirths >= g.rebirths then ground = g end end
		local station = workspace.Map.Training:FindFirstChild(ground.id) local z = station and station:FindFirstChild("Zone") if z then place(z.Position + Vector3.new(0, 1, 0)) end
		for _ = 1, 60 do if dice:NextNumber() < 0.55 + 0.4 * skill then act("M1", Vector3.new(0, 0, -1), 1) end step(0.17) end
	end
end
if Fg then local x = d() local g = {} for _, sl in ipairs(Fg.Slots) do table.insert(g, x.gear[sl.id] .. "+" .. tostring(x.gear.own[x.gear[sl.id]])) end local n, made = 0, 0 for _, v in x.mats do n += v end for _ in x.gear.own do made += 1 end say("  trips", trips, "forge: wears", table.concat(g, " "), "made", made, "materials left", n, "dust", x.dust) end
local x = d() local best = {} for id in pairs(x.relicGuardians) do table.insert(best, id) end say("  pearls", x.pearls, "draws", x.stats.pulls, "seals", x.seals, "drawn", table.concat(best, " ")) say(stamp(), "END island", x.bestStage, "chi", Fmt.num(x.chi), "rate", Fmt.num(F.breakdown(x, 1).total), "rebirths", x.rebirths, "tier", x.guardianTier, "wears", x.guardian, x.beast, "relics", x.relics, "coins", Fmt.num(x.coins), "falls", kos, "| bosses", table.concat(bossTimes, " ")) say("earned", Fmt.num(x.stats.coinsEarned or 0), "an hour", Fmt.num((x.stats.coinsEarned or 0) / clock() * 3600), "plan", Fmt.num(C.Stages[math.max(1, x.bestStage)].coins * 80), "souls", x.souls, "seals", x.seals, "draws", x.stats.pulls or 0, "next", C.Guardians[x.guardianTier + 1] and C.Guardians[x.guardianTier + 1].id .. " " .. Fmt.num(C.Guardians[x.guardianTier + 1].cost) .. " and souls " .. C.Guardians[x.guardianTier + 1].souls or "") say("rank", x.rank, "season", require(root.Shared.Live).TierOf(x.season.points), "world", x.world.max, "bond", F.progress(x, "bond"), "goal", x.goal) say("guardians", table.concat(gl, " ")) say("rebirths", table.concat(rl, " "))
for i, t in said do say("SAID", t) end finish("play")
