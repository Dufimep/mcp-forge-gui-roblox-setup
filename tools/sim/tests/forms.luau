-- every guardian in every form: its own combo, named strikes that land, its encore; every beast its own moves; the awakening scene. args: first guardian, last
local M = require(root.Shared.Moves) local A, B = tonumber(SimArgs[2] or "1") or 99, tonumber(SimArgs[3] or "20") or 0 if SimArgs[2] == "scene" then A, B = 99, 0 end
local State = require(root.Client.State) local Cos = require(root.Client.Cosmetics) local Menus = require(root.Client.Menus)
Sim.home = CFrame.new(0, me.Character:GetPivot().Position.Y, 44) * CFrame.Angles(0, math.pi, 0) me.Character:PivotTo(Sim.home)
adm("chi", "1000000") adm("noCooldown") Sim.run(1) adm("dummies") Sim.run(0.6)
local seen = {} State.On("Strike", function(m) table.insert(seen, m) end)
local bad = {} local function fault(...) table.insert(bad, table.concat({ ... }, " ")) end
for g = A, B do local def = C.Guardians[g] if not def then break end
	adm("try", def.id) Sim.run(0.5)
	for form = 1, 5 do
		adm("stage", tostring(form)) Sim.run(0.4) me.Character:PivotTo(Sim.home) reset() seen = {}
		local steps = M.Steps(def.id, form) Sim.run(1) -- a new combo
		for n = 1, steps do local w = M.Strike(def.id, form, n, C.Strike.cooldown) Sim.mouse() Sim.run(0.05) Sim.mouse(true) Sim.run(math.max(0.05, w.cd - 0.02)) end
		Sim.run(0.8)
		if Cos.Stage(me) ~= form then fault(def.id, form, "stage", tostring(Cos.Stage(me))) end
		if #seen ~= steps then fault(def.id, form, "strikes", #seen, "of", steps) end
		for n, m in seen do if m.n ~= M.Strike(def.id, form, n, C.Strike.cooldown).n then fault(def.id, form, "step", n, m.n) end end
		if tally("M1") < steps then fault(def.id, form, "hits", tally("M1")) end
	end
end
check("each form: the whole combo in order, every strike lands", #bad == 0, table.concat(bad, "; ")) bad = {}
if A == 1 then
	-- nothing is shared between two guardians
	local names, forms, first = {}, {}, {}
	for _, def in ipairs(C.Guardians) do
		for n = 1, 5 do local s = M.Strike(def.id, 5, n, C.Strike.cooldown).n if names[s] then fault("strike", s) end names[s] = true end
		for n = 1, 5 do local f = M.Form(def.id, n) if forms[f] or f == "" then fault("form", f) end forms[f] = true end
		if first[C.Ults[def.id].name] then fault("ult", C.Ults[def.id].name) end first[C.Ults[def.id].name] = true
		for form = 2, 5 do local function dps(f) local t, k = 0, 0 for n = 1, M.Steps(def.id, f) do local s = M.Strike(def.id, f, n, C.Strike.cooldown) t += s.cd k += s.share end return k / t end if dps(form) <= dps(form - 1) then fault(def.id, "form", form, "is not stronger") end end
	end
	local moves = {} for _, b in ipairs(C.Beasts) do for _, m in ipairs(b.moves) do if moves[m] then fault("beast move", m) end moves[m] = true end end
	check("100 strikes, 100 forms, 20 ultimates and 36 beast moves, no two alike; every form is stronger", #bad == 0, table.concat(bad, "; ")) bad = {}
end
if B >= #C.Guardians then
	-- the encore: only from stage 4, and it lands
	local function ult(form) adm("stage", tostring(form)) Sim.run(0.5) adm("fillUlt") Sim.run(0.3) me.Character:PivotTo(Sim.home) reset() key("R") Sim.run(10) return tally("R") end
	adm("try", "ember") Sim.run(0.5) local a, b = ult(3), ult(5) check("an ascended ultimate lands an encore", a > 0 and b > a, a .. " / " .. b)
	-- strike name on the HUD, and the camera is its own again after a beast
	Menus.Close() Sim.run(0.5) reset() seen = {} Sim.mouse() Sim.run(0.1) Sim.mouse(true) local shown = false for _, o in ipairs(me.PlayerGui:GetDescendants()) do if o:IsA("TextLabel") and seen[1] and o.Text:lower():find(seen[1].n:lower(), 1, true) then shown = true end end check("the strike's name shows", shown, seen[1] and seen[1].n)
	adm("tryBeast", "fox") Sim.run(0.6) adm("fillUlt") Sim.run(0.3) key("F") Sim.run(2) local up = me.Character.Humanoid.CameraOffset.Y Sim.run(12) check("the camera returns after a beast", me.Character.Humanoid.CameraOffset.Magnitude < 0.01, up .. " -> " .. tostring(me.Character.Humanoid.CameraOffset))
end
if SimArgs[2] == "scene" then
	dbg("coins", 1e9) adm("souls", 100) Data.Get(me).bond[Data.Get(me).guardian] = { l = 20, x = 0 } require(root.Services.SyncService).MarkDirty(me) Sim.run(1) local scenes = 0 Menus.Open("Awaken") Sim.run(0.5) local win = Menus.windows.Awaken
	check("the Awaken window shows a living guardian", win.frame:FindFirstChildWhichIsA("WorldModel", true) ~= nil and #win.frame:FindFirstChildWhichIsA("WorldModel", true):GetDescendants() > 3)
	local id = State.data.guardian
	for z = 1, 15 do Data.Get(me).mats["m" .. z] = 900 Data.Get(me).mats["c" .. z] = 90 end
	for _ = 1, 10 do
		req("Awaken", id) local found for _ = 1, 50 do Sim.run(0.05) for _, o in ipairs(me.PlayerGui:GetDescendants()) do if o:IsA("TextLabel") and o.Text:find("^NEW:  ") then found = o.Text end end if found then break end end
		if found then scenes += 1 check("  scene: " .. found, found == "NEW:  " .. M.Stages[scenes + 1].gain) Sim.run(8) end
	end
	check("four new forms, four scenes", scenes == 4 and State.data.awaken[id] == 10, scenes .. " at +" .. tostring(State.data.awaken[id]))
	Sim.run(3) local left = 0 for _, o in ipairs(me.PlayerGui:GetDescendants()) do if o:IsA("TextLabel") and o.Text:find("^NEW:  ") then left += 1 end end check("  and nothing stays behind", left == 0, left)
end
finish("forms")
