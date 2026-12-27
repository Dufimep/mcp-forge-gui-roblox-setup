-- ReplicatedStorage.Shared.Tutorial (ModuleScript)
-- The first steps of a new player: what each one asks and what it pays. The server judges and pays them (GuideService), the
-- screen explains them (Coach). A save only keeps how many are done: never change their order, add new ones at the end.
local Config = require(script.Parent.Config)
local Formulas = require(script.Parent.Formulas)
local Forge = require(script.Parent.Forge)
local Talismans = require(script.Parent.Talismans)

local T = {}
-- the film about the aim of the game is for everybody who has not come further than this island
T.FilmUpTo = 6
T.Jade, T.Bamboo, T.Second = Config.Guardians[Config.GuardianIndex.jade].cost, Config.ScrollById.bamboo.cost, Config.TechById.ember_volley.cost

-- get(d) -> how far, of how much. pay = as in RewardService.Grant
T.Steps = {
	{ text = "Strike 10 times", icon = "M1", pay = { coins = 25 }, get = function(d)
		return math.min(10, d.stats.swings), 10
	end },
	{ text = "Train at the Straw Dummies", icon = "Chi", pay = { coins = 35 }, get = function(d)
		-- (a Rebirth takes the Chi away, not what was learned)
		return (d.rebirths > 0 or d.bestStage > 0) and 60 or math.min(60, d.chi), 60
	end },
	{ text = "Use a technique", icon = "Techniques", pay = { coins = 40 }, get = function(d)
		return math.min(1, d.stats.techs), 1
	end },
	{ text = "Clear Island 1", icon = "Realms", pay = { coins = 100 }, get = function(d)
		return math.min(1, d.bestStage), 1
	end },
	{ text = "Wake the Jade Sentinel", icon = "Guardians", pay = { coins = 100 }, get = function(d)
		return d.guardianTier >= 2 and T.Jade or math.min(T.Jade - 1, d.coins), T.Jade
	end },
	{ text = "Open a Bamboo Scroll", icon = "Summons", pay = { pearls = 50 }, get = function(d)
		return d.stats.hatched >= 1 and T.Bamboo or math.min(T.Bamboo - 1, d.coins), T.Bamboo
	end },
	{ text = "Learn a second technique", icon = "Techniques", pay = { seals = 1 }, get = function(d)
		return math.min(2, math.max(0, Formulas.techCount(d) - 1)), 2
	end },
	{ text = "Forge your first weapon", icon = "w10", pay = { seals = 3 }, get = function(d)
		-- the lord of the first realm carries the core it takes
		return d.stats.crafted > 0 and 10 or math.min(9, Forge.Has(d, "m1")), 10
	end },
}
T.Count = #T.Steps

-- The training isle: ten lessons, learned by doing. Where they are held, from the middle of the isle (GuideService builds it)
T.Isle = Vector3.new(0, 60, 1000)
T.Spots = { arrive = Vector3.new(0, 0, 47), ring = Vector3.new(0, 0, 18), stones = Vector3.new(40, 0, 6), altar = Vector3.new(-24, 0, -3), gate = Vector3.new(0, 0, -34) }
T.Lessons = { "move", "strike", "train", "tech", "dodge", "fight", "wear", "ult", "awaken", "road" }
T.IslePrize = { coins = 60, pearls = 50 } -- once in a life, for whoever finishes it
-- what the three foes of the isle leave behind, once in a life, for whoever owns no jewel yet: it is worn by hand
T.FirstJewel = { s = 1, r = 1, p = 3, l = 0, a = { { "strike", 0.5 } }, k = 1, b = true }

-- Things of the lobby -----------------------------------------------------------------------------------------------------
-- What somebody is led to as soon as they could do it for the first time (Coach shows it): on(d) = could do it, never did.
-- Those that leave no trace of their own in a save are noted in guide.tips.
local MOULD = Forge.KindById.sword
function T.OreCount(d)
	local n = 0
	for id, k in pairs(d.mats) do
		local m = Forge.MatById[id]
		n += m and m.ore and k or 0
	end
	return n
end
-- the plainest sword out of what somebody carries: of the ore they have most of first (the ring at the desk leads to the same)
function T.FirstMix(d)
	local have, need, mix = {}, MOULD.ores, {}
	for id, n in pairs(d.mats) do
		local m = Forge.MatById[id]
		if m and m.ore and n > 0 then
			table.insert(have, { id, n })
		end
	end
	table.sort(have, function(a, b)
		return a[2] > b[2] or a[2] == b[2] and a[1] < b[1]
	end)
	for i = 1, math.min(#have, Forge.MostOres) do
		local n = math.min(need, have[i][2])
		if n > 0 then
			table.insert(mix, { have[i][1], n })
			need -= n
		end
	end
	return need == 0 and mix or nil
end
local function canForge(d)
	local mix = T.FirstMix(d)
	local m = mix and Forge.Mix(MOULD, mix)
	return m ~= nil and d.coins >= Forge.MixCost(MOULD, mix, nil, m).coins
end
local function worn(d)
	local top, best = nil, nil
	for i = 1, #Talismans.Slots do
		local item = d.worn["s" .. i] and d.talismans[d.worn["s" .. i]]
		if item then
			top = math.max(top or 0, item.l or 0)
			best = (not best or item.r > best.r) and item or best
		end
	end
	return top, best -- the highest level among them, and the rarest
end
-- a jewel in the bag that beats what is worn in its place
function T.Better(d)
	for key, item in pairs(d.talismans) do
		local on = d.worn["s" .. item.s]
		if on ~= key and (not on or not d.talismans[on] or Talismans.Score(item) > Talismans.Score(d.talismans[on]) + 0.01) then
			return true
		end
	end
	return false
end
T.Errands = {
	{ id = "status", on = function(d)
		return not d.guide.tips.status and next(d.talismans) ~= nil and (worn(d) or 0) == 0 -- (who raised one has been there)
	end },
	{ id = "forge", on = function(d)
		return d.stats.crafted == 0 and canForge(d)
	end },
	{ id = "better", on = function(d)
		return not d.guide.tips.better and T.Better(d)
	end },
	{ id = "level", on = function(d)
		local top, best = worn(d)
		return not d.guide.tips.level and top == 0 and d.dust >= Talismans.UpgradeCost(best)
	end },
	{ id = "hero", on = function(d) -- (the first quests ask for the Coins before)
		return not d.guide.tips.hero and d.tutorial >= T.Count - 1 and next(d.upgrades) == nil and d.coins >= Config.UpgradeById.health.base
	end },
}
T.Tips = { status = true, better = true, level = true, hero = true }

function T.Done(d, i)
	local have, want = T.Steps[i].get(d)
	return have >= want
end

-- What a step pays, in a word or two.
function T.Prize(i)
	local p = T.Steps[i].pay
	return p.coins and "+" .. p.coins .. " Coins" or p.pearls and "+" .. p.pearls .. " Pearls" or "+" .. p.seals .. (p.seals == 1 and " Seal" or " Seals")
end

-- The aim of the whole game, for the line that is always in sight: islands behind you, islands in all.
function T.Road(d)
	return math.min(d.bestStage, #Config.Stages), #Config.Stages
end

return T
