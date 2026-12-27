-- StarterPlayer.StarterPlayerScripts.Client.Gait (ModuleScript)
-- How a body stands, walks, runs, jumps and falls, worked out every frame instead of played back. A foot that is down stays
-- where it is while the body travels over it; hips, chest, shoulders and head answer each other; and everybody carries himself
-- the way his guardian does. Gait only says how the joints should stand (g.pose, g.off): CharAnim lays it under the fighting.
local Gait = {}
local rad, sin, cos, sqrt, abs, pi, exp = math.rad, math.sin, math.cos, math.sqrt, math.abs, math.pi, math.exp
local clamp, max, min, acos, atan2, asin, noise = math.clamp, math.max, math.min, math.acos, math.atan2, math.asin, math.noise
local TAU = 2 * pi

local function smooth(a)
	a = clamp(a, 0, 1)
	return a * a * (3 - 2 * a)
end
local function mix(a, b, k)
	return a + (b - a) * k
end
local function turn(x, y, z)
	return CFrame.fromEulerAnglesYXZ(rad(x), rad(y), rad(z))
end

-- A carriage. arms: 0 they pump, 1 they trail behind like a ninja's; lean: degrees forward at a run; low: studs the hips
-- hang below straight legs; bounce: how much the body rises and falls; wide: studs between middle and foot;
-- idle: the upper body at rest; feet: where they stand { right x, z, left x, z }; heavy: he carries a sword too big for him
local function style(o)
	return {
		arms = o.arms or 0, lean = o.lean or 9, low = o.low or 0.07, bounce = o.bounce or 1, wide = o.wide or 0.5, heavy = o.heavy, hunch = o.hunch or 0,
		idle = o.idle or {}, feet = o.feet or { 0.52, 0.16, -0.5, -0.12 }, toes = o.toes or 10, sway = o.sway or 1, blade = o.blade,
	}
end
Gait.Styles = {
	default = style({}),
	monk = style({ low = 0.14, idle = { Waist = { -3, -8, 0 }, Neck = { 2, 8, 0 }, RightShoulder = { 26, 10, 6 }, RightElbow = { 74, 0, 0 }, LeftShoulder = { 34, -8, -4 }, LeftElbow = { 62, 0, 0 } }, feet = { 0.56, 0.3, -0.5, -0.3 } }),
	jade = style({ arms = 0.7, lean = 12, idle = { Waist = { 0, 6, 0 }, RightShoulder = { 10, 0, 12 }, LeftShoulder = { 28, -30, 0 }, LeftElbow = { 84, 0, 0 } } }),
	tide = style({ bounce = 0.8, idle = { Waist = { 2, 0, 0 }, RightShoulder = { 16, 0, 20 }, RightElbow = { 30, 0, 0 }, LeftShoulder = { 16, 0, -20 }, LeftElbow = { 30, 0, 0 } }, sway = 1.6 }),
	ember = style({ lean = 13, low = 0.16, idle = { Waist = { -6, -12, 0 }, Neck = { 6, 12, 0 }, RightShoulder = { -8, 0, 20 }, RightElbow = { 40, 0, 0 }, LeftShoulder = { 14, 0, -16 }, LeftElbow = { 44, 0, 0 } }, feet = { 0.62, 0.34, -0.54, -0.3 } }),
	frost = style({ arms = 0.85, lean = 13, low = 0.1, bounce = 0.7, idle = { Waist = { -2, -20, 0 }, Neck = { 2, 20, 0 }, RightShoulder = { 24, 44, 0 }, RightElbow = { 66, 0, 0 }, LeftShoulder = { 0, 0, -12 }, LeftElbow = { 36, 0, 0 } }, feet = { 0.5, 0.34, -0.46, -0.32 } }),
	bloom = style({ bounce = 0.9, idle = { Waist = { 2, -10, 3 }, Neck = { 0, 10, -4 }, RightShoulder = { 6, 0, 14 }, LeftShoulder = { 22, 20, 0 }, LeftElbow = { 70, 0, 0 } }, feet = { 0.4, 0.12, -0.44, -0.26 } }),
	storm = style({ lean = 11, low = 0.18, bounce = 1.3, wide = 0.58, idle = { Waist = { -5, 0, 0 }, Neck = { 6, 0, 0 }, RightShoulder = { 12, 0, 24 }, RightElbow = { 52, 0, 0 }, LeftShoulder = { 12, 0, -24 }, LeftElbow = { 52, 0, 0 } }, feet = { 0.74, 0.1, -0.74, -0.1 } }),
	tengu = style({ arms = 1, lean = 17, bounce = 0.8, idle = { Waist = { -4, 10, 0 }, RightShoulder = { -14, 0, 22 }, RightElbow = { 22, 0, 0 }, LeftShoulder = { 44, -24, 0 }, LeftElbow = { 92, 0, 0 } } }),
	colossus = style({ lean = 8, low = 0.2, bounce = 1.45, wide = 0.62, idle = { Waist = { -8, 0, 0 }, Neck = { 8, 0, 0 }, RightShoulder = { 14, 0, 26 }, RightElbow = { 34, 0, 0 }, LeftShoulder = { 14, 0, -26 }, LeftElbow = { 34, 0, 0 } }, feet = { 0.78, 0.06, -0.78, -0.06 } }),
	solar = style({ lean = 7, idle = { Waist = { 5, 0, 0 }, Neck = { -3, 0, 0 }, RightShoulder = { 0, 0, 14 }, LeftShoulder = { 0, 0, -14 } }, feet = { 0.6, 0.04, -0.6, -0.04 } }),
	lunar = style({ arms = 0.8, lean = 13, bounce = 0.75, idle = { Waist = { 2, 10, 0 }, Neck = { 0, -8, 0 }, RightShoulder = { 30, 14, 10 }, RightElbow = { 50, 0, 0 }, LeftShoulder = { -8, 0, -14 } }, feet = { 0.4, 0.26, -0.42, -0.22 } }),
	celestial = style({ arms = 0.6, low = 0.12, idle = { Waist = { -4, -10, 0 }, Neck = { 4, 10, 0 }, RightShoulder = { 30, -10, 14 }, RightElbow = { 80, 0, 0 }, LeftShoulder = { 20, 0, -12 } } }),
	asura = style({ lean = 14, low = 0.2, bounce = 1.15, idle = { Waist = { -8, -10, 0 }, Neck = { 8, 10, 0 }, RightShoulder = { 34, 12, 6 }, RightElbow = { 88, 0, 0 }, LeftShoulder = { 44, -10, 0 }, LeftElbow = { 78, 0, 0 } }, feet = { 0.6, 0.36, -0.54, -0.34 } }),
	kirin = style({ arms = 1, lean = 18, bounce = 0.8, idle = { Waist = { -4, -14, 0 }, Neck = { 2, 14, 0 }, RightShoulder = { 20, -20, 14 }, RightElbow = { 60, 0, 0 }, LeftShoulder = { 46, -10, 0 }, LeftElbow = { 20, 0, 0 } } }),
	reaper = style({ arms = 0.9, lean = 16, low = 0.16, bounce = 0.7, idle = { Waist = { -12, -12, 0 }, Neck = { 10, 14, 0 }, RightShoulder = { 14, -10, 10 }, RightElbow = { 40, 0, 0 }, LeftShoulder = { 14, 0, -8 } } }),
	fan = style({ arms = 0.5, bounce = 0.8, idle = { Waist = { 2, 12, 2 }, Neck = { 0, -10, -3 }, RightShoulder = { 44, 26, 4 }, RightElbow = { 86, 0, 0 }, LeftShoulder = { 4, 0, -20 } }, feet = { 0.36, -0.2, -0.42, 0.14 } }),
	prism = style({ arms = 0.6, idle = { Waist = { 2, -10, 0 }, Neck = { 0, 10, 0 }, RightShoulder = { 8, 0, 14 }, LeftShoulder = { 36, -10, 0 }, LeftElbow = { 56, 0, 0 } } }),
	crimson = style({ arms = 0.9, lean = 14, bounce = 0.7, idle = { Waist = { 0, -18, 0 }, Neck = { 0, 18, 0 }, RightShoulder = { 26, -16, 6 }, RightElbow = { 30, 0, 0 }, LeftShoulder = { -20, 0, -20 }, LeftElbow = { 70, 0, 0 } }, feet = { 0.44, 0.3, -0.4, -0.3 } }),
	wyrm = style({ lean = 12, low = 0.2, bounce = 1.2, wide = 0.58, idle = { Waist = { -8, -8, 0 }, Neck = { 8, 10, 0 }, RightShoulder = { -8, 0, 20 }, RightElbow = { 30, 0, 0 }, LeftShoulder = { 30, 0, -16 }, LeftElbow = { 60, 0, 0 } }, feet = { 0.74, 0.16, -0.7, -0.16 } }),
	chrono = style({ arms = 0.4, bounce = 0.6, idle = { Waist = { 3, 0, 0 }, Neck = { -2, 0, 0 }, RightShoulder = { 6, 0, 10 }, LeftShoulder = { 40, 36, 0 }, LeftElbow = { 96, 0, 0 } }, feet = { 0.34, 0.06, -0.34, -0.06 } }),
	eclipse = style({ arms = 0.5, bounce = 0.7, idle = { Waist = { 3, 8, 0 }, Neck = { 2, -6, 0 }, RightShoulder = { 12, 0, 14 }, RightElbow = { 24, 0, 0 }, LeftShoulder = { 28, -18, 0 }, LeftElbow = { 40, 0, 0 } } }),
	varekh1 = style({ arms = 0.8, lean = 15, bounce = 0.6, idle = { Waist = { -12, 0, 0 }, Neck = { 12, 6, 4 }, RightShoulder = { 14, 0, 6 }, LeftShoulder = { 14, 0, -6 } }, sway = 1.8 }),
	varekh2 = style({ arms = 0.6, idle = { Waist = { 2, 10, 0 }, Neck = { 0, -10, 0 }, RightShoulder = { 40, 6, 16 }, RightElbow = { 50, 0, 0 }, RightWrist = { 30, 0, 0 }, LeftShoulder = { -6, 0, -14 } } }),
	varekh3 = style({ idle = { Waist = { 0, -14, 0 }, Neck = { 0, 14, 0 }, RightShoulder = { 50, -16, 0 }, RightElbow = { 44, 0, 0 }, RightWrist = { 34, 0, 0 }, LeftShoulder = { -10, 0, -16 }, LeftElbow = { 34, 0, 0 } } }),
	varekh4 = style({ arms = 1, lean = 17, low = 0.12, bounce = 0.8, idle = { Waist = { -4, -24, 0 }, Neck = { 4, 24, 0 }, RightShoulder = { -20, 0, 20 }, RightElbow = { 20, 0, 0 }, LeftShoulder = { 30, 14, 0 }, LeftElbow = { 70, 0, 0 } }, feet = { 0.5, 0.36, -0.46, -0.34 } }),
	varekh5 = style({ arms = 0.7, bounce = 0.5, idle = { Waist = { 5, 0, 0 }, Neck = { -5, 0, 0 }, RightShoulder = { 16, 0, 24 }, LeftShoulder = { 16, 0, -24 } } }),
}
-- the knight of the drowned moon: bent under his own shoulders, one arm hanging dead, the sword dragged behind
for i = 1, 5 do
	Gait.Styles["caldrith" .. i] = style({ heavy = i, hunch = 26 + i, lean = 15, low = 0.3, bounce = 1.5, wide = 0.6, toes = 16, sway = 1.3,
		idle = { Root = { -4, -10, 0 }, Waist = { -26, -16, 4 }, Neck = { 22, 22, -6 }, RightShoulder = { -16, 0, 16 }, RightElbow = { 12, 0, 0 }, Grip = { -148, 0, 0 } }, feet = { 0.66, 0.44, -0.6, -0.46 } })
end

-- the keeper of hours: upright and light, on the balls of his feet, a blade that never touches the ground. blade: where it
-- points at rest, at a walk and at a run (degrees from straight down, over the front), and how it leans outward
do
	local function keeper(o)
		o.arms, o.lean, o.low, o.bounce, o.toes, o.sway = 1, 19, o.low or 0.06, 0.82, 12, 1.5
		return style(o)
	end
	local G = Gait.Styles
	G.salvation1 = keeper({ blade = { -62, -58, -84, 0, 10 }, feet = { 0.46, 0.24, -0.44, -0.2 }, idle = { Root = { 0, -14, 2 }, Waist = { 1, -10, -2 }, Neck = { 2, 24, 0 }, RightShoulder = { -12, 0, 16 }, RightElbow = { 18, 0, 0 }, LeftShoulder = { 26, -18, 0 }, LeftElbow = { 62, 0, 0 } } })
	G.salvation2 = keeper({ blade = { 226, -58, -84, 0, 6 }, feet = { 0.5, 0.2, -0.42, -0.24 }, idle = { Root = { 0, -18, -2 }, Waist = { 3, -6, 2 }, Neck = { 0, 24, -3 }, RightShoulder = { 34, -8, 18 }, RightElbow = { 110, 0, 0 }, LeftShoulder = { -14, 0, -20 }, LeftElbow = { 58, 0, 0 } } })
	G.salvation3 = keeper({ blade = { -56, -58, -84, 0, 14 }, feet = { 0.5, 0.12, -0.48, -0.1 }, idle = { Root = { 0, -8, 0 }, Waist = { 4, -4, 0 }, Neck = { -2, 12, 0 }, RightShoulder = { -8, 0, 20 }, RightElbow = { 14, 0, 0 }, LeftShoulder = { 48, 44, 0 }, LeftElbow = { 100, 0, 0 } } })
	G.salvation4 = keeper({ blade = { 60, -52, -88, -14, 0 }, low = 0.03, feet = { 0.36, 0.26, -0.38, -0.22 }, idle = { Root = { 0, -24, 0 }, Waist = { 5, -6, 0 }, Neck = { -2, 30, 0 }, RightShoulder = { 30, -20, 18 }, RightElbow = { 24, 0, 0 }, LeftShoulder = { -26, 0, -12 }, LeftElbow = { 88, 0, 0 } } })
	G.salvation5 = keeper({ blade = { -70, -60, -90, 0, 24 }, low = 0.02, feet = { 0.34, 0.3, -0.36, -0.2 }, idle = { Root = { 0, -10, 0 }, Waist = { 7, -4, 0 }, Neck = { -5, 14, 0 }, RightShoulder = { 2, 0, 34 }, RightElbow = { 20, 0, 0 }, LeftShoulder = { 26, 0, -30 }, LeftElbow = { 40, 0, 0 }, LeftWrist = { 36, 0, 0 } } })
end

function Gait.New(J)
	local rh, rk, lh, lk = J.RightHip, J.RightKnee, J.LeftHip, J.LeftKnee
	if not (rh and rk and lh and lk and J.Root and J.Waist and rh.upper and lh.upper and J.RightAnkle and J.LeftAnkle) then
		return nil
	end
	local g = { pose = {}, num = {}, off = Vector3.zero, phase = 0.1, loc = 0, air = 0, legs = {}, y = 0, vy = 0, sprint = 0, limp = { x = 0, z = 0, vx = 0, vz = 0 }, seed = math.random() * 100, pivot = J.Root.b }
	g.pose.num = g.num -- the same in degrees, for a figure that is posed by numbers
	for side, h in pairs({ Right = rh, Left = lh }) do
		g.legs[side] = { hip = h.a, upper = h.upper, lower = h.lower, l1 = h.upper.Magnitude, l2 = h.lower.Magnitude, ground = h.rest, k = side == "Right" and 1 or -1, lift = 0, tilt = 0 }
	end
	g.long = min(g.legs.Right.l1 + g.legs.Right.l2, g.legs.Left.l1 + g.legs.Left.l2)
	g.unit = g.long / 1.8 -- short legs take short steps
	return g
end

-- One leg on its target: a, the ankle, seen from the pelvis at rest. Returns hip and knee as turns, and the shank's.
local function reach(L, pelvis, pivot, off, a)
	local function solve(at)
		local d = pelvis:Inverse() * (at - pivot - off) + pivot - L.hip
		local l1, l2 = L.l1, L.l2
		-- a foot that comes up to the hip has no direction any more, and the thigh would whirl round: it stays a good way below
		local low, soft = -0.3 * (l1 + l2), 0.12 * (l1 + l2)
		if d.Y > low - soft then
			d = Vector3.new(d.X, low - soft * exp(-(d.Y - low + soft) / soft), d.Z)
		end
		local far, long = d.Magnitude, (l1 + l2) * 0.9985
		-- a leg that runs out of length straightens ever more slowly: stopped short, its knee would snap open and shut
		local give = (l1 + l2) * (L.give or 0)
		if give > 0 and far > long - give then
			far = long - give * exp(-(far - long + give) / give)
		end
		far = clamp(far, abs(l1 - l2) + 0.12, long)
		if d.Magnitude > 1e-4 then
			d = d.Unit * far
		end
		local bend = pi - acos(clamp((l1 * l1 + l2 * l2 - far * far) / (2 * l1 * l2), -1, 1))
		local al = acos(clamp((l1 * l1 + far * far - l2 * l2) / (2 * l1 * far), -1, 1))
		local ca, sa = cos(al), sin(al)
		-- a leg folded up high has little reach to the side: it goes there ever more slowly, or the hip would snap over
		local q = d.X / max(far * ca, 1e-3)
		local out = abs(q)
		if out > 0.45 then
			out = 0.45 + 0.27 * (1 - exp((0.45 - out) / 0.27))
		end
		local z = asin(q < 0 and -out or out)
		local x = atan2(-d.Z, -d.Y) + atan2(sa, ca * cos(z))
		return CFrame.fromEulerAnglesYXZ(x, 0, z), CFrame.Angles(-bend, 0, 0), x, z, -bend
	end
	local hip, knee = solve(a)
	-- the bones of an avatar are not quite plumb: look where the foot came out, and aim once more
	local got = pivot + off + pelvis * (L.hip + hip * (L.upper + knee * L.lower) - pivot)
	local miss = (a - got) * 0.9
	local most = (L.l1 + L.l2) * 0.08
	if miss.Magnitude > most then -- out of reach, not out of plumb: aiming further would only throw the leg about
		miss = miss.Unit * most
	end
	return solve(a + miss)
end

local function set(pose, name, x, y, z)
	pose[name] = turn(x, y, z)
	local n = pose.num[name]
	if n then
		n[1], n[2], n[3] = x, y, z
	else
		pose.num[name] = { x, y, z }
	end
end

-- o: root (CFrame), v (Vector3, studs a second), dt, now, style, pitch, roll (degrees: what running does to the trunk)
function Gait.Step(g, o)
	local S, dt, now = o.style, o.dt, o.now
	local root, pose = o.root, g.pose
	local flat = Vector3.new(o.v.X, 0, o.v.Z)
	local speed = flat.Magnitude
	local local_ = root:VectorToObjectSpace(flat)
	local u = g.unit
	-- on the ground or not: the top of a jump is a moment without speed, so it takes a little while to believe
	if abs(o.v.Y) > 9 or o.air then
		g.flying = now
	end
	local fly = now - (g.flying or -9) < 0.09
	g.air = g.air + ((fly and 1 or 0) - g.air) * (1 - exp(-(fly and 16 or 19) * dt))
	-- a hard stop is a step, not a slide
	local want = clamp((speed - 1.2) / 5, 0, 1)
	if want > 0.05 and g.loc < 0.03 then
		g.phase = local_.X > 0 and 0.62 or 0.12
	end
	g.loc = g.loc + (want - g.loc) * (1 - exp(-(want > g.loc and 15 or 11) * dt))
	local loc = smooth(g.loc)
	g.pace = (g.pace or speed) + (speed - (g.pace or speed)) * (1 - exp(-10 * dt))
	local v = max(g.pace, 0.1)
	local way = speed > 0.6 and local_.Unit or g.way or Vector3.new(0, 0, -1)
	g.way = (g.way or way):Lerp(way, 1 - exp(-14 * dt))
	way = g.way.Magnitude > 0.1 and g.way.Unit or way
	-- the step: how often, how long, and which part of it a foot is down
	local rate = clamp(0.86 + 0.052 * v / u, 0, 2.55) * (S.heavy and 0.88 or 1)
	local stride = v / rate
	local run = clamp((v - 7) / 9, 0, 1)
	local reachLong = min(mix(2.0, 2.45, run) * u, stride * 0.62)
	local down = clamp(reachLong / stride, 0.2, 0.64)
	g.phase = (g.phase + rate * dt * min(1, v / 2 + 0.2)) % 1 -- (v runs out slowly: a leg in full swing does not stop dead)
	g.sprint = g.sprint + (clamp((v - 12) / 8, 0, 1) - g.sprint) * (1 - exp(-6 * dt))
	local ph = g.phase
	local c, s = cos(TAU * ph), sin(TAU * ph)
	local t = now + g.seed
	local calm = 1 - loc
	local breath = sin(t * 1.9)
	local sway = sin(t * 0.62) * 0.7 + sin(t * 0.37 + 1.3) * 0.3
	-- the pelvis ----------------------------------------------------------------------------------------------------
	local bob = -cos(2 * TAU * (ph - down * 0.46)) -- lowest while a foot carries, highest between two steps
	local heavy = S.heavy and 1 or 0
	local limp = heavy * loc * (0.5 + 0.5 * cos(TAU * (ph - 0.72))) -- he sinks on the bad leg
	local low = S.low * u + loc * mix(0.1, 0.2, run) * u + (g.effort or 0) * 0.16 * u
	local y = -low + loc * bob * mix(-0.035, 0.115, run) * S.bounce * u - limp * 0.13 * u
	y += calm * (breath * 0.014 - abs(sway) * 0.012)
	g.vy = g.vy + ((y - g.y) * 900 - g.vy * 54) * min(dt, 1 / 60)
	g.y += g.vy * min(dt, 1 / 60)
	if abs(g.y - y) > 0.6 then
		g.y, g.vy = y, 0
	end
	local side = clamp(way.X, -1, 1)
	local ahead = -way.Z -- 1 forward, -1 backwards
	-- going sideways the hips turn into the way, and the chest stays with the eyes
	local h = atan2(way.X, -way.Z)
	if abs(h) > rad(105) then
		h -= (h > 0 and pi or -pi)
	end
	g.hips = (g.hips or 0) + (math.deg(h) * 0.72 * loc - (g.hips or 0)) * (1 - exp(-12 * dt))
	local idle = S.idle
	local r0 = idle.Root or { 0, 0, 0 }
	local lean = S.lean * loc * mix(0.35, 1, run) * ahead
	local px = r0[1] * calm - lean * 0.42 + (o.pitch or 0)
	local py = r0[2] * calm + 9 * c * loc * ahead - g.hips
	local pz = 3.2 * s * loc + sway * 1.5 * calm * S.sway + (o.roll or 0) - side * 5 * loc + limp * 4
	local pelvis = turn(px, py, pz)
	local off = Vector3.new(sway * 0.07 * calm * S.sway * u - s * 0.05 * loc, g.y, lean * 0.006)
	-- the feet ------------------------------------------------------------------------------------------------------
	local base = root * CFrame.new(0, 0, 0)
	local ch, sh = cos(rad(-g.hips)), sin(rad(-g.hips)) -- the two tracks lie either side of the way, not of the chest
	g.legs.Right.give, g.legs.Left.give = 0.1 * loc * run, 0.1 * loc * run
	for name, L in pairs(g.legs) do
		local right = L.k > 0
		local p = (ph + (right and 0 or 0.5)) % 1
		-- the round of a running foot, along the way it is going
		local a, b = reachLong * 0.42, -reachLong * 0.58
		local along, lift, tilt
		if p < down then
			local q = p / down
			along = mix(a, b, q)
			lift = max(0, q - 0.62) ^ 2 * 1.7 * u * mix(0.6, 1, run) -- the heel comes up while the toes still push
			tilt = q < 0.14 and mix(16, 0, q / 0.14) * (1 - 0.5 * run) or -max(0, q - 0.55) * 95
		else
			local q = (p - down) / (1 - down)
			local m = (b - a) / down * (1 - down) * 0.62
			local q2, q3 = q * q, q * q * q
			along = (2 * q3 - 3 * q2 + 1) * b + (q3 - 2 * q2 + q) * m + (3 * q2 - 2 * q3) * a + (q3 - q2) * m
			local high = mix(0.34, 1.0, run) * u * (S.heavy and not right and 0.55 or 1) * (1 - (S.heavy and 0.62 or 0.35) * abs(side)) -- sideways a foot only just clears the ground
			lift = mix(0.245 * u * mix(0.6, 1, run), 0, smooth(q * 1.3)) + sin(pi * q ^ 0.82) * high * (1 - 0.35 * q)
			tilt = mix(-43, 16 * (1 - 0.5 * run), smooth(q * 1.05))
		end
		if S.heavy and not right and p >= down then
			tilt -= 12 * sin(pi * (p - down) / (1 - down)) -- the bad foot trails its toes
		end
		local spread = mix(S.wide, S.wide * 0.52, run) * u
		local rx = right and S.feet[1] or S.feet[3]
		local rz = right and S.feet[2] or S.feet[4]
		-- at rest each foot has a place, and keeps it until the body has left it behind
		local home = base * Vector3.new(rx * u, 0, rz * u)
		if not L.at or (L.at - home).Magnitude > 6 or g.air > 0.6 then
			L.at, L.from = home, nil
			L.yaw = o.yaw
		end
		local other = g.legs[right and "Left" or "Right"]
		if L.from then
			L.t += dt / (0.2 + 0.05 * heavy)
			if L.t >= 1 then
				L.at, L.yaw, L.from = home, o.yaw, nil
			else
				local k = smooth(L.t)
				L.at = L.from:Lerp(home, k)
				L.yaw = L.yaw + ((o.yaw - L.yaw + pi) % TAU - pi) * k * 0.4
			end
		elseif g.loc < 0.35 and not other.from then
			local far = (Vector3.new(L.at.X, 0, L.at.Z) - Vector3.new(home.X, 0, home.Z)).Magnitude
			local twist = abs((o.yaw - (L.yaw or o.yaw) + pi) % TAU - pi)
			if far > 0.3 * u or twist > 0.6 then
				L.from, L.t = L.at, 0
			end
		end
		local rest = root:PointToObjectSpace(L.at)
		local step = L.from and sin(pi * L.t) * 0.3 * u or 0
		local x = mix(rest.X, L.k * spread * ch + way.X * along * 0.86, loc)
		local z = mix(rest.Z, way.Z * along + 0.05 - L.k * spread * sh, loc)
		lift = mix(step, lift, loc)
		tilt = mix(-step * 60, tilt * ahead, loc)
		if g.loc > 0.5 then
			L.at, L.from, L.yaw = root * Vector3.new(x, 0, z), nil, o.yaw
		end
		L.lift = lift
		L.tilt = tilt
		local hip, knee, hx, hz, kx = reach(L, pelvis, g.pivot, off, Vector3.new(x, L.ground + lift, z))
		set(pose, name .. "Hip", math.deg(hx), 0, math.deg(hz))
		set(pose, name .. "Knee", math.deg(kx), 0, 0)
		local toe = mix((L.yaw and ((L.yaw - o.yaw + pi) % TAU - pi) or 0) - L.k * rad(S.toes), -L.k * rad(4) - rad(g.hips), loc)
		L.toe = toe
	end
	-- the trunk, and the head that keeps its eyes level ---------------------------------------------------------------
	local w0, n0 = idle.Waist or { 0, 0, 0 }, idle.Neck or { 0, 0, 0 }
	local hunch = S.hunch * loc
	local wx = w0[1] * calm - lean * 0.62 - hunch + breath * mix(1.5, 0.6, loc) + loc * bob * 2.2 * S.bounce + (o.pitch or 0) * 0.4
	local wy = w0[2] * calm - (20 + 5 * run) * c * loc * ahead * (S.heavy and 0.6 or 1) + sway * 1.8 * calm + g.hips * 0.8
	local wz = w0[3] * calm - 3 * s * loc - sway * 1.2 * calm + (o.roll or 0) * 0.35 + limp * -5
	set(pose, "Waist", wx, wy, wz)
	local look = noise(t * 0.21, g.seed) * 22 * calm
	set(pose, "Neck", n0[1] * calm + lean * 0.8 + hunch * 0.82 - breath * 0.8 - loc * bob * 1.6, n0[2] * calm + (11 + 4 * run) * c * loc * ahead + look + g.hips * 0.2, n0[3] * calm + sway * 0.8 * calm)
	-- the arms --------------------------------------------------------------------------------------------------------
	local sprint = S.arms * g.sprint
	for _, arm in ipairs({ "Right", "Left" }) do
		local k = arm == "Right" and 1 or -1
		local i1, i2, i3 = idle[arm .. "Shoulder"] or { 4, 0, 8 * k }, idle[arm .. "Elbow"] or { 16, 0, 0 }, idle[arm .. "Wrist"] or { 0, 0, 0 }
		local swing = -cos(TAU * ph - 0.28) * k * ahead
		local lag = sin(t * 1.9 - 0.8 - (k < 0 and 0.35 or 0))
		-- pumping
		local ax, ay, az = mix(8, 4, run) + swing * mix(24, 46, run), k * (8 + 9 * swing) * run, k * mix(7, 11, run)
		local e = mix(18, 78, run) + swing * mix(10, 24, run)
		-- trailing
		local fl = sin(t * 17 + k) * 1.8 + swing * 5
		ax, ay, az = mix(ax, -58 + fl, sprint), mix(ay, 0, sprint), mix(az, k * (15 + sin(t * 13) * 1.4), sprint)
		e = mix(e, 15 + fl * 0.6, sprint)
		set(pose, arm .. "Shoulder", mix(i1[1] + lag * 2.6, ax, loc), mix(i1[2], ay, loc), mix(i1[3] + k * lag * 1.1, az, loc))
		set(pose, arm .. "Elbow", mix(i2[1] + lag * 2, e, loc), 0, 0)
		set(pose, arm .. "Wrist", mix(i3[1], mix(-6, 10, run) - swing * 8, loc), 0, 0)
	end
	if S.heavy then
		-- he drags it for a while, then heaves it onto his shoulder and walks on, and lets it down again
		local C = g.carry
		if not C then
			C = { on = 0, from = 0, t = 1, next = now + 5 + math.random() * 5 }
			g.carry = C
		end
		if o.busy then -- a fight brings it down
			C.next = max(C.next, now + 4)
			if C.on == 1 then
				C.on, C.from, C.t = 0, 1, 0.45
			end
		elseif now > C.next and C.t >= 1 then
			C.next = now + 6 + math.random() * 7
			C.from, C.on, C.t = C.on, 1 - C.on, 0
		end
		C.t = min(1, C.t + dt / (C.on == 1 and 0.95 or 0.8))
		local e = C.t
		-- it is heavy: he gives in the knees first, then throws it up, and it settles; down it goes faster than he likes
		local k
		if C.on == 1 then
			k = e < 0.28 and -0.06 * sin(e / 0.28 * pi) or 1 - (1 - smooth((e - 0.28) / 0.5)) + sin(clamp((e - 0.7) / 0.3, 0, 1) * pi) * 0.05
		else
			k = 1 - smooth(e / 0.62) - sin(clamp((e - 0.55) / 0.45, 0, 1) * pi) * 0.05
		end
		if e >= 1 then
			k = C.on
		end
		g.effort = e < 1 and sin(e * pi) or 0
		g.shoulder = k
		local jolt = max(0, bob) * loc
		local scrape = noise(t * 7, 3) * 4 * loc
		local bend = wx + px
		local a = idle.RightShoulder
		local function carry(name, drag, up)
			local q = clamp(k, -0.1, 1.08)
			set(pose, name, mix(drag[1], up[1], q), mix(drag[2], up[2], q), mix(drag[3], up[3], q))
		end
		carry("RightShoulder", { mix(a[1] + breath * 1.4, -34 - bend * 0.22 + s * 6 + scrape * 0.4, loc), mix(a[2], -8, loc), mix(a[3], 20 + c * 4, loc) }, { 40 + breath * 1.6 + jolt * 5, -4, 16 })
		carry("RightElbow", { mix(12 + breath * 1.5, 14 + jolt * 8, loc), 0, 0 }, { 116 + breath * 1.5 + jolt * 6, 0, 0 })
		set(pose, "RightWrist", 0, 0, 0)
		carry("Grip", { mix(-146, -140 + bend * 0.1 + scrape - jolt * 7, loc), mix(8, 14 + c * 6, loc), mix(20, 32, loc) }, { -8 + jolt * 6, 12, 8 })
		if g.effort > 0 then
			local n = g.num.Waist
			set(pose, "Waist", n[1] - g.effort * 7, n[2], n[3] + g.effort * 5)
		end
		-- the dead arm is a pendulum: it hangs plumb whatever the trunk does, and swings late
		local q = g.limp
		local acc = g.last and (local_ - g.last) / max(dt, 1 / 240) or Vector3.zero
		local fx = -bend * 0.9 + clamp(acc.Z * 0.5, -40, 40) + loc * (-16 + 12 * sin(TAU * ph - 0.9))
		local fz = -(wz + pz) - 6 + clamp(acc.X * 0.4, -30, 30) - loc * 5
		local n = max(1, math.ceil(dt * 120))
		for _ = 1, n do
			local h = dt / n
			q.vx += ((fx - q.x) * 62 - q.vx * 5.2) * h
			q.vz += ((fz - q.z) * 62 - q.vz * 5.2) * h
			q.x += q.vx * h
			q.z += q.vz * h
		end
		q.x, q.z = clamp(q.x, -80, 110), clamp(q.z, -60, 20)
		set(pose, "LeftShoulder", q.x, 0, q.z)
		set(pose, "LeftElbow", clamp(9 - q.vx * 0.035, 4, 42), 0, 0)
		set(pose, "LeftWrist", clamp(-q.vx * 0.05, -20, 20), 0, 0)
	end
	g.last = local_
	-- in the air ------------------------------------------------------------------------------------------------------
	if g.air > 0.01 then
		local k = smooth(g.air)
		local up = clamp(o.v.Y / 38, -1, 1)
		g.up = (g.up or up) + (up - (g.up or up)) * (1 - exp(-11 * dt))
		up = 0.5 + 0.5 * g.up
		local fl = sin(t * 15) * 3 * (1 - up)
		local function air(name, x, y_, z)
			local n = g.num[name] or { 0, 0, 0 }
			set(pose, name, mix(n[1], x, k), mix(n[2], y_, k), mix(n[3], z, k))
		end
		local R, L = g.legs.Right, g.legs.Left
		air("RightHip", mix(30, 66, up), 0, 5)
		air("RightKnee", -mix(46, 92, up), 0, 0)
		air("LeftHip", mix(12, -16, up) + fl, 0, -5)
		air("LeftKnee", -mix(40, 34, up), 0, 0)
		R.tilt, L.tilt = mix(R.tilt, -26, k), mix(L.tilt, -36, k)
		air("Waist", mix(-14, 4, up) - S.hunch * 0.7, 6, 0)
		air("Neck", mix(12, 2, up) + S.hunch * 0.6, -6, 0)
		if not S.heavy then
			air("RightShoulder", mix(46, -34, up) + fl, 0, mix(58, 26, up))
			air("RightElbow", mix(38, 30, up), 0, 0)
			air("LeftShoulder", mix(40, 44, up) - fl, 0, -mix(62, 30, up))
			air("LeftElbow", mix(34, 56, up), 0, 0)
		else
			air("RightShoulder", mix(70, -40, up), 0, 26)
			air("Grip", mix(-40, -120, up), 0, 30)
		end
		off = off:Lerp(Vector3.new(0, -0.05, 0), k)
		pelvis = pelvis:Lerp(turn(-4 + (o.pitch or 0), 0, o.roll or 0), k)
	end
	local B = S.blade
	if B then
		-- the hand that has the sword swings less than the other; the sword itself keeps its line in the room, whatever the arm
		-- does, and answers every step a little late
		local n = g.num
		local r, e = n.RightShoulder, n.RightElbow
		local walk = loc * (1 - g.sprint) * (1 - g.air) * 0.7
		local late = sin(TAU * ph - 1.1)
		set(pose, "RightShoulder", mix(r[1], -16 + late * 7, walk), mix(r[2], 0, walk), mix(r[3], 15, walk))
		set(pose, "RightElbow", mix(e[1], 20 + late * 4, walk), 0, 0)
		r, e = n.RightShoulder, n.RightElbow
		local rise = g.up or 0
		local want = mix(mix(B[1] + breath * 1.6, mix(B[2] + late * 5, B[3] + sin(TAU * 2 * ph - 0.8) * 3, g.sprint), loc), -76 - rise * -34, smooth(g.air))
		local w, sum = n.Waist, px + r[1] + e[1]
		set(pose, "Grip", want - 90 - sum - w[1], B[4] * calm, mix(B[5], 8 + late * 3, loc))
	end
	pose.Root = pelvis
	g.num.Root = { px, py, pz }
	g.off = off
	-- how far the lower foot may be off the ground just now
	g.low = min(g.legs.Right.lift, g.legs.Left.lift)
end

-- A long blade and the floor. The point goes to the height it should have (goal; y is where the arm alone would put it) and
-- never through the floor. A blade that comes from behind him and swings down past his feet has no room there: it sweeps
-- round his right side over the stones instead, the long way, and does not flip.
-- mem: remembers between frames; face: which way he looks (a turn about Y); R: how the arm holds the blade, along: the blade
-- in it; hand: how high the hand is. Returns how the blade really lies.
local function near(a)
	return (a + 180) % 360 - 180
end
local function level(face, R, along, ahead, hand, goal)
	local dir = R * along
	local flat = Vector3.new(dir.X, 0, dir.Z)
	if flat.Magnitude < 0.2 then -- straight down: it gives way to the front
		flat += face * Vector3.new(0, 0, flat.Magnitude - 0.2)
	end
	if flat.Magnitude < 0.01 then
		return R
	end
	local k = math.clamp((goal - hand) / ahead, -0.95, 0.95)
	local to = flat.Unit * math.sqrt(1 - k * k) + Vector3.new(0, k, 0)
	local axis = dir:Cross(to)
	return axis.Magnitude > 1e-4 and CFrame.fromAxisAngle(axis.Unit, math.atan2(axis.Magnitude, dir:Dot(to))) * R or R
end
function Gait.Lay(mem, face, R, along, ahead, hand, y, goal, dt, quick, planted)
	local d = face:Inverse() * (R * along)
	local az = math.deg(math.atan2(d.X, -d.Z))
	local touch = not planted and y < 0.04 * ahead
	local off = mem.off or 0
	if touch and mem.az then
		-- the way the blade points runs after the way the arm wants it, no faster than such a weight can go
		local now = mem.az
		local gap = near(az - now)
		if math.abs(gap) > 110 and math.sin(math.rad(now + gap * 0.5)) < 0 then
			gap -= math.sign(gap) * 360
		end
		local cap = (quick and 1500 or 600) * dt
		now += math.clamp(gap * (1 - math.exp(-(quick and 34 or 12) * dt)), -cap, cap)
		off = near(now - az)
	else
		off *= math.exp(-(quick and 22 or 10) * dt)
	end
	off = math.abs(off) > 0.5 and off or 0
	mem.off, mem.az = off, near(az + off)
	if off ~= 0 then
		R = CFrame.Angles(0, -math.rad(off), 0) * R
	end
	if math.abs(goal - y) > 0.004 * ahead then
		R = level(face, R, along, ahead, hand, goal)
	end
	-- and it does not roll over from one moment to the next either
	mem.free = touch and 0 or (mem.free or 99) + dt
	if mem.last and mem.free < 0.25 then
		local axis, a = (mem.last:Inverse() * (face:Inverse() * R)):ToAxisAngle()
		if a > math.pi then
			axis, a = -axis, 2 * math.pi - a
		end
		local cap = (quick and 32 or 11) * 60 * dt * (1 + mem.free * 14)
		if math.deg(a) > cap and axis.Magnitude > 0.5 then
			R = face * mem.last * CFrame.fromAxisAngle(axis, math.rad(cap))
			if planted ~= true and hand + (R * along).Y * ahead < goal then -- (in the air as well: he comes down on it)
				R = level(face, R, along, ahead, hand, goal)
			end
		end
	end
	mem.last = face:Inverse() * R
	return R
end

return Gait
