-- which form a guardian is seen and fights in: a trial of an admin ends by itself, the player's own choice is kept
local Menus = require(root.Client.Menus) local F = require(root.Shared.Formulas) local State = require(root.Client.State) local Sync = require(root.Services.SyncService)
local d = Data.Get(me) d.tutorial, d.goal, d.bestStage, d.coins, d.souls, d.guardianTier = 8, 8, 20, 1e12, 9999, 8
local function worn() return me:GetAttribute("GuardianStage") end
d.awaken.tide, d.awaken.ember = 6, 9 req("EquipGuardian", "tide") Sync.MarkDirty(me) Sim.run(1.2)
check("a guardian at +6 stands there in stage 4", d.guardian == "tide" and worn() == 4, d.guardian .. " " .. tostring(worn()))
-- the bug of the video: an admin's trial stayed for every guardian until the player left
adm("stage", "2") Sim.run(0.8) check("an admin's trial shows", worn() == 2, worn())
req("EquipGuardian", "ember") Sim.run(0.8) check("it does not follow to the next guardian", d.guardian == "ember" and worn() == 5, d.guardian .. " " .. tostring(worn()))
req("EquipGuardian", "tide") Sim.run(0.8) adm("stage", "2") Sim.run(0.6) me.Character.Humanoid.Health = 0 Sim.run(8)
for z = 1, 15 do d.mats["m" .. z], d.mats["c" .. z] = 900, 90 end d.awaken.tide, d.bond.tide = 5, { l = 20, x = 0 } Sim.run(0.5) local ok, why = Sim.go(function() return Sim.remotes.Request.OnServerInvoke(me, "Awaken", "tide") end, 3) Sim.run(1.5)
check("awakening ends the trial", ok and d.awaken.tide == 6 and worn() == 4, tostring(ok) .. " " .. tostring(why) .. " " .. tostring(worn()))
-- the five buttons of the Awaken window
Menus.Open("Awaken", "tide") Sim.run(0.8)
local function chips() local t = {} for _, b in ipairs(Menus.current.frame:GetDescendants()) do if b:IsA("TextButton") then for _, l in ipairs(b:GetDescendants()) do if l:IsA("TextLabel") and (string.match(l.Text, "^%d$") or string.match(l.Text, "^%d  ON$") or l.Text == "+9") then t[tonumber(string.match(l.Text, "^%d")) or 5] = { b = b, l = l } end end end end return t end
local c = chips() check("five forms to tap, the worn one says ON", c[1] and c[2] and c[4] and c[5] and c[4].l.Text == "4  ON", c[4] and c[4].l.Text)
Sim.click(c[3].b) Sim.run(1) check("a tap changes the guardian in the world", worn() == 3 and d.form.tide == 3 and c[3].l.Text == "3  ON", tostring(worn()) .. " " .. c[3].l.Text)
Sim.click(c[5].b) Sim.run(1) check("a form not reached yet is only looked at", worn() == 3 and d.form.tide == 3, worn())
Sim.click(c[4].b) Sim.run(1) check("back to the highest", worn() == 4 and d.form.tide == nil, worn())
Sim.click(c[1].b) Sim.run(1) Menus.Close() Sim.run(0.4)
req("EquipGuardian", "ember") Sim.run(0.7) check("every guardian keeps its own form", worn() == 5, worn()) req("EquipGuardian", "tide") Sim.run(0.7) check("and it is still there later", worn() == 1, worn())
-- what is not allowed
for _, bad in ipairs({ { "tide", 5 }, { "tide", 0 }, { "tide", 2.5 }, { "tide", "3" }, { "tide" }, { "lunar", 1 }, { "nobody", 1 }, { 7, 1 }, {} }) do req("SetForm", bad[1], bad[2]) Sim.run(0.12) end
check("wrong wishes change nothing", worn() == 1 and d.form.tide == 1 and d.form.lunar == nil and d.form.nobody == nil, worn())
me:SetAttribute("InDuel", true) req("SetForm", "tide", 3) me:SetAttribute("InDuel", nil) me:SetAttribute("WrathUntil", 1e12) req("SetForm", "tide", 3) me:SetAttribute("WrathUntil", nil) Sim.run(0.4) check("not in a duel, not in wrath", worn() == 1, worn())
-- the picture in the window: a leap stays inside
local FV = require(root.Client.FormView) check("the picture module is there", type(FV) == "table")
-- a save from before has no such list
local old = require(root.Services.DataService) check("a new save has the list", type(old.Template.form) == "table")
finish("wearform")
