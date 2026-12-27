-- ReplicatedStorage.Shared.Bosses (ModuleScript)
-- Every boss: who it is, its phases, and the moves each phase draws from. A move is run by the server
-- (Services.BossKit hands it "c"); the client only hears which pose to strike ("act") and which ground is marked.
--   c.phase  c.mark() where a fighter stands  c.lead(s) where one will stand  c.pos() the boss  c.aim() flat way to a fighter
--   c.circle(pos, r, t, dmg, look): look "drop" or "meteor" = it comes out of the sky   c.line(from, dir, length, halfWidth, t, dmg)   c.ring(pos, r, inner, t, dmg): safe close in
--   c.wave(pos, t, reach, dmg): a shockwave to jump over   c.safe(list of { p, r }, t, dmg): only the light is safe
--   c.leap(to, wait, land)  c.dash(to, go, stop)  c.hide(from, back)  c.act(name, seconds)  c.after(t, fn)  c.adds(n)  c.images(n)
local rgb = Color3.fromRGB
local B = { Moves = {}, List = {} }

function B.Turn(d, deg)
	local a = math.rad(deg)
	local s, c = math.sin(a), math.cos(a)
	return Vector3.new(d.X * c - d.Z * s, 0, d.X * s + d.Z * c)
end
local turn = B.Turn
local X, Z = Vector3.new(1, 0, 0), Vector3.new(0, 0, 1)

local M = B.Moves
M.smash = { busy = 2.2, run = function(c)
	local to = c.mark()
	c.act("leap", 1.5)
	c.leap(to, 0.95, 1.5)
	c.circle(to, 13, 1.5, 1.3)
	if c.phase >= 2 then
		c.wave(to, 1.55, 48, 0.8)
	end
end }
M.triple = { busy = 5.2, run = function(c)
	for n = 0, 2 do
		c.after(n * 1.5, function()
			local to = c.mark()
			c.act("leap", 1.5)
			c.leap(to, 0.85, 1.4)
			c.circle(to, 12 + n * 2, 1.4, 1.1 + n * 0.2)
			if n == 2 then
				c.wave(to, 1.45, 56, 0.9)
			end
		end)
	end
end }
M.bull = { busy = 1.7, each = 1.55, run = function(c)
	for n = 0, math.min(3, c.phase) - 1 do
		c.after(n * 1.55, function()
			local d, from = c.aim(), c.pos()
			c.act("charge", 1)
			c.line(from, d, 56, 6.5, 1, 1.1)
			c.dash(from + d * 46, 1, 1.38)
		end)
	end
end }
M.quake = { busy = 1.6, each = 0.95, run = function(c)
	for n = 0, math.min(3, c.phase) - 1 do
		c.after(n * 0.95, function()
			c.act("stomp", 0.9)
			c.circle(c.pos(), 11, 0.9, 1)
			c.wave(c.pos(), 0.95, 56, 0.85)
		end)
	end
end }
M.cross = { busy = 1.8, each = 0.75, run = function(c)
	local d, from = c.aim(), c.pos()
	for n = 0, math.min(3, c.phase) - 1 do
		c.after(n * 0.75, function()
			c.act("spin", 1.1)
			for k = 0, 3 do
				c.line(from, turn(d, k * 90 + n * 45), 60, 5, 1.1, 1)
			end
		end)
	end
end }
M.boulders = { busy = 2.4, each = 0.8, run = function(c)
	for n = 0, 2 + c.phase * 2 do
		c.after(n * 0.4, function()
			c.act("throw", 0.4)
			c.circle(n % 2 == 0 and c.mark() or c.lead(0.5), 8, 1.05, 0.85, "drop")
		end)
	end
end }
M.burrow = { busy = 3.6, run = function(c)
	c.act("burrow", 0.6)
	c.hide(0.55, 2.75)
	for n = 0, 4 + c.phase do
		c.after(0.6 + n * 0.24, function()
			c.circle(c.mark(), 6.5, 0.8, 0.7)
		end)
	end
	c.after(1.75, function()
		local to = c.mark()
		c.circle(to, 16, 1.05, 1.4)
		c.leap(to, 1, 1.02)
		c.after(1.05, function()
			c.act("erupt", 0.8)
		end)
	end)
end }
M.breath = { busy = 2.6, each = 0.45, run = function(c)
	local d, from = c.aim(), c.pos()
	local side = c.chance(0.5) and 1 or -1
	c.act("breath", 2.2)
	for i = 0, 5 do
		c.line(from, turn(d, side * (i - 2.5) * 17), 58, 5, 1 + i * 0.17, 0.95)
	end
	if c.phase >= 3 then
		for i = 0, 5 do
			c.line(from, turn(d, side * (2.5 - i) * 17), 58, 5, 2.2 + i * 0.15, 0.95)
		end
	end
end }
M.coil = { busy = 2.3, each = 0.5, run = function(c)
	-- safe right beside it; from the second phase on the inside burns next
	c.act("coil", 1.5)
	c.ring(c.pos(), 48, 16, 1.5, 1.2)
	if c.phase >= 2 then
		c.circle(c.pos(), 17, 2.5, 1.1)
	end
end }
M.pools = { busy = 1.9, run = function(c)
	c.act("cast", 1)
	for n = 1, 5 + c.phase * 2 do
		c.circle(n == 1 and c.mark() or c.around(6, 26), 6.8, 1.05 + n * 0.09, 0.85)
	end
end }
M.spiral = { busy = 3, run = function(c)
	c.act("spin", 2.4)
	local from, start = c.pos(), c.angle()
	for n = 0, 19 do
		c.circle(from + turn(X, start + n * 44) * (9 + n * 2.1), 6.6, 0.9 + n * 0.085, 0.9)
	end
	c.wave(from, 2.7, 56, 0.8)
end }
M.bolts = { busy = 2, each = 0.7, run = function(c)
	c.act("call", 1.6)
	for n = 0, 4 + c.phase * 2 do
		c.after(n * 0.33, function()
			c.circle(n % 3 == 2 and c.lead(0.7) or c.mark(), 6, 0.8, 0.85, "drop")
		end)
	end
end }
M.feathers = { busy = 1.9, each = 0.6, run = function(c)
	local d, from = c.aim(), c.pos()
	for n = 0, math.min(3, c.phase) - 1 do
		c.after(n * 0.68, function()
			c.act("flap", 1.05)
			for i = -3, 3 do
				c.line(from, turn(d, i * 16 + (n % 2) * 8), 60, 2.7, 1.05, 0.8)
			end
		end)
	end
end }
M.slashes = { busy = 1.4, each = 0.95, run = function(c)
	for n = 0, 1 + c.phase do
		c.after(n * 0.95, function()
			local at, d = c.mark(), turn(X, c.angle())
			local from = at - d * 24
			c.act("slash", 0.8)
			c.dash(from, 0.05, 0.3)
			c.line(from, d, 52, 5.5, 0.8, 1)
			c.after(0.8, function()
				c.dash(from + d * 48, 0, 0.16)
			end)
		end)
	end
end }
M.grid = { busy = 2.2, each = 0.75, run = function(c)
	c.act("call", 1.8)
	local w = c.radius
	for beat = 0, math.min(3, c.phase) - 1 do
		local d = beat == 0 and X or beat == 1 and Z or turn(X, 45)
		local across = turn(d, 90)
		for k = -2, 2 do
			c.line(c.center + across * (k * 21 + beat * 4) - d * w, d, w * 2, 5, 1.2 + beat * 0.85, 0.95)
		end
	end
end }
M.tails = { busy = 1.9, each = 0.7, run = function(c)
	local d, from = c.aim(), c.pos()
	for n = 0, math.min(3, c.phase) - 1 do
		c.after(n * 0.8, function()
			c.act("tails", 1.1)
			for k = 0, 8 do
				c.line(from, turn(d, k * 40 + n * 20), 58, 4, 1.1, 0.95)
			end
		end)
	end
end }
M.moonlight = { busy = 3.3, run = function(c)
	c.act("pray", 2.5)
	local spots = {}
	for n = 1, c.phase >= 3 and 1 or 2 do
		spots[n] = { p = c.around(12, 30), r = 9.5 }
	end
	c.safe(spots, 2.7, 2)
end }
-- the eye of the storm: one calm spot, and it moves
M.tempest = { busy = 1.9, each = 1.75, run = function(c)
	for n = 0, math.min(3, c.phase) - 1 do
		c.after(n * 1.75, function()
			c.act("flap", 1.5)
			c.safe({ { p = c.around(n == 0 and 4 or 10, n == 0 and 14 or 21), r = 11.5 - n } }, 1.6 - n * 0.06, 0.95)
		end)
	end
end }
M.beams = { busy = 3.8, run = function(c)
	c.act("beam", 3.4)
	local arms = c.phase >= 3 and 3 or 2
	local start, side = c.angle(), c.chance(0.5) and 1 or -1
	local from = c.pos()
	for s = 0, 6 do
		for k = 0, arms - 1 do
			c.line(from, turn(X, start + side * s * (118 / arms / 2.4) + k * 360 / arms), 62, 4.4, 1.1 + s * 0.36, 0.95)
		end
	end
end }
M.swords = { busy = 2.4, run = function(c)
	c.act("point", 1.6)
	for n = 0, 5 + c.phase * 2 do
		c.after(n * 0.15, function()
			c.circle(n % 3 == 0 and c.mark() or c.around(5, 22), 5.6, 1.05, 0.9, "drop")
		end)
	end
end }
M.meteor = { busy = 3.4, run = function(c)
	c.act("pray", 2.3)
	local to = c.mark()
	c.circle(to, 28, 2.4, 1.8, "meteor")
	c.wave(to, 2.5, 58, 0.9)
end }
M.minions = { busy = 1.5, run = function(c)
	c.act("howl", 1.2)
	c.adds(2 + c.phase)
end }
M.clones = { busy = 1.5, run = function(c)
	c.act("howl", 1.2)
	c.images(2)
end }

-- Beyond the Gate ------------------------------------------------------------------------------------------------
-- a cage of blasts closes round you; one bar is missing
M.cage = { busy = 2, each = 0.9, run = function(c)
	for n = 0, math.min(3, c.phase) - 1 do
		c.after(n * 1.15, function()
			c.act("cast", 1.2)
			local at, gap = c.mark(), math.floor(c.angle() / 36)
			for i = 0, 9 do
				if i ~= gap and i ~= (gap + 1) % 10 then
					c.circle(at + turn(X, i * 36) * 13, 4.6, 1.1 + i * 0.03, 0.9)
				end
			end
			c.circle(at, 7, 1.75, 1.2)
		end)
	end
end }
-- blasts walk away from it in lines, like something under the ground
M.march = { busy = 2.2, each = 0.5, run = function(c)
	local d, from = c.aim(), c.pos()
	c.act("stomp", 1)
	local rows = 2 + c.phase
	for k = 0, rows - 1 do
		local way = turn(d, (k - (rows - 1) / 2) * 26)
		for i = 1, 6 do
			c.circle(from + way * (5 + i * 7.4), 4.8, 0.95 + i * 0.15, 0.95)
		end
	end
end }
-- rings, one inside the other, from the outside in or the inside out
M.ripples = { busy = 3.2, run = function(c)
	c.act("cast", 1.1)
	local at, out = c.pos(), c.chance(0.5)
	for n = 0, 2 do
		local i = out and n or 2 - n
		c.ring(at, 17 + i * 17, i * 17, 1.15 + n * 0.8, 1.1)
	end
	if c.phase >= 3 then
		c.wave(at, 3.6, 56, 0.85)
	end
end }
-- a wall of light sweeps over the arena; there is one door in it
M.wall = { busy = 2.4, each = 0.8, run = function(c)
	c.act("point", 1.4)
	local w = c.radius
	for n = 0, math.min(3, c.phase) - 1 do
		local d = turn(X, c.angle())
		local across, door = turn(d, 90), math.floor(c.angle() / 72) - 2
		for k = -3, 3 do
			if k ~= door then
				c.line(c.center + across * (k * 15) - d * w, d, w * 2, 6.6, 1.35 + n * 1.05, 1.05)
			end
		end
	end
end }
-- a star drawn round the middle of the arena, twice
M.pentagram = { busy = 2.6, each = 0.5, run = function(c)
	c.act("pray", 1.6)
	local start = c.angle()
	for beat = 0, c.phase >= 2 and 1 or 0 do
		for i = 0, 4 do
			local a = c.center + turn(X, start + beat * 36 + i * 72) * 44
			local b = c.center + turn(X, start + beat * 36 + (i + 2) * 72) * 44
			c.line(a, (b - a).Unit, (b - a).Magnitude, 4, 1.35 + beat * 1.1, 1)
		end
	end
	c.circle(c.center, 15, 2.6 + (c.phase >= 2 and 0.6 or 0), 1.2)
end }
-- it is after you alone: every blast lands where you are about to be
M.hunt = { busy = 2.6, each = 0.5, run = function(c)
	c.act("charge", 0.8)
	for n = 0, 5 + c.phase * 2 do
		c.after(n * 0.28, function()
			c.circle(n % 2 == 0 and c.lead(0.75) or c.mark(), 6.4, 0.78, 0.95)
		end)
	end
end }
-- comes down on you three times, and shakes the ground each time
M.dive = { busy = 1.9, each = 1.35, run = function(c)
	for n = 0, math.min(3, c.phase) - 1 do
		c.after(n * 1.35, function()
			local to = n % 2 == 0 and c.mark() or c.lead(0.6)
			c.act("leap", 1.2)
			c.leap(to, 0.75, 1.2)
			c.circle(to, 12, 1.2, 1.2)
			for i = 0, 5 do
				c.line(to, turn(X, i * 60 + n * 30), 40, 3, 1.55, 0.85)
			end
		end)
	end
end }
-- strips turn round it like the arms of a mill
M.mill = { busy = 3.4, run = function(c)
	c.act("spin", 2.6)
	local arms, from, start = 2 + math.min(2, c.phase - 1), c.pos(), c.angle()
	local side = c.chance(0.5) and 1 or -1
	for s = 0, 8 do
		for k = 0, arms - 1 do
			c.line(from, turn(X, start + side * s * 15 + k * 360 / arms), 58, 4.2, 1 + s * 0.25, 0.9)
		end
	end
end }
M.prismbeams = { busy = 3.8, run = function(c)
	c.act("breath", 3.2)
	local arms, start, side, from = c.phase >= 3 and 4 or 3, c.angle(), c.chance(0.5) and 1 or -1, c.pos()
	for s = 0, 6 do
		for k = 0, arms - 1 do
			c.line(from, turn(X, start + side * s * 13 + k * 360 / arms), 62, 3.8, 1.1 + s * 0.34, 0.95)
		end
	end
end }
-- everything outside the moving calm is lost, and the calm shrinks
M.collapse = { busy = 3, each = 0.9, run = function(c)
	c.act("howl", 1.8)
	local n = math.min(3, c.phase)
	for i = 0, n - 1 do
		c.after(i * 1.5, function()
			local at = c.around(i == 0 and 3 or 10, i == 0 and 12 or 20)
			c.ring(at, 110, 13 - i * 1.6, 1.55 - i * 0.05, 1.1)
			c.after(0.9, function()
				c.circle(at, 9, 1.5, 0.9)
			end)
		end)
	end
end }
M.starrain = { busy = 3, each = 0.4, run = function(c)
	c.act("pray", 1.8)
	for n = 0, 7 + c.phase * 3 do
		c.after(n * 0.16, function()
			c.circle(n % 3 == 0 and c.lead(0.6) or c.around(5, 28), 6.2, 1.1, 0.95, "drop")
		end)
	end
	if c.phase >= 3 then
		c.after(1.4, function()
			c.circle(c.mark(), 20, 1.8, 1.5, "meteor")
		end)
	end
end }

-- at: share of health at which the phase begins. pause: seconds between moves. line: what it says as it changes.
local function phases(list)
	local n = #list
	for i, p in ipairs(list) do
		p.at = 1 - (i - 1) / n
	end
	return list
end
local L = B.List
L.onichief = { title = "Breaker of the Vale", fx = "rock", c1 = rgb(255, 196, 120), c2 = rgb(214, 70, 50), phases = phases({
	{ name = "The Sleeping Chief", line = "Who dares wake me?", pause = 1.7, moves = { "smash", "boulders", "bull" } },
	{ name = "Wide Awake", line = "Good. Hit me harder.", pause = 1.25, speed = 1.25, moves = { "quake", "smash", "cross", "bull", "minions" } },
	{ name = "KING OF ONI", line = "Now the mountain falls on you!", pause = 0.85, speed = 1.5, moves = { "triple", "quake", "meteor", "cross", "bull" } },
}) }
L.centipede = { title = "Furnace Below the Peaks", fx = "fire", c1 = rgb(255, 210, 110), c2 = rgb(255, 84, 26), phases = phases({
	{ name = "Embers Stir", line = "The ground is my mouth.", pause = 1.6, moves = { "breath", "pools", "coil" } },
	{ name = "Molten Coils", line = "Run. I like it warm.", pause = 1.2, speed = 1.25, moves = { "burrow", "breath", "coil", "minions", "pools" } },
	{ name = "THE LIVING VOLCANO", line = "Burn with me!", pause = 0.8, speed = 1.45, moves = { "burrow", "spiral", "breath", "coil", "quake" } },
}) }
L.stormtengu = { title = "Judge of the Coast", fx = "bolt", c1 = rgb(222, 240, 255), c2 = rgb(76, 132, 255), phases = phases({
	{ name = "Wind on Black Wings", line = "You are slow, little one.", pause = 1.5, moves = { "feathers", "bolts", "slashes" } },
	{ name = "The Sky Splits", line = "Dance between my lightning.", pause = 1.1, speed = 1.3, moves = { "slashes", "grid", "tempest", "feathers", "bolts" } },
	{ name = "HEAVEN'S EXECUTIONER", line = "The verdict is thunder!", pause = 0.75, speed = 1.5, moves = { "tempest", "grid", "slashes", "spiral", "bolts", "feathers" } },
}) }
L.matriarch = { title = "Mother of Nine Flames", fx = "fox", c1 = rgb(244, 206, 255), c2 = rgb(160, 70, 240), phases = phases({
	{ name = "A Polite Smile", line = "Stay for tea, won't you?", pause = 1.4, moves = { "tails", "pools", "clones" } },
	{ name = "Nine Lies", line = "Which one of us is real?", pause = 1.05, speed = 1.3, moves = { "moonlight", "tails", "slashes", "clones", "spiral" } },
	{ name = "THE MOON UNMASKED", line = "Kneel under my moon!", pause = 0.7, speed = 1.5, moves = { "moonlight", "tails", "spiral", "bolts", "slashes" } },
}) }
L.sentinel = { title = "Last Lock of Heaven", fx = "holy", c1 = rgb(255, 250, 220), c2 = rgb(255, 190, 70), phases = phases({
	{ name = "The Gate Asks", line = "State your name.", pause = 1.4, moves = { "beams", "swords", "cross" } },
	{ name = "The Gate Refuses", line = "Your name is not written.", pause = 1.05, speed = 1.25, moves = { "grid", "beams", "quake", "swords" } },
	{ name = "The Gate Judges", line = "Stand in the light, or be ash.", pause = 0.8, speed = 1.4, moves = { "moonlight", "beams", "bull", "cross", "swords" } },
	{ name = "THE GATE OPENS", line = "Then I will be your heaven!", pause = 0.55, speed = 1.6, moves = { "meteor", "beams", "moonlight", "triple", "grid", "spiral" } },
}) }
L.mammoth = { title = "Winter That Walks", fx = "ice", c1 = rgb(232, 250, 255), c2 = rgb(96, 180, 255), phases = phases({
	{ name = "The Old Herd's Last", line = "Little fires. I put them out.", pause = 1.4, moves = { "bull", "quake", "march" } },
	{ name = "Glacier's Edge", line = "Feel the ice remember.", pause = 1.05, speed = 1.3, moves = { "triple", "cage", "bull", "ripples", "minions" } },
	{ name = "THE LONG WINTER", line = "Sleep under my snow!", pause = 0.7, speed = 1.5, moves = { "triple", "march", "starrain", "ripples", "bull", "cage" } },
}) }
L.leviathan = { title = "What the Deep Hides", fx = "wave", c1 = rgb(190, 255, 246), c2 = rgb(30, 150, 210), phases = phases({
	{ name = "A Light in the Dark", line = "Come closer to my light.", pause = 1.4, moves = { "pools", "breath", "ripples" } },
	{ name = "The Undertow", line = "The sea does not let go.", pause = 1.05, speed = 1.3, moves = { "burrow", "coil", "ripples", "hunt", "breath" } },
	{ name = "DROWNED HEAVEN", line = "All of it, under water!", pause = 0.7, speed = 1.5, moves = { "burrow", "collapse", "spiral", "breath", "march", "ripples" } },
}) }
L.pharaoh = { title = "Keeper of the Buried Sun", fx = "sand", c1 = rgb(255, 236, 170), c2 = rgb(230, 150, 40), phases = phases({
	{ name = "Three Thousand Years", line = "You wake a god for this?", pause = 1.35, moves = { "swords", "cross", "wall" } },
	{ name = "The Sands Obey", line = "Bow. The desert already does.", pause = 1, speed = 1.3, moves = { "hunt", "wall", "beams", "minions", "pentagram" } },
	{ name = "SUN-EATER", line = "I will wear your light as gold!", pause = 0.68, speed = 1.5, moves = { "meteor", "beams", "pentagram", "wall", "hunt", "mill" } },
}) }
L.matron = { title = "Mother of the Glow", fx = "spore", c1 = rgb(206, 255, 230), c2 = rgb(150, 70, 220), phases = phases({
	{ name = "Soft Light", line = "Breathe in, dear.", pause = 1.35, moves = { "pools", "cage", "march" } },
	{ name = "The Garden Feeds", line = "You will bloom so well here.", pause = 1, speed = 1.25, moves = { "minions", "cage", "ripples", "spiral", "hunt" } },
	{ name = "ROT AND GLORY", line = "Become my garden!", pause = 0.66, speed = 1.45, moves = { "collapse", "spiral", "cage", "starrain", "march", "mill" } },
}) }
L.furnace = { title = "Engine of the Citadel", fx = "steam", c1 = rgb(255, 230, 170), c2 = rgb(255, 120, 40), phases = phases({
	{ name = "Ignition", line = "PRESSURE NOMINAL.", pause = 1.3, moves = { "smash", "mill", "cross" } },
	{ name = "Overpressure", line = "PRESSURE CRITICAL.", pause = 0.95, speed = 1.3, moves = { "quake", "wall", "mill", "bull", "boulders" } },
	{ name = "Meltdown", line = "SAFETY REMOVED.", pause = 0.72, speed = 1.45, moves = { "triple", "mill", "wall", "beams", "hunt" } },
	{ name = "THE LAST SHIFT", line = "ALL FURNACES. NOW.", pause = 0.5, speed = 1.6, moves = { "triple", "meteor", "mill", "collapse", "wall", "beams" } },
}) }
L.count = { title = "Lord of the Red Moon", fx = "blood", c1 = rgb(255, 170, 180), c2 = rgb(214, 20, 60), phases = phases({
	{ name = "An Invitation", line = "Dinner has arrived early.", pause = 1.25, moves = { "slashes", "pools", "clones" } },
	{ name = "The Red Waltz", line = "Dance. It improves the taste.", pause = 0.92, speed = 1.35, moves = { "slashes", "dive", "pentagram", "clones", "hunt" } },
	{ name = "BLOODMOON", line = "The moon is mine, and so are you!", pause = 0.6, speed = 1.55, moves = { "dive", "moonlight", "slashes", "pentagram", "starrain", "collapse" } },
}) }
L.drake = { title = "Thousand-Facet Wyrm", fx = "prism", c1 = rgb(255, 230, 255), c2 = rgb(190, 100, 255), phases = phases({
	{ name = "First Light", line = "Which of my colours do you fear?", pause = 1.25, moves = { "breath", "tails", "cross" } },
	{ name = "Refraction", line = "Now there are a hundred of me.", pause = 0.9, speed = 1.35, moves = { "prismbeams", "grid", "dive", "tails", "mill" } },
	{ name = "Shattering", line = "Break me. I cut deeper broken.", pause = 0.72, speed = 1.45, moves = { "starrain", "grid", "pentagram", "bull", "mill" } },
	{ name = "THE WHITE LIGHT", line = "All colours at once!", pause = 0.5, speed = 1.6, moves = { "meteor", "prismbeams", "pentagram", "dive", "grid", "collapse" } },
}) }
L.boneking = { title = "Crowned by the Dead", fx = "soul", c1 = rgb(214, 255, 236), c2 = rgb(50, 220, 150), phases = phases({
	{ name = "The Empty Crown", line = "My court is hungry.", pause = 1.2, moves = { "minions", "slashes", "march" } },
	{ name = "Rise, All of You", line = "Every grave here has your name.", pause = 0.88, speed = 1.35, moves = { "cage", "march", "swords", "quake", "minions" } },
	{ name = "The Hollow Hour", line = "Time has no teeth. I do.", pause = 0.7, speed = 1.5, moves = { "moonlight", "cage", "hunt", "cross", "triple" } },
	{ name = "KING OF NOTHING", line = "Kneel, and stay!", pause = 0.48, speed = 1.65, moves = { "collapse", "triple", "march", "pentagram", "cage", "meteor" } },
}) }
L.roc = { title = "Bird of the Last Stars", fx = "star", c1 = rgb(255, 246, 200), c2 = rgb(110, 130, 255), phases = phases({
	{ name = "Wings of Night", line = "Each feather is a star.", pause = 1.2, moves = { "feathers", "starrain", "slashes" } },
	{ name = "Orion Turns", line = "The sky moves when I do.", pause = 0.86, speed = 1.4, moves = { "dive", "grid", "tempest", "starrain", "feathers" } },
	{ name = "Falling Heavens", line = "Look up.", pause = 0.68, speed = 1.5, moves = { "meteor", "dive", "tempest", "pentagram", "hunt" } },
	{ name = "THE LAST CONSTELLATION", line = "I will draw you among them!", pause = 0.46, speed = 1.65, moves = { "meteor", "pentagram", "dive", "collapse", "starrain", "tempest" } },
}) }
L.voidking = { title = "He Who Ended the Stars", fx = "void", c1 = rgb(240, 200, 255), c2 = rgb(150, 40, 230), phases = phases({
	{ name = "The Throne Is Taken", line = "You came all this way to end.", pause = 1.15, moves = { "slashes", "cage", "wall" } },
	{ name = "Nothing Answers", line = "I have eaten braver suns.", pause = 0.82, speed = 1.4, moves = { "dive", "ripples", "pentagram", "hunt", "clones" } },
	{ name = "The Dark Between", line = "There. Do you hear the silence?", pause = 0.66, speed = 1.5, moves = { "collapse", "mill", "slashes", "wall", "swords" } },
	{ name = "Unmaking", line = "Name by name, I erase you.", pause = 0.52, speed = 1.6, moves = { "beams", "collapse", "triple", "grid", "cage" } },
	{ name = "THE END OF ALL THINGS", line = "THEN LET THERE BE NOTHING!", pause = 0.4, speed = 1.75, moves = { "meteor", "collapse", "pentagram", "dive", "mill", "moonlight", "triple" } },
}) }
L.hydra = { title = "World Boss", fx = "wind", size = 1.55, c1 = rgb(200, 255, 220), c2 = rgb(60, 200, 140), phases = phases({
	{ name = "Eight Mouths Hungry", line = "Eight mouths. One meal.", pause = 1.8, moves = { "breath", "pools", "coil" } },
	{ name = "Every Head Awake", line = "Cut one. Seven laugh.", pause = 1.4, speed = 1.2, moves = { "breath", "tails", "coil", "bolts" } },
	{ name = "THE FLOOD OF COILS", line = "Drown in us!", pause = 1, speed = 1.4, moves = { "spiral", "breath", "meteor", "tails", "coil" } },
}) }
L.mountain = { title = "World Boss", fx = "rock", size = 1.55, c1 = rgb(255, 206, 150), c2 = rgb(255, 96, 50), phases = phases({
	{ name = "The Hill That Walks", line = "Small things. Under my foot.", pause = 1.8, moves = { "smash", "boulders", "quake" } },
	{ name = "Avalanche Temper", line = "You broke my skin.", pause = 1.4, speed = 1.2, moves = { "bull", "quake", "cross", "smash" } },
	{ name = "THE MOUNTAIN FALLS", line = "Then we all fall!", pause = 1, speed = 1.4, moves = { "triple", "meteor", "quake", "spiral", "bull" } },
}) }
for id, b in pairs(L) do
	b.id = id
end
-- Seconds the fight holds its breath: the entrance (first meeting, then short), a new phase, the fall.
B.Show = { intro = 3.6, short = 1.1, phase = 2.7, finish = 2.2 }
return B
