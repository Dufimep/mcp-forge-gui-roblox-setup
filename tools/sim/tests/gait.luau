-- the way a body walks: feet that are down stay where they are, none goes under the ground, nothing jerks, every carriage is sound
local CA, G = require(root.Client.CharAnim), require(root.Client.Gait)
local char, hrp = me.Character, me.Character.HumanoidRootPart local J = {} for _, p in char:GetDescendants() do if p:IsA("Motor6D") then J[p.Name] = p end end
require(root.Client.Cosmetics).Hide(me, 9999) adm("chi", "10") Sim.run(1)
local function world(name) local m = J[name] local cf = CFrame.new() while m do cf = m.C0 * m.Transform * m.C1:Inverse() * cf m = m.Part0:FindFirstChildOfClass("Motor6D") end return hrp.CFrame * cf end
local y0 = hrp.Position.Y local ground = y0 - 3
local function sole(side) local cf, low = world(side .. "Ankle"), 9 for x = -1, 1, 2 do for z = -1, 1, 2 do low = math.min(low, (cf * Vector3.new(x * 0.5, -0.15, z * 0.5)).Y) end end return low - ground end
local function finite() for n, m in J do for _, v in { m.Transform:GetComponents() } do if v ~= v or math.abs(v) > 40 then return n end end end end
local pos, yaw, vy = hrp.Position, 0, 0
local function go(seconds, speed, o) -- walks, and measures
	o = o or {} local r = { slide = 0, n = 0, under = 0, jerk = 0, who = "", up = 0, frames = 0 } local last, lastV = {}, {} local prev = {}
	for _ = 1, math.floor(seconds * 60) do
		local dt = 1 / 60 yaw += (o.turn or 0) * dt
		if o.jump and not r.jumped then vy = 50 r.jumped = true end if vy ~= 0 or pos.Y > y0 then vy -= 196 * dt end
		local way = CFrame.Angles(0, yaw + (o.way or 0), 0).LookVector pos += way * speed * dt + Vector3.new(0, vy * dt, 0) if pos.Y <= y0 then pos = Vector3.new(pos.X, y0, pos.Z) vy = math.max(vy, 0) end
		char:PivotTo(CFrame.new(pos) * CFrame.Angles(0, yaw, 0)) hrp.AssemblyLinearVelocity = way * speed + Vector3.new(0, vy, 0)
		Sim.run(dt, nil, dt) r.frames += 1 r.broke = r.broke or finite()
		for _, side in { "Right", "Left" } do
			local s = sole(side) r.under = math.min(r.under, s) local f = (world(side .. "Ankle") * CFrame.new(0, 0, 0)).Position
			local g = CA.Gait(char) if prev[side] and s < 0.12 and g and g.legs[side].lift < 0.02 and pos.Y == y0 then r.slide += (Vector3.new(f.X, 0, f.Z) - Vector3.new(prev[side].X, 0, prev[side].Z)).Magnitude r.n += 1 end prev[side] = f
		end
		for name, m in J do local c = m.Transform if last[name] then local _, a = (last[name]:Inverse() * c):ToAxisAngle() a = math.deg(a) if a > 180 then a = 360 - a end if lastV[name] then local j = math.abs(a - lastV[name]) if j > r.jerk then r.jerk = j r.who = name .. " f" .. r.frames end end lastV[name] = a end last[name] = c end
	end
	r.slide = r.n > 0 and r.slide / r.n * 60 or 0 return r
end
local names = {} for n in G.Styles do table.insert(names, n) end table.sort(names)
local part, of = string.match(SimArgs[2] or "", "^(%d)/(%d)$") -- 1/4: a quarter of them
if part then local all = names names = {} for i, n in all do if i % tonumber(of) == tonumber(part) - 1 then table.insert(names, n) end end elseif SimArgs[2] then names = string.split(SimArgs[2], ",") end
local broke, sunk, slid, jerk = {}, {}, {}, {}
for _, n in names do
	CA.Carry(char, n) go(0.5, 0)
	for _, c in { { "idle", 1, 0 }, { "walk", 1.2, 7 }, { "run", 1.2, 20 }, { "fast", 1, 28 }, { "stop", 0.8, 0 }, { "back", 0.7, 12, { way = math.pi } }, { "side", 0.7, 16, { way = math.pi / 2 } }, { "turn", 0.8, 0, { turn = 3 } }, { "jump", 0.9, 18, { jump = true } }, { "rest", 0.6, 0 } } do
		local r = go(c[2], c[3], c[4]) local id = n .. " " .. c[1]
		if r.broke then table.insert(broke, id .. " " .. r.broke) end if r.under < -0.3 then table.insert(sunk, string.format("%s %.2f", id, r.under)) end
		local top = ({ idle = 0.3, walk = 2.6, run = 6, fast = 12 })[c[1]] if top and r.slide > top then table.insert(slid, string.format("%s %.1f/s", id, r.slide)) end
		if r.jerk > 38 then table.insert(jerk, string.format("%s %.0f %s", id, r.jerk, r.who)) end
		if n == "monk" or n == "caldrith3" then say(string.format("%s: slide %.2f studs/s, lowest %.2f, jerk %.0f (%s)", id, r.slide, r.under, r.jerk, r.who)) end
	end
end
check(#names .. " carriages sound", #broke == 0, table.concat(broke, ", ")) check("no foot under the ground", #sunk == 0, table.concat(sunk, ", ")) check("a foot that is down stays", #slid == 0, table.concat(slid, ", ")) check("nothing jerks", #jerk == 0, table.concat(jerk, ", "))
finish("gait")
