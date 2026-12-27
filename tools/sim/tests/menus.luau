local Menus = require(root.Client.Menus)
dbg("coins", 1e9) dbg("relics", 5000) dbg("rebirths", 5) dbg("best", 6) Sim.run(1.5)
local names = {} for n in pairs(Menus.windows) do table.insert(names, n) end table.sort(names)
say("windows: " .. table.concat(names, ", "))
local function buttons(f) local l = {} for _, d in ipairs(f:GetDescendants()) do if d:IsA("GuiButton") then table.insert(l, d) end end return l end
local shownAll = function(b, top) local p = b while p and p ~= top do if p:IsA("GuiObject") and not p.Visible then return false end p = p.Parent end return true end
local only = SimArgs[2]
-- the pot of the Forging Place stands where the window would be
local function face(w) return w.frame.Visible and w.frame or w.name == "Forge" and me.PlayerGui.ForgeDesk.Enabled and me.PlayerGui.ForgeDesk.Root or w.frame end
local function idle() for _ = 1, 400 do if not State.forging then break end Sim.run(0.25) end end
for _, n in ipairs(names) do
	if not only or string.find(only, n, 1, true) then
	local arg = n == "Scroll" and "bamboo" or nil
	if Menus.current and Menus.current.name ~= n then Menus.Close() Sim.run(0.3) end
	Menus.Open(n, arg) Sim.run(0.4)
	local w, clicked, dead = Menus.windows[n], 0, {}
	check("open " .. n, face(w).Visible and (w.frame.Visible or face(w) ~= w.frame) and Menus.current == w)
	for _, b in ipairs(buttons(face(w))) do
		if b.Parent and shownAll(b, w.frame) and b.Name ~= "Close" then
			if Sim.fire(b, "Activated") then clicked += 1 elseif not Sim.on(b, "InputBegan").list[1] then table.insert(dead, b.Name) end
			Sim.run(0.12)
			idle() if Menus.current ~= w then Menus.Open(n, arg) Sim.run(0.1) end
		end
	end
	-- every tab page as well
	local tabs = {} for _, b in ipairs(buttons(w.frame)) do if w.pick and b.Parent and b.Parent.Parent == w.body and b.Parent:FindFirstChildOfClass("UIListLayout") then table.insert(tabs, b) end end
	for i = 1, #tabs do
		if Menus.current ~= w then Menus.Open(n, arg) Sim.run(0.1) end
		if not pcall(w.pick, i) then break end Sim.run(0.15)
		for _, b in ipairs(buttons(face(w))) do
			if b.Parent and shownAll(b, w.frame) and b.Name ~= "Close" and not table.find(tabs, b) then
				if Sim.fire(b, "Activated") then clicked += 1 end Sim.run(0.09)
				idle() if Menus.current ~= w then Menus.Open(n, arg) w.pick(i) Sim.run(0.1) end
			end
		end
	end
	check("  buttons of " .. n .. (#tabs > 0 and " (" .. #tabs .. " tabs)" or ""), #dead == 0, clicked .. " clicked" .. (#dead > 0 and ", no handler: " .. table.concat(dead, ",") or ""))
	for _, l in ipairs(Sim.report(true)) do fails += 1 say("   ", l) end
	end
end
Sim.run(4)
finish("menus")
