-- records what a camera sees, for map.js: local record = Host.load("rec")(people, all)  record(frames, name, from, stage)
local L = game:GetService("Lighting")
local C = require(game:GetService("ServerStorage").SimRun.Shared.Config)
local State = require(game:GetService("ServerStorage").SimRun.Client.State)
local function r3(x) return math.floor(x * 1000 + 0.5) / 1000 end
local function rgb(c) return { r3(c.R), r3(c.G), r3(c.B) } end
local function v3(v) return { r3(v.X), r3(v.Y), r3(v.Z) } end
local function cf(c) local q = {} for _, v in { c:GetComponents() } do table.insert(q, r3(v)) end return q end
local function get(o, k, d) local ok, v = pcall(function() return o[k] end) if ok and v ~= nil then return v end return d end
return function(PEOPLE, ALL)
local function solver(root)
	local by, memo = {}, {}
	for _, w in root:GetDescendants() do if (w:IsA("Weld") or w:IsA("Motor6D")) and w.Part1 then by[w.Part1] = w end end
	local function at(p)
		local c = memo[p]
		if not c then
			local w = by[p]
			c = w and w.Part0 and at(w.Part0) * w.C0 * (w:IsA("Motor6D") and w.Transform or CFrame.new()) * get(w, "C1", CFrame.new()):Inverse() or p.CFrame
			memo[p] = c
		end
		return c
	end
	return at
end
local function record(frames, name, from, s)
	local cam = workspace.CurrentCamera
	local f = { name = name, sky = State.look and State.look.name, turn = get(L:FindFirstChildOfClass("Sky"), "SkyboxOrientation", Vector3.zero).Y, cam = cf(cam.CFrame), fov = cam.FieldOfView, parts = {}, lights = {}, decals = {}, beams = {}, motes = {} }
	if s.stage then f.at, f.dir = v3(C.StageCenter(s.stage)), v3(C.StageDir(s.stage)) end
	local look = cam.CFrame.LookVector
	local n = 0
	local at = PEOPLE and solver(workspace)
	for _, root in ipairs(PEOPLE and { workspace } or { workspace.Map, workspace.ClientFx }) do
		for _, p in ipairs(root:GetDescendants()) do
			if p:IsA("Decal") and p.Transparency < 0.98 and p.Parent:IsA("BasePart") and (p.Parent.Position - from).Magnitude < 700 then
				table.insert(f.decals, { c = cf(p.Parent.CFrame), s = { r3(p.Parent.Size.X), r3(p.Parent.Size.Z) }, tex = string.match(p.Texture, "%d+$"), k = rgb(p.Color3), t = r3(p.Transparency) })
			end
			if p:IsA("BasePart") and p.ClassName ~= "Terrain" and p.Transparency < 0.985 then
				local here = at and at(p) or p.CFrame
				local d = here.Position - from
				if d.Magnitude - p.Size.Magnitude / 2 < 1500 and (ALL or d:Dot(look) > -p.Size.Magnitude) then
					n += 1
					local h = p.ClassName == "MeshPart" and "Mesh:" .. string.match(p.MeshId, "[%w]+$") or p.ClassName == "Part" and p.Shape.Name or "Block"
					table.insert(f.parts, { s = v3(p.Size), c = cf(here), k = rgb(p.Color), m = p.Material.Name, t = r3(p.Transparency), h = h, sh = p.CastShadow })
				end
			elseif p:IsA("ParticleEmitter") and p.Enabled and p.Parent:IsA("BasePart") and p.Parent.Size == Vector3.new(70, 34, 70) then -- what drifts in the air of a realm
				local e, rn, go = p.Parent, Random.new(5), p.Acceleration * os.clock() * 0.5
				for _ = 1, math.floor(p.Rate * p.Lifetime.Max * 0.8) do
					local k = rn:NextNumber()
					table.insert(f.motes, { p = v3(e.Position + Vector3.new(((rn:NextNumber() * e.Size.X + go.X) % e.Size.X) - e.Size.X / 2, ((rn:NextNumber() * e.Size.Y + go.Y) % e.Size.Y) - e.Size.Y / 2, ((rn:NextNumber() * e.Size.Z + go.Z) % e.Size.Z) - e.Size.Z / 2)), s = r3(p.Size.Keypoints[2].Value), k = rgb(p.Color.Keypoints[1].Value:Lerp(p.Color.Keypoints[2].Value, k)), tex = string.match(p.Texture, "%d+$"), r = r3(k * 6.28 + os.clock() * (k - 0.5)), e = p.LightEmission })
				end
			elseif p:IsA("PointLight") and p.Enabled then
				local a = p.Parent local pos = a:IsA("Attachment") and a.WorldPosition or a.Position
				if (pos - from).Magnitude < 160 then table.insert(f.lights, { p = v3(pos), k = rgb(p.Color), r = p.Range, b = r3(p.Brightness) }) end
			end
		end
	end
	for _, b in ipairs(workspace.Terrain:GetChildren()) do
		if b:IsA("Beam") and b.Enabled and b.Name == "Shaft" then
			table.insert(f.beams, { a = v3(b.Attachment0.WorldPosition), b = v3(b.Attachment1.WorldPosition), w = { b.Width0, b.Width1 }, k = rgb(b.Color.Keypoints[1].Value), t = r3(b.Transparency.Keypoints[1].Value) })
		end
	end
	local a, g, b, sky, u = L:FindFirstChildOfClass("Atmosphere"), L:FindFirstChild("Grade"), L:FindFirstChildOfClass("BloomEffect"), L:FindFirstChildOfClass("Sky"), L:FindFirstChild("UltGrade")
	f.light = { b = r3(L.Brightness), amb = rgb(L.OutdoorAmbient), amb2 = rgb(L.Ambient), clock = r3(L.ClockTime), ec = r3(L.ExposureCompensation), top = rgb(get(L, "ColorShift_Top", Color3.new())), bottom = rgb(get(L, "ColorShift_Bottom", Color3.new())),
		air = rgb(get(L, "FogColor", Color3.new(1, 1, 1))), fog = r3(get(L, "FogEnd", 1200)), covered = a ~= nil, tint = rgb(g.TintColor), con = r3(g.Contrast), sat = r3(g.Saturation), bright = r3(g.Brightness), bi = r3(b.Intensity), bt = r3(b.Threshold), stars = get(sky, "StarCount", 0) }
	table.insert(frames, f)
	return n
end
return record
end
