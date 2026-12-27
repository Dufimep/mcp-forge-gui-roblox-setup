-- Forgotten Salvation: the bar in two halves, Time Over, the greater ultimate, Second Chance, the fourth skill, the buttons
-- that only he brings. args: rules | fight | chance | seen
local what = SimArgs[2] or "rules"
local M, O, U = require(root.Shared.Moves), require(root.Services.OverService), require(root.Services.UltService)
local V = require(root.Shared.Salvation) local def, undo = V.Over, V.Undo
local State, Combat, Fx2 = require(root.Client.State), require(root.Client.Combat), require(root.Client.OverFx)
local function sec() return (me:GetAttribute("OverUntil") or 0) - Sim.time() end
local function fire(a, v) Sim.remotes.Combat.OnServerEvent:Fire(me, a or "X", v or Vector3.new(0, 0, -1)) Sim.run(0.1) end
local function bar(n) U.Set(me, n) Sim.run(0.15) end
Sim.home = CFrame.new(0, me.Character:GetPivot().Position.Y, 44) * CFrame.Angles(0, math.pi, 0) me.Character:PivotTo(Sim.home)
adm("chi", "1000000") Sim.run(0.8)
local PG = me.PlayerGui local function btn(n) return PG:FindFirstChild("Skill_" .. n, true) end
if what == "rules" then
	adm("try", "caldrith") Sim.run(0.8) check("another guardian has no Time Over and none of his buttons", M.Over("caldrith") == nil and not btn("G").Visible and not btn("P").Visible and not btn("N").Visible)
	bar(60) fire("R") check("  and half a bar buys him nothing", me:GetAttribute("Ult") == 60 and not U.IsCasting(me), me:GetAttribute("Ult"))
	bar(100) fire("X") Sim.run(0.5) check("  X is his own thing", not O.Is(me)) require(root.Services.WrathService).Reset(me)
	adm("try", "salvation") Sim.run(1)
	for form = tonumber(SimArgs[3]) or 1, tonumber(SimArgs[4]) or 5 do
		adm("stage", tostring(form)) Sim.run(0.6) O.Reset(me) local hum = me.Character.Humanoid local walk = hum.WalkSpeed
		check("form " .. form .. ": Time Over has its button, the fourth skill from form 2, the second passive from form 3", btn("X").Visible and M.Skill("salvation", form, "G", false) == (form >= 2 and "sv_second" .. form or false) and (M.Undo("salvation", form) ~= nil) == (form >= 3), tostring(M.Skill("salvation", form, "G", false)))
		bar(99) fire() check("  not before the bar is full", not O.Is(me) and me:GetAttribute("Ult") == 99) Sim.key("X") Sim.run(0.2) check("  nor by the key", not O.Is(me))
		bar(100) Sim.key("X") Sim.run(0.3) check("  a full bar begins it", O.Is(me) and math.abs(sec() - def.seconds[form]) < 0.6 and me:GetAttribute("Ult") == 0, sec())
		check("  damage, pace, protection, speed", math.abs(O.Damage(me) - def.damage[form]) < 1e-6 and O.Pace(me) == def.pace and M.Pace(me) == def.pace and O.Taken(me) == def.taken and hum.WalkSpeed == walk + def.speed, hum.WalkSpeed - walk)
		check("  the three skills are other ones", M.Skill("salvation", form, "E", true) == "sv_reality" .. form and M.Skill("salvation", form, "Q", true) == "sv_over" .. form and M.Skill("salvation", form, "T", true) == "sv_ourselves" .. form)
		local ends = me:GetAttribute("OverUntil") bar(100) fire() check("  asking again does not make it longer", me:GetAttribute("OverUntil") == ends and me:GetAttribute("Ult") == 100) bar(0)
		check("  no change of form in the middle of it", req("SetForm", "salvation", 1) ~= true)
		Sim.run(def.seconds[form] + 0.5) check("  it ends, and everything is as before", not O.Is(me) and O.Damage(me) == 1 and M.Pace(me) == 1 and hum.WalkSpeed == walk and not Fx2.Active(me), hum.WalkSpeed - walk)
	end
	if SimArgs[4] and SimArgs[4] ~= "5" then return finish("over") end
	bar(100) fire() Sim.run(0.5) check("on once more", O.Is(me)) adm("try", "monk") Sim.run(1.2) check("he is put away: it is over at once", not O.Is(me) and me:GetAttribute("OverUntil") == nil and not Fx2.Active(me))
	adm("try", "salvation") Sim.run(0.8) bar(100) fire() Sim.run(0.5) check("and again", O.Is(me)) Sim.spawnChar(me, Vector3.new(0, 4, 30)) Sim.run(1.5) check("a new body: it does not come along", not O.Is(me) and me:GetAttribute("OverUntil") == nil and not Fx2.Active(me))
	for _, v in ipairs({ 0 / 0, "x", false, {}, Vector3.new(1e9, 0, 0), Vector3.zero }) do bar(0) Sim.remotes.Combat.OnServerEvent:Fire(me, "X", v) Sim.remotes.Combat.OnServerEvent:Fire(me, "G", v, v) end Sim.run(0.3) check("nonsense starts nothing", not O.Is(me))
	for _, a in ipairs({ "P", "N", "GG", 7, {} }) do pcall(function() Sim.remotes.Combat.OnServerEvent:Fire(me, a, Vector3.new(0, 0, -1)) end) end Sim.run(0.2) check("the buttons that are only signs reach no server", not O.Is(me) and not U.IsCasting(me))
	-- the button that changes his form
	local d = Data.Get(me) 
	req("Admin", "unlock", "salvation") Sim.run(0.3) d.relicGuardians.salvation = true d.awaken.salvation = 4 d.form.salvation = nil local ok = req("EquipGuardian", "salvation") Sim.run(0.5) require(root.Services.UltService).EndBeast(me) req("SetForm", "salvation", F.stage(4)) require(root.Services.SyncService).MarkDirty(me) Sim.run(1.5) say("held " .. tostring(d.guardian) .. " " .. tostring(ok) .. " stage " .. tostring(me:GetAttribute("GuardianStage")))
	local Hud = require(root.Client.Hud) local seen = { me:GetAttribute("GuardianStage") } for _ = 1, 3 do Sim.go(function() Hud.ui.changeForm() end, 1) Sim.run(1) table.insert(seen, me:GetAttribute("GuardianStage")) end check("the button goes through the forms he has reached, and no further", seen[1] == F.stage(4) and seen[2] == 1 and seen[3] == 2 and seen[4] == F.stage(4), table.concat(seen, " "))
elseif what == "fight" then
	adm("try", "salvation") Sim.run(0.6) adm("noCooldown") Sim.run(0.3) for _ = 1, 3 do if me:GetAttribute("Dummies") then break end adm("dummies") Sim.run(0.6) end adm("noCooldown") Sim.run(0.2)
	local Stage = require(root.Services.StageService) local function solid() for _, e in pairs(Stage.RunOf(me).enemies) do e.hp, e.max = 1e15, 1e15 end end
	local plus = 1 + F.passive(Data.Get(me), "ult") local L = game:GetService("Lighting")
	local function best(kind, id) local by, b = {}, 0 for _, h in ipairs(Sim.lastHits) do if h[1] == kind and (id == nil or h[4] == nil or h[4] == id or true) then for _, x in ipairs(h[2]) do by[x.id] = (by[x.id] or 0) + x.dmg / (x.crit and C.Crit.mult or 1) end end end for _, v in pairs(by) do b = math.max(b, v) end return b end
	for _, form in ipairs(tonumber(SimArgs[3]) and { tonumber(SimArgs[3]) } or { 1, 3, 5 }) do
		adm("stage", tostring(form)) Sim.run(0.8) O.Reset(me) me.Character:PivotTo(Sim.home) Sim.run(0.5)
		if form >= 2 then local t = V.Skills[form].G solid() reset() me.Character.Humanoid.Health = me.Character.Humanoid.MaxHealth * 0.3 key("One") Sim.run(t.charge + t.time + 1) check("form " .. form .. ": " .. t.name .. " hits and heals", tally("Tech") > 0 and me.Character.Humanoid.Health > me.Character.Humanoid.MaxHealth * 0.5, tally("Tech")) end
		-- half a bar: the small ultimate, and the other half stays
		me.Character:PivotTo(Sim.home) solid() reset() bar(70) key("R") Sim.run(0.3) check("form " .. form .. ": half a bar buys " .. V.Ults[form].name, U.IsCasting(me) and math.abs(me:GetAttribute("Ult") - 20) < 0.5, me:GetAttribute("Ult")) Sim.run(V.Ults[form].time + 2.2)
		local low = best("R") Sim.run(1)
		-- Time Over: other skills, and the greater ultimate, which ends it
		for _, slot in ipairs({ "E", "Q", "T" }) do
			local t = V.Skills2[form][slot] O.Reset(me) me.Character:PivotTo(Sim.home) bar(100) Sim.key("X") Sim.run(1.6) solid() reset() me.Character:PivotTo(Sim.home) key(slot) Sim.run(t.charge + t.time + 1)
			local r = best("Tech") / (math.max(1, State.data.chi) * t.factor * def.damage[form] * plus) check("  " .. slot .. " " .. t.name, tally("Tech") > 0 and r > 0.55 and r < 1.7, string.format("hits %d best/expected %.2f", tally("Tech"), r))
		end
		O.Reset(me) Sim.run(0.5) me.Character:PivotTo(Sim.home) local look = L.Brightness bar(100) Sim.key("X") Sim.run(2.2) solid() reset() me.Character:PivotTo(Sim.home) key("R") Sim.run(0.4) check("  in it R is " .. V.Ults2[form].name .. " and takes the rest of it", U.IsCasting(me) and not O.Is(me)) Sim.run(V.Ults2[form].time + 2.6)
		local high = best("R") check("  and that is worth more than the small one", high > low * 1.4, string.format("%.2f times", high / math.max(1, low)))
		check("  the camera and the light are given back", workspace.CurrentCamera.CameraType == Enum.CameraType.Custom and not State.casting and math.abs(L.Brightness - look) < 0.05, L.Brightness - look)
	end
	dbg("protect")
elseif what == "chance" then
	local G, Stage = require(root.Services.CombatService), require(root.Services.StageService) adm("try", "salvation") Sim.run(0.6) local hum = me.Character.Humanoid
	adm("stage", "2") Sim.run(0.6) check("not before form 3", O.Undo(me, 1e9) == false) adm("stage", "3") Sim.run(0.6)
	check("not for a blow he survives", O.Undo(me, hum.MaxHealth * 0.2) == false) hum.Health = hum.MaxHealth * 0.2 local told = 0 State.On("Undo", function() told += 1 end)
	check("the blow that would fell him never happened", O.Undo(me, 1e9) == true and hum.Health >= hum.MaxHealth * undo.heal - 1, hum.Health / hum.MaxHealth) Sim.run(0.6) check("  and he is told", told == 1, told)
	check("  once, then it rests", O.Undo(me, 1e9) == false and Combat.Left("P") > undo.cooldown - 4, Combat.Left("P")) check("  a new form or another guardian does not wake it sooner", (function() adm("try", "monk") Sim.run(0.5) adm("try", "salvation") Sim.run(0.5) adm("stage", "4") Sim.run(0.5) return O.Undo(me, 1e9) == false end)())
	Sim.run(undo.cooldown) check("after its rest it is there again", O.Undo(me, 1e9) == true)
else
	local b = Sim.make("Bee", 9002) Sim.join(b, Vector3.new(8, 4, 24)) Sim.run(2) local A = require(root.Services.AdminService) A.Revoke(b) A.Crown(b, Data.Get(b)) Sim.run(0.3)
	check("somebody else holds him", A.Run(me, "give", "salvation", 9002) ~= false) Sim.run(1) A.Run(me, "stage", "4", 9002) Sim.run(1.5)
	local function parts() return #workspace.ClientFx:GetDescendants() end local L = game:GetService("Lighting") local look = L.Brightness
	U.Set(b, 100) check("their Time Over", O.Begin(b)) Sim.run(1.6) check("you see it, and your own screen stays as it is", Fx2.Active(b) and not Fx2.Active(me) and math.abs(L.Brightness - look) < 0.05, L.Brightness - look)
	Sim.run(def.seconds[4] + 1) check("and it is over for good", not Fx2.Active(b)) U.Set(b, 100) O.Begin(b) Sim.run(1) Sim.leave(b) Sim.run(1.5) check("they leave in the middle of it", not Fx2.Active(b))
	adm("try", "salvation") Sim.run(1) local first for i = 1, 3 do bar(100) Sim.key("X") Sim.run(def.seconds[5] + 2.5) if i == 1 then first = parts() end end check("nothing piles up", parts() <= first * 1.15 + 40, first .. " > " .. parts())
end
finish("over")
