-- Client.HudPhone (ModuleScript)
-- The HUD looks the same everywhere. On a phone or tablet only this is different: while there is a fight the buttons of the windows
-- are folded away, so that nothing is hit by mistake and the picture stays free. One small tile brings them back.
local Players = game:GetService("Players")

local K = require(script.Parent.UIKit)
local State = require(script.Parent.State)
local Hud = require(script.Parent.Hud)
local new, C = K.new, K.C
local me = Players.LocalPlayer

local HudPhone = {}
function HudPhone.Isle() end

function HudPhone.Start()
	if not K.isTouch() then
		return
	end
	local ui, root = Hud.ui, Hud.root
	ui.toastMost = 2 -- never more than two lines of news at once

	-- everything that opens a window, in one layer of the same size
	local shelf = new("Frame", { Name = "Shelf", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = root })
	for _, f in ipairs({ ui.dockF, ui.utilRow, ui.bag, ui.store, root:FindFirstChild("FightRow"), root:FindFirstChild("AdminButton") }) do
		f.Parent = shelf
	end
	local b = K.button({ Parent = root, Size = UDim2.fromOffset(110, 46), Position = UDim2.fromOffset(16, 216), Color = C.blue, Text = "Menu", TextSize = 20, OnClick = function()
		HudPhone.Fold(not HudPhone.folded)
	end })
	b.frame.Name = "Unfold"
	b.frame.Visible = false

	local fight = false
	function HudPhone.Fold(on)
		HudPhone.folded = on
		shelf.Visible = not on
		b.frame.Visible = fight
		b.frame.Position = UDim2.fromOffset(16, on and 170 or 462) -- under the money, or under the open buttons
		b.set(on and "Menu" or "Hide", on and C.blue or C.grey)
	end
	-- the training isle has no use for windows
	function HudPhone.Isle(on, status) -- status: but for the one button of the lesson about Status
		shelf.Visible = status == true or not on and not HudPhone.folded
		b.frame.Visible = not on and fight
	end
	local function step()
		if State.isle then
			return
		end
		local now = State.stage ~= nil or me:GetAttribute("InTitan") == true
		if now ~= fight then
			fight = now
			HudPhone.Fold(now)
		end
	end

	-- the size of the round buttons is the player's own wish (Settings)
	local size
	State.On("Stats", function(d)
		if size ~= d.settings.btnSize and ui.placeSkills then
			size = d.settings.btnSize
			ui.placeSkills()
		end
	end)
	HudPhone.Fold(false)
	step()
	task.spawn(function()
		while task.wait(0.2) do
			step()
		end
	end)
end

return HudPhone
