-- the loading screen frame by frame, for a film: loadfilm <out-dir>
local dump = Host.load("dump")
Sim.task.spawn(function() require(root.First.LoadingScreen) end)
for i = 0, 400 do
	Sim.run(1 / 24, nil, 1 / 24)
	local g = me.PlayerGui:FindFirstChild("Loading") if not g then break end
	Host.write(SimArgs[2] .. "/" .. string.format("%03d", i) .. ".json", { w = Host.VP.X, h = Host.VP.Y, guis = { dump(g) } })
end
finish("loadfilm")
