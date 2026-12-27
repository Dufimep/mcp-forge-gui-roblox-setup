-- a short film of the interface: every picture 1/30 s after the last.  args: out-dir
local OUT = SimArgs[2]
local Menus, State, K = require(root.Client.Menus), require(root.Client.State), require(root.Client.UIKit)
local Hud = require(root.Client.Hud)
local dump = Host.load("dump")
local FPS, n, log = 30, 0, {}
local function snap()
	local g = {} for _, s in ipairs(me.PlayerGui:GetChildren()) do if s:IsA("ScreenGui") and s.Name ~= "TouchGui" and s.Name ~= "Coach" then local d = dump(s) if d then table.insert(g, d) end end end
	Host.write(string.format("%s/f%04d.json", OUT, n), { w = Host.VP.X, h = Host.VP.Y, touch = false, guis = g })
	n += 1
end
local function film(sec, mark) if mark then table.insert(log, n .. " " .. mark) end for _ = 1, math.floor(sec * FPS + 0.5) do Sim.run(1 / FPS) snap() end end
local function find(where, name) for _, d in ipairs(where:GetDescendants()) do if d.Name == name and d:IsA("GuiButton") then return d end end error("no " .. name) end
adm("chi", "1000000") dbg("coins", 250000) dbg("best", 8) Sim.run(1.2) adm("techs") Sim.run(1.5) req("EquipTech", "Q", "flame_dragon") req("EquipTech", "T", "heaven_bolt") req("EquipTech", "E", "spiral_core") Sim.run(2) me.Character:PivotTo(CFrame.new(0, 4, 30)) Sim.run(3)
me:SetAttribute("Admin", nil) me:SetAttribute("Owner", nil)
local d = Data.Get(me) d.tutorial, d.goal, d.bestStage = 5, 0, 8 d.guardianTier, d.guardian, d.awaken.storm = 7, "storm", 12
for i, k in ipairs({ 23, 31, 12, 44, 9, 18, 27, 6, 14, 21, 33, 5, 8, 11 }) do d.mats["o" .. i] = k end for z = 1, 6 do d.mats["m" .. z] = 9 + z * 7 end
require(root.Services.SyncService).MarkDirty(me) Sim.run(6)
if SimArgs[3] ~= "b" then
	film(1.0, "lobby") Menus.Open("All") film(1.7, "menu") Menus.Open("Guardians") film(2.1, "guardians")
	local grid = Menus.windows.Guardians.body:FindFirstChildOfClass("ScrollingFrame")
	for _, i in ipairs({ 5, 4 }) do for _, b in ipairs(grid:GetChildren()) do if b:IsA("TextButton") and b.LayoutOrder == i then Sim.fire(b, "Activated") end end film(1.6, "pick " .. i) end
	Menus.Open("Forge", "bag") film(1.7, "bag") Sim.fire(find(Menus.windows.Forge.body, "o7"), "Activated") film(1.0, "o7") Sim.fire(find(Menus.windows.Forge.body, "m2"), "Activated") film(1.0, "m2")
	Menus.Open("Quests") film(1.4, "quests") Sim.fire(find(Menus.windows.Quests.body, "Weekly"), "Activated") film(1.2, "weekly") Menus.Close() film(1.2, "back")
else
	-- the fight: a foe's plate stands where the picture has its foe
	local gui = K.new("ScreenGui", { Name = "Plate", IgnoreGuiInset = true, DisplayOrder = 0, Parent = me.PlayerGui })
	local at = K.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(118, 30), Position = UDim2.fromOffset(559, 72), AnchorPoint = Vector2.new(0.5, 0), Parent = gui })
	local foe = K.foe(at, "Bamboo Champion", Color3.fromRGB(255, 214, 120), true)
	State.stage = 4 Hud.ui.boss.back.Visible = false Hud.ui.stageL.Text = "" Sim.run(1.5)
	local hum = me.Character:FindFirstChildOfClass("Humanoid")
	local function boss(v) State.Emit("BossBar", "Storm Lord", v * 48200, 48200, "storm") end
	film(0.5, "fight") foe.set(0.72) film(0.35) foe.set(0.5) film(0.35) foe.set(0.31) film(0.7) boss(1) film(1.3, "boss") boss(0.83) film(0.4) hum.Health = 74 film(0.7, "hit") boss(0.64) film(0.35) boss(0.52) film(0.6) hum.Health = 41 film(0.8) boss(0.3) film(0.6) hum.Health = 19 film(1.5, "low") hum.Health = 90 film(0.9, "healed") boss(0.12) film(0.9)
end
Host.write(OUT .. "/log.json", log)
print("frames", n) for _, l in ipairs(log) do print(l) end
