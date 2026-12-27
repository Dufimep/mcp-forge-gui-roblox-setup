-- ReplicatedStorage.Shared.Forge (ModuleScript)
-- Materials, ores and what is made of them.
--   materials  every realm has one (its foes carry it) and a core (its lord guards it)
--   ores       every island has its own: the further out, the better. Rare veins can turn up on any island, seldom at first
--   recipes    a weapon and a crown for each realm. Nobody is told what there is to make: a recipe shows itself to whoever
--              has held something it needs
--   own work   any ores, poured into any mould: the mix decides how strong it is and what it can do
-- The hand of the smith and the harmony of the mix (0..110, ForgeService) decide whether it is a miracle or scrap. The server decides drops, prices and
-- quality; windows and tests read the same numbers from this file. Limited recipes and their material: Shared.Updates (Forge).
local Shared = script.Parent
local Config = require(Shared:WaitForChild("Config"))
local Updates = require(Shared:WaitForChild("Updates"))
local Month = require(Shared:WaitForChild("Month"))
local rgb = Color3.fromRGB

local F = {}

-- Materials ----------------------------------------------------------------------------------------------------------
-- { material of the realm, core of its lord }
local NAMES = {
	{ "Jade Bamboo", "Gorobei's Horn" }, { "Living Ember", "Cinder Shell" }, { "Storm Glass", "Thunder Plume" },
	{ "Moon Silk", "Foxfire Jewel" }, { "Cloud Jade", "Gate Sigil" }, { "Rime Crystal", "Winterback Tusk" },
	{ "Sunken Coral", "Leviathan Scale" }, { "Sun Amber", "Golden Scarab" }, { "Glowcap", "Mothercap Heart" },
	{ "Black Iron", "Furnace Core" }, { "Blood Ruby", "Vesper's Signet" }, { "Prism Shard", "Drake's Eye" },
	{ "Old Bone", "Lantern of Kings" }, { "Fallen Star", "Roc Plume" }, { "Void Thread", "Heart of the Void" },
}
F.Mats, F.MatById = {}, {}
local function mat(m)
	table.insert(F.Mats, m)
	F.MatById[m.id] = m
end
for z, zone in ipairs(Config.Zones) do
	local lord = Config.Enemies[zone.boss].name
	mat({ id = "m" .. z, name = NAMES[z][1], realm = z, c = zone.c, from = zone.name .. ": every foe can carry it, elites always do" })
	mat({ id = "c" .. z, name = NAMES[z][2], realm = z, core = true, c = zone.c, from = lord .. ", island " .. z * 3 })
end

-- Ores ------------------------------------------------------------------------------------------------------------------
-- An island's ore has the grade of its island: 1 on the first, 15.7 on the last. The trait is the line it lends to a blade.
local ORES = { -- { name, trait }, three to a realm
	{ "Mosscopper", "health" }, { "Reed Iron", "strike" }, { "Jadevein", "spirit" },
	{ "Ashstone", "coins" }, { "Cinderite", "tech" }, { "Emberheart Ore", "dmg" },
	{ "Squallstone", "strike" }, { "Galvanite", "crit" }, { "Thunderore", "critdmg" },
	{ "Petal Shale", "luck" }, { "Moonveil Ore", "summon" }, { "Foxsilver", "chi" },
	{ "Cloudstone", "health" }, { "Gatesteel", "ult" }, { "Skyjade", "spirit" },
	{ "Frostiron", "guard" }, { "Rimeglass", "brk" }, { "Glacierite", "dmg" },
	{ "Brinestone", "health" }, { "Reefsteel", "tech" }, { "Pearlrock", "luck" },
	{ "Dunestone", "coins" }, { "Sunbrass", "strike" }, { "Scarab Gold", "chi" },
	{ "Sporestone", "summon" }, { "Glowrock", "luck" }, { "Mycel Ore", "spirit" },
	{ "Slagstone", "guard" }, { "Blacksteel", "brk" }, { "Furnacite", "dmg" },
	{ "Rosestone", "coins" }, { "Duskiron", "crit" }, { "Vesperite", "critdmg" },
	{ "Shardglass", "tech" }, { "Prismite", "ult" }, { "Sevenhue Crystal", "chi" },
	{ "Barrowstone", "health" }, { "Bonemarble", "guard" }, { "Kingsbone", "strike" },
	{ "Skyfall Iron", "ult" }, { "Cometite", "spirit" }, { "Stellarium", "crit" },
	{ "Nullstone", "summon" }, { "Voidsteel", "critdmg" }, { "Eventide Ore", "dmg" },
}
-- Rare veins: { name, rank 1..5, trait, soul (or false), colour }. rank: Rare, Epic, Legendary, Mythical, Divine
F.VeinRank = { "Rare", "Epic", "Legendary", "Mythical", "Divine" }
F.VeinGrade = { 5, 9, 13, 17, 22 }
F.VeinWeight = { 100, 34, 10, 2.6, 0.6 }
local VEINS = {
	{ "Dewsilver", 1, "luck", false, rgb(176, 236, 230) }, { "Kilnglass", 1, "tech", false, rgb(255, 150, 90) },
	{ "Songsteel", 2, "ult", false, rgb(200, 140, 255) }, { "Dreamquartz", 2, "summon", false, rgb(255, 160, 226) },
	{ "Wyrmbone Ore", 3, "brk", false, rgb(255, 190, 70) }, { "Sunfall Gold", 3, "coins", false, rgb(255, 226, 80) },
	{ "Phantomite", 4, "critdmg", "thunder", rgb(110, 120, 255) }, { "Heartflame", 4, "chi", "sun", rgb(255, 74, 90) },
	{ "Worldroot Crystal", 5, "dmg", "seal", rgb(110, 255, 160) }, { "Origin Shard", 5, "critdmg", "storm", rgb(236, 240, 255) },
}
-- Every ore has a temper. Neighbours in the ring get along, opposites do not, the Void trusts nobody, a rare vein fits all.
F.Tempers = { "Earth", "Fire", "Storm", "Water", "Void", "Pure" }
F.TemperColor = { rgb(150, 214, 110), rgb(255, 124, 74), rgb(255, 226, 96), rgb(104, 184, 255), rgb(176, 116, 255), rgb(255, 255, 255) }
local TEMPER = { 1, 2, 3, 4, 3, 4, 4, 2, 1, 1, 2, 3, 5, 5, 5 }
function F.Between(a, b)
	if a == b or a == 6 or b == 6 then
		return 1
	elseif a == 5 or b == 5 then
		return 0.42
	end
	return (a - b) % 2 == 0 and 0.08 or 0.84
end
F.Ores, F.Veins = {}, {}
local function shade(c, i)
	local h, s, v = c:ToHSV()
	-- three stones of one realm: related, never the same
	return Color3.fromHSV((h + ({ -0.045, 0, 0.05 })[i]) % 1, math.clamp(s * ({ 0.55, 0.85, 1.1 })[i], 0.12, 1), math.clamp(v * ({ 0.82, 0.95, 1.12 })[i], 0.35, 1))
end
for i, o in ipairs(ORES) do
	local z = math.ceil(i / 3)
	local m = { id = "o" .. i, name = o[1], ore = true, island = i, realm = z, grade = (i + 2) / 3, trait = o[2], temper = TEMPER[z], shape = (i - 1) % 3 + 1, c = shade(Config.Zones[z].c, (i - 1) % 3 + 1), from = "Island " .. i .. ", " .. Config.Zones[z].name }
	mat(m)
	F.Ores[i] = m
end
for i, v in ipairs(VEINS) do
	local m = { id = "v" .. i, name = v[1], ore = true, vein = v[2], grade = F.VeinGrade[v[2]], trait = v[3], temper = 6, soul = v[4] or nil, shape = 3 + v[2], c = v[5], realm = math.min(15, F.VeinGrade[v[2]]), from = "Any island, seldom. Elites, lords and later islands more often" }
	mat(m)
	table.insert(F.Veins, m)
end
-- Chance that an island's foes, an elite or a lord bring out a rare vein: { on island 1, more for every island }
-- How rare a material is, as a rarity's name and its step: what lies on later realms is worth more, veins have a rank of their own.
function F.Rarity(m)
	local r = m.vein and F.VeinRank[m.vein] or m.event and "Epic" or ({ "Common", "Uncommon", "Rare", "Epic", "Legendary" })[math.clamp(math.ceil(m.realm / 3), 1, 5)]
	return Config.Rarities[r].color, Config.Rarities[r].order, r
end
-- a name short enough for a small card
function F.Short(m)
	return (string.gsub(string.gsub(m.name, " Ore$", ""), " Crystal$", ""))
end

F.VeinChance = { foes = { 0.035, 0.0018 }, elite = { 0.05, 0.0022 }, lord = { 0.1, 0.005 }, lucky = { 0.2, 0.004 }, chest = { 0.06, 0.003 } }
function F.VeinOdds(island, luck)
	-- the deeper, the more the best ones weigh; loot luck helps a little
	local deep, w, total = (1 + island / 45) * (1 + (luck or 0)) ^ 0.4, {}, 0
	for r, x in ipairs(F.VeinWeight) do
		w[r] = x * deep ^ (r - 1)
		total += w[r]
	end
	return w, total
end

-- Who carries what. mobs: how many an island's plain foes carry in all; lord: chance of a core once the first is won
-- (never longer without than `sure` fights); titan: cores of your newest realm for a world boss.
F.Drop = { mobs = 3, elite = { 1, 2 }, lucky = 5, lord = 3, core = 0.45, sure = 3, first = 2, titan = 1, event = 0.09, eventElite = 1, eventLord = 3, most = 9999, ore = 6, oreElite = 2, oreLord = 5, oreLucky = 6, own = 0.74 }

-- Gear ---------------------------------------------------------------------------------------------------------------
F.Slots = {
	{ id = "weapon", name = "Weapon", key = "w", main = "dmg", base = 6, step = 3.2 },
	{ id = "crown", name = "Crown", key = "k", main = "chi", base = 5, step = 2.6 },
}
F.SlotById = { weapon = F.Slots[1], crown = F.Slots[2] }
F.MaxLevel, F.PerLevel = 10, 0.08
-- a weapon and a crown of one realm belong together
F.Pair = { dmg = 8, chi = 8 }
-- the second line: { at realm 1, more for every realm }
local SIDE = {
	strike = { 6, 2.4 }, tech = { 6, 2.4 }, ult = { 7, 2.6 }, summon = { 9, 3 }, critdmg = { 7, 2.4 }, brk = { 6, 2 }, crit = { 2, 0.4 },
	dmg = { 4, 1.7 }, chi = { 4, 1.5 }, health = { 15, 9 }, coins = { 5, 1.4 }, luck = { 6, 1.6 }, spirit = { 5, 1.2 }, guard = { 1.5, 0.4 },
}
-- { weapon, its second line, its soul or false,  crown, its second line, its soul or false }
local MADE = {
	{ "Greenwood Spear", "strike", false, "Bamboo Kasa", "health", false },
	{ "Cinderfang Odachi", "tech", false, "Cinder Horns", "coins", false },
	{ "Squall Katana", "crit", false, "Stormfeather Band", "spirit", false },
	{ "Moonpetal Bow", "summon", false, "Moon Fox Ears", "luck", false },
	{ "Gatekeeper's Glaive", "ult", "thunder", "Cloud Halo", "health", "hunger" },
	{ "Winterback Axe", "brk", false, "Rime Antlers", "guard", false },
	{ "Trench Trident", "tech", false, "Coral Crown", "health", false },
	{ "Sunscar Blade", "strike", false, "Sun Diadem", "coins", false },
	{ "Sporebloom Scythe", "summon", false, "Glowcap Hat", "luck", false },
	{ "Marshal's Hammer", "brk", "sun", "Marshal's Helm", "guard", "moon" },
	{ "Vesper's Rapier", "critdmg", false, "Vesper Crown", "spirit", false },
	{ "Sevenlight Lance", "tech", false, "Prism Tiara", "luck", false },
	{ "Gravewarden Blade", "strike", false, "Hollow Crown", "health", false },
	{ "Comet Ringstaff", "ult", false, "Orbit of Stars", "spirit", false },
	{ "Voidking's Edge", "critdmg", "storm", "Crown of the Void", "guard", "seal" },
}
-- What kind of weapon each of them is, and what a guardian carries: { family, kind }. Same family: they fight as a pair.
F.Families = { blade = "Blades", light = "Light arms", great = "Great swords", pole = "Polearms", heavy = "Heavy arms", scythe = "Scythes", bow = "Bows", staff = "Staves" }
F.KindOf = { w1 = "spear", w2 = "greatsword", w3 = "katana", w4 = "bow", w5 = "glaive", w6 = "axe", w7 = "trident", w8 = "greatsword", w9 = "scythe", w10 = "hammer", w11 = "rapier", w12 = "lance", w13 = "greatsword", w14 = "staff", w15 = "greatsword", w_frost = "sword" }
F.FamilyOf = { sword = "blade", katana = "blade", rapier = "blade", dagger = "light", fan = "light", chakram = "light", greatsword = "great", spear = "pole", glaive = "pole", trident = "pole", lance = "pole", axe = "heavy", hammer = "heavy", scythe = "scythe", bow = "bow", staff = "staff" }
local CARRIES = {
	staff = "staff", ringstaff = "staff", spear = "spear", trident = "trident", naginata = "glaive", glaive = "glaive", prismlance = "lance", odachi = "greatsword", sunblade = "greatsword", greatblade = "greatsword",
	eclipseblade = "greatsword", shade = "greatsword", tidesword = "greatsword", katana = "katana", sixblades = "sword", clockblade = "sword", fans = "fan", rapier = "rapier", club = "hammer", hammer = "hammer", frostaxe = "axe",
	scythe = "scythe", bow = "bow",
}
function F.GuardianKind(id)
	local g = Config.Guardians[Config.GuardianIndex[id or ""] or 0]
	return g and CARRIES[g.weapon]
end
-- Moulds for work of one's own. ores: how many go in; line: what this shape is good at; like: a sculpted piece of its kind;
-- from: the island that has to be cleared before the mould is found
F.Kinds = {
	{ id = "sword", name = "Sword", slot = "weapon", ores = 8, from = 0, line = "strike", like = "w_frost", text = "Quick and honest" },
	{ id = "spear", name = "Spear", slot = "weapon", ores = 9, from = 0, line = "tech", like = "w1", text = "Keeps them at a distance" },
	{ id = "dagger", name = "Dagger", slot = "weapon", ores = 6, from = 2, line = "crit", like = "w_frost", text = "Small, fast, mean" },
	{ id = "crown", name = "Crown", slot = "crown", ores = 10, from = 3, line = "health", like = "k5", text = "Worn, not swung: more Chi" },
	{ id = "katana", name = "Katana", slot = "weapon", ores = 9, from = 4, line = "crit", like = "w3", text = "Finds the weak spot" },
	{ id = "axe", name = "Axe", slot = "weapon", ores = 12, from = 6, line = "brk", like = "w6", text = "Splits armour" },
	{ id = "bow", name = "Bow", slot = "weapon", ores = 10, from = 8, line = "summon", like = "w4", text = "Your summons strike with it" },
	{ id = "staff", name = "Staff", slot = "weapon", ores = 9, from = 10, line = "spirit", like = "w14", text = "Feeds the Spirit" },
	{ id = "greatsword", name = "Greatsword", slot = "weapon", ores = 15, from = 12, line = "ult", like = "w2", text = "Slow, wide, final" },
	{ id = "fan", name = "War Fan", slot = "weapon", ores = 8, from = 14, line = "tech", like = "w_frost", text = "Wind with an edge" },
	{ id = "glaive", name = "Glaive", slot = "weapon", ores = 12, from = 16, line = "ult", like = "w5", text = "Sweeps the field" },
	{ id = "hammer", name = "Hammer", slot = "weapon", ores = 15, from = 18, line = "brk", like = "w10", text = "Breaks what stands" },
	{ id = "rapier", name = "Rapier", slot = "weapon", ores = 8, from = 21, line = "critdmg", like = "w11", text = "One point, deep" },
	{ id = "trident", name = "Trident", slot = "weapon", ores = 12, from = 24, line = "tech", like = "w7", text = "Three ways in" },
	{ id = "scythe", name = "Scythe", slot = "weapon", ores = 13, from = 27, line = "luck", like = "w9", text = "Reaps more loot" },
	{ id = "chakram", name = "Chakram", slot = "weapon", ores = 9, from = 30, line = "strike", like = "w14", text = "Leaves, and comes back" },
	{ id = "lance", name = "Lance", slot = "weapon", ores = 14, from = 33, line = "critdmg", like = "w12", text = "Everything behind one point" },
}
F.KindById = {}
for i, k in ipairs(F.Kinds) do
	k.index, k.family = i, F.FamilyOf[k.id]
	F.KindById[k.id] = k
end

F.Items, F.ItemById = {}, {}
local function item(def)
	def.kind = F.KindOf[def.id]
	def.family = F.FamilyOf[def.kind or ""]
	table.insert(F.Items, def)
	F.ItemById[def.id] = def
	return def
end
for z, m in ipairs(MADE) do
	item({ id = "w" .. z, slot = "weapon", realm = z, name = m[1], side = m[2], soul = m[3] or nil, c = Config.Zones[z].c })
	item({ id = "k" .. z, slot = "crown", realm = z, name = m[4], side = m[5], soul = m[6] or nil, c = Config.Zones[z].c })
end

-- Limited recipes: only between their days, with a material that falls everywhere on those days. They follow your road:
-- as strong as gear of the newest realm you have cleared, today and later.
F.Limited = {}
local function stamp(text)
	local y, m, d = string.match(text or "", "^(%d+)-(%d+)-(%d+)$")
	return y and os.time({ year = tonumber(y), month = tonumber(m), day = tonumber(d), hour = 0, min = 0, sec = 0 }) or 0
end
for _, e in ipairs(Updates.Forge or {}) do
	local ev = { id = e.id, name = e.name, c = e.c, from = stamp(e.from), to = stamp(e.to) + 86400, mat = "e_" .. e.id, items = {} }
	mat({ id = ev.mat, name = e.material, event = ev, c = e.c, look = e.look or e.id, from = e.name .. ": every foe in every realm" })
	for _, x in ipairs(e.items) do
		table.insert(ev.items, item({ id = x.id, slot = x.slot, event = ev, name = x.name, side = x.side, soul = x.soul, need = x.need, c = e.c }))
	end
	table.insert(F.Limited, ev)
end
-- Treasures of the month (Month): never made, only won; they follow the road like limited pieces do.
for _, m in ipairs(Month.List) do
	local def = item({ id = m.id, slot = m.slot, month = m.index, name = m.item, side = m.side, like = m.like, c = m.c })
	if m.kind then
		def.kind, def.family = m.kind, F.FamilyOf[m.kind]
	end
end
function F.Open(ev, now)
	return now >= ev.from and now < ev.to
end
function F.Now(now)
	for _, ev in ipairs(F.Limited) do
		if F.Open(ev, now) then
			return ev
		end
	end
	return nil
end

-- What an item is worth ----------------------------------------------------------------------------------------------------
-- The newest realm a player has cleared at least one island of (materials for things that follow the road).
function F.Realm(data)
	return math.clamp(math.ceil((data.bestStage or 0) / 3), 1, #Config.Zones)
end
function F.RealmOf(def, data)
	return def.realm or F.Realm(data)
end
function F.Main(def, realm, level)
	local s = F.SlotById[def.slot]
	return s.main, (s.base + s.step * (realm - 1)) * (1 + F.PerLevel * level)
end
function F.Side(def, realm, level)
	local x = SIDE[def.side]
	return def.side, (x[1] + x[2] * (realm - 1)) * (1 + F.PerLevel * level)
end
function F.Level(data, id)
	local g = data.gear
	local made = g and g.made and g.made[id]
	return made and (made.l or 0) or g and g.own[id]
end
-- How well it turned out: q from 0 (it cracked) over 50 (a hurried smith) to 100, and 110 when a miracle happens.
F.Plain = 50
-- { from, name, colour, lines it adds of its own }
F.Ranks = {
	{ 0, "Broken", rgb(150, 110, 100), 0 }, { 10, "Unfit", rgb(170, 160, 150), 0 }, { 25, "Crude", rgb(196, 200, 206), 0 }, { 45, "Plain", rgb(226, 232, 240), 0 }, { 60, "Fine", rgb(120, 226, 130), 0 },
	{ 75, "Superb", rgb(96, 184, 255), 1 }, { 88, "Masterwork", rgb(186, 120, 255), 2 }, { 96, "Flawless", rgb(255, 196, 70), 3 }, { 110, "Miracle", rgb(255, 110, 170), 4 },
}
function F.Rank(q)
	local best, at = F.Ranks[1], 1
	for i, r in ipairs(F.Ranks) do
		if q >= r[1] then
			best, at = r, i
		end
	end
	return best, at
end
local HAND = { { 0, 0.35 }, { 10, 0.5 }, { 25, 0.72 }, { 45, 0.94 }, { 50, 1 }, { 60, 1.05 }, { 75, 1.14 }, { 88, 1.25 }, { 96, 1.36 }, { 100, 1.42 }, { 110, 1.7 } }
function F.Hand(q)
	q = math.clamp(q or F.Plain, 0, 110)
	for i = 2, #HAND do
		if q <= HAND[i][1] then
			local a, b = HAND[i - 1], HAND[i]
			return a[2] + (b[2] - a[2]) * (q - a[1]) / (b[1] - a[1])
		end
	end
	return 1
end
-- The odds of a piece. skill 0..1: how the smith worked; harmony 0..1: how the ores get along; x: three rolls of 0..1.
-- A bad mix cracks, however good the smith; a good mix forgives a lot. Recipes are always in harmony and never crack.
F.Miracle = 0.03
function F.Crack(skill, harmony)
	return math.min(0.75, math.max(0, 0.66 - harmony) * 1.25 + math.max(0, 0.35 - skill) * 0.8)
end
function F.Turn(skill, harmony, x, recipe)
	local crack = recipe and 0 or F.Crack(skill, harmony)
	if x[1] < crack then
		return math.floor(x[2] * 24)
	end
	if skill >= 0.88 and harmony >= 0.8 and x[1] > 1 - F.Miracle then
		return 110
	end
	local q = 100 * (0.56 * skill + 0.28 * harmony) + 24 * (x[2] - 0.5) + 6
	return math.clamp(math.floor(q + 0.5), recipe and 25 or 12, 100), crack
end
F.HarmonyWord = { { 0, "They fight each other", rgb(255, 96, 84) }, { 0.5, "Uneasy", rgb(255, 160, 80) }, { 0.66, "It will hold", rgb(255, 220, 110) }, { 0.82, "Good company", rgb(140, 230, 130) }, { 0.96, "One of a kind", rgb(120, 230, 255) } }

-- What a mix of ores comes to. ores: { { id, n }, ... }, at most four kinds, together exactly what the mould takes; heart: a
-- lord's core thrown in. Returns { g = grade, h = harmony, t = { { line, share }, ... }, o = main ore, u = soul } or nil and why not.
F.MostOres, F.Trait = 4, 0.2
function F.Mix(kind, ores, heart)
	if type(ores) ~= "table" or #ores < 1 or #ores > F.MostOres then
		return nil, "One to four kinds of ore"
	end
	local total, sum, seen = 0, 0, {}
	for _, x in ipairs(ores) do
		local m = type(x) == "table" and F.MatById[x[1]]
		local n = type(x) == "table" and x[2]
		if not m or not m.ore or seen[m.id] or type(n) ~= "number" or n ~= n or n < 1 or n % 1 ~= 0 or n > 99 then
			return nil, "That is no ore"
		end
		seen[m.id] = true
		total += n
		sum += n * m.grade
	end
	if total ~= kind.ores then
		return nil, "This mould takes " .. kind.ores .. " ores"
	end
	-- how they get along: every ore with every other, by share; far apart in grade does not melt evenly
	local harmony, mean, spread = 0, 0, 0
	for _, a in ipairs(ores) do
		mean += F.MatById[a[1]].grade * a[2] / total
		for _, b in ipairs(ores) do
			harmony += a[2] * b[2] / total ^ 2 * F.Between(F.MatById[a[1]].temper, F.MatById[b[1]].temper)
		end
	end
	for _, a in ipairs(ores) do
		local m = F.MatById[a[1]]
		spread += m.vein and 0 or math.abs(m.grade - mean) * a[2] / total
	end
	harmony = math.clamp(harmony - math.max(0, spread - 0.7) * 0.06, 0, 1)
	local out = { h = math.floor(harmony * 100 + 0.5) / 100, g = math.floor((sum / total + (heart and 0.6 or 0)) * 100 + 0.5) / 100, t = {} }
	local lines, main, by = {}, nil, {}
	for _, x in ipairs(ores) do
		local m, share = F.MatById[x[1]], x[2] / total
		if not main or x[2] * (m.vein and 3 or 1) > main[2] then
			main = { m.id, x[2] * (m.vein and 3 or 1) }
		end
		if share >= F.Trait - 1e-6 then
			local v = math.min(1, 0.35 + share) * (m.vein and 1.15 + 0.12 * m.vein or 0.8)
			if by[m.trait] then
				by[m.trait][2] += v
			else
				by[m.trait] = { m.trait, v }
				table.insert(lines, by[m.trait])
			end
			if m.soul and share >= 0.25 and not out.u then
				out.u = m.soul
			end
		end
	end
	table.sort(lines, function(a, b)
		return a[2] == b[2] and a[1] < b[1] or a[2] > b[2]
	end)
	for i = 1, math.min(3, #lines) do
		out.t[i] = { lines[i][1], math.floor(lines[i][2] * 100 + 0.5) / 100 }
	end
	out.o = main[1]
	return out
end
-- Work of the better ranks gets a name of its own.
F.Names = { "Nightsong", "Dawnbreaker", "Quiet Thunder", "Last Laugh", "Winter's Debt", "Hollow Hymn", "Kingless", "Ember Vow", "Rainmaker", "Second Sunrise", "Widow's Lantern", "Old Friend", "Skyrender", "Mercy's End", "Tidecaller", "Moonless", "Ironheart", "First Light", "Grudge", "Silver Lie", "Stormpromise", "Deep Echo", "Bright Sorrow", "Oathkeeper", "Nine Winters", "Red Whisper", "Farewell", "Starhunger", "Thousand Steps", "Gentle Ruin" }
-- A piece made here by its owner, as a recipe would describe it. made: { k = mould, g = grade, q = how it turned out, l = level,
-- t = { { line, share } }, x = lines of its own rank, o = main ore, u = soul, n = name }
function F.MadeDef(id, made)
	local k = F.KindById[made.k]
	local ore = F.MatById[made.o] or F.Ores[1]
	local called = made.n and F.Names[made.n]
	return k and { id = id, made = made, slot = k.slot, kind = k.id, family = k.family, soul = made.u, c = ore.c, ore = ore, look = "x_" .. k.id, like = k.like, realm = math.clamp(math.floor(made.g + 0.5), 1, #Config.Zones),
		name = called or ore.name:gsub(" Ore$", "") .. " " .. k.name, sub = ore.name:gsub(" Ore$", "") .. " " .. k.name }
end
F.MostMade = 40
-- The recipe or the piece of one's own behind an id; nil when there is none.
function F.Def(data, id)
	if F.ItemById[id or ""] then
		return F.ItemById[id]
	end
	local made = data and data.gear and data.gear.made and data.gear.made[id or ""]
	return made and F.MadeDef(id, made) or nil
end
function F.Quality(data, id)
	local made = data.gear.made and data.gear.made[id]
	return made and made.q or data.gear.q and data.gear.q[id] or F.Plain
end
-- Every line of a piece: { { line, points }, ... }, the main one first.
function F.Lines(def, realm, level, q)
	local hand = F.Hand(q)
	if not def.made then
		local k1, v1 = F.Main(def, realm, level)
		local k2, v2 = F.Side(def, realm, level)
		return { { k1, v1 * hand }, { k2, v2 * hand } }
	end
	local s, g, k = F.SlotById[def.slot], def.made.g, F.KindById[def.kind]
	local up = hand * (1 + F.PerLevel * level)
	local function at(line)
		return SIDE[line][1] + SIDE[line][2] * (g - 1)
	end
	local list = { { s.main, (s.base + s.step * (g - 1)) * up }, { k.line, at(k.line) * 0.5 * up } }
	local _, rank = F.Rank(q or F.Plain)
	for _, t in ipairs(rank <= 2 and {} or def.made.t) do -- what cracked has lost what its ores could do
		table.insert(list, { t[1], at(t[1]) * t[2] * 0.62 * up })
	end
	for _, t in ipairs(def.made.x or {}) do
		table.insert(list, { t[1], at(t[1]) * t[2] * 0.4 * up })
	end
	-- what comes from two sides is one line
	local once, first = {}, {}
	for _, l in ipairs(list) do
		if first[l[1]] then
			first[l[1]][2] += l[2]
		else
			first[l[1]] = l
			table.insert(once, l)
		end
	end
	return once
end
-- What is on the body, as others see it: "w3:5", or "hammer.o7:5" for a piece of one's own.
function F.Text(data, slot)
	local id = data.gear[slot]
	local def = F.Def(data, id)
	if not def then
		return ""
	end
	return def.made and def.kind .. "." .. def.made.o .. ":" .. (def.made.l or 0) or id .. ":" .. (data.gear.own[id] or 0)
end
function F.Parse(text)
	local id, level = string.match(text or "", "^([%w_%.]+):?(%d*)$")
	level = tonumber(level) or 0
	if F.ItemById[id or ""] then
		return F.ItemById[id], level
	end
	local k, o = string.match(id or "", "^(%a+)%.(%w+)$")
	if F.KindById[k or ""] and F.MatById[o or ""] then
		return F.MadeDef(id, { k = k, o = o, g = F.MatById[o].grade, t = {}, l = level }), level
	end
	return nil, 0
end

-- A weapon and a guardian of one kind strike as one. 2: the very same kind, 1: the same family, 0: each for himself, which
-- costs nothing.
F.Chemistry = {
	{ name = "Kindred arms", dmg = 7, brk = 5, every = 9, factor = 3, text = "The same family of weapon: +7% damage, and every 9th strike you strike together" },
	{ name = "Perfect pair", dmg = 15, brk = 12, every = 6, factor = 5, text = "The very same weapon: +15% damage, and every 6th strike you strike together" },
}
function F.Pairing(kind, guardian)
	local his = F.GuardianKind(guardian)
	if not kind or not his then
		return 0
	end
	return kind == his and 2 or F.FamilyOf[kind] == F.FamilyOf[his] and 1 or 0
end
function F.PairOf(data)
	local def = F.Def(data, data.gear and data.gear.weapon)
	return def and F.Pairing(def.kind, data.guardian) or 0
end

-- Adds what is worn to a table of bonuses in points (Talismans.Stats).
function F.Add(sum, data)
	local g = data.gear
	if not g then
		return
	end
	local realms = {}
	for _, s in ipairs(F.Slots) do
		local id = g[s.id]
		local def = F.Def(data, id)
		local level = def and F.Level(data, id)
		if level then
			for _, l in ipairs(F.Lines(def, F.RealmOf(def, data), level, F.Quality(data, id))) do
				sum[l[1]] += l[2]
			end
			if def.soul then
				sum.souls[def.soul] = true
			end
			table.insert(realms, def.made and def.made.o or def.event and def.event.id or def.realm)
		end
	end
	local pair = F.Chemistry[F.PairOf(data)]
	if pair then
		sum.dmg += pair.dmg
		sum.brk += pair.brk
	end
	if #realms == 2 and realms[1] == realms[2] then
		sum.dmg += F.Pair.dmg
		sum.chi += F.Pair.chi
	end
end

-- Prices ---------------------------------------------------------------------------------------------------------------------
-- A price is { coins =, mats = { { id, n }, ... } }. Coins: islands of that realm, times what they pay. Dust is for talismans
-- alone, materials are for the Forge alone.
local function round(n)
	local unit = 10 ^ math.max(0, math.floor(math.log10(math.max(1, n))) - 1)
	return math.floor(n / unit + 0.5) * unit
end
local function pays(realm)
	return Config.Stages[realm * 3].coins
end
function F.Cost(def, data)
	local r = F.RealmOf(def, data)
	local weapon = def.slot == "weapon"
	if def.event then
		return { coins = round(pays(r) * 3), mats = { { def.event.mat, def.need }, { "m" .. r, 8 + r } } }
	end
	return {
		coins = round(pays(r) * (weapon and 3 or 2.5)),
		mats = { { "o" .. r * 3, 5 + r }, { "m" .. r, (weapon and 6 or 5) + r }, { "c" .. r, 1 + r // (weapon and 4 or 5) } },
	}
end
-- Work of one's own: the ores of the mix, a heart if one is thrown in, and coals.
function F.MixCost(kind, ores, heart, mix)
	local mats = {}
	for _, x in ipairs(ores) do
		table.insert(mats, { x[1], x[2] })
	end
	if heart then
		table.insert(mats, { heart, 1 })
	end
	return { coins = round(pays(math.clamp(math.ceil(mix.g), 1, #Config.Zones)) * 1.2), mats = mats }
end
-- Whether somebody knows what goes into a recipe: he made it, or has held the thing it is named for. A weapon is known by the
-- lord's core, a crown by the realm's material, a limited piece by the material of its days.
function F.Key(def)
	return def.month and "" or def.event and def.event.mat or (def.slot == "weapon" and "c" or "m") .. def.realm
end
function F.Knows(data, def)
	return data.gear.own[def.id] ~= nil or data.met ~= nil and data.met[F.Key(def)] == true or F.Has(data, F.Key(def)) > 0
end
function F.UpCost(def, level, data)
	local r = F.RealmOf(def, data)
	if def.made then
		local o = def.made.o
		local mats = { { "m" .. r, 2 + level + r // 4 }, { o, def.ore.vein and 1 + level // 4 or 2 + level // 2 } }
		if level == 4 or level == 9 then
			table.insert(mats, { "c" .. r, 1 + r // 6 })
		end
		return { coins = round(pays(r) * (0.4 + 0.2 * level)), mats = mats }
	end
	local mats = { { "m" .. r, 3 + math.floor(level * 1.2) + r // 3 } }
	if level == 4 or level == 9 then
		table.insert(mats, { def.event and def.event.mat or "c" .. r, def.event and 20 or 1 + r // 6 })
		if def.event then
			mats[2] = { "c" .. r, 1 + r // 6 } -- its own days may be over: a core does it too
		end
	end
	return { coins = round(pays(r) * (0.4 + 0.2 * level)), mats = mats }
end
-- The bench: things that can be made again and again.
F.Refine = 25 -- of a realm's material for one core of its lord
function F.MeltDust(id)
	local m = F.MatById[id]
	if m.vein then
		return ({ 30, 80, 220, 600, 1600 })[m.vein]
	end
	return m.event and 20 or (m.core and 40 or 10) + m.realm * (m.core and 8 or 2)
end
F.Melt = { mat = 10, core = 1, vein = 1 } -- how many go into the fire at once
F.SealPerDay = 1
function F.SealCost(data)
	local r = F.Realm(data)
	return { coins = round(pays(r) * 6), mats = { { "m" .. r, 20 }, { "c" .. r, 2 } } }
end

-- Awakening: the later forms of a guardian are made with what grows in its home realm.
local FORM = { [4] = { 6, 0 }, [6] = { 10, 1 }, [9] = { 16, 2 } } -- step -> material, cores
function F.Home(def)
	return math.clamp(math.ceil(math.max(1, def.needBest or 1) / 3), 1, #Config.Zones)
end
function F.AwakenMats(def, level)
	local x = FORM[level + 1]
	if not x then
		return {}
	end
	local r = F.Home(def)
	local list = { { "m" .. r, x[1] + r } }
	if x[2] > 0 then
		table.insert(list, { "c" .. r, x[2] + r // 8 })
	end
	return list
end

function F.Has(data, id)
	return data.mats and data.mats[id] or 0
end
-- The first thing of a price that is still missing, in words; nil when all of it is there.
function F.Missing(data, cost)
	for _, m in ipairs(cost.mats) do
		if F.Has(data, m[1]) < m[2] then
			return F.MatById[m[1]].name .. " " .. F.Has(data, m[1]) .. " / " .. m[2], m[1]
		end
	end
	if data.coins < (cost.coins or 0) then
		return "Not enough Coins", "coins"
	end
	return nil
end

-- What each kind of money and material is for, and where it comes from: the Guide reads this.
function F.GuideName(key)
	for _, g in ipairs(F.Guide) do
		if g.key == key then
			return g.name
		end
	end
	return ""
end
F.Guide = {
	{ key = "coins", name = "Coins", icon = "Coin", c = rgb(255, 206, 84), money = true, use = "Guardians, awakening, beasts, scrolls, techniques, the Forging Place", from = "Every island you clear. Later islands pay more" },
	{ key = "pearls", name = "Moon Pearls", icon = "Pearl", c = rgb(190, 225, 255), money = true, use = "Draws at the Spirit Gate and the Pearl Shop", from = "Quests, daily gifts, first clears, the Quiet Garden, the Store" },
	{ key = "seals", name = "Spirit Seals", icon = "Seal", c = rgb(220, 160, 255), use = "A ticket for one draw at the Spirit Gate", from = "Codes, seasons, the Forging Place, or 100 Moon Pearls" },
	{ key = "souls", name = "Souls", icon = "Soul", c = rgb(170, 150, 255), use = "New guardians and their later forms", from = "Every boss, and now and then an elite" },
	{ key = "dust", name = "Dust", icon = "Dust", c = rgb(236, 206, 150), use = "Upgrades of jewels", from = "Break jewels you don't need, or melt materials" },
	{ key = "relics", name = "Relics", icon = "Relic", c = rgb(120, 255, 206), use = "Spirit Eyes and the relic recipes of the Forging Place", from = "World bosses, treasure spirits and goals" },
	{ key = "ores", name = "Ores", icon = "o1", c = rgb(150, 200, 255), use = "The Forging Place: melt them, mix them, make a weapon of your own", from = "Every island has its own, better the further you go. Rare veins turn up anywhere" },
	{ key = "mats", name = "Materials", icon = "m1", c = rgb(120, 220, 120), use = "Weapons, crowns and the later forms of guardians", from = "Each realm has its own. Foes carry the material, the lord its core" },
}
return F
