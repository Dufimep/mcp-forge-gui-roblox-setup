local d = Data.Get(me) dbg("demote") Sim.run(0.5)
check("no longer admin", me:GetAttribute("Admin") == nil)
for _, c in ipairs({ { "souls", 50 }, { "dust", 500 }, { "loot", 7 }, { "seals", 50 }, { "pearls", 500 }, { "bossPhase" }, { "bossMove", "meteor" }, { "coins", 1e9 }, { "chi", 1e9 }, { "god" }, { "fillUlt" }, { "try", "asura" }, { "techs" }, { "titan" }, { "noCooldown" } }) do local co = d.coins local ok = adm(c[1], c[2]) check("admin " .. c[1] .. " refused", ok == false and d.coins == co) Sim.run(0.12) end
local nan, inf = 0 / 0, math.huge
local V = Vector3.new
local before = d.coins
local junk = { nan, inf, -5, 1e308, "x", "", {}, { 1, 2 }, true, V(nan, nan, nan), "gravity_star", 0.5, -1, "monk" }
local actions = { "BuyGuardian", "EquipGuardian", "Awaken", "Upgrade", "BuyBeast", "EquipBeast", "Hatch", "EquipSummon", "DeleteSummon", "Fuse", "AutoDelete", "LearnTech", "EquipTech", "EquipEye", "BuyRelic", "Surge", "ClaimQuest", "RedeemCode", "ClaimGift", "EquipTitle", "Vote", "Travel", "KnockChoice", "Tutorial", "Setting", "Ready", "RollEye", "Rebirth", "JoinTitan", "LeaveTitan", "Admin", "ClaimGoal", "Wear", "WearBest", "TalismanUp", "Salvage", "SalvageAll", "GateDraw", "PearlShop", "GateLog", "BuySeal", "BuyRobux", "Rest", "RestAgain", "ClaimSeason", "SetWorld", "SeenNews", "DuelTrial", "Nope" }
for _, a in ipairs(actions) do for _, j in ipairs(junk) do req(a, j, j) Sim.run(0.1) end req(a) end
check("junk requests gave nothing", d.coins == before and d.relics == 0 and d.rebirths == 0 and d.guardianTier == 1 and d.souls == 0 and d.dust == 0 and d.goal == 0 and d.rank <= 2 and d.world.max == 1 and d.season.got == 0 and next(d.trials) == nil and next(d.talismans) == nil and next(d.worn) == nil and d.seals == 3 and d.sealsPaid == 0 and d.pearls == 100 and d.pearlsPaid == 0 and #d.draws == 0 and next(d.perks) == nil and next(d.stars) == nil and next(d.receipts) == nil, d.coins .. " " .. d.relics .. " " .. d.souls .. " " .. d.dust)
local eq = true for k, v in pairs(d) do if type(v) == "number" and v ~= v then eq = false end end check("no NaN in the save", eq)
table.clear(Sim.wire)
for _, l in ipairs(Sim.report(true)) do fails += 1 say(l) end
-- combat remote junk + spam
local R = Sim.remotes.Combat
dbg("demote") for _, a in ipairs({ "M1", "E", "Q", "T", "C", "R", "F", "Z", "V", "X", 5, {}, nan }) do for _, j in ipairs({ nan, inf, "x", {}, true, V(nan, 0, 0), V(1e30, 0, 0), V(0, 0, 0), V(0, 1, 0) }) do R:FireServer(a, j, j) end Sim.run(0.4) end Sim.run(4)
reset() me.Character:PivotTo(Sim.home) local c0 = d.chi local sw = d.stats.swings
for _ = 1, 100 do for _ = 1, 10 do R:FireServer("M1", V(0, 0, -1)) end Sim.run(1 / 30) end
local got = d.stats.swings - sw check("1000 strikes in 3.4 s stay at the legal rate", got <= 3.4 / (C.Strike.cooldown * 0.9) + 2, got)
-- far aim is clamped
d.techs.heaven_bolt = true d.techSlots.E = "heaven_bolt" local seen
Sim.remotes.Fx.OnClientEvent:Connect(function(k, _, _, origin, dir, center) if k == "Tech" then seen = { origin, center } end end)
Sim.run(6) R:FireServer("E", V(0, 0, -1), V(0, 0, -5000)) Sim.run(2)
if seen and seen[2] then check("aim clamped to range", (seen[2] - seen[1]).Magnitude <= (C.TechById.heaven_bolt.maxRange or 60) + 6, (seen[2] - seen[1]).Magnitude) else check("aimed technique cast", false) end
-- request flood
local slow = 0 for _ = 1, 40 do Sim.task.spawn(function() local ok, m = Sim.remotes.Request:InvokeServer("EquipTitle", "recruit") if m == "Slow down!" then slow += 1 end end) end Sim.run(1) check("request flood throttled", slow >= 20, slow)
for k in pairs(Sim.wire) do if string.find(k, "NaN sent in", 1, true) then Sim.wire[k] = nil end end
-- a full bag: junk still changes nothing
local bag = require(root.Services.LootService) for i = 1, 4 do bag.Drop(me, 2) end d.bestStage = 5 Sim.run(1) local snapB = {} for k, it in pairs(d.talismans) do snapB[k] = it.l or 0 end local dust0 = d.dust
for _, a in ipairs({ "Wear", "TalismanUp", "Salvage" }) do for _, j in ipairs({ nan, inf, "x", {}, true, 0.5, "t999", "__index" }) do req(a, j, j) Sim.run(0.3) end end
local same = d.dust == dust0 for k, l in pairs(snapB) do same = same and d.talismans[k] ~= nil and (d.talismans[k].l or 0) == l end check("the bag is as it was", same)
Sim.run(1)
for k in pairs(Sim.wire) do if string.find(k, "NaN sent in", 1, true) then Sim.wire[k] = nil end end
finish("abuse")
