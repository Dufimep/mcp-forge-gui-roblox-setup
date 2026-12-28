-- one against one: an Echo won and lost, two players, asking / refusing / running away, spectators, abuse, rewards
local Duel = require(root.Services.DuelService) local Ult = require(root.Services.UltService) local Menus = require(root.Client.Menus) local CD = require(root.Client.Duel) local En = require(root.Client.Enemies)
local part = SimArgs[2] or "bot" local d = Data.Get(me) local D = C.Duel
local function hrp(p) return (p or me).Character.HumanoidRootPart end
local function rowOf(kind) return Sim.kinds[kind] or 0 end
local ends, starts = nil, 0 Sim.remotes.Fx.OnClientEvent:Connect(function(k, ...) if k == "DuelEnd" then ends = table.pack(...) elseif k == "DuelStart" then starts += 1 end end)
local function untilState(st, max) local t = 0 while t < max do local m = Duel.Match(me) if (m and m.state or "none") == st then return true end Sim.run(0.1) t += 0.1 end return false end
local function fightOn(seconds, near) -- stands by the foe and uses everything
	local t = 0 while t < seconds do local m = Duel.Match(me) if not m or m.state ~= "fight" then return end
		local foe = m.sides[me == m.sides[1].player and 2 or 1] if near then hrp().CFrame = CFrame.lookAt(foe.pos + Vector3.new(0, 3, near), foe.pos + Vector3.new(0, 3, 0)) end
		Sim.key("E") Sim.key("E", true) Sim.key("Q") Sim.key("Q", true) require(root.Client.Combat).Use("M1") Sim.run(0.25) t += 0.25 end end
if part == "bot" then
	d.techs.spiral_core = true d.chi = 5e4 d.coins = 100 Ult.Set(me, 77) Sim.run(0.5) req("EquipTech", "E", "spiral_core") Sim.run(0.2)
	check("a locked Echo stays locked", req("DuelEcho", 5) == false) check("no such Echo", req("DuelEcho", 99) == false and req("DuelEcho", 0) == false and req("DuelEcho", 1.5) == false)
	Menus.Open("Duel") Sim.run(0.4) check("window", Menus.windows.Duel.frame.Visible) Menus.current.pick(2) Sim.run(0.3) Menus.Close() Sim.run(0.3)
	check("start Echo 1", req("DuelEcho", 1) ~= false) Sim.run(0.5) local m = Duel.Match(me) check("in the arena", m ~= nil and (hrp().Position - D.arenas[m.arena]).Magnitude < 40, m and m.arena) check("held during the countdown", hrp().Anchored) check("spirit lent", Ult.Get(me) == D.startSpirit, Ult.Get(me)) check("attribute", me:GetAttribute("InDuel") == m.arena and workspace:GetAttribute("Duel" .. m.arena) ~= nil, workspace:GetAttribute("Duel" .. m.arena))
	check("no travel in a duel", req("Travel", 1) == false and req("JoinTitan") == false and req("Rebirth") == false)
	check("nothing hurts in the countdown", Duel.Target(me) == nil) check("your HUD", CD.match ~= nil and En.foe ~= nil and me.PlayerGui.Duel.Root.Fight.Visible)
	check("round starts", untilState("fight", 8)) check("released", not hrp().Anchored) local bot = m.sides[2]
	local hp0 = bot.hp fightOn(6, 5) check("hits land and are fair", bot.hp < hp0 and hp0 - bot.hp <= D.burst * 5.2, hp0 - bot.hp) check("client sees the same health", CD.match == nil or math.abs(CD.match.hp[2] - bot.hp) < 1, CD.match and CD.match.hp[2])
	for _ = 1, 30 do if ends then break end local mm = Duel.Match(me) if not mm then break end if mm.state == "fight" then fightOn(8, 5) else Sim.run(1) end end Sim.run(1)
	check("the duel ends", ends ~= nil) if ends then check("won against the first Echo", ends[1] == 1, tostring(ends[1]) .. " " .. tostring(ends[2])) end
	check("ladder, record, points", d.duel.echo == 1 and d.duel.wins == 1 and d.duel.points == D.win and d.duel.streak == 1, d.duel.echo .. " " .. d.duel.wins .. " " .. d.duel.points) check("paid once", d.duel.paid == 1 and d.relics >= D.echoes[1].relics, d.relics) check("result panel", me.PlayerGui.Duel.Root.Result.Visible)
	ends = nil check("next Echo", req("DuelAgain") ~= false) Sim.run(1) local m2 = Duel.Match(me) check("the second one now", m2 and m2.sides[2].level.index == 2, m2 and m2.sides[2].name)
	-- stand still and lose
	untilState("fight", 8) local hpMin = D.hp local acts = rowOf("EchoStrike") for _ = 1, 130 do local mm = Duel.Match(me) if ends or not mm then break end hpMin = math.min(hpMin, mm.sides[1].hp) Sim.run(1.5) end check("a still target gets hit", hpMin < D.hp * 0.6, hpMin) check("it strikes", rowOf("EchoStrike") > acts + 3, rowOf("EchoStrike") - acts) check("lost", ends ~= nil and ends[1] == 2, ends and ends[2])
	check("a loss costs no points against an Echo", d.duel.points == D.win and d.duel.losses == 1 and d.duel.streak == 0 and d.duel.echo == 1) local coins = d.coins
	Sim.run(D.result + 1) check("back home by itself", Duel.Match(me) == nil and hrp().Position.Magnitude < 120, hrp().Position.Magnitude) check("spirit given back", Ult.Get(me) >= 77 and Ult.Get(me) < 90, Ult.Get(me)) check("nothing left over", me:GetAttribute("InDuel") == nil and not hrp().Anchored and CD.match == nil and En.foe == nil and not me.PlayerGui.Duel.Root.Fight.Visible and me.PlayerGui.Hud:FindFirstChild("Tile_Realms", true).Visible)
	-- giving up, dying
	check("again", req("DuelEcho", 2) ~= false) untilState("fight", 9) check("give up", req("DuelLeave") ~= false) Sim.run(0.5) check("home at once", Duel.Match(me) == nil and d.duel.losses == 2 and d.coins == coins, d.duel.losses)
	req("DuelEcho", 1) untilState("fight", 9) Sim.spawnChar(me, Vector3.new(0, 4, 40)) Sim.run(1.5) check("a reset ends it cleanly", Duel.Match(me) == nil and me:GetAttribute("InDuel") == nil and d.duel.losses == 3, d.duel.losses)
	-- rewards stop
	d.duel.paid = D.paidPerDay local r0, c0 = d.relics, d.coins req("DuelEcho", 1) untilState("fight", 9) local mm = Duel.Match(me) mm.sides[2].hp = 1 mm.sides[1].wins = 1 ends = nil fightOn(6, 5) untilState("over", 8) Sim.run(0.2) check("won again", ends and ends[1] == 1, tostring(ends and ends[1]) .. " " .. tostring(Duel.Match(me) and Duel.Match(me).state) .. " " .. tostring(mm.sides[2].hp) .. " " .. tostring(mm.sides[1].hp) .. " " .. tostring(mm.sides[1].chi) .. " " .. (hrp().Position - mm.sides[2].pos).Magnitude) check("no pay past the daily limit", d.relics == r0 and d.coins == c0, d.relics - r0) check("an old Echo gives no points", d.duel.points == D.win) req("DuelLeave") Sim.run(1)
	-- admin helpers: played for fun
	adm("god") req("DuelEcho", 1) untilState("fight", 9) mm = Duel.Match(me) mm.sides[2].hp = 1 mm.sides[1].wins = 1 local w = d.duel.wins fightOn(6, 5) untilState("over", 8) check("admin helpers do not count", d.duel.wins == w and d.relics == r0) req("DuelLeave") adm("god") Sim.run(1)
elseif part == "ladder" then
	-- every Echo fights without errors, uses its moves and stays in the ring
	for i = tonumber(SimArgs[3]), tonumber(SimArgs[4]) do d.duel.echo = #C.Guardians d.duel.paid = 0 Sim.kinds = {} ends = nil check("Echo " .. i, req("DuelEcho", i) ~= false) untilState("fight", 9) local m = Duel.Match(me) local bot, far = m.sides[2], 0
		bot.meter = 90 local hurt0 = 0 for k = 1, 60 do if m.state ~= "fight" then break end if k == 20 then bot.meter = 100 end if k == 30 then hrp().CFrame = CFrame.new(D.arenas[m.arena] + Vector3.new(30, 3, 20)) end m.sides[1].hp = D.hp if k % 7 == 0 then Sim.key("E") Sim.key("E", true) end Sim.run(0.25) far = math.max(far, (bot.pos - m.center).Magnitude) hurt0 = math.max(hurt0, D.hp - m.sides[1].hp) end
		check("  strikes, moves, stays inside", rowOf("EchoStrike") >= 2 and far <= D.radius and hurt0 > 0, rowOf("EchoStrike") .. " strikes, " .. rowOf("EchoBlast") .. " blasts, worst quarter second " .. math.floor(hurt0)) if i >= 3 then check("  uses its ultimate", rowOf("EchoBlast") >= 1) end
		adm("fillUlt") hrp().CFrame = CFrame.lookAt(bot.pos + Vector3.new(0, 3, 8), bot.pos + Vector3.new(0, 3, 0)) local h0 = bot.hp Sim.key("R") Sim.key("R", true) Sim.run(7) check("  your ultimate hurts it, no one-shot", (h0 > bot.hp and bot.hp > 0) or m.state ~= "fight", math.floor(h0 - bot.hp)) req("DuelLeave") Sim.run(1.2) end
elseif part == "two" then
	local A = require(root.Services.AdminService) local R = Sim.remotes.Combat local b = Sim.make("Bee", 9002) Sim.join(b, Vector3.new(8, 4, 24)) Sim.run(1.5) local e = Data.Get(b) e.chi = 5e8 e.rebirths = 5 d.chi = 100 Sim.run(1)
	local own = SimArgs[3] == "varekh" or SimArgs[3] == "caldrith" or SimArgs[3] == "salvation" if own then for _, c in ipairs({ { "try", SimArgs[3] }, { "stage", "5" } }) do adm(c[1], c[2]) A.Run(b, c[1], c[2]) end Sim.run(0.5) end
	local function theirs(...) local a = table.pack(...) return Sim.go(function() return Sim.remotes.Request.OnServerInvoke(b, table.unpack(a, 1, a.n)) end, 3) end
	check("ask", req("DuelAsk", 9002) ~= false) check("not twice at once", req("DuelAsk", 9002) == false) check("not yourself, not strangers", req("DuelAsk", me.UserId) == false and req("DuelAsk", 1) == false and req("DuelAsk", "x") == false)
	check("no", theirs("DuelAnswer", me.UserId, false) == true) check("an answered challenge is gone", theirs("DuelAnswer", me.UserId, true) == false) Sim.run(D.askEvery + 0.2)
	req("DuelAsk", 9002) Sim.run(D.askTime + 1) check("runs out", theirs("DuelAnswer", me.UserId, true) == false)
	e.settings.duelAsk = false check("blocked by the setting", req("DuelAsk", 9002) == false) e.settings.duelAsk = true
	check("they challenge you", theirs("DuelAsk", me.UserId) == true) Sim.run(0.6) check("the card drops in", me.PlayerGui.DuelCard.Root:GetChildren()[1] ~= nil and (Sim.kinds.DuelAsk or 0) == 1) check("yes", req("DuelAnswer", 9002, true) ~= false) Sim.run(0.5)
	local m = Duel.Match(me) check("both inside, same arena", m ~= nil and Duel.Match(b) == m and (hrp(b).Position - hrp().Position).Magnitude > 30) check("busy", theirs("DuelEcho", 1) == false) untilState("fight", 9)
	-- the strong one (5 million times the Chi) hits exactly as hard as the weak one
	local mine, his = m.sides[m.sides[1].player == me and 1 or 2], m.sides[m.sides[1].player == b and 1 or 2]
	hrp(b).CFrame = CFrame.lookAt(hrp().Position + Vector3.new(0, 0, 6), hrp().Position) Sim.run(0.2) local h1 = mine.hp R.OnServerEvent:Fire(b, "M1", Vector3.new(0, 0, -1)) Sim.run(0.7) local got = h1 - mine.hp check("Chi does not matter", got > 0 and got <= 60, got)
	hrp().CFrame = CFrame.lookAt(hrp(b).Position + Vector3.new(0, 0, -6), hrp(b).Position) Sim.run(0.2) local h2 = his.hp R:FireServer("M1", Vector3.new(0, 0, 1)) Sim.run(0.7) check("you hit back as hard", h2 - his.hp > 0, h2 - his.hp)
	if own then -- both with the owner's guardian: techniques and ultimates, one after the other
		for _, who in ipairs({ { me, mine, his }, { b, his, mine } }) do for _, k in ipairs({ "E", "Q", "T", "R" }) do
			mine.hp, his.hp = mine.max or 1000, his.max or 1000 hrp().CFrame = CFrame.lookAt(hrp(b).Position + Vector3.new(0, 0, -9), hrp(b).Position) hrp(b).CFrame = CFrame.lookAt(hrp(b).Position, hrp().Position) Sim.run(0.3) if k == "R" then A.Run(who[1], "fillUlt") Sim.run(0.3) end
			local h = who[3].hp local at, to = hrp(who[1]).Position, hrp(who[1] == me and b or me).Position if who[1] == me then R:FireServer(k, (to - at).Unit, to) else R.OnServerEvent:Fire(b, k, (to - at).Unit, to) end Sim.run(k == "R" and 10 or 4)
			check("  " .. k .. " of the last evolution in a duel: it hurts and does not kill at one blow", m.state == "fight" and who[3].hp < h and who[3].hp > h * 0.25, math.floor(h) .. " > " .. math.floor(who[3].hp) .. " " .. m.state)
			m.ends = m.ends + 14
		end end check("  the camera is yours again", workspace.CurrentCamera.CameraType ~= Enum.CameraType.Scriptable and not State.casting)
	end
	check("pushes and hurts arrive", (Sim.kinds.Hurt or 0) >= 1) check("real health untouched", me.Character.Humanoid.Health == me.Character.Humanoid.MaxHealth)
	his.hp = 1 hrp().CFrame = CFrame.lookAt(hrp(b).Position + Vector3.new(0, 0, -5), hrp(b).Position) Sim.run(0.6) R:FireServer("M1", Vector3.new(0, 0, 1)) Sim.run(0.6) check("round won", m.sides[mine.side].wins == 1 and m.state == "rest", m.state) untilState("fight", 9)
	-- out of the ring: put back
	hrp().CFrame = CFrame.new(m.center + Vector3.new(200, 4, 0)) Sim.run(0.4) check("put back into the ring", (hrp().Position - m.center).Magnitude < D.radius) check("time runs out: more health wins", (function() his.hp = 900 mine.hp = 950 m.ends = 0 Sim.run(0.5) return mine.wins == 2 end)())
	untilState("over", 6) Sim.run(0.2) check("ranked win", d.duel.points > 0 and e.duel.losses == 1 and d.duel.wins == 1 and ends and ends[1] == mine.side, d.duel.points) local relics = d.relics
	check("rematch waits for both", req("DuelAgain") ~= false and Duel.Match(me).state == "over") starts = 0 theirs("DuelAgain") Sim.run(0.5) check("rematch", starts == 1 and Duel.Match(me).state == "count" and mine.wins == 0)
	untilState("fight", 9) theirs("DuelLeave") Sim.run(0.5) check("they gave up: yours", d.duel.wins == 2 and ends[1] == mine.side and Duel.Match(b) == nil and Duel.Match(me) ~= nil) check("no rematch alone", req("DuelAgain") == false) req("DuelLeave") Sim.run(1) check("arena free", workspace:GetAttribute("Duel1") == nil)
	-- same rival over and over
	for _ = 1, 3 do theirs("DuelAsk", me.UserId) req("DuelAnswer", 9002, true) untilState("fight", 9) theirs("DuelLeave") Sim.run(0.3) req("DuelLeave") Sim.run(3.2) end relics = d.relics theirs("DuelAsk", me.UserId) req("DuelAnswer", 9002, true) untilState("fight", 9) theirs("DuelLeave") Sim.run(0.3) req("DuelLeave") check("no more pay against the same rival", d.relics == relics, d.relics - relics)
	-- queue, a spectator, somebody disconnecting
	Sim.run(1) req("DuelQueue", true) check("queued", me:GetAttribute("DuelQueue") ~= nil) req("DuelQueue", false) check("out of the queue", me:GetAttribute("DuelQueue") == nil) req("DuelQueue", true) theirs("DuelQueue", true) Sim.run(0.5) check("paired", Duel.Match(me) ~= nil and Duel.Match(me) == Duel.Match(b) and me:GetAttribute("DuelQueue") == nil)
	untilState("fight", 9) local wins = d.duel.wins Sim.leave(b) Sim.run(1) check("disconnect: you win", d.duel.wins == wins + 1 and Duel.Match(me) ~= nil) req("DuelLeave") Sim.run(1)
	local x, y = Sim.make("Cat", 9003), Sim.make("Dog", 9004) Sim.join(x, Vector3.new(8, 4, 24)) Sim.join(y, Vector3.new(-8, 4, 24)) Sim.run(1.5) check("nothing to watch in an empty arena", req("DuelWatch", 1) == false and req("DuelWatch", "x") == false and req("DuelWatch", 77) == false)
	Sim.go(function() Sim.remotes.Request.OnServerInvoke(x, "DuelQueue", true) return Sim.remotes.Request.OnServerInvoke(y, "DuelQueue", true) end, 3) Sim.run(0.5) check("watch", req("DuelWatch", 1) ~= false) Sim.run(1) check("on the balcony", me:GetAttribute("Watching") == 1 and hrp().Position.Z - D.arenas[1].Z > 60 and me.PlayerGui.Duel.Root.Fight.Visible and En.foe == nil) check("a spectator hits nobody", Duel.Target(me) == nil)
	Sim.run(6) hrp(x).CFrame = CFrame.lookAt(hrp(y).Position + Vector3.new(0, 0, 5), hrp(y).Position) Sim.run(0.2) R.OnServerEvent:Fire(x, "M1", Vector3.new(0, 0, -1)) Sim.run(1) check("you see their health", math.min(CD.match.hp[1], CD.match.hp[2]) < D.hp) Sim.leave(x) Sim.run(D.result + 2) check("spectators go home with it", me:GetAttribute("Watching") == nil and hrp().Position.Magnitude < 120) Sim.leave(y) Sim.run(1)
	local nan, inf = 0 / 0, math.huge for _, a in ipairs({ "DuelAsk", "DuelAnswer", "DuelQueue", "DuelEcho", "DuelLeave", "DuelAgain", "DuelWatch" }) do for _, j in ipairs({ nan, inf, -5, "x", "", {}, true, Vector3.zero, 0.5 }) do req(a, j, j) Sim.run(0.1) end req(a) end req("DuelQueue", false) req("DuelLeave") Sim.run(1) check("junk changes nothing", Duel.Match(me) == nil and d.duel.points == d.duel.points and me:GetAttribute("InDuel") == nil)
	for k in pairs(Sim.wire) do if string.find(k, "NaN sent in", 1, true) then Sim.wire[k] = nil end end
end
finish("duel " .. part .. " " .. (SimArgs[3] or ""))
