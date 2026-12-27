-- ReplicatedStorage.Shared.Gate (ModuleScript)
-- The Spirit Gate: what each banner can give and how likely it is, what Moon Pearls buy, and what is sold for Robux.
-- The server rolls from these very tables and the Details page prints them, so what you read is what is rolled.
-- chance: percent; every pool adds up to exactly 100. top: the prize the banner is about; star: the one on its poster;
-- epic: something of the second rank, sure to come at least once in every ten draws.
local rgb = Color3.fromRGB
local G = {}

G.PerSeal = 100 -- Moon Pearls for one Spirit Seal
G.Ten = 10

local function item(chance, def)
	def.chance = chance
	return def
end
-- cost: Seals a draw. soft: from this draw on the chance of the top prize climbs; pity: here it is certain.
G.Banners = {
	{ id = "sovereign", name = "Crown of the Eclipse", kind = "guardian", cost = 3, soft = 60, pity = 80, star = "eclipse", promise = "a guardian of the highest rank", c = rgb(255, 190, 90), c2 = rgb(120, 40, 200), sky = "sky_gold",
		line = "The day ends when it lifts its hand", pool = {
			item(0.4, { guardian = "eclipse", top = true, star = true }), item(0.14, { guardian = "crimson", top = true }), item(0.13, { guardian = "wyrm", top = true }), item(0.13, { guardian = "chrono", top = true }),
			item(1.2, { talisman = 6, epic = true }), item(5, { talisman = 5, epic = true }), item(5, { souls = 25, epic = true }),
			item(18, { relics = 200 }), item(18, { dust = 250 }), item(16, { potion = "chi", seconds = 3600 }), item(10, { potion = "coins", seconds = 3600 }), item(26, { souls = 8 }) } },
	{ id = "limited", name = "Limited Spirit", kind = "guardian", cost = 2, soft = 62, pity = 80, star = "LIMITED", promise = "a guardian", c = rgb(255, 120, 150), c2 = rgb(120, 20, 70), sky = "sky_moon",
		line = "Two weeks, then the Gate closes on it", pool = {
			item(0.5, { guardian = "LIMITED", top = true, star = true }), item(0.1, { guardian = "prism", top = true }), item(0.2, { guardian = "reaper", top = true }), item(0.2, { guardian = "fan", top = true }),
			item(3, { talisman = 5, epic = true }), item(4, { souls = 15, epic = true }), item(3, { dust = 400, epic = true }),
			item(17, { relics = 120 }), item(17, { dust = 140 }), item(17, { potion = "chi", seconds = 1800 }), item(12, { souls = 5 }), item(26, { scale = 5 }) } },
	{ id = "wander", name = "Wandering Spirits", kind = "guardian", cost = 1, soft = 45, pity = 60, promise = "a guardian", c = rgb(190, 120, 255), c2 = rgb(70, 30, 150), sky = "sky_moon",
		line = "They walk between the worlds, all year round", pool = {
			item(0.3, { guardian = "prism", top = true }), item(0.7, { guardian = "reaper", top = true }), item(0.7, { guardian = "fan", top = true }),
			item(6, { talisman = 4, epic = true }), item(4, { souls = 10, epic = true }),
			item(16.3, { souls = 3 }), item(18, { relics = 60 }), item(18, { dust = 80 }), item(18, { potion = "chi", seconds = 900 }), item(18, { scale = 3 }) } },
	{ id = "beasts", name = "Beasts of Legend", kind = "beast", cost = 1, soft = 38, pity = 50, promise = "a beast", c = rgb(255, 170, 80), c2 = rgb(140, 50, 20), sky = "sky_gold",
		line = "Become what the old songs feared", pool = {
			item(0.4, { beast = "prismdrake", top = true }), item(0.8, { beast = "starroc", top = true }), item(1.3, { beast = "tiger", top = true }),
			item(6, { talisman = 4, epic = true }), item(4, { souls = 10, epic = true }),
			item(15.5, { souls = 3 }), item(18, { relics = 60 }), item(18, { dust = 80 }), item(18, { potion = "chi", seconds = 900 }), item(18, { scale = 3 }) } },
	{ id = "dream", name = "Dream Menagerie", kind = "summon", cost = 1, soft = 22, pity = 30, promise = "a Legendary summon or better", c = rgb(110, 220, 255), c2 = rgb(30, 80, 170), sky = "sky_moon",
		line = "Small companions from a sleeping world", pool = {
			item(0.7, { summon = "drakeling", top = true }), item(2, { summon = "stardancer", top = true }), item(2, { summon = "phantom", top = true }),
			item(7, { summon = "yetikin", epic = true }), item(7, { summon = "gearling", epic = true }),
			item(21.3, { relics = 60 }), item(20, { dust = 80 }), item(20, { potion = "coins", seconds = 900 }), item(20, { scale = 3 }) } },
}
G.ById = {}
for _, b in ipairs(G.Banners) do
	G.ById[b.id] = b
end

-- The limited guardian changes by itself every two weeks, the same day for everybody.
G.Limited = { "crimson", "wyrm", "chrono" }
local SPAN, FIRST = 14 * 86400, 1797206400 -- Monday, 14 December 2026, UTC
function G.LimitedNow(now)
	local n = math.floor((now - FIRST) / SPAN)
	return G.Limited[n % #G.Limited + 1], FIRST + (n + 1) * SPAN, G.Limited[(n + 1) % #G.Limited + 1]
end
-- What is in a banner right now, with the limited guardian filled in.
function G.Pool(banner, now)
	local list = {}
	for i, x in ipairs(banner.pool) do
		list[i] = x
		if x.guardian == "LIMITED" then
			list[i] = table.clone(x)
			list[i].guardian = G.LimitedNow(now)
		end
	end
	return list
end
-- What stands on the poster of a banner today (nil: every top prize alike).
function G.Star(banner, now)
	return banner.star == "LIMITED" and G.LimitedNow(now) or banner.star
end

-- The true chances of the very next draw, in percent. at = { n = draws since the last top prize, ten = draws since
-- something Epic, sure = the last top prize was not the one on the poster, so the next one is }.
function G.Odds(banner, at, now)
	local pool = G.Pool(banner, now)
	local n = (at and at.n or 0) + 1
	local base, epic, star = 0, 0, 0
	for _, x in ipairs(pool) do
		if x.top then
			base += x.chance
			star += x.star and x.chance or 0
		elseif x.epic then
			epic += x.chance
		end
	end
	local top = n >= banner.pity and 100 or n < banner.soft and base or base + (100 - base) * (n - banner.soft + 1) / (banner.pity - banner.soft + 1)
	local ten = (at and at.ten or 0) + 1 >= G.Ten
	local list = {}
	for i, x in ipairs(pool) do
		local c
		if x.top then
			if star > 0 and at and at.sure then
				c = x.star and top or 0
			else
				c = x.chance / base * top
			end
		elseif ten then
			c = x.epic and x.chance / epic * (100 - top) or 0
		else
			c = x.chance / (100 - base) * (100 - top)
		end
		list[i] = { item = x, chance = c }
	end
	return list, top
end
-- roll: 0..1
function G.Pick(odds, roll)
	local left, last = roll * 100, nil
	for _, o in ipairs(odds) do
		if o.chance > 0 then
			left -= o.chance
			last = o.item
			if left < 0 then
				return last
			end
		end
	end
	return last
end
-- Where a banner's counters stand in a save.
function G.At(data, banner)
	return { n = data.pity[banner.id] or 0, ten = data.tens and data.tens[banner.id] or 0, sure = data.sure and data.sure[banner.id] or false }
end
-- What count draws cost somebody who owns these Seals: how many Seals go, and how many Pearls for the rest.
function G.Price(banner, count, seals)
	local want = banner.cost * count
	local use = math.min(want, seals)
	return use, (want - use) * G.PerSeal
end

-- For Moon Pearls ---------------------------------------------------------------------------------------------------
-- perDay: how many of it a day. random: leads to a roll, so Pearls that were bought for Robux do not pay for it where
-- Roblox forbids paid random items. perk: kept for good. contract: a drawn guardian without a draw.
G.Shop = {
	{ key = "seal", name = "Spirit Seal", price = 100, seals = 1, random = true, c = rgb(200, 140, 255), icon = "seal", text = "Opens the Gate" },
	{ key = "chi", name = "x2 Chi 30 min", price = 60, perDay = 3, gives = { potion = "chi", seconds = 1800 }, c = rgb(120, 220, 255), icon = "PotionPower", text = "Double Chi" },
	{ key = "coins", name = "x2 Coins 30 min", price = 60, perDay = 3, gives = { potion = "coins", seconds = 1800 }, c = rgb(255, 210, 80), icon = "PotionCoins", text = "Double Coins" },
	{ key = "souls", name = "10 Souls", price = 120, perDay = 5, gives = { souls = 10 }, c = rgb(150, 130, 255), icon = "flame", text = "For awakening" },
	{ key = "dust", name = "400 Dust", price = 90, perDay = 5, gives = { dust = 400 }, c = rgb(230, 200, 150), icon = "Dust", text = "Upgrades jewels" },
	{ key = "relics", name = "100 Relics", price = 110, perDay = 3, random = true, gives = { relics = 100 }, c = rgb(255, 130, 170), icon = "Relic", text = "For Spirit Eyes and the Workshop" },
	{ key = "purse", name = "Purse of Coins", price = 100, perDay = 3, random = true, gives = { scale = 12 }, c = rgb(255, 200, 70), icon = "Coin", text = "Grows with your road" },
	{ key = "epic", name = "Epic Jewel", price = 260, perDay = 2, random = true, gives = { talisman = 4 }, c = rgb(186, 104, 255), icon = "shard", text = "1 of 3 kinds, 2 of 14 powers, all equally likely" },
	{ key = "legend", name = "Legendary Jewel", price = 950, perDay = 1, random = true, gives = { talisman = 5 }, c = rgb(255, 186, 46), icon = "shard", text = "1 of 3 kinds, 3 of 14 powers, 1 of 10 souls, all equally likely" },
	{ key = "rest", name = "Long Rest", price = 1800, perk = "rest", c = rgb(150, 170, 255), icon = "Rebirth", text = "Offline training for 24 hours at full strength" },
	{ key = "slot", name = "Extra Summon Slot", price = 2400, perk = "slot", c = rgb(120, 230, 160), icon = "Summons", text = "One more summon, for good" },
	{ key = "vip", name = "VIP", price = 3600, perk = "vip", c = rgb(255, 180, 90), icon = "Titles", text = "+25% Rank and season points, and the title" },
	{ key = "x2coins", name = "Double Coins Forever", price = 5200, perk = "coins", c = rgb(255, 210, 80), icon = "PotionCoins", text = "x2 Coins, for good" },
	{ key = "x2chi", name = "Double Chi Forever", price = 6000, perk = "chi", c = rgb(120, 220, 255), icon = "PotionPower", text = "x2 Chi, for good" },
	{ key = "contract", name = "Limited Contract", price = 18000, contract = "LIMITED", c = rgb(255, 110, 150), icon = "Guardians", text = "The limited guardian of these two weeks, without a draw" },
	{ key = "crown", name = "Sovereign Contract", price = 28000, contract = "eclipse", c = rgb(255, 190, 90), icon = "Guardians", text = "The Eclipse Sovereign, without a draw" },
}
G.ShopByKey = {}
for i, x in ipairs(G.Shop) do
	x.index = i
	G.ShopByKey[x.key] = x
end

-- Sold for Robux ----------------------------------------------------------------------------------------------------
-- Make a developer product with exactly this name in the Creator Hub and it appears in the store by itself, with the
-- price you gave it there. Without one it is not shown. robux: only a suggestion. random: buys draws, so it is hidden
-- where Roblox does not allow paid random items. perk: kept for good. CARA_UPDATE.md explains it step by step.
-- pearls: Moon Pearls; double: twice as many the first time. blessing: days of the Moon Blessing.
G.Blessing = { days = 30, now = 300, daily = 120 }
local pearl = rgb(190, 225, 255)
G.Products = {
	{ key = "starter", name = "Starter Pack", robux = 49, once = true, c = rgb(255, 200, 80), icon = "Gifts", text = "800 Moon Pearls, 50 Souls, 1500 Dust, x2 Chi and x2 Coins for 2 hours", pearls = 800, gives = { { souls = 50 }, { dust = 1500 }, { potion = "chi", seconds = 7200 }, { potion = "coins", seconds = 7200 } } },
	{ key = "blessing", name = "Moon Blessing", robux = 149, blessing = true, c = pearl, icon = "pearl", text = "300 Moon Pearls now and 120 more on every day you play, for 30 days" },
	{ key = "pearls500", name = "500 Moon Pearls", robux = 49, pearls = 500, double = true, c = pearl, icon = "pearl" },
	{ key = "pearls1100", name = "1100 Moon Pearls", robux = 99, pearls = 1100, double = true, c = pearl, icon = "pearl" },
	{ key = "pearls3000", name = "3000 Moon Pearls", robux = 249, pearls = 3000, double = true, c = pearl, icon = "pearl" },
	{ key = "pearls6500", name = "6500 Moon Pearls", robux = 499, pearls = 6500, double = true, c = pearl, icon = "pearl" },
	{ key = "pearls14000", name = "14000 Moon Pearls", robux = 999, pearls = 14000, double = true, c = pearl, icon = "pearl" },
	{ key = "pearls30000", name = "30000 Moon Pearls", robux = 1999, pearls = 30000, double = true, c = pearl, icon = "pearl" },
	{ key = "seals1", name = "1 Spirit Seal", robux = 9, random = true, c = rgb(190, 130, 255), icon = "seal", text = "Straight to the Gate", gives = { { sealsPaid = 1 } } },
	{ key = "seals10", name = "10 Spirit Seals", robux = 79, random = true, c = rgb(190, 130, 255), icon = "seal", text = "Straight to the Gate", gives = { { sealsPaid = 10 } } },
	{ key = "seals55", name = "55 Spirit Seals", robux = 399, random = true, c = rgb(190, 130, 255), icon = "seal", text = "5 of them are a present", gives = { { sealsPaid = 55 } } },
	{ key = "limited", name = "Limited Guardian Contract", robux = 1199, c = rgb(255, 110, 150), icon = "Guardians", text = "The limited guardian of these two weeks, without a draw", contract = "LIMITED" },
	{ key = "sovereign", name = "Sovereign Contract", robux = 1999, c = rgb(255, 190, 90), icon = "Guardians", text = "The Eclipse Sovereign, without a draw", contract = "eclipse" },
	{ key = "chi", name = "Double Chi Forever", robux = 299, perk = "chi", c = rgb(120, 220, 255), icon = "PotionPower", text = "x2 Chi, for good" },
	{ key = "coins", name = "Double Coins Forever", robux = 249, perk = "coins", c = rgb(255, 210, 80), icon = "PotionCoins", text = "x2 Coins, for good" },
	{ key = "slot", name = "Extra Summon Slot", robux = 149, perk = "slot", c = rgb(120, 230, 160), icon = "Summons", text = "One more summon at your side, for good" },
	{ key = "rest", name = "Long Rest", robux = 99, perk = "rest", c = rgb(150, 170, 255), icon = "Rebirth", text = "Offline training for 24 hours at full strength" },
	{ key = "vip", name = "VIP", robux = 199, perk = "vip", c = rgb(255, 180, 90), icon = "Titles", text = "+25% Rank and season points, and the VIP title" },
	{ key = "chi1h", name = "x2 Chi 1 Hour", robux = 19, c = rgb(120, 220, 255), icon = "PotionPower", text = "Double Chi for one hour", gives = { { potion = "chi", seconds = 3600 } } },
	{ key = "coins1h", name = "x2 Coins 1 Hour", robux = 19, c = rgb(255, 210, 80), icon = "PotionCoins", text = "Double Coins for one hour", gives = { { potion = "coins", seconds = 3600 } } },
}
G.ProductByKey = {}
for i, p in ipairs(G.Products) do
	p.index = i
	G.ProductByKey[p.key] = p
end
return G
