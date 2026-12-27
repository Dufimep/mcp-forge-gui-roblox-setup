-- ServerScriptService.Server.Services.LiveService (ModuleScript)
-- The long road, server side: Rank, Bond, season steps, World Tiers, the event of the week. Everything is earned
-- through Deed(), which RewardService calls for each thing the server has already confirmed.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Live = require(ReplicatedStorage.Shared.Live)

local LiveService = {}
local S

function LiveService.Init(services)
	S = services
end

-- the event of the week; looked up at most once a minute
local event, eventAt = nil, ""
function LiveService.Event()
	local now = math.floor(os.time() / 60) .. (Live.Updates.force or "") .. "/" .. S.Abuse.Version
	if now ~= eventAt then
		event, eventAt = Live.Event(os.time()), now
		if S.Abuse.Active() then -- what an admin has started comes on top
			event = table.clone(event)
			for _, key in ipairs({ "coins", "elites", "lucky", "loot", "bond", "points", "titan" }) do
				event[key] = (event[key] or 1) * S.Abuse.Factor(key)
			end
		end
	end
	return event
end

-- Hands out a reward of the season, a rank or a world. Returns the words for it.
local function pay(player, data, def)
	if def.talisman then
		local item = S.Loot.Drop(player, Formulas.lootPower(data), nil, 0.5, def.talisman)
		return "A " .. require(ReplicatedStorage.Shared.Talismans).Order[item.r] .. " jewel"
	end
	return S.Reward.Grant(player, def)
end

-- Seasons ----------------------------------------------------------------------------------------------------
-- A new season: what was reached but not claimed in the old one is paid first, then the count starts again.
local function rollSeason(player, data)
	local season = Live.Season(os.time())
	local mine = data.season
	if mine.n == season.n then
		return
	end
	if mine.n > 0 and mine.n < season.n then
		local tier = math.min((Live.TierOf(mine.points)), mine.got + 60)
		local paid = 0
		while mine.got < tier do
			mine.got += 1
			paid += 1
			pay(player, data, Live.Reward(mine.got))
		end
		if tier >= Live.Tiers and not mine.done then
			mine.won += 1
		end
		if paid > 0 then
			S.Sync.Toast(player, "Last season's " .. paid .. " open rewards are yours", "good")
		end
	end
	data.season = { n = season.n, points = 0, got = 0, won = mine.won or 0 }
	S.Sync.MarkDirty(player)
end

local function addPoints(player, data, amount)
	rollSeason(player, data)
	local mine = data.season
	local before = Live.TierOf(mine.points)
	amount *= Formulas.perk(data, "vip") and 1.25 or 1
	mine.points += amount * (Live.Weekend(os.time()) and Live.Updates.Weekend or 1)
	local tier = Live.TierOf(mine.points)
	if tier > before then
		if tier >= Live.Tiers and not mine.done then
			mine.done = true
			mine.won += 1
		end
		S.Sync.Fx(player, "SeasonStep", tier)
		S.Sync.MarkDirty(player)
	end
	-- Rank: the level that stays
	data.rankXp += amount
	local rose = 0
	while data.rankXp >= Formulas.rankNeed(data.rank) and rose < 50 do
		data.rankXp -= Formulas.rankNeed(data.rank)
		data.rank += 1
		rose += 1
		local r = data.rank
		data.relics += 4 + math.floor(r / 5)
		if r % 5 == 0 then
			data.souls += 2 + math.floor(r / 10)
		end
		if r % Config.RankPearls.every == 0 then
			S.Gate.Give(data, Config.RankPearls.pearls)
		end
		if r % 10 == 0 then
			pay(player, data, { talisman = math.min(6, 3 + math.floor(r / 20)) })
		end
	end
	if rose > 0 then
		S.Sync.Fx(player, "RankUp", data.rank)
		S.Sync.MarkDirty(player)
	end
end

-- Bond -------------------------------------------------------------------------------------------------------------
local function addBond(player, data, amount)
	local id = data.guardian
	if not Formulas.ownsGuardian(data, id) then
		return -- on trial from the admin panel
	end
	local b = data.bond[id]
	if not b then
		b = { l = 1, x = 0 }
		data.bond[id] = b
	end
	local cap = Formulas.bondCap(data)
	if b.l >= cap then
		return
	end
	b.x += amount * (LiveService.Event().bond or 1) * ((data.potions.bond or 0) > 0 and 2 or 1)
	local rose = false
	while b.l < cap and b.x >= Formulas.bondNeed(b.l) do
		b.x -= Formulas.bondNeed(b.l)
		b.l += 1
		rose = true
		if b.l % 10 == 0 then
			data.souls += b.l / 10 * 3
		end
	end
	if b.l >= cap then
		b.x = 0
	end
	if rose then
		S.Sync.Fx(player, "BondUp", id, b.l)
		S.Sync.MarkDirty(player)
	end
end

function LiveService.Deed(player, id, amount)
	local data = S.Data.Get(player)
	local deeds = Config.Deeds
	if data and deeds.points[id] then
		addPoints(player, data, deeds.points[id] * amount * (LiveService.Event().points or 1))
	end
	if data and deeds.bond[id] then
		addBond(player, data, deeds.bond[id] * amount)
	end
end

-- Claims every open step at once (at most ten a request, the button stays lit for the rest).
function LiveService.ClaimSeason(player)
	local data = S.Data.Get(player)
	rollSeason(player, data)
	local mine = data.season
	local tier = Live.TierOf(mine.points)
	if mine.got >= tier then
		return false, "Nothing to claim yet"
	end
	local words = {}
	for _ = 1, 10 do
		if mine.got >= tier then
			break
		end
		mine.got += 1
		table.insert(words, pay(player, data, Live.Reward(mine.got)))
	end
	S.Sync.Fx(player, "Reward", #words == 1 and words[1] or #words .. " season rewards")
	S.Sync.MarkDirty(player)
	return true
end

-- World Tiers ---------------------------------------------------------------------------------------------------------
local function openNext(player, data)
	local w = data.world
	w.max += 1
	w.tier, w.bosses = w.max, {}
	data.souls += Config.World.souls * w.max
	pay(player, data, { talisman = math.min(7, 4 + math.floor(w.max / 2)) })
	S.Sync.Fx(player, "WorldUp", w.max)
	S.Sync.MarkDirty(player)
end

-- Called when a realm's boss falls on an island. tier: the World Tier of that run.
function LiveService.RealmBoss(player, zone, tier)
	local data = S.Data.Get(player)
	local w = data.world
	if tier ~= w.max then
		return
	end
	if tier == 1 then
		if data.bestStage >= #Config.Stages then
			openNext(player, data)
		end
		return
	end
	w.bosses["z" .. zone] = true
	for z = 1, #Config.Zones do
		if not w.bosses["z" .. z] then
			return
		end
	end
	openNext(player, data)
end

function LiveService.SetWorld(player, tier)
	local data = S.Data.Get(player)
	tier = tonumber(tier)
	if not tier or tier ~= tier or tier % 1 ~= 0 or tier < 1 or tier > data.world.max then
		return false, "That World Tier is still closed"
	end
	if S.Stage.InRun(player) then
		return false, "Return to the hub first"
	end
	data.world.tier = tier
	S.Sync.MarkDirty(player)
	return true
end

-- Admin panel only (AdminService has checked who asks). Every path runs through the same rules as real play.
function LiveService.Give(player, what, v)
	local data = S.Data.Get(player)
	if what == "rank" then
		for _ = 1, v do
			addPoints(player, data, 0) -- rolls the season
			data.rankXp += Formulas.rankNeed(data.rank)
			addPoints(player, data, 0)
		end
		return "Rank " .. data.rank
	elseif what == "bond" then
		if not Formulas.ownsGuardian(data, data.guardian) then
			return nil, "Only a guardian you own has a Bond"
		end
		for _ = 1, v do
			local b = data.bond[data.guardian]
			addBond(player, data, (Formulas.bondNeed(b and b.l or 1) - (b and b.x or 0)) / (LiveService.Event().bond or 1) / ((data.potions.bond or 0) > 0 and 2 or 1))
		end
		return "Bond " .. (data.bond[data.guardian] and data.bond[data.guardian].l or 1)
	elseif what == "season" then
		addPoints(player, data, v)
		return "+" .. v .. " season points"
	end
	if data.world.max >= 99 then
		return nil, "No higher World Tier"
	end
	openNext(player, data)
	return "World Tier " .. data.world.max .. " is open"
end

function LiveService.SeenNews(player)
	S.Data.Get(player).seen = Live.Updates.Version
	S.Sync.MarkDirty(player)
	return true
end

function LiveService.OnProfileLoaded(player, data)
	if data.stats.playtime == 0 then
		data.seen = Live.Updates.Version -- nothing is news to a new player
	end
	-- a save from before the realms beyond the Gate: back on the first road, with Seals for every lord already beaten
	if not data.v3 then
		data.v3 = true
		data.seals += 3
		if data.stats.playtime > 0 then
			data.seals += 3 * math.floor(data.bestStage / 3)
			if data.bestStage < #Config.Stages then
				data.world.tier = 1
			end
		end
	end
	-- a save from before the Moon Pearls: a purse to begin with
	if not data.v31 then
		data.v31 = true
		S.Gate.Give(data, data.stats.playtime > 0 and 600 or 100)
	end
	-- a save from before World Tiers that already cleared everything
	if data.world.max == 1 and data.bestStage >= #Config.Stages then
		data.world.max, data.world.tier = 2, 2
	end
	data.world.tier = math.clamp(data.world.tier, 1, data.world.max)
	rollSeason(player, data)
end

return LiveService
