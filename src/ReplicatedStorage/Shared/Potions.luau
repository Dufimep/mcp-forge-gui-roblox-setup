-- ReplicatedStorage.Shared.Potions (ModuleScript)
-- Flasks: brewed at the Forge from what foes and islands give, kept in the bag and drunk whenever it suits. data.flasks holds how
-- many there are, data.potions how many seconds of each are still at work (it only runs while you play).
local Shared = script.Parent
local Config = require(Shared:WaitForChild("Config"))
local rgb = Color3.fromRGB
local P = {}

-- key: the effect; seconds: what one flask adds; ore, mat, core: what goes in; line/points: a bonus while it works
P.List = {
	{ key = "chi", name = "Chi Tonic", text = "x2 Chi", seconds = 600, c = rgb(90, 220, 255), ore = 2, mat = 5 },
	{ key = "coins", name = "Merchant's Brew", text = "x2 Coins", seconds = 600, c = rgb(255, 206, 84), ore = 5, mat = 4 },
	{ key = "might", name = "Tiger Draught", text = "+25% damage", seconds = 900, c = rgb(255, 96, 84), ore = 3, mat = 4, line = "dmg", points = 25 },
	{ key = "ward", name = "Turtle Draught", text = "-15% damage taken", seconds = 900, c = rgb(110, 200, 130), ore = 4, mat = 3, line = "guard", points = 15 },
	{ key = "fortune", name = "Fox Luck", text = "+40% loot luck, more rare veins", seconds = 900, c = rgb(255, 160, 70), ore = 3, mat = 6, line = "luck", points = 40 },
	{ key = "harvest", name = "Harvest Moon", text = "x2 ores and materials", seconds = 900, c = rgb(196, 160, 255), ore = 2, mat = 8 },
	{ key = "spirit", name = "Spirit Dew", text = "+40% Spirit gained", seconds = 900, c = rgb(170, 110, 255), ore = 3, mat = 5, line = "spirit", points = 40 },
	{ key = "bond", name = "Oath Nectar", text = "x2 Bond with your guardian", seconds = 900, c = rgb(255, 130, 190), ore = 3, mat = 5 },
}
P.ById = {}
for i, p in ipairs(P.List) do
	p.index = i
	P.ById[p.key] = p
end
P.Most, P.Cap = 99, 7200 -- flasks of a kind in the bag; seconds of one effect at once

local function realm(data)
	return math.clamp(math.ceil((data.bestStage or 0) / 3), 1, #Config.Zones)
end
-- A brew follows your road: what grows on the newest realm you have cleared.
function P.Cost(def, data)
	local r = realm(data)
	local pays = Config.Stages[r * 3].coins
	local unit = 10 ^ math.max(0, math.floor(math.log10(math.max(1, pays * 0.5))) - 1)
	return { coins = math.floor(pays * 0.5 / unit + 0.5) * unit, mats = { { "m" .. r, def.mat }, { "o" .. r * 3 - 2, def.ore } } }
end
-- the bonuses of what is at work, in points
function P.Add(sum, data)
	local on = false
	for _, p in ipairs(P.List) do
		if (data.potions and data.potions[p.key] or 0) > 0 then
			on = true
			if p.line then
				sum[p.line] += p.points
			end
		end
	end
	return on
end
function P.On(data, key)
	return (data.potions and data.potions[key] or 0) > 0
end
return P
