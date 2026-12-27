-- how the body moves in a blow: frames in which both hands stand still before the hit, and how hard the movement jerks
local BM, Mv = require(root.Client.BodyMoves), require(root.Shared.Moves)
local Cos = require(root.Client.Cosmetics)
local char = me.Character local J = {} for _, p in char:GetDescendants() do if p:IsA("Motor6D") then J[p.Name] = p end end
local function world(name) local m = J[name] local cf = CFrame.new() while m do cf = m.C0 * m.Transform * m.C1:Inverse() * cf m = m.Part0:FindFirstChildOfClass("Motor6D") end return cf.Position end
adm("chi", "10") Sim.run(1)
local still, all, worst, sum, n, peak = 0, 0, 0, 0, 0, 0 local who = "" local by = {}
for _, g in { "monk", "tide", "ember", "frost", "storm", "tengu", "asura", "reaper", "prism", "lunar" } do
	local list = BM.Styles[g]
	for k, name in list do
		local s = Mv.Strike(g, 5, k, C.Strike.cooldown) Cos.Strike(me, char, s, g, Mv.Strike(g, 5, k % 5 + 1, C.Strike.cooldown)) local p1, p2, v1 = nil, nil, nil
		for f = 1, math.floor(s.cd * 60) do Sim.run(1 / 60, nil, 1 / 60)
			local a, b = world("RightWrist"), world("LeftWrist")
			if p1 then local v = a - p1 local w = b - p2
				if f / 60 < s.hits[1].t then all += 1 if v.Magnitude < 0.03 and w.Magnitude < 0.03 then still += 1 end end
				if v1 then local j = (v - v1).Magnitude sum += j n += 1 if j > worst then worst = j who = name .. " " .. f end if not by[name] or j > by[name].j then by[name] = { n = name, j = j, f = f, v = v.Magnitude, h = s.hits[1].t * 60 } end end
				peak = math.max(peak, v.Magnitude) v1 = v
			end p1, p2 = a, b end
	end
end
local L = {} for _, b in by do table.insert(L, b) end table.sort(L, function(a, b) return a.j > b.j end) local o = {} for i = 1, 14 do local b = L[i] table.insert(o, string.format("%s f%d %.1f (hit f%.0f)", b.n, b.f, b.j, b.h)) end print(table.concat(o, " | "))
print(string.format("frozen before the hit: %d of %d frames (%.0f%%)   change of speed per frame: mean %.3f, worst %.2f studs (%s)   fastest hand %.2f", still, all, still / math.max(1, all) * 100, sum / n, worst, who, peak))
finish("smooth")
