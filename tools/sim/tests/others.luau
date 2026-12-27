-- another player next to you: you must see their guardian, beast, techniques, ultimate and summon without errors
local b = Sim.make("Bee", 9002) Sim.join(b, Vector3.new(8, 4, 24)) Sim.run(1.5)
local d = Data.Get(b) d.chi = 1e6 d.rebirths = 9 for _, t in ipairs(C.Techniques) do d.techs[t.id] = true end for _, e in ipairs(C.Eyes) do d.eyes[e.id] = true end
local R = Sim.remotes.Combat local A = require(root.Services.AdminService) local V = Vector3.new(0, 0, -1)
A.Run(b, "noCooldown") A.Run(b, "dummies") A.Run(b, "tryBeast", "dragon") Sim.run(1)
for _, t in ipairs(C.Techniques) do if not t.swap then A.Run(b, "tryTech", "E:" .. t.id) Sim.run(0.1) R.OnServerEvent:Fire(b, "E", V, Vector3.new(8, 0, 0)) Sim.run((t.charge or 0) + 2.2) end end R.OnServerEvent:Fire(b, "C", V) Sim.run(1.5)
check("their techniques drew", (Sim.kinds.Tech or 0) >= #C.Techniques - 1, Sim.kinds.Tech)
for i, g in ipairs(C.Guardians) do if i % 3 == 1 then A.Run(b, "try", g.id) Sim.run(0.3) A.Run(b, "fillUlt") R.OnServerEvent:Fire(b, "R", V) Sim.run(8) end end check("their ultimates drew", (Sim.kinds.Ult or 0) >= 4, Sim.kinds.Ult) check("your camera stayed yours", workspace.CurrentCamera.CameraType.Name ~= "Scriptable")
A.Run(b, "fillUlt") R.OnServerEvent:Fire(b, "F", V) Sim.run(1) R.OnServerEvent:Fire(b, "M1", V) Sim.run(0.5) R.OnServerEvent:Fire(b, "E", V) Sim.run(1) R.OnServerEvent:Fire(b, "Q", V) Sim.run(12) check("their Beast Mode", (Sim.kinds.BeastMode or 0) == 1)
A.Run(b, "summonNow", "crane") Sim.run(14) check("their summon", (Sim.kinds.Summon or 0) == 1)
Sim.leave(b) Sim.run(2) for _, l in ipairs(Sim.report(true)) do fails += 1 say(l) end
finish("others")
