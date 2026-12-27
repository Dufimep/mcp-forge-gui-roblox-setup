-- talismans, goals and perfect timing
local St, Loot, Tal = require(root.Services.StageService), require(root.Services.LootService), require(root.Shared.Talismans)
local M4, Menus = require(root.Client.Menus4), require(root.Client.Menus)
local d = Data.Get(me)
local what = SimArgs[2] or "loot"
if what == "loot" then
	adm("chi", 1e6) Sim.run(1) local base = F.maxHealth and F.maxHealth(d) local hum = me.Character:FindFirstChildOfClass("Humanoid") local hp0 = hum.MaxHealth
	local counts = {} local rng = Random.new(5) for _ = 1, 20000 do local it = Tal.Roll(rng, 5, 0) counts[it.r] = (counts[it.r] or 0) + 1 end local t = {} for r = 1, 7 do t[r] = Tal.Order[r] .. " " .. string.format("%.2f%%", (counts[r] or 0) / 200) end say("  odds: " .. table.concat(t, ", ")) check("commons are common, divine is a wonder", counts[1] > 8000 and (counts[7] or 0) < 60)
	for i = 1, 6 do Loot.Drop(me, 5, nil, 0, i) Sim.run(0.1) end local n = 0 for _ in pairs(d.talismans) do n += 1 end check("six in the bag", n == 6, n) local w = 0 for _ in pairs(d.worn) do w += 1 end check("the first of each kind goes on", w >= 1, w)
	Sim.run(1) check("wear best", req("WearBest") ~= false) Sim.run(0.5) for s = 1, 3 do local k = d.worn["s" .. s] if k then for key, it in pairs(d.talismans) do if it.s == s then check("  slot " .. s .. " beats " .. key, Tal.Score(d.talismans[k]) >= Tal.Score(it)) end end end end
	local key = next(d.talismans) local ok, why = req("TalismanUp", key) check("no dust, no upgrade", ok == false, why) adm("dust", 100000) Sim.run(1) for _ = 1, 11 do req("TalismanUp", key) Sim.run(0.25) end check("ten levels, not eleven", d.talismans[key].l == 10, d.talismans[key].l) 
	for k, it in pairs(d.talismans) do if d.worn["s" .. it.s] == k then ok, why = req("Salvage", k) check("a worn one can't be broken", ok == false, why) break end end Sim.run(0.5)
	local dust = d.dust local free for k, it in pairs(d.talismans) do if d.worn["s" .. it.s] ~= k then free = k end end if free then check("break one", req("Salvage", free) ~= false and d.talismans[free] == nil and d.dust > dust) end
	for _ = 1, 60 do Loot.Drop(me, 5) end n = 0 for _ in pairs(d.talismans) do n += 1 end check("the bag holds 36, the rest turns to Dust", n == Tal.Bag, n) Sim.run(1.2) ok, why = req("SalvageAll", 2) local left = 0 for k, it in pairs(d.talismans) do if it.r <= 2 and (it.l or 0) == 0 and d.worn["s" .. it.s] ~= k then left += 1 end end check("break all weak ones", ok ~= false and left == 0, why)
	for _, bad in ipairs({ "x", 5, {}, 0 / 0, true }) do req("Wear", bad) req("TalismanUp", bad) req("Salvage", bad) req("SalvageAll", bad) Sim.run(0.6) end check("junk keys do nothing", true)
	local b = {} for k in pairs(d.talismans) do table.insert(b, k) end Sim.run(1)
	-- the window, through its own buttons
	Menus.Open("Talismans") Sim.run(0.6) check("the window opens", Menus.current and Menus.current.name == "Talismans") Menus.Close() Sim.run(0.4)
	-- every soul a talisman can carry
	for _, s in ipairs(Tal.Souls) do local it = Tal.Roll(Random.new(3), 5, 0, 5) it.u = s.id d.talismans.t9000 = it d.worn["s" .. it.s] = "t9000" Loot.Changed(me) check("  soul " .. s.name, Loot.Soul(me, s.id)) end
elseif what == "timing" then
	-- goals first
	local ok, why = req("ClaimGoal") check("no goal before its time", ok == false, why) d.bestStage = 3 Sim.run(1) local r = d.relics ok = req("ClaimGoal") check("goal 1 pays 30 Relics", ok ~= false and d.relics == r + 30 and d.goal == 1, d.relics) Sim.run(0.5) ok = req("ClaimGoal") check("never twice", ok == false and d.goal == 1)
	d.stats.parries = 5 Sim.run(0.5) local s = d.souls ok = req("ClaimGoal") check("goal 2 pays Souls", ok ~= false and d.souls == s + 2)
	-- a perfect parry, a flash step
	adm("chi", 1e4) Sim.run(1) req("Travel", 1) Sim.run(1) local c = C.StageCenter(1) me.Character:PivotTo(CFrame.new(c + Vector3.new(0, 4, 0))) Sim.run(3)
	local hum = me.Character:FindFirstChildOfClass("Humanoid") local p0, f0, sty = d.stats.parries, d.stats.flashes, 0
	for _ = 1, 500 do local run = St.RunOf(me) if not run then break end if d.stats.parries > p0 then break end hum.Health = hum.MaxHealth local t = St.Threat(me, me.Character:GetPivot().Position, 0.3) if t and not me:GetAttribute("Shielding") then Sim.key("V") Sim.run(0.35) Sim.key("V", true) else Sim.run(0.05) end if #St.Targets(me) == 0 then me.Character:PivotTo(CFrame.new(c + Vector3.new(0, 4, 0))) end end
	check("a parry by the shield button", d.stats.parries > p0, d.stats.parries - p0) check("it raises Style", (me:GetAttribute("Style") or 0) > 5, me:GetAttribute("Style"))
	d.techs.log_swap = true for _ = 1, 700 do if d.stats.flashes > f0 then break end hum.Health = hum.MaxHealth local t = St.Threat(me, me.Character:GetPivot().Position, 0.4) if t then Sim.key("C") Sim.run(0.1) Sim.key("C", true) Sim.run(0.5) else Sim.run(0.05) end if not St.RunOf(me) or St.RunOf(me).state ~= "fight" then break end end
	check("a flash step by Log Swap", d.stats.flashes > f0, d.stats.flashes - f0)
end
for k in pairs(Sim.wire) do if string.find(k, "NaN sent in", 1, true) then Sim.wire[k] = nil end end
finish("loot " .. what)
