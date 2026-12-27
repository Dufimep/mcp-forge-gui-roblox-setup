-- StarterPlayer.StarterPlayerScripts.Client.Night (ModuleScript)
-- Night falls on every cast of yours: the world goes dark while the effects stay bright. Several casts can ask
-- at once; the darkest one is shown, and daylight returns to the realm's own look when the last one ends.
local Lighting = game:GetService("Lighting")

local State = require(script.Parent.State)
local K = require(script.Parent.UIKit)
local Fx = require(script.Parent.Fx)
local Air = require(script.Parent.Air)

local Night = {}
local WHITE = Color3.new(1, 1, 1)
local BASE = { Brightness = Lighting.Brightness, OutdoorAmbient = Lighting.OutdoorAmbient, Ambient = Lighting.Ambient, ExposureCompensation = Lighting.ExposureCompensation }
local bloom = Lighting:FindFirstChildOfClass("BloomEffect")
local GLOW = bloom and { Intensity = bloom.Intensity, Threshold = bloom.Threshold }

local grade = Instance.new("ColorCorrectionEffect")
grade.Name = "UltGrade"
grade.Parent = Lighting
Night.grade = grade

local asks = {} -- [key] = { props, token }
local shown -- the entry on screen
local count = 0

local function daylight()
	local look = State.look or BASE
	return { Brightness = look.Brightness, OutdoorAmbient = look.OutdoorAmbient, Ambient = BASE.Ambient, ExposureCompensation = BASE.ExposureCompensation }
end

local function show(entry)
	shown = entry
	local GLOW = State.look and State.look.bloom or GLOW
	if not entry then
		Air.Clear(0.6)
		if bloom then
			K.tween(bloom, 0.6, GLOW)
		end
		K.tween(grade, 0.6, { TintColor = WHITE, Saturation = 0, Brightness = 0, Contrast = 0 })
		K.tween(Lighting, 0.6, daylight())
		return
	end
	local props, day = entry.props, daylight()
	local dim = props.dim or 0.5
	local depth = math.clamp((1 - dim) / 0.5, 0, 1) -- 1 = full night
	local tint = (props.tint or WHITE):Lerp(Color3.fromRGB(40, 30, 80), 0.55)
	local function shade(c, k)
		return Color3.new(c.R * k * (0.4 + tint.R * 0.6), c.G * k * (0.4 + tint.G * 0.6), c.B * k * (0.4 + tint.B * 0.6)):Lerp(c, 1 - depth)
	end
	K.tween(grade, 0.25, { TintColor = props.tint or WHITE, Saturation = props.sat or 0, Brightness = (props.bright or 0) * 0.35, Contrast = (props.contrast or 0) * 0.8 })
	K.tween(Lighting, 0.3, { Brightness = day.Brightness * (props.sun or dim), OutdoorAmbient = shade(day.OutdoorAmbient, 0.35 + dim * 0.5), Ambient = shade(day.Ambient, 0.35 + dim * 0.5), ExposureCompensation = day.ExposureCompensation - 0.55 * (1 - dim) })
	if bloom then
		-- light spills over its edges in the dark; by day the same setting would wash the sky out
		K.tween(bloom, 0.25, { Intensity = GLOW.Intensity + (0.7 - GLOW.Intensity) * depth, Threshold = GLOW.Threshold + (1.3 - GLOW.Threshold) * depth })
	end
	-- thick tinted air hides the painted sky and the far islands
	if props.clear then -- a place of its own, high up: nothing hangs between the eye and its sky
		Air.Clear(0.2)
		return
	end
	local far = State.look and State.look.air or Color3.fromRGB(190, 222, 250)
	local night = Color3.fromRGB(34, 24, 70):Lerp(props.sky or props.tint or WHITE, 0.3)
	Air.Cover(0.35, { Color = far:Lerp(night, depth), Decay = far:Lerp(night, depth), Density = 0.42 * depth, Haze = 7 * depth, Glare = 0 })
end

local function darkest()
	local best
	for _, e in pairs(asks) do
		if not best or (e.props.dim or 0.5) < (best.props.dim or 0.5) then
			best = e
		end
	end
	return best
end

-- How much of the asked darkness really falls (1 = all of it). A technique is cast every few seconds: if each of them put
-- the light out, the game would be dark for good. Only the great scenes keep a real dusk.
local SHARE = { ult = 0.6, wish = 1, flash = 0.7, still = 0.9 }
local USUAL = 0.34

-- key: who asks ("ult", "tech", "beast", "summon"); asking again under the same key replaces the earlier ask.
function Night.Fall(key, props, seconds)
	count += 1
	local share = SHARE[key] or USUAL
	props = table.clone(props)
	props.dim = 1 - (1 - (props.dim or 0.5)) * share
	props.bright = math.max((props.bright or 0) * share, props.bright or 0)
	local entry = { props = props, token = count }
	asks[key] = entry
	local best = darkest()
	if best ~= shown then
		show(best)
	end
	Fx.After(math.max(0.1, seconds), function()
		if asks[key] == entry then
			asks[key] = nil
			local now = darkest()
			if now ~= shown then
				show(now)
			end
		end
	end)
end

-- takes an ask back before its time
function Night.Lift(key)
	if asks[key] then
		asks[key] = nil
		local now = darkest()
		if now ~= shown then
			show(now)
		end
	end
end

return Night
