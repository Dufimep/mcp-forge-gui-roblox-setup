-- ReplicatedStorage.Shared.Moves (ModuleScript)
-- What makes every spirit fight its own way: five strikes, five forms and an encore for each guardian, and three
-- moves of its own for each Spirit Beast. The server hits with these shapes; the client draws to the same numbers.
--   step  = { n name, cd seconds until the next strike, act guardian pose, k weight, hits }
--   hit   = { t seconds after the press, share of the strike } + a HitKit shape: { r, front } | { line, w } | { cone, range }
--           + knock, pull, launch, stun
local Own = require(script.Parent:WaitForChild("Own"))
local Moves = {}

local function h(t, share, shape)
	shape.t, shape.share = t, share
	return shape
end
-- the same shape several times
local function many(n, t, every, share, make)
	local list = {}
	for i = 0, n - 1 do
		list[i + 1] = h(t + i * every, share, make(i))
	end
	return list
end
local function step(n, cd, act, hits, k)
	return { n = n, cd = cd, act = act, hits = hits, k = k or 1 }
end

-- What each form adds, for every guardian. size: reach and size of the strikes, power: their damage, steps: length of
-- the combo, encore: share of the ultimate that lands again at its end.
Moves.Stages = {
	{ size = 1, power = 1, steps = 3, encore = 0, gain = "Three-strike combo" },
	{ size = 1.05, power = 1.06, steps = 3, encore = 0, gain = "Echo strikes" },
	{ size = 1.12, power = 1.12, steps = 4, encore = 0, gain = "Fourth strike" },
	{ size = 1.2, power = 1.2, steps = 4, encore = 0.14, gain = "Elemental hits and an ultimate encore" },
	{ size = 1.3, power = 1.3, steps = 5, encore = 0.3, gain = "Secret fifth strike and an ascended ultimate" },
}

Moves.Guardians = {
	monk = { forms = { "Prayer Spark", "Bone Pilgrim", "Ashen Monk", "Golden Ascetic", "Thousand Palm Saint" }, steps = {
		step("Staff Jab", 0.28, "thrust", { h(0, 1, { line = 16, w = 4 }) }),
		step("Sweeping Staff", 0.36, "spin", { h(0.04, 1, { r = 13 }) }),
		step("Falling Palm", 0.42, "palm", { h(0.12, 1, { front = 11, r = 9.5, knock = 2 }) }, 1.15),
		step("Temple Palms", 0.5, "palms3", many(3, 0.06, 0.12, 1 / 3, function(i) return { front = 8 + i * 5.5, r = 8 } end), 1.2),
		step("Golden Palm", 0.72, "smash", { h(0.28, 1, { front = 14, r = 16, launch = 5, knock = 4 }) }, 1.5) } },
	jade = { forms = { "Seed Breeze", "Hollow Reed", "Jade Sentinel", "Gale Warden", "Forest Sovereign" }, steps = {
		step("Reed Thrust", 0.26, "thrust", { h(0, 1, { line = 19, w = 4 }) }),
		step("Cutting Breeze", 0.3, "slashL", { h(0, 1, { cone = 80, range = 14.5 }) }),
		step("Leaf Whirl", 0.42, "spin", { h(0.06, 0.4, { front = 9, r = 11, pull = 3 }), h(0.2, 0.6, { front = 9, r = 11, launch = 3 }) }, 1.15),
		step("Crosswind", 0.46, "cross", { h(0.08, 0.5, { line = 26, w = 8 }), h(0.18, 0.5, { line = 26, w = 8 }) }, 1.2),
		step("Gale Lance", 0.7, "throw", many(3, 0.14, 0.09, 1 / 3, function() return { line = 42, w = 7, knock = 2 } end), 1.5) } },
	tide = { forms = { "Dewdrop", "Drowned Bones", "Tide Warden", "Abyss Knight", "Lord of the Deep" }, steps = {
		step("Tidal Cut", 0.32, "slashR", { h(0, 1, { cone = 75, range = 14.5 }) }),
		step("Three Streams", 0.34, "thrust", { h(0.05, 1, { cone = 38, range = 21 }) }),
		step("Breaker", 0.44, "smash", { h(0.12, 1, { line = 23, w = 10, knock = 4 }) }, 1.15),
		step("Undertow", 0.5, "spin", { h(0.06, 0.4, { front = 12, r = 13, pull = 6 }), h(0.26, 0.6, { front = 12, r = 13 }) }, 1.2),
		step("Serpent Surge", 0.76, "throw", many(3, 0.12, 0.12, 1 / 3, function() return { line = 38, w = 11, knock = 3 } end), 1.5) } },
	ember = { forms = { "Cinder", "Charred Bones", "Ember Shogun", "Furnace General", "Lord of the Burning Horizon" }, steps = {
		step("Kindling Cut", 0.34, "slashR", { h(0, 1, { cone = 90, range = 14.5 }) }),
		step("Backdraft", 0.34, "slashL", { h(0, 1, { cone = 90, range = 15.5 }) }),
		step("Fire Furrow", 0.46, "smash", { h(0.1, 0.6, { line = 14, w = 6.5 }), h(0.22, 0.4, { line = 26, w = 6.5 }) }, 1.15),
		step("Ember Wheel", 0.5, "spin", { h(0.05, 0.5, { r = 15 }), h(0.22, 0.5, { r = 16 }) }, 1.2),
		step("Horizon Flame", 0.78, "slashR", { h(0.12, 0.5, { cone = 90, range = 20 }), h(0.26, 0.5, { line = 40, w = 15, knock = 4 }) }, 1.5) } },
	frost = { forms = { "First Snow", "Frozen Bones", "Frost Ronin", "Glacier Blade", "Silent Winter" }, steps = {
		step("Silent Cut", 0.24, "drawR", { h(0, 1, { line = 18, w = 5.5 }) }),
		step("Cross Frost", 0.3, "cross", { h(0, 0.5, { cone = 60, range = 15 }), h(0.08, 0.5, { cone = 60, range = 15 }) }),
		step("Rime Burst", 0.44, "drawR", { h(0.03, 0.3, { line = 20, w = 5.5 }), h(0.24, 0.7, { front = 12, r = 9.5, stun = 0.3 }) }, 1.15),
		step("Icicle March", 0.5, "smash", many(3, 0.08, 0.09, 1 / 3, function(i) return { front = 8 + i * 7, r = 7 } end), 1.2),
		step("Frozen Moon", 0.8, "drawR", { h(0.08, 0.3, { front = 12, r = 17 }), h(0.42, 0.7, { front = 12, r = 17, stun = 0.5 }) }, 1.5) } },
	bloom = { forms = { "Bud", "Thorn Bones", "Bloom Priestess", "Blossom Guard", "Eternal Spring" }, steps = {
		step("Petal Arrow", 0.3, "bow1", { h(0.08, 1, { line = 30, w = 4 }) }),
		step("Three Blossoms", 0.36, "bow1", { h(0.1, 1, { cone = 26, range = 28 }) }),
		step("Flower Burst", 0.46, "bow1", { h(0.18, 1, { front = 15, r = 10 }) }, 1.15),
		step("Petal Rain", 0.54, "bowUp", many(3, 0.16, 0.1, 1 / 3, function() return { front = 15, r = 12.5 } end), 1.2),
		step("Thousand-Year Bloom", 0.8, "bowUp", { h(0.32, 1, { front = 18, r = 18, launch = 4, knock = 3 }) }, 1.5) } },
	storm = { forms = { "Static", "Rattling Bones", "Storm Oni", "Tempest Oni", "Drummer of Heaven" }, steps = {
		step("Thunder Club", 0.4, "smash", { h(0.08, 1, { front = 9, r = 9 }) }),
		step("Chain Swing", 0.4, "slashR", { h(0.03, 1, { cone = 100, range = 15.5 }) }),
		step("Drum Step", 0.48, "stomp", { h(0.1, 1, { r = 15, launch = 3 }) }, 1.15),
		step("Double Drum", 0.58, "drum2", { h(0.1, 0.5, { front = 10, r = 12 }), h(0.3, 0.5, { front = 10, r = 13, launch = 3 }) }, 1.2),
		step("Sky Hammer", 0.86, "smash", { h(0.3, 1, { front = 14, r = 17, launch = 7, knock = 4, stun = 0.4 }) }, 1.5) } },
	tengu = { forms = { "Dusk Feather", "Carrion Bones", "Shadow Tengu", "Night Marshal", "Eclipse Wing" }, steps = {
		step("Feather Fan", 0.28, "fan", { h(0.05, 1, { cone = 34, range = 23 }) }),
		step("Blink Talon", 0.3, "claw", { h(0.04, 1, { front = 11, r = 9 }) }),
		step("Crow Spiral", 0.46, "spin", { h(0.06, 0.4, { front = 11, r = 12, pull = 4 }), h(0.24, 0.6, { front = 11, r = 12 }) }, 1.15),
		step("Feather Storm", 0.52, "fan", many(3, 0.06, 0.1, 1 / 3, function() return { line = 29, w = 9 } end), 1.2),
		step("Black Sun", 0.8, "raise1", { h(0.1, 0.3, { front = 14, r = 17, pull = 7 }), h(0.44, 0.7, { front = 14, r = 17, knock = 5 }) }, 1.5) } },
	colossus = { forms = { "Pebble Heart", "Iron Frame", "Iron Colossus", "Fortress", "Walking Mountain" }, steps = {
		step("Stone Hammer", 0.5, "smash", { h(0.1, 1, { front = 9, r = 10, knock = 2 }) }),
		step("Furrow", 0.5, "slashL", { h(0.08, 0.5, { line = 14, w = 6.5 }), h(0.2, 0.5, { line = 26, w = 6.5 }) }),
		step("Quake", 0.62, "stomp", { h(0.12, 1, { r = 17, launch = 4 }) }, 1.15),
		step("Boulder Toss", 0.7, "throw", { h(0.32, 1, { front = 18, r = 12, knock = 4 }) }, 1.2),
		step("Falling Peak", 1, "smash", { h(0.36, 1, { front = 13, r = 20, launch = 9, knock = 4 }) }, 1.5) } },
	solar = { forms = { "Dawn Mote", "Gilded Bones", "Solar Deity", "Noon Herald", "Unsetting Sun" }, steps = {
		step("First Light", 0.3, "slashR", { h(0, 1, { cone = 80, range = 15.5 }) }),
		step("Sun Cross", 0.34, "cross", { h(0, 0.5, { cone = 70, range = 16 }), h(0.08, 0.5, { cone = 70, range = 16 }) }),
		step("Flare", 0.44, "thrust", { h(0.08, 1, { front = 11, r = 11.5 }) }, 1.15),
		step("Pillar of Noon", 0.52, "raise1", { h(0.18, 1, { front = 14, r = 11 }) }, 1.2),
		step("Corona", 0.84, "raise1", { h(0.16, 0.4, { r = 17 }), h(0.4, 0.6, { r = 23, knock = 5 }) }, 1.5) } },
	lunar = { forms = { "New Moon", "Pale Bones", "Lunar Empress", "Silver Regent", "Queen of the Last Night" }, steps = {
		step("Waxing Arc", 0.28, "slashR", { h(0, 1, { cone = 90, range = 16 }) }),
		step("Returning Moon", 0.4, "throw", { h(0.1, 0.5, { line = 27, w = 6 }), h(0.32, 0.5, { line = 27, w = 6 }) }),
		step("Phase Dance", 0.48, "spin", many(3, 0.04, 0.12, 1 / 3, function(i) return { r = 12 + i * 1.5 } end), 1.15),
		step("Three Crescents", 0.52, "cross", many(3, 0.04, 0.1, 1 / 3, function() return { cone = 44, range = 27 } end), 1.2),
		step("Moonfall", 0.86, "raise1", { h(0.36, 1, { front = 14, r = 19, launch = 5, knock = 4 }) }, 1.5) } },
	celestial = { forms = { "Azure Scale", "Dragon Bones", "Celestial Dragon Lord", "Sky Marshal", "Heaven's Last Dragon" }, steps = {
		step("Dragon Claw", 0.3, "claw", { h(0.02, 1, { cone = 75, range = 16.5 }) }),
		step("Spire Step", 0.4, "slashL", many(3, 0.05, 0.08, 1 / 3, function(i) return { front = 8 + i * 8, r = 7 } end)),
		step("Azure Breath", 0.48, "thrust", many(3, 0.06, 0.1, 1 / 3, function() return { cone = 32, range = 29 } end), 1.15),
		step("Heaven's Swords", 0.56, "raise1", many(4, 0.14, 0.08, 1 / 4, function() return { front = 15, r = 13 } end), 1.2),
		step("Sky Parting", 0.88, "smash", { h(0.26, 0.6, { line = 46, w = 11, knock = 4 }), h(0.44, 0.4, { line = 46, w = 15, launch = 6 }) }, 1.5) } },
	asura = { forms = { "Blood Spark", "Six-Armed Bones", "Six-Armed Asura", "War Demon", "Endless Slaughter" }, steps = {
		step("Twin Fangs", 0.19, "slashR", { h(0, 1, { cone = 70, range = 13.5 }) }),
		step("Twin Tusks", 0.19, "slashL", { h(0, 1, { cone = 70, range = 13.5 }) }),
		step("Six-Fold Cut", 0.36, "flurry3", many(3, 0, 0.07, 1 / 3, function() return { cone = 90, range = 14.5 } end), 1.15),
		step("Red Wheel", 0.42, "spin", many(3, 0.02, 0.09, 1 / 3, function() return { r = 15 } end), 1.2),
		step("Hundred Cuts", 0.7, "flurry3", many(6, 0.04, 0.07, 1 / 6, function() return { front = 10, r = 15 } end), 1.5) } },
	kirin = { forms = { "Far Star", "Hollow Rider", "Void Kirin Knight", "Comet Lancer", "Rider of Dead Stars" }, steps = {
		step("Star Step", 0.26, "thrust", { h(0, 1, { line = 22, w = 5 }) }),
		step("Comet Arc", 0.3, "slashL", { h(0, 1, { cone = 85, range = 16.5 }) }),
		step("Horn Lance", 0.42, "thrust", { h(0.08, 1, { line = 34, w = 5.5, knock = 3 }) }, 1.15),
		step("Gallop", 0.5, "stomp", many(3, 0.04, 0.1, 1 / 3, function(i) return { front = 8 + i * 9, r = 9 } end), 1.2),
		step("Dead Star Rain", 0.86, "raise1", many(5, 0.14, 0.09, 1 / 5, function() return { front = 15, r = 18 } end), 1.5) } },
	-- from the Spirit Gate
	reaper = { forms = { "Cold Candle", "Gravedigger", "Hollow Reaper", "Warden of Ashes", "The Last Visitor" }, steps = {
		step("Harvest", 0.34, "slashR", { h(0, 1, { cone = 100, range = 16 }) }),
		step("Gleaning", 0.36, "slashL", { h(0, 1, { cone = 100, range = 16.5, pull = 4 }) }),
		step("Grave Hook", 0.46, "thrust", { h(0.04, 0.6, { line = 29, w = 7, pull = 9 }), h(0.24, 0.4, { front = 7, r = 9 }) }, 1.15),
		step("Soul Wheel", 0.5, "spin", many(3, 0.04, 0.11, 1 / 3, function(i) return { r = 13 + i * 1.5 } end), 1.2),
		step("Last Breath", 0.86, "raise1", { h(0.1, 0.3, { front = 13, r = 18, pull = 8 }), h(0.46, 0.7, { front = 13, r = 18, stun = 0.4, knock = 3 }) }, 1.5) } },
	fan = { forms = { "Soft Draft", "Paper Bones", "Gale Dancer", "Typhoon Maiden", "The Wind Itself" }, steps = {
		step("Flick", 0.22, "fan", { h(0.03, 1, { cone = 44, range = 19 }) }),
		step("Crossing Fans", 0.32, "cross", { h(0, 0.5, { cone = 70, range = 16 }), h(0.1, 0.5, { cone = 70, range = 16 }) }),
		step("Butterfly Step", 0.44, "spin", many(3, 0.04, 0.1, 1 / 3, function(i) return { front = 5 + i * 5, r = 10 } end), 1.15),
		step("Four Winds", 0.5, "fan", many(4, 0.05, 0.08, 1 / 4, function() return { line = 32, w = 10 } end), 1.2),
		step("Dancing Typhoon", 0.82, "spin", many(5, 0.08, 0.1, 1 / 5, function(i) return { front = 13, r = 17, pull = i < 4 and 4 or 0, launch = i == 4 and 9 or 2 } end), 1.5) } },
	prism = { forms = { "Glint", "Glass Bones", "Prism Archon", "Spectrum Lord", "First Light, Broken" }, steps = {
		step("Lance of Light", 0.28, "thrust", { h(0, 1, { line = 26, w = 4.5 }) }),
		step("Refraction", 0.36, "thrust", { h(0.05, 1, { cone = 32, range = 28 }) }),
		step("Facet Burst", 0.46, "smash", { h(0.1, 0.5, { front = 12, r = 11 }), h(0.24, 0.5, { front = 12, r = 12, launch = 3 }) }, 1.15),
		step("Spectrum", 0.54, "raise1", many(5, 0.08, 0.06, 1 / 5, function() return { line = 34, w = 12 } end), 1.2),
		step("White Light", 0.88, "thrust", { h(0.28, 0.7, { line = 54, w = 11, knock = 4 }), h(0.42, 0.3, { line = 54, w = 14, stun = 0.3 }) }, 1.5) } },
	crimson = { forms = { "Red Bud", "Velvet Bones", "Crimson Countess", "Duchess of Thorns", "Queen of the Red Night" }, steps = {
		step("Courtesy", 0.2, "thrust", { h(0, 1, { line = 21, w = 5 }) }),
		step("Riposte", 0.22, "thrust", { h(0, 1, { line = 23, w = 5 }) }),
		step("Rose Waltz", 0.44, "spin", many(3, 0.03, 0.1, 1 / 3, function(i) return { r = 13.5 + i } end), 1.15),
		step("Thorn Flurry", 0.48, "flurry3", many(5, 0.02, 0.06, 1 / 5, function() return { line = 26, w = 8 } end), 1.2),
		step("Red Moon", 0.8, "raise1", { h(0.12, 0.3, { front = 12, r = 17, pull = 6 }), h(0.4, 0.7, { front = 12, r = 19, launch = 6, knock = 3 }) }, 1.5) } },
	wyrm = { forms = { "Ice Splinter", "Frozen King", "Glacier Wyrm King", "Winter Crowned", "The Endless Winter" }, steps = {
		step("Glacier Chop", 0.46, "smash", { h(0.1, 1, { front = 9, r = 10.5, knock = 2 }) }),
		step("Frozen Arc", 0.46, "slashL", { h(0.04, 1, { cone = 110, range = 17.5 }) }),
		step("Tail of the Wyrm", 0.56, "spin", { h(0.08, 1, { r = 18, knock = 5 }) }, 1.15),
		step("Frost Breath", 0.62, "thrust", many(4, 0.08, 0.1, 1 / 4, function() return { cone = 38, range = 31, stun = 0.2 } end), 1.2),
		step("Ice Age", 0.96, "smash", { h(0.3, 0.65, { front = 12, r = 20, stun = 0.6, launch = 3 }), h(0.5, 0.35, { r = 27, knock = 5 }) }, 1.5) } },
	chrono = { forms = { "Lost Second", "Stopped Bones", "Chrono Monarch", "Keeper of Hours", "The End of Hours" }, steps = {
		step("First Second", 0.28, "slashR", { h(0, 1, { cone = 88, range = 16.5 }) }),
		step("The Same Second", 0.4, "slashL", { h(0, 0.5, { cone = 88, range = 17 }), h(0.2, 0.5, { cone = 88, range = 17 }) }),
		step("Rewind", 0.48, "throw", { h(0.08, 0.5, { line = 30, w = 8 }), h(0.32, 0.5, { line = 30, w = 8, pull = 5 }) }, 1.15),
		step("Twelve Strokes", 0.54, "spin", many(4, 0.03, 0.09, 1 / 4, function() return { r = 16.5 } end), 1.2),
		step("Stopped Clock", 0.92, "raise1", { h(0.08, 0.2, { front = 14, r = 19, stun = 0.8 }), h(0.5, 0.8, { front = 14, r = 19, launch = 6, knock = 4 }) }, 1.5) } },
}

-- The Crown of the Eclipse
Moves.Guardians.eclipse = { forms = { "Dim Ember", "Hollow Regent", "Eclipse Sovereign", "Bearer of the Black Sun", "The Day That Ended" }, steps = {
	step("First Shadow", 0.32, "slashR", { h(0, 1, { cone = 104, range = 18 }) }),
	step("Second Shadow", 0.42, "slashL", { h(0, 0.5, { cone = 104, range = 18.5 }), h(0.14, 0.5, { cone = 104, range = 18.5 }) }),
	step("Black Corona", 0.5, "spin", many(3, 0.04, 0.1, 1 / 3, function(i) return { r = 15.5 + i } end), 1.15),
	step("Falling Dusk", 0.58, "raise1", many(4, 0.08, 0.09, 1 / 4, function(i) return { front = 8 + i * 7.5, r = 9.5 } end), 1.2),
	step("Totality", 1, "raise1", { h(0.1, 0.2, { front = 14, r = 21, pull = 9 }), h(0.56, 0.8, { front = 14, r = 21, launch = 7, knock = 5 }) }, 1.55) } }

-- Those whose evolutions are five fighters: each has strikes of its own.
for id, own in pairs(Own.ById) do
	Moves.Guardians[id] = { forms = own.Names, sets = own.Strikes, steps = own.Strikes[1] }
end

-- Spirit Beasts: M1, E and Q. Their factors and cooldowns stay in Config.BeastMode.
--   act: how the beast moves. orb = true: the server flies it until it touches somebody.
Moves.Beasts = {
	fox = { -- three burning tails
		M1 = { act = "spin", hits = many(3, 0.1, 0.09, 1 / 3, function() return { cone = 88, range = 25 } end) },
		E = { act = "roar", hits = { h(0.35, 0.4, { r = 30, pull = 8 }), h(0.75, 0.6, { r = 30, knock = 14, launch = 6 }) } },
		Q = { act = "orb", hits = many(5, 0.75, 0.1, 1 / 5, function() return { cone = 30, range = 54 } end) } },
	wolf = { -- lightning in the teeth
		M1 = { act = "lunge", hits = { h(0.14, 1, { line = 30, w = 8, knock = 3 }) } },
		E = { act = "roar", hits = many(6, 0.3, 0.1, 1 / 6, function() return { r = 32, stun = 0.4 } end) },
		Q = { act = "orb", orb = true } },
	bear = { -- weight and ice
		M1 = { act = "slam", hits = { h(0.22, 1, { front = 14, r = 16, launch = 4 }) } },
		E = { act = "breath", hits = many(4, 0.3, 0.14, 1 / 4, function() return { cone = 40, range = 46, stun = 0.6 } end) },
		Q = { act = "orb", hits = many(5, 0.85, 0.13, 1 / 5, function(i) return { front = 12 + i * 10, r = 13, knock = 3 } end) } },
	tortoise = { -- the sea floor moves
		M1 = { act = "slam", hits = { h(0.22, 1, { r = 24, knock = 3 }) } },
		E = { act = "slam", hits = many(3, 0.3, 0.22, 1 / 3, function(i) return { r = 18 + i * 10, launch = 5 } end) },
		Q = { act = "orb", hits = many(5, 0.8, 0.12, 1 / 5, function(i) return { front = 12 + i * 10, r = 12, launch = 8 } end) } },
	qilin = { -- horn and hooves
		M1 = { act = "horn", hits = { h(0.16, 1, { cone = 70, range = 27, launch = 5 }) } },
		E = { act = "charge", hits = many(4, 0.2, 0.12, 1 / 4, function(i) return { front = 8 + i * 13, r = 14, knock = 4 } end) },
		Q = { act = "orb", hits = { h(1.15, 1, { front = 34, r = 24, launch = 12, stun = 0.6 }) } } },
	dragon = { -- wind and breath
		M1 = { act = "claw", hits = { h(0.12, 0.5, { line = 34, w = 11 }), h(0.24, 0.5, { line = 34, w = 11 }) } },
		E = { act = "roar", hits = many(5, 0.3, 0.13, 1 / 5, function() return { r = 31, pull = 4 } end) },
		Q = { act = "breath", hits = many(6, 0.55, 0.12, 1 / 6, function() return { line = 62, w = 10, knock = 2 } end) } },
	phoenix = { -- wings and falling suns
		M1 = { act = "wings", hits = { h(0.14, 1, { cone = 125, range = 27, knock = 4 }) } },
		E = { act = "roar", hits = { h(0.35, 0.5, { r = 24 }), h(0.6, 0.5, { r = 35, knock = 12, launch = 6 }) } },
		Q = { act = "wings", hits = { h(1.05, 0.7, { front = 34, r = 27, launch = 12, knock = 10 }), h(1.4, 0.3, { front = 34, r = 27 }) } } },
	serpent = { -- nothingness that bites
		M1 = { act = "lunge", hits = { h(0.12, 0.5, { front = 11, r = 12 }), h(0.24, 0.5, { front = 24, r = 12 }) } },
		E = { act = "breath", hits = many(4, 0.3, 0.16, 1 / 4, function() return { front = 20, r = 27, pull = 7 } end) },
		Q = { act = "orb", hits = { h(1, 0.35, { front = 36, r = 26, pull = 14 }), h(1.5, 0.65, { front = 36, r = 26, knock = 14, launch = 10 }) } } },
	baku = { -- sleep and nightmares
		M1 = { act = "spin", hits = { h(0.16, 1, { r = 25, knock = 3 }) } },
		E = { act = "roar", hits = many(3, 0.35, 0.18, 1 / 3, function(i) return { r = 20 + i * 7, stun = 1.2 } end) },
		Q = { act = "orb", hits = many(3, 0.95, 0.2, 1 / 3, function() return { front = 32, r = 26, launch = 5 } end) } },
	-- from the Spirit Gate
	tiger = { -- stripes of fire
		M1 = { act = "claw", hits = { h(0.1, 0.34, { cone = 90, range = 25 }), h(0.19, 0.33, { cone = 90, range = 26 }), h(0.28, 0.33, { cone = 90, range = 27, knock = 3 }) } },
		E = { act = "roar", hits = { h(0.35, 0.5, { cone = 100, range = 40, stun = 0.8 }), h(0.7, 0.5, { cone = 100, range = 44, knock = 10 }) } },
		Q = { act = "charge", hits = many(6, 0.3, 0.11, 1 / 6, function(i) return { front = 8 + i * 10, r = 13, launch = 3 } end) } },
	starroc = { -- a sky on its wings
		M1 = { act = "wings", hits = { h(0.12, 0.5, { cone = 110, range = 27 }), h(0.24, 0.5, { cone = 110, range = 29, knock = 3 }) } },
		E = { act = "wings", hits = many(5, 0.3, 0.12, 1 / 5, function(i) return { r = 20 + i * 4, launch = 4 } end) },
		Q = { act = "orb", hits = many(7, 0.7, 0.11, 1 / 7, function(i) return { front = 30 + (i % 3 - 1) * 9, r = 19, knock = 2 } end) } },
	prismdrake = { -- seven breaths at once
		M1 = { act = "claw", hits = { h(0.12, 0.5, { front = 14, r = 17 }), h(0.24, 0.5, { line = 36, w = 12 }) } },
		E = { act = "slam", hits = { h(0.3, 0.4, { r = 26, launch = 6 }), h(0.55, 0.6, { r = 36, stun = 0.8 }) } },
		Q = { act = "breath", hits = many(7, 0.55, 0.11, 1 / 7, function(i) return { line = 64, w = 9 + i * 1.5, knock = 2 } end) } },
}

-- Resolved once per guardian, form and step, and then shared: nobody may change what this returns.
local cache = {}
function Moves.Steps(id, stage)
	local g = Moves.Guardians[id] or Moves.Guardians.monk
	if g.sets then
		return #g.sets[math.clamp(stage or 1, 1, #g.sets)]
	end
	local s = Moves.Stages[stage] or Moves.Stages[1]
	return math.min(s.steps, #g.steps)
end

-- The strike for combo step n: { n, cd, act, hits (scaled), share (of a plain strike), w (length against a plain strike) }.
-- A second of fighting is worth the same with every guardian; only the forms add to it.
-- pace: a part of its usual time (Wrath). It hits as hard as ever, only sooner.
function Moves.Strike(id, stage, n, plainCooldown, pace)
	local g = Moves.Guardians[id]
	if not g then
		id, g = "monk", Moves.Guardians.monk
	end
	stage = math.clamp(stage or 1, 1, #Moves.Stages)
	local count = Moves.Steps(id, stage)
	n = (n - 1) % count + 1
	local key = id .. stage .. "/" .. n
	local r = cache[key]
	if not r then
		local list = g.sets and g.sets[stage] or g.steps
		local st, base = Moves.Stages[stage], list[n]
		local size = g.sets and 1 or st.size -- those sets are written at their own size
		local time, worth = 0, 0
		for i = 1, count do
			time += list[i].cd
			worth += list[i].cd * list[i].k
		end
		local hits = {}
		for i, x in ipairs(base.hits) do
			local c = table.clone(x)
			for _, f in ipairs({ "r", "front", "line", "w", "range" }) do
				c[f] = c[f] and c[f] * size
			end
			hits[i] = c
		end
		r = { n = base.n, step = n, cd = base.cd, act = base.act, mode = base.mode, hits = hits, w = base.cd / plainCooldown, share = base.cd / plainCooldown * base.k * time / worth * st.power, last = n == count }
		cache[key] = r
	end
	if pace and pace ~= 1 then
		key = key .. "*" .. pace
		local q = cache[key]
		if not q then
			q = table.clone(r)
			q.cd, q.w, q.hits = r.cd * pace, r.w * pace, {}
			for i, x in ipairs(r.hits) do
				q.hits[i] = table.clone(x)
				q.hits[i].t = x.t * pace
			end
			cache[key] = q
		end
		return q
	end
	return r
end

-- Guardians that can lose their temper: their Wrath, or nil. Moves.Pace: how fast this player's strikes come right now.
function Moves.Wrath(id)
	local own = Own.ById[id]
	return own and own.Wrath
end
function Moves.Pace(player)
	if (player:GetAttribute("WrathUntil") or 0) > workspace:GetServerTimeNow() then
		local w = Moves.Wrath(player:GetAttribute("Guardian"))
		return w and w.pace or 1
	end
	return Moves.IsOver(player) and Moves.Over(player:GetAttribute("Guardian")).pace or 1
end
-- Time Over: the guardian that has it, or nil; and whether this player is out of time right now
function Moves.Over(id)
	local own = Own.ById[id]
	return own and own.Over
end
function Moves.Undo(id, stage)
	local own = Own.ById[id]
	return own and own.Undo and (stage or 1) >= own.Undo.form and own.Undo or nil
end
function Moves.IsOver(player)
	return (player:GetAttribute("OverUntil") or 0) > workspace:GetServerTimeNow() and Moves.Over(player:GetAttribute("Guardian")) ~= nil
end

-- The technique this guardian puts on a slot in this form: its id; false for a slot that a later form opens; nil when the
-- guardian leaves the slots alone. since: the form that opens it
function Moves.Skill(id, stage, slot, over)
	local own = Own.ById[id]
	if not own then
		return nil
	end
	local set = (over and own.Skills2 or own.Skills)[math.clamp(stage or 1, 1, #own.Skills)]
	if set[slot] then
		return set[slot].id
	end
	for i, s in ipairs(own.Skills) do
		if s[slot] then
			return false, i
		end
	end
	return false
end
function Moves.Skills(id, stage, over)
	local own = Own.ById[id]
	return own and (over and own.Skills2 or own.Skills)[math.clamp(stage or 1, 1, #own.Skills)] or nil
end

function Moves.Encore(stage)
	return (Moves.Stages[stage] or Moves.Stages[1]).encore
end
Moves.EncoreAt = 0.42 -- seconds after an ultimate's own end until its encore lands
Moves.EncoreTime = 0.75 -- how much longer such an ultimate lasts

function Moves.Form(id, stage)
	local g = Moves.Guardians[id]
	return g and g.forms[stage] or ""
end

return Moves
