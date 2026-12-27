local Combat = require(root.Client.Combat)
adm("chi", "1000000") adm("noCooldown") Sim.run(1.2) adm("dummies") adm("techs") Sim.run(1) req("EquipTech", "Q", "blaze_orb") dbg("rebirths", 5) Sim.run(1.2) req("EquipTech", "T", "heaven_bolt") Sim.run(1.5)
local hud = me.PlayerGui.Hud
local touch = { UserInputType = Enum.UserInputType.Touch, UserInputState = Enum.UserInputState.Begin, KeyCode = "none", Position = Vector3.new() }
local found = {}
for _, d in ipairs(hud:GetDescendants()) do if d:IsA("GuiButton") then local s = Sim.on(d, "InputBegan") if #s.list > 0 then table.insert(found, d) end end end
local names = {} for _, d in ipairs(found) do table.insert(names, d.Name) end say("combat buttons: " .. table.concat(names, " "))
do local own = 0 for i = #found, 1, -1 do local n = found[i].Name if n == "Skill_P" or n == "Skill_N" or n == "Skill_G" or n == "P" or n == "N" or n == "G" then if not found[i].Visible then own += 1 end table.remove(found, i) end end check("three more that belong to one guardian, hidden", own == 3, own) end
check("ten combat buttons, Wrath among them but hidden", #found == 10 and hud:FindFirstChild("Skill_X", true) and not hud:FindFirstChild("Skill_X", true).Visible, #found)
for i, d in found do if d.Name == "Skill_X" then table.remove(found, i) break end end -- (its own test: wrath)
for _, btn in ipairs(found) do
	local b = { Name = string.sub(btn.Name, 7) }
	reset() if b.Name == "R" or b.Name == "F" then adm("fillUlt") Sim.run(0.3) end if b.Name == "F" then adm("tryBeast", "fox") Sim.run(1) adm("fillUlt") Sim.run(0.3) end
	Sim.fire(btn, "InputBegan", touch) Sim.run(0.25) local held = me:GetAttribute("Shielding") ~= nil Sim.fire(btn, "InputEnded", touch) Sim.run(b.Name == "F" and 1 or 4)
	local n = tally() local k = "" for x, v in pairs(Sim.kinds) do if x ~= "Gain" and x ~= "Hits" then k ..= x .. ":" .. v .. " " end end
	check("tap " .. b.Name, (b.Name == "V" and held) or n > 0 or (Sim.kinds.Swap or 0) > 0 or (b.Name == "F" and me:GetAttribute("BeastUntil") ~= nil) or b.Name == "Z", "hits " .. n .. " " .. k) Sim.run(b.Name == "F" and 11 or b.Name == "R" and 6 or 1)
end
-- the tenth: only while somebody with a temper stands behind you
adm("try", "caldrith") Sim.run(1.2) do local b = hud:FindFirstChild("Skill_X", true) check("Wrath shows up with the knight", b.Visible) Sim.fire(b, "InputBegan", touch) Sim.run(0.2) Sim.fire(b, "InputEnded", touch) check("  tap X", me:GetAttribute("WrathUntil") ~= nil) end adm("try", "monk") Sim.run(1.5) check("  and goes with him", not hud:FindFirstChild("Skill_X", true).Visible and me:GetAttribute("WrathUntil") == nil)
-- menu hotkeys
local Menus = require(root.Client.Menus)
for k, n in pairs({ B = "Guardians", U = "Awaken", I = "Techniques", P = "Summons", N = "Beasts", M = "Realms", H = "Rebirth", J = "Quests", Y = "Forge", K = "Admin" }) do key(k) Sim.run(0.4) check("key " .. k .. " opens " .. n, Menus.current ~= nil and Menus.current.name == n, Menus.current and Menus.current.name) key("X") Sim.run(0.3) check("  X closes", Menus.current == nil) end
-- dock and side buttons
local clicked, dead = 0, {} for _, d in ipairs(hud:GetDescendants()) do if d:IsA("GuiButton") and not table.find({ "Skill_X", "Skill_N", "Skill_P", "Skill_G" }, d.Name) and not table.find(found, d) then if Sim.fire(d, "Activated") then clicked += 1 else table.insert(dead, d.Name) end Sim.run(0.2) if Menus.current then Menus.Close() Sim.run(0.2) end end end
check("other HUD buttons", #dead == 0, clicked .. " clicked, dead: " .. table.concat(dead, ","))
finish("hud " .. tostring(SimArgs[2] or "pc"))
