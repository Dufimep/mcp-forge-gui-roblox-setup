-- ReplicatedStorage.Shared.Config (ModuleScript)
-- GUARDIAN RISING: every piece of content and every tuning number lives here (techniques: Shared.Techniques).
local Config = {}
local rgb = Color3.fromRGB
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Tech = require(Shared:WaitForChild("Techniques"))
local Own = require(Shared:WaitForChild("Own"))
local Trials = require(Shared:WaitForChild("Trials"))
local Month = require(Shared:WaitForChild("Month"))
for _, key in ipairs({ "Roles", "Hazards", "Affixes", "AffixOrder", "Elite", "Lucky", "Style", "StyleRank", "Break", "Parry", "Flash", "Goals", "Goal" }) do
	Config[key] = Trials[key]
end

-- The long road -----------------------------------------------------------------------------------------------
-- Trials: from this guardian on you must defeat it in a duel before it can be bought. Every loss makes the next try easier.
Config.Trial = { from = 3, resolve = 0.08, most = 8 }
-- Bond: a level for every guardian, earned by fighting at its side. awaken[n]: the Bond that awakening step n asks for.
Config.Bond = { base = 14, growth = 1.2, bend = 20, slow = 1.07, per = 0.02, cap = 20, capPerWorld = 10, most = 100, awaken = { 1, 1, 2, 4, 6, 8, 10, 13, 16, 20 } }
-- Realm Marks: every realm lord you defeat for the first time multiplies your Chi for ever.
Config.RealmMark = 1.6
-- Rank: never resets. +1% Chi a rank.
Config.Rank = { base = 120, growth = 1.06, per = 0.01, names = { "Novice", "Runner", "Seeker", "Blade", "Warden", "Master", "Sage", "Legend", "Myth", "Eternal" } }
-- What a deed is worth: points for Rank and season, and Bond for the guardian at your side.
Config.Deeds = {
	points = { kills = 1, elites = 4, bosses = 15, stages = 5, titan = 60, duels = 25, daily = 80, weekly = 250 },
	bond = { kills = 1, elites = 4, bosses = 19, titan = 50, duels = 15 },
}
-- World Tiers: the islands again, stronger and richer, without end. Defeat every realm boss to open the next.
-- coin: every tier pays this share of the last island more; coinClimb: from the first island of a tier to its last.
-- foe: Chi asked by island 1 of tier 2 against the last island; step: from tier to tier; climb: from the first island to the last.
Config.World = { foe = 1.3, step = 14, climb = 10, chi = 3, coin = 0.25, coinClimb = 1.3, elites = 0.25, quick = 0.1, souls = 8 }

Config.GameName = "GUARDIAN RISING"
Config.StatName = "Chi"


-- Rarities ---------------------------------------------------------------------------------
Config.Rarities = {
	Common = { order = 1, color = rgb(190, 200, 214), dark = rgb(96, 106, 124) },
	Uncommon = { order = 2, color = rgb(104, 214, 108), dark = rgb(34, 116, 56) },
	Rare = { order = 3, color = rgb(74, 170, 255), dark = rgb(24, 82, 168) },
	Epic = { order = 4, color = rgb(186, 104, 255), dark = rgb(88, 36, 156) },
	Legendary = { order = 5, color = rgb(255, 186, 46), dark = rgb(168, 92, 8) },
	Mythical = { order = 6, color = rgb(255, 78, 110), dark = rgb(146, 18, 56) },
	Divine = { order = 7, color = rgb(132, 246, 255), dark = rgb(30, 120, 168) },
	Origin = { order = 8, color = rgb(255, 74, 66), dark = rgb(92, 4, 22) }, -- there is one, and it is taken
}

-- Guardians: the first 12 unlock in order with Coins; relic guardians come from the Workshop of the Forge.
-- fx picks the strike particles, c1/c2 the spirit colours. passive: kind + value, read by the server.
Config.Guardians = {
	{ id = "monk", name = "Ashen Monk", rarity = "Common", mult = 1, cost = 0, element = "body", weapon = "staff", fx = "steel", c1 = rgb(255, 226, 170), c2 = rgb(176, 150, 128), passive = { kind = "element", key = "body", value = 0.15, text = "+15% Body technique damage" } },
	{ id = "jade", name = "Jade Sentinel", rarity = "Common", mult = 2, cost = 250, needBest = 1, souls = 0, element = "wind", weapon = "spear", fx = "leaf", c1 = rgb(176, 255, 196), c2 = rgb(40, 170, 104), passive = { kind = "element", key = "wind", value = 0.15, text = "+15% Wind technique damage" } },
	{ id = "tide", name = "Tide Warden", rarity = "Uncommon", mult = 3.2, cost = 500, needBest = 3, souls = 1, element = "water", weapon = "trident", fx = "wave", c1 = rgb(150, 238, 255), c2 = rgb(24, 122, 214), passive = { kind = "element", key = "water", value = 0.15, text = "+15% Water technique damage" } },
	{ id = "ember", name = "Ember Shogun", rarity = "Uncommon", mult = 5, cost = 1300, needBest = 5, souls = 6, element = "fire", weapon = "odachi", fx = "fire", c1 = rgb(255, 200, 90), c2 = rgb(255, 84, 30), passive = { kind = "element", key = "fire", value = 0.15, text = "+15% Fire technique damage" } },
	{ id = "frost", name = "Frost Ronin", rarity = "Rare", mult = 9, cost = 4500, needBest = 8, souls = 16, element = "water", weapon = "katana", fx = "ice", c1 = rgb(214, 248, 255), c2 = rgb(84, 178, 250), passive = { kind = "cooldown", value = 0.1, text = "-10% technique cooldowns" } },
	{ id = "bloom", name = "Bloom Priestess", rarity = "Rare", mult = 16, cost = 11000, needBest = 11, souls = 35, element = "earth", weapon = "bow", fx = "petal", c1 = rgb(255, 214, 230), c2 = rgb(250, 104, 160), passive = { kind = "element", key = "earth", value = 0.15, text = "+15% Earth technique damage" } },
	{ id = "storm", name = "Storm Oni", rarity = "Epic", mult = 32, cost = 32000, needBest = 15, souls = 70, element = "lightning", weapon = "club", fx = "bolt", c1 = rgb(255, 242, 130), c2 = rgb(92, 84, 224), passive = { kind = "element", key = "lightning", value = 0.15, text = "+15% Lightning technique damage" } },
	{ id = "tengu", name = "Shadow Tengu", rarity = "Epic", mult = 64, cost = 100000, needBest = 19, souls = 140, element = "eye", weapon = "ringstaff", fx = "void", c1 = rgb(196, 140, 255), c2 = rgb(52, 22, 100), passive = { kind = "element", key = "eye", value = 0.15, text = "+15% Spirit Eye technique damage" } },
	{ id = "colossus", name = "Iron Colossus", rarity = "Legendary", mult = 140, cost = 300000, needBest = 24, souls = 270, element = "earth", weapon = "hammer", fx = "sand", c1 = rgb(226, 236, 248), c2 = rgb(176, 104, 62), passive = { kind = "shield", value = 2, text = "+2 s Spirit Shield" } },
	{ id = "solar", name = "Solar Deity", rarity = "Legendary", mult = 320, cost = 1000000, needBest = 30, souls = 500, element = "fire", weapon = "sunblade", fx = "sun", c1 = rgb(255, 248, 206), c2 = rgb(255, 184, 40), passive = { kind = "ult", value = 0.1, text = "+10% ultimate damage" } },
	{ id = "lunar", name = "Lunar Empress", rarity = "Mythical", mult = 750, cost = 3000000, needBest = 37, souls = 900, element = "eye", weapon = "naginata", fx = "star", c1 = rgb(236, 236, 255), c2 = rgb(142, 96, 236), passive = { kind = "spirit", value = 0.2, text = "+20% Spirit gain" } },
	{ id = "celestial", name = "Celestial Dragon Lord", rarity = "Divine", mult = 1800, cost = 8000000, needBest = 44, souls = 1600, element = "wind", weapon = "greatblade", fx = "spire", c1 = rgb(255, 255, 255), c2 = rgb(96, 226, 255), passive = { kind = "tech", value = 0.15, text = "+15% damage on every technique" } },
	-- relic guardians (bought with Relics)
	{ id = "asura", name = "Six-Armed Asura", rarity = "Epic", mult = 75, relics = 1500, coins = 110000, needBest = 21, souls = 120, element = "body", weapon = "sixblades", fx = "blood", c1 = rgb(255, 130, 130), c2 = rgb(186, 16, 44), passive = { kind = "strike", value = 0.25, text = "+25% strike damage" } },
	{ id = "kirin", name = "Void Kirin Knight", rarity = "Mythical", mult = 430, relics = 6000, coins = 1200000, needBest = 33, souls = 600, element = "lightning", weapon = "glaive", fx = "void", c1 = rgb(110, 255, 232), c2 = rgb(48, 40, 150), passive = { kind = "beast", value = 3, text = "+3 s Beast Mode" } },
	-- drawn at the Spirit Gate. Their Chi follows the path: scale x the strongest path guardian you own (see Formulas),
	-- so they stay strong for ever and never make the road shorter than it should be
	{ id = "reaper", name = "Hollow Reaper", rarity = "Epic", mult = 1, scale = 1.25, gate = true, element = "eye", weapon = "scythe", fx = "void", c1 = rgb(150, 255, 214), c2 = rgb(48, 92, 130), passive = { kind = "strike", value = 0.2, text = "+20% strike damage" } },
	{ id = "fan", name = "Gale Dancer", rarity = "Epic", mult = 1, scale = 1.25, gate = true, element = "wind", weapon = "fans", fx = "leaf", c1 = rgb(206, 255, 244), c2 = rgb(40, 186, 196), passive = { kind = "cooldown", value = 0.12, text = "-12% technique cooldowns" } },
	{ id = "prism", name = "Prism Archon", rarity = "Legendary", mult = 1, scale = 1.6, gate = true, element = "lightning", weapon = "prismlance", fx = "ice", c1 = rgb(255, 226, 250), c2 = rgb(178, 92, 255), passive = { kind = "tech", value = 0.2, text = "+20% damage on every technique" } },
	-- limited: each has its own weeks at the Gate
	{ id = "crimson", name = "Crimson Countess", rarity = "Mythical", mult = 1, scale = 2.1, gate = true, limited = true, element = "body", weapon = "rapier", fx = "blood", c1 = rgb(255, 150, 160), c2 = rgb(214, 16, 58), passive = { kind = "strike", value = 0.4, text = "+40% strike damage" } },
	{ id = "wyrm", name = "Glacier Wyrm King", rarity = "Mythical", mult = 1, scale = 2.1, gate = true, limited = true, element = "water", weapon = "frostaxe", fx = "ice", c1 = rgb(224, 250, 255), c2 = rgb(56, 140, 255), passive = { kind = "shield", value = 3, text = "+3 s Spirit Shield" } },
	{ id = "chrono", name = "Chrono Monarch", rarity = "Divine", mult = 1, scale = 2.4, gate = true, limited = true, element = "lightning", weapon = "clockblade", fx = "star", c1 = rgb(255, 238, 170), c2 = rgb(36, 196, 186), passive = { kind = "ult", value = 0.25, text = "+25% ultimate damage" } },
	-- the Crown of the Eclipse: always at the Gate, and the rarest thing in it
	{ id = "eclipse", name = "Eclipse Sovereign", rarity = "Divine", mult = 1, scale = 3, gate = true, crown = true, element = "eye", weapon = "eclipseblade", fx = "eclipse", c1 = rgb(255, 216, 128), c2 = rgb(138, 44, 255), passive = { kind = "all", value = 0.3, text = "+30% strike, technique and ultimate damage" } },
	-- given by hand only: in no banner, in no shop. What each of their evolutions is: Shared.Varekh, Shared.Caldrith, Shared.Salvation
	{ id = "varekh", name = "Varekh, the Last Halo", rarity = "Origin", mult = 1, scale = 1.6, gate = true, own = true, element = "eye", weapon = "shade", fx = "void", c1 = rgb(236, 240, 255), c2 = rgb(74, 72, 104), passive = { kind = "all", value = 1, text = "+100% strike, technique and ultimate damage" } },
	{ id = "caldrith", name = "Caldrith, the Drowned Moon", rarity = "Origin", mult = 1, scale = 1.6, gate = true, own = true, element = "eye", weapon = "tidesword", fx = "abyss", c1 = rgb(176, 226, 240), c2 = rgb(74, 88, 178), passive = { kind = "all", value = 1, text = "+100% strike, technique and ultimate damage" } },
	{ id = "salvation", name = "Forgotten Salvation", rarity = "Origin", mult = 1, scale = 1.6, gate = true, own = true, element = "eye", weapon = "hourblade", fx = "time", c1 = rgb(226, 236, 255), c2 = rgb(72, 118, 255), passive = { kind = "all", value = 1, text = "+100% strike, technique and ultimate damage" } },
}
Config.MainGuardians = 12
Config.GuardianIndex = {}
for i, s in ipairs(Config.Guardians) do
	s.index = i
	Config.GuardianIndex[s.id] = i
end
-- A guardian whose evolutions are different fighters has an entry for each of them: the same guardian (id, index,
-- rarity), with its own colours, weapon, figure and voice. For every other guardian this is simply its entry.
for _, g in ipairs(Config.Guardians) do
	if Own.ById[g.id] then
		g.looks = {}
		for i, form in ipairs(Own.ById[g.id].Forms) do
			local own = table.clone(g)
			for k, v in pairs(form) do
				own[k] = v
			end
			g.looks[i] = own
		end
	end
end
function Config.Form(def, stage)
	if type(def) == "string" then
		def = Config.Guardians[Config.GuardianIndex[def] or 1]
	end
	return def.looks and def.looks[math.clamp(stage or 1, 1, #def.looks)] or def
end

-- Awakening: +12% of the guardian's multiplier per level; levels open five manifestation stages.
Config.Awaken = {
	maxLevel = 10, perLevel = 0.12, costShare = 0.07, growth = 1.3, minCost = 30,
	stages = {
		{ from = 0, name = "SPARK", height = 9, alpha = 0.55 }, { from = 2, name = "BONES", height = 12, alpha = 0.42 }, { from = 4, name = "FORM", height = 15, alpha = 0.4 },
		{ from = 6, name = "ARMOUR", height = 18, alpha = 0.16 }, { from = 9, name = "ASCENDED", height = 24, alpha = 0.08 },
	},
}

-- Combat -----------------------------------------------------------------------------------
-- chi: what one strike trains, as a share of a second of Chi
Config.Strike = { cooldown = 0.32, factor = 1, range = 13, cone = 75, chi = 0.35 }
Config.Shield = { cut = 0.7, seconds = 3, cooldown = 8 }
Config.BeastMode = { seconds = 10, size = 2, damage = 3, taken = 0.5, speed = 8, height = 20,
	-- the beast's own three moves: Chi x factor (before the x3 of Beast Mode); their shapes are in Shared.Moves
	M1 = { cooldown = 0.5, factor = 1 },
	E = { cooldown = 3.5, factor = 2.4 },
	Q = { cooldown = 5, factor = 3.6, charge = 0.8, range = 52, radius = 22 } }
Config.Summon = { seconds = 12, cooldown = 40, every = 0.9, range = 30, factor = 1.5, perRarity = 0.25, height = 13 }

-- Ultimates ---------------------------------------------------------------------------------
-- One Spirit bar fills by fighting (gain). R spends it on the guardian's ultimate, F on Beast Mode.
--   reach   where the circle sits in front of you      radius  default hit circle
--   time    seconds of action after the cut-in         cam     { back, up, side, lookUp } wide shot
--   hits    t (seconds after the cut-in), share of the total damage, optional r (own radius),
--           line (forward strip of that length), w (strip half-width), pull / knock / launch in studs.
-- Total damage = Chi x (base + perRarity x rarity) split over the hits; each hit can crit.
Config.Ult = {
	max = 100, intro = 0.9, base = 14, perRarity = 1.5,
	gain = { swing = 0.5, M1 = 1.2, tech = 5, kill = 3, boss = 15, hurt = 2 },
}
local function hits(...)
	local list = {}
	for _, h in ipairs({ ... }) do
		for i = 0, (h.n or 1) - 1 do
			list[#list + 1] = { t = h.t + (h.step or 0) * i, share = h.share, r = h.r, line = h.line, w = h.w, pull = h.pull, knock = h.knock, launch = h.launch }
		end
	end
	return list
end
Config.Ults = {
	monk = { name = "Thousand Palms", tag = "Stillness, then the storm", reach = 16, radius = 22, time = 2.4, cam = { 8, 13, 32, 9 },
		hits = hits({ t = 0.25, step = 0.13, n = 9, share = 0.05 }, { t = 1.7, share = 0.55, r = 26, launch = 9, knock = 6 }) },
	jade = { name = "Gale Spiral", tag = "The forest exhales", reach = 20, radius = 24, time = 2.5, cam = { 8, 14, 38, 14 },
		hits = hits({ t = 0.3, step = 0.16, n = 7, share = 0.05, pull = 5, launch = 6 }, { t = 1.75, share = 0.65, r = 27, launch = 14, knock = 8 }) },
	tide = { name = "Riptide Prison", tag = "No breath, no escape", reach = 22, radius = 22, time = 2.5, cam = { 8, 14, 38, 11 },
		hits = hits({ t = 0.3, step = 0.18, n = 6, share = 0.05, pull = 6 }, { t = 1.7, share = 0.7, r = 28, launch = 12, knock = 9 }) },
	ember = { name = "Burning Horizon", tag = "One cut lights the sky", reach = 0, radius = 28, time = 2.5, cam = { 20, 17, 34, 10 },
		hits = hits({ t = 0.45, share = 0.12 }, { t = 0.8, share = 0.14 }, { t = 1.15, share = 0.14 }, { t = 1.75, share = 0.6, r = 36, knock = 13, launch = 8 }) },
	frost = { name = "Silent Snowfall", tag = "You were already cut", reach = 14, radius = 32, time = 2.7, cam = { 12, 15, 36, 10 },
		hits = hits({ t = 0.3, share = 0.1 }, { t = 1.95, share = 0.9, r = 36, launch = 8, knock = 6 }) },
	bloom = { name = "Petal Storm", tag = "Every arrow, a blossom", reach = 26, radius = 25, time = 2.6, cam = { 8, 13, 40, 15 },
		hits = hits({ t = 0.55, step = 0.09, n = 11, share = 0.04 }, { t = 1.85, share = 0.56, r = 29, launch = 10, knock = 7 }) },
	storm = { name = "Drums of the Tempest", tag = "Hear the sky break", reach = 18, radius = 28, time = 2.6, cam = { 10, 14, 38, 13 },
		hits = hits({ t = 0.35, step = 0.28, n = 4, share = 0.09 }, { t = 1.75, share = 0.64, r = 32, launch = 13, knock = 9 }) },
	tengu = { name = "Crow Eclipse", tag = "Feathers fall like night", reach = 22, radius = 28, time = 2.6, cam = { 8, 14, 38, 14 },
		hits = hits({ t = 0.3, step = 0.12, n = 9, share = 0.04, pull = 3 }, { t = 1.8, share = 0.64, r = 30, launch = 12, knock = 8 }) },
	colossus = { name = "Mountain Fall", tag = "Even mountains kneel", reach = 24, radius = 30, time = 2.7, cam = { 10, 15, 42, 15 },
		hits = hits({ t = 0.4, share = 0.1, launch = 5 }, { t = 0.8, share = 0.12, launch = 5 }, { t = 1.7, share = 0.6, r = 34, launch = 18, knock = 8 }, { t = 2.05, share = 0.18, r = 38, knock = 5 }) },
	solar = { name = "Daybreak Judgement", tag = "The sun answers", reach = 24, radius = 32, time = 2.8, cam = { 8, 13, 44, 18 },
		hits = hits({ t = 0.5, step = 0.25, n = 4, share = 0.06 }, { t = 1.95, share = 0.76, r = 37, knock = 13, launch = 9 }) },
	lunar = { name = "Moonlit Requiem", tag = "Dance beneath the silver", reach = 20, radius = 30, time = 2.8, cam = { 18, 13, 36, 15 },
		hits = hits({ t = 0.4, step = 0.2, n = 6, share = 0.06, line = 50, w = 15 }, { t = 2, share = 0.64, r = 36, launch = 12, knock = 8 }) },
	celestial = { name = "Heaven Splitter", tag = "The dragon parts the heavens", reach = 28, radius = 34, time = 3, cam = { 14, 15, 46, 20 },
		hits = hits({ t = 0.45, step = 0.14, n = 7, share = 0.04 }, { t = 2.05, share = 0.5, r = 42, knock = 12, launch = 14 }, { t = 2.05, share = 0.22, line = 70, w = 12 }) },
	asura = { name = "Hundred Blades", tag = "Six arms, no mercy", reach = 14, radius = 25, time = 2.5, cam = { 8, 13, 32, 9 },
		hits = hits({ t = 0.15, step = 0.075, n = 18, share = 0.025 }, { t = 1.8, share = 0.55, r = 29, launch = 10, knock = 9 }) },
	kirin = { name = "Starless Charge", tag = "Faster than the dark", reach = 26, radius = 28, time = 2.7, cam = { 14, 13, 50, 10 },
		hits = hits({ t = 0.5, share = 0.18, line = 56, w = 14 }, { t = 0.95, share = 0.18, line = 56, w = 14 }, { t = 1.85, share = 0.64, r = 34, launch = 14, knock = 10 }) },
	reaper = { name = "Harvest of Souls", tag = "Every candle goes out", reach = 18, radius = 30, time = 2.6, cam = { 10, 14, 38, 12 },
		hits = hits({ t = 0.3, step = 0.2, n = 6, share = 0.05, pull = 5 }, { t = 1.8, share = 0.7, r = 34, launch = 8, knock = 6 }) },
	fan = { name = "Eye of the Typhoon", tag = "Dance, and the sky dances", reach = 18, radius = 29, time = 2.6, cam = { 8, 14, 38, 14 },
		hits = hits({ t = 0.3, step = 0.13, n = 10, share = 0.04, pull = 4, launch = 3 }, { t = 1.8, share = 0.6, r = 33, launch = 16, knock = 9 }) },
	prism = { name = "Seven Lights", tag = "Look at what light hides", reach = 24, radius = 30, time = 2.7, cam = { 14, 14, 44, 14 },
		hits = hits({ t = 0.45, step = 0.17, n = 7, share = 0.05 }, { t = 1.9, share = 0.45, r = 35, launch = 11, knock = 9 }, { t = 1.95, share = 0.2, line = 66, w = 16 }) },
	crimson = { name = "Red Masquerade", tag = "May I have this last dance?", reach = 16, radius = 29, time = 2.7, cam = { 9, 13, 34, 10 },
		hits = hits({ t = 0.25, step = 0.1, n = 13, share = 0.03 }, { t = 1.9, share = 0.61, r = 34, launch = 11, knock = 8 }) },
	wyrm = { name = "World of Ice", tag = "Winter remembers its king", reach = 20, radius = 34, time = 2.9, cam = { 12, 15, 44, 16 },
		hits = hits({ t = 0.45, share = 0.12 }, { t = 0.85, share = 0.12 }, { t = 1.25, share = 0.12 }, { t = 2, share = 0.64, r = 40, launch = 10, knock = 12 }) },
	chrono = { name = "The Last Second", tag = "Your time was mine", reach = 22, radius = 34, time = 3, cam = { 12, 15, 46, 18 },
		hits = hits({ t = 0.4, share = 0.08 }, { t = 0.7, step = 0.09, n = 12, share = 0.02 }, { t = 2.1, share = 0.68, r = 42, launch = 14, knock = 12 }) },
	eclipse = { name = "The Day That Ended", tag = "Kneel. The night has a king.", reach = 22, radius = 36, time = 3.4, cam = { 12, 15, 48, 19 },
		hits = hits({ t = 0.55, step = 0.16, n = 8, share = 0.03, pull = 3 }, { t = 2.45, share = 0.76, r = 46, launch = 16, knock = 13 }) },
}

for id, own in pairs(Own.ById) do
	Config.Ults[id] = own.Ults[1]
end
-- The ultimate of a guardian in one of its forms. over: the one it has while it is out of time (Shared.Salvation)
function Config.UltOf(id, stage, over)
	local own = Own.ById[id]
	if own and over and own.Ults2 then
		return own.Ults2[math.clamp(stage or 1, 1, #own.Ults2)]
	end
	return own and own.Ults[math.clamp(stage or 1, 1, #own.Ults)] or Config.Ults[id]
end

Config.Crit = { base = 0.12, mult = 2 }

-- Hero upgrades (Awaken menu, second tab) ------------------------------------------------------
Config.Upgrades = {
	{ id = "crit", name = "Keen Focus", desc = "+2% critical chance", max = 10, base = 150, growth = 1.8, icon = "UpCrit" },
	{ id = "coins", name = "Lucky Charm", desc = "+10% Coins from islands", max = 20, base = 200, growth = 1.55, icon = "Coin" },
	{ id = "speed", name = "Wind Step", desc = "+1 walk speed", max = 8, base = 100, growth = 1.8, icon = "UpSpeed" },
	{ id = "health", name = "Iron Body", desc = "+20 max health", max = 25, base = 100, growth = 1.4, icon = "UpHealth" },
	{ id = "summons", name = "Wide Contract", desc = "+1 Summon slot", max = 2, base = 1200, growth = 7, icon = "Summons" },
}
Config.UpgradeById = {}
for _, u in ipairs(Config.Upgrades) do Config.UpgradeById[u.id] = u end

-- Levels and rebirth -------------------------------------------------------------------------
Config.Rebirth = { baseLevel = 25, step = 20, bend = 15, after = 10 } -- a smaller step after the bend
Config.Level = { base = 14, growth = 1.05, linear = 9 }

-- Spirit Beasts: a multiplier and a cloak; F at a full Spirit bar turns you into one -------------
Config.Beasts = {
	{ id = "fox", name = "Ember Fox", mult = 1.5, cost = 250, c1 = rgb(255, 236, 190), c2 = rgb(255, 150, 50), kind = "flame", height = 18, moves = { "Tri-Tail Swipe", "Cinder Howl", "Foxfire Storm" } },
	{ id = "wolf", name = "Storm Wolf", mult = 2, cost = 500, c1 = rgb(214, 236, 255), c2 = rgb(80, 130, 255), kind = "bolt", height = 18, moves = { "Thunder Fang", "Storm Howl", "Tempest Orb" } },
	{ id = "bear", name = "Frost Bear", mult = 3, cost = 1500, c1 = rgb(236, 250, 255), c2 = rgb(110, 200, 250), kind = "snow", height = 21, moves = { "Glacier Paw", "Blizzard Roar", "Avalanche" } },
	{ id = "tortoise", name = "Abyss Tortoise", mult = 4.2, cost = 7000, c1 = rgb(130, 240, 214), c2 = rgb(16, 90, 130), kind = "glow", height = 18, moves = { "Reef Slam", "Deep Quake", "Geyser March" } },
	{ id = "qilin", name = "Thunder Qilin", mult = 6, cost = 32000, c1 = rgb(255, 246, 150), c2 = rgb(120, 96, 240), kind = "bolt", height = 21, moves = { "Horn Arc", "Sky Stampede", "Heaven's Horn" } },
	{ id = "dragon", name = "Jade Sky Dragon", mult = 9, cost = 140000, c1 = rgb(200, 255, 210), c2 = rgb(30, 176, 110), kind = "leaf", height = 22, moves = { "Cloud Rend", "Jade Cyclone", "Jade Breath" } },
	{ id = "phoenix", name = "Vermilion Phoenix", mult = 13, cost = 500000, c1 = rgb(255, 236, 150), c2 = rgb(250, 60, 50), kind = "flame", height = 22, moves = { "Pyre Wing", "Rebirth Cry", "Falling Sun" } },
	{ id = "serpent", name = "Void Serpent", mult = 18, cost = 1700000, c1 = rgb(206, 140, 255), c2 = rgb(42, 14, 92), kind = "star", height = 22, moves = { "Null Fang", "Hollow Mist", "Singularity" } },
	{ id = "baku", name = "Dream Baku", mult = 4.6, relics = 260, c1 = rgb(255, 190, 226), c2 = rgb(130, 60, 190), kind = "star", height = 19, moves = { "Trunk Sweep", "Lullaby Boom", "Nightmare Stars" } },
	-- drawn at the Spirit Gate: scale x the strongest beast you bonded with Coins
	{ id = "tiger", name = "Ember-Striped Tiger", rarity = "Epic", mult = 1.5, scale = 1.2, gate = true, c1 = rgb(255, 214, 130), c2 = rgb(255, 96, 40), kind = "flame", height = 20, moves = { "Rending Pounce", "King's Roar", "Burning Hunt" } },
	{ id = "starroc", name = "Starlight Roc", rarity = "Legendary", mult = 1.5, scale = 1.45, gate = true, c1 = rgb(255, 246, 200), c2 = rgb(110, 134, 255), kind = "star", height = 22, moves = { "Comet Talon", "Nova Cry", "Falling Sky" } },
	{ id = "prismdrake", name = "Prism Drake", rarity = "Mythical", mult = 1.5, scale = 1.8, gate = true, c1 = rgb(180, 246, 255), c2 = rgb(226, 100, 255), kind = "star", height = 23, moves = { "Facet Claw", "Refraction", "White Light" } },
}
Config.BeastById = {}
for i, a in ipairs(Config.Beasts) do a.index = i Config.BeastById[a.id] = a end

-- Summons and Summoning Scrolls ------------------------------------------------------------------
-- attack: how the giant version fights when you press Z.
Config.Summons = {
	crane = { name = "Paper Crane", rarity = "Common", mult = 1.1, attack = "projectile", fly = true, c1 = rgb(255, 255, 255), c2 = rgb(255, 130, 130) },
	koi = { name = "Ink Koi", rarity = "Uncommon", mult = 1.2, attack = "projectile", fly = true, c1 = rgb(200, 230, 255), c2 = rgb(40, 50, 90) },
	panda = { name = "Bamboo Panda", rarity = "Rare", mult = 1.5, attack = "stomp", c1 = rgb(236, 255, 226), c2 = rgb(90, 180, 80) },
	moss = { name = "Moss Tortoise", rarity = "Epic", mult = 2, attack = "stomp", c1 = rgb(190, 240, 140), c2 = rgb(80, 130, 60) },
	salamander = { name = "Lantern Salamander", rarity = "Legendary", mult = 3.2, attack = "beam", c1 = rgb(255, 226, 120), c2 = rgb(255, 90, 40) },
	bat = { name = "Shadow Bat", rarity = "Common", mult = 1.8, attack = "dash", fly = true, c1 = rgb(196, 150, 255), c2 = rgb(60, 30, 110) },
	monkey = { name = "Thunder Monkey", rarity = "Uncommon", mult = 2.2, attack = "storm", c1 = rgb(255, 240, 130), c2 = rgb(90, 130, 255) },
	kit = { name = "Frost Fox Kit", rarity = "Rare", mult = 2.8, attack = "dash", c1 = rgb(230, 250, 255), c2 = rgb(110, 190, 250) },
	komainu = { name = "Stone Komainu", rarity = "Epic", mult = 3.8, attack = "stomp", c1 = rgb(226, 230, 220), c2 = rgb(120, 130, 140) },
	hawk = { name = "Storm Hawk", rarity = "Legendary", mult = 6.5, attack = "storm", fly = true, c1 = rgb(214, 240, 255), c2 = rgb(60, 120, 240) },
	rabbit = { name = "Moon Rabbit", rarity = "Common", mult = 3.2, attack = "stomp", c1 = rgb(255, 250, 230), c2 = rgb(190, 170, 255) },
	crow = { name = "Tengu Crow", rarity = "Uncommon", mult = 4.2, attack = "dash", fly = true, c1 = rgb(180, 150, 230), c2 = rgb(40, 26, 66) },
	stag = { name = "Sakura Stag", rarity = "Rare", mult = 6, attack = "projectile", c1 = rgb(255, 220, 234), c2 = rgb(250, 120, 170) },
	cub = { name = "Jade Qilin Cub", rarity = "Epic", mult = 9, attack = "beam", c1 = rgb(200, 255, 220), c2 = rgb(50, 190, 130) },
	chick = { name = "Sun Phoenix Chick", rarity = "Legendary", mult = 16, attack = "beam", fly = true, c1 = rgb(255, 246, 170), c2 = rgb(255, 130, 30) },
	moonjelly = { name = "Moon Jelly", rarity = "Common", mult = 8, attack = "projectile", fly = true, c1 = rgb(214, 240, 255), c2 = rgb(90, 150, 255) },
	pearlcrab = { name = "Pearl Crab", rarity = "Uncommon", mult = 10.5, attack = "stomp", c1 = rgb(255, 236, 226), c2 = rgb(255, 130, 120) },
	goldscarab = { name = "Golden Scarab", rarity = "Rare", mult = 15, attack = "dash", c1 = rgb(255, 240, 160), c2 = rgb(226, 160, 30) },
	snowowl = { name = "Snow Owl", rarity = "Epic", mult = 23, attack = "storm", fly = true, c1 = rgb(255, 255, 255), c2 = rgb(130, 200, 255) },
	sporeling = { name = "Glow Sporeling", rarity = "Legendary", mult = 40, attack = "beam", c1 = rgb(206, 255, 230), c2 = rgb(150, 80, 230) },
	lunarmoth = { name = "Lunar Moth", rarity = "Common", mult = 20, attack = "projectile", fly = true, c1 = rgb(230, 255, 236), c2 = rgb(120, 210, 190) },
	prismgecko = { name = "Prism Gecko", rarity = "Uncommon", mult = 27, attack = "dash", c1 = rgb(170, 246, 255), c2 = rgb(226, 100, 255) },
	stareyeling = { name = "Little Star Watcher", rarity = "Rare", mult = 40, attack = "beam", fly = true, c1 = rgb(255, 246, 200), c2 = rgb(110, 134, 255) },
	crystalling = { name = "Crystalling", rarity = "Epic", mult = 62, attack = "stomp", c1 = rgb(236, 214, 255), c2 = rgb(170, 90, 255) },
	pocketvoid = { name = "Pocket Void", rarity = "Legendary", mult = 110, attack = "storm", fly = true, c1 = rgb(230, 190, 255), c2 = rgb(90, 20, 170) },
	-- from the Spirit Gate: scale x SummonRef, so they keep up with you
	gearling = { name = "Gearling", rarity = "Epic", mult = 2, scale = 1.1, gate = true, attack = "beam", c1 = rgb(255, 226, 150), c2 = rgb(226, 130, 50) },
	yetikin = { name = "Yeti Kin", rarity = "Epic", mult = 2, scale = 1.15, gate = true, attack = "stomp", c1 = rgb(240, 250, 255), c2 = rgb(110, 180, 250) },
	phantom = { name = "Lantern Phantom", rarity = "Legendary", mult = 2, scale = 1.7, gate = true, attack = "projectile", fly = true, c1 = rgb(210, 255, 236), c2 = rgb(50, 210, 160) },
	stardancer = { name = "Star Dancer", rarity = "Legendary", mult = 2, scale = 1.8, gate = true, attack = "storm", fly = true, c1 = rgb(255, 246, 210), c2 = rgb(130, 120, 255) },
	drakeling = { name = "Crystal Drakeling", rarity = "Mythical", mult = 2, scale = 3, gate = true, attack = "beam", fly = true, c1 = rgb(200, 250, 255), c2 = rgb(236, 90, 230) },
	daruma = { name = "Lucky Daruma", rarity = "Mythical", mult = 8, attack = "stomp", special = true, c1 = rgb(255, 226, 150), c2 = rgb(226, 40, 50) },
	kodama = { name = "Dawn Kodama", rarity = "Mythical", mult = 5, attack = "storm", special = true, c1 = rgb(240, 255, 226), c2 = rgb(130, 220, 170) },
}
Config.Scrolls = {
	{ id = "bamboo", name = "Bamboo Scroll", cost = 50, c = rgb(120, 224, 110), summons = { { "crane", 45 }, { "koi", 32 }, { "panda", 16 }, { "moss", 6 }, { "salamander", 1 } } },
	{ id = "storm", name = "Storm Scroll", cost = 180, c = rgb(120, 190, 255), summons = { { "bat", 45 }, { "monkey", 32 }, { "kit", 16 }, { "komainu", 6 }, { "hawk", 1 } } },
	{ id = "celestial", name = "Celestial Scroll", cost = 900, c = rgb(255, 206, 110), summons = { { "rabbit", 45 }, { "crow", 32 }, { "stag", 16 }, { "cub", 6 }, { "chick", 1 } } },
	{ id = "abyss", name = "Abyss Scroll", cost = 6000, needBest = 18, c = rgb(60, 220, 210), summons = { { "moonjelly", 45 }, { "pearlcrab", 32 }, { "goldscarab", 16 }, { "snowowl", 6 }, { "sporeling", 1 } } },
	{ id = "void", name = "Void Scroll", cost = 24000, needBest = 30, c = rgb(196, 90, 255), summons = { { "lunarmoth", 45 }, { "prismgecko", 32 }, { "stareyeling", 16 }, { "crystalling", 6 }, { "pocketvoid", 1 } } },
}
-- what a gate summon measures itself by: { islands cleared, multiplier }
Config.SummonRef = { { 0, 2 }, { 6, 4 }, { 12, 9 }, { 20, 23 }, { 32, 62 } }
Config.ScrollById = {}
for _, e in ipairs(Config.Scrolls) do Config.ScrollById[e.id] = e end
Config.SummonSlots = 3
Config.SummonSpace = 40
Config.GildedMult = 2
Config.FuseCount = 3

-- Techniques and Spirit Eyes -----------------------------------------------------------------------
Config.Techniques, Config.TechById, Config.Elements, Config.TechPaths = Tech.List, Tech.ById, Tech.Elements, Tech.Paths
for _, own in ipairs(Own.List) do
	for _, t in ipairs(own.SkillList) do
		Config.TechById[t.id] = t -- not in Config.Techniques: the Dojo, the shop and the quests know nothing of them
	end
end
Config.Eyes, Config.EyeById, Config.EyeRoll = Tech.Eyes, Tech.EyeById, Tech.EyeRoll
Config.Mastery, Config.TechSlots, Config.SlotRebirth = Tech.Mastery, Tech.Slots, Tech.SlotRebirth

-- Training grounds -------------------------------------------------------------------------------
Config.Training = {
	{ id = "dummy", name = "Straw Dummies", mult = 2, rebirths = 0, c = rgb(120, 220, 110) },
	{ id = "bamboo", name = "Bamboo Posts", mult = 2.6, rebirths = 2, c = rgb(255, 210, 90) },
	{ id = "falls", name = "Waterfall Stone", mult = 3.4, rebirths = 5, c = rgb(90, 210, 255) },
	{ id = "brazier", name = "Ember Brazier", mult = 4.5, rebirths = 9, c = rgb(255, 140, 60) },
	{ id = "geode", name = "Spirit Crystal", mult = 6, rebirths = 14, c = rgb(220, 120, 255) },
	{ id = "drum", name = "Storm Drum", mult = 8, rebirths = 20, c = rgb(110, 150, 255) },
	{ id = "skull", name = "Dragon Skull", mult = 11, rebirths = 27, c = rgb(255, 90, 90) },
	{ id = "torii", name = "Astral Torii", mult = 15, rebirths = 35, c = rgb(160, 250, 255) },
}

-- Realms and islands --------------------------------------------------------------------------------
Config.Zones = {
	{ id = "bamboo", fx = "leaf", name = "Bamboo Vale", c = rgb(104, 208, 104), path = rgb(226, 214, 180), first = 1, mobs = { "kappa", "tanuki" }, boss = "onichief" },
	{ id = "ember", fx = "fire", name = "Ember Peaks", c = rgb(255, 128, 66), path = rgb(150, 108, 98), first = 4, mobs = { "lantern", "onigrunt" }, boss = "centipede" },
	{ id = "storm", fx = "bolt", name = "Storm Coast", c = rgb(96, 170, 255), path = rgb(176, 192, 214), first = 7, mobs = { "umbrella", "eel" }, boss = "stormtengu" },
	{ id = "moon", fx = "fox", name = "Moonlit Shrine", c = rgb(196, 140, 255), path = rgb(206, 196, 230), first = 10, mobs = { "wisp", "paperdoll" }, boss = "matriarch" },
	{ id = "celestial", fx = "holy", name = "Celestial Gate", c = rgb(255, 214, 110), path = rgb(255, 246, 226), first = 13, mobs = { "statue", "cloudmonk" }, boss = "sentinel" },
	-- beyond the Gate. hazard: what the land itself throws at you (Trials.Hazards)
	{ id = "frost", fx = "ice", name = "Frostfall Tundra", c = rgb(150, 220, 255), path = rgb(206, 226, 244), first = 16, mobs = { "yeti", "frostowl" }, boss = "mammoth", hazard = "icicles" },
	{ id = "abyss", fx = "wave", name = "Sunken Abyss", c = rgb(60, 220, 210), path = rgb(150, 190, 200), first = 19, mobs = { "crab", "jelly" }, boss = "leviathan", hazard = "geysers" },
	{ id = "dune", fx = "sand", name = "Sunscar Dunes", c = rgb(255, 200, 90), path = rgb(236, 206, 150), first = 22, mobs = { "mummy", "scarab" }, boss = "pharaoh", hazard = "sinkholes" },
	{ id = "fungal", fx = "spore", name = "Glowcap Hollow", c = rgb(130, 255, 200), path = rgb(190, 176, 206), first = 25, mobs = { "myconid", "moth" }, boss = "matron", hazard = "spores" },
	{ id = "iron", fx = "steam", name = "Iron Citadel", c = rgb(255, 150, 70), path = rgb(150, 142, 164), first = 28, mobs = { "automaton", "boiler" }, boss = "furnace", hazard = "vents" },
	{ id = "blood", fx = "blood", name = "Bloodmoon Keep", c = rgb(255, 80, 96), path = rgb(140, 116, 140), first = 31, mobs = { "gargoyle", "knight" }, boss = "count", hazard = "bloodrain" },
	{ id = "prism", fx = "prism", name = "Prism Caverns", c = rgb(236, 140, 255), path = rgb(196, 186, 236), first = 34, mobs = { "golem", "gecko" }, boss = "drake", hazard = "shards" },
	{ id = "grave", fx = "soul", name = "Hollow Graves", c = rgb(120, 255, 190), path = rgb(150, 156, 160), first = 37, mobs = { "boneguard", "specter" }, boss = "boneking", hazard = "hands" },
	{ id = "astral", fx = "star", name = "Starfall Observatory", c = rgb(140, 170, 255), path = rgb(206, 210, 246), first = 40, mobs = { "stareye", "comet" }, boss = "roc", hazard = "starfall" },
	{ id = "void", fx = "void", name = "Void Throne", c = rgb(196, 90, 255), path = rgb(116, 96, 156), first = 43, mobs = { "shade", "maw" }, boss = "voidking", hazard = "rifts" },
}
Config.Enemies = {
	kappa = { name = "Pond Kappa", height = 4.4, speed = 11, radius = 2.2 },
	tanuki = { name = "Tanuki Bandit", height = 4.6, speed = 13, radius = 2.4 },
	lantern = { name = "Lantern Spirit", height = 4.6, speed = 12, radius = 2.2, fly = 1.4 },
	onigrunt = { name = "Oni Grunt", height = 5.8, speed = 11, radius = 2.4 },
	umbrella = { name = "Umbrella Yokai", height = 5.4, speed = 14, radius = 2.2 },
	eel = { name = "Spark Eel", height = 4.8, speed = 13, radius = 2.4 },
	wisp = { name = "Fox Wisp", height = 4.6, speed = 14, radius = 2.2, fly = 1.4 },
	paperdoll = { name = "Paper Doll", height = 5.2, speed = 13, radius = 2.2, fly = 0.8 },
	statue = { name = "Shrine Lion", height = 5.8, speed = 12, radius = 2.6 },
	cloudmonk = { name = "Cloud Monk", height = 5.4, speed = 14, radius = 2.2, fly = 1.2 },
	yeti = { name = "Snowhide Yeti", height = 6.4, speed = 12, radius = 2.8 },
	frostowl = { name = "Rime Owl", height = 5, speed = 15, radius = 2.3, fly = 2.2 },
	crab = { name = "Pincer Crab", height = 5, speed = 14, radius = 3 },
	jelly = { name = "Glow Jelly", height = 5.4, speed = 12, radius = 2.3, fly = 2 },
	mummy = { name = "Sand Mummy", height = 5.6, speed = 12, radius = 2.3 },
	scarab = { name = "Gilded Scarab", height = 4.8, speed = 16, radius = 2.6 },
	myconid = { name = "Cap Brute", height = 5.8, speed = 12, radius = 2.6 },
	moth = { name = "Lantern Moth", height = 5.2, speed = 15, radius = 2.4, fly = 2 },
	automaton = { name = "Brass Automaton", height = 6.2, speed = 12, radius = 2.7 },
	boiler = { name = "Angry Boiler", height = 5, speed = 13, radius = 2.5, fly = 1.4 },
	gargoyle = { name = "Night Gargoyle", height = 6, speed = 16, radius = 2.6 },
	knight = { name = "Dread Knight", height = 6.2, speed = 13, radius = 2.5 },
	golem = { name = "Crystal Golem", height = 6.6, speed = 12, radius = 2.9 },
	gecko = { name = "Prism Gecko", height = 5, speed = 17, radius = 2.4 },
	boneguard = { name = "Bone Guard", height = 5.8, speed = 14, radius = 2.4 },
	specter = { name = "Lantern Specter", height = 5.8, speed = 14, radius = 2.3, fly = 1.2 },
	stareye = { name = "Star Watcher", height = 5.2, speed = 14, radius = 2.4, fly = 2 },
	comet = { name = "Comet Dancer", height = 5.8, speed = 17, radius = 2.3, fly = 0.8 },
	shade = { name = "Void Shade", height = 6.2, speed = 18, radius = 2.4, fly = 0.6 },
	maw = { name = "Hungry Maw", height = 5.4, speed = 15, radius = 2.6, fly = 1.6 },
	mammoth = { name = "Old Winterback", height = 18, speed = 12, radius = 7.5, boss = true },
	leviathan = { name = "Leviathan of the Trench", height = 18, speed = 13, radius = 7, boss = true },
	pharaoh = { name = "Sun-Eater Pharaoh", height = 17, speed = 13, radius = 6, boss = true },
	matron = { name = "Mother Glowcap", height = 17, speed = 12, radius = 7, boss = true },
	furnace = { name = "Furnace Marshal", height = 19, speed = 13, radius = 7, boss = true },
	count = { name = "Count Vesper", height = 17, speed = 15, radius = 6, boss = true, fly = 1 },
	drake = { name = "Prism Drake", height = 18, speed = 14, radius = 7, boss = true },
	boneking = { name = "King of Hollow Graves", height = 18, speed = 14, radius = 6.5, boss = true },
	roc = { name = "Constellation Roc", height = 19, speed = 15, radius = 7, boss = true, fly = 1 },
	voidking = { name = "The Void King", height = 21, speed = 15, radius = 7, boss = true },
	onichief = { name = "Oni Chief Gorobei", height = 16, speed = 10, radius = 6, boss = true },
	centipede = { name = "Cinder Centipede", height = 15, speed = 12, radius = 7, boss = true },
	stormtengu = { name = "Thunder Tengu", height = 17, speed = 12, radius = 6, boss = true, fly = 1 },
	matriarch = { name = "Kitsune Matriarch", height = 17, speed = 12, radius = 6.5, boss = true },
	sentinel = { name = "Gate Sentinel", height = 18, speed = 13, radius = 6, boss = true },
	dummy = { name = "Training Dummy", height = 6, speed = 0, radius = 2.2 },
	hydra = { name = "Eight-Coil Serpent", height = 34, speed = 12, radius = 11, boss = true, titan = true, c = rgb(110, 220, 170) },
	mountain = { name = "Mountain Oni", height = 32, speed = 14, radius = 12, boss = true, titan = true, c = rgb(255, 110, 70) },
}
Config.Stages = {}
do
	-- laid out with tools/pace.py: the last island is a matter of weeks, not of an evening
	local rec = {
		25, 900, 12e3, 120e3, 900e3, 8e6, 60e6, 400e6, 3e9, 13e9, 40e9, 140e9, 400e9, 1e12, 3e12,
		6e12, 14e12, 32e12, 60e12, 120e12, 250e12, 500e12, 1e15, 2.2e15, 4e15, 8e15, 16e15, 30e15, 60e15, 120e15,
		200e15, 380e15, 700e15, 1.2e18, 2.2e18, 4e18, 7e18, 12e18, 22e18, 38e18, 65e18, 110e18, 190e18, 320e18, 600e18,
	}
	-- what an island pays. It climbs gently: Coins are read in hundreds and thousands from the first island to the last, and
	-- what was saved up is never worthless a day later. The dear things are dear in islands, not in zeroes.
	local coins = { 50, 60, 75, 95, 120, 150, 185, 225, 275, 330, 400, 480, 570, 680, 800 }
	for i = 16, #rec do
		local x = coins[15] * 1.13 ^ (i - 15)
		local unit = 10 ^ (math.floor(math.log10(x)) - 1)
		coins[i] = math.floor(x / unit + 0.5) * unit
	end
	for i = 1, #rec do
		local z = math.ceil(i / 3)
		local zone = Config.Zones[z]
		local boss = i % 3 == 0
		Config.Stages[i] = {
			index = i, zone = z, rec = rec[i], coins = coins[i], boss = boss and zone.boss or nil,
			mobs = zone.mobs, waves = {},
		}
		-- foes come in waves; boss islands send a vanguard first
		local st = Config.Stages[i]
		for w = 1, boss and (z >= 3 and 2 or 1) or (i == 1 and 2 or z >= 11 and 4 or 3) do
			st.waves[w] = { n = math.min(12 + z // 5, 3 + math.floor(i * 0.45) + w), elite = w >= 3 and i >= 4 or nil }
		end
		if boss then
			table.insert(st.waves, { n = 0, boss = zone.boss })
		end
	end
end
-- hpFactor / bossHp: health as a multiple of the island's advised Chi. hit / bossHit: damage of a blow at that Chi.
-- chi, coins: what a fall pays (seconds of Chi; share of the island's claim).
Config.Combatants = {
	hpFactor = 10, bossHp = 320, hit = 13, bossHit = 24, hitPerStage = 0.055, maxHealth = 100,
	chi = { mob = 1.5, elite = 8, boss = 30 }, coins = { mob = 0.02, elite = 0.15, boss = 0.5 },
	-- a tough foe pays by its health: heft = its health beside a plain foe's; Chi, ores and loot x heft ^ pow, never more than most.
	-- Coins get only a part of that (coins), so that prices keep their meaning
	heft = { pow = 0.35, most = 2, coins = 0.3 },
	-- a wave that is over: a share of the island's Coins (more with every wave) and ores; every road-th island a traveller's chest
	wave = { coins = 0.03, more = 0.02, chi = 6 }, flask = 0.08, -- a lord may carry a potion
}
-- THE BALANCE OF THE FOES, realm by realm, set with players of the simulator (tools/sim: bot).
-- need: the part of an island's Chi number at which it is a fair fight. This is what the signs advise, and the stronger you are
--   beside it, the lighter the blows (and the other way round)
-- hp: health of its foes, lord: health of its lord; hit, lordHit: how hard they strike
Config.Foes = {
	{ need = 1, hp = 0.95, lord = 1.3, hit = 0.7, lordHit = 0.75 },
	{ need = 0.35, hp = 0.9, lord = 0.85, hit = 0.8, lordHit = 0.8 },
	{ need = 0.16, hp = 1, lord = 0.9, hit = 1.2, lordHit = 1.6 },
	{ need = 0.09, hp = 1.1, lord = 1, hit = 2.2, lordHit = 3.3 },
	{ need = 0.07, hp = 1.2, lord = 1.2, hit = 2.4, lordHit = 3.2 },
	{ need = 0.06, hp = 1.7, lord = 1.6, hit = 3.3, lordHit = 4.2 },
	{ need = 0.06, hp = 2.4, lord = 2.1, hit = 3.6, lordHit = 5.2 },
	{ need = 0.055, hp = 2.8, lord = 2.4, hit = 3.5, lordHit = 5 },
	{ need = 0.05, hp = 3, lord = 3.2, hit = 3.6, lordHit = 5.6 },
	{ need = 0.05, hp = 4, lord = 3.2, hit = 3.6, lordHit = 5.2 },
	{ need = 0.05, hp = 5, lord = 3.4, hit = 3.4, lordHit = 4.8 },
	{ need = 0.05, hp = 5, lord = 3, hit = 3.6, lordHit = 4.8 },
	{ need = 0.05, hp = 5.5, lord = 3.2, hit = 3.6, lordHit = 5.6 },
	{ need = 0.045, hp = 6, lord = 3.4, hit = 3.6, lordHit = 5.6 },
	{ need = 0.045, hp = 6, lord = 3.5, hit = 3.6, lordHit = 5.6 },
}
-- the same, for every realm of the World Tiers after the first
Config.FoesBeyond = { need = 0.05, hp = 1, lord = 1, hit = 4, lordHit = 4 }
-- What sets one kind of foe apart from the next: { health, blow }. A golem stands long, a wisp is gone in a puff.
Config.Bodies = {
	kappa = { 1, 0.9 }, tanuki = { 0.9, 0.9 }, lantern = { 0.75, 0.85 }, onigrunt = { 1.4, 0.9 }, umbrella = { 0.85, 1 }, eel = { 1.1, 0.95 },
	wisp = { 0.7, 0.9 }, paperdoll = { 0.75, 1.05 }, statue = { 1.6, 1 }, cloudmonk = { 0.85, 1 }, yeti = { 1.5, 1.1 }, frostowl = { 0.75, 0.95 },
	crab = { 1.55, 1 }, jelly = { 0.8, 0.95 }, mummy = { 1.15, 1 }, scarab = { 0.8, 1.05 }, myconid = { 1.5, 1 }, moth = { 0.7, 1 },
	automaton = { 1.6, 1.05 }, boiler = { 1.1, 1 }, gargoyle = { 1.1, 1.1 }, knight = { 1.5, 1.15 }, golem = { 1.75, 1.1 }, gecko = { 0.8, 1 },
	boneguard = { 1.1, 1 }, specter = { 0.85, 1.05 }, stareye = { 0.9, 1 }, comet = { 0.85, 1.1 }, shade = { 0.95, 1.15 }, maw = { 1.5, 1.1 },
}
Config.DeathShare = 0.25 -- part of the best cleared island paid if you fall

-- World bosses ---------------------------------------------------------------------------------------
Config.Titan = {
	interval = 300, join = 30, fight = 240, after = 20, votes = { "hydra", "mountain" },
	hpPerChi = 600, minHp = 9000, hit = 0.2, winRelics = 45, damageRelics = 45,
	drops = {
		{ id = "title", name = "Colossus Slayer title", chance = 0.06, c = rgb(255, 190, 70) },
		{ id = "eye", name = "Spirit Eye", chance = 0.04, c = rgb(214, 110, 255) },
		{ id = "beast", name = "Dream Baku bond", chance = 0.03, c = rgb(255, 170, 220) },
		{ id = "summon", name = "Lucky Daruma", chance = 0.01, c = rgb(255, 110, 110) },
	},
}
Config.RelicShop = {
	{ id = "p_power", name = "x2 Chi", desc = "Double Chi for 10 minutes", cost = 200, kind = "potion", key = "chi", seconds = 600, icon = "PotionPower" },
	{ id = "p_coins", name = "x2 Coins", desc = "Double Coins for 10 minutes", cost = 200, kind = "potion", key = "coins", seconds = 600, icon = "PotionCoins" },
	{ id = "b_baku", name = "Dream Baku", desc = "Spirit Beast: x4.6 Chi", cost = 260, kind = "beast", key = "baku", icon = "Beasts" },
	{ id = "g_asura", name = "Six-Armed Asura", desc = "Epic guardian: x75 Chi", cost = 1500, kind = "guardian", key = "asura", needBest = 21, souls = 120 },
	{ id = "su_daruma", name = "Lucky Daruma", desc = "Mythical summon: x8 Chi", cost = 1500, kind = "summon", needBest = 6, key = "daruma" },
	{ id = "g_kirin", name = "Void Kirin Knight", desc = "Mythical guardian: x430 Chi", cost = 6000, kind = "guardian", key = "kirin", needBest = 33, souls = 600 },
}

-- Meta -----------------------------------------------------------------------------------------------
Config.Surges = {
	{ name = "Small Surge", seconds = 30, cooldown = 240, first = 0 },
	{ name = "Big Surge", seconds = 120, cooldown = 1500, first = 600 },
	{ name = "Mega Surge", seconds = 600, cooldown = 10800, first = 2400 },
}
Config.AutoSwingAfter = 120
-- daily: five of them a day (Config.Today), the two with `always` on every day. All of them can be done by somebody who began today
Config.Quests = {
	daily = {
		{ id = "kills", always = true, text = "Defeat %d enemies", goal = 60, scale = 2, pearls = 15, icon = "M1" },
		{ id = "playtime", always = true, text = "Play for %d minutes", goal = 20, unit = 60, scale = 2, pearls = 10, icon = "Gifts" },
		{ id = "stages", text = "Clear %d islands", goal = 15, scale = 4, pearls = 15, icon = "Realms" },
		{ id = "hatch", text = "Open %d scrolls", goal = 8, scale = 2, pearls = 10, icon = "Summons" },
		{ id = "techs", text = "Use %d techniques", goal = 60, scale = 3, pearls = 10, icon = "Techniques" },
		{ id = "swings", text = "Strike %d times", goal = 500, scale = 2, pearls = 10, icon = "Chi" },
		{ id = "waves", text = "Finish %d waves", goal = 30, scale = 3, pearls = 10, icon = "Realms" },
		{ id = "bosses", text = "Defeat %d lords", goal = 4, scale = 4, pearls = 15, icon = "M1" },
		{ id = "titan", text = "Defeat a world boss", goal = 1, relics = 20, pearls = 15, icon = "Relic" },
	},
	weekly = {
		{ id = "titan", text = "Defeat %d world bosses", goal = 5, relics = 150, pearls = 60, icon = "Relic" },
		{ id = "kills", text = "Defeat %d enemies", goal = 700, scale = 12, pearls = 60, icon = "M1" },
		{ id = "duels", text = "Win %d duels", goal = 5, relics = 120, pearls = 60, icon = "M1" },
		{ id = "playtime", text = "Play for %d minutes", goal = 180, unit = 60, relics = 100, pearls = 60, icon = "Gifts" },
	},
}
function Config.Today(day)
	local list, turns = {}, {}
	for _, q in ipairs(Config.Quests.daily) do
		table.insert(q.always and list or turns, q)
	end
	for i = 0, 2 do
		table.insert(list, turns[(day * 3 + i) % #turns + 1])
	end
	return list
end
-- Every daily quest claimed fills a fifth of the bar and opens its next chest.
Config.Activity = { { pearls = 10 }, { pearls = 15 }, { pearls = 25 }, { pearls = 30, ores = 5 }, { pearls = 40, seals = 1, flasks = 1 } }
function Config.Active(day, claimed)
	local n = 0
	for _, q in ipairs(Config.Today(day)) do
		n += claimed[q.id] and 1 or 0
	end
	return n
end
-- on top, once every quest of the week is claimed; and what the road holds every so many islands
Config.QuestChest = {
	weekly = { name = "Chest of the Week", text = "Claim all four", pearls = 150, seals = 3, flasks = 3, ores = 15 },
}
Config.Road = { every = 10, flasks = 1, ores = 8, pearls = 15, perDay = 4 } -- perDay: how many chests a day hold Pearls as well
Config.Codes = {
	GUARDIAN = { coins = 300, text = "+300 Coins" },
	PLUSONE = { potion = "chi", seconds = 300, text = "x2 Chi for 5 minutes" },
	HANDSEAL = { coins = 400, text = "+400 Coins" },
	BOSSTIME = { relics = 120, text = "+120 Relics" },
}
for code, def in pairs(require(Shared:WaitForChild("Updates")).Codes) do
	Config.Codes[code] = def
end
Config.Daily = {
	{ coins = 100, scale = 1, pearls = 20 },
	{ flask = "chi", count = 2, pearls = 20 },
	{ scroll = "bamboo", count = 3, pearls = 30 },
	{ coins = 250, scale = 3, pearls = 30, ores = 8 },
	{ scroll = "storm", count = 3, pearls = 40 },
	{ relics = 120, pearls = 60, flasks = 2 },
	{ summon = "kodama", pearls = 100, seals = 2 },
}
-- Whoever has signed in on so many days (in a row or not) chooses one of these guardians, once in a life.
Config.Newcomer = { days = 7, guardians = { "reaper", "fan", "prism" } }
Config.RankPearls = { every = 5, pearls = 50 }
Config.Gifts = {
	{ name = "Every 5 Min", seconds = 300, c = rgb(90, 180, 255), rolls = {
		{ w = 52, coins = 30, scale = 0.5 }, { w = 25, scroll = "bamboo", count = 1 }, { w = 8, potion = "chi", seconds = 60 }, { w = 10, coins = 80, scale = 1.5 }, { w = 5, scroll = "storm", count = 1 } } },
	{ name = "Every 15 Min", seconds = 900, c = rgb(180, 110, 255), rolls = {
		{ w = 45, coins = 100, scale = 2 }, { w = 20, scroll = "bamboo", count = 3 }, { w = 10, potion = "coins", seconds = 180 }, { w = 15, relics = 20 }, { w = 10, scroll = "storm", count = 2 } } },
	{ name = "Every 60 Min", seconds = 3600, c = rgb(255, 190, 60), rolls = {
		{ w = 47, coins = 500, scale = 6 }, { w = 25, scroll = "storm", count = 3 }, { w = 13, potion = "chi", seconds = 600 }, { w = 12, relics = 75 }, { w = 3, scroll = "celestial", count = 1 } } },
}
Config.Offline = { minSeconds = 1200, maxSeconds = 43200, efficiency = 0.5, longSeconds = 86400 }
-- The Spirit Gate. awaken, star: what an awakening step and an extra copy add to a drawn spirit; full: what a copy is worth
-- once every star is lit; island, lord: Moon Pearls for the first time an island or a realm lord falls; coins: a Seal for Coins (price = hours x the last island's
-- claim, dearer with each one of the day); rest: Moon Pearls for quiet training in the garden.
Config.Gate = {
	awaken = 0.03, star = 0.1, maxStars = 10, full = { souls = 15, relics = 200 }, lord = 130, island = 20,
	coins = { price = 90, growth = 1.7, perDay = 1 }, rest = { seconds = 1800, perDay = 8, pearls = 12 },
}

-- Titles: need = { stat, amount }
Config.Titles = {
	{ id = "recruit", name = "Novice", desc = "Enter the village", need = { "level", 1 }, c = rgb(220, 230, 240) },
	{ id = "adept", name = "Chi Adept", desc = "Reach level 50", need = { "level", 50 }, c = rgb(120, 220, 110) },
	{ id = "duelist", name = "Yokai Hunter", desc = "Defeat 250 enemies", need = { "kills", 250 }, c = rgb(90, 190, 255) },
	{ id = "bamboo", name = "Vale Protector", desc = "Clear the Bamboo Vale", need = { "stage", 3 }, c = rgb(104, 208, 104) },
	{ id = "reborn", name = "Reborn", desc = "Rebirth 5 times", need = { "rebirths", 5 }, c = rgb(200, 130, 255) },
	{ id = "challenger", name = "Duel Challenger", desc = "Win 10 duels", need = { "duels", 10 }, c = rgb(255, 150, 120) },
	{ id = "ember", name = "Peak Walker", desc = "Clear the Ember Peaks", need = { "stage", 6 }, c = rgb(255, 128, 66) },
	{ id = "vip", name = "VIP", desc = "A friend of the village (Store)", need = { "vip", 1 }, c = rgb(255, 180, 90) },
	{ id = "collector", name = "Spirit Keeper", desc = "Own 7 guardians", need = { "guardians", 7 }, c = rgb(255, 220, 90) },
	{ id = "scholar", name = "Seal Scholar", desc = "Learn 12 techniques", need = { "techs", 12 }, c = rgb(150, 255, 220) },
	{ id = "storm", name = "Storm Rider", desc = "Clear the Storm Coast", need = { "stage", 9 }, c = rgb(96, 170, 255) },
	{ id = "hunter", name = "Colossus Hunter", desc = "Defeat 10 world bosses", need = { "titan", 10 }, c = rgb(90, 240, 180) },
	{ id = "moon", name = "Moon Warden", desc = "Clear the Moonlit Shrine", need = { "stage", 12 }, c = rgb(196, 140, 255) },
	{ id = "echo", name = "Echo Breaker", desc = "Beat every guardian's Echo", need = { "echo", 20 }, c = rgb(150, 200, 255) },
	{ id = "eternal", name = "Eternal", desc = "Rebirth 25 times", need = { "rebirths", 25 }, c = rgb(255, 120, 160) },
	{ id = "soulbound", name = "Soulbound", desc = "Reach Bond 20 with a guardian", need = { "bond", 20 }, c = rgb(255, 150, 200) },
	{ id = "veteran", name = "Veteran", desc = "Reach Rank 30", need = { "rank", 30 }, c = rgb(120, 220, 255) },
	{ id = "slayer", name = "Colossus Slayer", desc = "World boss drop (6%)", need = { "drop", 1 }, c = rgb(255, 190, 70) },
	{ id = "ascended", name = "Ascended One", desc = "Clear the Celestial Gate", need = { "stage", 15 }, c = rgb(160, 250, 255) },
	{ id = "frost", name = "Winter's Bane", desc = "Clear the Frostfall Tundra", need = { "stage", 18 }, c = rgb(150, 220, 255) },
	{ id = "summoner", name = "Gate Keeper", desc = "Summon 100 times at the Spirit Gate", need = { "pulls", 100 }, c = rgb(255, 170, 240) },
	{ id = "abyss", name = "Tide Breaker", desc = "Clear the Sunken Abyss", need = { "stage", 21 }, c = rgb(60, 220, 210) },
	{ id = "dune", name = "Sun Thief", desc = "Clear the Sunscar Dunes", need = { "stage", 24 }, c = rgb(255, 200, 90) },
	{ id = "fungal", name = "Spore Walker", desc = "Clear the Glowcap Hollow", need = { "stage", 27 }, c = rgb(130, 255, 200) },
	{ id = "seasoned", name = "Season Champion", desc = "Reach step 50 of a season", need = { "seasons", 1 }, c = rgb(190, 150, 255) },
	{ id = "sage", name = "Living Legend", desc = "Reach Rank 80", need = { "rank", 80 }, c = rgb(255, 170, 90) },
	{ id = "iron", name = "Citadel Breaker", desc = "Clear the Iron Citadel", need = { "stage", 30 }, c = rgb(255, 150, 70) },
	{ id = "blood", name = "Dawnbringer", desc = "Clear Bloodmoon Keep", need = { "stage", 33 }, c = rgb(255, 80, 96) },
	{ id = "prism", name = "Light Splitter", desc = "Clear the Prism Caverns", need = { "stage", 36 }, c = rgb(236, 140, 255) },
	{ id = "grave", name = "Gravewarden", desc = "Clear the Hollow Graves", need = { "stage", 39 }, c = rgb(120, 255, 190) },
	{ id = "astral", name = "Star Reader", desc = "Clear the Starfall Observatory", need = { "stage", 42 }, c = rgb(140, 170, 255) },
	{ id = "void", name = "VOIDSLAYER", desc = "Clear the Void Throne", need = { "stage", 45 }, c = rgb(210, 110, 255) },
	{ id = "world3", name = "World Walker", desc = "Open World Tier 3", need = { "world", 3 }, c = rgb(120, 255, 190) },
	{ id = "world5", name = "World Breaker", desc = "Open World Tier 5", need = { "world", 5 }, c = rgb(255, 110, 90) },
	{ id = "world10", name = "Beyond Heaven", desc = "Open World Tier 10", need = { "world", 10 }, c = rgb(255, 250, 210) },
}
-- The rank ("caste") of every title: plain ones look plain, from Epic on light runs over the letters (Client.Shine).
Config.TitleRanks = {
	Common = { "recruit", "adept", "duelist", "bamboo" },
	Uncommon = { "reborn", "challenger", "ember", "storm", "moon" },
	Rare = { "vip", "collector", "scholar", "hunter", "echo", "frost", "abyss", "dune", "veteran" },
	Epic = { "eternal", "soulbound", "ascended", "summoner", "fungal", "seasoned", "iron", "blood", "world3" },
	Legendary = { "slayer", "sage", "prism", "grave", "astral", "world5" },
	Mythical = { "void", "world10" },
}
-- Titles that are given or won, never counted (honor). given: only an admin can hand it over; the others are won in the quest of a
-- month. They stand first in the list, so that "Automatic" goes on showing what somebody has achieved.
local honors = {
	{ id = "beta", name = "Beta Tester", desc = "Was here before everyone else", given = true, rank = "Divine", c = rgb(150, 236, 255) },
	{ id = "champion", name = "Event Champion", desc = "Won an event of the village", given = true, rank = "Mythical", c = rgb(255, 130, 110) },
	{ id = "herald", name = "Herald", desc = "Tells the world about this village", given = true, rank = "Legendary", c = rgb(255, 206, 90) },
}
for _, m in ipairs(Month.List) do
	table.insert(honors, { id = m.id, name = m.title, desc = "Won in the quest \"" .. m.name .. "\"", rank = "Legendary", c = m.c })
end
for i, t in ipairs(honors) do
	t.honor = true
	table.insert(Config.Titles, i, t)
end
Config.TitleById = {}
for i, t in ipairs(Config.Titles) do t.index = i Config.TitleById[t.id] = t end
for rank, ids in pairs(Config.TitleRanks) do
	for _, id in ipairs(ids) do
		Config.TitleById[id].rank = rank
	end
end

-- World layout shared by the map builder, the server and the client --------------------------------------
-- Playing together: most in a party; what each friend on the island adds to Chi and Coins; how much tougher foes get
-- for each of them; the part of the damage that makes an island count for you; seconds without a blow until you only watch;
-- lifting a friend: seconds beside them, how near, health they get up with, how long they can wait for you;
-- invitations: seconds one stays open, until you may ask the same player again, and after a no; seconds a call to an island stays up
-- Friends: Chi for each Roblox friend on the same server (at most so many), Seals for both when a newcomer you invited clears
-- that island, how many newcomers count, and how fresh (seconds played) a save must be to count as new
Config.Friends = { bonus = 0.1, most = 4, seals = 5, island = 1, invites = 10, fresh = 120 }
Config.Party = { most = 3, bonus = 0.1, hp = 0.75, least = 0.1, active = 15, lift = 2.5, reach = 9, health = 0.45, wait = 25, ask = 30, cool = 8, no = 60, call = 14 }
Config.Map = { islandRadius = 60, stageStep = 168, stageRise = 4, hubRadius = 250, stageStart = 348, titanCenter = Vector3.new(1400, 40, 0), titanRadius = 130 }
function Config.StageCenter(i)
	local x = math.sin(i * 0.75) * 70
	return Vector3.new(x, i * Config.Map.stageRise, -Config.Map.stageStart - (i - 1) * Config.Map.stageStep)
end

-- Flat direction from island i towards the next one.
function Config.StageDir(i)
	if i < 1 then
		local c = Config.StageCenter(1)
		return Vector3.new(c.X, 0, c.Z).Unit
	end
	local a, b = Config.StageCenter(i), Config.StageCenter(i + 1)
	local d = b - a
	return Vector3.new(d.X, 0, d.Z).Unit
end
-- Where you step on when you arrive, and the gold claim pad beside the exit gate.
function Config.StageEntry(i)
	local d = Config.StageDir(i - 1)
	return Config.StageCenter(i) - d * (Config.Map.islandRadius - 14)
end
function Config.StagePad(i)
	local d = Config.StageDir(i)
	local right = Vector3.new(-d.Z, 0, d.X)
	return Config.StageCenter(i) + d * (Config.Map.islandRadius - 20) + right * 22
end
-- Duels: one against one -----------------------------------------------------------------------------------
-- Everybody fights with the same health and Chi, level and Iron Body do not count: a hit is worth its factor
-- (a plain strike 1, a technique 3 to 9, an ultimate 14 to 20) x perPower. burst: the most anyone can lose within
-- burstTime, so nothing ends a round in one blow.
Config.Duel = {
	hp = 1000, perPower = 12, burst = 300, burstTime = 1.5, ultMost = 700, wins = 2, rounds = 5, time = 75, count = 3, rest = 3, result = 16,
	askTime = 20, askEvery = 3, startSpirit = 35,
	arenas = { Vector3.new(-1400, 40, -480), Vector3.new(-1400, 40, 0), Vector3.new(-1400, 40, 480) },
	radius = 56, apart = 22, edge = 96, stand = 67,
	win = 25, lose = 12, paidPerDay = 10, samePair = 3,
	reward = { win = { scale = 3 }, relics = 12, lose = { scale = 0.8 } },
	ranks = {
		{ name = "Paper Blade", from = 0, c = rgb(214, 220, 236) }, { name = "Bronze Blade", from = 100, c = rgb(224, 150, 96) },
		{ name = "Silver Blade", from = 250, c = rgb(196, 214, 236) }, { name = "Gold Blade", from = 450, c = rgb(255, 206, 80) },
		{ name = "Jade Blade", from = 700, c = rgb(110, 236, 170) }, { name = "Star Blade", from = 1000, c = rgb(140, 200, 255) },
		{ name = "Legend Blade", from = 1400, c = rgb(255, 130, 190) },
	},
	echoes = {}, -- one spirit echo of every guardian; beat one to meet the next
}
do
	-- the path and its rivals first; the spirits of the Gate wait at the end of the ladder
	local n = 14
	for i, g in ipairs(Config.Guardians) do
		if g.own then
			break -- nobody meets the echo of the owner's own
		end
		local k = (i - 1) / (n - 1)
		local late = math.max(0, k - 1)
		Config.Duel.echoes[i] = {
			index = i, guardian = g.id, name = "Echo of " .. g.name, stage = i <= 5 and 3 or i <= 10 and 4 or 5,
			power = 0.55 + 0.65 * k, think = math.max(0.18, 0.8 - 0.5 * k), dodge = math.min(0.72, 0.08 + 0.52 * k), speed = 17 + 5 * math.min(k, 1) + 3 * late, chain = i <= 3 and 2 or i <= 8 and 3 or 5,
			burst = i >= 2, shield = i >= 4, ult = i >= 3, relics = 15 + 5 * i,
		}
	end
end
function Config.DuelRank(points)
	local best, nextUp = Config.Duel.ranks[1], nil
	for _, r in ipairs(Config.Duel.ranks) do
		if points >= r.from then
			best = r
		elseif not nextUp then
			nextUp = r
		end
	end
	return best, nextUp
end

Config.HubSpawn = CFrame.lookAt(Vector3.new(0, 4, 72), Vector3.new(0, 4, 0))

-- Extra admins by UserId. The place owner (and anyone in Studio) is always an admin.
Config.Admins = {}

return Config
