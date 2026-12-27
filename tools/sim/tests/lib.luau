local root = game:GetService("ServerStorage").SimRun
local State = require(root.Client.State)
local C = require(root.Shared.Config)
local F = require(root.Shared.Formulas)
local Data = require(root.Services.DataService)
local me = Sim.me
require(root.Shared.Updates).force = SimArgs.event or "bond" -- the same week for every test
local out = {}
local fails = 0
local function say(...) local t = {} for i = 1, select("#", ...) do t[i] = tostring((select(i, ...))) end print(table.concat(t, " ")) end
local function check(name, ok, info)
	if not ok then fails += 1 end
	say(ok and "PASS" or "FAIL", name, info == nil and "" or tostring(info))
end
local function req(...) local a = table.pack(...) return Sim.go(function() return State.Request(table.unpack(a, 1, a.n)) end, 3) end
local function adm(c, v) return req("Admin", c, v) end
local function dbg(c, n) return Sim.debug(c, me, n) end
local function count() return #workspace.ClientFx:GetDescendants() + #workspace.Live:GetDescendants() end
local function key(k, hold) Sim.key(k) Sim.run(hold or 0.1) Sim.key(k, true) end
if not Sim.hook then
	Sim.hook, Sim.home = true, me.Character:GetPivot()
	Sim.lastHits, Sim.toasts, Sim.kinds = {}, {}, {}
	Sim.remotes.Fx.OnClientEvent:Connect(function(k, ...)
		local a = table.pack(...)
		Sim.kinds[k] = (Sim.kinds[k] or 0) + 1
		if k == "Hits" then table.insert(Sim.lastHits, a) elseif k == "Toast" then table.insert(Sim.toasts, a[1]) end
	end)
	Sim.UIS.last = Enum.UserInputType.Touch
end
local function reset() Sim.lastHits, Sim.toasts, Sim.kinds = {}, {}, {} me.Character:PivotTo(Sim.home) end
local function tally(action) local n, rows, sum = 0, 0, 0 for _, h in ipairs(Sim.lastHits) do if not action or h[1] == action then n += 1 for _, x in ipairs(h[2]) do rows += 1 sum += x.dmg end end end return n, rows, sum end
local function finish(name)
	for _, l in ipairs(Sim.report(true)) do fails += 1 say(l) end
	say("== " .. name .. (fails == 0 and " CLEAN" or " PROBLEMS " .. fails) .. string.format("  (frame avg %.1f ms, max %.0f ms)", Sim.frameSum / math.max(1, Sim.frames) * 1000, Sim.frameMax * 1000))
end
