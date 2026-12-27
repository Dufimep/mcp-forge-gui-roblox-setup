-- ReplicatedStorage.Shared.Salvation (ModuleScript)
-- Forgotten Salvation: a traveller who walked out of the last hour of a world nobody remembers, and has been mending clocks
-- ever since. He fights with a sword that is four weapons, one after the other: a sword, a parted blade, a pair of great
-- shears, a spear. He stops time, and when his own bar is full he steps out of it altogether (Time Over).
-- Given by hand only (own = true): in no banner and no shop. Whoever carries him wears his clothes (dress: one per form).
local rgb = Color3.fromRGB
local V = { id = "salvation", walks = true, dress = true }

-- What an evolution changes of the guardian's entry: see Shared.Varekh. sword: how long the weapon is in his bearer's hand
V.Forms = {
	{ look = "salvation1", title = "The Eyes of Time", fx = "time", voice = "chrono", c1 = rgb(226, 236, 255), c2 = rgb(72, 118, 255), height = 9.5, scale = 1.6, might = 1, sword = 6.4,
		gain = "The second hand waits for him" },
	{ look = "salvation2", title = "The Broken Hour", fx = "time", voice = "crimson", c1 = rgb(214, 228, 255), c2 = rgb(56, 104, 255), height = 12, scale = 3, might = 1.35, sword = 6.8,
		gain = "An hour is missing, and it cuts" },
	{ look = "salvation3", title = "The Keeper of Roads", fx = "time", voice = "prism", c1 = rgb(255, 236, 186), c2 = rgb(64, 122, 255), height = 15, scale = 5, might = 1.9, sword = 7.2,
		gain = "Every road he walked turns behind him" },
	{ look = "salvation4", title = "The Last Meridian", fx = "time", voice = "lunar", c1 = rgb(255, 232, 168), c2 = rgb(96, 108, 255), height = 19, scale = 9, might = 2.8, sword = 7.6,
		gain = "Noon and midnight stand on his shoulders" },
	{ look = "salvation5", title = "Forgotten Salvation", fx = "time", voice = "eclipse", c1 = rgb(255, 226, 140), c2 = rgb(132, 84, 255), height = 25, scale = 16, might = 4.2, sword = 8,
		gain = "He remembers. All clocks strike at once" },
}
V.Names = {}
for i, f in ipairs(V.Forms) do
	f.form, f.weapon, f.walks, f.dress, f.beside = i, "hourblade", true, true, true -- beside: he fights at your side, not over your head
	V.Names[i] = f.title
end

-- What an awakening brings: { what kind of thing, its name, its picture (see Icons) }
V.News = {
	{ { "THREE SKILLS", "Time Break, Eclipse, Leap", { "slash", "ring" } }, { "ULTIMATE", "Black Hour", { "disk", "glow" } }, { "AT A FULL BAR", "Time Over", { "seal", "rays" } }, { "OUTFIT", "The Wanderer's Hood", { "leaf", "smoke" } } },
	{ { "NEW SKILL", "Stolen Second", { "vortex", "star" } }, { "NEW COMBO", "The Second Hand", { "crescent", "slash" } }, { "OUTFIT", "The Split Coat", { "leaf", "smoke" } } },
	{ { "NEW PASSIVE", "Second Chance", { "gleam", "ring" } }, { "NEW COMBO", "Five Roads", { "crescent", "slash" } }, { "OUTFIT", "The Keeper's Mantle", { "leaf", "smoke" } } },
	{ { "NEW COMBO", "Twelve Strikes", { "crescent", "slash" } }, { "TIME OVER", "14 seconds, damage x1.22", { "seal", "rays" } }, { "OUTFIT", "Robe of the Meridian", { "leaf", "smoke" } } },
	{ { "LAST COMBO", "Every Hour at Once", { "crescent", "slash" } }, { "TIME OVER", "16 seconds, damage x1.28", { "seal", "rays" } }, { "OUTFIT", "The Cloak of All Clocks", { "leaf", "smoke" } } },
}

-- Strikes ---------------------------------------------------------------------------------------------------------------
-- mode: what the weapon is during that step. 1 sword, 2 parted blade, 3 great shears, 4 spear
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
local function step(n, cd, act, mode, hits, k)
	return { n = n, cd = cd, act = act, mode = mode, hits = hits, k = k or 1 }
end
V.Strikes = {
	{ -- each hand of the clock has its turn
		step("First Hand", 0.42, "cut", 1, { h(0.08, 1, { cone = 112, range = 17 }) }),
		step("Parted Minute", 0.46, "part", 2, { h(0.08, 0.5, { cone = 116, range = 17 }), h(0.18, 0.5, { cone = 116, range = 18 }) }),
		step("Great Shears", 0.56, "snip", 3, { h(0.18, 1, { line = 24, w = 9, stun = 0.25, knock = 2 }) }, 1.2),
		step("Long Hand", 0.6, "lance", 4, { h(0.14, 1, { line = 34, w = 8, knock = 6 }) }, 1.35),
	},
	{ -- he does not stop between them any more
		step("Second Hand", 0.4, "svrise", 1, { h(0.08, 1, { cone = 116, range = 18.5, launch = 5 }) }),
		step("Twofold Turn", 0.52, "svwheel", 2, { h(0.08, 0.5, { r = 17 }), h(0.24, 0.5, { r = 18.5 }) }, 1.1),
		step("Closing Time", 0.58, "shear", 3, { h(0.24, 1, { front = 11, r = 14, stun = 0.3, launch = 4 }) }, 1.25),
		step("Noon Lance", 0.62, "lance", 4, { h(0.12, 0.6, { line = 38, w = 8.5 }), h(0.24, 0.4, { line = 44, w = 9.5, knock = 7 }) }, 1.35),
	},
	{ -- a road for every blade
		step("First Road", 0.38, "cut", 1, { h(0.07, 1, { cone = 120, range = 20 }) }),
		step("Forked Road", 0.44, "part", 2, { h(0.07, 0.5, { cone = 120, range = 20 }), h(0.16, 0.5, { line = 34, w = 11 }) }),
		step("Cut Short", 0.54, "snip", 3, { h(0.17, 1, { line = 32, w = 11, stun = 0.35, knock = 3 }) }, 1.15),
		step("Round the Dial", 0.6, "sweep", 4, many(3, 0.1, 0.1, 1 / 3, function(i) return { r = 19 + i * 1.6 } end), 1.25),
		step("High Noon", 0.86, "vault", 4, { h(0.38, 0.65, { front = 15, r = 17, launch = 9 }), h(0.52, 0.35, { front = 18, r = 22, knock = 6 }) }, 1.6),
	},
	{ -- north and south at once
		step("Meridian", 0.38, "svrise", 1, { h(0.06, 0.6, { cone = 124, range = 22, launch = 5 }), h(0.17, 0.4, { line = 42, w = 10 }) }),
		step("Both Halves", 0.54, "svwheel", 2, many(4, 0.06, 0.09, 0.25, function(i) return { r = 19 + i * 1.4 } end), 1.15),
		step("Severance", 0.56, "shear", 3, { h(0.22, 0.6, { front = 13, r = 17, stun = 0.4 }), h(0.34, 0.4, { line = 44, w = 13, knock = 4 }) }, 1.25),
		step("Hour Lance", 0.5, "lance", 4, { h(0.1, 0.55, { line = 46, w = 10 }), h(0.21, 0.45, { line = 54, w = 12, knock = 7 }) }, 1.2),
		step("Twelve Strikes", 1, "dance", 1, many(6, 0.08, 0.09, 0.1, function() return { front = 9, r = 18, stun = 0.2 } end), 1.6),
	},
	{ -- all the clocks at once
		step("The First Hour", 0.36, "cut", 1, { h(0.05, 0.6, { cone = 130, range = 25 }), h(0.14, 0.4, { line = 50, w = 11 }) }),
		step("The Parted Hour", 0.42, "part", 2, { h(0.05, 0.35, { cone = 130, range = 25 }), h(0.13, 0.35, { cone = 130, range = 27 }), h(0.22, 0.3, { line = 52, w = 14 }) }, 1.05),
		step("The Severed Hour", 0.56, "shear", 3, { h(0.22, 0.6, { front = 14, r = 20, stun = 0.4 }), h(0.34, 0.4, { line = 56, w = 15, knock = 4 }) }, 1.2),
		step("The Long Hour", 0.58, "sweep", 4, many(4, 0.08, 0.09, 0.25, function(i) return { r = 22 + i * 2 } end), 1.25),
		step("The Fallen Hour", 0.84, "vault", 4, { h(0.36, 0.6, { front = 17, r = 22, launch = 10 }), h(0.5, 0.4, { front = 20, r = 28, knock = 7 }) }, 1.45),
		step("The Last Hour", 1.2, "dance", 1, many(8, 0.07, 0.08, 0.065, function() return { front = 10, r = 22, stun = 0.2 } end), 1.9),
	},
}
-- the last blow of a dance is the one that counts
table.insert(V.Strikes[4][5].hits, h(0.76, 0.4, { front = 12, r = 25, launch = 10, knock = 8 }))
table.insert(V.Strikes[5][6].hits, h(0.88, 0.48, { front = 14, r = 32, launch = 13, knock = 10 }))

-- Time Over (X, passive 1) --------------------------------------------------------------------------------------------------
-- The ultimate bar has two halves. half: what the plain ultimate costs. With the whole bar full he steps out of time: for so
-- many seconds the three skills are what they were meant to be, and R spends all that is left on the greater ultimate.
V.Over = { name = "Time Over", half = 50, seconds = { 11, 12, 13, 14, 16 }, damage = { 1.12, 1.15, 1.18, 1.22, 1.28 }, pace = 0.86, taken = 0.85, speed = 6, burst = 24, form = 1 }
-- Second Chance (passive 2): the blow that would fell his bearer never happened. form: from which evolution on
V.Undo = { name = "Second Chance", form = 3, cooldown = 75, heal = 0.45, still = 1.5, safe = 2 }

-- Techniques: they stand in for whatever is on E, Q, T (and G) while he is in hand ---------------------------------------------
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
local F = {
	E = { 4, 6.5, 10, 14.5, 22 }, Q = { 6, 9.5, 14, 20, 31 }, T = { 8, 12, 18, 26, 40 }, G = { 0, 2, 3, 4.5, 7 },
	wide = { 1, 1.12, 1.26, 1.42, 1.62 },
}
V.Skills, V.Skills2, V.SkillList = {}, {}, {}
for i, form in ipairs(V.Forms) do
	local w = F.wide[i]
	local function tech(slot, over, t)
		t.id ..= i
		t.slot, t.form, t.source, t.element, t.style, t.big, t.over = slot, i, "own", "eye", "time", true, over
		t.colors = { form.c1, form.c2 }
		t.c1, t.c2 = form.c1, form.c2
		table.insert(V.SkillList, t)
		return t
	end
	V.Skills[i] = {
		E = tech("E", false, { id = "sv_break", show = "break", name = "Time Break", short = "Break", desc = "The clock stops. A thousand cuts later, it goes on", voice = "shatter", cooldown = 7, charge = 0.5, factor = F.E[i], time = 2.5, hold = 2.3, safe = 2.3,
			hits = join({ { t = 0.03, share = 0.04, front = 13, r = 19 * w, stun = 2.3 } }, flurry(0.35, 0.075, 13, 0.04, { front = 13, r = 19 * w, stun = 0.8 }), { { t = 1.78, share = 0.44, front = 13, r = 22 * w, launch = 11, knock = 8 } }) }),
		Q = tech("Q", false, { id = "sv_rain", show = "rain", name = "The Rain of Eclipse", short = "Rain", desc = "The sky breaks like glass, and every weapon it ever hid comes down", voice = "rising_spires", cooldown = 11, charge = 0.62, factor = F.Q[i], time = 3, hold = 1.1, aim = "point", maxRange = 50,
			hits = join(flurry(0.56, 0.11, 12, 0.045, { r = 17 * w, stun = 0.4 }), { { t = 2.12, share = 0.46, r = 22 * w, launch = 12, knock = 9 } }) }),
		T = tech("T", false, { id = "sv_leap", show = "leap", name = "Leap of Faith", short = "Leap", desc = "Up, and down again with everything. The ground opens every way there is", voice = "boulder_crash", cooldown = 14, charge = 0.34, factor = F.T[i], time = 2.4, hold = 1.7, safe = 1.8, aim = "point", maxRange = 44, leap = { 0.14, 0.96 },
			hits = { { t = 1.02, share = 0.62, r = 20 * w, launch = 13, knock = 6, stun = 0.6 }, { t = 1.2, share = 0.23, r = 29 * w, knock = 6 }, { t = 1.42, share = 0.15, r = 36 * w, knock = 8 } } }),
		G = i >= 2 and tech("G", false, { id = "sv_second", show = "second", name = "Stolen Second", short = "Second", desc = "Take one second from everyone around you, and keep it. Heals 25%", voice = "gather", cooldown = 18, charge = 0.3, factor = F.G[i], time = 1.7, heal = 0.25,
			hits = { { t = 0.05, share = 0.4, r = 26 * w, stun = 2.6 }, { t = 0.5, share = 0.6, r = 30 * w, pull = 5, stun = 2 } } }) or nil,
	}
	V.Skills2[i] = {
		E = tech("E", true, { id = "sv_reality", show = "reality", name = "Reality Break", short = "Reality", desc = "He rises before the great clock, and cuts what everything is written on", voice = "void_rift", cooldown = 5, charge = 0.7, factor = F.E[i] * 1.75, time = 3.1, hold = 2.8, safe = 3,
			hits = { { t = 0.1, share = 0.13, r = 30 * w, stun = 1 }, { t = 0.5, share = 0.14, r = 32 * w, stun = 1 }, { t = 0.9, share = 0.15, r = 34 * w, stun = 1.6 }, { t = 1.95, share = 0.58, r = 40 * w, launch = 14, knock = 12 } } }),
		Q = tech("Q", true, { id = "sv_over", show = "sky", name = "The Eclipse Over Us", short = "Eclipse", desc = "The sky opens, and what circled up there for ages comes home", voice = "tsunami_wave", cooldown = 7, charge = 0.8, factor = F.Q[i] * 1.75, time = 4.2, hold = 2, safe = 2.2, aim = "point", maxRange = 60,
			hits = join(flurry(0.62, 0.17, 12, 0.04, { r = 24 * w, stun = 0.4, launch = 2 }), { { t = 3.05, share = 0.52, r = 34 * w, launch = 16, knock = 13 } }) }),
		T = tech("T", true, { id = "sv_ourselves", show = "ourselves", name = "Leap Into Ourselves", short = "Ourselves", desc = "Every light he ever carried, gathered in one blade, drawn from the ground to the sky", voice = "heaven_bolt", cooldown = 8, charge = 1.35, factor = F.T[i] * 1.75, time = 2.6, hold = 1.6, safe = 2.6,
			hits = { { t = 0.06, share = 0.55, line = 58 * w, w = 15 * w, launch = 18, stun = 0.8 }, { t = 0.42, share = 0.28, line = 70 * w, w = 19 * w, launch = 8 }, { t = 0.85, share = 0.17, line = 78 * w, w = 23 * w, knock = 14 } } }),
		G = V.Skills[i].G,
	}
end
V.Slots = { "E", "Q", "T", "G" }

-- Ultimates. Half a bar: a black hole, and what is left of it. In Time Over: another world, and this one. ----------------------
local function hits(...)
	local list = {}
	for _, x in ipairs({ ... }) do
		for i = 0, (x.n or 1) - 1 do
			table.insert(list, { t = x.t + (x.step or 0) * i, share = x.share, r = x.r, pull = x.pull, knock = x.knock, launch = x.launch })
		end
	end
	return list
end
V.Ults, V.Ults2 = {}, {}
for i = 1, 5 do
	local w = F.wide[i]
	V.Ults[i] = { name = "Black Hour", tag = "Even light runs out of time.", reach = 30, radius = 30 * w, time = 6.4, cam = { 12, 14, 48, 16 }, solo = true, form = i, k = 0.62,
		hits = hits({ t = 1.9, step = 0.2, n = 9, share = 0.03, r = 34 * w, pull = 7 }, { t = 4.15, share = 0.5, r = 38 * w, launch = 14, knock = 12 }, { t = 5.25, share = 0.23, r = 44 * w, knock = 10 }) }
	V.Ults2[i] = { name = "Two Worlds, One Hour", tag = "I will not forget you again.", reach = 32, radius = 40 * w, time = 8.6, cam = { 16, 20, 62, 22 }, solo = true, form = i, k = 1.3, over = true,
		hits = hits({ t = 2.6, step = 0.3, n = 8, share = 0.02, r = 44 * w, pull = 3 }, { t = 5.6, share = 0.44, r = 50 * w, launch = 16 }, { t = 7, share = 0.4, r = 60 * w, knock = 22, launch = 18 }) }
end

return V
