-- StarterPlayer.StarterPlayerScripts.Client.Scenery (ModuleScript)
-- What light does in a place: shafts of sun between the trees, and the shade of leaves that sways over the ground.
-- All of it goes when "Low effects" is on or the device cannot keep up (State.lite 2).
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Icons = require(ReplicatedStorage.Shared.Icons)
local State = require(script.Parent.State)

local Scenery = {}
local SHADE = "rbxassetid://82291789358584"
local SHAFTS, SHADES = 6, 5
local shafts, shades = {}, {}
local place, sun = nil, Vector3.new(0.5, 0.8, 0.4)

local function polar(a, r)
	return Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)
end

local function build()
	for i = 1, SHAFTS do
		local a, b = Instance.new("Attachment"), Instance.new("Attachment")
		a.Parent, b.Parent = workspace.Terrain, workspace.Terrain
		local beam = Instance.new("Beam")
		beam.Name = "Shaft"
		beam.Attachment0, beam.Attachment1 = a, b
		beam.Texture, beam.TextureMode = Icons.Vfx.glow, Enum.TextureMode.Stretch
		beam.FaceCamera, beam.LightEmission, beam.LightInfluence = true, 0.9, 0
		beam.Segments = 1
		beam.Parent = workspace.Terrain
		shafts[i] = { a = a, b = b, beam = beam }
	end
	for i = 1, SHADES do
		local p = Instance.new("Part")
		p.Name = "Shade"
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Transparency = true, false, false, false, false, 1
		local d = Instance.new("Decal")
		d.Face, d.Texture, d.Color3 = Enum.NormalId.Top, SHADE, Color3.fromRGB(26, 16, 62)
		d.Parent = p
		p.Parent = workspace:WaitForChild("ClientFx")
		shades[i] = { part = p, decal = d }
	end
end

-- a new place: its middle, how far it reaches, how high its floor lies, its light
function Scenery.Set(look, stage)
	if #shafts == 0 then
		build()
	end
	local c = stage and Config.StageCenter(stage) or look.id == "hub" and Vector3.zero
	place = c and { c = c, r = stage and 36 or 96, size = stage and 34 or 62, y = stage and 0.42 or 0.5 } or nil
	local a = (look.clock - 6) / 12 * math.pi
	sun = Vector3.new(math.cos(a), math.max(0.5, math.sin(a)), 0.42).Unit
	pcall(function()
		local real = Lighting:GetSunDirection()
		sun = real.Y > 0.25 and real or sun
	end)
	local warm = look.air:Lerp(Color3.fromRGB(255, 240, 200), 0.6)
	for i, s in ipairs(shafts) do
		if place then
			local foot = place.c + polar(i * 2.4 + 0.5, place.r * (0.75 + 0.3 * (i % 3)))
			s.a.WorldPosition, s.b.WorldPosition = foot - sun * 6, foot + sun * (stage and 64 or 96)
			s.beam.Width0, s.beam.Width1 = 7 + i % 3 * 4, 11 + i % 3 * 5
			s.beam.Color = ColorSequence.new(warm)
		end
	end
end

function Scenery.Step(now)
	local on = place ~= nil and (State.lite or 0) < 2 and not State.casting
	local eye = workspace.CurrentCamera.CFrame.Position
	for i, s in ipairs(shafts) do
		s.beam.Enabled = on
		if on then
			-- the one you walk into thins out, or it would lie over the whole picture like fog
			local from = eye - s.a.WorldPosition
			local near = math.clamp(((from - sun * from:Dot(sun)).Magnitude - 14) / 30, 0, 1)
			s.beam.Transparency = NumberSequence.new(1 - near * (0.24 + 0.1 * math.sin(now * 0.35 + i * 1.7)))
		end
	end
	for i, s in ipairs(shades) do
		s.decal.Transparency = on and 0.62 or 1
		if on then -- it stays over the island: a shade that hung beyond the rim would be seen floating
			local at = place.c + polar(i * 1.257 + 0.3, place.r) + Vector3.new(math.sin(now * 0.4 + i) * 0.9, place.y, math.cos(now * 0.31 + i * 2) * 0.7)
			s.part.Size = Vector3.new(place.size, 0.05, place.size)
			s.part.CFrame = CFrame.new(at) * CFrame.Angles(0, i * 1.9 + math.sin(now * 0.27 + i) * 0.03, 0)
		end
	end
end

return Scenery
