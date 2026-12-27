-- StarterPlayer.StarterPlayerScripts.Client.Voice (ModuleScript)
-- What a guardian says: a line in Japanese (Shared.SoundPack2) and, for whoever called him, its English words at the foot of the
-- picture. The script of every line: NASKAH_FORGOTTEN_SALVATION.md. Voice: VOICEVOX:青山龍星
local Fx = require(script.Parent.Fx)
local Sound = require(script.Parent.Sound)
local UI = require(script.Parent.UIKit)

local Voice = {}
local shown -- the words on the screen now

-- the words, how long they stand on the screen, and how long the blows step back for them (over before the blow they announce)
Voice.Lines = {
	black1 = { "Light... sleep.", 2.1 },
	black3 = { "Black... Hour.", 1.45, 1.35, loud = true },
	black4 = { "It is over.", 1.2, 0.9 },
	worlds1 = { "Awaken... forgotten world.", 3.25, loud = true },
	worlds2 = { "There is only one hour.", 1.7 },
	worlds3 = { "Time... shatter.", 1.3, 1.1, loud = true },
	worlds4 = { "Now... you are saved.", 2.1, high = true }, -- (high: the buttons come back while he speaks, so it stands over the picture, not under it)
	over = { "Your time is up.", 1.6, 0.85, title = true }, -- (title: the buttons are still there, so the words stand under the headline, Client.Hud)
	undo = { "Not yet.", 1.2, 0.7, title = true },
	meet = { "At last... I found you.", 2.3 },
}

function Voice.Hush()
	if shown then
		shown:Destroy()
		shown = nil
	end
end

local function write(line)
	Voice.Hush()
	local root, gui = UI.root("Speech", 24)
	shown = gui
	local y = line.high and 0.25 or 0.8
	local label = UI.text({
		Parent = root, Text = line[1], Size = UDim2.new(0.86, 0, 0, line.loud and 54 or 40), Position = UDim2.new(0.5, 0, y, 14), AnchorPoint = Vector2.new(0.5, 0.5),
		TextColor3 = Color3.new(1, 1, 1), TextTransparency = 1, MaxSize = line.loud and 46 or 32, Name = "Line",
	}, line.loud and 3.5 or 3)
	local edge = label:FindFirstChildOfClass("UIStroke")
	if edge then
		edge.Transparency = 1
		UI.tween(edge, 0.16, { Transparency = 0 })
	end
	UI.tween(label, line.loud and 0.1 or 0.22, { TextTransparency = 0, Position = UDim2.fromScale(0.5, y) }, line.loud and Enum.EasingStyle.Back or Enum.EasingStyle.Quart)
	Fx.After(line[2], function()
		if shown == gui then
			UI.tween(label, 0.24, { TextTransparency = 1 })
			if edge then
				UI.tween(edge, 0.24, { Transparency = 1 })
			end
			Fx.After(0.26, function()
				if shown == gui then
					Voice.Hush()
				end
			end)
		end
	end)
end

-- x: { mine, center, at = its own clock or nil }; at: when the first word is spoken
function Voice.Say(x, at, key)
	local line, name = Voice.Lines[key], "vo_" .. key
	local after = x.at or Fx.After
	local lead = math.min(at, Sound.Lead(name))
	after(math.max(0, at - lead), function()
		local volume = 1
		if not x.mine then
			volume = 0.6 * math.clamp(1 - (workspace.CurrentCamera.CFrame.Position - x.center).Magnitude / 200, 0, 1)
		end
		if volume > 0.03 then
			Sound.Say(name, volume, lead + (line[3] or line[2]))
		end
	end)
	if x.mine and not line.title then
		after(at, function()
			write(line)
		end)
	end
end

return Voice
