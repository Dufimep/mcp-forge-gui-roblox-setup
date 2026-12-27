-- ReplicatedStorage.Shared.Caldrith (ModuleScript)
-- Caldrith, the Drowned Moon: a knight who followed the moon when it fell into the black sea, and shut the gate behind
-- it from the inside. He came back with the sea in him. One arm hangs; the other carries a sword as long as a boat.
-- He fights bent low, drags the blade, and throws his whole weight into the air to bring it down.
-- Given by hand only (own = true), like Varekh: in no banner and no shop.
local rgb = Color3.fromRGB
local V = { id = "caldrith", walks = true } -- walks: he has feet, and stands on them

-- What an evolution changes of the guardian's entry: see Shared.Varekh. sword: how long the blade is in his bearer's hand
V.Forms = {
	{ look = "caldrith1", title = "Kneeling Knight", weapon = "tidesword", fx = "abyss", voice = "colossus", c1 = rgb(176, 226, 240), c2 = rgb(74, 88, 178), height = 8.5, scale = 1.6, might = 1, sword = 8.4,
		gain = "He gets up again. He always gets up" },
	{ look = "caldrith2", title = "Abyss-Bitten", weapon = "tidesword", fx = "abyss", voice = "reaper", c1 = rgb(206, 168, 255), c2 = rgb(116, 52, 255), height = 11, scale = 3, might = 1.35, sword = 8.9,
		gain = "The sea has his left arm, and it fights too" },
	{ look = "caldrith3", title = "Black Tide Knight", weapon = "tidesword", fx = "abyss", voice = "tide", c1 = rgb(140, 220, 255), c2 = rgb(34, 104, 255), height = 14, scale = 5, might = 1.9, sword = 9.4,
		gain = "Where he strikes, the tide comes up" },
	{ look = "caldrith4", title = "Warden of the Drowned Moon", weapon = "tidesword", fx = "abyss", voice = "lunar", c1 = rgb(232, 238, 255), c2 = rgb(96, 104, 255), height = 18, scale = 9, might = 2.8, sword = 10,
		gain = "The moon he looked for shines on his back" },
	{ look = "caldrith5", title = "Lord of the Hollow Sea", weapon = "tidesword", fx = "abyss", voice = "eclipse", c1 = rgb(222, 196, 255), c2 = rgb(142, 44, 255), height = 24, scale = 16, might = 4.2, sword = 10.8,
		gain = "The moon is broken, and he is the sea" },
}
V.Names = {}
for i, f in ipairs(V.Forms) do
	f.form = i
	f.walks, f.mist = true, true -- on his own feet, and the abyss smokes off him
	V.Names[i] = f.title
end

-- Strikes ---------------------------------------------------------------------------------------------------------------
local function h(t, share, shape)
	shape.t, shape.share = t, share
	return shape
end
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
V.Strikes = {
	{ -- one hand, the whole back
		step("Rusted Arc", 0.4, "cutR", { h(0.06, 1, { cone = 112, range = 17 }) }),
		step("Limping Return", 0.4, "cutL", { h(0.05, 1, { cone = 112, range = 17.5 }) }),
		step("Falling Gate", 0.72, "heave", { h(0.2, 1, { line = 24, w = 9, launch = 4, knock = 3 }) }, 1.4),
	},
	{ -- he lunges, and he turns
		step("Drag Cut", 0.38, "cutR", { h(0.05, 1, { cone = 116, range = 18 }) }),
		step("Low Lunge", 0.44, "lunge", { h(0.08, 1, { line = 30, w = 8, knock = 3 }) }, 1.15),
		step("Twin Wheel", 0.58, "wheel", { h(0.08, 0.45, { r = 17 }), h(0.28, 0.55, { r = 18.5, knock = 3 }) }, 1.2),
		step("Somersault", 0.86, "somer", { h(0.34, 1, { front = 13, r = 15, launch = 7, knock = 4 }) }, 1.5),
	},
	{ -- the tide answers the blade
		step("Tide Cut", 0.36, "cutR", { h(0.04, 1, { cone = 118, range = 20 }) }),
		step("Ebb Cut", 0.36, "cutL", { h(0.04, 1, { cone = 118, range = 20.5 }) }),
		step("Up from the Deep", 0.5, "rise", { h(0.08, 0.4, { cone = 70, range = 20, launch = 7 }), h(0.18, 0.6, { line = 34, w = 9, launch = 3 }) }, 1.2),
		step("Drowning Lunge", 0.44, "lunge", { h(0.07, 1, { line = 36, w = 8.5, knock = 4 }) }, 1.15),
		step("Breaker", 0.92, "somer", { h(0.34, 0.65, { front = 14, r = 17, launch = 7 }), h(0.48, 0.35, { front = 18, r = 21, knock = 6 }) }, 1.6),
	},
	{ -- a warden wastes nothing
		step("Moonlit Arc", 0.4, "cutR", { h(0.04, 0.6, { cone = 124, range = 22 }), h(0.15, 0.4, { line = 40, w = 10 }) }),
		step("Stepping Out", 0.44, "backcut", { h(0.05, 0.6, { cone = 124, range = 22 }), h(0.16, 0.4, { cone = 90, range = 30, knock = 3 }) }, 1.1),
		step("Three Wheels", 0.62, "wheel", many(3, 0.07, 0.13, 1 / 3, function(i) return { r = 18 + i * 1.5 } end), 1.25),
		step("Silver Lunge", 0.44, "lunge", { h(0.06, 0.6, { line = 40, w = 9 }), h(0.17, 0.4, { line = 48, w = 11, knock = 5 }) }, 1.15),
		step("Twice-Fallen", 1.2, "somer2", { h(0.32, 0.4, { front = 12, r = 17, launch = 5 }), h(0.8, 0.6, { front = 18, r = 21, launch = 9, knock = 6 }) }, 1.7),
	},
	{ -- nobody has ever seen him stop
		step("Hollow Arc", 0.38, "cutR", { h(0.03, 0.6, { cone = 130, range = 25 }), h(0.12, 0.4, { line = 48, w = 11 }) }),
		step("Wrecker", 0.46, "rise", { h(0.06, 0.4, { cone = 90, range = 25, launch = 8 }), h(0.16, 0.6, { line = 50, w = 11, launch = 4 }) }, 1.1),
		step("Whirlpool", 0.7, "wheel", many(4, 0.06, 0.12, 1 / 4, function(i) return { r = 20 + i * 2, pull = 3 } end), 1.25),
		step("Through the Dark", 0.46, "lunge", { h(0.05, 0.5, { line = 52, w = 10 }), h(0.15, 0.5, { line = 60, w = 13, knock = 6 }) }, 1.15),
		step("The Moon Falls Twice", 1.26, "somer2", { h(0.32, 0.35, { front = 14, r = 21, launch = 6 }), h(0.82, 0.65, { front = 22, r = 28, launch = 12, knock = 9 }) }, 1.8),
	},
}

-- The weight of the sword: every blow takes longer to come than anybody else's (and is worth as much more: Moves pays by the second)
for _, set in ipairs(V.Strikes) do
	for _, s in ipairs(set) do
		s.cd *= 1.36
		for _, x in ipairs(s.hits) do
			x.t += 0.1
		end
	end
end

-- Wrath (X): what he holds down gets the better of him, and of whoever carries him. For a while both of them burn black:
-- every blow of the bearer is worth more and comes sooner, less gets through, and he goes for the nearest foe by himself.
-- seconds, damage: one for each evolution. pace: how long a strike takes of its usual time. every, reach, factor, r: his own blows
-- (factor: of a plain strike). cooldown: counted from its end
V.Wrath = { name = "The Sea Wakes", seconds = { 10, 11, 12, 13, 15 }, cooldown = 45, damage = { 1.4, 1.45, 1.5, 1.6, 1.75 }, pace = 0.78, taken = 0.8, speed = 5,
	every = 1.15, wind = 0.36, reach = 46, factor = 1.5, r = { 10, 11, 12.5, 14, 16 }, burst = 22 }

-- Techniques: they stand in for whatever is on E, Q and T while he is in hand ------------------------------------------------
local function flurry(from, every, n, share, extra)
	local list = {}
	for i = 0, n - 1 do
		local x = table.clone(extra)
		x.t, x.share = from + every * i, share
		list[i + 1] = x
	end
	return list
end
local function join(...)
	local out = {}
	for _, l in ipairs({ ... }) do
		for _, x in ipairs(l) do
			table.insert(out, x)
		end
	end
	return out
end
local C = {}
for i, f in ipairs(V.Forms) do
	C[i] = { f.c1, f.c2 }
end
V.Skills = {
	{ E = { id = "cd_thrust", name = "Drowning Thrust", desc = "Crouch, then run them through with the whole sword", colors = C[1], style = "abyss", voice = "boulder_crash", cooldown = 5, charge = 0.24, factor = 4.2, dash = 24, time = 0.9,
		hits = { { t = 0.05, share = 0.6, line = 12, w = 10, back = 24, stun = 0.4 }, { t = 0.26, share = 0.4, front = 8, r = 11, knock = 6 } } } },
	{ E = { id = "cd_undertow", name = "Undertow", desc = "A thrust, and the abyss breaks open along its path", colors = C[2], style = "abyss", voice = "void_rift", cooldown = 6, charge = 0.26, factor = 7, dash = 20, time = 1.3,
			hits = join({ { t = 0.05, share = 0.4, line = 12, w = 10, back = 20, stun = 0.4 } }, flurry(0.34, 0.09, 4, 0.15, { line = 14, w = 12, back = 22, launch = 6 })) },
		Q = { id = "cd_mire", name = "Mire Sling", desc = "Scoop up the black mire and hurl it. It holds whatever it touches", colors = C[2], style = "abyss", voice = "inferno_tide", big = true, cooldown = 10, charge = 0.42, factor = 9.5, time = 1.9, aim = "point", maxRange = 48,
			hits = join({ { t = 0.42, share = 0.4, r = 15, launch = 5, stun = 1 } }, flurry(0.66, 0.16, 4, 0.06, { r = 17, stun = 0.5 }), { { t = 1.36, share = 0.36, r = 19, launch = 10, knock = 6 } }) } },
	{ E = { id = "cd_falling", name = "Falling Tide", desc = "Three somersaults, three slams, each one further", colors = C[3], style = "abyss", voice = "boulder_crash", big = true, cooldown = 7, charge = 0.2, factor = 10, dash = 16, time = 1.8,
			hits = { { t = 0.24, share = 0.26, r = 15, launch = 4 }, { t = 0.74, share = 0.3, r = 17, launch = 5 }, { t = 1.26, share = 0.44, r = 21, launch = 9, knock = 9 } } },
		Q = { id = "cd_wave", name = "Black Tide", desc = "Cut the sea open. The wave takes everything ahead of you", colors = C[3], style = "abyss", voice = "tsunami_wave", big = true, cooldown = 11, charge = 0.5, factor = 14, time = 2.1,
			hits = join(flurry(0.14, 0.13, 6, 0.09, { line = 60, w = 26, knock = 6 }), { { t = 1.05, share = 0.46, front = 48, r = 26, launch = 12, knock = 12 } }) },
		T = { id = "cd_kneel", name = "Kneel and Rise", desc = "Kneel, drink the abyss, and let it all out at once. Heals 30%", colors = C[3], style = "abyss", voice = "heaven_repulsion", big = true, cooldown = 14, charge = 0.95, factor = 16, time = 2.1, heal = 0.3,
			hits = { { t = 0.04, share = 0.6, r = 30, launch = 12, knock = 14 }, { t = 0.36, share = 0.22, r = 36, knock = 5 }, { t = 0.72, share = 0.18, r = 40, knock = 5 } } } },
	{ E = { id = "cd_moonwake", name = "Moonwake", desc = "Two crossing cuts leave the moon's path on the water", colors = C[4], style = "abyss", voice = "heaven_bolt", big = true, cooldown = 7, charge = 0.3, factor = 16, dash = 14, time = 1.6,
			hits = { { t = 0.05, share = 0.25, cone = 120, range = 30 }, { t = 0.3, share = 0.25, cone = 120, range = 32 }, { t = 0.72, share = 0.5, line = 66, w = 18, launch = 8, knock = 10 } } },
		Q = { id = "cd_moon", name = "The Drowned Moon", desc = "Call the moon up from under the floor. It drags everything in, then bursts", colors = C[4], style = "abyss", voice = "gravity_star", big = true, cooldown = 13, charge = 0.6, factor = 20, time = 2.9, aim = "point", maxRange = 56,
			hits = join(flurry(0.4, 0.17, 7, 0.05, { r = 28, pull = 7, stun = 0.4 }), { { t = 1.85, share = 0.65, r = 32, launch = 14, knock = 14 } }) },
		T = { id = "cd_relent", name = "Relentless", desc = "Leap after leap after leap. Nobody gets up in between", colors = C[4], style = "abyss", voice = "boulder_crash", big = true, cooldown = 16, charge = 0.34, factor = 24, time = 3.4, aim = "point", maxRange = 44,
			hits = { { t = 0.3, share = 0.12, r = 22, stun = 0.6 }, { t = 0.74, share = 0.13, r = 22, stun = 0.6 }, { t = 1.16, share = 0.14, r = 23, stun = 0.6 }, { t = 1.56, share = 0.15, r = 24, stun = 0.6 }, { t = 2.4, share = 0.46, r = 32, launch = 14, knock = 12 } } } },
	{ E = { id = "cd_horizon", name = "Black Horizon", desc = "One cut. The sea comes in through it", colors = C[5], style = "abyss", voice = "void_rift", big = true, cooldown = 8, charge = 0.46, factor = 28, time = 1.9,
			hits = { { t = 0.05, share = 0.45, cone = 110, range = 60, stun = 0.7 }, { t = 0.62, share = 0.55, cone = 110, range = 68, knock = 16, launch = 10 } } },
		Q = { id = "cd_seven", name = "Seven Drowned Blades", desc = "The swords of the seven who went down with him", colors = C[5], style = "abyss", voice = "rising_spires", big = true, cooldown = 14, charge = 0.6, factor = 36, time = 3, aim = "point", maxRange = 60,
			hits = join(flurry(0.16, 0.13, 7, 0.055, { r = 27, stun = 0.7 }), { { t = 1.7, share = 0.615, r = 31, launch = 15, knock = 8 } }) },
		T = { id = "cd_hollow", name = "The Hollow Sea", desc = "The floor is gone. There is only water, and something in it. Heals 40%", colors = C[5], style = "abyss", voice = "heaven_repulsion", big = true, cooldown = 20, charge = 0.9, factor = 48, time = 3.9, heal = 0.4,
			hits = join(flurry(0.3, 0.22, 9, 0.035, { r = 40, pull = 6, stun = 0.5 }), { { t = 2.6, share = 0.685, r = 44, launch = 18, knock = 20 } }) } },
}
V.SkillList = {}
for i, set in ipairs(V.Skills) do
	for _, slot in ipairs({ "E", "Q", "T" }) do
		local t = set[slot]
		if t then
			t.slot, t.form, t.source, t.element = slot, i, "own", "eye"
			t.c1, t.c2 = t.colors[1], t.colors[2]
			table.insert(V.SkillList, t)
		end
	end
end

-- Ultimates: one leap, told five times, each time from higher up (solo: they end in their own way) ------------------------------
local function hits(...)
	local list = {}
	for _, x in ipairs({ ... }) do
		for i = 0, (x.n or 1) - 1 do
			table.insert(list, { t = x.t + (x.step or 0) * i, share = x.share, r = x.r, line = x.line, w = x.w, pull = x.pull, knock = x.knock, launch = x.launch })
		end
	end
	return list
end
V.Ults = {
	{ name = "Abyssal Leap", tag = "He was only resting.", reach = 26, radius = 24, time = 3.4, cam = { 10, 8, 34, 10 },
		hits = hits({ t = 2.3, share = 0.75, r = 26, knock = 12, launch = 12 }, { t = 2.62, share = 0.25, r = 32, knock = 6 }) },
	{ name = "Undertow", tag = "Down. All the way down.", reach = 26, radius = 30, time = 4.4, cam = { 12, 12, 42, 14 },
		hits = hits({ t = 1.95, share = 0.35, r = 28, launch = 14 }, { t = 3.3, share = 0.5, r = 34, knock = 12, launch = 12 }, { t = 3.62, share = 0.15, r = 40, knock = 6 }) },
	{ name = "The Black Tide", tag = "Hear it? That is the sea, coming to fetch you.", reach = 34, radius = 36, time = 5.8, cam = { 12, 14, 48, 16 },
		hits = hits({ t = 3.05, share = 0.4, r = 38, launch = 8 }, { t = 3.5, step = 0.16, n = 6, share = 0.03, r = 46, pull = 4 }, { t = 4.7, share = 0.42, r = 52, knock = 16, launch = 14 }) },
	{ name = "The Drowned Moon", tag = "I found it. Look up.", reach = 34, radius = 42, time = 6.8, cam = { 14, 16, 54, 18 },
		hits = hits({ t = 2.2, step = 0.18, n = 8, share = 0.025, r = 48, pull = 5 }, { t = 4.4, share = 0.34, r = 52, launch = 6 }, { t = 5.35, share = 0.46, r = 58, knock = 18, launch = 16 }) },
	{ name = "The Sea Above", tag = "No sky. No shore. Only me.", reach = 36, radius = 54, time = 8.6, cam = { 16, 20, 62, 22 },
		hits = hits({ t = 2.7, step = 0.17, n = 8, share = 0.02, r = 60, pull = 6 }, { t = 5.9, share = 0.3, r = 66, launch = 6 }, { t = 6.9, share = 0.54, r = 74, knock = 26, launch = 20 }) },
}
for i, u in ipairs(V.Ults) do
	u.solo, u.form = true, i
end

return V
