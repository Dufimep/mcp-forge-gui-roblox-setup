-- ReplicatedStorage.Shared.Varekh (ModuleScript)
-- Varekh, the Last Halo: a god that fell and climbs back. Its five evolutions are five different fighters: each has a
-- body, colours, a weapon, strikes, techniques and an ultimate of its own. It belongs to the owner of the game alone
-- (own = true): it is in no banner and no shop, and the server hands it to nobody else.
-- Read through Config (Config.Form, Config.UltOf) and Moves (Moves.Strike, Moves.Skill).
local rgb = Color3.fromRGB
local V = { id = "varekh" }

-- What an evolution changes of the guardian's entry. look: its figure and the name of its moves; voice: whose sounds
-- it borrows; height: of the figure behind its bearer; scale: its Chi, against the strongest guardian of the path;
-- might: its techniques and its ultimate, against a guardian of the Gate
V.Forms = {
	{ look = "varekh1", title = "Nameless Shade", weapon = "shade", fx = "void", voice = "reaper", c1 = rgb(168, 176, 218), c2 = rgb(74, 72, 104), height = 8.5, scale = 1.6, might = 1,
		gain = "A shadow that remembers nothing" },
	{ look = "varekh2", title = "Halo of Ash", weapon = "halo", fx = "void", voice = "prism", c1 = rgb(255, 214, 244), c2 = rgb(255, 28, 150), height = 11, scale = 3, might = 1.35,
		gain = "Its broken halo burns again" },
	{ look = "varekh3", title = "Ember Bearer", weapon = "bearer", fx = "fire", voice = "solar", c1 = rgb(255, 190, 84), c2 = rgb(255, 70, 14), height = 14, scale = 5, might = 1.9,
		gain = "It holds a dying sun in one hand" },
	{ look = "varekh4", title = "Crimson Vow", weapon = "vowblade", fx = "blood", voice = "asura", c1 = rgb(255, 84, 72), c2 = rgb(196, 0, 26), height = 18, scale = 9, might = 2.8,
		gain = "Two wings, and the blade it swore on" },
	{ look = "varekh5", title = "God of the Last Dawn", weapon = "dawnblade", fx = "eclipse", voice = "eclipse", c1 = rgb(255, 214, 120), c2 = rgb(255, 40, 60), height = 24, scale = 16, might = 4.2,
		gain = "The halo is whole. Heaven kneels" },
}
V.Names = {}
for i, f in ipairs(V.Forms) do
	f.form = i
	V.Names[i] = f.title
end

-- Strikes: how each evolution fights ----------------------------------------------------------------------------------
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
	{ -- bare claws out of the dark
		step("Cold Hand", 0.34, "claw", { h(0, 1, { cone = 80, range = 14 }) }),
		step("Second Hand", 0.34, "slashL", { h(0, 1, { cone = 80, range = 14.5 }) }),
		step("Both Hands", 0.52, "cross", { h(0.08, 0.5, { cone = 90, range = 15 }), h(0.16, 0.5, { cone = 90, range = 15.5 }) }, 1.2),
	},
	{ -- the halo cuts, the thorns answer
		step("Ash Arc", 0.32, "slashR", { h(0, 1, { cone = 90, range = 16 }) }),
		step("Thorn Kiss", 0.34, "palm", { h(0.1, 1, { front = 12, r = 9.5 }) }),
		step("Halo Wheel", 0.46, "spin", { h(0.05, 0.5, { r = 15 }), h(0.2, 0.5, { r = 16 }) }, 1.15),
		step("Briar Line", 0.7, "raise1", many(4, 0.12, 0.08, 1 / 4, function(i) return { front = 8 + i * 8, r = 8.5, launch = 3 } end), 1.4),
	},
	{ -- fire on a thread
		step("Thread Lash", 0.32, "slashR", { h(0, 1, { cone = 74, range = 19 }) }),
		step("Thread Return", 0.32, "slashL", { h(0, 1, { cone = 74, range = 20 }) }),
		step("Ember Palm", 0.44, "palm", { h(0.12, 1, { front = 13, r = 12, knock = 3 }) }, 1.15),
		step("Burning Wing", 0.52, "fan", many(3, 0.05, 0.1, 1 / 3, function(i) return { cone = 86, range = 20 + i * 2 } end), 1.2),
		step("Small Sun", 0.86, "raise1", { h(0.12, 0.25, { front = 16, r = 15, pull = 8 }), h(0.46, 0.75, { front = 16, r = 18, launch = 7, knock = 5 }) }, 1.55),
	},
	{ -- the great blade
		step("Oath", 0.36, "slashR", { h(0.02, 1, { cone = 106, range = 20 }) }),
		step("Broken Oath", 0.4, "slashL", { h(0.02, 0.5, { cone = 106, range = 20.5 }), h(0.14, 0.5, { cone = 106, range = 21 }) }),
		step("Red Thrust", 0.42, "thrust", { h(0.06, 1, { line = 34, w = 7, knock = 4 }) }, 1.15),
		step("Coat of Ruin", 0.54, "spin", many(3, 0.05, 0.1, 1 / 3, function(i) return { r = 17 + i * 1.5 } end), 1.2),
		step("Executioner", 0.96, "smash", { h(0.3, 0.7, { line = 40, w = 11, launch = 7, knock = 5 }), h(0.48, 0.3, { line = 46, w = 13, launch = 4 }) }, 1.6),
	},
	{ -- a god does not hurry, and does not miss
		step("Word of Dawn", 0.34, "slashR", { h(0, 0.6, { cone = 116, range = 24 }), h(0.1, 0.4, { line = 44, w = 9 }) }),
		step("Word of Dusk", 0.36, "slashL", { h(0, 0.6, { cone = 116, range = 24.5 }), h(0.1, 0.4, { line = 46, w = 9 }) }),
		step("Six Verdicts", 0.56, "raise1", many(6, 0.06, 0.055, 1 / 6, function(i) return { front = 12 + (i % 3) * 8, r = 12, launch = 2 } end), 1.2),
		step("Wheel of Heaven", 0.56, "spin", many(4, 0.05, 0.09, 1 / 4, function(i) return { r = 20 + i * 2 } end), 1.2),
		step("Dawn", 1.1, "smash", { h(0.1, 0.15, { front = 20, r = 26, pull = 10 }), h(0.5, 0.85, { front = 20, r = 28, launch = 10, knock = 8 }) }, 1.7),
	},
}

-- Techniques ---------------------------------------------------------------------------------------------------------------
-- They stand in for whatever is on E, Q and T while this guardian is in hand; what was equipped there stays as it is.
-- Entries follow Shared.Techniques. voice: the sound it borrows; style: the element of its landing; heal: the share of
-- its bearer's health that comes back when it lands on somebody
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
local GREY, ASH = { rgb(236, 240, 255), rgb(84, 80, 120) }, { rgb(255, 214, 244), rgb(255, 28, 150) }
local EMBER, VOW, DAWN = { rgb(255, 190, 84), rgb(255, 70, 14) }, { rgb(255, 84, 72), rgb(196, 0, 26) }, { rgb(255, 214, 120), rgb(255, 40, 60) }
V.Skills = {
	{ E = { id = "vk_step", name = "Shade Step", desc = "Slip through your foe; three cold cuts follow you", colors = GREY, style = "void", voice = "log_swap", cooldown = 5, charge = 0.16, factor = 4.2, dash = 22, time = 0.8,
		hits = flurry(0.06, 0.12, 3, 1 / 3, { line = 9, w = 9, back = 22, stun = 0.2 }) } },
	{ E = { id = "vk_halo", name = "Halo Throw", desc = "The spiked halo flies out, grinds, and comes home", colors = ASH, style = "bolt", voice = "gale_star", cooldown = 6, charge = 0.3, factor = 7, time = 1.5,
			hits = join(flurry(0.12, 0.1, 3, 0.12, { line = 40, w = 8 }), { { t = 0.62, share = 0.3, r = 13, front = 40, pull = 3 } }, flurry(0.9, 0.11, 2, 0.17, { line = 40, w = 9, pull = 4 })) },
		Q = { id = "vk_thorns", name = "Black Thorns", desc = "Curved thorns of light burst up in a ring and close like a jaw", colors = ASH, style = "bolt", voice = "rising_spires", big = true, cooldown = 10, charge = 0.45, factor = 9.5, time = 1.9, aim = "point", maxRange = 46,
			hits = join(flurry(0.12, 0.1, 4, 0.08, { r = 19, stun = 0.5 }), { { t = 0.98, share = 0.68, r = 20, launch = 13, knock = 3 } }) } },
	{ E = { id = "vk_thread", name = "Ember Threads", desc = "Ten burning threads lash out, wrap, and pull everything to you", colors = EMBER, style = "fire", voice = "flame_dragon", cooldown = 6, charge = 0.24, factor = 10, time = 1.1,
			hits = join(flurry(0.08, 0.1, 4, 0.14, { cone = 60, range = 36, pull = 7 }), { { t = 0.62, share = 0.44, r = 17, front = 11, launch = 6, knock = 8 } }) },
		Q = { id = "vk_sun", name = "Sun in the Palm", desc = "Throw a small dying sun; it swallows the light and gives it back", colors = EMBER, style = "fire", voice = "gravity_star", big = true, cooldown = 11, charge = 0.55, factor = 14, time = 2.3, aim = "point", maxRange = 52,
			hits = join(flurry(0.36, 0.17, 5, 0.06, { r = 20, pull = 6, stun = 0.4 }), { { t = 1.4, share = 0.7, r = 25, launch = 12, knock = 14 } }) },
		T = { id = "vk_wing", name = "Broken Wing", desc = "One great wing opens; its feathers are knives", colors = EMBER, style = "fire", voice = "crimson_overdrive", big = true, cooldown = 14, charge = 0.4, factor = 16, time = 1.9,
			hits = join(flurry(0.22, 0.09, 10, 0.06, { cone = 58, range = 48 }), { { t = 1.28, share = 0.4, cone = 72, range = 52, knock = 12, launch = 6 } }) } },
	{ E = { id = "vk_lance", name = "Blood Lance", desc = "One thrust, and a hundred more behind it", colors = VOW, style = "blood", voice = "hundred_palm", cooldown = 7, charge = 0.34, factor = 16, dash = 12, time = 1.3,
			hits = join(flurry(0.06, 0.07, 8, 0.055, { line = 42, w = 11, stun = 0.2 }), { { t = 0.78, share = 0.56, line = 60, w = 13, knock = 14, launch = 5 } }) },
		Q = { id = "vk_siphon", name = "Crimson Siphon", desc = "Red ribbons drink from every foe around you. Heals 35%", colors = VOW, style = "blood", voice = "eclipse_flame", big = true, cooldown = 13, charge = 0.45, factor = 20, time = 2.2, heal = 0.35,
			hits = join(flurry(0.18, 0.15, 7, 0.07, { r = 30, pull = 5, stun = 0.4 }), { { t = 1.45, share = 0.51, r = 32, knock = 16, launch = 9 } }) },
		T = { id = "vk_mark", name = "Marked for Judgement", desc = "A red sign over every head. Then the blade falls twice", colors = VOW, style = "blood", voice = "void_rift", big = true, cooldown = 16, charge = 0.5, factor = 24, time = 2.2,
			hits = { { t = 0.1, share = 0.08, r = 44, stun = 1.4 }, { t = 0.98, share = 0.36, r = 44, launch = 4 }, { t = 1.3, share = 0.56, r = 44, launch = 10, knock = 8 } } } },
	{ E = { id = "vk_dawn", name = "Dawnbreaker", desc = "A single cut along the horizon", colors = DAWN, style = "eclipse", voice = "heaven_bolt", big = true, cooldown = 8, charge = 0.45, factor = 28, time = 1.7,
			hits = { { t = 0.05, share = 0.55, cone = 100, range = 60, stun = 0.7 }, { t = 0.6, share = 0.45, cone = 100, range = 66, knock = 16, launch = 10 } } },
		Q = { id = "vk_six", name = "Six Swords of Heaven", desc = "Six great swords fall round your foes and pray", colors = DAWN, style = "eclipse", voice = "boulder_crash", big = true, cooldown = 14, charge = 0.6, factor = 36, time = 2.8, aim = "point", maxRange = 60,
			hits = join(flurry(0.14, 0.12, 6, 0.06, { r = 27, stun = 0.7 }), { { t = 1.5, share = 0.64, r = 30, launch = 15, knock = 6 } }) },
		T = { id = "vk_blacksun", name = "Black Sun", desc = "A hole in the day. Nothing leaves it", colors = DAWN, style = "eclipse", voice = "heaven_repulsion", big = true, cooldown = 20, charge = 0.75, factor = 48, time = 3.6, aim = "point", maxRange = 60,
			hits = join(flurry(0.3, 0.2, 9, 0.035, { r = 36, pull = 8, stun = 0.5 }), { { t = 2.42, share = 0.685, r = 40, launch = 16, knock = 22 } }) } },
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

-- Ultimates ----------------------------------------------------------------------------------------------------------------
-- They end in their own way, so the encore of the higher forms stays out of them (solo).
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
	{ name = "Eyes in the Dark", tag = "Something looks back.", reach = 16, radius = 20, time = 2.3, cam = { 10, 8, 30, 8 },
		hits = hits({ t = 0.62, step = 0.14, n = 5, share = 0.08 }, { t = 1.62, share = 0.6, knock = 10, launch = 8 }) },
	{ name = "Ring of Thorns", tag = "Bloom. All of you.", reach = 20, radius = 30, time = 3.3, cam = { 12, 14, 42, 14 },
		hits = hits({ t = 0.5, step = 0.13, n = 6, share = 0.04, pull = 3 }, { t = 2.2, share = 0.76, r = 34, knock = 6, launch = 18 }) },
	{ name = "The Sun He Holds", tag = "It was yours. Burn with it.", reach = 40, radius = 36, time = 5.6, cam = { 12, 14, 48, 16 },
		hits = hits({ t = 1.72, step = 0.13, n = 6, share = 0.04, r = 34, pull = 5 }, { t = 2.86, share = 0.3, r = 46, launch = 4 }, { t = 4.35, share = 0.46, r = 50, knock = 14, launch = 14 }) },
	{ name = "Rain of Ten Thousand Swords", tag = "Count them, if you can.", reach = 26, radius = 42, time = 6.4, cam = { 14, 16, 54, 18 },
		hits = hits({ t = 1.7, step = 0.14, n = 14, share = 0.028 }, { t = 4.25, share = 0.2, r = 50, launch = 4 }, { t = 4.95, share = 0.408, r = 54, knock = 14, launch = 14 }) },
	{ name = "The Last Dawn", tag = "Let there be nothing. Then, light.", reach = 28, radius = 54, time = 8.2, cam = { 16, 20, 62, 22 },
		hits = hits({ t = 2.5, step = 0.16, n = 8, share = 0.02, r = 60, pull = 6 }, { t = 5.5, share = 0.24, r = 64, launch = 5 }, { t = 6.6, share = 0.6, r = 70, knock = 24, launch = 18 }) },
}
for i, u in ipairs(V.Ults) do
	u.solo, u.form = true, i
end

return V
