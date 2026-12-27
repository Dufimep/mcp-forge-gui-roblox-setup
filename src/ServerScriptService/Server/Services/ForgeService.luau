-- ServerScriptService.Server.Services.ForgeService (ModuleScript)
-- Materials, ores and the Forge: who drops what, what may be made, worn, improved, refined and melted. The client names a
-- recipe or a mix and says how the work went; that word is clamped, has to have taken its time, and only moves the odds. Every
-- price and every roll is worked out here.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Forge = require(ReplicatedStorage.Shared.Forge)
local Potions = require(ReplicatedStorage.Shared.Potions)

local ForgeService = {}
local S
local rng = Random.new()
local D = Forge.Drop
local jobs = {} -- [player] = the work on the anvil: { what, at, ... }

function ForgeService.Init(services)
	S = services
end

local function add(data, id, n)
	data.mats[id] = math.min(D.most, (data.mats[id] or 0) + n)
	data.met[id] = true
	return { id, n }
end
ForgeService.Add = add

function ForgeService.Give(player, id, n)
	local data = S.Data.Get(player)
	if not data or not Forge.MatById[id] or n <= 0 then
		return
	end
	add(data, id, n)
	S.Sync.MarkDirty(player)
end

-- Which ore an island gives this time: mostly its own, now and then one of the same realm's islands before it.
local function islandOre(island)
	local first = island - (island - 1) % 3
	return "o" .. (rng:NextNumber() < D.own and island or rng:NextInteger(first, island))
end
-- The rare vein that turned up, or nil. kind: a key of Forge.VeinChance; share: for one of many foes
local function vein(player, island, kind, share)
	local c = Forge.VeinChance[kind]
	local luck = S.Loot.Mods(player).luck
	if rng:NextNumber() >= (c[1] + c[2] * island) * (share or 1) * (1 + luck * 0.5) * S.Abuse.Factor("veins") then
		return nil
	end
	local w, total = Forge.VeinOdds(island, luck)
	local x, rank = rng:NextNumber() * total, 1
	for i, v in ipairs(w) do
		x -= v
		if x <= 0 then
			rank = i
			break
		end
	end
	return "v" .. (rank * 2 - rng:NextInteger(0, 1))
end
ForgeService.Vein = vein

-- Harvest Moon and whatever the admins have set loose
local function plenty(data)
	return (Potions.On(data, "harvest") and 2 or 1) * S.Abuse.Factor("mats")
end

-- A wave is over: ores for it, more with every wave; after the last one the island's chest, with a chance of better things.
function ForgeService.Wave(player, run, n, last)
	local data = S.Data.Get(player)
	local list, k = {}, plenty(data)
	table.insert(list, add(data, islandOre(run.stage), math.floor((1 + n) * k)))
	if last then
		table.insert(list, add(data, "o" .. run.stage, math.floor(3 * k)))
		local v = vein(player, run.stage, "chest")
		if v then
			table.insert(list, add(data, v, 1))
		end
	end
	return list
end

-- A foe fell on an island: what it carried, as { { id, n }, ... } for the client to show.
-- first: this lord had never been beaten before. heft: how many plain foes this one was worth.
function ForgeService.Fell(player, run, e, first, heft)
	local data = S.Data.Get(player)
	local realm = math.ceil(run.stage / 3)
	local list, k = {}, plenty(data) * (heft or 1)
	local ev = Forge.Now(os.time())
	local function give(id, n)
		table.insert(list, add(data, id, math.max(1, math.floor(n * k))))
	end
	local kind, share = nil, 1
	if e.add then
		return list
	elseif e.boss then
		kind = "lord"
		give("m" .. realm, D.lord)
		give("o" .. run.stage, D.oreLord)
		local key = tostring(realm)
		local dry = (data.coreDry[key] or 0) + 1
		local cores = first and D.first or (dry >= D.sure or rng:NextNumber() < math.min(0.9, D.core + 0.06 * (run.world - 1))) and 1 or 0
		if cores > 0 then
			table.insert(list, add(data, "c" .. realm, cores))
			dry = 0
		end
		data.coreDry[key] = dry
		if ev then
			give(ev.mat, D.eventLord)
		end
	elseif e.lucky then
		kind = "lucky"
		give("m" .. realm, D.lucky)
		give("o" .. run.stage, D.oreLucky)
	elseif e.elite then
		kind = "elite"
		give("m" .. realm, rng:NextInteger(D.elite[1], D.elite[2]))
		give(islandOre(run.stage), D.oreElite)
		if ev then
			give(ev.mat, D.eventElite)
		end
	else
		-- the same handful an island, however many foes it sends
		local foes = 0
		for _, w in ipairs(Config.Stages[run.stage].waves) do
			foes += w.n
		end
		kind, share = "foes", 1 / math.max(1, foes)
		if rng:NextNumber() < math.min(0.6, D.mobs / math.max(1, foes)) then
			give("m" .. realm, 1)
		end
		if rng:NextNumber() < math.min(0.8, D.ore / math.max(1, foes)) then
			give(islandOre(run.stage), 1)
		end
		if ev and rng:NextNumber() < D.event then
			give(ev.mat, 1)
		end
	end
	local v = vein(player, run.stage, kind, share)
	if v then
		table.insert(list, add(data, v, 1))
	end
	return list
end

-- A world boss carries a core of the newest realm this player walks in.
function ForgeService.Titan(player)
	local data = S.Data.Get(player)
	local id = "c" .. Forge.Realm(data)
	add(data, id, D.titan)
	return Forge.MatById[id].name
end

local function pay(player, data, cost)
	local why = Forge.Missing(data, cost)
	if why then
		return false, string.find(why, "/", 1, true) and "Still needs " .. why or why
	end
	for _, m in ipairs(cost.mats) do
		data.mats[m[1]] -= m[2]
		if data.mats[m[1]] <= 0 then
			data.mats[m[1]] = nil
		end
	end
	data.coins -= cost.coins or 0
	S.Sync.MarkDirty(player)
	return true
end

-- May this recipe be worked now? Returns its definition, or nil and why not.
local function recipe(data, id)
	local def = type(id) == "string" and Forge.ItemById[id]
	if not def then
		return nil, "Unknown recipe"
	elseif not Forge.Knows(data, def) then
		return nil, "You don't know this recipe yet"
	end
	if def.event then
		if not Forge.Open(def.event, os.time()) then
			return nil, "This recipe is only open on its own days"
		end
	elseif def.month then
		return nil, "This one is won, not made"
	elseif data.bestStage < def.realm * 3 - 2 then
		return nil, "Clear island " .. def.realm * 3 - 2 .. " first"
	end
	return def
end

local function count(t)
	local n = 0
	for _ in pairs(t) do
		n += 1
	end
	return n
end

-- the main line of a piece, to see which of two is the better one
local function worth(data, id)
	local def = Forge.Def(data, id)
	local level = def and Forge.Level(data, id)
	return level and Forge.Lines(def, Forge.RealmOf(def, data), level, Forge.Quality(data, id))[1][2] or 0
end
ForgeService.Worth = worth

local function rolls()
	return { rng:NextNumber(), rng:NextNumber() }
end

-- A recipe is worked. skill: 0..1. Made before: it is forged anew and the better of the two is kept.
local function makeRecipe(player, data, def, skill)
	local ok, why = pay(player, data, Forge.Cost(def, data))
	if not ok then
		return false, why
	end
	local q = Forge.Turn(skill, 1, rolls(), true)
	local again = data.gear.own[def.id] ~= nil
	local before = again and Forge.Quality(data, def.id) or nil
	if not again then
		data.gear.own[def.id] = 0
	end
	data.gear.q[def.id] = math.max(q, before or 0)
	data.stats.crafted += 1
	-- the new piece goes on when it beats the one worn
	if data.gear[def.slot] ~= def.id and worth(data, def.id) > worth(data, data.gear[def.slot]) then
		data.gear[def.slot] = def.id
	end
	S.Sync.Fx(player, "Crafted", def.id, q, before)
	S.Reward.AddProgress(player, "forge", 1)
	S.Loot.Changed(player)
	return true
end

local LINES = { "dmg", "chi", "strike", "tech", "ult", "summon", "crit", "critdmg", "health", "coins", "luck", "spirit", "guard", "brk" }
local function makeOwn(player, data, kind, ores, heart, skill)
	local mix, bad = Forge.Mix(kind, ores, heart)
	if not mix then
		return false, bad
	elseif count(data.gear.made) >= Forge.MostMade then
		return false, "Your rack is full. Melt something first"
	end
	local ok, why = pay(player, data, Forge.MixCost(kind, ores, heart, mix))
	if not ok then
		return false, why
	end
	local q = Forge.Turn(skill, mix.h, rolls())
	local rank, at = Forge.Rank(q)
	local made = { k = kind.id, g = mix.g, q = q, l = 0, t = mix.t, o = mix.o, u = at >= 5 and mix.u or nil }
	if rank[4] > 0 then -- the better ranks bring lines and a name of their own
		made.x = {}
		local pool = table.clone(LINES)
		for i = 1, rank[4] do
			made.x[i] = { table.remove(pool, rng:NextInteger(1, #pool)), math.floor(rng:NextNumber(0.7, 1.3) * 100) / 100 }
		end
	end
	if at >= 7 then
		made.n = rng:NextInteger(1, #Forge.Names)
	end
	local id = "x" .. data.gear.next
	data.gear.next += 1
	data.gear.made[id] = made
	data.stats.crafted += 1
	if worth(data, id) > worth(data, data.gear[kind.slot]) then
		data.gear[kind.slot] = id
	end
	S.Sync.Fx(player, "Crafted", id, q, nil, made)
	S.Reward.AddProgress(player, "forge", 1)
	S.Loot.Changed(player)
	return true
end

-- In a hurry, without a hand on the hammer.
function ForgeService.Craft(player, id)
	local data = S.Data.Get(player)
	local def, why = recipe(data, id)
	if not def then
		return false, why
	end
	return makeRecipe(player, data, def, 0.35)
end

-- Work begins: nothing is paid yet, but it all has to be there. what: a recipe's id, or a mould with ores and maybe a heart.
function ForgeService.Begin(player, what, ores, heart)
	local data = S.Data.Get(player)
	if S.Duel.Busy(player) or S.Stage.InRun(player) then
		return false, "Finish the fight first"
	end
	local job = { at = os.clock() }
	local cost
	local kind = type(what) == "string" and Forge.KindById[what]
	if kind then
		if data.bestStage < kind.from then
			return false, "This mould is found on island " .. kind.from
		end
		if heart ~= nil and not (type(heart) == "string" and Forge.MatById[heart] and Forge.MatById[heart].core) then
			return false, "That is no heart"
		end
		local mix, bad = Forge.Mix(kind, ores, heart)
		if not mix then
			return false, bad
		end
		-- a copy: what the client sent does not stay in its hands
		job.kind, job.heart, job.ores = kind, heart, {}
		for i, x in ipairs(ores) do
			job.ores[i] = { x[1], x[2] }
		end
		cost = Forge.MixCost(kind, job.ores, heart, mix)
	else
		local def, bad = recipe(data, what)
		if not def then
			return false, bad
		end
		job.def = def
		cost = Forge.Cost(def, data)
	end
	local why = Forge.Missing(data, cost)
	if why then
		return false, string.find(why, "/", 1, true) and "Still needs " .. why or why
	end
	jobs[player] = job
	return true
end

-- How each step went, 0..1. Nobody hammers a blade in two seconds: work that came back too fast counts as hurried.
local STEPS = { { "melt", 0.2 }, { "pour", 0.2 }, { "hammer", 0.4 }, { "quench", 0.2 } }
ForgeService.Least = 7
function ForgeService.Finish(player, scores)
	local data = S.Data.Get(player)
	local job = jobs[player]
	jobs[player] = nil
	if not job then
		return false, "The fire is cold. Start again"
	end
	local skill = 0
	for _, st in ipairs(STEPS) do
		local v = type(scores) == "table" and scores[st[1]]
		skill += (type(v) == "number" and v == v and math.clamp(v, 0, 1) or 0) * st[2]
	end
	if os.clock() - job.at < ForgeService.Least then
		skill = math.min(skill, 0.35)
	end
	if job.kind then
		return makeOwn(player, data, job.kind, job.ores, job.heart, skill)
	end
	-- the days may have ended while the iron was hot
	local def, why = recipe(data, job.def.id)
	if not def then
		return false, why
	end
	return makeRecipe(player, data, def, skill)
end
function ForgeService.Stop(player)
	jobs[player] = nil
	return true
end

-- A piece of one's own goes back into the fire: a part of its ores returns, more of a good one.
function ForgeService.Break(player, id)
	local data = S.Data.Get(player)
	local made = type(id) == "string" and data.gear.made[id]
	local def = made and Forge.Def(data, id)
	if not def then
		return false, "There is no such piece"
	elseif data.gear[def.slot] == id then
		return false, "Take it off first"
	end
	data.gear.made[id] = nil
	local back = def.ore.vein and 1 or math.max(1, math.floor(Forge.KindById[def.kind].ores * 0.35))
	add(data, made.o, back)
	S.Sync.Fx(player, "Reward", "+" .. back .. " " .. def.ore.name)
	S.Sync.MarkDirty(player)
	return true
end

function ForgeService.Up(player, id)
	local data = S.Data.Get(player)
	local def = type(id) == "string" and Forge.Def(data, id)
	local level = def and Forge.Level(data, id)
	if not level then
		return false, "Craft it first"
	elseif level >= Forge.MaxLevel then
		return false, "Already at max level"
	end
	local ok, why = pay(player, data, Forge.UpCost(def, level, data))
	if not ok then
		return false, why
	end
	if def.made then
		data.gear.made[id].l = level + 1
	else
		data.gear.own[id] = level + 1
	end
	S.Sync.Fx(player, "GearUp", id, level + 1)
	S.Loot.Changed(player)
	return true
end

function ForgeService.Wear(player, id)
	local data = S.Data.Get(player)
	local def = type(id) == "string" and Forge.Def(data, id)
	if not def or not Forge.Level(data, id) then
		return false, "You haven't made that"
	end
	data.gear[def.slot] = data.gear[def.slot] ~= id and id or ""
	S.Loot.Changed(player)
	return true
end

-- A flask is brewed.
function ForgeService.Brew(player, key)
	local data = S.Data.Get(player)
	local def = type(key) == "string" and Potions.ById[key]
	if not def then
		return false, "Unknown brew"
	elseif (data.flasks[key] or 0) >= Potions.Most then
		return false, "You can't carry more of these"
	end
	local ok, why = pay(player, data, Potions.Cost(def, data))
	if not ok then
		return false, why
	end
	data.flasks[key] = (data.flasks[key] or 0) + 1
	S.Sync.Fx(player, "Brewed", key)
	S.Reward.AddProgress(player, "brew", 1)
	S.Sync.MarkDirty(player)
	return true
end
function ForgeService.Flask(player, key, n)
	local data = S.Data.Get(player)
	data.flasks[key] = math.min(Potions.Most, (data.flasks[key] or 0) + (n or 1))
	S.Sync.MarkDirty(player)
	return Potions.ById[key].name
end
function ForgeService.Drink(player, key)
	local data = S.Data.Get(player)
	local def = type(key) == "string" and Potions.ById[key]
	if not def or (data.flasks[key] or 0) < 1 then
		return false, "You have none of these"
	elseif S.Duel.Busy(player) then
		return false, "Not in a duel"
	elseif (data.potions[key] or 0) + def.seconds > Potions.Cap then
		return false, "Enough of that for now"
	end
	data.flasks[key] = data.flasks[key] > 1 and data.flasks[key] - 1 or nil
	data.potions[key] = (data.potions[key] or 0) + def.seconds
	S.Sync.Fx(player, "Drank", key)
	S.Loot.Changed(player)
	return true
end

-- Many of a realm's material become one core of its lord.
function ForgeService.Refine(player, realm)
	local data = S.Data.Get(player)
	realm = tonumber(realm)
	if not realm or realm % 1 ~= 0 or not Config.Zones[realm] then
		return false, "Unknown realm"
	end
	local ok, why = pay(player, data, { mats = { { "m" .. realm, Forge.Refine } } })
	if not ok then
		return false, why
	end
	add(data, "c" .. realm, 1)
	S.Sync.Fx(player, "Reward", "+1 " .. Forge.MatById["c" .. realm].name)
	return true
end

function ForgeService.Melt(player, id)
	local data = S.Data.Get(player)
	local m = type(id) == "string" and Forge.MatById[id]
	if not m then
		return false, "Unknown material"
	elseif m.event and Forge.Open(m.event, os.time()) then
		return false, "Keep it: its recipes are still open"
	end
	local ok, why = pay(player, data, { mats = { { id, m.vein and Forge.Melt.vein or m.core and Forge.Melt.core or Forge.Melt.mat } } })
	if not ok then
		return false, why
	end
	local dust = Forge.MeltDust(id)
	data.dust += dust
	S.Sync.Fx(player, "Reward", "+" .. dust .. " Dust")
	return true
end

function ForgeService.Seal(player)
	local data = S.Data.Get(player)
	local today = math.floor(os.time() / 86400)
	if data.forgeDay.day ~= today then
		data.forgeDay = { day = today, n = 0 }
	end
	if data.forgeDay.n >= Forge.SealPerDay then
		return false, "Tomorrow the fire is ready for another Seal"
	end
	local ok, why = pay(player, data, Forge.SealCost(data))
	if not ok then
		return false, why
	end
	data.forgeDay.n += 1
	data.seals += 1
	S.Sync.Fx(player, "Reward", "+1 Spirit Seal")
	return true
end

-- What a guardian's next form takes out of the bag (ShopService has asked Formulas.awakenGate before).
function ForgeService.TakeForForm(player, data, id, level)
	return pay(player, data, { mats = Formulas.awakenMats(data, id, level) })
end

function ForgeService.OnProfileLoaded(_, data)
	-- a save from before the ores: what it holds and what it has made is known, and there is something to melt
	for id in pairs(data.mats) do
		data.met[id] = true
	end
	if not data.v44 then
		data.v44 = true
		for i = math.max(1, data.bestStage - 5), data.bestStage do
			add(data, "o" .. i, 6)
		end
		for z = 1, math.min(#Config.Zones, data.bestStage // 3) do
			data.met["m" .. z], data.met["c" .. z] = true, true
		end
	end
	for id, made in pairs(data.gear.made) do
		if type(made) ~= "table" or not Forge.KindById[made.k] or type(made.g) ~= "number" or type(made.t) ~= "table" then
			data.gear.made[id] = nil
		end
	end
	-- a recipe that is gone, or never was made, is not worn
	for _, slot in ipairs(Forge.Slots) do
		local id = data.gear[slot.id]
		if id ~= "" and not (Forge.Def(data, id) and Forge.Level(data, id)) then
			data.gear[slot.id] = ""
		end
	end
end

function ForgeService.Start()
	game:GetService("Players").PlayerRemoving:Connect(function(player)
		jobs[player] = nil
	end)
end

return ForgeService
