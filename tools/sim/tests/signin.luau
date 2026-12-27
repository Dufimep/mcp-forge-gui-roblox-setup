-- signing in: the week in a row, the festival, the newcomer's days, and the page of the free Pearls: signin
local Live, U, Menus = require(root.Shared.Live), require(root.Shared.Updates), require(root.Client.Menus)
local d = Data.Get(me) d.tutorial, d.guide.paid = 8, 8 local now = Sim.os.time local DAY = 86400
local function left(key) for _, x in ipairs(Live.Free(d, now())) do if x.key == key then return x.left end end end
local fest, to = U.Festivals[1], nil
-- the simulator's clock stands somewhere in the year: the festival is moved to today
local function date(t) local x = os.date("!*t", t) return string.format("%04d-%02d-%02d", x.year, x.month, x.day) end
fest.from, fest.to = date(now()), date(now() + 13 * DAY)
local f, ends = Live.Festival(now()) check("the festival is on", f == fest and ends > now() + 13 * DAY) local sp, ss = 0, 0 for _, g in ipairs(fest.gifts) do sp += g.pearls or 0 ss += g.seals or 0 end check("  seven gifts: 800 Pearls, 10 Seals", #fest.gifts == 7 and sp == 800 and ss == 10, sp .. " " .. ss)
check("the day before and after: none", Live.Festival(now() - DAY) == nil and Live.Festival(ends) == nil and Live.Festival(ends - 1) == fest)
check("no guardian before the seven days", req("ChooseGuardian", "reaper") == false and req("ChooseGuardian", "eclipse") == false and req("ChooseGuardian") == false and req("ChooseGuardian", {}) == false and not d.relicGuardians.reaper, next(d.relicGuardians))
local days, got = 0, 0
for i = 1, 13 do
	if i ~= 3 and i ~= 6 then -- two days away
		local p, want = d.pearls, left("sign") local ok = req("ClaimDaily") days += 1 check("day " .. i .. ": paid what the page says", ok ~= false and d.pearls - p == want and want > 0, want) got += d.pearls - p
		check("  once", req("ClaimDaily") == false and left("sign") == 0) check("  festival " .. d.fest.n .. ", newcomer " .. d.newcomer.n, d.fest.n == math.min(7, days) and d.newcomer.n == math.min(7, days))
		if i == 5 then check("  two days away: the row began again, the others went on", d.daily.streak == 2 and d.fest.n == 4, d.daily.streak) end
	end
	Sim.skip(DAY) Sim.run(0.3)
end
check("the whole festival", d.fest.n == 7 and d.seals >= 10, d.seals) check("  after its end only the week is left", (function() Sim.skip(3 * DAY) local p = d.pearls return Live.Festival(now()) == nil and req("ClaimDaily") ~= false and d.pearls - p == C.Daily[1].pearls and d.fest.n == 7 end)())
-- the guardian
Menus.Open("Daily") Sim.run(1.3) Menus.current.pick(3) Sim.run(0.4) local pick = Menus.current.frame:FindFirstChild("fan", true):FindFirstChild("Choose", true) Sim.click(pick) Sim.run(0.3) check("the first tap only asks", d.newcomer.got == "") Sim.click(pick) Sim.run(0.6) check("the second one gives", d.newcomer.got == "fan" and d.relicGuardians.fan == true and d.guardian == "fan", d.newcomer.got) check("  only one", req("ChooseGuardian", "prism") == false and not d.relicGuardians.prism) Sim.run(6)
Menus.Open("Daily") Sim.run(1.2) check("  its page is gone, and the festival's", Menus.current.tab == 1 and not Menus.current.frame:FindFirstChild("New player", true).Visible and not Menus.current.frame:FindFirstChild("Festival", true).Visible) Menus.Close() Sim.run(0.3)
-- what the page of the free Pearls says is what is paid
local Rew = require(root.Services.RewardService) Sim.skip(DAY) local today = math.floor(now() / DAY) for _, q in ipairs(C.Quests.daily) do Rew.AddProgress(me, q.id, q.goal * (q.unit or 1)) end for _, q in ipairs(C.Quests.weekly) do Rew.AddProgress(me, q.id, q.goal * (q.unit or 1)) end
local p, want = d.pearls, left("daily") for _, q in ipairs(C.Today(today)) do req("ClaimQuest", "daily", q.id) Sim.run(0.25) end req("ClaimQuest", "daily", "all") check("daily quests", d.pearls - p == want and want >= 160 and left("daily") == 0, want) Sim.run(0.3)
p, want = d.pearls - 50 * (d.rank // 5), left("weekly") for _, q in ipairs(C.Quests.weekly) do req("ClaimQuest", "weekly", q.id) Sim.run(0.25) end req("ClaimQuest", "weekly", "all") p += 50 * (d.rank // 5) check("weekly quests", d.pearls - p == want and want == 390 and left("weekly") == 0, want .. " " .. d.pearls - p .. " " .. left("weekly"))
p, want = d.pearls, left("road") for _ = 1, C.Road.every * C.Road.perDay do Rew.Road(me) end check("the traveller", d.pearls - p == want and left("road") == 0, want)
check("islands", left("islands") == 45 * C.Gate.island + 15 * C.Gate.lord, left("islands")) d.bestStage = 44 check("  the last lord", left("islands") == C.Gate.island + C.Gate.lord) d.bestStage = 1 check("season", left("season") == 1250 and left("goals") == 2800, left("season") .. " " .. left("goals")) check("rest", left("rest") == 96)
require(root.Services.SyncService).MarkDirty(me) Sim.run(1.2) local pill for _, x in ipairs(me.PlayerGui.Hud:GetDescendants()) do if x:IsA("Frame") and x.Position == UDim2.fromOffset(16, 124) then pill = x:FindFirstChildWhichIsA("TextButton", true) end end Sim.click(pill) Sim.run(0.6) check("the Pearls on the screen open the page", Menus.current and Menus.current.name == "FreePearls")
local w = Menus.current check("today's sum on top", string.find(w.body:FindFirstChildWhichIsA("TextLabel").Text, tostring(left("rest") + left("sign")), 1, true) ~= nil, w.body:FindFirstChildWhichIsA("TextLabel").Text)
for key, to in { weekly = "Quests", season = "Season", islands = "Realms", goals = "Guide", month = "Quests" } do Menus.Open("FreePearls", nil) Sim.run(0.4) if not Menus.current then Menus.Open("FreePearls") Sim.run(0.4) end Sim.click(Menus.current.frame:FindFirstChild(key, true):FindFirstChildWhichIsA("TextButton", true)) Sim.run(0.4) check("GO: " .. key, Menus.current and Menus.current.name == to, Menus.current and Menus.current.name) end Menus.Close() Sim.run(0.3)
-- an old save, without any of this
finish("signin")
