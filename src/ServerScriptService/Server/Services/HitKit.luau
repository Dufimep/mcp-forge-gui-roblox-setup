-- ServerScriptService.Server.Services.HitKit (ModuleScript)
-- The one place where damage happens. Strikes, techniques, beast moves, summons and ultimates all
-- describe a shape; this module finds who stands in it, rolls damage and criticals, applies
-- knock-back / stun and tells the attacker's client what landed.
--   shape h: { r, front } circle | { line, w, back } strip | { cone, range } wedge   (studs, degrees)
--            + optional knock, pull, launch, lift, stun
--   ctx:     { origin, dir, center }
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Formulas = require(ReplicatedStorage.Shared.Formulas)

local HitKit = {}
local S
local rng = Random.new()

function HitKit.Init(services)
	S = services
end

local function flat(v)
	return Vector3.new(v.X, 0, v.Z)
end
HitKit.Flat = flat

function HitKit.Inside(h, ctx, pos, radius)
	if h.line then
		local start = ctx.origin - ctx.dir * (h.back or 0)
		local off = flat(pos - start)
		local along = off:Dot(ctx.dir)
		if along < -radius - 3 or along - radius > h.line + (h.back or 0) then
			return false
		end
		return (off - ctx.dir * along).Magnitude - radius <= (h.w or 14)
	elseif h.cone then
		local off = flat(pos - ctx.origin)
		local dist = off.Magnitude
		if dist - radius > h.range then
			return false
		end
		if dist < radius + 4 then
			return true
		end
		return math.deg(math.acos(math.clamp(off.Unit:Dot(ctx.dir), -1, 1))) <= h.cone
	end
	local center = h.front and ctx.origin + ctx.dir * h.front or ctx.center or ctx.origin
	return flat(pos - center).Magnitude - radius <= h.r
end

-- Everything this player may hurt right now: { e = enemy | boss, titan = bool }.
function HitKit.Targets(player)
	local list = {}
	for _, e in ipairs(S.Stage.Targets(player)) do
		table.insert(list, { e = e })
	end
	local titan = S.Titan.Target(player)
	if titan then
		table.insert(list, { e = titan, titan = true })
	end
	local foe = S.Duel.Target(player)
	if foe then
		table.insert(list, { e = foe, duel = true })
	end
	return list
end

-- Still there to be hit? (techniques that hold on to a target ask before every later hit)
function HitKit.Live(player, t)
	if t.titan then
		return S.Titan.Target(player) == t.e and t.e.hp > 0
	elseif t.duel then
		return S.Duel.Target(player) == t.e
	end
	return t.e.hp > 0
end

function HitKit.Nearest(player, pos, range, skip)
	local best, bestD
	for _, t in ipairs(HitKit.Targets(player)) do
		if not (skip and skip[t.e]) then
			local d = flat(t.e.pos - pos).Magnitude - t.e.radius
			if d <= range and (not bestD or d < bestD) then
				best, bestD = t, d
			end
		end
	end
	return best, bestD
end

-- Damage multiplier from Beast Mode, Wrath, Time Over and technique buffs.
function HitKit.Boost(player)
	local m = S.Tech.DamageBoost(player) * S.Wrath.Damage(player) * S.Over.Damage(player)
	if S.Ult.InBeast(player) then
		m *= Config.BeastMode.damage
	end
	return m
end

-- What talismans add to a blow. Duels are fought without them.
local KEY = { M1 = "strike", Tech = "tech", R = "ult", Summon = "summon" }
local function gear(player, action)
	local g = S.Loot.Mods(player)
	local key = KEY[action]
	local m = 1 + g.dmg + (key and g[key] or 0)
	if g.souls.storm then
		m += 0.06 * (S.Stage.StyleRank(player) - 1)
	end
	return m, g.crit, g.critdmg
end

-- Hurts one target. Returns the row the client shows. action and share say how hard it shakes a boss.
function HitKit.One(player, t, base, h, center, action, share)
	local data = S.Data.Get(player)
	local mult, chance, bonus = 1, 0, 0
	if not t.duel then
		mult, chance, bonus = gear(player, action or "Tech")
	end
	local crit = rng:NextNumber() < Formulas.critChance(data) + chance
	local amount = base * mult * rng:NextNumber(0.95, 1.05) * (crit and Config.Crit.mult + bonus or 1)
	local e = t.e
	local hp
	local shake = e.brkMax and (Config.Break.points[action or "Tech"] or 1) * math.min(1, share or 0.2)
	if t.titan then
		hp, amount = S.Titan.Damage(player, amount, shake)
	elseif t.duel then
		amount, hp = S.Duel.Damage(player, e, amount, h, center or e.pos)
	else
		hp, amount = S.Stage.Damage(player, e, amount)
		if hp > 0 and shake then
			S.Stage.Stagger(player, e, shake)
		end
		if hp > 0 and h then
			S.Stage.Push(player, e, center or e.pos, h)
			if h.stun then
				S.Stage.Stun(player, e, h.stun)
			end
		end
	end
	return { id = t.titan and "titan" or e.id, dmg = amount, crit = crit, hp = hp, max = e.max, brk = e.brkMax and math.floor(e.brk / e.brkMax * 100) / 100 or nil }
end

-- Sends the confirmed hits to the attacker. share: part of the whole move (big numbers for finishers).
function HitKit.Report(player, action, rows, share, id)
	if #rows > 0 then
		S.Stage.Landed(player, action, id)
		S.Sync.Fx(player, "Hits", action, rows, share, id)
	end
end

-- Hits everything inside a shape. opts: { once = set, share, id, only = fn(t) } -> targets hit
function HitKit.Hit(player, h, ctx, base, action, opts)
	opts = opts or {}
	if not S.Data.Get(player) or not S.Stage.RootOf(player) then
		return {}
	end
	local rows, struck = {}, {}
	local center = h.front and ctx.origin + ctx.dir * h.front or ctx.center or ctx.origin
	for _, t in ipairs(HitKit.Targets(player)) do
		if not (opts.once and opts.once[t.e]) and not (opts.only and not opts.only(t)) and HitKit.Inside(h, ctx, t.e.pos, t.e.radius) then
			if opts.once then
				opts.once[t.e] = true
			end
			table.insert(struck, t)
			table.insert(rows, HitKit.One(player, t, base, h, center, action, opts.share))
		end
	end
	HitKit.Report(player, action, rows, opts.share, opts.id)
	return struck
end

-- Straight down to the floor under a point.
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
function HitKit.Floor(char, pos)
	params.FilterDescendantsInstances = { char }
	local hit = workspace:Raycast(pos + Vector3.new(0, 3, 0), Vector3.new(0, -30, 0), params)
	return hit and hit.Position.Y or pos.Y - 3
end

-- A client vector is only trusted when every part of it is a sane number.
function HitKit.Sane(v)
	return typeof(v) == "Vector3" and v == v and math.abs(v.X) < 1e6 and math.abs(v.Y) < 1e6 and math.abs(v.Z) < 1e6
end

return HitKit
