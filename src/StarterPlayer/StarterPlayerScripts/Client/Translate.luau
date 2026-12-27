-- StarterPlayerScripts.Client.Translate (ModuleScript)
-- Puts the game's own translation (Shared/Bahasa) where Roblox looks for it: a table under LocalizationService. From then on every
-- text on the screen that stands in it is shown in the language of the account; the code goes on writing English. Languages without
-- a list of their own come from Roblox's translation of the game (Creator Hub, Localization).
local LocalizationService = game:GetService("LocalizationService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Bahasa = require(ReplicatedStorage.Shared:WaitForChild("Bahasa"))

local Translate = {}

function Translate.Start()
	local locale = Players.LocalPlayer.LocaleId
	if type(locale) ~= "string" or locale:lower():sub(1, 2) ~= "id" then
		return
	end
	local entries, seen = {}, {}
	for _, x in ipairs(Bahasa.List()) do
		if not seen[x[1]] then
			seen[x[1]] = true
			table.insert(entries, { Key = "", Source = x[1], Context = "", Example = "", Values = { id = x[2] } })
		end
	end
	local t = Instance.new("LocalizationTable")
	t.Name = "Bahasa"
	t.SourceLocaleId = "en-us"
	t:SetEntries(entries)
	t.Parent = LocalizationService
end

return Translate
