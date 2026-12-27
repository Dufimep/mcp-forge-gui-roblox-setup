-- ServerScriptService.Server.Services.LootService (ModuleScript)
-- Talismans: drops, wearing, upgrading, breaking down, and the powers their souls give. Rolls happen here only.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Talismans = require(ReplicatedStorage.Shared.Talismans)
local Forge = require(ReplicatedStorage.Shared.Forge)

local LootService = {}
local S, Hit
local rng = Random.new()
local stats = {} -- [player] = what is worn, added up
local strikes = {}
local beats = {} -- [player] = strikes since weapon and guardian last struck together

function LootService.Init(services)
	S = services
	Hit = services.Hit
end

function LootService.Mods(player)
	local m = stats[player]
	local data = S.Data.Get(player) or {}
	if not m or m.beside ~= data.guardian then -- another guardian: another bond with the weapon in hand
		m = table.clone(Talismans.Stats(data))
		m.beside = data.guardian
		stats[player] = m
	end
	return m
end

function LootService.Changed(player)
	stats[player] = nil
	S.Stage.Refresh(player)
	S.Sync.MarkDirty(player)
end

local function count(data)
	local n = 0
	for _ in pairs(data.talismans) do
		n += 1
	end
	return n
end

local function wornAt(data, key)
	for slot, k in pairs(data.worn) do
		if k == key then
			return slot
		end
	end
	return nil
end

-- Puts a talisman in the bag (or straight into Dust when the bag is full) and shows it at pos.
function LootService.Give(player, item, pos)
	local data = S.Data.Get(player)
	local dust
	if count(data) >= Talismans.Bag then
		dust = Talismans.Salvage[item.r]
		data.dust += dust
	else
		local key = "t" .. data.nextTalisman
		data.nextTalisman += 1
		data.talismans[key] = item
		-- the first one of each kind goes straight on
		if not data.worn["s" .. item.s] then
			data.worn["s" .. item.s] = key
			LootService.Changed(player)
		end
	end
	data.stats.talismans += 1
	S.Sync.Fx(player, "Loot", item, pos, dust)
	S.Sync.MarkDirty(player)
	return item
end

-- luck: extra shares on top of what the player wears; best: at least this rarity
function LootService.Drop(player, power, pos, luck, best, exact)
	return LootService.Give(player, Talismans.Roll(rng, power, (luck or 0) + LootService.Mods(player).luck + S.Abuse.Factor("luck") - 1, best, exact), pos)
end

function LootService.Wear(player, key)
	local data = S.Data.Get(player)
	local item = type(key) == "string" and data.talismans[key]
	if not item then
		return false, "You don't have that jewel"
	end
	local slot = "s" .. item.s
	data.worn[slot] = data.worn[slot] ~= key and key or nil
	LootService.Changed(player)
	return true
end

function LootService.WearBest(player)
	local data = S.Data.Get(player)
	local top = {}
	for key, item in pairs(data.talismans) do
		local score, slot = Talismans.Score(item), "s" .. item.s
		if not top[slot] or score > top[slot].score or score == top[slot].score and key < top[slot].key then
			top[slot] = { key = key, score = score }
		end
	end
	for slot, t in pairs(top) do
		data.worn[slot] = t.key
	end
	LootService.Changed(player)
	return true
end

function LootService.Upgrade(player, key)
	local data = S.Data.Get(player)
	local item = type(key) == "string" and data.talismans[key]
	if not item then
		return false, "You don't have that jewel"
	end
	if (item.l or 0) >= Talismans.MaxLevel then
		return false, "Already at max level"
	end
	local cost = Talismans.UpgradeCost(item)
	if data.dust < cost then
		return false, "Not enough Dust. Break down jewels you don't need"
	end
	data.dust -= cost
	item.l = (item.l or 0) + 1
	S.Sync.Fx(player, "TalismanUp", key, item.l)
	LootService.Changed(player)
	return true
end

function LootService.Salvage(player, key)
	local data = S.Data.Get(player)
	local item = type(key) == "string" and data.talismans[key]
	if not item then
		return false, "You don't have that jewel"
	end
	if wornAt(data, key) then
		return false, "Take it off first"
	end
	data.talismans[key] = nil
	data.dust += Talismans.Salvage[item.r] + math.floor((item.l or 0) * 2 * Talismans.Strength[item.r])
	S.Sync.MarkDirty(player)
	return true
end

-- Breaks everything up to a rarity that is not worn.
function LootService.SalvageAll(player, upTo)
	local data = S.Data.Get(player)
	upTo = math.clamp(math.floor(tonumber(upTo) or 1), 1, 4)
	local n, dust = 0, 0
	for key, item in pairs(data.talismans) do
		if item.r <= upTo and (item.l or 0) == 0 and not wornAt(data, key) then
			data.talismans[key] = nil
			n += 1
			dust += Talismans.Salvage[item.r]
		end
	end
	data.dust += dust
	S.Sync.MarkDirty(player)
	return true, n > 0 and (n .. " broken down: +" .. dust .. " Dust") or "Nothing to break down"
end

-- Souls ------------------------------------------------------------------------------------------------------
function LootService.Soul(player, id)
	return LootService.Mods(player).souls[id] == true
end

local function bolt(player, factor, from, skip)
	local data = S.Data.Get(player)
	local t = Hit.Nearest(player, from, 60, skip)
	if t and not t.duel then
		S.Sync.Fx(player, "SoulFx", "bolt", t.e.pos)
		Hit.Report(player, "Tech", { Hit.One(player, t, math.max(1, data.chi) * factor, { stun = 0.3 }, from, "Tech", 0.2) }, 0.5, "soul")
	end
end
LootService.Bolt = bolt

function LootService.OnStrike(player, pos)
	if LootService.Soul(player, "thunder") then
		strikes[player] = (strikes[player] or 0) + 1
		if strikes[player] >= 8 then
			strikes[player] = 0
			bolt(player, 4, pos)
		end
	end
	-- a weapon and a guardian of one kind: every so many strikes both come down on the same foe
	local bond = Forge.Chemistry[LootService.Mods(player).pair]
	if bond then
		beats[player] = (beats[player] or 0) + 1
		if beats[player] >= bond.every then
			local t = Hit.Nearest(player, pos, 30)
			if t and not t.duel then
				beats[player] = 0
				S.Sync.Fx(player, "SoulFx", "duo", t.e.pos)
				Hit.Report(player, "Tech", { Hit.One(player, t, math.max(1, S.Data.Get(player).chi) * bond.factor, { stun = 0.25 }, pos, "Tech", 0.2) }, 0.5, "duo")
			end
		end
	end
end

function LootService.Blast(player, kind, pos, r, factor)
	local data = S.Data.Get(player)
	S.Sync.Fx(player, "SoulFx", kind, pos, r)
	Hit.Hit(player, { r = r, knock = 10, launch = 7 }, { origin = pos, dir = Vector3.new(0, 0, -1), center = pos }, math.max(1, data.chi) * factor, "Tech", { share = 0.5, id = "soul", only = function(t)
		return not t.duel
	end })
end

function LootService.Start()
	Players.PlayerRemoving:Connect(function(player)
		stats[player] = nil
		strikes[player], beats[player] = nil, nil
	end)
end

return LootService
