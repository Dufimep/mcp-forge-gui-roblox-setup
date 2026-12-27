-- StarterPlayer.StarterPlayerScripts.Client.Alive (ModuleScript)
-- What keeps a figure from standing stiff, laid over whatever pose it is given: hair, ears, cloth, plumes, wing and
-- tail tips swing on springs behind the body, long bodies ripple, chests breathe, heads look round, and now and then it
-- shakes itself, paws the ground or spins its weapon. Also the gaits, the lean into a run, and the wind in the map.
-- Purely for show: runs on this client only, and thins out with distance.
local RunService = game:GetService("RunService")
local rad, sin, cos, exp, sqrt, abs, pi = math.rad, math.sin, math.cos, math.exp, math.sqrt, math.abs, math.pi
local clamp, max, min = math.clamp, math.max, math.min

local Alive = {}
local dice = Random.new()

-- w: how fast it swings back (rad/s), z: how soon it settles, drag: degrees at a run, wind: degrees at rest,
-- lag: seconds it stays behind what it hangs from, top: most degrees
local SOFT = {
	Hair = { w = 9, z = 0.32, drag = 30, wind = 3.5, lag = 0.07, top = 50 },
	Ear = { w = 17, z = 0.28, drag = 10, wind = 1.5, lag = 0.05, top = 28 },
	Cloth = { w = 7, z = 0.28, drag = 40, wind = 6, lag = 0.08, top = 60 },
	Skirt = { w = 8, z = 0.34, drag = 26, wind = 3, lag = 0.06, top = 34 },
	Sleeve = { w = 9, z = 0.3, drag = 24, wind = 3, lag = 0.07, top = 44 },
	Plume = { w = 11, z = 0.24, drag = 34, wind = 9, lag = 0.06, top = 46, fast = 3 },
	Fea = { w = 14, z = 0.35, drag = 16, wind = 2, lag = 0.05, top = 26 },
	TailTip = { w = 8, z = 0.3, drag = 10, wind = 7, lag = 0.12, top = 50 },
	WingTip = { w = 14, z = 0.42, drag = 5, wind = 1, lag = 0.1, top = 42 },
}
local BODY = { "Body", "Head", "ArmR", "ArmL", "ForeR", "ForeL", "Hand", "Jaw", "Hip", "LegFR", "LegFL", "LegBR", "LegBL", "ShinFR", "ShinFL", "ShinBR", "ShinBL", "Tail", "WingR", "WingL" }

-- Degrees a second of the wheels Gear1..7 of a clock. The third is the hand of the seconds: it ticks
local GEARS = { 5, -16, 6, 2.5, 26, -7, 19 }

local function smooth(a)
	a = clamp(a, 0, 1)
	return a * a * (3 - 2 * a)
end

-- Springs, solved exactly so that a slow frame cannot blow them up. Returns the four factors for one time step.
local function spring(w, z, dt)
	local wd = w * sqrt(1 - z * z)
	local e, c, s = exp(-z * w * dt), cos(wd * dt), sin(wd * dt)
	return e * (c + z * w / wd * s), e * s / wd, -e * w * w / wd * s, e * (c - z * w / wd * s)
end
Alive.Spring = spring

local function kindOf(name)
	local k = string.match(name, "^(%a+)_")
	if k and SOFT[k] then
		return SOFT[k], k
	end
	if string.sub(name, -3) == "Tip" then
		if string.sub(name, 1, 4) == "Tail" then
			return SOFT.TailTip, "TailTip"
		elseif string.sub(name, 1, 4) == "Wing" then
			return SOFT.WingTip, "WingTip"
		end
	end
	return nil
end

-- Reads a rig once: what is loose and which way it hangs, which joints make a spine.
function Alive.Attach(rig)
	local J = rig.joints
	local s = { soft = {}, spines = {}, body = {}, movers = {}, ph = dice:NextNumber(0, 20), v = Vector3.zero, rate = Vector3.zero, yaw = 0, look = { x = 0, y = 0, vx = 0, vy = 0, tx = 0, ty = 0, at = 0 }, rec = 0, recV = 0, n = dice:NextInteger(0, 9), acts = {}, next = 0 }
	-- the middle of what each joint carries, seen from the joint
	local sum, mass = {}, {}
	local byPart = {}
	for name, j in pairs(J) do
		j.name, j.at = name, 0
		j.ox, j.oy, j.oz, j.ux, j.uy, j.uz = 0, 0, 0, 0, 0, 0
		byPart[j.w.Part1] = j
	end
	for _, w in ipairs(rig.model:GetDescendants()) do
		if w:IsA("Weld") and w.Name ~= "Joint" and byPart[w.Part0] then
			local j, z = byPart[w.Part0], w.Part1.Size
			local m = max(1e-4, z.X * z.Y * z.Z)
			sum[j], mass[j] = (sum[j] or Vector3.zero) + w.C0.Position * m, (mass[j] or 0) + m
		end
	end
	local function ups(j)
		local list, p = {}, byPart[j.w.Part0]
		while p and #list < 6 do
			table.insert(list, p)
			p = byPart[p.w.Part0]
		end
		return list
	end
	local w0 = clamp((8 / rig.height) ^ 0.3, 0.6, 1.25) -- big things swing slowly
	for name, j in pairs(J) do
		local c, kind = kindOf(name)
		if c then
			local d = sum[j] and sum[j] / mass[j] or Vector3.new(0, -1, 0)
			d = d.Magnitude > 1e-3 and d.Unit or Vector3.new(0, -1, 0)
			local up = ups(j)
			local at = j.c0.Position
			for _, a in ipairs(up) do
				at += a.c0.Position
				a.mover = true
			end
			table.insert(s.soft, { j = j, c = c, w = c.w * w0, d = d, r = at / rig.height, up = up, ph = dice:NextNumber(0, 7), x = 0, y = 0, z = 0, vx = 0, vy = 0, vz = 0, ear = kind == "Ear" })
		end
	end
	for _, j in pairs(J) do
		if j.mover then
			j.px, j.py, j.pz, j.rx, j.ry, j.rz = j.x, j.y, j.z, 0, 0, 0
			table.insert(s.movers, j)
		end
	end
	-- spines: Spine_1.., and the hydra's NeckA_1..
	local chains = {}
	for name, j in pairs(J) do
		local c, n = string.match(name, "^(%a+)_(%d+)$")
		if c and (c == "Spine" or string.sub(c, 1, 4) == "Neck") then
			chains[c] = chains[c] or {}
			chains[c][tonumber(n)] = j
		end
	end
	for c, list in pairs(chains) do
		local last, head = list[#list], nil
		for _, j in pairs(J) do
			if last and j.w.Part0 == last.w.Part1 and string.sub(j.name, 1, 4) == "Head" then
				head = j
			end
		end
		table.insert(s.spines, { list = list, head = head, ph = c == "Spine" and 0 or string.byte(c, 5) * 1.7 })
	end
	for _, name in ipairs(BODY) do
		if J[name] then
			table.insert(s.body, J[name])
		end
	end
	-- clockwork behind the shoulders (Forgotten Salvation): wheels and hands that turn, small wheels that go round
	if J.Halo and J.Gear1 then
		local c = { at = dice:NextNumber(0, 60), pace = 1, whole = J.Gear3 ~= nil, wheels = {}, orbs = {} }
		for n, deg in ipairs(GEARS) do
			local j = J["Gear" .. n]
			if j then
				table.insert(c.wheels, { j = j, n = n, deg = deg })
			end
		end
		for n = 1, 4 do
			local j = J["Orb" .. n]
			if j then
				table.insert(c.orbs, { j = j, n = n })
			end
		end
		s.clock = c
	end
	-- what it does when it has nothing to do
	local a = s.acts
	table.insert(a, "look")
	if J.LegFR then
		for _, k in ipairs({ "shake", "paw", "stretch", "howl" }) do
			table.insert(a, k)
		end
	elseif J.ArmR then
		table.insert(a, "roll")
		table.insert(a, J.Hand and "twirl" or "scratch")
		if J.Hand then
			table.insert(a, "twirl")
		end
		if J.LegBR then
			table.insert(a, "shake")
			table.insert(a, "hop")
		end
	else
		table.insert(a, "shake")
	end
	if J.WingR then
		table.insert(a, "wings")
	end
	s.next = os.clock() + dice:NextNumber(1.5, 7)
	rig.soft = s
	return s
end

-- little deeds: add(joint, x, y, z), a runs 0..1, e fades in and out
local DEED = {
	look = { 2.6, function(add, a, e, side)
		local y = sin(a * 2 * pi) * 42 * side
		add("Head", 3 * e, y * e, -y * 0.12 * e)
		add("Body", 0, y * 0.25 * e, 0)
	end },
	shake = { 0.9, function(add, a, e)
		local q = sin(a * 14 * pi)
		add("Body", 0, 0, q * 9 * e)
		add("Head", 0, sin(a * 14 * pi + 0.9) * 16 * e, q * 10 * e)
		add("Hip", 0, 0, sin(a * 14 * pi - 0.9) * 10 * e)
	end },
	paw = { 1.5, function(add, a, e, side)
		local k = side > 0 and "FR" or "FL"
		local q = sin(a * 6 * pi)
		add("Leg" .. k, (42 + 16 * q) * e, 0, 0)
		add("Shin" .. k, (-64 + 26 * q) * e, 0, 0)
		add("Head", -16 * e, 12 * side * e, 0)
	end },
	stretch = { 2.1, function(add, _, e)
		add("Body", -13 * e, 0, 0)
		add("LegFR", 44 * e, 0, 0)
		add("LegFL", 44 * e, 0, 0)
		add("LegBR", 13 * e, 0, 0)
		add("LegBL", 13 * e, 0, 0)
		add("Head", 24 * e, 0, 0)
		add("Tail", -26 * e, 0, 0)
	end },
	howl = { 2.2, function(add, a, e)
		add("Head", 40 * e, sin(a * 5) * 5 * e, 0)
		add("Jaw", (-24 + sin(a * 40) * 4) * e, 0, 0)
		add("Body", 5 * e, 0, 0)
	end },
	roll = { 1.5, function(add, a, e)
		local q = a * 2 * pi
		add("ArmR", sin(q) * 14 * e, 0, (12 - 8 * cos(q)) * e)
		add("ArmL", sin(q) * 14 * e, 0, (-12 + 8 * cos(q)) * e)
		add("Body", sin(q) * 5 * e, 0, 0)
		add("Head", 0, 0, sin(q) * 13 * e)
	end },
	twirl = { 1.15, function(add, a, e) -- the weapon goes once round in the hand
		add("Hand", -360 * smooth((a - 0.12) / 0.7), 0, 0)
		add("ArmR", 26 * e, -16 * e, 8 * e)
		add("ForeR", -22 * e, 0, 0)
		add("Body", 0, -10 * e, 0)
	end },
	scratch = { 1.7, function(add, a, e)
		add("ArmR", 128 * e, 20 * e, 0)
		add("ForeR", (74 + sin(a * 30) * 12) * e, 0, 0)
		add("Head", -6 * e, 0, 15 * e)
	end },
	hop = { 1.1, function(add, a, e, side)
		local q = max(0, sin(a * 4 * pi))
		add("LegB" .. (side > 0 and "R" or "L"), 34 * q * e, 0, 0)
		add("ShinB" .. (side > 0 and "R" or "L"), -46 * q * e, 0, 0)
		add("ArmR", 0, 0, 26 * q * e)
		add("ArmL", 0, 0, -26 * q * e)
		add("Body", 0, 0, -6 * side * e)
	end },
	wings = { 1.3, function(add, a, e)
		local q = sin(a * 4 * pi)
		add("WingR", 0, 0, -(26 + 24 * q) * e)
		add("WingL", 0, 0, (26 + 24 * q) * e)
		add("Body", 6 * e, 0, 0)
	end },
}

local function write(j, now)
	if now - j.at > 0.06 and (abs(j.ox - j.ux) + abs(j.oy - j.uy) + abs(j.oz - j.uz) > 0.05) then
		j.ux, j.uy, j.uz = j.ox, j.oy, j.oz
		j.w.C0 = j.c0 * CFrame.fromEulerAnglesYXZ(rad(j.x + j.ox), rad(j.y + j.oy), rad(j.z + j.oz))
	end
end

-- The clock behind him goes on. rig.haste: how much faster than time (below 0: backwards)
local function wind(rig, c, now, dt)
	local want = rig.haste or (rig.busy and 3.2 or 1)
	c.pace += (want - c.pace) * (1 - exp(-3.5 * dt))
	c.at += dt * c.pace
	local t = c.at
	local whole = t - t % 1
	local part = t - whole
	-- a hand springs to its next mark, a little too far, and trembles there
	local tick = whole + 1 - exp(-15 * part) * cos(30 * part)
	for _, q in ipairs(c.wheels) do
		local z
		if not c.whole then -- his clock is broken: the hand tries, and falls back
			z = q.n == 1 and exp(-7 * part) * sin(24 * part) * 7 or 0
		elseif q.n == 3 then
			z = -tick * 6
		else
			z = -t * q.deg
		end
		q.j.w.C0 = q.j.c0 * CFrame.fromEulerAnglesYXZ(0, 0, rad(z % 360))
	end
	for _, q in ipairs(c.orbs) do
		local a = t * 0.42
		q.j.w.C0 = CFrame.fromEulerAnglesYXZ(0, a, 0) * CFrame.new(0, sin(now * 0.9 + q.n * 1.7) * 0.035 * rig.height * rig.k, 0) * (q.j.c0 + q.j.c0.Position * Vector3.new(0.3, 0, 0.3)) * CFrame.fromEulerAnglesYXZ(0, -a, rad(t * 50 * (q.n % 2 * 2 - 1)))
	end
end

-- Called by Rig:put with the figure's new place.
function Alive.Step(rig, cf)
	local s = rig.soft
	local now = os.clock()
	local pos = cf.Position
	if pos.Y < -900 then
		s.t = nil
		return
	end
	if s.t == now then
		return
	end
	-- further away it is worked out less often
	s.n += 1
	if not s.view then
		local far = (pos - workspace.CurrentCamera.CFrame.Position).Magnitude * (Alive.Low and 2 or 1)
		local every = far < 90 and 1 or far < 170 and 2 or 6
		if s.n % every ~= 0 then
			return
		end
	end
	local dt = s.t and now - s.t or 0
	s.t = now
	if dt <= 0 or dt > 0.4 then
		s.pos, s.rot = pos, cf.Rotation
		return
	end
	local J = rig.joints
	-- how it moves, in its own directions, in body heights a second
	local v = (pos - s.pos) / dt
	if v.Magnitude > 260 then
		v = Vector3.zero
	end
	v = cf:VectorToObjectSpace(v) / (rig.height * rig.k)
	local tx, ty, tz = (s.rot:Inverse() * cf.Rotation):ToEulerAnglesYXZ()
	local turn = Vector3.new(clamp(math.deg(tx) / dt, -900, 900), clamp(math.deg(ty) / dt, -900, 900), clamp(math.deg(tz) / dt, -900, 900))
	local f = 1 - exp(-14 * dt)
	s.v, s.rate = s.v:Lerp(v, f), s.rate:Lerp(turn, f)
	s.pos, s.rot = pos, cf.Rotation
	v = s.v
	local run = min(1, Vector3.new(v.X, 0, v.Z).Magnitude * 0.55)
	local wy = rad(s.rate.Y)
	local ph = s.ph
	-- a blow it took swings out
	local a1, a2, b1, b2 = spring(13, 0.24, dt)
	s.rec, s.recV = s.rec * a1 + s.recV * a2, s.rec * b1 + s.recV * b2
	local rec = s.rec
	-- the body: breath, shifting weight, a head that looks round
	for _, j in ipairs(s.body) do
		j.ox, j.oy, j.oz = 0, 0, 0
	end
	local function add(name, x, y, z)
		local j = J[name]
		if j and j.ox then
			j.ox, j.oy, j.oz = j.ox + x, j.oy + y, j.oz + z
		end
	end
	local breath = sin(now * 1.7 + ph)
	local rest = (1 - run) * (rig.busy and 0.25 or 1)
	add("Body", breath * 1.3 * rest + rec, sin(now * 0.57 + ph) * 2.4 * rest, sin(now * 0.83 + ph) * 1.7 * rest)
	add("Hip", -breath * 0.8 * rest, 0, -sin(now * 0.83 + ph) * 1.7 * rest)
	add("ArmR", sin(now * 1.7 + ph - 0.6) * 2.4 * rest - rec * 0.7, 0, breath * 1.6 * rest + abs(rec) * 0.8)
	add("ArmL", sin(now * 1.7 + ph - 0.9) * 2.4 * rest - rec * 0.7, 0, -breath * 1.6 * rest - abs(rec) * 0.8)
	add("ForeR", sin(now * 1.7 + ph - 1.2) * 2 * rest, 0, 0)
	add("ForeL", sin(now * 1.7 + ph - 1.5) * 2 * rest, 0, 0)
	add("Jaw", -(1.5 + 1.5 * breath) * rest - abs(rec) * 0.8, 0, 0)
	local L = s.look
	if now > L.at then
		L.at = now + dice:NextNumber(1.2, 3.8)
		L.tx, L.ty = dice:NextNumber(-7, 10), dice:NextNumber(0, 1) < 0.35 and 0 or dice:NextNumber(-30, 30)
	end
	local c1, c2, d1, d2 = spring(6.5, 0.62, dt)
	local gx, gy = L.tx * rest, L.ty * rest + clamp(-wy * 5, -16, 16) * -1
	local eyes = rig.eyes
	if eyes then -- there is something to look at
		local p = cf:PointToObjectSpace(eyes) - Vector3.new(0, rig.height * rig.k * 0.82, 0)
		local flat = sqrt(p.X * p.X + p.Z * p.Z)
		if flat > 0.5 then
			local yaw = math.deg(math.atan2(-p.X, -p.Z))
			local own = (J.Head and J.Head.y or 0) + (J.Body and J.Body.y or 0)
			-- it cannot turn its head right round: what is behind it, it forgets
			local see = clamp((150 - abs(yaw)) / 40, 0, 1) * (rig.busy and 0.35 or 1)
			gy += (clamp(yaw - own * 0.8, -62, 62) - gy) * see
			gx += (clamp(math.deg(math.atan2(p.Y, flat)), -34, 34) - gx) * see
		end
	end
	local lx, ly = L.x - gx, L.y - gy
	L.x, L.vx, L.y, L.vy = gx + lx * c1 + L.vx * c2, lx * d1 + L.vx * d2, gy + ly * c1 + L.vy * c2, ly * d1 + L.vy * d2
	add("Head", L.x - breath * 0.9 * rest + rec * 1.3, L.y, -L.y * 0.14)
	-- something to do
	local deed = s.deed
	if deed then
		local a = (now - s.deedAt) / DEED[deed][1]
		if a >= 1 or (rest < 0.6 and deed ~= "twirl") then
			s.deed = nil
		else
			DEED[deed][2](add, a, smooth(a * 5) * smooth((1 - a) * 4), s.side)
		end
	elseif now > s.next then
		s.next = now + dice:NextNumber(4, 9)
		if rest > 0.8 and not rig.still and not rig.steady then
			s.deed, s.deedAt, s.side = s.acts[dice:NextInteger(1, #s.acts)], now, dice:NextInteger(0, 1) * 2 - 1
		end
	end
	-- long bodies ripple from the front to the back, faster when they swim ahead, and bend into a turn
	for _, q in ipairs(s.spines) do
		local n = #q.list
		local ay, ax = (34 + 22 * run) / n, 13 / n
		local coil = rig.coil or 0
		local sx, sy = 0, 0
		for i, j in ipairs(q.list) do
			local p = now * (1.9 + 5.5 * run) - i * 5.4 / n + ph + q.ph
			local y = sin(p) * ay * (0.6 + 0.5 * i / n) + clamp(wy * 9 / n, -14, 14)
			local x = cos(p * 0.62 + i * 0.5) * ax + sin(i / n * 2 * pi) * coil * 74 / n
			j.ox, j.oy, j.oz = x, y, 0
			sx, sy = sx + x, sy + y
			write(j, now)
		end
		if q.head then
			if q.head.name == "Head" and J.Body then
				add("Head", -sx * 0.8, -sy * 0.8, 0)
			else
				q.head.ox, q.head.oy = -sx * 0.8 + L.x * 0.5, -sy * 0.8 + L.y * 0.5
				write(q.head, now)
			end
		end
	end
	if s.clock then
		wind(rig, s.clock, now, dt)
		-- the hands that are his wings open as he breathes, and wide when he runs or fights
		local open = 5 * sin(now * 0.8 + ph) + (rig.busy and 10 or 0) + 8 * run
		add("WingR", 0, open, -open * 0.7)
		add("WingL", 0, -open, open * 0.7)
	end
	for _, j in ipairs(s.body) do
		write(j, now)
	end
	-- how fast each carrying joint turns right now
	for _, j in ipairs(s.movers) do
		local x, y, z = j.x + j.ox, j.y + j.oy, j.z + j.oz
		j.rx += (clamp((x - j.px) / dt, -1400, 1400) - j.rx) * f
		j.ry += (clamp((y - j.py) / dt, -1400, 1400) - j.ry) * f
		j.rz += (clamp((z - j.pz) / dt, -1400, 1400) - j.rz) * f
		j.px, j.py, j.pz = x, y, z
	end
	-- and what hangs loose follows, late
	local seen = {}
	for _, q in ipairs(s.soft) do
		local c, d, r = q.c, q.d, q.r
		local rx, ry, rz = s.rate.X, s.rate.Y, s.rate.Z
		for _, a in ipairs(q.up) do
			rx, ry, rz = rx + (a.rx or 0), ry + (a.ry or 0), rz + (a.rz or 0)
		end
		local vx, vy, vz = v.X + wy * r.Z, v.Y, v.Z - wy * r.X
		local k = -c.drag / (1 + 0.55 * sqrt(vx * vx + vy * vy + vz * vz))
		local t = now * (c.fast or 1)
		local fx = vx * k + sin(t * 1.3 + q.ph) * c.wind
		local fy = vy * k + (c.fast and sin(t * 1.9 + q.ph * 2) * c.wind * 0.4 or 0)
		local fz = vz * k + sin(t * 0.94 + q.ph * 1.7) * c.wind + c.wind * 0.4
		local top = c.top
		local gx1 = clamp(d.Y * fz - d.Z * fy - rx * c.lag, -top, top)
		local gy1 = clamp(d.Z * fx - d.X * fz - ry * c.lag, -top, top)
		local gz1 = clamp(d.X * fy - d.Y * fx - rz * c.lag, -top, top)
		local m = seen[c]
		if not m then
			m = { spring(q.w, c.z, dt) }
			seen[c] = m
		end
		local p1, p2, p3, p4 = m[1], m[2], m[3], m[4]
		if q.ear and dice:NextNumber() < dt * 0.35 then
			q.vx += dice:NextNumber(-420, 420) -- a flick
		end
		local x, y, z = q.x - gx1, q.y - gy1, q.z - gz1
		q.x, q.vx = gx1 + x * p1 + q.vx * p2, x * p3 + q.vx * p4
		q.y, q.vy = gy1 + y * p1 + q.vy * p2, y * p3 + q.vy * p4
		q.z, q.vz = gz1 + z * p1 + q.vz * p2, z * p3 + q.vz * p4
		local j = q.j
		j.ox, j.oy, j.oz = clamp(q.x, -80, 80), clamp(q.y, -80, 80), clamp(q.z, -80, 80)
		write(j, now)
	end
end

-- A blow shakes it: the body rocks, everything loose flies. power about 1
function Alive.Jolt(rig, power)
	local s = rig.soft
	if s then
		s.recV = clamp(s.recV + 190 * power, -420, 420)
		for _, q in ipairs(s.soft) do
			q.vx += dice:NextNumber(-1, 1) * 260 * power
			q.vz += dice:NextNumber(-1, 1) * 260 * power
		end
		s.deed = nil
	end
end

-- The lean of the whole figure: into a run, into a curve.
function Alive.Lean(rig, k)
	local s = rig.soft
	if not s then
		return CFrame.new()
	end
	k = k or 1
	return CFrame.Angles(rad(clamp(s.v.Z * 7, -13, 9) * k), 0, rad(clamp(s.rate.Y * 0.045 - s.v.X * 5, -13, 13) * k))
end

-- Gaits. phase runs on with the steps, run 0..1.
function Alive.Walk(rig, phase, run, now)
	local J = rig.joints
	local swing = 40 * run
	if J.LegFR then
		-- a trot (corner legs together) that opens into a gallop (front pair, then back pair)
		local g = smooth((run - 0.6) / 0.35)
		local function leg(k, p)
			local up = max(0, cos(p))
			rig:turn("Leg" .. k, sin(p) * swing + up * 9 * run, 0, 0)
			rig:turn("Shin" .. k, (-up * 66 - 5) * run, 0, 0)
		end
		leg("FR", phase)
		leg("FL", phase + pi + (0.6 - pi) * g)
		leg("BL", phase + (pi + 0.35) * g)
		leg("BR", phase + pi - 0.2 * g)
		rig:turn("Body", -sin(phase + 0.4) * 7 * g * run, -sin(phase) * 4 * run * (1 - g), sin(phase) * 2.5 * run)
		rig:turn("Hip", sin(phase + 0.9) * 13 * g * run, sin(phase) * 8 * run * (1 - g), -sin(phase) * 3 * run)
		rig:turn("Head", sin(phase * 2) * 4 * run * (1 - g) + sin(phase + 1.2) * 9 * g * run + 3 * run, sin(phase) * 3 * run, 0)
		rig:turn("Jaw", -(5 + 5 * sin(now * 9)) * run, 0, 0)
	else
		if J.LegBR then
			local function leg(k, p)
				local up = max(0, cos(p))
				rig:turn("Leg" .. k, sin(p) * swing + up * 12 * run, 0, 0)
				rig:turn("Shin" .. k, (-up * 70 - 8) * run, 0, 0)
			end
			leg("BR", phase)
			leg("BL", phase + pi)
		end
		local s = sin(phase) * run
		local float = J.LegBR and 0 or sin(now * 1.3)
		rig:turn("ArmR", -s * 38 + 8 * run + float * 7, 0, 7 + 4 * run)
		rig:turn("ArmL", s * 38 + 8 * run + sin(now * 1.3 + 0.8) * (J.LegBR and 0 or 7), 0, -7 - 4 * run)
		rig:turn("ForeR", 12 + 38 * run + max(0, -s) * 24, 0, 0)
		rig:turn("ForeL", 12 + 38 * run + max(0, s) * 24, 0, 0)
		rig:turn("Body", -7 * run, s * 11, cos(phase) * 3 * run)
		rig:turn("Head", 5 * run + sin(phase * 2) * 2.5 * run, -s * 8, 0)
	end
	if J.WingR then
		-- the stroke down is quick, the way back slow; at rest the wings lie half folded
		local w = now * (rig.fly and 7.6 + 3 * run or 2.1)
		local flap = sin(w + 0.5 * sin(w)) * (rig.fly and 32 or 5) + (rig.fly and 4 or 0)
		local fold = rig.fly and 0 or 16
		rig:turn("WingR", cos(w) * (rig.fly and 7 or 1), -fold, -flap)
		rig:turn("WingL", cos(w) * (rig.fly and 7 or 1), fold, flap)
	end
	for i = 1, 5 do
		local t = i == 1 and "Tail" or "Tail" .. i
		if J[t] then
			local w = now * (2.1 + 4 * run)
			rig:turn(t, -12 * run + sin(w * 0.8 + i * 1.3) * 5, sin(w + i * 0.9) * (12 + 6 * run), sin(w * 0.7 + i * 0.7) * 6)
		end
	end
end

-- Wind in the map -------------------------------------------------------------------------------------------
-- Pieces that can move are named after their movement and pivot where they hang.
local parts, frames = {}, {}
local function gust(x, z, now)
	return 0.55 + 0.45 * sin(now * 0.5 - x * 0.012 + z * 0.009) * sin(now * 0.23 + x * 0.004)
end
local A = CFrame.Angles
local MOVE = {
	Sway = function(e, now)
		local g = gust(e.at.X, e.at.Z, now)
		if e.of == "banner" then
			return A(rad(-7 * g + sin(now * 1.9 + e.ph) * 6 * g), rad(sin(now * 1.1 + e.ph) * 5), rad(sin(now * 1.4 + e.ph) * 2))
		elseif e.of == "train_brazier" then
			return A(rad(sin(now * 5.1 + e.ph) * 3), now * 0.7, rad(sin(now * 6.3) * 3)) * CFrame.new(0, abs(sin(now * 7)) * 0.35, 0)
		elseif e.of == "flowers" then
			return A(rad(sin(now * 2 + e.ph) * 9 * g), 0, rad(sin(now * 1.6 + e.ph * 2) * 9 * g))
		end
		return A(rad(sin(now * 1.15 + e.ph) * 2.6 * g + 1.6 * g), rad(sin(now * 0.7 + e.ph) * 1.5), rad(sin(now * 0.9 + e.ph * 1.7) * 2.6 * g))
	end,
	Swirl = function(_, now)
		return A(0, 0, -now * 0.9 % (2 * pi))
	end,
	Lamp = function(e, now)
		local g = gust(e.at.X, e.at.Z, now)
		return A(rad(sin(now * 1.7 + e.ph) * 5 * g + e.b), 0, rad(sin(now * 1.45 + e.ph * 2) * 7 * g))
	end,
	Bell = function(e, now)
		return A(0, 0, rad(sin(now * 1.5) * 4 + e.b))
	end,
	Orb = function(e, now)
		return CFrame.new(0, sin(now * 1.6 + e.ph) * 0.7, 0) * A(0, now * 0.8 + e.ph, 0)
	end,
	Iris = function(e, now, me)
		-- it follows you with its gaze
		local to = me and e.base:PointToObjectSpace(me) or Vector3.new(0, 0, -20)
		local x, y = clamp(to.X / max(6, -to.Z), -1, 1), clamp(to.Y / max(6, -to.Z), -1, 1)
		e.lx, e.ly = (e.lx or 0) + (x - (e.lx or 0)) * 0.12, (e.ly or 0) + (y - (e.ly or 0)) * 0.12
		return CFrame.new(e.lx * 2.6, e.ly * 0.8, 0) * A(0, 0, sin(now * 0.8) * 0.12)
	end,
	Lid = function(e, now, me)
		-- the treasure chest opens for whoever comes near
		local want = me and (me - e.at).Magnitude < 17 and 58 or 0
		e.v = ((e.v or 0) + (want - (e.o or 0)) * 0.05) * 0.84
		e.o = (e.o or 0) + e.v
		return A(rad(max(0, e.o + (want > 0 and sin(now * 2) * 1.5 or 0))), 0, 0)
	end,
	Post = function(e, now)
		return A(rad(sin(now * 1.2 + e.ph) * 1.6 + e.b), rad(e.b * 0.7), rad(sin(now + e.ph) * 1.2))
	end,
	Drum = function(e)
		return CFrame.new(0, 0, abs(e.b) * 0.03) * A(rad(e.b * 0.25), 0, 0)
	end,
	Gear = function(e, now)
		return A(0, 0, now * (e.ph > 10 and 0.5 or -0.5) % (2 * pi))
	end,
	Sun = function(_, now)
		return CFrame.new(0, sin(now * 0.7) * 0.5, 0) * A(0, now * 0.35 % (2 * pi), 0)
	end,
	Moon = function(_, now)
		return CFrame.new(0, sin(now * 0.8) * 0.9, 0) * A(0, rad(sin(now * 0.5) * 16), rad(sin(now * 0.7) * 4))
	end,
	Sun = function(_, now)
		return CFrame.new(0, sin(now * 0.9) * 0.6, 0) * A(0, now * 0.6 % (2 * pi), 0)
	end,
	Beam = function(_, now)
		return A(0, now * 1.4 % (2 * pi), 0)
	end,
}

-- Something struck here: posts, drums, lanterns and bells feel it.
function Alive.Bump(pos, radius, power)
	for _, e in ipairs(parts) do
		if e.feels and (e.at - pos).Magnitude < radius then
			e.bv = (e.bv or 0) + (power or 1) * 260
		end
	end
end

function Alive.Map(map)
	table.clear(parts)
	for _, p in ipairs(map:GetDescendants()) do
		if p:IsA("MeshPart") then
			local kind = string.match(p.Name, "^(%a+)%d*$")
			if kind and MOVE[kind] then
				local base = p:GetPivot()
				local at = base.Position
				table.insert(parts, { p = p, f = MOVE[kind], base = base, back = p.PivotOffset:Inverse(), at = at, ph = (at.X * 0.37 + at.Z * 0.53) % 20, of = p.Parent.Name, b = 0, feels = kind == "Post" or kind == "Drum" or kind == "Lamp" or kind == "Bell" })
			end
		end
	end
	return #parts
end

local moving, tick, last = {}, 0, 0
function Alive.StepMap(now, me)
	if #parts == 0 then
		return
	end
	tick += 1
	local dt = clamp(now - last, 1 / 240, 0.1)
	last = now
	local cam = workspace.CurrentCamera.CFrame
	local eye, look = cam.Position, cam.LookVector
	local reach = Alive.Low and 90 or 150
	local close = Alive.Low and 24 or 40
	local n = 0
	for i, e in ipairs(parts) do
		if e.feels and (e.b ~= 0 or e.bv) then
			local a1, a2, b1, b2 = spring(11, 0.13, dt)
			e.b, e.bv = e.b * a1 + (e.bv or 0) * a2, e.b * b1 + (e.bv or 0) * b2
			if abs(e.b) + abs(e.bv) < 0.05 then
				e.b, e.bv = 0, nil
			end
		end
		local to = e.at - eye
		local far = to.Magnitude
		-- near: every frame; further: every third; behind the camera or far off: not at all
		if far < reach and (far < close or to:Dot(look) > 0 and (i + tick) % (far < close * 1.9 and (Alive.Low and 2 or 1) or 3) == 0) then
			n += 1
			moving[n], frames[n] = e.p, e.base * e.f(e, now, me) * e.back
		end
	end
	for i = #moving, n + 1, -1 do
		moving[i], frames[i] = nil, nil
	end
	if n > 0 then
		workspace:BulkMoveTo(moving, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end
	return n
end

return Alive
