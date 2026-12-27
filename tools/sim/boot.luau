local Sim = require(game:GetService("ServerStorage").SimRun.Sim)
if not Sim.booted then
	Sim.booted = true
	Sim.snapshot()
	Sim.me = Sim.make("Tester", 7001)
	Sim.Players.LocalPlayer = Sim.me
	Sim.task.spawn(function() require(game:GetService("ServerStorage").SimRun.Main) end)
	Sim.join(Sim.me, Vector3.new(0, 4, 30))
	Sim.run(0.5)
	if SimArgs and table.find(SimArgs, "touch") then
		-- a phone: no keyboard, and Roblox's own jump button at its usual place
		local U = Sim.UIS U.TouchEnabled, U.KeyboardEnabled, U.MouseEnabled = true, false, false
		if Enum.PreferredInput then U.PreferredInput = Enum.PreferredInput.Touch end
		if Host then
			local tg = Instance.new("ScreenGui") tg.Name = "TouchGui" local fr = Instance.new("Frame") fr.Name = "TouchControlFrame" fr.Parent = tg local j = Instance.new("ImageButton") j.Name = "JumpButton" j.Parent = fr
			local small = math.min(Host.VP.X, Host.VP.Y) <= 500 local s = small and 70 or 120
			Host.side(j).absSize = Vector2.new(s, s) Host.side(j).absPos = small and Vector2.new(Host.VP.X - 95, Host.VP.Y - 90) or Vector2.new(Host.VP.X - 170, Host.VP.Y - 210) tg.Parent = Sim.me.PlayerGui
		end
	end
	if not (SimArgs and table.find(SimArgs, "intro")) then workspace:SetAttribute("NoIntro", true) end -- (the film of a new player has tests of its own)
	if SimArgs and table.find(SimArgs, "old") then local d = require(game:GetService("ServerStorage").SimRun.Services.DataService).Get(Sim.me) d.bestStage, d.tutorial, d.coins = 3, 6, 20 end -- somebody who has played before there was a tutorial
	if not (SimArgs and table.find(SimArgs, "noclient")) then Sim.task.spawn(function() require(game:GetService("ServerStorage").SimRun.ClientMain) end) end
	Sim.run(2.5)
end
