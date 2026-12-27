-- StarterPlayer.StarterPlayerScripts.ClientMain (LocalScript)
-- Starts every client module and routes server effects to them as "Fx:<kind>" signals.
local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Client = script.Parent:WaitForChild("Client")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local Assets = ReplicatedStorage:WaitForChild("Assets")

local State = require(Client:WaitForChild("State"))
local order = { "Translate", "Sound", "Epic", "Cosmetics", "Gear", "Enemies", "BossFx", "Tech", "BeastFx", "WrathFx", "OverFx", "SummonFx", "Combat", "Ultimate", "World", "Scene", "Quality", "Hud", "FightHud", "Menus", "Menus2", "Menus3", "Menus4", "Menus5", "Menus6", "Menus8", "Duel", "DuelMenu", "Party", "Trade", "Admin", "HudPhone", "Intro", "Coach" }
local modules = {}
for _, name in ipairs(order) do
	modules[name] = require(Client:WaitForChild(name))
end
for _, name in ipairs(order) do
	local ok, err = pcall(modules[name].Start)
	if not ok then
		warn("[Client] " .. name .. " failed to start:", err)
	end
end
Remotes.Fx.OnClientEvent:Connect(function(kind, ...)
	State.Emit("Fx:" .. kind, ...)
end)
State.Start()

-- Preload what reveals and menus show first.
task.spawn(function()
	local list = {}
	for _, f in ipairs({ "Sounds" }) do
		for _, o in ipairs(Assets:WaitForChild(f):GetChildren()) do
			table.insert(list, o)
		end
	end
	local icons = require(ReplicatedStorage.Shared.Icons)
	for _, group in ipairs({ icons, icons.Vfx, icons.Sheets }) do
		for _, id in pairs(group) do
			if type(id) == "string" then
				table.insert(list, id)
			end
		end
	end
	pcall(function()
		ContentProvider:PreloadAsync(list)
	end)
end)
script:SetAttribute("Started", true)
