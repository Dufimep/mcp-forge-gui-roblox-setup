local Menus = require(root.Client.Menus)
local map = workspace.Map
State.On("Toast", function(x) table.insert(Sim.toasts, x) end)
local function stand(p) me.Character:PivotTo(CFrame.new(p.Position + Vector3.new(0, 3.4, 0))) Sim.run(0.5) end
local function away() me.Character:PivotTo(CFrame.new(0, 4, 30)) Sim.run(0.6) end
for _, d in ipairs({ { map.AwakenArea.Pad, "Awaken" }, { map.Scrolls.bamboo.Pad, "Scroll" }, { map.Scrolls.storm.Pad, "Scroll" }, { map.Scrolls.celestial.Pad, "Scroll" }, { map.Scrolls.abyss.Pad, "Scroll" }, { map.Scrolls.void.Pad, "Scroll" }, { map.Scrolls.FusePad, "Fuse" }, { map.Dojo.Pad, "Techniques" }, { map.EyeShrine.Pad, "Eyes" }, { map.BossArea.RelicPad, "Forge" }, { map.RewardArea.GiftPad, "Gifts" }, { map.RewardArea.RealmPad, "Realms" }, { map.PartyCamp.Pad, "Party" }, { map.SpiritGate.Pad, "Banner" }, { map.DuelCourt.Pad, "Duel" } }) do
	stand(d[1]) check("pad " .. d[1].Parent.Name .. " opens " .. d[2], Menus.current ~= nil and Menus.current.name == d[2], Menus.current and Menus.current.name) away() check("  closes when you leave", Menus.current == nil)
end
stand(map.BossArea.PortalPad) check("portal pad answers", #Sim.toasts > 0, Sim.toasts[1]) away()
-- guardian pads: buy by standing
dbg("coins", 1e6) dbg("best", 1) Sim.run(1.2) local g = C.Guardians[2] stand(map.Shrine[g.id].Pad) Sim.run(1) check("standing on a pad buys the guardian", Data.Get(me).guardianTier == 2 and Data.Get(me).guardian == g.id) away()
-- training zones
dbg("rebirths", 60) Sim.run(1.2)
for _, t in ipairs(C.Training) do
	local z = map.Training[t.id].Zone me.Character:PivotTo(CFrame.new(z.Position + Vector3.new(0, 3, 0))) Sim.run(1.3)
	local c0 = Data.Get(me).chi Sim.run(3) local per = (Data.Get(me).chi - c0) / 3
	say("  training", t.id, string.format("%.4g chi/s", per)) if t.id == "torii" then check("best training is better", per > 0) end
end
away()
-- overlaps between the hub buildings
local boxes = {}
for _, f in ipairs({ "Shrine", "Training", "AwakenArea", "Scrolls", "BossArea", "RewardArea", "Dojo", "EyeShrine", "Boards" }) do
	for _, m in ipairs(map[f]:GetDescendants()) do if m:IsA("Model") and m:FindFirstChild("Root") and m.Name ~= "Display" then local cf, s = m:GetBoundingBox() table.insert(boxes, { n = f .. "/" .. m.Name, p = cf.Position, r = math.min(s.X, s.Z) / 2, m = m }) end end
end
local clash = 0
for i, a in ipairs(boxes) do for j = i + 1, #boxes do local b = boxes[j] local d = (Vector3.new(a.p.X, 0, a.p.Z) - Vector3.new(b.p.X, 0, b.p.Z)).Magnitude if a.m.Parent ~= b.m.Parent and d < (a.r + b.r) * 0.92 then clash += 1 say("  close:", a.n, b.n, string.format("%.0f apart, need %.0f", d, a.r + b.r)) end end end
check("hub buildings do not overlap", clash == 0, #boxes .. " buildings")
local nan = 0 for _, p in ipairs(map:GetDescendants()) do if p:IsA("BasePart") then local v = p.CFrame.Position if v ~= v then nan += 1 end end end check("no broken positions", nan == 0)
finish("world")
