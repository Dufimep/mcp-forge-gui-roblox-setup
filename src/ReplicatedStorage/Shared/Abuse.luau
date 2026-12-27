-- ReplicatedStorage.Shared.Abuse (ModuleScript)
-- "Admin abuse": wild minutes that only an admin can start, and that every server of the game then has at once
-- (Server.Services.AbuseService). What one of them multiplies stands here. Draws at the Spirit Gate and their odds are never touched.
local rgb = Color3.fromRGB
local A = {}

-- chi, coins, mats, veins, spirit: x times. luck: the luck of what foes drop. elites, lucky, loot, bond, points: like the events of
-- the week (Updates.Events). titan: world bosses come one after another. gift: everybody gets something small every so many seconds.
A.List = {
	{ id = "chi", name = "Chi Storm", text = "x3 Chi", icon = "Chi", c = rgb(96, 226, 255), chi = 3 },
	{ id = "coins", name = "Golden Hour", text = "x2 Coins from every island", icon = "Coin", c = rgb(255, 208, 84), coins = 2 },
	{ id = "ores", name = "Ore Fever", text = "x2 ores, rare veins x3", icon = "ore5", c = rgb(120, 236, 150), mats = 2, veins = 3 },
	{ id = "luck", name = "Fortune Moon", text = "Foes drop more and better jewels", icon = "Luck", c = rgb(196, 150, 255), luck = 2, loot = 1.6 },
	{ id = "hunt", name = "Elite Uprising", text = "Elites and Treasure Spirits everywhere", icon = "Elite", c = rgb(255, 96, 96), elites = 3, lucky = 4 },
	{ id = "spirit", name = "Endless Spirit", text = "The Spirit bar fills x3 as fast", icon = "Spirit", c = rgb(255, 130, 220), spirit = 3 },
	{ id = "titan", name = "Titan Invasion", text = "World bosses, one after another", icon = "Boss", c = rgb(255, 150, 70), titan = 2, call = true },
	{ id = "gifts", name = "Gift Rain", text = "A gift for everybody, every minute", icon = "Gifts", c = rgb(255, 120, 150), gift = 60 },
}
A.ById = {}
for i, e in ipairs(A.List) do
	e.index = i
	A.ById[e.id] = e
end
A.Minutes = { 5, 10, 30 }
A.Most = 3 -- at the same time
-- what falls from the Gift Rain, in turn
A.Rain = { { ores = 6 }, { flasks = 1 }, { dust = 40 }, { ores = 8, flasks = 1 } }

return A
