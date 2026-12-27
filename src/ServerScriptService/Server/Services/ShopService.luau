-- ServerScriptService.Server.Services.ShopService (ModuleScript)
-- Guardians, awakenUp, hero upgrades, beasts, scrolls, summons, fusing and the Workshop.
-- Every price, order and ownership rule is checked here.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Formulas = require(ReplicatedStorage.Shared.Formulas)

local ShopService = {}
local S
local rng = Random.new()

function ShopService.Init(services)
	S = services
end

local function spend(data, key, cost)
	if data[key] < cost then
		return false
	end
	data[key] -= cost
	return true
end

-- Guardians ------------------------------------------------------------------------------------------
function ShopService.BuyGuardian(player, id)
	local data = S.Data.Get(player)
	local index = Config.GuardianIndex[id]
	if not index or index > Config.MainGuardians then
		return false, "That guardian is not sold for Coins"
	end
	if index <= data.guardianTier then
		return ShopService.EquipGuardian(player, id)
	end
	if index ~= data.guardianTier + 1 then
		return false, "Unlock " .. Config.Guardians[data.guardianTier + 1].name .. " first"
	end
	local guardian = Config.Guardians[index]
	if data.bestStage < guardian.needBest then
		return false, "Clear island " .. guardian.needBest .. " first"
	end
	if not Formulas.trialDone(data, guardian) then
		return false, "Win its trial first"
	end
	if data.souls < guardian.souls then
		return false, "Needs " .. guardian.souls .. " Souls. Bosses and elites carry them"
	end
	if not spend(data, "coins", guardian.cost) then
		return false, "Not enough Coins"
	end
	data.souls -= guardian.souls
	data.guardianTier = index
	data.guardian = id
	S.Sync.Fx(player, "GuardianUnlocked", id)
	S.Sync.MarkDirty(player)
	S.Stage.Refresh(player)
	return true
end

function ShopService.EquipGuardian(player, id)
	local data = S.Data.Get(player)
	if type(id) ~= "string" or not Formulas.ownsGuardian(data, id) or not S.Admin.MayHold(player, id) then
		return false, "You don't own that guardian"
	end
	if data.guardian ~= id then
		data.guardian = id
		S.Sync.Fx(player, "GuardianEquipped", id)
		S.Sync.MarkDirty(player)
	end
	return true
end

-- Unequip puts you back with the first guardian.
function ShopService.UnequipGuardian(player)
	return ShopService.EquipGuardian(player, "monk")
end

function ShopService.Awaken(player, id)
	local data = S.Data.Get(player)
	if type(id) ~= "string" or not Formulas.ownsGuardian(data, id) then
		return false, "You don't own that guardian"
	end
	local level = Formulas.awakenLevel(data, id)
	if level >= Config.Awaken.maxLevel then
		return false, "Already at max level"
	end
	local bond = Config.Bond.awaken[level + 1] or 1
	if Formulas.bond(data, id) < bond then
		return false, "Reach Bond " .. bond .. " with it first. Fight at its side"
	end
	local souls = Formulas.awakenSouls(id, level)
	if data.souls < souls then
		return false, "This form needs " .. souls .. " Souls. Bosses and elites carry them"
	end
	local wait = Formulas.awakenGate(data, id)
	if wait then
		return false, "This form needs " .. wait
	end
	if not spend(data, "coins", Formulas.awakenCost(id, level, data)) then
		return false, "Not enough Coins"
	end
	S.Forge.TakeForForm(player, data, id, level)
	data.souls -= souls
	data.awaken[id] = level + 1
	if Formulas.stage(level + 1) > Formulas.stage(level) then
		data.form[id] = nil -- the new form shows itself
	end
	S.Session[player].stage = nil
	S.Sync.Fx(player, "Awakened", id, level + 1)
	S.Sync.MarkDirty(player)
	return true
end

-- Shows a guardian in one of the forms it has reached. The highest one is not written down, so that the next one takes over by itself.
function ShopService.SetForm(player, id, stage)
	local data = S.Data.Get(player)
	if type(id) ~= "string" or not Formulas.ownsGuardian(data, id) then
		return false, "You don't own that guardian"
	end
	local real = Formulas.stage(Formulas.awakenLevel(data, id))
	if type(stage) ~= "number" or stage ~= math.floor(stage) or stage < 1 or stage > real then
		return false, "Awaken it further for that form"
	elseif player:GetAttribute("InDuel") or player:GetAttribute("WrathUntil") or player:GetAttribute("OverUntil") or S.Ult.IsCasting(player) or S.Tech.IsBusy(player) then
		return false, "Not now. Finish the fight first"
	end
	data.form[id] = stage < real and stage or nil
	S.Session[player].stage = nil -- what an admin has tried on ends here
	S.Sync.MarkDirty(player)
	return true
end

function ShopService.Upgrade(player, id)
	local data = S.Data.Get(player)
	local def = Config.UpgradeById[id]
	if not def then
		return false, "Unknown upgrade"
	end
	local level = Formulas.upgradeLevel(data, id)
	if level >= def.max then
		return false, "Already maxed"
	end
	if not spend(data, "coins", Formulas.upgradeCost(id, level)) then
		return false, "Not enough Coins"
	end
	data.upgrades[id] = level + 1
	S.Sync.Fx(player, "Upgraded", id, level + 1)
	S.Sync.MarkDirty(player)
	S.Stage.Refresh(player)
	return true
end

-- Beasts ---------------------------------------------------------------------------------------------
function ShopService.BuyBeast(player, id)
	local data = S.Data.Get(player)
	local beast = Config.BeastById[id]
	if not beast then
		return false, "Unknown beast"
	end
	if data.beasts[id] then
		return ShopService.EquipBeast(player, id)
	end
	if not beast.cost then
		return false, beast.gate and "Drawn at the Spirit Gate" or "Made in the Workshop of the Forging Place"
	end
	if not spend(data, "coins", beast.cost) then
		return false, "Not enough Coins"
	end
	data.beasts[id] = true
	data.beast = id
	S.Sync.Fx(player, "Unlocked", beast.name, "Spirit Beast  x" .. beast.mult .. " Chi", "Beasts", id)
	S.Sync.MarkDirty(player)
	return true
end

function ShopService.EquipBeast(player, id)
	local data = S.Data.Get(player)
	if id ~= "" and not (Config.BeastById[id] and data.beasts[id]) then
		return false, "You don't own that beast"
	end
	data.beast = data.beast == id and "" or id
	S.Sync.MarkDirty(player)
	return true
end

-- Summons --------------------------------------------------------------------------------------------
local function summonCount(data)
	local n = 0
	for _ in pairs(data.summons) do
		n += 1
	end
	return n
end
ShopService.SummonCount = summonCount

function ShopService.AddSummon(data, id, gilded)
	local key = "p" .. data.nextSummonId
	data.nextSummonId += 1
	data.summons[key] = { id = id, gilded = gilded or nil }
	if #data.equipped < Formulas.summonSlots(data) then
		table.insert(data.equipped, key)
	end
	return key
end

local function rollSummon(scroll)
	local total = 0
	for _, p in ipairs(scroll.summons) do
		total += p[2]
	end
	local r = rng:NextNumber() * total
	for _, p in ipairs(scroll.summons) do
		r -= p[2]
		if r <= 0 then
			return p[1]
		end
	end
	return scroll.summons[1][1]
end

function ShopService.HatchFree(player, scrollId, count)
	local data = S.Data.Get(player)
	local scroll = Config.ScrollById[scrollId]
	local results = {}
	for _ = 1, count do
		local id = rollSummon(scroll)
		local deleted = data.autoDelete[id] == true or summonCount(data) >= Config.SummonSpace
		if not deleted then
			ShopService.AddSummon(data, id)
		end
		table.insert(results, { id = id, deleted = deleted })
	end
	data.stats.hatched += count
	S.Reward.AddProgress(player, "hatch", count)
	S.Sync.Fx(player, "Hatch", scrollId, results)
	S.Sync.MarkDirty(player)
	return true
end

function ShopService.Hatch(player, scrollId, count)
	local data = S.Data.Get(player)
	local scroll = Config.ScrollById[scrollId]
	count = count == 3 and 3 or 1
	if not scroll then
		return false, "Unknown scroll"
	end
	if data.bestStage < (scroll.needBest or 0) then
		return false, "Clear island " .. scroll.needBest .. " first"
	end
	if summonCount(data) + count > Config.SummonSpace then
		return false, "Spirit storage is full"
	end
	if not spend(data, "coins", scroll.cost * count) then
		return false, "Not enough Coins"
	end
	return ShopService.HatchFree(player, scrollId, count)
end

function ShopService.EquipSummon(player, key)
	local data = S.Data.Get(player)
	if not data.summons[key] then
		return false
	end
	local at = table.find(data.equipped, key)
	if at then
		table.remove(data.equipped, at)
	else
		if #data.equipped >= Formulas.summonSlots(data) then
			return false, "All Spirit slots are full"
		end
		table.insert(data.equipped, key)
	end
	S.Sync.MarkDirty(player)
	return true
end

function ShopService.EquipBest(player)
	local data = S.Data.Get(player)
	local keys = {}
	for key in pairs(data.summons) do
		table.insert(keys, key)
	end
	table.sort(keys, function(a, b)
		local va, vb = Formulas.summonValue(data.summons[a], data), Formulas.summonValue(data.summons[b], data)
		if va == vb then
			return a < b
		end
		return va > vb
	end)
	data.equipped = {}
	for i = 1, math.min(#keys, Formulas.summonSlots(data)) do
		data.equipped[i] = keys[i]
	end
	S.Sync.MarkDirty(player)
	return true
end

function ShopService.UnequipAll(player)
	S.Data.Get(player).equipped = {}
	S.Sync.MarkDirty(player)
	return true
end

function ShopService.DeleteSummon(player, key)
	local data = S.Data.Get(player)
	if not data.summons[key] then
		return false
	end
	data.summons[key] = nil
	local at = table.find(data.equipped, key)
	if at then
		table.remove(data.equipped, at)
	end
	S.Sync.MarkDirty(player)
	return true
end

function ShopService.DeleteUnequipped(player)
	local data = S.Data.Get(player)
	local n = 0
	for key, summon in pairs(data.summons) do
		-- what the Gate or a shop gave is never let go by the dozen
		local def = Config.Summons[summon.id]
		if not table.find(data.equipped, key) and not (def and (def.gate or def.special)) then
			data.summons[key] = nil
			n += 1
		end
	end
	S.Sync.MarkDirty(player)
	return true, "Released " .. n .. " summons"
end

function ShopService.Fuse(player, summonId)
	local data = S.Data.Get(player)
	local found = {}
	for key, summon in pairs(data.summons) do
		if summon.id == summonId and not summon.gilded then
			table.insert(found, key)
		end
	end
	if #found < Config.FuseCount then
		return false, "Need " .. Config.FuseCount .. " of the same spirit"
	end
	for i = 1, Config.FuseCount do
		data.summons[found[i]] = nil
		local at = table.find(data.equipped, found[i])
		if at then
			table.remove(data.equipped, at)
		end
	end
	ShopService.AddSummon(data, summonId, true)
	S.Sync.Fx(player, "Fused", summonId)
	S.Sync.MarkDirty(player)
	return true
end

function ShopService.ToggleAutoDelete(player, summonId)
	local data = S.Data.Get(player)
	if not Config.Summons[summonId] then
		return false
	end
	data.autoDelete[summonId] = (not data.autoDelete[summonId]) and true or nil
	S.Sync.MarkDirty(player)
	return true
end

-- Workshop (Relics) -------------------------------------------------------------------------------------------
function ShopService.BuyRelic(player, itemId)
	local data = S.Data.Get(player)
	local item
	for _, it in ipairs(Config.RelicShop) do
		if it.id == itemId then
			item = it
		end
	end
	if not item then
		return false, "Unknown item"
	end
	if (item.kind == "beast" and data.beasts[item.key]) or (item.kind == "guardian" and data.relicGuardians[item.key]) then
		return false, "Already owned"
	end
	if item.needBest and data.bestStage < item.needBest then
		return false, "Clear island " .. item.needBest .. " first"
	end
	if item.kind == "guardian" and not Formulas.trialDone(data, Config.Guardians[Config.GuardianIndex[item.key]]) then
		return false, "Win its trial first: Guardians window"
	end
	if item.kind == "summon" and summonCount(data) >= Config.SummonSpace then
		return false, "Spirit storage is full"
	end
	if (item.souls or 0) > data.souls then
		return false, "Needs " .. item.souls .. " Souls. Bosses and elites carry them"
	end
	if not spend(data, "relics", item.cost) then
		return false, "Not enough Relics"
	end
	data.souls -= item.souls or 0
	if item.kind == "potion" then
		data.potions[item.key] += item.seconds
	elseif item.kind == "beast" then
		data.beasts[item.key] = true
		data.beast = item.key
	elseif item.kind == "guardian" and S.Admin.MayHold(player, item.key) then
		data.relicGuardians[item.key] = true
		data.guardian = item.key
		S.Sync.Fx(player, "GuardianUnlocked", item.key)
	elseif item.kind == "summon" then
		ShopService.AddSummon(data, item.key)
	end
	if item.kind ~= "guardian" then
		S.Sync.Fx(player, "Unlocked", item.name, item.desc, item.kind == "beast" and "Beasts" or item.kind == "summon" and "Summons" or nil, item.key)
	end
	S.Sync.MarkDirty(player)
	return true
end

return ShopService
