-- automatic graphics: drops the sun shadows on a slow device, keeps everyone grounded, obeys the settings
local Q = require(root.Client.Quality) local L = game:GetService("Lighting") local C = require(root.Shared.Config)
Sim.run(1) local function count() local n = 0 for _ in Q.Blobs do n += 1 end return n end
if SimArgs[2] == "touch" then
	check("a phone starts without sun shadows", State.lite == 1 and L.GlobalShadows == false , State.lite)
	if not L:FindFirstChild("MenuBlur") then local b = Instance.new("BlurEffect") b.Name, b.Size, b.Enabled = "MenuBlur", 0, false b.Parent = L end local M = require(root.Client.Menus) M.Open("Rebirth") Sim.run(0.6, nil, 1 / 60) check("no blur behind a window on a phone", not L.MenuBlur.Enabled and M.current ~= nil) M.Close() Sim.run(0.5, nil, 1 / 60)
	for _ = 1, 3 do Q.Judge(59) end check("three good stretches are not enough", State.lite == 1) Q.Judge(50) for _ = 1, 3 do Q.Judge(59) end check("they must follow one another", State.lite == 1) Q.Judge(59) check("four earn the shadows", State.lite == 0 and L.GlobalShadows )
	M.Open("Rebirth") Sim.run(0.6, nil, 1 / 60) check("and the blur", L.MenuBlur.Enabled and L.MenuBlur.Size > 10) M.Close() Sim.run(0.5, nil, 1 / 60)
	Q.Judge(30) check("too much: down again", State.lite == 1) for _ = 1, 9 do Q.Judge(60) end check("and stays there", State.lite == 1)
	finish("quality touch") return
end
check("starts with everything", State.lite == 0 and L.GlobalShadows == true, State.lite) check("no foot shadows yet", count() == 0)
check("a fast device keeps its shadows", Q.Judge(58) == 0 and L.GlobalShadows == true)
check("a slow one drops them", Q.Judge(22) == 1 and L.GlobalShadows == false, Q.level) Sim.run(0.5)
check("a soft shadow under the feet", count() >= 1, count())
local b = Q.Blobs[me] local hrp = me.Character.HumanoidRootPart
check("on the ground, below the body", b ~= nil and math.abs(b.Position.X - hrp.Position.X) < 1 and b.Position.Y < hrp.Position.Y - 1.5, b and tostring(b.Position) .. " / " .. tostring(hrp.Position))
check("effects stay full", not require(root.Client.Fx).Low())
check("does not climb back", Q.Judge(60) == 1) check("20 fps is not a reason to cut effects", Q.Judge(20) == 1)
req("Setting", "autoGfx", false) Sim.run(0.4) check("switched off: shadows are back", State.lite == 0 and L.GlobalShadows == true, State.lite) Sim.run(0.3) check("foot shadows gone", count() == 0, count())
req("Setting", "autoGfx", true) Sim.run(0.4) check("switched on again", State.lite == 1 and L.GlobalShadows == false)
req("Setting", "lowVfx", true) Sim.run(0.4) check("low effects mode wins", State.lite == 2 and require(root.Client.Fx).Low() == true) check("no grass on a weak device", not workspace:FindFirstChild("Meadow", true))
req("Setting", "lowVfx", false) Sim.run(0.4) check("and off again", State.lite == 1) check("grass is back", workspace:FindFirstChild("Meadow", true) ~= nil and #workspace:FindFirstChild("Meadow", true):GetChildren() > 0)
adm("dummies") Sim.run(1) local want = 0 for _ in require(root.Client.Enemies).list do want += 1 end check("foes stand on a shadow too", count() >= math.min(want, 1) + 1, count() .. " for " .. want)
check("a crawling device gets lighter effects", Q.Judge(9) == 2 and require(root.Client.Fx).Low() == true)
-- a phone: starts light, earns the shadows by running smoothly, loses them for good if they were too much
do Q.level = 1 local ups = {} for _ = 1, 4 do table.insert(ups, Q.Judge(59)) end check("it never climbs again after a fall", ups[4] == 1, table.concat(ups, " ")) end
finish("quality")
