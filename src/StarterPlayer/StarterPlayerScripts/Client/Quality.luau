-- StarterPlayer.StarterPlayerScripts.Client.Quality (ModuleScript)
-- Keeps the game smooth. It watches the frame rate, and on a device that cannot keep up it drops the costly sun
-- shadows (a soft disc under everyone's feet takes over), and only if that is not enough the busiest effects.
-- A phone starts without them and earns them if it runs smoothly, so nobody has to sit through the slow seconds.
-- State.lite: 0 everything | 1 no sun shadows | 2 light effects too ("Low effects mode" asks for that at once).
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")

local Icons = require(ReplicatedStorage.Shared.Icons)
local State = require(script.Parent.State)
local Enemies = require(script.Parent.Enemies)

local Quality = { level = 0 }
local GOOD, SLOW, CRAWL, WINDOW = 56, 42, 15, 2 -- frames a second (three times), seconds
local smooth, fell = 0, false
local folder = workspace:WaitForChild("ClientFx")
local blobs = {}

local function apply()
	local s = State.data and State.data.settings
	local lite = Quality.level
	if s and s.lowVfx then
		lite = 2
	elseif s and s.autoGfx == false then
		lite = 0
	end
	if State.lite == lite then
		return
	end
	State.lite = lite
	Lighting.GlobalShadows = lite == 0
	local rays = Lighting:FindFirstChild("SunRays")
	if rays then
		rays.Enabled = lite == 0
	end
end

-- Judge one stretch of play; returns the new level. It goes up once at most and never after it had to come down, so
-- nothing flickers.
function Quality.Judge(fps)
	smooth = fps >= GOOD and smooth + 1 or 0
	if Quality.level == 1 and smooth >= 4 and not fell then
		Quality.level = 0
	elseif Quality.level == 0 and fps < SLOW then
		Quality.level, fell = 1, true
	elseif Quality.level == 1 and fps < CRAWL then
		Quality.level = 2
	end
	apply()
	return Quality.level
end

local function blob(key)
	local p = blobs[key]
	if not p then
		p = Instance.new("Part")
		p.Name = "FootShadow"
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Transparency = true, false, false, false, false, 1
		p.Size = Vector3.new(1, 0.05, 1)
		local d = Instance.new("Decal")
		d.Face, d.Texture, d.Color3 = Enum.NormalId.Top, Icons.Vfx.glow, Color3.new(0, 0, 0)
		d.Parent = p
		p.Parent = folder
		blobs[key] = p
	end
	return p
end

local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
local floorOf, tick = {}, 0
local function shadows()
	local eye = workspace.CurrentCamera.CFrame.Position
	local used = {}
	tick += 1
	local skip = { folder, workspace:FindFirstChild("Live") }
	for _, p in ipairs(Players:GetPlayers()) do
		if p.Character then
			table.insert(skip, p.Character)
		end
	end
	params.FilterDescendantsInstances = skip
	local function put(key, at, ground, size)
		local up = at.Y - ground
		if up < 26 then
			local b = blob(key)
			used[key] = true
			local w = size * (1 + up * 0.03)
			b.Size = Vector3.new(w, 0.05, w)
			b.CFrame = CFrame.new(at.X, ground + 0.08, at.Z)
			b.Decal.Transparency = math.min(1, 0.38 + up * 0.03)
		end
	end
	for i, p in ipairs(Players:GetPlayers()) do
		local hrp = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
		if hrp and (hrp.Position - eye).Magnitude < 120 then
			if (tick + i) % 4 == 0 or not floorOf[p] then
				local hit = workspace:Raycast(hrp.Position, Vector3.new(0, -30, 0), params)
				floorOf[p] = hit and hit.Position.Y or hrp.Position.Y - 60
			end
			put(p, hrp.Position - Vector3.new(0, 3, 0), floorOf[p], 5.6)
		end
	end
	for id, e in pairs(Enemies.list) do
		if (e.pos - eye).Magnitude < 130 then
			put(id, e.pos, e.pos.Y, e.def.radius * 2.9)
		end
	end
	for key, b in pairs(blobs) do
		if not used[key] then
			b:Destroy()
			blobs[key] = nil
		end
	end
end
Quality.Blobs = blobs

function Quality.Start()
	State.lite = nil
	if UIS.TouchEnabled and not UIS.KeyboardEnabled then
		Quality.level = 1
	end
	apply()
	State.On("Full", apply)
	Players.PlayerRemoving:Connect(function(p)
		floorOf[p] = nil
	end)
	local time, frames, wait = 0, 0, 3 -- the first seconds are busy with loading
	RunService.RenderStepped:Connect(function(dt)
		if State.data then
			if wait > 0 then
				wait -= math.min(dt, 0.2)
			elseif dt < 0.5 then -- longer: the game was in the background
				time, frames = time + dt, frames + 1
				if time >= WINDOW then
					Quality.Judge(frames / time)
					time, frames = 0, 0
				end
			end
		end
		if (State.lite or 0) > 0 then
			shadows()
		elseif next(blobs) then
			for key, b in pairs(blobs) do
				b:Destroy()
				blobs[key] = nil
			end
		end
	end)
end

return Quality
