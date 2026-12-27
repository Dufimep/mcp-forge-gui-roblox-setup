-- the loading screen: comes up, shows no old line, holds its shape on every screen, leaves nothing behind.  args: [out-dir]
local OUT = SimArgs[2] ~= "pc" and SimArgs[2]
local dump = OUT and Host.load("dump")
local gui, done
local t0 = Sim.os.clock()
Sim.task.spawn(function() require(root.First.LoadingScreen) done = Sim.os.clock() end)
Sim.run(0.05)
gui = me.PlayerGui:FindFirstChild("Loading")
check("the loading screen is there at once", gui ~= nil)
local function snap(n) if OUT then Host.write(OUT .. "/" .. n .. ".json", { w = Host.VP.X, h = Host.VP.Y, guis = { dump(gui) } }) end end
snap("a") Sim.run(0.5) snap("b") Sim.run(1.2) snap("c") Sim.run(1.2) snap("d")
local text = {}
for _, o in ipairs(gui:GetDescendants()) do if o:IsA("TextLabel") and o.Visible then table.insert(text, o.Text) end end
check("no line under the name", #text <= 1 and not string.find(table.concat(text), "Every Second"), table.concat(text))
local art = nil for _, o in ipairs(gui:GetDescendants()) do if o.Name == "logo" then art = o.Parent.Parent end end
check("the picture keeps its shape", art and art.Size.X.Offset > 100 and art.Size.X.Offset == art.Size.Y.Offset, art and art.Size)
for _ = 1, 160 do if done then break end Sim.run(0.1) end
check("it leaves in time", done and done - t0 < 14, string.format("%.1f s", (done or 0) - t0))
check("nothing of it stays", me.PlayerGui:FindFirstChild("Loading") == nil)
finish("loading")
