-- the bond between the weapon in hand and the guardian: found at once, struck together, gone with another guardian
local Loot, Forge, St = require(root.Services.LootService), require(root.Shared.Forge), require(root.Services.StageService)
local Combat = require(root.Client.Combat)
local d = Data.Get(me) d.bestStage, d.level, d.chi = 12, 200, 1e4 for _, g in ipairs(C.Guardians) do if not g.own then d.relicGuardians[g.id] = true end end d.guardianTier = C.MainGuardians Sim.run(0.5)
local duo = 0 Sim.remotes.Fx.OnClientEvent:Connect(function(k, a) if k == "SoulFx" and a == "duo" then duo += 1 end end)
-- a guardian for every step of the bond with a piece somebody can own
local function find(want) for _, item in ipairs(Forge.Items) do if item.slot == "weapon" and item.realm then for _, g in ipairs(C.Guardians) do if not g.own and Forge.Pairing(item.kind, g.id) == want then return item, g end end end end end
local base
for want = 0, 2 do
	local item, g = find(want) check("somebody for step " .. want, item ~= nil, item and item.name .. " + " .. g.name)
	d.gear.own[item.id], d.gear.q[item.id], d.gear.weapon = 0, 60, item.id d.guardian = g.id Loot.Changed(me) Sim.run(1.2)
	check("  felt", Loot.Mods(me).pair == want, Loot.Mods(me).pair)
	local other = select(2, find(0)) if want == 2 then for _, o in ipairs(C.Guardians) do if Forge.Pairing(item.kind, o.id) == 0 then other = o end end d.guardian = other.id check("  gone with another guardian, at once", Loot.Mods(me).pair == 0) d.guardian = g.id check("  and back", Loot.Mods(me).pair == 2) end
	duo = 0 adm("dummies") Sim.run(1.5)
	local hrp = me.Character.HumanoidRootPart
	local run for _ = 1, 1 do run = St.RunOf and St.RunOf(me) end
	local n = 0 for _ = 1, 30 do Combat.Use("M1") n += 1 Sim.run(0.55) end
	check("  strikes together", want == 0 and duo == 0 or want > 0 and duo >= 1, duo .. " in " .. n)
	adm("dummies") Sim.run(1)
end
-- Oath Nectar: twice the Bond; what a potion gave is gone when it ends
local LiveS = require(root.Services.LiveService)
d.guardian = "jade" d.bond.jade = { l = 1, x = 0 } LiveS.Deed(me, "kills", 2) local one = d.bond.jade.x d.bond.jade = { l = 1, x = 0 } d.potions.bond = 100 LiveS.Deed(me, "kills", 2) check("Oath Wine", math.abs(d.bond.jade.x - one * 2) < 1e-6 and one > 0, one) d.potions.bond = 0
local dmg = Loot.Mods(me).dmg d.flasks.might = 1 check("a draught", req("ForgeDrink", "might") ~= false or req("Drink", "might") ~= false) Sim.run(0.3) local more = Loot.Mods(me).dmg check("  makes you stronger", more > dmg, more - dmg) d.potions.might = 2 Sim.run(4) check("  for a while", math.abs(Loot.Mods(me).dmg - dmg) < 1e-6)
finish("pair")
