-- the player's own body: every move, stance and old pose keeps its feet on the ground, never breaks, hits on time and lets go
local CA, BM, Mv = require(root.Client.CharAnim), require(root.Client.BodyMoves), require(root.Shared.Moves)
local Cos = require(root.Client.Cosmetics)
local char = me.Character local J = {} for _, p in char:GetDescendants() do if p:IsA("Motor6D") then J[p.Name] = p end end
local function world(name) -- where a limb is, from the joints
	local m = J[name] local cf = CFrame.new() while m do cf = m.C0 * m.Transform * m.C1:Inverse() * cf m = m.Part0:FindFirstChildOfClass("Motor6D") end return cf end
local function sole(side) local cf, low = world(side .. "Ankle"), 9 for x = -1, 1, 2 do for z = -1, 1, 2 do low = math.min(low, (cf * Vector3.new(x * 0.5, -0.15, z * 0.5)).Y) end end return low + 3 end -- 0 = the ground
local function finite() for n, m in J do for _, v in { m.Transform:GetComponents() } do if v ~= v or math.abs(v) > 40 then return n end end end return nil end
adm("chi", "10") Sim.run(3)
-- at rest the game's own walk has the body (Gait): what counts is how far it is from the way it stood at the beginning
local home = {} for n, m in J do home[n] = m.Transform end local off = ""
local function still(limit) local worst = 0 off = "" for n, m in J do local _, a = (home[n]:Inverse() * m.Transform):ToAxisAngle() a = math.deg(a) if a > worst then worst = a off = string.format("%s %.0f", n, a) end end return worst < (limit or 24) end
local bad, sunk, float, late = {}, {}, {}, {}
for g, list in BM.Styles do
	-- the owner's guardian has a style for every evolution, as many blows long as that evolution has learned
	local own_, form = string.match(g, "^(varekh)(%d)$") if not own_ then own_, form = string.match(g, "^(caldrith)(%d)$") end if not own_ then own_, form = string.match(g, "^(salvation)(%d)$") end form = tonumber(form) if #list ~= (form and #require(root.Shared[own_ == "varekh" and "Varekh" or own_ == "salvation" and "Salvation" or "Caldrith"]).Strikes[form] or 5) or not BM.Stances[g] then table.insert(bad, g) end
	for n, name in list do
		local m = BM.Moves[name] local s = Mv.Strike(form and own_ or g, form or 5, n, C.Strike.cooldown) if not m or not s then table.insert(bad, g .. n) continue end
		Cos.Strike(me, char, s, g, nil) local up, long = 0, 0 local worst, t, first = 9, 0, math.max(0.05, s.hits[1].t)
		local hitPose for k = 1, 90 do Sim.run(1 / 60, nil, 1 / 60) t += 1 / 60 local broke = finite() if broke then table.insert(bad, name .. " " .. broke) break end
			local low = math.min(sole("Right"), sole("Left")) worst = math.min(worst, low) if low > 0.4 then up += 1 long = math.max(long, up) else up = 0 end end
		if worst < -0.45 then table.insert(sunk, string.format("%s %.2f", name, worst)) end if not m.air and long > 17 then table.insert(float, string.format("%s %.2fs", name, long / 60)) end
	end
end
check("every style is complete and sound", #bad == 0, table.concat(bad, ", ")) check("no foot under the ground", #sunk == 0, table.concat(sunk, ", ")) check("no standing on air (a hop is short)", #float == 0, table.concat(float, ", "))
-- the blow falls with the server's hit: a late hit stretches the wind-up, never the blow
do local s = Mv.Strike("colossus", 5, 4, C.Strike.cooldown) Cos.Strike(me, char, s, "colossus", nil) local function arm() local _, a = J.RightShoulder.Transform:ToAxisAngle() return math.deg(a) end Sim.run(0.24, nil, 1 / 60) local up = arm() Sim.run(0.2, nil, 1 / 60) check("the throw waits for its hit", up > 150 and arm() < 120, math.floor(up) .. " then " .. math.floor(arm())) end
-- every other pose
local list = {} for name in CA.Anims do table.insert(list, name) end table.sort(list) local broke = {}
for _, name in list do CA.Play(char, name, 1) Sim.run(0.3, nil, 1 / 60) local b = finite() if b then table.insert(broke, name) end Sim.run(0.1) for _ = 1, 12 do if not CA.Busy(char) then break end Sim.run(0.3) end end
check("all " .. #list .. " poses sound", #broke == 0, table.concat(broke, ", "))
-- a stance, then the default animation gets every joint back
Sim.run(1.6) check("lets go of every joint", still(), off) Cos.Strike(me, char, Mv.Strike("monk", 1, 1, C.Strike.cooldown), "monk", nil) Sim.run(1) check("stands ready after a blow", not still(12), off) Sim.run(3.4) check("and rests again", still(), off)
-- hit-stop holds the pose and ends by itself; breaking off a turn does not jump
Cos.Strike(me, char, Mv.Strike("asura", 5, 4, C.Strike.cooldown), "asura", nil) Sim.run(0.15, nil, 1 / 60) Cos.Stop(me, char, 0.1) local a = J.Root.Transform Sim.run(0.07, nil, 1 / 60) local _, moved = (a:Inverse() * J.Root.Transform):ToAxisAngle() check("slows down in the blow", math.deg(moved) < 100, math.floor(math.deg(moved)))
CA.Play(char, "palmR", 1, { hits = { 0 }, total = 0.4, style = "monk" }) local b0 = J.Root.Transform Sim.run(1 / 60, nil, 1 / 60) local _, jump = (b0:Inverse() * J.Root.Transform):ToAxisAngle() check("no jump when a turn is cut short", math.deg(jump) < 60, math.floor(math.deg(jump)))
Sim.run(4) check("free at the end", still(), off)
finish("body")
