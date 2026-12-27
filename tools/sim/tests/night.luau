-- overlapping casts: the darkest wins and daylight comes back once everything is over
local L = game:GetService("Lighting") local function air() return L:FindFirstChildOfClass("Atmosphere") end
adm("chi", "1000000") adm("noCooldown") Sim.run(1.2) adm("dummies") adm("techs") Sim.run(1.5)
check("nothing hangs before the painted sky by day", air() == nil) local day = L.Brightness
local function low(sec) local m = L.Brightness for _ = 1, math.ceil(sec / 0.1) do Sim.run(0.1) m = math.min(m, L.Brightness) end return m end
adm("summonNow", "koi") local s = low(1.5) check("night falls for a summon", s < day * 0.9 and s > day * 0.7, s) check("the night covers the sky", air() ~= nil) Sim.run(14)
check("day after a summon", math.abs(L.Brightness - day) < 0.05, L.Brightness)
adm("tryBeast", "fox") Sim.run(1) adm("fillUlt") Sim.run(0.3) key("F") local b = low(1.5) check("night falls for Beast Mode", b < day * 0.9 and b > day * 0.7, b) Sim.run(4) check("  bright enough to fight in after the change", L.Brightness > day * 0.95, L.Brightness) Sim.run(9)
adm("tryTech", "E:gust_barrage") Sim.run(0.8) adm("fillUlt") Sim.run(0.3) key("E") Sim.run(1.6) key("R") Sim.run(1.3) local u = L.Brightness for _ = 1, 12 do Sim.run(0.1) u = math.max(u, L.Brightness) end check("a quick technique does not cut the ultimate's night short", u < day * 0.82, u) Sim.run(12)
check("day after everything", math.abs(L.Brightness - day) < 0.05, L.Brightness) check("sky clear again", air() == nil) check("fog back where the realm has it", math.abs(L.FogEnd - 1400) < 20, L.FogEnd)
-- a scene with a night of its own: its own haze while it stands, the realm's after it
local haze, start = L.FogColor, L.FogStart adm("try", "salvation") Sim.run(1) adm("stage", "3") Sim.run(8) adm("fillUlt") Sim.run(0.4) key("R") local near, blue = 1e9, false
for _ = 1, 90 do Sim.run(0.1) if L.FogEnd < near then near, blue = L.FogEnd, L.FogColor.B > L.FogColor.R * 1.5 end end
check("the Black Hour has its own blue night air", near < 260 and near > 100 and blue, near) Sim.run(3)
check("the realm's haze is back after it", math.abs(L.FogEnd - 1400) < 20 and L.FogStart == start and L.FogColor == haze, L.FogEnd)
finish("night")
