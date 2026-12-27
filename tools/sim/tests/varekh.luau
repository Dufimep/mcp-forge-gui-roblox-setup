-- the owner's own guardian: who may hold it, what each evolution can do, and that every blow of it lands. args: rules | gift | rise | forms
local WHO = "varekh" for _, a in SimArgs do if a == "caldrith" or a == "salvation" then WHO = a end end local BIG = string.upper(string.sub(WHO, 1, 1)) .. string.sub(WHO, 2)
local M = require(root.Shared.Moves) local VK = require(root.Shared[BIG]) local State = require(root.Client.State) local Cos = require(root.Client.Cosmetics)
local what = SimArgs[2] or "rules"
local function mine() return Data.Get(me) end
adm("chi", "1000000") Sim.run(1)
if what == "rules" then
	check("the owner has it from the first moment", mine().relicGuardians[WHO] == true and me:GetAttribute("Owner") == true)
	check("and can take it in hand", req("EquipGuardian", WHO) == true and mine().guardian == WHO, mine().guardian) Sim.run(0.5)
	check("its techniques are in no list", (function() for _, t in ipairs(C.Techniques) do if t.source == "own" then return false end end return #C.Techniques > 20 end)())
	-- in no banner, no shop, no relic shelf
	local G = require(root.Shared.Gate) local seen = false
	local function dig(t, depth) if depth > 6 then return end for k, v in pairs(t) do if v == WHO or k == WHO then seen = true elseif type(v) == "table" then dig(v, depth + 1) end end end
	dig(G, 0) dig(C.RelicShop, 0) dig(C.Duel, 0) check("no banner, no shop and no duel knows it", not seen)
	-- now an ordinary player who wrote it into the save
	dbg("demote") Sim.run(0.5)
	check("somebody else loses it at the door", mine().relicGuardians[WHO] == nil and mine().guardian ~= WHO and me:GetAttribute("Owner") == nil, mine().guardian)
	check("cannot equip it", not req("EquipGuardian", WHO) and mine().guardian ~= WHO)
	mine().relicGuardians[WHO] = true
	check("not even with it in the save", not req("EquipGuardian", WHO) and mine().guardian ~= WHO)
	mine().relicGuardians[WHO] = nil mine().coins = 1e12 mine().relics = 1e6 mine().souls = 1e6 mine().pearls = 1e6
	for _, r in ipairs({ { "BuyGuardian", WHO }, { "BuyRelic", WHO }, { "GateDraw", WHO, 1 }, { "DuelTrial", WHO }, { "Admin", "try", WHO }, { "Admin", "unlock", WHO }, { "Admin", "unlockAll" }, { "PearlShop", WHO }, { "GateShop", WHO } }) do
		pcall(req, table.unpack(r)) Sim.run(0.2)
		check("  no way in: " .. table.concat(r, " "), mine().relicGuardians[WHO] == nil and mine().guardian ~= WHO)
	end
	local ok = pcall(function() require(root.Services.GateService).Own(me, mine(), "guardian", WHO) end) check("the Gate itself refuses to give it", not ok and mine().relicGuardians[WHO] == nil)
elseif what == "gift" then
	-- the owner gives it to somebody, and takes it back; nobody else can
	local A = require(root.Services.AdminService) local dbg2 = function(c, p) return game:GetService("ServerScriptService").Server.StudioDebug:Invoke(c, p) end
	local b, c = Sim.make("Bee", 9002), Sim.make("Cat", 9003) Sim.join(b, Vector3.new(8, 4, 24)) Sim.join(c, Vector3.new(-8, 4, 24)) Sim.run(2)
	A.Revoke(b) A.Revoke(c) local db, dc = Data.Get(b), Data.Get(c) A.Crown(b, db) A.Crown(c, dc) Sim.run(0.5)
	check("two ordinary players without it", not db.relicGuardians[WHO] and not dc.relicGuardians[WHO] and not b:GetAttribute("Entrusted"))
	check("an ordinary player cannot give it", A.Run(c, "give", WHO, 9003) == false and A.Run(c, "give", WHO, 9002) == false and not dc.entrusted[WHO] and not db.entrusted[WHO])
	check("nobody gives it to the owner", adm("give", WHO) ~= true) check("no other guardian goes this way", A.Run(me, "give", "reaper", 9002) == false and next(db.entrusted) == nil)
	check("unlock and try do not reach others", A.Run(me, "unlock", WHO, 9002) == false and A.Run(me, "try", WHO, 9002) == false)
	-- through the real panel
	local PG = me.PlayerGui State.Emit("OpenMenu", "Admin") Sim.run(1)
	local panel = PG:FindFirstChild("Admin", true) local function find(n) local r = panel:FindFirstChild(n, true) return r end
	local function text() local t = "" for _, d in find("Unlock"):GetDescendants() do if d:IsA("TextLabel") then t = d.Text end end if t == "" then t = find("Unlock").Text end return t end
	Sim.click(find(WHO)) Sim.run(0.4) check("for yourself it is yours", text() == "OWNED", text())
	for _ = 1, 4 do local t = "" for _, d in find("Target"):GetDescendants() do if d:IsA("TextLabel") then t = d.Text end end if t == "" then t = find("Target").Text end if string.find(t, "Bee") then break end Sim.click(find("Target")) Sim.run(0.4) end
	check("for another player: GIVE", text() == "GIVE", text())
	Sim.click(find("Unlock")) Sim.run(0.5) check("  one tap only asks", text() == "SURE? TAP AGAIN" and not db.entrusted[WHO], text())
	Sim.run(5) check("  and forgets", text() == "GIVE" and not db.entrusted[WHO], text())
	Sim.click(find("Unlock")) Sim.run(0.4) Sim.click(find("Unlock")) Sim.run(1)
	check("  two taps give it", db.entrusted[WHO] == me.UserId and db.relicGuardians[WHO] == true and db.guardian == WHO and b:GetAttribute("Entrusted") == true, db.guardian) check("  the button now takes back", text() == "TAKE BACK", text())
	check("it stays theirs at the next visit", (function() db.relicGuardians[WHO] = nil A.Crown(b, db) return db.relicGuardians[WHO] == true end)())
	check("they are not its owner", b:GetAttribute("Owner") == nil and A.IsOwner(b) == false) check("they cannot hand it on", A.Run(b, "give", WHO, 9003) == false and not dc.entrusted[WHO])
	check("they can put it away and take it up", (function() local Shop = require(root.Services.ShopService) return Shop.EquipGuardian(b, "monk") == true and Shop.EquipGuardian(b, WHO) == true end)()) Sim.run(1)
	-- it fights for them: strike, technique, ultimate
	A.Run(me, "dummies", nil, 9002) A.Run(me, "chi", "1000000", 9002) Sim.run(1) local R, V = Sim.remotes.Combat, Vector3.new(0, 0, -1) A.Run(me, "noCooldown", nil, 9002) Sim.run(0.5) State.Emit("CloseMenu") Sim.run(0.5)
	for f = 1, 5 do
		A.Run(me, "stage", tostring(f), 9002) Sim.run(0.6) local k = Sim.kinds local t0, s0, u0 = k.Tech or 0, k.Swing or 0, k.Ult or 0
		for n = 1, M.Steps(WHO, f) do R.OnServerEvent:Fire(b, "M1", V, n) Sim.run(0.7) end
		local n = 0 for _, slot in ipairs(C.TechSlots) do if VK.Skills[f][slot] then n += 1 R.OnServerEvent:Fire(b, slot, V, Vector3.new(8, 0, 0)) Sim.run(VK.Skills[f][slot].charge + VK.Skills[f][slot].time + 0.8) end end
		A.Run(me, "fillUlt", nil, 9002) R.OnServerEvent:Fire(b, "R", V) Sim.run(VK.Ults[f].time + 2)
		check("evolution " .. f .. " of theirs is seen by you", (k.Swing or 0) - s0 >= 3 and (k.Tech or 0) - t0 == n and (k.Ult or 0) - u0 == 1, string.format("strikes %d techniques %d of %d ultimates %d", (k.Swing or 0) - s0, (k.Tech or 0) - t0, n, (k.Ult or 0) - u0))
		check("  your camera stays yours", workspace.CurrentCamera.CameraType ~= Enum.CameraType.Scriptable and not State.casting, tostring(workspace.CurrentCamera.CameraType))
	end
	State.Emit("OpenMenu", "Admin") Sim.run(1)
	Sim.click(find("Unlock")) Sim.run(0.4) Sim.click(find("Unlock")) Sim.run(1)
	check("two taps take it back", db.entrusted[WHO] == nil and db.relicGuardians[WHO] == nil and db.guardian ~= WHO and b:GetAttribute("Entrusted") == nil, db.guardian)
	check("and it is gone for them", require(root.Services.ShopService).EquipGuardian(b, WHO) ~= true) Sim.leave(b) Sim.leave(c) Sim.run(1)
elseif what == "rise" then
	-- the film of every evolution: it plays, it ends, and it leaves nothing behind
	adm("try", WHO) Sim.run(0.5) adm("dummies") Sim.run(0.5)
	local PG, L = me.PlayerGui, game:GetService("Lighting")
	local function busy() local n = 0 for _, d in workspace.Map:GetDescendants() do if d:IsA("BasePart") then local ok, v = pcall(function() return d.LocalTransparencyModifier end) if ok and v ~= 0 then n += 1 end end end return n end
	local Rise = require(root.Client[WHO == "salvation" and "SalvRise" or BIG .. "Rise"])
	-- pets and name tags have no place in a film
	me:SetAttribute("Summons", "drakeling") Sim.run(0.5)
	local Enemies = require(root.Client.Enemies)
	local function tags() local n = 0 for _, e in Enemies.list do if e.gui and e.gui.Enabled then n += 1 end end return n end
	local function pets() local n = 0 for _, d in workspace:GetDescendants() do if d:IsA("BasePart") and d.Transparency < 0.9 and d:FindFirstAncestor("drakeling") then n += 1 end end return n end
	local seen = pets() check("a pet and name tags to begin with", seen > 0 and tags() > 0, seen .. " " .. tags())
	for n = tonumber(SimArgs[3]) or (Rise.First and 1 or 2), tonumber(SimArgs[4]) or 5 do
		adm("stage", tostring(n)) Sim.run(0.8) me:SetAttribute("Summons", "") me:SetAttribute("Summons", "drakeling") Sim.run(0.3) seen = pets() check("evolution " .. n .. ": the pet is there first", seen > 0) local look, at = L.Brightness, me.Character:GetPivot().Position
		State.Emit("Evolve", WHO, n) State.Emit("Evolve", WHO, n) Sim.run(0.8)
		check("evolution " .. n .. " is a film", State.casting == true and workspace.CurrentCamera.CameraType == Enum.CameraType.Scriptable and busy() > 0)
		check("  no pet and no name tag in it", pets() == 0 and tags() == 0, pets() .. " " .. tags())
		local words, spent = {}, 0 while spent < Rise.Time[n] - 1.2 do Sim.run(0.2) spent += 0.2 for _, d in PG:GetDescendants() do if d:IsA("TextLabel") and d.Visible then words[d.Text] = true end end end
		local all = words[VK.Forms[n].title] and (VK.News ~= nil or words[VK.Ults[n].name]) if VK.News then for _, t in VK.News[n] do all = all and words[t[2]] end else for _, t in VK.Skills[n] do all = all and words[t.name] end end check("  it names all that is new", all)
		Sim.run(Rise.Time[n] - 0.8 - spent + 1.6)
		check("  and is over, once", not State.casting and workspace.CurrentCamera.CameraType == Enum.CameraType.Custom and busy() == 0 and PG:FindFirstChild("Rise") == nil and math.abs(L.Brightness - look) < 0.05, string.format("casting %s, hidden %d, light %.2f > %.2f", tostring(State.casting), busy(), look, L.Brightness))
		check("  the caster stands where it stood and can walk", (me.Character:GetPivot().Position - at).Magnitude < 3 and me.Character.Humanoid.WalkSpeed > 0) check("  the pet and the tags are back", pets() == seen and tags() > 0, pets() .. " " .. tags()) Sim.run(5.5)
	end
	-- without camera work there is the page instead
	State.data.settings.ultCam = false State.Emit("Evolve", WHO, 3) Sim.run(1) check("no camera work wanted: the page", not State.casting) Sim.run(9)
else
	local a, b = tonumber(SimArgs[3] or 1), tonumber(SimArgs[4] or 5)
	Sim.home = CFrame.new(0, me.Character:GetPivot().Position.Y, 44) * CFrame.Angles(0, math.pi, 0) me.Character:PivotTo(Sim.home)
	adm("noCooldown") Sim.run(0.5) adm("dummies") Sim.run(0.5) adm("try", WHO) Sim.run(0.5)
	local Stage, plus = require(root.Services.StageService), 1 + F.passive(mine(), "ult")
	local function solid() for _, e in pairs(Stage.RunOf(me).enemies) do e.hp, e.max = 1e15, 1e15 end end -- dummies that outlive a god
	for form = a, b do
		adm("stage", tostring(form)) Sim.run(0.8)
		local def = Cos.GuardianDef(me) check("form " .. form .. " is its own figure", def.look == WHO .. form and Cos.Stage(me) == form, tostring(def.look))
		-- the combo
		me.Character:PivotTo(Sim.home) solid() reset() Sim.run(1) local steps = M.Steps(WHO, form)
		for n = 1, steps do local w = M.Strike(WHO, form, n, C.Strike.cooldown) Sim.mouse() Sim.run(0.05) Sim.mouse(true) Sim.run(math.max(0.05, w.cd - 0.02)) end
		Sim.run(1.2) check("  all " .. steps .. " strikes land", tally("M1") >= steps, tally("M1"))
		-- the techniques of this form, and the locked ones
		for _, slot in ipairs(C.TechSlots) do
			me.Character:PivotTo(Sim.home) solid() reset() Sim.run(1.4) local t = VK.Skills[form][slot]
			if t and t.heal then me.Character.Humanoid.Health = me.Character.Humanoid.MaxHealth * 0.3 end
			key(slot) Sim.run((t and t.charge + t.time or 1) + 1)
			local n = tally("Tech")
			if t then
				local by, best = {}, 0 for _, h in ipairs(Sim.lastHits) do if h[1] == "Tech" then for _, x in ipairs(h[2]) do by[x.id] = (by[x.id] or 0) + x.dmg / (x.crit and C.Crit.mult or 1) end end end
				for _, v in pairs(by) do best = math.max(best, v) end local ratio = best / (math.max(1, State.data.chi) * t.factor * plus)
				check("  " .. slot .. " " .. t.name, n > 0 and ratio > 0.6 and ratio < 1.6, string.format("hits %d best/expected %.2f", n, ratio))
				if t.heal then check("    and gives life back", me.Character.Humanoid.Health > me.Character.Humanoid.MaxHealth * 0.5, me.Character.Humanoid.Health / me.Character.Humanoid.MaxHealth) end
			else
				check("  " .. slot .. " sleeps in this form", n == 0, n)
			end
		end
		-- the ultimate
		me.Character:PivotTo(Sim.home) adm("fillUlt") Sim.run(0.6) solid() reset() local L = game:GetService("Lighting") local look = L.Brightness
		key("R") Sim.run(VK.Ults[form].time + 2.4) local by, best = {}, 0
		for _, h in ipairs(Sim.lastHits) do if h[1] == "R" then for _, x in ipairs(h[2]) do by[x.id] = (by[x.id] or 0) + x.dmg / (x.crit and C.Crit.mult or 1) end end end
		for _, v in pairs(by) do best = math.max(best, v) end local ratio = best / (math.max(1, State.data.chi) * F.ultFactor(def) * plus)
		check("  R " .. VK.Ults[form].name, ratio > 0.6 and ratio < 1.6 and math.abs(L.Brightness - look) < 0.05, string.format("best/expected %.2f, light %.2f > %.2f", ratio, look, L.Brightness))
		check("  the camera is given back", workspace.CurrentCamera.CameraType == Enum.CameraType.Custom and not State.casting)
	end
	dbg("protect")
end
finish(WHO)
