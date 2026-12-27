-- friends: Chi for friends on the server, a newcomer who was invited, who gets paid, abuse, a store that sleeps
local Fr = require(root.Services.FriendService) local Pr = require(root.Services.ProgressionService) local A = require(root.Services.AdminService) local Menus = require(root.Client.Menus) local F = C.Friends local Gate = "GuardianRising_Friends_v1"
local function as(p, ...) local a = table.pack(...) return Sim.go(function() return Sim.remotes.Request.OnServerInvoke(p, table.unpack(a, 1, a.n)) end, 3) end
local d = Data.Get(me) d.tutorial = 8 local function pair(a, b) Sim.friends[math.min(a, b) .. ":" .. math.max(a, b)] = true end
local alone = Pr.GetBreakdown(me, d) check("alone: nothing added", alone.friends == 1 and me:GetAttribute("Friends") == 0, alone.friends)
if SimArgs[2] == "meet" then
-- a friend and a stranger
pair(me.UserId, 9102) local b = Sim.make("Bee", 9102) Sim.join(b, Vector3.new(8, 4, 24)) local c = Sim.make("Cid", 9103) Sim.join(c, Vector3.new(-8, 4, 24)) Sim.run(1.5)
local with = Pr.GetBreakdown(me, d) check("a friend adds his share", math.abs(with.friends - 1 - F.bonus) < 1e-9 and math.abs(with.total / alone.total - 1 - F.bonus) < 1e-6, with.friends) check("both sides see it", me:GetAttribute("Friends") == 1 and b:GetAttribute("Friends") == 1) check("a stranger adds nothing", c:GetAttribute("Friends") == 0 and Pr.GetBreakdown(c, Data.Get(c)).friends == 1)
pair(me.UserId, 9103) Sim.run(95) check("became friends later", me:GetAttribute("Friends") == 2, me:GetAttribute("Friends"))
local many = {} for i = 1, 4 do pair(me.UserId, 9110 + i) many[i] = Sim.make("P" .. i, 9110 + i) Sim.join(many[i], Vector3.new(i * 3, 4, 40)) end Sim.run(1.5) check("never more than the most", me:GetAttribute("Friends") == F.most and math.abs(Fr.Mult(me) - 1 - F.bonus * F.most) < 1e-9, me:GetAttribute("Friends"))
-- the window says so
Menus.Open("Party") Sim.run(0.5) local w = Menus.windows.Party local line = w.body.Friends:FindFirstChildWhichIsA("TextLabel", true) check("the window tells it", line and string.find(line.Text, "+40%% Chi") ~= nil and string.find(line.Text, "0/" .. F.invites) ~= nil, line and line.Text) Menus.Close() Sim.run(0.4)
for i = 1, 4 do Sim.leave(many[i]) end Sim.run(0.5) check("gone with them", me:GetAttribute("Friends") == 2, me:GetAttribute("Friends"))
finish("friends") return end
-- a newcomer, invited
local function newcomer(id, by, prep) local p = Sim.make("New" .. id, id) rawget(p, "_d").join = { ReferredByPlayerId = by } if prep then prep(p) end Sim.join(p, Vector3.new(0, 4, 40)) Sim.run(1.2) return p, Data.Get(p) end
local s0 = d.seals local n1, e1 = newcomer(9201, me.UserId) check("remembered who invited", e1.friends.by == me.UserId and not e1.friends.paid) Sim.run(8) check("nothing before the first island", d.seals == s0 and e1.friends.paid == false) local t0 = e1.seals
Sim.failStore = true e1.bestStage = 1 Sim.run(7) check("the store sleeps: nobody paid, nothing lost", d.seals == s0 and e1.friends.paid == false) Sim.failStore = false Sim.run(7)
check("both paid once", d.seals == s0 + F.seals and e1.seals == t0 + F.seals and d.friends.got == 1 and e1.friends.paid, d.seals - s0 .. " " .. e1.seals - t0) Sim.run(12) check("only once", d.seals == s0 + F.seals and e1.seals == t0 + F.seals)
-- abuse
local x, ex = newcomer(9202, 9202) check("nobody invites himself", ex.friends.by == 0) local y, ey = newcomer(9203, 0 / 0) check("nonsense", ey.friends.by == 0) local z, ez = newcomer(9204, -5) check("negative", ez.friends.by == 0) local q, eq = newcomer(9205, "me") check("text", eq.friends.by == 0)
Sim.leave(n1) Sim.run(1) local n2, e2 = newcomer(9201, 9103) check("a known save has its host for good", e2.friends.by == me.UserId and e2.friends.paid == true, e2.friends.by)
check("no action of the client pays", as(n2, "FriendClaim") == false and as(n2, "Step", 3) == false) 
-- the host is somewhere else: it waits for him
local h, eh = newcomer(9206, 9999) eh.bestStage = 1 Sim.run(7) check("the newcomer is paid at once", eh.friends.paid) local host = Sim.make("Host", 9999) Sim.join(host, Vector3.new(4, 4, 40)) Sim.run(1.5) check("the host when he comes", Data.Get(host).friends.got == 1, Data.Get(host).friends.got)
-- the limit
Sim.disk[Gate][tostring(me.UserId)] = tostring(F.invites + 50) local s1 = d.seals local n3, e3 = newcomer(9207, me.UserId) e3.bestStage = 1 Sim.run(7) check("never more than the limit", d.friends.got == F.invites and d.seals == s1 + (F.invites - 1) * F.seals, d.friends.got)
-- asked once
d.bestStage = 3 req("Setting", "partyAsk", true) Sim.run(3) check("favorites asked once", d.friends.fav == true)
finish("friends")
