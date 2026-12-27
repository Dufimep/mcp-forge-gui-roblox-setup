local Http = game:GetService("HttpService")
local disk = Sim.disk.GuardianRising_Profiles_v1
local function saved(id) return disk["u_" .. id] and Http:JSONDecode(disk["u_" .. id]) end
check("not session-only", Data.IsSessionOnly(me) == false)
-- a second player with a real save
local b = Sim.make("Bee", 9002) Sim.join(b, Vector3.new(10, 4, 30)) Sim.run(1)
local d = Data.Get(b) d.chi, d.coins, d.rebirths, d.guardianTier, d.guardian = 5e6, 777, 9, 3, "tide" d.techs.spiral_core = true d.mastery.spiral_core = { level = 4, xp = 7 } d.eyes.halo = true d.eye = "halo"
d.summons["1"] = { id = "koi" } d.equipped = { "1" } d.nextSummonId = 2 d.quests.dailyClaimed = {} d.souls, d.dust, d.goal, d.seals, d.sealsPaid = 21, 340, 5, 17, 12 d.pearls, d.pearlsPaid, d.tens.wander, d.sure.limited, d.blessing.till, d.pearlShop.day, d.pearlShop.n.chi = 777, 88, 6, true, 2e9, 20000, 2 d.draws = { { t = 5, b = "wander", k = "dust", i = "+80 Dust", n = 3 } } d.stars.reaper, d.relicGuardians.reaper, d.pity.wander, d.perks.chi, d.bought.starter, d.receipts.abc, d.beasts.tiger = 3, true, 41, true, 1, 5, true local loot = require(root.Services.LootService) loot.Drop(b, 6, nil, 0, 5) loot.Drop(b, 6, nil, 0, 2) local worn0 = table.clone(d.worn) local bag0 = 0 for _ in pairs(d.talismans) do bag0 += 1 end 
d.rank, d.rankXp, d.bond.tide, d.trials.tide, d.trialLoss, d.world, d.season.points, d.season.got, d.seen = 14, 90, { l = 6, x = 31 }, true, { id = "ember", n = 2 }, { tier = 2, max = 3, bosses = { z2 = true } }, 3000, 4, "2.0"
d.stats.playtime = 900 Sim.leave(b) Sim.run(2)
local s = saved(9002) check("saved on leave", s and s.data.coins == 777 and s.data.eye == "halo" and s.lock == nil, s and s.data.coins)
-- outage: load fails -> kick, never overwritten
Sim.failStore = true local b2 = Sim.make("Bee", 9002) Sim.join(b2, Vector3.new(10, 4, 30)) Sim.run(30)
check("outage kicks instead of a blank save", b2._d.kicked ~= nil and Data.Get(b2) == nil, b2._d.kicked) Sim.failStore = false Sim.run(2)
s = saved(9002) check("save untouched by the outage", s.data.coins == 777 and s.data.rebirths == 9)
-- comes back whole
local b3 = Sim.make("Bee", 9002) Sim.skip(3600) Sim.join(b3, Vector3.new(10, 4, 30)) Sim.run(1.5) d = Data.Get(b3)
check("save comes back", d and d.coins == 777 and d.rebirths == 9 and d.guardian == "tide" and d.techs.spiral_core == true and d.mastery.spiral_core.level == 4 and d.summons["1"].id == "koi" and d.equipped[1] == "1")
local bag1 = 0 for _ in pairs(d.talismans) do bag1 += 1 end check("talismans, Souls, Dust, goals and Seals come back", bag1 == bag0 and bag1 >= 2 and d.souls == 21 and d.dust >= 340 and d.goal == 5 and d.seals == 17 and d.sealsPaid == 12 and d.pearls >= 777 and d.pearlsPaid >= 88 and d.tens.wander == 6 and d.sure.limited == true and d.blessing.till == 2e9 and d.pearlShop.n.chi == 2 and #d.draws == 1 and d.draws[1].i == "+80 Dust" and d.stars.reaper == 3 and d.relicGuardians.reaper and d.pity.wander == 41 and d.perks.chi == true and d.bought.starter == 1 and d.receipts.abc == 5 and d.beasts.tiger and next(d.worn) ~= nil) for k, v in pairs(worn0) do check("  still worn in " .. k, d.worn[k] == v and d.talismans[v] ~= nil) end check("offline reward waiting", d.offline and d.offline.amount > 0, d.offline.seconds .. " s, " .. d.offline.amount)
check("the long road comes back", d.rank == 14 and d.rankXp == 90 and d.bond.tide.l == 6 and d.bond.tide.x == 31 and d.trials.tide == true and d.trialLoss.id == "ember" and d.trialLoss.n == 2 and d.world.tier == 2 and d.world.max == 3 and d.world.bosses.z2 == true and d.season.points == 3000 and d.season.got == 4 and d.seen == "2.0", table.concat({ d.rank, d.rankXp, d.world.tier, d.world.max, tostring(d.world.bosses.z2), d.season.points, d.season.got, tostring(d.seen), d.trialLoss.n, d.bond.tide.l }, " "))
-- lock: another server owns it
local raw = saved(9002) raw.lock = { job = "other", t = Sim.os.time() + 1e9 } 
-- protect: nothing from here on reaches the save
check("protect", Data.Protect(b3) == "protected") d.coins = 1 d.guardian = "asura" Sim.leave(b3) Sim.run(2) s = saved(9002)
check("protected save keeps the old values", s.data.coins == 777 and s.data.guardian == "tide", s.data.coins)
-- trial gear never saved
local b4 = Sim.make("Bee", 9002) Sim.join(b4, Vector3.new(10, 4, 30)) Sim.run(1.5) d = Data.Get(b4) d.guardian = "asura" d.eye = "eclipse" d.beast = "nope" d.techSlots.Q = "gravity_star" Sim.leave(b4) Sim.run(2) s = saved(9002)
check("trial gear not saved", s.data.guardian == "tide" and s.data.eye == "" and s.data.beast == "" and s.data.techSlots.Q == "", s.data.guardian)
-- locked elsewhere: loads only after the other server's lock is old, and never writes over a live lock
raw = saved(9002) raw.lock = { job = "other", t = Sim.os.time() } disk.u_9002 = Http:JSONEncode(raw)
local b5 = Sim.make("Bee", 9002) Sim.join(b5, Vector3.new(10, 4, 30)) Sim.run(6) check("waits for the other server", Data.Get(b5) == nil) Sim.run(16) say("  after waiting:", Data.Get(b5) and "took over" or "still waiting", b5._d.kicked)
-- a save from before this update: every new field appears, nothing old is lost; a broken bag does no harm
disk.u_9003 = Http:JSONEncode({ data = { coins = 555, chi = 1e12, level = 80, rebirths = 28, guardianTier = 9, guardian = "colossus", bestStage = 13, relics = 44, worn = { s1 = "gone" }, stats = { kills = 900, playtime = 90000 } } })
local old = Sim.make("Old", 9003) Sim.join(old, Vector3.new(10, 4, 34)) Sim.run(2) local o = Data.Get(old) check("an old save opens", o and o.coins >= 0 and o.v4 == true and (o.mats.m1 or 0) == 12 and (o.mats.c4 or 0) == 1 and o.guardian == "colossus" and o.bestStage == 13 and o.stats.kills == 900 and o.souls == 0 and o.goal == 0 and o.seals == 3 + 3 * 4 and o.pearls >= 600 and next(o.receipts) == nil and o.stats.parries == 0, o and o.coins) check("  and starts the long road where it stands", o and o.rank == 1 and o.world.max >= 1 and next(o.bond) == nil and o.season.points == 0, o and o.world.max) Sim.run(3) Sim.leave(old) Sim.run(2) s = saved(9003) check("  and is kept", s.data.guardianTier == 9 and s.data.rebirths == 28)
-- shutdown saves
local me0 = Data.Get(me) me0.coins = 4242 for _, f in ipairs(Sim.closers) do Sim.go(f, 20) end check("shutdown saves", saved(7001).data.coins == 4242)
for k, v in pairs(Sim.warns) do if string.find(k, "simulated outage", 1, true) then Sim.warns[k] = nil end end
finish("saves")
