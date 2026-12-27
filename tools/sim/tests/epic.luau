-- the layer of heavy blows: it draws, it cleans up, the lens always comes back, the music holds its breath
local Epic, Fx, Sound, State = require(root.Client.Epic), require(root.Client.Fx), require(root.Client.Sound), require(root.Client.State)
local cam, SS = workspace.CurrentCamera, game:GetService("SoundService")
local folder = workspace.ClientFx
local gui = me.PlayerGui:FindFirstChild("Epic")
adm("chi", "1000000") adm("noCooldown") Sim.run(2)
cam.CameraType = Enum.CameraType.Custom -- as in the real game
local fov = cam.FieldOfView
local function shown() local n = 0 for _, f in gui:GetChildren() do if f:IsA("Frame") and f.Visible then n += 1 end end return n end
local function near() -- what stands in the world now
	local n = 0
	for _, p in folder:GetDescendants() do if p:IsA("BasePart") and p.Transparency < 0.98 and p.Position.Y > -900 then n += 1 elseif p:IsA("ImageLabel") and p.Parent.Enabled and p.ImageTransparency < 0.98 and p.Parent.Parent.Position.Y > -900 then n += 1 end end
	return n
end
Sim.run(3)
local idle, before = near(), #folder:GetDescendants()
local spot = me.Character:GetPivot().Position + Vector3.new(0, 0, -20)
local none, dirty, most, slow = {}, {}, 0, 0
for _, style in { "fire", "ice", "bolt", "wave", "stone", "wind", "void", "palm", "petal", "blood", "body", "earth", "lightning", "water", "eye", "rock", "steam", "fox", "holy", "spore", "no_such" } do
	local t0 = os.clock()
	local ok = Epic.Blow(spot, { style = style, c1 = Color3.new(1, 0.9, 0.6), c2 = Color3.new(1, 0.3, 0.1), r = 12, power = 3, mine = true })
	slow = math.max(slow, os.clock() - t0)
	Sim.run(0.3) local n = near() most = math.max(most, n)
	if not ok or n < idle + 8 then table.insert(none, style .. " " .. n - idle) end
	Sim.run(4.5) if near() > idle + 2 then table.insert(dirty, style .. " " .. near() - idle) end
end
check("a blow of every element is seen", #none == 0, table.concat(none, ", "))
check("  and nothing of it is left behind", #dirty == 0, table.concat(dirty, ", "))
say("most things at once", most, "slowest call ms", math.floor(slow * 1000 * 10) / 10, "objects", before, "->", #folder:GetDescendants())
check("the lens is back where it was", math.abs(cam.FieldOfView - fov) < 0.01, cam.FieldOfView)
check("no lines or colours stay on the screen", shown() == 0, shown())
local a = Epic.Blow(spot, { style = "fire", c1 = Color3.new(1, 1, 1), c2 = Color3.new(1, 0, 0), r = 10, power = 2 })
local b = Epic.Blow(spot + Vector3.new(2, 0, 0), { style = "fire", c1 = Color3.new(1, 1, 1), c2 = Color3.new(1, 0, 0), r = 10, power = 2 })
check("the same place is not struck twice at once", a and not b)
check("nothing is drawn far away", not Epic.Blow(spot + Vector3.new(900, 0, 0), { style = "fire", c1 = Color3.new(1, 1, 1), c2 = Color3.new(1, 0, 0), r = 10 })) Sim.run(5)
-- the lens moves for your own blow, and an ultimate in the middle of it does not keep the push
Epic.Punch(12, 1) Sim.run(0.15) check("the lens moves", math.abs(cam.FieldOfView - fov) > 4, cam.FieldOfView .. " " .. tostring(cam.CameraType) .. " " .. Epic.Lens() .. " low " .. tostring(Fx.Low()))
adm("fillUlt") Sim.run(0.1) Epic.Punch(12, 1) Sim.run(0.1) key("R") Sim.run(0.5) check("an ultimate has the camera", State.casting == true) Sim.run(7)
check("after it the view is as before, to the last degree", math.abs(cam.FieldOfView - fov) < 0.01 and cam.CameraType == Enum.CameraType.Custom, cam.FieldOfView)
check("and the screen is clean", shown() == 0, shown())
for _ = 1, 40 do Epic.Punch(math.random(-12, 12), 0.3) Epic.Lines(nil, 0.2, 1) Epic.Edge(Color3.new(1, 0, 0), 0.3, 0.3) Sim.run(math.random() * 0.2) end Sim.run(1.5)
check("forty jolts later still the same view", math.abs(cam.FieldOfView - fov) < 0.01 and shown() == 0, cam.FieldOfView .. " " .. shown())
-- music
local function song() for _, s in SS:GetChildren() do if s:IsA("Sound") and s.IsPlaying and s.SoundGroup and s.SoundGroup.Name == "Music" then return s end end end
Sim.run(3) local loud = song().Volume Sound.Hush(0.4) Sim.run(0.25) check("the music holds its breath", song().Volume < loud * 0.3, song().Volume) Sim.run(3) check("  and comes back", math.abs(song().Volume - loud) < 0.02, song().Volume .. " " .. loud)
-- light effects
req("Setting", "lowVfx", true) Sim.run(1) local calm = near() Epic.Blow(spot, { style = "fire", c1 = Color3.new(1, 1, 1), c2 = Color3.new(1, 0, 0), r = 10, power = 3, mine = true }) Sim.run(0.1)
check("low effects mode: only the flash and a ring (a ring is a mesh in three layers)", near() - calm <= 8 and shown() == 0 and math.abs(cam.FieldOfView - fov) < 0.01, near() - calm) req("Setting", "lowVfx", false)
finish("epic")
