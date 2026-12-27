-- ServerScriptService.Server.Services.GateService (ModuleScript)
-- Moon Pearls and everything they pay for: draws at the Spirit Gate, the Pearl Shop, the daily Moon Blessing.
-- Every roll happens here, from the same tables the Details page shows. What you earned is spent before what you bought,
-- and what was bought for Robux never pays for a roll where Roblox forbids paid random items.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Gate = require(ReplicatedStorage.Shared.Gate)

local GateService = {}
local S
local rng = Random.new()

function GateService.Init(services)
	S = services
end

local LOG = 50 -- draws a save remembers

-- Seals and Pearls this player may roll with.
local function purse(player, data)
	local free = not S.Store.Restricted(player)
	return data.seals + (free and data.sealsPaid or 0), data.pearls + (free and data.pearlsPaid or 0)
end
GateService.Purse = purse

function GateService.Give(data, amount, paid)
	local key = paid and "pearlsPaid" or "pearls"
	data[key] += math.floor(amount)
end

-- Takes Pearls away. random: they pay for a roll. Answers whether it worked, and how many of them had been bought.
local function spend(player, data, cost, random)
	local restricted = S.Store.Restricted(player)
	local own, paid = data.pearls, data.pearlsPaid
	if cost > own + (random and restricted and 0 or paid) then
		return false, 0
	end
	local fromPaid
	if restricted and not random then
		fromPaid = math.min(cost, paid) -- there they can do nothing else with them
	else
		fromPaid = math.max(0, cost - own)
	end
	data.pearlsPaid -= fromPaid
	data.pearls -= cost - fromPaid
	return true, fromPaid
end

-- A guardian or beast: new, or one more star; past the last star it turns into Souls and Relics.
function GateService.Own(player, data, kind, id)
	local owned = kind == "guardian" and data.relicGuardians or data.beasts
	assert(kind ~= "guardian" or S.Admin.MayHold(player, id), "that guardian is nobody's to give")
	if not owned[id] then
		owned[id] = true
		return { new = true, stars = 0 }
	end
	local stars = data.stars[id] or 0
	if stars < Config.Gate.maxStars then
		data.stars[id] = stars + 1
		return { stars = stars + 1 }
	end
	data.souls += Config.Gate.full.souls
	data.relics += Config.Gate.full.relics
	return { stars = stars, full = true }
end

local function give(player, data, x)
	local r
	if x.guardian then
		r = GateService.Own(player, data, "guardian", x.guardian)
		r.kind, r.id = "guardian", x.guardian
	elseif x.beast then
		r = GateService.Own(player, data, "beast", x.beast)
		r.kind, r.id = "beast", x.beast
	elseif x.summon then
		S.Shop.AddSummon(data, x.summon)
		r = { kind = "summon", id = x.summon, new = true }
	elseif x.talisman then
		local t = S.Loot.Drop(player, Formulas.lootPower(data), nil, 0.5, x.talisman, true)
		t.b = true -- bound: what comes out of a draw is never traded
		r = { kind = "talisman", rarity = t.r, text = "Jewel" }
	else
		r = { kind = x.relics and "relics" or x.souls and "souls" or x.dust and "dust" or x.potion and "potion" or "coins", key = x.potion, text = S.Reward.Grant(player, x) }
	end
	r.top = x.top
	return r
end

-- One line of the log: when, where, what, and at which draw it came.
local function note(data, banner, r, n)
	table.insert(data.draws, 1, { t = os.time(), b = banner.id, k = r.kind, i = r.id or r.text or "", r = r.rarity, n = n, top = r.top, new = r.new })
	while #data.draws > LOG do
		table.remove(data.draws)
	end
end

function GateService.Draw(player, bannerId, count)
	local data = S.Data.Get(player)
	local banner = type(bannerId) == "string" and Gate.ById[bannerId]
	if not banner or (count ~= 1 and count ~= 10) then
		return false, "Unknown banner"
	end
	if S.Duel.Busy(player) or S.Stage.InRun(player) then
		return false, "Return to the hub first"
	end
	if banner.kind == "summon" and S.Shop.SummonCount(data) + count > Config.SummonSpace then
		return false, "Spirit storage is full. Fuse or release some first"
	end
	-- Seals first, then Pearls for whatever is missing
	local seals, pearls = purse(player, data)
	local use, cost = Gate.Price(banner, count, seals)
	if cost > pearls or not spend(player, data, cost, true) then
		return false, "Not enough Moon Pearls"
	end
	local own = math.min(use, data.seals)
	data.seals -= own
	data.sealsPaid -= use - own
	local out, now = {}, os.time()
	local id = banner.id
	for _ = 1, count do
		local at = Gate.At(data, banner)
		local x = Gate.Pick(Gate.Odds(banner, at, now), rng:NextNumber())
		data.pity[id] = x.top and 0 or at.n + 1
		data.tens[id] = (x.top or x.epic) and 0 or at.ten + 1
		if x.top and banner.star then
			data.sure[id] = not x.star or nil
		end
		data.stats.pulls += 1
		local r = give(player, data, x)
		r.star, r.epic = x.star, x.epic
		note(data, banner, r, at.n + 1)
		table.insert(out, r)
	end
	S.Reward.AddProgress(player, "pulls", count)
	S.Sync.Fx(player, "GateDraw", id, out)
	S.Sync.MarkDirty(player)
	return true
end

-- The last draws, newest first. Asked for by the History page; it does not travel with every update of the save.
function GateService.Log(player)
	return true, S.Data.Get(player).draws
end

-- A drawn guardian without a draw.
function GateService.Contract(player, data, id)
	S.Gate.Own(player, data, "guardian", id)
	data.guardian = id
	S.Sync.Fx(player, "GuardianUnlocked", id)
end
function GateService.Full(data, id)
	return (data.stars[id] or 0) >= Config.Gate.maxStars
end

-- The Pearl Shop.
function GateService.Shop(player, key)
	local data = S.Data.Get(player)
	local def = type(key) == "string" and Gate.ShopByKey[key]
	if not def then
		return false, "Not on sale"
	end
	local today = math.floor(os.time() / 86400)
	local book = data.pearlShop
	if book.day ~= today then
		book.day, book.n = today, {}
	end
	local contract = def.contract and (def.contract == "LIMITED" and Gate.LimitedNow(os.time()) or def.contract)
	if def.perk and data.perks[def.perk] then
		return false, "Already yours"
	elseif def.perDay and (book.n[key] or 0) >= def.perDay then
		return false, "Sold out for today"
	elseif contract and GateService.Full(data, contract) then
		return false, "It has every star already"
	end
	local ok, fromPaid = spend(player, data, def.price, def.random)
	if not ok then
		return false, "Not enough Moon Pearls"
	end
	book.n[key] = (book.n[key] or 0) + 1
	local text = def.name
	if def.seals then
		local where = fromPaid > 0 and "sealsPaid" or "seals"
		data[where] += def.seals
		text = "+1 Spirit Seal"
	elseif def.perk then
		data.perks[def.perk] = true
	elseif contract then
		GateService.Contract(player, data, contract)
	elseif def.gives.talisman then
		S.Loot.Drop(player, Formulas.lootPower(data), nil, 0.5, def.gives.talisman, true).b = true -- bound: bought
	else
		text = S.Reward.Grant(player, def.gives)
	end
	if not contract then
		S.Sync.Fx(player, "Reward", text)
	end
	S.Sync.MarkDirty(player)
	if def.perk then
		S.Stage.Refresh(player)
	end
	return true
end

-- The Moon Blessing: its Pearls of the day, once on every day it is worn and the player is here.
function GateService.Blessing(player, data)
	local b, now = data.blessing, os.time()
	local today = math.floor(now / 86400)
	if b.till > now and b.day ~= today then
		b.day = today
		GateService.Give(data, Gate.Blessing.daily, true)
		S.Sync.Fx(player, "Reward", "Moon Blessing: +" .. Gate.Blessing.daily .. " Moon Pearls")
		S.Sync.MarkDirty(player)
	end
end
function GateService.Bless(player, data)
	local b, now = data.blessing, os.time()
	b.till = math.max(now, b.till) + Gate.Blessing.days * 86400
	GateService.Give(data, Gate.Blessing.now, true)
	GateService.Blessing(player, data)
end

-- Seals for Coins: a few a day, each dearer than the last.
function GateService.BuySeal(player)
	local data = S.Data.Get(player)
	local today = math.floor(os.time() / 86400)
	if data.sealShop.day ~= today then
		data.sealShop = { day = today, n = 0 }
	end
	if data.sealShop.n >= Config.Gate.coins.perDay then
		return false, "Sold out for today"
	end
	local price = Formulas.sealPrice(data, os.time())
	if data.coins < price then
		return false, "Not enough Coins"
	end
	data.coins -= price
	data.sealShop.n += 1
	data.seals += 1
	S.Sync.Fx(player, "Reward", "+1 Spirit Seal")
	S.Sync.MarkDirty(player)
	return true
end

-- Called once a second for whoever rests in the Quiet Garden.
function GateService.Rest(player, data)
	local today = math.floor(os.time() / 86400)
	local rest = data.rest
	if rest.day ~= today then
		rest.day, rest.n = today, 0
	end
	if rest.n >= Config.Gate.rest.perDay then
		return
	end
	rest.t += S.Live.Event().rest or 1
	if rest.t >= Config.Gate.rest.seconds then
		rest.t = 0
		rest.n += 1
		GateService.Give(data, Config.Gate.rest.pearls)
		S.Sync.Fx(player, "Reward", "+" .. Config.Gate.rest.pearls .. " Moon Pearls")
		S.Sync.MarkDirty(player)
	end
end

function GateService.Start()
	task.spawn(function()
		while true do
			task.wait(20)
			for _, player in ipairs(Players:GetPlayers()) do
				local data = S.Data.Get(player)
				if data then
					GateService.Blessing(player, data)
				end
			end
		end
	end)
end

return GateService
