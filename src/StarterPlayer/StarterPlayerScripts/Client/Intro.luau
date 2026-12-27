-- StarterPlayer.StarterPlayerScripts.Client.Intro (ModuleScript)
-- The film every new player sees once (Settings > How to play shows it again): who stands behind you, what you do here, and
-- what waits at the end of the road. Five shots in the real world, a word and a line on each. A tap on SKIP ends it at once.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local State = require(script.Parent.State)
local Sound = require(script.Parent.Sound)
local Fx = require(script.Parent.Fx)
local Epic = require(script.Parent.Epic)
local Rig = require(script.Parent.Rig)
local BossAnim = require(script.Parent.BossAnim)
local Scene = require(script.Parent.Scene)
local Ultimate = require(script.Parent.Ultimate)
local K = require(script.Parent.UIKit)
local new, C = K.new, K.C
local me = Players.LocalPlayer
local V3 = Vector3.new
local UP = Vector3.yAxis

local Intro = {}
local ui = {}
local now -- the film that runs

local function u2(a, b, c, d)
	return UDim2.new(a, b, c, d)
end
local function smooth(a)
	a = math.clamp(a, 0, 1)
	return a * a * (3 - 2 * a)
end
local function out(a)
	return 1 - (1 - math.clamp(a, 0, 1)) ^ 3
end

local LAST = #Config.Stages
local lords = 0
for _, s in ipairs(Config.Stages) do
	lords += s.boss and 1 or 0
end

-- shots: how long, the word, the line, its colour, the camera. at(a, t, x) -> where it stands, what it looks at, field of view
local SHOTS = {
	{ len = 3.6, word = "YOUR GUARDIAN", line = "It stands behind you, and it grows when you grow", c = C.cyan, at = function(a, _, x)
		local e = out(a)
		local eye = x.hero + x.dir * (7.5 + 9.5 * e) + x.right * (4.6 - 2.4 * e) + UP * (0.6 + 2.6 * e)
		return eye, x.hero + UP * (1.2 + 3.8 * e), 62
	end },
	{ len = 2.9, word = "TRAIN", line = "Strike, and stand in the circles. Chi makes every blow stronger", c = C.green, at = function(a)
		local z = workspace.Map.Training.dummy.Zone.Position
		z = V3(z.X, 0, z.Z)
		local s = smooth(a)
		return z + V3(-31 + 11 * s, 15 - 6 * s, 27 - 5 * s), z + V3(3, 4.5, -3), 60
	end },
	{ len = 3.1, word = "AWAKEN", line = "Wake new guardians. Give them new forms and new blades", c = C.purple, at = function(a)
		local s = smooth(a)
		return V3(-57 - 19 * s, 6.2 + s, 61 - 20 * s), V3(-77 - 20 * s, 8.6, 65 - 37 * s), 58 -- along the row of guardians, close
	end },
	{ len = 3.6, word = "CONQUER", line = LAST .. " islands. " .. lords .. " lords. Every one stronger than the last", c = C.orange, at = function(a)
		local s = a * 0.75 + smooth(a) * 0.25
		return V3(26, 46 + 22 * s, -170 - 290 * s), V3(34, 4 + 16 * s, -330 - 330 * s), 68
	end },
	{ len = 5.4, word = "TAKE THE VOID THRONE", line = "At the end of the road sits the one who put out the stars. That is your goal", c = Color3.fromRGB(226, 150, 255), void = true, at = function(a, _, x)
		local s = out(a * 1.05)
		local p, w = x.throne, x.way
		return p - w * (47 - 13 * s) + UP * (4 + 3.5 * s) + w:Cross(UP) * (9 - 13 * s), p + w * 10 + UP * (15 + 3 * s), 64
	end },
}
local DIP = 0.16 -- the cut: dark for a moment

local function build()
	local root = K.root("Intro", 46)
	ui.root = root
	root.Visible = false
	-- (lets touches through to nothing: whoever taps the picture must not strike or open anything meanwhile)
	ui.veil = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = u2(1, 4, 1, 4), Position = UDim2.fromOffset(-2, -2), Parent = root })
	ui.dark = new("Frame", { BackgroundColor3 = Color3.fromRGB(8, 5, 20), BackgroundTransparency = 1, Size = u2(1, 4, 1, 4), Position = UDim2.fromOffset(-2, -2), ZIndex = 2, Parent = root })
	ui.top = new("Frame", { BackgroundColor3 = Color3.fromRGB(8, 5, 20), Size = u2(1, 4, 0, 74), Position = u2(0, -2, 0, -80), ZIndex = 4, Parent = root })
	ui.bottom = new("Frame", { BackgroundColor3 = Color3.fromRGB(8, 5, 20), Size = u2(1, 4, 0, 74), Position = u2(0, -2, 1, 6), ZIndex = 4, Parent = root })
	-- a soft shade under the words, so that they can be read over any place
	ui.shade = new("Frame", { BackgroundColor3 = Color3.fromRGB(8, 5, 20), BackgroundTransparency = 1, Size = u2(1, 4, 0, 250), Position = u2(0, -2, 1, -320), ZIndex = 3, Parent = root })
	new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0.25) }), Parent = ui.shade })
	ui.word = K.text({ Name = "Word", Parent = root, Text = "", Size = u2(0.9, 0, 0, 84), Position = u2(0.5, 0, 1, -196), AnchorPoint = Vector2.new(0.5, 0.5), MaxSize = 76, ZIndex = 6 }, 5)
	ui.wordScale = new("UIScale", { Parent = ui.word })
	ui.line = K.label(root, "", 27, u2(0.5, 0, 1, -130), u2(0.86, 0, 0, 40), Color3.new(1, 1, 1), nil, 3, K.Body)
	ui.line.Name, ui.line.AnchorPoint, ui.line.ZIndex = "Line", Vector2.new(0.5, 0.5), 6
	ui.skip = K.button({ Parent = root, Size = UDim2.fromOffset(118, 48), Position = u2(1, -18, 0, 13), AnchorPoint = Vector2.new(1, 0), Color = C.grey, Text = "SKIP", TextSize = 22, OnClick = function()
		if now then
			now.stop = true
		end
	end })
	ui.skip.frame.Name, ui.skip.frame.ZIndex = "Skip", 9
end

local function letters(alpha)
	for _, l in ipairs({ ui.word, ui.line }) do
		l.TextTransparency = alpha
		local s = l:FindFirstChildOfClass("UIStroke")
		if s then
			s.Transparency = alpha
		end
	end
end

-- the world around another place than the hero: islands, dressing and lamps there, all at once (it is dark while this happens)
local function arrive(eye)
	State.eye = eye
	for _ = 1, 80 do
		if not Scene.Cull(eye) then
			break
		end
	end
end

local function finish(x)
	if x.over then
		return
	end
	x.over = true
	now = nil
	RunService:UnbindFromRenderStep("GuardianIntro")
	State.eye, State.eyeLook = nil, nil
	State.casting = false
	if x.king then
		x.king:kill()
	end
	if x.lamp then
		x.lamp:Destroy()
	end
	local cam = workspace.CurrentCamera
	cam.CameraType = Enum.CameraType.Custom
	cam.FieldOfView = x.fov
	if x.hrp.Parent then
		arrive(x.hrp.Position)
		State.eye = nil
		cam.CFrame = CFrame.lookAt(x.hrp.Position - x.dir * 15 + UP * 7, x.hrp.Position + UP * 1.5)
	end
	Ultimate.Controls(true)
	State.Emit("UltCutin", false)
	letters(1)
	ui.shade.BackgroundTransparency = 1
	ui.skip.frame.Visible = false
	ui.veil.Visible = false
	ui.dark.BackgroundTransparency = 0
	K.tween(ui.dark, 0.5, { BackgroundTransparency = 1 })
	K.tween(ui.top, 0.35, { Position = u2(0, -2, 0, -80) })
	K.tween(ui.bottom, 0.35, { Position = u2(0, -2, 1, 6) })
	task.delay(0.6, function()
		if not now then
			ui.root.Visible = false
		end
	end)
	if x.done then
		task.spawn(x.done)
	end
end

-- Plays it; done() is called when it is over or was skipped. False: not now.
function Intro.Play(done)
	local char = me.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if now or not hrp or State.casting or State.showing or State.stage or State.forging then
		return false
	end
	local look = hrp.CFrame.LookVector
	local dir = V3(look.X, 0, look.Z)
	dir = dir.Magnitude > 0.1 and dir.Unit or V3(0, 0, -1)
	local x = { hrp = hrp, hero = hrp.Position, dir = dir, right = dir:Cross(UP), t = 0, n = 0, fov = Epic.Settle(), done = done, throne = Config.StageCenter(LAST) + UP * 1, way = Config.StageDir(LAST - 1) }
	now = x
	State.casting = true
	State.Emit("CloseMenu")
	State.Emit("UltCutin", true)
	hrp.AssemblyLinearVelocity = Vector3.zero
	Ultimate.Controls(false)
	ui.root.Visible, ui.veil.Visible, ui.skip.frame.Visible = true, true, true
	ui.dark.BackgroundTransparency = 0
	letters(1)
	K.tween(ui.top, 0.4, { Position = u2(0, -2, 0, -4) })
	K.tween(ui.bottom, 0.4, { Position = u2(0, -2, 1, -70) })
	K.tween(ui.shade, 0.6, { BackgroundTransparency = 0.1 })
	local cam = workspace.CurrentCamera
	cam.CameraType = Enum.CameraType.Scriptable
	Sound.Play("epic_rise", 1, 0.35)

	local function enter(n)
		x.n, x.from = n, x.t
		local s = SHOTS[n]
		if s.void then
			-- the lord of the last realm, as tall as his throne room
			x.king = Rig.find("Enemies", "voidking", 34)
			x.lamp = new("Part", { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.one * 0.2, CFrame = CFrame.new(x.throne - x.way * 16 + UP * 20), Parent = workspace.ClientFx })
			new("PointLight", { Color = Color3.fromRGB(214, 170, 255), Range = 60, Brightness = 3.2, Shadows = false, Parent = x.lamp })
			Sound.Play("boss", 0.75, 0.5)
		elseif n > 1 then
			Sound.Play("whoosh", 0.9 + n * 0.05, 0.4)
		end
		ui.word.Text, ui.line.Text = s.word, s.line
		ui.word.TextColor3 = s.c
	end
	local function frame(dt)
		if x.stop or not hrp.Parent or me.Character ~= char then
			return finish(x)
		end
		x.t += math.min(dt, 0.1) -- a hitch does not swallow a shot
		local s = SHOTS[x.n]
		if not s or x.t - x.from >= s.len then
			if x.n >= #SHOTS then
				return finish(x)
			end
			enter(x.n + 1)
			s = SHOTS[x.n]
			local eye = s.at(0, 0, x)
			arrive(eye)
			State.eyeLook = s.void and { Config.Zones[#Config.Zones].id, LAST } or nil
		end
		local t = x.t - x.from
		local dip = s.void and 0.5 or DIP
		local eye, to, fov = s.at(t / s.len, t, x)
		State.eye = eye
		cam.CameraType = Enum.CameraType.Scriptable
		cam.CFrame = CFrame.lookAt(eye, to)
		cam.FieldOfView = fov
		-- dark over the cut, the words after it
		local dark = math.max(1 - math.clamp((t - dip * 0.5) / dip, 0, 1), math.clamp((t - s.len + DIP) / DIP, 0, 1))
		ui.dark.BackgroundTransparency = 1 - dark
		local come, go = math.clamp((t - dip - 0.12) / 0.22, 0, 1), math.clamp((t - s.len + 0.3) / 0.2, 0, 1)
		letters(1 - come * (1 - go))
		ui.wordScale.Scale = 1.28 - 0.28 * out(come) + 0.03 * t / s.len
		ui.line.Position = u2(0.5, 0, 1, -130 + 14 * (1 - out(come)))
		if x.king then
			local away = -x.way
			local k = x.king
			k:put(CFrame.lookAt(x.throne + x.way * 12, x.throne + x.way * 12 + away))
			-- he looks up, and howls
			if t > 1.5 and not x.cry then
				x.cry = true
				Sound.Play("boss", 0.6, 0.6)
			end
			BossAnim.Step(k, "voidking", "howl", math.max(0, t - 0.7), 1.5, os.clock(), dt)
		end
	end
	enter(1)
	local ok = pcall(frame, 0)
	if not ok then
		finish(x)
		return true
	end
	RunService:BindToRenderStep("GuardianIntro", Enum.RenderPriority.Camera.Value + 2, function(dt)
		local fine, err = pcall(frame, dt)
		if not fine then
			warn("[Intro]", err)
			finish(x)
		end
	end)
	-- a safety net in real time
	local total = 0
	for _, s in ipairs(SHOTS) do
		total += s.len
	end
	task.delay(total * 2 + 6, finish, x)
	return true
end

function Intro.Playing()
	return now ~= nil
end
function Intro.Stop()
	if now then
		now.stop = true
	end
end

function Intro.Start()
	build()
end

return Intro
