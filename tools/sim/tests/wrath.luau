-- Wrath: who may lose his temper, for how long, what it is worth, and that it ends. args: rules | fight | seen
local what = SimArgs[2] or "rules"
local M, W = require(root.Shared.Moves), require(root.Services.WrathService) local def = require(root.Shared.Caldrith).Wrath
local Fig, Fx2, State = require(root.Client.Cosmetics), require(root.Client.WrathFx), require(root.Client.State)
local function sec() return (me:GetAttribute("WrathUntil") or 0) - Sim.time() end
local function fire(a) Sim.remotes.Combat.OnServerEvent:Fire(me, a or "X", Vector3.new(0, 0, -1)) Sim.run(0.1) end
Sim.home = CFrame.new(0, me.Character:GetPivot().Position.Y, 44) * CFrame.Angles(0, math.pi, 0) me.Character:PivotTo(Sim.home)
adm("chi", "1000000") Sim.run(0.8)
local X = me.PlayerGui:FindFirstChild("Skill_X", true)
if what == "rules" then
	adm("try", "reaper") Sim.run(0.6)
	fire() check("another guardian has no wrath", not W.Is(me) and me:GetAttribute("WrathUntil") == nil) check("  and no button for it", X and X.Visible == false)
	Sim.key("X") Sim.run(0.3) check("  nor does the key do anything", not W.Is(me))
	adm("try", "caldrith") Sim.run(0.8)
	for form = 1, 5 do
		adm("stage", tostring(form)) Sim.run(0.5) W.Reset(me) check("form " .. form .. ": the button is there", X.Visible) local hum = me.Character.Humanoid local walk = hum.WalkSpeed
		Sim.key("X") Sim.run(0.2) check("  it begins", W.Is(me) and math.abs(sec() - def.seconds[form]) < 0.5, sec()) check("  damage, pace, protection, speed", math.abs(W.Damage(me) - def.damage[form]) < 1e-6 and W.Pace(me) == def.pace and W.Taken(me) == def.taken and hum.WalkSpeed == walk + def.speed, hum.WalkSpeed - walk)
		check("  client and server strike in the same time", M.Pace(me) == W.Pace(me)) local ends = me:GetAttribute("WrathUntil") fire() check("  asking again does not make it longer", me:GetAttribute("WrathUntil") == ends)
		Sim.run(def.seconds[form] + 0.4) check("  it ends, and everything is as before", not W.Is(me) and W.Damage(me) == 1 and M.Pace(me) == 1 and hum.WalkSpeed == walk and not Fx2.Active(me), hum.WalkSpeed - walk)
		fire() check("  not twice in a row", not W.Is(me)) Sim.key("X") Sim.run(0.1) check("  the button counts down", require(root.Client.Combat).Left("X") > def.cooldown - 3, require(root.Client.Combat).Left("X"))
	end
	Sim.run(def.cooldown + 0.2) fire() check("after its rest it can come again", W.Is(me))
	Sim.run(1) adm("try", "monk") Sim.run(1.4) check("he is put away: it is over at once", not W.Is(me) and me:GetAttribute("WrathUntil") == nil and not Fx2.Active(me) and W.Damage(me) == 1)
	adm("try", "caldrith") Sim.run(0.5) check("and taking him up again is no way round the rest", (function() fire() return not W.Is(me) end)())
	W.Reset(me) fire() Sim.run(0.8) check("on once more", W.Is(me)) Sim.spawnChar(me, Vector3.new(0, 4, 30)) Sim.run(1.5) check("a new body: it does not come along", not W.Is(me) and me:GetAttribute("WrathUntil") == nil and not Fx2.Active(me))
	-- nonsense from a client
	W.Reset(me) Sim.run(0.5) for _, v in ipairs({ 0 / 0, "x", false, {}, Vector3.new(1e9, 0, 0), Vector3.zero }) do Sim.remotes.Combat.OnServerEvent:Fire(me, "X", v) end Sim.run(0.2) check("nonsense starts nothing", not W.Is(me))
	-- X with a window open only closes the window
	State.Emit("OpenMenu", "Guardians") Sim.run(0.8) Sim.key("X") Sim.run(0.6) check("X with a window open closes the window, nothing else", not W.Is(me) and require(root.Client.Menus).current == nil)
elseif what == "fight" then
	adm("try", "caldrith") Sim.run(0.6) for _ = 1, 3 do if me:GetAttribute("Dummies") then break end adm("dummies") Sim.run(0.6) end
	local Stage = require(root.Services.StageService) local function solid() for _, e in pairs(Stage.RunOf(me).enemies) do e.hp, e.max = 1e15, 1e15 end end
	for _, form in ipairs({ 1, 3, 5 }) do
		adm("stage", tostring(form)) Sim.run(0.8) W.Reset(me) Sim.run(0.5) solid() reset() local at = Fig.Figure(me).pos
		-- plain strikes without it
		local function combo() reset() for n = 1, 6 do Sim.mouse() Sim.run(0.05) Sim.mouse(true) Sim.run(M.Strike("caldrith", form, n, C.Strike.cooldown, M.Pace(me)).cd) end Sim.run(0.8) local d, k = 0, 0 for _, h in ipairs(Sim.lastHits) do if h[1] == "M1" then for _, x in ipairs(h[2]) do d += x.dmg / (x.crit and C.Crit.mult or 1) k += 1 end end end return d / math.max(1, k), k end
		me.Character:PivotTo(Sim.home) local t0 = Sim.now() local plain = combo() local slow = Sim.now() - t0 Sim.run(1.5)
		me.Character:PivotTo(Sim.home) reset() Sim.key("X") Sim.run(1.1) local roar = tally("Tech") check("form " .. form .. ": the roar hits whoever is near", roar >= 1, roar)
		t0 = Sim.now() local mad = combo() local fast = Sim.now() - t0 check("  a blow is worth more", mad / plain > def.damage[form] * 0.8 and mad / plain < def.damage[form] * 1.25, string.format("%.2f, asked %.2f", mad / plain, def.damage[form])) check("  and comes sooner", fast < slow * 0.9, string.format("%.2f > %.2f", slow, fast))
		me.Character:PivotTo(Sim.home) reset() local far, jump, last = 0, 0, Fig.Figure(me).rig.root.Position
		for _ = 1, 180 do Sim.run(1 / 60, nil, 1 / 60) local g = Fig.Figure(me) local p = g.rig.root.Position far = math.max(far, ((p - me.Character:GetPivot().Position) * Vector3.new(1, 0, 1)).Magnitude) jump = math.max(jump, (p - last).Magnitude) last = p end
		local own = tally("Tech") check("  he strikes by himself while his bearer stands still", own >= 2, own) check("  he goes there in person", far > 8, far) check("  and never by a jump cut", jump < 5.5, jump)
		local most = 0 for _, h in ipairs(Sim.lastHits) do if h[1] == "Tech" then for _, x in ipairs(h[2]) do most = math.max(most, x.dmg / (x.crit and C.Crit.mult or 1)) end end end
		local want = State.data.chi * C.Strike.factor * def.factor * def.damage[form] check("  what it is worth", most / want > 0.8 and most / want < 1.35, string.format("%.2f", most / want))
		local bodies = require(root.Client.Rig) Sim.run(def.seconds[form]) local p = Fig.Figure(me).rig.root.Position check("  afterwards he stands with his bearer again", ((p - me.Character:GetPivot().Position) * Vector3.new(1, 0, 1)).Magnitude < 24 and not Fig.Figure(me).hunt)
	end
	-- less gets through
	local G = require(root.Services.CombatService) W.Reset(me) local a = G.Guard(me, 100) W.Begin(me) local b = G.Guard(me, 100) check("less gets through to the bearer", math.abs(b / a - def.taken) < 0.01, b / a)
else
	-- what the others see: another player's wrath, from its beginning to its end, and nothing is left behind
	local b = Sim.make("Bee", 9002) Sim.join(b, Vector3.new(8, 4, 24)) Sim.run(2) local A = require(root.Services.AdminService) A.Revoke(b) A.Crown(b, Data.Get(b)) Sim.run(0.3)
	check("somebody else holds him", A.Run(me, "give", "caldrith", 9002) ~= false) Sim.run(1) A.Run(me, "stage", "4", 9002) Sim.run(1)
	local function count() local n = 0 for _, d in workspace:GetDescendants() do if d:IsA("Highlight") then n += 1 end end return n end
	local function parts() return #workspace.ClientFx:GetDescendants() end
	local n0, light = count(), game:GetService("Lighting").Brightness
	W.Begin(b) Sim.run(1.2) check("two of them burn: knight and bearer", count() - n0 == 2 and Fx2.Active(b), count() - n0) check("your own screen stays as it is", not Fx2.Active(me) and math.abs(game:GetService("Lighting").Brightness - light) < 0.05)
	A.Run(me, "stage", "5", 9002) Sim.run(1) check("he evolves in the middle of it: it goes on, on the new figure", count() - n0 == 2 and Fx2.Active(b), count() - n0)
	Sim.run(def.seconds[4] + 1) check("and it is over for good", count() == n0 and not Fx2.Active(b), count() - n0)
	W.Reset(b) W.Begin(b) Sim.run(1) Sim.leave(b) Sim.run(1.5) check("they leave in the middle of it", count() <= n0 and not Fx2.Active(b))
	-- again and again: nothing piles up
	adm("try", "caldrith") Sim.run(1) adm("noCooldown") local first
	for i = 1, 3 do Sim.key("X") Sim.run(def.seconds[5] + 2.5) if i == 1 then first = parts() end end check("nothing piles up", parts() <= first * 1.15 + 40, first .. " > " .. parts())
end
finish("wrath")
