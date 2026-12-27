-- dumps the interface for tools/gui.js.  args: out-dir, "touch"|"pc", then the windows to open ("hud" = none)
local OUT, touch = SimArgs[2], SimArgs[3] == "touch"
local Menus = require(root.Client.Menus)
local dump = Host.load("dump")
local function snap(name)
	local g = {} for _, s in ipairs(me.PlayerGui:GetChildren()) do if s:IsA("ScreenGui") and s.Name ~= "TouchGui" then local d = dump(s) if d then table.insert(g, d) end end end
	Host.write(OUT .. "/" .. name .. ".json", { w = Host.VP.X, h = Host.VP.Y, touch = touch and not Menus.current, guis = g })
end
adm("chi", "1000000") dbg("coins", 250000) dbg("relics", 900) dbg("rebirths", 6) dbg("best", 8) Sim.run(1.2) adm("techs") adm("tryBeast", "fox") Sim.run(1.5) req("EquipTech", "Q", "flame_dragon") req("EquipTech", "T", "heaven_bolt") req("EquipTech", "E", "spiral_core") Sim.run(2) me.Character:PivotTo(CFrame.new(0, 4, 30)) Sim.run(4)
for i = 4, #SimArgs do
	local n = SimArgs[i]
	if n == "hud" then snap("hud")
	elseif n == "slim" then -- the lobby, a fight, two windows
		me:SetAttribute("Admin", nil) me:SetAttribute("Owner", nil) local d = Data.Get(me) d.tutorial, d.goal, d.bestStage = 5, 0, 8 d.guardianTier, d.guardian, d.awaken.storm = 7, "storm", 12 for i, n in ipairs({ 23, 31, 12, 44, 9, 18, 27, 6, 14, 21, 33, 5, 8, 11 }) do d.mats["o" .. i] = n end for z = 1, 6 do d.mats["m" .. z] = 9 + z * 7 end require(root.Services.SyncService).MarkDirty(me) Sim.run(6) snap("s_hub")
		if Menus.windows.All then Menus.Open("All") Sim.run(0.8) snap("s_all") Menus.Close() Sim.run(0.4) end if Menus.windows.Boon then Menus.Open("Boon") Sim.run(0.8) snap("s_boon") Menus.Close() Sim.run(0.4) end
		Menus.Open("Forge", "bag") Sim.run(0.8) snap("s_bag") Menus.Close() Sim.run(0.4) Menus.Open("Guardians") Sim.run(0.8) snap("s_guard") Menus.Close() Sim.run(0.4) Menus.Open("Quests") Sim.run(0.8) snap("s_quests") Menus.Close() Sim.run(0.4)
		req("Travel", 2) Sim.run(1) me.Character:PivotTo(CFrame.new(C.StageCenter(4) + Vector3.new(0, 4, 0))) Sim.run(5) snap("s_fight")
	elseif n == "sv" then -- Forgotten Salvation: the bar in two halves, the buttons where the thumbs are
		local d = Data.Get(me) d.tutorial, d.goal, d.bestStage = 8, 8, 17 adm("try", "salvation") Sim.run(0.5) d.awaken.salvation = 9 require(root.Services.SyncService).MarkDirty(me) Sim.run(2) require(root.Services.UltService).Add(me, 63) Sim.run(0.6) snap("sv_half")
		adm("fillUlt") Sim.run(1) snap("sv_full") Sim.key("X") Sim.run(3.4) snap("sv_over") Sim.run(14) adm("dummies") Sim.run(0.5) Sim.key("E") Sim.run(3) snap("sv_cool") Menus.Open("Guardians") Sim.run(0.8) snap("sv_menu") Menus.Close() Sim.run(0.4) Menus.Open("Awaken") Sim.run(0.9) snap("sv_awaken") Menus.Close() Sim.run(0.4) adm("try", "caldrith") Sim.run(2) snap("sv_other")
	elseif n == "reset" then -- the owner's two buttons at the end of the page Give
		Sim.join(Sim.make("KazeRunner", 9002), Vector3.new(8, 4, 24)) Sim.run(1.5) Menus.Open("Admin") Sim.run(0.5) Menus.current.pick(5) Sim.run(0.5) local p = me.PlayerGui:FindFirstChild("Admin", true) local function hit(q) local b = p:FindFirstChild(q, true) Sim.click(b:IsA("GuiButton") and b or b:FindFirstChildWhichIsA("GuiButton", true)) Sim.run(0.4) end
		hit("Target") snap("reset1") hit("reset") snap("reset2") Menus.Close() Sim.run(0.4)
	elseif n == "free" then -- signing in, the quests of the day, the free Pearls, the shops
		local d, U = Data.Get(me), require(root.Shared.Updates) local x, y = os.date("!*t", Sim.os.time() - 4 * 86400), os.date("!*t", Sim.os.time() + 9 * 86400) U.Festivals[1].from, U.Festivals[1].to = string.format("%d-%02d-%02d", x.year, x.month, x.day), string.format("%d-%02d-%02d", y.year, y.month, y.day)
		local today = math.floor(Sim.os.time() / 86400) d.tutorial, d.goal, d.guide.paid, d.pearls, d.bestStage = 8, 8, 8, 640, 14 d.daily.last, d.daily.streak = today - 1, 3 d.fest = { id = U.Festivals[1].id, n = 2, day = today - 1 } d.newcomer = { n = 4, day = today - 1, got = "" }
		for i, q in ipairs(C.Today(today)) do d.quests.daily[q.id] = math.floor(q.goal * (q.unit or 1) * ({ 1, 1, 1, 0.62, 0.2 })[i]) if i < 3 then d.quests.dailyClaimed[q.id] = true end end d.quests.dailyClaimed.c1 = true d.road.day, d.road.paid = today, 1
		local fake = {} for i, p in ipairs(require(root.Shared.Gate).Products) do fake[p.key] = 9000 + i end require(root.Services.StoreService).Fake(fake) require(root.Services.SyncService).MarkDirty(me) Sim.run(1.2)
		for t = 1, 3 do Menus.Open("Daily") Sim.run(0.5) Menus.current.pick(t) Sim.run(1.3) snap("daily" .. t) Menus.Close() Sim.run(0.4) end
		for _, w in ipairs({ "Quests", "FreePearls", "Pearls", "Store" }) do Menus.Open(w) Sim.run(0.8) snap("free" .. w) Menus.Close() Sim.run(0.4) end
	elseif n == "fight" then adm("dummies") adm("fillUlt") Sim.run(0.5) key("E") Sim.run(1.3) snap("fight")
	elseif n == "duelgame" then -- the whole course of a duel: names, fight, result, a challenge
		local b = Sim.make("KazeRunner", 9002) Sim.join(b, Vector3.new(8, 4, 24)) Sim.join(Sim.make("Mika_07", 9003), Vector3.new(-8, 4, 24)) Sim.run(1.5) local e = Data.Get(b) e.duel.points = 480 Sim.go(function() return Sim.remotes.Request.OnServerInvoke(b, "EquipTitle", "recruit") end, 2) Data.Get(me).duel.points = 230 Data.Get(me).duel.wins = 9 Data.Get(me).duel.streak = 3 Data.Get(me).duel.echo = 5 b:SetAttribute("DuelPoints", 480) Sim.run(2)
		for t = 1, 3 do Menus.Open("Duel") Sim.run(0.5) Menus.current.pick(t) Sim.run(0.5) snap("duelwin" .. t) Menus.Close() Sim.run(0.4) end
		req("DuelEcho", 6) Sim.run(1.2) snap("duelvs") Sim.run(4.1) snap("duelgo") Sim.run(4) local m = require(root.Services.DuelService).Match(me) m.sides[1].hp, m.sides[2].hp, m.sides[1].wins = 610, 240, 1 Sim.run(0.4) snap("duelfight") m.sides[2].hp = 1 for _ = 1, 30 do if m.state ~= "fight" then break end me.Character:PivotTo(CFrame.new(m.sides[2].pos + Vector3.new(0, 3, 5))) require(root.Client.Combat).Use("M1") Sim.run(0.3) end Sim.run(0.5) snap("duelko") Sim.run(4) snap("duelend") req("DuelLeave") Sim.run(1.5)
		Sim.go(function() return Sim.remotes.Request.OnServerInvoke(b, "DuelAsk", me.UserId) end, 2) Sim.run(0.8) snap("duelask") Sim.run(1)
	elseif n == "page" then -- only the page of the Spirit Gate, and how it comes in
		local G = require(root.Shared.Gate) local d = Data.Get(me) d.tutorial, d.goal, d.seals, d.pity.limited, d.bestStage, d.guardianTier = 8, 8, 12, 41, 17, 7
		d.pearls, d.pearlsPaid, d.sealsPaid, d.pity.sovereign, d.tens.sovereign, d.sure.limited = 3480, 0, 0, 66, 9, true require(root.Services.SyncService).MarkDirty(me) Sim.run(1.2)
		Menus.Open("Banner", "sovereign") Sim.run(0.12) snap("page_a") Sim.run(0.2) snap("page_b") Sim.run(0.3) snap("page_c") Sim.run(1.6) snap("banner1")
		for t = 2, 5 do Sim.click(Menus.current.frame:FindFirstChild("Tab" .. t, true)) if t == 2 then Sim.run(0.15) snap("page_d") end Sim.run(1.8) snap("banner" .. t) end Menus.current.body.Odds.Visible = true Menus.current.refresh(State.data) Sim.run(0.2) snap("odds5") Menus.Close() Sim.run(0.4)
	elseif n == "gate" then -- the Spirit Gate, its chances, a draw, the store
		local G, Store = require(root.Shared.Gate), require(root.Services.StoreService) local d = Data.Get(me) d.tutorial, d.goal, d.seals, d.pity.limited, d.bestStage, d.guardianTier = 8, 8, 33, 41, 17, 7
		local fake = {} for i, p in ipairs(G.Products) do fake[p.key] = 9000 + i end Store.Fake(fake) require(root.Services.SyncService).MarkDirty(me) Sim.run(1.2) snap("gatehud")
		d.pearls, d.pearlsPaid, d.sealsPaid, d.pity.sovereign, d.tens.sovereign, d.sure.limited = 3480, 0, 0, 66, 9, true d.seals = 12 require(root.Services.SyncService).MarkDirty(me) Sim.run(1)
		for t = 1, 5 do Menus.Open("Banner", G.Banners[t].id) Sim.run(0.7) snap("banner" .. t) if t < 3 then Menus.current.body.Odds.Visible = true Menus.current.refresh(State.data) Sim.run(0.2) snap("odds" .. t) Menus.current.body.Odds.Visible = false end Menus.Close() Sim.run(0.4) end
		Menus.Open("Pearls") Sim.run(0.6) snap("pearls") Menus.Close() Sim.run(0.4)
		do local q = {} for k = 1, 14 do table.insert(q, { t = Sim.os.time() - k * 4000, b = G.Banners[k % 5 + 1].id, k = k % 5 == 2 and "guardian" or k % 3 == 0 and "talisman" or "dust", i = k % 5 == 2 and "chrono" or "+80 Dust", r = k % 3 == 0 and 5 or nil, n = k * 4, top = k % 5 == 2 }) end d.draws = q end
		Menus.Open("Banner", "limited") Sim.run(0.5) Sim.click(Menus.current.body:FindFirstChild("History", true)) Sim.run(0.6) snap("history") Menus.current.body.Log.Visible = false Menus.Close() Sim.run(0.4)
		Menus.Open("Store") Sim.run(0.7) snap("store") Menus.current.frame:FindFirstChildWhichIsA("ScrollingFrame", true).CanvasPosition = Vector2.new(0, 420) Menus.Close() Sim.run(0.4) Store.Fake({}) require(root.Services.SyncService).MarkDirty(me) Sim.run(1) Menus.Open("Store") Sim.run(0.6) snap("store0") Menus.Close() Sim.run(0.4)
		local Sync = require(root.Services.SyncService) Sync.Fx(me, "GateDraw", "limited", { { kind = "guardian", id = "crimson", new = true, stars = 0, top = true, star = true } }) Sim.run(8) snap("draw1") Sim.click(me.PlayerGui.Reveal:FindFirstChild("Skip", true)) Sim.run(3)
		Sync.Fx(me, "GateDraw", "beasts", { { kind = "relics", text = "+60 Relics" }, { kind = "coins", text = "+1.2M Coins" }, { kind = "talisman", rarity = 4, epic = true }, { kind = "dust", text = "+80 Dust" }, { kind = "beast", id = "prismdrake", stars = 2, top = true }, { kind = "potion", key = "chi", text = "x2 Chi 15:00" }, { kind = "souls", text = "+6 Souls" }, { kind = "coins", text = "+1.2M Coins" }, { kind = "relics", text = "+60 Relics" }, { kind = "dust", text = "+80 Dust" } })
		for _ = 1, 200 do Sim.run(0.1) if me.PlayerGui.Reveal:FindFirstChild("Skip", true) and #me.PlayerGui.Reveal:FindFirstChild("Skip", true).Parent:GetChildren() > 0 and workspace.ClientFx:FindFirstChild("Wish") and Sim.now() then local tl = false for _, l in me.PlayerGui.Reveal:GetDescendants() do if l:IsA("TextLabel") and string.find(l.Text, "Relics") then tl = true end end if tl then break end end end Sim.run(0.5) snap("draw2")
		for _ = 1, 40 do local sk = me.PlayerGui.Reveal:FindFirstChild("Skip", true) if me.PlayerGui.Reveal:FindFirstChild("Card", true) then break end if sk then Sim.click(sk) end Sim.run(0.5) end Sim.run(1.6) snap("draw10") Sim.run(33)
		Sync.Fx(me, "RealmMark", 6, 3) Sim.run(3.9) snap("mark") Sim.run(5)
	elseif n == "steps" then -- the work itself, each step in a picture, by a steady hand
		Host.view.on = true
		local d = Data.Get(me) d.tutorial, d.goal, d.bestStage, d.coins = 8, 8, 14, 48200 for i = 1, 14 do d.mats["o" .. i] = 30 end require(root.Services.SyncService).MarkDirty(me) Sim.run(1.2) local held, last, shot, t0 = false, nil, {}, 0
		local function hold(on) if on ~= held then held = on Sim.key("Space", not on) end end local function one(k, wait) shot[k] = (shot[k] or 0) + 1 if shot[k] == wait then snap(k) end end
		Menus.Open("Forge", "forge") Sim.run(1.2) for _ = 1, 4 do for _, o in ipairs({ "o11", "o1" }) do Sim.click(me.PlayerGui.ForgeDesk:FindFirstChild(o, true)) Sim.run(0.05) end end Sim.run(0.8) Sim.click(me.PlayerGui.ForgeDesk:FindFirstChild("Fire", true))
		for f = 1, 60 * 40 do Sim.run(1 / 60) local g = me.PlayerGui:FindFirstChild("Smithy") local L = g and g:FindFirstChild("Layer", true) if f > 60 and not State.forging then break end if L then local G, H, R, B = L:FindFirstChild("Gauge", true), L:FindFirstChild("Heat", true), L:FindFirstChild("Result", true), L:FindFirstChild("Beat", true)
			if G then local z, nd = G:FindFirstChild("Zone", true), G:FindFirstChild("Needle", true) local melt = z.Size.Y.Scale > 0.2 hold(nd.Position.Y.Scale > z.Position.Y.Scale + z.Size.Y.Scale / 2 + (melt and 0 or 0.012)) last = "gauge" one(melt and "step1" or "step2", melt and 110 or 60)
			elseif H then local z, nd = H:FindFirstChild("Zone", true), H:FindFirstChild("Needle", true) one("step4", 40) if nd.Position.X.Scale > z.Position.X.Scale + 0.04 and last ~= "heat" then last = "heat" Sim.key("Space") Sim.key("Space", true) end
			elseif R then one("step5", 110) if shot.step5 > 130 then Sim.click(R:FindFirstChild("wear", true) or R:FindFirstChild("keep", true)) shot.step5 = -999 end
			else if last == "gauge" then hold(false) last = nil end if B then one("step3", 70) for _, b in ipairs(L:GetDescendants()) do if b.Name == "Beat" and not shot[b] then local out for _, c in ipairs(b:GetChildren()) do if c.BackgroundTransparency == 1 then out = c end end if out and out.Size.X.Scale < 1.04 then shot[b] = 1 Sim.key("Space") Sim.key("Space", true) end end end end end end end
		Sim.run(1.2) snap("step6") Host.view.on = false
	elseif n == "pot" then -- the pot of the Forging Place: empty, half full, ready, a bad mix; and the page of recipes over the smithy
		local d = Data.Get(me) d.tutorial, d.goal, d.bestStage, d.coins = 8, 8, 14, 48200 for i, k in ipairs({ 23, 31, 12, 44, 9, 18, 27, 6, 14, 21, 33, 5, 8, 11 }) do d.mats["o" .. i] = k end d.mats.v1, d.mats.v2, d.mats.c3 = 3, 1, 2
		require(root.Services.SyncService).MarkDirty(me) Sim.run(1.2) local function tap(n, times) for _ = 1, times or 1 do local g = me.PlayerGui.ForgeDesk local b = g:FindFirstChild(n, true) Sim.click(b) Sim.run(0.08) end end
		Menus.Open("Forge", "forge") Sim.run(1.4) snap("pot1") tap("o11", 3) tap("o1", 2) Sim.run(1) snap("pot2") tap("o11") tap("o1", 2) Sim.run(1) snap("pot3") tap("Empty") tap("greatsword") tap("o3", 5) tap("o7", 5) tap("v1", 2) tap("o9", 3) tap("Heart") Sim.run(1) snap("pot4") tap("Recipes") Sim.run(0.8) snap("pot5") Menus.Close() Sim.run(0.8)
	elseif n == "forge" then -- the Forge on every page, the Bag, a later form with materials
		local d = Data.Get(me) d.tutorial, d.goal, d.bestStage, d.guardianTier, d.pearls, d.souls, d.dust, d.relics, d.seals = 8, 8, 17, 7, 1240, 38, 410, 260, 3 d.coins = 48200
		for z = 1, 6 do d.mats["m" .. z], d.mats["c" .. z] = 9 + z * 7, z % 3 + 1 end d.mats.e_frost = 41 d.gear.own = { w1 = 4, w3 = 5, k2 = 2, k3 = 1 } d.gear.weapon, d.gear.crown = "w3", "k3" d.awaken.jade = 3 d.guardian = "jade"
		require(root.Services.SyncService).MarkDirty(me) Sim.run(1.4) snap("hudforge")
		for t = 1, 5 do Menus.Open("Forge", ({ "weapon", "crown", "bag", "work", "guide" })[t]) Sim.run(0.7) snap("forge" .. t) Menus.Close() Sim.run(0.4) end
		Menus.Open("Forge", "w_frost") Sim.run(0.6) snap("forge6") Menus.Close() Sim.run(0.4) Menus.Open("Awaken", "jade") Sim.run(0.6) snap("awakenmats") Menus.Close() Sim.run(0.4)
		State.Emit("Materials", { { "m9", 2 }, { "c6", 1 } }) Sim.run(0.35) snap("matfly") Sim.run(2)
	elseif n == "knight" then -- the gifted knight: the list, his evolutions, the admin's page, his temper on the HUD
		local d = Data.Get(me) d.tutorial, d.goal, d.bestStage = 8, 8, 17 adm("try", "caldrith") adm("stage", "4") Sim.run(1.4) snap("kn_hud") Sim.key("X") Sim.run(2.6) snap("kn_wrath") Sim.run(16)
		snap("kn_rest") Menus.Open("Guardians") Sim.run(0.7) do local l = Menus.current.frame:FindFirstChild("caldrith", true) if l and l:IsA("GuiButton") then Sim.click(l) Sim.run(0.4) end end snap("kn_list") Menus.Close() Sim.run(0.4) Menus.Open("Awaken", "caldrith") Sim.run(0.7) snap("kn_awaken") Menus.Close() Sim.run(0.4) d.awaken.caldrith = 9 require(root.Services.SyncService).MarkDirty(me) Sim.run(1.2) Menus.Open("Awaken", "caldrith") Sim.run(0.7) snap("kn_awaken5") Menus.Close() Sim.run(0.4)
	elseif n == "party" then -- friends: the card of a player, an invitation, the frame, the window, knocked down
		local Pt, CP, A, St = require(root.Services.PartyService), require(root.Client.Party), require(root.Services.AdminService), require(root.Services.StageService) local d = Data.Get(me) d.tutorial, d.goal, d.bestStage = 8, 8, 17
		local who = { { "KazeRunner", 9002, "tide", 41, 23 }, { "Mika_07", 9003, "ember", 88, 60 }, { "Ravenfall", 9004, "storm", 130, 90 }, { "Yuzu", 9005, "bloom", 12, 4 } } local P = {}
		for i, w in ipairs(who) do local p = Sim.make(w[1], w[2]) Sim.join(p, Vector3.new(i * 7 - 18, 4, 14)) P[i] = p end Sim.run(1.6) for i, w in ipairs(who) do local e = Data.Get(P[i]) e.tutorial, e.guardian, e.level, e.rank, e.bestStage, e.chi = 8, w[3], w[4], w[5], 9, 9e8 require(root.Services.SyncService).MarkDirty(P[i]) end Sim.run(1.4)
		local function as(p, ...) local a = table.pack(...) return Sim.go(function() return Sim.remotes.Request.OnServerInvoke(p, table.unpack(a, 1, a.n)) end, 3) end
		CP.Open(P[1]) Sim.run(0.5) snap("partycard") me.PlayerGui.PlayerCard.Root.Card.Visible = false for _, g in ipairs(me.PlayerGui.PlayerCard.Root.Card:GetDescendants()) do if g.Name == "Close" then Sim.click(g) end end Sim.run(0.3)
		Menus.Open("Party") Sim.run(0.7) snap("partywin1") Menus.Close() Sim.run(0.4)
		as(P[1], "PartyInvite", me.UserId) Sim.run(0.9) snap("partyask") req("PartyAnswer", 9002, true) Sim.run(0.6) snap("partyjoined") Sim.run(2.6) as(P[2], "PartyInvite", 9002) req("PartyInvite", 9003) as(P[2], "PartyAnswer", me.UserId, true) Sim.run(3.4)
		A.Run(P[2], "god") as(P[2], "Travel", 2) Sim.run(0.3) P[2].Character:PivotTo(CFrame.new(C.StageCenter(4) + Vector3.new(0, 4, 0))) Sim.run(1) snap("partycall") Menus.Open("Party") Sim.run(0.7) snap("partywin2") Menus.Close() Sim.run(0.4)
		req("PartyFollow", 9003) as(P[1], "PartyFollow", 9003) Sim.run(3) P[1].Character.Humanoid.Health = 40 Sim.run(0.6) snap("partyfight")
		local function fall(p) for _ = 1, 40 do local r = St.RunOf(p) if not r or r.state == "down" then return end r.safeUntil = 0 St.HurtPlayer(p, 1e9) Sim.run(0.1) end end adm("god") adm("god") for _, e in pairs(St.RunOf(me).enemies) do e.frozen = os.clock() + 1e6 end
		fall(P[1]) me.Character:PivotTo(P[1].Character:GetPivot() * CFrame.new(3, 0, 0)) Sim.run(1.4) snap("partylift") Sim.run(4) if Data.Get(me) then local s = require(root.Shared.Config) end fall(me) Sim.run(0.8) snap("partydown") Sim.run(0.2) do local g = Instance.new("ScreenGui") g.Name = "MarkShow" g.Parent = me.PlayerGui local k = 0 for _, m in ipairs(me.PlayerGui:GetChildren()) do if m.Name == "PartyMark" then k += 1 local f = Instance.new("Frame") f.Size = UDim2.fromOffset(150, 60) f.Position = UDim2.fromOffset(20 + k * 160, 20) f.BackgroundTransparency = 0.5 f.Parent = g for _, o in ipairs(m:GetChildren()) do o:Clone().Parent = f end end end for _, s in ipairs(me.PlayerGui:GetChildren()) do if s:IsA("ScreenGui") and s ~= g then s.Enabled = false end end snap("partymarks") for _, s in ipairs(me.PlayerGui:GetChildren()) do if s:IsA("ScreenGui") then s.Enabled = true end end g:Destroy() end Sim.run(1) req("Travel", 0) Sim.run(1)
	elseif n == "event" then -- what an admin has started, with potions at work; and the page it is started from
		local d = Data.Get(me) d.potions.chi, d.potions.might, d.potions.fortune = 500, 700, 90
		adm("event", "chi:10") Sim.run(1.3) snap("event1") adm("event", "ores:30") Sim.run(6) snap("event2") Menus.Open("Admin") Sim.run(0.4) Menus.current.pick(7) Sim.run(0.5) snap("event3") Menus.Close() adm("event", "chi:0") adm("event", "ores:0") Sim.run(3)
	elseif n == "trade" then -- the card of a player, an offer, the deal, the last look
		local function as(p, ...) local x = table.pack(...) return Sim.go(function() return Sim.remotes.Request.OnServerInvoke(p, table.unpack(x, 1, x.n)) end, 3) end
		local b = Sim.make("LotusHana", 9002) Sim.join(b, Vector3.new(5, 4, 24)) Sim.run(1.5) local d, e = Data.Get(me), Data.Get(b) local Trd = require(root.Services.TradeService) local F = require(root.Shared.Forge) local Lt = require(root.Services.LootService)
		for _, x in ipairs({ d, e }) do x.tutorial, x.goal, x.bestStage = 8, 8, 14 for i = 1, 14 do x.mats["o" .. i] = 9 + i * 5 end for i = 1, 5 do x.mats["m" .. i], x.mats["c" .. i] = 40, 2 end x.mats.v3, x.mats.v5, x.mats.v7, x.flasks.might, x.flasks.fortune, x.flasks.bond, x.flasks.chi = 2, 1, 1, 4, 2, 3, 6 end
		for i, k in ipairs({ "katana", "scythe", "bow", "hammer", "fan", "spear", "greatsword", "axe", "dagger" }) do d.gear.made["x" .. i] = { k = k, g = 1 + i * 0.4, q = ({ 97, 90, 80, 66, 50, 30, 110, 76, 62 })[i], l = i % 4, t = { { "dmg", 0.6 }, { "crit", 0.4 } }, o = "o" .. i + 2, x = i < 3 and { { "luck", 1 }, { "chi", 1 } } or nil, n = i == 7 and 3 or nil } end d.gear.next = 20 e.gear.made.x1 = { k = "rapier", g = 5, q = 98, l = 5, t = { { "crit", 0.7 }, { "tech", 0.3 } }, x = { { "ult", 1 }, { "chi", 1.1 }, { "luck", 0.9 } }, o = "o13", n = 5 }
		for i = 1, 14 do Lt.Drop(me, 8 + i * 0.5, nil, i * 0.3, i > 10 and 4 + i % 4 or 1) end for i = 1, 5 do Lt.Drop(b, 12, nil, 1, 4) end Sim.run(6)
		local v = {} local fire = Sim.remotes.Fx.FireClient function Sim.remotes.Fx.FireClient(self, p, k, ...) if k == "Trade" and p == b and ... then v.n = (...).v end return fire(self, p, k, ...) end
		require(root.Client.Party).Open(b) Sim.run(0.5) snap("trade1") me.PlayerGui.PlayerCard.Root.Card.Visible = false as(b, "TradeAsk", me.UserId) Sim.run(0.8) snap("trade2") req("TradeAnswer", 9002, true) Sim.run(0.8)
		as(b, "TradePut", "gear:x1", 1) as(b, "TradePut", "mat:v7", 1) as(b, "TradePut", "mat:o9", 12) Sim.run(0.5) req("TradePut", "gear:x2", 1) req("TradePut", "flask:might", 3) for id, x in pairs(d.talismans) do if req("TradePut", "jewel:" .. id, 1) then break end end Sim.run(0.5)
		local g = Menus.windows.Trade.body Sim.click(g.Deal.theirs.Cell1) Sim.run(0.5) snap("trade3") Sim.click(g.Bag:FindFirstChild("mat", true)) Sim.run(0.4) Sim.click(g.Bag.Shelf["mat:o9"]) Sim.run(0.5) snap("trade4") Sim.run(4.2) as(b, "TradeReady", true, v.n) Sim.run(0.3) Sim.click(g.Deal.Ready) Sim.run(3.4) snap("trade5")
		Sim.click(g.Bag.Last.Seal) Sim.run(0.3) as(b, "TradeSeal", v.n) Sim.run(0.8) snap("trade6") Sim.run(3) Menus.Open("Party") Sim.run(0.5) snap("trade7") Menus.Close()
	elseif n == "status" then -- who you are: gear, numbers, jewels, sets
		local SKIN = { Head = { 236, 196, 168 }, Arm = { 40, 48, 78 }, Hand = { 236, 196, 168 }, Torso = { 34, 42, 72 }, Leg = { 26, 28, 44 }, Foot = { 20, 20, 30 } } -- the bare test body is grey
		for _, x in ipairs(me.Character:GetDescendants()) do if x:IsA("BasePart") then for k, c in pairs(SKIN) do if string.find(x.Name, k) then x.Color = Color3.fromRGB(c[1], c[2], c[3]) end end end end
		local Loot = require(root.Services.LootService) local d = Data.Get(me) d.tutorial, d.goal, d.bestStage, d.dust, d.guardian = 8, 8, 14, 5200, "ember" d.guardianTier = 8
		for i = 1, 26 do Loot.Drop(me, 5 + i * 0.5, nil, i * 0.3, i > 18 and 3 + i % 5 or 1) end req("WearBest") for _, i in ipairs({ 1, 2, 3, 4 }) do local it = d.talismans[d.worn["s" .. i] or ""] if it then it.k = 2 it.l = i * 2 end end
		d.gear.own = { w1 = 4, w3 = 5, k2 = 2, k3 = 1 } d.gear.q = { w3 = 90, k3 = 78 } d.gear.weapon, d.gear.crown = "w3", "k3" d.upgrades.crit, d.upgrades.health = 6, 9 Loot.Changed(me) require(root.Services.SyncService).MarkDirty(me) Sim.run(6)
		for i = 1, 3 do Menus.Open("Talismans") Sim.run(0.5) Menus.current.pick(i) Sim.run(0.6) snap("status" .. i) Menus.Close() Sim.run(0.4) end
	elseif n == "newui" then -- talismans, a boss fight with Style and Break, elites
		local Loot, Stage, Sync = require(root.Services.LootService), require(root.Services.StageService), require(root.Services.SyncService)
		local d = Data.Get(me) d.souls, d.dust, d.goal, d.tutorial = 14, 90, 6, 8
		for i = 1, 17 do Loot.Drop(me, 3 + i * 0.4, nil, i * 0.4, i > 14 and i - 11 or 1) Sim.run(0.05) end
		Sim.run(5) snap("hud2") Menus.Open("Talismans") Sim.run(0.6) snap("talismans") Menus.Close() Sim.run(0.4)
		Loot.Drop(me, 9, me.Character:GetPivot().Position, 0, 5) Sim.run(0.6) snap("lootcard") Sim.run(4)
		req("Travel", 1) Sim.run(1) me.Character:PivotTo(CFrame.new(C.StageCenter(1) + Vector3.new(0, 4, 0))) Sim.run(2.6) snap("wave") local run = Stage.RunOf(me)
		me:SetAttribute("Style", 84) State.Emit("BossBar", "Oni Chief", 0.8, 1, "onichief") State.Emit("BossBreak", 0.6) State.Emit("Elite", C.Affixes.giant, { name = "Shadow" }) Sim.run(0.5) snap("bossbar")
		State.Emit("Broken", { boss = true }, 4) Sim.run(0.5) snap("broken") Sim.run(1)
		State.Emit("BossBar", nil) me:SetAttribute("Style", 0) req("Travel", 0) Sim.run(2.5) d.goal = 0 Sync.MarkDirty(me) Sim.run(1.4) snap("goaldone") d.season.points = 9000 d.rank, d.rankXp, d.world, d.bond.monk = 17, 130, { tier = 2, max = 2, bosses = { z1 = true, z2 = true } }, { l = 7, x = 12 } Sync.MarkDirty(me) Sim.run(0.5) for _, w in ipairs({ "Relics", "Guardians", "Awaken", "Admin5", "Admin6", "Realms", "Season1", "Season2", "Season3" }) do Menus.Open((w:gsub("%d", ""))) Sim.run(0.6) if w:find("%d") then Menus.current.pick(tonumber(w:match("%d"))) Sim.run(0.4) end snap(w) Menus.Close() Sim.run(0.4) end
	elseif n == "clip" then -- how a window opens, how a prize is claimed, how it shuts: every frame of it at 30 a second
		local d = Data.Get(me) d.tutorial, d.goal = 8, 8 for i, q in ipairs(C.Today(math.floor(Sim.os.time() / 86400))) do d.quests.daily[q.id] = q.goal * (q.unit or 1) * (i == 1 and 1 or i == 2 and 0.62 or 0.3) end require(root.Services.SyncService).MarkDirty(me) Sim.run(1.2)
		local k = 0 local function roll(sec) for _ = 1, math.floor(sec * 30 + 0.5) do Sim.run(1 / 30) k += 1 snap(string.format("clip_%03d", k)) end end
		roll(0.3) Menus.Open("Quests") roll(1.5) local b for _, x in ipairs(Menus.current.frame:GetDescendants()) do if x.Name == "Label" and x.Text == "CLAIM" then b = x.Parent.Parent break end end
		Sim.click(b) roll(2.9) Menus.Close() roll(0.6) print("frames " .. k)
	elseif n == "ult" then adm("fillUlt") Sim.run(0.4) key("R") Sim.run(0.7) snap("ult") Sim.run(8)
	else local w, tab = string.match(n, "^(%a+)(%d*)$") Menus.Open(w, w == "Scroll" and "bamboo" or nil) Sim.run(1.3) if tab ~= "" then Menus.current.pick(tonumber(tab)) Sim.run(0.4) end snap(n) Menus.Close() Sim.run(0.4) end
end
finish("gui")
