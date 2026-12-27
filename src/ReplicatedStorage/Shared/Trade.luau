-- ReplicatedStorage.Shared.Trade (ModuleScript)
-- What may change hands between two players, and what may not. The window and the server (TradeService) read the same rules.
--   may      weapons and crowns of one's own making, jewels, ores and materials, flasks
--   may not  Coins, Moon Pearls, Seals, Souls and every other money; guardians, beasts, titles; recipe pieces and month treasures;
--            jewels that came from the Spirit Gate or the Pearl Shop (they are bound)
local Shared = script.Parent
local Forge = require(Shared:WaitForChild("Forge"))
local Talismans = require(Shared:WaitForChild("Talismans"))
local Potions = require(Shared:WaitForChild("Potions"))
local Formulas = require(Shared:WaitForChild("Formulas"))

local T = {}
T.Need = 6 -- islands cleared before anybody trades
T.Most = 8 -- different things on a side
T.Ask, T.Again, T.No = 20, 12, 60 -- seconds: an invitation stands; before the next one; after a no
T.Cool = 4 -- seconds between a change and "ready"
T.Last = 3 -- seconds both look at the finished deal before it can be sealed
T.Ahead = 4 -- realms: how far beyond their own road somebody may be given things
T.JewelAhead = 12 -- the same for jewels, in power (islands)

-- A thing in somebody's save by its key: "gear:x12", "jewel:t5", "mat:o3" (ores and materials), "flask:might".
-- Returns { key, kind, id, n = how many there are, item = the piece or jewel itself }, or nil and why it cannot be offered.
function T.Look(data, key)
	local kind, id = string.match(type(key) == "string" and #key < 40 and key or "", "^(%a+):([%w_]+)$")
	if kind == "gear" then
		local made = data.gear.made[id]
		if not made then
			return nil, "You don't have that"
		elseif data.gear.weapon == id or data.gear.crown == id then
			return nil, "Take it off first"
		end
		return { key = key, kind = kind, id = id, n = 1, item = made }
	elseif kind == "jewel" then
		local item = data.talismans[id]
		if not item then
			return nil, "You don't have that"
		elseif item.b then
			return nil, "This jewel is bound to you"
		end
		for _, k in pairs(data.worn) do
			if k == id then
				return nil, "Take it off first"
			end
		end
		return { key = key, kind = kind, id = id, n = 1, item = item }
	elseif kind == "mat" and Forge.MatById[id] then
		local n = Forge.Has(data, id)
		return n > 0 and { key = key, kind = kind, id = id, n = n } or nil, "You don't have that"
	elseif kind == "flask" and Potions.ById[id] then
		local n = data.flasks[id] or 0
		return n > 0 and { key = key, kind = kind, id = id, n = n } or nil, "You don't have that"
	end
	return nil, "That can't be traded"
end

-- Everything somebody could offer, the best first. what: "gear", "jewel", "mat" or "flask"
function T.List(data, what)
	local list = {}
	local from = what == "gear" and data.gear.made or what == "jewel" and data.talismans or what == "mat" and data.mats or data.flasks
	for id in pairs(from) do
		local x = T.Look(data, what .. ":" .. id)
		if x then
			x.worth = T.Worth(x)
			table.insert(list, x)
		end
	end
	table.sort(list, function(a, b)
		return a.worth > b.worth or a.worth == b.worth and a.key < b.key
	end)
	return list
end

-- About what one of it is worth, in Dust. Only for the order in the window and for the warning about a lopsided deal.
function T.Worth(x)
	if x.kind == "gear" then
		return math.floor(16 * x.item.g * (x.item.q / 50) ^ 2.4 * (1 + 0.12 * (x.item.l or 0)) + 0.5)
	elseif x.kind == "jewel" then
		return math.floor(Talismans.Salvage[x.item.r] * (2 + x.item.p / 12) * (1 + 0.15 * (x.item.l or 0)) + 0.5)
	elseif x.kind == "mat" then
		local m = Forge.MatById[x.id]
		return m.vein and Forge.MeltDust(x.id) or m.core and Forge.MeltDust(x.id) or Forge.MeltDust(x.id) / 8
	end
	return 14
end
function T.Total(offer)
	local sum = 0
	for _, x in ipairs(offer) do
		sum += T.Worth(x) * (x.count or 1)
	end
	return sum
end

-- Can this player use it already? What is far beyond their road stays where it is, so that nobody is carried past the game.
function T.Fits(data, x)
	local realm = Forge.Realm(data) + T.Ahead
	local need
	if x.kind == "gear" then
		need = x.item.g
	elseif x.kind == "jewel" then
		return x.item.p <= Formulas.lootPower(data) + T.JewelAhead
	elseif x.kind == "mat" then
		local m = Forge.MatById[x.id]
		need = m.vein and 0 or m.grade or m.event and 0 or m.realm
	end
	return (need or 0) <= realm + 0.5
end

return T
