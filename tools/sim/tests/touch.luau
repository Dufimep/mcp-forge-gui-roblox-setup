-- Can everything that is seen also be touched? A button counts only when no other screen lies over it and takes the tap
-- (a tester's "opening the recipes freezes the game": the smithy lay over the window). touch.luau
local Menus = require(root.Client.Menus) local gui = me.PlayerGui
if SimArgs[2] == "old" then require(root.Client.ForgeScene).Front = function() end end -- as it was: must be found
dbg("coins", 1e9) dbg("relics", 5000) dbg("rebirths", 5) dbg("best", 12) Sim.run(1.5)
local d = Data.Get(me) d.tutorial, d.goal, d.bestStage, d.coins = 8, 8, 12, 5e6
for i = 1, 12 do d.mats["o" .. i] = 60 end for i = 1, 6 do d.mats["c" .. i] = 9 d.mats["m" .. i] = 60 end require(root.Services.SyncService).MarkDirty(me) Sim.run(1)
local function chain(o, top) while o and o ~= top do if o:IsA("GuiObject") and not o.Visible then return false end o = o.Parent end return true end
local function home(o) while o and not o:IsA("ScreenGui") do o = o.Parent end return o end
-- what lies over it: a full-screen thing that takes taps, on a screen that stands higher
local function cover(b) local own = home(b)
	for _, g in ipairs(gui:GetChildren()) do if g:IsA("ScreenGui") and g ~= own and g.Enabled ~= false and g.DisplayOrder > own.DisplayOrder then
		for _, o in ipairs(g:GetDescendants()) do if o:IsA("GuiObject") and (o.Active == true or o:IsA("GuiButton")) and o.Size.X.Scale >= 0.9 and o.Size.Y.Scale >= 0.9 and (o.Parent == g or o.Parent.Name == "Root" or o.Parent.Parent == g) and chain(o, g) then return g.Name .. "." .. o.Name end end end end
	return nil end
local function buttons(f) local l = {} for _, b in ipairs(f:GetDescendants()) do if b:IsA("GuiButton") and chain(b, home(b)) then table.insert(l, b) end end return l end
local function free(name, f) local bad, n = nil, 0 for _, b in ipairs(buttons(f)) do n += 1 bad = bad or cover(b) end check(name .. ": everything can be touched", n > 0 and bad == nil, n .. " buttons" .. (bad and ", under " .. bad or "")) end
local names = {} for n in pairs(Menus.windows) do table.insert(names, n) end table.sort(names)
for _, n in ipairs(names) do local w = Menus.windows[n] if n ~= "Forge" then Menus.Open(n, n == "Scroll" and "bamboo" or nil) Sim.run(0.4) if Menus.current == w and w.frame.Visible then free(n, w.frame) end Menus.Close() Sim.run(0.4) end end
-- from the pot to every page and back, as a thumb does it
local w = Menus.windows.Forge
local function named(top, n) for _, b in ipairs(buttons(top)) do if b.Name == n then return b end end end
for _, page in ipairs({ "Recipes", "Rack", "Brew", "Bag", "Workshop" }) do
	Menus.Open("Forge", "forge") Sim.run(0.8) free("the pot", gui.ForgeDesk)
	local b = named(gui.ForgeDesk, page) check("  its button " .. page, b ~= nil and Sim.click(b)) Sim.run(0.5)
	check("  " .. page .. " stands there", w.frame.Visible and not gui.ForgeDesk.Enabled) free("  " .. page, w.frame)
	w.pick(1) Sim.run(0.5) free("  the pot again", gui.ForgeDesk) named(gui.ForgeDesk, page) Sim.click(named(gui.ForgeDesk, page)) Sim.run(0.4)
	Sim.click(named(w.frame, "Close")) Sim.run(0.9) check("  closed: free to walk", not State.casting and gui:FindFirstChild("Smithy") == nil and not w.frame.Visible) end
-- making a recipe from there: the smithy is in front while it works
Menus.Open("Forge", "forge") Sim.run(0.8) Sim.click(named(gui.ForgeDesk, "Recipes")) Sim.run(0.4) Sim.click(named(w.frame, "w1")) Sim.run(0.3) local fire = named(w.frame, "Fire") check("a recipe can be made", fire ~= nil and Sim.click(fire)) Sim.run(1.2) for _, l in ipairs(Sim.toasts) do say("  toast: " .. tostring(l)) end say("  " .. tostring(fire and fire.Parent.Parent.Name) .. " " .. tostring(State.forging) .. " " .. tostring(State.casting) .. " " .. tostring(w.tab))
check("  the smithy is in front of everything", State.forging and gui.Smithy.DisplayOrder == 40, gui:FindFirstChild("Smithy") and gui.Smithy.DisplayOrder)
for _ = 1, 400 do if not State.forging then break end Sim.run(0.25) end Sim.run(0.6) check("  back at the recipes", Menus.current == w and w.frame.Visible) free("  the recipes again", w.frame) Menus.Close() Sim.run(0.8)
for _, l in ipairs(Sim.report(true)) do fails += 1 say("   ", l) end
finish("touch")
