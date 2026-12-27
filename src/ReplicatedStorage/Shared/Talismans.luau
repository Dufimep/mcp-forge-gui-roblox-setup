-- ReplicatedStorage.Shared.Talismans (ModuleScript)
-- Jewels: what is worn besides the forged weapon and crown (they were called talismans once, and the save still does so).
-- A jewel has a place on the body, a rarity, a power (where it dropped), rolled lines, a set it belongs to and, from Legendary
-- up, a soul: a power no other source gives. Items are plain tables:
-- { s = place, r = rarity 1..7, p = power, l = level, a = { { key, roll } }, u = soul, k = set, b = bound (cannot be traded) }.
local Forge = require(script.Parent:WaitForChild("Forge"))
local Potions = require(script.Parent:WaitForChild("Potions"))
local rgb = Color3.fromRGB
local T = {}

T.Order = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythical", "Divine" }
-- grow: how much of the power goes into the main line (1 = all of it)
T.Slots = {
	{ id = "necklace", name = "Necklace", icon = "Necklace", main = "dmg", base = 6, grow = 1, c = rgb(255, 120, 104), names = { "Tiger", "Wolf", "Shark", "Wyvern", "Oni" } },
	{ id = "jade", name = "Jade", icon = "Jade", main = "health", base = 11, grow = 1, c = rgb(110, 220, 160), names = { "River", "Crane", "Lion", "Turtle", "Moon" } },
	{ id = "ring", name = "Ring", icon = "Ring", main = "chi", base = 6, grow = 1, c = rgb(255, 214, 110), names = { "Temple", "Lotus", "Storm", "Dawn", "Star" } },
	{ id = "bracelet", name = "Bracelet", icon = "Bracelet", main = "critdmg", base = 5, grow = 0.6, c = rgb(120, 180, 255), names = { "Hawk", "Viper", "Comet", "Thorn", "Raven" } },
	{ id = "earring", name = "Earring", icon = "Earring", main = "spirit", base = 4, grow = 0.25, c = rgb(206, 150, 255), names = { "Willow", "Pearl", "Owl", "Mist", "Echo" } },
	{ id = "belt", name = "Belt", icon = "Belt", main = "guard", base = 1.1, grow = 0.02, c = rgb(236, 170, 96), names = { "Bear", "Boulder", "Marshal", "Anvil", "Drake" } },
}
-- Jewels of one set help each other: 2 worn, 4 worn, all 6.
T.Sets = {
	{ id = "hermit", name = "Bamboo Hermit", c = rgb(120, 220, 120), two = { "health", 60 }, four = { "guard", 6 }, six = { "health", 220 } },
	{ id = "ember", name = "Ember Dancer", c = rgb(255, 130, 70), two = { "tech", 10 }, four = { "tech", 22 }, six = { "dmg", 14 } },
	{ id = "runner", name = "Thunder Runner", c = rgb(140, 190, 255), two = { "strike", 10 }, four = { "crit", 7 }, six = { "strike", 34 } },
	{ id = "keeper", name = "Moon Keeper", c = rgb(206, 176, 255), two = { "summon", 14 }, four = { "summon", 32 }, six = { "chi", 16 } },
	{ id = "iron", name = "Iron Marshal", c = rgb(190, 200, 214), two = { "brk", 12 }, four = { "brk", 26 }, six = { "guard", 9 } },
	{ id = "tide", name = "Tide Caller", c = rgb(90, 220, 230), two = { "ult", 12 }, four = { "spirit", 18 }, six = { "ult", 40 } },
	{ id = "caravan", name = "Golden Caravan", c = rgb(255, 206, 84), two = { "coins", 8 }, four = { "luck", 22 }, six = { "coins", 25 } },
	{ id = "pilgrim", name = "Void Pilgrim", c = rgb(170, 104, 255), two = { "critdmg", 14 }, four = { "critdmg", 30 }, six = { "dmg", 16 } },
}
-- a jewel from before the sets has always belonged to one
function T.Set(item)
	return item.k or (item.p * 7 + item.r * 3 + item.s + math.floor((item.a[1] and item.a[1][2] or 0) * 100)) % #T.Sets + 1
end
-- its picture (Icons.Cell): every place has one for every set
function T.Picture(item)
	return T.Slots[item.s].id .. "_" .. T.Sets[T.Set(item)].id
end
-- Each line: value = base x rarity strength x power growth x roll (0.7 .. 1.3)
T.Lines = {
	dmg = { text = "+%s%% damage", base = 3 },
	chi = { text = "+%s%% Chi gained", base = 3 },
	strike = { text = "+%s%% strike damage", base = 5 },
	tech = { text = "+%s%% technique damage", base = 5 },
	ult = { text = "+%s%% ultimate damage", base = 6 },
	summon = { text = "+%s%% summon damage", base = 9 },
	crit = { text = "+%s%% critical chance", base = 1.4, flat = true },
	critdmg = { text = "+%s%% critical damage", base = 6 },
	health = { text = "+%s max health", base = 7 },
	coins = { text = "+%s%% Coins", base = 4 },
	spirit = { text = "+%s%% Spirit gained", base = 4 },
	brk = { text = "+%s%% Break power", base = 6 },
	luck = { text = "+%s%% loot luck", base = 5 },
	guard = { text = "-%s%% damage taken", base = 1.6, flat = true },
}
T.LineOrder = { "dmg", "chi", "strike", "tech", "ult", "summon", "crit", "critdmg", "health", "coins", "spirit", "brk", "luck", "guard" }
-- strength of each rarity, how many lines it rolls
T.Strength = { 1, 1.35, 1.8, 2.4, 3.2, 4.2, 5.6 }
T.Count = { 1, 1, 2, 2, 3, 3, 4 }
T.Weight = { 520, 290, 130, 45, 11, 3, 0.8 }
T.Growth = 0.07 -- per point of power
T.MaxLevel, T.PerLevel = 10, 0.1
T.Bag = 60
T.Salvage = { 1, 2, 5, 14, 45, 130, 400 } -- Dust from breaking one
T.Souls = {
	{ id = "thunder", name = "Thunder Oath", text = "Every 8th strike calls lightning on the nearest foe", c = rgb(140, 190, 255) },
	{ id = "sun", name = "Second Sun", text = "A perfect parry bursts into a ring of fire", c = rgb(255, 170, 70) },
	{ id = "hunger", name = "Hungry Mask", text = "Every defeated foe heals 5% health", c = rgb(255, 110, 120) },
	{ id = "moon", name = "Moon Step", text = "Log Swap leaves a decoy that explodes", c = rgb(206, 176, 255) },
	{ id = "seal", name = "Echoing Seal", text = "20% chance that a technique is ready again at once", c = rgb(130, 240, 214) },
	{ id = "breaker", name = "Breaker's Vow", text = "Broken foes take triple damage instead of double", c = rgb(255, 220, 120) },
	{ id = "crane", name = "Crane's Promise", text = "Once per island, a deadly blow leaves you at 40% health", c = rgb(236, 246, 255) },
	{ id = "storm", name = "Storm Hunger", text = "+6% damage for every Style rank", c = rgb(255, 120, 200) },
	{ id = "koi", name = "Golden Koi", text = "Treasure spirits appear twice as often", c = rgb(255, 206, 84) },
	{ id = "unsealed", name = "Unsealed Spirit", text = "Ultimates leave 30 Spirit behind", c = rgb(170, 104, 255) },
}
T.SoulById = {}
for i, s in ipairs(T.Souls) do
	s.index = i
	T.SoulById[s.id] = s
end

local function reach(p)
	return p <= 60 and p or 60 + (p - 60) ^ 0.75
end
function T.Value(item, key, roll)
	local line = T.Lines[key]
	local grow = line.flat and 1 or 1 + T.Growth * reach(item.p)
	return line.base * T.Strength[item.r] * grow * (0.7 + 0.6 * roll)
end
function T.Main(item)
	local s = T.Slots[item.s]
	return s.main, s.base * T.Strength[item.r] * (1 + T.Growth * reach(item.p) * s.grow) * (1 + T.PerLevel * (item.l or 0))
end
function T.Name(item)
	local s = T.Slots[item.s]
	return s.names[(item.p + item.r) % #s.names + 1] .. " " .. s.name
end
-- one number to compare two of a kind
function T.Score(item)
	local _, main = T.Main(item)
	local s = T.Slots[item.s]
	-- measured as if every place grew alike, so that two of one kind compare fairly
	local n = main / s.base * 6
	for _, a in ipairs(item.a) do
		n += T.Value(item, a[1], a[2]) / T.Lines[a[1]].base * 2
	end
	return n + (item.u and 14 or 0)
end
function T.UpgradeCost(item)
	return math.floor(4 * T.Strength[item.r] ^ 2 * 1.42 ^ (item.l or 0))
end
function T.Text(key, value)
	return string.format(T.Lines[key].text, value >= 10 and tostring(math.floor(value + 0.5)) or string.format("%.1f", value))
end

-- How many of each set are worn: { [set] = n }
function T.Worn(data)
	local n = {}
	for slot = 1, #T.Slots do
		local item = data.worn and data.talismans[data.worn["s" .. slot] or ""]
		if item then
			local k = T.Set(item)
			n[k] = (n[k] or 0) + 1
		end
	end
	return n
end

-- Everything worn, jewels and forged gear, with potions and the pair of weapon and guardian, added up. Percentages come back as
-- shares (0.25 = +25%); health stays in points. pair: 0, 1 or 2 (Forge.Chemistry).
local EMPTY = { souls = {}, pair = 0 }
for key in pairs(T.Lines) do
	EMPTY[key] = 0
end
function T.Stats(data)
	local worn, bag = data.worn, data.talismans
	local gear = data.gear
	local sum = table.clone(EMPTY)
	local any = Potions.Add(sum, data)
	if not any and (not worn or not next(worn)) and not (gear and (gear.weapon ~= "" or gear.crown ~= "")) then
		return EMPTY
	end
	sum.souls = {}
	for slot = 1, #T.Slots do
		local item = worn and bag[worn["s" .. slot] or ""]
		if item then
			local key, v = T.Main(item)
			sum[key] += v
			for _, a in ipairs(item.a) do
				sum[a[1]] += T.Value(item, a[1], a[2])
			end
			if item.u then
				sum.souls[item.u] = true
			end
		end
	end
	if worn then
		for k, n in pairs(T.Worn(data)) do
			local set = T.Sets[k]
			for need, x in pairs({ [2] = set.two, [4] = set.four, [6] = set.six }) do
				if n >= need then
					sum[x[1]] += x[2]
				end
			end
		end
	end
	Forge.Add(sum, data)
	sum.pair = Forge.PairOf(data)
	for key, v in pairs(sum) do
		if key ~= "souls" and key ~= "health" and key ~= "pair" then
			sum[key] = v / 100
		end
	end
	sum.guard = math.min(0.5, sum.guard)
	return sum
end

-- luck: 0 = plain odds; best: never below this rarity; exact: this rarity and no other (what is paid for is what it says)
function T.Roll(rng, power, luck, best, exact)
	local total, w = 0, {}
	for r = 1, #T.Weight do
		w[r] = r < (best or 1) and 0 or T.Weight[r] * (1 + (luck or 0)) ^ ((r - 1) * 0.8)
		total += w[r]
	end
	local x, rarity = rng:NextNumber() * total, #T.Weight
	for r = 1, #w do
		x -= w[r]
		if x <= 0 and w[r] > 0 then
			rarity = r
			break
		end
	end
	if exact and best then
		rarity = best
	end
	local item = { s = rng:NextInteger(1, #T.Slots), r = rarity, p = math.max(1, math.floor(power)), l = 0, a = {}, k = rng:NextInteger(1, #T.Sets) }
	local pool = table.clone(T.LineOrder)
	for _ = 1, T.Count[rarity] do
		table.insert(item.a, { table.remove(pool, rng:NextInteger(1, #pool)), math.floor(rng:NextNumber() * 100) / 100 })
	end
	if rarity >= 5 then
		item.u = T.Souls[rng:NextInteger(1, #T.Souls)].id
	end
	return item
end
return T
