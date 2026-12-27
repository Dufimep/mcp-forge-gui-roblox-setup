-- ServerScriptService.Server.Services.BossKit (ModuleScript)
-- What islands and the world boss share: marked ground (circles, strips, rings, shockwaves, safe light),
-- and the brain that walks a boss through its phases. Everything is decided here; clients draw what they are told.
--   ctx: { center, radius, y, scale, send(kind, ...), marks() -> { { key, pos, vel } }, hurt(key, share, zone), adds(n), images(n), turned(phase, def) }
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Bosses = require(ReplicatedStorage.Shared.Bosses)

local BossKit = {}
local rng = Random.new()
local WAVE = 36 -- studs a second

function BossKit.Init() end

local function flat(v)
	return Vector3.new(v.X, 0, v.Z)
end

-- Marked ground ---------------------------------------------------------------------------------------------
local Zones = {}
Zones.__index = Zones
function BossKit.Zones(ctx)
	return setmetatable({ list = {}, out = {}, air = {}, ctx = ctx }, Zones)
end

-- z: { k = "circle" | "line" | "ring" | "wave" | "safe", p, r, n (inner), d, l, w, t, spots, dmg, fx }
function Zones:add(z)
	z.at = os.clock() + z.t
	z.k = z.k or "circle"
	table.insert(self.list, z)
	table.insert(self.out, { k = z.k, p = z.p, r = z.r, n = z.n, d = z.d, l = z.l, w = z.w, t = z.t, s = z.k == "wave" and WAVE or nil, spots = z.spots, fx = z.fx, look = z.look })
end

function Zones:clear()
	if #self.list > 0 or #self.out > 0 then
		self.list, self.out = {}, {}
		self.ctx.send("ZonesOff")
	end
end

local function inside(z, pos, y)
	if pos.Y - y >= 12 then
		return false
	end
	if z.k == "line" then
		local off = flat(pos - z.p)
		local along = off:Dot(z.d)
		return along > -1 and along < z.l and (off - z.d * along).Magnitude <= z.w
	end
	local d = flat(pos - (z.p or Vector3.zero)).Magnitude
	if z.k == "ring" then
		return d <= z.r and d > z.n
	elseif z.k == "safe" then
		for _, s in ipairs(z.spots) do
			if flat(pos - s.p).Magnitude <= s.r + 0.5 then
				return false
			end
		end
		return true
	end
	return d <= z.r
end

-- Marked ground that is about to go off under this position: seconds left, or nil.
function Zones:threat(pos, within)
	local best
	local now = os.clock()
	for _, z in ipairs(self.list) do
		local left = z.at - now
		if z.k == "wave" then
			left = z.at + flat(pos - z.p).Magnitude / WAVE - now
			if left > 0 and left <= within and flat(pos - z.p).Magnitude < z.r then
				best = math.min(best or left, left)
			end
		elseif left > 0 and left <= within and inside(z, pos, self.ctx.y) then
			best = math.min(best or left, left)
		end
	end
	return best
end

function Zones:step(now)
	local ctx = self.ctx
	if #self.out > 0 then
		ctx.send("Zones", self.out)
		self.out = {}
	end
	if #self.list == 0 then
		return
	end
	local marks = ctx.marks()
	for _, m in ipairs(marks) do
		if m.pos.Y - ctx.y > 5 then
			self.air[m.key] = now
		end
	end
	local keep, due = {}, {}
	for _, z in ipairs(self.list) do
		if z.k == "wave" then
			if now >= z.at then
				local r0, r1 = z.now or 0, math.min(z.r, (now - z.at) * WAVE)
				z.now, z.hit = r1, z.hit or {}
				for _, m in ipairs(marks) do
					local d = flat(m.pos - z.p).Magnitude
					if d > r0 and d <= r1 then
						z.hit[m.key] = now + 0.14
					end
					local t = z.hit[m.key]
					if t and now >= t then
						z.hit[m.key] = nil
						if now - (self.air[m.key] or 0) > 0.36 then
							table.insert(due, { m.key, z })
						end
					end
				end
			end
			if now < z.at + z.r / WAVE + 0.3 then
				table.insert(keep, z)
			end
		elseif now >= z.at then
			for _, m in ipairs(marks) do
				if inside(z, m.pos, ctx.y) then
					table.insert(due, { m.key, z })
				end
			end
		else
			table.insert(keep, z)
		end
	end
	self.list = keep
	-- a hit may end the run, so nothing is touched after this
	for _, x in ipairs(due) do
		ctx.hurt(x[1], x[2].dmg or 1, x[2])
	end
end

-- The brain ---------------------------------------------------------------------------------------------------
local Brain = {}
Brain.__index = Brain
-- e: { pos, y, hp, max, radius, ... }  hard: extra pace (deep realms and World Tiers)
function BossKit.Brain(e, id, ctx, zones, hard)
	local def = Bosses.List[id]
	return setmetatable({ e = e, def = def, ctx = ctx, zones = zones, phase = 1, jobs = {}, busy = 0, nextAt = os.clock() + 1.2, size = def.size or 1, hard = hard or 1 }, Brain)
end

function Brain:cancel()
	self.jobs = {}
	self.busy = 0
	self.nextAt = os.clock() + 0.6
	local e = self.e
	e.leap, e.hidden, e.y = nil, nil, 0
	self.zones:clear()
end

function Brain:turn(n)
	self:cancel()
	self.phase = n
	local e, p = self.e, self.def.phases[n]
	local now = os.clock()
	local hold = Bosses.Show.phase
	e.guard, e.frozen = now + hold, now + hold
	e.fury = p.speed or 1
	self.nextAt = now + hold + 0.3
	self.ctx.turned(n, p)
end

-- Takes damage; a phase always ends at its own line, whatever hit it. Returns health left and what went through.
function Brain:hurt(amount)
	local e = self.e
	if os.clock() < (e.guard or 0) or os.clock() < (e.hidden or 0) then
		return e.hp, 0
	end
	local after = self.def.phases[self.phase + 1]
	local floor = after and e.max * after.at or 0
	local before = e.hp
	e.hp = math.max(math.min(floor, e.hp), e.hp - amount)
	if after and e.hp <= floor then
		self:turn(self.phase + 1)
	end
	return e.hp, before - e.hp
end

local function context(self, target)
	local ctx, e, k = self.ctx, self.e, self.size
	local fx, zones = self.def.fx, self.zones
	local c = { phase = self.phase, center = ctx.center, radius = ctx.radius }
	local function ground(p)
		-- on the arena, at floor height
		local off = flat(p - ctx.center)
		if off.Magnitude > ctx.radius - 8 then
			off = off.Unit * (ctx.radius - 8)
		end
		return Vector3.new(ctx.center.X + off.X, ctx.y, ctx.center.Z + off.Z)
	end
	-- several fighters: moves aim at one of them, a different one each time it is asked for
	local function who()
		local marks = ctx.marks()
		if #marks == 0 then
			return target
		end
		target = marks[rng:NextInteger(1, #marks)]
		return target
	end
	function c.mark()
		return ground(who().pos)
	end
	function c.lead(s)
		local m = who()
		return ground(m.pos + flat(m.vel or Vector3.zero) * s)
	end
	function c.pos()
		return Vector3.new(e.pos.X, ctx.y, e.pos.Z)
	end
	function c.aim()
		local d = flat(who().pos - e.pos)
		return d.Magnitude > 0.5 and d.Unit or Vector3.new(0, 0, -1)
	end
	function c.angle()
		return rng:NextNumber(0, 360)
	end
	function c.chance(x)
		return rng:NextNumber() < x
	end
	function c.around(a, b)
		local d = Bosses.Turn(Vector3.new(1, 0, 0), rng:NextNumber(0, 360))
		return ground(who().pos + d * rng:NextNumber(a, b) * k)
	end
	function c.circle(p, r, t, dmg, look)
		zones:add({ k = "circle", p = p, r = r * k, t = t, dmg = dmg, fx = fx, look = look })
	end
	function c.line(p, d, l, w, t, dmg)
		zones:add({ k = "line", p = p, d = d, l = l * k, w = w * k, t = t, dmg = dmg, fx = fx })
	end
	function c.ring(p, r, n, t, dmg)
		zones:add({ k = "ring", p = p, r = r * k, n = n * k, t = t, dmg = dmg, fx = fx })
	end
	function c.wave(p, t, reach, dmg)
		zones:add({ k = "wave", p = p, r = reach * k, t = t, dmg = dmg, fx = fx })
	end
	function c.safe(spots, t, dmg)
		for _, s in ipairs(spots) do
			s.r *= math.sqrt(k)
		end
		zones:add({ k = "safe", p = Vector3.new(ctx.center.X, ctx.y, ctx.center.Z), r = ctx.radius, spots = spots, t = t, dmg = dmg, fx = fx })
	end
	local function move(to, wait, land, hop)
		local now = os.clock()
		e.leap = { from = e.pos, to = Vector3.new(to.X, e.pos.Y, to.Z), wait = now + wait, land = now + math.max(land, wait + 0.01), hop = hop }
	end
	function c.leap(to, wait, land)
		move(ground(to), wait, land, 15 * k)
	end
	function c.dash(to, go, stop)
		move(ground(to), go, stop, 0)
	end
	function c.hide(from, back)
		c.after(from, function()
			e.hidden = os.clock() + back - from
		end)
	end
	function c.act(name, seconds)
		ctx.send("EnemyAct", e.id, name, seconds)
	end
	function c.after(t, fn)
		if t <= 0 then
			fn()
		else
			table.insert(self.jobs, { at = os.clock() + t, fn = fn })
		end
	end
	function c.adds(n)
		ctx.adds(n)
	end
	function c.images(n)
		ctx.images(n)
	end
	return c
end

-- Runs one move by name (also used by tests and the admin panel).
function Brain:cast(name, target)
	local m = Bosses.Moves[name]
	if not m then
		return false
	end
	self.last = name
	local now = os.clock()
	self.busy = now + m.busy + (m.each or 0) * (math.min(3, self.phase) - 1)
	self.nextAt = self.busy + self.def.phases[self.phase].pause / self.hard
	self.zones.ctx.y = self.ctx.y
	m.run(context(self, target))
	return true
end

-- Returns true while a move is under way (the boss does not walk or claw then).
function Brain:step(now)
	local e = self.e
	if now < (e.frozen or 0) then
		return true
	end
	if #self.jobs > 0 then
		local due = {}
		for i = #self.jobs, 1, -1 do
			if now >= self.jobs[i].at then
				table.insert(due, 1, table.remove(self.jobs, i))
			end
		end
		table.sort(due, function(a, b)
			return a.at < b.at
		end)
		for _, j in ipairs(due) do
			j.fn()
		end
	end
	if now < self.busy then
		return true
	end
	if now >= self.nextAt then
		local marks = self.ctx.marks()
		if #marks > 0 then
			local moves = self.def.phases[self.phase].moves
			local name
			repeat
				name = moves[rng:NextInteger(1, #moves)]
			until name ~= self.last or #moves == 1
			self:cast(name, marks[1])
			return true
		end
	end
	return false
end

-- Leaps, dashes and dives: moves e along its way. True while it is carried.
function BossKit.Carry(e, now)
	local l = e.leap
	if not l then
		return false
	end
	if now >= l.land then
		e.pos, e.y, e.leap = l.to, 0, nil
	elseif now >= l.wait then
		local a = (now - l.wait) / (l.land - l.wait)
		e.pos = l.from:Lerp(l.to, a)
		e.y = math.sin(a * math.pi) * (l.hop or 15)
	end
	return true
end

return BossKit
