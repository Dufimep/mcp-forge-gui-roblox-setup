-- records places on the map with their light: mapview <out.json> <spot,spot,...>  (tools/map.sh)
local OUT = SimArgs[2]
local ALL = SimArgs[4] == "all" -- everything round the spot, also behind the camera (for films)
local L = game:GetService("Lighting")
local cam = workspace.CurrentCamera
local function r3(x) return math.floor(x * 1000 + 0.5) / 1000 end
local function rgb(c) return { r3(c.R), r3(c.G), r3(c.B) } end
local function v3(v) return { r3(v.X), r3(v.Y), r3(v.Z) } end
local function cf(c) local q = {} for _, v in { c:GetComponents() } do table.insert(q, r3(v)) end return q end
local function get(o, k, d) local ok, v = pcall(function() return o[k] end) if ok and v ~= nil then return v end return d end
local function stage(i, back, up, look) return { stage = i, at = function() local c, d = C.StageCenter(i), C.StageDir and C.StageDir(i) or Vector3.new(0, 0, -1) return c - d * (back or 47) + Vector3.new(5, up or 19, 0), c + d * (look or 30) + Vector3.new(0, 6, 0) end } end
local SPOTS = {
	tut1 = { at = function() return Vector3.new(58, 12, -26), Vector3.new(108, 7, -62) end }, tut2 = { at = function() local a = workspace.Map.Shrine:FindFirstChild("frost") a = a.Pad.Position return a * Vector3.new(0.55, 0, 0.55) + Vector3.new(0, 12, 0), a + Vector3.new(0, 7, 0) end },
	tut3 = { at = function() return Vector3.new(0, 40, -250), Vector3.new(0, 14, -620) end }, tut4 = { at = function() local c = C.StageCenter(45) return c + Vector3.new(0, 26, 92), c + Vector3.new(0, 24, -30) end },
	hub = { at = function() return Vector3.new(0, 34, 150), Vector3.new(0, 12, -20) end },
	hubfar = { at = function() return Vector3.new(120, 90, 210), Vector3.new(0, 0, -30) end },
	top = { at = function() return Vector3.new(0, 560, 1), Vector3.new(0, 0, 0) end },
	arrive = { at = function() return Vector3.new(0, 11, 92), Vector3.new(0, 9, 0) end },
	real = { at = function() return Vector3.new(0, 9.5, 94), Vector3.new(0, 6, 60) end },
	walk = { at = function() return Vector3.new(7, 9.5, 92), Vector3.new(0, 4.4, 72) end }, lawn = { at = function() return Vector3.new(70, 10, 92), Vector3.new(100, 4, 66) end },
	west = { at = function() return Vector3.new(10, 26, 40), Vector3.new(-110, 4, 10) end },
	nw = { at = function() return Vector3.new(-30, 34, -92), Vector3.new(-82, 5, -190) end },
	ne = { at = function() return Vector3.new(30, 34, -80), Vector3.new(112, 5, -160) end },
	se = { at = function() return Vector3.new(26, 34, 70), Vector3.new(110, 3, 160) end },
	sw = { at = function() return Vector3.new(-6, 34, 84), Vector3.new(-90, 3, 170) end },
	south = { at = function() return Vector3.new(0, 26, 120), Vector3.new(0, 7, 220) end },
	east = { at = function() return Vector3.new(60, 40, 0), Vector3.new(190, 2, 0) end },
	camp = { at = function() return Vector3.new(-14, 15, 74), Vector3.new(-40, 3, 116) end },
	gate = { at = function() return Vector3.new(-62, 16, 62), Vector3.new(-117, 12, 109) end },
	garden = { at = function() return Vector3.new(-92, 20, -36), Vector3.new(-145, 5, -77) end },
	forge = { at = function() return Vector3.new(104, 13, -108), Vector3.new(149, 9, -154) end }, forgein = { at = function() return Vector3.new(132, 9, -137), Vector3.new(152, 6, -157) end }, forgetop = { at = function() return Vector3.new(90, 60, -90), Vector3.new(150, 6, -155) end },
	scrolls = { at = function() return Vector3.new(30, 26, 70), Vector3.new(74, 5, 140) end },
	fightb = stage(1, 30, 12, 6), fighte = stage(4, 30, 12, 6), fightf = stage(16, 30, 12, 6), fightm = stage(10, 30, 12, 6),
	bamboo = stage(1), ember = stage(4), storm = stage(7), moon = stage(10), celestial = stage(13), frost = stage(16), abyss = stage(19), dune = stage(22), fungal = stage(25), iron = stage(28), blood = stage(31), prism = stage(34), grave = stage(37), astral = stage(40), void = stage(43),
	titan = { titan = true, at = function() return C.Map.titanCenter + Vector3.new(10, 40, 120), C.Map.titanCenter + Vector3.new(0, 10, 0) end },
	duel = { duel = true, at = function() return C.Duel.arenas[1] + Vector3.new(6, 22, 62), C.Duel.arenas[1] + Vector3.new(0, 4, 0) end },
}
for name, first in pairs({ bamboo = 1, ember = 4, storm = 7, moon = 10, celestial = 13, frost = 16, abyss = 19, dune = 22, fungal = 25, iron = 28, blood = 31, prism = 34, grave = 37, astral = 40, void = 43 }) do
	SPOTS[name .. 2], SPOTS[name .. 3], SPOTS[name .. "far"] = stage(first + 1), stage(first + 2), stage(first + 2, 150, 62, -8)
end
local frames = {}
local draw = Host.load("rec")(SimArgs[4] == "people", ALL)
local function record(name, from, s) say(name, "parts drawn", draw(frames, name, from, s)) end
Sim.run(1) dbg("best", 45) adm("god") Sim.run(1.2)
local done = false
if string.sub(SimArgs[3], 1, 5) == "film:" then -- film:<t,t,...>
	local d = Data.Get(me) d.bestStage = 0 me.Character:PivotTo(CFrame.new(0, 4, 72)) Sim.run(1.5) local clock = 0
	require(root.Client.Intro).Play()
	for t in string.gmatch(string.sub(SimArgs[3], 6), "[^,]+") do
		while clock < tonumber(t) do Sim.run(1 / 30) clock += 1 / 30 end
		record("t" .. t, cam.CFrame.Position, {})
	end
	done = true
elseif string.sub(SimArgs[3], 1, 5) == "isle:" then -- isle:<spot,spot,...>
	local T = require(root.Shared.Tutorial) local I = T.Isle
	local d = Data.Get(me) d.bestStage = 0 req("IsleStart") Sim.run(1) me.Character:PivotTo(CFrame.lookAt(I + Vector3.new(0, 4, 40), I + Vector3.new(0, 4, 0))) Sim.run(2.5)
	local EYES = { arrive = { Vector3.new(6, 13, 62), Vector3.new(0, 3, 0) }, stones = { Vector3.new(8, 13, 24), Vector3.new(42, 3, 2) }, altar = { Vector3.new(8, 12, 18), Vector3.new(-44, 6, -4) }, gate = { Vector3.new(-6, 14, 16), Vector3.new(0, 7, -48) }, top = { Vector3.new(0, 150, 90), Vector3.new(0, 0, 0) }, far = { Vector3.new(120, 60, 190), Vector3.new(0, 0, 0) } }
	for n in string.gmatch(string.sub(SimArgs[3], 6), "[^,]+") do cam.CameraType = Enum.CameraType.Scriptable cam.CFrame = CFrame.lookAt(I + EYES[n][1], I + EYES[n][2]) Sim.run(0.2) cam.CFrame = CFrame.lookAt(I + EYES[n][1], I + EYES[n][2]) record(n, cam.CFrame.Position, {}) end
	done = true
end
local function tough(s) for _, e in pairs(s.stage and require(root.Services.StageService).RunOf(me).enemies or {}) do e.hp, e.max = 1e60, 1e60 end end -- none falls while we film
local fly = string.match(SimArgs[3], "^fly:%w+:(%d+)$") -- fly:<spot>:<frames>, fifteen a second: the camera drifts past, nobody of ours in the picture
for name in string.gmatch(done and "" or fly and string.match(SimArgs[3], "^fly:(%w+)") or SimArgs[3], "[^,]+") do
	local s = SPOTS[name]
	if s.stage then adm("island", s.stage) Sim.run(1) adm("god") end
	State.stage = s.stage and { stage = s.stage, state = "cleared", left = 0, total = 1, wave = 1, waves = 1 } or nil
	me:SetAttribute("InTitan", s.titan) me:SetAttribute("InDuel", s.duel)
	local from, to = s.at()
	cam.CFrame = CFrame.lookAt(from, to)
	me.Character:PivotTo(CFrame.new(to.X, to.Y + 1, to.Z))
	local stand = fly and Vector3.new(from.X, s.stage and 3 or from.Y, from.Z) + (to - from).Unit * Vector3.new(1, 0, 1) * (s.stage and 18 or -60) or to
	for k = 1, 60 do local at = to me.Character:PivotTo(CFrame.new(at.X, at.Y + 1, at.Z)) if fly then tough(s) end Sim.run(0.05) end
	for i = 1, tonumber(fly) or 0 do
		local side, k = (to - from).Unit:Cross(Vector3.yAxis), i / fly
		local at = s.stage and stand + side * (i // 20 % 2 * 76 - 38) or stand -- left and right of the picture by turns, so that they keep running about in it
		me.Character:PivotTo(CFrame.new(at.X, at.Y + 1, at.Z))
		tough(s)
		cam.CFrame = CFrame.lookAt(from + side * (k * 7 - 3.5) + (to - from).Unit * k * 5, to + side * (k * 3 - 1.5)) Sim.run(1 / 15)
		cam.CFrame = CFrame.lookAt(from + side * (k * 7 - 3.5) + (to - from).Unit * k * 5, to + side * (k * 3 - 1.5)) draw(frames, string.format("%s%03d", name, i), from, s)
	end
	if fly then break end
	cam.CFrame = CFrame.lookAt(from, to)
	Sim.run(0.1) cam.CFrame = CFrame.lookAt(from, to)
	record(name, from, s)
end
Host.write(OUT, { frames = frames })
finish("mapview")
