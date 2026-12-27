-- ReplicatedStorage.Shared.Trials (ModuleScript)
-- What makes a fight a fight: roles, elites, Style, Break, perfect timing and the long road
-- of goals. Read through Config.
local rgb = Color3.fromRGB
local T = {}

-- How ordinary foes fight. claw: a plain blow; bolt: marks your ground from afar; slam: heavy marked blow; rush: a marked dash;
-- volley: three marked strips at once; pounce: jumps onto the spot you stand on.
T.Roles = { kappa = "claw", tanuki = "rush", lantern = "bolt", onigrunt = "slam", umbrella = "rush", eel = "bolt", wisp = "bolt", paperdoll = "rush", statue = "slam", cloudmonk = "bolt",
	yeti = "pounce", frostowl = "rush", crab = "slam", jelly = "bolt", mummy = "claw", scarab = "rush", myconid = "slam", moth = "bolt", automaton = "slam", boiler = "volley",
	gargoyle = "pounce", knight = "claw", golem = "slam", gecko = "pounce", boneguard = "claw", specter = "volley", stareye = "volley", comet = "rush", shade = "rush", maw = "pounce" }
-- What the realms beyond the Gate do to whoever fights there: every so often the ground is marked where you stand.
--   every: seconds between two of them, n: marks at a time, r: their size, t: warning, hit: against a plain blow, look: comes from the sky
T.Hazards = {
	icicles = { name = "Falling icicles", every = 6.5, n = 3, r = 5.5, t = 1.3, hit = 1.1, look = "drop" },
	geysers = { name = "Sea geysers", every = 6, n = 4, r = 5.5, t = 1.3, hit = 1.1 },
	sinkholes = { name = "Sinkholes", every = 7, n = 2, r = 9, t = 1.6, hit = 1.2 },
	spores = { name = "Spore clouds", every = 5.5, n = 5, r = 5, t = 1.4, hit = 1 },
	vents = { name = "Steam vents", every = 6, n = 1, line = 60, w = 4.5, t = 1.3, hit = 1.2 },
	bloodrain = { name = "Red rain", every = 5.5, n = 5, r = 5, t = 1.2, hit = 1.1, look = "drop" },
	shards = { name = "Crystal shards", every = 6, n = 2, line = 70, w = 3.6, t = 1.25, hit = 1.2 },
	hands = { name = "Grasping hands", every = 5, n = 5, r = 5.2, t = 1.2, hit = 1.1 },
	starfall = { name = "Falling stars", every = 6, n = 4, r = 6.5, t = 1.25, hit = 1.2, look = "meteor" },
	rifts = { name = "Void rifts", every = 5, n = 3, r = 7, t = 1.15, hit = 1.3 },
}

-- Elites: one trait each. hp / hit / speed multiply.
T.Affixes = {
	giant = { name = "Colossal", text = "Huge and heavy", c = rgb(255, 176, 90), hp = 7, hit = 1.5, speed = 0.85, size = 1.7, weight = 20 },
	swift = { name = "Swift", text = "Never stands still", c = rgb(120, 236, 255), hp = 3.6, hit = 1, speed = 1.8, cool = 0.5, size = 1.25, weight = 20 },
	volatile = { name = "Volatile", text = "Bursts when it falls", c = rgb(255, 96, 60), hp = 4, hit = 1.1, speed = 1.1, size = 1.35, weight = 18 },
	vampire = { name = "Bloodthirsty", text = "Heals with every blow", c = rgb(255, 70, 110), hp = 4.5, hit = 1.2, speed = 1.15, size = 1.35, weight = 16 },
	warded = { name = "Warded", text = "Break its guard to hurt it", c = rgb(150, 170, 255), hp = 2.6, hit = 1.1, speed = 1, size = 1.35, ward = 0.75, weight = 16 },
	storm = { name = "Stormcaller", text = "Lightning follows you", c = rgb(210, 150, 255), hp = 4, hit = 1, speed = 0.9, size = 1.35, weight = 16 },
	-- only beyond the Gate
	splitter = { name = "Splitting", text = "Falls apart into two", c = rgb(120, 255, 150), hp = 3.8, hit = 1.1, speed = 1.05, size = 1.45, weight = 16, from = 16 },
	phantom = { name = "Phantom", text = "Never where you look", c = rgb(190, 210, 255), hp = 3.4, hit = 1.25, speed = 1.1, size = 1.3, weight = 16, from = 16 },
	berserk = { name = "Berserk", text = "The weaker, the faster", c = rgb(255, 120, 40), hp = 4.6, hit = 1.35, speed = 1, size = 1.4, weight = 16, from = 22 },
}
T.AffixOrder = { "giant", "swift", "volatile", "vampire", "warded", "storm", "splitter", "phantom", "berserk" }
T.Elite = { chance = 0.1, brk = 45, souls = 0.35, drop = 0.4 }
-- The treasure spirit runs from you and is gone after a while.
T.Lucky = { chance = 0.045, hp = 5, speed = 1.7, seconds = 13, coins = 1.1, relics = 4, c = rgb(255, 214, 84) }

-- Style: points by hitting, varying your moves and perfect timing; blows you take cost points.
T.Style = {
	ranks = {
		{ name = "D", from = 0, bonus = 0, c = rgb(170, 180, 206) }, { name = "C", from = 14, bonus = 0.05, c = rgb(120, 220, 130) }, { name = "B", from = 30, bonus = 0.12, c = rgb(90, 190, 255) },
		{ name = "A", from = 48, bonus = 0.2, c = rgb(190, 120, 255) }, { name = "S", from = 66, bonus = 0.32, c = rgb(255, 190, 60) }, { name = "SS", from = 82, bonus = 0.46, c = rgb(255, 110, 80) }, { name = "SSS", from = 95, bonus = 0.65, c = rgb(255, 80, 170) },
	},
	hit = 0.55, fresh = 5, kill = 2.2, parry = 14, flash = 12, breaks = 12, hurt = 22, decay = 3.2,
}
function T.StyleRank(points)
	local n = 1
	for i, r in ipairs(T.Style.ranks) do
		if points >= r.from then
			n = i
		end
	end
	return n, T.Style.ranks[n]
end

-- Break: every hit chips at the gauge of a boss or elite; a full gauge leaves it helpless.
T.Break = { boss = 100, grow = 1.25, seconds = 4.5, damage = 2, points = { M1 = 0.85, Tech = 5, R = 20, Beast = 2.2, Summon = 1 }, parry = 22, flash = 9 }
-- Raise the shield, or swap away, in the last moment before a blow.
T.Parry = { window = 0.42, spirit = 9, again = 0.5, stun = 0.9 }
T.Flash = { window = 0.5, spirit = 9, slow = 1.1 }

-- The long road: one goal after another once the first steps are done. need = { kind, amount } as in Formulas.Progress.
T.Goals = {
	{ text = "Clear the Bamboo Vale", need = { "stage", 3 }, relics = 30 },
	{ text = "Perfect parry 5 blows", tip = "Raise the shield in the last moment", need = { "parries", 5 }, souls = 2 },
	{ text = "Win a guardian's trial", tip = "Guardians window: Face its trial", need = { "trials", 1 }, souls = 2 },
	{ text = "Wear 3 jewels", need = { "worn", 3 }, coins = 1, scale = 2 },
	{ text = "Break 3 bosses or elites", need = { "breaks", 3 }, souls = 2 },
	{ text = "Rebirth 2 times", need = { "rebirths", 2 }, relics = 30 },
	{ text = "Draw once at the Spirit Gate", tip = "Moon Pearls come from quests and gifts", need = { "pulls", 1 }, talisman = 3 },
	{ text = "Reach Bond 5 with a guardian", need = { "bond", 5 }, dust = 40 },
	{ text = "Defeat 150 enemies", need = { "kills", 150 }, coins = 1, scale = 3 },
	{ text = "Learn 4 techniques", need = { "techs", 4 }, relics = 30 },
	{ text = "Clear the Ember Peaks", need = { "stage", 6 }, souls = 4 },
	{ text = "Reach Style rank S", need = { "style", 5 }, relics = 40 },
	{ text = "Own 5 guardians", need = { "guardians", 5 }, talisman = 3 },
	{ text = "Reach Rank 10", need = { "rank", 10 }, souls = 4 },
	{ text = "Win 3 duels", need = { "duels", 3 }, relics = 40 },
	{ text = "Perfect parry 40 blows", need = { "parries", 40 }, talisman = 4 },
	{ text = "Forge a weapon and a crown", tip = "Forge window: materials come from every island", need = { "crafted", 2 }, relics = 50 },
	{ text = "Defeat 25 elites", need = { "elites", 25 }, souls = 6 },
	{ text = "Beat the world boss 3 times", need = { "titan", 3 }, relics = 60 },
	{ text = "Clear the Storm Coast", need = { "stage", 9 }, souls = 8 },
	{ text = "Flash step 25 times", tip = "Log Swap in the last moment", need = { "flashes", 25 }, talisman = 4 },
	{ text = "Reach Bond 12 with a guardian", need = { "bond", 12 }, souls = 6 },
	{ text = "Own 7 guardians", need = { "guardians", 7 }, relics = 80 },
	{ text = "Defeat 60 elites", need = { "elites", 60 }, talisman = 4 },
	{ text = "Learn 10 techniques", need = { "techs", 10 }, souls = 8 },
	{ text = "Raise a forged piece to +5", tip = "Forge window: UPGRADE", need = { "forged", 5 }, relics = 80 },
	{ text = "Clear the Moonlit Shrine", need = { "stage", 12 }, talisman = 5 },
	{ text = "Reach Rank 30", need = { "rank", 30 }, talisman = 4 },
	{ text = "Defeat 2000 enemies", need = { "kills", 2000 }, relics = 100 },
	{ text = "Reach Style rank SSS", need = { "style", 7 }, souls = 12 },
	{ text = "Reach Bond 16 with a guardian", need = { "bond", 16 }, talisman = 5 },
	{ text = "Rebirth 20 times", need = { "rebirths", 20 }, relics = 150 },
	{ text = "Own 10 guardians", need = { "guardians", 10 }, souls = 15 },
	{ text = "Clear the Celestial Gate", need = { "stage", 15 }, talisman = 6 },
	{ text = "Draw 30 times at the Spirit Gate", need = { "pulls", 30 }, souls = 10 },
	{ text = "Reach Bond 20 with a guardian", need = { "bond", 20 }, souls = 12 },
	{ text = "Clear the Frostfall Tundra", need = { "stage", 18 }, pearls = 250 },
	{ text = "Forge 8 pieces", tip = "Forge window: Guide shows where materials are", need = { "crafted", 8 }, relics = 200 },
	{ text = "Clear the Sunken Abyss", need = { "stage", 21 }, talisman = 6 },
	{ text = "Win 15 duels", need = { "duels", 15 }, relics = 200 },
	{ text = "Clear the Sunscar Dunes", need = { "stage", 24 }, pearls = 250 },
	{ text = "Reach Rank 50", need = { "rank", 50 }, talisman = 6 },
	{ text = "Clear the Glowcap Hollow", need = { "stage", 27 }, souls = 40 },
	{ text = "Defeat 500 elites", need = { "elites", 500 }, talisman = 6 },
	{ text = "Clear the Iron Citadel", need = { "stage", 30 }, pearls = 400 },
	{ text = "Draw 120 times at the Spirit Gate", need = { "pulls", 120 }, dust = 800 },
	{ text = "Clear the Bloodmoon Keep", need = { "stage", 33 }, souls = 60 },
	{ text = "Reach Bond 30 with a guardian", need = { "bond", 30 }, relics = 400 },
	{ text = "Clear the Prism Caverns", need = { "stage", 36 }, pearls = 400 },
	{ text = "Beat the world boss 30 times", need = { "titan", 30 }, talisman = 7 },
	{ text = "Clear the Hollow Graves", need = { "stage", 39 }, souls = 90 },
	{ text = "Clear the Starfall Observatory", need = { "stage", 42 }, pearls = 500 },
	{ text = "Wake the Celestial Dragon Lord", need = { "tier", 12 }, relics = 600 },
	{ text = "Take the Void Throne", need = { "stage", 45 }, pearls = 1000 },
	{ text = "Reach World Tier 3", need = { "world", 3 }, talisman = 7 },
}
-- After the list the road goes on by itself: always one more goal, always a little further.
local ENDLESS = {
	{ kind = "kills", from = 15000, step = 6000, text = "Defeat %s enemies", pearls = 120 },
	{ kind = "bosses", from = 300, step = 120, text = "Defeat %s bosses", relics = 120 },
	{ kind = "elites", from = 1000, step = 400, text = "Defeat %s elites", talisman = 5 },
	{ kind = "rank", from = 60, step = 6, text = "Reach Rank %s", souls = 12 },
	{ kind = "parries", from = 300, step = 150, text = "Perfect parry %s blows", dust = 300 },
	{ kind = "titan", from = 45, step = 15, text = "Beat %s world bosses", relics = 160 },
}
function T.Goal(n)
	if n <= #T.Goals then
		return T.Goals[n]
	end
	local k = n - #T.Goals - 1
	local e, round = ENDLESS[k % #ENDLESS + 1], math.floor(k / #ENDLESS)
	local want = e.from + e.step * round
	return {
		text = string.format(e.text, want), need = { e.kind, want }, talisman = e.talisman,
		souls = e.souls and e.souls + 2 * round, relics = e.relics and e.relics + 20 * round, pearls = e.pearls and e.pearls + 40 * round, dust = e.dust and e.dust + 60 * round,
	}
end
return T
