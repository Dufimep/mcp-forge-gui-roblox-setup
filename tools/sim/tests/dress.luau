-- every island and arena must have its dressing when you stand on it, and its own light
local Scene = require(root.Client.Scene)
Sim.run(1) dbg("best", 45) adm("god") Sim.run(1.2)
local order = SimArgs[2] == "back" and { 43, 13, 28, 1, 40, 10, 34, 4, 25, 7, 37 } or { 1, 4, 7, 10, 13, 16, 19, 22, 25, 28, 31, 34, 37, 40, 43 }
for _, i in ipairs(order) do
	local ok, why = req("Travel", C.Stages[i].zone) if ok == false then say("  travel", i, why) end Sim.run(1)
	local c = C.StageCenter(i) for _ = 1, 50 do me.Character:PivotTo(CFrame.new(c + Vector3.new(0, 3, 0))) workspace.CurrentCamera.CFrame = CFrame.new(c + Vector3.new(0, 14, 25), c) Sim.run(0.05) end
	local near, nd, on = nil, 1e9, 0 for _, g in ipairs(Scene.groups) do if g.on then on += 1 end local d = (g.at - c).Magnitude if d < nd then near, nd = g, d end end
	local n = 0 for _, p in ipairs(workspace.Map:GetDescendants()) do if p:IsA("MeshPart") and (p.Position - c).Magnitude < 75 then n += 1 end end
	check("island " .. i, near.on and near.box.Parent ~= nil and n > 15 and State.look.name == C.Zones[C.Stages[i].zone].id, string.format("%s d %.0f on %s meshes near %d look %s groups on %d/%d box %d", near.home.Name, nd, tostring(near.on), n, State.look.name, on, #Scene.groups, #near.box:GetChildren()))
end
-- lamps: only the nearest burn, fewer on a phone, and always the one beside you
local function lit() local n, far, dark = 0, 0, 1e9 local pos = me.Character.HumanoidRootPart.Position for _, l in Scene.lamps do local d = (l.at - pos).Magnitude if l.light.Enabled then n += 1 far = math.max(far, d) else dark = math.min(dark, d) end end return n, far, dark end
local was = State.lite State.lite = 0 Sim.run(0.8) local n0 = lit() State.lite = 1 Sim.run(0.8) local n1, far, dark = lit() State.lite = was
check("lamps", #Scene.lamps > 20 and n0 <= 40 and n1 <= 10 and n1 <= n0 and far <= 137 and (n1 == 0 or dark > far - 13), #Scene.lamps .. " in the world, lit " .. n0 .. " / " .. n1)
req("Travel", 0) Sim.run(1.5) State.lite = 1 Sim.run(0.5) local h1, hf, hd = lit() State.lite = was check("  and in the hub", h1 > 0 and h1 <= 10 and hd > hf - 13, h1 .. " lit, farthest " .. math.floor(hf) .. ", nearest dark " .. math.floor(hd))
finish("dress")
