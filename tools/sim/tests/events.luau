-- events an admin starts for every server (the simulator keeps numbers in attributes as 32-bit floats: 64 seconds of play)
local Ab, Abuse, Live, Prog = require(root.Services.AbuseService), require(root.Shared.Abuse), require(root.Services.LiveService), require(root.Services.ProgressionService)
local Menus = require(root.Client.Menus)
local d = Data.Get(me) d.bestStage, d.level = 12, 200 Sim.run(0.5)
local fx = {} Sim.remotes.Fx.OnClientEvent:Connect(function(k, ...) fx[k] = (fx[k] or 0) + 1 end)
local before = Prog.GetBreakdown(me, d).total local coins = Live.Event().coins or 1
check("an admin starts one", adm("event", "chi:5") ~= false and workspace:GetAttribute("Abuse_chi") ~= nil) Sim.run(0.5) check("  told", fx.Abuse == 1) check("  x3 Chi", math.abs(Prog.GetBreakdown(me, d).total / before - 3) < 1e-6)
check("  longer, not twice", adm("event", "chi:10") ~= false and fx.Abuse == 1 and workspace:GetAttribute("Abuse_chi") >= Sim.os.time() + 526, fx.Abuse, (workspace:GetAttribute("Abuse_chi") or 0) - Sim.os.time())
check("junk", adm("event", "chi:7") == false and adm("event", "zzz:5") == false and adm("event", 5) == false and adm("event") == false and adm("event", "ores:0") == false)
check("coins on top of the week", adm("event", "coins:5") ~= false and math.abs((Live.Event().coins or 1) / coins - 2) < 1e-6, Live.Event().coins) check("a third", adm("event", "gifts:5") ~= false) check("  no fourth", adm("event", "ores:5") == false)
local function sum() local n = d.dust for _, v in pairs(d.flasks) do n += v end for _, v in pairs(d.mats) do n += v end return n end
local s = sum() Sim.run(8) check("the first gift comes soon", fx.Rain == 1 and sum() > s, fx.Rain) Sim.run(61) check("  one a minute", fx.Rain == 2, fx.Rain)
check("stopped", adm("event", "chi:0") ~= false and workspace:GetAttribute("Abuse_chi") == nil and math.abs(Prog.GetBreakdown(me, d).total / before - 1) < 0.5) adm("event", "gifts:0")
-- the others: only what is known, never longer than allowed
Ab.Hear({ id = "ores", ends = Sim.os.time() + 1e9, by = "x" }) check("another server", workspace:GetAttribute("Abuse_ores") <= Sim.os.time() + 1864 and Ab.Factor("mats") == 2 and Ab.Factor("veins") == 3, (workspace:GetAttribute("Abuse_ores") or 0) - Sim.os.time(), Ab.Factor("mats"), Ab.Factor("veins")) for _, x in ipairs({ 5, "x", { id = "zzz", ends = 9e9 }, { id = "chi", ends = 0 / 0 }, { id = "chi" }, { id = {}, ends = 1 } }) do Ab.Hear(x) end check("  junk", workspace:GetAttribute("Abuse_chi") == nil and workspace:GetAttribute("Abuse_zzz") == nil)
Ab.Hear({ id = "ores", ends = 0 }) check("  and its end", Ab.Factor("mats") == 1) Sim.skip(400) Sim.run(1.5) check("over by itself", workspace:GetAttribute("Abuse_coins") == nil and not Ab.Active() and (Live.Event().coins or 1) == (require(root.Shared.Live).Event(Sim.os.time()).coins or 1))
for _, e in ipairs(Abuse.List) do adm("event", e.id .. ":5") Sim.run(1.2) adm("event", e.id .. ":0") Sim.run(0.4) end
Menus.Open("Admin") Sim.run(0.4) Menus.current.pick(7) Sim.run(0.5) Menus.Close()
dbg("demote") check("nobody else can", adm("event", "chi:5") == false and workspace:GetAttribute("Abuse_chi") == nil)
finish("events")
