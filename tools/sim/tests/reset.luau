-- one player starts from zero (Admin, Give): reset. Only the owner, only the one who is named; what was paid for stays; the old life can come back
local A = require(root.Services.AdminService) local Http = game:GetService("HttpService")
local disk = Sim.disk.GuardianRising_Profiles_v1
local function saved(k) return disk[k] and Http:JSONDecode(disk[k]) end
local function ask(p, ...) local a = table.pack(...) return Sim.go(function() return A.Run(p, table.unpack(a, 1, a.n)) end, 20) end local function keep(p) return Sim.go(function() return Data.SaveNow(p) end, 5) end
local function come(name, id) local p = Sim.make(name, id) Sim.join(p, Vector3.new(10, 4, 30)) Sim.run(2) return p end
local bee, cat = come("Bee", 9002), come("Cat", 9003)
local d = Data.Get(bee) d.coins, d.level, d.rebirths, d.bestStage, d.guardianTier, d.guardian = 5e6, 300, 9, 45, 6, "bloom" d.pearls, d.pearlsPaid, d.sealsPaid, d.perks.chi = 500, 1200, 4, true d.receipts.r1 = 5 d.bought.pearls500 = 1
d.relicGuardians.varekh, d.entrusted.varekh, d.honors.beta = true, me.UserId, true d.settings.music = 0.1 d.friends.by = 77 d.guide.film, d.guide.isle = true, true d.talismans["1"] = { s = 1, r = 5, p = 90, l = 3, a = { { "strike", 0.5 } } } d.codes.UPDATE4 = true
local given for _, t in require(root.Shared.Config).Titles do if t.given then given = t.id break end end d.honors[given] = true
local dc = Data.Get(cat) dc.coins = 4321
keep(bee) Sim.run(1)
local ok, why = ask(me, "reset", "Bee", nil) check("not on oneself", not ok, why)
ok, why = ask(me, "reset", "Cat", 9002) check("a wrong name does nothing", not ok and saved("u_9002").data.coins == 5e6, why)
ok, why = ask(me, "reset", nil, 9002) check("no name does nothing", not ok, why)
A.Revoke(cat) ok, why = ask(cat, "reset", "Bee", 9002) check("players cannot", not ok and bee._d.kicked == nil, why)
Sim.failStore = true ok, why = ask(me, "reset", "Bee", 9002) check("a store that is down: nothing changes", not ok and bee._d.kicked == nil and Data.Get(bee).coins == 5e6, why) Sim.failStore = false Sim.run(1)
keep(bee) check("and saving goes on", saved("u_9002").data.coins >= 5e6)
ok, why = ask(me, "reset", "Bee", 9002) Sim.run(1) check("reset", ok and bee._d.kicked ~= nil, why) say(bee._d.kicked)
local s = saved("u_9002") check("lock is off", s.lock == nil) check("the old life is laid by", #saved("old_9002").lives == 1 and saved("old_9002").lives[1].data.coins >= 5e6)
check("the other player keeps everything", Data.Get(cat).coins >= 4321 and cat._d.kicked == nil)
local b2 = come("Bee", 9002) d = Data.Get(b2)
check("zero", d.level == 1 and d.rebirths == 0 and d.coins < 1000 and d.bestStage == 0 and d.guardian == "monk" and d.guardianTier == 1 and next(d.talismans) == nil and d.pearls < 500 and next(d.entrusted) == nil and next(d.codes) == nil, d.level .. " " .. d.coins .. " " .. d.guardian .. " pearls " .. d.pearls)
check("the film and the isle come again", not d.guide.film and not d.guide.isle)
check("paid things stay", d.pearlsPaid == 1200 and d.sealsPaid == 4 and d.perks.chi == true and d.receipts.r1 == 5 and d.bought.pearls500 == 1) check("settings, given title", d.settings.music == 0.1 and d.honors[given] == true) check("no second newcomer's reward", d.friends.paid == true)
-- plays on, buys something, and wants the old life back
d.coins, d.pearlsPaid, d.receipts.r2 = 50, 1700, 9 Sim.run(1)
ok, why = ask(me, "unreset", "Bee", 9002) Sim.run(1) check("undo", ok and b2._d.kicked ~= nil, why)
local b3 = come("Bee", 9002) d = Data.Get(b3) check("the old life is back", d.level == 300 and d.rebirths == 9 and d.coins >= 5e6 and d.bestStage == 45 and d.guardian == "bloom" and d.talismans["1"] ~= nil and d.relicGuardians.varekh == true, d.level) check("with what was bought since", d.pearlsPaid == 1700 and d.receipts.r2 == 9)
for i = 1, 4 do local p = i == 1 and b3 or come("Bee", 9002) ok, why = ask(me, "reset", "Bee", 9002) Sim.run(1) if not ok then break end end check("only three lives are kept", ok and #saved("old_9002").lives == 3, why)
ok, why = ask(me, "unreset", "Cat", 9003) check("nothing to bring back", not ok and cat._d.kicked == nil, why)
Data.Protect(cat) ok, why = ask(me, "reset", "Cat", 9003) check("a protected save is left alone", not ok, why)
-- the two buttons
local dee = come("Dee", 9004) Data.Get(dee).coins = 999
State.Emit("OpenMenu", "Admin") Sim.run(1) local panel = me.PlayerGui:FindFirstChild("Admin", true)
local function press(n) local b = panel:FindFirstChild(n, true) b = b:IsA("GuiButton") and b or b:FindFirstChildWhichIsA("GuiButton", true) Sim.click(b) Sim.run(0.5) end
local function text(n) local o = "" for _, l in panel:FindFirstChild(n, true):GetDescendants() do if l:IsA("TextLabel") then o = l.Text end end return o end
press("reset") check("nobody picked: only a hint", text("reset"):find("RESET") ~= nil and dee._d.kicked == nil, text("reset"))
for _ = 1, 9 do if text("Target"):find("Dee") then break end press("Target") end check("Dee picked", text("Target"):find("Dee") ~= nil, text("Target"))
press("reset") check("the first tap asks, by name", text("reset"):find("@Dee") ~= nil and dee._d.kicked == nil, text("reset"))
Sim.run(6) check("and forgets after five seconds", text("reset"):find("RESET") ~= nil, text("reset")) press("reset") check("a late tap only asks again", dee._d.kicked == nil)
press("reset") Sim.run(1) check("the second tap does it", dee._d.kicked ~= nil and saved("u_9004").data.coins == 0, text("reset"))
-- who owns the game is known only once the save is there: the buttons come then, and never for a helper
local strip = panel:FindFirstChild("Anew", true) check("the owner sees the buttons", strip.Visible) me:SetAttribute("Owner", nil) Sim.run(0.2) check("others do not", not strip.Visible)
me:SetAttribute("Owner", true) Sim.run(0.2) check("the owner known late sees them too", strip.Visible)
for k in pairs(Sim.warns) do if string.find(k, "simulated outage", 1, true) then Sim.warns[k] = nil end end
finish("reset")
