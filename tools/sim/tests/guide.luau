-- the training isle on the server: guide rules | guide leave | guide late. A pupil from zero does every lesson through the real code
local what = SimArgs[2] or "rules"
local G, St = require(root.Services.GuideService), require(root.Services.StageService)
local T = require(root.Shared.Tutorial)
local d = function() return Data.Get(me) end
local function ask(...) local a = table.pack(...) local r = {} Sim.task.spawn(function() r = table.pack(Sim.remotes.Request.OnServerInvoke(me, table.unpack(a, 1, a.n))) end) return r[1], r[2] end
local function act(a, dir, aim) Sim.remotes.Combat.OnServerEvent:Fire(me, a, dir, aim) end
local log = {} Sim.remotes.Fx.OnClientEvent:Connect(function(k, ...) if k == "Lesson" or k == "LessonDone" or k == "IsleBegin" or k == "IsleEnd" or k == "IsleDone" or k == "TutorialPaid" or k == "KnockOut" then table.insert(log, { k, ... }) say("fx", k, ...) end end)
local fx = {} Sim.remotes.Fx.OnClientEvent:Connect(function(k, x) if k == "Zones" then for _, z in ipairs(x) do z.at = Sim.now() + z.t table.insert(fx, z) end end end)
local pos = me.Character:GetPivot().Position
local function place(p) me.Character:PivotTo(CFrame.new(p)) pos = p end
local function step(dt) Sim.run(dt, nil, dt) pos = me.Character:GetPivot().Position end
local function walk(to, most) for _ = 1, (most or 12) * 20 do if to.Z > 500 and pos.Z < 500 then return false end local v = Vector3.new(to.X - pos.X, 0, to.Z - pos.Z) if v.Magnitude < 1.5 then return true end local go = v.Unit * math.min(v.Magnitude, 16 * 0.05) place(pos + go) step(0.05) end return false end
local function last(k) for i = #log, 1, -1 do if log[i][1] == k then return log[i] end end end
local function lesson() local l = last("Lesson") return l and T.Lessons[l[2]] end
local function wait(f, most) for _ = 1, most * 20 do if f() then return true end step(0.05) end return f() end
local I, P = T.Isle, T.Spots
local function strike(at) local v = Vector3.new(at.X - pos.X, 0, at.Z - pos.Z) act("M1", v.Magnitude > 0.1 and v.Unit or Vector3.new(0, 0, -1), at) end
local function nearest() local run = St.RunOf(me) local b, bd for _, e in pairs(run and run.enemies or {}) do local m = Vector3.new(e.pos.X - pos.X, 0, e.pos.Z - pos.Z).Magnitude if not b or m < bd then b, bd = e, m end end return b, bd end
say("isle parts", workspace.Map:FindFirstChild("Tutorial") and #workspace.Map.Tutorial:GetDescendants())
check("the isle stands", workspace.Map:FindFirstChild("Tutorial") ~= nil)
if what == "rules" then
	local x = d() x.tutorial, x.goal, x.coins = 0, 0, 0
	check("Step is refused when nothing is done", ask("Tutorial", 1) == false)
	check("Step refuses nonsense", ask("Tutorial", "x") == false and ask("Tutorial", 5) == false and ask("Tutorial", 99) == false and ask("Tutorial", 0 / 0) == false)
	check("Go without a lesson is refused", ask("IsleGo") == false)
	check("Leave without a lesson is refused", ask("IsleLeave") == false)
	check("the isle starts", ask("IsleStart") == true)
	check("not twice", ask("IsleStart") == false)
	step(0.3) check("on the isle", (pos - I).Magnitude < 60, pos) check("lesson 1", lesson() == "move")
	check("the boss is shut", ask("JoinTitan") == false) check("duels are shut", ask("DuelQueue", true) == false)
	check("Go is refused before the last lesson", ask("IsleGo") == false)
	walk(I + P.ring) check("strike comes", wait(function() return lesson() == "strike" end, 5))
	local t0 = Sim.now() while lesson() == "strike" and Sim.now() - t0 < 40 do local e, m = nearest() if e then if m > 7 then walk(e.pos + (pos - e.pos).Unit * 5, 0.5) step(0.05) else strike(e.pos) step(0.35) end else step(0.1) end end
	check("eight blows", lesson() == "train", Sim.now() - t0)
	local chi = d().chi walk(I + P.stones) check("Chi rises in the circle", wait(function() return lesson() == "tech" end, 14), d().chi - chi)
	walk(I + P.ring + Vector3.new(0, 0, -6)) t0 = Sim.now() while lesson() == "tech" and Sim.now() - t0 < 20 do local e = nearest() act("E", e and (e.pos - pos).Unit or Vector3.new(0, 0, -1), e and e.pos or I) step(0.4) end
	check("a technique", lesson() == "dodge", Sim.now() - t0)
	-- first it stands still: struck, but never knocked out, and nothing counts
	local hum = me.Character.Humanoid wait(function() return last("Lesson")[3] > 0 end, 9) check("standing still does not count", last("Lesson")[3] == 0) check("it hurts, but nobody falls", hum.Health < hum.MaxHealth and hum.Health >= hum.MaxHealth * 0.2, hum.Health) check("not down", me:GetAttribute("Down") == nil)
	t0 = Sim.now() while lesson() == "dodge" and Sim.now() - t0 < 40 do local z = fx[#fx] if z and z.at > Sim.now() and Vector3.new(pos.X - z.p.X, 0, pos.Z - z.p.Z).Magnitude < z.r + 3 then local away = pos - I local dir = (Vector3.new(-pos.X + I.X, 0, -pos.Z + I.Z)) dir = dir.Magnitude > 1 and dir.Unit or Vector3.xAxis walk(pos + dir * 14, 0.8) else step(0.05) end end
	check("stepped out three times", lesson() == "fight", Sim.now() - t0)
	t0 = Sim.now() step(1.2) check("three foes", (function() local n = 0 for _ in pairs(St.RunOf(me).enemies) do n += 1 end return n end)() == 3)
	local best = d().bestStage local coins = d().coins
	while lesson() == "fight" and Sim.now() - t0 < 90 do local e, m = nearest() if e then if m > 7 then walk(e.pos + (pos - e.pos).Unit * 5, 0.3) step(0.05) else strike(e.pos) step(0.3) end else step(0.1) end end
	check("the foes fell", lesson() == "wear", Sim.now() - t0) check("one jewel in the bag, bound, not worn", (function() local n, x = 0, nil for _, t in pairs(d().talismans) do n += 1 x = t end return n == 1 and x.b == true and next(d().worn) == nil end)()) step(6) check("waits for it", lesson() == "wear")
	do local key = next(d().talismans) check("a tip nobody knows is refused", ask("Tip", "x") == false and ask("Tip", {}) == false and ask("Tip") == false) check("worn", ask("Wear", key) ~= false and wait(function() return lesson() == "ult" end, 4)) check("noted", d().guide.tips.status == true and d().guide.jewel == true) end check("the field pays no Coins", d().coins == coins, d().coins - coins) check("no island is won by it", d().bestStage == best)
	step(1.5) t0 = Sim.now() check("the bar is full", require(root.Services.UltService).Get(me) >= 100) act("R", Vector3.new(0, 0, -1), I) step(0.2) say("casting", require(root.Services.UltService).IsCasting(me))
	check("the ultimate", wait(function() return lesson() == "awaken" end, 20), Sim.now() - t0)
	step(0.2) say("coins", d().coins, "level", F.awakenLevel(d(), d().guardian), "cost", F.awakenCost(d().guardian, 0, d()))
	check("enough Coins for it", d().coins >= F.awakenCost(d().guardian, F.awakenLevel(d(), d().guardian), d()))
	walk(I + P.altar) check("standing there is not enough", (function() step(1.5) return lesson() == "awaken" end)())
	local lv = F.awakenLevel(d(), d().guardian) check("awakens", ask("Awaken", d().guardian) ~= false) check("one level more", F.awakenLevel(d(), d().guardian) == lv + 1)
	check("the road", wait(function() return lesson() == "road" end, 5)) local c0, p0 = d().coins, d().pearls
	walk(I + P.gate + Vector3.new(0, 0, 3)) check("home", wait(function() return last("IsleDone") ~= nil end, 6)) step(0.5)
	check("in the lobby", (pos - Vector3.new(0, 4, 72)).Magnitude < 60, pos) check("the prize", d().coins - c0 == 60 and d().pearls - p0 == 50, d().coins - c0) check("noted", d().guide.isle == true) check("no field is left", St.RunOf(me) == nil)
	-- a second time: free to do again, but no prize
	check("again", ask("IsleStart") == true) step(1) check("the gate does nothing yet", ask("IsleGo") == false) c0 = d().coins check("skip", ask("IsleLeave") == true) step(0.5) check("in the lobby again", (pos - Vector3.new(0, 4, 72)).Magnitude < 60) check("skip pays nothing", d().coins == c0)
	-- the first steps
	x = d() x.stats.swings, x.stats.techs, x.tutorial, x.guide.paid = 10, 1, 0, 0 x.chi = 70 c0 = x.coins
	check("step 1 pays", ask("Tutorial", 1) == true and d().coins - c0 == 25, d().coins - c0) check("not twice", ask("Tutorial", 1) == false and d().coins - c0 == 25) check("step 2", ask("Tutorial", 2) == true and d().coins - c0 == 60) check("step 4 is not open", ask("Tutorial", 4) == false)
elseif what == "late" then
	-- somebody who came before there was a tutorial: their steps are paid once
	local x = d() x.tutorial, x.guide = 5, { film = false, isle = false, at = 1, paid = 0 } x.bestStage = 9 local c0, p0 = x.coins, x.pearls
	G.OnProfileLoaded(me, x) check("five steps are paid", x.coins - c0 == 300 and x.pearls == p0, x.coins - c0) check("noted", x.guide.paid == 5) G.OnProfileLoaded(me, x) check("only once", x.coins - c0 == 300)
	x.tutorial = 99 G.OnProfileLoaded(me, x) check("never more than there are", x.tutorial == T.Count and x.guide.paid == T.Count)
	check("the isle is open to them", ask("IsleStart") == true) step(0.3) walk(I + P.ring) check("goes on", wait(function() return lesson() == "strike" end, 5))
	-- falls off / starts over in the middle of a lesson
	me.Character.Humanoid.Health = 0 step(0.2) place(Vector3.new(0, 4, 72)) step(4) check("back on the isle at the same lesson", lesson() == "strike" and G.On(me), pos)
	-- the island cannot be entered from it
	local ok = pcall(St.Begin or function() end, me, 1) step(0.3) say("begin", ok, G.On(me))
	check("skip", ask("IsleLeave") == true or not G.On(me)) step(0.3)
end
finish("guide " .. what)
