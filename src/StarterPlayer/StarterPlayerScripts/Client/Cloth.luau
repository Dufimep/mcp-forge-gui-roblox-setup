-- StarterPlayer.StarterPlayerScripts.Client.Cloth (ModuleScript)
-- Cloth with weight. A cloak is strips of short pieces ("Drape<column>r<row>"), each strip a chain of points in the world
-- that falls, is blown about, drags behind whoever wears it, and lies on the body instead of going through it.
-- Neighbouring strips hold each other, so the whole moves as one sheet. For show only: this client, near the camera.
local Cloth = {}
local clamp, max, min, sqrt, sin, noise = math.clamp, math.max, math.min, math.sqrt, math.sin, math.noise
local STEP = 1 / 60

-- What the points may not enter: capsules along the trunk and the legs, by the joints of a knight (in 14ths of its height).
local TRUNK = { { "Body", Vector3.new(-1.15, 4.2, 0), Vector3.new(-1.0, -0.6, 0), 1.45 }, { "Body", Vector3.new(1.15, 4.2, 0), Vector3.new(1.0, -0.6, 0), 1.45 } }
local LIMBS = { { "LegBR", "ShinBR", 0.8 }, { "LegBL", "ShinBL", 0.8 } }

-- Finds the strips of a rig. Returns nil when it wears no cloth.
function Cloth.Attach(rig)
	local cols, any = {}, false
	for name, j in pairs(rig.joints) do
		local c, r = string.match(name, "^Drape(%d+)r(%d+)$")
		if c then
			c, r = tonumber(c), tonumber(r)
			cols[c] = cols[c] or { id = c, j = {} }
			cols[c].j[r] = j
			any = true
		end
	end
	if not any then
		return nil
	end
	local list = {}
	for _, c in pairs(cols) do
		if c.j[1] then
			table.insert(list, c)
		end
	end
	table.sort(list, function(a, b)
		return a.id < b.id
	end)
	for i, c in ipairs(list) do
		c.n = #c.j
		c.p, c.q = {}, {} -- where each point is, and where it was
		c.seed = i * 1.37
		local a = list[i - 1]
		if a and c.id == a.id + 1 and c.id < 30 then
			c.left, a.right = a, c
		end
	end
	local cloth = { rig = rig, cols = list, over = 0, k = 0 }
	rig.cloth = cloth
	return cloth
end

-- Rest shape: every point relative to what the strip hangs from. Read again whenever the figure is scaled.
local function measure(cloth)
	local rig = cloth.rig
	cloth.k = rig.k
	cloth.u = rig.height * rig.k / 14
	for _, c in ipairs(cloth.cols) do
		c.rest, c.len = { [0] = Vector3.zero }, {}
		local at = c.j[1].c0.Position
		c.at = at
		for r = 1, c.n do
			local nx = c.j[r + 1]
			-- the last piece is as long as the one before it
			local d = nx and nx.c0.Position or r > 1 and c.j[r].c0.Position or Vector3.new(0, -2 * cloth.u, 0)
			c.rest[r] = c.rest[r - 1] + d
			c.len[r] = max(d.Magnitude, 1e-3)
		end
	end
	for _, c in ipairs(cloth.cols) do
		if c.right then
			c.gap = {}
			for r = 1, min(c.n, c.right.n) do
				c.gap[r] = ((c.right.at + c.right.rest[r]) - (c.at + c.rest[r])).Magnitude
			end
		end
	end
end

-- The turn that takes one direction to another by the shortest way.
local function swing(a, b)
	local dot = clamp(a:Dot(b), -1, 1)
	local axis = a:Cross(b)
	local m = axis.Magnitude
	if m < 1e-5 then
		return dot > 0 and CFrame.identity or CFrame.Angles(math.pi, 0, 0)
	end
	return CFrame.fromAxisAngle(axis / m, math.acos(dot))
end

local function out(p, caps)
	for _, c in ipairs(caps) do
		local a, ab, rr = c[1], c[2], c[3]
		local t = clamp((p - a):Dot(ab) / c[4], 0, 1)
		local d = p - (a + ab * t)
		local m = d.Magnitude
		if m < rr then
			p += (m > 1e-4 and d / m or c[5]) * (rr - m)
		end
	end
	return p
end

local function capsule(list, a, b, r, back)
	local ab = b - a
	table.insert(list, { a, ab, r, max(ab:Dot(ab), 1e-4), back })
end

-- Moves the cloth one frame on. Called by Rig:put, after the pose of this frame.
function Cloth.Step(cloth, now)
	local rig = cloth.rig
	local pos = rig.root.CFrame.Position
	if pos.Y < -900 or rig.fade > 0.97 then
		cloth.t = nil
		return
	end
	if cloth.t == now then
		return
	end
	if not rig.soft.view then
		local far = (pos - workspace.CurrentCamera.CFrame.Position).Magnitude
		cloth.skip = (cloth.skip or 0) + 1
		local u = rig.height * rig.k
		if far > 60 + u * 7 or (far > 40 + u * 4 or Cloth.Low) and cloth.skip % 2 == 0 then
			return
		end
	end
	local dt = cloth.t and now - cloth.t or 0
	cloth.t = now
	if cloth.k ~= rig.k or not cloth.u then
		measure(cloth)
		cloth.fresh = true
	end
	local u = cloth.u
	-- what the strips hang from, this frame
	local holds = {}
	local function hold(c)
		local part = c.j[1].w.Part0
		local cf = holds[part]
		if not cf then
			cf = part == rig.root and rig.root.CFrame or rig:at(part.Name)
			holds[part] = cf
		end
		return cf
	end
	if cloth.fresh or dt <= 0 or dt > 0.25 or cloth.pos and (cloth.pos - pos).Magnitude > max(14, u * 14) then
		-- a new place: it hangs as it was cut
		cloth.fresh = nil
		cloth.pos, cloth.over = pos, 0
		for _, c in ipairs(cloth.cols) do
			local h = hold(c) * CFrame.new(c.at)
			for r = 0, c.n do
				c.p[r] = h * c.rest[r]
				c.q[r] = c.p[r]
			end
		end
		dt = STEP
	end
	cloth.pos = pos
	local caps = {}
	if cloth.hard then
		cloth.hard(capsule, caps)
	else
		local back = -rig.root.CFrame.LookVector
		for _, t in ipairs(TRUNK) do
			local cf = rig.joints[t[1]] and rig:at(t[1])
			if cf then
				capsule(caps, cf * (t[2] * u), cf * (t[3] * u), t[4] * u, back)
			end
		end
		for _, t in ipairs(LIMBS) do
			if rig.joints[t[1]] then
				local a, b = rig:at(t[1]), rig:at(t[2])
				capsule(caps, a.Position, b.Position, t[3] * u, back)
				capsule(caps, b.Position, b * Vector3.new(0, -3 * u, 0), t[3] * 0.85 * u, back)
			end
		end
	end
	local floor = cloth.floor or pos.Y
	-- wind: a slow breeze with gusts, always from the same quarter of the sky, and the air one runs through
	local gust = 0.55 + 0.45 * sin(now * 0.7) * sin(now * 0.31 + 1)
	local wind = Vector3.new(0.75, 0, 0.55) * (7 + 10 * gust) * (cloth.breeze or 1)
	local fall = Vector3.new(0, -34 * max(1, u ^ 0.6), 0) * (cloth.weight or 1)
	if cloth.lift then -- energy streams up through it
		fall += Vector3.new(0, cloth.lift * max(1, u ^ 0.6), 0)
	end
	cloth.over = min(cloth.over + dt, STEP * 3)
	local steps = max(1, math.floor(cloth.over / STEP + 0.5))
	cloth.over = max(0, cloth.over - steps * STEP)
	local h = dt < STEP and dt or STEP
	if steps == 1 then
		h = min(dt, STEP * 1.5)
	end
	local drag = 0.975 ^ (h / STEP)
	local was = cloth.holds or holds
	for s = 1, steps do
		local a = s / steps
		for _, c in ipairs(cloth.cols) do
			local part = c.j[1].w.Part0
			local now1 = holds[part] or hold(c)
			local cf = was[part] and was[part]:Lerp(now1, a) or now1
			c.h = cf * CFrame.new(c.at)
			local p, q = c.p, c.q
			p[0] = c.h.Position
			local shape = cloth.shape or 0.05
			for r = 1, c.n do
				local x = p[r]
				local v = (x - q[r]) * drag
				local flap = noise(now * 1.9 + c.seed, r * 0.35, c.seed) * 26
				local side = c.h.RightVector * flap * 0.35 - c.h.LookVector * max(0, flap) * 0.8
				q[r] = x
				x += v + (fall + (wind + side) * (0.4 + 0.6 * r / c.n) * sqrt(u)) * (h * h)
				-- it remembers a little how it was cut: more at the shoulders, hardly at the hem
				p[r] = x:Lerp(c.h * c.rest[r], shape * (1 - 0.75 * r / c.n))
			end
		end
		for _ = 1, 3 do
			for _, c in ipairs(cloth.cols) do
				local p = c.p
				if c.gap then
					local o = c.right.p
					for r = 1, #c.gap do
						local d = o[r] - p[r]
						local m = d.Magnitude
						local g = c.gap[r]
						local want = clamp(m, g * 0.72, g * 1.12)
						if want ~= m and m > 1e-4 then
							local f = d * ((m - want) / m * 0.4)
							p[r] += f
							o[r] -= f
						end
					end
				end
				for r = 1, c.n do
					local d = p[r] - p[r - 1]
					local m = d.Magnitude
					if m > 1e-4 then
						p[r] = p[r - 1] + d * (c.len[r] / m)
					end
					local x = out(p[r], caps)
					if x.Y < floor + 0.02 then
						x = Vector3.new(x.X, floor + 0.02, x.Z)
					end
					p[r] = x
				end
			end
		end
	end
	cloth.holds = holds
	-- pieces: each turned from how it was cut to how it hangs, its width towards the next strip
	for _, c in ipairs(cloth.cols) do
		local up = holds[c.j[1].w.Part0]
		local rot = up.Rotation
		local parent = up
		for r = 1, c.n do
			local j = c.j[r]
			local d0 = rot * (c.rest[r] - c.rest[r - 1])
			local d1 = c.p[r] - c.p[r - 1]
			if d1.Magnitude < 1e-4 then
				d1 = d0
			end
			local turn = swing(d0.Unit, d1.Unit)
			local a, b = c.left or c, c.right or c
			if a ~= b and a.p[r] and b.p[r] then
				local s0 = turn * (rot * ((b.at + b.rest[r]) - (a.at + a.rest[r])))
				local s1 = b.p[r] - a.p[r]
				local n = d1.Unit
				s0 -= n * s0:Dot(n)
				s1 -= n * s1:Dot(n)
				if s0.Magnitude > 1e-3 and s1.Magnitude > 1e-3 then
					local e0, e1 = s0.Unit, s1.Unit
					local ang = math.atan2(e0:Cross(e1):Dot(n), e0:Dot(e1))
					turn = CFrame.fromAxisAngle(n, clamp(ang, -1, 1)) * turn
				end
			end
			local cf = CFrame.new(c.p[r - 1]) * turn * rot
			j.w.C0 = parent:Inverse() * cf * j.w.C1
			parent = cf
		end
	end
end

-- A push: a landing, a blow, an eruption underfoot. dir in studs a second.
function Cloth.Push(cloth, dir, spread)
	if not cloth or not cloth.t then
		return
	end
	for _, c in ipairs(cloth.cols) do
		for r = 1, c.n do
			if c.q[r] then
				local k = r / c.n
				local side = spread and (c.p[r] - cloth.pos) * Vector3.new(1, 0, 1) or Vector3.zero
				c.q[r] -= (dir * k + (side.Magnitude > 0.01 and side.Unit * spread * k or Vector3.zero)) * STEP
			end
		end
	end
end

return Cloth
