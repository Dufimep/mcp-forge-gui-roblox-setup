local St = require(root.Services.StageService)
local d = Data.Get(me)
local zone = tonumber(SimArgs[2] or 1) local z = C.Zones[zone]
local foes = F.foes(1, z.first + 2) adm("chi", C.Stages[z.first + 2].rec * 6 * math.max(1, foes.hp, foes.lord)) adm("god") if zone > 1 then dbg("best", z.first - 1) end Sim.run(1.2) reset()
local ok, m = req("Travel", zone) check("travel", ok, m) Sim.run(1)
for i = z.first, z.first + 2 do
	local dir = C.StageDir(i) local center = C.StageCenter(i)
	me.Character:PivotTo(CFrame.lookAt(center + Vector3.new(0, 4, 0) - dir * 12, center + Vector3.new(0, 4, 0))) Sim.run(0.6)
	local seen, killed = 0, false
	for _ = 1, 170 do
		local list = St.Targets(me) seen = math.max(seen, #list)
		if #list > 0 then local e = list[1] me.Character:PivotTo(CFrame.new(e.pos.X, center.Y + 4, e.pos.Z + 5)) Sim.mouse() Sim.run(0.35) Sim.mouse(true) else Sim.run(0.3) end
		if State.stage and State.stage.state == "cleared" and State.stage.stage == i then killed = true break end
	end
	check("island " .. i .. " cleared", killed, "most foes at once " .. seen .. " coins " .. d.coins)
	local pad = workspace.Map.Stages["Stage" .. i]:FindFirstChild("Pad")
	if pad and (i == z.first + 2) then me.Character:PivotTo(CFrame.new(pad.Position + Vector3.new(0, 3, 0))) Sim.run(2) end
end
check("best stage", d.bestStage >= z.first + 2, d.bestStage) check("coins earned", d.coins > 0, d.coins)
Sim.run(2) req("Travel", 0) Sim.run(1)
finish("stages " .. zone)
