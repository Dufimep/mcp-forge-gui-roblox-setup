-- ReplicatedStorage.Shared.Sounds (ModuleScript)
-- Every sound and song of the game, mixed from recordings in Roblox's own free library (Pro Sound Effects and
-- APM Music, open to every experience) and a few sounds that ship with the app. Nothing has to be uploaded.
--   Lib    key -> { asset, seconds, where it starts (a clip inside the game's own file) }
--   Fx     name -> layers { key, pitch, volume, at = start later, from = skip into it, len = stop after, big = with echo }
--   Music  place -> songs that take turns        Air  place -> a quiet loop under everything
-- To use a sound of your own: put a Sound with the same name (st_ember, ult_boom, music_hub...) into
-- ReplicatedStorage.Assets.Sounds and it plays instead.
local S = {}

S.Lib = {
	-- blades and air
	swishes = { 9119749822, 1.22 }, shing = { 9119749145, 0.96 }, ching = { 9119752920, 2.43 }, ruler = { 9126284289, 0.63 },
	zoom = { 9126228631, 1.93 }, bys = { 9120703361, 2.57 }, phased = { 9126232612, 4.57 }, blast = { 9120705982, 1.75 },
	sonic = { 9120769331, 5.83 }, tube = { 9126054344, 3.46 }, swoosh = { 9116410978, 2.99 }, flutter = { 9125638716, 5.62 },
	-- fire
	fire1 = { 9114444008, 1.38 }, fire2 = { 9114444328, 1.67 }, fire3 = { 9114440738, 2.56 }, fireball = { 9114428855, 6.95 }, gas = { 9114554766, 4.24 },
	-- lightning
	flash = { 9116273112, 2.97 }, static = { 9114247505, 0.34 }, feedback = { 9126077092, 5.24 }, neon = { 9117065841, 4.76 },
	zapcloud = { 9114323612, 2.66 }, buzzby = { 9114265998, 2.55 }, thunder = { 9120019553, 15.57 },
	-- earth
	rock = { 9118628948, 0.46 }, crumble = { 9118627630, 0.79 }, boulders = { 9113221127, 9.08 }, quake = { 9114224800, 8.55 }, bigrocks = { 9125392715, 6.52 },
	smash = { 9125869797, 1.08 }, shards = { 9125929705, 1.83 }, shale = { 9119049084, 1.38 }, shale2 = { 9119049679, 1.25 }, debris = { 9114221327, 4.34 },
	-- glass and water
	glass = { 9113850618, 2.52 }, splash = { 9120584388, 2.15 }, splash2 = { 9120584650, 2.54 }, slosh = { 9125513679, 3.9 }, plunge = { 9119481909, 2.3 }, bubbles = { 9120311809, 5.39 },
	-- magic
	shimmer = { 9116420445, 5.25 }, ding = { 9126073011, 2.5 }, bellburst = { 9126072433, 1.41 }, spark = { 9119834605, 0.85 }, tings = { 9125594507, 1.97 },
	heaven = { 9125601934, 53.31 }, dread = { 9113122524, 36 }, rise = { 9126062181, 2.97 }, charge = { 9125973984, 1.43 }, dust = { 9116397511, 8.62 },
	-- weight
	boom = { 9114363548, 4.18 }, pressure = { 9117897675, 1.77 }, crack = { 9113964719, 1.48 }, slap = { 9113511616, 1.16 }, wet = { 9113519553, 0.85 },
	wood = { 9120907213, 1.21 }, snapwood = { 9120801707, 1.43 }, metal = { 9116669896, 1.1 }, crash = { 9116546593, 4.1 }, anvil = { 9113134016, 1.15 }, bell = { 9113804436, 18 },
	longquake = { 9114224217, 28 }, starblast = { 9119784120, 18 }, energy = { 9125973257, 1.9 },
	-- voices
	lion = { 9125627810, 6.69 }, lion2 = { 9116295304, 5.74 }, throat = { 9125470501, 2.07 }, creature = { 9113985604, 3.3 }, wolf = { 9120788137, 2.34 },
	wings = { 9114787480, 10.94 }, screech = { 9125474229, 0.92 }, hiss = { 9113991185, 1.39 }, suck = { 9113991970, 1.85 }, snarl = { 9125476001, 2.92 }, whale = { 9113907180, 4.78 },
	-- small things
	buzz = { 9113401879, 0.7 }, switch = { 9114480402, 0.74 },
	-- ship with the app
	tick = { "clickfast.wav", 0.29 }, draw = { "unsheath.wav", 0.73 }, string = { "Rubber band sling shot.wav", 0.86 }, lunge = { "swordlunge.wav", 0.78 }, slash = { "swordslash.wav", 0.65 },
}

local Fx = {
	-- interface
	click = { { "tick", 1, 1 } },
	open = { { "tick", 0.85, 1 } },
	page = { { "tick", 0.8, 1 } },
	tab = { { "tick", 1.1, 1 } },
	card = { { "tick", 1.05, 1 } },
	guard = { { "tick", 0.9, 1 } },
	shut = { { "tick", 0.75, 1 } },
	coin = { { "spark", 1.35, 0.6 } },
	error = { { "buzz", 1, 0.7 } },
	levelup = { { "bellburst", 1.1, 0.7 }, { "tings", 1.3, 0.4, at = 0.08, len = 1 } },
	unlock = { { "ding", 1, 0.8 }, { "tings", 1, 0.6, at = 0.05 } },
	equip = { { "draw", 1, 0.8 }, { "shing", 1, 0.6, at = 0.06 } },
	hatch = { { "bellburst", 0.9, 0.8 }, { "heaven", 1.1, 0.7, len = 2.6, big = true }, { "boom", 1.2, 0.5, len = 1.4 } },
	rebirth = { { "bell", 0.8, 0.9, len = 4, big = true }, { "heaven", 0.9, 0.9, len = 5, big = true }, { "boom", 0.7, 0.9, big = true }, { "rise", 0.8, 0.5 } },
	awakenUp = { { "boom", 0.8, 0.9, big = true }, { "heaven", 1, 0.8, len = 3.6, big = true }, { "gas", 0.8, 0.4, len = 2 }, { "tings", 0.8, 0.5, at = 0.35 } },
	awakenRise = { { "charge", 0.6, 0.6 }, { "rise", 0.9, 0.8 }, { "shimmer", 1, 0.5, len = 2.6 } },
	wave = { { "boom", 1.15, 0.8, len = 1.8 }, { "boom", 1.35, 0.5, at = 0.24, len = 1.4 } },
	ult_ready = { { "charge", 1.1, 0.5 }, { "bellburst", 0.8, 0.7, at = 0.3 } },
	-- the Spirit Gate: it fills, it opens, and once in a long while it roars
	gate_rise = { { "rise", 1.4, 0.8, len = 1.9 }, { "shimmer", 0.8, 0.6, len = 1.8, big = true }, { "charge", 0.6, 0.5, at = 0.3 }, { "energy", 1.1, 0.4, at = 0.8, len = 0.9 } },
	gate_legend = { { "boom", 0.55, 1, len = 2.6, big = true }, { "heaven", 1, 0.9, len = 3.8, big = true }, { "crash", 0.9, 0.4, len = 1.6 }, { "bellburst", 0.8, 0.7, at = 0.1 }, { "tings", 0.8, 0.6, at = 0.2 } },
	-- the breath before a great blow, and the moment the scene opens on it
	-- the Spirit Gate: every turn of the star has its own voice
	wish_dark = { { "dread", 0.8, 0.7, from = 4, len = 2.4 }, { "sonic", 0.6, 0.7, len = 2.4 } },
	wish_gather = { { "charge", 1, 0.6 }, { "shimmer", 0.9, 0.6, len = 1.6 }, { "rise", 1.3, 0.5, len = 1.4 } },
	wish_star = { { "rise", 0.8, 0.8 }, { "swoosh", 0.7, 0.9, len = 2 }, { "shimmer", 0.7, 0.5, len = 2.6, big = true } },
	wish_violet = { { "bellburst", 1.2, 1 }, { "glass", 1.4, 0.4, len = 0.8 }, { "boom", 1.1, 0.6, len = 1 } },
	wish_gold = { { "bellburst", 0.85, 1, big = true }, { "ding", 0.8, 0.8 }, { "heaven", 1.2, 0.7, len = 2.6 }, { "boom", 0.7, 1, len = 1.8, big = true } },
	wish_crown = { { "bell", 0.6, 1, len = 3, big = true }, { "sonic", 0.6, 1, len = 2.4, big = true }, { "boom", 0.5, 1, len = 2.6 }, { "heaven", 0.8, 0.8, len = 3 } },
	riser = { { "rise", 1, 0.8 }, { "suck", 0.6, 0.4 }, { "energy", 0.9, 0.35 } },
	ult_open = { { "boom", 0.5, 1, len = 2.6, big = true }, { "sonic", 0.7, 0.7, len = 2.2 }, { "crash", 0.8, 0.4, len = 1.8 }, { "longquake", 0.9, 0.4, len = 3 } },
	boss_fall = { { "boom", 0.45, 1, len = 3.4, big = true }, { "quake", 0.7, 0.8, len = 3.4 }, { "bell", 0.6, 0.5, len = 4, big = true }, { "longquake", 0.8, 0.5, len = 4 } },
	-- wrath: what he held down, getting out
	wrath_up = { { "charge", 0.55, 0.7 }, { "suck", 0.5, 0.7 }, { "dread", 0.9, 0.8, from = 4, len = 1.2 } },
	wrath_roar = { { "lion", 0.5, 1, len = 3, big = true }, { "creature", 0.45, 0.9, at = 0.03, len = 2.8, big = true }, { "boom", 0.5, 1, len = 2.4, big = true }, { "quake", 0.7, 0.7, len = 2.6 } },
	wrath_beat = { { "boom", 0.42, 0.55, len = 0.5 }, { "boom", 0.38, 0.4, at = 0.17, len = 0.5 } },
	wrath_leap = { { "swoosh", 0.6, 0.8, len = 0.8 }, { "throat", 0.6, 0.35, len = 0.6 } },
	wrath_blow = { { "boom", 0.7, 0.8, len = 1.2 }, { "smash", 0.7, 0.6, len = 0.9 }, { "shing", 0.6, 0.35, len = 0.6 } },
	wrath_end = { { "suck", 0.7, 0.5 }, { "dread", 0.7, 0.5, from = 6, len = 2 } },
	-- where a heavy blow lands, by element: the weight below, the element above, what falls down afterwards
	blow_fire = { { "boom", 0.62, 1, len = 2.2, big = true }, { "gas", 0.9, 0.8, len = 1.6 }, { "fireball", 1, 0.5, at = 0.08, len = 1.6 }, { "starblast", 0.9, 0.3, len = 2 } },
	blow_ice = { { "glass", 0.62, 0.9, len = 1.8, big = true }, { "boom", 0.8, 0.8, len = 1.4 }, { "shards", 0.9, 0.6, at = 0.06 }, { "bellburst", 1.5, 0.25 } },
	blow_bolt = { { "thunder", 1.25, 0.9, len = 2.2, big = true }, { "boom", 0.9, 0.8, len = 1.2 }, { "flash", 1.1, 0.6, len = 0.8 }, { "static", 0.8, 0.6, at = 0.14 } },
	blow_water = { { "plunge", 0.6, 0.9, len = 2.2, big = true }, { "boom", 0.7, 0.7, len = 1.4 }, { "splash", 0.8, 0.6, at = 0.05 }, { "slosh", 0.9, 0.4, at = 0.2, len = 1.4 } },
	blow_earth = { { "boom", 0.55, 1, len = 2.2, big = true }, { "smash", 0.6, 0.8 }, { "bigrocks", 0.9, 0.6, at = 0.08, len = 1.8 }, { "longquake", 1, 0.35, len = 2.4 } },
	blow_wind = { { "sonic", 1.05, 0.9, len = 1.6, big = true }, { "swoosh", 1, 0.7, len = 1.3 }, { "boom", 1, 0.5, len = 0.9 } },
	blow_void = { { "sonic", 0.6, 1, len = 2.4, big = true }, { "boom", 0.5, 0.9, at = 0.16, len = 2 }, { "suck", 0.6, 0.6, len = 0.9 }, { "starblast", 0.7, 0.35, at = 0.16, len = 2.2 } },
	blow_light = { { "boom", 0.75, 0.9, len = 1.6, big = true }, { "bellburst", 0.7, 0.6 }, { "heaven", 1.3, 0.35, len = 1.8 }, { "tings", 0.9, 0.4, at = 0.1 } },
	blow_petal = { { "boom", 1, 0.7, len = 1.2, big = true }, { "swoosh", 1.2, 0.7, len = 1.2 }, { "bellburst", 1.1, 0.5, at = 0.06 } },
	blow_blood = { { "boom", 0.7, 0.9, len = 1.4, big = true }, { "slash", 0.6, 0.8 }, { "wet", 0.7, 0.7 }, { "crash", 1.2, 0.35, len = 0.9 } },
	blow_body = { { "boom", 0.8, 1, len = 1.2, big = true }, { "pressure", 0.7, 0.9 }, { "crack", 0.8, 0.7 } },
	-- the smithy: iron on iron, low and full, never a tinkle
	forge_drop = { { "rock", 0.8, 0.8 }, { "plunge", 0.7, 0.4, at = 0.05, len = 0.7 } },
	forge_bellow = { { "swoosh", 0.55, 0.7, len = 0.7 }, { "gas", 0.7, 0.55, len = 0.8 }, { "fire1", 0.8, 0.5 } },
	forge_chain = { { "metal", 0.6, 0.35, len = 0.6 }, { "wood", 0.7, 0.4, at = 0.12 }, { "metal", 0.5, 0.25, at = 0.4, len = 0.6 } },
	forge_pour = { { "gas", 0.5, 0.6, len = 1.2 }, { "slosh", 0.45, 0.5, len = 1.2 }, { "fire2", 0.6, 0.4, len = 1.2 } },
	forge_spill = { { "fireball", 0.8, 0.7, len = 1.4 }, { "splash", 0.6, 0.5, len = 0.9 }, { "gas", 1, 0.6, len = 1 } },
	forge_hit = { { "anvil", 0.72, 0.8, len = 0.7 }, { "smash", 1.5, 0.35, len = 0.25 }, { "boom", 1.9, 0.6, len = 0.3 } },
	forge_perfect = { { "anvil", 0.8, 1, len = 1 }, { "anvil", 0.4, 0.6, len = 0.9 }, { "boom", 1.4, 0.9, len = 0.5 }, { "smash", 1.2, 0.4, len = 0.3 } },
	forge_last = { { "anvil", 0.6, 1, len = 1.2, big = true }, { "boom", 0.7, 1, len = 1.6, big = true }, { "smash", 0.8, 0.7, len = 0.8 }, { "anvil", 0.32, 0.7, len = 1.1 } },
	forge_miss = { { "wood", 0.6, 0.7 }, { "pressure", 0.8, 0.5, len = 0.4 } },
	forge_quench = { { "plunge", 0.8, 0.9, len = 1.6 }, { "gas", 1.25, 1, len = 2.6 }, { "gas", 0.8, 0.6, at = 0.1, len = 2.8 }, { "bubbles", 0.8, 0.5, at = 0.15, len = 2.2 } },
	forge_rise = { { "rise", 0.7, 0.8, len = 2.4 }, { "charge", 0.5, 0.5 }, { "suck", 0.5, 0.5 } },
	forge_break = { { "snapwood", 0.6, 0.8 }, { "smash", 0.7, 0.9 }, { "shards", 0.6, 0.6, at = 0.04 }, { "metal", 0.5, 0.6, at = 0.42 } },
	forge_plain = { { "boom", 1.2, 0.6, len = 0.9 }, { "draw", 0.9, 0.7, at = 0.04 } },
	forge_fine = { { "boom", 0.8, 0.9, len = 1.4, big = true }, { "draw", 0.8, 0.8, at = 0.05 }, { "heaven", 1, 0.45, len = 2.2, big = true } },
	forge_great = { { "boom", 0.5, 1, len = 2.6, big = true }, { "sonic", 0.7, 0.8, len = 2.2, big = true }, { "heaven", 0.9, 0.8, len = 4, big = true }, { "draw", 0.7, 0.8, at = 0.1 } },
	forge_wonder = { { "boom", 0.42, 1, len = 3.2, big = true }, { "thunder", 0.8, 0.8, len = 3, big = true }, { "heaven", 0.8, 1, len = 6, big = true }, { "bell", 0.5, 0.7, len = 4, big = true }, { "longquake", 0.8, 0.5, len = 3 } },
	-- Forgotten Salvation: a clock with weight in it, steel that is only heard afterwards, glass as large as the sky
	sv_tick = { { "tick", 0.62, 1 }, { "wood", 1.5, 0.6, len = 0.25 }, { "boom", 1.7, 0.45, len = 0.3 } },
	sv_stop = { { "sonic", 0.72, 0.9, len = 1.6, big = true }, { "suck", 0.55, 0.7 }, { "boom", 0.55, 0.9, len = 1.6 }, { "tick", 0.45, 1 } },
	sv_cuts = { { "swishes", 1.1, 0.8, len = 0.5 }, { "slash", 1.2, 0.7 }, { "ruler", 1.3, 0.4 } },
	sv_click = { { "draw", 1.5, 0.7, len = 0.35 }, { "metal", 1.2, 0.7, len = 0.3 }, { "tick", 0.7, 1 }, { "boom", 1.1, 0.5, len = 0.5 } },
	sv_glass = { { "glass", 0.55, 1, len = 2.2, big = true }, { "shards", 0.7, 0.8, at = 0.05 }, { "crash", 0.8, 0.5, len = 1.8 }, { "boom", 0.6, 1, len = 2, big = true } },
	sv_crack = { { "crack", 0.6, 0.9 }, { "shards", 0.6, 0.6, at = 0.12 }, { "snapwood", 0.6, 0.5 }, { "longquake", 1.1, 0.4, len = 1.4 } },
	sv_fall = { { "swoosh", 1.5, 0.6, len = 0.5 }, { "smash", 1, 0.7, len = 0.6 }, { "boom", 1.2, 0.8, len = 0.8 } },
	sv_nova = { { "boom", 0.42, 1, len = 3.4, big = true }, { "sonic", 0.6, 1, len = 2.8, big = true }, { "starblast", 0.8, 0.6, len = 3 }, { "crash", 0.7, 0.5, len = 2 }, { "longquake", 0.9, 0.5, len = 3 } },
	sv_leap = { { "sonic", 1.2, 0.8, len = 1 }, { "swoosh", 0.9, 0.9, len = 1 }, { "smash", 1.1, 0.5, len = 0.5 } },
	sv_hang = { { "suck", 0.7, 0.7, len = 0.5 }, { "phased", 1.4, 0.5, len = 0.6 } },
	sv_crash = { { "boom", 0.48, 1, len = 2.6, big = true }, { "smash", 0.6, 0.9 }, { "bigrocks", 0.8, 0.8, len = 2 }, { "glass", 0.6, 0.5, at = 0.05, len = 1.4 }, { "longquake", 0.9, 0.5, len = 2.6 } },
	sv_back = { { "suck", 0.9, 0.8 }, { "phased", 0.8, 0.7, len = 1 }, { "rise", 1.6, 0.4, len = 0.9 } },
	sv_rise = { { "rise", 0.7, 0.8, len = 2 }, { "charge", 0.5, 0.7 }, { "dread", 0.8, 0.5, from = 4, len = 1.6 } },
	sv_slash = { { "swishes", 0.6, 1 }, { "slash", 0.55, 1 }, { "sonic", 1.1, 0.7, len = 1.2, big = true }, { "boom", 0.8, 0.8, len = 1.2 } },
	sv_shot = { { "string", 0.6, 0.9 }, { "sonic", 1, 0.8, len = 1.4 }, { "flash", 0.8, 0.5, len = 0.7 } },
	sv_open = { { "sonic", 0.5, 1, len = 3, big = true }, { "fireball", 0.6, 0.7, len = 2.6 }, { "thunder", 0.7, 0.6, len = 3 }, { "longquake", 0.8, 0.5, len = 3 } },
	sv_meteor = { { "boom", 0.75, 1, len = 1.4 }, { "fire2", 0.7, 0.7 }, { "smash", 0.8, 0.6 } },
	sv_gather = { { "charge", 0.5, 0.9 }, { "rise", 0.75, 0.8, len = 1.5 }, { "energy", 0.7, 0.5, len = 1.4 } },
	sv_hole = { { "dread", 0.7, 0.9, from = 4, len = 3 }, { "suck", 0.45, 0.8 }, { "longquake", 0.7, 0.6, len = 3.4 }, { "sonic", 0.5, 0.6, len = 2.6 } },
	sv_snap = { { "snapwood", 1.6, 0.9, len = 0.3 }, { "tick", 0.6, 1 }, { "boom", 1.6, 0.5, len = 0.3 } },
	sv_worlds = { { "longquake", 0.55, 0.9, len = 5 }, { "boulders", 0.6, 0.7, len = 4 }, { "dread", 0.6, 0.8, from = 4, len = 4 }, { "whale", 0.5, 0.6, len = 4, big = true } },
	sv_over = { { "bell", 0.42, 1, len = 3, big = true }, { "boom", 0.42, 1, len = 3, big = true }, { "sonic", 0.6, 0.9, len = 2.6 }, { "quake", 0.7, 0.6, len = 2.4 } },
	-- the plain fight (each hit has a low thump under it)
	swing = { { "ruler", 1, 0.9 } },
	hit = { { "boom", 2, 0.7, len = 0.3 }, { "pressure", 1.5, 0.5, len = 0.35 }, { "shing", 1.7, 0.22, len = 0.3 } },
	hit_2 = { { "boom", 2.3, 0.7, len = 0.3 }, { "pressure", 1.7, 0.5, len = 0.35 }, { "spark", 1.6, 0.22 } },
	hit_3 = { { "boom", 1.8, 0.7, len = 0.3 }, { "pressure", 1.4, 0.5, len = 0.35 }, { "ching", 1.8, 0.2, len = 0.3 } },
	crit = { { "boom", 1.4, 0.9, len = 0.7 }, { "ching", 1.5, 0.45, len = 0.8 }, { "pressure", 1.2, 0.5, len = 0.6 }, { "bellburst", 1.7, 0.25, at = 0.02, len = 0.7 } },
	hurt = { { "pressure", 0.95, 0.9, len = 0.5 }, { "boom", 1.7, 0.4, len = 0.3 } },
	defeat = { { "pressure", 1.3, 0.7, len = 0.7 }, { "spark", 0.9, 0.3, at = 0.05 } },
	slam = { { "smash", 0.8, 0.8 }, { "boom", 1.1, 0.6, len = 1.4 } },
	whirl = { { "phased", 1.2, 0.8, len = 1.3 }, { "ruler", 0.7, 0.7 } },
	boss = { { "lion", 0.6, 0.9, len = 3.4, big = true }, { "quake", 0.9, 0.7, len = 3 }, { "boom", 0.7, 0.8 } },
	-- fights with bosses
	parry = { { "anvil", 1.5, 0.8 }, { "ching", 1.25, 0.7, len = 1.1 }, { "flash", 1.5, 0.4, len = 0.4 }, { "pressure", 1.3, 0.5, len = 0.6 } },
	flash_step = { { "phased", 0.75, 0.8, len = 1.3 }, { "sonic", 1.3, 0.6, len = 1 }, { "shimmer", 0.8, 0.4, len = 1.4 } },
	shatter = { { "glass", 0.75, 0.9, len = 1.4 }, { "anvil", 0.7, 0.8 }, { "boom", 0.9, 0.8, len = 1.8, big = true }, { "smash", 0.8, 0.6 } },
	gather = { { "charge", 0.6, 0.8 }, { "rise", 0.8, 0.7, len = 1.6 } },
	burst_out = { { "boom", 0.6, 1, len = 3, big = true }, { "sonic", 0.8, 0.8, len = 2.6 }, { "smash", 0.6, 0.8 }, { "boulders", 0.8, 0.4, len = 2.4 } },
	zap = { { "flash", 1.2, 0.8, len = 0.6 }, { "static", 0.9, 0.7 } },
	rift = { { "tube", 1.3, 0.5, len = 0.6 }, { "spark", 0.6, 0.4 } },
	soar = { { "wings", 1.1, 0.8, len = 0.9 }, { "swoosh", 1.1, 0.5, len = 0.9 } },
	dig = { { "crumble", 0.6, 0.9 }, { "bigrocks", 0.8, 0.7, len = 1.4 } },
	heave = { { "throat", 0.9, 0.7, len = 0.9 }, { "swoosh", 0.8, 0.6, len = 0.9 } },
	roar_biped = { { "lion", 0.62, 1, len = 2.6, big = true }, { "quake", 0.9, 0.6, len = 2.4 }, { "boom", 0.7, 0.7 } },
	roar_wing = { { "screech", 0.7, 0.9 }, { "thunder", 1.1, 0.8, len = 2.4, big = true }, { "lion2", 1, 0.5, len = 1.8 } },
	roar_fox = { { "wolf", 0.7, 1, len = 2.4, big = true }, { "shimmer", 0.6, 0.6, len = 2.4 }, { "dread", 1.1, 0.5, from = 3, len = 2.4 } },
	roar_worm = { { "creature", 0.55, 1, len = 2.6, big = true }, { "hiss", 0.7, 0.8 }, { "quake", 1, 0.6, len = 2.4 } },
	roar_hydra = { { "lion2", 0.6, 0.9, len = 2.8, big = true }, { "hiss", 0.8, 0.7 }, { "hiss", 0.65, 0.7, at = 0.2 }, { "whale", 0.6, 0.6, len = 2.6 } },
	log_swap = { { "wood", 1.1, 0.9, len = 0.6 }, { "zoom", 1.5, 0.5, len = 0.6 } },
	summon = { { "boom", 0.8, 0.9, big = true }, { "shimmer", 0.8, 0.5, len = 2 }, { "creature", 0.7, 0.6, at = 0.35 } },
	summon_hit = { { "slap", 0.75, 0.8, len = 0.5 }, { "crumble", 0.8, 0.6 } },
	-- technique casts by element
	cast_gesture = { { "ruler", 1.2, 0.6 } },
	cast_wind = { { "zoom", 1.3, 0.7, len = 0.7 } },
	cast_fire = { { "fire1", 1.1, 0.7, len = 0.8 } },
	cast_lightning = { { "static", 1, 0.8 }, { "flash", 1.2, 0.5, len = 0.6 } },
	cast_water = { { "splash2", 1.1, 0.8, len = 0.9 } },
	cast_earth = { { "rock", 0.7, 0.9 }, { "crumble", 0.8, 0.6 } },
	cast_eye = { { "tube", 0.8, 0.7, len = 1 }, { "spark", 0.5, 0.4 } },
	cast_body = { { "pressure", 1.4, 0.8, len = 0.5 } },
	-- techniques
	gust_barrage = { { "zoom", 1.1, 0.8, len = 1 }, { "ruler", 0.9, 0.7, at = 0.12 }, { "ruler", 1.1, 0.7, at = 0.24 } },
	spiral_core = { { "zapcloud", 0.9, 0.8, len = 1.4 }, { "tube", 1.1, 0.5, len = 1 } },
	grand_spiral = { { "phased", 0.9, 0.9, len = 1.6 }, { "zapcloud", 0.7, 0.6, len = 1.4 } },
	gale_star = { { "swoosh", 1.3, 0.8, len = 1.4 }, { "swishes", 1.2, 0.7 } },
	ember_volley = { { "fire1", 1.3, 0.7, len = 0.5 }, { "fire2", 1.3, 0.7, at = 0.14, len = 0.5 }, { "fire1", 1.45, 0.7, at = 0.28, len = 0.5 } },
	blaze_orb = { { "fire2", 0.8, 0.8 }, { "fireball", 1.1, 0.5, len = 1.3 } },
	flame_dragon = { { "fire3", 0.6, 0.8 }, { "lion", 0.7, 0.8, len = 2 } },
	inferno_tide = { { "fireball", 0.8, 0.9, len = 2.6 }, { "gas", 0.8, 0.7, len = 2.4 } },
	thunder_palm = { { "static", 0.9, 0.8 }, { "flash", 1, 0.8, len = 0.7 }, { "crack", 0.9, 0.7, at = 0.04 } },
	arc_chain = { { "flash", 1.1, 0.8, len = 0.9 }, { "feedback", 1.3, 0.4, len = 0.7 } },
	storm_mantle = { { "neon", 1.1, 0.8, len = 1.4 }, { "flash", 0.8, 0.5, len = 0.7 } },
	heaven_bolt = { { "thunder", 1, 1, len = 3, big = true }, { "static", 0.7, 0.8 }, { "boom", 0.8, 0.7 } },
	bubble_prison = { { "bubbles", 1, 0.9, len = 1.8 }, { "plunge", 1.2, 0.5, len = 1 } },
	tidal_serpent = { { "slosh", 0.8, 0.8, len = 2.2 }, { "splash", 0.7, 0.6 }, { "whale", 1.1, 0.4, len = 1.8 } },
	tsunami_wave = { { "slosh", 0.6, 1, len = 3, big = true }, { "plunge", 0.6, 0.8 }, { "boulders", 0.8, 0.3, len = 2 } },
	rising_spires = { { "shale", 0.75, 0.9 }, { "crumble", 0.8, 0.7, at = 0.1 }, { "smash", 0.9, 0.7, at = 0.2 } },
	stone_bulwark = { { "bigrocks", 1, 0.9, len = 1.4 }, { "crumble", 0.7, 0.7 } },
	boulder_crash = { { "smash", 0.7, 0.9 }, { "boulders", 1, 0.8, len = 2 }, { "boom", 0.9, 0.6 } },
	eclipse_flame = { { "fireball", 0.6, 0.9, len = 2.6 }, { "dread", 1, 0.7, from = 3, len = 2.6 } },
	moon_illusion = { { "tube", 0.6, 0.7 }, { "shimmer", 0.7, 0.8, len = 2.6, big = true }, { "bell", 0.6, 0.4, len = 2.4 } },
	void_rift = { { "rise", 0.7, 0.8, len = 1.8 }, { "sonic", 0.8, 0.8, len = 2.4, big = true } },
	heaven_repulsion = { { "pressure", 0.6, 0.9 }, { "sonic", 0.9, 0.9, len = 2.4, big = true } },
	gravity_star = { { "rise", 0.6, 0.8, len = 2.2 }, { "bigrocks", 0.8, 0.6, len = 2.4 }, { "dread", 0.8, 0.6, from = 5, len = 2.6 } },
	black_orbs = { { "tube", 0.7, 0.8, len = 1.4 }, { "charge", 0.6, 0.5 } },
	mirror_clones = { { "zoom", 1.4, 0.7, len = 0.7 }, { "pressure", 1.6, 0.6, len = 0.4, at = 0.05 } },
	hundred_palm = { { "crack", 1.2, 0.6, len = 0.25 }, { "slap", 1.2, 0.6, at = 0.1, len = 0.25 }, { "crack", 1.3, 0.6, at = 0.2, len = 0.25 }, { "slap", 1.35, 0.6, at = 0.3, len = 0.25 }, { "pressure", 0.8, 0.8, at = 0.42 } },
	crimson_overdrive = { { "charge", 0.7, 0.7 }, { "fire3", 0.7, 0.8, len = 1.6 }, { "throat", 0.7, 0.6 } },
	zen_mode = { { "heaven", 1, 0.9, len = 3.6, big = true }, { "bell", 1, 0.5, len = 3 } },
	-- ultimates
	ult_cast = { { "boom", 0.9, 0.8, len = 2, big = true }, { "charge", 0.8, 0.5, at = 0.1 }, { "rise", 1.4, 0.7, len = 1.6 } },
	ult_boom = { { "boom", 0.75, 1, big = true }, { "gas", 0.8, 0.5, len = 1.6 }, { "sonic", 0.9, 0.6, len = 2 } },
	ult_beast = { { "lion", 0.75, 1, len = 3, big = true }, { "boom", 0.7, 0.8 } },
	ult_earth = { { "quake", 0.85, 1, len = 3.4, big = true }, { "smash", 0.6, 0.8 } },
	ult_fire = { { "gas", 0.75, 1, len = 3, big = true }, { "fireball", 0.9, 0.6, len = 2.4 } },
	ult_flurry = { { "swishes", 1, 0.7 }, { "shing", 1.2, 0.7, at = 0.12 }, { "swishes", 1.25, 0.7, at = 0.24 }, { "shing", 1.35, 0.7, at = 0.36 } },
	ult_holy = { { "heaven", 1, 1, len = 3.6, big = true }, { "bell", 0.9, 0.7, len = 3 }, { "boom", 1, 0.6 } },
	ult_ice = { { "glass", 0.75, 0.9, big = true }, { "shale2", 1.3, 0.7 }, { "bellburst", 1.3, 0.4 } },
	ult_thunder = { { "thunder", 1, 1, len = 3.6, big = true }, { "flash", 0.8, 0.7, len = 1 } },
	ult_void = { { "sonic", 0.65, 1, len = 3, big = true }, { "dread", 0.8, 0.8, from = 4, len = 3 }, { "rise", 0.6, 0.4, len = 1.4 } },
	ult_water = { { "slosh", 0.65, 1, len = 3, big = true }, { "plunge", 0.7, 0.8 } },
}

-- The guardians: st_ = each strike, fin_ = the last strike of the combo and the ultimate's second blow
local STRIKES = {
	monk = { { { "pressure", 1.25, 0.6, len = 0.45 }, { "wood", 0.9, 0.6, len = 0.4 } }, { { "bell", 1, 0.9, len = 2.4, big = true }, { "boom", 0.9, 0.8 }, { "crack", 0.8, 0.6 } } },
	jade = { { { "ruler", 1.15, 0.9 }, { "zoom", 1.6, 0.35, len = 0.5 } }, { { "zoom", 0.9, 0.9 }, { "bys", 1.1, 0.6, len = 1.4 }, { "dust", 1.2, 0.4, len = 1.2 } } },
	tide = { { { "ruler", 0.75, 0.7 }, { "splash", 1.25, 0.7, len = 0.6 } }, { { "plunge", 0.8, 0.9, big = true }, { "slosh", 0.9, 0.7, len = 1.8 } } },
	ember = { { { "fire1", 1.3, 0.7, len = 0.6 }, { "swishes", 1, 0.5, len = 0.5 } }, { { "gas", 1, 0.8, len = 1.8 }, { "fire2", 0.8, 0.9 }, { "slash", 0.7, 0.6 } } },
	frost = { { { "shing", 1.2, 0.7, len = 0.6 }, { "spark", 1.5, 0.25 } }, { { "glass", 0.9, 0.9 }, { "shale2", 1.35, 0.6 }, { "shing", 0.8, 0.6 } } },
	bloom = { { { "string", 1.1, 0.8, len = 0.5 }, { "ruler", 1.45, 0.6, at = 0.05 } }, { { "string", 0.8, 0.9 }, { "swoosh", 1.4, 0.7, len = 1.3 }, { "bellburst", 1.2, 0.5, at = 0.15 } } },
	storm = { { { "static", 1, 0.8 }, { "boom", 1.5, 0.6, len = 0.5 } }, { { "thunder", 1.1, 1, len = 2.4, big = true }, { "boom", 1, 0.8 }, { "flash", 1, 0.5, len = 0.7 } } },
	tengu = { { { "zoom", 1.5, 0.6, len = 0.5 }, { "ruler", 0.85, 0.7 } }, { { "screech", 0.75, 0.7 }, { "blast", 0.8, 0.8 }, { "zoom", 0.8, 0.7 } } },
	colossus = { { { "smash", 0.9, 0.8, len = 0.7 }, { "ruler", 0.55, 0.6 } }, { { "quake", 1, 0.9, len = 2.4, big = true }, { "shale", 0.7, 0.9 }, { "boom", 0.8, 0.7 } } },
	solar = { { { "anvil", 1.1, 0.6, len = 0.6 }, { "fire2", 1.4, 0.6, len = 0.5 } }, { { "tings", 0.8, 0.8, big = true }, { "gas", 1.1, 0.7, len = 1.6 }, { "boom", 1, 0.7 } } },
	lunar = { { { "shing", 1.35, 0.6, len = 0.6 }, { "tube", 1.5, 0.35, len = 0.5 } }, { { "tube", 0.9, 0.8, len = 1.6 }, { "ding", 0.7, 0.7, big = true }, { "boom", 1.1, 0.6 } } },
	celestial = { { { "ching", 1.3, 0.7, len = 0.8 }, { "swishes", 0.9, 0.5, len = 0.5 } }, { { "heaven", 1.2, 0.7, len = 2.2, big = true }, { "crash", 1.1, 0.6, len = 1.4 }, { "ching", 0.9, 0.8 } } },
	asura = { { { "swishes", 1.2, 0.7, len = 0.5 }, { "slap", 0.9, 0.5, len = 0.3, at = 0.06 }, { "lunge", 1.1, 0.4 } }, { { "crash", 0.9, 0.8, len = 1.8 }, { "crack", 0.75, 0.9 }, { "throat", 0.7, 0.6 } } },
	kirin = { { { "zapcloud", 1.4, 0.7, len = 0.6 }, { "spark", 1.2, 0.3 } }, { { "swoosh", 0.9, 0.8, big = true }, { "bellburst", 0.7, 0.7 }, { "flash", 0.9, 0.6, len = 1 } } },
	reaper = { { { "swishes", 0.8, 0.7, len = 0.6 }, { "tube", 1.2, 0.4, len = 0.5 } }, { { "bell", 0.7, 0.9, len = 2.6, big = true }, { "dread", 1, 0.6, from = 4, len = 1.8 }, { "slash", 0.6, 0.8 } } },
	fan = { { { "zoom", 1.9, 0.5, len = 0.4 }, { "ruler", 1.5, 0.7 } }, { { "swoosh", 1.2, 0.9, big = true }, { "bys", 1.3, 0.7, len = 1.4 }, { "tings", 1.3, 0.4 } } },
	prism = { { { "glass", 1.8, 0.4, len = 0.4 }, { "shing", 1.5, 0.5, len = 0.5 } }, { { "bellburst", 1, 0.8, big = true }, { "glass", 0.8, 0.8 }, { "heaven", 1.4, 0.5, len = 1.8 } } },
	crimson = { { { "shing", 1.5, 0.7, len = 0.4 }, { "swishes", 1.4, 0.5, len = 0.3 } }, { { "shing", 0.7, 0.9 }, { "crash", 1.2, 0.6, len = 1.4 }, { "bell", 1.3, 0.5, len = 2, big = true } } },
	wyrm = { { { "smash", 1, 0.6, len = 0.6 }, { "glass", 1.1, 0.5, len = 0.6 } }, { { "glass", 0.6, 1, big = true }, { "quake", 1.1, 0.7, len = 2 }, { "lion", 0.7, 0.6, len = 1.8 } } },
	eclipse = { { { "slash", 0.75, 0.8, len = 0.6 }, { "boom", 1.3, 0.6, len = 0.5 } }, { { "sonic", 0.75, 0.9, len = 2.4, big = true }, { "boom", 0.6, 1 }, { "bell", 0.5, 0.8, len = 2.6 }, { "gas", 0.7, 0.6, len = 1.8 } } },
	chrono = { { { "ding", 1.5, 0.4, len = 0.5 }, { "ching", 1.1, 0.6, len = 0.6 } }, { { "ding", 0.55, 1, big = true }, { "boom", 0.9, 0.9 }, { "feedback", 0.7, 0.3, len = 0.8 }, { "tings", 1, 0.6 } } },
}
-- The voice of every ultimate, under everything its scene does (3 to 4 seconds)
local ULTI = {
	monk = { { "bell", 0.7, 1, len = 3.2, big = true }, { "crack", 0.8, 0.7 }, { "crack", 0.9, 0.7, at = 0.2 }, { "crack", 1, 0.7, at = 0.4 }, { "crack", 1.1, 0.7, at = 0.6 } },
	jade = { { "bys", 0.7, 0.9, len = 3 }, { "phased", 1.1, 0.8, len = 3 }, { "flutter", 1, 0.5, len = 3 }, { "zoom", 0.7, 0.8 } },
	tide = { { "slosh", 0.65, 1, len = 3.4, big = true }, { "plunge", 0.6, 0.9 }, { "whale", 0.8, 0.5, len = 3 } },
	ember = { { "gas", 0.7, 1, len = 3.4, big = true }, { "fireball", 0.8, 0.8, len = 3 }, { "fire3", 0.7, 0.8 }, { "draw", 0.7, 0.8 } },
	frost = { { "glass", 0.6, 0.9, big = true }, { "shimmer", 0.8, 0.7, len = 3 }, { "shale2", 1.4, 0.6, at = 0.2 }, { "tings", 1.2, 0.5, at = 0.3 } },
	bloom = { { "shimmer", 1.2, 0.8, len = 3 }, { "flutter", 1.4, 0.7, len = 3 }, { "string", 0.6, 0.9 }, { "tings", 1.4, 0.6, at = 0.2 } },
	storm = { { "thunder", 0.95, 1, len = 3.8, big = true }, { "neon", 0.8, 0.7, len = 2.6 }, { "flash", 0.8, 0.8, len = 1 } },
	tengu = { { "wings", 1, 1, len = 3.2 }, { "screech", 0.65, 0.9 }, { "dread", 1.1, 0.7, from = 4, len = 3 } },
	colossus = { { "quake", 0.75, 1, len = 3.6, big = true }, { "anvil", 0.45, 1 }, { "bigrocks", 0.7, 0.8, len = 3 }, { "metal", 0.5, 0.8, at = 0.3 } },
	solar = { { "bell", 1.1, 0.8, len = 3 }, { "gas", 0.9, 0.8, len = 3 }, { "heaven", 1.15, 0.9, len = 3.2, big = true } },
	lunar = { { "shimmer", 0.6, 0.9, len = 3.2, big = true }, { "ding", 0.6, 0.8, big = true }, { "ding", 0.9, 0.6, at = 0.5 }, { "tube", 0.6, 0.6 } },
	celestial = { { "lion", 0.62, 1, len = 3.4, big = true }, { "heaven", 0.9, 0.9, len = 3.4, big = true }, { "crash", 0.8, 0.5, len = 2 } },
	asura = { { "swishes", 1, 0.8 }, { "shing", 1.1, 0.7, at = 0.2 }, { "swishes", 1.2, 0.8, at = 0.4 }, { "shing", 1.3, 0.7, at = 0.6 }, { "throat", 0.6, 0.9 } },
	kirin = { { "sonic", 0.6, 1, len = 3.4, big = true }, { "zapcloud", 0.7, 0.8 }, { "boulders", 1.2, 0.5, len = 2.6 } },
	reaper = { { "bell", 0.5, 1, len = 3.6, big = true }, { "dread", 0.8, 1, from = 4, len = 3.4 }, { "slash", 0.5, 0.8 } },
	fan = { { "swoosh", 1, 1, len = 2.8, big = true }, { "bys", 1.2, 0.8 }, { "flutter", 1.6, 0.7, len = 3 }, { "tings", 1.5, 0.5, at = 0.1 } },
	prism = { { "bellburst", 0.7, 1, big = true }, { "glass", 1.2, 0.6 }, { "tings", 1, 0.8, at = 0.15 }, { "heaven", 1.5, 0.8, len = 3 } },
	crimson = { { "shing", 0.8, 0.9 }, { "shing", 1.3, 0.8, at = 0.15 }, { "shing", 1.6, 0.8, at = 0.3 }, { "bell", 1.4, 0.6, len = 3 }, { "wet", 0.6, 0.9, at = 0.5 } },
	wyrm = { { "lion", 0.5, 1, len = 3.6, big = true }, { "glass", 0.5, 1, big = true }, { "boulders", 0.8, 0.7, len = 3.2 } },
	chrono = { { "ding", 0.45, 1, big = true }, { "ding", 0.6, 0.7, at = 0.5, big = true }, { "ding", 0.8, 0.7, at = 1, big = true }, { "rise", 0.5, 0.7 } },
	eclipse = { { "sonic", 0.45, 1, len = 4, big = true }, { "bell", 0.4, 1, len = 4, big = true }, { "heaven", 0.7, 1, len = 4, big = true }, { "gas", 0.55, 0.7, len = 3.4 } },
}
for id, layers in pairs(ULTI) do
	Fx["ulti_" .. id] = layers
end
for id, s in pairs(STRIKES) do
	Fx["st_" .. id], Fx["fin_" .. id] = s[1], s[2]
	-- every last strike has a floor under it
	local low = false
	for _, l in ipairs(s[2]) do
		low = low or l[1] == "boom" or l[1] == "quake"
	end
	if not low then
		table.insert(s[2], { "boom", 0.72, 0.55, len = 1.4 })
	end
end

-- The Spirit Beasts: up = its voice when it arrives, then its three moves
local BEASTS = {
	fox = {
		up = { { "wolf", 1.45, 0.9 }, { "fire3", 0.9, 0.6 } },
		M1 = { { "fire1", 1.2, 0.7, len = 0.5 }, { "ruler", 1, 0.7 }, { "ruler", 1.2, 0.6, at = 0.12 } },
		E = { { "wolf", 1.3, 0.8 }, { "fire3", 0.8, 0.9, at = 0.6 }, { "gas", 1, 0.6, at = 0.68, len = 1.6 } },
		Q = { { "charge", 0.9, 0.4 }, { "fire2", 1.1, 0.8, at = 0.62 }, { "fire1", 1.3, 0.7, at = 0.78 }, { "fireball", 1.1, 0.7, at = 0.7, len = 1.8 } },
	},
	wolf = {
		up = { { "wolf", 0.9, 1 }, { "flash", 0.9, 0.6 } },
		M1 = { { "snarl", 1.4, 0.6, len = 0.5 }, { "static", 1.1, 0.8, at = 0.08 } },
		E = { { "wolf", 0.75, 1, big = true }, { "thunder", 1.1, 0.8, at = 0.35, len = 2.4 } },
		Q = { { "charge", 0.8, 0.7 }, { "buzzby", 0.9, 0.8, at = 0.8 } },
	},
	bear = {
		up = { { "throat", 0.7, 1 }, { "glass", 0.7, 0.5 } },
		M1 = { { "ruler", 0.6, 0.8 }, { "smash", 0.8, 0.8, at = 0.18 }, { "shale2", 1.3, 0.5, at = 0.2 } },
		E = { { "throat", 0.8, 0.9 }, { "zoom", 0.6, 0.9, at = 0.25 }, { "dust", 0.8, 0.5, at = 0.3, len = 1.4 } },
		Q = { { "boulders", 1, 1, len = 2.6, big = true }, { "glass", 0.7, 0.7, at = 0.3 }, { "smash", 0.7, 0.8, at = 0.3 } },
	},
	tortoise = {
		up = { { "whale", 0.8, 1, len = 3 }, { "slosh", 0.7, 0.7, len = 2 } },
		M1 = { { "smash", 0.65, 0.9, at = 0.16 }, { "splash", 0.8, 0.8, at = 0.2 } },
		E = { { "quake", 0.8, 0.9, at = 0.2, len = 2.6, big = true }, { "slosh", 0.7, 0.7, at = 0.3, len = 2 } },
		Q = { { "bubbles", 0.8, 0.6, len = 1 }, { "plunge", 0.8, 0.9, at = 0.3 }, { "plunge", 0.9, 0.8, at = 0.6 }, { "slosh", 0.8, 0.8, at = 0.9, len = 1.8 } },
	},
	qilin = {
		up = { { "creature", 1.5, 0.8 }, { "heaven", 1.2, 0.6, len = 2.2 }, { "flash", 1, 0.6 } },
		M1 = { { "lunge", 0.9, 0.7 }, { "static", 0.9, 0.8, at = 0.1 }, { "anvil", 1.2, 0.4, at = 0.12 } },
		E = { { "smash", 1.1, 0.7, at = 0.14 }, { "flash", 1.1, 0.8, at = 0.14, len = 1.2 }, { "smash", 1, 0.7, at = 0.36 }, { "thunder", 1.3, 0.7, at = 0.5, len = 1.8 } },
		Q = { { "neon", 0.9, 0.7, len = 1.1 }, { "bell", 1.2, 0.5, len = 1.6 }, { "thunder", 0.9, 1, at = 1.1, len = 3, big = true } },
	},
	dragon = {
		up = { { "lion", 0.6, 1, len = 3.2, big = true }, { "bys", 0.7, 0.6 } },
		M1 = { { "bys", 1.4, 0.7, len = 0.8 }, { "ruler", 0.8, 0.7 }, { "ruler", 0.9, 0.7, at = 0.16 } },
		E = { { "phased", 0.7, 0.9, len = 2 }, { "lion2", 0.65, 0.8, len = 2 } },
		Q = { { "charge", 0.7, 0.7 }, { "lion", 0.6, 0.8, at = 0.5, len = 2 }, { "blast", 0.6, 0.9, at = 0.52, big = true }, { "feedback", 0.6, 0.4, at = 0.55, len = 0.9 } },
	},
	phoenix = {
		up = { { "screech", 0.8, 0.9 }, { "fire3", 0.7, 0.9 }, { "heaven", 1.1, 0.5, len = 2.2 } },
		M1 = { { "fire2", 1, 0.8, len = 0.7 }, { "bys", 1.5, 0.5, len = 0.6 } },
		E = { { "screech", 0.7, 0.8 }, { "gas", 0.8, 0.9, at = 0.3, len = 2.2, big = true }, { "bell", 1.1, 0.4, at = 0.3, len = 2 } },
		Q = { { "rise", 1.2, 0.7, len = 1.1 }, { "fireball", 0.7, 0.7, len = 1.6 }, { "gas", 0.65, 1, at = 1.02, len = 2.8, big = true }, { "boom", 0.7, 1, at = 1.02 } },
	},
	serpent = {
		up = { { "hiss", 0.6, 1 }, { "dread", 0.8, 0.6, from = 3, len = 2.4 } },
		M1 = { { "hiss", 1.1, 0.7, len = 0.5 }, { "tube", 1.4, 0.5, len = 0.5 }, { "snarl", 1.2, 0.4, at = 0.14, len = 0.4 } },
		E = { { "suck", 0.7, 0.9 }, { "dread", 1, 0.8, from = 5, len = 1.6 }, { "hiss", 0.7, 0.7, at = 0.4 } },
		Q = { { "tube", 0.6, 0.7, len = 1 }, { "rise", 0.8, 0.8, at = 0.4, len = 1.2 }, { "sonic", 0.65, 1, at = 1.48, len = 3, big = true } },
	},
	baku = {
		up = { { "creature", 0.9, 1 }, { "shimmer", 0.8, 0.5, len = 2 } },
		M1 = { { "ruler", 0.6, 0.9 }, { "swoosh", 1.5, 0.6, len = 0.7 } },
		E = { { "creature", 1, 0.8 }, { "ding", 0.6, 0.7, at = 0.3, big = true }, { "ding", 0.5, 0.6, at = 0.65, big = true }, { "shimmer", 0.7, 0.5, len = 2 } },
		Q = { { "shimmer", 0.6, 0.7, len = 1.6, big = true }, { "blast", 0.8, 0.8, at = 0.62 }, { "blast", 0.7, 0.8, at = 0.95 }, { "boom", 0.7, 0.9, at = 1.25, big = true } },
	},
	tiger = {
		up = { { "lion", 0.9, 1, len = 2.6, big = true }, { "fire3", 0.9, 0.6 } },
		M1 = { { "snarl", 1.1, 0.6, len = 0.5 }, { "ruler", 0.9, 0.7, at = 0.08 }, { "fire1", 1.2, 0.6, at = 0.16, len = 0.5 } },
		E = { { "lion", 0.8, 1, len = 2.6, big = true }, { "gas", 1, 0.7, at = 0.66, len = 1.6 } },
		Q = { { "lion2", 1, 0.8, len = 1.4 }, { "fire2", 0.9, 0.8, at = 0.3 }, { "fire3", 1, 0.8, at = 0.6 }, { "smash", 0.9, 0.7, at = 0.8 } },
	},
	starroc = {
		up = { { "screech", 0.6, 0.9 }, { "shimmer", 1, 0.7, len = 2 }, { "bys", 0.7, 0.6 } },
		M1 = { { "bys", 1, 0.8, len = 0.7 }, { "spark", 1.1, 0.4, at = 0.12 } },
		E = { { "swoosh", 0.8, 0.9, big = true }, { "bellburst", 1, 0.6, at = 0.4 }, { "zoom", 0.8, 0.7, at = 0.3 } },
		Q = { { "rise", 1.1, 0.6, len = 1 }, { "bellburst", 0.8, 0.7, at = 0.7 }, { "blast", 0.9, 0.8, at = 0.85 }, { "blast", 0.8, 0.8, at = 1.1 }, { "boom", 0.8, 0.9, at = 1.35, big = true } },
	},
	prismdrake = {
		up = { { "lion", 0.7, 0.9, len = 2.8, big = true }, { "glass", 0.7, 0.6 }, { "heaven", 1.3, 0.5, len = 2 } },
		M1 = { { "ruler", 0.7, 0.8 }, { "glass", 1.3, 0.6, at = 0.1, len = 0.6 } },
		E = { { "smash", 0.7, 0.9, at = 0.26 }, { "glass", 0.7, 0.9, at = 0.5, big = true }, { "quake", 1, 0.7, at = 0.5, len = 2 } },
		Q = { { "charge", 0.9, 0.7 }, { "neon", 1.1, 0.7, at = 0.3, len = 1.4 }, { "blast", 0.7, 0.9, at = 0.52, big = true }, { "bellburst", 0.9, 0.7, at = 0.8 } },
	},
}
for id, set in pairs(BEASTS) do
	for move, layers in pairs(set) do
		Fx["bs_" .. id .. "_" .. move] = layers
	end
end

-- What a guardian's own element adds to a hit (def.fx)
local TOUCH = {
	fire = { "fire1", 1.5, 0.5, len = 0.4 }, bolt = { "static", 1.2, 0.6 }, ice = { "glass", 1.5, 0.35, len = 0.5 }, wave = { "splash", 1.5, 0.6, len = 0.4 },
	void = { "tube", 1.6, 0.4, len = 0.4 }, sand = { "crumble", 1.1, 0.5 }, spire = { "crumble", 0.9, 0.7 }, sun = { "spark", 0.9, 0.4 }, star = { "spark", 1.2, 0.4 },
	leaf = { "ruler", 1.6, 0.5 }, petal = { "spark", 1.5, 0.3 }, steel = { "anvil", 1.4, 0.35, len = 0.4 }, blood = { "anvil", 1.2, 0.4, len = 0.4 },
	time = { "metal", 1.1, 0.4, len = 0.35 },
}
for fx, layer in pairs(TOUCH) do
	Fx["touch_" .. fx] = { layer }
end
-- Clean before loud: hiss, grit and clatter only colour a mix, they never carry it. What rings and what is low stays as it is.
local ROUGH = {
	gas = 0.55, crash = 0.45, crack = 0.5, wet = 0.5, slap = 0.55, rock = 0.55, smash = 0.62, feedback = 0.4, static = 0.6, neon = 0.65,
	anvil = 0.6, metal = 0.6, debris = 0.5, boulders = 0.6, bigrocks = 0.65, crumble = 0.65, shale = 0.65, shale2 = 0.6, blast = 0.75, dust = 0.6,
}
local seen = {}
for _, layers in pairs(Fx) do
	for _, l in ipairs(layers) do
		if ROUGH[l[1]] and not seen[l] then
			seen[l] = true
			l[3] = math.floor(l[3] * ROUGH[l[1]] * 100 + 0.5) / 100
		end
	end
end
-- Varekh's five ultimates: a bed of their own in the game's file; out of the library they borrow a guardian's voice
for n, voice in ipairs({ "reaper", "prism", "solar", "asura", "eclipse" }) do
	Fx["ulti_varekh" .. n] = Fx["ulti_" .. voice]
end
-- and so do Caldrith's, whose scenes place their own steel, water and thunder on top
for n, voice in ipairs({ "colossus", "reaper", "tide", "lunar", "eclipse" }) do
	Fx["ulti_caldrith" .. n] = Fx["ulti_" .. voice]
end
-- Forgotten Salvation has two scenes; both are built from his own sounds, over the voice of an eclipse
for n = 1, 2 do
	Fx["ulti_salvation" .. n] = Fx.ulti_eclipse
end
-- A fight has weight, not bells: whatever tinkles in a mix is taken out of it. Menus, gifts and the Spirit Gate keep theirs.
local TINKLE = { ding = true, tings = true, bell = true, bellburst = true, shimmer = true, spark = true, heaven = true, shing = true, ching = true }
local CALM = { open = true, coin = true, levelup = true, unlock = true, equip = true, hatch = true, rebirth = true, awakenUp = true, awakenRise = true }
for name, layers in pairs(Fx) do
	if not CALM[name] and not string.match(name, "^gate_") and not string.match(name, "^wish_") then
		local kept, blade = {}, false
		for _, l in ipairs(layers) do
			if l[1] == "shing" or l[1] == "ching" then
				-- a blade stays a blade: the plain cut, lower
				if not blade then
					blade = true
					table.insert(kept, { "slash", math.min(l[2], 1.2) * 0.8, l[3], at = l.at })
				end
			elseif not TINKLE[l[1]] then
				table.insert(kept, l)
			end
		end
		if #kept == 0 or #kept < #layers and not blade and string.match(name, "^ulti?_") then
			table.insert(kept, { "boom", 0.6, 0.8, len = 2.4, big = true })
		end
		Fx[name] = kept
	end
end
Fx.unsheathe = { { "draw", 0.8, 0.9 }, { "ruler", 0.7, 0.5, at = 0.05 } }
S.Fx = Fx

-- The game's own file (tools/audio_real.py, Updates.SoundFile): real recordings, put together for every blow. Every clip in it takes the place of the mix with its name; what
-- only a real recording can do (a lion, thunder, breaking water) stays, quietly, on top of it.
local LIVING = {}
for _, k in ipairs({ "lion", "lion2", "wolf", "creature", "throat", "screech", "hiss", "snarl", "whale", "wings", "thunder", "splash", "splash2", "plunge", "slosh", "bubbles", "fire1", "fire2", "fire3", "fireball", "gas", "boulders", "bigrocks", "quake" }) do
	LIVING[k] = true
end
S.Own = false
function S.Adopt(id, pack)
	S.Own = true
	for name, clip in pairs(pack.clips) do
		S.Lib["own:" .. name] = { id, clip[2], clip[1] }
		local mix = { { "own:" .. name, 1, 1, big = clip[3] } }
		for _, l in ipairs(Fx[name] or {}) do
			if LIVING[l[1]] and #mix < 3 then
				local copy = table.clone(l)
				copy[3] = l[3] * 0.5
				table.insert(mix, copy)
			end
		end
		Fx[name] = mix
		-- a blow with a breath before it: the blow alone under its name, the breath as <name>_in (UltKit.before)
		local lead = pack.lead and pack.lead[name]
		if lead and string.sub(name, 1, 3) ~= "vo_" then
			S.Lib["own:" .. name] = { id, clip[2] - lead, clip[1] + lead }
			S.Lib["own:" .. name .. "_in"] = { id, lead + 0.03, clip[1] }
			Fx[name .. "_in"] = { { "own:" .. name .. "_in", 1, 1, big = clip[3] } }
		end
	end
end

local function song(id, volume, speed)
	return { id = "rbxassetid://" .. id, volume = volume or 1, speed = speed }
end
local WARDRUMS, WARMACHINE, EAST = song(1843066427), song(1843005964), song(9046217958, 0.8)
S.Music = {
	hub = { song(1837283031), song(1838553995) }, -- The way of the Samurai, Zen Garden
	bamboo = { song(1837418064, 1.2), WARDRUMS }, -- Storm Island (flute and drums), Splinter (Drums of War)
	ember = { WARDRUMS, WARMACHINE },
	storm = { EAST, WARMACHINE }, -- Eastern Encounter E
	moon = { song(1846233269), song(1837418064, 1.2) }, -- Samurai
	celestial = { song(1845167520), song(1845206727) }, -- Conquest, Rebirth
	-- beyond the Gate the pieces are played slower or faster, so that no two realms sound the same
	frost = { song(1838553995, 1, 0.86), EAST }, abyss = { song(1846233269, 1, 0.82), song(1837283031, 1, 0.84) },
	dune = { EAST, song(1837418064, 1.2, 1.06) }, fungal = { song(1838553995, 1, 1.12), song(1846233269, 1, 1.08) },
	iron = { WARMACHINE, WARDRUMS }, blood = { song(1843083729), song(1837283031, 1, 0.9) },
	prism = { song(1845167520, 1, 1.1), song(1845206727, 1, 1.08) }, grave = { song(1846233269, 1, 0.9), song(1843083729, 1, 0.9) },
	astral = { song(1845206727), song(1845167520, 1, 0.92) }, void = { song(1845316014, 1, 0.9), WARMACHINE },
	duel = { WARDRUMS, WARMACHINE },
	boss = { song(1845316014), song(1843083729) }, -- Battle Cry, and its underscore
	titan = { song(9046504664), song(1842568619) }, -- Indestructible, The Magnificent Army
}
S.Air = {
	hub = song(9112781510, 0.35), bamboo = song(9112781510, 0.45), -- Forest Ambience
	ember = song(9112795295, 0.4), titan = song(9112795295, 0.4), -- Hollow Rumble
	storm = song(9118747525, 0.45), -- a howling wind
	moon = song(9112775175, 0.4), -- Eerie Ambience
	celestial = song(9125601934, 0.22), -- Heavenly Harmonic Presence
	frost = song(9118747525, 0.5, 1.15), abyss = song(9112795295, 0.4, 0.8), dune = song(9118747525, 0.4, 0.85), fungal = song(9112775175, 0.4, 1.15),
	iron = song(9112795295, 0.45, 1.2), blood = song(9112775175, 0.45, 0.85), prism = song(9125601934, 0.22, 1.15), grave = song(9112775175, 0.5, 0.75),
	astral = song(9125601934, 0.24, 0.85), void = song(9112795295, 0.5, 0.7),
}

return S
