-- Runs inside tools/sim/host.luau after figures, props and map are built: adds everything else a place needs and saves it.
local RS, SS, L = service("ReplicatedStorage"), service("ServerStorage"), service("Lighting")
local function ensure(parent, class, name, props)
	local o = parent:FindFirstChild(name)
	if o and o.ClassName ~= class then o:Destroy() o = nil end
	if not o then o = Instance.new(class) o.Name = name o.Parent = parent end
	for k, v in pairs(props or {}) do o[k] = v end
	return o
end
-- the source tree
local list = serde.decode("json", fs.readFile("/tmp/claude-0/s/451803826324/scratchpad/place_src.json"))
local n = 0
for _, it in ipairs(list) do
	local p = service(it.path[1])
	for i = 2, #it.path - 1 do p = p:FindFirstChild(it.path[i]) or ensure(p, it.path[i] == "StarterPlayerScripts" and "StarterPlayerScripts" or "Folder", it.path[i]) end
	local s = ensure(p, it.class, it.path[#it.path])
	s.Source = it.src
	n += 1
end
ensure(service("StarterPlayer"), "StarterCharacterScripts", "StarterCharacterScripts")
local remotes = ensure(RS, "Folder", "Remotes")
for _, c in ipairs(remotes:GetChildren()) do c:Destroy() end
for name, class in pairs({ Sync = "RemoteEvent", Fx = "RemoteEvent", Combat = "RemoteEvent", Request = "RemoteFunction", Motion = "UnreliableRemoteEvent" }) do ensure(remotes, class, name) end
for _, f in ipairs({ "Guardians", "GuardianStages", "Beasts", "Summons", "Scrolls", "Enemies", "Sounds", "Ult" }) do ensure(ensure(RS, "Folder", "Assets"), "Folder", f) end
for _, f in ipairs({ "Live", "ClientFx", "Map" }) do ensure(workspace, "Folder", f) end
-- light
L.Brightness, L.EnvironmentDiffuseScale, L.EnvironmentSpecularScale, L.ExposureCompensation, L.GlobalShadows = 2.05, 0.8, 0.5, 0, true
L.TimeOfDay = "14:12:00"
pcall(function() L.Technology = Enum.Technology.ShadowMap end)
ensure(L, "Atmosphere", "Atmosphere", { Density = 0.17, Offset = 0.15, Glare = 0.1, Haze = 0.5, Color = Color3.fromRGB(190, 222, 250), Decay = Color3.fromRGB(120, 176, 236) })
local old = L:FindFirstChild("BloomEffect") if old then old:Destroy() end
ensure(L, "BloomEffect", "Bloom", { Intensity = 0.25, Size = 26, Threshold = 2 })
ensure(L, "ColorCorrectionEffect", "Grade", { Brightness = 0.01, Contrast = 0.08, Saturation = 0.08 })
ensure(L, "SunRaysEffect", "SunRays", { Intensity = 0.05, Spread = 0.6 })
ensure(L, "BlurEffect", "MenuBlur", { Size = 0, Enabled = false })
ensure(L, "Sky", "Sky", { StarCount = 0 })
workspace.StreamingEnabled = false
service("StarterGui").ScreenOrientation = Enum.ScreenOrientation.LandscapeSensor
service("StarterPlayer").CameraMaxZoomDistance = 60
-- fonts are stored as FontFace
local fonts = 0
for _, root in ipairs({ workspace, RS, SS }) do
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("TextLabel") then
			local ok, e = pcall(function() d.FontFace = roblox.Font.fromEnum(d.Font) end)
			if ok then fonts += 1 else print("font", e) break end
		end
	end
end
local cam = workspace:FindFirstChildOfClass("Camera") or ensure(workspace, "Camera", "Camera")
cam.CFrame = CFrame.lookAt(Vector3.new(0, 60, 190), Vector3.new(0, 14, -20))
local out = Instance.new("DataModel")
local dm = workspace.Parent
fs.writeFile(OUT, roblox.serializePlace(dm))
-- read it back
local back = roblox.deserializePlace(fs.readFile(OUT))
local count, kinds, src = 0, {}, 0
for _, d in ipairs(back:GetDescendants()) do count += 1 kinds[d.ClassName] = (kinds[d.ClassName] or 0) + 1 if d:IsA("LuaSourceContainer") then src += #d.Source end end
print("scripts", n, "fonts", fonts, "instances", count, "source bytes", src)
local names = {} for k, v in pairs(kinds) do table.insert(names, { k, v }) end table.sort(names, function(a, b) return a[2] > b[2] end)
local s = "" for i = 1, math.min(#names, 40) do s ..= names[i][1] .. " " .. names[i][2] .. ", " end print(s)
for _, c in ipairs(back:GetChildren()) do local t = {} for _, k in ipairs(c:GetChildren()) do table.insert(t, k.Name) end print(c.ClassName .. ": " .. table.concat(t, " ")) end
local orphan = 0 for _, d in ipairs(back:GetDescendants()) do if d:IsA("Weld") and (d.Part0 == nil or d.Part1 == nil) then orphan += 1 end end print("welds without parts", orphan)
