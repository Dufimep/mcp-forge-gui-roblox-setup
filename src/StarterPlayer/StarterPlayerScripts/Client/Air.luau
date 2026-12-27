-- StarterPlayer.StarterPlayerScripts.Client.Air (ModuleScript)
-- What hangs between the eye and the sky. By default nothing: an Atmosphere would cover the lower half of the painted sky,
-- so distance is done with plain fog, which leaves the sky alone. The Atmosphere comes back only to cover the sky for a
-- while: when night falls on an ultimate, or when one realm's sky is changed for the next.
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")

local State = require(script.Parent.State)

local Air = {}
local cover = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
cover.Parent = nil
local turn = 0
local lifted = false

local function tween(seconds, props)
	TweenService:Create(cover, TweenInfo.new(seconds, Enum.EasingStyle.Sine), props):Play()
end

-- props: Color, Decay, Density, Haze, Glare
function Air.Cover(seconds, props)
	turn += 1
	if cover.Parent ~= Lighting then
		cover.Density, cover.Haze, cover.Glare = 0, 0, 0
		cover.Color = props.Color or cover.Color
		cover.Decay = props.Decay or cover.Decay
		cover.Parent = Lighting
	end
	tween(seconds, props)
end

function Air.Clear(seconds)
	if cover.Parent ~= Lighting then
		return
	end
	turn += 1
	local mine = turn
	tween(seconds, { Density = 0, Haze = 0, Glare = 0 })
	task.delay(seconds, function()
		if mine == turn then
			cover.Parent = nil
			-- plain fog does nothing under an Atmosphere: it comes in softly instead of all at once
			local far = State.look and State.look.fog
			if far and not lifted then
				Lighting.FogEnd = far * 4
				TweenService:Create(Lighting, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { FogEnd = far }):Play()
			end
		end
	end)
end

-- A place of its own (a dome of night, r studs wide): the realm's haze would lay its colour over it, warm brown over deep
-- blue. While it stands the haze is its own: k 0..1 how much of it is there, color what it looks like far away, thick how
-- much of the far side is that colour. nil: the realm's haze comes back.
function Air.Room(k, color, r, thick)
	local look = State.look
	if not k then
		lifted = false
		if look and look.fog then
			Lighting.FogStart, Lighting.FogEnd, Lighting.FogColor = 50, look.fog, look.air
		end
		return
	end
	if not (look and look.fog) then
		return
	end
	lifted = true
	local near = r * 0.4
	local start = 50 + (near - 50) * k
	local rate = 1 / math.max(1, look.fog - 50) * (1 - k) + thick / (r - near) * k
	Lighting.FogStart, Lighting.FogEnd, Lighting.FogColor = start, start + 1 / rate, look.air:Lerp(color, k)
end

function Air.Covered()
	return cover.Parent == Lighting
end

return Air
