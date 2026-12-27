-- StarterPlayer.StarterPlayerScripts.Client.Shine (ModuleScript)
-- How a title looks for its rank: the plain ones are plain letters; from Epic on light runs over them, the higher the livelier.
-- One loop moves them all, and only those that are really shown.
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local WHITE = Color3.new(1, 1, 1)
local rgb = Color3.fromRGB

local Shine = {}
local live = {} -- [label] = { grad, speed, wait, stroke, rank }

-- Two or more colours that flow; the first is also the last, so the loop has no seam
local FLOW = {
	Mythical = { rgb(255, 78, 110), rgb(255, 190, 120), rgb(255, 78, 200), rgb(255, 78, 110) },
	Divine = { rgb(120, 246, 255), rgb(190, 160, 255), rgb(255, 180, 240), rgb(140, 255, 200), rgb(120, 246, 255) },
}

local function band(c) -- the letters in their colour, with one streak of light
	local light = c:Lerp(WHITE, 0.85)
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, c),
		ColorSequenceKeypoint.new(0.4, c),
		ColorSequenceKeypoint.new(0.5, light),
		ColorSequenceKeypoint.new(0.6, c),
		ColorSequenceKeypoint.new(1, c),
	})
end
local function flow(list)
	local keys = {}
	for i, c in ipairs(list) do
		keys[i] = ColorSequenceKeypoint.new((i - 1) / (#list - 1), c)
	end
	return ColorSequence.new(keys)
end

-- Dresses a label for a title (nil: plain again). Safe to call as often as you like.
function Shine.Set(label, title)
	local old = live[label]
	local step = title and Config.Rarities[title.rank or "Common"].order or 0
	if old then
		if old.title == title then
			return
		end
		old.grad:Destroy()
		live[label] = nil
	end
	if not title then
		return
	elseif step < 4 then
		label.TextColor3 = title.c:Lerp(WHITE, step == 1 and 0.45 or 0.2)
		return
	end
	label.TextColor3 = WHITE
	local grad = Instance.new("UIGradient")
	grad.Rotation = 14
	local colors = FLOW[title.rank]
	grad.Color = colors and flow(colors) or band(title.c:Lerp(WHITE, 0.1))
	grad.Parent = label
	live[label] = { title = title, grad = grad, flows = colors ~= nil, speed = step == 4 and 0.45 or 0.7, rest = step == 4 and 3.2 or 1.4, at = 0 }
end

RunService.Heartbeat:Connect(function(dt)
	for label, x in pairs(live) do
		if not label.Parent then
			live[label] = nil
		else
			x.at += dt
			if x.flows then
				-- there and back, so no jump is ever seen
				local k = math.sin(x.at * 0.9)
				x.grad.Offset = Vector2.new(k * 0.45, 0)
			else
				-- a streak runs through, then it rests
				local k = (x.at * x.speed) % (1 + x.rest * x.speed)
				x.grad.Offset = Vector2.new(math.min(k, 1) * 1.7 - 0.85, 0)
			end
		end
	end
end)

return Shine
