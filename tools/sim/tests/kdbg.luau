-- windows opened and closed in a hurry: every piece of the screen is back in its place afterwards
local Menus, Hud = require(root.Client.Menus), require(root.Client.Hud)
dbg("best", 8) Sim.run(4) local d = Data.Get(me) d.tutorial, d.goal = 5, 0 require(root.Services.SyncService).MarkDirty(me) Sim.run(3)
local list = { Hud.ui.goal, Hud.ui.bottomF, Hud.ui.topF, Hud.root.Menu } for _, s in pairs(Hud.ui.skills) do table.insert(list, s.button) end
local home = {} for i, o in ipairs(list) do home[i] = o.Position end
for k = 1, 40 do Menus.Open(({ "All", "Quests", "Guardians", "Forge" })[k % 4 + 1]) Sim.run(({ 0.02, 0.1, 0.25, 0.5, 0.9 })[k % 5 + 1]) if k % 3 > 0 then Menus.Close() Sim.run(({ 0.03, 0.15, 0.3, 0.45, 0.05, 0.7, 0.2 })[k % 7 + 1]) end end
Menus.Close() Sim.run(1.2)
local bad = 0 for i, o in ipairs(list) do if o.Position ~= home[i] or o:GetAttribute("Home") then bad += 1 print("lost", o.Name, home[i], o.Position) end end
print(bad == 0 and "all " .. #list .. " pieces home" or bad .. " pieces lost")
