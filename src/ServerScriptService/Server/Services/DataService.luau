-- ServerScriptService.Server.Services.DataService (ModuleScript)
-- Player profiles: load with a session lock, autosave, save on leave and shutdown.
-- If DataStores are unreachable (unpublished place / API access off) the player plays session-only
-- and nothing is written, so a failed load can never overwrite a real save.
local DataStoreService = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Gate = require(ReplicatedStorage.Shared.Gate)

local DataService = {}

local STORE_NAME = "GuardianRising_Profiles_v1"
local LOCK_TIMEOUT = 600
local AUTOSAVE_SECONDS = 90

local store
local profiles = {} -- [player] = { data, sessionOnly }
local loadedEvent = Instance.new("BindableEvent")
DataService.Loaded = loadedEvent.Event

DataService.Template = {
	chi = 0, xp = 0, level = 1, coins = 0, relics = 0, rebirths = 0,
	guardianTier = 1, guardian = "monk", awaken = {}, form = {}, relicGuardians = {},
	entrusted = {}, -- [guardian id] = UserId of the owner of the game who gave this player that guardian (AdminService)
	upgrades = {}, beasts = {}, beast = "",
	techs = { gust_barrage = true }, techSlots = { E = "gust_barrage", Q = "", T = "" }, mastery = {}, eyes = {}, eye = "",
	summons = {}, equipped = {}, nextSummonId = 1, autoDelete = {},
	bestStage = 0,
	stats = { kills = 0, stages = 0, hatched = 0, titan = 0, playtime = 0, rebirths = 0, swings = 0, techs = 0, bestLevel = 1, chiEarned = 0, coinsEarned = 0, bosses = 0, elites = 0, breaks = 0, parries = 0, flashes = 0, talismans = 0, style = 1, pulls = 0, crafted = 0, trades = 0 },
	souls = 0, dust = 0, talismans = {}, worn = {}, nextTalisman = 1, goal = 0,
	rank = 1, rankXp = 0, bond = {}, trials = {}, trialLoss = { id = "", n = 0 },
	world = { tier = 1, max = 1, bosses = {} }, season = { n = 0, points = 0, got = 0, won = 0 }, seen = "",
	potions = { chi = 0, coins = 0, might = 0, ward = 0, fortune = 0, harvest = 0, spirit = 0, bond = 0 },
	quests = { day = 0, week = 0, daily = {}, weekly = {}, dailyClaimed = {}, weeklyClaimed = {} },
	-- the quest of the month: which one, how far each task is, which were paid, whether its treasure was opened; titles that were
	-- given (not earned by numbers); islands on the way to the next traveller's chest
	month = { n = 0, p = {}, got = {}, open = false }, honors = {}, road = { n = 0, day = 0, paid = 0 },
	duel = { points = 0, wins = 0, losses = 0, streak = 0, best = 0, echo = 0, day = 0, paid = 0 },
	codes = {}, daily = { last = 0, streak = 0 }, fest = { id = "", n = 0, day = 0 }, newcomer = { n = 0, day = 0, got = "" }, surges = { 0, 0, 0 },
	settings = { music = 0.6, sfx = 0.8, showSummons = true, showBeast = true, showGuardian = true, damageNumbers = true, lowVfx = false, ultCam = true, duelAsk = true, partyAsk = true, tradeAsk = true, autoGfx = true, showGear = true },
	autoRebirth = false, autoJoin = false, title = "auto", titleDrop = false, tutorial = 0,
	guide = { film = false, isle = false, at = 1, paid = 0, jewel = false, tips = {} }, -- the film about the aim of the game was shown; the training isle is behind them; so many first steps were paid for; at: the lesson they had reached
	friends = { by = 0, paid = false, got = 0, fav = false }, -- who invited you, whether that was paid, newcomers of your own paid for
	lastSeen = 0, offline = { seconds = 0, amount = 0 },
	-- the Spirit Gate: seals earned, seals bought, extra stars, draws since the last sure thing; seals for Coins, seals for rest
	-- Moon Pearls earned and bought; draws since something Epic, the next top prize is the one on the poster, the last draws
	pearls = 0, pearlsPaid = 0, tens = {}, sure = {}, draws = {}, pearlShop = { day = 0, n = {} }, blessing = { till = 0, day = 0 }, v31 = false,
	seals = 0, sealsPaid = 0, stars = {}, pity = {}, sealShop = { day = 0, n = 0 }, rest = { day = 0, n = 0, t = 0 },
	-- the Forge: materials by id; what was made (id -> level) and what is worn; fights with a lord since its last core; a Seal a day
	mats = {}, gear = { own = {}, q = {}, made = {}, next = 1, weapon = "", crown = "" }, met = {}, flasks = {}, v44 = false, coreDry = {}, forgeDay = { day = 0, n = 0 }, v4 = false,
	-- the store: kept for good, how often each thing was bought, receipts already handed out
	perks = {}, bought = {}, receipts = {}, wantLimited = "", v3 = false,
}

local function deepCopy(t)
	if type(t) ~= "table" then
		return t
	end
	local c = {}
	for k, v in pairs(t) do
		c[k] = deepCopy(v)
	end
	return c
end
DataService.DeepCopy = deepCopy

local function isArray(t)
	return #t > 0 or next(t) == nil
end

local function reconcile(data, template)
	for k, v in pairs(template) do
		if data[k] == nil then
			data[k] = deepCopy(v)
		elseif type(v) == "table" and type(data[k]) == "table" and not isArray(v) then
			reconcile(data[k], v)
		end
	end
end

local function sanitize(data)
	for _, key in ipairs({ "chi", "xp", "coins", "relics", "rebirths", "level", "souls", "dust", "rank", "rankXp", "seals", "sealsPaid", "pearls", "pearlsPaid" }) do
		local v = data[key]
		if type(v) ~= "number" or v ~= v then
			data[key] = (key == "level" or key == "rank") and 1 or 0
		elseif v > 1e300 then
			data[key] = 1e300
		end
	end
	for _, key in ipairs({ "seals", "sealsPaid", "pearls", "pearlsPaid" }) do
		data[key] = math.max(0, math.floor(data[key]))
	end
	for id, n in pairs(data.mats) do
		if type(n) ~= "number" or n ~= n or n <= 0 then
			data.mats[id] = nil
		end
	end
end

-- Version 4 counts Coins in thousands where they used to run into quintillions. A purse is worth the same afterwards: as many
-- claims of the best island as before, only written with fewer zeroes. Runs once per save (v4).
local OLD = { 2, 8, 32, 100, 330, 1200, 4000, 14e3, 48e3, 170e3, 580e3, 2e6, 6.8e6, 23e6, 80e6 }
local function oldCoins(tier, i)
	if i < 1 then
		return 2
	elseif tier <= 1 then
		return OLD[i] or 80e6 * 2.15 ^ (i - 15)
	end
	return oldCoins(1, #Config.Stages) * 1.15 * 3 ^ (tier - 2) * 2.6 ^ ((i - 1) / (#Config.Stages - 1))
end
local function toVersion4(data)
	if data.v4 then
		-- a server that still ran the old version may have paid in old Coins: no purse holds more than this many islands
		if data.boosted then
			return
		end
		data.coins = math.min(data.coins, math.max(2e6, Formulas.stageCoins(data.world.max, math.max(1, data.bestStage)) * 6000))
		return
	end
	data.v4 = true
	local tier, i = data.world.max, data.world.max > 1 and 1 or math.min(data.bestStage, #Config.Stages)
	local old, now = oldCoins(tier, i), Formulas.stageCoins(tier, math.max(1, i))
	data.coins = math.floor(math.min(400, data.coins / old) * now)
	data.stats.coinsEarned = math.floor(math.min(3000, data.stats.coinsEarned / old) * now)
	-- and for every lord already beaten something to light the new forge with
	for z = 1, math.min(#Config.Zones, data.bestStage // 3) do
		data.mats["m" .. z] = (data.mats["m" .. z] or 0) + 12
		data.mats["c" .. z] = (data.mats["c" .. z] or 0) + 1
	end
end
DataService.ToVersion4 = toVersion4

-- Anything on trial from the admin panel (guardian, beast, eye, technique) is never written to the save.
local function ownGear(data)
	if not Formulas.ownsGuardian(data, data.guardian) then
		data.guardian = Config.Guardians[math.clamp(data.guardianTier, 1, Config.MainGuardians)].id
	end
	if data.beast ~= "" and not data.beasts[data.beast] then
		data.beast = ""
	end
	if data.eye ~= "" and not data.eyes[data.eye] then
		data.eye = ""
	end
	for slot, id in pairs(data.techSlots) do
		if id ~= "" and not Formulas.ownsTech(data, id) then
			data.techSlots[slot] = ""
		end
	end
end

local function keyFor(player)
	return "u_" .. player.UserId
end

local function isAccessError(err)
	err = string.lower(tostring(err))
	return string.find(err, "403", 1, true) ~= nil
		or string.find(err, "publish", 1, true) ~= nil
		or string.find(err, "not allowed", 1, true) ~= nil
		or string.find(err, "studioaccess", 1, true) ~= nil
		or string.find(err, "api access is not enabled", 1, true) ~= nil
end

local function loadRaw(player)
	if not store then
		return nil, "nostore"
	end
	local key = keyFor(player)
	for attempt = 1, 6 do
		local acquired, loaded = false, nil
		local ok, err = pcall(function()
			store:UpdateAsync(key, function(old)
				old = old or {}
				local lock = old.lock
				local elsewhere = lock and lock.job ~= game.JobId and (os.time() - (lock.t or 0)) < LOCK_TIMEOUT
				if elsewhere and attempt < 6 then
					acquired = false
					return nil
				end
				old.lock = { job = game.JobId, t = os.time() }
				acquired = true
				loaded = old.data
				return old
			end)
		end)
		if not player.Parent then
			return nil, "left"
		end
		if ok then
			if acquired then
				return loaded or {}, nil
			end
			task.wait(3)
		else
			warn("[DataService] load failed for", player.Name, err)
			if isAccessError(err) then
				return nil, "nostore"
			end
			task.wait(2)
		end
	end
	return nil, "failed"
end

-- Second result: whether this very profile really was stored (another server may own it by now).
local function saveRaw(player, profile, release)
	if profile.sessionOnly or not store then
		return true, false
	end
	profile.data.lastSeen = os.time()
	local snapshot = deepCopy(profile.frozen or profile.data)
	ownGear(snapshot)
	local key = keyFor(player)
	for _ = 1, 3 do
		local wrote = false
		local ok, err = pcall(function()
			store:UpdateAsync(key, function(old)
				wrote = false
				old = old or {}
				local lock = old.lock
				if lock and lock.job ~= game.JobId and (os.time() - (lock.t or 0)) < LOCK_TIMEOUT then
					return nil -- another server owns this profile now
				end
				old.data = snapshot
				old.lock = (not release) and { job = game.JobId, t = os.time() } or nil
				old.savedAt = os.time()
				wrote = true
				return old
			end)
		end)
		if ok then
			return true, wrote
		end
		warn("[DataService] save failed for", player.Name, err)
		task.wait(1)
	end
	return false, false
end

-- Saves at once. True only when the profile, exactly as it is now, has been stored.
function DataService.SaveNow(player)
	local p = profiles[player]
	if not p or p.sessionOnly or p.frozen then
		return false
	end
	local _, wrote = saveRaw(player, p, false)
	return wrote and profiles[player] == p
end

-- Only a save that can really be written may trade: otherwise one side could keep what the other one got.
function DataService.CanTrade(player)
	local p = profiles[player]
	return p ~= nil and not p.frozen and (not p.sessionOnly or RunService:IsStudio())
end

-- Starting over. What was paid for with Robux stays with the player whichever life they lead; so do their settings, a title an
-- admin handed them, and the note that they were once a newcomer (or a friend could be paid for them twice).
local ALWAYS = { "perks", "bought", "receipts", "pearlsPaid", "sealsPaid", "blessing", "settings", "friends", "wantLimited" }
local function carry(from, to)
	for _, k in ipairs(ALWAYS) do
		to[k] = deepCopy(from[k])
	end
	to.friends.paid = true
	for _, t in ipairs(Config.Titles) do
		if t.given then
			to.honors[t.id] = from.honors[t.id]
		end
	end
	for _, def in ipairs(Gate.Products) do
		local id = def.contract and (from.bought[def.key] or 0) > 0 and (def.contract == "LIMITED" and from.wantLimited or def.contract)
		if id and from.relicGuardians[id] then
			to.relicGuardians[id] = true
			to.stars[id] = math.max(to.stars[id] or 0, from.stars[id] or 0)
		end
	end
	return to
end

-- Puts another life in place of this one, for good. The present one is laid by first (the last three are kept): if that fails,
-- nothing happens. The running game goes on with the old numbers until the player is sent out; only the save is the new one.
-- back = true: the life that was laid by last returns. Answers ok, or false and why.
local KEPT = 3
function DataService.StartOver(player, back)
	local p = profiles[player]
	if not p then
		return false, "Their save is still loading"
	elseif p.frozen then
		return false, "Their save is locked right now"
	elseif p.sessionOnly or not store then
		return false, "Saves are not connected here"
	end
	local earlier
	local ok, err = pcall(function()
		store:UpdateAsync("old_" .. player.UserId, function(old)
			earlier = nil
			old = old or { lives = {} }
			if back then
				earlier = old.lives[#old.lives]
				if not earlier then
					return nil
				end
			end
			table.insert(old.lives, { t = os.time(), data = deepCopy(p.data) })
			while #old.lives > KEPT do
				table.remove(old.lives, 1)
			end
			return old
		end)
	end)
	if not ok then
		warn("[DataService] could not lay a save by for", player.Name, err)
		return false, "The old save could not be kept safe, so nothing was changed. Try again in a minute"
	elseif back and not earlier then
		return false, "No earlier save of theirs is kept"
	elseif profiles[player] ~= p then
		return false, "That player left"
	end
	local nextLife = back and deepCopy(earlier.data) or deepCopy(DataService.Template)
	reconcile(nextLife, DataService.Template)
	p.frozen = carry(p.data, nextLife)
	local _, wrote = saveRaw(player, p, false)
	if not wrote then
		p.frozen = nil
		return false, "It could not be stored, so nothing was changed. Try again in a minute"
	end
	return true
end

function DataService.Get(player)
	local p = profiles[player]
	return p and p.data
end

-- Studio tests: keep saving the profile exactly as it is now, whatever happens next.
function DataService.Protect(player)
	local p = profiles[player]
	if not p then
		return "no profile"
	end
	p.frozen = deepCopy(p.data)
	return p.sessionOnly and "session only" or "protected"
end

function DataService.IsProtected(player)
	local p = profiles[player]
	return p ~= nil and p.frozen ~= nil
end

function DataService.IsSessionOnly(player)
	local p = profiles[player]
	return p and p.sessionOnly or false
end

local function onPlayerAdded(player)
	local raw, status = loadRaw(player)
	if not player.Parent then
		return
	end
	if status == "failed" then
		player:Kick("Your save could not be loaded right now. Please rejoin in a minute.")
		return
	end
	local data = raw or {}
	reconcile(data, DataService.Template)
	sanitize(data)
	toVersion4(data)
	ownGear(data)
	profiles[player] = { data = data, sessionOnly = status == "nostore" }
	loadedEvent:Fire(player)
end

local function onPlayerRemoving(player)
	local profile = profiles[player]
	if profile then
		saveRaw(player, profile, true)
		profiles[player] = nil
	end
end

function DataService.Init()
	local ok, err = pcall(function()
		store = DataStoreService:GetDataStore(STORE_NAME)
	end)
	if not ok then
		warn("[DataService] DataStore unavailable, playing session-only:", err)
		store = nil
	end
end

function DataService.Start()
	Players.PlayerAdded:Connect(onPlayerAdded)
	Players.PlayerRemoving:Connect(onPlayerRemoving)
	for _, player in ipairs(Players:GetPlayers()) do
		task.spawn(onPlayerAdded, player)
	end
	task.spawn(function()
		while true do
			task.wait(AUTOSAVE_SECONDS)
			for player, profile in pairs(profiles) do
				task.spawn(saveRaw, player, profile, false)
			end
		end
	end)
	game:BindToClose(function()
		local pending = 0
		for player, profile in pairs(profiles) do
			pending += 1
			task.spawn(function()
				saveRaw(player, profile, true)
				pending -= 1
			end)
		end
		local start = os.clock()
		while pending > 0 and os.clock() - start < 25 do
			task.wait(0.1)
		end
	end)
end

return DataService
