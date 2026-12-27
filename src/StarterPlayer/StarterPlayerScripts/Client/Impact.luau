-- StarterPlayer.StarterPlayerScripts.Client.Impact (ModuleScript)
-- Impact frames, the way they are drawn: for the length of a heartbeat the world is gone and two or three pictures of
-- ink stand in its place. Whoever is in the scene is cut out of it as a flat black or white shape, seen by the same
-- camera, and the ink runs to the point of the blow. Only for the one whose blow it is, and never on weak devices.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Icons = require(ReplicatedStorage.Shared.Icons)
local Fx = require(script.Parent.Fx)
local State = require(script.Parent.State)
local ART = Icons.Impact

local Impact = {}
local me = Players.LocalPlayer
local BLACK, WHITE = Color3.fromRGB(6, 4, 12), Color3.new(1, 1, 1)
local rng = Random.new()
local ui

local function build()
	local g = Instance.new("ScreenGui")
	g.Name, g.ResetOnSpawn, g.IgnoreGuiInset, g.DisplayOrder, g.Enabled = "Impact", false, true, 24, false
	pcall(function()
		g.ScreenInsets = Enum.ScreenInsets.None
	end)
	local back = Instance.new("Frame")
	back.Name, back.BorderSizePixel, back.Size, back.ClipsDescendants = "Paper", 0, UDim2.fromScale(1, 1), true
	back.Parent = g
	local function ink(z)
		local im = Instance.new("ImageLabel")
		im.Name, im.BackgroundTransparency, im.AnchorPoint, im.ZIndex, im.Visible = "Ink" .. z, 1, Vector2.new(0.5, 0.5), z, false
		im.Parent = back
		return im
	end
	local under = { ink(1), ink(2) }
	local view = Instance.new("ViewportFrame")
	view.Name, view.BackgroundTransparency, view.Size, view.ZIndex = "Shapes", 1, UDim2.fromScale(1, 1), 3
	view.Ambient, view.LightColor = WHITE, WHITE
	local cam = Instance.new("Camera")
	cam.Parent = view
	view.CurrentCamera = cam
	view.Parent = back
	ui = { gui = g, back = back, under = under, over = { ink(4), ink(5) }, view = view, cam = cam }
	g.Parent = me:WaitForChild("PlayerGui")
end

-- The shapes: a white copy of every part that can be seen. Made once for each figure, then only moved.
local casts = {}
Impact.Casts = casts -- [model] = { { from, to, t }, ... }
local function copy(model)
	local list = casts[model]
	if list then
		return list
	end
	list = {}
	casts[model] = list
	for _, p in ipairs(model:GetDescendants()) do
		if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" and p.Transparency < 0.95 and #list < 70 then
			local ok, c = pcall(p.Clone, p)
			if ok and c then
				for _, d in ipairs(c:GetChildren()) do
					if d:IsA("SpecialMesh") then
						d.TextureId = ""
					else
						d:Destroy()
					end
				end
				if c:IsA("MeshPart") then
					c.TextureID = ""
				end
				c.Anchored, c.CanCollide, c.CanQuery, c.CanTouch, c.CastShadow = true, false, false, false, false
				c.Material, c.Color, c.Transparency, c.LocalTransparencyModifier = Enum.Material.SmoothPlastic, WHITE, 0, 0
				c.Parent = ui.view
				table.insert(list, { from = p, to = c })
			end
		end
	end
	return list
end
-- The shapes of a scene are thrown away with it.
function Impact.Clear()
	for m, list in pairs(casts) do
		for _, it in ipairs(list) do
			it.to:Destroy()
		end
		casts[m] = nil
	end
end

local FAR = CFrame.new(0, -9000, 0)
local function follow(models)
	local wanted = {}
	for _, m in ipairs(models) do
		if m and m.Parent then
			wanted[m] = true
			for _, it in ipairs(copy(m)) do
				it.to.Size = it.from.Size
				it.to.CFrame = it.from.Parent and it.from.CFrame or FAR
			end
		end
	end
	for m, list in pairs(casts) do
		if not wanted[m] then
			for _, it in ipairs(list) do
				it.to.CFrame = FAR
			end
		end
	end
end

-- Where a place in the world stands on the screen, 0..1 (the middle if it is behind the eye).
local function onScreen(at)
	local cam = workspace.CurrentCamera
	if not at then
		return 0.5, 0.5
	end
	local p, size = cam.CFrame:PointToObjectSpace(at), cam.ViewportSize
	if p.Z > -0.5 then
		return 0.5, 0.5
	end
	local k = math.tan(math.rad(cam.FieldOfView) / 2)
	return math.clamp(0.5 + p.X / -p.Z / (k * size.X / math.max(1, size.Y)) / 2, 0.08, 0.92), math.clamp(0.5 - p.Y / -p.Z / k / 2, 0.08, 0.92)
end

-- One picture. back: the paper; ink: { { art, color, size, turn, wide, centre }, ... } behind the shapes; over: the same in
-- front of them; shapes: their colour, or nil for none
local function paint(pic, x, y)
	local size = workspace.CurrentCamera.ViewportSize
	local far = math.max(size.X, size.Y)
	ui.back.BackgroundColor3 = pic.back
	for _, set in ipairs({ { ui.under, pic.ink }, { ui.over, pic.over } }) do
		for i, im in ipairs(set[1]) do
			local a = set[2] and set[2][i]
			im.Visible = a ~= nil
			if a then
				local s = far * (a.size or 1.5)
				im.Image, im.ImageColor3, im.ImageTransparency = ART[a[1]] or a[1], a[2], a.alpha or 0 -- (a name, or a picture of its own)
				im.Size = UDim2.fromOffset(s * (a.wide or 1), s)
				im.Rotation = a.turn or rng:NextNumber(-180, 180)
				im.Position = a.centre and UDim2.fromScale(0.5, 0.5) or UDim2.fromScale(x, y)
			end
		end
	end
	ui.view.Visible = pic.shapes ~= nil
	if pic.shapes then
		ui.view.ImageColor3 = pic.shapes
	end
end

-- Named runs of pictures. c: the colour of the blow, d: a deeper one
local RUNS = {
	burst = function(c, d)
		return {
			{ back = BLACK, ink = { { "crown", WHITE, size = 1.2 }, { "lines", c, size = 1.7 } }, shapes = BLACK },
			{ back = WHITE, ink = { { "lines", BLACK, size = 1.5 } }, shapes = BLACK, t = 0.06 },
			{ back = d, ink = { { "ring", BLACK, size = 1.15 } }, shapes = WHITE, t = 0.05 },
		}
	end,
	cut = function(c, _, o)
		local turn = o.turn or rng:NextNumber(-38, 38)
		return {
			{ back = WHITE, ink = { { "slash", BLACK, size = 1.35, turn = turn } }, shapes = BLACK },
			{ back = BLACK, over = { { "slash", WHITE, size = 1.45, turn = turn } }, ink = { { "rain", c, size = 1.6, turn = turn + 90, alpha = 0.3 } }, shapes = c, t = 0.06 },
		}
	end,
	x = function(c, _, o)
		local turn = o.turn or 42
		return {
			{ back = BLACK, over = { { "slash", WHITE, size = 1.3, turn = turn } }, shapes = c, t = 0.05 },
			{ back = BLACK, over = { { "slash", WHITE, size = 1.35, turn = turn }, { "slash", WHITE, size = 1.35, turn = -turn } }, shapes = c, t = 0.05 },
			{ back = c, over = { { "slash", BLACK, size = 1.45, turn = turn }, { "slash", BLACK, size = 1.45, turn = -turn } }, shapes = BLACK, t = 0.06 },
		}
	end,
	ink = function(c)
		return {
			{ back = WHITE, ink = { { "ring", BLACK, size = 1.25 } }, shapes = BLACK, t = 0.06 },
			{ back = BLACK, ink = { { "ring", WHITE, size = 1.45 }, { "crown", c, size = 0.8 } }, shapes = BLACK, t = 0.05 },
		}
	end,
	shatter = function(c)
		return {
			{ back = WHITE, ink = { { "lines", BLACK, size = 1.9 } }, over = { { "crack", BLACK, size = 1.4 } }, shapes = BLACK },
			{ back = BLACK, over = { { "crack", WHITE, size = 1.6 } }, shapes = c, t = 0.07 },
		}
	end,
	fall = function(c)
		return {
			{ back = BLACK, ink = { { "rain", WHITE, size = 1.5, turn = 0, centre = true } }, shapes = c },
			{ back = WHITE, ink = { { "rain", BLACK, size = 1.7, turn = 180, centre = true } }, shapes = BLACK, t = 0.05 },
		}
	end,
	-- the longest: for the end of an ultimate
	last = function(c, d)
		return {
			{ back = BLACK, ink = { { "crown", WHITE, size = 0.7 } }, shapes = nil, t = 0.06 },
			{ back = WHITE, ink = { { "lines", BLACK, size = 1.5 } }, shapes = BLACK, t = 0.05 },
			{ back = BLACK, ink = { { "lines", c, size = 1.7 }, { "crown", WHITE, size = 1.35 } }, shapes = BLACK, t = 0.05 },
			{ back = d, ink = { { "ring", BLACK, size = 1.3 } }, shapes = WHITE, t = 0.06 },
		}
	end,
}
Impact.Runs = RUNS

function Impact.Can()
	return not Fx.Low() and not (State.data and State.data.settings.ultCam == false)
end

-- run: a name from the list above or pictures of one's own. o: at (the point of the blow), models (who is cut out),
-- c1, c2, turn. The effects wait while the pictures stand; what follows starts from the last of them.
local token = 0
function Impact.Show(run, o)
	if not Impact.Can() then
		return
	end
	if not ui then
		build()
	end
	o = o or {}
	local c = Fx.Vivid(o.c1 or WHITE, o.c2 or WHITE)
	local d = c:Lerp(BLACK, 0.18)
	local pics = type(run) == "string" and (RUNS[run] or RUNS.burst)(c, d, o) or run
	local total = 0
	for _, p in ipairs(pics) do
		total += p.t or 0.045
	end
	token += 1
	local mine, i, left, x, y = token, 0, 0, 0.5, 0.5
	Fx.HitStop(total)
	local link
	local function turn(dt)
		if mine ~= token then
			link:Disconnect()
			return
		end
		left -= dt
		-- a slow machine still sees every picture once
		if left <= 0 then
			i += 1
			local p = pics[i]
			if not p then
				link:Disconnect()
				ui.gui.Enabled = false
				-- the shapes wait a while for the next blow, then go
				task.delay(6, function()
					if mine == token then
						Impact.Clear()
					end
				end)
				return
			end
			left = p.t or 0.045
			x, y = onScreen(o.at)
			paint(p, x, y)
			ui.gui.Enabled = true
		end
		if ui.view.Visible then
			local cam = workspace.CurrentCamera
			ui.cam.CFrame, ui.cam.FieldOfView = cam.CFrame, cam.FieldOfView
			follow(o.models or {})
		end
	end
	link = RunService.RenderStepped:Connect(turn)
	turn(0)
	return total
end

-- The figures around a point that belong in the picture: enemies near it, not more than n.
function Impact.Near(pos, r, n)
	local list = {}
	local live = workspace:FindFirstChild("Live")
	for _, m in ipairs(live and live:GetChildren() or {}) do
		if m:IsA("Model") and #list < (n or 6) then
			local root = m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart")
			if root and (root.Position - pos).Magnitude < r then
				table.insert(list, m)
			end
		end
	end
	return list
end

-- Everything it needs, fetched before the first blow.
function Impact.Warm()
	if ui or not Impact.Can() then
		return
	end
	build()
	task.spawn(function()
		local list = {}
		for _, id in pairs(ART) do
			local im = Instance.new("ImageLabel")
			im.Image = id
			table.insert(list, im)
		end
		pcall(function()
			game:GetService("ContentProvider"):PreloadAsync(list)
		end)
	end)
end

return Impact
