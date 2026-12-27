-- ReplicatedStorage.Shared.Formulas (ModuleScript)
-- Progression math: authoritative on the server, display-only on the client.
local Config = require(script.Parent.Config)
local Talismans = require(script.Parent.Talismans)
local Forge = require(script.Parent.Forge)

local Formulas = {}

function Formulas.xpNeeded(level)
	local c = Config.Level
	return math.floor(c.base * c.growth ^ (level - 1) + c.linear * level)
end

function Formulas.rebirthLevel(rebirths)
	local c = Config.Rebirth
	return c.baseLevel + c.step * math.min(rebirths, c.bend) + c.after * math.max(0, rebirths - c.bend)
end

function Formulas.awakenLevel(data, id)
	return (data.awaken and data.awaken[id]) or 0
end

-- The long road -----------------------------------------------------------------------------------------
function Formulas.bond(data, id)
	local b = data.bond and data.bond[id]
	return b and b.l or 1, b and b.x or 0
end
function Formulas.bondNeed(level)
	local c = Config.Bond
	return math.floor(c.base * c.growth ^ (math.min(level, c.bend) - 1) * c.slow ^ math.max(0, level - c.bend))
end
function Formulas.bondCap(data)
	local c = Config.Bond
	return math.min(c.most, c.cap + c.capPerWorld * (Formulas.worldMax(data) - 1))
end
function Formulas.rankNeed(rank)
	return math.floor(Config.Rank.base * Config.Rank.growth ^ (rank - 1))
end
function Formulas.rankName(rank)
	local names = Config.Rank.names
	return names[math.min(#names, math.floor(rank / 10) + 1)]
end
function Formulas.worldMax(data)
	return data.world and data.world.max or 1
end
function Formulas.world(data)
	return data.world and data.world.tier or 1
end
-- Chi an island asks for, and what it pays, in a World Tier.
function Formulas.stageRec(tier, i)
	local st = Config.Stages[i]
	if tier <= 1 then
		return st.rec
	end
	local w, n = Config.World, #Config.Stages
	return Config.Stages[n].rec * w.foe * w.step ^ (tier - 2) * w.climb ^ ((i - 1) / (n - 1))
end
-- How its foes are built (Config.Foes), and the Chi at which the island is a fair fight: the number on every sign.
function Formulas.foes(tier, i)
	return tier > 1 and Config.FoesBeyond or Config.Foes[math.ceil(i / 3)] or Config.Foes[#Config.Foes]
end
function Formulas.advised(tier, i)
	local x = Formulas.stageRec(tier, i) * Formulas.foes(tier, i).need
	local unit = 10 ^ (math.floor(math.log10(math.max(1, x))) - 1)
	return math.max(1, math.floor(x / unit + 0.5) * unit)
end
function Formulas.stageCoins(tier, i)
	local st = Config.Stages[i]
	if not st or tier <= 1 then
		return st and st.coins or 0
	end
	local w, n = Config.World, #Config.Stages
	return math.floor(Config.Stages[n].coins * (1 + w.coin * (tier - 1)) * w.coinClimb ^ ((i - 1) / (n - 1)))
end
function Formulas.trialDone(data, def)
	return def.gate or def.index < Config.Trial.from or data.duel.echo >= def.index or data.trials ~= nil and data.trials[def.id] == true
end
-- Power of a talisman found away from an island (rewards).
function Formulas.lootPower(data)
	-- worlds opened when there were only fifteen islands count as many until all of today's are cleared
	return math.max(1, data.bestStage) + (data.bestStage >= #Config.Stages and #Config.Stages or 15) * (Formulas.worldMax(data) - 1)
end
-- May this guardian's Echo be fought as its trial right now?
function Formulas.trialOpen(data, def)
	if Formulas.trialDone(data, def) or data.bestStage < (def.needBest or 0) then
		return false
	end
	return def.relics ~= nil or not def.gate and def.index == data.guardianTier + 1
end

function Formulas.guardianMult(data, id)
	local guardian = Config.Guardians[Config.GuardianIndex[id] or 1]
	if guardian.gate then
		-- follows your path: a share more than the strongest guardian you walked to
		local form = Config.Form(guardian, Formulas.stage(Formulas.awakenLevel(data, guardian.id)))
		return Formulas.pathMult(data) * form.scale * (1 + Config.Gate.awaken * Formulas.awakenLevel(data, guardian.id)) * (1 + Config.Gate.star * Formulas.stars(data, guardian.id))
	end
	return guardian.mult * (1 + Config.Awaken.perLevel * Formulas.awakenLevel(data, guardian.id))
end
-- The strongest guardian that was earned rather than drawn.
function Formulas.pathBest(data)
	local best, top = Config.Guardians[1], 0
	for _, g in ipairs(Config.Guardians) do
		if not g.gate and Formulas.ownsGuardian(data, g.id) then
			local m = g.mult * (1 + Config.Awaken.perLevel * Formulas.awakenLevel(data, g.id))
			if m > top then
				best, top = g, m
			end
		end
	end
	return best, top
end
function Formulas.pathMult(data)
	return (select(2, Formulas.pathBest(data)))
end
-- What one more Seal costs in Coins today.
function Formulas.sealPrice(data, now)
	local c, shop = Config.Gate.coins, data.sealShop
	local n = shop and shop.day == math.floor(now / 86400) and shop.n or 0
	local x = math.max(60, Config.Stages[math.max(1, data.bestStage)].coins * c.price) * c.growth ^ n
	return math.floor(x)
end
-- Copies drawn after the first one.
function Formulas.stars(data, id)
	return data.stars and data.stars[id] or 0
end
function Formulas.beastMult(data, id)
	local b = Config.BeastById[id]
	if not b then
		return 1
	elseif not b.gate then
		return b.mult
	end
	local top = 1.5
	for _, o in ipairs(Config.Beasts) do
		if not o.gate and data.beasts[o.id] then
			top = math.max(top, o.mult)
		end
	end
	return top * b.scale * (1 + Config.Gate.star * Formulas.stars(data, id))
end

function Formulas.awakenCost(id, level, data)
	local guardian = Config.Guardians[Config.GuardianIndex[id] or 1]
	if guardian.gate and data then
		guardian = Formulas.pathBest(data)
	end
	local f = Config.Awaken
	local base = guardian.cost or guardian.coins or 0
	return math.floor(math.max(f.minCost, base * f.costShare) * f.growth ^ level)
end

-- Souls for the step that opens a new form (BONES, FORM, ARMOUR, ASCENDED).
function Formulas.awakenSouls(id, level)
	local index = math.min(Config.GuardianIndex[id] or 1, 14)
	for i, s in ipairs(Config.Awaken.stages) do
		if i >= 3 and s.from == level + 1 then
			return math.max(1, math.floor((i - 2) * (0.6 + index * 0.55)))
		end
	end
	return 0
end

-- Materials for the same steps, from the guardian's home realm (a drawn guardian: that of the best one you walked to).
function Formulas.awakenMats(data, id, level)
	local guardian = Config.Guardians[Config.GuardianIndex[id] or 1]
	if guardian.gate then
		guardian = Formulas.pathBest(data)
	end
	return Forge.AwakenMats(guardian, level)
end

-- What still stands between a player and a guardian or form, in a few words; nil when nothing but the price does.
function Formulas.guardianGate(data, def)
	if data.bestStage < (def.needBest or 0) then
		return "Clear island " .. def.needBest
	elseif not Formulas.trialDone(data, def) then
		return "Face its trial", "trial"
	elseif def.gate then
		return def.own and "A gift only" or "Spirit Gate", def.own and "own" or "gate"
	elseif data.souls < (def.souls or 0) then
		return "Souls " .. data.souls .. " / " .. def.souls
	end
	return nil
end

-- What an awakening step still waits for besides Coins; nil when nothing.
function Formulas.awakenGate(data, id)
	local level = Formulas.awakenLevel(data, id)
	local bond = Config.Bond.awaken[level + 1] or 1
	if Formulas.bond(data, id) < bond then
		return "Needs Bond " .. bond, "bond"
	end
	local souls = Formulas.awakenSouls(id, level)
	if data.souls < souls then
		return "Souls " .. data.souls .. " / " .. souls, "souls"
	end
	for _, m in ipairs(Formulas.awakenMats(data, id, level)) do
		if Forge.Has(data, m[1]) < m[2] then
			return Forge.MatById[m[1]].name .. " " .. Forge.Has(data, m[1]) .. " / " .. m[2], "mats"
		end
	end
	return nil
end

function Formulas.upgradeCost(id, level)
	local u = Config.UpgradeById[id]
	return math.floor(u.base * u.growth ^ level)
end

function Formulas.upgradeLevel(data, id)
	return (data.upgrades and data.upgrades[id]) or 0
end

function Formulas.critChance(data)
	return Config.Crit.base + 0.02 * Formulas.upgradeLevel(data, "crit")
end

function Formulas.maxHealth(data)
	return math.floor(Config.Combatants.maxHealth + 20 * Formulas.upgradeLevel(data, "health") + Talismans.Stats(data).health)
end

-- One number for what equipment, potions and training are worth in a fight (Status window).
function Formulas.might(data)
	local s = Talismans.Stats(data)
	local crit = math.min(1, Formulas.critChance(data) + s.crit)
	local hit = (1 + s.dmg) * (1 + 0.4 * s.strike + 0.4 * s.tech + 0.2 * s.ult + 0.1 * s.summon + 0.2 * s.brk) * (1 + crit * (Config.Crit.mult - 1 + s.critdmg))
	return math.floor(100 * hit * (Formulas.maxHealth(data) / Config.Combatants.maxHealth / (1 - s.guard)) ^ 0.5)
end

function Formulas.walkSpeed(data)
	return 20 + Formulas.upgradeLevel(data, "speed")
end

function Formulas.summonSlots(data)
	return Config.SummonSlots + Formulas.upgradeLevel(data, "summons") + (Formulas.perk(data, "slot") and 1 or 0)
end

function Formulas.summonDefValue(data, id)
	local def = Config.Summons[id]
	if not def then
		return 0
	elseif not def.gate then
		return def.mult
	end
	local ref = 2
	for _, r in ipairs(Config.SummonRef) do
		if data and data.bestStage >= r[1] then
			ref = r[2]
		end
	end
	return ref * def.scale
end
function Formulas.summonValue(summon, data)
	return Formulas.summonDefValue(data, summon.id) * (summon.gilded and Config.GildedMult or 1)
end

function Formulas.summonMult(data)
	local sum = 0
	for _, key in ipairs(data.equipped) do
		local summon = data.summons[key]
		if summon then
			sum += Formulas.summonValue(summon, data)
		end
	end
	return math.max(1, sum)
end

-- One mark for every realm lord ever defeated.
function Formulas.mark(data)
	return Config.RealmMark ^ math.floor((data.bestStage or 0) / 3)
end
-- Something bought for good in the store: "chi", "coins", "slot", "rest", "vip".
function Formulas.perk(data, id)
	return data.perks ~= nil and data.perks[id] == true
end

-- Chi per second = Guardian x Bond x Summons x Rebirths x Rank x World x Realm Marks x Beast x Eye x Talismans x Training x Potion x store
function Formulas.breakdown(data, trainMult)
	local eye = Config.EyeById[data.eye]
	local b = {
		guardian = Formulas.guardianMult(data, data.guardian),
		bond = 1 + Config.Bond.per * (Formulas.bond(data, data.guardian) - 1),
		rank = 1 + Config.Rank.per * ((data.rank or 1) - 1),
		world = Config.World.chi ^ (Formulas.worldMax(data) - 1),
		summons = Formulas.summonMult(data),
		rebirth = 1 + data.rebirths,
		beast = Formulas.beastMult(data, data.beast),
		mark = Formulas.mark(data),
		perk = Formulas.perk(data, "chi") and 2 or 1,
		eye = eye and eye.mult or 1,
		gear = 1 + Talismans.Stats(data).chi,
		train = trainMult or 1,
		potion = (data.potions.chi or 0) > 0 and 2 or 1,
	}
	b.total = b.guardian * b.bond * b.summons * b.rebirth * b.rank * b.world * b.beast * b.eye * b.gear * b.train * b.potion * b.mark * b.perk
	return b
end

function Formulas.coinMult(data)
	return (1 + 0.1 * Formulas.upgradeLevel(data, "coins") + Talismans.Stats(data).coins) * ((data.potions.coins or 0) > 0 and 2 or 1) * (Formulas.perk(data, "coins") and 2 or 1)
end

-- Manifestation stage 1..5 from the awakening level.
function Formulas.stage(level)
	local n = 1
	for i, s in ipairs(Config.Awaken.stages) do
		if level >= s.from then
			n = i
		end
	end
	return n
end

-- The form a guardian is shown and fights in: the highest one it has reached, or a lower one its player has picked (Awaken window).
function Formulas.form(data, id)
	local real = Formulas.stage(Formulas.awakenLevel(data, id))
	local want = data.form and data.form[id]
	return want and math.clamp(want, 1, real) or real
end

-- Guardian passive value if it matches, else 0.
function Formulas.passive(data, kind, key)
	local g = Config.Guardians[Config.GuardianIndex[data.guardian] or 1]
	local p = g.passive
	if p and p.kind == "all" and (kind == "strike" or kind == "tech" or kind == "ult") then
		return p.value
	end
	if p and p.kind == kind and (p.key == nil or p.key == key) then
		return p.value
	end
	return 0
end

-- Techniques ---------------------------------------------------------------------------------------
function Formulas.masteryNeed(level)
	return math.floor(Config.Mastery.base * Config.Mastery.growth ^ level)
end
function Formulas.mastery(data, id)
	local m = data.mastery and data.mastery[id]
	return m and m.level or 0
end
function Formulas.techFactor(data, tech)
	return tech.factor * (1 + Config.Mastery.damage * Formulas.mastery(data, tech.id)) * (1 + Formulas.passive(data, "element", tech.element) + Formulas.passive(data, "tech"))
end
function Formulas.techCooldown(data, tech)
	return tech.cooldown * (1 - Config.Mastery.cooldown * Formulas.mastery(data, tech.id)) * (1 - Formulas.passive(data, "cooldown"))
end
function Formulas.ownsTech(data, id)
	local t = Config.TechById[id]
	if not t then
		return false
	end
	if t.source == "free" then
		return true
	elseif t.source == "eye" then
		return data.eyes[t.eye] == true
	elseif t.source == "body" then
		return data.rebirths >= t.needRebirths
	end
	return data.techs[id] == true
end
function Formulas.techCount(data)
	local n = 0
	for _, t in ipairs(Config.Techniques) do
		n += Formulas.ownsTech(data, t.id) and 1 or 0
	end
	return n
end
-- The previous step of a Dojo path, or nil.
function Formulas.techBefore(tech)
	return tech.step and tech.step > 1 and Config.TechById[Config.TechPaths[tech.element][tech.step - 1]] or nil
end

-- Total ultimate damage, as a multiple of Chi.
function Formulas.ultFactor(def)
	return (Config.Ult.base + Config.Ult.perRarity * Config.Rarities[def.rarity].order) * (def.might or 1)
end

function Formulas.zoneUnlocked(data, z)
	if z <= 1 then
		return true
	end
	local tier = Formulas.world(data)
	if tier <= 1 then
		return (data.bestStage or 0) >= (z - 1) * 3
	end
	return tier < Formulas.worldMax(data) or data.world.bosses["z" .. (z - 1)] == true
end

-- Coin rewards that scale with the player's best cleared stage.
function Formulas.scaledCoins(def, bestStage)
	local st = Config.Stages[bestStage]
	return math.floor(math.max(def.coins or 0, st and st.coins * (def.scale or 0) or 0))
end

function Formulas.ownsGuardian(data, id)
	local i = Config.GuardianIndex[id]
	if not i then
		return false
	end
	if i <= Config.MainGuardians then
		return i <= data.guardianTier
	end
	return data.relicGuardians[id] == true
end

function Formulas.guardianCount(data)
	local n = data.guardianTier
	for _ in pairs(data.relicGuardians) do
		n += 1
	end
	return n
end

-- How far along a player is, by kind: titles and goals read the same numbers.
local STAT = { kills = true, titan = true, bosses = true, elites = true, breaks = true, parries = true, flashes = true, style = true, hatched = true, pulls = true, crafted = true }
function Formulas.progress(data, kind)
	if STAT[kind] then
		return data.stats[kind] or 0
	elseif kind == "level" then
		return data.stats.bestLevel or data.level
	elseif kind == "stage" then
		return data.bestStage
	elseif kind == "rebirths" then
		return data.rebirths
	elseif kind == "guardians" then
		return Formulas.guardianCount(data)
	elseif kind == "tier" then
		return data.guardianTier
	elseif kind == "techs" then
		return Formulas.techCount(data)
	elseif kind == "duels" then
		return data.duel.wins
	elseif kind == "echo" then
		return data.duel.echo
	elseif kind == "worn" then
		local n = 0
		for _ in pairs(data.worn or {}) do
			n += 1
		end
		return n
	elseif kind == "forged" then -- the highest a forged piece was ever raised
		local n = 0
		for _, l in pairs(data.gear and data.gear.own or {}) do
			n = math.max(n, l)
		end
		return n
	elseif kind == "trials" then
		local n = 0
		for _ in pairs(data.trials or {}) do
			n += 1
		end
		return math.max(n, data.duel.echo >= Config.Trial.from and 1 or 0)
	elseif kind == "bond" then
		local n = 1
		for _, b in pairs(data.bond or {}) do
			n = math.max(n, b.l or 1)
		end
		return n
	elseif kind == "rank" then
		return data.rank or 1
	elseif kind == "world" then
		return Formulas.worldMax(data)
	elseif kind == "seasons" then
		return data.season and data.season.won or 0
	elseif kind == "vip" then
		return Formulas.perk(data, "vip") and 1 or 0
	elseif kind == "drop" then
		return data.titleDrop and 1 or 0
	end
	return 0
end
function Formulas.hasTitle(data, t)
	if t.honor then -- given or won, not counted
		return data.honors ~= nil and data.honors[t.id] == true
	end
	return Formulas.progress(data, t.need[1]) >= t.need[2]
end

function Formulas.bestTitle(data)
	for i = #Config.Titles, 1, -1 do
		if Formulas.hasTitle(data, Config.Titles[i]) then
			return Config.Titles[i]
		end
	end
	return nil
end

return Formulas
