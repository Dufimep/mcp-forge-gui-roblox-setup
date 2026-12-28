-- what a new player sees: coach <out-dir|-> intro [touch] [old | skip]. The film, the training isle with the real buttons, the quests after it
local OUT, mode = SimArgs[2], table.find(SimArgs, "old") and "old" or table.find(SimArgs, "skip") and "skip" or "new"
local T = require(root.Shared.Tutorial)
local St = require(root.Services.StageService)
local Menus = require(root.Client.Menus)
local dump = Host.load("dump")
local gui = me.PlayerGui
local function where(o) -- (no layout here: worked out from sizes and places; good enough for the round buttons and the windows)
	if not o or o:IsA("ScreenGui") then return Vector2.zero, Host.VP, 1 end
	local p, s, k = where(o.Parent) local u = o:FindFirstChildOfClass("UIScale") local own = k * (u and u.Scale or 1)
	local size = Vector2.new(o.Size.X.Scale * s.X + o.Size.X.Offset * k, o.Size.Y.Scale * s.Y + o.Size.Y.Offset * k) if u then size *= u.Scale end
	if o.Name == "Root" then return Vector2.zero, Vector2.new(Host.VP.X, Host.VP.Y), own end
	return p + Vector2.new(o.Position.X.Scale * s.X + o.Position.X.Offset * k, o.Position.Y.Scale * s.Y + o.Position.Y.Offset * k) - size * o.AnchorPoint, size, own
end
local function real(o) if o then local p, s = where(o) local h = Host.side(o) h.absPos, h.absSize = p, s end end
local world, draw = {}, nil
local function snap(name)
	for _, a in ipairs({ "M1", "E", "R" }) do real(gui.Hud:FindFirstChild("Skill_" .. a, true)) end for _, w in ipairs({ "Awaken", "Guide" }) do local f = Menus.windows[w] real(f and f.frame:FindFirstChild("Go", true)) end Sim.run(0.05)
	if OUT == "-" then return end
	local g = {} for _, s in ipairs(me.PlayerGui:GetChildren()) do if s:IsA("ScreenGui") and s.Name ~= "TouchGui" then local x = dump(s) if x then table.insert(g, x) end end end
	Host.write(OUT .. "/" .. name .. ".json", { w = Host.VP.X, h = Host.VP.Y, touch = table.find(SimArgs, "touch") ~= nil, clear = true, guis = g })
	if table.find(SimArgs, "world") then -- the world behind it as well, through the film's camera or one behind the player
		local cam = workspace.CurrentCamera
		if cam.CameraType == Enum.CameraType.Custom then local c = me.Character:GetPivot() cam.FieldOfView = 70 cam.CFrame = CFrame.lookAt(c.Position - c.LookVector * 15 + Vector3.new(0, 7.5, 0), c.Position + c.LookVector * 6 + Vector3.new(0, 2.5, 0)) end
		draw = draw or Host.load("rec")(true) draw(world, name, cam.CFrame.Position, {}) Host.write(OUT .. "/world.json", { frames = world })
	end
end
local d = function() return Data.Get(me) end
local function pos() return me.Character:GetPivot().Position end
local function place(p) me.Character:PivotTo(CFrame.new(p) * me.Character:GetPivot().Rotation) end
local function wait(f, most) for _ = 1, most * 20 do if f() then return true end Sim.run(0.05) end return f() end
local function walk(to, most, stop) for _ = 1, (most or 12) * 20 do if stop and stop() then return end local p = pos() local v = Vector3.new(to.X - p.X, 0, to.Z - p.Z) if v.Magnitude < 1.5 then return end place(p + v.Unit * math.min(v.Magnitude, 0.9)) Sim.run(0.05) end end
local function word() local b = gui.Coach.Root:FindFirstChild("Bubble") return b.Visible and b.Word.Text or "" end
local function ring() return gui.Coach.Root.Ring.Visible end
local I, P = T.Isle, T.Spots
local lesson, praise = nil, 0
Sim.remotes.Fx.OnClientEvent:Connect(function(k, n, a, b) if k == "Lesson" then lesson = T.Lessons[n] elseif k == "LessonDone" then praise += 1 elseif k == "IsleBegin" or k == "IsleEnd" or k == "IsleDone" or k == "TutorialPaid" then say("fx", k, n, a) end end)
local touch = { UserInputType = Enum.UserInputType.Touch, UserInputState = Enum.UserInputState.Begin, KeyCode = "none", Position = Vector3.new() }
local function tap(action, hold) local b = gui.Hud:FindFirstChild("Skill_" .. action, true) Sim.fire(b, "InputBegan", touch) Sim.run(hold or 0.12) Sim.fire(b, "InputEnded", touch) end
local function nearest() local run = St.RunOf(me) local b, bd for _, e in pairs(run and run.enemies or {}) do local v = e.pos - pos() local m = Vector3.new(v.X, 0, v.Z).Magnitude if not b or m < bd then b, bd = e, m end end return b, bd end
local function face(to) local p = pos() me.Character:PivotTo(CFrame.lookAt(p, Vector3.new(to.X, p.Y, to.Z))) end

local Intro = require(root.Client.Intro)
check("the film starts by itself", wait(Intro.Playing, 12)) check("the HUD is out of the way", gui.Hud.Enabled == false) check("combat waits", State.casting == true)
local cam = workspace.CurrentCamera local shots, last = {}, nil
if mode == "skip" then Sim.run(1.5) snap("film_skip") Sim.click(gui.Intro.Root.Skip) Sim.run(0.6) check("skipped", not Intro.Playing())
else
	local t0, n = Sim.now(), 0 while Intro.Playing() and Sim.now() - t0 < 40 do Sim.run(0.1) local w = gui.Intro.Root.Word.Text if w ~= last then last = w n += 1 table.insert(shots, w) Sim.run(1.4) snap("film" .. n) say("shot", w, cam.CFrame.Position, workspace.CurrentCamera.FieldOfView) end end
	check("five shots", #shots == 5, table.concat(shots, " / ")) say("length", Sim.now() - t0)
end
Sim.run(0.8) check("the camera is yours again", cam.CameraType == Enum.CameraType.Custom) check("HUD is back", gui.Hud.Enabled) check("free to move", me.Character.Humanoid.WalkSpeed > 0, me.Character.Humanoid.WalkSpeed) check("the film is noted", d().guide.film == true)
if mode == "old" then
	Sim.run(2) check("where do I stand: the window opens", Menus.current and Menus.current.name == "Guide") check("no isle by force", not State.isle) snap("guide_old") Sim.click(Menus.current.frame:FindFirstChild("Close", true)) Sim.run(0.6)
	check("the quest strip is in sight", require(root.Client.Hud).ui.goal.Visible) Sim.run(4) snap("lobby_old") say("bubble", word()) check("the quest is explained", word() == T.Steps[d().tutorial + 1].text, word())
	Menus.Open("Settings") Sim.run(0.6) Sim.click(Menus.current.frame:FindFirstChild("Guide", true)) Sim.run(0.6) check("How to play opens the window", Menus.current and Menus.current.name == "Guide") Sim.click(Menus.current.frame:FindFirstChild("Learn", true)) Sim.run(1.2) check("the isle may be visited", State.isle == true and (pos() - I).Magnitude < 60)
	Sim.click(gui.Coach.Root.SkipIsle) Sim.run(0.5) check("asks once", State.isle == true) Sim.click(gui.Coach.Root.SkipIsle) Sim.run(1) check("back home", not State.isle and (pos() - Vector3.new(0, 4, 72)).Magnitude < 60) Sim.run(1) check("the card is back", gui.Hud:FindFirstChild("Claim", true).Parent.Visible)
	finish("coach old") return
end
check("on the isle", wait(function() return State.isle end, 8)) Sim.run(1.6) check("no lobby buttons", not gui.Hud:FindFirstChild("TopBar", true).Visible) check("walk", word() == "WALK TO THE LIGHT", word()) snap("isle1")
check("the sign stands", gui.GuideSign.Enabled)
if mode == "skip" then
	Sim.click(gui.Coach.Root.SkipIsle) Sim.run(0.3) Sim.click(gui.Coach.Root.SkipIsle) check("home", wait(function() return not State.isle end, 4)) Sim.run(4) check("the first quest is explained", word() == T.Steps[1].text, word()) check("the ring is on the attack", ring()) snap("lobby_skip")
	for _ = 1, 14 do tap("M1", 0.1) Sim.run(0.35) end Sim.run(3) check("quest 1 done", d().tutorial >= 1, d().tutorial) Sim.run(3) snap("lobby_skip2") say(word())
	finish("coach skip") return
end
walk(I + P.ring) check("strike", wait(function() return lesson == "strike" end, 5)) Sim.run(1) check("the ring shows ATTACK", ring()) snap("isle2")
local t0 = Sim.now() while lesson == "strike" and Sim.now() - t0 < 40 do local e, m = nearest() if e then if m > 6 then walk(e.pos, 0.3) end face(e.pos) tap("M1", 0.3) else Sim.run(0.1) end end check("struck", lesson == "train", Sim.now() - t0)
Sim.run(1.2) snap("isle3") walk(I + P.stones) check("trained", wait(function() return lesson == "tech" end, 14)) Sim.run(1) check("the ring shows the technique", ring()) snap("isle4") walk(I + P.ring + Vector3.new(0, 0, -6), 6)
t0 = Sim.now() while lesson == "tech" and Sim.now() - t0 < 20 do local e = nearest() if e then face(e.pos) end tap("E") Sim.run(0.5) end check("technique", lesson == "dodge", Sim.now() - t0)
local zones = {} Sim.remotes.Fx.OnClientEvent:Connect(function(k, x) if k == "Zones" then for _, z in ipairs(x) do z.at = Sim.now() + z.t zones[1] = z end end end)
Sim.run(3) snap("isle5") t0 = Sim.now() while lesson == "dodge" and Sim.now() - t0 < 40 do local z = zones[1] local p = pos() if z and z.at > Sim.now() and Vector3.new(p.X - z.p.X, 0, p.Z - z.p.Z).Magnitude < z.r + 3 then local dir = Vector3.new(I.X - p.X, 0, I.Z - p.Z) dir = dir.Magnitude > 1 and dir.Unit or Vector3.xAxis walk(p + dir * 14, 0.8) else Sim.run(0.05) end end check("dodged", lesson == "fight", Sim.now() - t0)
Sim.run(1.6) snap("isle6") t0 = Sim.now() while lesson == "fight" and Sim.now() - t0 < 90 do local e, m = nearest() if e then if m > 6 then walk(e.pos, 0.25) end face(e.pos) tap("M1", 0.25) else Sim.run(0.1) end end check("fought", lesson == "wear", Sim.now() - t0)
Sim.run(1.6) check("a jewel is in the bag, not worn", next(d().talismans) ~= nil and next(d().worn) == nil) check("the ring shows STATUS", ring(), word()) snap("isle6b")
local talis = gui.Hud:FindFirstChild("Talismans", true) check("STATUS can be tapped", talis ~= nil) Sim.click(talis) Sim.run(0.8) check("Status is open", Menus.current and Menus.current.name == "Talismans") check("the ring shows Jewels", ring()) snap("isle6c")
Sim.click(Menus.windows.Talismans.next("wear")) Sim.run(0.8) check("on the page of jewels", Menus.windows.Talismans.tab == 2) check("the ring shows Wear", ring()) snap("isle6d") Sim.click(Menus.windows.Talismans.next("wear")) check("worn", wait(function() return lesson == "ult" end, 6)) check("it is on", next(d().worn) ~= nil) snap("isle6e") Sim.run(1.3) check("Status closed", Menus.current == nil)
Sim.run(1.6) check("the ring shows the ultimate", ring()) snap("isle7") tap("R") Sim.run(0.5) say("casting", State.casting) check("ultimate", wait(function() return lesson == "awaken" end, 20)) Sim.run(1.2) snap("isle8") say("coins", d().coins)
walk(I + P.altar, 12) Sim.run(1) check("the bell opens the window", Menus.current and Menus.current.name == "Awaken") check("the ring shows AWAKEN", ring()) snap("isle8b") Sim.click(Menus.current.frame:FindFirstChild("Go", true)) check("awakened", wait(function() return lesson == "road" end, 6)) Sim.run(0.4) check("its window went", Menus.current == nil or Menus.current.name == "Guide", Menus.current and Menus.current.name)
check("the road", wait(function() return Menus.current and Menus.current.name == "Guide" end, 4)) Sim.run(0.6) snap("isle9") Sim.click(Menus.current.frame:FindFirstChild("Go", true)) check("home", wait(function() return not State.isle end, 6)) Sim.run(1.4) snap("done") check("ten praises", praise == 10, praise)
Sim.run(10) check("quests that were done on the isle are paid", d().tutorial >= 1, d().tutorial) Sim.run(3) snap("lobby") say("quest", d().tutorial, word(), "coins", d().coins, "chi", d().chi) check("the quest strip is in sight", require(root.Client.Hud).ui.goal.Visible) check("no window in the way", Menus.current == nil)
finish("coach " .. mode)
