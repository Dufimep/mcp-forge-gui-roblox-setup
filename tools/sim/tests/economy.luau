local d = function() return Data.Get(me) end
-- passive tick: +1 per second at the start
local c0 = d().chi Sim.run(5) local gained = d().chi - c0
check("+1 Chi per second", gained >= 4 and gained <= 8, gained)
for _, code in ipairs({ "GUARDIAN", "PLUSONE", "HANDSEAL", "BOSSTIME" }) do local ok, m = req("RedeemCode", code) check("code " .. code, ok, m) end
local ok = req("RedeemCode", "GUARDIAN") check("code only once", ok == false) ok = req("RedeemCode", { 1 }) check("code table refused", ok == false)
check("coins from codes", d().coins == 700, d().coins) check("relics from codes", d().relics == 120, d().relics)
-- buy the next guardian, too expensive ones refused, no skipping
local g2, g3 = C.Guardians[2], C.Guardians[5]
Sim.run(1) ok = req("BuyGuardian", g3.id) check("no skipping guardians", ok == false)
dbg("coins", g2.cost) Sim.run(0.5) check("needs the first island", req("BuyGuardian", g2.id) == false) dbg("best", 1) Sim.run(0.5) local before = d().coins ok = req("BuyGuardian", g2.id) check("buy guardian 2", ok ~= false and d().guardianTier == 2 and d().coins == before - g2.cost, d().coins)
-- upgrades, awaken
dbg("coins", 1e7) Sim.run(1.1) for _, u in ipairs(C.Upgrades) do local o, m = req("Upgrade", u.id) check("upgrade " .. u.id, o ~= false and (d().upgrades[u.id] or 0) == 1, m) Sim.run(0.15) end
for z = 1, 15 do d().mats["m" .. z] = 900 d().mats["c" .. z] = 90 end for i = 1, 10 do req("Awaken", d().guardian) Sim.run(0.3) end check("the later forms ask for Souls", (d().awaken[d().guardian] or 0) < 10 and d().souls == 0, d().awaken[d().guardian]) adm("souls", 60) local soul0 = d().souls Sim.run(1)
do local ok2, why = req("Awaken", d().guardian) check("the third step asks for Bond", ok2 == false and (d().awaken[d().guardian] or 0) == 2 and string.find(tostring(why), "Bond") ~= nil, why) end d().bond[d().guardian] = { l = 20, x = 0 } for i = 1, 10 do req("Awaken", d().guardian) Sim.run(0.3) end check("Souls were spent", d().souls < soul0, soul0 .. " > " .. d().souls) check("awaken to 10", (d().awaken[d().guardian] or 0) == 10, d().awaken[d().guardian])
ok = req("Awaken", d().guardian) check("awaken stops at 10", ok == false) check("stage 5 reached", me:GetAttribute("GuardianStage") == 5, me:GetAttribute("GuardianStage")) Sim.run(14)
-- techniques in order
dbg("best", 45) dbg("coins", 1e12) Sim.run(1.2)
ok = req("LearnTech", "gale_star") check("dojo order enforced", ok == false)
ok = req("LearnTech", "spiral_core") check("learn spiral core", ok and d().techs.spiral_core) ok = req("EquipTech", "Q", "spiral_core") check("equip Q", ok and d().techSlots.Q == "spiral_core")
ok = req("EquipTech", "T", "spiral_core") check("T needs rebirths", ok == false) ok = req("EquipTech", "E", "gravity_star") check("cannot equip unowned", ok == false) ok = req("LearnTech", "gravity_star") check("eye technique not for sale", ok == false)
Sim.run(4)
-- eyes
dbg("relics", 1200) Sim.run(1.1) local r0 = d().relics ok = req("RollEye") local n = 0 for _ in pairs(d().eyes) do n += 1 end check("roll eye", ok and n == 1 and r0 - d().relics == C.EyeRoll.cost, d().relics - r0) Sim.run(8)
local id = next(d().eyes) if d().eye ~= id then req("EquipEye", id) end check("eye worn", d().eye == id, d().eye)
-- beasts, scrolls, fuse
for _, b in ipairs(C.Beasts) do Sim.run(0.3) local o, m = req("BuyBeast", b.id) check("  beast " .. b.id .. (b.gate and " only at the Gate" or b.relics and " for Relics" or ""), (o ~= false) == (b.cost ~= nil and b.cost <= 1e12 and not b.gate or b.id == "baku" and o ~= false), m) end
Sim.run(1) for i = 1, 4 do local o, m = req("Hatch", "bamboo", 3) if o == false then say("  hatch", m) end Sim.run(1.2) end
local s = 0 for _ in pairs(d().summons) do s += 1 end check("scrolls gave summons", s >= 3, s)
Sim.run(10)
-- rebirth
ok = req("Rebirth") check("rebirth needs the level", ok == false or d().rebirths == 1)
local need = F.rebirthLevel(d().rebirths) dbg("chi", 1e9) Sim.run(1) local lv = d().level local rb = d().rebirths ok = req("Rebirth") check("rebirth", ok and d().rebirths == rb + 1 and d().level < lv, "level was " .. lv .. " need " .. need .. " now " .. d().level .. " rebirths " .. rb .. " > " .. d().rebirths .. " " .. tostring(ok))
-- daily, gifts, quests, titles, surges
Sim.run(1.1) ok = req("ClaimDaily") check("daily", ok) ok = req("ClaimDaily") check("daily once", ok == false) dbg("gifts") Sim.run(0.2) ok = req("ClaimGift", 1) check("gift 1", ok) ok = req("ClaimGift", 1) check("gift once", ok == false)
ok = req("Surge", 1) check("surge", ok) ok = req("Surge", 1) check("surge recharges", ok == false) Sim.run(1.2)
ok = req("BuyRelic", "p_power") check("relic potion", ok, d().potions.chi) ok = req("EquipTitle", "recruit") check("title", ok ~= false) ok = req("EquipTitle", "nope") check("bad title refused", ok == false)
ok = req("Setting", "lowVfx", true) check("setting", ok ~= false and d().settings.lowVfx == true) ok = req("Setting", "coins", 5) check("unknown setting refused", ok == false)
Sim.run(3)
finish("economy")
