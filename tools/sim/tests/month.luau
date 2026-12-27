-- the quest of the month, chests, the traveller, titles in ranks
local Rew, Month, Forge, Potions = require(root.Services.RewardService), require(root.Shared.Month), require(root.Shared.Forge), require(root.Shared.Potions)
local Menus = require(root.Client.Menus)
local d = Data.Get(me) d.bestStage, d.level = 12, 200 Sim.run(0.5)
local fx = {} Sim.remotes.Fx.OnClientEvent:Connect(function(k, ...) fx[k] = table.pack(...) end)
local function pots() local n = 0 for _, v in pairs(d.flasks) do n += v end return n end
Rew.AddProgress(me, "kills", 1)
local n = Month.Now(Sim.os.time()) check("this month", d.month.n == n and d.month.p.kills == 1, d.month.n)
local tasks = Month.Tasks(n) check("seven tasks, all different", #tasks == 7 and (function() local s = {} for _, t in ipairs(tasks) do if s[t.id] then return false end s[t.id] = true end return true end)())
local all = {} for m = n, n + 11 do for _, t in ipairs(Month.Tasks(m)) do all[t.id] = true end local def, i = Month.Of(m) check("month " .. i, Forge.ItemById[def.id] ~= nil and C.TitleById[def.id].name == def.title) end
local def = Month.Of(n)
check("not before the work", req("ClaimQuest", "monthly", tasks[1].id) == false and req("ClaimQuest", "monthly", "open") == false and req("ClaimQuest", "monthly", 5) == false and req("ClaimQuest", "monthly") == false)
Menus.Open("Quests") Sim.run(0.4) for i = 1, 3 do Menus.current.pick(i) Sim.run(0.3) end
for i = 1, 5 do local t = tasks[i] Rew.AddProgress(me, t.id, t.goal * (t.unit or 1)) end Sim.run(1.2)
local p, f = d.pearls, pots() check("a task pays", req("ClaimQuest", "monthly", tasks[1].id) ~= false and d.pearls == p + Month.Task.pearls and pots() == f + 1, d.pearls - p) check("  once", req("ClaimQuest", "monthly", tasks[1].id) == false and d.pearls == p + Month.Task.pearls) check("  not the sixth", req("ClaimQuest", "monthly", tasks[6].id) == false)
local s = d.seals check("five of seven: the treasure", req("ClaimQuest", "monthly", "open") ~= false and d.gear.own[def.id] == 0 and d.gear.q[def.id] == Month.Grade and d.seals == s + Month.Prize.seals and d.honors[def.id] == true) Sim.run(0.6)
check("  shown", fx.MonthPrize ~= nil and fx.MonthPrize[1] == def.index) check("  once", req("ClaimQuest", "monthly", "open") == false) check("  can be worn", d.gear[def.slot] == def.id or req("ForgeWear", def.id) ~= false and d.gear[def.slot] == def.id)
local lines = Forge.Lines(Forge.Def(d, def.id), Forge.RealmOf(Forge.Def(d, def.id), d), 0, Forge.Quality(d, def.id)) d.bestStage = 30 local later = Forge.Lines(Forge.Def(d, def.id), Forge.RealmOf(Forge.Def(d, def.id), d), 0, Forge.Quality(d, def.id)) check("  grows with you", later[1][2] > lines[1][2], string.format("%.1f -> %.1f", lines[1][2], later[1][2])) d.bestStage = 12
check("  its title", F.hasTitle(d, C.TitleById[def.id]) and req("EquipTitle", def.id) ~= false and d.title == def.id) check("  no other", req("EquipTitle", "beta") == false and req("EquipTitle", Month.Of(n + 1).id) == false)
check("cannot be made or melted", req("ForgeCraft", def.id) == false and req("ForgeBreak", def.id) == false)
Sim.run(3) for _ = 1, 4 do Sim.click(10, 10) Sim.run(0.8) end
-- next month: from the beginning, the treasure stays
Sim.skip(32 * 86400) Rew.AddProgress(me, "kills", 1) check("a new month", d.month.n > n and d.month.p.kills == 1 and not d.month.open and next(d.month.got) == nil and d.gear.own[def.id] == 0) Sim.run(1.2) Menus.Close() Menus.Open("Quests") Sim.run(0.4) Menus.current.pick(3) Sim.run(0.3)
-- chests
do -- the day: another five every day, a chest after each
	local today = math.floor(Sim.os.time() / 86400) local list, claimed = C.Today(today), d.quests.dailyClaimed local ids = {} for i = 0, 6 do for _, q in ipairs(C.Today(today + i)) do ids[q.id] = (ids[q.id] or 0) + 1 end end local kinds = 0 for _ in ids do kinds += 1 end
	check("five a day, in a week all " .. #C.Quests.daily, #list == 5 and kinds == #C.Quests.daily and ids.kills == 7 and ids.stages == 3, kinds) check("  tomorrow others", C.Today(today + 1)[3] ~= list[3])
	for _, q in ipairs(C.Quests.daily) do Rew.AddProgress(me, q.id, q.goal * (q.unit or 1)) end check("the bar is empty: no chest", req("ClaimQuest", "daily", "all") == false)
	for _, q in ipairs(C.Quests.daily) do if not table.find(list, q) then check("  not today's: " .. q.id, req("ClaimQuest", "daily", q.id) == false) Sim.run(0.2) end end
	local function opens(n) local p = 0 for i = 1, n do req("ClaimQuest", "daily", list[i].id) Sim.run(0.3) end p = d.pearls local ok = req("ClaimQuest", "daily", "all") return ok ~= false and d.pearls - p end
	local A = C.Activity check("two quests: two chests in one tap", opens(2) == A[1].pearls + A[2].pearls) check("  once", req("ClaimQuest", "daily", "all") == false) Sim.run(0.3) local s1, f1 = d.seals, pots() check("the other three", opens(5) == A[3].pearls + A[4].pearls + A[5].pearls and d.seals == s1 + 1 and pots() == f1 + 1) check("  once", req("ClaimQuest", "daily", "all") == false)
end
for _, kind in ipairs({ "weekly" }) do
	check(kind .. " chest is shut", req("ClaimQuest", kind, "all") == false)
	for _, q in ipairs(C.Quests[kind]) do Rew.AddProgress(me, q.id, q.goal * (q.unit or 1)) end for _, q in ipairs(C.Quests[kind]) do req("ClaimQuest", kind, q.id) Sim.run(0.3) end Sim.run(0.5)
	local p1, s1, f1 = d.pearls, d.seals, pots() check("  opens after the last", req("ClaimQuest", kind, "all") ~= false and d.pearls == p1 + C.QuestChest[kind].pearls and d.seals == s1 + C.QuestChest[kind].seals and pots() == f1 + C.QuestChest[kind].flasks, (d.pearls - p1) .. " " .. (d.seals - s1) .. " " .. (pots() - f1)) check("  once", req("ClaimQuest", kind, "all") == false)
end
-- the traveller: potions and ores always, pearls only so often a day
d.road.n = 0 local p2, f2 = d.pearls, pots() for _ = 1, C.Road.every * (C.Road.perDay + 2) do Rew.Road(me) end Sim.run(0.3) check("the traveller", pots() == f2 + C.Road.perDay + 2 and d.pearls == p2 + C.Road.perDay * C.Road.pearls and fx.RoadChest ~= nil, (d.pearls - p2) .. " " .. (pots() - f2) .. " " .. d.road.n)
-- every daily gift
for i, g in ipairs(C.Daily) do check("day " .. i, type(Rew.Grant(me, g)) == "string") end
-- titles
for _, t in ipairs(C.Titles) do if not t.rank then check("rank of " .. t.id, false) end end
local best = F.bestTitle(d) check("automatic shows what was achieved", best and not best.honor, best and best.id)
check("an admin gives Beta Tester", adm("honor", "beta") ~= false and d.honors.beta == true and d.title == "beta") Sim.run(2.5) check("  over the head", me:GetAttribute("Title") == "beta") Menus.Open("Titles") Sim.run(0.5) Menus.Close()
check("  not what is earned", adm("honor", "void") == false and adm("honor", "mo1") == false and adm("honor", {}) == false) check("  taken back", adm("honor", "beta") ~= false and d.honors.beta == nil and d.title == "auto") dbg("demote") check("  nobody else can", adm("honor", "beta") == false and d.honors.beta == nil)
finish("month")
