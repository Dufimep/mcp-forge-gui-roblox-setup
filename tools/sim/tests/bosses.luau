-- every phase and every move of a boss, by itself: bosses <kind>.  Zones must appear, hurt, and leave nothing behind.
local B, St, Kit = require(root.Shared.Bosses), require(root.Services.StageService), require(root.Services.BossKit)
local kind = SimArgs[2]
local d = Data.Get(me)
adm("chi", 1e6) Sim.run(1)
local dummy = { bossIsland = nil } for i, s in ipairs(C.Stages) do if s.boss == kind then dummy.bossIsland = i end end
if not dummy.bossIsland then finish("bosses " .. kind .. " (world boss: see titan)") return end
adm("island", dummy.bossIsland) Sim.run(1) adm("god")
local z0 = 0 Sim.remotes.Fx.OnClientEvent:Connect(function(k) if k == "Zones" then z0 += 1 end end)
-- clear the waves until the boss stands
for _ = 1, 200 do if St.BossBrain(me) then break end adm("chi", C.Stages[dummy.bossIsland].rec * 20) for _, t in ipairs(St.Targets(me)) do me.Character:PivotTo(CFrame.new(t.pos + Vector3.new(0, 4, 5))) Sim.mouse() Sim.run(0.3) Sim.mouse(true) break end Sim.run(0.25) end
local brain = St.BossBrain(me) check("the boss came", brain ~= nil) if not brain then finish("bosses " .. kind) return end
check("three phases or more", #brain.def.phases >= 3, #brain.def.phases)
local all = {} for _, p in ipairs(brain.def.phases) do for _, m in ipairs(p.moves) do all[m] = true end end local n = 0 for _ in pairs(all) do n += 1 end check("six moves or more", n >= 6, n)
local run, center = St.RunOf(me), C.StageCenter(dummy.bossIsland)
adm("god") local hum = me.Character:FindFirstChildOfClass("Humanoid")
for ph = 1, #brain.def.phases do
	if ph > 1 then local ok, why = adm("bossPhase") check("phase " .. ph, ok ~= false and brain.phase == ph, why) check("  safe while it changes", brain.e.guard > Sim.now()) Sim.run(B.Show.phase + 0.5) end
	for _, mv in ipairs(brain.def.phases[ph].moves) do
		brain:cancel() run.state = "fight" hum.Health = hum.MaxHealth me.Character:PivotTo(CFrame.new(center + Vector3.new(12, 3, 9))) brain.e.pos = Vector3.new(center.X, brain.e.pos.Y, center.Z) Sim.run(0.7) brain:cancel()
		local before, hp, t = z0, hum.Health, 0 local low = hp
		brain:cast(mv, { pos = me.Character:GetPivot().Position, vel = Vector3.zero }) local len = brain.busy - Sim.now()
		repeat Sim.run(0.1) t += 0.1 low = math.min(low, low - (hum.MaxHealth - hum.Health)) hum.Health = hum.MaxHealth if run.state ~= "fight" then low = 0 break end until t > len + 1.2
		check("  " .. ph .. " " .. mv, (z0 > before or mv == "clones" and #St.Targets(me) >= 3) and brain.phase == ph, string.format("%.1fs, marks %d, damage standing still %.0f%%", len, z0 - before, (hp - low) / hum.MaxHealth * 100))
		if run.state == "down" then req("KnockOut", "retry") Sim.run(0.6) run = St.RunOf(me) brain = St.BossBrain(me) or brain break end
	end
	if St.BossBrain(me) ~= brain then break end
end
finish("bosses " .. kind)
