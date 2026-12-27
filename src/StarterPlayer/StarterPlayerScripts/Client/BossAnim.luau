-- StarterPlayer.StarterPlayerScripts.Client.BossAnim (ModuleScript)
-- How bosses move when they fight. Every move is a row of key poses for one build of body: a wind-up that gives it away,
-- a held breath, the strike, and the weight that swings on after it. The joints sit on springs (Rig:ease), so hands
-- arrive after shoulders and overshoot; Alive lays hair, cloth and tails over all of it.
-- Keys: time 0..1 is the way to the impact, above 1 are seconds after it. ease: how the pose is reached.
-- Joints are degrees (x, y, z); small letters move the whole body: pitch yaw roll (degrees), up fwd (body heights),
-- sq (squash), coil / curl (long bodies: reared up / wound round), shake (trembling).
local BossAnim = { Acts = {} }
local A = BossAnim.Acts
local sin, rad = math.sin, math.rad

local EASE = {
	io = function(a)
		return a * a * (3 - 2 * a)
	end,
	out = function(a)
		return 1 - (1 - a) ^ 3
	end,
	inn = function(a)
		return a * a * a
	end,
	hit = function(a) -- a whip: nothing, then everything
		return a ^ 5
	end,
	lin = function(a)
		return a
	end,
}

-- both sides at once: { x, y, z } of the right one, mirrored for the left
local function two(name, x, y, z, into)
	into[name .. "R"] = { x, y or 0, z or 0 }
	into[name .. "L"] = { x, -(y or 0), -(z or 0) }
end
-- pose { arms = {x,y,z}, fores = x, legs = x, shins = x, wings = {x,y,z}, front = x, fshins = x, tails = {x, spread, wave}, ... }
local function P(p)
	local out = {}
	for k, v in pairs(p) do
		if k == "arms" then
			two("Arm", v[1], v[2], v[3], out)
		elseif k == "fores" then
			two("Fore", v, 0, 0, out)
		elseif k == "legs" then
			two("LegB", v, 0, 0, out)
		elseif k == "shins" then
			two("ShinB", v, 0, 0, out)
		elseif k == "front" then
			two("LegF", v, 0, 0, out)
		elseif k == "fshins" then
			two("ShinF", v, 0, 0, out)
		elseif k == "wings" then
			two("Wing", v[1], v[2], v[3], out)
		elseif k == "tails" then
			for i = 1, 5 do
				out[i == 1 and "Tail" or "Tail" .. i] = { v[1], (i - 3) * v[2], (i % 2 * 2 - 1) * (v[3] or 0) }
			end
		elseif k == "heads" then
			for i = 0, 7 do
				out[i == 3 and "Head" or "Head" .. i] = { v[1] + (i % 2) * (v[3] or 0), (i - 3.5) * v[2], 0 }
			end
		else
			out[k] = v
		end
	end
	return out
end
local REST = {}

-- keys: { time, ease, pose }
local function act(kind, name, keys)
	local list, seen = {}, {}
	for _, k in ipairs(keys) do
		k[3] = P(k[3])
		for j in pairs(k[3]) do
			if not seen[j] then
				seen[j] = true
				table.insert(list, j)
			end
		end
	end
	A[kind] = A[kind] or {}
	A[kind][name] = { keys = keys, list = list }
end

-- Two legs, two arms: the oni chief, the sentinel, the walking mountain --------------------------------------------
act("biped", "leap", {
	{ 0.26, "out", { Body = { -40, 0, 0 }, Head = { 30, 0, 0 }, arms = { -62, 0, 24 }, fores = 34, legs = 66, shins = -112, up = -0.17, sq = 0.93, Jaw = { -4, 0, 0 } } },
	{ 0.58, "lin", { Body = { -46, 0, 0 }, Head = { 36, 0, 0 }, arms = { -76, 0, 30 }, fores = 44, legs = 74, shins = -124, up = -0.21, sq = 0.9, shake = 1 } },
	{ 0.66, "out", { Body = { 14, 0, 0 }, Head = { 24, 0, 0 }, arms = { 168, 0, 12 }, fores = 10, legs = -26, shins = -8, up = 0.03, sq = 1.1, Jaw = { -34, 0, 0 } } },
	{ 0.84, "io", { Body = { 30, 0, 0 }, Head = { 8, 0, 0 }, arms = { 196, 0, 20 }, fores = 64, legs = 58, shins = -108, sq = 1.02, Jaw = { -40, 0, 0 }, pitch = 10 } },
	{ 1, "hit", { Body = { -52, 0, 0 }, Head = { 30, 0, 0 }, arms = { 46, 10, 6 }, fores = 4, legs = 58, shins = -96, up = -0.16, sq = 0.84, Jaw = { -20, 0, 0 }, pitch = -8 } },
	{ 1.18, "lin", { Body = { -48, 0, 0 }, Head = { 34, 0, 0 }, arms = { 44, 12, 8 }, fores = 6, legs = 56, shins = -94, up = -0.15, sq = 0.95 } },
	{ 1.6, "io", REST },
})
act("biped", "charge", {
	{ 0.3, "out", { Body = { -34, 30, 0 }, Head = { 26, -26, 0 }, ArmL = { 74, 30, 0 }, ForeL = { 104, 0, 0 }, ArmR = { -52, 0, 20 }, ForeR = { 76, 0, 0 }, LegBR = { -34, 0, 0 }, ShinBR = { -30, 0, 0 }, LegBL = { 52, 0, 0 }, ShinBL = { -70, 0, 0 }, up = -0.1, Jaw = { -12, 0, 0 } } },
	{ 0.5, "io", { Body = { -38, 34, 0 }, Head = { 30, -30, 0 }, ArmL = { 78, 32, 0 }, ForeL = { 108, 0, 0 }, ArmR = { -56, 0, 22 }, ForeR = { 80, 0, 0 }, LegBR = { 30, 0, 0 }, ShinBR = { -100, 0, 0 }, LegBL = { 50, 0, 0 }, ShinBL = { -72, 0, 0 }, up = -0.09 } },
	{ 0.68, "inn", { Body = { -44, 36, 0 }, Head = { 34, -30, 0 }, ArmL = { 80, 34, 0 }, ForeL = { 112, 0, 0 }, ArmR = { -62, 0, 24 }, ForeR = { 84, 0, 0 }, LegBR = { -48, 0, 0 }, ShinBR = { -16, 0, 0 }, LegBL = { 58, 0, 0 }, ShinBL = { -84, 0, 0 }, up = -0.13, fwd = -0.1 } },
	{ 0.96, "lin", { Body = { -48, 38, 0 }, Head = { 36, -30, 0 }, ArmL = { 82, 34, 0 }, ForeL = { 116, 0, 0 }, ArmR = { -68, 0, 26 }, ForeR = { 88, 0, 0 }, LegBR = { -52, 0, 0 }, ShinBR = { -18, 0, 0 }, LegBL = { 62, 0, 0 }, ShinBL = { -90, 0, 0 }, up = -0.15, fwd = -0.14, shake = 1.2 } },
	{ 1.05, "out", { Body = { -54, 24, 0 }, Head = { 42, -20, 0 }, ArmL = { 88, 24, 0 }, ForeL = { 96, 0, 0 }, ArmR = { -84, 0, 26 }, ForeR = { 40, 0, 0 }, run = 1, up = -0.06, sq = 0.96, Jaw = { -36, 0, 0 } } },
	{ 1.38, "lin", { Body = { -54, 24, 0 }, Head = { 42, -20, 0 }, ArmL = { 88, 24, 0 }, ForeL = { 96, 0, 0 }, ArmR = { -84, 0, 26 }, ForeR = { 40, 0, 0 }, run = 1, up = -0.06, sq = 0.96, Jaw = { -36, 0, 0 } } },
	{ 1.52, "out", { Body = { 26, -20, 0 }, Head = { 6, 10, 0 }, arms = { 40, 0, 62 }, fores = 20, legs = 46, shins = -34, up = -0.08, pitch = 12 } },
	{ 1.95, "io", REST },
})
act("biped", "stomp", {
	{ 0.42, "out", { Body = { 14, -14, 8 }, Head = { 10, 14, 0 }, ArmR = { 122, 0, 46 }, ArmL = { 92, 0, -56 }, fores = 44, LegBR = { 112, 0, 0 }, ShinBR = { -118, 0, 0 }, LegBL = { -6, 0, 0 }, ShinBL = { -10, 0, 0 }, roll = 7, up = 0.02, Jaw = { -18, 0, 0 } } },
	{ 0.8, "lin", { Body = { 20, -18, 10 }, Head = { 16, 18, 0 }, ArmR = { 138, 0, 50 }, ArmL = { 104, 0, -60 }, fores = 52, LegBR = { 122, 0, 0 }, ShinBR = { -126, 0, 0 }, LegBL = { -8, 0, 0 }, ShinBL = { -8, 0, 0 }, roll = 9, up = 0.05, shake = 1 } },
	{ 1, "hit", { Body = { -34, 10, 0 }, Head = { 26, -6, 0 }, ArmR = { 22, 0, 30 }, ArmL = { 8, 0, -36 }, fores = 16, LegBR = { 46, 0, 0 }, ShinBR = { -46, 0, 0 }, LegBL = { 30, 0, 0 }, ShinBL = { -58, 0, 0 }, up = -0.1, sq = 0.86, Jaw = { -34, 0, 0 } } },
	{ 1.16, "lin", { Body = { -30, 8, 0 }, Head = { 26, -6, 0 }, ArmR = { 16, 0, 34 }, ArmL = { 4, 0, -38 }, fores = 18, LegBR = { 44, 0, 0 }, ShinBR = { -46, 0, 0 }, LegBL = { 30, 0, 0 }, ShinBL = { -56, 0, 0 }, up = -0.09, sq = 0.96 } },
	{ 1.5, "io", REST },
})
act("biped", "spin", {
	{ 0.34, "out", { Body = { -16, -62, 0 }, Head = { 8, 44, 0 }, ArmR = { 70, -70, 10 }, ArmL = { 40, 40, -64 }, fores = 40, LegBR = { -24, 0, 0 }, ShinBR = { -30, 0, 0 }, LegBL = { 40, 0, 0 }, ShinBL = { -62, 0, 0 }, yaw = -40, up = -0.09 } },
	{ 0.6, "lin", { Body = { -18, -74, 0 }, Head = { 8, 54, 0 }, ArmR = { 72, -80, 10 }, ArmL = { 42, 46, -68 }, fores = 46, LegBR = { -28, 0, 0 }, ShinBR = { -32, 0, 0 }, LegBL = { 44, 0, 0 }, ShinBL = { -70, 0, 0 }, yaw = -58, up = -0.11, shake = 0.8 } },
	{ 1, "inn", { Body = { -10, 40, 0 }, Head = { 6, -20, 0 }, arms = { 84, 0, 84 }, fores = 4, legs = 26, shins = -40, yaw = 250, turns = 1, up = -0.02, Jaw = { -36, 0, 0 } } },
	{ 1.2, "out", { Body = { -14, 34, 0 }, Head = { 8, -20, 0 }, arms = { 76, 0, 78 }, fores = 10, legs = 34, shins = -52, yaw = 352, turns = 1, up = -0.06 } },
	{ 1.6, "io", { yaw = 360, turns = 1 } },
})
act("biped", "throw", {
	{ 0.45, "out", { Body = { 18, -46, 0 }, Head = { 6, 34, 0 }, ArmR = { 178, -20, 24 }, ForeR = { 82, 0, 0 }, ArmL = { 84, 10, -16 }, ForeL = { 20, 0, 0 }, LegBL = { 44, 0, 0 }, ShinBL = { -40, 0, 0 }, LegBR = { -20, 0, 0 }, ShinBR = { -26, 0, 0 }, fwd = -0.06 } },
	{ 1, "hit", { Body = { -36, 44, 0 }, Head = { 20, -30, 0 }, ArmR = { 44, 40, 0 }, ForeR = { 2, 0, 0 }, ArmL = { -36, 0, -34 }, ForeL = { 50, 0, 0 }, LegBL = { 30, 0, 0 }, ShinBL = { -50, 0, 0 }, LegBR = { -38, 0, 0 }, ShinBR = { -10, 0, 0 }, fwd = 0.1, Jaw = { -30, 0, 0 } } },
	{ 1.3, "io", REST },
})
act("biped", "howl", {
	{ 0.3, "out", { Body = { -26, 0, 0 }, Head = { 6, 0, 0 }, arms = { 58, -50, 0 }, fores = 96, legs = 46, shins = -78, up = -0.13, sq = 0.93 } },
	{ 0.52, "out", { Body = { 17, 0, 0 }, Head = { 16, 0, 0 }, arms = { -20, 0, 74 }, fores = 58, legs = 18, shins = -30, up = 0.02, sq = 1.08, Jaw = { -46, 0, 0 }, shake = 2 } },
	{ 1, "lin", { Body = { 21, 0, 0 }, Head = { 20, 0, 0 }, arms = { -28, 0, 84 }, fores = 66, legs = 20, shins = -34, up = 0.03, sq = 1.1, Jaw = { -50, 0, 0 }, shake = 2.6 } },
	{ 1.4, "io", REST },
})
act("biped", "pray", {
	{ 0.2, "io", { Body = { -14, 0, 0 }, Head = { -22, 0, 0 }, arms = { 78, -42, 0 }, fores = 74, legs = 8, shins = -26, up = 0.04 } },
	{ 0.62, "io", { Body = { 6, 0, 0 }, Head = { 12, 0, 0 }, arms = { 86, -44, 0 }, fores = 84, legs = -8, shins = -44, up = 0.22, shake = 0.4 } },
	{ 0.86, "io", { Body = { 24, 0, 0 }, Head = { 40, 0, 0 }, arms = { 166, 0, 34 }, fores = 16, legs = -14, shins = -36, up = 0.32, sq = 1.05, Jaw = { -22, 0, 0 }, shake = 1.4 } },
	{ 1, "hit", { Body = { -44, 0, 0 }, Head = { 28, 0, 0 }, arms = { 34, 0, 26 }, fores = 4, legs = 40, shins = -70, up = -0.08, sq = 0.9, Jaw = { -36, 0, 0 } } },
	{ 1.3, "lin", { Body = { -38, 0, 0 }, Head = { 26, 0, 0 }, arms = { 28, 0, 30 }, fores = 8, legs = 38, shins = -68, up = -0.08 } },
	{ 1.8, "io", REST },
})
act("biped", "beam", {
	{ 0.12, "out", { Body = { -26, 0, 0 }, Head = { -18, 0, 0 }, arms = { 70, -58, 0 }, fores = 106, legs = 26, shins = -48, up = -0.04 } },
	{ 0.28, "lin", { Body = { -30, 0, 0 }, Head = { -22, 0, 0 }, arms = { 74, -62, 0 }, fores = 112, legs = 28, shins = -52, up = 0.02, shake = 1.6 } },
	{ 0.34, "out", { Body = { 22, 0, 0 }, Head = { 26, 0, 0 }, arms = { 84, 0, 88 }, fores = 2, legs = -12, shins = -30, up = 0.2, sq = 1.08, Jaw = { -30, 0, 0 } } },
	{ 0.66, "io", { Body = { 14, 26, 0 }, Head = { 20, 10, 0 }, arms = { 88, 0, 90 }, fores = 4, legs = -16, shins = -40, up = 0.26, yaw = 50, shake = 0.5 } },
	{ 1, "io", { Body = { 14, -22, 0 }, Head = { 20, -10, 0 }, arms = { 88, 0, 88 }, fores = 4, legs = -14, shins = -36, up = 0.22, yaw = -30, shake = 0.5 } },
	{ 1.4, "io", REST },
})
act("biped", "point", {
	{ 0.28, "out", { Body = { 14, -24, 0 }, Head = { 28, 14, 0 }, ArmR = { 176, 0, 10 }, ForeR = { 6, 0, 0 }, ArmL = { 20, 30, 0 }, ForeL = { 100, 0, 0 }, LegBR = { -14, 0, 0 }, up = 0.05, sq = 1.04 } },
	{ 0.6, "lin", { Body = { 18, -28, 0 }, Head = { 34, 16, 0 }, ArmR = { 184, 0, 8 }, ForeR = { 4, 0, 0 }, ArmL = { 18, 32, 0 }, ForeL = { 104, 0, 0 }, LegBR = { -16, 0, 0 }, up = 0.07, shake = 0.8 } },
	{ 0.7, "hit", { Body = { -26, 34, 0 }, Head = { 10, -26, 0 }, ArmR = { 88, 14, 0 }, ForeR = { 0, 0, 0 }, ArmL = { -40, 0, -24 }, ForeL = { 60, 0, 0 }, LegBL = { 44, 0, 0 }, ShinBL = { -54, 0, 0 }, LegBR = { -30, 0, 0 }, ShinBR = { -14, 0, 0 }, fwd = 0.08, up = -0.05, Jaw = { -30, 0, 0 } } },
	{ 1, "lin", { Body = { -24, 32, 0 }, Head = { 12, -24, 0 }, ArmR = { 90, 14, 0 }, ForeR = { 0, 0, 0 }, ArmL = { -42, 0, -24 }, ForeL = { 62, 0, 0 }, LegBL = { 42, 0, 0 }, ShinBL = { -52, 0, 0 }, LegBR = { -30, 0, 0 }, ShinBR = { -14, 0, 0 }, fwd = 0.08, up = -0.05 } },
	{ 1.4, "io", REST },
})
act("biped", "call", {
	{ 0.24, "out", { Body = { -20, -20, 0 }, Head = { 0, 10, 0 }, ArmR = { 30, -40, 0 }, ForeR = { 110, 0, 0 }, ArmL = { 10, 0, -30 }, ForeL = { 40, 0, 0 }, legs = 30, shins = -50, up = -0.07 } },
	{ 0.42, "out", { Body = { 20, 14, 0 }, Head = { 36, 0, 0 }, ArmR = { 180, 0, 8 }, ForeR = { 4, 0, 0 }, ArmL = { 12, 0, -58 }, ForeL = { 60, 0, 0 }, legs = 14, shins = -24, up = 0.03, sq = 1.07, Jaw = { -30, 0, 0 } } },
	{ 1, "lin", { Body = { 24, 16, 0 }, Head = { 40, 0, 0 }, ArmR = { 186, 0, 6 }, ForeR = { 6, 0, 0 }, ArmL = { 10, 0, -64 }, ForeL = { 64, 0, 0 }, legs = 16, shins = -26, up = 0.05, sq = 1.08, shake = 1.6, Jaw = { -34, 0, 0 } } },
	{ 1.2, "hit", { Body = { -30, -10, 0 }, Head = { 20, 0, 0 }, ArmR = { 40, 10, 10 }, ForeR = { 4, 0, 0 }, ArmL = { -10, 0, -40 }, legs = 34, shins = -56, up = -0.08, sq = 0.94 } },
	{ 1.6, "io", REST },
})

-- Wings, claws and a beak: the storm tengu ---------------------------------------------------------------------------
act("wing", "flap", {
	{ 0.5, "out", { Body = { 14, 0, 0 }, Head = { -2, 0, 0 }, wings = { 0, 26, 40 }, legs = 44, shins = -70, up = 0.24, sq = 1.05, tails = { -26, 0 } } },
	{ 0.84, "lin", { Body = { 18, 0, 0 }, Head = { -4, 0, 0 }, wings = { 0, 34, 54 }, legs = 52, shins = -84, up = 0.32, sq = 1.08, tails = { -32, 0 }, shake = 1, Jaw = { -14, 0, 0 } } },
	{ 1, "hit", { Body = { -34, 0, 0 }, Head = { 26, 0, 0 }, wings = { 0, -60, -34 }, legs = -40, shins = -16, up = 0.1, fwd = -0.1, sq = 0.94, tails = { 34, 0 }, Jaw = { -44, 0, 0 } } },
	{ 1.2, "lin", { Body = { -28, 0, 0 }, Head = { 24, 0, 0 }, wings = { 0, -52, -30 }, legs = -34, shins = -20, up = 0.08, fwd = -0.12, tails = { 28, 0 } } },
	{ 1.55, "io", REST },
})
act("wing", "call", {
	{ 0.24, "out", { Body = { -34, 0, 0 }, Head = { -20, 0, 0 }, wings = { 0, -40, -22 }, legs = 40, shins = -76, up = -0.08, sq = 0.93 } },
	{ 0.46, "out", { Body = { 20, 0, 0 }, Head = { 22, 0, 0 }, wings = { 0, 10, 46 }, legs = -20, shins = -34, up = 0.3, sq = 1.1, Jaw = { -46, 0, 0 }, tails = { -30, 0 } } },
	{ 1, "lin", { Body = { 24, 0, 0 }, Head = { 28, 0, 0 }, wings = { 0, 12, 56 }, legs = -24, shins = -40, up = 0.38, sq = 1.12, Jaw = { -50, 0, 0 }, tails = { -34, 0 }, shake = 2 } },
	{ 1.16, "hit", { Body = { -20, 0, 0 }, Head = { 16, 0, 0 }, wings = { 0, -34, -34 }, legs = 30, shins = -50, up = -0.02, sq = 0.92 } },
	{ 1.55, "io", REST },
})
act("wing", "slash", {
	{ 0.34, "out", { Body = { -40, -34, 0 }, Head = { 34, 26, 0 }, WingR = { 0, 60, -70 }, WingL = { 0, 30, 20 }, legs = 56, shins = -96, up = -0.06, sq = 0.93, tails = { 20, 0 } } },
	{ 0.92, "lin", { Body = { -48, -42, 0 }, Head = { 42, 32, 0 }, WingR = { 0, 70, -84 }, WingL = { 0, 34, 24 }, legs = 64, shins = -108, up = -0.09, sq = 0.9, tails = { 26, 0 }, shake = 1.2 } },
	{ 1.02, "hit", { Body = { -62, 56, -20 }, Head = { 46, -36, 0 }, WingR = { 0, -84, 30 }, WingL = { 0, -20, 70 }, legs = -50, shins = -10, up = 0.03, roll = -26, sq = 1.05, tails = { -20, 0 }, Jaw = { -40, 0, 0 } } },
	{ 1.2, "out", { Body = { -30, 40, 0 }, Head = { 26, -26, 0 }, WingR = { 0, -60, 30 }, WingL = { 0, -10, 50 }, legs = 30, shins = -56, up = -0.05, roll = 0 } },
	{ 1.5, "io", REST },
})
act("wing", "spin", {
	{ 0.2, "out", { Body = { -20, -50, 0 }, Head = { 10, 30, 0 }, wings = { 0, -70, 30 }, legs = 40, shins = -80, yaw = -50, up = 0.04, sq = 0.92 } },
	{ 0.32, "inn", { Body = { 10, 20, 0 }, Head = { 10, 0, 0 }, wings = { 0, 0, 8 }, legs = 20, shins = -90, yaw = 60, turns = 2, up = 0.3, Jaw = { -40, 0, 0 } } },
	{ 1, "lin", { Body = { 10, 20, 0 }, Head = { 10, 0, 0 }, wings = { 0, 0, 12 }, legs = 20, shins = -90, yaw = 1020, turns = 2, up = 0.4, Jaw = { -40, 0, 0 } } },
	{ 1.25, "out", { Body = { -30, 0, 0 }, wings = { 0, -40, 40 }, legs = 40, shins = -70, yaw = 1080, turns = 2, up = -0.05, sq = 0.9 } },
	{ 1.6, "io", { yaw = 1080, turns = 2 } },
})

-- Four legs and nine tails: the matriarch -------------------------------------------------------------------------------
act("fox", "tails", {
	{ 0.4, "out", { front = 40, fshins = -86, Head = { 14, 0, 0 }, Hip = { 18, 0, 0 }, legs = -10, shins = -10, tails = { 66, 26, 18 }, pitch = -12, up = -0.05, Jaw = { -10, 0, 0 } } },
	{ 0.82, "lin", { front = 46, fshins = -96, Head = { 20, 0, 0 }, Hip = { 24, 0, 0 }, legs = -12, shins = -8, tails = { 84, 34, 26 }, pitch = -16, up = -0.06, shake = 1.4, Jaw = { -18, 0, 0 } } },
	{ 1, "hit", { front = 30, fshins = -24, Head = { 26, 0, 0 }, Hip = { -20, 0, 0 }, legs = 34, shins = -60, tails = { -28, 40, 0 }, pitch = 10, up = 0.02, Jaw = { -40, 0, 0 } } },
	{ 1.2, "lin", { front = 26, fshins = -24, Head = { 24, 0, 0 }, Hip = { -16, 0, 0 }, legs = 30, shins = -54, tails = { -20, 36, 0 }, pitch = 8 } },
	{ 1.55, "io", REST },
})
act("fox", "cast", {
	{ 0.45, "out", { front = 92, fshins = -80, Head = { 28, 0, 0 }, Hip = { -8, 0, 0 }, legs = 36, shins = -30, tails = { 30, 22, 0 }, pitch = 40, up = 0.05, Jaw = { -14, 0, 0 } } },
	{ 0.85, "lin", { front = 100, fshins = -90, Head = { 34, 0, 0 }, Hip = { -10, 0, 0 }, legs = 40, shins = -32, tails = { 44, 28, 0 }, pitch = 46, up = 0.08, Jaw = { -20, 0, 0 }, shake = 1 } },
	{ 1, "hit", { front = 30, fshins = -8, Head = { -10, 0, 0 }, Hip = { 10, 0, 0 }, legs = -20, shins = -20, tails = { 10, 26, 0 }, pitch = -12, up = -0.04, Jaw = { -36, 0, 0 } } },
	{ 1.45, "io", REST },
})
act("fox", "howl", {
	{ 0.26, "out", { front = 26, fshins = -70, Head = { -26, 0, 0 }, tails = { 0, 6, 0 }, pitch = -10, up = -0.06 } },
	{ 0.5, "out", { front = -10, fshins = -6, Head = { 62, 0, 0 }, Hip = { 10, 0, 0 }, legs = 24, shins = -54, tails = { 40, 34, 0 }, pitch = 18, Jaw = { -44, 0, 0 }, shake = 1.6 } },
	{ 1, "lin", { front = -12, fshins = -4, Head = { 70, 0, 0 }, Hip = { 12, 0, 0 }, legs = 26, shins = -58, tails = { 52, 40, 0 }, pitch = 21, Jaw = { -50, 0, 0 }, shake = 2.4 } },
	{ 1.45, "io", REST },
})
act("fox", "pray", {
	{ 0.2, "io", { front = 34, fshins = -64, Head = { -34, 0, 0 }, tails = { 10, 14, 0 }, pitch = -8, up = -0.04 } },
	{ 0.6, "io", { front = 16, fshins = -60, Head = { 24, 0, 0 }, legs = 16, shins = -46, tails = { 60, 32, 10 }, pitch = 12, up = 0.3, shake = 0.4 } },
	{ 0.9, "lin", { front = 26, fshins = -80, Head = { 48, 0, 0 }, legs = 22, shins = -56, tails = { 84, 40, 16 }, pitch = 20, up = 0.42, shake = 1.4, Jaw = { -26, 0, 0 } } },
	{ 1, "hit", { front = 34, fshins = -20, Head = { 0, 0, 0 }, legs = -16, shins = -10, tails = { -10, 44, 0 }, pitch = -10, up = -0.02, Jaw = { -46, 0, 0 } } },
	{ 1.35, "lin", { front = 30, fshins = -20, Head = { 6, 0, 0 }, legs = -12, shins = -14, tails = { 0, 38, 0 }, pitch = -6 } },
	{ 1.8, "io", REST },
})
act("fox", "slash", {
	{ 0.34, "out", { front = 44, fshins = -96, Head = { 24, 20, 0 }, Hip = { 12, -14, 0 }, legs = 46, shins = -84, tails = { 34, 10, 0 }, pitch = -9, up = -0.12, Jaw = { -10, 0, 0 } } },
	{ 0.92, "lin", { front = 50, fshins = -106, Head = { 30, 24, 0 }, Hip = { 16, -18, 0 }, legs = 54, shins = -96, tails = { 44, 12, 0 }, pitch = -11, up = -0.15, shake = 1.2, Jaw = { -16, 0, 0 } } },
	{ 1.02, "hit", { front = 86, fshins = -8, Head = { 16, -20, 0 }, Hip = { -14, 16, 0 }, legs = -66, shins = -8, tails = { -24, 6, 0 }, pitch = 6, up = 0.08, roll = -18, Jaw = { -46, 0, 0 } } },
	{ 1.2, "out", { front = 40, fshins = -46, Head = { 10, 0, 0 }, legs = 20, shins = -40, tails = { 20, 16, 0 }, up = -0.05 } },
	{ 1.5, "io", REST },
})
act("fox", "spin", {
	{ 0.2, "out", { front = 40, fshins = -90, Head = { 10, 30, 0 }, tails = { 40, 8, 0 }, yaw = -46, pitch = -8, up = -0.08 } },
	{ 0.34, "inn", { front = 60, fshins = -40, Head = { 14, -10, 0 }, legs = -30, shins = -40, tails = { 14, 40, 0 }, yaw = 50, turns = 2, up = 0.2, Jaw = { -30, 0, 0 } } },
	{ 1, "lin", { front = 60, fshins = -46, Head = { 14, -10, 0 }, legs = -30, shins = -46, tails = { 10, 46, 0 }, yaw = 1040, turns = 2, up = 0.28, Jaw = { -30, 0, 0 } } },
	{ 1.25, "out", { front = 34, fshins = -56, tails = { 34, 24, 0 }, yaw = 1080, turns = 2, up = -0.05 } },
	{ 1.6, "io", { yaw = 1080, turns = 2 } },
})
A.fox.call = A.fox.howl
act("fox", "leap", {
	{ 0.4, "out", { front = 52, fshins = -104, Head = { 22, 0, 0 }, Hip = { 14, 0, 0 }, legs = 58, shins = -104, tails = { 40, 8, 0 }, pitch = -6, up = -0.18, sq = 0.92 } },
	{ 0.6, "lin", { front = 56, fshins = -110, Head = { 28, 0, 0 }, Hip = { 16, 0, 0 }, legs = 64, shins = -112, tails = { 48, 8, 0 }, pitch = -8, up = -0.21, sq = 0.89, shake = 1 } },
	{ 0.72, "out", { front = 96, fshins = -30, Head = { 20, 0, 0 }, Hip = { -16, 0, 0 }, legs = -58, shins = -12, tails = { -20, 12, 0 }, pitch = 26, up = 0.04, sq = 1.08, Jaw = { -30, 0, 0 } } },
	{ 1, "hit", { front = 24, fshins = -14, Head = { -8, 0, 0 }, Hip = { 18, 0, 0 }, legs = 36, shins = -70, tails = { 44, 20, 0 }, pitch = -16, up = -0.12, sq = 0.86, Jaw = { -40, 0, 0 } } },
	{ 1.2, "lin", { front = 26, fshins = -20, Head = { 4, 0, 0 }, legs = 34, shins = -64, tails = { 30, 18, 0 }, pitch = -10, up = -0.1, sq = 0.95 } },
	{ 1.6, "io", REST },
})
act("fox", "stomp", {
	{ 0.5, "out", { front = 104, fshins = -70, Head = { 34, 0, 0 }, Hip = { -12, 0, 0 }, legs = 44, shins = -40, tails = { 26, 14, 0 }, pitch = 44, up = 0.1, Jaw = { -24, 0, 0 } } },
	{ 0.84, "lin", { front = 114, fshins = -80, Head = { 40, 0, 0 }, Hip = { -14, 0, 0 }, legs = 48, shins = -42, tails = { 32, 14, 0 }, pitch = 50, up = 0.14, shake = 1.2, Jaw = { -30, 0, 0 } } },
	{ 1, "hit", { front = 18, fshins = -6, Head = { -18, 0, 0 }, Hip = { 14, 0, 0 }, legs = -14, shins = -30, tails = { 50, 24, 0 }, pitch = -14, up = -0.08, sq = 0.9, Jaw = { -40, 0, 0 } } },
	{ 1.18, "lin", { front = 20, fshins = -12, Head = { -10, 0, 0 }, legs = -8, shins = -34, tails = { 36, 20, 0 }, pitch = -10, up = -0.06, sq = 0.97 } },
	{ 1.5, "io", REST },
})
act("fox", "charge", {
	{ 0.4, "out", { front = 60, fshins = -110, Head = { -30, 0, 0 }, Hip = { 10, 0, 0 }, legs = 30, shins = -60, tails = { 30, 8, 0 }, pitch = -12, up = -0.08, fwd = -0.1 } },
	{ 0.95, "lin", { front = 30, fshins = -60, Head = { -42, 0, 0 }, Hip = { 14, 0, 0 }, legs = 44, shins = -80, tails = { 44, 8, 0 }, pitch = -16, up = -0.12, fwd = -0.16, shake = 1.6 } },
	{ 1.05, "out", { Head = { -20, 0, 0 }, Hip = { -6, 0, 0 }, tails = { -14, 12, 0 }, run = 1, up = 0, sq = 1.04, Jaw = { -34, 0, 0 } } },
	{ 1.38, "lin", { Head = { -16, 0, 0 }, Hip = { -6, 0, 0 }, tails = { -14, 12, 0 }, run = 1, up = 0, sq = 1.04, Jaw = { -34, 0, 0 } } },
	{ 1.55, "out", { front = -20, fshins = -14, Head = { 44, 0, 0 }, legs = 40, shins = -50, tails = { 30, 18, 0 }, pitch = 14, up = -0.06 } },
	{ 1.95, "io", REST },
})
act("fox", "breath", {
	{ 0.24, "out", { front = 20, fshins = -40, Head = { 52, 0, 0 }, Hip = { 8, 0, 0 }, tails = { 30, 14, 0 }, pitch = 10, up = 0.02, sq = 1.05, Jaw = { -6, 0, 0 } } },
	{ 0.42, "lin", { front = 24, fshins = -44, Head = { 60, 0, 0 }, Hip = { 10, 0, 0 }, tails = { 36, 16, 0 }, pitch = 13, sq = 1.08, shake = 1.6, Jaw = { -8, 0, 0 } } },
	{ 0.5, "hit", { front = 34, fshins = -30, Head = { -14, -30, 0 }, legs = -10, shins = -24, tails = { 10, 24, 0 }, pitch = -8, fwd = 0.06, Jaw = { -52, 0, 0 } } },
	{ 1, "io", { front = 34, fshins = -30, Head = { -14, 34, 0 }, legs = -10, shins = -24, tails = { 14, 28, 0 }, pitch = -8, fwd = 0.06, shake = 1, Jaw = { -54, 0, 0 } } },
	{ 1.35, "io", REST },
})

-- what the others borrow from their own kind
act("biped", "slash", {
	{ 0.34, "out", { Body = { -18, -58, 0 }, Head = { 12, 46, 0 }, ArmR = { 96, -76, 20 }, ForeR = { 70, 0, 0 }, ArmL = { 60, 20, -20 }, ForeL = { 60, 0, 0 }, LegBR = { -30, 0, 0 }, ShinBR = { -30, 0, 0 }, LegBL = { 50, 0, 0 }, ShinBL = { -76, 0, 0 }, up = -0.11 } },
	{ 0.92, "lin", { Body = { -22, -68, 0 }, Head = { 14, 54, 0 }, ArmR = { 104, -86, 24 }, ForeR = { 80, 0, 0 }, ArmL = { 64, 22, -22 }, ForeL = { 64, 0, 0 }, LegBR = { -34, 0, 0 }, ShinBR = { -34, 0, 0 }, LegBL = { 56, 0, 0 }, ShinBL = { -86, 0, 0 }, up = -0.13, shake = 1.2 } },
	{ 1.02, "hit", { Body = { -24, 58, 0 }, Head = { 12, -40, 0 }, ArmR = { 82, 66, 0 }, ForeR = { 2, 0, 0 }, ArmL = { -40, 0, -40 }, ForeL = { 30, 0, 0 }, LegBR = { 42, 0, 0 }, ShinBR = { -50, 0, 0 }, LegBL = { -30, 0, 0 }, ShinBL = { -12, 0, 0 }, up = -0.06, roll = -8, Jaw = { -34, 0, 0 } } },
	{ 1.2, "lin", { Body = { -20, 52, 0 }, Head = { 12, -36, 0 }, ArmR = { 74, 70, 0 }, ForeR = { 8, 0, 0 }, ArmL = { -36, 0, -40 }, ForeL = { 34, 0, 0 }, LegBR = { 38, 0, 0 }, ShinBR = { -50, 0, 0 }, up = -0.06 } },
	{ 1.5, "io", REST },
})
A.biped.cast, A.biped.breath, A.biped.flap, A.biped.coil = A.biped.call, A.biped.beam, A.biped.howl, A.biped.spin
act("wing", "leap", {
	{ 0.4, "out", { Body = { 26, 0, 0 }, Head = { 6, 0, 0 }, wings = { 0, 20, 50 }, legs = 40, shins = -80, up = 0.42, sq = 1.08, tails = { -26, 0 } } },
	{ 0.72, "lin", { Body = { 30, 0, 0 }, Head = { 8, 0, 0 }, wings = { 0, 26, 62 }, legs = 48, shins = -92, up = 0.52, shake = 1, tails = { -30, 0 }, Jaw = { -20, 0, 0 } } },
	{ 1, "hit", { Body = { -66, 0, 0 }, Head = { 52, 0, 0 }, wings = { 0, -70, -10 }, legs = 70, shins = -20, up = -0.04, sq = 0.9, tails = { 30, 0 }, Jaw = { -44, 0, 0 } } },
	{ 1.2, "lin", { Body = { -50, 0, 0 }, Head = { 40, 0, 0 }, wings = { 0, -50, 20 }, legs = 56, shins = -40, up = -0.06, sq = 0.96 } },
	{ 1.6, "io", REST },
})
A.wing.cast, A.wing.howl, A.wing.pray, A.wing.charge, A.wing.breath, A.wing.stomp = A.wing.call, A.wing.call, A.wing.call, A.wing.slash, A.wing.flap, A.wing.flap

-- A long armoured body: the centipede ---------------------------------------------------------------------------------------
act("worm", "breath", {
	{ 0.2, "out", { coil = 0.9, Head = { 24, 0, 0 }, Jaw = { -8, 0, 0 }, fwd = -0.1 } },
	{ 0.42, "lin", { coil = 1.15, Head = { 40, 0, 0 }, Jaw = { -16, 0, 0 }, fwd = -0.16, shake = 1.6 } },
	{ 0.5, "out", { coil = 0.35, Head = { -16, 44, 0 }, Jaw = { -56, 0, 0 }, fwd = 0.1, yaw = -34 } },
	{ 1, "io", { coil = 0.4, Head = { -16, -44, 0 }, Jaw = { -58, 0, 0 }, fwd = 0.1, yaw = 34, shake = 0.9 } },
	{ 1.4, "io", REST },
})
act("worm", "cast", {
	{ 0.45, "out", { coil = 1.1, Head = { 30, 0, 0 }, Jaw = { -14, 0, 0 } } },
	{ 0.86, "lin", { coil = 1.3, Head = { 44, 0, 0 }, Jaw = { -30, 0, 0 }, shake = 1.8 } },
	{ 1, "hit", { coil = -0.5, Head = { -40, 0, 0 }, Jaw = { -54, 0, 0 }, up = -0.04 } },
	{ 1.45, "io", REST },
})
act("worm", "coil", {
	{ 0.3, "io", { curl = 200, Head = { 16, 20, 0 }, Jaw = { -8, 0, 0 } } },
	{ 0.84, "io", { curl = 330, coil = 0.25, Head = { 34, 30, 0 }, Jaw = { -26, 0, 0 }, shake = 1.2 } },
	{ 1, "hit", { curl = 60, coil = -0.4, Head = { -10, -20, 0 }, Jaw = { -52, 0, 0 }, yaw = 120, turns = 1 } },
	{ 1.3, "out", { curl = 20, Head = { 0, 0, 0 }, yaw = 330, turns = 1 } },
	{ 1.6, "io", { yaw = 360, turns = 1 } },
})
act("worm", "burrow", {
	{ 0.45, "out", { coil = 1.4, Head = { 30, 0, 0 }, Jaw = { -30, 0, 0 }, shake = 1 } },
	{ 1, "inn", { coil = -1, Head = { -60, 0, 0 }, Jaw = { -40, 0, 0 }, pitch = -34, up = -1.1 } },
	{ 4, "lin", { coil = -1, Head = { -60, 0, 0 }, pitch = -34, up = -1.6 } },
})
act("worm", "erupt", {
	{ 0.02, "lin", { coil = 1.5, Head = { 60, 0, 0 }, Jaw = { -56, 0, 0 }, pitch = 46, up = -0.9 } },
	{ 0.4, "out", { coil = 1.6, Head = { 40, 0, 0 }, Jaw = { -60, 0, 0 }, pitch = 34, up = 0.6, yaw = 60, turns = 1 } },
	{ 1, "inn", { coil = -0.3, Head = { -20, 0, 0 }, Jaw = { -30, 0, 0 }, up = -0.05, yaw = 340, turns = 1 } },
	{ 1.4, "io", { yaw = 360, turns = 1 } },
})
act("worm", "howl", {
	{ 0.4, "out", { coil = 1.4, Head = { 40, 0, 0 }, Jaw = { -50, 0, 0 }, up = 0.02, shake = 1.6 } },
	{ 1, "lin", { coil = 1.6, Head = { 54, 0, 0 }, Jaw = { -60, 0, 0 }, up = 0.04, shake = 3 } },
	{ 1.5, "io", REST },
})
act("worm", "spin", {
	{ 0.18, "out", { curl = 150, coil = 0.4, yaw = -40, Jaw = { -20, 0, 0 } } },
	{ 1, "lin", { curl = 260, coil = 0.5, yaw = 1060, turns = 2, Jaw = { -46, 0, 0 }, Head = { 20, 0, 0 } } },
	{ 1.25, "out", { curl = 40, coil = -0.2, yaw = 1080, turns = 2 } },
	{ 1.6, "io", { yaw = 1080, turns = 2 } },
})
act("worm", "stomp", {
	{ 0.6, "out", { coil = 1.5, Head = { 44, 0, 0 }, Jaw = { -30, 0, 0 }, up = 0.04 } },
	{ 0.82, "lin", { coil = 1.7, Head = { 56, 0, 0 }, Jaw = { -36, 0, 0 }, up = 0.05, shake = 1.2 } },
	{ 1, "hit", { coil = -0.6, Head = { -50, 0, 0 }, Jaw = { -20, 0, 0 }, up = -0.05 } },
	{ 1.4, "io", REST },
})

-- Eight heads on eight necks: the hydra -------------------------------------------------------------------------------------------
act("hydra", "breath", {
	{ 0.36, "out", { coil = 0.9, heads = { 34, 6, 6 }, fwd = -0.06 } },
	{ 0.44, "lin", { coil = 1.1, heads = { 46, 8, 6 }, fwd = -0.09, shake = 1.4 } },
	{ 0.52, "out", { coil = -0.3, heads = { -26, 14, 8 }, fwd = 0.08, yaw = -26 } },
	{ 1, "io", { coil = -0.2, heads = { -22, 14, 8 }, fwd = 0.08, yaw = 26, shake = 0.8 } },
	{ 1.5, "io", REST },
})
act("hydra", "cast", {
	{ 0.5, "out", { coil = 1.1, heads = { 40, 10, 10 }, up = 0.03 } },
	{ 0.86, "lin", { coil = 1.3, heads = { 54, 12, 10 }, up = 0.05, shake = 1.6 } },
	{ 1, "hit", { coil = -0.7, heads = { -44, 16, 14 }, up = -0.03 } },
	{ 1.5, "io", REST },
})
act("hydra", "coil", {
	{ 0.5, "io", { coil = 0.6, heads = { 20, -8, 8 }, yaw = -40 } },
	{ 0.86, "lin", { coil = 0.8, heads = { 30, -10, 8 }, yaw = -54, shake = 1.2 } },
	{ 1, "hit", { coil = -0.4, heads = { -14, 24, 10 }, yaw = 150, turns = 1 } },
	{ 1.35, "out", { heads = { 0, 16, 6 }, yaw = 340, turns = 1 } },
	{ 1.7, "io", { yaw = 360, turns = 1 } },
})
act("hydra", "tails", {
	{ 0.8, "out", { coil = 1.2, heads = { 50, 22, 12 }, up = 0.04, shake = 1 } },
	{ 1, "hit", { coil = -0.8, heads = { -50, 26, 0 }, up = -0.04 } },
	{ 1.2, "lin", { coil = -0.7, heads = { -46, 26, 0 }, up = -0.04 } },
	{ 1.6, "io", REST },
})
act("hydra", "call", {
	{ 0.4, "out", { coil = 1.3, heads = { 56, 12, 14 }, up = 0.04 } },
	{ 1, "lin", { coil = 1.5, heads = { 70, 14, 16 }, up = 0.06, shake = 2.4 } },
	{ 1.5, "io", REST },
})
act("hydra", "spin", {
	{ 0.2, "out", { coil = 0.4, heads = { 10, 10, 6 }, yaw = -40 } },
	{ 1, "lin", { coil = 0.2, heads = { -10, 24, 10 }, yaw = 700, turns = 1 } },
	{ 1.4, "out", { yaw = 720, turns = 1 } },
})
A.hydra.pray = A.hydra.call
A.worm.tails, A.worm.call, A.worm.charge, A.worm.pray, A.worm.slash, A.worm.leap = A.worm.coil, A.worm.howl, A.worm.breath, A.worm.howl, A.worm.breath, A.worm.stomp

BossAnim.Kind = { onichief = "biped", mountain = "biped", sentinel = "biped", stormtengu = "wing", matriarch = "fox", centipede = "worm", hydra = "hydra",
	mammoth = "fox", leviathan = "worm", pharaoh = "biped", matron = "biped", furnace = "biped", count = "biped", drake = "fox", boneking = "biped", roc = "wing", voidking = "biped" }

function BossAnim.Has(kind, name)
	local build = BossAnim.Kind[kind]
	return build ~= nil and A[build][name] ~= nil
end

-- Poses the rig t seconds into a move whose impact comes after `len` seconds. Returns false once it is over, otherwise
-- the way the whole body moves: { pitch, yaw, roll (radians), up, fwd (body heights), sq }.
local out = {}
function BossAnim.Step(rig, kind, name, t, len, now, dt, mirror)
	local def = A[BossAnim.Kind[kind]][name]
	local keys = def.keys
	local function when(k)
		return k[1] <= 1 and k[1] * len or len + k[1] - 1
	end
	local last = keys[#keys]
	if t >= when(last) then
		return false
	end
	local from, to, a = REST, keys[1][3], 0
	local t0 = 0
	for i, k in ipairs(keys) do
		local t1 = when(k)
		if t < t1 then
			to = k[3]
			from = i > 1 and keys[i - 1][3] or REST
			a = EASE[k[2]](math.clamp((t - t0) / math.max(1e-3, t1 - t0), 0, 1))
			break
		end
		t0 = t1
	end
	out.pitch, out.yaw, out.roll, out.up, out.fwd, out.sq = 0, 0, 0, 0, 0, 1
	local coil, curl, shake, run = 0, 0, 0, 0
	local blend = 1 - math.exp(-34 * dt)
	for _, key in ipairs(def.list) do
		local p, q = from[key], to[key]
		if type(p or q) == "table" then
			local x0, y0, z0 = 0, 0, 0
			if p then
				x0, y0, z0 = p[1], p[2], p[3]
			end
			local x1, y1, z1 = 0, 0, 0
			if q then
				x1, y1, z1 = q[1], q[2], q[3]
			end
			local x, y, z = x0 + (x1 - x0) * a, y0 + (y1 - y0) * a, z0 + (z1 - z0) * a
			local j = key
			if mirror then
				-- the same move from the other side
				local side = string.sub(j, -1)
				if side == "R" or side == "L" then
					j = string.sub(j, 1, -2) .. (side == "R" and "L" or "R")
				end
				y, z = -y, -z
			end
			rig:ease(j, x, y, z, blend, dt, 0.68)
		else
			local rest = key == "sq" and 1 or 0
			-- a turn that ends where it began must not unwind
			local v0, v1 = p or rest, q or rest
			local v = v0 + (v1 - v0) * a
			if key == "coil" then
				coil = v
			elseif key == "curl" then
				curl = v
			elseif key == "shake" then
				shake = v
			elseif key == "run" then
				run = v
			elseif key == "pitch" or key == "yaw" or key == "roll" then
				out[key] = rad(v)
			elseif key ~= "turns" then
				out[key] = v
			end
		end
	end
	if mirror then
		out.yaw, out.roll = -out.yaw, -out.roll
	end
	rig.coil = coil
	if curl ~= 0 or rig.curled then
		rig.curled = curl ~= 0
		local spine = rig.soft.spines[1]
		if spine then
			for i = 1, #spine.list do
				rig:turn(spine.list[i].name, 0, curl / #spine.list, 0)
			end
		end
	end
	if run > 0.5 then
		-- pounding steps under a lowered shoulder
		for i, s in ipairs({ "R", "L" }) do
			local p = now * 26 + i * math.pi
			rig:ease("LegB" .. s, sin(p) * 62 + 14, 0, 0, blend, dt, 0.8)
			rig:ease("ShinB" .. s, -math.max(0, math.cos(p)) * 88 - 10, 0, 0, blend, dt, 0.8)
		end
		out.up += math.abs(sin(now * 26)) * 0.03
	end
	if shake > 0 then
		out.roll += sin(now * 47) * 0.006 * shake
		out.pitch += sin(now * 53) * 0.006 * shake
		out.fwd += sin(now * 61) * 0.004 * shake
	end
	return out
end

-- Down on its knees, seeing stars: how a boss looks while its Break lasts. Returns the same as Step.
function BossAnim.Dazed(rig, kind, t, left, now, dt)
	local build = BossAnim.Kind[kind]
	local blend = 1 - math.exp(-(t < 0.3 and 20 or 9) * dt)
	local w = sin(now * 1.9)
	local k = math.clamp(left / 0.35, 0, 1) * math.clamp(t / 0.2, 0, 1)
	out.pitch, out.yaw, out.roll, out.up, out.fwd, out.sq = rad(-7 * k), 0, rad(w * 3.4 * k), 0, 0, 1
	local function set(j, x, y, z)
		rig:ease(j, x * k, (y or 0) * k, (z or 0) * k, blend, dt, 0.6)
	end
	set("Head", -26 + w * 5, w * 16, w * 9)
	set("Jaw", -22 - 4 * w)
	rig.coil = -0.25 * k
	if build == "fox" then
		for _, s in ipairs({ "R", "L" }) do
			set("LegF" .. s, 54)
			set("ShinF" .. s, -108)
			set("LegB" .. s, 16)
			set("ShinB" .. s, -30)
		end
		for i = 1, 5 do
			set(i == 1 and "Tail" or "Tail" .. i, -34, (i - 3) * 16)
		end
		out.up = -0.13 * k
	elseif build == "biped" or build == "wing" then
		set("Body", -34 + w * 4, w * 6)
		set("LegBR", 14)
		set("ShinBR", -104)
		set("LegBL", 84)
		set("ShinBL", -88)
		for i, s in ipairs({ "R", "L" }) do
			local m = i == 1 and 1 or -1
			set("Arm" .. s, 34 + w * 6 * m, 0, 12 * m)
			set("Fore" .. s, 10)
			set("Wing" .. s, 0, -10 * m, 34 * m)
		end
		out.up = -0.2 * k
	elseif build == "hydra" then
		for i = 0, 7 do
			set(i == 3 and "Head" or "Head" .. i, -34 + sin(now * 1.7 + i) * 8, sin(now * 1.3 + i * 2) * 20)
		end
	end
	return out
end

return BossAnim
