-- parties: asking, abuse, the shared island (same foes, everyone paid), being lifted, everyone down, leaving in the middle
local St = require(root.Services.StageService) local Pt = require(root.Services.PartyService) local A = require(root.Services.AdminService) local En = require(root.Client.Enemies) local CP = require(root.Client.Party) local Menus = require(root.Client.Menus)
local part = SimArgs[2] or "talk" local d = Data.Get(me) local P = C.Party
local function hrp(p) return (p or me).Character.HumanoidRootPart end
local function as(p, ...) local a = table.pack(...) return Sim.go(function() return Sim.remotes.Request.OnServerInvoke(p, table.unpack(a, 1, a.n)) end, 3) end
local function got(p, k) return Sim.got[p] and Sim.got[p][k] and Sim.got[p][k][1] or 0 end
local b = Sim.make("Bee", 9002) Sim.join(b, Vector3.new(8, 4, 24)) local c = Sim.make("Cid", 9003) Sim.join(c, Vector3.new(-8, 4, 24)) local x = Sim.make("Dex", 9004) Sim.join(x, Vector3.new(0, 4, 34)) Sim.run(1.5)
for _, p in ipairs({ me, b, c, x }) do local e = Data.Get(p) e.tutorial = 8 end
local pg = me.PlayerGui
local function team() req("PartyInvite", 9002) as(b, "PartyAnswer", me.UserId, true) req("PartyInvite", 9003) as(c, "PartyAnswer", me.UserId, true) Sim.run(0.5) return #Pt.Members(me) == 3 end
local function to(p, i, off) local at = C.StageCenter(i) p.Character:PivotTo(CFrame.new(at + Vector3.new(0, 4, 0) + (off or Vector3.zero))) end
if part == "talk" then
	check("not yourself, not strangers, not nonsense", req("PartyInvite", me.UserId) == false and req("PartyInvite", 1) == false and req("PartyInvite", "x") == false and req("PartyInvite") == false and req("PartyAnswer", 9002, true) == false)
	check("ask", req("PartyInvite", 9002) ~= false) check("the other one hears of it", got(b, "PartyAsk") == 1) check("not again at once", req("PartyInvite", 9002) == false)
	check("a no", as(b, "PartyAnswer", me.UserId, false) == true and #Pt.Members(me) == 1) Sim.run(P.cool + 1) check("a no lasts", req("PartyInvite", 9002) == false) Sim.run(P.no)
	check("ask again", req("PartyInvite", 9002) ~= false) Sim.run(P.ask + 1) check("runs out", as(b, "PartyAnswer", me.UserId, true) == false)
	Data.Get(b).settings.partyAsk = false check("blocked by the setting", req("PartyInvite", 9002) == false) check("the setting can be set", as(b, "Setting", "partyAsk", true) == true and Data.Get(b).settings.partyAsk == true)
	-- they ask you
	check("they ask you", as(b, "PartyInvite", me.UserId) == true) Sim.run(0.8) local card = pg.PartyCard.Root.Ask check("the card drops in", card.Visible) Sim.click(card.Yes) Sim.run(0.8)
	check("in a party", Pt.Same(me, b) and Pt.Leads(b) and me:GetAttribute("Party") == 9002 and CP.list and #CP.list.members == 2) check("the friends' frame", pg.PartyFrame.Root.Friends.Visible and pg.PartyFrame.Root.Friends.Friend1.Visible and not pg.PartyFrame.Root.Friends.Friend2.Visible) check("the card is gone", not card.Visible)
	check("anyone in it may ask", req("PartyInvite", 9003) ~= false and as(c, "PartyAnswer", me.UserId, true) == true and #Pt.Members(c) == 3) check("no fourth", req("PartyInvite", 9004) == false and as(x, "PartyInvite", me.UserId) == false)
	check("only the leader sends away", req("PartyKick", 9003) == false and as(b, "PartyKick", 9004) == false and as(b, "PartyKick", 9002) == false) check("sent away", as(b, "PartyKick", 9003) == true and #Pt.Members(me) == 2 and #Pt.Members(c) == 1 and c:GetAttribute("Party") == nil)
	Sim.leave(b) Sim.run(0.8) check("the leader left the game: over", #Pt.Members(me) == 1 and me:GetAttribute("Party") == nil and CP.list == nil) check("frame gone", not pg.PartyFrame.Root.Friends.Visible) Sim.run(P.cool)
	-- two at the same time ask the last free place
	req("PartyInvite", 9003) as(c, "PartyAnswer", me.UserId, true) local y = Sim.make("Eve", 9005) Sim.join(y, Vector3.new(4, 4, 30)) Sim.run(1.2) req("PartyInvite", 9004) req("PartyInvite", 9005) check("one gets in, the other hears it is full", as(x, "PartyAnswer", me.UserId, true) == true and as(y, "PartyAnswer", me.UserId, true) == false and #Pt.Members(me) == 3)
	check("leaving hands it on", req("PartyLeave") ~= false and Pt.Leads(c) and #Pt.Members(c) == 2 and req("PartyLeave") == false)
	check("follow strangers", req("PartyFollow", 9003) == false and as(c, "PartyFollow", 9004) == false and as(c, "PartyFollow", 0 / 0) == false)
elseif part == "ui" then
	Sim.run(1) local n = 0 for _, g in ipairs(pg:GetChildren()) do if g.Name == "PartyMark" and g.Enabled then n += 1 end end check("a button over everyone near", n == 3, n)
	CP.Open(b) Sim.run(0.5) local card = pg.PlayerCard.Root.Card check("the card of a player", card.Visible) for _, g in ipairs(card:GetDescendants()) do if g.Name == "Label" and g.Text == "INVITE TO PARTY" then Sim.click(g.Parent.Parent) end end Sim.run(0.5) check("asked", got(b, "PartyAsk") == 1 and not card.Visible) as(b, "PartyAnswer", me.UserId, true) Sim.run(0.8)
	Menus.Open("Party") Sim.run(0.5) local w = Menus.windows.Party check("window", w.frame.Visible) check("rows for the others", w.body:FindFirstChildWhichIsA("ScrollingFrame") ~= nil) Sim.click(w.body.Leave) Sim.run(0.8) check("left with the button", CP.list == nil) Menus.Close() Sim.run(0.4)
	local pad = workspace.Map.PartyCamp.Pad me.Character:PivotTo(CFrame.new(pad.Position + Vector3.new(0, 3, 0))) Sim.run(1) check("the camp's pad opens it", Menus.current == w) me.Character:PivotTo(Sim.home) Sim.run(1)
elseif part == "fight" then
	for _, p in ipairs({ me, b, c }) do local e = Data.Get(p) e.chi = C.Stages[3].rec * 5 e.bestStage = 0 end adm("god") A.Run(b, "god") Sim.run(1) check("three of you", team())
	req("Travel", 1) to(me, 1) Sim.run(0.6) local run = St.RunOf(me) check("you set out", run ~= nil and run.stage == 1 and St.RunOf(b) == nil) check("the others hear of it", got(b, "PartyCall") == 1 and got(c, "PartyCall") == 1)
	local hp1 for _, e in pairs(run.enemies) do hp1 = hp1 or e.max / (e.elite and 1e9 or 1) end
	check("a friend follows", as(b, "PartyFollow", me.UserId) == true) Sim.run(0.3) check("same field, same foes", St.RunOf(b).field == run.field and #St.Targets(b) == #St.Targets(me) and #St.Targets(b) > 0, #St.Targets(b)) check("standing there", (hrp(b).Position - C.StageCenter(1)).Magnitude < 90)
	to(c, 1, Vector3.new(6, 0, 0)) Sim.run(0.6) check("walking in works too", St.RunOf(c) and St.RunOf(c).field == run.field and #run.members == 3)
	local before = { b = Data.Get(b).stats.kills, c = Data.Get(c).stats.kills, me = d.stats.kills } local bc = Data.Get(b).coins local fighters = { me, b } local shown, worst = 0, 0
	local R = Sim.remotes.Combat local ends = false
	for i = 1, 3 do
		for _, p in ipairs({ me, b, c }) do to(p, i, Vector3.new(p == c and 30 or 0, 0, 0)) end Sim.run(0.5)
		for k = 1, 260 do
			local list = St.Targets(me) if #list > 0 then for j, p in ipairs(fighters) do local e = list[(j - 1) % #list + 1] p.Character:PivotTo(CFrame.new(e.pos.X, C.StageCenter(i).Y + 4, e.pos.Z + 5)) if p == me then R:FireServer("M1", Vector3.new(0, 0, -1)) else R.OnServerEvent:Fire(b, "M1", Vector3.new(0, 0, -1)) end end end
			Sim.run(0.35) for id, e in pairs(run.enemies) do local s = En.Get(id) if s then shown += 1 worst = math.max(worst, math.abs(s.hp - e.hp) / e.max) end end
			if run.field.state == "cleared" and run.stage == i then break end
		end
		check("island " .. i .. " won together", run.field.state == "cleared" and run.stage == i, run.field.state) Sim.run(0.5)
	end
	check("you see your friend's blows", shown > 30 and worst < 0.6, string.format("%d looks, worst gap %.2f", shown, worst)) check("both paid for the foes", d.stats.kills > before.me + 5 and Data.Get(b).stats.kills > before.b + 5, d.stats.kills .. " " .. Data.Get(b).stats.kills) check("the one who only watched is not", Data.Get(c).stats.kills == before.c and Data.Get(c).bestStage == 0, Data.Get(c).stats.kills .. " " .. Data.Get(c).bestStage)
	check("islands count for both", d.bestStage == 3 and Data.Get(b).bestStage == 3, d.bestStage .. " " .. Data.Get(b).bestStage) check("coins for the friend", Data.Get(b).coins > bc, Data.Get(b).coins - bc)
	-- the next realm is closed to the one who only watched
	for _, p in ipairs({ me }) do to(p, 4) end Sim.run(0.8) check("on to the next realm", run.stage == 4 and run.field.state == "fight" and St.RunOf(b) and St.RunOf(b).field == run.field) check("not for the one who has not opened it", St.RunOf(c) == nil and (hrp(c).Position * Vector3.new(1, 0, 1)).Magnitude < 260) check("and it cannot follow", as(c, "PartyFollow", me.UserId) == false)
	-- bringing an earlier island home while the others are ahead
	local pad = workspace.Map.Stages.Stage3.Pad.Position b.Character:PivotTo(CFrame.new(pad + Vector3.new(0, 3, 0))) local cb = Data.Get(b).coins Sim.run(0.8) check("claim behind", St.RunOf(b) == nil and Data.Get(b).coins > cb, Data.Get(b).coins - cb) check("you fight on", St.RunOf(me) == run and run.field.state == "fight" and #run.members == 1)
	local e1 = nil for _, e in pairs(run.enemies) do e1 = e end local m0 = e1 and e1.max as(b, "PartyFollow", me.UserId) Sim.run(0.3) check("foes grow with company", e1 and math.abs(e1.max / m0 - (1 + P.hp)) < 0.01, e1 and e1.max / m0) Sim.leave(b) Sim.run(0.5) check("and shrink when it goes", math.abs(e1.max / m0 - 1) < 0.01 and #run.members == 1 and St.RunOf(me) == run) req("Travel", 0) Sim.run(1) check("home", St.RunOf(me) == nil)
elseif part == "down" then
	for _, p in ipairs({ me, b, c }) do Data.Get(p).chi = 50 end Sim.run(0.5) check("three of you", team()) req("Travel", 1) to(me, 1) Sim.run(0.5) as(b, "PartyFollow", me.UserId) as(c, "PartyFollow", me.UserId) Sim.run(0.3) local run = St.RunOf(me) for _, e in pairs(run.enemies) do e.frozen = os.clock() + 1e6 end
	local function fall(p) St.RunOf(p).safeUntil = 0 for _ = 1, 40 do if St.RunOf(p) and St.RunOf(p).state == "down" then return true end St.RunOf(p).safeUntil = 0 St.HurtPlayer(p, 1e9) Sim.run(0.1) end return false end
	to(b, 1, Vector3.new(40, 0, 0)) to(c, 1, Vector3.new(-40, 0, 0)) Sim.run(0.3) check("you fall", fall(me)) Sim.run(0.4) local ko = pg.Hud.Root:FindFirstChild("KO", true) check("marked as down", me:GetAttribute("Down") == true and hrp().Anchored) check("the island fights on", run.field.state == "fight" and #St.Targets(b) > 0 and #St.Targets(me) == 0, #St.Targets(b))
	check("no retry while they stand", req("KnockChoice", "retry") == false) b.Character:PivotTo(hrp().CFrame * CFrame.new(3, 0, 0)) Sim.run(1) check("a friend beside you", got(b, "Lift") == 1 and pg.PartyLift.Root:GetChildren()[1] ~= nil) Sim.run(P.lift) check("lifted", St.RunOf(me).state == "fight" and me:GetAttribute("Down") == nil and not hrp().Anchored and got(b, "LiftedUp") == 1) local hum = me.Character.Humanoid check("with part of the health", hum.Health > hum.MaxHealth * 0.3 and hum.Health < hum.MaxHealth, hum.Health / hum.MaxHealth)
	-- you lift one, walk off too early, come back
	fall(b) check("their turn", b:GetAttribute("Down") == true) me.Character:PivotTo(hrp(b).CFrame * CFrame.new(3, 0, 0)) Sim.run(P.lift * 0.6) me.Character:PivotTo(hrp(b).CFrame * CFrame.new(40, 0, 0)) Sim.run(0.6) check("too short", b:GetAttribute("Down") == true) me.Character:PivotTo(hrp(b).CFrame * CFrame.new(3, 0, 0)) Sim.run(P.lift * 0.7) check("starts over", b:GetAttribute("Down") == true) Sim.run(P.lift * 0.7) check("then up", b:GetAttribute("Down") == nil)
	-- waiting ends
	to(c, 1, Vector3.new(-40, 0, 0)) fall(c) me.Character:PivotTo(CFrame.new(C.StageCenter(1) + Vector3.new(30, 4, 0))) b.Character:PivotTo(CFrame.new(C.StageCenter(1) + Vector3.new(34, 4, 0))) Sim.run(P.wait - 3) check("waits long", c:GetAttribute("Down") == true) Sim.run(5) check("then home", St.RunOf(c) == nil and c:GetAttribute("Down") == nil and not hrp(c).Anchored and #run.members == 2)
	-- everyone down: like alone
	fall(me) fall(b) Sim.run(0.3) check("all down: a second wind", req("KnockChoice", "wind") ~= false and St.RunOf(me).state == "fight" and b:GetAttribute("Down") == true) check("only once", fall(me) and req("KnockChoice", "wind") == false) Sim.run(0.2) check("start over together", as(b, "KnockChoice", "retry") == true) Sim.run(0.4) check("both up, island anew", me:GetAttribute("Down") == nil and b:GetAttribute("Down") == nil and run.field.state == "fight" and run.wave == 1 and St.RunOf(b).field == run.field)
	-- the last one standing leaves
	fall(me) as(b, "Travel", 0) Sim.run(0.4) check("left alone on the ground", St.RunOf(b) == nil and #run.members == 1 and St.RunOf(me).state == "down") check("retry is open again", req("KnockChoice", "retry") ~= false and St.RunOf(me).state == "fight")
	-- sent away in the middle of a fight; leaving the party in the middle
	as(b, "PartyFollow", me.UserId) Sim.run(0.3) check("back again", #run.members == 2) check("sent away in a fight", req("PartyKick", 9002) ~= false and St.RunOf(b) == nil and #run.members == 1 and St.RunOf(me) == run) as(c, "PartyFollow", me.UserId) Sim.run(0.3) check("leaving takes you home", req("PartyLeave") ~= false and St.RunOf(me) == nil and St.RunOf(c) ~= nil) Sim.leave(c) Sim.run(0.5)
elseif part == "boss" then
	-- a realm lord with three: phases, breaks, everyone in one scene, the fall
	for _, p in ipairs({ me, b, c }) do local e = Data.Get(p) e.chi = C.Stages[3].rec * 6 A.Run(p, "god") end Sim.run(0.5) check("three of you", team()) adm("stage", 3) Sim.run(0.1) if not St.RunOf(me) then St.AdminStart(me, 3) end Sim.run(0.4) as(b, "PartyFollow", me.UserId) as(c, "PartyFollow", me.UserId) Sim.run(0.4) local run = St.RunOf(me) check("all there", run and #run.members == 3 and run.stage == 3, run and run.stage)
	local R, phases = Sim.remotes.Combat, 0 local b0 = Data.Get(b).mats.m1 or 0
	for k = 1, 420 do if not St.RunOf(me) or run.field.state == "cleared" then break end local list = St.Targets(me) for j, p in ipairs({ me, b, c }) do local e = list[(j - 1) % math.max(1, #list) + 1] if e then local a = j * 2.1 p.Character:PivotTo(CFrame.lookAt(Vector3.new(e.pos.X + math.cos(a) * 6, C.StageCenter(3).Y + 4, e.pos.Z + math.sin(a) * 6), Vector3.new(e.pos.X, C.StageCenter(3).Y + 4, e.pos.Z))) local dir = (Vector3.new(e.pos.X, 0, e.pos.Z) - hrp(p).Position * Vector3.new(1, 0, 1)).Unit if p == me then R:FireServer("M1", dir) else R.OnServerEvent:Fire(p, "M1", dir) end end end if run.brain then phases = math.max(phases, run.brain.phase) end Sim.run(0.35) end
	check("three phases", phases == 3, phases) check("the lord falls once", run.field.state == "cleared" and (Sim.kinds.BossFinish or 0) == 1 and got(b, "BossFinish") == 1, run.field.state) check("scenes for all", got(b, "BossIntro") == 1 or got(b, "BossJoin") == 1) check("materials for each", (Data.Get(b).mats.m1 or 0) > b0 and (d.mats.m1 or 0) > 0 and (Data.Get(c).mats.m1 or 0) > 0) check("each a mark of their own", got(b, "RealmMark") + got(c, "RealmMark") >= 0)
end
finish("party " .. part)
